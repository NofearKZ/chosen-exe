--!strict
--[[
	ArenaCoverBuilder (server, Arena place only)
	Populates strategic sightline blockers (rock ridge spires, ruined stone archway walls,
	and tall fogwood pine groves) plus subtle ground-level drifting mist pockets across the
	compacted Arena valley so players cannot see across the entire map at once.

	- Strictly idempotent: skips if Workspace.ArenaSightlineBlockers already exists (e.g. baked in Edit).
	- Automatically measures exact oriented bounding boxes around every ArenaVerticality BasePart
	  and clearance circles around every Altar, Loop, BoostPad (+ launch lane), Spring, Portal,
	  Spawn, and Barrier so traversal and objectives remain 100% unobstructed.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local ArenaCoverBuilder = {}

type CircleEx = { X: number, Z: number, Radius: number }
type BoxEx = { CF: CFrame, HalfX: number, HalfZ: number }

local FOLDER_NAME = "ArenaSightlineBlockers"
local SEED = 20110623
local MAX_PLAYABLE_R = 320

local started = false

local function terrainGroundY(x: number, z: number): number?
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { workspace.Terrain }
	local hit = workspace:Raycast(Vector3.new(x, 260, z), Vector3.new(0, -400, 0), rp)
	return if hit ~= nil then hit.Position.Y else nil
end

local function collectExclusions(): ({ CircleEx }, { BoxEx })
	local circles: { CircleEx } = {}
	local boxes: { BoxEx } = {}

	local function addCircle(pos: Vector3, radius: number)
		table.insert(circles, { X = pos.X, Z = pos.Z, Radius = radius })
	end

	local function scanFolder(name: string, radius: number, addLookAhead: number?)
		local folder = workspace:FindFirstChild(name)
		if folder == nil then
			return
		end
		for _, child in folder:GetChildren() do
			local cf: CFrame? = nil
			if child:IsA("BasePart") then
				cf = child.CFrame
			elseif child:IsA("Model") then
				cf = child:GetPivot()
			end
			if cf ~= nil then
				addCircle(cf.Position, radius)
				if addLookAhead ~= nil and addLookAhead > 0 then
					local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
					if look.Magnitude > 0.05 then
						addCircle(cf.Position + look.Unit * addLookAhead, radius * 0.85)
					end
				end
			end
		end
	end

	scanFolder(GameConfigs.World.Altars, 14)
	scanFolder(GameConfigs.World.Loops, 42)
	scanFolder(GameConfigs.World.BoostPads, 11, 20)
	scanFolder(GameConfigs.World.Springs, 11)
	scanFolder(GameConfigs.World.Portals, 22)
	scanFolder(GameConfigs.World.SurvivorSpawns, 12)
	scanFolder(GameConfigs.World.KillerSpawns, 14)
	scanFolder(GameConfigs.World.Barriers, 6)

	-- Use exact oriented XZ rectangles for every ArenaVerticality BasePart so narrow decks/bridges
	-- don't bloat into giant circles!
	local vert = workspace:FindFirstChild("ArenaVerticality")
	if vert ~= nil then
		for _, desc in vert:GetDescendants() do
			if desc:IsA("BasePart") and (desc.Size.X >= 4 or desc.Size.Z >= 4) then
				table.insert(boxes, {
					CF = desc.CFrame,
					HalfX = desc.Size.X * 0.5 + 3.5,
					HalfZ = desc.Size.Z * 0.5 + 3.5,
				})
			end
		end
	end

	return circles, boxes
end

local function isClear(x: number, z: number, ownRadius: number, circles: { CircleEx }, boxes: { BoxEx }): boolean
	if Vector2.new(x, z).Magnitude > MAX_PLAYABLE_R then
		return false
	end
	for _, ex in circles do
		local dx = x - ex.X
		local dz = z - ex.Z
		local minDist = ex.Radius + ownRadius
		if dx * dx + dz * dz < minDist * minDist then
			return false
		end
	end
	for _, bx in boxes do
		local worldPt = Vector3.new(x, bx.CF.Position.Y, z)
		local rel = bx.CF:PointToObjectSpace(worldPt)
		if math.abs(rel.X) < bx.HalfX + ownRadius and math.abs(rel.Z) < bx.HalfZ + ownRadius then
			return false
		end
	end
	return true
end

local function makePart(props: {
	Name: string,
	Size: Vector3,
	CFrame: CFrame,
	Color: Color3,
	Material: Enum.Material,
	CanCollide: boolean?,
	Shape: Enum.PartType?,
	Transparency: number?,
	Parent: Instance,
}): Part
	local p = Instance.new("Part")
	p.Name = props.Name
	p.Size = props.Size
	p.CFrame = props.CFrame
	p.Color = props.Color
	p.Material = props.Material
	p.Anchored = true
	p.CanCollide = if props.CanCollide ~= nil then props.CanCollide else true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if props.Shape ~= nil then
		p.Shape = props.Shape
	end
	if props.Transparency ~= nil then
		p.Transparency = props.Transparency
	end
	p.Parent = props.Parent
	return p
end

-- Archetype 1: Tall layered alpine rock monolith / ridge spur
local function buildRockRidge(parent: Instance, idx: number, pos: Vector3, yaw: number, rng: Random)
	local model = Instance.new("Model")
	model.Name = `SightRock_{idx}`
	model.Parent = parent

	local width = rng:NextNumber(26, 38)
	local height = rng:NextNumber(32, 46)
	local depth = rng:NextNumber(11, 16)
	local baseCF = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)

	local rockColor = Color3.fromRGB(rng:NextInteger(64, 78), rng:NextInteger(68, 82), rng:NextInteger(74, 88))
	local mossColor = Color3.fromRGB(rng:NextInteger(54, 72), rng:NextInteger(98, 122), rng:NextInteger(56, 70))

	local core = makePart({
		Name = "Core",
		Size = Vector3.new(width, height, depth),
		CFrame = baseCF * CFrame.new(0, height * 0.5 - 4, 0),
		Color = rockColor,
		Material = Enum.Material.Rock,
		Parent = model,
	})
	model.PrimaryPart = core

	-- Mossy cap crest
	makePart({
		Name = "MossCap",
		Size = Vector3.new(width * 0.92, 3.4, depth * 0.92),
		CFrame = baseCF * CFrame.new(0, height - 3.6, 0),
		Color = mossColor,
		Material = Enum.Material.Grass,
		Parent = model,
	})

	-- Flanking buttress shoulders so the silhouette reads natural from every angle
	for _, side in { -1, 1 } do
		local bH = height * rng:NextNumber(0.58, 0.80)
		local bW = width * rng:NextNumber(0.32, 0.45)
		local bD = depth * rng:NextNumber(0.85, 1.15)
		makePart({
			Name = if side < 0 then "ShoulderL" else "ShoulderR",
			Size = Vector3.new(bW, bH, bD),
			CFrame = baseCF * CFrame.new(side * (width * 0.46), bH * 0.5 - 4, rng:NextNumber(-2.5, 2.5))
				* CFrame.Angles(0, rng:NextNumber(-0.22, 0.22), 0),
			Color = rockColor:Lerp(Color3.fromRGB(52, 56, 62), 0.25),
			Material = Enum.Material.Slate,
			Parent = model,
		})
	end
end

-- Archetype 2: Ruined Emerald Shrine Wall with central pass-through doorway (classic chase jungle-gym!)
local function buildRuinedWall(parent: Instance, idx: number, pos: Vector3, yaw: number, rng: Random)
	local model = Instance.new("Model")
	model.Name = `SightRuin_{idx}`
	model.Parent = parent

	local span = rng:NextNumber(28, 38)
	local height = rng:NextNumber(24, 34)
	local thick = 5.5
	local doorW = 9.0
	local wingW = (span - doorW) * 0.5
	local baseCF = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)
	local stone = Color3.fromRGB(rng:NextInteger(88, 104), rng:NextInteger(92, 108), rng:NextInteger(98, 114))
	local trim = Color3.fromRGB(48, 132, 108)

	local leftWing = makePart({
		Name = "WallL",
		Size = Vector3.new(wingW, height, thick),
		CFrame = baseCF * CFrame.new(-(doorW * 0.5 + wingW * 0.5), height * 0.5 - 3, 0),
		Color = stone,
		Material = Enum.Material.Cobblestone,
		Parent = model,
	})
	model.PrimaryPart = leftWing

	makePart({
		Name = "WallR",
		Size = Vector3.new(wingW, height * rng:NextNumber(0.84, 1.0), thick),
		CFrame = baseCF * CFrame.new(doorW * 0.5 + wingW * 0.5, height * 0.46 - 3, 0),
		Color = stone,
		Material = Enum.Material.Cobblestone,
		Parent = model,
	})

	-- Upper lintel over doorway (12.5 studs clearance underneath so runners glide right through!)
	local lintelH = math.max(7, height - 13)
	makePart({
		Name = "Lintel",
		Size = Vector3.new(doorW + 5, lintelH, thick + 1),
		CFrame = baseCF * CFrame.new(0, 12.5 + lintelH * 0.5, 0),
		Color = stone:Lerp(Color3.fromRGB(64, 70, 78), 0.25),
		Material = Enum.Material.Slate,
		Parent = model,
	})

	-- Subtle emerald shrine rune strip along lintel
	local rune = makePart({
		Name = "RuneTrim",
		Size = Vector3.new(doorW + 2, 0.9, thick + 1.3),
		CFrame = baseCF * CFrame.new(0, 13.1, 0),
		Color = trim,
		Material = Enum.Material.Neon,
		CanCollide = false,
		Parent = model,
	})
	rune.CanQuery = false
	rune.CanTouch = false
	rune.CastShadow = false

	-- End pillars
	for _, side in { -1, 1 } do
		makePart({
			Name = if side < 0 then "PillarL" else "PillarR",
			Size = Vector3.new(4.4, height + 3.5, 7.0),
			CFrame = baseCF * CFrame.new(side * (span * 0.5), (height + 3.5) * 0.5 - 3, 0),
			Color = stone:Lerp(Color3.fromRGB(70, 74, 82), 0.3),
			Material = Enum.Material.Concrete,
			Parent = model,
		})
	end
end

-- Archetype 3: Tall Fogwood Pine Cluster (open trunk runner clearance, wide canopy breaking elevated sightlines!)
local function buildPineGrove(parent: Instance, idx: number, pos: Vector3, rng: Random)
	local model = Instance.new("Model")
	model.Name = `SightGrove_{idx}`
	model.Parent = parent

	local count = rng:NextInteger(2, 3)
	local firstTrunk: Part? = nil
	for t = 1, count do
		local ox = if t == 1 then 0 else rng:NextNumber(-9, 9)
		local oz = if t == 1 then 0 else rng:NextNumber(-9, 9)
		local gy = terrainGroundY(pos.X + ox, pos.Z + oz) or pos.Y
		local trunkH = rng:NextNumber(34, 48)
		local tPos = Vector3.new(pos.X + ox, gy, pos.Z + oz)

		local trunk = makePart({
			Name = `Trunk_{t}`,
			Size = Vector3.new(3.2, trunkH, 3.2),
			CFrame = CFrame.new(tPos + Vector3.new(0, trunkH * 0.5 - 3, 0)),
			Color = Color3.fromRGB(72, 54, 42),
			Material = Enum.Material.Wood,
			Parent = model,
		})
		if firstTrunk == nil then
			firstTrunk = trunk
			model.PrimaryPart = trunk
		end

		local leafColor = Color3.fromRGB(rng:NextInteger(28, 42), rng:NextInteger(66, 86), rng:NextInteger(42, 56))
		for tier = 1, 3 do
			local tierY = 12 + (tier - 1) * (trunkH * 0.25)
			local tierW = (26 - tier * 4.5) * rng:NextNumber(0.92, 1.12)
			local tierH = rng:NextNumber(10, 13)
			local canopy = makePart({
				Name = `Canopy_{t}_{tier}`,
				Size = Vector3.new(tierW, tierH, tierW),
				CFrame = CFrame.new(tPos + Vector3.new(0, tierY, 0)) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0),
				Color = leafColor,
				Material = Enum.Material.Grass,
				CanCollide = false,
				Parent = model,
			})
			canopy.CanQuery = false
			canopy.CanTouch = false
			canopy.CastShadow = false
		end
	end
end

-- Subtle rolling ground mist pockets so corridors feel atmospheric & mysterious
local function addMistPocket(parent: Instance, idx: number, pos: Vector3)
	local node = makePart({
		Name = `ValleyMist_{idx}`,
		Size = Vector3.new(28, 2, 28),
		CFrame = CFrame.new(pos + Vector3.new(0, 6, 0)),
		Color = Color3.fromRGB(160, 175, 195),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		Transparency = 1,
		Parent = parent,
	})
	node.CanQuery = false
	node.CanTouch = false
	node.CastShadow = false

	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "GroundMist"
	emitter.Color = ColorSequence.new(Color3.fromRGB(145, 160, 180), Color3.fromRGB(100, 114, 134))
	emitter.LightEmission = 0.08
	emitter.LightInfluence = 0.85
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 14),
		NumberSequenceKeypoint.new(0.5, 24),
		NumberSequenceKeypoint.new(1, 30),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.76),
		NumberSequenceKeypoint.new(0.75, 0.80),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(6, 10)
	emitter.Speed = NumberRange.new(1.2, 3.0)
	emitter.SpreadAngle = Vector2.new(180, 12)
	emitter.RotSpeed = NumberRange.new(-10, 10)
	emitter.Rate = 4
	emitter.Parent = node
end

function ArenaCoverBuilder.Build(): Folder?
	if workspace:FindFirstChild(GameConfigs.World.Altars) == nil then
		return nil
	end
	local existing = workspace:FindFirstChild(FOLDER_NAME)
	if existing ~= nil and existing:IsA("Folder") then
		return existing
	end

	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = workspace

	local circles, boxes = collectExclusions()
	local rng = Random.new(SEED)
	local rocks, ruins, groves, mists = 0, 0, 0, 0

	-- Strategic ring layout: center guard (R=56), inner ring (R=102), mid ring (R=162), outer ring (R=232..270)
	-- Breaks cross-map line of sight across every compass chord!
	local candidates: { { Kind: string, R: number, Count: number, OwnR: number } } = {
		{ Kind = "Ruin", R = 56, Count = 5, OwnR = 10 },
		{ Kind = "Rock", R = 104, Count = 10, OwnR = 11 },
		{ Kind = "Ruin", R = 160, Count = 8, OwnR = 10 },
		{ Kind = "Rock", R = 216, Count = 10, OwnR = 11 },
		{ Kind = "Grove", R = 82, Count = 12, OwnR = 8 },
		{ Kind = "Grove", R = 186, Count = 15, OwnR = 8 },
		{ Kind = "Grove", R = 258, Count = 15, OwnR = 8 },
		{ Kind = "Mist", R = 125, Count = 10, OwnR = 6 },
		{ Kind = "Mist", R = 230, Count = 10, OwnR = 6 },
	}

	for _, ring in candidates do
		local baseOffset = rng:NextNumber(0, math.pi * 2)
		for i = 1, ring.Count do
			for attempt = 1, 26 do
				local angle = baseOffset + ((i - 1) / ring.Count) * math.pi * 2 + rng:NextNumber(-0.42, 0.42)
				local radius = ring.R + rng:NextNumber(-24, 24) + (attempt - 1) * 2.5
				local x = math.cos(angle) * radius
				local z = math.sin(angle) * radius
				if ring.Kind == "Mist" or isClear(x, z, ring.OwnR, circles, boxes) then
					local gy = terrainGroundY(x, z)
					if gy ~= nil then
						local pos = Vector3.new(x, gy, z)
						-- Orient walls & ridges roughly tangential to center so they block cross-valley sightlines!
						-- Core/Wall spans along local X, so yaw = angle + pi/2 aligns width tangentially to the ring!
						local yaw = angle + math.pi * 0.5 + rng:NextNumber(-0.35, 0.35)
						if ring.Kind == "Rock" then
							rocks += 1
							buildRockRidge(folder, rocks, pos, yaw, rng)
							table.insert(circles, { X = x, Z = z, Radius = ring.OwnR + 10 })
						elseif ring.Kind == "Ruin" then
							ruins += 1
							buildRuinedWall(folder, ruins, pos, yaw, rng)
							table.insert(circles, { X = x, Z = z, Radius = ring.OwnR + 10 })
						elseif ring.Kind == "Grove" then
							groves += 1
							buildPineGrove(folder, groves, pos, rng)
							table.insert(circles, { X = x, Z = z, Radius = ring.OwnR + 6 })
						elseif ring.Kind == "Mist" then
							mists += 1
							addMistPocket(folder, mists, pos)
						end
						break
					end
				end
			end
		end
	end

	print(`[ArenaCoverBuilder] built sightline blockers: {rocks} rocks, {ruins} ruined walls, {groves} pine groves, {mists} mist pockets`)
	return folder
end

function ArenaCoverBuilder.Start()
	if started then
		return
	end
	started = true
	ArenaCoverBuilder.Build()
end

return ArenaCoverBuilder
