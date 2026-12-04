--!strict
--[[
	MovementController (client)
	Characters are client-owned, so movement runs here, driven by server attributes:
	  BaseWalkSpeed, SpeedBoostUntil, StunnedUntil (server time), HealthState, IsSuper,
	  MatchRole, SurvivorClass, SuperRings.

	  Sprint       Left Shift, stamina 100, drain 12/s, regen after a short delay
	               (Runner regenerates faster), 2 s exhaustion at 0. Survivors only.
	  Vault        Space next to a part in Workspace.Barriers (facing it) vaults over it.
	  Springs      parts in Workspace.Springs launch along their UpVector
	               (attribute LaunchSpeed overrides the default).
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
local knockbackVelocity: Vector3? = nil
local knockbackUntil = 0
local dashVelocity: Vector3? = nil
local dashUntil = 0
local dashTarget: BasePart? = nil
local superCooldowns: { [SuperAbility]: number } = {}
local abilityCooldowns: { [string]: number } = {} -- "Class", "Primary", "Secondary" -> os.clock()

local hoverAttachment: Attachment? = nil
local hoverForce: VectorForce? = nil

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
-- Stamina & speed
--------------------------------------------------------------------------------

local function updateSpeed(humanoid: Humanoid, dt: number)
	local now = serverNow()
	local clock = os.clock()
	local state = player:GetAttribute("HealthState")

	if numberAttribute(player, "StunnedUntil", 0) > now or state == "Cocooned" then
		humanoid.WalkSpeed = 0
		sprinting = false
		return
	end
	if state == "Downed" then
		humanoid.WalkSpeed = MovementConfig.DownedWalkSpeed
		sprinting = false
		return
	end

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

	local speed = base * (if sprinting then MovementConfig.SprintMultiplier else 1)
	if numberAttribute(player, "SpeedBoostUntil", 0) > now then
		speed *= MovementConfig.SpeedBoostMultiplier
	end
	if numberAttribute(player, "SpeedBuffUntil", 0) > now then
		speed *= numberAttribute(player, "SpeedBuffMultiplier", 1)
	end
	if numberAttribute(player, "SlowedUntil", 0) > now then
		speed *= math.clamp(numberAttribute(player, "SlowMultiplier", 1), 0.25, 1)
	end
	humanoid.WalkSpeed = speed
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
		end
		return Enum.ContextActionResult.Pass
	end
	hoverHeld = true
	if vaulting or isSuper() or not isSurvivorRole() or not canAct() then
		return Enum.ContextActionResult.Pass
	end
	local _, humanoid, root = getCharacterParts()
	if humanoid == nil or root == nil or humanoid.FloorMaterial == Enum.Material.Air then
		return Enum.ContextActionResult.Pass
	end
	local barrier, closest = findVaultTarget(root)
	if barrier == nil or closest == nil then
		return Enum.ContextActionResult.Pass -- normal jump
	end
	vault(root, barrier, closest)
	return Enum.ContextActionResult.Sink
end

--------------------------------------------------------------------------------
-- Springs, knockback, dashes, hover
--------------------------------------------------------------------------------

local function updateSprings(root: BasePart)
	local clock = os.clock()
	if clock - lastSpringAt < SPRING_COOLDOWN_SECONDS then
		return
	end
	for _, spring in partsIn(GameConfigs.World.Springs) do
		local point = closestPointOnPart(spring, root.Position)
		if (point - root.Position).Magnitude <= 3.2 then
			lastSpringAt = clock
			local speed = numberAttribute(spring, "LaunchSpeed", MovementConfig.SpringLaunchSpeed)
			root.AssemblyLinearVelocity = spring.CFrame.UpVector * speed
			return
		end
	end
end

local function updateForcedVelocity(root: BasePart)
	local clock = os.clock()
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
				-- Arrived (or ran out of time): the server validates the distance.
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
	elseif ability == "ChaosBurst" then
		superCooldowns[ability] = clock + SuperConfig.ChaosBurstCooldownSeconds
		Remotes.Events.SuperAbility:FireServer("ChaosBurst")
		-- Local burst effect.
		local burst = Instance.new("Part")
		burst.Shape = Enum.PartType.Ball
		burst.Anchored = true
		burst.CanCollide = false
		burst.CanQuery = false
		burst.CanTouch = false
		burst.Material = Enum.Material.Neon
		burst.Color = Color3.fromRGB(255, 220, 80)
		burst.Transparency = 0.4
		burst.Size = Vector3.one * 2
		burst.CFrame = root.CFrame
		burst.Parent = workspace
		local startedAt = os.clock()
		local connection: RBXScriptConnection? = nil
		connection = RunService.RenderStepped:Connect(function()
			local alpha = math.clamp((os.clock() - startedAt) / 0.3, 0, 1)
			burst.Size = Vector3.one * (2 + alpha * SuperConfig.ChaosBurstRadius * 2)
			burst.Transparency = 0.4 + alpha * 0.6
			if alpha >= 1 then
				burst:Destroy()
				if connection ~= nil then
					connection:Disconnect()
				end
			end
		end)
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
		Remotes.Events.SuperAbility:FireServer("AuraDash")
	end
end

--------------------------------------------------------------------------------
-- Public API
--------------------------------------------------------------------------------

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

	player.CharacterAdded:Connect(function()
		vaulting = false
		dashVelocity = nil
		dashTarget = nil
		knockbackVelocity = nil
		hoverAttachment = nil
		hoverForce = nil
		stamina = MovementConfig.StaminaMax
		exhaustedUntil = 0
	end)

	RunService.Heartbeat:Connect(function(dt: number)
		local _, humanoid, root = getCharacterParts()
		if humanoid == nil or root == nil or humanoid.Health <= 0 then
			return
		end
		updateSpeed(humanoid, dt)
		if not vaulting then
			updateSprings(root)
			updateForcedVelocity(root)
		end
		updateHover(humanoid, root)
	end)
end

return MovementController
