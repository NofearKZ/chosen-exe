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

	local function scanFolder(name: string?, radius: number, addLookAhead: number?)
		if type(name) ~= "string" then
			return
		end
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
	scanFolder(GameConfigs.World.RingMonitors or "RingMonitors", 10)
	local dressing = workspace:FindFirstChild("ArenaDressing")
	local props = if dressing then dressing:FindFirstChild("GreenHillProps") else nil
	if props ~= nil then
		for _, child in props:GetChildren() do
			local cf: CFrame? = if child:IsA("Model") then child:GetPivot() elseif child:IsA("BasePart") then child.CFrame else nil
			if cf ~= nil then
				addCircle(cf.Position, 7)
			end
		end
	end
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
	MaterialVariant: string?,
	CanCollide: boolean?,
	CanQuery: boolean?,
	CanTouch: boolean?,
	CastShadow: boolean?,
	Shape: Enum.PartType?,
	Transparency: number?,
	ClassName: ("Part" | "WedgePart")?,
	Parent: Instance,
}): BasePart
	local p: BasePart
	if props.ClassName == "WedgePart" then
		p = Instance.new("WedgePart")
	else
		local part = Instance.new("Part")
		if props.Shape ~= nil then
			part.Shape = props.Shape
		end
		p = part
	end
	p.Name = props.Name
	p.Size = props.Size
	p.CFrame = props.CFrame
	p.Color = props.Color
	p.Material = props.Material
	if props.MaterialVariant ~= nil then
		p.MaterialVariant = props.MaterialVariant
	end
	p.Anchored = true
	local collide = if props.CanCollide ~= nil then props.CanCollide else true
	p.CanCollide = collide
	if props.CanQuery ~= nil then
		p.CanQuery = props.CanQuery
	elseif not collide then
		p.CanQuery = false
	end
	if props.CanTouch ~= nil then
		p.CanTouch = props.CanTouch
	elseif not collide then
		p.CanTouch = false
	end
	if props.CastShadow ~= nil then
		p.CastShadow = props.CastShadow
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if props.Transparency ~= nil then
		p.Transparency = props.Transparency
	end
	p.Parent = props.Parent
	return p
end

-- Archetype 1: Faceted Green Hill purple rock cluster. One tall climbable boulder with stepped
-- ledges (<= STEP_MAX) and angled crag facets + overhanging GreenHillThickGrass moss caps.
local STEP_MAX = 4.5 -- the Killer jumps 6, survivors 7.5
local function buildRockCluster(parent: Instance, idx: number, pos: Vector3, yaw: number, rng: Random)
	local model = Instance.new("Model")
	model.Name = `SightRock_{idx}`
	model.Parent = parent

	local baseCF = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)
	local rockBase = Color3.fromRGB(154, 72, 224)
	local rockLight = Color3.fromRGB(184, 108, 248)
	local rockDark = Color3.fromRGB(108, 42, 168)
	local grassBase = Color3.fromRGB(186, 232, 162)
	local grassTrim = Color3.fromRGB(154, 212, 130)
	local steps = rng:NextInteger(2, 3)
	local topHeight = STEP_MAX * (steps + 1) - rng:NextNumber(0, 1)

	-- Solid climbable core boulder
	local mainW = rng:NextNumber(11, 14)
	local mainD = rng:NextNumber(9, 12)
	local main = makePart({
		Name = "Boulder",
		Size = Vector3.new(mainW, topHeight + 3, mainD),
		CFrame = baseCF * CFrame.new(0, (topHeight + 3) * 0.5 - 3, 0),
		Color = rockBase,
		Material = Enum.Material.Limestone,
		Parent = model,
	})
	model.PrimaryPart = main :: BasePart

	-- Angled faceted crag slopes around the boulder sides (back face hugs boulder, slope faces outward!)
	local facetH = topHeight + 2.4
	for f = 0, 3 do
		local ang = f * math.pi * 0.5 + math.rad(rng:NextNumber(-8, 8))
		local isX = (f % 2 == 0)
		local faceWidth = (if isX then mainW else mainD) * rng:NextNumber(0.76, 0.92)
		local halfSpan = (if isX then mainD else mainW) * 0.5
		local thick = rng:NextNumber(3.0, 4.4)
		local wedgeCF = baseCF * CFrame.Angles(0, ang, 0) * CFrame.new(0, facetH * 0.5 - 3, halfSpan + thick * 0.5 - 0.15) * CFrame.Angles(0, math.pi, 0)
		makePart({
			Name = `BoulderFacet_{f + 1}`,
			ClassName = "WedgePart",
			Size = Vector3.new(faceWidth, facetH, thick),
			CFrame = wedgeCF,
			Color = if f % 2 == 0 then rockLight else rockDark,
			Material = if f % 2 == 0 then Enum.Material.Limestone else Enum.Material.Slate,
			CanCollide = false,
			Parent = model,
		})
	end

	-- Stepped top bevel cap + overhanging GreenHillThickGrass moss layer
	makePart({
		Name = "BoulderShoulder",
		Size = Vector3.new(mainW * 0.88, 2.0, mainD * 0.88),
		CFrame = baseCF * CFrame.new(0, topHeight - 1.0, 0),
		Color = rockLight,
		Material = Enum.Material.Limestone,
		Parent = model,
	})
	makePart({
		Name = "Moss",
		Size = Vector3.new(mainW * 0.94, 1.0, mainD * 0.94),
		CFrame = baseCF * CFrame.new(0, topHeight + 0.35, 0),
		Color = grassBase,
		Material = Enum.Material.Grass,
		MaterialVariant = "GreenHillThickGrass",
		Parent = model,
	})
	for _, side in { -1, 1 } do
		makePart({
			Name = `MossFringe_{side}`,
			ClassName = "WedgePart",
			Size = Vector3.new(mainW * 0.86, 1.3, 1.4),
			CFrame = baseCF
				* CFrame.new(0, topHeight - 0.1, side * (mainD * 0.49 + 0.3))
				* CFrame.Angles(0, if side > 0 then 0 else math.pi, math.pi),
			Color = grassTrim,
			Material = Enum.Material.Grass,
			MaterialVariant = "GreenHillThickGrass",
			CanCollide = false,
			Parent = model,
		})
	end

	-- Climbable step boulders spiraling up one side (with faceted outer wedge)
	local side = if rng:NextNumber() < 0.5 then -1 else 1
	for i = 1, steps do
		local h = STEP_MAX * i - rng:NextNumber(0, 0.6)
		local w = rng:NextNumber(6.5, 8.5)
		local d = rng:NextNumber(6.5, 8.5)
		local angle = side * (math.rad(-40) + (i - 1) * math.rad(55))
		local dist = mainW * 0.5 + w * 0.35
		local offset = Vector3.new(math.sin(angle) * dist, 0, math.cos(angle) * dist)
		local stepRot = CFrame.Angles(0, rng:NextNumber(0, math.pi), 0)
		local stepCF = baseCF * CFrame.new(offset + Vector3.new(0, (h + 3) * 0.5 - 3, 0)) * stepRot
		makePart({
			Name = `Step_{i}`,
			Size = Vector3.new(w, h + 3, d),
			CFrame = stepCF,
			Color = rockBase:Lerp(rockDark, rng:NextNumber(0.12, 0.34)),
			Material = Enum.Material.Limestone,
			Parent = model,
		})
		makePart({
			Name = `StepFacet_{i}`,
			ClassName = "WedgePart",
			Size = Vector3.new(w * 0.84, h + 2.4, 2.6),
			CFrame = stepCF * CFrame.new(0, -0.2, d * 0.5 + 1.15) * CFrame.Angles(0, math.pi, 0),
			Color = rockLight,
			Material = Enum.Material.Slate,
			CanCollide = false,
			Parent = model,
		})
		makePart({
			Name = `StepMoss_{i}`,
			Size = Vector3.new(w * 0.96, 0.65, d * 0.96),
			CFrame = baseCF * CFrame.new(offset + Vector3.new(0, h + 0.25, 0)) * stepRot,
			Color = grassBase,
			Material = Enum.Material.Grass,
			MaterialVariant = "GreenHillThickGrass",
			CanCollide = false,
			Parent = model,
		})
	end

	-- Loose faceted rubble at the foot (walk-over height, no collision).
	for r = 1, 4 do
		local a = rng:NextNumber(0, math.pi * 2)
		local dist = mainW * 0.5 + rng:NextNumber(3, 7.5)
		local size = rng:NextNumber(1.3, 2.4)
		makePart({
			Name = `Rubble_{r}`,
			ClassName = if r % 2 == 0 then "WedgePart" else "Part",
			Size = Vector3.new(size, size * 0.75, size * 1.15),
			CFrame = baseCF
				* CFrame.new(math.cos(a) * dist, size * 0.2, math.sin(a) * dist)
				* CFrame.Angles(rng:NextNumber(-0.15, 0.15), rng:NextNumber(0, math.pi * 2), rng:NextNumber(-0.15, 0.15)),
			Color = if r % 2 == 0 then rockLight else rockDark,
			Material = Enum.Material.Limestone,
			CanCollide = false,
			Parent = model,
		})
	end
end

-- Helper: stacked Green Hill carved wooden totem drum column with green mask eyes & optional stone wings.
local function buildTotemColumn(parent: Instance, baseCF: CFrame, height: number, withWings: boolean, namePrefix: string)
	local woodBrown = Color3.fromRGB(138, 78, 34)
	local woodDark = Color3.fromRGB(98, 52, 22)
	local maskGreen = Color3.fromRGB(78, 174, 54)
	local maskGold = Color3.fromRGB(224, 188, 68)
	local wingWhite = Color3.fromRGB(226, 228, 234)

	-- Stepped stone plinth
	makePart({
		Name = `{namePrefix}_Plinth`,
		Size = Vector3.new(6.8, 2.4, 6.8),
		CFrame = baseCF * CFrame.new(0, 1.2 - 3, 0),
		Color = Color3.fromRGB(108, 42, 168),
		Material = Enum.Material.Cobblestone,
		Parent = parent,
	})

	-- Solid stacked cylindrical wooden totem core (prominent collidable pillar flanking wall ends)
	makePart({
		Name = `{namePrefix}_Core`,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(height, 4.8, 4.8),
		CFrame = baseCF * CFrame.new(0, height * 0.5 - 1.0, 0) * CFrame.Angles(0, 0, math.pi * 0.5),
		Color = woodBrown,
		Material = Enum.Material.Wood,
		Parent = parent,
	})

	local drums = math.max(3, math.floor(height / 4.2))
	local stepH = height / drums
	for d = 1, drums do
		local y = -1.0 + (d - 0.5) * stepH
		-- Carved green mask face ring
		makePart({
			Name = `{namePrefix}_Drum_{d}`,
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(stepH * 0.72, 5.2, 5.2),
			CFrame = baseCF * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.pi * 0.5),
			Color = if d % 2 == 1 then maskGreen else woodDark,
			Material = Enum.Material.WoodPlanks,
			CanCollide = false,
			Parent = parent,
		})
		-- Carved totem eye slits on front & back
		for _, zSide in { -1, 1 } do
			for _, xOff in { -0.92, 0.92 } do
				makePart({
					Name = `{namePrefix}_Eye_{d}_{zSide}_{xOff > 0}`,
					Size = Vector3.new(0.68, 0.54, 0.35),
					CFrame = baseCF * CFrame.new(xOff, y + stepH * 0.1, zSide * 2.58),
					Color = maskGold,
					Material = Enum.Material.SmoothPlastic,
					CanCollide = false,
					Parent = parent,
				})
			end
		end
	end

	-- White stone wings on upper totem segment
	if withWings then
		local wingY = height - 4.2
		for _, side in { -1, 1 } do
			makePart({
				Name = `{namePrefix}_Wing_{side}`,
				ClassName = "WedgePart",
				Size = Vector3.new(0.95, 2.5, 5.0),
				CFrame = baseCF
					* CFrame.new(side * 4.4, wingY, 0)
					* CFrame.Angles(0, side * math.pi * 0.5, math.rad(side * -12)),
				Color = wingWhite,
				Material = Enum.Material.Slate,
				CanCollide = false,
				Parent = parent,
			})
		end
	end
end

-- Archetype 2: Carved Green Hill Shrine Ruin with pass-through doorway, faceted stonework,
-- moss trim & winged totem pillars on both ends.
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
	local stone = Color3.fromRGB(154, 72, 224)
	local stoneLight = Color3.fromRGB(184, 108, 248)
	local stoneDark = Color3.fromRGB(108, 42, 168)
	local trim = Color3.fromRGB(54, 168, 52)
	local grassColor = Color3.fromRGB(186, 232, 162)

	local leftWing = makePart({
		Name = "WallL",
		Size = Vector3.new(wingW, height, thick),
		CFrame = baseCF * CFrame.new(-(doorW * 0.5 + wingW * 0.5), height * 0.5 - 3, 0),
		Color = stone,
		Material = Enum.Material.Cobblestone,
		Parent = model,
	})
	model.PrimaryPart = leftWing

	local rightH = height * rng:NextNumber(0.84, 1.0)
	makePart({
		Name = "WallR",
		Size = Vector3.new(wingW, rightH, thick),
		CFrame = baseCF * CFrame.new(doorW * 0.5 + wingW * 0.5, rightH * 0.5 - 3, 0),
		Color = stone,
		Material = Enum.Material.Cobblestone,
		Parent = model,
	})

	-- Stepped plinth bases, recessed relief panels, bevelled broken tops & moss trim per wing
	for _, spec in {
		{ Side = -1, H = height, Tag = "L" },
		{ Side = 1, H = rightH, Tag = "R" },
	} do
		local wx = spec.Side * (doorW * 0.5 + wingW * 0.5)
		makePart({
			Name = `Plinth_{spec.Tag}`,
			Size = Vector3.new(wingW + 1.4, 3.2, thick + 1.6),
			CFrame = baseCF * CFrame.new(wx, -1.4, 0),
			Color = stoneDark,
			Material = Enum.Material.Slate,
			CanCollide = false,
			Parent = model,
		})
		for _, faceZ in { -1, 1 } do
			makePart({
				Name = `Relief_{spec.Tag}_{faceZ}`,
				Size = Vector3.new(math.max(2.5, wingW - 2.6), math.max(5, spec.H - 7), 0.7),
				CFrame = baseCF * CFrame.new(wx, spec.H * 0.5 - 2.6, faceZ * (thick * 0.5 + 0.15)),
				Color = stoneDark,
				Material = Enum.Material.Limestone,
				CanCollide = false,
				Parent = model,
			})
		end
		-- Broken angled crest wedges + GreenHillThickGrass moss cap
		makePart({
			Name = `BrokenCrest_{spec.Tag}`,
			ClassName = "WedgePart",
			Size = Vector3.new(thick, 2.8, wingW * 0.65),
			CFrame = baseCF
				* CFrame.new(wx - spec.Side * wingW * 0.15, spec.H - 1.7, 0)
				* CFrame.Angles(0, spec.Side * math.pi * 0.5, 0),
			Color = stoneLight,
			Material = Enum.Material.Limestone,
			CanCollide = false,
			Parent = model,
		})
		makePart({
			Name = `MossCap_{spec.Tag}`,
			Size = Vector3.new(wingW + 0.5, 0.9, thick + 0.6),
			CFrame = baseCF * CFrame.new(wx, spec.H - 2.7, 0),
			Color = grassColor,
			Material = Enum.Material.Grass,
			MaterialVariant = "GreenHillThickGrass",
			CanCollide = false,
			Parent = model,
		})
	end

	-- Upper lintel over doorway (12.5 studs clearance underneath so runners glide right through!)
	local lintelH = math.max(7, height - 13)
	makePart({
		Name = "Lintel",
		Size = Vector3.new(doorW + 5, lintelH, thick + 1),
		CFrame = baseCF * CFrame.new(0, 12.5 + lintelH * 0.5, 0),
		Color = stoneDark,
		Material = Enum.Material.Concrete,
		Parent = model,
	})
	makePart({
		Name = "LintelMoss",
		Size = Vector3.new(doorW + 4.4, 1.0, thick + 1.4),
		CFrame = baseCF * CFrame.new(0, 12.5 + lintelH + 0.3, 0),
		Color = grassColor,
		Material = Enum.Material.Grass,
		MaterialVariant = "GreenHillThickGrass",
		CanCollide = false,
		Parent = model,
	})

	-- Subtle emerald shrine rune strip along lintel
	makePart({
		Name = "RuneTrim",
		Size = Vector3.new(doorW + 2, 0.9, thick + 1.3),
		CFrame = baseCF * CFrame.new(0, 13.1, 0),
		Color = trim,
		Material = Enum.Material.Neon,
		CanCollide = false,
		CastShadow = false,
		Parent = model,
	})

	-- Winged Green Hill totem pillars flanking the ruin ends (offset cleanly outside wing edges!)
	for _, side in { -1, 1 } do
		buildTotemColumn(
			model,
			baseCF * CFrame.new(side * (span * 0.5 + 1.6), 0, 0),
			height + 3.0,
			true,
			if side < 0 then "PillarL" else "PillarR"
		)
	end
end

-- Archetype 3: high-detail PBR spruce grove (uses ServerStorage.Templates.RealisticPine when present).
local function buildPineGrove(parent: Instance, idx: number, pos: Vector3, rng: Random)
	local model = Instance.new("Model")
	model.Name = `SightGrove_{idx}`
	model.Parent = parent

	local templates = game:GetService("ServerStorage"):FindFirstChild("Templates")
	local pineTemplate = if templates ~= nil then templates:FindFirstChild("RealisticPine") else nil

	local count = rng:NextInteger(1, 2)
	local firstTrunk: BasePart? = nil
	for t = 1, count do
		local ox = if t == 1 then 0 else rng:NextNumber(-13, 13)
		local oz = if t == 1 then 0 else rng:NextNumber(-13, 13)
		local gy = terrainGroundY(pos.X + ox, pos.Z + oz) or pos.Y
		local tPos = Vector3.new(pos.X + ox, gy, pos.Z + oz)

		if pineTemplate ~= nil and pineTemplate:IsA("Model") then
			local sc = rng:NextNumber(0.62, 0.90)
			local pine = pineTemplate:Clone()
			pine.Name = `Pine_{t}`
			pine:ScaleTo(sc)
			local pCF, pSz = pine:GetBoundingBox()
			local deltaY = pine:GetPivot().Position.Y - (pCF.Position.Y - pSz.Y * 0.5)
			pine:PivotTo(CFrame.new(tPos.X, gy + deltaY - 1.2, tPos.Z) * CFrame.Angles(rng:NextNumber(-0.04, 0.04), rng:NextNumber(0, math.pi * 2), rng:NextNumber(-0.04, 0.04)))
			pine.Parent = model

			local colH = 18 * sc
			local colD = 2.6 * sc
			local trunk = makePart({
				Name = `Trunk_{t}`,
				Size = Vector3.new(colH, colD, colD),
				CFrame = CFrame.new(tPos.X, gy + colH * 0.5 - 1.0, tPos.Z) * CFrame.Angles(0, 0, math.pi * 0.5),
				Color = Color3.fromRGB(92, 62, 42),
				Material = Enum.Material.Wood,
				Shape = Enum.PartType.Cylinder,
				Transparency = 1,
				Parent = model,
			})
			trunk.CastShadow = false
			if firstTrunk == nil then
				firstTrunk = trunk
				model.PrimaryPart = trunk
			end
			continue
		end

		local tiers = rng:NextInteger(3, 4)
		local baseW = rng:NextNumber(14, 17)
		local leafColor = Color3.fromRGB(rng:NextInteger(28, 40), rng:NextInteger(88, 112), rng:NextInteger(40, 54))
		local barkColor = Color3.fromRGB(rng:NextInteger(82, 102), rng:NextInteger(54, 68), rng:NextInteger(36, 46))

		-- Solid wooden trunk resting cleanly on the terrain surface (never buried canopies!)
		local trunkH = 7.5
		local trunk = makePart({
			Name = `Trunk_{t}`,
			Size = Vector3.new(trunkH, 3.4, 3.4),
			CFrame = CFrame.new(tPos + Vector3.new(0, trunkH * 0.5 - 2.2, 0)) * CFrame.Angles(0, 0, math.pi * 0.5),
			Color = barkColor,
			Material = Enum.Material.Wood,
			Shape = Enum.PartType.Cylinder,
			Parent = model,
		})
		if firstTrunk == nil then
			firstTrunk = trunk
			model.PrimaryPart = trunk
		end

		local topY = 3.2
		for tier = 1, tiers do
			local tierTop = 3.2 + STEP_MAX * tier - rng:NextNumber(0, 0.35)
			local bottom = if tier == 1 then 2.8 else tierTop - STEP_MAX - 1.1
			local h = tierTop - bottom
			local w = baseW * (1 - (tier - 1) * 0.22)
			local spin = rng:NextNumber(0, math.pi)
			for k = 0, 1 do
				-- Offset k==1 in height & width so no two faces are ever coplanar (eliminates Z-fighting!)
				local wOff = if k == 0 then 0 else -0.16
				local hOff = if k == 0 then 0 else -0.18
				makePart({
					Name = `Canopy_{t}_{tier}_{k}`,
					Size = Vector3.new(w + wOff, h + hOff, w + wOff),
					CFrame = CFrame.new(tPos + Vector3.new(0, bottom + h * 0.5, 0))
						* CFrame.Angles(0, spin + k * math.rad(45), 0),
					Color = if k == 0 then leafColor else leafColor:Lerp(Color3.fromRGB(20, 62, 28), 0.22),
					Material = Enum.Material.Grass,
					Parent = model,
				})
			end
			topY = tierTop
		end

		-- Tapered pine crown tip (two stepped cones, no boxy pillar!)
		for step = 1, 2 do
			local tipW = if step == 1 then 4.6 else 2.2
			local tipH = if step == 1 then 3.2 else 3.4
			local tipY = topY + (if step == 1 then 1.4 else 4.2)
			local tip = makePart({
				Name = `Tip_{t}_{step}`,
				Size = Vector3.new(tipW, tipH, tipW),
				CFrame = CFrame.new(tPos + Vector3.new(0, tipY, 0)) * CFrame.Angles(0, math.rad(22 + step * 35), 0),
				Color = leafColor:Lerp(Color3.fromRGB(22, 74, 34), 0.15 * step),
				Material = Enum.Material.Grass,
				CanCollide = false,
				Parent = model,
			})
			tip.CanQuery = false
			tip.CanTouch = false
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
