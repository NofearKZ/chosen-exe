--!strict
--[[
	RingField (server, one instance per match)
	- Spawns collectible rings at Workspace.RingSpawns points; the interval is read every
	  time from the RingSpawnInterval attribute that HandicapManager keeps on Workspace.
	- Scatters short-lived rings with real Sonic ballistic bounce physics whenever a survivor
	  takes damage or uses a ring-drop ability (outward fan launch, gravity, ground & wall
	  ricochets, friction settling, pickup grace delay, and blink-before-despawn).
	- Collection is checked on the server by distance (clients cannot fake pickups).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local RingConfig = GameConfigs.Rings
local COLLECT_CHECK_SECONDS = 0.1
local DEFAULT_SPAWN_INTERVAL = 20

-- Classic Sonic scattered-ring bounce physics constants
local RING_GRAVITY = -60
local RING_BOUNCE_RESTITUTION = 0.72
local RING_WALL_RESTITUTION = 0.68
local RING_GROUND_FRICTION = 0.84
local RING_AIR_DRAG = 0.992
local RING_HOVER_HEIGHT = 1.25
local RING_SETTLE_VY = 4.8
local RING_SCATTER_PICKUP_DELAY = 0.55

local RingField = {}
RingField.__index = RingField

type Ring = {
	Part: BasePart,
	ExpiresAt: number,
	PickupAt: number,
	Scattered: boolean,
	Bouncing: boolean,
	Position: Vector3,
	Velocity: Vector3,
}

type RingFieldFields = {
	_canCollect: (Player) -> boolean,
	_onCollected: (Player, number) -> (),
	_rings: { Ring },
	_folder: Folder,
	_random: Random,
	_running: boolean,
	_nextSpawnAt: number,
	_physicsConn: RBXScriptConnection?,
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

local function buildWorldRayParams(ringsFolder: Folder): RaycastParams
	local ignore: { Instance } = { ringsFolder }
	for _, p in Players:GetPlayers() do
		if p.Character ~= nil then
			table.insert(ignore, p.Character)
		end
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = ignore
	rp.RespectCanCollide = true
	return rp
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
		_physicsConn = nil,
	} :: RingFieldFields, RingField)
end

function RingField._createRing(
	self: RingField,
	position: Vector3,
	lifetime: number,
	initialVelocity: Vector3?,
	pickupDelay: number?
)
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

	local isScattered = initialVelocity ~= nil
	local now = os.clock()
	part:SetAttribute("BaseY", position.Y)
	part:SetAttribute("Phase", self._random:NextNumber(0, math.pi * 2))
	part:SetAttribute("Scattered", isScattered)
	part:SetAttribute("Bouncing", isScattered)
	part:SetAttribute("ExpiresAtServer", workspace:GetServerTimeNow() + lifetime)
	part.Parent = self._folder

	table.insert(self._rings, {
		Part = part,
		ExpiresAt = now + lifetime,
		PickupAt = now + (pickupDelay or 0),
		Scattered = isScattered,
		Bouncing = isScattered,
		Position = position,
		Velocity = initialVelocity or Vector3.zero,
	})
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
			self:_createRing(position, RingConfig.PickupLifetimeSeconds, nil, 0)
			return
		end
	end
end

-- Classic Sonic ring burst: fans outward around 360 deg with upward pop and real bouncing physics!
function RingField.ScatterAt(self: RingField, position: Vector3, count: number)
	if count <= 0 then
		return
	end
	local baseAngle = self._random:NextNumber(0, math.pi * 2)
	local origin = position + Vector3.new(0, 1.4, 0)
	for i = 1, count do
		local fanAngle = baseAngle + ((i - 1) / math.max(1, count)) * (math.pi * 2) + self._random:NextNumber(-0.22, 0.22)
		local horizSpeed = self._random:NextNumber(16, 28)
		local upSpeed = self._random:NextNumber(24, 34)
		local velocity = Vector3.new(
			math.cos(fanAngle) * horizSpeed,
			upSpeed,
			math.sin(fanAngle) * horizSpeed
		)
		local spawnPos = origin + Vector3.new(math.cos(fanAngle) * 1.1, 0, math.sin(fanAngle) * 1.1)
		self:_createRing(spawnPos, RingConfig.ScatterLifetimeSeconds, velocity, RING_SCATTER_PICKUP_DELAY)
	end
end

-- Pulls all active map rings within `radius` straight to `player` (used by ModernSpeedster Ring Magnet).
function RingField.PullRingsToward(self: RingField, player: Player, origin: Vector3, radius: number): number
	if not self._canCollect(player) then
		return 0
	end
	local now = os.clock()
	local collected = 0
	for index = #self._rings, 1, -1 do
		local ring = self._rings[index]
		if now >= ring.PickupAt and (ring.Position - origin).Magnitude <= radius then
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

function RingField._stepPhysics(self: RingField, dt: number)
	local hasBouncing = false
	for _, ring in self._rings do
		if ring.Bouncing then
			hasBouncing = true
			break
		end
	end
	if not hasBouncing then
		return
	end

	local clampedDt = math.min(dt, 0.05)
	local rp = buildWorldRayParams(self._folder)

	for _, ring in self._rings do
		if not ring.Bouncing or ring.Part.Parent == nil then
			continue
		end

		local vel = ring.Velocity
		vel = Vector3.new(vel.X * RING_AIR_DRAG, vel.Y + RING_GRAVITY * clampedDt, vel.Z * RING_AIR_DRAG)

		local pos = ring.Position
		local step = vel * clampedDt
		local stepLen = step.Magnitude

		if stepLen > 0.001 then
			-- Sweep ray along motion path to catch walls, floors, slopes, decks and loops!
			local hit = workspace:Raycast(pos, step + step.Unit * 0.75, rp)
			if hit ~= nil then
				local n = hit.Normal
				if n.Y > 0.52 then
					-- Floor / slope bounce!
					pos = hit.Position + Vector3.new(0, RING_HOVER_HEIGHT, 0)
					local incomingDown = math.abs(vel.Y)
					local nextVy = incomingDown * RING_BOUNCE_RESTITUTION
					vel = Vector3.new(vel.X * RING_GROUND_FRICTION, nextVy, vel.Z * RING_GROUND_FRICTION)
					if nextVy < RING_SETTLE_VY and Vector2.new(vel.X, vel.Z).Magnitude < 3.5 then
						-- Settled cleanly on the ground!
						ring.Bouncing = false
						vel = Vector3.zero
						ring.Part:SetAttribute("Bouncing", false)
						ring.Part:SetAttribute("BaseY", pos.Y)
					end
				else
					-- Wall / cliff ricochet!
					local reflected = vel - 2 * vel:Dot(n) * n
					vel = Vector3.new(reflected.X * RING_WALL_RESTITUTION, reflected.Y * 0.85, reflected.Z * RING_WALL_RESTITUTION)
					pos = hit.Position + n * 0.9
				end
			else
				pos = pos + step
				-- Safety floor catch if moving almost horizontally close to ground
				if vel.Y <= 0 then
					local floorHit = workspace:Raycast(pos + Vector3.new(0, 0.8, 0), Vector3.new(0, -(RING_HOVER_HEIGHT + 0.9), 0), rp)
					if floorHit ~= nil and floorHit.Normal.Y > 0.52 then
						pos = floorHit.Position + Vector3.new(0, RING_HOVER_HEIGHT, 0)
						local nextVy = math.abs(vel.Y) * RING_BOUNCE_RESTITUTION
						vel = Vector3.new(vel.X * RING_GROUND_FRICTION, nextVy, vel.Z * RING_GROUND_FRICTION)
						if nextVy < RING_SETTLE_VY and Vector2.new(vel.X, vel.Z).Magnitude < 3.5 then
							ring.Bouncing = false
							vel = Vector3.zero
							ring.Part:SetAttribute("Bouncing", false)
							ring.Part:SetAttribute("BaseY", pos.Y)
						end
					end
				end
			end
		end

		-- Guard against falling into the void
		if pos.Y < -60 then
			ring.Bouncing = false
			vel = Vector3.zero
			ring.Part:SetAttribute("Bouncing", false)
		end

		ring.Position = pos
		ring.Velocity = vel
		ring.Part.Position = pos
		if not ring.Bouncing then
			ring.Part:SetAttribute("BaseY", pos.Y)
		end
	end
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
		if now >= ring.PickupAt then
			for _, collector in collectors do
				if (collector.Position - ring.Position).Magnitude <= RingConfig.PickupRadius then
					collectedBy = collector.Player
					break
				end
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
	self._physicsConn = RunService.Heartbeat:Connect(function(dt: number)
		if self._running then
			self:_stepPhysics(dt)
		end
	end)
	task.spawn(function()
		while self._running do
			self:_update()
			task.wait(COLLECT_CHECK_SECONDS)
		end
	end)
end

function RingField.Destroy(self: RingField)
	self._running = false
	if self._physicsConn ~= nil then
		self._physicsConn:Disconnect()
		self._physicsConn = nil
	end
	table.clear(self._rings)
	self._folder:Destroy()
end

return RingField
