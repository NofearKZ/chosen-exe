--!strict
--[[
	MainMenuController (client)
	Menu A, "the TV room". On join the camera sits in a dark bedroom at night in front of a
	CRT (MenuRoom, built locally far from the lobby). The menu runs on the TV screen:
	  PLAY         push the cartridge into the console, dolly the camera into the screen and
	               cut through static to the lobby (clicking the cartridge does the same)
	  HOW TO PLAY  four cards on the TV, < and > to flip
	  SETTINGS     opens SettingsController
	Mouse, touch, arrows + Enter and a gamepad all work. A plush on the shelf sometimes
	turns its head toward you; lightning now and then lights the rain outside.

	Sets the LocalPlayer attribute InMainMenu while open: WorldMoodController lights the
	room with WorldMoods.MenuRoom and the lobby HUD stays hidden. Players coming back from
	a match (teleport data ReturnFromMatch) skip the menu.
]]

local ContentProvider = game:GetService("ContentProvider")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Locale = require(ReplicatedStorage.Shared.Util.Locale)
local UI = require(script.Parent.Parent.Util.UI)
local Sfx = require(script.Parent.Parent.Util.Sfx)
local MenuRoom = require(script.Parent.Parent.Util.MenuRoom)
local SettingsController = require(script.Parent.SettingsController)
local TouchLayout = require(script.Parent.Parent.Util.TouchLayout)

local IS_MATCH_PLACE = GameConfigs.MATCH_PLACE_ID ~= 0 and game.PlaceId == GameConfigs.MATCH_PLACE_ID

local player = Players.LocalPlayer
local Colors = UI.Colors
local Images = GameConfigs.Images

local ARCADE = UI.FontArcade
local OSD_GREEN = Color3.fromRGB(120, 255, 160)
local SCREEN_BG = Color3.fromRGB(5, 7, 14)
local CANVAS = Vector2.new(700, 532) -- TV SurfaceGui canvas (5.0 x 3.8 studs at 140 px/stud)
local MENU_FOV = 58
local DIVE_FOV = 44
local PLAY_FOV = 70
local DOLLY_SECONDS = 1.2
local STATIC_SECONDS = 0.4

-- TouchBody: the same card for phones, naming the on-screen buttons instead of keys.
local GUIDE_CARDS: { { Title: string, Accent: Color3, Body: string, TouchBody: string? } } = {
	{
		Title = "01 ALTARS & SKILL-CHECKS",
		Accent = Colors.Emerald,
		Body = "Hold [T] at 7 of the 10 Altars to power the Finale. Hit [Space] inside the zone on Skill-Checks: Great gives +4%, a Fail drops progress and makes a loud noise pulse.",
		TouchBody = "Tap CHARGE at 7 of the 10 Altars to power the Finale. On Skill-Checks tap TAP! (or the bar) inside the zone: Great gives +4%, a Fail drops progress and makes a loud noise pulse.",
	},
	{
		Title = "02 THE HIDDEN CHOSEN",
		Accent = Colors.Chosen,
		Body = "One Survivor is secretly the CHOSEN. Only living Survivors see the gold mark on the sidebar. The Killer never knows who it is. Protect them.",
	},
	{
		Title = "03 RINGS, SKILLS & COCOONS",
		Accent = Colors.Gold,
		Body = "Use [Q]/[E]/[F] Hero Skills to escape or shield hits. 10+ Rings absorb 1 hit (dropping 10). Under 10 Rings: Injured -> Downed -> Void Cocoon. Hold [T] 3 s to rescue.",
		TouchBody = "Tap your skill icons to escape or shield hits. 10+ Rings absorb 1 hit (dropping 10). Under 10 Rings: Injured -> Downed -> Void Cocoon. Tap RESCUE next to a cocoon to free a teammate.",
	},
	{
		Title = "04 SUPER AWAKEN SHOWDOWN",
		Accent = Colors.Killer,
		Body = "At 7 Altars the Chosen presses [C] to Awaken ([LMB] Homing, [Q] Burst, [E] Dash, [C] Overdrive, [Space] Hover). Team alive: hold Portals. Alone: 1v1 Duel vs EXE.",
		TouchBody = "At 7 Altars the Chosen taps AWAKEN. Super form: STRIKE homes in, the icons are Burst, Dash and Overdrive, hold FLY to hover. Team alive: hold Portals. Alone: 1v1 Duel vs EXE.",
	},
}

local MENU_ITEMS = {
	{ Id = "Play", Key = "Menu.Play" },
	{ Id = "Guide", Key = "Menu.Guide" },
	{ Id = "Settings", Key = "Menu.Settings" },
	{ Id = "Language", Key = "Menu.Language" },
}

type TvGui = {
	Gui: SurfaceGui,
	Root: Frame,
	MainPage: Frame,
	GuidePage: Frame,
	LoadingPage: Frame,
	Channel: TextLabel,
	Timecode: TextLabel,
	Title: TextLabel,
	TitleEchoRed: TextLabel,
	TitleEchoCyan: TextLabel,
	Blink: TextLabel,
	Rows: { TextButton },
	GuideTitle: TextLabel,
	GuideBody: TextLabel,
	GuideCounter: TextLabel,
	Static: ImageLabel,
	Tracking: Frame,
}

local MainMenuController = {}

local started = false
local active = false
local diving = false
local room: MenuRoom.Room? = nil
local tv: TvGui? = nil
local page = "Main"
local selected = 1
local guideIndex = 1
local menuStartedAt = 0
local connections: { RBXScriptConnection } = {}
local ambience: { Sound } = {}
local controlsDisabled = false
local cartridgeHighlight: Highlight? = nil
local hoverCartridge = false

-- Camera state
local cameraCF = CFrame.new()
local parallax = Vector2.zero
local diveStartCF: CFrame? = nil
local diveStartedAt = 0

-- Prop animation state
local plushLook = 0 -- 0 = resting, 1 = staring at the camera
local plushTarget = 0
local nextPlushAt = 0
local plushHoldUntil = 0
local nextLightningAt = 0
local nextLampFlickerAt = 0
local staticBurstUntil = 0

local function track(connection: RBXScriptConnection)
	table.insert(connections, connection)
end

local function setControls(enabled: boolean)
	local scripts = player:FindFirstChild("PlayerScripts")
	local module = if scripts ~= nil then scripts:FindFirstChild("PlayerModule") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return
	end
	pcall(function()
		local playerModule = (require :: any)(module)
		local controls = playerModule:GetControls()
		if enabled then
			controls:Enable()
		else
			controls:Disable()
		end
	end)
	controlsDisabled = not enabled
end

local function restorePlayerCamera()
	local camera = workspace.CurrentCamera
	if camera == nil then
		return
	end
	camera.CameraType = Enum.CameraType.Custom
	camera.FieldOfView = PLAY_FOV
	local char = player.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if hum ~= nil then
		camera.CameraSubject = hum
	end
end

local function cameFromMatch(): boolean
	local ok, data = pcall(function()
		return TeleportService:GetLocalPlayerTeleportData()
	end)
	return ok and type(data) == "table" and (data :: any).ReturnFromMatch == true
end

--------------------------------------------------------------------------------
-- TV screen GUI
--------------------------------------------------------------------------------

local function arcadeLabel(props: UI.Props): TextLabel
	local label = UI.label(props)
	label.Font = ARCADE
	return label
end

local function buildTvGui(screen: BasePart): TvGui
	local gui = UI.apply(Instance.new("SurfaceGui"), {
		Name = "MenuTvGui",
		Adornee = screen,
		Face = Enum.NormalId.Back,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = 140,
		LightInfluence = 0,
		Brightness = 1.6,
		ClipsDescendants = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ResetOnSpawn = false,
		Parent = UI.getPlayerGui(),
	})

	local root = UI.apply(Instance.new("Frame"), {
		Name = "Root",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = SCREEN_BG,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = gui,
	})

	-- OSD header, shared by every page.
	local channel = arcadeLabel({
		Position = UDim2.fromOffset(34, 26),
		Size = UDim2.fromOffset(300, 30),
		Text = "CH 01",
		TextSize = 26,
		TextColor3 = OSD_GREEN,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
		Parent = root,
	})
	local timecode = arcadeLabel({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -34, 0, 26),
		Size = UDim2.fromOffset(300, 30),
		Text = "00:00:00",
		TextSize = 22,
		TextColor3 = Color3.fromRGB(230, 230, 240),
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 3,
		Parent = root,
	})

	-- Main page.
	local main = UI.apply(Instance.new("Frame"), {
		Name = "Main",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = root,
	})
	local function titleLabel(color: Color3, dx: number, dy: number, transparency: number, z: number): TextLabel
		return arcadeLabel({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, dx, 0, 92 + dy),
			Size = UDim2.fromOffset(640, 80),
			Text = "CHOSEN.EXE",
			TextSize = 66,
			TextColor3 = color,
			TextTransparency = transparency,
			ZIndex = z,
			Parent = main,
		})
	end
	local echoRed = titleLabel(Color3.fromRGB(255, 30, 60), -4, 2, 0.35, 2)
	local echoCyan = titleLabel(Color3.fromRGB(0, 232, 218), 4, -2, 0.45, 2)
	local title = titleLabel(Color3.fromRGB(245, 245, 250), 0, 0, 0, 3)
	local blink = arcadeLabel({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 182),
		Size = UDim2.fromOffset(500, 24),
		Text = "INSERT CARTRIDGE",
		TextSize = 18,
		TextColor3 = Color3.fromRGB(200, 60, 80),
		ZIndex = 3,
		Parent = main,
	})

	local rows: { TextButton } = {}
	for index, item in MENU_ITEMS do
		local row = UI.apply(Instance.new("TextButton"), {
			Name = item.Id,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 222 + (index - 1) * 56),
			Size = UDim2.fromOffset(480, 46),
			BackgroundColor3 = Color3.fromRGB(240, 240, 245),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = ARCADE,
			Text = Locale.T(item.Key),
			TextSize = 28,
			TextColor3 = Color3.fromRGB(235, 235, 245),
			ZIndex = 3,
			Parent = main,
		})
		table.insert(rows, row)
	end
	arcadeLabel({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24),
		Size = UDim2.fromOffset(640, 22),
		Text = "UP/DOWN SELECT     ENTER OK",
		TextSize = 15,
		TextColor3 = Color3.fromRGB(120, 130, 150),
		ZIndex = 3,
		Parent = main,
	})

	-- How-to-play page.
	local guide = UI.apply(Instance.new("Frame"), {
		Name = "Guide",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 2,
		Parent = root,
	})
	local guideTitle = arcadeLabel({
		Position = UDim2.fromOffset(40, 84),
		Size = UDim2.fromOffset(620, 64),
		Text = "",
		TextSize = 26,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
		Parent = guide,
	})
	local guideBody = UI.label({
		Position = UDim2.fromOffset(40, 158),
		Size = UDim2.fromOffset(620, 250),
		Text = "",
		TextSize = 25,
		Font = UI.FontMono,
		TextWrapped = true,
		TextColor3 = Color3.fromRGB(225, 228, 240),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 3,
		Parent = guide,
	})
	local function guideButton(name: string, text: string, x: number, width: number): TextButton
		return UI.apply(Instance.new("TextButton"), {
			Name = name,
			Position = UDim2.fromOffset(x, 440),
			Size = UDim2.fromOffset(width, 46),
			BackgroundColor3 = Color3.fromRGB(30, 34, 52),
			BorderSizePixel = 0,
			AutoButtonColor = true,
			Font = ARCADE,
			Text = text,
			TextSize = 24,
			TextColor3 = Color3.fromRGB(235, 235, 245),
			ZIndex = 3,
			Parent = guide,
		})
	end
	local prev = guideButton("Prev", "<", 40, 70)
	local counter = arcadeLabel({
		Position = UDim2.fromOffset(116, 440),
		Size = UDim2.fromOffset(110, 46),
		Text = "1/4",
		TextSize = 22,
		TextColor3 = Color3.fromRGB(200, 200, 210),
		ZIndex = 3,
		Parent = guide,
	})
	local nextButton = guideButton("Next", ">", 230, 70)
	local back = guideButton("Back", "BACK", 480, 180)

	-- Loading page (shown while diving in).
	local loading = UI.apply(Instance.new("Frame"), {
		Name = "Loading",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 2,
		Parent = root,
	})
	arcadeLabel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(600, 60),
		Text = "LOADING...",
		TextSize = 40,
		TextColor3 = Color3.fromRGB(240, 240, 245),
		ZIndex = 3,
		Parent = loading,
	})

	-- CRT layers: static, scanlines, rolling tracking bar, vignette.
	local static = UI.apply(Instance.new("ImageLabel"), {
		Name = "Static",
		Size = UDim2.fromScale(2, 2),
		BackgroundTransparency = 1,
		Image = Images.Static,
		ImageTransparency = 0.88,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(256, 256),
		ZIndex = 5,
		Parent = root,
	})
	UI.apply(Instance.new("ImageLabel"), {
		Name = "Scanlines",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = Images.Scanlines,
		ImageTransparency = 0.72,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(8, 6),
		ZIndex = 6,
		Parent = root,
	})
	local tracking = UI.apply(Instance.new("Frame"), {
		Name = "Tracking",
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = Color3.fromRGB(220, 230, 255),
		BackgroundTransparency = 0.94,
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = root,
	})
	UI.apply(Instance.new("ImageLabel"), {
		Name = "Vignette",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = Images.Vignette,
		ImageTransparency = 0.05,
		ZIndex = 8,
		Parent = root,
	})

	local handle: TvGui = {
		Gui = gui,
		Root = root,
		MainPage = main,
		GuidePage = guide,
		LoadingPage = loading,
		Channel = channel,
		Timecode = timecode,
		Title = title,
		TitleEchoRed = echoRed,
		TitleEchoCyan = echoCyan,
		Blink = blink,
		Rows = rows,
		GuideTitle = guideTitle,
		GuideBody = guideBody,
		GuideCounter = counter,
		Static = static,
		Tracking = tracking,
	}

	-- Buttons are wired by the controller (see wireTvButtons).
	prev:SetAttribute("Action", "Prev")
	nextButton:SetAttribute("Action", "Next")
	back:SetAttribute("Action", "Back")
	return handle
end

--------------------------------------------------------------------------------
-- Menu logic
--------------------------------------------------------------------------------

local function staticBurst(seconds: number)
	staticBurstUntil = math.max(staticBurstUntil, os.clock() + seconds)
end

local function refreshRows()
	local handle = tv
	if handle == nil then
		return
	end
	local f = Locale.ArcadeFont()
	handle.Blink.Font = f
	handle.Blink.Text = Locale.T("Menu.PressPlay")
	for index, row in handle.Rows do
		local isSelected = index == selected
		local labelText = Locale.T(MENU_ITEMS[index].Key)
		row.Font = f
		row.BackgroundTransparency = if isSelected then 0 else 1
		row.TextColor3 = if isSelected then SCREEN_BG else Color3.fromRGB(235, 235, 245)
		row.Text = if isSelected then "> " .. labelText .. " <" else labelText
	end
end

local function selectRow(index: number, silent: boolean?)
	local clamped = ((index - 1) % #MENU_ITEMS) + 1
	if clamped == selected then
		return
	end
	selected = clamped
	refreshRows()
	if not silent then
		Sfx.play("UI_ChannelClick", 0.8)
	end
end

local function showGuideCard()
	local handle = tv
	if handle == nil then
		return
	end
	local card = GUIDE_CARDS[guideIndex]
	local titleKey = `Menu.GuideTitle{guideIndex}`
	local bodyKey = if TouchLayout.IsTouch() and card.TouchBody ~= nil
		then `Menu.GuideTouch{guideIndex}`
		else `Menu.GuideBody{guideIndex}`
	local f = Locale.ArcadeFont()
	handle.GuideTitle.Font = f
	handle.GuideTitle.Text = Locale.T(titleKey)
	handle.GuideTitle.TextColor3 = card.Accent
	handle.GuideBody.Text = Locale.T(bodyKey)
	handle.GuideCounter.Text = `{guideIndex}/{#GUIDE_CARDS}`
	local backBtn = handle.GuidePage:FindFirstChild("Back")
	if backBtn ~= nil and backBtn:IsA("TextButton") then
		backBtn.Font = f
		backBtn.Text = Locale.T("Common.Back")
	end
end

local function setPage(name: string)
	local handle = tv
	if handle == nil or page == name then
		return
	end
	page = name
	handle.MainPage.Visible = name == "Main"
	handle.GuidePage.Visible = name == "Guide"
	handle.LoadingPage.Visible = name == "Loading"
	handle.Channel.Text = if name == "Guide" then "CH 02  HOW TO PLAY" elseif name == "Loading" then "CH 03  LOBBY" else "CH 01"
	if name == "Guide" then
		showGuideCard()
	end
	staticBurst(0.25)
	Sfx.play("UI_OpenChannel", 0.7)
end

local function flipGuide(step: number)
	guideIndex = ((guideIndex - 1 + step) % #GUIDE_CARDS) + 1
	showGuideCard()
	staticBurst(0.12)
	Sfx.play("UI_ChannelClick", 0.8)
end

local function easeInOut(t: number): number
	return t * t * (3 - 2 * t)
end

local function finishDive()
	-- Full-screen static, then the lobby.
	local overlayGui = UI.screen("MenuStaticGui", 200)
	local black = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Parent = overlayGui,
	})
	local noise = UI.apply(Instance.new("ImageLabel"), {
		Size = UDim2.fromScale(2, 2),
		BackgroundTransparency = 1,
		Image = Images.Static,
		ImageTransparency = 0.1,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(384, 384),
		ZIndex = 2,
		Parent = black,
	})
	local osd = UI.label({
		Position = UDim2.fromOffset(48, 40),
		Size = UDim2.fromOffset(400, 40),
		Text = "CH 03  LOBBY",
		TextSize = 34,
		Font = ARCADE,
		TextColor3 = OSD_GREEN,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
		Parent = black,
	})
	local jitter = RunService.RenderStepped:Connect(function()
		noise.Position = UDim2.fromScale(-math.random(), -math.random())
	end)

	task.wait(STATIC_SECONDS)
	MainMenuController.Dismiss()

	-- Let the lobby camera settle, then fade the static away.
	task.wait(0.1)
	UI.tween(black, 0.35, { BackgroundTransparency = 1 })
	UI.tween(noise, 0.35, { ImageTransparency = 1 })
	UI.tween(osd, 0.5, { TextTransparency = 1 })
	task.wait(0.55)
	jitter:Disconnect()
	overlayGui:Destroy()
end

local function startDive()
	local current = room
	if diving or not active or current == nil then
		return
	end
	diving = true
	Sfx.play("MENU_PlayDive", 1)
	setPage("Loading")
	if cartridgeHighlight ~= nil then
		cartridgeHighlight.Enabled = false
	end

	-- Push the cartridge in, switch the console on.
	task.spawn(function()
		local startAt = os.clock()
		while true do
			local t = math.clamp((os.clock() - startAt) / 0.22, 0, 1)
			current.Cartridge:PivotTo(current.CartridgeHome:Lerp(current.CartridgeInserted, t * t))
			if t >= 1 then
				break
			end
			RunService.RenderStepped:Wait()
		end
		current.ConsoleLed.Color = Color3.fromRGB(255, 40, 40)
		staticBurst(0.6)
	end)

	task.delay(0.3, function()
		if not active then
			return
		end
		diveStartCF = cameraCF
		diveStartedAt = os.clock()
		task.wait(DOLLY_SECONDS - 0.05)
		if active then
			finishDive()
		end
	end)
end

local function activate(id: string)
	if diving then
		return
	end
	if id == "Play" then
		startDive()
	elseif id == "Guide" then
		Sfx.play("UI_Click", 0.9)
		guideIndex = 1
		setPage("Guide")
	elseif id == "Settings" then
		Sfx.play("UI_Click", 0.9)
		SettingsController.Open()
	elseif id == "Language" then
		Sfx.play("UI_ChannelClick", 0.9)
		staticBurst(0.15)
		SettingsController.ToggleLanguage()
		refreshRows()
		showGuideCard()
	end
end

local function wireTvButtons(handle: TvGui)
	for index, row in handle.Rows do
		track(row.MouseEnter:Connect(function()
			if page == "Main" and not diving then
				selectRow(index)
			end
		end))
		track(row.Activated:Connect(function()
			if page == "Main" then
				selected = index
				refreshRows()
				activate(MENU_ITEMS[index].Id)
			end
		end))
	end
	for _, button in handle.GuidePage:GetChildren() do
		local action = button:GetAttribute("Action")
		if button:IsA("TextButton") and type(action) == "string" then
			track(button.Activated:Connect(function()
				if diving then
					return
				end
				if action == "Prev" then
					flipGuide(-1)
				elseif action == "Next" then
					flipGuide(1)
				else
					Sfx.play("UI_Click", 0.9)
					setPage("Main")
				end
			end))
		end
	end
end

local NAV_ACTION = "MainMenuNavigate"

local function onNavigate(_: string, state: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
	if state ~= Enum.UserInputState.Begin or diving then
		return Enum.ContextActionResult.Sink
	end
	local key = input.KeyCode
	local up = key == Enum.KeyCode.Up or key == Enum.KeyCode.DPadUp
	local down = key == Enum.KeyCode.Down or key == Enum.KeyCode.DPadDown
	local left = key == Enum.KeyCode.Left or key == Enum.KeyCode.DPadLeft
	local right = key == Enum.KeyCode.Right or key == Enum.KeyCode.DPadRight
	local ok = key == Enum.KeyCode.Return or key == Enum.KeyCode.KeypadEnter or key == Enum.KeyCode.Space or key == Enum.KeyCode.ButtonA
	local cancel = key == Enum.KeyCode.Backspace or key == Enum.KeyCode.ButtonB

	if page == "Main" then
		if up then
			selectRow(selected - 1)
		elseif down then
			selectRow(selected + 1)
		elseif ok then
			activate(MENU_ITEMS[selected].Id)
		end
	elseif page == "Guide" then
		if left then
			flipGuide(-1)
		elseif right or ok then
			flipGuide(1)
		elseif cancel then
			Sfx.play("UI_Click", 0.9)
			setPage("Main")
		end
	end
	return Enum.ContextActionResult.Sink
end

--------------------------------------------------------------------------------
-- Per-frame: camera, CRT, props
--------------------------------------------------------------------------------

local function pickCartridge(): boolean
	local current = room
	local camera = workspace.CurrentCamera
	if current == nil or camera == nil then
		return false
	end
	local mouse = UserInputService:GetMouseLocation()
	local ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = current.Pickables
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 60, params)
	return hit ~= nil
end

local function updatePlush(now: number, dt: number, current: MenuRoom.Room, camPos: Vector3)
	if now >= nextPlushAt and plushTarget == 0 and not diving then
		plushTarget = 1
		plushHoldUntil = now + 2.4
		Sfx.playAt("MENU_PlushCreak", current.PlushHead.PrimaryPart :: BasePart, 0.9, 0.9 + math.random() * 0.2, 60)
	elseif plushTarget == 1 and now >= plushHoldUntil then
		plushTarget = 0
		nextPlushAt = now + 14 + math.random() * 12
	end
	local rate = if plushTarget > plushLook then 3.2 else 0.9
	local before = plushLook
	plushLook += (plushTarget - plushLook) * (1 - math.exp(-rate * dt))
	if math.abs(plushLook - before) < 1e-4 and plushLook < 0.001 then
		return
	end

	local home = current.PlushHeadHome
	local toCam = home:VectorToObjectSpace(camPos - home.Position)
	local yaw = math.atan2(-toCam.X, -toCam.Z)
	local flat = math.sqrt(toCam.X * toCam.X + toCam.Z * toCam.Z)
	local pitch = math.atan2(toCam.Y, flat)
	local w = easeInOut(math.clamp(plushLook, 0, 1))
	current.PlushHead:PivotTo(
		home * CFrame.Angles(0, yaw * w, 0) * CFrame.Angles(pitch * w, 0, 0) * CFrame.Angles(0, 0, math.rad(14) * w)
	)
	local glow = w > 0.85
	current.PlushEye.Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
	current.PlushEye.Color = if glow then Color3.fromRGB(255, 30, 40) else Color3.fromRGB(10, 10, 12)
end

local function lightningStrike(current: MenuRoom.Room)
	task.spawn(function()
		local light = current.MoonLight
		local sky = current.SkyGradient
		local gradient = sky:FindFirstChildOfClass("UIGradient")
		for _, hold in { 0.06, 0.1 } do
			light.Brightness = 9
			if gradient ~= nil then
				gradient.Enabled = false
			end
			sky.BackgroundColor3 = Color3.fromRGB(120, 130, 170)
			task.wait(hold)
			light.Brightness = 3
			if gradient ~= nil then
				gradient.Enabled = true
			end
			sky.BackgroundColor3 = Color3.new(1, 1, 1)
			task.wait(0.09)
		end
	end)
end

local function lampFlicker(current: MenuRoom.Room)
	task.spawn(function()
		for _, level in { 0.3, 1.4, 0.1, 1.1, 1.6 } do
			current.LampLight.Brightness = level
			current.LampShade.Transparency = 0.12 + (1.6 - level) * 0.12
			task.wait(0.05 + math.random() * 0.05)
		end
	end)
end

local function onRender(dt: number)
	local current = room
	local handle = tv
	local camera = workspace.CurrentCamera
	if not active or current == nil or handle == nil or camera == nil then
		return
	end
	local now = os.clock()
	local reduceGlitch = SettingsController.GetBool("ReduceGlitch", false)

	-- Camera: slow handheld drift + mouse parallax, or the dolly into the screen.
	camera.CameraType = Enum.CameraType.Scriptable
	local base = current.CameraCF
	if diveStartCF ~= nil then
		local t = math.clamp((now - diveStartedAt) / DOLLY_SECONDS, 0, 1)
		local eased = t * t * t * (t * (t * 6 - 15) + 10)
		cameraCF = (diveStartCF :: CFrame):Lerp(current.DiveCF, eased)
		camera.FieldOfView = MENU_FOV + (DIVE_FOV - MENU_FOV) * eased
	else
		local viewport = camera.ViewportSize
		local mouse = UserInputService:GetMouseLocation()
		local target = Vector2.new(
			math.clamp((mouse.X / math.max(viewport.X, 1)) * 2 - 1, -1, 1),
			math.clamp((mouse.Y / math.max(viewport.Y, 1)) * 2 - 1, -1, 1)
		)
		parallax = parallax:Lerp(target, 1 - math.exp(-3 * dt))
		local t = now - menuStartedAt
		local drift = Vector3.new(math.sin(t * 0.33) * 0.08, math.sin(t * 0.51) * 0.05, 0)
		cameraCF = base
			* CFrame.new(drift)
			* CFrame.Angles(-parallax.Y * 0.025, -parallax.X * 0.04, math.sin(t * 0.27) * 0.004)
		camera.FieldOfView = MENU_FOV
	end
	camera.CFrame = cameraCF

	-- CRT: timecode, static jitter, rolling tracking bar, light flicker.
	local elapsed = math.floor(now - menuStartedAt)
	handle.Timecode.Text = string.format(
		"%02d:%02d:%02d",
		elapsed // 3600,
		(elapsed // 60) % 60,
		elapsed % 60
	)
	handle.Static.Position = UDim2.fromScale(-math.random(), -math.random())
	local burst = now < staticBurstUntil or diving
	local staticAlpha = if diving then 0.25 elseif burst then 0.35 else 0.88
	handle.Static.ImageTransparency += (staticAlpha - handle.Static.ImageTransparency) * (1 - math.exp(-14 * dt))
	local roll = ((now * 0.22) % 1.3) - 0.15
	handle.Tracking.Position = UDim2.fromScale(0, roll)
	local flicker = 5 + math.noise(now * 7, 0.3) * 1.2 + (if burst then 2.5 else 0)
	current.ScreenLight.Brightness = flicker
	handle.Blink.Visible = (now % 1.1) < 0.7

	-- Title glitch.
	if not reduceGlitch and math.random() < 0.03 then
		local jx = math.random(-6, 6)
		handle.Title.Position = UDim2.new(0.5, jx, 0, 92)
		handle.TitleEchoRed.Position = UDim2.new(0.5, -4 - jx, 0, 94)
		handle.TitleEchoCyan.Position = UDim2.new(0.5, 4 + jx, 0, 90)
	else
		handle.Title.Position = UDim2.new(0.5, 0, 0, 92)
		handle.TitleEchoRed.Position = UDim2.new(0.5, -4, 0, 94)
		handle.TitleEchoCyan.Position = UDim2.new(0.5, 4, 0, 90)
	end

	-- Cartridge hover.
	if not diving then
		hoverCartridge = pickCartridge()
		if cartridgeHighlight ~= nil then
			cartridgeHighlight.Enabled = hoverCartridge
		end
	end

	updatePlush(now, dt, current, cameraCF.Position)

	if now >= nextLightningAt then
		nextLightningAt = now + 16 + math.random() * 20
		if not reduceGlitch then
			lightningStrike(current)
		end
	end
	if now >= nextLampFlickerAt then
		nextLampFlickerAt = now + 7 + math.random() * 10
		lampFlicker(current)
	end
end

--------------------------------------------------------------------------------
-- Lifecycle
--------------------------------------------------------------------------------

function MainMenuController.IsOpen(): boolean
	return active
end

function MainMenuController.Dismiss()
	if not active then
		return
	end
	active = false
	diving = false
	diveStartCF = nil
	ContextActionService:UnbindAction(NAV_ACTION)
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	for _, sound in ambience do
		Sfx.fadeOut(sound, 0.5)
	end
	table.clear(ambience)
	if tv ~= nil then
		tv.Gui:Destroy()
		tv = nil
	end
	if cartridgeHighlight ~= nil then
		cartridgeHighlight:Destroy()
		cartridgeHighlight = nil
	end
	if room ~= nil then
		room.Folder:Destroy()
		room = nil
	end
	if controlsDisabled then
		setControls(true)
	end
	player:SetAttribute("InMainMenu", false)
	restorePlayerCamera()
end

function MainMenuController.Start()
	if started then
		return
	end
	started = true

	-- The arena place only hosts matches; players back from a match go straight to the lobby.
	if IS_MATCH_PLACE or player:GetAttribute("InMatch") == true or cameFromMatch() then
		player:SetAttribute("InMainMenu", false)
		return
	end
	active = true
	player:SetAttribute("InMainMenu", true)
	menuStartedAt = os.clock()
	nextPlushAt = menuStartedAt + 9 + math.random() * 6
	nextLightningAt = menuStartedAt + 6 + math.random() * 6
	nextLampFlickerAt = menuStartedAt + 4 + math.random() * 6

	-- Start from black: the room's lights need a moment to settle after it is built.
	local fadeGui = UI.screen("MenuFadeGui", 150)
	local fade = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		Parent = fadeGui,
	})
	task.delay(1.4, function()
		UI.tween(fade, 1.3, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
		task.wait(1.4)
		fadeGui:Destroy()
	end)

	local current = MenuRoom.build(workspace)
	room = current
	cameraCF = current.CameraCF
	local camera = workspace.CurrentCamera
	if camera ~= nil then
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = cameraCF
		camera.FieldOfView = MENU_FOV
	end

	local handle = buildTvGui(current.Screen)
	tv = handle
	selected = 1
	refreshRows()
	wireTvButtons(handle)

	cartridgeHighlight = UI.apply(Instance.new("Highlight"), {
		Adornee = current.Cartridge,
		FillTransparency = 1,
		OutlineColor = Color3.fromRGB(255, 70, 90),
		OutlineTransparency = 0.15,
		DepthMode = Enum.HighlightDepthMode.Occluded,
		Enabled = false,
		Parent = current.Folder,
	})

	setControls(false)
	ContextActionService:BindActionAtPriority(
		NAV_ACTION,
		onNavigate,
		false,
		Enum.ContextActionPriority.High.Value + 50,
		Enum.KeyCode.Up,
		Enum.KeyCode.Down,
		Enum.KeyCode.Left,
		Enum.KeyCode.Right,
		Enum.KeyCode.Return,
		Enum.KeyCode.KeypadEnter,
		Enum.KeyCode.Space,
		Enum.KeyCode.Backspace,
		Enum.KeyCode.DPadUp,
		Enum.KeyCode.DPadDown,
		Enum.KeyCode.DPadLeft,
		Enum.KeyCode.DPadRight,
		Enum.KeyCode.ButtonA,
		Enum.KeyCode.ButtonB
	)

	-- Clicking the cartridge (or the console) is PLAY.
	track(UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if processed or diving or page ~= "Main" then
			return
		end
		local isClick = input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		if isClick and pickCartridge() then
			activate("Play")
		end
	end))

	-- Room ambience.
	Locale.OnChanged(function()
		if active then
			refreshRows()
			showGuideCard()
		end
	end)
	local hum = Sfx.loop("AMB_MenuCRTHum", current.SoundAnchor, 1, 1.5)
	if hum ~= nil then
		table.insert(ambience, hum)
	end
	local rain = Sfx.loop("AMB_MenuRain", nil, 0.9, 2)
	if rain ~= nil then
		table.insert(ambience, rain)
	end
	Sfx.preload({ "UI_ChannelClick", "UI_Click", "UI_OpenChannel", "MENU_PlayDive", "MENU_PlushCreak" })
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ handle.Static })
		end)
	end)

	track(RunService.RenderStepped:Connect(onRender))

	-- Leave at once if a match starts.
	track(player:GetAttributeChangedSignal("InMatch"):Connect(function()
		if player:GetAttribute("InMatch") == true then
			MainMenuController.Dismiss()
		end
	end))
end

return MainMenuController
