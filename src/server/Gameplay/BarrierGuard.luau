--!strict
--[[
	BarrierGuard (server)
	Barriers (Workspace.Barriers) are vault-only spots: Survivors vault or jump them,
	the Killer has to go around. With the higher platformer jump a Killer could hop
	a 3-4 stud barrier, so every barrier gets an invisible cap above it that collides
	only with the Killer's body:

	  Collision group "KillerBody"       every BasePart of the current Killer's character
	  Collision group "KillerBarrierCap" the caps; collide with KillerBody only

	The caps live in Workspace.BarrierCaps (not in Barriers, so vault targeting skips
	them) and have CanQuery/CanTouch off, so raycasts, the camera and touch events
	ignore them.
]]

local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local KILLER_GROUP = "KillerBody"
local CAP_GROUP = "KillerBarrierCap"
local DEFAULT_GROUP = "Default"
local CAPS_FOLDER = "BarrierCaps"
local CAP_OVERLAP = 0.1 -- cap starts slightly inside the barrier so nothing slips between

local BarrierGuard = {}

local started = false
local characterConnections: { [Player]: RBXScriptConnection } = {}

local function registerGroups()
	for _, name in { KILLER_GROUP, CAP_GROUP } do
		if not PhysicsService:IsCollisionGroupRegistered(name) then
			PhysicsService:RegisterCollisionGroup(name)
		end
	end
	for _, group in PhysicsService:GetRegisteredCollisionGroups() do
		if group.name ~= KILLER_GROUP then
			PhysicsService:CollisionGroupSetCollidable(CAP_GROUP, group.name, false)
		end
	end
	PhysicsService:CollisionGroupSetCollidable(CAP_GROUP, KILLER_GROUP, true)
end

local function buildCaps()
	local barriers = workspace:FindFirstChild(GameConfigs.World.Barriers)
	if barriers == nil then
		return
	end
	local old = workspace:FindFirstChild(CAPS_FOLDER)
	if old ~= nil then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = CAPS_FOLDER

	local height = GameConfigs.Movement.BarrierCapHeight
	for _, barrier in barriers:GetDescendants() do
		if barrier:IsA("BasePart") and barrier.CanCollide then
			local size = barrier.Size
			local cap = Instance.new("Part")
			cap.Name = `Cap_{barrier.Name}`
			cap.Anchored = true
			cap.CanCollide = true
			cap.CanQuery = false
			cap.CanTouch = false
			cap.CastShadow = false
			cap.Transparency = 1
			cap.Locked = true
			cap.Size = Vector3.new(size.X, height, size.Z)
			cap.CFrame = barrier.CFrame * CFrame.new(0, size.Y / 2 - CAP_OVERLAP + height / 2, 0)
			cap.CollisionGroup = CAP_GROUP
			cap.Parent = folder
		end
	end
	folder.Parent = workspace
end

local function setPartGroup(part: Instance, group: string)
	if part:IsA("BasePart") and part.CollisionGroup ~= group then
		part.CollisionGroup = group
	end
end

local function applyToCharacter(player: Player)
	local existing = characterConnections[player]
	if existing ~= nil then
		existing:Disconnect()
		characterConnections[player] = nil
	end
	local character = player.Character
	if character == nil then
		return
	end
	local group = if player:GetAttribute("MatchRole") == "Killer" then KILLER_GROUP else DEFAULT_GROUP
	for _, descendant in character:GetDescendants() do
		setPartGroup(descendant, group)
	end
	if group == KILLER_GROUP then
		characterConnections[player] = character.DescendantAdded:Connect(function(descendant: Instance)
			setPartGroup(descendant, KILLER_GROUP)
		end)
	end
end

local function watchPlayer(player: Player)
	player.CharacterAdded:Connect(function()
		applyToCharacter(player)
	end)
	player:GetAttributeChangedSignal("MatchRole"):Connect(function()
		applyToCharacter(player)
	end)
	applyToCharacter(player)
end

function BarrierGuard.Start()
	if started then
		return
	end
	started = true
	registerGroups()
	buildCaps()
	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		local connection = characterConnections[player]
		if connection ~= nil then
			connection:Disconnect()
			characterConnections[player] = nil
		end
	end)
end

return BarrierGuard
