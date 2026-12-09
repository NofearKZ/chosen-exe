--!strict
--[[
	MenuRoom: builds the main menu's TV room on the client (local parts only), far away
	from the lobby so nothing of the island shows through the window.

	A small bedroom at night: a CRT on a cabinet, a console with the CHOSEN.EXE cartridge on
	the rug, a lamp, a shelf with a plush that sometimes turns its head, and a rainy window
	with a moon over a dark skyline. Blocky parts, to match the arena.

	Room space: the floor top is y = 0 and the camera looks toward -Z at the back wall:
	window on the left, the TV in the middle, the shelf with the plush on the right.
]]

local MenuRoom = {}

export type Room = {
	Folder: Folder,
	Screen: BasePart, -- CRT glass; its Back face (+Z) looks at the camera
	ScreenLight: SurfaceLight,
	Cartridge: Model,
	CartridgeHome: CFrame,
	CartridgeInserted: CFrame,
	ConsoleLed: BasePart,
	TvLed: BasePart,
	Pickables: { Instance },
	PlushHead: Model,
	PlushHeadHome: CFrame,
	PlushEye: BasePart,
	LampLight: PointLight,
	LampShade: BasePart,
	MoonLight: SpotLight,
	SkyGradient: Frame,
	CameraCF: CFrame,
	DiveCF: CFrame,
	SoundAnchor: BasePart,
}

local ORIGIN = CFrame.new(0, 900, 5200)

local WOOD = Color3.fromRGB(58, 40, 32)
local WOOD_DARK = Color3.fromRGB(44, 30, 25)
local WALL = Color3.fromRGB(54, 64, 83)
local CONSOLE_GREY = Color3.fromRGB(176, 172, 166)

local function at(x: number, y: number, z: number): CFrame
	return ORIGIN * CFrame.new(x, y, z)
end

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?,
	shape: Enum.PartType?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	if shape ~= nil then
		p.Shape = shape
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function surfaceText(
	host: BasePart,
	face: Enum.NormalId,
	pixelsPerStud: number,
	text: string,
	color: Color3,
	font: Enum.Font,
	background: Color3?
): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pixelsPerStud
	gui.LightInfluence = 0.6
	gui.Parent = host
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = if background ~= nil then 0 else 1
	label.BackgroundColor3 = background or Color3.new()
	label.BorderSizePixel = 0
	label.Text = text
	label.TextColor3 = color
	label.Font = font
	label.TextScaled = true
	label.TextWrapped = true
	label.Parent = gui
	return gui
end

-- Walls, floor, ceiling and trim.
local function buildShell(folder: Folder)
	local shell = Instance.new("Folder")
	shell.Name = "Shell"
	shell.Parent = folder

	part(shell, "Floor", Vector3.new(30, 1, 26), at(0, -0.5, 0), Color3.fromRGB(62, 44, 34), Enum.Material.WoodPlanks)
	part(shell, "Ceiling", Vector3.new(30, 1, 26), at(0, 12.5, 0), Color3.fromRGB(26, 28, 36), Enum.Material.Plaster)
	part(shell, "FrontWall", Vector3.new(30, 13, 1), at(0, 6, 12.5), WALL, Enum.Material.Plaster)
	part(shell, "RightWall", Vector3.new(1, 13, 26), at(14.5, 6, 0), WALL, Enum.Material.Plaster)
	part(shell, "LeftWall", Vector3.new(1, 13, 26), at(-14.5, 6, 0), WALL, Enum.Material.Plaster)

	-- Back wall around the window opening (x -12 .. -6, y 3.7 .. 8.7).
	part(shell, "BackWallLeft", Vector3.new(3, 13, 1), at(-13.5, 6, -12.5), WALL, Enum.Material.Plaster)
	part(shell, "BackWallRight", Vector3.new(21, 13, 1), at(4.5, 6, -12.5), WALL, Enum.Material.Plaster)
	part(shell, "BackWallLow", Vector3.new(6, 3.7, 1), at(-9, 1.85, -12.5), WALL, Enum.Material.Plaster)
	part(shell, "BackWallHigh", Vector3.new(6, 3.8, 1), at(-9, 10.6, -12.5), WALL, Enum.Material.Plaster)

	-- Wainscot, chair rail and wallpaper stripes on the back wall.
	part(shell, "Wainscot", Vector3.new(28, 3.4, 0.2), at(0, 1.7, -11.9), WOOD_DARK, Enum.Material.Wood)
	part(shell, "ChairRail", Vector3.new(28, 0.25, 0.35), at(0, 3.45, -11.85), WOOD, Enum.Material.Wood)
	for x = -12.6, 12.6, 2.4 do
		if x < -12.4 or x > -5.4 then
			part(shell, "Stripe", Vector3.new(0.5, 8.4, 0.06), at(x, 7.8, -11.97), Color3.fromRGB(64, 75, 98), Enum.Material.Plaster)
		end
	end
	part(shell, "BaseboardR", Vector3.new(0.25, 0.5, 24), at(13.88, 0.25, 0), WOOD_DARK, Enum.Material.Wood)
	part(shell, "BaseboardL", Vector3.new(0.25, 0.5, 24), at(-13.88, 0.25, 0), WOOD_DARK, Enum.Material.Wood)
	part(shell, "CeilingLamp", Vector3.new(2.5, 0.3, 2.5), at(0, 11.85, -1), Color3.fromRGB(30, 30, 34))

	-- Rug.
	part(shell, "RugEdge", Vector3.new(13, 0.08, 10.5), at(0, 0.04, -4.5), Color3.fromRGB(110, 84, 58), Enum.Material.Fabric)
	part(shell, "Rug", Vector3.new(12, 0.1, 9.5), at(0, 0.05, -4.5), Color3.fromRGB(72, 18, 26), Enum.Material.Fabric)

	-- Posters on the back wall.
	local poster = part(shell, "Poster", Vector3.new(2.8, 3.8, 0.08), at(6.3, 7.7, -11.9), Color3.fromRGB(12, 12, 16))
	local posterGui = Instance.new("SurfaceGui")
	posterGui.Face = Enum.NormalId.Back
	posterGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	posterGui.PixelsPerStud = 60
	posterGui.LightInfluence = 0.8
	posterGui.Parent = poster
	local function posterLine(text: string, y: number, h: number, color: Color3)
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromScale(0.08, y)
		label.Size = UDim2.fromScale(0.84, h)
		label.Text = text
		label.TextColor3 = color
		label.Font = Enum.Font.Arcade
		label.TextScaled = true
		label.Parent = posterGui
	end
	posterLine("CHOSEN", 0.08, 0.16, Color3.fromRGB(230, 30, 50))
	posterLine(".EXE", 0.25, 0.1, Color3.fromRGB(230, 230, 240))
	posterLine("X", 0.42, 0.26, Color3.fromRGB(150, 14, 28))
	posterLine("IT PLAYS YOU", 0.8, 0.07, Color3.fromRGB(160, 160, 176))

	local score = part(shell, "ScorePoster", Vector3.new(2.4, 2.6, 0.08), at(11.4, 8.9, -11.9), Color3.fromRGB(20, 26, 46))
	surfaceText(score, Enum.NormalId.Back, 60, "HI-SCORE\n\n000000\n\nNO ONE\nESCAPED", Color3.fromRGB(90, 220, 255), Enum.Font.Arcade)
end

-- Cabinet, CRT, console, cartridge and controller. Fills the room record.
local function buildTv(folder: Folder, room: { [string]: any })
	local tv = Instance.new("Folder")
	tv.Name = "TvCorner"
	tv.Parent = folder

	-- Cabinet.
	part(tv, "Cabinet", Vector3.new(10, 2.6, 3.4), at(0, 1.3, -10.2), WOOD_DARK, Enum.Material.Wood)
	part(tv, "CabinetTop", Vector3.new(10.3, 0.2, 3.6), at(0, 2.7, -10.2), WOOD, Enum.Material.Wood)
	for _, x in { -2.4, 2.4 } do
		part(tv, "Drawer", Vector3.new(4.3, 1.7, 0.1), at(x, 1.3, -8.45), Color3.fromRGB(56, 39, 31), Enum.Material.Wood)
		part(tv, "Handle", Vector3.new(1.0, 0.15, 0.15), at(x, 1.65, -8.35), Color3.fromRGB(150, 140, 120), Enum.Material.Metal)
	end

	-- CRT body, bezel and glass.
	part(tv, "TvBody", Vector3.new(7.2, 5.4, 4.4), at(0, 5.5, -10.0), Color3.fromRGB(38, 38, 42))
	part(tv, "Bezel", Vector3.new(7.2, 5.4, 0.2), at(0, 5.5, -7.7), Color3.fromRGB(28, 28, 32))
	local screen = part(tv, "Screen", Vector3.new(5.0, 3.8, 0.12), at(-0.7, 5.75, -7.56), Color3.fromRGB(6, 8, 12))
	screen.Reflectance = 0.04
	-- Inner bezel lip around the glass.
	local lip = Color3.fromRGB(16, 16, 18)
	part(tv, "LipTop", Vector3.new(5.4, 0.22, 0.14), at(-0.7, 7.76, -7.55), lip)
	part(tv, "LipBottom", Vector3.new(5.4, 0.22, 0.14), at(-0.7, 3.74, -7.55), lip)
	part(tv, "LipLeft", Vector3.new(0.22, 4.2, 0.14), at(-3.31, 5.75, -7.55), lip)
	part(tv, "LipRight", Vector3.new(0.22, 4.2, 0.14), at(1.91, 5.75, -7.55), lip)

	local screenLight = Instance.new("SurfaceLight")
	screenLight.Face = Enum.NormalId.Back
	screenLight.Color = Color3.fromRGB(150, 175, 255)
	screenLight.Brightness = 5
	screenLight.Range = 26
	screenLight.Angle = 110
	screenLight.Shadows = true
	screenLight.Parent = screen

	-- Knobs, speaker grille, power LED, brand plate.
	for _, y in { 6.7, 5.6 } do
		part(tv, "Knob", Vector3.new(0.4, 0.7, 0.7), at(2.75, y, -7.45) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(64, 64, 68), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		part(tv, "KnobMark", Vector3.new(0.08, 0.25, 0.05), at(2.75, y + 0.15, -7.24), Color3.fromRGB(210, 210, 210))
	end
	for i = 0, 4 do
		part(tv, "Grille", Vector3.new(1.1, 0.08, 0.05), at(2.75, 4.0 + i * 0.16, -7.58), Color3.fromRGB(16, 16, 18))
	end
	local tvLed = part(tv, "TvLed", Vector3.new(0.18, 0.18, 0.06), at(2.75, 3.4, -7.58), Color3.fromRGB(60, 255, 120), Enum.Material.Neon)
	local brand = part(tv, "Brand", Vector3.new(2.0, 0.32, 0.02), at(-0.7, 3.35, -7.6), Color3.fromRGB(28, 28, 32))
	surfaceText(brand, Enum.NormalId.Back, 90, "VOIDVISION", Color3.fromRGB(170, 170, 180), Enum.Font.Arcade)

	-- Rabbit-ear antenna.
	local antennaBase = at(0, 8.35, -10.6)
	part(tv, "AntennaBase", Vector3.new(1.0, 0.3, 0.8), antennaBase, Color3.fromRGB(24, 24, 26))
	for _, angle in { 62, 118 } do
		local rot = antennaBase * CFrame.Angles(0, 0, math.rad(angle))
		part(tv, "AntennaRod", Vector3.new(4.0, 0.08, 0.08), rot * CFrame.new(2, 0, 0), Color3.fromRGB(170, 170, 176), Enum.Material.Metal, Enum.PartType.Cylinder)
		part(tv, "AntennaTip", Vector3.new(0.22, 0.22, 0.22), rot * CFrame.new(4, 0, 0), Color3.fromRGB(170, 170, 176), Enum.Material.Metal, Enum.PartType.Ball)
	end

	-- Console on the rug.
	local console = part(tv, "Console", Vector3.new(3.4, 0.8, 2.4), at(2.6, 0.52, -5.4), CONSOLE_GREY)
	console.CanQuery = true -- clickable (PLAY)
	part(tv, "ConsoleTop", Vector3.new(3.4, 0.06, 1.0), at(2.6, 0.95, -6.05), Color3.fromRGB(60, 60, 64))
	part(tv, "Slot", Vector3.new(2.1, 0.07, 0.44), at(2.6, 0.95, -5.4), Color3.fromRGB(12, 12, 14))
	for i = 0, 2 do
		part(tv, "Vent", Vector3.new(1.2, 0.05, 0.04), at(3.4, 0.38 + i * 0.12, -4.19), Color3.fromRGB(90, 90, 94))
	end
	part(tv, "PowerSwitch", Vector3.new(0.42, 0.12, 0.3), at(1.5, 0.97, -4.9), Color3.fromRGB(40, 40, 44))
	local consoleLed = part(tv, "ConsoleLed", Vector3.new(0.22, 0.14, 0.05), at(1.4, 0.6, -4.18), Color3.fromRGB(50, 10, 12), Enum.Material.Neon)

	-- Cartridge (moves as one model).
	local cartridge = Instance.new("Model")
	cartridge.Name = "Cartridge"
	local home = at(2.6, 1.45, -5.4)
	local body = part(cartridge, "Body", Vector3.new(1.9, 1.4, 0.34), home, Color3.fromRGB(34, 34, 38))
	body.CanQuery = true
	local label = part(cartridge, "Label", Vector3.new(1.5, 0.85, 0.02), home * CFrame.new(0, -0.08, 0.18), Color3.fromRGB(178, 24, 38))
	label.CanQuery = true
	local labelGui = Instance.new("SurfaceGui")
	labelGui.Face = Enum.NormalId.Back
	labelGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	labelGui.PixelsPerStud = 120
	labelGui.LightInfluence = 0.7
	labelGui.Parent = label
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromScale(0.06, 0.12)
	title.Size = UDim2.fromScale(0.88, 0.42)
	title.Text = "CHOSEN.EXE"
	title.TextColor3 = Color3.fromRGB(245, 240, 240)
	title.Font = Enum.Font.Arcade
	title.TextScaled = true
	title.Parent = labelGui
	local sub = title:Clone()
	sub.Position = UDim2.fromScale(0.06, 0.62)
	sub.Size = UDim2.fromScale(0.88, 0.22)
	sub.Text = "CARTRIDGE 01"
	sub.TextColor3 = Color3.fromRGB(20, 8, 10)
	sub.Parent = labelGui
	for i = 0, 2 do
		local ridge = part(cartridge, "Ridge", Vector3.new(1.7, 0.05, 0.38), home * CFrame.new(0, 0.6 - i * 0.1, 0), Color3.fromRGB(24, 24, 28))
		ridge.CanQuery = true
	end
	cartridge.PrimaryPart = body
	cartridge.Parent = tv

	-- Controller and its cable.
	local padCF = at(5.0, 0.27, -3.5) * CFrame.Angles(0, math.rad(25), 0)
	part(tv, "Pad", Vector3.new(1.5, 0.32, 0.9), padCF, CONSOLE_GREY)
	part(tv, "PadDpad", Vector3.new(0.34, 0.06, 0.12), padCF * CFrame.new(-0.42, 0.18, 0), Color3.fromRGB(30, 30, 34))
	part(tv, "PadDpad2", Vector3.new(0.12, 0.06, 0.34), padCF * CFrame.new(-0.42, 0.18, 0), Color3.fromRGB(30, 30, 34))
	part(tv, "PadA", Vector3.new(0.14, 0.06, 0.14), padCF * CFrame.new(0.36, 0.18, 0.08), Color3.fromRGB(190, 30, 40), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	part(tv, "PadB", Vector3.new(0.14, 0.06, 0.14), padCF * CFrame.new(0.55, 0.18, -0.1), Color3.fromRGB(190, 30, 40), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	part(tv, "PadCable", Vector3.new(0.08, 0.08, 1.4), at(4.15, 0.16, -4.15) * CFrame.Angles(0, math.rad(-40), 0), Color3.fromRGB(18, 18, 20))

	-- Floor clutter.
	part(tv, "GameCase", Vector3.new(1.0, 0.15, 1.4), at(-2.6, 0.18, -4.0) * CFrame.Angles(0, math.rad(15), 0), Color3.fromRGB(22, 32, 70))
	part(tv, "GameCase2", Vector3.new(1.0, 0.15, 1.4), at(-1.5, 0.18, -2.9) * CFrame.Angles(0, math.rad(-8), 0), Color3.fromRGB(70, 20, 24))
	part(tv, "Can", Vector3.new(0.55, 0.32, 0.32), at(-4.4, 0.38, -2.4) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(170, 30, 30), Enum.Material.Metal, Enum.PartType.Cylinder)

	-- Clock on the cabinet: frozen at 03:33.
	local clock = part(tv, "Clock", Vector3.new(1.3, 0.6, 0.6), at(-4.55, 3.1, -9.0), Color3.fromRGB(16, 16, 18))
	local clockFace = part(tv, "ClockFace", Vector3.new(1.15, 0.42, 0.02), at(-4.55, 3.1, -8.69), Color3.fromRGB(10, 4, 4))
	local clockGui = surfaceText(clockFace, Enum.NormalId.Back, 120, "03:33", Color3.fromRGB(255, 40, 40), Enum.Font.Arcade)
	clockGui.LightInfluence = 0
	clockGui.Brightness = 2
	local _ = clock

	room.Screen = screen
	room.ScreenLight = screenLight
	room.Cartridge = cartridge
	room.CartridgeHome = home
	room.CartridgeInserted = home * CFrame.new(0, -0.78, 0)
	room.ConsoleLed = consoleLed
	room.TvLed = tvLed
	room.Pickables = { cartridge, console }
	room.SoundAnchor = screen
end

-- Side table with a lamp (left) and the shelf with the plush (right).
local function buildFurniture(folder: Folder, room: { [string]: any })
	local furniture = Instance.new("Folder")
	furniture.Name = "Furniture"
	furniture.Parent = folder

	local tx, tz = -12.2, -7.2
	part(furniture, "TableTop", Vector3.new(2.6, 0.2, 2.6), at(tx, 2.4, tz), WOOD, Enum.Material.Wood)
	for _, dx in { -1.1, 1.1 } do
		for _, dz in { -1.1, 1.1 } do
			part(furniture, "TableLeg", Vector3.new(0.2, 2.3, 0.2), at(tx + dx, 1.15, tz + dz), WOOD_DARK, Enum.Material.Wood)
		end
	end
	part(furniture, "LampBase", Vector3.new(0.3, 1.0, 1.0), at(tx, 2.65, tz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(40, 36, 32), Enum.Material.Metal, Enum.PartType.Cylinder)
	part(furniture, "LampStem", Vector3.new(0.15, 1.4, 0.15), at(tx, 3.5, tz), Color3.fromRGB(40, 36, 32), Enum.Material.Metal)
	local shade = part(furniture, "LampShade", Vector3.new(1.6, 1.2, 1.6), at(tx, 4.6, tz), Color3.fromRGB(205, 146, 92), Enum.Material.Fabric)
	shade.Transparency = 0.12
	shade.CastShadow = false
	local bulb = part(furniture, "Bulb", Vector3.new(0.35, 0.35, 0.35), at(tx, 4.3, tz), Color3.fromRGB(255, 190, 120), Enum.Material.Neon, Enum.PartType.Ball)
	bulb.CastShadow = false
	local lampLight = Instance.new("PointLight")
	lampLight.Color = Color3.fromRGB(255, 168, 100)
	lampLight.Brightness = 1.6
	lampLight.Range = 16
	lampLight.Shadows = false
	lampLight.Parent = bulb

	-- Shelf.
	part(furniture, "Shelf", Vector3.new(6, 0.25, 2.2), at(11.0, 5.4, -10.9), WOOD, Enum.Material.Wood)
	for _, x in { 8.6, 13.4 } do
		part(furniture, "Bracket", Vector3.new(0.25, 0.6, 0.3), at(x, 5.0, -11.75), Color3.fromRGB(40, 36, 32), Enum.Material.Metal)
	end
	local caseColors = { Color3.fromRGB(30, 40, 90), Color3.fromRGB(90, 20, 30), Color3.fromRGB(20, 70, 40) }
	for i, color in caseColors do
		part(furniture, "ShelfCase", Vector3.new(0.35, 1.3, 0.9), at(12.2 + i * 0.4, 6.18, -11.2), color)
	end

	-- Plush: sits on the shelf watching the TV; front = -Z of its frame.
	local plushPos = (at(10.0, 5.525, -10.8)).Position
	local plushCF = CFrame.lookAt(plushPos, plushPos + (ORIGIN:VectorToWorldSpace(Vector3.new(-1, 0, 0.3))))
	local plush = Instance.new("Model")
	plush.Name = "Plush"
	local fabric = Color3.fromRGB(190, 150, 150)
	local stitch = Color3.fromRGB(120, 18, 30)
	part(plush, "Body", Vector3.new(1.1, 1.0, 0.8), plushCF * CFrame.new(0, 0.5, 0), fabric, Enum.Material.Fabric)
	for _, sx in { -0.3, 0.3 } do
		part(plush, "Leg", Vector3.new(0.35, 0.3, 0.7), plushCF * CFrame.new(sx, 0.15, -0.45), fabric, Enum.Material.Fabric)
	end
	for _, sx in { -0.68, 0.68 } do
		part(plush, "Arm", Vector3.new(0.3, 0.7, 0.3), plushCF * CFrame.new(sx, 0.5, -0.05) * CFrame.Angles(0, 0, math.rad(sx > 0 and 12 or -12)), fabric, Enum.Material.Fabric)
	end
	part(plush, "Patch", Vector3.new(0.4, 0.4, 0.04), plushCF * CFrame.new(0.15, 0.55, -0.41), Color3.fromRGB(110, 120, 150), Enum.Material.Fabric)

	local head = Instance.new("Model")
	head.Name = "PlushHead"
	local headColor = Color3.fromRGB(196, 156, 156)
	local headPart = part(head, "Head", Vector3.new(1.4, 1.2, 1.2), plushCF * CFrame.new(0, 1.62, 0), headColor, Enum.Material.Fabric)
	for _, sx in { -0.45, 0.45 } do
		part(head, "Ear", Vector3.new(0.35, 0.6, 0.25), plushCF * CFrame.new(sx, 2.45, 0) * CFrame.Angles(0, 0, math.rad(sx > 0 and -14 or 14)), headColor, Enum.Material.Fabric)
	end
	-- Left eye: a button that can glow; right eye: a stitched X.
	local eye = part(head, "Eye", Vector3.new(0.08, 0.32, 0.32), plushCF * CFrame.new(-0.32, 1.75, -0.61) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(10, 10, 12), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	for _, angle in { 45, -45 } do
		part(head, "XEye", Vector3.new(0.36, 0.07, 0.04), plushCF * CFrame.new(0.32, 1.75, -0.61) * CFrame.Angles(0, 0, math.rad(angle)), stitch)
	end
	part(head, "Mouth", Vector3.new(0.6, 0.05, 0.04), plushCF * CFrame.new(0, 1.32, -0.61), stitch)
	for _, sx in { -0.2, 0, 0.2 } do
		part(head, "MouthStitch", Vector3.new(0.05, 0.2, 0.04), plushCF * CFrame.new(sx, 1.32, -0.61), stitch)
	end
	head.PrimaryPart = headPart
	local neck = plushCF * CFrame.new(0, 1.02, 0)
	head.WorldPivot = neck
	head.Parent = plush
	plush.Parent = furniture

	room.PlushHead = head
	room.PlushHeadHome = neck
	room.PlushEye = eye
	room.LampLight = lampLight
	room.LampShade = shade
end

-- Window frame, curtains, rain, the moon and the skyline outside.
local function buildWindow(folder: Folder, room: { [string]: any })
	local win = Instance.new("Folder")
	win.Name = "Window"
	win.Parent = folder

	local frameColor = Color3.fromRGB(64, 46, 36)
	part(win, "FrameTop", Vector3.new(7.6, 0.4, 0.5), at(-9, 8.9, -11.9), frameColor, Enum.Material.Wood)
	part(win, "Sill", Vector3.new(8.2, 0.3, 1.2), at(-9, 3.55, -11.6), frameColor, Enum.Material.Wood)
	part(win, "FrameL", Vector3.new(0.4, 5.4, 0.5), at(-12.7, 6.2, -11.9), frameColor, Enum.Material.Wood)
	part(win, "FrameR", Vector3.new(0.4, 5.4, 0.5), at(-5.3, 6.2, -11.9), frameColor, Enum.Material.Wood)
	part(win, "MullionV", Vector3.new(0.2, 5, 0.25), at(-9, 6.2, -12.2), frameColor, Enum.Material.Wood)
	part(win, "MullionH", Vector3.new(6, 0.2, 0.25), at(-9, 6.2, -12.2), frameColor, Enum.Material.Wood)
	local glass = part(win, "Glass", Vector3.new(6, 5, 0.08), at(-9, 6.2, -12.3), Color3.fromRGB(80, 100, 130), Enum.Material.Glass)
	glass.Transparency = 0.6
	glass.CastShadow = false

	-- Drops running down the glass.
	local drops = Instance.new("ParticleEmitter")
	drops.Name = "Drops"
	drops.EmissionDirection = Enum.NormalId.Back
	drops.Speed = NumberRange.new(0)
	drops.Acceleration = Vector3.new(0, -3, 0)
	drops.Lifetime = NumberRange.new(1.2, 2.2)
	drops.Rate = 18
	drops.Size = NumberSequence.new(0.09)
	drops.Color = ColorSequence.new(Color3.fromRGB(190, 210, 240))
	drops.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) })
	drops.LightEmission = 0.2
	drops.LockedToPart = true
	drops.Parent = glass

	local curtain = Color3.fromRGB(66, 16, 26)
	part(win, "CurtainL", Vector3.new(2.2, 7.5, 0.3), at(-13.1, 6.6, -11.65), curtain, Enum.Material.Fabric)
	part(win, "CurtainR", Vector3.new(2.2, 7.5, 0.3), at(-4.9, 6.6, -11.65), curtain, Enum.Material.Fabric)
	part(win, "CurtainRod", Vector3.new(12, 0.15, 0.15), at(-9, 10.4, -11.55), Color3.fromRGB(90, 84, 70), Enum.Material.Metal)

	-- Outside: night sky backdrop with a gradient, the moon, a skyline.
	local sky = part(win, "SkyBackdrop", Vector3.new(130, 70, 1), at(-40, 14, -84), Color3.fromRGB(8, 10, 24))
	sky.CastShadow = false
	local skyGui = Instance.new("SurfaceGui")
	skyGui.Face = Enum.NormalId.Back
	skyGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	skyGui.PixelsPerStud = 4
	skyGui.LightInfluence = 0
	skyGui.Parent = sky
	local skyFrame = Instance.new("Frame")
	skyFrame.Size = UDim2.fromScale(1, 1)
	skyFrame.BorderSizePixel = 0
	skyFrame.BackgroundColor3 = Color3.new(1, 1, 1)
	skyFrame.Parent = skyGui
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 12, 30)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(26, 30, 62)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 30, 52)),
	})
	gradient.Parent = skyFrame

	local moon = part(win, "Moon", Vector3.new(7, 7, 7), at(-38, 20, -76), Color3.fromRGB(196, 204, 230), Enum.Material.Neon, Enum.PartType.Ball)
	moon.CastShadow = false
	local halo = part(win, "MoonHalo", Vector3.new(13, 13, 13), at(-38, 20, -77), Color3.fromRGB(110, 120, 170), Enum.Material.Neon, Enum.PartType.Ball)
	halo.Transparency = 0.86
	halo.CastShadow = false

	local rng = Random.new(1993)
	for x = -80, 10, 9 do
		local width = rng:NextNumber(5, 9)
		local height = rng:NextNumber(12, 26)
		local bx = x + rng:NextNumber(-2, 2)
		local building = part(win, "Building", Vector3.new(width, height, 8), at(bx, -10 + height / 2, -62), Color3.fromRGB(5, 6, 12))
		building.CastShadow = false
		for _ = 1, rng:NextInteger(0, 3) do
			local lit = part(win, "LitWindow", Vector3.new(0.7, 0.9, 0.1), at(bx + rng:NextNumber(-width / 2 + 1, width / 2 - 1), -10 + rng:NextNumber(4, height - 2), -57.95), Color3.fromRGB(150, 120, 64), Enum.Material.Neon)
			lit.CastShadow = false
		end
	end

	-- Rain between the window and the skyline.
	local rainBox = part(win, "RainBox", Vector3.new(50, 1, 34), at(-28, 30, -36), Color3.new())
	rainBox.Transparency = 1
	rainBox.CastShadow = false
	local rain = Instance.new("ParticleEmitter")
	rain.Name = "Rain"
	rain.EmissionDirection = Enum.NormalId.Bottom
	rain.Speed = NumberRange.new(75, 95)
	rain.Lifetime = NumberRange.new(0.5, 0.8)
	rain.Rate = 420
	rain.Size = NumberSequence.new(0.06)
	rain.Squash = NumberSequence.new(-2.5)
	rain.Orientation = Enum.ParticleOrientation.VelocityParallel
	rain.SpreadAngle = Vector2.new(4, 4)
	rain.Color = ColorSequence.new(Color3.fromRGB(150, 170, 215))
	rain.Transparency = NumberSequence.new(0.5)
	rain.LightEmission = 0.25
	rain.Parent = rainBox

	-- Moonlight through the window.
	local lightPos = at(-12, 11, -18).Position
	local lightDir = ORIGIN:VectorToWorldSpace(Vector3.new(0.3, -0.6, 1))
	local lightPart = part(win, "MoonLightSource", Vector3.new(0.2, 0.2, 0.2), CFrame.lookAt(lightPos, lightPos + lightDir), Color3.new())
	lightPart.Transparency = 1
	lightPart.CastShadow = false
	local moonLight = Instance.new("SpotLight")
	moonLight.Face = Enum.NormalId.Front
	moonLight.Color = Color3.fromRGB(110, 130, 200)
	moonLight.Brightness = 3
	moonLight.Range = 34
	moonLight.Angle = 55
	moonLight.Shadows = true
	moonLight.Parent = lightPart

	room.MoonLight = moonLight
	room.SkyGradient = skyFrame
end

function MenuRoom.build(parent: Instance): Room
	local folder = Instance.new("Folder")
	folder.Name = "MenuRoom"

	local room: { [string]: any } = { Folder = folder }
	buildShell(folder)
	buildTv(folder, room)
	buildFurniture(folder, room)
	buildWindow(folder, room)

	local screen = room.Screen :: BasePart
	room.CameraCF = CFrame.lookAt(at(0.2, 5.0, 2.8).Position, at(-0.4, 4.3, -7.6).Position)
	room.DiveCF = CFrame.lookAt(screen.Position + ORIGIN:VectorToWorldSpace(Vector3.new(0, 0, 2.4)), screen.Position)

	folder.Parent = parent
	return (room :: any) :: Room
end

return MenuRoom
