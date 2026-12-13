--!strict
--[[
	MovementController (client)
	Characters are client-owned, so movement runs here, driven by server attributes:
	  BaseWalkSpeed, SpeedBoostUntil, SpeedBuffUntil, SlowedUntil, StunnedUntil (server
	  time), HealthState, IsSuper, MatchRole, SurvivorClass, SuperFlightEnergy,
	  SuperFlightLockedUntil.

	  Sprint       Left Shift, stamina 100, drain 12/s, regen after a short delay
	               (Runner regenerates faster), 2 s exhaustion at 0. Survivors only.
	  Pace         BaseWalkSpeed from the server (the Super gets Super.SuperWalkSpeed);
	               runs build up from RunStartFraction (Super: SuperRunStartFraction).
	               Jump height per role from GameConfigs.Movement; releasing Space while
	               rising trims the jump (short hop). Downed, stunned, cocooned: no jump.
	  Physics Feel Exponential speed smoothing, downhill slope momentum (+12-18%),
	               smooth boost/loop exit velocity taper, Coyote Time (0.13s),
	               Jump Buffer (0.12s), procedural torso lean & turn banking,
	               and event hooks (OnMovementEvent) for Camera / Audio / VFX.
	  Vault        Space next to a part in Workspace.Barriers (facing it) vaults a Survivor
	               over it. Killers have no vault: they simply jump the low walls.
	  Springs      parts in Workspace.Springs launch along their UpVector (or their
	               LaunchDirection attribute, for upright springs that launch at an angle).
	  BoostPads    parts in Workspace.BoostPads launch along the player's run (velocity, else
	               MoveDirection, else the pad's LookVector) on the pad slope, with smooth taper.
	  Loops        360° stone loops in Workspace.Loops with exit momentum carry-through.
	  Knockback    ApplyKnockback from the server (Killer hit by the Super).
	  Super form   LMB Homing Strike, Q Chaos Burst, E Aura Dash (ground only), hold Space
	               to fly. Flight runs on an energy meter (SuperFlightEnergySeconds) that
	               drains while thrusting in the air and refills on the ground, and climbs
	               to at most SuperFlightMaxAltitude above the surface below.
	  Flight       The same hold-Space flight for every flyer Shared/Util/FlightRules allows:
	               the Super (Twin Tail / Rabbit Supers: longer meter, faster), a flying
	               killer (Cursed Plush passive) and a survivor inside a flight ability's
	               window (Propeller Lift, Ear Glide). Non-Super flyers are refereed by the
	               server's FlightReferee (FlightLockedUntil blocks flight after a snap-down).

	The server re-checks every Super ability (range, cooldown, ground) and tracks the same
	flight meter: its SuperFlightEnergy only lowers the local one, and
	SuperFlightLockedUntil blocks flight.
]]

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local SuperMoves = require(ReplicatedStorage.Shared.Util.SuperMoves)
local FlightRules = require(ReplicatedStorage.Shared.Util.FlightRules)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

type SuperAbility = GameConfigs.SuperAbility

export type MovementEventName =
	"BoostPad"
	| "SpringLaunch"
	| "LoopEnter"
	| "LoopExit"
	| "Vault"
	| "HardLand"
	| "Exhausted"
	| "Jump"
	| "AuraDash"
	| "HomingStrike"

export type MovementEventData = { [string]: any }
export type MovementEventCallback = (eventName: MovementEventName, data: MovementEventData?) -> ()

local MovementConfig = GameConfigs.Movement
local SuperConfig = GameConfigs.Super

local VAULT_ACTION = "ChosenVault"
local VAULT_PRIORITY = Enum.ContextActionPriority.High.Value
local HOMING_DASH_SPEED = 140
local HOMING_DASH_MAX_SECONDS = 0.65
local HOMING_IMPACT_DISTANCE = 5.8
local HOMING_REBOUND_BACK = 22
local HOMING_REBOUND_UP = 34
local AURA_DASH_SPEED = 110
local AURA_DASH_SECONDS = 0.22
local KNOCKBACK_SECONDS = 0.3
local SPRING_COOLDOWN_SECONDS = 0.55
local BOOST_COOLDOWN_SECONDS = 0.45
local BOOST_PAD_STAND_SLACK = 1.5 -- studs above standing height that still count as on the pad
local BOOST_TAPER_SECONDS = 0.3
local LOOP_COOLDOWN_SECONDS = 0.55
local LOOP_ENTER_MIN_SPEED = 28
local LOOP_ENTRY_WINDOW = 0.9 -- radians from the loop's foot where a ride may start (never on top of the arch)
local SPRING_FORWARD_MIN_SPEED = 12 -- tilted springs with more forward speed than this hold it briefly
local SPRING_FORWARD_HOLD_SECONDS = 0.25
local LOOP_STALL_MIN_SPEED = 22
local LOOP_JUMP_OFF_IMPULSE = 48

-- Physics feel tuning (run build-up rates live in GameConfigs.Movement)
local SPEED_DECEL_RATE = 9.0 -- smooth natural deceleration
local SPEED_IDLE_RATE = 6.0 -- standing still: drop back to the first-step speed
local JUMP_CUT_WINDOW_SECONDS = 0.5 -- a Space release this soon after a jump makes a short hop
local SLOPE_MAX_BONUS = 0.18 -- up to +18% speed sprinting downhill on cliff ramps
local SLOPE_SMOOTH_RATE = 7.5
local COYOTE_TIME_SECONDS = 0.13
local JUMP_BUFFER_SECONDS = 0.12
local HARD_LAND_MIN_SPEED = 36

-- Super flight prediction (gameplay limits live in GameConfigs.Movement.SuperFlight*)
local FLIGHT_SERVER_ENERGY_SLACK = 0.3 -- local energy may lead the server's SuperFlightEnergy by this much
local FLIGHT_GROUND_PROBE_EXTRA = 24 -- ground ray reaches this far past SuperFlightMaxAltitude
local FLIGHT_CAP_SETTLE_STUDS = 2 -- above the cap by more than this, lift turns off and the Super drops
local FLIGHT_RAY_MAX_SKIPS = 3 -- characters the ground ray may pass through per probe

local player = Players.LocalPlayer

local MovementController = {}

local started = false
local stamina = MovementConfig.StaminaMax
local exhaustedUntil = 0 -- os.clock()
local regenBlockedUntil = 0
local sprintHeld = false
local touchSprintHeld = false
local sprinting = false
local vaulting = false
local vaultDuration = MovementConfig.VaultSeconds
local hoverHeld = false
local touchHoverHeld = false
local flightEnergy = MovementConfig.SuperFlightEnergySeconds -- predicted Super flight meter (seconds)
local flightRefillAt = 0 -- os.clock(); ground refill starts at this time
local flightProfile: FlightRules.Profile? = nil -- who may fly right now (FlightRules)
local flightProfileKey = ""
local airSpeedMultiplier = 1 -- horizontal speed factor while flying (Aerial Supers)
local lastSpringAt = 0
local lastBoostAt = 0
local lastLoopAt = 0
local looping = false
local loopProgress = -1
local boostVelocity: Vector3? = nil
local boostHoldUntil = 0
local boostTaperUntil = 0
local knockbackVelocity: Vector3? = nil
local knockbackUntil = 0
local dashVelocity: Vector3? = nil
local dashUntil = 0
local dashTarget: BasePart? = nil
local homingPrevPos: Vector3? = nil
local homingNoCollides: { NoCollisionConstraint } = {}
local superCooldowns: { [SuperAbility]: number } = {}
local abilityCooldowns: { [string]: number } = {} -- "Class", "Primary", "Secondary", "Passive_SpinJump" -> os.clock()
local lastSpaceTapAt = 0
local ringBoostKeyHeld = false

local hoverAttachment: Attachment? = nil
local hoverForce: VectorForce? = nil

-- Free-physics 360° helical loop adhesion state (zero scripted rail!)
local activeLoopModel: Model? = nil
local loopBaseCF = CFrame.identity
local loopRadius = 30
local loopLateralShift = 18
local loopDir = 1
local loopTheta = 0
local loopStartTheta = 0
local loopEntryForward = Vector3.new(0, 0, -1)
local loopNormal = Vector3.yAxis
local loopTangent = Vector3.new(0, 0, -1)
local loopSpeed = 0
local loopAngleAccum = 0
local loopLostSurfaceAt = 0
local loopAttachment: Attachment? = nil
local loopForce: VectorForce? = nil
local loopRayParams = RaycastParams.new()
loopRayParams.FilterType = Enum.RaycastFilterType.Include
loopRayParams.IgnoreWater = true

-- Smooth physics, slope, coyote/buffer, and landing state
local smoothedWalkSpeed = MovementConfig.SurvivorWalkSpeed * MovementConfig.RunStartFraction
local smoothedSlopeBonus = 0
local jumpCutUntil = 0 -- os.clock(); armed by a normal jump, cleared by springs/pads
local smoothedHorizSpeed = 0
local smoothedTurnRate = 0
local lastLookDir: Vector3? = nil
local lastGroundedAt = 0
local jumpedSinceGrounded = false
local jumpBufferUntil = 0
local wasAirborne = false
local peakFallSpeed = 0

-- Procedural torso lean & banking motor cache (per spawned character).
-- A joint is a Motor6D, or an AnimationConstraint on characters with Roblox's avatar
-- joint upgrade; see getJointC0 / setJointC0.
local leanRootMotor: Instance? = nil
local leanRootBaseC0: CFrame? = nil
local leanWaistMotor: Instance? = nil
local leanWaistBaseC0: CFrame? = nil
local leanRigStamp: any = nil -- character "RigStamp" the base C0s were read under
local currentPitchLean = 0
local currentBankRoll = 0

-- Lightweight client signal registry
local movementListeners: { MovementEventCallback } = {}

local function emitMovementEvent(eventName: MovementEventName, data: MovementEventData?)
	for _, cb in movementListeners do
		task.spawn(cb, eventName, data)
	end
end

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

local function numberAttribute(instance: Instance, name: string, default: number): number
	local value = instance:GetAttribute(name)
	return if type(value) == "number" then value else default
end

local function expAlpha(rate: number, dt: number): number
	return 1 - math.exp(-rate * math.clamp(dt, 0, 0.1))
end

local function getCharacterParts(): (Model?, Humanoid?, BasePart?)
	local character = player.Character
	if character == nil then
		return nil, nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	return character, humanoid, if root ~= nil and root:IsA("BasePart") then root else nil
end

local function flat(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

local function isSuper(): boolean
	return player:GetAttribute("IsSuper") == true
end

local function isSurvivorRole(): boolean
	return player:GetAttribute("MatchRole") ~= "Killer"
end

local function canAct(): boolean
	local state = player:GetAttribute("HealthState")
	return state ~= "Downed" and state ~= "Cocooned" and state ~= "Eliminated"
end

-- Closest point of an (oriented) part's box to `position`.
local function closestPointOnPart(part: BasePart, position: Vector3): Vector3
	local localPoint = part.CFrame:PointToObjectSpace(position)
	local half = part.Size / 2
	local clamped = Vector3.new(
		math.clamp(localPoint.X, -half.X, half.X),
		math.clamp(localPoint.Y, -half.Y, half.Y),
		math.clamp(localPoint.Z, -half.Z, half.Z)
	)
	return part.CFrame:PointToWorldSpace(clamped)
end

local function partsIn(folderName: string): { BasePart }
	local parts: { BasePart } = {}
	local folder = workspace:FindFirstChild(folderName)
	if folder ~= nil then
		for _, descendant in folder:GetDescendants() do
			if descendant:IsA("BasePart") then
				table.insert(parts, descendant)
			end
		end
	end
	return parts
end

local function findKillerRoot(): BasePart?
	for _, other in Players:GetPlayers() do
		if other ~= player and other:GetAttribute("MatchRole") == "Killer" then
			local character = other.Character
			local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
			if root ~= nil and root:IsA("BasePart") then
				return root
			end
		end
	end
	do -- the dummy exists only in Studio / admin tests
		local dummy = workspace:FindFirstChild("StudioTestDummy")
		if dummy ~= nil then
			local dRoot = dummy:FindFirstChild("HumanoidRootPart")
			if dRoot ~= nil and dRoot:IsA("BasePart") then
				return dRoot
			end
		end
	end
	return nil
end

local function clearHomingNoCollide()
	for _, nc in homingNoCollides do
		if nc.Parent ~= nil then
			nc:Destroy()
		end
	end
	table.clear(homingNoCollides)
end

local function applyHomingNoCollide(myChar: Model, targetChar: Model?)
	clearHomingNoCollide()
	if targetChar == nil then
		return
	end
	local myParts: { BasePart } = {}
	local theirParts: { BasePart } = {}
	for _, name in { "HumanoidRootPart", "UpperTorso", "LowerTorso", "Head" } do
		local mp = myChar:FindFirstChild(name)
		if mp ~= nil and mp:IsA("BasePart") then
			table.insert(myParts, mp)
		end
		local tp = targetChar:FindFirstChild(name)
		if tp ~= nil and tp:IsA("BasePart") then
			table.insert(theirParts, tp)
		end
	end
	for _, mp in myParts do
		for _, tp in theirParts do
			local nc = Instance.new("NoCollisionConstraint")
			nc.Name = "HomingNoCollide"
			nc.Part0 = mp
			nc.Part1 = tp
			nc.Parent = mp
			table.insert(homingNoCollides, nc)
		end
	end
end

local function closestPointDistToSegment(p: Vector3, a: Vector3, b: Vector3): number
	local ab = b - a
	local lenSq = ab:Dot(ab)
	if lenSq <= 1e-6 then
		return (p - a).Magnitude
	end
	local t = math.clamp((p - a):Dot(ab) / lenSq, 0, 1)
	local closest = a + ab * t
	return (p - closest).Magnitude
end

local homingWallParams = RaycastParams.new()
homingWallParams.FilterType = Enum.RaycastFilterType.Exclude
homingWallParams.IgnoreWater = true

--------------------------------------------------------------------------------
-- Character lean motor cache & procedural lean/banking
--------------------------------------------------------------------------------

-- The rest offset a lean is applied on: Motor6D.C0, or for an AnimationConstraint the
-- CFrame of its parent-side RigAttachment (same role as C0).
local function getJointC0(joint: Instance): CFrame?
	if joint:IsA("Motor6D") then
		return joint.C0
	elseif joint:IsA("AnimationConstraint") and joint.Attachment0 ~= nil then
		return joint.Attachment0.CFrame
	end
	return nil
end

local function setJointC0(joint: Instance, cf: CFrame)
	if joint:IsA("Motor6D") then
		joint.C0 = cf
	elseif joint:IsA("AnimationConstraint") and joint.Attachment0 ~= nil then
		joint.Attachment0.CFrame = cf
	end
end

local function findJoint(parent: Instance?, name: string): Instance?
	local joint = if parent ~= nil then parent:FindFirstChild(name) else nil
	if joint ~= nil and getJointC0(joint) ~= nil then
		return joint
	end
	return nil
end

local function resetLeanCache()
	if leanRootMotor ~= nil and leanRootBaseC0 ~= nil and leanRootMotor.Parent ~= nil then
		setJointC0(leanRootMotor, leanRootBaseC0)
	end
	if leanWaistMotor ~= nil and leanWaistBaseC0 ~= nil and leanWaistMotor.Parent ~= nil then
		setJointC0(leanWaistMotor, leanWaistBaseC0)
	end
	leanRootMotor = nil
	leanRootBaseC0 = nil
	leanWaistMotor = nil
	leanWaistBaseC0 = nil
	currentPitchLean = 0
	currentBankRoll = 0
	lastLookDir = nil
	smoothedTurnRate = 0
end

local function ensureLeanMotors(character: Model)
	local rigStamp = character:GetAttribute("RigStamp")
	if leanRootMotor ~= nil and leanRootMotor:IsDescendantOf(character) then
		if rigStamp == leanRigStamp then
			return
		end
		-- The server re-jointed this character (killer skin): its current C0s are the
		-- new rest pose, so drop the old base instead of writing it back.
		leanRootMotor = nil
		leanWaistMotor = nil
	end
	resetLeanCache()
	leanRigStamp = rigStamp

	-- R15 "Root" lives in LowerTorso; R6 "RootJoint" in HumanoidRootPart.
	local rootM = findJoint(character:FindFirstChild("LowerTorso"), "Root")
		or findJoint(character:FindFirstChild("HumanoidRootPart"), "RootJoint")
	if rootM ~= nil then
		leanRootMotor = rootM
		leanRootBaseC0 = getJointC0(rootM)
	end

	local w = findJoint(character:FindFirstChild("UpperTorso"), "Waist")
	if w ~= nil then
		leanWaistMotor = w
		leanWaistBaseC0 = getJointC0(w)
	end
end

local function updateProceduralLean(character: Model, humanoid: Humanoid, root: BasePart, dt: number)
	ensureLeanMotors(character)

	local look = flat(root.CFrame.LookVector)
	if look.Magnitude > 0.01 then
		look = look.Unit
		if lastLookDir ~= nil and dt > 0.0005 then
			local crossY = lastLookDir.X * look.Z - lastLookDir.Z * look.X
			local dot = math.clamp(lastLookDir:Dot(look), -1, 1)
			local deltaYaw = math.atan2(-crossY, dot)
			-- Clamp extreme teleport/180-snap spikes so character never twitches
			local rawTurn = math.clamp(deltaYaw / dt, -7, 7)
			smoothedTurnRate += (rawTurn - smoothedTurnRate) * expAlpha(11, dt)
		end
		lastLookDir = look
	end

	local hSpeed = if looping then loopSpeed else flat(root.AssemblyLinearVelocity).Magnitude
	smoothedHorizSpeed += (hSpeed - smoothedHorizSpeed) * expAlpha(12, dt)

	local state = player:GetAttribute("HealthState")
	local lockedPose = looping
		or vaulting
		or player:GetAttribute("SuperTransforming") == true
		or state == "Downed"
		or state == "Cocooned"
		or state == "Eliminated"
		or humanoid.Health <= 0
		or numberAttribute(player, "StunnedUntil", 0) > serverNow()

	local targetPitch = 0
	local targetBank = 0

	if not lockedPose and hSpeed > 4 then
		local roleScale = if isSurvivorRole() then 1.0 else 0.65
		local speedNorm = math.clamp((hSpeed - 6) / 22, 0, 1.35)
		local movingForward = humanoid.MoveDirection.Magnitude > 0.1 or (boostVelocity ~= nil and os.clock() < boostTaperUntil)
		if movingForward then
			-- Negative X rotation tilts +Y (head/torso) toward -Z (forward)
			targetPitch = -math.clamp(speedNorm * 0.22, 0, 0.27) * roleScale
			if isSuper() or (boostVelocity ~= nil and os.clock() < boostTaperUntil) then
				targetPitch *= 1.15
			end
		end
		-- Turning into the curve: positive turnRate (turning left) -> positive Z roll (top leans left)
		local bankFactor = math.clamp((hSpeed - 8) / 24, 0, 1)
		targetBank = math.clamp(smoothedTurnRate * 0.062 * bankFactor * roleScale, -0.24, 0.24)
	end

	local blend = expAlpha(10, dt)
	currentPitchLean += (targetPitch - currentPitchLean) * blend
	currentBankRoll += (targetBank - currentBankRoll) * blend

	-- Only apply on standard identity-oriented Root/Waist rigs (R15 & all 4 custom CHOSEN morphs)
	local rM = leanRootMotor
	local rBase = leanRootBaseC0
	local wM = leanWaistMotor
	local wBase = leanWaistBaseC0

	if rM ~= nil and rBase ~= nil and rM.Parent ~= nil then
		if wM ~= nil and wBase ~= nil and wM.Parent ~= nil then
			setJointC0(rM, rBase * CFrame.Angles(currentPitchLean * 0.42, 0, currentBankRoll * 0.55))
			setJointC0(wM, wBase * CFrame.Angles(currentPitchLean * 0.58, 0, currentBankRoll * 0.45))
		else
			-- R6 fallback: RootJoint has a different orientation, keep subtle lean safe
			if rM.Name == "Root" then
				setJointC0(rM, rBase * CFrame.Angles(currentPitchLean, 0, currentBankRoll))
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Stamina, smooth speed & downhill slope momentum
--------------------------------------------------------------------------------

local slopeRayParams = RaycastParams.new()
slopeRayParams.FilterType = Enum.RaycastFilterType.Exclude
slopeRayParams.IgnoreWater = true

local function computeDownhillBonus(character: Model, humanoid: Humanoid, root: BasePart, dt: number): number
	local targetBonus = 0
	if humanoid.FloorMaterial ~= Enum.Material.Air and humanoid.MoveDirection.Magnitude > 0.15 and not vaulting then
		slopeRayParams.FilterDescendantsInstances = { character }
		local result = workspace:Raycast(root.Position, Vector3.new(0, -7.5, 0), slopeRayParams)
		if result ~= nil then
			local n = result.Normal
			if n.Y > 0.45 and n.Y < 0.985 then
				local slopeHoriz = Vector3.new(n.X, 0, n.Z)
				local moveFlat = flat(humanoid.MoveDirection)
				if moveFlat.Magnitude > 0.05 then
					local downhillDot = moveFlat.Unit:Dot(slopeHoriz)
					if downhillDot > 0.08 then
						targetBonus = math.clamp(downhillDot * 0.30, 0, SLOPE_MAX_BONUS)
					end
				end
			end
		end
	end
	smoothedSlopeBonus += (targetBonus - smoothedSlopeBonus) * expAlpha(SLOPE_SMOOTH_RATE, dt)
	return smoothedSlopeBonus
end

-- Characters are client-simulated, so a local JumpHeight drives the real jump.
local function setJumpHeight(humanoid: Humanoid, height: number)
	if humanoid.UseJumpPower then
		humanoid.UseJumpPower = false
	end
	if math.abs(humanoid.JumpHeight - height) > 0.01 then
		humanoid.JumpHeight = height
	end
end

local function roleJumpHeight(): number
	if isSuper() then
		return MovementConfig.SuperJumpHeight
	elseif isSurvivorRole() then
		return MovementConfig.SurvivorJumpHeight
	end
	return MovementConfig.KillerJumpHeight
end

local function updateSpeed(character: Model, humanoid: Humanoid, root: BasePart, dt: number)
	local now = serverNow()
	local clock = os.clock()
	local state = player:GetAttribute("HealthState")

	if player:GetAttribute("SuperTransforming") == true or player:GetAttribute("CrimsonPursuitState") ~= nil then
		humanoid.WalkSpeed = 0
		setJumpHeight(humanoid, 0)
		smoothedWalkSpeed = 0
		smoothedSlopeBonus = 0
		sprinting = false
		return
	end

	if numberAttribute(player, "StunnedUntil", 0) > now or state == "Cocooned" then
		humanoid.WalkSpeed = 0
		setJumpHeight(humanoid, 0)
		smoothedWalkSpeed = 0
		smoothedSlopeBonus = 0
		sprinting = false
		return
	end
	if state == "Downed" then
		humanoid.WalkSpeed = MovementConfig.DownedWalkSpeed
		setJumpHeight(humanoid, 0)
		smoothedWalkSpeed = MovementConfig.DownedWalkSpeed
		smoothedSlopeBonus = 0
		sprinting = false
		return
	end
	setJumpHeight(humanoid, roleJumpHeight())

	local base = numberAttribute(player, "BaseWalkSpeed", MovementConfig.SurvivorWalkSpeed)
	local ringBoosting = player:GetAttribute("RingBoostActive") == true
	local canSprint = isSurvivorRole() and not isSuper() and not ringBoosting
	local moving = humanoid.MoveDirection.Magnitude > 0.1

	if (sprintHeld or touchSprintHeld) and canSprint and moving and clock >= exhaustedUntil and stamina > 0 then
		sprinting = true
		stamina = math.max(0, stamina - MovementConfig.StaminaDrainPerSecond * dt)
		regenBlockedUntil = clock + MovementConfig.StaminaRegenDelaySeconds
		if stamina <= 0 then
			exhaustedUntil = clock + MovementConfig.ExhaustionSeconds
			sprinting = false
			emitMovementEvent("Exhausted", { Position = root.Position })
		end
	else
		sprinting = false
		if clock >= regenBlockedUntil and clock >= exhaustedUntil then
			local regen = MovementConfig.StaminaRegenPerSecond
			if player:GetAttribute("SurvivorClass") == "Runner" then
				regen *= MovementConfig.RunnerStaminaRegenMultiplier
			end
			stamina = math.min(MovementConfig.StaminaMax, stamina + regen * dt)
		end
	end

	local slopeBonus = computeDownhillBonus(character, humanoid, root, dt)
	local targetSpeed = base * (if sprinting then MovementConfig.SprintMultiplier else 1) * (1 + slopeBonus)
	if ringBoosting then
		targetSpeed = base * GameConfigs.Passives.RingBoost.SpeedMultiplier * (1 + slopeBonus)
	end
	if numberAttribute(player, "SpeedBoostUntil", 0) > now then
		targetSpeed *= MovementConfig.SpeedBoostMultiplier
	end
	if numberAttribute(player, "SpeedBuffUntil", 0) > now then
		targetSpeed *= numberAttribute(player, "SpeedBuffMultiplier", 1)
	end
	if numberAttribute(player, "SlowedUntil", 0) > now then
		targetSpeed *= math.clamp(numberAttribute(player, "SlowMultiplier", 1), 0.25, 1)
	end
	if player:GetAttribute("Underwater") == true then
		targetSpeed *= MovementConfig.UnderwaterSpeedMultiplier
	end
	targetSpeed *= airSpeedMultiplier

	-- Momentum: each run starts at a share of the target speed and builds up to it
	-- (FPS-independent exponential easing). Standing still drops back to that share.
	local superForm = isSuper()
	local startSpeed = targetSpeed
		* (if superForm then MovementConfig.SuperRunStartFraction else MovementConfig.RunStartFraction)
	if not moving then
		smoothedWalkSpeed += (startSpeed - smoothedWalkSpeed) * expAlpha(SPEED_IDLE_RATE, dt)
	elseif targetSpeed >= smoothedWalkSpeed then
		local accelRate = if superForm then MovementConfig.SuperRunAccelRate else MovementConfig.RunAccelRate
		smoothedWalkSpeed = math.max(smoothedWalkSpeed, startSpeed)
		smoothedWalkSpeed += (targetSpeed - smoothedWalkSpeed) * expAlpha(accelRate, dt)
	else
		smoothedWalkSpeed += (targetSpeed - smoothedWalkSpeed) * expAlpha(SPEED_DECEL_RATE, dt)
	end
	humanoid.WalkSpeed = smoothedWalkSpeed
end

--------------------------------------------------------------------------------
-- Coyote Time, Jump Buffer & Hard Landing Detection
--------------------------------------------------------------------------------

-- Variable jump height: letting go of Space while still rising trims the jump.
local function cutJump()
	if os.clock() > jumpCutUntil then
		return
	end
	jumpCutUntil = 0
	local _, _, root = getCharacterParts()
	if root == nil then
		return
	end
	local v = root.AssemblyLinearVelocity
	if v.Y > 0 then
		root.AssemblyLinearVelocity = Vector3.new(v.X, v.Y * MovementConfig.JumpCutMultiplier, v.Z)
	end
end

local function canUseSpinJump(): boolean
	if player:GetAttribute("InMatch") ~= true then
		return false
	end
	if isSurvivorRole() then
		return player:GetAttribute("HeroId") == "Speedster"
	end
	return player:GetAttribute("KillerId") == "ClassicX"
end

local function trySpinJump(humanoid: Humanoid, root: BasePart): boolean
	if not canUseSpinJump() then
		return false
	end
	local clock = os.clock()
	if clock < (abilityCooldowns["Passive_SpinJump"] or 0) then
		return false
	end
	local cfg = GameConfigs.Passives.SpinJump
	abilityCooldowns["Passive_SpinJump"] = clock + cfg.CooldownSeconds
	jumpedSinceGrounded = true
	jumpBufferUntil = 0
	jumpCutUntil = 0 -- Never trim a Spin Jump!
	local boostH = roleJumpHeight() * cfg.JumpHeightMultiplier
	local jumpUp = math.sqrt(2 * workspace.Gravity * boostH)
	humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	local v = root.AssemblyLinearVelocity
	root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, jumpUp), v.Z)
	Remotes.Events.PassiveAction:FireServer("SpinJump")
	emitMovementEvent("Jump", { Position = root.Position, SpinJump = true })
	return true
end

local function executeJump(humanoid: Humanoid, root: BasePart)
	jumpedSinceGrounded = true
	jumpBufferUntil = 0
	jumpCutUntil = os.clock() + JUMP_CUT_WINDOW_SECONDS
	humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	local jumpUp = if humanoid.UseJumpPower then humanoid.JumpPower else math.sqrt(2 * workspace.Gravity * humanoid.JumpHeight)
	local v = root.AssemblyLinearVelocity
	root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, jumpUp), v.Z)
	emitMovementEvent("Jump", { Position = root.Position })
end

local function updateGroundingAndLanding(humanoid: Humanoid, root: BasePart)
	local clock = os.clock()
	local grounded = humanoid.FloorMaterial ~= Enum.Material.Air and not vaulting and not looping

	if grounded then
		if wasAirborne then
			wasAirborne = false
			if peakFallSpeed >= HARD_LAND_MIN_SPEED then
				local intensity = math.clamp((peakFallSpeed - 30) / 55, 0.2, 1)
				emitMovementEvent("HardLand", {
					Position = root.Position,
					ImpactSpeed = peakFallSpeed,
					Intensity = intensity,
				})
			end
			peakFallSpeed = 0
		end
		lastGroundedAt = clock
		jumpedSinceGrounded = false

		-- Consume Jump Buffer on exact landing frame!
		if clock <= jumpBufferUntil and canAct() and numberAttribute(player, "StunnedUntil", 0) <= serverNow() then
			executeJump(humanoid, root)
		end
	else
		wasAirborne = true
		local downSpeed = -root.AssemblyLinearVelocity.Y
		if downSpeed > peakFallSpeed then
			peakFallSpeed = downSpeed
		end
	end
end

--------------------------------------------------------------------------------
-- Vaulting
--------------------------------------------------------------------------------

local function findVaultTarget(root: BasePart, range: number?): (BasePart?, Vector3?)
	local look = flat(root.CFrame.LookVector)
	if look.Magnitude < 0.01 then
		return nil, nil
	end
	look = look.Unit
	local best: BasePart? = nil
	local bestPoint: Vector3? = nil
	local bestDistance = range or MovementConfig.VaultRange
	for _, part in partsIn(GameConfigs.World.Barriers) do
		local point = closestPointOnPart(part, root.Position)
		local offset = flat(point - root.Position)
		local distance = offset.Magnitude
		local top = part.Position.Y + part.Size.Y / 2
		local facing = distance < 0.5 or look:Dot(offset.Unit) > 0.5
		if distance <= bestDistance and facing and top - (root.Position.Y - 3) < 6 then
			best = part
			bestPoint = point
			bestDistance = distance
		end
	end
	return best, bestPoint
end

local function vault(root: BasePart, barrier: BasePart, closest: Vector3)
	vaulting = true
	jumpBufferUntil = 0
	emitMovementEvent("Vault", { Position = root.Position, Heavy = false })

	local cf = barrier.CFrame
	local size = barrier.Size
	local startPosition = root.Position
	local direction = flat(root.CFrame.LookVector).Unit
	local depth = math.abs(direction:Dot(cf.RightVector)) * size.X
		+ math.abs(direction:Dot(cf.UpVector)) * size.Y
		+ math.abs(direction:Dot(cf.LookVector)) * size.Z
	local endPosition = Vector3.new(closest.X, startPosition.Y, closest.Z) + direction * (depth + 2.5)
	local peakY = math.max(startPosition.Y, endPosition.Y, barrier.Position.Y + size.Y / 2 + 3.5)
	local duration = if player:GetAttribute("SurvivorClass") == "Runner"
		then MovementConfig.RunnerVaultSeconds
		else MovementConfig.VaultSeconds
	vaultDuration = duration
	local facing = CFrame.lookAt(Vector3.zero, direction)

	local vaultStartedAt = os.clock()
	local connection: RBXScriptConnection? = nil
	connection = RunService.Heartbeat:Connect(function()
		local alpha = math.clamp((os.clock() - vaultStartedAt) / duration, 0, 1)
		local horizontalPosition = startPosition:Lerp(endPosition, alpha)
		local baseY = startPosition.Y + (endPosition.Y - startPosition.Y) * alpha
		local arc = math.sin(alpha * math.pi) * (peakY - baseY)
		if root.Parent ~= nil then
			root.CFrame = facing + Vector3.new(horizontalPosition.X, baseY + arc, horizontalPosition.Z)
			root.AssemblyLinearVelocity = Vector3.zero
		end
		if alpha >= 1 or root.Parent == nil then
			vaulting = false
			if connection ~= nil then
				connection:Disconnect()
			end
		end
	end)
end

local function onVaultAction(_name: string, inputState: Enum.UserInputState, _input: InputObject): Enum.ContextActionResult
	if inputState ~= Enum.UserInputState.Begin then
		if inputState == Enum.UserInputState.End then
			hoverHeld = false
			cutJump()
		end
		return Enum.ContextActionResult.Pass
	end
	hoverHeld = true

	local _, humanoid, root = getCharacterParts()
	if humanoid == nil or root == nil or not canAct() then
		return Enum.ContextActionResult.Pass
	end
	if player:GetAttribute("SuperTransforming") == true or numberAttribute(player, "StunnedUntil", 0) > serverNow() then
		return Enum.ContextActionResult.Pass
	end

	-- 0. Free Jump-Off while riding a physics 360° loop!
	if looping then
		looping = false
		activeLoopModel = nil
		loopProgress = -1
		lastLoopAt = os.clock()
		if loopForce ~= nil then
			loopForce.Enabled = false
		end
		humanoid.PlatformStand = false
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		local jumpVel = loopNormal * LOOP_JUMP_OFF_IMPULSE + loopTangent * math.max(loopSpeed * 0.85, 22)
		local flatLook = flat(loopTangent)
		local uprightLook = if flatLook.Magnitude > 0.05 then flatLook.Unit else Vector3.new(0, 0, -1)
		root.CFrame = CFrame.lookAt(root.Position + loopNormal * 0.5, root.Position + loopNormal * 0.5 + uprightLook)
		root.AssemblyLinearVelocity = jumpVel
		root.AssemblyAngularVelocity = Vector3.zero
		jumpedSinceGrounded = true
		jumpCutUntil = 0
		emitMovementEvent("Jump", { Position = root.Position })
		emitMovementEvent("LoopExit", {
			Position = root.Position,
			Speed = jumpVel.Magnitude,
			Direction = uprightLook,
			Reason = "Jump",
		})
		return Enum.ContextActionResult.Sink
	end

	-- 1. Try Vault first if Survivor & grounded next to a barrier
	if not vaulting and not looping and not isSuper() and isSurvivorRole() and humanoid.FloorMaterial ~= Enum.Material.Air then
		local barrier, closest = findVaultTarget(root)
		if barrier ~= nil and closest ~= nil then
			vault(root, barrier, closest)
			return Enum.ContextActionResult.Sink
		end
	end

	-- 2. Double-tap Space Spin Jump (Speedster & ClassicX), Coyote Time & Jump Buffer
	if not vaulting and not looping then
		local clock = os.clock()
		if canUseSpinJump() and (clock - lastSpaceTapAt) <= 0.28 and (clock - lastGroundedAt) <= 0.35 then
			lastSpaceTapAt = 0
			if trySpinJump(humanoid, root) then
				return Enum.ContextActionResult.Sink
			end
		end
		lastSpaceTapAt = clock
		if humanoid.FloorMaterial == Enum.Material.Air then
			if not jumpedSinceGrounded and (clock - lastGroundedAt) <= COYOTE_TIME_SECONDS and root.AssemblyLinearVelocity.Y <= 4 then
				executeJump(humanoid, root)
				return Enum.ContextActionResult.Sink
			elseif not isSuper() then
				jumpBufferUntil = clock + JUMP_BUFFER_SECONDS
			end
		end
	end

	return Enum.ContextActionResult.Pass
end

--------------------------------------------------------------------------------
-- Springs, BoostPads, 360 Loops, Knockback, Dashes, Hover
--------------------------------------------------------------------------------

-- Launch direction of a spring: its LaunchDirection attribute (set on springs that stand
-- upright on the ground but launch at an angle), else its UpVector.
local function springDirection(spring: BasePart): Vector3
	local dir = spring:GetAttribute("LaunchDirection")
	if typeof(dir) == "Vector3" and dir.Magnitude > 0.1 then
		return dir.Unit
	end
	return spring.CFrame.UpVector
end

local function updateSprings(humanoid: Humanoid, root: BasePart)
	local clock = os.clock()
	if clock - lastSpringAt < SPRING_COOLDOWN_SECONDS then
		return
	end
	for _, spring in partsIn(GameConfigs.World.Springs) do
		if spring:GetAttribute("LaunchSpeed") ~= nil or string.sub(spring.Name, 1, 7) == "Spring_" then
			local point = closestPointOnPart(spring, root.Position)
			local aboveCheck = (root.Position - spring.Position):Dot(spring.CFrame.UpVector)
			if (point - root.Position).Magnitude <= 4.6 and aboveCheck >= -1.2 then
				lastSpringAt = clock
				boostVelocity = nil
				boostHoldUntil = 0
				boostTaperUntil = 0
				jumpCutUntil = 0
				jumpedSinceGrounded = true
				local speed = numberAttribute(spring, "LaunchSpeed", MovementConfig.SpringLaunchSpeed)
					* MovementConfig.SpringLaunchMultiplier
				humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
				local launchDir = springDirection(spring)
				root.AssemblyLinearVelocity = launchDir * speed
				-- Tilted spring: hold the forward part of the launch briefly, or Humanoid air
				-- control eats it at once and the spring feels weak.
				local launchFlat = flat(launchDir * speed)
				if launchFlat.Magnitude > SPRING_FORWARD_MIN_SPEED then
					boostVelocity = launchFlat
					boostHoldUntil = clock + SPRING_FORWARD_HOLD_SECONDS
					boostTaperUntil = boostHoldUntil + BOOST_TAPER_SECONDS
				end
				emitMovementEvent("SpringLaunch", {
					Position = spring.Position,
					Speed = speed,
					Direction = launchDir,
				})
				return
			end
		end
	end
end

local function updateBoostPads(humanoid: Humanoid, root: BasePart)
	local clock = os.clock()
	if clock - lastBoostAt < BOOST_COOLDOWN_SECONDS then
		return
	end
	local folder = workspace:FindFirstChild((GameConfigs.World :: any).BoostPads or "BoostPads")
	if folder == nil then
		return
	end
	-- Height of the root's centre above the feet, plus a little slack for bumps and small hops.
	local standHeight = humanoid.HipHeight + root.Size.Y / 2 + BOOST_PAD_STAND_SLACK
	for _, pad in folder:GetChildren() do
		if pad:IsA("BasePart") then
			-- Only fires when the player stands on the pad: the root must be over the pad's
			-- footprint and no higher than standing height above its top. Walking past or
			-- jumping over it does nothing.
			local localPos = pad.CFrame:PointToObjectSpace(root.Position)
			local half = pad.Size / 2
			local onFootprint = math.abs(localPos.X) <= half.X and math.abs(localPos.Z) <= half.Z
			local heightAboveTop = localPos.Y - half.Y
			if onFootprint and heightAboveTop >= -half.Y - 1 and heightAboveTop <= standHeight then
				lastBoostAt = clock
				jumpCutUntil = 0
				local speed = numberAttribute(pad, "BoostSpeed", (MovementConfig :: any).BoostPadDefaultSpeed or 88)
				local dur = numberAttribute(pad, "BoostDuration", (MovementConfig :: any).BoostPadDurationSeconds or 0.72)

				-- Directed BoostPad: launch along player velocity -> else MoveDirection -> else pad LookVector,
				-- then project onto the pad's surface slope so uphill ramp pads launch cleanly up the ramp!
				local velFlat = flat(root.AssemblyLinearVelocity)
				local moveFlat = flat(humanoid.MoveDirection)
				local padFlat = flat(pad.CFrame.LookVector)
				local baseDir: Vector3
				if velFlat.Magnitude > 4 then
					baseDir = velFlat.Unit
				elseif moveFlat.Magnitude > 0.1 then
					baseDir = moveFlat.Unit
				elseif padFlat.Magnitude > 0.05 then
					baseDir = padFlat.Unit
				else
					baseDir = Vector3.new(0, 0, -1)
				end
				local padUp = pad.CFrame.UpVector
				local slopeDir = baseDir - baseDir:Dot(padUp) * padUp
				local dir = if slopeDir.Magnitude > 0.05 then slopeDir.Unit else baseDir

				boostVelocity = dir * speed
				boostHoldUntil = clock + dur
				boostTaperUntil = clock + dur + BOOST_TAPER_SECONDS
				root.AssemblyLinearVelocity = Vector3.new(
					dir.X * speed,
					math.max(root.AssemblyLinearVelocity.Y, dir.Y * speed + 3),
					dir.Z * speed
				)
				emitMovementEvent("BoostPad", {
					Position = pad.Position,
					Speed = speed,
					Direction = dir,
				})
				return
			end
		end
	end
end

local function ensureLoopForce(root: BasePart): VectorForce
	local att = loopAttachment
	local vf = loopForce
	if att == nil or vf == nil or att.Parent ~= root then
		if att ~= nil then
			att:Destroy()
		end
		att = Instance.new("Attachment")
		att.Name = "LoopAdhesionAttachment"
		att.Parent = root
		vf = Instance.new("VectorForce")
		vf.Name = "LoopAdhesionForce"
		vf.Attachment0 = att
		vf.RelativeTo = Enum.ActuatorRelativeTo.World
		vf.ApplyAtCenterOfMass = true
		vf.Enabled = false
		vf.Parent = att
		loopAttachment = att
		loopForce = vf
	end
	return vf :: VectorForce
end

local function exitPhysicsLoop(humanoid: Humanoid, root: BasePart, reason: string)
	looping = false
	activeLoopModel = nil
	loopProgress = -1
	lastLoopAt = os.clock()
	if loopForce ~= nil then
		loopForce.Enabled = false
	end
	humanoid.PlatformStand = false
	local exitVel = loopTangent * loopSpeed
	local flatDir = flat(loopTangent)
	local uprightLook = if flatDir.Magnitude > 0.05 then flatDir.Unit else flat(loopEntryForward)
	if uprightLook.Magnitude < 0.05 then
		uprightLook = Vector3.new(0, 0, -1)
	else
		uprightLook = uprightLook.Unit
	end

	root.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 0.4, 0), root.Position + Vector3.new(0, 0.4, 0) + uprightLook)
	root.AssemblyAngularVelocity = Vector3.zero

	if reason == "Stall" then
		-- Natural gravity fall-off when player lost too much speed upside-down
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
		root.AssemblyLinearVelocity = Vector3.new(exitVel.X * 0.7, math.min(exitVel.Y, -4), exitVel.Z * 0.7)
	else
		-- Clean momentum carry-through on natural track exit
		local carrySpeed = math.max(loopSpeed, 42)
		if loopSpeed >= 46 and loopAngleAccum > math.pi * 0.85 then
			boostVelocity = uprightLook * math.min(carrySpeed, 86)
			boostHoldUntil = os.clock() + 0.35
			boostTaperUntil = boostHoldUntil + BOOST_TAPER_SECONDS
			root.AssemblyLinearVelocity = uprightLook * math.min(carrySpeed, 86)
		else
			root.AssemblyLinearVelocity = exitVel
		end
	end

	emitMovementEvent("LoopExit", {
		Position = root.Position,
		Speed = loopSpeed,
		Direction = uprightLook,
		Reason = reason,
	})
end

local function isValidLoopRoadPart(inst: Instance, onlyArch: boolean): boolean
	if not inst:IsA("BasePart") or not inst.CanCollide then
		return false
	end
	if inst.Name == "Buttress" then
		return false
	end
	if onlyArch then
		return string.sub(inst.Name, 1, 5) == "Arch_"
	end
	return string.sub(inst.Name, 1, 5) == "Arch_" or inst.Name == "EntryA" or inst.Name == "EntryB"
end

local function findOwningLoopModel(loopsFolder: Instance, part: Instance): Model?
	local cur: Instance? = part
	while cur ~= nil and cur ~= loopsFolder do
		if cur:IsA("Model") and cur.Parent == loopsFolder then
			return cur
		end
		cur = cur.Parent
	end
	return nil
end

local function probeLoopSurface(
	loopsFolder: Instance,
	root: BasePart,
	normalHint: Vector3,
	fwdHint: Vector3,
	riderH: number,
	onlyArch: boolean
): RaycastResult?
	loopRayParams.FilterDescendantsInstances = { loopsFolder }
	-- Primary probe directly toward current loop floor along -normalHint
	local downHit = workspace:Raycast(root.Position + normalHint * 0.8, -normalHint * (riderH + 4.4), loopRayParams)
	if downHit ~= nil and isValidLoopRoadPart(downHit.Instance, onlyArch) then
		return downHit
	end
	-- Secondary lookahead probe slightly ahead along movement tangent (bridges segment seams cleanly)
	local aheadOrigin = root.Position + fwdHint * 2.4 + normalHint * 1.0
	local aheadDir = (-normalHint * 0.80 + fwdHint * 0.20).Unit
	local aheadHit = workspace:Raycast(aheadOrigin, aheadDir * (riderH + 5.2), loopRayParams)
	if aheadHit ~= nil and isValidLoopRoadPart(aheadHit.Instance, onlyArch) then
		return aheadHit
	end
	-- Tertiary curved-ahead probe when already riding the arch
	if not onlyArch then
		local curveOrigin = root.Position + fwdHint * 4.2 + normalHint * 1.6
		local curveDir = (-normalHint * 0.68 + fwdHint * 0.32).Unit
		local curveHit = workspace:Raycast(curveOrigin, curveDir * (riderH + 6.0), loopRayParams)
		if curveHit ~= nil and isValidLoopRoadPart(curveHit.Instance, false) then
			return curveHit
		end
	end
	return nil
end

local function computeLocalHelixTangent(theta: number, R: number, S: number, dir: number): Vector3
	local t = Vector3.new(S / (2 * math.pi), R * math.sin(theta), -R * math.cos(theta))
	return t.Unit * dir
end

local function updatePhysicsLoop(humanoid: Humanoid, root: BasePart, dt: number)
	local folder = workspace:FindFirstChild((GameConfigs.World :: any).Loops or "Loops")
	if folder == nil then
		if looping then
			exitPhysicsLoop(humanoid, root, "NoFolder")
		end
		return
	end

	local clock = os.clock()
	local riderH = humanoid.HipHeight + root.Size.Y * 0.5 + 0.12

	if not looping then
		if clock - lastLoopAt < LOOP_COOLDOWN_SECONDS then
			return
		end
		-- Check real speed (including active boost momentum & sprint WalkSpeed build-up)
		local vel = root.AssemblyLinearVelocity
		local effSpeed = vel.Magnitude
		if boostVelocity ~= nil and clock < boostTaperUntil then
			effSpeed = math.max(effSpeed, boostVelocity.Magnitude)
		end
		if effSpeed < LOOP_ENTER_MIN_SPEED then
			return
		end

		local fwd = flat(if vel.Magnitude > 4 then vel else root.CFrame.LookVector)
		if fwd.Magnitude < 0.05 then
			return
		end
		fwd = fwd.Unit

		-- Only engage on actual curved Arch_* track segments so flat ground/buttresses never trigger
		local hit = probeLoopSurface(folder, root, Vector3.yAxis, fwd, riderH, true)
		if hit == nil then
			return
		end

		local loopModel = findOwningLoopModel(folder, hit.Instance)
		if loopModel == nil or loopModel.PrimaryPart == nil then
			return
		end

		local baseCF = loopModel.PrimaryPart.CFrame
		local R = numberAttribute(loopModel, "Radius", 30)
		local S = numberAttribute(loopModel, "LateralShift", 18)

		local fwdDot = fwd:Dot(baseCF.LookVector)
		if math.abs(fwdDot) < 0.45 then
			return
		end
		local dir = if fwdDot >= 0 then 1 else -1

		local lp = baseCF:PointToObjectSpace(root.Position)
		local rawTheta = math.atan2(-lp.Z, R - lp.Y)
		if rawTheta < 0 then
			rawTheta += 2 * math.pi
		end
		if dir == 1 and rawTheta > math.pi * 1.5 then
			rawTheta -= 2 * math.pi
		elseif dir == -1 and rawTheta < math.pi * 0.5 then
			rawTheta += 2 * math.pi
		end
		-- Only start the ride at the loop's foot, never on the outside or the top of the arch.
		if
			(dir == 1 and math.abs(rawTheta) > LOOP_ENTRY_WINDOW)
			or (dir == -1 and math.abs(rawTheta - 2 * math.pi) > LOOP_ENTRY_WINDOW)
		then
			return
		end

		local worldHelixTan = baseCF:VectorToWorldSpace(computeLocalHelixTangent(math.clamp(rawTheta, 0, 2 * math.pi), R, S, dir))
		local tan = worldHelixTan - worldHelixTan:Dot(hit.Normal) * hit.Normal
		if tan.Magnitude < 0.05 then
			tan = fwd - fwd:Dot(hit.Normal) * hit.Normal
		end
		if tan.Magnitude < 0.05 then
			return
		end

		looping = true
		activeLoopModel = loopModel
		loopBaseCF = baseCF
		loopRadius = R
		loopLateralShift = S
		loopDir = dir
		loopTheta = rawTheta
		loopStartTheta = rawTheta
		loopEntryForward = (baseCF.LookVector * dir).Unit
		loopNormal = hit.Normal.Unit
		loopTangent = tan.Unit
		loopSpeed = math.clamp(effSpeed, LOOP_ENTER_MIN_SPEED, 115)
		loopAngleAccum = 0
		loopProgress = 0
		loopLostSurfaceAt = 0
		peakFallSpeed = 0
		boostVelocity = nil
		boostHoldUntil = 0
		boostTaperUntil = 0
		humanoid.PlatformStand = true
		emitMovementEvent("LoopEnter", {
			Position = root.Position,
			Speed = loopSpeed,
			LoopName = loopModel.Name,
		})
		return
	end

	-- Active free-physics helical loop surface-adhesion step!
	local hit = probeLoopSurface(folder, root, loopNormal, loopTangent, riderH, false)
	if hit == nil then
		if loopLostSurfaceAt == 0 then
			loopLostSurfaceAt = clock
		elseif clock - loopLostSurfaceAt > 0.16 then
			exitPhysicsLoop(humanoid, root, "LeftSurface")
			return
		end
	else
		loopLostSurfaceAt = 0
		local prevNormal = loopNormal
		local targetNormal = hit.Normal.Unit
		-- Reject impossible > 85° opposite-side snaps (e.g., hitting the underside from outside)
		if prevNormal:Dot(targetNormal) > 0.15 then
			loopNormal = prevNormal:Lerp(targetNormal, expAlpha(28, dt)).Unit
		end
	end

	-- Track continuous helical loop angle from real world position
	local lp = loopBaseCF:PointToObjectSpace(root.Position)
	local rawTheta = math.atan2(-lp.Z, loopRadius - lp.Y)
	if rawTheta < 0 then
		rawTheta += 2 * math.pi
	end
	local dTheta = ((rawTheta - loopTheta + math.pi) % (2 * math.pi)) - math.pi
	dTheta = math.clamp(dTheta, -0.8, 0.8)
	loopTheta += dTheta
	loopAngleAccum = math.abs(loopTheta - loopStartTheta)
	loopProgress = math.clamp(loopAngleAccum / (2 * math.pi), 0, 1)

	-- Seamless exit once the full 360° helical loop reaches the exit ramp!
	local reachedExitRamp = hit ~= nil and (hit.Instance.Name == "EntryA" or hit.Instance.Name == "EntryB")
	local reachedEndAngle = (loopDir == 1 and loopTheta >= 2 * math.pi - 0.08) or (loopDir == -1 and loopTheta <= 0.08)
	if loopAngleAccum > math.pi * 1.68 and (reachedExitRamp or reachedEndAngle) then
		exitPhysicsLoop(humanoid, root, "Completed")
		return
	end

	-- Camera-relative / keyboard / thumbstick FREE throttle & brake (W stays accelerate even upside down!)
	local moveDir = humanoid.MoveDirection
	local cam = workspace.CurrentCamera
	local camFwd = if cam ~= nil then flat(cam.CFrame.LookVector) else loopEntryForward
	if camFwd.Magnitude > 0.05 then
		camFwd = camFwd.Unit
	else
		camFwd = loopEntryForward
	end
	local camRight = camFwd:Cross(Vector3.yAxis)
	if camRight.Magnitude > 0.05 then
		camRight = camRight.Unit
	else
		camRight = loopBaseCF.RightVector
	end

	local forwardInput = 0
	if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
		forwardInput = 1
	elseif UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then
		forwardInput = -1
	elseif moveDir.Magnitude > 0.1 then
		local camDot = moveDir:Dot(camFwd)
		local entryDot = moveDir:Dot(loopEntryForward)
		if camDot > 0.25 or entryDot > 0.35 then
			forwardInput = math.max(camDot, entryDot)
		elseif camDot < -0.25 then
			forwardInput = camDot
		end
	end
	local strafeInput = if moveDir.Magnitude > 0.1 then math.clamp(moveDir:Dot(camRight), -1, 1) else 0

	if forwardInput > 0.25 then
		local maxDrive = if isSuper() then 98 else 78
		if loopSpeed < maxDrive then
			loopSpeed = math.min(maxDrive, loopSpeed + 64 * dt)
		end
	elseif forwardInput < -0.25 then
		-- Active player braking!
		loopSpeed = math.max(0, loopSpeed - 62 * dt)
	else
		-- Natural rolling/aerodynamic drag when coasting without pressing W
		loopSpeed = math.max(0, loopSpeed - 12 * dt)
	end

	-- Exact helical roadway direction + gentle lateral banking guide so LateralShift = 18 tracks naturally
	local thetaClamped = math.clamp(loopTheta, 0, 2 * math.pi)
	local worldHelixTan = loopBaseCF:VectorToWorldSpace(
		computeLocalHelixTangent(thetaClamped, loopRadius, loopLateralShift, loopDir)
	)
	local centerX = -loopLateralShift * 0.5 + loopLateralShift * (thetaClamped / (2 * math.pi))
	local latErr = lp.X - centerX
	local latAxis = loopBaseCF.RightVector
	local centerPull = -latAxis * math.clamp(latErr * 0.16, -0.48, 0.48)
	local userStrafe = latAxis * (strafeInput * 0.14 * loopDir)
	local steerVec = worldHelixTan + centerPull + userStrafe
	local steerTan = steerVec - steerVec:Dot(loopNormal) * loopNormal
	if steerTan.Magnitude > 0.02 then
		loopTangent = loopTangent:Lerp(steerTan.Unit, expAlpha(16, dt))
		local proj = loopTangent - loopTangent:Dot(loopNormal) * loopNormal
		if proj.Magnitude > 0.02 then
			loopTangent = proj.Unit
		end
	end

	-- Natural gravity component along the loop tangent (slows down going UP, speeds up coming DOWN!)
	local gravVec = Vector3.new(0, -workspace.Gravity * 0.24, 0)
	local gravAlongTan = gravVec:Dot(loopTangent)
	loopSpeed = math.clamp(loopSpeed + gravAlongTan * dt, 0, 125)

	-- Natural stall if speed drops below minimum while climbing/inverted on the loop!
	if loopNormal.Y < 0.25 and loopSpeed < LOOP_STALL_MIN_SPEED then
		exitPhysicsLoop(humanoid, root, "Stall")
		return
	end
	-- Clean exit if player braked to a slow crawl near the flat bottom
	if loopNormal.Y > 0.88 and loopSpeed < 18 then
		exitPhysicsLoop(humanoid, root, "SlowExit")
		return
	end

	-- Apply real centripetal + gravity-cancelling VectorForce adhesion
	local mass = root.AssemblyMass
	local vf = ensureLoopForce(root)
	local antiGravity = Vector3.new(0, mass * workspace.Gravity, 0)
	local centripetal = -loopNormal * mass * (24 + (loopSpeed * loopSpeed) / 28)
	vf.Force = antiGravity + centripetal
	vf.Enabled = true

	-- Drive tangential velocity + smoothly maintain surface clearance & soft lateral road boundary
	local desiredVel = loopTangent * loopSpeed
	local targetPos = root.Position
	if hit ~= nil then
		local desiredHeight = hit.Position + loopNormal * riderH
		local normalErr = (desiredHeight - root.Position):Dot(loopNormal)
		targetPos = root.Position + loopNormal * (normalErr * expAlpha(32, dt))
	end
	if math.abs(latErr) > 4.8 then
		local excess = latErr - math.sign(latErr) * 4.8
		targetPos -= latAxis * (excess * expAlpha(14, dt))
	end
	local right = loopTangent:Cross(loopNormal)
	if right.Magnitude > 0.01 then
		right = right.Unit
		local orthoTan = loopNormal:Cross(right).Unit
		local targetCF = CFrame.fromMatrix(targetPos, right, loopNormal, -orthoTan)
		local blended = root.CFrame:Lerp(targetCF, expAlpha(24, dt))
		root.CFrame = blended.Rotation + targetPos
	end
	root.AssemblyLinearVelocity = desiredVel
	root.AssemblyAngularVelocity = Vector3.zero
end

local function updateForcedVelocity(humanoid: Humanoid, root: BasePart, dt: number)
	local clock = os.clock()
	local boost = boostVelocity
	if boost ~= nil then
		if clock < boostHoldUntil then
			-- Active full boost burst with subtle player steering
			local horiz = flat(boost)
			local moveDir = flat(humanoid.MoveDirection)
			if moveDir.Magnitude > 0.1 and horiz.Magnitude > 1 then
				local blendedDir = (horiz.Unit + moveDir.Unit * 0.7).Unit
				horiz = blendedDir * horiz.Magnitude
			end
			root.AssemblyLinearVelocity = Vector3.new(horiz.X, math.max(root.AssemblyLinearVelocity.Y, boost.Y), horiz.Z)
		elseif clock < boostTaperUntil then
			-- Smooth cosine-eased velocity taper back to run speed (no jarring snap!)
			local taperAlpha = math.clamp((clock - boostHoldUntil) / math.max(0.05, boostTaperUntil - boostHoldUntil), 0, 1)
			local keep = 0.5 * (1 + math.cos(taperAlpha * math.pi)) -- 1 -> 0 smoothly
			local horizBoost = flat(boost)
			local moveDir = flat(humanoid.MoveDirection)
			local desiredRun = if moveDir.Magnitude > 0.1 then moveDir.Unit * smoothedWalkSpeed else Vector3.zero
			local blended = desiredRun:Lerp(horizBoost, keep)
			root.AssemblyLinearVelocity = Vector3.new(blended.X, root.AssemblyLinearVelocity.Y, blended.Z)
		else
			boostVelocity = nil
		end
	end

	local knock = knockbackVelocity
	if knock ~= nil then
		if clock < knockbackUntil then
			root.AssemblyLinearVelocity = Vector3.new(knock.X, root.AssemblyLinearVelocity.Y, knock.Z)
		else
			knockbackVelocity = nil
		end
	end

	local dash = dashVelocity
	if dash ~= nil then
		local target = dashTarget
		if target ~= nil and target.Parent ~= nil then
			local targetPos = target.Position + Vector3.new(0, 0.85, 0)
			local prevPos = homingPrevPos or root.Position
			local sweptDist = closestPointDistToSegment(targetPos, prevPos, root.Position)
			homingPrevPos = root.Position

			local offset = targetPos - root.Position
			local dist = offset.Magnitude

			-- Crisp Sonic Homing Attack impact BEFORE penetrating/colliding into the Killer model!
			if sweptDist <= HOMING_IMPACT_DISTANCE or dist <= HOMING_IMPACT_DISTANCE then
				dashVelocity = nil
				dashTarget = nil
				homingPrevPos = nil
				Remotes.Events.SuperAbility:FireServer("HomingStrike")

				-- Clean upward-and-back aerial rebound bounce so the Super never sticks inside the Killer!
				local awayFlat = flat(root.Position - targetPos)
				local awayDir = if awayFlat.Magnitude > 0.05 then awayFlat.Unit else -flat(root.CFrame.LookVector)
				awayDir = if awayDir.Magnitude > 0.01 then awayDir.Unit else Vector3.new(0, 0, 1)
				humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
				root.AssemblyLinearVelocity = awayDir * HOMING_REBOUND_BACK + Vector3.new(0, HOMING_REBOUND_UP, 0)
				root.AssemblyAngularVelocity = Vector3.zero
				task.delay(0.32, function()
					if dashTarget == nil then
						clearHomingNoCollide()
					end
				end)
				return
			end

			if clock >= dashUntil then
				dashVelocity = nil
				dashTarget = nil
				homingPrevPos = nil
				if dist <= SuperConfig.HomingStrikeHitRange then
					Remotes.Events.SuperAbility:FireServer("HomingStrike")
					local awayFlat = flat(root.Position - targetPos)
					local awayDir = if awayFlat.Magnitude > 0.05 then awayFlat.Unit else Vector3.new(0, 0, 1)
					root.AssemblyLinearVelocity = awayDir * HOMING_REBOUND_BACK + Vector3.new(0, HOMING_REBOUND_UP, 0)
				else
					local carryDir = if dist > 0.05 then offset.Unit else root.CFrame.LookVector
					root.AssemblyLinearVelocity = carryDir * 38 + Vector3.new(0, 14, 0)
				end
				task.delay(0.3, function()
					if dashTarget == nil then
						clearHomingNoCollide()
					end
				end)
				return
			end

			-- Keep Humanoid airborne so floor friction NEVER brakes Homing Attack from range!
			if humanoid.FloorMaterial ~= Enum.Material.Air then
				humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
			end

			local dir = offset.Unit
			-- Wall safety check (excludes both Super and Target models!)
			local exclude: { Instance } = {}
			if player.Character ~= nil then
				table.insert(exclude, player.Character)
			end
			if target.Parent ~= nil then
				table.insert(exclude, target.Parent)
			end
			homingWallParams.FilterDescendantsInstances = exclude
			local checkLen = math.min(math.max(1, dist - 2.2), math.max(3.5, HOMING_DASH_SPEED * dt + 1.5))
			local wallHit = workspace:Raycast(root.Position, dir * checkLen, homingWallParams)
			if wallHit ~= nil and wallHit.Instance.CanCollide then
				dashVelocity = nil
				dashTarget = nil
				homingPrevPos = nil
				clearHomingNoCollide()
				root.AssemblyLinearVelocity = Vector3.new(0, 18, 0)
				return
			end

			root.CFrame = CFrame.lookAt(root.Position, targetPos)
			root.AssemblyLinearVelocity = dir * HOMING_DASH_SPEED
			root.AssemblyAngularVelocity = Vector3.zero
		elseif clock < dashUntil then
			root.AssemblyLinearVelocity = Vector3.new(dash.X, root.AssemblyLinearVelocity.Y * 0.2, dash.Z)
		else
			dashVelocity = nil
			dashTarget = nil
			homingPrevPos = nil
			clearHomingNoCollide()
		end
	end
end

local flightRayParams = RaycastParams.new()
flightRayParams.FilterType = Enum.RaycastFilterType.Exclude
local flightRayCharacter: Instance? = nil -- the own character flightRayParams was set up for

-- Root height above the first surface below that is not part of a player character (the
-- server measures it the same way), or nil when nothing is found within `range` studs.
-- Characters the ray hits are added to the filter, which resets when the own character changes.
local function flightAltitude(root: BasePart, range: number): number?
	local character = root.Parent
	if character ~= flightRayCharacter then
		flightRayCharacter = character
		flightRayParams.FilterDescendantsInstances = if character ~= nil then { character } else {}
	end
	local origin = root.Position
	local direction = Vector3.new(0, -range, 0)
	for _ = 0, FLIGHT_RAY_MAX_SKIPS do
		local hit = workspace:Raycast(origin, direction, flightRayParams)
		if hit == nil then
			return nil
		end
		-- Characters are direct children of Workspace.
		local top: Instance = hit.Instance
		local parent = top.Parent
		while parent ~= nil and parent ~= workspace do
			top = parent
			parent = top.Parent
		end
		if top:IsA("Model") and Players:GetPlayerFromCharacter(top) ~= nil then
			flightRayParams:AddToFilter(top)
		else
			return origin.Y - hit.Position.Y
		end
	end
	return nil
end

local function isSuperFlightInputHeld(): boolean
	return hoverHeld
		or touchHoverHeld
		or UserInputService:IsKeyDown(Enum.KeyCode.Space)
		or UserInputService:IsKeyDown(Enum.KeyCode.ButtonA)
end

local function flightLockedOut(now: number): boolean
	return numberAttribute(player, "SuperFlightLockedUntil", 0) > now or numberAttribute(player, "FlightLockedUntil", 0) > now
end

local function updateHover(humanoid: Humanoid, root: BasePart, dt: number)
	local now = serverNow()
	local levitating = numberAttribute(player, "LevitateUntil", 0) > now
	local homingActive = dashTarget ~= nil and dashVelocity ~= nil
	local grounded = humanoid.FloorMaterial ~= Enum.Material.Air
	local profile = if canAct() then FlightRules.ForPlayer(player, now) else nil
	flightProfile = profile

	-- Flight energy (FlightRules profile). A new profile starts with a full meter; an ability
	-- window's meter is its time left. The Super's server SuperFlightEnergy can only lower
	-- the local value, and SuperFlightLockedUntil / FlightLockedUntil (killer hit, server
	-- snap-down) block flight. Taking off from the ground needs SuperFlightMinStartEnergy.
	local holdingFlight = false
	if profile ~= nil then
		if profile.Key ~= flightProfileKey then
			flightProfileKey = profile.Key
			flightEnergy = profile.EnergySeconds
			flightRefillAt = 0
		end
		if not profile.Refills then
			flightEnergy = math.max(0, numberAttribute(player, "FlightUntil", 0) - now)
		elseif profile.Kind == "Super" then
			local serverEnergy = numberAttribute(player, "SuperFlightEnergy", profile.EnergySeconds)
			flightEnergy = math.min(flightEnergy, serverEnergy + FLIGHT_SERVER_ENERGY_SLACK)
		end
		local minStart = if profile.Refills then MovementConfig.SuperFlightMinStartEnergy else 0
		local hasEnergy = flightEnergy > 0 and not (grounded and flightEnergy < minStart)
		holdingFlight = isSuperFlightInputHeld() and not homingActive and hasEnergy and not flightLockedOut(now)
	else
		flightProfileKey = ""
		flightEnergy = MovementConfig.SuperFlightEnergySeconds
		flightRefillAt = 0
	end
	airSpeedMultiplier = if holdingFlight and not grounded and profile ~= nil then profile.AirSpeedMultiplier else 1
	local thrusting = false -- flight lift applied in the air this frame (drains energy)
	local wantForce = homingActive or holdingFlight or (levitating and not grounded)

	if wantForce then
		local attachment = hoverAttachment
		local force = hoverForce
		if attachment == nil or force == nil or attachment.Parent ~= root then
			if attachment ~= nil then
				attachment:Destroy()
			end
			attachment = Instance.new("Attachment")
			attachment.Name = "HoverAttachment"
			attachment.Parent = root
			force = Instance.new("VectorForce")
			force.Name = "HoverForce"
			force.Attachment0 = attachment
			force.RelativeTo = Enum.ActuatorRelativeTo.World
			force.ApplyAtCenterOfMass = true
			force.Parent = attachment
			hoverAttachment = attachment
			hoverForce = force
		end

		if force ~= nil then
			if homingActive then
				-- Full gravity cancellation during Homing Strike so the dash flies laser-straight without floor drag!
				force.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity, 0)
				force.Enabled = true
			elseif holdingFlight then
				local vel = root.AssemblyLinearVelocity
				if grounded then
					-- Liftoff: cancel gravity and leave the ground with a small upward push.
					force.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity, 0)
					force.Enabled = true
					humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
					root.AssemblyLinearVelocity = Vector3.new(vel.X, math.max(vel.Y, 18), vel.Z)
				else
					local maxAlt = if profile ~= nil then profile.MaxAltitude else MovementConfig.SuperFlightMaxAltitude
					-- No ground in reach counts as being at the cap: hold height, never climb.
					local altitude = flightAltitude(root, maxAlt + FLIGHT_GROUND_PROBE_EXTRA) or maxAlt
					local gap = maxAlt - altitude
					if gap < -FLIGHT_CAP_SETTLE_STUDS then
						-- Well above the cap (e.g. after leaving a high deck): no lift, drop back to it.
						force.Enabled = false
					else
						-- Cancel gravity and ease the vertical speed toward a climb below the cap,
						-- or toward a slow settle just above it.
						force.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity, 0)
						force.Enabled = true
						thrusting = true
						local climbSpeed = if profile ~= nil then profile.ClimbSpeed else MovementConfig.SuperFlightClimbSpeed
						local targetVY = if gap > 0
							then climbSpeed * math.clamp(gap / 8, 0.25, 1)
							else climbSpeed * gap / 8
						local newY = vel.Y + (targetVY - vel.Y) * expAlpha(MovementConfig.SuperFlightAccelRate, dt)
						root.AssemblyLinearVelocity = Vector3.new(vel.X, newY, vel.Z)
					end
				end
				jumpCutUntil = 0
			else
				-- Normal TwinTail / Psychic Levitate ability glide
				force.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * 0.90, 0)
				force.Enabled = true
			end
		end
	else
		local force = hoverForce
		if force ~= nil then
			force.Enabled = false
		end
	end

	-- Energy drains only while lift is applied in the air. It refills on the ground once
	-- the flyer has stood there for SuperFlightRefillDelaySeconds.
	if profile ~= nil and profile.Refills then
		local clock = os.clock()
		if not grounded then
			flightRefillAt = clock + MovementConfig.SuperFlightRefillDelaySeconds
			if thrusting then
				flightEnergy = math.max(0, flightEnergy - dt)
			end
		elseif clock >= flightRefillAt then
			flightEnergy = math.min(profile.EnergySeconds, flightEnergy + MovementConfig.SuperFlightRefillPerSecond * dt)
		end
	end
end

--------------------------------------------------------------------------------
-- Super abilities
--------------------------------------------------------------------------------

local function tryAbility(ability: SuperAbility)
	if not isSuper() then
		return
	end
	local clock = os.clock()
	if clock < (superCooldowns[ability] or 0) then
		return
	end
	local _, humanoid, root = getCharacterParts()
	if root == nil then
		return
	end

	if ability == "HomingStrike" then
		local killerRoot = findKillerRoot()
		if killerRoot == nil or (killerRoot.Position - root.Position).Magnitude > SuperConfig.HomingStrikeRange then
			return
		end
		superCooldowns[ability] = clock + SuperConfig.HomingStrikeCooldownSeconds
		-- Lift cleanly off ground & disable collision with Killer so Homing Attack never drags or crashes into the model!
		local char, hum = getCharacterParts()
		if hum ~= nil and hum.FloorMaterial ~= Enum.Material.Air then
			hum:ChangeState(Enum.HumanoidStateType.Freefall)
			root.CFrame = root.CFrame + Vector3.new(0, 1.35, 0)
		end
		if char ~= nil then
			local targetModel = if killerRoot.Parent ~= nil and killerRoot.Parent:IsA("Model")
				then killerRoot.Parent :: Model
				else nil
			applyHomingNoCollide(char, targetModel)
		end
		dashTarget = killerRoot
		dashVelocity = Vector3.zero
		homingPrevPos = root.Position
		dashUntil = clock + HOMING_DASH_MAX_SECONDS
		emitMovementEvent("HomingStrike", { Position = root.Position })
	elseif ability == "ChaosBurst" then
		-- [Q] slot: the form's signature / copied move if it has one (the server answers
		-- with the cooldown), otherwise Chaos Burst. The server makes the final call.
		if SuperMoves.ForPlayer(player, "Q") ~= nil then
			if clock < (abilityCooldowns["Super_Q"] or 0) then
				return
			end
			abilityCooldowns["Super_Q"] = clock + 0.4 -- until the server's answer arrives
		else
			superCooldowns[ability] = clock + SuperConfig.ChaosBurstCooldownSeconds
		end
		Remotes.Events.SuperAbility:FireServer("SuperQ")
	elseif ability == "AuraDash" then
		-- Ground only (the server checks it too); no cooldown is spent in the air.
		if humanoid == nil or humanoid.FloorMaterial == Enum.Material.Air then
			return
		end
		superCooldowns[ability] = clock + SuperConfig.AuraDashCooldownSeconds
		local direction = flat(root.CFrame.LookVector)
		direction = if direction.Magnitude > 0.01 then direction.Unit else Vector3.new(0, 0, -1)
		dashTarget = nil
		dashVelocity = direction * AURA_DASH_SPEED
		dashUntil = clock + AURA_DASH_SECONDS
		emitMovementEvent("AuraDash", { Position = root.Position, Direction = direction })
		Remotes.Events.SuperAbility:FireServer("AuraDash")
	end
end

--------------------------------------------------------------------------------
-- Public API
--------------------------------------------------------------------------------

function MovementController.OnMovementEvent(callback: MovementEventCallback): () -> ()
	table.insert(movementListeners, callback)
	local disconnected = false
	return function()
		if disconnected then
			return
		end
		disconnected = true
		local idx = table.find(movementListeners, callback)
		if idx ~= nil then
			table.remove(movementListeners, idx)
		end
	end
end

function MovementController.GetStamina(): (number, number)
	return stamina, MovementConfig.StaminaMax
end

function MovementController.IsExhausted(): boolean
	return os.clock() < exhaustedUntil
end

function MovementController.IsSprinting(): boolean
	return sprinting
end

function MovementController.IsVaulting(): boolean
	return vaulting
end

function MovementController.IsLooping(): boolean
	return looping
end

function MovementController.GetLoopProgress(): number
	return loopProgress
end

function MovementController.IsBoosting(): boolean
	return (boostVelocity ~= nil and os.clock() < boostTaperUntil) or player:GetAttribute("RingBoostActive") == true
end

function MovementController.IsRingBoosting(): boolean
	return player:GetAttribute("RingBoostActive") == true
end

function MovementController.IsHomingDashing(): boolean
	return dashTarget ~= nil and dashVelocity ~= nil
end

-- True on touch devices (PreferredInput), where the passives get on-screen buttons.
function MovementController.UsesTouch(): boolean
	if player:GetAttribute("ForceTouchUI") == true then
		return true
	end
	local ok, preferred = pcall(function()
		return (UserInputService :: any).PreferredInput
	end)
	if ok and preferred ~= nil then
		return preferred == (Enum :: any).PreferredInput.Touch
	end
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

-- Touch "BOOST" button: Ring Boost while held (Modern Speedster).
function MovementController.SetTouchRingBoost(held: boolean)
	if held then
		if player:GetAttribute("HeroId") == "ModernSpeedster" and not ringBoostKeyHeld then
			ringBoostKeyHeld = true
			Remotes.Events.PassiveAction:FireServer("RingBoostStart")
		end
	elseif ringBoostKeyHeld then
		ringBoostKeyHeld = false
		Remotes.Events.PassiveAction:FireServer("RingBoostStop")
	end
end

function MovementController.TriggerPassiveSpinJump(): boolean
	local _, humanoid, root = getCharacterParts()
	if humanoid == nil or root == nil or not canAct() then
		return false
	end
	if humanoid.FloorMaterial == Enum.Material.Air and (os.clock() - lastGroundedAt) > 0.22 then
		return false
	end
	return trySpinJump(humanoid, root)
end

function MovementController.GetHorizontalSpeed(): number
	return smoothedHorizSpeed
end

function MovementController.GetTurnRate(): number
	return smoothedTurnRate
end

function MovementController.GetSlopeBonus(): number
	return smoothedSlopeBonus
end

-- True while the Super holds flight in the air with energy left and flight not locked.
function MovementController.IsHovering(): boolean
	if not isSuper() then
		return false
	end
	return MovementController.IsFlying()
end

-- True while any flyer (FlightRules) holds flight in the air with energy left.
function MovementController.IsFlying(): boolean
	if flightProfile == nil or not isSuperFlightInputHeld() or flightEnergy <= 0 then
		return false
	end
	if flightLockedOut(serverNow()) then
		return false
	end
	local _, humanoid = getCharacterParts()
	return humanoid ~= nil and humanoid.FloorMaterial == Enum.Material.Air
end

-- Predicted Super flight energy and the full meter, both in seconds of thrust.
function MovementController.GetSuperFlightEnergy(): (number, number)
	local profile = flightProfile
	return flightEnergy, if profile ~= nil then profile.EnergySeconds else MovementConfig.SuperFlightEnergySeconds
end

-- The current flight profile kind ("Super", "Killer", "Ability") or nil, with the predicted
-- meter and its full size in seconds.
function MovementController.GetFlightState(): (string?, number, number)
	local profile = flightProfile
	if profile == nil then
		return nil, 0, 1
	end
	return profile.Kind, flightEnergy, math.max(profile.EnergySeconds, 0.1)
end

function MovementController.SetTouchSprint(held: boolean)
	touchSprintHeld = held
end

function MovementController.SetTouchHover(held: boolean)
	touchHoverHeld = held
end

function MovementController.TriggerVault(): boolean
	local _, humanoid, root = getCharacterParts()
	if humanoid == nil or root == nil then
		return false
	end
	if not isSurvivorRole() then
		return false -- Killers jump the walls; there is no Killer vault
	end
	if vaulting or isSuper() or not canAct() or humanoid.FloorMaterial == Enum.Material.Air then
		return false
	end
	local barrier, closest = findVaultTarget(root)
	if barrier == nil or closest == nil then
		return false
	end
	vault(root, barrier, closest)
	return true
end


function MovementController.GetVaultDuration(): number
	return vaultDuration
end

function MovementController.TriggerHeroAbility(slot: GameConfigs.HeroAbilitySlot)
	if player:GetAttribute("InMatch") ~= true or not isSurvivorRole() or not canAct() then
		return
	end
	if slot == "C" then
		if player:GetAttribute("AwakenReady") == true then
			Remotes.Events.HeroAbility:FireServer("C")
			return
		end
		if isSuper() and MovementController.GetAbilityCooldownRemaining("Hero_C") <= 0 then
			Remotes.Events.HeroAbility:FireServer("C")
		end
		return
	end
	if isSuper() then
		return
	end
	if MovementController.GetAbilityCooldownRemaining(`Hero_{slot}`) > 0 then
		return
	end
	Remotes.Events.HeroAbility:FireServer(slot)
end

function MovementController.TriggerClassAbility()
	MovementController.TriggerHeroAbility("F")
end

function MovementController.TriggerKillerAbility(slot: "Primary" | "Secondary")
	if player:GetAttribute("InMatch") ~= true or isSurvivorRole() then
		return
	end
	if MovementController.GetAbilityCooldownRemaining(slot) > 0 then
		return
	end
	Remotes.Events.KillerAbility:FireServer(slot)
end

function MovementController.TriggerSuperAbility(ability: SuperAbility)
	tryAbility(ability)
end

function MovementController.GetSuperCooldownRemaining(ability: SuperAbility): number
	return math.max(0, (superCooldowns[ability] or 0) - os.clock())
end

function MovementController.GetAbilityCooldownRemaining(key: string): number
	return math.max(0, (abilityCooldowns[key] or 0) - os.clock())
end

local function hookCharacterJump(character: Model)
	local hum = character:WaitForChild("Humanoid", 5)
	if hum == nil or not hum:IsA("Humanoid") then
		return
	end
	hum.StateChanged:Connect(function(_old: Enum.HumanoidStateType, new: Enum.HumanoidStateType)
		if new == Enum.HumanoidStateType.Jumping and not jumpedSinceGrounded then
			jumpedSinceGrounded = true
			jumpCutUntil = os.clock() + JUMP_CUT_WINDOW_SECONDS
			local root = character:FindFirstChild("HumanoidRootPart")
			if root ~= nil and root:IsA("BasePart") then
				emitMovementEvent("Jump", { Position = root.Position })
			end
		end
	end)
end

function MovementController.Start()
	if started then
		return
	end
	started = true

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if input.KeyCode == Enum.KeyCode.LeftShift then
			sprintHeld = true
		end
		if gameProcessed then
			return
		end
		if isSuper() then
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				tryAbility("HomingStrike")
			elseif input.KeyCode == Enum.KeyCode.Q then
				tryAbility("ChaosBurst")
			elseif input.KeyCode == Enum.KeyCode.E then
				tryAbility("AuraDash")
			elseif input.KeyCode == Enum.KeyCode.C then
				MovementController.TriggerHeroAbility("C")
			end
			return
		end
		if player:GetAttribute("InMatch") ~= true then
			return
		end
		if isSurvivorRole() then
			if input.KeyCode == Enum.KeyCode.Q then
				MovementController.TriggerHeroAbility("Q")
			elseif input.KeyCode == Enum.KeyCode.E then
				MovementController.TriggerHeroAbility("E")
			elseif input.KeyCode == Enum.KeyCode.F then
				MovementController.TriggerHeroAbility("F")
			elseif input.KeyCode == Enum.KeyCode.C then
				MovementController.TriggerHeroAbility("C")
			elseif input.KeyCode == Enum.KeyCode.V then
				if player:GetAttribute("HeroId") == "ModernSpeedster" then
					ringBoostKeyHeld = true
					Remotes.Events.PassiveAction:FireServer("RingBoostStart")
				elseif player:GetAttribute("HeroId") == "Speedster" then
					MovementController.TriggerPassiveSpinJump()
				end
			end
		else
			if input.KeyCode == Enum.KeyCode.Q then
				MovementController.TriggerKillerAbility("Primary")
			elseif input.KeyCode == Enum.KeyCode.R then
				MovementController.TriggerKillerAbility("Secondary")
			elseif input.KeyCode == Enum.KeyCode.V and player:GetAttribute("KillerId") == "ClassicX" then
				MovementController.TriggerPassiveSpinJump()
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.KeyCode == Enum.KeyCode.LeftShift then
			sprintHeld = false
		elseif input.KeyCode == Enum.KeyCode.V and ringBoostKeyHeld then
			ringBoostKeyHeld = false
			Remotes.Events.PassiveAction:FireServer("RingBoostStop")
		end
	end)

	ContextActionService:BindActionAtPriority(
		VAULT_ACTION,
		onVaultAction,
		false,
		VAULT_PRIORITY,
		Enum.KeyCode.Space,
		Enum.KeyCode.ButtonA
	)

	Remotes.Events.ApplyKnockback.OnClientEvent:Connect(function(velocity: unknown)
		if typeof(velocity) ~= "Vector3" or velocity.Magnitude > 500 then
			return
		end
		local _, _, root = getCharacterParts()
		if root ~= nil then
			knockbackVelocity = velocity
			knockbackUntil = os.clock() + KNOCKBACK_SECONDS
			root.AssemblyLinearVelocity = velocity
		end
	end)

	Remotes.Events.AbilityFeedback.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) ~= "table" then
			return
		end
		local data = payload :: { [string]: any }
		if type(data.Key) == "string" and type(data.CooldownSeconds) == "number" and data.CooldownSeconds > 0 then
			abilityCooldowns[data.Key] = os.clock() + data.CooldownSeconds
		end
		if type(data.StaminaRestore) == "number" and data.StaminaRestore > 0 then
			stamina = math.min(MovementConfig.StaminaMax, stamina + data.StaminaRestore)
			exhaustedUntil = 0
		end
	end)

	player:GetAttributeChangedSignal("InMatch"):Connect(function()
		if player:GetAttribute("InMatch") ~= true then
			table.clear(abilityCooldowns)
			table.clear(superCooldowns)
		end
	end)

	player.CharacterAdded:Connect(function(character: Model)
		vaulting = false
		looping = false
		activeLoopModel = nil
		loopProgress = -1
		boostVelocity = nil
		boostHoldUntil = 0
		boostTaperUntil = 0
		dashVelocity = nil
		dashTarget = nil
		homingPrevPos = nil
		clearHomingNoCollide()
		knockbackVelocity = nil
		hoverAttachment = nil
		hoverForce = nil
		loopAttachment = nil
		loopForce = nil
		loopNormal = Vector3.yAxis
		loopAngleAccum = 0
		loopLostSurfaceAt = 0
		stamina = MovementConfig.StaminaMax
		exhaustedUntil = 0
		smoothedWalkSpeed = MovementConfig.SurvivorWalkSpeed * MovementConfig.RunStartFraction
		smoothedSlopeBonus = 0
		jumpCutUntil = 0
		wasAirborne = false
		peakFallSpeed = 0
		jumpedSinceGrounded = false
		jumpBufferUntil = 0
		resetLeanCache()
		task.spawn(hookCharacterJump, character)
	end)
	if player.Character ~= nil then
		task.spawn(hookCharacterJump, player.Character)
	end

	RunService.Heartbeat:Connect(function(dt: number)
		local character, humanoid, root = getCharacterParts()
		if character == nil or humanoid == nil or root == nil or humanoid.Health <= 0 then
			return
		end
		if player:GetAttribute("SuperTransforming") == true then
			updateSpeed(character, humanoid, root, dt)
			if loopForce ~= nil then
				loopForce.Enabled = false
			end
			if hoverForce ~= nil then
				hoverForce.Enabled = false
			end
			return
		end
		if looping then
			updatePhysicsLoop(humanoid, root, math.clamp(dt, 0.001, 0.05))
			return
		end
		updateGroundingAndLanding(humanoid, root)
		updateSpeed(character, humanoid, root, dt)
		if not vaulting then
			updatePhysicsLoop(humanoid, root, math.clamp(dt, 0.001, 0.05))
			if not looping then
				updateBoostPads(humanoid, root)
				updateSprings(humanoid, root)
				updateForcedVelocity(humanoid, root, math.clamp(dt, 0.001, 0.05))
			end
		end
		updateHover(humanoid, root, math.clamp(dt, 0.001, 0.05))
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		local character, humanoid, root = getCharacterParts()
		if character == nil or humanoid == nil or root == nil then
			return
		end
		updateProceduralLean(character, humanoid, root, dt)
	end)
end

return MovementController
