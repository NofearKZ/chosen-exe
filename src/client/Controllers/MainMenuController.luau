--!strict
--[[
	MainMenuController (client)
	Cinematic 3D orbital Title Screen over the Broken Cartridge arena on join:
	  - Left-side gradient curtain keeps the 3D arena clear on the right while
	    framing a chromatic-glitch CHOSEN.EXE title block & animated buttons.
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
		Title = "01 // EMERALD ALTARS & SKILL-CHECKS",
		Accent = Colors.Emerald,
		Body = "Hold [E] at 7 of the 10 Emerald Altars to power the Finale. Hit [Space] inside the zone on Skill-Checks — Great grants +4%, Fail reduces progress and creates a loud noise pulse!",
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
local titleEcho: TextLabel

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
	if guideModal ~= nil then
		guideModal.Visible = false
	end
	if menuRoot ~= nil then
		menuRoot.Visible = false
	end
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
		BackgroundColor3 = Color3.fromRGB(5, 6, 12),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Parent = gui,
	})
	-- Smooth horizontal dark vignette so the 3D Green Hill Shrine shines clearly on the right
	UI.apply(Instance.new("UIGradient"), {
		Rotation = 0,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.14),
			NumberSequenceKeypoint.new(0.38, 0.34),
			NumberSequenceKeypoint.new(0.68, 0.78),
			NumberSequenceKeypoint.new(1, 0.94),
		}),
		Parent = menuRoot,
	})

	-- Subtle top & bottom letterbox laser trims
	UI.accentBar(menuRoot, Colors.AccentCrimson, 2, 4)
	local botTrim = UI.accentBar(menuRoot, Colors.AccentCyan, 2, 4)
	botTrim.AnchorPoint = Vector2.new(0, 1)
	botTrim.Position = UDim2.fromScale(0, 1)

	-- Left-aligned cinematic title block with vertical crimson spine
	local heroBlock = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 56, 0.5, 0),
		Size = UDim2.fromOffset(420, 388),
		BackgroundTransparency = 1,
		Parent = menuRoot,
	})

	local spine = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(-18, 4),
		Size = UDim2.new(0, 4, 1, -8),
		BackgroundColor3 = Colors.AccentCrimson,
		BorderSizePixel = 0,
		Parent = heroBlock,
	})
	UI.corner(spine, 2)
	UI.apply(Instance.new("UIGradient"), {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Colors.AccentCrimson),
			ColorSequenceKeypoint.new(0.55, Colors.AccentCyan),
			ColorSequenceKeypoint.new(1, Colors.Gold),
		}),
		Parent = spine,
	})

	local tagRow = UI.apply(Instance.new("Frame"), {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		Parent = heroBlock,
	})
	UI.badge({
		Size = UDim2.fromOffset(190, 24),
		Text = "◈  ASYMMETRIC HORROR",
		TextColor3 = Colors.Background,
		Parent = tagRow,
	}, Colors.AccentCrimson)
	UI.badge({
		Position = UDim2.fromOffset(198, 0),
		Size = UDim2.fromOffset(118, 24),
		Text = "CARTRIDGE // v1",
		TextColor3 = Colors.AccentCyan,
		Parent = tagRow,
	}, Color3.fromRGB(16, 22, 36))

	-- Chromatic aberration echo behind title
	titleEcho = UI.label({
		Position = UDim2.fromOffset(3, 35),
		Size = UDim2.new(1, 0, 0, 66),
		Text = "CHOSEN.EXE",
		TextSize = 54,
		Font = UI.FontBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.AccentCrimson,
		TextTransparency = 0.45,
		TextStrokeTransparency = 1,
		ZIndex = 2,
		Parent = heroBlock,
	})

	titleLabel = UI.label({
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 0, 66),
		Text = "CHOSEN.EXE",
		TextSize = 54,
		Font = UI.FontBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.Text,
		TextStrokeColor3 = Colors.AccentCyan,
		TextStrokeTransparency = 0.25,
		ZIndex = 3,
		Parent = heroBlock,
	})

	local divider = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 102),
		Size = UDim2.fromOffset(310, 2),
		BackgroundColor3 = Colors.AccentCyan,
		BorderSizePixel = 0,
		Parent = heroBlock,
	})
	UI.apply(Instance.new("UIGradient"), {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.75, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = divider,
	})

	UI.label({
		Position = UDim2.fromOffset(0, 112),
		Size = UDim2.new(1, 0, 0, 42),
		Text = "Restore 7 Crimson Altars. Protect the Hidden Chosen.\nSurvive the Mist Cliff Island.",
		TextSize = 15,
		Font = UI.FontRegular,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.TextDim,
		Parent = heroBlock,
	})

	local btnStack = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 172),
		Size = UDim2.new(0, 304, 0, 194),
		BackgroundTransparency = 1,
		Parent = heroBlock,
	})
	UI.list(btnStack, 12)

	local playBtn = UI.button({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 56),
		Text = "▶   ENTER HUB",
		TextSize = 19,
		Font = UI.FontBlack,
		BackgroundColor3 = Colors.AccentCyan,
		TextColor3 = Colors.Background,
		TextStrokeTransparency = 1,
		Parent = btnStack,
	})
	UI.stroke(playBtn, Color3.new(1, 1, 1), 1.6, 0.3)
	playBtn.Activated:Connect(function()
		MainMenuController.Dismiss()
	end)

	local guideBtn = UI.button({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 46),
		Text = "◈   HOW TO PLAY",
		TextSize = 15,
		Font = UI.FontMono,
		BackgroundColor3 = Colors.Panel,
		Parent = btnStack,
	})
	UI.stroke(guideBtn, Colors.Gold, 1.5, 0.22)

	local settingsBtn = UI.button({
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 46),
		Text = "⚙   SETTINGS",
		TextSize = 15,
		Font = UI.FontMono,
		BackgroundColor3 = Colors.Panel,
		Parent = btnStack,
	})
	UI.stroke(settingsBtn, Colors.BorderDim, 1.5, 0.25)
	settingsBtn.Activated:Connect(function()
		SettingsController.Open()
	end)

	-- Bottom-right subtle arena telemetry watermark
	UI.label({
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -24, 1, -16),
		Size = UDim2.fromOffset(320, 20),
		Text = "ZONE // MIST CLIFF ISLAND  •  1v4-6",
		TextSize = 12,
		Font = UI.FontMono,
		TextColor3 = Colors.TextDim,
		TextTransparency = 0.25,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = menuRoot,
	})

	-- How To Play 4-Card Modal
	guideModal = UI.glitchPanel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.86, 0, 0.76, 0),
		BackgroundTransparency = 0.03,
		Visible = false,
		ZIndex = 30,
		Parent = gui,
	}, Colors.Gold)
	UI.apply(Instance.new("UISizeConstraint"), {
		MinSize = Vector2.new(340, 340),
		MaxSize = Vector2.new(700, 490),
		Parent = guideModal,
	})
	UI.accentBar(guideModal, Colors.Gold, 3, 32)
	local gContent = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(18, 16),
		Size = UDim2.new(1, -36, 1, -32),
		BackgroundTransparency = 1,
		Parent = guideModal,
	})

	local gHeader = UI.apply(Instance.new("Frame"), {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		Parent = gContent,
	})
	UI.label({
		Size = UDim2.new(1, -40, 1, 0),
		Text = "CHOSEN.EXE  //  SURVIVAL PROTOCOL",
		TextSize = 20,
		Font = UI.FontBlack,
		TextColor3 = Colors.Gold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = gHeader,
	})
	local gClose = UI.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(34, 30),
		Text = "X",
		TextSize = 15,
		BackgroundColor3 = Color3.fromRGB(115, 28, 44),
		Parent = gHeader,
	})
	UI.stroke(gClose, Colors.AccentCrimson, 1.2, 0.25)
	gClose.Activated:Connect(function()
		guideModal.Visible = false
	end)

	local cardGrid = UI.apply(Instance.new("ScrollingFrame"), {
		Position = UDim2.fromOffset(0, 46),
		Size = UDim2.new(1, 0, 1, -46),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = Colors.Gold,
		Parent = gContent,
	})
	UI.list(cardGrid, 10)

	for idx, spec in GUIDE_CARDS do
		local card = UI.panel({
			LayoutOrder = idx,
			Size = UDim2.new(1, -8, 0, 94),
			BackgroundColor3 = Colors.PanelLight,
			Parent = cardGrid,
		})
		UI.stroke(card, spec.Accent, 1.5, 0.22)
		local leftStrip = UI.apply(Instance.new("Frame"), {
			Size = UDim2.new(0, 4, 1, 0),
			BackgroundColor3 = spec.Accent,
			BorderSizePixel = 0,
			Parent = card,
		})
		UI.corner(leftStrip, 2)
		UI.label({
			Position = UDim2.fromOffset(14, 10),
			Size = UDim2.new(1, -24, 0, 22),
			Text = spec.Title,
			TextSize = 15,
			Font = UI.FontMono,
			TextColor3 = spec.Accent,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		UI.label({
			Position = UDim2.fromOffset(14, 34),
			Size = UDim2.new(1, -24, 1, -42),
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

	-- Smooth 3D orbital camera over the Corrupted Green Hill Shrine
	RunService.RenderStepped:Connect(function(dt: number)
		if not active then
			return
		end
		local camera = workspace.CurrentCamera
		if camera ~= nil then
			orbitAngle += dt * 0.08
			camera.CameraType = Enum.CameraType.Scriptable
			local radius = 640
			local height = 245 + math.sin(orbitAngle * 1.1) * 24
			local camPos = Vector3.new(math.cos(orbitAngle) * radius, height, math.sin(orbitAngle) * radius)
			camera.CFrame = CFrame.lookAt(camPos, Vector3.new(0, 14, 0))
		end

		-- Subtle chromatic glitch flicker unless ReduceGlitch is enabled
		if not SettingsController.GetBool("ReduceGlitch", false) then
			if math.random() < 0.025 then
				local jx = math.random(-3, 3)
				titleLabel.Position = UDim2.fromOffset(jx, 32)
				titleEcho.Position = UDim2.fromOffset(-jx + 4, 35)
				titleLabel.TextStrokeColor3 = Colors.AccentCrimson
			else
				titleLabel.Position = UDim2.fromOffset(0, 32)
				titleEcho.Position = UDim2.fromOffset(3, 35)
				titleLabel.TextStrokeColor3 = Colors.AccentCyan
			end
		end
	end)
end

return MainMenuController
