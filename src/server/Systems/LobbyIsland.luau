--!strict
--[[
	LobbyIsland (server, lobby place only)
	Builds the "Red Eclipse" lobby at server start: a dark floating island of blocks
	(~260 x 200 studs, centred on the spawn at Z = -2100) whose rim breaks up into glitch
	voxels, with the stations as world objects:

	  Portal        north: a giant cartridge with a static screen. Prompt -> PLAY.
	  Gacha         west: a capsule machine. Prompt -> GACHA.
	  Wardrobe      east: a closet, mirror and hologram pedestal. Prompt -> WARDROBE.
	  Hall of Fame  south: three pedestals for the top-3 statues (LobbyHubManager) and the
	                LeaderboardBoard ("Rows").
	  Quest board   south-west. Prompt -> QUESTS.   Mastery obelisk  south-east. -> MASTERY.
	  Track ring    a lap around the island: dash panels (Workspace.BoostPads), springs over
	                glitch walls (Workspace.Springs), checkpoint gates (TimeTrial).
	  Far island    north-west, with the EXE silhouette (LobbyWorldController animates it).

	Everything goes into Workspace.LobbyHub (the name LobbyHubManager / WorldAnimator use);
	the Studio-built hub is moved to ServerStorage.LobbyHub_Legacy. The Rojo baseplate is
	removed, the workspace attribute LobbyMood = "Eclipse" switches the client light, and
	players who fall into the void are put back on the spawn.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Weathering = require(ReplicatedStorage.Shared.Util.Weathering)

local LobbyIsland = {}

local CENTER = Vector3.new(0, 0, -2100)
local TOP = 2 -- ground top
local A, B = 130, 100 -- island half extents (x, z)
local TILE = 10
local TRACK_A, TRACK_B = 112, 86
local TRACK_WIDTH = 12
local TRACK_SEGMENTS = 72
local VOID_Y = -45

local COLORS = {
	-- Neutral dark stone: the eclipse light and the cracks carry the red, not the ground.
	Ground = {
		Color3.fromRGB(78, 76, 82),
		Color3.fromRGB(86, 84, 90),
		Color3.fromRGB(70, 68, 74),
		Color3.fromRGB(92, 90, 96),
	},
	Rock = Color3.fromRGB(44, 36, 42),
	Edge = Color3.fromRGB(36, 30, 36),
	Lava = Color3.fromRGB(70, 14, 18),
	Metal = Color3.fromRGB(34, 32, 38),
	Red = Color3.fromRGB(220, 30, 48),
	RedNeon = Color3.fromRGB(255, 40, 60),
	WarmLamp = Color3.fromRGB(255, 178, 132),
	White = Color3.fromRGB(228, 228, 234),
	Asphalt = Color3.fromRGB(26, 24, 30),
	Gold = Color3.fromRGB(255, 196, 60),
}

local started = false
local rng = Random.new(20261206)

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

type PartOptions = {
	Material: Enum.Material?,
	Shape: Enum.PartType?,
	Collide: boolean?,
	Transparency: number?,
	Name: string?,
	Shadow: boolean?,
}

local MaterialService = game:GetService("MaterialService")
local MATERIAL_VARIANTS = GameConfigs.World.MaterialVariants

-- No more bare plastic: dark untextured parts become dark metal.
local function defaultMaterial(color: Color3): Enum.Material
	local luminance = 0.2126 * color.R + 0.7152 * color.G + 0.0722 * color.B
	return if luminance < 0.3 then Enum.Material.Metal else Enum.Material.SmoothPlastic
end

local function part(parent: Instance, size: Vector3, cf: CFrame, color: Color3, options: PartOptions?): Part
	local o: PartOptions = options or {}
	local p = Instance.new("Part")
	p.Name = o.Name or "Block"
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = o.Material or defaultMaterial(color)
	local variant = MATERIAL_VARIANTS[p.Material.Name]
	if variant ~= nil and MaterialService:FindFirstChild(variant) ~= nil then
		p.MaterialVariant = variant
	end
	if o.Shape ~= nil then
		p.Shape = o.Shape
	end
	local collide = if o.Collide == nil then true else o.Collide
	p.CanCollide = collide
	p.CanTouch = false
	p.CanQuery = collide
	p.CastShadow = if o.Shadow == nil then true else o.Shadow
	p.Transparency = o.Transparency or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function neon(parent: Instance, size: Vector3, cf: CFrame, color: Color3, name: string?): Part
	return part(parent, size, cf, color, { Material = Enum.Material.Neon, Collide = false, Shadow = false, Name = name })
end

local function folder(parent: Instance, name: string): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local function model(parent: Instance, name: string, persistent: boolean?): Model
	local m = Instance.new("Model")
	m.Name = name
	if persistent then
		m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	end
	m.Parent = parent
	return m
end

local function light(host: BasePart, kind: string, color: Color3, brightness: number, range: number, props: { [string]: any }?): Light
	local l = Instance.new(kind) :: any
	l.Color = color
	l.Brightness = brightness
	l.Range = range
	if props ~= nil then
		for key, value in props do
			l[key] = value
		end
	end
	l.Parent = host
	return l
end

local function sign(host: BasePart, face: Enum.NormalId, text: string, color: Color3, pixelsPerStud: number?, font: Enum.Font?)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pixelsPerStud or 30
	gui.LightInfluence = 0
	gui.Brightness = 1.4
	gui.Parent = host
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Text = text
	label.TextColor3 = color
	label.Font = font or Enum.Font.Arcade
	label.TextScaled = true
	label.Parent = gui
	return gui
end

local function prompt(host: BasePart, tab: string, actionText: string, objectText: string, distance: number?)
	local p = Instance.new("ProximityPrompt")
	p.Name = "StationPrompt"
	p.ActionText = actionText
	p.ObjectText = objectText
	p.HoldDuration = 0
	p.MaxActivationDistance = distance or 14
	p.RequiresLineOfSight = false
	p.KeyboardKeyCode = Enum.KeyCode.E
	p.Style = Enum.ProximityPromptStyle.Custom -- the client OSD draws the hint
	p:SetAttribute("LobbyTab", tab)
	p.Parent = host
end

-- World CFrame from island-local coordinates (x, y above ground top, z offset from centre).
local function at(x: number, y: number, z: number): CFrame
	return CFrame.new(CENTER.X + x, TOP + y, CENTER.Z + z)
end

-- 0 at the centre, 1 on the rim (with a little noise so the coast is not a perfect ellipse).
local function shapeAt(x: number, z: number): number
	local d = math.sqrt((x / A) ^ 2 + (z / B) ^ 2)
	return d / (1 + 0.12 * math.noise(x * 0.025, z * 0.025, 3.7))
end

local function trackPoint(theta: number): Vector3
	return Vector3.new(CENTER.X + TRACK_A * math.cos(theta), TOP, CENTER.Z + TRACK_B * math.sin(theta))
end

-- Track frame at angle theta: position on the centreline, LookVector along the lap direction.
local function trackFrame(theta: number, y: number?): CFrame
	local p = trackPoint(theta)
	local tangent = Vector3.new(-TRACK_A * math.sin(theta), 0, TRACK_B * math.cos(theta)).Unit
	local pos = p + Vector3.new(0, y or 0, 0)
	return CFrame.lookAt(pos, pos + tangent)
end

--------------------------------------------------------------------------------
-- Island body
--------------------------------------------------------------------------------

local function buildGround(hub: Folder)
	local ground = folder(hub, "Ground")
	local edge = folder(hub, "CorruptedEdge")

	for gx = -13, 12 do
		for gz = -10, 9 do
			local x = gx * TILE + TILE / 2
			local z = gz * TILE + TILE / 2
			local s = shapeAt(x, z)
			if s <= 0.86 then
				local color = COLORS.Ground[rng:NextInteger(1, #COLORS.Ground)]
				local material = if rng:NextNumber() < 0.2 then Enum.Material.Basalt else Enum.Material.Slate
				part(ground, Vector3.new(TILE, 4, TILE), at(x, -2, z), color, { Material = material, Name = "Tile" })
			elseif s <= 1.0 and rng:NextNumber() > (s - 0.86) * 2.2 then
				-- Rim: sunken, tilted, cracked blocks.
				local drop = rng:NextNumber(-1.6, 0.3)
				local tilt = CFrame.Angles(math.rad(rng:NextNumber(-5, 5)), math.rad(rng:NextNumber(-8, 8)), math.rad(rng:NextNumber(-5, 5)))
				local lava = rng:NextNumber() < 0.3
				part(
					edge,
					Vector3.new(TILE, 4, TILE),
					at(x, -2 + drop, z) * tilt,
					if lava then COLORS.Lava else COLORS.Edge,
					{ Material = if lava then Enum.Material.CrackedLava else Enum.Material.Basalt, Name = "RimTile" }
				)
			end
		end
	end

	-- Underside: stacked layers that shrink toward a point, merged into strips along X.
	local under = folder(hub, "Underside")
	for layer = 1, 7 do
		local limit = 1 - layer * 0.12
		local yCentre = -4 - (layer - 1) * 6 - 3
		local shade = math.max(14, 30 - layer * 2)
		for gz = -10, 9 do
			local z = gz * TILE + TILE / 2
			local runStart: number? = nil
			for gx = -13, 13 do
				local x = gx * TILE + TILE / 2
				local inside = gx <= 12 and shapeAt(x, z) <= limit + 0.04 * math.noise(x * 0.1, z * 0.1, layer)
				if inside and runStart == nil then
					runStart = x
				elseif not inside and runStart ~= nil then
					local x0 = runStart :: number
					local width = x - x0
					part(under, Vector3.new(width, 6, TILE), at(x0 - TILE / 2 + width / 2, yCentre, z), Color3.fromRGB(shade, shade - 4, shade), { Material = Enum.Material.Rock, Name = "Layer" })
					runStart = nil
				end
			end
		end
	end
	-- Hanging spikes under the core.
	for _ = 1, 14 do
		local x, z = rng:NextNumber(-50, 50), rng:NextNumber(-40, 40)
		local length = rng:NextNumber(10, 26)
		part(under, Vector3.new(rng:NextNumber(4, 9), length, rng:NextNumber(4, 9)), at(x, -46 - length / 2, z), Color3.fromRGB(18, 14, 18), { Material = Enum.Material.Rock, Name = "Spike" })
	end

	-- Red cracks running in from the rim.
	local cracks = folder(edge, "Cracks")
	for i = 1, 16 do
		local theta = (i / 16) * math.pi * 2 + rng:NextNumber(-0.15, 0.15)
		local r = 0.97
		local pos = Vector3.new(A * r * math.cos(theta), 0, B * r * math.sin(theta))
		for _ = 1, rng:NextInteger(3, 5) do
			local inward = -Vector3.new(math.cos(theta) / A, 0, math.sin(theta) / B).Unit
			local jitter = Vector3.new(rng:NextNumber(-0.6, 0.6), 0, rng:NextNumber(-0.6, 0.6))
			local step = (inward + jitter).Unit * rng:NextNumber(5, 9)
			local nextPos = pos + step
			local mid = (pos + nextPos) / 2
			if shapeAt(mid.X, mid.Z) < 0.86 then
				local cf = CFrame.lookAt(at(mid.X, 0.03, mid.Z).Position, at(nextPos.X, 0.03, nextPos.Z).Position)
				part(cracks, Vector3.new(0.35, 0.08, step.Magnitude + 0.3), cf, Color3.fromRGB(110, 22, 26), { Material = Enum.Material.CrackedLava, Collide = false, Shadow = false, Name = "Crack" })
			end
			pos = nextPos
		end
	end

	-- Glitch voxels drifting off the rim (the client bobs and jitters them).
	local voxels = folder(edge, "GlitchVoxels")
	-- Fewer, darker pieces: rock breaking off the rim, with only a rare red glint.
	local palette = {
		{ Color3.fromRGB(12, 10, 14), Enum.Material.Slate },
		{ Color3.fromRGB(40, 34, 44), Enum.Material.Metal },
		{ Color3.fromRGB(20, 16, 22), Enum.Material.Basalt },
		{ Color3.fromRGB(210, 24, 44), Enum.Material.Neon },
	}
	for _ = 1, 46 do
		local theta = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(1.0, 1.32)
		local size = rng:NextNumber(1.5, 6.5)
		local roll = rng:NextNumber()
		local pick = palette[if roll < 0.08 then 4 elseif roll < 0.55 then 1 else rng:NextInteger(2, 3)]
		local voxel = part(
			voxels,
			Vector3.new(size, size, size),
			at(A * r * math.cos(theta), rng:NextNumber(-14, 22), B * r * math.sin(theta))
				* CFrame.Angles(rng:NextNumber(0, 3), rng:NextNumber(0, 3), rng:NextNumber(0, 3)),
			pick[1],
			{ Material = pick[2], Collide = false, Name = "GlitchVoxel", Shadow = false }
		)
		voxel:SetAttribute("GlitchVoxel", true)
	end
end

--------------------------------------------------------------------------------
-- Spawn plaza
--------------------------------------------------------------------------------

local function ring(parent: Instance, centre: CFrame, radius: number, width: number, segments: number, color: Color3, name: string): { Part }
	local parts = {}
	for i = 0, segments - 1 do
		local a0 = (i / segments) * math.pi * 2
		local a1 = ((i + 1) / segments) * math.pi * 2
		local p0 = centre * Vector3.new(radius * math.cos(a0), 0, radius * math.sin(a0))
		local p1 = centre * Vector3.new(radius * math.cos(a1), 0, radius * math.sin(a1))
		table.insert(parts, neon(parent, Vector3.new(width, 0.1, (p1 - p0).Magnitude + width * 0.5), CFrame.lookAt((p0 + p1) / 2, p1), color, name))
	end
	return parts
end

local function lampPost(parent: Instance, cf: CFrame, color: Color3, height: number?)
	local h = height or 11
	part(parent, Vector3.new(2.6, 1, 2.6), cf * CFrame.new(0, 0.5, 0), COLORS.Metal, { Material = Enum.Material.Metal, Name = "LampBase" })
	part(parent, Vector3.new(1.4, h, 1.4), cf * CFrame.new(0, h / 2, 0), COLORS.Metal, { Material = Enum.Material.Metal, Name = "LampPost" })
	part(parent, Vector3.new(2.4, 0.6, 2.4), cf * CFrame.new(0, h + 0.3, 0), COLORS.Metal, { Material = Enum.Material.Metal, Name = "LampHead", Collide = false })
	local bulb = neon(parent, Vector3.new(1.6, 0.8, 1.6), cf * CFrame.new(0, h - 0.4, 0), color, "LampBulb")
	light(bulb, "PointLight", color, 1.6, 24, { Shadows = false })
end

local function buildPlaza(hub: Folder)
	local plaza = folder(hub, "SpawnPlaza")
	local centre = at(0, 0, 0)
	part(plaza, Vector3.new(0.4, 22, 22), centre * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(30, 28, 34), { Material = Enum.Material.DiamondPlate, Shape = Enum.PartType.Cylinder, Name = "SpawnDisk" })
	ring(plaza, centre * CFrame.new(0, 0.43, 0), 10.6, 0.6, 32, COLORS.RedNeon, "SpawnRing")
	for _, inlay in ring(plaza, centre * CFrame.new(0, 0.05, 0), 26, 0.5, 48, Color3.fromRGB(86, 30, 36), "PlazaRing") do
		inlay.Material = Enum.Material.Metal
	end
	-- Spokes from the spawn ring to the plaza ring.
	for i = 0, 7 do
		local a = (i / 8) * math.pi * 2
		local p0 = centre * Vector3.new(11.5 * math.cos(a), 0.05, 11.5 * math.sin(a))
		local p1 = centre * Vector3.new(25.5 * math.cos(a), 0.05, 25.5 * math.sin(a))
		part(plaza, Vector3.new(0.3, 0.08, (p1 - p0).Magnitude), CFrame.lookAt((p0 + p1) / 2, p1), Color3.fromRGB(70, 26, 32), { Material = Enum.Material.Metal, Collide = false, Shadow = false, Name = "Spoke" })
	end
	for i = 0, 7 do
		local a = (i / 8) * math.pi * 2 + math.pi / 8
		lampPost(plaza, at(30 * math.cos(a), 0, 30 * math.sin(a)), COLORS.WarmLamp)
	end

	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	if spawn ~= nil then
		spawn.Transparency = 1
		spawn.CanCollide = false
		for _, child in spawn:GetChildren() do
			if child:IsA("Decal") then
				child.Transparency = 1
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Stations
--------------------------------------------------------------------------------

local function buildPortal(hub: Folder)
	local portal = model(hub, "PortalStation", true)
	local z = -60
	-- Stepped console base.
	part(portal, Vector3.new(58, 2, 24), at(0, 1, z - 2), COLORS.Metal, { Material = Enum.Material.DiamondPlate, Name = "BaseStep1" })
	part(portal, Vector3.new(50, 2, 18), at(0, 3, z - 4), Color3.fromRGB(26, 24, 30), { Material = Enum.Material.Metal, Name = "BaseStep2" })
	part(portal, Vector3.new(46, 5, 12), at(0, 6.5, z - 5), Color3.fromRGB(18, 16, 22), { Name = "Slot" })
	neon(portal, Vector3.new(46.2, 0.3, 0.3), at(0, 9, z + 1.05), COLORS.RedNeon, "SlotGlow")

	-- The cartridge.
	local bodyCF = at(0, 30, z - 5)
	part(portal, Vector3.new(40, 48, 8), bodyCF, Color3.fromRGB(38, 36, 42), { Name = "CartridgeBody" })
	for i = 0, 5 do
		part(portal, Vector3.new(34, 0.8, 8.4), bodyCF * CFrame.new(0, 21.5 - i * 1.6, 0), Color3.fromRGB(26, 24, 30), { Name = "Groove", Collide = false })
	end
	part(portal, Vector3.new(40.4, 3, 8.4), bodyCF * CFrame.new(0, -22.5, 0), Color3.fromRGB(28, 26, 32), { Name = "Grip", Collide = false })

	-- Label = the static screen.
	local screen = part(portal, Vector3.new(32, 24, 0.4), bodyCF * CFrame.new(0, 2, 4.1), Color3.fromRGB(8, 8, 12), { Name = "PortalScreen", Collide = false })
	local gui = Instance.new("SurfaceGui")
	gui.Name = "PortalGui"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 24
	gui.LightInfluence = 0
	gui.Brightness = 1.15
	gui.ClipsDescendants = true
	gui.Parent = screen
	local staticClip = Instance.new("Frame")
	staticClip.Name = "StaticClip"
	staticClip.Size = UDim2.fromScale(1, 1)
	staticClip.BackgroundColor3 = Color3.fromRGB(10, 8, 14)
	staticClip.BorderSizePixel = 0
	staticClip.ClipsDescendants = true
	staticClip.ZIndex = 1
	staticClip.Parent = gui
	local static = Instance.new("ImageLabel")
	static.Name = "Static"
	static.BackgroundTransparency = 1
	static.Size = UDim2.fromScale(2, 2)
	static.Image = GameConfigs.Images.Static
	static.ImageTransparency = 0.7
	static.ImageColor3 = Color3.fromRGB(210, 170, 185)
	static.ScaleType = Enum.ScaleType.Tile
	static.TileSize = UDim2.fromOffset(192, 192)
	static.Parent = staticClip
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromScale(0.06, 0.08)
	title.Size = UDim2.fromScale(0.88, 0.28)
	title.Text = "CHOSEN.EXE"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextStrokeTransparency = 0.6
	title.Font = Enum.Font.Arcade
	title.TextScaled = true
	title.ZIndex = 2
	title.Parent = gui
	local sub = title:Clone()
	sub.Name = "Status"
	sub.Position = UDim2.fromScale(0.15, 0.72)
	sub.Size = UDim2.fromScale(0.7, 0.14)
	sub.Text = "PRESS PLAY"
	sub.TextColor3 = Color3.fromRGB(255, 70, 90)
	sub.Parent = gui
	light(screen, "SurfaceLight", Color3.fromRGB(255, 110, 120), 3, 46, { Face = Enum.NormalId.Back, Angle = 110 })
	-- TV set: plastic bezel around the screen, knobs, power LED, inner neon edge.
	local tvCF = bodyCF * CFrame.new(0, 2, 5.3)
	local bezel = Color3.fromRGB(74, 70, 82)
	part(portal, Vector3.new(41, 3.4, 2.4), tvCF * CFrame.new(0, 13.7, 0), bezel, { Material = Enum.Material.SmoothPlastic, Name = "Bezel" })
	part(portal, Vector3.new(41, 6, 2.4), tvCF * CFrame.new(0, -15, 0), bezel, { Material = Enum.Material.SmoothPlastic, Name = "Bezel" })
	for _, sx in { -1, 1 } do
		part(portal, Vector3.new(4.5, 24.2, 2.4), tvCF * CFrame.new(sx * 18.25, 0, 0), bezel, { Material = Enum.Material.SmoothPlastic, Name = "Bezel" })
	end
	local front = tvCF * CFrame.new(0, 0, 1.25)
	neon(portal, Vector3.new(32.6, 0.3, 0.12), front * CFrame.new(0, 12.15, 0), COLORS.RedNeon, "Rim")
	neon(portal, Vector3.new(32.6, 0.3, 0.12), front * CFrame.new(0, -12.15, 0), COLORS.RedNeon, "Rim")
	neon(portal, Vector3.new(0.3, 24.6, 0.12), front * CFrame.new(-16.15, 0, 0), COLORS.RedNeon, "Rim")
	neon(portal, Vector3.new(0.3, 24.6, 0.12), front * CFrame.new(16.15, 0, 0), COLORS.RedNeon, "Rim")
	for k, kx in { 12, 15.5 } do
		part(portal, Vector3.new(0.8, 2.2, 2.2), front * CFrame.new(kx, -15, 0.3) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(60, 58, 66), { Material = Enum.Material.Metal, Shape = Enum.PartType.Cylinder, Name = `Knob{k}`, Collide = false })
	end
	neon(portal, Vector3.new(0.7, 0.7, 0.12), front * CFrame.new(8.6, -15, 0.02), COLORS.RedNeon, "PowerLed")
	local brand = part(portal, Vector3.new(12, 2.4, 0.1), front * CFrame.new(-11, -15, 0.02), bezel, { Name = "BrandPlate", Collide = false })
	sign(brand, Enum.NormalId.Back, "CHOSEN·VISION", Color3.fromRGB(200, 196, 210), 30)

	-- Pylons.
	for _, sx in { -27, 27 } do
		part(portal, Vector3.new(4, 34, 4), at(sx, 17, z - 2), COLORS.Metal, { Material = Enum.Material.Metal, Name = "Pylon" })
		neon(portal, Vector3.new(0.6, 28, 4.2), at(sx, 18, z - 2), COLORS.RedNeon, "PylonStrip")
	end

	-- Queue pad in front.
	local padCF = at(0, 0, z + 22)
	local pad = part(portal, Vector3.new(0.3, 18, 18), padCF * CFrame.new(0, 0.15, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(20, 16, 22), { Material = Enum.Material.Metal, Shape = Enum.PartType.Cylinder, Name = "PortalPad" })
	ring(portal, padCF * CFrame.new(0, 0.32, 0), 9.4, 0.5, 32, COLORS.RedNeon, "PadRing")
	prompt(pad, "Play", "Queue", "PLAY", 16)
	portal.PrimaryPart = screen
end

local function buildGacha(hub: Folder)
	local gacha = model(hub, "GachaStation", true)
	local base = at(-72, 0, 0)
	local cf = CFrame.lookAt(base.Position, base.Position + Vector3.new(1, 0, 0))
	local red = Color3.fromRGB(200, 30, 44)

	part(gacha, Vector3.new(18, 2, 18), cf * CFrame.new(0, 1, 0), COLORS.Metal, { Material = Enum.Material.DiamondPlate, Name = "Pedestal" })
	part(gacha, Vector3.new(12, 10, 12), cf * CFrame.new(0, 7, 0), COLORS.Metal, { Material = Enum.Material.Metal, Name = "Cabinet" })
	for _, y in { 2.6, 11.6 } do
		part(gacha, Vector3.new(12.3, 0.6, 12.3), cf * CFrame.new(0, y, 0), red, { Material = Enum.Material.Metal, Name = "Trim", Collide = false })
	end
	local front = part(gacha, Vector3.new(8, 6, 0.4), cf * CFrame.new(0, 7.4, -6.1), Color3.fromRGB(20, 20, 26), { Name = "FrontPanel" })
	part(gacha, Vector3.new(1.6, 0.3, 0.3), cf * CFrame.new(2.2, 9.2, -6.4), COLORS.Gold, { Material = Enum.Material.Metal, Name = "CoinSlot", Collide = false })
	part(gacha, Vector3.new(0.6, 2.6, 2.6), cf * CFrame.new(-1.6, 8.2, -6.6) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(190, 190, 196), { Material = Enum.Material.Metal, Shape = Enum.PartType.Cylinder, Name = "CrankHub", Collide = false })
	local crank = model(gacha, "GachaCrank")
	part(crank, Vector3.new(0.5, 3, 0.5), cf * CFrame.new(-1.6, 9.4, -7.0), Color3.fromRGB(190, 190, 196), { Material = Enum.Material.Metal, Name = "Arm", Collide = false })
	part(crank, Vector3.new(1, 1, 1), cf * CFrame.new(-1.6, 10.9, -7.0), red, { Shape = Enum.PartType.Ball, Name = "Knob", Collide = false })
	crank.WorldPivot = cf * CFrame.new(-1.6, 8.2, -7.0)
	part(gacha, Vector3.new(3.6, 3, 0.5), cf * CFrame.new(0, 4.4, -6.15), Color3.fromRGB(6, 6, 8), { Name = "Chute", Collide = false })
	part(gacha, Vector3.new(10, 1, 10), cf * CFrame.new(0, 12.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(180, 180, 188), { Material = Enum.Material.Metal, Shape = Enum.PartType.Cylinder, Name = "Neck" })

	local dome = part(gacha, Vector3.new(13, 13, 13), cf * CFrame.new(0, 18.5, 0), Color3.fromRGB(200, 220, 255), { Material = Enum.Material.Glass, Shape = Enum.PartType.Ball, Name = "Dome", Transparency = 0.6, Shadow = false })
	light(dome, "PointLight", Color3.fromRGB(255, 90, 190), 2, 26, { Shadows = false })
	local capsules = model(gacha, "Capsules")
	local rarityColors = {
		Color3.fromRGB(172, 182, 198),
		Color3.fromRGB(60, 188, 255),
		Color3.fromRGB(186, 78, 255),
		Color3.fromRGB(255, 202, 52),
		Color3.fromRGB(255, 52, 118),
	}
	for i = 1, 26 do
		local r = rng:NextNumber(0, 4.2)
		local a = rng:NextNumber(0, math.pi * 2)
		local y = rng:NextNumber(-4.6, 0.5) * (1 - r / 7)
		local size = rng:NextNumber(1.6, 2.1)
		local color = rarityColors[math.min(5, 1 + math.floor((rng:NextNumber() ^ 1.8) * 5))]
		local capsule = part(capsules, Vector3.new(size, size, size), cf * CFrame.new(r * math.cos(a), 18.5 + y, r * math.sin(a)), color, { Shape = Enum.PartType.Ball, Name = "Capsule", Collide = false })
		capsule:SetAttribute("Capsule", i)
	end
	part(gacha, Vector3.new(6, 1.5, 6), cf * CFrame.new(0, 25.2, 0), red, { Material = Enum.Material.Metal, Name = "Cap" })
	neon(gacha, Vector3.new(2.6, 2.6, 2.6), cf * CFrame.new(0, 28.2, 0), Color3.fromRGB(255, 60, 150), "MythicCore").Shape = Enum.PartType.Ball
	local board = part(gacha, Vector3.new(12, 3.2, 0.5), cf * CFrame.new(0, 32.5, 0), Color3.fromRGB(16, 14, 20), { Name = "Sign", Collide = false })
	sign(board, Enum.NormalId.Front, "GACHA", COLORS.Gold, 30)
	sign(board, Enum.NormalId.Back, "GACHA", COLORS.Gold, 30)
	prompt(front, "Gacha", "Spin", "GACHA", 14)
	gacha.PrimaryPart = dome
end

local function buildWardrobe(hub: Folder)
	local wardrobe = model(hub, "WardrobeStation", true)
	local base = at(72, 0, 0)
	local cf = CFrame.lookAt(base.Position, base.Position + Vector3.new(-1, 0, 0))
	local wood = Color3.fromRGB(54, 30, 48)

	part(wardrobe, Vector3.new(20, 1, 16), cf * CFrame.new(0, 0.5, 0), COLORS.Metal, { Material = Enum.Material.DiamondPlate, Name = "Platform" })
	part(wardrobe, Vector3.new(10, 14, 4), cf * CFrame.new(0, 8, 5), wood, { Material = Enum.Material.Wood, Name = "Closet" })
	part(wardrobe, Vector3.new(9, 12.4, 0.3), cf * CFrame.new(0, 8, 3.1), Color3.fromRGB(10, 8, 12), { Name = "ClosetInside", Collide = false })
	-- Clothes on a rail.
	part(wardrobe, Vector3.new(8.6, 0.2, 0.2), cf * CFrame.new(0, 13, 3.6), Color3.fromRGB(150, 150, 156), { Material = Enum.Material.Metal, Name = "Rail", Collide = false })
	local clothes = { Color3.fromRGB(40, 90, 220), Color3.fromRGB(220, 60, 40), Color3.fromRGB(240, 200, 40), Color3.fromRGB(60, 200, 120), Color3.fromRGB(180, 60, 220) }
	for i, color in clothes do
		part(wardrobe, Vector3.new(1.2, 5, 1.6), cf * CFrame.new(-3.6 + (i - 1) * 1.8, 10.2, 3.8), color, { Material = Enum.Material.Fabric, Name = "Outfit", Collide = false })
	end
	-- Doors swung open.
	for _, side in { -1, 1 } do
		local hinge = cf * CFrame.new(side * 4.8, 8, 3)
		local door = hinge * CFrame.Angles(0, math.rad(side * 40), 0) * CFrame.new(-side * 2.35, 0, 0)
		part(wardrobe, Vector3.new(4.6, 12.6, 0.4), door, wood, { Material = Enum.Material.Wood, Name = "Door", Collide = false })
		part(wardrobe, Vector3.new(0.3, 1.2, 0.3), door * CFrame.new(-side * 1.8, 0, -0.35), COLORS.Gold, { Material = Enum.Material.Metal, Name = "Knob", Collide = false })
	end
	-- Mirror.
	part(wardrobe, Vector3.new(5, 9, 0.6), cf * CFrame.new(-7.2, 5.5, 2), COLORS.Gold, { Material = Enum.Material.Metal, Name = "MirrorFrame" })
	local glass = part(wardrobe, Vector3.new(4.2, 8.2, 0.1), cf * CFrame.new(-7.2, 5.5, 1.66), Color3.fromRGB(190, 200, 214), { Name = "Mirror", Collide = false })
	glass.Reflectance = 0.5
	-- Hologram pedestal.
	local pedestal = part(wardrobe, Vector3.new(1.4, 6, 6), cf * CFrame.new(2.5, 1.7, -3) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(28, 26, 34), { Material = Enum.Material.Metal, Shape = Enum.PartType.Cylinder, Name = "HoloPedestal" })
	ring(wardrobe, cf * CFrame.new(2.5, 2.45, -3), 2.6, 0.3, 20, Color3.fromRGB(190, 90, 255), "HoloRing")
	local holo = neon(wardrobe, Vector3.new(0.2, 5.6, 5.6), cf * CFrame.new(2.5, 6.5, -3) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(170, 90, 255), "WardrobeHolo")
	holo.Shape = Enum.PartType.Cylinder
	holo.Transparency = 0.7
	light(pedestal, "PointLight", Color3.fromRGB(180, 90, 255), 1.8, 22, { Shadows = false })
	local board = part(wardrobe, Vector3.new(12, 3, 0.5), cf * CFrame.new(0, 17, 4.5), Color3.fromRGB(16, 14, 20), { Name = "Sign", Collide = false })
	sign(board, Enum.NormalId.Front, "WARDROBE", Color3.fromRGB(200, 140, 255), 30)
	prompt(pedestal, "Wardrobe", "Styles", "WARDROBE", 14)
	wardrobe.PrimaryPart = pedestal
end

local function buildHallOfFame(hub: Folder)
	local hall = model(hub, "HallOfFame", true)
	local base = at(0, 0, 60)
	local cf = CFrame.lookAt(base.Position, base.Position + Vector3.new(0, 0, -1))

	part(hall, Vector3.new(38, 1.6, 16), cf * CFrame.new(0, 0.8, 0), Color3.fromRGB(30, 28, 34), { Material = Enum.Material.Marble, Name = "Stage" })
	neon(hall, Vector3.new(38.2, 0.3, 0.3), cf * CFrame.new(0, 1.5, -8.05), COLORS.Gold, "StageEdge")
	local pedestals = {
		{ X = 0, H = 6, Z = 0, Label = "1", Color = COLORS.Gold },
		{ X = -11, H = 4, Z = 1, Label = "2", Color = Color3.fromRGB(200, 205, 215) },
		{ X = 11, H = 3, Z = 1, Label = "3", Color = Color3.fromRGB(205, 128, 70) },
	}
	for index, spec in pedestals do
		local pcf = cf * CFrame.new(spec.X, 1.6 + spec.H / 2, spec.Z)
		local block = part(hall, Vector3.new(7, spec.H, 7), pcf, Color3.fromRGB(44, 42, 50), { Material = Enum.Material.Marble, Name = `Pedestal{index}` })
		part(hall, Vector3.new(7.3, 0.4, 7.3), pcf * CFrame.new(0, spec.H / 2 - 0.2, 0), spec.Color, { Material = Enum.Material.Metal, Name = "PedestalTop", Collide = false })
		sign(block, Enum.NormalId.Front, spec.Label, spec.Color, 20)
		local spot = part(hall, Vector3.new(1, 1, 1), pcf * CFrame.new(0, spec.H / 2 + 0.5, 0), Color3.new(), { Name = `StatueSpot{index}`, Collide = false, Transparency = 1, Shadow = false })
		spot:SetAttribute("Rank", index)
		local lamp = part(hall, Vector3.new(1, 1, 1), pcf * CFrame.new(0, spec.H / 2 + 14, -6), Color3.new(), { Name = "StatueLight", Collide = false, Transparency = 1, Shadow = false })
		lamp.CFrame = CFrame.lookAt(lamp.Position, spot.Position)
		light(lamp, "SpotLight", Color3.fromRGB(255, 226, 190), 2.4, 22, { Angle = 35, Face = Enum.NormalId.Front, Shadows = true })
	end

	-- Leaderboard wall behind the statues (filled by LobbyHubManager).
	local board = part(hall, Vector3.new(36, 15, 1), cf * CFrame.new(0, 11.5, 7.5), Color3.fromRGB(14, 12, 18), { Name = "LeaderboardBoard" })
	local gui = Instance.new("SurfaceGui")
	gui.Name = "BoardGui"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = board
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(20, 14)
	title.Size = UDim2.new(1, -40, 0, 70)
	title.Text = "HALL OF FAME"
	title.TextColor3 = COLORS.Gold
	title.Font = Enum.Font.Arcade
	title.TextScaled = true
	title.Parent = gui
	local rows = Instance.new("Frame")
	rows.Name = "Rows"
	rows.BackgroundTransparency = 1
	rows.Position = UDim2.fromOffset(30, 100)
	rows.Size = UDim2.new(1, -60, 1, -120)
	rows.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = rows
	for _, sx in { -19.5, 19.5 } do
		part(hall, Vector3.new(3, 22, 3), cf * CFrame.new(sx, 11, 7.5), COLORS.Metal, { Material = Enum.Material.Metal, Name = "Column" })
		neon(hall, Vector3.new(3.2, 0.5, 3.2), cf * CFrame.new(sx, 21.5, 7.5), COLORS.Gold, "ColumnCap")
	end
	hall.PrimaryPart = board
end

local function buildQuestBoard(hub: Folder)
	local quests = model(hub, "QuestBoard", true)
	local base = at(-36, 0, 34)
	local cf = CFrame.lookAt(base.Position, base.Position + Vector3.new(1, 0, -1))
	for _, sx in { -5.5, 5.5 } do
		part(quests, Vector3.new(0.8, 10, 0.8), cf * CFrame.new(sx, 5, 0), Color3.fromRGB(70, 50, 36), { Material = Enum.Material.Wood, Name = "Post" })
	end
	local board = part(quests, Vector3.new(11, 6.5, 0.5), cf * CFrame.new(0, 6.5, 0), Color3.fromRGB(150, 110, 70), { Material = Enum.Material.Cardboard, Name = "Board" })
	part(quests, Vector3.new(12, 0.6, 1.2), cf * CFrame.new(0, 10.1, 0), Color3.fromRGB(70, 50, 36), { Material = Enum.Material.Wood, Name = "Roof" })
	local noteColors = { Color3.fromRGB(240, 236, 210), Color3.fromRGB(250, 220, 90), Color3.fromRGB(240, 120, 130) }
	for i = 1, 6 do
		local nx = -3.8 + ((i - 1) % 3) * 3.8 + rng:NextNumber(-0.4, 0.4)
		local ny = 7.6 - math.floor((i - 1) / 3) * 2.6 + rng:NextNumber(-0.3, 0.3)
		part(quests, Vector3.new(2.4, 2, 0.06), cf * CFrame.new(nx, ny, -0.29) * CFrame.Angles(0, 0, math.rad(rng:NextNumber(-8, 8))), noteColors[rng:NextInteger(1, #noteColors)], { Name = "Note", Collide = false })
		neon(quests, Vector3.new(0.3, 0.3, 0.1), cf * CFrame.new(nx, ny + 0.8, -0.34), COLORS.RedNeon, "Pin")
	end
	local header = part(quests, Vector3.new(9, 1.4, 0.1), cf * CFrame.new(0, 11.3, -0.3), Color3.fromRGB(16, 14, 20), { Name = "Header", Collide = false })
	sign(header, Enum.NormalId.Front, "DAILY QUESTS", Color3.fromRGB(250, 220, 90), 30)
	prompt(board, "Quests", "Quests", "DAILY", 12)
	quests.PrimaryPart = board
end

local function buildMasteryShrine(hub: Folder)
	local shrine = model(hub, "MasteryShrine", true)
	local base = at(36, 0, 34)
	local cf = CFrame.lookAt(base.Position, base.Position + Vector3.new(-1, 0, -1))
	part(shrine, Vector3.new(9, 1, 9), cf * CFrame.new(0, 0.5, 0), COLORS.Metal, { Material = Enum.Material.DiamondPlate, Name = "Base" })
	local obelisk = part(shrine, Vector3.new(4, 13, 4), cf * CFrame.new(0, 7.5, 0), Color3.fromRGB(22, 20, 28), { Material = Enum.Material.Basalt, Name = "Obelisk" })
	part(shrine, Vector3.new(4.4, 1, 4.4), cf * CFrame.new(0, 14.5, 0), COLORS.Gold, { Material = Enum.Material.Metal, Name = "Cap", Collide = false })
	local classColors = { Color3.fromRGB(52, 168, 255), Color3.fromRGB(255, 120, 40), Color3.fromRGB(60, 230, 140), Color3.fromRGB(200, 90, 255) }
	for i, color in classColors do
		neon(shrine, Vector3.new(1.6, 1.6, 0.2), cf * CFrame.new(0, 3 + i * 2.2, -2.05), color, "ClassGlyph")
	end
	local header = part(shrine, Vector3.new(6, 1.2, 0.1), cf * CFrame.new(0, 2.2, -2.1), Color3.fromRGB(16, 14, 20), { Name = "Header", Collide = false })
	sign(header, Enum.NormalId.Front, "MASTERY", COLORS.Gold, 30)
	light(obelisk, "PointLight", Color3.fromRGB(255, 200, 120), 1.2, 16, { Shadows = false })
	prompt(obelisk, "Mastery", "Mastery", "CLASSES", 12)
	shrine.PrimaryPart = obelisk
end

local function buildArchiveTerminal(hub: Folder)
	local term = model(hub, "ArchiveTerminal", true)
	local base = at(0, 0, 42)
	local cf = CFrame.lookAt(base.Position, base.Position + Vector3.new(0, 0, -1))
	-- Retro stepped CRT archive desk
	part(term, Vector3.new(10.5, 1.2, 6.2), cf * CFrame.new(0, 0.6, 0), COLORS.Metal, { Material = Enum.Material.DiamondPlate, Name = "Base" })
	part(term, Vector3.new(8.8, 3.6, 4.6), cf * CFrame.new(0, 3.0, 0), Color3.fromRGB(22, 22, 30), { Material = Enum.Material.Metal, Name = "ConsoleDesk" })
	-- Tilted CRT housing + glowing green-cyan archive screen
	local crt = part(term, Vector3.new(7.4, 5.2, 4.2), cf * CFrame.new(0, 7.2, 0.2), Color3.fromRGB(34, 34, 42), { Material = Enum.Material.SmoothPlastic, Name = "CRTHousing" })
	local screen = part(term, Vector3.new(6.2, 4.0, 0.2), cf * CFrame.new(0, 7.3, -1.95), Color3.fromRGB(10, 26, 22), { Material = Enum.Material.SmoothPlastic, Name = "ArchiveScreen", Collide = false })
	local sgui = Instance.new("SurfaceGui")
	sgui.Name = "ArchiveScreenGui"
	sgui.Face = Enum.NormalId.Front
	sgui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sgui.PixelsPerStud = 42
	sgui.LightInfluence = 0
	sgui.Brightness = 1.2
	sgui.Parent = screen
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(8, 22, 18)
	bg.BorderSizePixel = 0
	bg.Parent = sgui
	local ttl = Instance.new("TextLabel")
	ttl.BackgroundTransparency = 1
	ttl.Position = UDim2.fromScale(0.06, 0.10)
	ttl.Size = UDim2.fromScale(0.88, 0.36)
	ttl.Font = Enum.Font.Arcade
	ttl.TextScaled = true
	ttl.TextColor3 = Color3.fromRGB(88, 255, 172)
	ttl.Text = "ARCHIVE"
	ttl.Parent = bg
	local sub = ttl:Clone()
	sub.Position = UDim2.fromScale(0.08, 0.52)
	sub.Size = UDim2.fromScale(0.84, 0.32)
	sub.TextColor3 = Color3.fromRGB(185, 255, 224)
	sub.Text = "DOSSIER • LOGS"
	sub.Parent = bg
	neon(term, Vector3.new(7.6, 0.22, 0.22), cf * CFrame.new(0, 9.9, -1.95), Color3.fromRGB(64, 240, 160), "TopTrim")
	neon(term, Vector3.new(7.6, 0.22, 0.22), cf * CFrame.new(0, 4.8, -1.95), Color3.fromRGB(64, 240, 160), "BotTrim")
	light(screen, "PointLight", Color3.fromRGB(72, 245, 175), 1.6, 18, { Shadows = false })
	prompt(crt, "Dossier", "Open Archive", "DOSSIER", 12)
	term.PrimaryPart = crt
end

--------------------------------------------------------------------------------
-- Track ring (time trial)
--------------------------------------------------------------------------------

local function chevrons(parent: Instance, cf: CFrame, color: Color3)
	for i = 0, 2 do
		local tip = cf * CFrame.new(0, 0, -1.4 - (i - 1) * 2.2)
		for _, side in { -1, 1 } do
			local tail = tip * CFrame.new(side * 1.7, 0, 1.7)
			local mid = (tip.Position + tail.Position) / 2
			neon(parent, Vector3.new(0.5, 0.1, (tail.Position - tip.Position).Magnitude + 0.3), CFrame.lookAt(mid, tip.Position), color, "Chevron")
		end
	end
end

local function buildTrack(hub: Folder)
	local track = folder(hub, "TimeTrial")
	local road = folder(track, "Road")
	local gates = folder(track, "Checkpoints")
	local decor = folder(track, "Decor")

	local springsFolder = workspace:FindFirstChild(GameConfigs.World.Springs) or folder(workspace, GameConfigs.World.Springs)
	local boostFolder = workspace:FindFirstChild(GameConfigs.World.BoostPads) or folder(workspace, GameConfigs.World.BoostPads)

	local twoPi = math.pi * 2
	local wallAngles = { math.rad(165), math.rad(335) }
	local function nearWall(theta: number): boolean
		for _, w in wallAngles do
			local d = math.abs(((theta - w + math.pi) % twoPi) - math.pi)
			if d < math.rad(1.5) then
				return true
			end
		end
		return false
	end

	for i = 0, TRACK_SEGMENTS - 1 do
		local t0 = (i / TRACK_SEGMENTS) * twoPi
		local t1 = ((i + 1) / TRACK_SEGMENTS) * twoPi
		local p0, p1 = trackPoint(t0), trackPoint(t1)
		local mid = (p0 + p1) / 2
		local len = (p1 - p0).Magnitude + 0.8
		local cf = CFrame.lookAt(mid + Vector3.new(0, 0.05, 0), p1 + Vector3.new(0, 0.05, 0))
		part(road, Vector3.new(TRACK_WIDTH, 0.6, len), cf, COLORS.Asphalt, { Material = Enum.Material.Asphalt, Name = "Road" })
		local curb = if i % 2 == 0 then COLORS.Red else COLORS.White
		for _, side in { -1, 1 } do
			part(road, Vector3.new(0.9, 0.7, len), cf * CFrame.new(side * (TRACK_WIDTH / 2 + 0.45), 0.05, 0), curb, { Name = "Curb", Collide = false })
		end
		if not nearWall((t0 + t1) / 2) and i % 2 == 0 then
			part(road, Vector3.new(0.4, 0.05, len * 0.45), cf * CFrame.new(0, 0.32, 0), Color3.fromRGB(150, 144, 136), { Material = Enum.Material.SmoothPlastic, Collide = false, Shadow = false, Name = "CentreLine" })
		end
		if i % 6 == 3 then
			local outward = Vector3.new(math.cos((t0 + t1) / 2) / TRACK_A, 0, math.sin((t0 + t1) / 2) / TRACK_B).Unit
			local postPos = mid + outward * (TRACK_WIDTH / 2 + 3)
			lampPost(decor, CFrame.new(postPos), if i % 12 == 3 then COLORS.RedNeon else Color3.fromRGB(255, 160, 120), 9)
		end
	end

	-- Checkpoint gates: 0 = start / finish (south), then west, north, east.
	local gateSpecs = {
		{ Index = 0, Theta = math.rad(90), Label = "START" },
		{ Index = 1, Theta = math.rad(180), Label = "CP 1" },
		{ Index = 2, Theta = math.rad(270), Label = "CP 2" },
		{ Index = 3, Theta = math.rad(0), Label = "CP 3" },
	}
	for _, spec in gateSpecs do
		local cf = trackFrame(spec.Theta)
		local gate = model(gates, `Gate{spec.Index}`)
		for _, side in { -1, 1 } do
			part(gate, Vector3.new(1.6, 13, 1.6), cf * CFrame.new(side * 8, 6.5, 0), COLORS.Metal, { Material = Enum.Material.Metal, Name = "Pillar" })
		end
		local bar = part(gate, Vector3.new(17.6, 2.2, 1.6), cf * CFrame.new(0, 13.6, 0), Color3.fromRGB(18, 16, 22), { Name = "Bar" })
		local color = if spec.Index == 0 then COLORS.White else COLORS.RedNeon
		neon(gate, Vector3.new(17.8, 0.3, 1.7), cf * CFrame.new(0, 12.4, 0), color, "BarGlow")
		sign(bar, Enum.NormalId.Front, spec.Label, color, 20)
		sign(bar, Enum.NormalId.Back, spec.Label, color, 20)
		local trigger = part(gate, Vector3.new(TRACK_WIDTH + 3, 12, 2), cf * CFrame.new(0, 6, 0), Color3.new(), { Name = "Trigger", Collide = false, Transparency = 1, Shadow = false })
		trigger.CanTouch = true
		trigger:SetAttribute("CheckpointIndex", spec.Index)
		gate:SetAttribute("CheckpointIndex", spec.Index)
		if spec.Index == 0 then
			-- Chequered start line.
			for k = 0, 11 do
				part(gate, Vector3.new(1, 0.06, 1), cf * CFrame.new(-5.5 + k, 0.36, if k % 2 == 0 then -0.5 else 0.5), Color3.new(0.92, 0.92, 0.95), { Name = "Checker", Collide = false })
			end
		end
	end

	-- Dash panels (MovementController launches along player direction / pad slope).
	for index, deg in { 120, 215, 300, 30 } do
		local cf = trackFrame(math.rad(deg), 0.38)
		local pad = part(boostFolder, Vector3.new(8, 0.15, 6), cf, Color3.fromRGB(255, 196, 40), { Material = Enum.Material.Neon, Collide = false, Name = `DashPanel{index}`, Shadow = false })
		pad:SetAttribute("BoostSpeed", 82)
		pad:SetAttribute("BoostDuration", 0.45)
		chevrons(decor, cf * CFrame.new(0, 0.1, 0), Color3.fromRGB(255, 90, 40))
	end

	-- Glitch walls across the road, each with a spring in front that hops over it.
	for index, theta in wallAngles do
		local cf = trackFrame(theta)
		local wall = model(decor, `GlitchWall{index}`)
		for k = 0, 6 do
			local h = rng:NextNumber(6.5, 9.5)
			local color = if k % 3 == 1 then Color3.fromRGB(255, 0, 214) elseif k % 3 == 2 then COLORS.Red else Color3.fromRGB(14, 12, 18)
			local material = if k % 3 == 0 then Enum.Material.Slate else Enum.Material.Neon
			part(wall, Vector3.new(2.1, h, 2.2), cf * CFrame.new(-6.3 + k * 2.1, h / 2 + 0.3, rng:NextNumber(-0.3, 0.3)), color, { Material = material, Name = "WallBlock" })
		end
		local springCF = trackFrame(theta - math.rad(5), 0.5) * CFrame.Angles(math.rad(-32), 0, 0)
		local spring = part(springsFolder, Vector3.new(5, 0.6, 5), springCF, Color3.fromRGB(255, 220, 40), { Material = Enum.Material.Neon, Collide = false, Name = `Spring_TT{index}`, Shadow = false })
		spring:SetAttribute("LaunchSpeed", GameConfigs.Movement.SpringLaunchSpeed)
		-- Coil and base under the pad (decor only).
		local baseCF = trackFrame(theta - math.rad(5), 0.3)
		part(decor, Vector3.new(6, 0.5, 6), baseCF, Color3.fromRGB(200, 30, 44), { Name = "SpringBase", Collide = false })
		for k = 1, 3 do
			part(decor, Vector3.new(0.4, 4.2, 4.2), baseCF * CFrame.new(0, 0.2 + k * 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(180, 180, 190), { Material = Enum.Material.Metal, Shape = Enum.PartType.Cylinder, Name = "Coil", Collide = false })
		end
	end

	-- Best-times board near the start line (TimeTrial fills "Rows").
	local boardBase = at(30, 0, 66)
	local boardCF = CFrame.lookAt(boardBase.Position, boardBase.Position + Vector3.new(0, 0, -1))
	for _, sx in { -6, 6 } do
		part(track, Vector3.new(0.8, 12, 0.8), boardCF * CFrame.new(sx, 6, 0), COLORS.Metal, { Material = Enum.Material.Metal, Name = "BoardPost" })
	end
	local board = part(track, Vector3.new(13, 8, 0.6), boardCF * CFrame.new(0, 8, 0), Color3.fromRGB(12, 12, 18), { Name = "TimeTrialBoard" })
	local gui = Instance.new("SurfaceGui")
	gui.Name = "BoardGui"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = board
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(16, 10)
	title.Size = UDim2.new(1, -32, 0, 44)
	title.Text = "BEST LAPS"
	title.TextColor3 = Color3.fromRGB(255, 200, 60)
	title.Font = Enum.Font.Arcade
	title.TextScaled = true
	title.Parent = gui
	local rows = Instance.new("Frame")
	rows.Name = "Rows"
	rows.BackgroundTransparency = 1
	rows.Position = UDim2.fromOffset(20, 64)
	rows.Size = UDim2.new(1, -40, 1, -80)
	rows.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 2)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = rows
end

--------------------------------------------------------------------------------
-- Far island with the EXE silhouette
--------------------------------------------------------------------------------

local function buildFarIsland(hub: Folder)
	local far = model(hub, "FarIsland", true)
	local origin = CFrame.new(-250, 18, -2470)
	for layer = 0, 4 do
		local radius = 26 - layer * 5
		local y = -layer * 5
		for gx = -3, 3 do
			for gz = -3, 3 do
				local x, z = gx * 8, gz * 8
				if math.sqrt(x * x + z * z) <= radius + rng:NextNumber(-3, 3) then
					part(far, Vector3.new(8, 5, 8), origin * CFrame.new(x, y - 2.5, z), if layer == 0 then Color3.fromRGB(36, 30, 36) else Color3.fromRGB(22, 18, 22), { Material = if layer == 0 then Enum.Material.Slate else Enum.Material.Rock, Name = "FarBlock", Shadow = false })
				end
			end
		end
	end
	-- Dead tree.
	part(far, Vector3.new(1.4, 14, 1.4), origin * CFrame.new(9, 7, 4), Color3.fromRGB(16, 12, 14), { Material = Enum.Material.Wood, Name = "Trunk" })
	part(far, Vector3.new(7, 1, 1), origin * CFrame.new(11, 12, 4) * CFrame.Angles(0, 0, math.rad(25)), Color3.fromRGB(16, 12, 14), { Material = Enum.Material.Wood, Name = "Branch" })
	part(far, Vector3.new(5, 0.8, 0.8), origin * CFrame.new(6.5, 10, 4) * CFrame.Angles(0, 0, math.rad(-30)), Color3.fromRGB(16, 12, 14), { Material = Enum.Material.Wood, Name = "Branch" })

	-- The silhouette: tall, thin, too-long arms, two red eyes. Faces the main island.
	local figure = model(far, "ExeSilhouette")
	local figurePos = (origin * CFrame.new(-4, 0, 2)).Position
	local fcf = CFrame.lookAt(figurePos, Vector3.new(CENTER.X, figurePos.Y, CENTER.Z))
	local black = Color3.fromRGB(6, 4, 8)
	for _, sx in { -0.9, 0.9 } do
		part(figure, Vector3.new(1.3, 8, 1.3), fcf * CFrame.new(sx, 4, 0), black, { Name = "Leg", Collide = false, Shadow = false })
		part(figure, Vector3.new(1.1, 9.5, 1.1), fcf * CFrame.new(sx * 2.9, 8.6, 0) * CFrame.Angles(0, 0, math.rad(sx * 6)), black, { Name = "Arm", Collide = false, Shadow = false })
	end
	part(figure, Vector3.new(4.4, 6.5, 2), fcf * CFrame.new(0, 11.2, 0), black, { Name = "Torso", Collide = false, Shadow = false })
	local head = part(figure, Vector3.new(3.2, 3.2, 3.2), fcf * CFrame.new(0, 16.3, 0), black, { Name = "Head", Collide = false, Shadow = false })
	for _, sx in { -0.7, 0.7 } do
		neon(figure, Vector3.new(0.6, 0.35, 0.2), fcf * CFrame.new(sx, 16.6, -1.62), Color3.fromRGB(255, 20, 30), "Eye")
	end
	light(head, "PointLight", Color3.fromRGB(255, 20, 30), 1.2, 10, { Shadows = false })
	figure.PrimaryPart = head
	figure:SetAttribute("HomeCFrame", fcf)
end

--------------------------------------------------------------------------------
-- Lifecycle
--------------------------------------------------------------------------------

local function isLobbyPlace(): boolean
	if GameConfigs.MATCH_PLACE_ID ~= 0 and game.PlaceId == GameConfigs.MATCH_PLACE_ID then
		return false
	end
	-- An arena loaded into this place (Studio tests of the old single-place setup) wins.
	return workspace:FindFirstChild(GameConfigs.World.Altars) == nil
end

local function spawnCFrame(): CFrame
	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	local pos = if spawn ~= nil then spawn.Position else at(0, 0, 0).Position
	return CFrame.new(pos + Vector3.new(0, 5, 0))
end

local function startVoidCatcher()
	local accumulated = 0
	RunService.Heartbeat:Connect(function(dt: number)
		accumulated += dt
		if accumulated < 0.5 then
			return
		end
		accumulated = 0
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
			if root ~= nil and root:IsA("BasePart") and root.Position.Y < VOID_Y and player:GetAttribute("InMatch") ~= true then
				root.AssemblyLinearVelocity = Vector3.zero
				character:PivotTo(spawnCFrame())
			end
		end
	end)
end

-- When a match is found the portal "swallows" the player: the root is
-- anchored and tweened into the screen. Cancelled queues release it.
local function startPortalPull(hub: Instance)
	local TweenService = game:GetService("TweenService")
	local station = hub:FindFirstChild("PortalStation")
	local screen = if station ~= nil then station:FindFirstChild("PortalScreen", true) else nil
	if screen == nil or not screen:IsA("BasePart") then
		return
	end
	local pulled: { [Player]: Tween } = {}

	local function release(player: Player)
		local tween = pulled[player]
		if tween == nil then
			return
		end
		pulled[player] = nil
		tween:Cancel()
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if root ~= nil and root:IsA("BasePart") then
			root.Anchored = false
			character:PivotTo(spawnCFrame())
		end
	end

	local function sync(player: Player)
		local state = player:GetAttribute("QueueState")
		if state == "MatchFound" or state == "Teleporting" then
			if pulled[player] ~= nil then
				return
			end
			local character = player.Character
			local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
			if root == nil or not root:IsA("BasePart") then
				return
			end
			root.Anchored = true
			local target = screen.CFrame * CFrame.new(0, -4, 0)
			local tween = TweenService:Create(root, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = target })
			pulled[player] = tween
			tween:Play()
		else
			release(player)
		end
	end

	local function hook(player: Player)
		player:GetAttributeChangedSignal("QueueState"):Connect(function()
			sync(player)
		end)
		player.CharacterAdded:Connect(function()
			pulled[player] = nil
		end)
	end
	Players.PlayerAdded:Connect(hook)
	Players.PlayerRemoving:Connect(function(player)
		pulled[player] = nil
	end)
	for _, player in Players:GetPlayers() do
		hook(player)
	end
end

function LobbyIsland.IsActive(): boolean
	return started
end

function LobbyIsland.Start()
	if started or not isLobbyPlace() then
		return
	end
	started = true

	local hubName = GameConfigs.World.LobbyHub
	local old = workspace:FindFirstChild(hubName)
	if old ~= nil then
		old.Name = "LobbyHub_Legacy"
		old.Parent = ServerStorage
	end
	local baseplate = workspace:FindFirstChild("Baseplate")
	if baseplate ~= nil then
		baseplate:Destroy()
	end

	-- Build off-workspace, then parent each piece.
	local hub = Instance.new("Folder")
	hub.Name = hubName
	buildGround(hub)
	buildPlaza(hub)
	buildPortal(hub)
	buildGacha(hub)
	buildWardrobe(hub)
	buildHallOfFame(hub)
	buildQuestBoard(hub)
	buildMasteryShrine(hub)
	buildArchiveTerminal(hub)
	buildTrack(hub)
	buildFarIsland(hub)
	hub.Parent = workspace
	-- Grime at the foot of every block standing on the island (shared/Util/Weathering).
	Weathering.ApplyAll(hub)

	workspace:SetAttribute("LobbyMood", "Eclipse")
	startVoidCatcher()
	startPortalPull(hub)
end

return LobbyIsland
