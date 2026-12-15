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
local LOOP_COOLDOWN_SECONDS = 0.65
local LOOP_ENTER_MIN_SPEED = 35 -- requires sprint (39), boost pad (70+) or killer speed; walking (26) won't engage
local LOOP_DEFAULT_DURATION = 1.32
local LOOP_DEFAULT_EXIT_SPEED = 84
local LAUNCH_RAMP_COOLDOWN_SECONDS = 0.55
local SPRING_FORWARD_MIN_SPEED = 12 -- tilted springs with more forward speed than this hold it briefly
local SPRING_FORWARD_HOLD_SECONDS = 0.25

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
local lastLaunchRampAt = 0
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

-- Automatic scripted 360° helical loop ride state
local activeLoopModel: Model? = nil
local loopBaseCF = CFrame.identity
local loopRadius = 30
local loopLateralShift = 18
local loopEntryLength = 24
local loopDir = 1
local loopDuration = LOOP_DEFAULT_DURATION
local loopExitSpeed = LOOP_DEFAULT_EXIT_SPEED
local loopStartedAt = 0
local loopStartLocalPos = Vector3.zero
local loopEntryForward = Vector3.new(0, 0, -1)
local loopNormal = Vector3.yAxis
local loopTangent = Vector3.new(0, 0, -1)
local loopSpeed = 0
local loopAttachment: Attachment? = nil
local loopForce: VectorForce? = nil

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

local function findVaultTarget(humanoid: Humanoid, root: BasePart, range: number?): (BasePart?, Vector3?)
	local look = flat(root.CFrame.LookVector)
	if look.Magnitude < 0.01 then
		return nil, nil
	end
	look = look.Unit
	local folder = workspace:FindFirstChild(GameConfigs.World.Barriers)
	if folder == nil then
		return nil, nil
	end
	local feetY = root.Position.Y - (humanoid.HipHeight + root.Size.Y * 0.5)
	local best: BasePart? = nil
	local bestPoint: Vector3? = nil
	local bestDistance = range or MovementConfig.VaultRange
	for _, child in folder:GetChildren() do
		local part: BasePart? = if child:IsA("BasePart")
			then child
			elseif child:IsA("Model") then child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")
			else nil
		if part == nil or not part.CanCollide or part.Size.Y < 1.2 then
			continue
		end
		-- Strict vertical plane check: barrier must sit on the SAME floor plane as the player's feet!
		-- Prevents triggering vault when jumping on a bridge, deck, or rock above/below the barrier.
		local halfY = part.Size.Y * 0.5
		local bottom = part.Position.Y - halfY
		local top = part.Position.Y + halfY
		if feetY < bottom - 2.2 or feetY > top - 0.65 or (top - feetY) > 5.5 then
			continue
		end
		local point = closestPointOnPart(part, root.Position)
		if math.abs(point.Y - root.Position.Y) > 4.5 then
			continue
		end
		local offset = flat(point - root.Position)
		local distance = offset.Magnitude
		local facing = distance < 0.5 or look:Dot(offset.Unit) > 0.5
		if distance <= bestDistance and facing then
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

	-- 0. Scripted 360° loop runs automatically to completion (prevent accidental mid-loop drops)
	if looping then
		return Enum.ContextActionResult.Sink
	end

	-- 1. Try Vault first if Survivor & grounded next to a barrier on the same floor plane
	if not vaulting and not looping and not isSuper() and isSurvivorRole() and humanoid.FloorMaterial ~= Enum.Material.Air then
		local barrier, closest = findVaultTarget(humanoid, root)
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
				local baseDir = springDirection(spring)
				local lookFlat = flat(root.CFrame.LookVector)
				local launchDir: Vector3
				if lookFlat.Magnitude > 0.05 then
					local facing = lookFlat.Unit
					local baseHoriz = flat(baseDir).Magnitude
					local horizRatio = math.max(baseHoriz, 0.42)
					local upRatio = math.clamp(baseDir.Y, 0.65, 0.91)
					launchDir = (Vector3.new(0, upRatio, 0) + facing * horizRatio).Unit
				else
					launchDir = baseDir
				end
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

local function updateLaunchRamps(humanoid: Humanoid, root: BasePart)
	local clock = os.clock()
	if clock - lastLaunchRampAt < LAUNCH_RAMP_COOLDOWN_SECONDS then
		return
	end
	local vert = workspace:FindFirstChild("ArenaVerticality")
	if vert == nil then
		return
	end
	local vel = root.AssemblyLinearVelocity
	local flatVel = flat(vel)
	local effSpeed = flatVel.Magnitude
	if boostVelocity ~= nil and clock < boostTaperUntil then
		effSpeed = math.max(effSpeed, flat(boostVelocity).Magnitude)
	end
	if effSpeed < 22 then
		return
	end
	for _, model in vert:GetChildren() do
		if model:IsA("Model") and string.sub(model.Name, 1, 11) == "LaunchRamp_" then
			local lip = model:FindFirstChild("LaunchLip")
			if lip ~= nil and lip:IsA("BasePart") then
				local localPos = lip.CFrame:PointToObjectSpace(root.Position)
				local half = lip.Size * 0.5
				if
					math.abs(localPos.X) <= half.X + 1.2
					and math.abs(localPos.Z) <= half.Z + 3.2
					and localPos.Y >= -2.5
					and localPos.Y <= 7.5
				then
					local rb = model:FindFirstChild("RampBody")
					local launchFlat = if rb ~= nil and rb:IsA("BasePart")
						then flat(-rb.CFrame.LookVector)
						else flat(-lip.CFrame.LookVector)
					if launchFlat.Magnitude < 0.05 then
						continue
					end
					launchFlat = launchFlat.Unit
					-- Only launch when running UP the ramp (toward the lip), not walking backward off it!
					local runDir = if flatVel.Magnitude > 4 then flatVel.Unit else flat(root.CFrame.LookVector)
					if runDir.Magnitude > 0.05 and runDir.Unit:Dot(launchFlat) < 0.2 then
						continue
					end

					lastLaunchRampAt = clock
					jumpCutUntil = 0
					jumpedSinceGrounded = true

					local upSpeed = numberAttribute(lip, "LaunchUpSpeed", 96)
					local fwdSpeed = numberAttribute(lip, "LaunchForwardSpeed", 78)
					humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
					root.AssemblyLinearVelocity = launchFlat * fwdSpeed + Vector3.new(0, upSpeed, 0)
					boostVelocity = launchFlat * fwdSpeed
					boostHoldUntil = clock + 0.32
					boostTaperUntil = boostHoldUntil + BOOST_TAPER_SECONDS
					emitMovementEvent("SpringLaunch", {
						Position = lip.Position,
						Speed = math.sqrt(upSpeed * upSpeed + fwdSpeed * fwdSpeed),
						Direction = (launchFlat * fwdSpeed + Vector3.new(0, upSpeed, 0)).Unit,
					})
					return
				end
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

local function computeLocalHelixPoint(theta: number, R: number, S: number): (Vector3, Vector3, Vector3)
	local frac = theta / (2 * math.pi)
	local surf = Vector3.new(-S * 0.5 + S * frac, R * (1 - math.cos(theta)), -R * math.sin(theta))
	local norm = Vector3.new(0, math.cos(theta), math.sin(theta))
	local tan = Vector3.new(S / (2 * math.pi), R * math.sin(theta), -R * math.cos(theta)).Unit
	return surf, norm, tan
end

local function exitScriptedLoop(humanoid: Humanoid, root: BasePart, reason: string)
	local savedExitDir = flat(loopBaseCF.LookVector * loopDir)
	if savedExitDir.Magnitude < 0.05 then
		savedExitDir = flat(loopEntryForward)
	end
	if savedExitDir.Magnitude < 0.05 then
		savedExitDir = Vector3.new(0, 0, -1)
	else
		savedExitDir = savedExitDir.Unit
	end
	local savedExitSpeed = loopExitSpeed

	looping = false
	activeLoopModel = nil
	loopProgress = -1
	lastLoopAt = os.clock()
	if loopForce ~= nil then
		loopForce.Enabled = false
	end
	humanoid.PlatformStand = false
	root.AssemblyAngularVelocity = Vector3.zero

	if reason == "Completed" then
		local riderH = humanoid.HipHeight + root.Size.Y * 0.5 + 0.35
		local exitX = if loopDir == 1 then loopLateralShift * 0.5 else -loopLateralShift * 0.5
		local exitZ = if loopDir == 1 then -4.5 else 4.5
		local exitPos = loopBaseCF:PointToWorldSpace(Vector3.new(exitX, riderH, exitZ))
		root.CFrame = CFrame.lookAt(exitPos, exitPos + savedExitDir)
		boostVelocity = savedExitDir * savedExitSpeed
		boostHoldUntil = os.clock() + 0.38
		boostTaperUntil = boostHoldUntil + BOOST_TAPER_SECONDS
		root.AssemblyLinearVelocity = savedExitDir * savedExitSpeed
	else
		root.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 0.4, 0), root.Position + Vector3.new(0, 0.4, 0) + savedExitDir)
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
	end

	emitMovementEvent("LoopExit", {
		Position = root.Position,
		Speed = savedExitSpeed,
		Direction = savedExitDir,
		Reason = reason,
	})
end

local function updatePhysicsLoop(humanoid: Humanoid, root: BasePart, dt: number)
	local folder = workspace:FindFirstChild((GameConfigs.World :: any).Loops or "Loops")
	if folder == nil then
		if looping then
			exitScriptedLoop(humanoid, root, "NoFolder")
		end
		return
	end

	local clock = os.clock()
	local riderH = humanoid.HipHeight + root.Size.Y * 0.5 + 0.16

	if not looping then
		if clock - lastLoopAt < LOOP_COOLDOWN_SECONDS then
			return
		end
		if not canAct() or numberAttribute(player, "StunnedUntil", 0) > serverNow() then
			return
		end

		local vel = root.AssemblyLinearVelocity
		local flatVel = flat(vel)
		local moveFlat = flat(humanoid.MoveDirection)
		local effSpeed = flatVel.Magnitude
		if boostVelocity ~= nil and clock < boostTaperUntil then
			effSpeed = math.max(effSpeed, flat(boostVelocity).Magnitude)
		end
		if effSpeed < LOOP_ENTER_MIN_SPEED then
			return
		end

		local fwd = if flatVel.Magnitude > 4
			then flatVel.Unit
			elseif moveFlat.Magnitude > 0.1 then moveFlat.Unit
			else flat(root.CFrame.LookVector)
		if fwd.Magnitude < 0.05 then
			return
		end
		fwd = fwd.Unit

		-- Automatic scripted entry check on all loops (EntryA -> dir=+1, EntryB -> dir=-1)
		for _, loopModel in folder:GetChildren() do
			if not loopModel:IsA("Model") or loopModel.PrimaryPart == nil then
				continue
			end
			local baseCF = loopModel.PrimaryPart.CFrame
			local R = numberAttribute(loopModel, "Radius", 30)
			local S = numberAttribute(loopModel, "LateralShift", 18)
			local entryLen = numberAttribute(loopModel, "EntryLength", 24)
			local lp = baseCF:PointToObjectSpace(root.Position)

			-- Must be near ground level of the loop entrance (never trigger while flying over the arch!)
			if lp.Y < -2.5 or lp.Y > 8.5 then
				continue
			end

			local halfShift = S * 0.5
			local fwdDot = fwd:Dot(flat(baseCF.LookVector).Unit)
			local dir = 0

			-- EntryA sits at local X = -halfShift, Z in [0..entryLen]; player runs toward -Z (fwdDot > 0.35)
			local entryHalfW = math.max(7.8, halfShift * 0.92)
			if
				fwdDot > 0.35
				and math.abs(lp.X + halfShift) <= entryHalfW
				and lp.Z >= -4.5
				and lp.Z <= math.min(entryLen * 0.72, 16)
			then
				dir = 1
			-- EntryB sits at local X = +halfShift, Z in [-entryLen..0]; player runs toward +Z (fwdDot < -0.35)
			elseif
				fwdDot < -0.35
				and math.abs(lp.X - halfShift) <= entryHalfW
				and lp.Z <= 4.5
				and lp.Z >= -math.min(entryLen * 0.72, 16)
			then
				dir = -1
			end

			if dir ~= 0 then
				looping = true
				activeLoopModel = loopModel
				loopBaseCF = baseCF
				loopRadius = R
				loopLateralShift = S
				loopEntryLength = entryLen
				loopDir = dir
				loopDuration = math.clamp(numberAttribute(loopModel, "Duration", LOOP_DEFAULT_DURATION) * 1.12, 1.05, 1.75)
				loopExitSpeed = math.max(numberAttribute(loopModel, "ExitSpeed", LOOP_DEFAULT_EXIT_SPEED), effSpeed, 78)
				loopStartedAt = clock
				loopStartLocalPos = lp
				loopEntryForward = (flat(baseCF.LookVector).Unit * dir).Unit
				loopNormal = Vector3.yAxis
				loopTangent = loopEntryForward
				loopSpeed = math.max(effSpeed, (2 * math.pi * R) / loopDuration)
				loopProgress = 0
				peakFallSpeed = 0
				boostVelocity = nil
				boostHoldUntil = 0
				boostTaperUntil = 0
				jumpCutUntil = 0
				humanoid.PlatformStand = true
				emitMovementEvent("LoopEnter", {
					Position = root.Position,
					Speed = loopSpeed,
					LoopName = loopModel.Name,
				})
				return
			end
		end
		return
	end

	-- Safety abort if player died / downed / stunned mid-loop
	if not canAct() or humanoid.Health <= 0 then
		exitScriptedLoop(humanoid, root, "Interrupted")
		return
	end

	local rawAlpha = math.clamp((clock - loopStartedAt) / loopDuration, 0, 1)
	loopProgress = rawAlpha

	if rawAlpha >= 1 then
		exitScriptedLoop(humanoid, root, "Completed")
		return
	end

	-- Smooth dynamic speed profile: energetic climb, slight dramatic hang near apex, exhilarating plunge!
	local u = rawAlpha - 0.035 * math.sin(2 * math.pi * rawAlpha)
	u = math.clamp(u, 0, 1)
	local theta = if loopDir == 1 then u * (2 * math.pi) else (1 - u) * (2 * math.pi)

	local surfLocal, normLocal, tanLocalRaw = computeLocalHelixPoint(theta, loopRadius, loopLateralShift)
	local tanLocal = tanLocalRaw * loopDir
	local idealLocalPos = surfLocal + normLocal * riderH

	-- Smooth entry blend over the first 12% so there is zero snap from EntryA/EntryB onto the helix!
	local blendIn = math.clamp(rawAlpha / 0.12, 0, 1)
	local smoothIn = blendIn * blendIn * (3 - 2 * blendIn)
	local entryLocalPos = Vector3.new(loopStartLocalPos.X, math.max(loopStartLocalPos.Y, riderH), loopStartLocalPos.Z)
	local finalLocalPos = entryLocalPos:Lerp(idealLocalPos, smoothIn)

	local worldPos = loopBaseCF:PointToWorldSpace(finalLocalPos)
	local worldNorm = loopBaseCF:VectorToWorldSpace(normLocal).Unit
	local worldTan = loopBaseCF:VectorToWorldSpace(tanLocal).Unit
	loopNormal = worldNorm
	loopTangent = worldTan

	local speedScale = 1 - 0.035 * 2 * math.pi * math.cos(2 * math.pi * rawAlpha)
	local helixArcLen = math.sqrt((2 * math.pi * loopRadius) ^ 2 + loopLateralShift ^ 2)
	loopSpeed = (helixArcLen / loopDuration) * speedScale

	local vf = ensureLoopForce(root)
	vf.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity, 0)
	vf.Enabled = true

	local worldRight = worldTan:Cross(worldNorm)
	if worldRight.Magnitude > 0.01 then
		worldRight = worldRight.Unit
		local orthoTan = worldNorm:Cross(worldRight).Unit
		root.CFrame = CFrame.fromMatrix(worldPos, worldRight, worldNorm, -orthoTan)
	else
		root.CFrame = CFrame.new(worldPos)
	end
	root.AssemblyLinearVelocity = worldTan * loopSpeed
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

local function flightLockedOut(_now: number): boolean
	-- Flight lockouts removed: flyers are never locked out or teleported to the ground.
	return false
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
					-- Universal world-Y ceiling (independent of valleys/cliffs below — never drops or locks over gaps!)
					local maxWorldY = if profile ~= nil then profile.MaxWorldY else MovementConfig.FlightMaxWorldY
					local gap = maxWorldY - root.Position.Y
					-- Cancel gravity and smoothly climb up to the global ceiling, or gently hold/settle at it.
					force.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity, 0)
					force.Enabled = true
					thrusting = true
					local climbSpeed = if profile ~= nil then profile.ClimbSpeed else MovementConfig.SuperFlightClimbSpeed
					local targetVY: number
					if gap > 0 then
						targetVY = climbSpeed * math.clamp(gap / 8, 0.15, 1)
					else
						targetVY = math.clamp(gap * 2.5, -14, 0)
					end
					local newY = vel.Y + (targetVY - vel.Y) * expAlpha(MovementConfig.SuperFlightAccelRate, dt)
					root.AssemblyLinearVelocity = Vector3.new(vel.X, newY, vel.Z)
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
	local barrier, closest = findVaultTarget(humanoid, root)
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
			elseif
				input.KeyCode == Enum.KeyCode.R
				or (input.KeyCode == Enum.KeyCode.E and player:GetAttribute("KillerId") == "OriginalX")
			then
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
		loopStartedAt = 0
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
		if player:GetAttribute("VictoryFrozen") == true or player:GetAttribute("VictorySceneActive") == true then
			humanoid.WalkSpeed = 0
			humanoid.JumpPower = 0
			humanoid.JumpHeight = 0
			if loopForce ~= nil then
				loopForce.Enabled = false
			end
			if hoverForce ~= nil then
				hoverForce.Enabled = false
			end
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
				updateLaunchRamps(humanoid, root)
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
