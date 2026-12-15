--!strict
--[[
	WildfireController (client, Arena only)
	Spreads a purely cosmetic, realistic multi-variation forest wildfire across the Green Hill
	Arena as Survivors restore Emeralds/Altars (RestoredAltars: 0..7):

	- ZERO damage to anyone (no server hooks, CanCollide=false, CanTouch=false, CanQuery=false).
	- 5 realistic fire variations anchored to logical flammable hosts (grounded via Terrain raycast):
	    1) TreeBlaze     - roaring flame tongues climbing tall spruce & palm trunks + heavy dark smoke
	    2) FallenLogFire - wide low crackling fire beds hugging fallen palm logs & broken bridge planks
	    3) BrushFire     - fast orange-red brush flames on real bushes, ferns & greenery patches
	    4) SmolderPatch  - glowing red embers & creeping smoke rings around restored altars
	    5) CanopyTorch   - dramatic blazing treetop torches in late-stage inferno (4+ altars)
	- Map-wide towering wildfire smoke plumes (up to 20 high-altitude 160-240 stud pillars) visible
	  from ANY point on the Arena, underlit amber-orange by the burning forest below.
	- Progressive Grass Yellowing: smoothly parches both Terrain Grass/LeafyGrass (and 3D grass
	  blades) AND every GreenHillThickGrass striped terrace/loop/fringe part from lush green to
	  scorched golden-yellow as the wildfire spreads (0..7 altars).
	- Realistic 3D spatial campfire/wildfire crackle audio on the 4 closest active fires + rising
	  global distant wildfire roar bed routed into SoundService.Master.Ambience.
	- Seamless Burning-Forest Sky Dome (Sonic.EXE Hide and Seek fiery inferno feel):
	  tall 24-segment vertical panorama copying the upper crimson smoky sky smoothly upward with
	  vertical UIGradient alpha feathers + soft radial overhead smoke-cloud zenith discs (ZERO flat
	  ceiling box and ZERO seam!) blending directly into red volumetric Terrain.Clouds & Atmosphere.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local WildfireController = {}

type FireKind = "TreeBlaze" | "FallenLogFire" | "BrushFire" | "SmolderPatch" | "CanopyTorch"

type FireSpot = {
	Position: Vector3,
	CFrame: CFrame,
	Kind: FireKind,
	Scale: number,
	BoxSize: Vector3,
	BaseOrder: number,
	Priority: number,
	Node: Part?,
	Fire: Fire?,
	FlameEmitter: ParticleEmitter?,
	Smoke: ParticleEmitter?,
	Sparks: ParticleEmitter?,
	Light: PointLight?,
	Active: boolean,
	FlickerSeed: number,
}

type MegaPlume = {
	Position: Vector3,
	Scale: number,
	BaseOrder: number,
	Priority: number,
	Node: Part?,
	Emitter: ParticleEmitter?,
	SmokeBeam: Beam?,
	Active: boolean,
}

type GrassTarget = {
	Part: BasePart,
	OrigColor: Color3,
	ScorchedColor: Color3,
}

local EMERALS_REQUIRED = GameConfigs.Match.EmeraldsRequired
local STAGE_COUNTS = { 16, 32, 52, 76, 102, 130, 156 }
local PLUME_STAGE_COUNTS = { 3, 6, 9, 12, 15, 18, 20 }
local MAX_NEAR_LIGHTS = 12
local LIGHT_MAX_DIST = 130
local MAX_FIRE_AUDIO_SOURCES = 4
local FIRE_AUDIO_MAX_DIST = 82
local UPDATE_INTERVAL = 0.22

local EMBER_TEXTURE = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE_TEXTURE = "rbxasset://textures/particles/smoke_main.dds"
local FLAME_TEXTURE = "rbxasset://textures/particles/fire_main.dds"

-- Verified Creator Store campfire/fire crackle loops & Sonic.EXE burning-forest sky horizon
local FIRE_SOUND_PRIMARY = "rbxassetid://109494611784143" -- Kaminfeuer crackling fire loop
local FIRE_SOUND_SECONDARY = "rbxassetid://129063377440875" -- Lagerfeuer campfire crackle loop
local BURNING_SKY_TEXTURE = "rbxassetid://125829833344282" -- Sonic.EXE Hide and Seek burning forest horizon

local started = false
local spots: { FireSpot } = {}
local megaPlumes: { MegaPlume } = {}
local seenSources: { [Instance]: boolean } = {}
local spotRng = Random.new(19910623)
local vfxFolder: Folder? = nil
local emberPart: Part? = nil
local emberEmitter: ParticleEmitter? = nil
local lastRestoredCount = -1
local lastAltarMask = ""
local currentFireIntensity = 0 -- 0..1 target
local smoothSkyAlpha = 0 -- 0..1 smoothly blended burning skybox visibility
local smoothGrassScorch = 0 -- 0..1 smoothly blended grass yellowing
local lastAppliedScorch = -1
local skyClock = 0

-- Cached grass parts & original Terrain grass colors for progressive wildfire yellowing
local grassParts: { GrassTarget } = {}
local seenGrassParts: { [BasePart]: boolean } = {}
local origTerrainGrass: Color3? = nil
local origTerrainLeafyGrass: Color3? = nil
local SCORCHED_TERRAIN_GRASS = Color3.fromRGB(255, 106, 22) -- multiplies with green ColorMap -> golden-yellow scorched grass!
local SCORCHED_TERRAIN_LEAFY = Color3.fromRGB(235, 92, 18)

-- Spatial 3D fire crackle audio pool + global distant wildfire roar
type FireAudioSlot = {
	Part: Part,
	Sound: Sound,
}
local audioSlots: { FireAudioSlot } = {}
local globalRoarSound: Sound? = nil

-- Seamless Burning-Forest Sky Dome (24-segment smooth tall cylinder + soft radial overhead cloud zenith!)
local SKY_SEGMENTS = 24
local SKY_RADIUS = 590
local SKY_HEIGHT = 820
local skyDomeModel: Folder? = nil
type SkyPanelEntry = {
	Part: Part,
	Gui: SurfaceGui,
	HorizonImg: ImageLabel,
	UpperSkyImg: ImageLabel,
	GlowImg: ImageLabel,
	Angle: number,
}
type ZenithCloudEntry = {
	Part: Part,
	Gui: SurfaceGui,
	Image: ImageLabel,
	HeightOffset: number,
	SpinSpeed: number,
	Phase: number,
	MaxAlpha: number,
}
local skyPanels: { SkyPanelEntry } = {}
local zenithClouds: { ZenithCloudEntry } = {}

local terrainRP = RaycastParams.new()
terrainRP.FilterType = Enum.RaycastFilterType.Include
terrainRP.FilterDescendantsInstances = { workspace.Terrain }

local function getAmbienceBus(): SoundGroup?
	local master = SoundService:FindFirstChild("Master")
	if master ~= nil then
		local amb = master:FindFirstChild("Ambience")
		if amb ~= nil and amb:IsA("SoundGroup") then
			return amb
		end
	end
	local direct = SoundService:FindFirstChild("Ambience")
	return if direct ~= nil and direct:IsA("SoundGroup") then direct else nil
end

local function groundY(x: number, z: number, fallbackY: number): number
	local hit = workspace:Raycast(Vector3.new(x, 220, z), Vector3.new(0, -340, 0), terrainRP)
	if hit ~= nil and hit.Material ~= Enum.Material.Water then
		return hit.Position.Y
	end
	return fallbackY
end

local function isOverWater(x: number, z: number): boolean
	local hit = workspace:Raycast(Vector3.new(x, 220, z), Vector3.new(0, -340, 0), terrainRP)
	return hit ~= nil and hit.Material == Enum.Material.Water
end

local function getRestoredState(): (number, { Vector3 }, string)
	local completedPositions: { Vector3 } = {}
	local maskParts: { string } = {}
	local altarsFolder = workspace:FindFirstChild(GameConfigs.World.Altars)
	if altarsFolder ~= nil then
		for _, altar in altarsFolder:GetChildren() do
			if altar:GetAttribute("Completed") == true then
				table.insert(maskParts, altar.Name)
				local pos: Vector3? = nil
				if altar:IsA("Model") then
					pos = altar:GetPivot().Position
				elseif altar:IsA("BasePart") then
					pos = altar.Position
				end
				if pos ~= nil then
					table.insert(completedPositions, pos)
				end
			end
		end
	end
	table.sort(maskParts)
	local attrCount = workspace:GetAttribute("RestoredAltars")
	local countFromAttr = if type(attrCount) == "number" then math.floor(attrCount) else 0
	local count = math.max(countFromAttr, #completedPositions)
	return math.clamp(count, 0, EMERALS_REQUIRED), completedPositions, table.concat(maskParts, ",")
end

local function ensureVfxFolder(): Folder
	if vfxFolder ~= nil and vfxFolder.Parent ~= nil then
		return vfxFolder
	end
	local cam = workspace.CurrentCamera
	local existing = if cam then cam:FindFirstChild("ArenaWildfireVFX") else nil
	if existing ~= nil and existing:IsA("Folder") then
		vfxFolder = existing
		return existing
	end
	local f = Instance.new("Folder")
	f.Name = "ArenaWildfireVFX"
	f.Parent = cam or workspace
	vfxFolder = f
	return f
end

--------------------------------------------------------------------------------
-- Progressive Grass Yellowing (Terrain Grass + GreenHillThickGrass parts)
--------------------------------------------------------------------------------

local function computeScorchedGrassColor(orig: Color3): Color3
	local _h, _s, v = orig:ToHSV()
	-- GreenHillThickGrass uses a green ColorMap (94849034155504); multiplying by warm fiery amber-orange
	-- (H ~ 0.068) cancels the excess green channel and renders vivid golden-yellow scorched grass
	-- while preserving each part's original light/dark stripe brightness!
	local targetH = 0.068 + math.clamp((v - 0.55) * 0.02, -0.01, 0.01)
	local targetS = 0.90
	local targetV = math.clamp(v * 1.06 + 0.04, 0.48, 1.0)
	return Color3.fromHSV(targetH, targetS, targetV)
end

local function collectGrassParts(): number
	local added = 0
	local roots = { "ArenaGeometry", "ArenaVerticality", "Loops", "Barriers", "ArenaDressing", "ArenaSightlineBlockers" }
	for _, rootName in roots do
		local root = workspace:FindFirstChild(rootName)
		if root ~= nil then
			for _, desc in root:GetDescendants() do
				if desc:IsA("BasePart") and not seenGrassParts[desc] then
					local isGrassVariant = desc.MaterialVariant == "GreenHillThickGrass"
					local isGrassMat = desc.Material == Enum.Material.Grass or desc.Material == Enum.Material.LeafyGrass
					local isGreenish = false
					if isGrassMat then
						local h, s, _v = desc.Color:ToHSV()
						isGreenish = h >= 0.17 and h <= 0.45 and s >= 0.18
					end
					if isGrassVariant or isGreenish then
						seenGrassParts[desc] = true
						local orig = desc.Color
						table.insert(grassParts, {
							Part = desc,
							OrigColor = orig,
							ScorchedColor = computeScorchedGrassColor(orig),
						})
						added += 1
					end
				end
			end
		end
	end
	return added
end

local function applyGrassScorch(t: number, force: boolean)
	local clamped = math.clamp(t, 0, 1)
	if not force and math.abs(clamped - lastAppliedScorch) < 0.015 then
		return
	end
	lastAppliedScorch = clamped

	-- Soft ease-out curve so grass starts noticeably yellowing by 2-3 altars and turns dry golden-yellow by 6-7!
	local factor = clamped ^ 0.85

	if origTerrainGrass ~= nil then
		workspace.Terrain:SetMaterialColor(Enum.Material.Grass, origTerrainGrass:Lerp(SCORCHED_TERRAIN_GRASS, factor))
	end
	if origTerrainLeafyGrass ~= nil then
		workspace.Terrain:SetMaterialColor(
			Enum.Material.LeafyGrass,
			origTerrainLeafyGrass:Lerp(SCORCHED_TERRAIN_LEAFY, factor)
		)
	end

	for i = #grassParts, 1, -1 do
		local entry = grassParts[i]
		if entry.Part.Parent == nil then
			table.remove(grassParts, i)
		else
			entry.Part.Color = entry.OrigColor:Lerp(entry.ScorchedColor, factor)
		end
	end
end

--------------------------------------------------------------------------------
-- Logical multi-variation fire spot & towering map-wide smoke plume discovery
--------------------------------------------------------------------------------

local function tryAddMegaPlume(pos: Vector3, scale: number, baseOrder: number)
	if #megaPlumes >= 24 then
		return
	end
	if isOverWater(pos.X, pos.Z) then
		return
	end
	-- Keep towering smoke pillars cleanly spread across the whole Arena skyline (min 56 studs apart)
	for _, existing in megaPlumes do
		local dx = existing.Position.X - pos.X
		local dz = existing.Position.Z - pos.Z
		if dx * dx + dz * dz < 56 * 56 then
			return
		end
	end
	table.insert(megaPlumes, {
		Position = pos,
		Scale = scale,
		BaseOrder = baseOrder,
		Priority = 1000,
		Node = nil,
		Emitter = nil,
		SmokeBeam = nil,
		Active = false,
	})
end

local function collectFireSpots(): number
	local added = 0
	local rng = spotRng

	local function addSpot(source: Instance, cf: CFrame, kind: FireKind, scale: number, boxSize: Vector3?)
		if #spots >= 180 then
			return
		end
		local pos = cf.Position
		-- Never ignite spots underwater!
		if kind ~= "CanopyTorch" and isOverWater(pos.X, pos.Z) then
			return
		end
		-- Keep organic spacing between nearby fire sources (CanopyTorch can sit above its trunk)
		local minSpace = if kind == "CanopyTorch" then 18 elseif kind == "FallenLogFire" then 10 else 12
		for _, existing in spots do
			if (existing.Position - pos).Magnitude < minSpace then
				return
			end
		end
		table.insert(spots, {
			Position = pos,
			CFrame = cf,
			Kind = kind,
			Scale = scale,
			BoxSize = boxSize or Vector3.new(2.5, 1.5, 2.5),
			BaseOrder = rng:NextNumber(0, 850) + (if kind == "CanopyTorch" then 240 else 0),
			Priority = 1000,
			Node = nil,
			Fire = nil,
			FlameEmitter = nil,
			Smoke = nil,
			Sparks = nil,
			Light = nil,
			Active = false,
			FlickerSeed = rng:NextNumber(0, 62.8),
		})
		seenSources[source] = true
		added += 1
	end

	-- 1. Fallen Palm Log Barriers -> wide crackling FallenLogFire hugging the wood!
	local barriers = workspace:FindFirstChild("Barriers")
	if barriers ~= nil then
		for _, b in barriers:GetChildren() do
			if not seenSources[b] and b:IsA("BasePart") then
				local vis = b:FindFirstChild("GreenHillBarrierVisual")
				local logBody = if vis then vis:FindFirstChild("PalmLogBody") else nil
				if logBody ~= nil and logBody:IsA("BasePart") then
					addSpot(
						b,
						logBody.CFrame * CFrame.new(0, logBody.Size.Y * 0.45, 0),
						"FallenLogFire",
						rng:NextNumber(0.95, 1.25),
						Vector3.new(math.max(4, logBody.Size.X * 0.72), 1.0, 2.0)
					)
				else
					seenSources[b] = true
				end
			end
		end
	end

	-- 2. Collapsed broken wooden bridge (SkyBridge_South) -> atmospheric burning wreckage!
	local av = workspace:FindFirstChild("ArenaVerticality")
	if av ~= nil then
		local bs = av:FindFirstChild("SkyBridge_South")
		local bt = if bs
			then bs:FindFirstChild("GreenHillBridge") and bs.GreenHillBridge:FindFirstChild("BrokenTail")
			else nil
		if bt ~= nil and not seenSources[bt] then
			seenSources[bt] = true
			for _, logName in { "TailLog_3", "TailLog_8" } do
				local tl = bt:FindFirstChild(logName)
				if tl ~= nil and tl:IsA("BasePart") then
					addSpot(tl, tl.CFrame * CFrame.new(0, 0.8, 0), "FallenLogFire", 1.15, Vector3.new(7.5, 1.2, 2.0))
					tryAddMegaPlume(tl.Position + Vector3.new(0, 4, 0), 1.0, rng:NextNumber(0, 350))
				end
			end
		end
	end

	-- 3. Realistic PBR Spruce Pines (SightGrove_*) -> trunk TreeBlaze + upper CanopyTorch + towering MegaPlume!
	local sb = workspace:FindFirstChild("ArenaSightlineBlockers")
	if sb ~= nil then
		for _, m in sb:GetChildren() do
			if not seenSources[m] and m:IsA("Model") and string.sub(m.Name, 1, 11) == "SightGrove_" then
				seenSources[m] = true
				local p = m:GetPivot().Position
				local gy = groundY(p.X, p.Z, p.Y)
				addSpot(m, CFrame.new(p.X, gy + 2.2, p.Z), "TreeBlaze", rng:NextNumber(1.15, 1.48), Vector3.new(3.2, 4.5, 3.2))
				if rng:NextNumber() < 0.48 then
					addSpot(m, CFrame.new(p.X, gy + 15.5, p.Z), "CanopyTorch", rng:NextNumber(1.1, 1.4), Vector3.new(4.0, 3.0, 4.0))
				end
				tryAddMegaPlume(Vector3.new(p.X, gy + 14, p.Z), rng:NextNumber(0.95, 1.28), rng:NextNumber(0, 420))
			end
		end
	end

	-- 4. Tropical Palms, Dark Clusters & Bushes in GreenHillDecor
	local geom = workspace:FindFirstChild("ArenaGeometry")
	local gh = if geom then geom:FindFirstChild("GreenHillDecor") else nil
	if gh ~= nil then
		for _, d in gh:GetChildren() do
			if not seenSources[d] and d:IsA("BasePart") then
				seenSources[d] = true
				if string.find(d.Name, "GH_Palm", 1, true) ~= nil then
					local gy = groundY(d.Position.X, d.Position.Z, d.Position.Y - d.Size.Y * 0.5)
					addSpot(d, CFrame.new(d.Position.X, gy + 1.8, d.Position.Z), "TreeBlaze", rng:NextNumber(0.95, 1.28), Vector3.new(2.2, 4.0, 2.2))
					if rng:NextNumber() < 0.38 then
						local topY = d.Position.Y + d.Size.Y * 0.36
						addSpot(d, CFrame.new(d.Position.X, topY, d.Position.Z), "CanopyTorch", rng:NextNumber(1.0, 1.32), Vector3.new(4.5, 2.5, 4.5))
					end
					tryAddMegaPlume(Vector3.new(d.Position.X, gy + 16, d.Position.Z), rng:NextNumber(0.9, 1.25), rng:NextNumber(80, 520))
				elseif string.find(d.Name, "GH_DarkCluster", 1, true) ~= nil then
					local gy = groundY(d.Position.X, d.Position.Z, d.Position.Y)
					addSpot(d, CFrame.new(d.Position.X, gy + 1.6, d.Position.Z), "BrushFire", rng:NextNumber(1.25, 1.55), Vector3.new(6.0, 2.0, 6.0))
				elseif string.find(d.Name, "GH_Bush", 1, true) ~= nil or string.find(d.Name, "GH_Fern", 1, true) ~= nil then
					local gy = groundY(d.Position.X, d.Position.Z, d.Position.Y)
					addSpot(d, CFrame.new(d.Position.X, gy + 0.8, d.Position.Z), "BrushFire", rng:NextNumber(0.85, 1.15), Vector3.new(3.5, 1.2, 3.5))
				end
			end
		end
	end

	-- 5. Ground bushes & greenery in ArenaDressing.Greenery
	local dressing = workspace:FindFirstChild("ArenaDressing")
	local greenery = if dressing then dressing:FindFirstChild("Greenery") else nil
	if greenery ~= nil then
		for _, d in greenery:GetChildren() do
			if not seenSources[d] and d:IsA("BasePart") then
				seenSources[d] = true
				if rng:NextNumber() < 0.35 then
					local gy = groundY(d.Position.X, d.Position.Z, d.Position.Y)
					addSpot(d, CFrame.new(d.Position.X, gy + 0.65, d.Position.Z), "BrushFire", rng:NextNumber(0.78, 1.08), Vector3.new(3.0, 1.0, 3.0))
				end
			end
		end
	end

	-- 6. Smoldering ground rings around each Altar (well outside interact radius!) + nearby smoke column
	local altarsFolder = workspace:FindFirstChild(GameConfigs.World.Altars)
	if altarsFolder ~= nil then
		for _, altar in altarsFolder:GetChildren() do
			if not seenSources[altar] then
				local pos = if altar:IsA("Model")
					then altar:GetPivot().Position
					elseif altar:IsA("BasePart") then altar.Position
					else nil
				if pos ~= nil then
					seenSources[altar] = true
					for j = 1, 2 do
						local ang = rng:NextNumber(0, math.pi * 2)
						local r = rng:NextNumber(16, 23)
						local sx, sz = pos.X + math.cos(ang) * r, pos.Z + math.sin(ang) * r
						local gy = groundY(sx, sz, pos.Y - 1.5)
						addSpot(altar, CFrame.new(sx, gy + 0.5, sz), "SmolderPatch", rng:NextNumber(0.9, 1.2), Vector3.new(4.2, 0.8, 4.2))
						if j == 1 then
							tryAddMegaPlume(Vector3.new(sx, gy + 6, sz), rng:NextNumber(0.9, 1.15), rng:NextNumber(0, 260))
						end
					end
				end
			end
		end
	end

	return added
end

--------------------------------------------------------------------------------
-- Towering Map-Wide Visible Wildfire Smoke Plumes (160-240 studs tall!)
--------------------------------------------------------------------------------

local function createMegaPlumeVisuals(plume: MegaPlume)
	if plume.Node ~= nil and plume.Node.Parent ~= nil then
		return
	end
	local node = Instance.new("Part")
	node.Name = "WildfireMegaSmokePlume"
	node.Anchored = true
	node.CanCollide = false
	node.CanTouch = false
	node.CanQuery = false
	node.CastShadow = false
	node.Transparency = 1
	node.Size = Vector3.new(10, 4, 10)
	node.CFrame = CFrame.new(plume.Position)

	local s = plume.Scale
	local em = Instance.new("ParticleEmitter")
	em.Name = "MegaSmokePlume"
	em.Texture = SMOKE_TEXTURE
	em.Shape = Enum.ParticleEmitterShape.Cylinder
	em.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	-- Underlit fiery amber-orange at the burning canopy, thickening into bold dark billowing smoke visible across the whole map!
	em.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(245, 118, 32)),
		ColorSequenceKeypoint.new(0.20, Color3.fromRGB(108, 42, 22)),
		ColorSequenceKeypoint.new(0.52, Color3.fromRGB(32, 18, 18)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 10, 12)),
	})
	em.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 16 * s),
		NumberSequenceKeypoint.new(0.30, 38 * s),
		NumberSequenceKeypoint.new(0.70, 58 * s),
		NumberSequenceKeypoint.new(1, 76 * s),
	})
	em.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.10, 0.24),
		NumberSequenceKeypoint.new(0.66, 0.38),
		NumberSequenceKeypoint.new(1, 1),
	})
	em.Lifetime = NumberRange.new(11.0, 16.0)
	em.Speed = NumberRange.new(18.0, 26.0)
	em.SpreadAngle = Vector2.new(16, 16)
	em.Acceleration = Vector3.new(4.2, 2.5, 2.0) -- tall rising diagonal wildfire wind drift (200-320 studs high!)
	em.Rotation = NumberRange.new(0, 360)
	em.RotSpeed = NumberRange.new(-14, 14)
	em.LightInfluence = 0.20 -- always readable at night & catches wildfire glow
	em.LightEmission = 0.06
	em.Rate = 4.2
	em.Enabled = false
	em.Parent = node

	-- Hybrid zero-cull rising volumetric smoke Beam: guarantees towering wildfire smoke columns
	-- remain 100% visible from ANY point on the map (even 500+ studs away where particles thin out)!
	local attBot = Instance.new("Attachment")
	attBot.Name = "SmokeBase"
	attBot.Position = Vector3.new(0, 0, 0)
	attBot.Parent = node

	local plumeHeight = 165 * s
	local attTop = Instance.new("Attachment")
	attTop.Name = "SmokeTop"
	attTop.Position = Vector3.new(26 * s, plumeHeight, 12 * s) -- leans with the hot wildfire wind
	attTop.Parent = node

	local beam = Instance.new("Beam")
	beam.Name = "LongRangeSmokeColumn"
	beam.Attachment0 = attBot
	beam.Attachment1 = attTop
	beam.FaceCamera = true
	beam.Texture = SMOKE_TEXTURE
	beam.TextureMode = Enum.TextureMode.Wrap
	beam.TextureLength = 42 * s
	beam.TextureSpeed = 0.55 -- rises continuously upward!
	beam.Width0 = 18 * s
	beam.Width1 = 64 * s
	beam.CurveSize0 = 12 * s
	beam.CurveSize1 = -16 * s
	beam.Segments = 12
	beam.LightInfluence = 0.25
	beam.LightEmission = 0.04
	beam.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.0, Color3.fromRGB(220, 96, 28)),
		ColorSequenceKeypoint.new(0.18, Color3.fromRGB(72, 30, 18)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(20, 14, 14)),
		ColorSequenceKeypoint.new(1.0, Color3.fromRGB(12, 8, 10)),
	})
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 1.0),
		NumberSequenceKeypoint.new(0.12, 0.36),
		NumberSequenceKeypoint.new(0.62, 0.44),
		NumberSequenceKeypoint.new(0.88, 0.72),
		NumberSequenceKeypoint.new(1.0, 1.0),
	})
	beam.Enabled = false
	beam.Parent = node

	node.Parent = ensureVfxFolder()
	plume.Node = node
	plume.Emitter = em
	plume.SmokeBeam = beam
end

local function setMegaPlumeActive(plume: MegaPlume, active: boolean, intensity: number)
	local wasActive = plume.Active
	plume.Active = active
	if active then
		createMegaPlumeVisuals(plume)
		if plume.Emitter ~= nil then
			plume.Emitter.Rate = 3.6 + 2.8 * intensity
			plume.Emitter.Enabled = true
			if not wasActive then
				plume.Emitter:Emit(10)
			end
		end
		if plume.SmokeBeam ~= nil then
			plume.SmokeBeam.Enabled = true
		end
	else
		if plume.Emitter ~= nil then
			plume.Emitter.Enabled = false
		end
		if plume.SmokeBeam ~= nil then
			plume.SmokeBeam.Enabled = false
		end
	end
end

--------------------------------------------------------------------------------
-- Multi-variation believable local fire VFX builders
--------------------------------------------------------------------------------

local function createSpotVisuals(spot: FireSpot)
	if spot.Node ~= nil and spot.Node.Parent ~= nil then
		return
	end

	local node = Instance.new("Part")
	node.Name = "Wildfire_" .. spot.Kind
	node.Anchored = true
	node.CanCollide = false
	node.CanTouch = false
	node.CanQuery = false
	node.CastShadow = false
	node.Transparency = 1
	node.Size = spot.BoxSize
	node.CFrame = spot.CFrame

	local s = spot.Scale

	-- 1) Primary realistic ParticleEmitter flame tongues
	local flame = Instance.new("ParticleEmitter")
	flame.Name = "FlameTongues"
	flame.Texture = FLAME_TEXTURE
	flame.Shape = Enum.ParticleEmitterShape.Box
	flame.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	flame.LightEmission = 0.95
	flame.LightInfluence = 0.06
	flame.Rotation = NumberRange.new(0, 360)
	flame.RotSpeed = NumberRange.new(-40, 40)
	flame.Enabled = false

	-- 2) Core Roblox Fire (adds volumetric warm glow core on larger blazes)
	local fire: Fire? = nil
	if spot.Kind ~= "SmolderPatch" then
		local f = Instance.new("Fire")
		f.Name = "FlameCore"
		f.Enabled = false
		f.Parent = node
		fire = f
	end

	-- 3) Smoke plume tailored to fire type (visible amber-underlit rising smoke!)
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "WildfireSmoke"
	smoke.Texture = SMOKE_TEXTURE
	smoke.Shape = Enum.ParticleEmitterShape.Box
	smoke.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	smoke.Rotation = NumberRange.new(0, 360)
	smoke.RotSpeed = NumberRange.new(-22, 22)
	smoke.LightInfluence = 0.35
	smoke.LightEmission = 0.06
	smoke.Enabled = false

	-- 4) Rising glowing sparks & embers
	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "WildfireSparks"
	sparks.Texture = EMBER_TEXTURE
	sparks.Shape = Enum.ParticleEmitterShape.Box
	sparks.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	sparks.LightEmission = 1
	sparks.Enabled = false

	if spot.Kind == "TreeBlaze" then
		flame.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 236, 138)),
			ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 132, 24)),
			ColorSequenceKeypoint.new(0.75, Color3.fromRGB(220, 36, 8)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(95, 14, 6)),
		})
		flame.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 2.4 * s),
			NumberSequenceKeypoint.new(0.35, 4.1 * s),
			NumberSequenceKeypoint.new(0.85, 2.3 * s),
			NumberSequenceKeypoint.new(1, 0.3),
		})
		flame.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.22),
			NumberSequenceKeypoint.new(0.65, 0.34),
			NumberSequenceKeypoint.new(1, 1),
		})
		flame.Lifetime = NumberRange.new(0.75, 1.4)
		flame.Speed = NumberRange.new(6.0, 12.0)
		flame.SpreadAngle = Vector2.new(16, 16)
		flame.Acceleration = Vector3.new(1.8, 6.2, 0.9)
		flame.Rate = 18

		if fire ~= nil then
			fire.Color = Color3.fromRGB(255, 158, 36)
			fire.SecondaryColor = Color3.fromRGB(245, 42, 10)
			fire.Size = math.clamp(9.0 * s, 6, 15)
			fire.Heat = math.clamp(12.5 * s, 8, 17)
		end

		smoke.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(132, 58, 26)),
			ColorSequenceKeypoint.new(0.35, Color3.fromRGB(36, 22, 20)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 12, 14)),
		})
		smoke.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 5.0 * s),
			NumberSequenceKeypoint.new(0.45, 15.0 * s),
			NumberSequenceKeypoint.new(1, 27.0 * s),
		})
		smoke.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.16, 0.48),
			NumberSequenceKeypoint.new(0.75, 0.68),
			NumberSequenceKeypoint.new(1, 1),
		})
		smoke.Lifetime = NumberRange.new(5.2, 8.5)
		smoke.Speed = NumberRange.new(7.5, 13.0)
		smoke.SpreadAngle = Vector2.new(20, 20)
		smoke.Acceleration = Vector3.new(3.2, 2.8, 1.6)
		smoke.Rate = 4.4

	elseif spot.Kind == "FallenLogFire" then
		flame.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 152)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 142, 30)),
			ColorSequenceKeypoint.new(0.85, Color3.fromRGB(215, 40, 10)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 14, 8)),
		})
		flame.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.7 * s),
			NumberSequenceKeypoint.new(0.4, 2.9 * s),
			NumberSequenceKeypoint.new(1, 0.25),
		})
		flame.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(0.7, 0.4),
			NumberSequenceKeypoint.new(1, 1),
		})
		flame.Lifetime = NumberRange.new(0.55, 1.05)
		flame.Speed = NumberRange.new(3.2, 6.8)
		flame.SpreadAngle = Vector2.new(24, 24)
		flame.Acceleration = Vector3.new(1.2, 4.5, 0.6)
		flame.Rate = 22

		if fire ~= nil then
			fire.Color = Color3.fromRGB(255, 168, 46)
			fire.SecondaryColor = Color3.fromRGB(238, 52, 12)
			fire.Size = math.clamp(6.0 * s, 4.5, 9.5)
			fire.Heat = math.clamp(7.5 * s, 5, 11)
		end

		smoke.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(110, 54, 28)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(36, 24, 22)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 16, 18)),
		})
		smoke.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 3.6 * s),
			NumberSequenceKeypoint.new(0.55, 10.5 * s),
			NumberSequenceKeypoint.new(1, 18.0 * s),
		})
		smoke.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.56),
			NumberSequenceKeypoint.new(1, 1),
		})
		smoke.Lifetime = NumberRange.new(3.8, 6.2)
		smoke.Speed = NumberRange.new(4.5, 8.5)
		smoke.SpreadAngle = Vector2.new(26, 26)
		smoke.Acceleration = Vector3.new(2.4, 2.0, 1.2)
		smoke.Rate = 3.6

	elseif spot.Kind == "CanopyTorch" then
		flame.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 224, 104)),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 102, 20)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 20, 6)),
		})
		flame.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 3.4 * s),
			NumberSequenceKeypoint.new(0.5, 5.6 * s),
			NumberSequenceKeypoint.new(1, 0.6),
		})
		flame.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.22),
			NumberSequenceKeypoint.new(0.65, 0.4),
			NumberSequenceKeypoint.new(1, 1),
		})
		flame.Lifetime = NumberRange.new(0.85, 1.6)
		flame.Speed = NumberRange.new(6.8, 13.5)
		flame.SpreadAngle = Vector2.new(26, 26)
		flame.Acceleration = Vector3.new(3.5, 5.2, 1.5)
		flame.Rate = 16

		if fire ~= nil then
			fire.Color = Color3.fromRGB(255, 142, 26)
			fire.SecondaryColor = Color3.fromRGB(255, 32, 8)
			fire.Size = math.clamp(11.5 * s, 8, 16)
			fire.Heat = math.clamp(14 * s, 10, 18)
		end

		smoke.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(152, 64, 24)),
			ColorSequenceKeypoint.new(0.35, Color3.fromRGB(40, 22, 18)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 12, 14)),
		})
		smoke.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 7.5 * s),
			NumberSequenceKeypoint.new(0.5, 19.0 * s),
			NumberSequenceKeypoint.new(1, 32.0 * s),
		})
		smoke.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.18, 0.48),
			NumberSequenceKeypoint.new(1, 1),
		})
		smoke.Lifetime = NumberRange.new(5.8, 9.2)
		smoke.Speed = NumberRange.new(8.5, 14.0)
		smoke.SpreadAngle = Vector2.new(22, 22)
		smoke.Acceleration = Vector3.new(4.2, 2.8, 2.0)
		smoke.Rate = 4.2

	elseif spot.Kind == "SmolderPatch" then
		flame.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 145, 34)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(200, 30, 8)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(68, 10, 6)),
		})
		flame.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.2 * s),
			NumberSequenceKeypoint.new(0.5, 1.9 * s),
			NumberSequenceKeypoint.new(1, 0.2),
		})
		flame.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(0.7, 0.62),
			NumberSequenceKeypoint.new(1, 1),
		})
		flame.Lifetime = NumberRange.new(0.45, 0.85)
		flame.Speed = NumberRange.new(1.5, 3.8)
		flame.SpreadAngle = Vector2.new(35, 35)
		flame.Acceleration = Vector3.new(0.8, 2.5, 0.5)
		flame.Rate = 10

		smoke.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(98, 46, 26)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 18, 20)),
		})
		smoke.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 4.0 * s),
			NumberSequenceKeypoint.new(0.6, 10.5 * s),
			NumberSequenceKeypoint.new(1, 16.5 * s),
		})
		smoke.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.54),
			NumberSequenceKeypoint.new(1, 1),
		})
		smoke.Lifetime = NumberRange.new(4.0, 6.8)
		smoke.Speed = NumberRange.new(3.0, 6.2)
		smoke.SpreadAngle = Vector2.new(34, 34)
		smoke.Acceleration = Vector3.new(2.2, 1.6, 1.0)
		smoke.Rate = 4.2

	else -- BrushFire
		flame.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 224, 112)),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 112, 22)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(182, 24, 8)),
		})
		flame.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.9 * s),
			NumberSequenceKeypoint.new(0.45, 3.2 * s),
			NumberSequenceKeypoint.new(1, 0.25),
		})
		flame.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.22),
			NumberSequenceKeypoint.new(0.7, 0.42),
			NumberSequenceKeypoint.new(1, 1),
		})
		flame.Lifetime = NumberRange.new(0.55, 1.05)
		flame.Speed = NumberRange.new(3.8, 8.0)
		flame.SpreadAngle = Vector2.new(28, 28)
		flame.Acceleration = Vector3.new(1.6, 4.8, 0.9)
		flame.Rate = 16

		if fire ~= nil then
			fire.Color = Color3.fromRGB(255, 150, 32)
			fire.SecondaryColor = Color3.fromRGB(245, 40, 10)
			fire.Size = math.clamp(6.8 * s, 5.0, 10.5)
			fire.Heat = math.clamp(8.5 * s, 6, 13)
		end

		smoke.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(102, 50, 26)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(32, 20, 20)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 16, 18)),
		})
		smoke.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 3.8 * s),
			NumberSequenceKeypoint.new(0.55, 11.5 * s),
			NumberSequenceKeypoint.new(1, 19.0 * s),
		})
		smoke.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.56),
			NumberSequenceKeypoint.new(1, 1),
		})
		smoke.Lifetime = NumberRange.new(3.8, 6.4)
		smoke.Speed = NumberRange.new(4.8, 9.0)
		smoke.SpreadAngle = Vector2.new(24, 24)
		smoke.Acceleration = Vector3.new(2.5, 2.0, 1.2)
		smoke.Rate = 3.4
	end

	sparks.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 232, 132)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 126, 26)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(210, 36, 10)),
	})
	sparks.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.54),
		NumberSequenceKeypoint.new(0.6, 0.36),
		NumberSequenceKeypoint.new(1, 0.06),
	})
	sparks.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(0.75, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	sparks.Lifetime = NumberRange.new(1.8, 3.6)
	sparks.Speed = NumberRange.new(5.5, 14.0)
	sparks.SpreadAngle = Vector2.new(44, 44)
	sparks.Acceleration = Vector3.new(3.5, 4.4, 1.6)
	sparks.Rate = if spot.Kind == "SmolderPatch" then 6.5 else 5.0

	flame.Parent = node
	smoke.Parent = node
	sparks.Parent = node

	local light = Instance.new("PointLight")
	light.Name = "WildfireGlow"
	light.Color = if spot.Kind == "SmolderPatch" then Color3.fromRGB(255, 92, 24) else Color3.fromRGB(255, 136, 36)
	light.Range = (if spot.Kind == "SmolderPatch" then 26 else 38) * math.clamp(s, 0.9, 1.38)
	light.Brightness = 2.4
	light.Shadows = false
	light.Enabled = false
	light.Parent = node

	node.Parent = ensureVfxFolder()
	spot.Node = node
	spot.Fire = fire
	spot.FlameEmitter = flame
	spot.Smoke = smoke
	spot.Sparks = sparks
	spot.Light = light
end

local function setSpotActive(spot: FireSpot, active: boolean, intensity: number)
	spot.Active = active
	if active then
		createSpotVisuals(spot)
		local boost = 0.84 + 0.50 * intensity
		if spot.Fire ~= nil then
			spot.Fire.Enabled = true
		end
		if spot.FlameEmitter ~= nil then
			spot.FlameEmitter.Enabled = true
			local baseRate = if spot.Kind == "FallenLogFire"
				then 20
				elseif spot.Kind == "SmolderPatch" then 10
				else 16
			spot.FlameEmitter.Rate = baseRate * boost
		end
		if spot.Smoke ~= nil then
			spot.Smoke.Rate = (2.8 + 2.6 * intensity) * (if spot.Kind == "SmolderPatch" then 1.25 else 1.0)
			spot.Smoke.Enabled = true
		end
		if spot.Sparks ~= nil then
			spot.Sparks.Rate = 3.8 + 4.8 * intensity
			spot.Sparks.Enabled = true
		end
	else
		if spot.Fire ~= nil then
			spot.Fire.Enabled = false
		end
		if spot.FlameEmitter ~= nil then
			spot.FlameEmitter.Enabled = false
		end
		if spot.Smoke ~= nil then
			spot.Smoke.Enabled = false
		end
		if spot.Sparks ~= nil then
			spot.Sparks.Enabled = false
		end
		if spot.Light ~= nil then
			spot.Light.Enabled = false
		end
	end
end

--------------------------------------------------------------------------------
-- 3D Campfire / Wildfire crackle audio pool + global distant fire roar
--------------------------------------------------------------------------------

local function ensureFireAudio()
	local bus = getAmbienceBus()
	if #audioSlots == 0 then
		local folder = ensureVfxFolder()
		for i = 1, MAX_FIRE_AUDIO_SOURCES do
			local p = Instance.new("Part")
			p.Name = "WildfireAudio_" .. tostring(i)
			p.Anchored = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.CastShadow = false
			p.Transparency = 1
			p.Size = Vector3.new(1, 1, 1)
			p.Parent = folder

			local snd = Instance.new("Sound")
			snd.Name = "FireCrackle"
			snd.SoundId = if i % 2 == 1 then FIRE_SOUND_PRIMARY else FIRE_SOUND_SECONDARY
			snd.Looped = true
			snd.Volume = 0
			snd.PlaybackSpeed = 0.90 + (i - 1) * 0.07
			snd.RollOffMode = Enum.RollOffMode.InverseTapered
			snd.RollOffMinDistance = 10
			snd.RollOffMaxDistance = FIRE_AUDIO_MAX_DIST
			snd.SoundGroup = bus
			snd.Parent = p

			table.insert(audioSlots, { Part = p, Sound = snd })
		end
	end

	if globalRoarSound == nil or globalRoarSound.Parent == nil then
		local roar = Instance.new("Sound")
		roar.Name = "GlobalWildfireRoar"
		roar.SoundId = FIRE_SOUND_SECONDARY
		roar.Looped = true
		roar.Volume = 0
		roar.PlaybackSpeed = 0.78
		roar.SoundGroup = bus
		roar.Parent = SoundService
		globalRoarSound = roar
	end
end

--------------------------------------------------------------------------------
-- Seamless Burning-Forest Sky Dome (ZERO box ceiling / ZERO seam!)
-- Copies the upper crimson sky clouds seamlessly upward with UIGradient feathers
-- + soft radial smoke clouds overhead blending into native red 3D Terrain.Clouds!
--------------------------------------------------------------------------------

local function ensureBurningSkyDome()
	if skyDomeModel ~= nil and skyDomeModel.Parent ~= nil then
		return
	end
	table.clear(skyPanels)
	table.clear(zenithClouds)

	local dome = Instance.new("Folder")
	dome.Name = "WildfireBurningSkyDome"

	local segAngle = (math.pi * 2) / SKY_SEGMENTS
	-- Exact edge-to-edge chord width (ZERO gap, ZERO overlapping alpha brighten strip!)
	local panelW = 2 * SKY_RADIUS * math.tan(segAngle * 0.5) + 0.6

	for i = 0, SKY_SEGMENTS - 1 do
		local ang = i * segAngle
		local p = Instance.new("Part")
		p.Name = "SkyPanel_" .. tostring(i + 1)
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Transparency = 1
		p.Size = Vector3.new(panelW, SKY_HEIGHT, 1)
		p.Parent = dome

		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Front
		sg.LightInfluence = 0
		sg.Brightness = 3.2
		sg.AlwaysOnTop = false
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 1
		sg.Enabled = false
		sg.Parent = p

		-- 1) Main band (34%..88% Y): blazing golden-orange burning palm horizon rising right above the hills!
		local horizonImg = Instance.new("ImageLabel")
		horizonImg.Name = "BurningHorizon"
		horizonImg.Position = UDim2.fromScale(0, 0.34)
		horizonImg.Size = UDim2.fromScale(1, 0.54)
		horizonImg.BackgroundTransparency = 1
		horizonImg.Image = BURNING_SKY_TEXTURE
		horizonImg.ImageColor3 = Color3.fromRGB(255, 232, 178)
		horizonImg.ImageTransparency = 1
		horizonImg.ScaleType = Enum.ScaleType.Stretch
		horizonImg.ZIndex = 2
		horizonImg.Parent = sg

		local horizonGrad = Instance.new("UIGradient")
		horizonGrad.Rotation = 90
		horizonGrad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0.0, 1.0), -- softly merges into copied upper sky!
			NumberSequenceKeypoint.new(0.16, 0.0),
			NumberSequenceKeypoint.new(0.86, 0.0),
			NumberSequenceKeypoint.new(1.0, 1.0),
		})
		horizonGrad.Parent = horizonImg

		-- 2) Upper sky extension (0%..46% Y): copies ONLY the upper crimson-cloud sky of the
		--    reference seamlessly upward and feathers cleanly to 100% transparent at top!
		local upperClip = Instance.new("Frame")
		upperClip.Name = "UpperCrimsonSkyClip"
		upperClip.Position = UDim2.fromScale(0, 0)
		upperClip.Size = UDim2.fromScale(1, 0.46)
		upperClip.BackgroundTransparency = 1
		upperClip.BorderSizePixel = 0
		upperClip.ClipsDescendants = true
		upperClip.ZIndex = 1
		upperClip.Parent = sg

		local upperSkyImg = Instance.new("ImageLabel")
		upperSkyImg.Name = "UpperCrimsonSky"
		upperSkyImg.Position = UDim2.fromScale(0, 0)
		-- Stretch vertically 4.6x inside ClipsDescendants so ONLY the top ~22% crimson cloud sky renders!
		upperSkyImg.Size = UDim2.fromScale(1, 4.6)
		upperSkyImg.BackgroundTransparency = 1
		upperSkyImg.Image = BURNING_SKY_TEXTURE
		upperSkyImg.ImageColor3 = Color3.fromRGB(235, 132, 96)
		upperSkyImg.ImageTransparency = 1
		upperSkyImg.ScaleType = Enum.ScaleType.Stretch
		upperSkyImg.Parent = upperClip

		-- Vertical alpha feather on the upper sky (top melts seamlessly into red 3D clouds, bottom overlaps horizon!)
		local upperGrad = Instance.new("UIGradient")
		upperGrad.Rotation = 90
		upperGrad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0.0, 1.0), -- top edge 100% invisible -> ZERO seam!
			NumberSequenceKeypoint.new(0.065, 0.14), -- rich seamless crimson cloud sky
			NumberSequenceKeypoint.new(0.175, 0.0), -- meets BurningHorizon seamlessly
			NumberSequenceKeypoint.new(0.22, 0.0),
			NumberSequenceKeypoint.new(1.0, 0.0),
		})
		upperGrad.Parent = upperSkyImg

		-- 3) Warm golden-orange Screenshot-3 wildfire heat glow band right along the palm horizon!
		local glowImg = Instance.new("ImageLabel")
		glowImg.Name = "HorizonHeatGlow"
		glowImg.Position = UDim2.fromScale(0, 0.44)
		glowImg.Size = UDim2.fromScale(1, 0.34)
		glowImg.BackgroundTransparency = 1
		glowImg.Image = SMOKE_TEXTURE
		glowImg.ImageColor3 = Color3.fromRGB(255, 178, 56)
		glowImg.ImageTransparency = 1
		glowImg.ScaleType = Enum.ScaleType.Stretch
		glowImg.ZIndex = 3
		glowImg.Parent = sg

		table.insert(skyPanels, {
			Part = p,
			Gui = sg,
			HorizonImg = horizonImg,
			UpperSkyImg = upperSkyImg,
			GlowImg = glowImg,
			Angle = ang,
		})
	end

	-- Soft radial overhead crimson smoke clouds (ZERO rectangular box edges! smoke_main.dds has soft 0-alpha perimeter!)
	local zenithSpecs = {
		{ Height = 640, Size = 2200, Color = Color3.fromRGB(142, 22, 12), Spin = 0.018, Phase = 0.0, MaxAlpha = 0.78 },
		{ Height = 690, Size = 2500, Color = Color3.fromRGB(110, 14, 10), Spin = -0.014, Phase = 1.9, MaxAlpha = 0.82 },
		{ Height = 740, Size = 2850, Color = Color3.fromRGB(84, 10, 8), Spin = 0.010, Phase = 3.7, MaxAlpha = 0.85 },
	}
	for idx, spec in zenithSpecs do
		local zp = Instance.new("Part")
		zp.Name = "SkyZenithCloud_" .. tostring(idx)
		zp.Anchored = true
		zp.CanCollide = false
		zp.CanTouch = false
		zp.CanQuery = false
		zp.CastShadow = false
		zp.Transparency = 1
		zp.Size = Vector3.new(spec.Size, 1, spec.Size)
		zp.Parent = dome

		local zGui = Instance.new("SurfaceGui")
		zGui.Face = Enum.NormalId.Bottom
		zGui.LightInfluence = 0
		zGui.Brightness = 1.35
		zGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		zGui.PixelsPerStud = 0.5
		zGui.Enabled = false
		zGui.Parent = zp

		local zImg = Instance.new("ImageLabel")
		zImg.Name = "RadialSmokeCanopy"
		zImg.Size = UDim2.fromScale(1, 1)
		zImg.BackgroundTransparency = 1
		zImg.Image = SMOKE_TEXTURE
		zImg.ImageColor3 = spec.Color
		zImg.ImageTransparency = 1
		zImg.ScaleType = Enum.ScaleType.Stretch
		zImg.Parent = zGui

		table.insert(zenithClouds, {
			Part = zp,
			Gui = zGui,
			Image = zImg,
			HeightOffset = spec.Height,
			SpinSpeed = spec.Spin,
			Phase = spec.Phase,
			MaxAlpha = spec.MaxAlpha,
		})
	end

	dome.Parent = ensureVfxFolder()
	skyDomeModel = dome
end

local function updateBurningSkyDome(camPos: Vector3, dt: number)
	skyClock += dt
	local targetAlpha = if currentFireIntensity <= 0.001
		then 0
		else math.clamp(currentFireIntensity ^ 0.85, 0, 1)

	smoothSkyAlpha += (targetAlpha - smoothSkyAlpha) * math.min(1, dt * 1.4)
	if math.abs(targetAlpha - smoothSkyAlpha) < 0.002 then
		smoothSkyAlpha = targetAlpha
	end

	if smoothSkyAlpha <= 0.004 then
		if skyDomeModel ~= nil then
			for _, panel in skyPanels do
				panel.Gui.Enabled = false
			end
			for _, zc in zenithClouds do
				zc.Gui.Enabled = false
			end
		end
		return
	end

	ensureBurningSkyDome()

	-- Keep horizon centered around camera XZ; vertical offset puts the golden burning palm horizon
	-- clearly above the Arena mountain rim while the copied upper crimson sky extends seamlessly overhead!
	local baseY = math.clamp(camPos.Y, 10, 140)
	local center = Vector3.new(camPos.X, baseY + 175, camPos.Z)
	local imgTransp = 1 - smoothSkyAlpha
	local upperTransp = 1 - smoothSkyAlpha * 0.94
	-- Subtle breathing fire-glow pulse along the horizon (Screenshot 3 living inferno heat!)
	local heatPulse = 0.5 + 0.5 * math.sin(skyClock * 2.2)
	local glowAlpha = smoothSkyAlpha * (0.36 + 0.16 * heatPulse)
	local glowTransp = 1 - glowAlpha

	for _, panel in skyPanels do
		local dir = Vector3.new(math.sin(panel.Angle), 0, math.cos(panel.Angle))
		local pos = center + dir * SKY_RADIUS
		panel.Part.CFrame = CFrame.lookAt(pos, center)
		panel.Gui.Enabled = true
		panel.HorizonImg.ImageTransparency = imgTransp
		panel.UpperSkyImg.ImageTransparency = upperTransp
		panel.GlowImg.ImageTransparency = glowTransp
	end

	for _, zc in zenithClouds do
		local rotY = zc.Phase + skyClock * zc.SpinSpeed
		zc.Part.CFrame = CFrame.new(camPos.X, baseY + zc.HeightOffset, camPos.Z) * CFrame.Angles(0, rotY, 0)
		zc.Gui.Enabled = true
		zc.Image.ImageTransparency = 1 - (smoothSkyAlpha * zc.MaxAlpha)
	end
end

--------------------------------------------------------------------------------
-- Global drifting embers & spread orchestration
--------------------------------------------------------------------------------

local function ensureGlobalEmbers(): (Part, ParticleEmitter)
	if emberPart ~= nil and emberEmitter ~= nil and emberPart.Parent ~= nil then
		return emberPart, emberEmitter
	end
	local p = Instance.new("Part")
	p.Name = "WildfireEmberBox"
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = Vector3.new(190, 52, 190)

	local e = Instance.new("ParticleEmitter")
	e.Name = "GlobalWildfireEmbers"
	e.Texture = EMBER_TEXTURE
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 224, 110)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 118, 28)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(195, 32, 10)),
	})
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.52),
		NumberSequenceKeypoint.new(0.7, 0.36),
		NumberSequenceKeypoint.new(1, 0.06),
	})
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.18, 0.08),
		NumberSequenceKeypoint.new(0.8, 0.22),
		NumberSequenceKeypoint.new(1, 1),
	})
	e.Lifetime = NumberRange.new(3.5, 6.5)
	e.Speed = NumberRange.new(4.5, 12.0)
	e.SpreadAngle = Vector2.new(180, 35)
	e.Acceleration = Vector3.new(5.5, 3.0, 2.2)
	e.LightEmission = 1
	e.Rate = 0
	e.Enabled = false
	e.Parent = p

	p.Parent = ensureVfxFolder()
	emberPart = p
	emberEmitter = e
	return p, e
end

local function refreshSpread(restored: number, completedPositions: { Vector3 })
	currentFireIntensity = math.clamp(restored / math.max(1, EMERALS_REQUIRED), 0, 1)
	local targetCount = if restored <= 0
		then 0
		else STAGE_COUNTS[math.clamp(restored, 1, #STAGE_COUNTS)]

	for _, spot in spots do
		local minAltarDist = math.huge
		for _, aPos in completedPositions do
			local d = (spot.Position - aPos).Magnitude
			if d < minAltarDist then
				minAltarDist = d
			end
		end
		if minAltarDist < 95 then
			spot.Priority = minAltarDist * 2.0 + spot.BaseOrder * 0.15
		else
			spot.Priority = 220 + spot.BaseOrder
		end
	end

	table.sort(spots, function(a, b)
		return a.Priority < b.Priority
	end)

	for i, spot in spots do
		setSpotActive(spot, i <= targetCount, currentFireIntensity)
	end

	-- Ignite towering map-wide visible smoke columns progressively across the Arena!
	local plumeCount = if restored <= 0
		then 0
		else PLUME_STAGE_COUNTS[math.clamp(restored, 1, #PLUME_STAGE_COUNTS)]

	for _, plume in megaPlumes do
		local minAltarDist = math.huge
		for _, aPos in completedPositions do
			local d = (plume.Position - aPos).Magnitude
			if d < minAltarDist then
				minAltarDist = d
			end
		end
		if minAltarDist < 120 then
			plume.Priority = minAltarDist * 1.5 + plume.BaseOrder * 0.2
		else
			plume.Priority = 200 + plume.BaseOrder
		end
	end

	table.sort(megaPlumes, function(a, b)
		return a.Priority < b.Priority
	end)

	for i, plume in megaPlumes do
		setMegaPlumeActive(plume, i <= plumeCount, currentFireIntensity)
	end

	local _, embers = ensureGlobalEmbers()
	if restored <= 0 then
		embers.Enabled = false
		embers.Rate = 0
	else
		embers.Rate = math.floor(10 + 48 * currentFireIntensity)
		embers.Enabled = true
	end
end

local function updateNearLightsAudioAndEmbers(now: number)
	local cam = workspace.CurrentCamera
	if cam == nil then
		return
	end
	local camPos = cam.CFrame.Position

	if emberPart ~= nil and emberEmitter ~= nil and emberEmitter.Enabled then
		emberPart.CFrame = CFrame.new(camPos + Vector3.new(0, 14, 0))
	end

	ensureFireAudio()
	local bus = getAmbienceBus()

	if currentFireIntensity <= 0.001 then
		for _, slot in audioSlots do
			if slot.Sound.IsPlaying then
				slot.Sound.Volume = 0
				slot.Sound:Stop()
			end
		end
		if globalRoarSound ~= nil and globalRoarSound.IsPlaying then
			globalRoarSound.Volume = 0
			globalRoarSound:Stop()
		end
		return
	end

	if globalRoarSound ~= nil then
		if bus ~= nil and globalRoarSound.SoundGroup ~= bus then
			globalRoarSound.SoundGroup = bus
		end
		globalRoarSound.Volume = 0.06 + 0.24 * currentFireIntensity
		if not globalRoarSound.IsPlaying then
			globalRoarSound:Play()
		end
	end

	local nearList: { { Spot: FireSpot, DistSq: number } } = {}
	local maxDistSq = LIGHT_MAX_DIST * LIGHT_MAX_DIST
	for _, spot in spots do
		local l = spot.Light
		if spot.Active then
			local delta = spot.Position - camPos
			local dSq = delta:Dot(delta)
			if dSq <= maxDistSq then
				table.insert(nearList, { Spot = spot, DistSq = dSq })
			elseif l ~= nil then
				l.Enabled = false
			end
		elseif l ~= nil then
			l.Enabled = false
		end
	end

	table.sort(nearList, function(a, b)
		return a.DistSq < b.DistSq
	end)

	local maxLights = math.min(MAX_NEAR_LIGHTS, math.floor(4 + 8 * currentFireIntensity))
	for i, entry in nearList do
		local spot = entry.Spot
		local l = spot.Light
		if l ~= nil then
			if i <= maxLights then
				local flicker = 1
					+ 0.22 * math.sin(now * 9.5 + spot.FlickerSeed)
					+ 0.12 * math.sin(now * 17.3 + spot.FlickerSeed * 1.7)
				l.Brightness = (2.0 + 1.6 * currentFireIntensity) * flicker
				l.Enabled = true
			else
				l.Enabled = false
			end
		end
	end

	local audioMaxSq = FIRE_AUDIO_MAX_DIST * FIRE_AUDIO_MAX_DIST
	for slotIdx, slot in audioSlots do
		if bus ~= nil and slot.Sound.SoundGroup ~= bus then
			slot.Sound.SoundGroup = bus
		end
		local entry = nearList[slotIdx]
		if entry ~= nil and entry.DistSq <= audioMaxSq then
			slot.Part.CFrame = CFrame.new(entry.Spot.Position)
			slot.Sound.Volume = 0.42 + 0.28 * currentFireIntensity
			if not slot.Sound.IsPlaying then
				slot.Sound:Play()
			end
		else
			slot.Sound.Volume = 0
			if slot.Sound.IsPlaying then
				slot.Sound:Stop()
			end
		end
	end
end

function WildfireController.GetIntensity(): number
	return currentFireIntensity
end

function WildfireController.Start()
	if started then
		return
	end
	started = true

	-- Only active in Arena place (where Workspace.Altars exists)
	if workspace:FindFirstChild(GameConfigs.World.Altars) == nil then
		return
	end

	-- Snapshot lush base Terrain grass colors before any wildfire yellowing occurs
	origTerrainGrass = workspace.Terrain:GetMaterialColor(Enum.Material.Grass)
	origTerrainLeafyGrass = workspace.Terrain:GetMaterialColor(Enum.Material.LeafyGrass)

	collectFireSpots()
	collectGrassParts()

	-- Smooth per-frame seamless sky dome positioning & fade!
	RunService.RenderStepped:Connect(function(dt: number)
		local cam = workspace.CurrentCamera
		if cam ~= nil then
			updateBurningSkyDome(cam.CFrame.Position, math.min(dt, 0.05))
		end
	end)

	local accum = 0
	local scanAccum = 0
	RunService.Heartbeat:Connect(function(dt: number)
		accum += dt
		if accum < UPDATE_INTERVAL then
			return
		end
		local step = accum
		accum = 0

		local newlyScannedGrass = false
		scanAccum += step
		if scanAccum >= 2.2 then
			scanAccum = 0
			if #spots < 160 and collectFireSpots() > 0 then
				lastRestoredCount = -1
			end
			if collectGrassParts() > 0 then
				newlyScannedGrass = true
			end
		end

		local restored, completedPositions, mask = getRestoredState()
		if restored ~= lastRestoredCount or mask ~= lastAltarMask then
			lastRestoredCount = restored
			lastAltarMask = mask
			refreshSpread(restored, completedPositions)
		end

		-- Smoothly yellow all grass as wildfire grows (and restore cleanly to green at 0 altars!)
		smoothGrassScorch += (currentFireIntensity - smoothGrassScorch) * math.min(1, step * 1.1)
		if math.abs(currentFireIntensity - smoothGrassScorch) < 0.004 then
			smoothGrassScorch = currentFireIntensity
		end
		applyGrassScorch(smoothGrassScorch, newlyScannedGrass)

		updateNearLightsAudioAndEmbers(os.clock())
	end)
end

return WildfireController
