--!strict
--[[
	RingField (server, one instance per match)
	- Spawns collectible rings at Workspace.RingSpawns points; the interval is read every
	  time from the RingSpawnInterval attribute that HandicapManager keeps on Workspace.
	- Scatters short-lived rings around a Healthy survivor who got hit.
	- Collection is checked on the server by distance (clients cannot fake pickups).

	Usage:
		local rings = RingField.new(canCollect, onCollected)
		rings:Start()
		rings:ScatterAt(position, 5)
		rings:Destroy()
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local RingConfig = GameConfigs.Rings
local COLLECT_CHECK_SECONDS = 0.1
local DEFAULT_SPAWN_INTERVAL = 20

local RingField = {}
RingField.__index = RingField

type Ring = {
	Part: BasePart,
	ExpiresAt: number,
}

type RingFieldFields = {
	_canCollect: (Player) -> boolean,
	_onCollected: (Player, number) -> (),
	_rings: { Ring },
	_folder: Folder,
	_random: Random,
	_running: boolean,
	_nextSpawnAt: number,
}

export type RingField = typeof(setmetatable({} :: RingFieldFields, RingField))

local function getSpawnPoints(): { BasePart }
	local points: { BasePart } = {}
	local folder = workspace:FindFirstChild(GameConfigs.World.RingSpawns)
	if folder ~= nil then
		for _, child in folder:GetChildren() do
			if child:IsA("BasePart") then
				table.insert(points, child)
			end
		end
	end
	return points
end

local function getSpawnInterval(): number
	local value = workspace:GetAttribute("RingSpawnInterval")
	return if type(value) == "number" and value > 0 then value else DEFAULT_SPAWN_INTERVAL
end

function RingField.new(canCollect: (Player) -> boolean, onCollected: (Player, number) -> ()): RingField
	local folder = Instance.new("Folder")
	folder.Name = "MatchRings"
	folder.Parent = workspace

	return setmetatable({
		_canCollect = canCollect,
		_onCollected = onCollected,
		_rings = {},
		_folder = folder,
		_random = Random.new(),
		_running = false,
		_nextSpawnAt = 0,
	} :: RingFieldFields, RingField)
end

function RingField._createRing(self: RingField, position: Vector3, lifetime: number)
	if #self._rings >= RingConfig.MaxMapRings then
		return
	end
	local propsFolder = ServerStorage:FindFirstChild(GameConfigs.World.WorldProps)
	local template = if propsFolder then propsFolder:FindFirstChild("RingModel") else nil

	local part: BasePart
	if template ~= nil and template:IsA("BasePart") then
		part = template:Clone()
		part.Name = "Ring"
		part.CFrame = CFrame.new(position) * CFrame.Angles(0, self._random:NextNumber(0, math.pi * 2), 0)
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
	else
		local fallback = Instance.new("Part")
		fallback.Name = "Ring"
		fallback.Shape = Enum.PartType.Cylinder
		fallback.Size = Vector3.new(0.4, 2.2, 2.2)
		fallback.CFrame = CFrame.new(position) * CFrame.Angles(0, self._random:NextNumber(0, math.pi), 0)
		fallback.Material = Enum.Material.Neon
		fallback.Color = Color3.fromRGB(255, 210, 40)
		fallback.Anchored = true
		fallback.CanCollide = false
		fallback.CanQuery = false
		fallback.CanTouch = false
		fallback.CastShadow = false
		part = fallback
	end
	part:SetAttribute("BaseY", position.Y)
	part:SetAttribute("Phase", self._random:NextNumber(0, math.pi * 2))
	part.Parent = self._folder
	table.insert(self._rings, { Part = part, ExpiresAt = os.clock() + lifetime })
end

function RingField._spawnMapRing(self: RingField)
	local points = getSpawnPoints()
	if #points == 0 then
		return
	end
	-- Skip points that already hold a ring.
	for _ = 1, 5 do
		local point = points[self._random:NextInteger(1, #points)]
		local position = point.Position + Vector3.new(0, 2.5, 0)
		local occupied = false
		for _, ring in self._rings do
			if (ring.Part.Position - position).Magnitude < 2 then
				occupied = true
				break
			end
		end
		if not occupied then
			self:_createRing(position, RingConfig.PickupLifetimeSeconds)
			return
		end
	end
end

function RingField.ScatterAt(self: RingField, position: Vector3, count: number)
	for _ = 1, count do
		local angle = self._random:NextNumber(0, math.pi * 2)
		local distance = self._random:NextNumber(2, RingConfig.ScatterRadius)
		local offset = Vector3.new(math.cos(angle) * distance, 1.5, math.sin(angle) * distance)
		self:_createRing(position + offset, RingConfig.ScatterLifetimeSeconds)
	end
end

-- Pulls all active map rings within `radius` straight to `player` (used by ModernSpeedster Ring Magnet).
function RingField.PullRingsToward(self: RingField, player: Player, origin: Vector3, radius: number): number
	if not self._canCollect(player) then
		return 0
	end
	local collected = 0
	for index = #self._rings, 1, -1 do
		local ring = self._rings[index]
		if (ring.Part.Position - origin).Magnitude <= radius then
			ring.Part:Destroy()
			table.remove(self._rings, index)
			collected += 1
		end
	end
	if collected > 0 then
		task.spawn(self._onCollected, player, collected)
	end
	return collected
end

function RingField._update(self: RingField)
	local now = os.clock()

	if now >= self._nextSpawnAt then
		self:_spawnMapRing()
		self._nextSpawnAt = now + getSpawnInterval()
	end

	-- Collector positions once per check.
	local collectors: { { Player: Player, Position: Vector3 } } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if root ~= nil and root:IsA("BasePart") and self._canCollect(player) then
			table.insert(collectors, { Player = player, Position = root.Position })
		end
	end

	for index = #self._rings, 1, -1 do
		local ring = self._rings[index]
		local collectedBy: Player? = nil
		for _, collector in collectors do
			if (collector.Position - ring.Part.Position).Magnitude <= RingConfig.PickupRadius then
				collectedBy = collector.Player
				break
			end
		end
		if collectedBy ~= nil or now >= ring.ExpiresAt then
			ring.Part:Destroy()
			table.remove(self._rings, index)
			if collectedBy ~= nil then
				task.spawn(self._onCollected, collectedBy, 1)
			end
		end
	end
end

function RingField.Start(self: RingField)
	if self._running then
		return
	end
	self._running = true
	self._nextSpawnAt = os.clock() + getSpawnInterval()
	task.spawn(function()
		while self._running do
			self:_update()
			task.wait(COLLECT_CHECK_SECONDS)
		end
	end)
end

function RingField.Destroy(self: RingField)
	self._running = false
	table.clear(self._rings)
	self._folder:Destroy()
end

return RingField
