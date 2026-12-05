--!strict
--[[
	MovementController (client)
	Characters are client-owned, so movement runs here, driven by server attributes:
	  BaseWalkSpeed, SpeedBoostUntil, StunnedUntil (server time), HealthState, IsSuper,
	  MatchRole, SurvivorClass, SuperRings.

	  Sprint       Left Shift, stamina 100, drain 12/s, regen after a short delay
	               (Runner regenerates faster), 2 s exhaustion at 0. Survivors only.
	  Pace         Survivor 22 / sprint 33, Super 52; runs build up from 60% (Super 45%).
	               Jump height per role (7.5 / Killer 6 / Super 13); releasing Space while
	               rising trims the jump (short hop). Downed, stunned, cocooned: no jump.
	  Physics Feel Exponential speed smoothing, downhill slope momentum (+12-18%),
	               smooth boost/loop exit velocity taper, Coyote Time (0.13s),
	               Jump Buffer (0.12s), procedural torso lean & turn banking,
	               and event hooks (OnMovementEvent) for Camera / Audio / VFX.
	  Vault        Space next to a part in Workspace.Barriers (facing it) vaults over it.
	  Springs      parts in Workspace.Springs launch along their UpVector.
	  BoostPads    parts in Workspace.BoostPads launch along LookVector with smooth taper.
	  Loops        360° stone loops in Workspace.Loops with exit momentum carry-through.
	  Knockback    ApplyKnockback from the server (Killer hit by the Super).
	  Super form   LMB Homing Strike, Q Chaos Burst, E Aura Dash (3 rings), hold Space to hover.

	The server re-checks every Super ability (range, cooldown, ring cost).
]]

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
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
local HOMING_DASH_SPEED = 120
local HOMING_DASH_MAX_SECONDS = 0.45
local AURA_DASH_SPEED = 110
local AURA_DASH_SECONDS = 0.22
local KNOCKBACK_SECONDS = 0.3
local SPRING_COOLDOWN_SECONDS = 0.6
local BOOST_COOLDOWN_SECONDS = 0.55
local BOOST_TAPER_SECONDS = 0.55
local LOOP_COOLDOWN_SECONDS = 1.45

-- Physics feel tuning (run build-up rates live in GameConfigs.Movement)
local SPEED_DECEL_RATE = 9.0 -- smooth natural deceleration
local SPEED_IDLE_RATE = 6.0 -- standing still: drop back to the first-step speed
local JUMP_CUT_WINDOW_SECONDS = 0.5 -- a Space release this soon after a jump makes a short hop
local SLOPE_MAX_BONUS = 0.18 -- up to +18% speed sprinting downhill on cliff ramps
local SLOPE_SMOOTH_RATE = 7.5
local COYOTE_TIME_SECONDS = 0.13
local JUMP_BUFFER_SECONDS = 0.12
local HARD_LAND_MIN_SPEED = 36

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
local hoverHeld = false
local touchHoverHeld = false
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
local superCooldowns: { [SuperAbility]: number } = {}
local abilityCooldowns: { [string]: number } = {} -- "Class", "Primary", "Secondary" -> os.clock()

local hoverAttachment: Attachment? = nil
local hoverForce: VectorForce? = nil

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

-- Procedural torso lean & banking motor cache (per spawned character)
local leanRootMotor: Motor6D? = nil
local leanRootBaseC0: CFrame? = nil
local leanWaistMotor: Motor6D? = nil
local leanWaistBaseC0: CFrame? = nil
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
	return nil
end

--------------------------------------------------------------------------------
-- Character lean motor cache & procedural lean/banking
--------------------------------------------------------------------------------

local function resetLeanCache()
	if leanRootMotor ~= nil and leanRootBaseC0 ~= nil and leanRootMotor.Parent ~= nil then
		leanRootMotor.C0 = leanRootBaseC0
	end
	if leanWaistMotor ~= nil and leanWaistBaseC0 ~= nil and leanWaistMotor.Parent ~= nil then
		leanWaistMotor.C0 = leanWaistBaseC0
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
	if leanRootMotor ~= nil and leanRootMotor:IsDescendantOf(character) then
		return
	end
	resetLeanCache()

	local lowerTorso = character:FindFirstChild("LowerTorso")
	local upperTorso = character:FindFirstChild("UpperTorso")
	local rootPart = character:FindFirstChild("HumanoidRootPart")

	local rootM: Motor6D? = nil
	if lowerTorso ~= nil then
		local r = lowerTorso:FindFirstChild("Root")
		if r ~= nil and r:IsA("Motor6D") then
			rootM = r
		end
	end
	if rootM == nil and rootPart ~= nil then
		local rj = rootPart:FindFirstChild("RootJoint")
		if rj ~= nil and rj:IsA("Motor6D") then
			rootM = rj
		end
	end
	if rootM ~= nil then
		leanRootMotor = rootM
		leanRootBaseC0 = rootM.C0
	end

	if upperTorso ~= nil then
		local w = upperTorso:FindFirstChild("Waist")
		if w ~= nil and w:IsA("Motor6D") then
			leanWaistMotor = w
			leanWaistBaseC0 = w.C0
		end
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

	local hSpeed = flat(root.AssemblyLinearVelocity).Magnitude
	smoothedHorizSpeed += (hSpeed - smoothedHorizSpeed) * expAlpha(12, dt)

	local state = player:GetAttribute("HealthState")
	local lockedPose = looping
		or vaulting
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
			rM.C0 = rBase * CFrame.Angles(currentPitchLean * 0.42, 0, currentBankRoll * 0.55)
			wM.C0 = wBase * CFrame.Angles(currentPitchLean * 0.58, 0, currentBankRoll * 0.45)
		else
			-- R6 fallback: RootJoint has a different orientation, keep subtle lean safe
			if rM.Name == "Root" then
				rM.C0 = rBase * CFrame.Angles(currentPitchLean, 0, currentBankRoll)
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
	local canSprint = isSurvivorRole() and not isSuper()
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
	if numberAttribute(player, "SpeedBoostUntil", 0) > now then
		targetSpeed *= MovementConfig.SpeedBoostMultiplier
	end
	if numberAttribute(player, "SpeedBuffUntil", 0) > now then
		targetSpeed *= numberAttribute(player, "SpeedBuffMultiplier", 1)
	end
	if numberAttribute(player, "SlowedUntil", 0) > now then
		targetSpeed *= math.clamp(numberAttribute(player, "SlowMultiplier", 1), 0.25, 1)
	end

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

local function findVaultTarget(root: BasePart): (BasePart?, Vector3?)
	local look = flat(root.CFrame.LookVector)
	if look.Magnitude < 0.01 then
		return nil, nil
	end
	look = look.Unit
	local best: BasePart? = nil
	local bestPoint: Vector3? = nil
	local bestDistance = MovementConfig.VaultRange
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
	emitMovementEvent("Vault", { Position = root.Position })

	local direction = flat(root.CFrame.LookVector).Unit
	local cf = barrier.CFrame
	local size = barrier.Size
	local depth = math.abs(direction:Dot(cf.RightVector)) * size.X
		+ math.abs(direction:Dot(cf.UpVector)) * size.Y
		+ math.abs(direction:Dot(cf.LookVector)) * size.Z
	local startPosition = root.Position
	local endPosition = Vector3.new(closest.X, startPosition.Y, closest.Z) + direction * (depth + 2.5)
	local peakY = math.max(startPosition.Y, barrier.Position.Y + size.Y / 2 + 3.5)
	local duration = if player:GetAttribute("SurvivorClass") == "Runner"
		then MovementConfig.RunnerVaultSeconds
		else MovementConfig.VaultSeconds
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
	if numberAttribute(player, "StunnedUntil", 0) > serverNow() then
		return Enum.ContextActionResult.Pass
	end

	-- 1. Try Vault first if Survivor & grounded next to a barrier
	if not vaulting and not looping and not isSuper() and isSurvivorRole() and humanoid.FloorMaterial ~= Enum.Material.Air then
		local barrier, closest = findVaultTarget(root)
		if barrier ~= nil and closest ~= nil then
			vault(root, barrier, closest)
			return Enum.ContextActionResult.Sink
		end
	end

	-- 2. Coyote Time & Jump Buffer when airborne (without blocking Super hover)
	if not vaulting and not looping and humanoid.FloorMaterial == Enum.Material.Air then
		local clock = os.clock()
		if not jumpedSinceGrounded and (clock - lastGroundedAt) <= COYOTE_TIME_SECONDS and root.AssemblyLinearVelocity.Y <= 4 then
			executeJump(humanoid, root)
			return Enum.ContextActionResult.Sink
		elseif not isSuper() then
			jumpBufferUntil = clock + JUMP_BUFFER_SECONDS
		end
	end

	return Enum.ContextActionResult.Pass
end

--------------------------------------------------------------------------------
-- Springs, BoostPads, 360 Loops, Knockback, Dashes, Hover
--------------------------------------------------------------------------------

local function updateSprings(humanoid: Humanoid, root: BasePart)
	local clock = os.clock()
	if clock - lastSpringAt < SPRING_COOLDOWN_SECONDS then
		return
	end
	for _, spring in partsIn(GameConfigs.World.Springs) do
		if spring:GetAttribute("LaunchSpeed") ~= nil or string.sub(spring.Name, 1, 7) == "Spring_" then
			local point = closestPointOnPart(spring, root.Position)
			if (point - root.Position).Magnitude <= 4.2 then
				lastSpringAt = clock
				boostVelocity = nil
				boostHoldUntil = 0
				boostTaperUntil = 0
				jumpCutUntil = 0
				jumpedSinceGrounded = true
				local speed = numberAttribute(spring, "LaunchSpeed", MovementConfig.SpringLaunchSpeed)
				humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
				root.AssemblyLinearVelocity = spring.CFrame.UpVector * speed
				emitMovementEvent("SpringLaunch", {
					Position = spring.Position,
					Speed = speed,
					Direction = spring.CFrame.UpVector,
				})
				return
			end
		end
	end
end

local function updateBoostPads(root: BasePart)
	local clock = os.clock()
	if clock - lastBoostAt < BOOST_COOLDOWN_SECONDS then
		return
	end
	local folder = workspace:FindFirstChild((GameConfigs.World :: any).BoostPads or "BoostPads")
	if folder == nil then
		return
	end
	for _, pad in folder:GetChildren() do
		if pad:IsA("BasePart") then
			local point = closestPointOnPart(pad, root.Position)
			if (point - root.Position).Magnitude <= 4.2 then
				lastBoostAt = clock
				jumpCutUntil = 0
				local speed = numberAttribute(pad, "BoostSpeed", (MovementConfig :: any).BoostPadDefaultSpeed or 76)
				local dur = numberAttribute(pad, "BoostDuration", (MovementConfig :: any).BoostPadDurationSeconds or 0.85)
				local dir = pad.CFrame.LookVector
				boostVelocity = dir * speed
				boostHoldUntil = clock + dur
				boostTaperUntil = clock + dur + BOOST_TAPER_SECONDS
				root.AssemblyLinearVelocity = Vector3.new(dir.X * speed, math.max(root.AssemblyLinearVelocity.Y, dir.Y * speed + 4), dir.Z * speed)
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

local function startLoopRide(loopModel: Model, dir: number, humanoid: Humanoid, root: BasePart)
	local origin = loopModel.PrimaryPart
	if origin == nil then
		return
	end
	looping = true
	loopProgress = 0
	lastLoopAt = os.clock()
	peakFallSpeed = 0
	local baseCF = origin.CFrame
	local R = numberAttribute(loopModel, "Radius", 30)
	local S = numberAttribute(loopModel, "LateralShift", 18)
	local duration = numberAttribute(loopModel, "Duration", 1.15)
	local exitSpeed = numberAttribute(loopModel, "ExitSpeed", 78)
	local riderH = humanoid.HipHeight + root.Size.Y * 0.5 + 0.15

	emitMovementEvent("LoopEnter", {
		Position = root.Position,
		Duration = duration,
		LoopName = loopModel.Name,
	})

	humanoid.PlatformStand = true
	local startedAt = os.clock()
	local connection: RBXScriptConnection? = nil

	connection = RunService.RenderStepped:Connect(function()
		if root.Parent == nil or humanoid.Parent == nil or humanoid.Health <= 0 then
			looping = false
			loopProgress = -1
			if humanoid.Parent ~= nil then
				humanoid.PlatformStand = false
			end
			if connection ~= nil then
				connection:Disconnect()
			end
			return
		end

		local alpha = math.clamp((os.clock() - startedAt) / duration, 0, 1)
		loopProgress = alpha
		local t = if dir > 0 then alpha else (1 - alpha)
		local theta = t * math.pi * 2

		local lx = -S * 0.5 + S * t
		local ly = R * (1 - math.cos(theta))
		local lz = -R * math.sin(theta)

		local rawTan = Vector3.new(S / (math.pi * 2), R * math.sin(theta), -R * math.cos(theta)).Unit * dir
		local inward = Vector3.new(0, math.cos(theta), math.sin(theta)).Unit
		local right = rawTan:Cross(inward).Unit
		local up = right:Cross(rawTan).Unit

		local localPos = Vector3.new(lx, ly, lz) + up * riderH
		root.CFrame = baseCF * CFrame.fromMatrix(localPos, right, up, -rawTan)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero

		if alpha >= 1 then
			looping = false
			loopProgress = -1
			lastLoopAt = os.clock()
			humanoid.PlatformStand = false
			local worldOut = baseCF:VectorToWorldSpace(rawTan)
			local flatOut = Vector3.new(worldOut.X, 0, worldOut.Z)
			if flatOut.Magnitude > 0.01 then
				flatOut = flatOut.Unit
				root.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 0.3, 0), root.Position + Vector3.new(0, 0.3, 0) + flatOut)
				boostVelocity = flatOut * exitSpeed
				boostHoldUntil = os.clock() + 0.55
				boostTaperUntil = boostHoldUntil + BOOST_TAPER_SECONDS
				root.AssemblyLinearVelocity = flatOut * exitSpeed
				emitMovementEvent("LoopExit", {
					Position = root.Position,
					Speed = exitSpeed,
					Direction = flatOut,
				})
			end
			if connection ~= nil then
				connection:Disconnect()
			end
		end
	end)
end

local function updateLoops(humanoid: Humanoid, root: BasePart)
	local clock = os.clock()
	if looping or clock - lastLoopAt < LOOP_COOLDOWN_SECONDS then
		return
	end
	local folder = workspace:FindFirstChild((GameConfigs.World :: any).Loops or "Loops")
	if folder == nil then
		return
	end
	for _, loopModel in folder:GetChildren() do
		if loopModel:IsA("Model") and loopModel.PrimaryPart ~= nil then
			for _, entryName in { "EntryA", "EntryB" } do
				local entry = loopModel:FindFirstChild(entryName)
				if entry ~= nil and entry:IsA("BasePart") then
					local point = closestPointOnPart(entry, root.Position)
					if (point - root.Position).Magnitude <= 4.5 then
						local dir = numberAttribute(entry, "LoopDir", if entryName == "EntryA" then 1 else -1)
						local loopFwd = loopModel.PrimaryPart.CFrame.LookVector * dir
						local vel = root.AssemblyLinearVelocity
						local moveDir = humanoid.MoveDirection
						local aligned = (moveDir.Magnitude > 0.1 and moveDir:Dot(loopFwd) > -0.25)
							or (vel.Magnitude > 10 and vel.Unit:Dot(loopFwd) > 0.1)
						if aligned then
							startLoopRide(loopModel, dir, humanoid, root)
							return
						end
					end
				end
			end
		end
	end
end

local function updateForcedVelocity(humanoid: Humanoid, root: BasePart)
	local clock = os.clock()
	local boost = boostVelocity
	if boost ~= nil then
		if clock < boostHoldUntil then
			-- Active full boost burst with subtle player steering
			local horiz = flat(boost)
			local moveDir = flat(humanoid.MoveDirection)
			if moveDir.Magnitude > 0.1 and horiz.Magnitude > 1 then
				local blendedDir = (horiz.Unit + moveDir.Unit * 0.22).Unit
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
			local offset = target.Position - root.Position
			if offset.Magnitude <= SuperConfig.HomingStrikeHitRange * 0.6 or clock >= dashUntil then
				dashVelocity = nil
				dashTarget = nil
				root.AssemblyLinearVelocity = Vector3.zero
				Remotes.Events.SuperAbility:FireServer("HomingStrike")
				return
			end
			root.AssemblyLinearVelocity = offset.Unit * HOMING_DASH_SPEED
		elseif clock < dashUntil then
			root.AssemblyLinearVelocity = Vector3.new(dash.X, root.AssemblyLinearVelocity.Y * 0.2, dash.Z)
		else
			dashVelocity = nil
			dashTarget = nil
		end
	end
end

local function updateHover(humanoid: Humanoid, root: BasePart)
	local wantHover = isSuper() and (hoverHeld or touchHoverHeld) and humanoid.FloorMaterial == Enum.Material.Air
	if wantHover then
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
			force.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * MovementConfig.SuperHoverLift, 0)
			force.Enabled = true
		end
	else
		local force = hoverForce
		if force ~= nil then
			force.Enabled = false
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
	local _, _, root = getCharacterParts()
	if root == nil then
		return
	end

	if ability == "HomingStrike" then
		local killerRoot = findKillerRoot()
		if killerRoot == nil or (killerRoot.Position - root.Position).Magnitude > SuperConfig.HomingStrikeRange then
			return
		end
		superCooldowns[ability] = clock + SuperConfig.HomingStrikeCooldownSeconds
		dashTarget = killerRoot
		dashVelocity = Vector3.zero
		dashUntil = clock + HOMING_DASH_MAX_SECONDS
		emitMovementEvent("HomingStrike", { Position = root.Position })
	elseif ability == "ChaosBurst" then
		superCooldowns[ability] = clock + SuperConfig.ChaosBurstCooldownSeconds
		Remotes.Events.SuperAbility:FireServer("ChaosBurst")
	elseif ability == "AuraDash" then
		local rings = numberAttribute(player, "SuperRings", 0)
		if rings <= SuperConfig.AuraDashRingCost then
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
	return boostVelocity ~= nil and os.clock() < boostTaperUntil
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

function MovementController.IsHovering(): boolean
	if not isSuper() or not (hoverHeld or touchHoverHeld) then
		return false
	end
	local _, humanoid = getCharacterParts()
	return humanoid ~= nil and humanoid.FloorMaterial == Enum.Material.Air
end

function MovementController.SetTouchSprint(held: boolean)
	touchSprintHeld = held
end

function MovementController.SetTouchHover(held: boolean)
	touchHoverHeld = held
end

function MovementController.TriggerVault(): boolean
	if vaulting or isSuper() or not isSurvivorRole() or not canAct() then
		return false
	end
	local _, humanoid, root = getCharacterParts()
	if humanoid == nil or root == nil or humanoid.FloorMaterial == Enum.Material.Air then
		return false
	end
	local barrier, closest = findVaultTarget(root)
	if barrier == nil or closest == nil then
		return false
	end
	vault(root, barrier, closest)
	return true
end

function MovementController.TriggerClassAbility()
	if player:GetAttribute("InMatch") ~= true or not isSurvivorRole() or isSuper() or not canAct() then
		return
	end
	if MovementController.GetAbilityCooldownRemaining("Class") > 0 then
		return
	end
	local class = player:GetAttribute("SurvivorClass")
	if class == "Stunner" or class == "Controller" then
		Remotes.Events.ClassAbility:FireServer()
	end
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
			end
			return
		end
		if player:GetAttribute("InMatch") ~= true then
			return
		end
		if isSurvivorRole() then
			if input.KeyCode == Enum.KeyCode.F then
				MovementController.TriggerClassAbility()
			end
		else
			if input.KeyCode == Enum.KeyCode.Q then
				MovementController.TriggerKillerAbility("Primary")
			elseif input.KeyCode == Enum.KeyCode.R then
				MovementController.TriggerKillerAbility("Secondary")
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.KeyCode == Enum.KeyCode.LeftShift then
			sprintHeld = false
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
		if type(data.Key) == "string" and type(data.CooldownSeconds) == "number" then
			abilityCooldowns[data.Key] = os.clock() + data.CooldownSeconds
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
		loopProgress = -1
		boostVelocity = nil
		boostHoldUntil = 0
		boostTaperUntil = 0
		dashVelocity = nil
		dashTarget = nil
		knockbackVelocity = nil
		hoverAttachment = nil
		hoverForce = nil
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
		if looping then
			return
		end
		updateGroundingAndLanding(humanoid, root)
		updateSpeed(character, humanoid, root, dt)
		if not vaulting then
			updateLoops(humanoid, root)
			if not looping then
				updateBoostPads(root)
				updateSprings(humanoid, root)
				updateForcedVelocity(humanoid, root)
			end
		end
		updateHover(humanoid, root)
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
