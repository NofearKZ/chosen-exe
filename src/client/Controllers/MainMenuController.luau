--!strict
--[[
	MainMenuController (client)
	Cinematic 3D orbital Title Screen over the Broken Cartridge arena on join:
	  - PLAY        releases camera cleanly to the player in the 3D Lobby Hub.
	  - HOW TO PLAY opens 4 concise Glitch-Retro cards explaining core mechanics.
	  - SETTINGS    opens SettingsController.
	Sets LocalPlayer attribute "InMainMenu" = true while open so LobbyGui & MusicController stay synced.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local UI = require(script.Parent.Parent.Util.UI)
local SettingsController = require(script.Parent.SettingsController)

local player = Players.LocalPlayer
local Colors = UI.Colors

local GUIDE_CARDS: { { Title: string, Accent: Color3, Body: string } } = {
	{
		Title = "01 // EMERALD ALTARS & QTE",
		Accent = Colors.Emerald,
		Body = "Hold [E] at 7 of the 10 Emerald Altars to power the Finale. Hit [Space] inside the zone on Skill-Checks — Great grants +4%, Fail alerts the Killer!",
	},
	{
		Title = "02 // THE HIDDEN CHOSEN",
		Accent = Colors.Chosen,
		Body = "One Survivor is secretly marked ★ CHOSEN. Only alive Survivors see the golden icon on the left sidebar — the Killer NEVER knows who it is. Protect them!",
	},
	{
		Title = "03 // RINGS & VOID COCOONS",
		Accent = Colors.Gold,
		Body = "Rings protect you from 1 hit. Without rings you enter Injured (leaving dark glitch trails), then Downed, then sealed in a Void Cocoon. Hold [E] 3s to rescue allies!",
	},
	{
		Title = "04 // SUPER SHOWDOWN & 1v1 DUEL",
		Accent = Colors.Killer,
		Body = "At 7 Emeralds the Chosen ascends to Super Form ([LMB] Homing, [Q] Burst, [E] Dash, [Space] Hover). Team alive = defend portals & exit last. Alone = 1v1 Duel to defeat the EXE!",
	},
}

local MainMenuController = {}

local started = false
local active = true
local orbitAngle = 0.4
local gui: ScreenGui
local menuRoot: Frame
local guideModal: Frame
local titleLabel: TextLabel

local function restorePlayerCamera()
	local camera = workspace.CurrentCamera
	if camera == nil then
		return
	end
	camera.CameraType = Enum.CameraType.Custom
	local char = player.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if hum ~= nil then
		camera.CameraSubject = hum
	end
end

function MainMenuController.Dismiss()
	if not active then
		return
	end
	active = false
	player:SetAttribute("InMainMenu", false)
	guideModal.Visible = false
	menuRoot.Visible = false
	restorePlayerCamera()
end

function MainMenuController.Start()
	if started then
		return
	end
	started = true

	-- If player somehow already joined directly into a match, skip main menu
	if player:GetAttribute("InMatch") == true then
		active = false
		player:SetAttribute("InMainMenu", false)
		return
	end
	player:SetAttribute("InMainMenu", true)

	gui = UI.screen("MainMenuGui", 25)

	menuRoot = UI.apply(Instance.new("Frame"), {
		Name = "MenuRoot",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(6, 7, 14),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Parent = gui,
	})

	-- Left-aligned cinematic title block
	local heroBlock = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 56, 0.5, 0),
		Size = UDim2.fromOffset(390, 340),
		BackgroundTransparency = 1,
		Parent = menuRoot,
	})

	UI.badge({
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(220, 24),
		Text = "ASYMMETRIC CYBER-HORROR",
		TextColor3 = Colors.Background,
		Parent = heroBlock,
	}, Colors.AccentCrimson)

	titleLabel = UI.label({
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, 62),
		Text = "CHOSEN.EXE",
		TextSize = 52,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.Text,
		TextStrokeColor3 = Colors.AccentCyan,
		TextStrokeTransparency = 0.35,
		Parent = heroBlock,
	})

	UI.label({
		Position = UDim2.fromOffset(0, 96),
		Size = UDim2.new(1, 0, 0, 38),
		Text = "Restore 7 Emeralds. Hide the Chosen.\nSurvive the Broken Cartridge.",
		TextSize = 15,
		Font = UI.FontRegular,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.TextDim,
		Parent = heroBlock,
	})

	local btnStack = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 152),
		Size = UDim2.new(0, 280, 0, 180),
		BackgroundTransparency = 1,
		Parent = heroBlock,
	})
	UI.list(btnStack, 12)

	local playBtn = UI.button({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 52),
		Text = "▶  ENTER HUB",
		TextSize = 18,
		Font = UI.FontMono,
		BackgroundColor3 = Colors.AccentCyan,
		TextColor3 = Colors.Background,
		Parent = btnStack,
	})
	UI.stroke(playBtn, Colors.Text, 1.5, 0.4)
	playBtn.Activated:Connect(function()
		MainMenuController.Dismiss()
	end)

	local guideBtn = UI.button({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 42),
		Text = "?  HOW TO PLAY",
		TextSize = 15,
		Font = UI.FontMono,
		BackgroundColor3 = Colors.Panel,
		Parent = btnStack,
	})
	UI.stroke(guideBtn, Colors.Gold, 1.5, 0.3)

	local settingsBtn = UI.button({
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 42),
		Text = "⚙  SETTINGS",
		TextSize = 15,
		Font = UI.FontMono,
		BackgroundColor3 = Colors.Panel,
		Parent = btnStack,
	})
	UI.stroke(settingsBtn, Colors.BorderDim, 1.5)
	settingsBtn.Activated:Connect(function()
		SettingsController.Open()
	end)

	-- How To Play 4-Card Modal
	guideModal = UI.glitchPanel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.86, 0, 0.74, 0),
		BackgroundTransparency = 0.04,
		Visible = false,
		ZIndex = 30,
		Parent = gui,
	}, Colors.Gold)
	UI.apply(Instance.new("UISizeConstraint"), {
		MinSize = Vector2.new(340, 340),
		MaxSize = Vector2.new(680, 480),
		Parent = guideModal,
	})
	UI.padding(guideModal, 16)

	local gHeader = UI.apply(Instance.new("Frame"), {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		Parent = guideModal,
	})
	UI.label({
		Size = UDim2.new(1, -40, 1, 0),
		Text = "CHOSEN.EXE  //  HOW TO PLAY",
		TextSize = 20,
		Font = UI.FontMono,
		TextColor3 = Colors.Gold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = gHeader,
	})
	local gClose = UI.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(32, 28),
		Text = "X",
		BackgroundColor3 = Color3.fromRGB(70, 28, 38),
		Parent = gHeader,
	})
	gClose.Activated:Connect(function()
		guideModal.Visible = false
	end)

	local cardGrid = UI.apply(Instance.new("ScrollingFrame"), {
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 1, -44),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 5,
		Parent = guideModal,
	})
	UI.list(cardGrid, 10)

	for idx, spec in GUIDE_CARDS do
		local card = UI.panel({
			LayoutOrder = idx,
			Size = UDim2.new(1, -8, 0, 92),
			BackgroundColor3 = Colors.PanelLight,
			Parent = cardGrid,
		})
		UI.stroke(card, spec.Accent, 1.5, 0.25)
		UI.padding(card, 10)
		UI.label({
			Size = UDim2.new(1, 0, 0, 22),
			Text = spec.Title,
			TextSize = 15,
			Font = UI.FontMono,
			TextColor3 = spec.Accent,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		UI.label({
			Position = UDim2.fromOffset(0, 26),
			Size = UDim2.new(1, 0, 1, -26),
			Text = spec.Body,
			TextSize = 13,
			TextWrapped = true,
			Font = UI.FontRegular,
			TextColor3 = Colors.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = card,
		})
	end

	guideBtn.Activated:Connect(function()
		guideModal.Visible = not guideModal.Visible
	end)

	-- Dismiss automatically if a match starts
	player:GetAttributeChangedSignal("InMatch"):Connect(function()
		if player:GetAttribute("InMatch") == true then
			MainMenuController.Dismiss()
		end
	end)

	-- Smooth 3D orbital camera over the Broken Cartridge Shrine
	RunService.RenderStepped:Connect(function(dt: number)
		if not active then
			return
		end
		local camera = workspace.CurrentCamera
		if camera ~= nil then
			orbitAngle += dt * 0.14
			camera.CameraType = Enum.CameraType.Scriptable
			local radius = 92
			local height = 38 + math.sin(orbitAngle * 1.5) * 6
			local camPos = Vector3.new(math.cos(orbitAngle) * radius, height, math.sin(orbitAngle) * radius)
			camera.CFrame = CFrame.lookAt(camPos, Vector3.new(0, 16, 0))
		end

		-- Subtle title glitch flicker unless ReduceGlitch is enabled
		if not SettingsController.GetBool("ReduceGlitch", false) then
			if math.random() < 0.025 then
				titleLabel.Position = UDim2.fromOffset(math.random(-3, 3), 30)
				titleLabel.TextStrokeColor3 = Colors.AccentCrimson
			else
				titleLabel.Position = UDim2.fromOffset(0, 30)
				titleLabel.TextStrokeColor3 = Colors.AccentCyan
			end
		end
	end)
end

return MainMenuController
