--!strict
--[[
	ArenaCoverBuilder (server, Arena place only)
	Populates sightline blockers (climbable boulder clusters, ruined stone archway walls and
	climbable stepped pines) plus ground-level mist pockets across the Arena valley, so
	players cannot see across the whole map. Rocks and pines step up at most STEP_MAX studs,
	so both roles can climb them; anything lower than a step has no collision.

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
local MAX_PLAYABLE_R = GameConfigs.Match.ArenaPlayableRadius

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
						-- Pads launch along the player's run, so keep both sides clear.
						addCircle(cf.Position - look.Unit * addLookAhead, radius * 0.85)
					end
				end
			end
		end
	end

	scanFolder(GameConfigs.World.Altars, 14)
	scanFolder(GameConfigs.World.Loops, 42)
	scanFolder(GameConfigs.World.BoostPads, 14, 20)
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

-- Archetype 1: boulder cluster. One tall boulder (blocks sightlines) with smaller step
-- boulders around it; every step is at most STEP_MAX studs higher than the last, so both
-- roles can climb it, and the top is a lookout.
local STEP_MAX = 4.5 -- the Killer jumps 6, survivors 7.5
local function buildRockCluster(parent: Instance, idx: number, pos: Vector3, yaw: number, rng: Random)
	local model = Instance.new("Model")
	model.Name = `SightRock_{idx}`
	model.Parent = parent

	local baseCF = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)
	local rockColor = Color3.fromRGB(rng:NextInteger(58, 70), rng:NextInteger(60, 72), rng:NextInteger(70, 84))
	local mossColor = Color3.fromRGB(rng:NextInteger(40, 52), rng:NextInteger(70, 86), rng:NextInteger(54, 66))
	local steps = rng:NextInteger(2, 3)
	local topHeight = STEP_MAX * (steps + 1) - rng:NextNumber(0, 1)

	-- Main boulder: two crossed blocks give an eight-sided silhouette instead of a slab.
	local mainW = rng:NextNumber(11, 14)
	local mainD = rng:NextNumber(9, 12)
	local main = makePart({
		Name = "Boulder",
		Size = Vector3.new(mainW, topHeight + 3, mainD),
		CFrame = baseCF * CFrame.new(0, (topHeight + 3) * 0.5 - 3, 0),
		Color = rockColor,
		Material = Enum.Material.Rock,
		Parent = model,
	})
	model.PrimaryPart = main
	makePart({
		Name = "BoulderCross",
		Size = Vector3.new(mainW * 0.78, topHeight + 1.8, mainD * 0.78),
		CFrame = baseCF * CFrame.new(0, (topHeight + 1.8) * 0.5 - 3, 0) * CFrame.Angles(0, math.rad(45), 0),
		Color = rockColor:Lerp(Color3.fromRGB(44, 48, 56), 0.2),
		Material = Enum.Material.Slate,
		Parent = model,
	})
	makePart({
		Name = "Moss",
		Size = Vector3.new(mainW * 0.7, 0.6, mainD * 0.7),
		CFrame = baseCF * CFrame.new(0, topHeight + 0.2, 0),
		Color = mossColor,
		Material = Enum.Material.Grass,
		Parent = model,
	})

	-- Step boulders spiral up one side of the main boulder.
	local side = if rng:NextNumber() < 0.5 then -1 else 1
	for i = 1, steps do
		local h = STEP_MAX * i - rng:NextNumber(0, 0.6)
		local w = rng:NextNumber(6.5, 8.5)
		local d = rng:NextNumber(6.5, 8.5)
		local angle = side * (math.rad(-40) + (i - 1) * math.rad(55))
		local dist = mainW * 0.5 + w * 0.35
		local offset = Vector3.new(math.sin(angle) * dist, 0, math.cos(angle) * dist)
		makePart({
			Name = `Step_{i}`,
			Size = Vector3.new(w, h + 3, d),
			CFrame = baseCF * CFrame.new(offset + Vector3.new(0, (h + 3) * 0.5 - 3, 0))
				* CFrame.Angles(0, rng:NextNumber(0, math.pi), 0),
			Color = rockColor:Lerp(Color3.fromRGB(80, 84, 92), rng:NextNumber(0.05, 0.25)),
			Material = Enum.Material.Rock,
			Parent = model,
		})
	end

	-- Loose rubble at the foot (walk-over height, no collision).
	for r = 1, 3 do
		local a = rng:NextNumber(0, math.pi * 2)
		local dist = mainW * 0.5 + rng:NextNumber(3, 7)
		local size = rng:NextNumber(1.2, 2.2)
		local pebble = makePart({
			Name = `Rubble_{r}`,
			Size = Vector3.new(size, size * 0.7, size),
			CFrame = baseCF * CFrame.new(math.cos(a) * dist, size * 0.2, math.sin(a) * dist)
				* CFrame.Angles(rng:NextNumber(0, 1), rng:NextNumber(0, 3), 0),
			Color = rockColor,
			Material = Enum.Material.Rock,
			CanCollide = false,
			Parent = model,
		})
		pebble.CanQuery = false
		pebble.CanTouch = false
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

-- Archetype 3: stepped pine. Solid foliage tiers you can climb: each tier top is at most
-- STEP_MAX above the one below, and the lowest tier starts on the ground, so nobody gets
-- stuck under a canopy. Two crossed blocks per tier give an eight-sided low-poly look.
local function buildPineGrove(parent: Instance, idx: number, pos: Vector3, rng: Random)
	local model = Instance.new("Model")
	model.Name = `SightGrove_{idx}`
	model.Parent = parent

	local count = rng:NextInteger(1, 2)
	local firstTrunk: Part? = nil
	for t = 1, count do
		local ox = if t == 1 then 0 else rng:NextNumber(-13, 13)
		local oz = if t == 1 then 0 else rng:NextNumber(-13, 13)
		local tiers = rng:NextInteger(3, 4)
		local baseW = rng:NextNumber(15, 18)
		-- Tiers count up from the lowest ground around the tree, so the first step is never
		-- taller than STEP_MAX on a slope (on the high side it is just lower).
		local gy = terrainGroundY(pos.X + ox, pos.Z + oz) or pos.Y
		for k = 0, 7 do
			local a = k / 8 * math.pi * 2
			local r = baseW * 0.5 + 1.5
			local around = terrainGroundY(pos.X + ox + math.cos(a) * r, pos.Z + oz + math.sin(a) * r)
			if around ~= nil and around < gy then
				gy = around
			end
		end
		local tPos = Vector3.new(pos.X + ox, gy, pos.Z + oz)
		local leafColor = Color3.fromRGB(rng:NextInteger(26, 36), rng:NextInteger(58, 74), rng:NextInteger(50, 62))
		local topY = 0

		for tier = 1, tiers do
			local tierTop = STEP_MAX * tier - rng:NextNumber(0, 0.4)
			local bottom = if tier == 1 then -2 else tierTop - STEP_MAX - 1.5
			local h = tierTop - bottom
			local w = baseW * (1 - (tier - 1) * 0.22)
			local spin = rng:NextNumber(0, math.pi)
			for k = 0, 1 do
				local part = makePart({
					Name = `Canopy_{t}_{tier}_{k}`,
					Size = Vector3.new(w, h, w),
					CFrame = CFrame.new(tPos + Vector3.new(0, bottom + h * 0.5, 0)) * CFrame.Angles(0, spin + k * math.rad(45), 0),
					Color = if k == 0 then leafColor else leafColor:Lerp(Color3.fromRGB(20, 40, 34), 0.25),
					Material = Enum.Material.LeafyGrass,
					Parent = model,
				})
				if tier == 1 and k == 0 and firstTrunk == nil then
					firstTrunk = part
					model.PrimaryPart = part
				end
			end
			topY = tierTop
		end

		-- Trunk tip above the top tier (decoration, no collision so it never blocks a landing).
		local tipH = rng:NextNumber(6, 9)
		local tip = makePart({
			Name = `Tip_{t}`,
			Size = Vector3.new(2.6, tipH, 2.6),
			CFrame = CFrame.new(tPos + Vector3.new(0, topY + tipH * 0.5, 0)) * CFrame.Angles(0, math.rad(45), 0),
			Color = leafColor:Lerp(Color3.fromRGB(16, 34, 30), 0.35),
			Material = Enum.Material.LeafyGrass,
			CanCollide = false,
			Parent = model,
		})
		tip.CanQuery = false
		tip.CanTouch = false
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
	emitter.Texture = "rbxasset://textures/particles/smoke_main.dds" -- soft fog, not the default sparkle
	emitter.Color = ColorSequence.new(Color3.fromRGB(150, 165, 196), Color3.fromRGB(118, 132, 160))
	emitter.LightEmission = 0.05
	emitter.LightInfluence = 0.35 -- moon shadows would turn fully lit-dependent mist into dark smudges
	emitter.Rotation = NumberRange.new(0, 360)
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
		{ Kind = "Rock", R = 104, Count = 6, OwnR = 13 },
		{ Kind = "Ruin", R = 160, Count = 8, OwnR = 10 },
		{ Kind = "Rock", R = 216, Count = 6, OwnR = 13 },
		{ Kind = "Grove", R = 82, Count = 10, OwnR = 11 },
		{ Kind = "Grove", R = 186, Count = 13, OwnR = 11 },
		{ Kind = "Grove", R = 258, Count = 14, OwnR = 11 },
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
							buildRockCluster(folder, rocks, pos, yaw, rng)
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
