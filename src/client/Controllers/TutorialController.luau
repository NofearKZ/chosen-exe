--!strict
--[[
	TutorialController (client, lobby place only)
	First-join OSD tour: short cards that point at the lobby OSD (PLAY, channels,
	time trial). It runs while the server reports TutorialDone = false (player
	attribute set by RetentionManager) and the lobby OSD is on screen, and waits
	while a channel is open.

	NEXT reports the finished step with Remotes.Events.TutorialStep(step); SKIP jumps
	to the last step. The server grants GameConfigs.Tutorial.Reward once and shows it
	with Remotes.Events.RewardToast.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)
local Sfx = require(script.Parent.Parent.Util.Sfx)
local LobbyController = require(script.Parent.LobbyController)

type Step = { Title: string, Body: string, Target: string? }

-- One card per server step (GameConfigs.Tutorial.StepCount).
local STEPS: { Step } = {
	{
		Title = "WELCOME TO CHOSEN.EXE",
		Body = "One KILLER hunts. The SURVIVORS restore the altars. One survivor is secretly the CHOSEN, and wakes up only in the finale.",
	},
	{
		Title = "PLAY",
		Body = "Pick SURVIVOR or KILLER here, then press PLAY. You are matched with other players and sent to the arena.",
		Target = "PlayBlock",
	},
	{
		Title = "CH 02 · GACHA",
		Body = "Spins unlock styles. The odds of every rarity are always shown on this channel.",
		Target = "ChannelGacha",
	},
	{
		Title = "CH 03 · STYLES",
		Body = "Equip the styles you own. Every style brings its own aura into the match.",
		Target = "ChannelWardrobe",
	},
	{
		Title = "WHILE YOU WAIT",
		Body = "Race the TIME TRIAL track for medals, finish DAILY quests, and come back every day for a login streak bonus.",
		Target = "LapBlock",
	},
}

local OSD_GREEN = Color3.fromRGB(125, 255, 138)
local OSD_WHITE = Color3.fromRGB(244, 244, 244)
local OSD_DIM = Color3.fromRGB(150, 156, 170)
local CHECK_INTERVAL = 0.25
local CLICK_DEBOUNCE = 0.4

local TutorialController = {}

local started = false
local player = Players.LocalPlayer
local localStep = 0 -- last step reported to the server by this client
local finishedLocally = false
local lastClick = 0

local gui: ScreenGui
local card: Frame
local titleLabel: TextLabel
local bodyLabel: TextLabel
local counterLabel: TextLabel
local nextButton: TextButton
local skipButton: TextButton
local highlight: Frame
local highlightStroke: UIStroke
local cardScale: UIScale

local function stepCount(): number
	return math.min(#STEPS, GameConfigs.Tutorial.StepCount)
end

local function serverStep(): number
	local value = player:GetAttribute("TutorialStep")
	return if type(value) == "number" then value else 0
end

-- The card to show (1-based), or nil when the tour is over or must wait.
local function currentStep(): number?
	if finishedLocally or player:GetAttribute("TutorialDone") ~= false then
		return nil
	end
	local index = math.max(localStep, serverStep()) + 1
	if index > stepCount() then
		return nil
	end
	return index
end

local function shouldShow(): boolean
	return LobbyController.IsOSDVisible()
		and LobbyController.GetActiveChannel() == nil
		and player:GetAttribute("InMatch") ~= true
		and player:GetAttribute("InMainMenu") ~= true
end

local function report(step: number)
	localStep = math.max(localStep, step)
	Remotes.Events.TutorialStep:FireServer(step)
	if step >= stepCount() then
		finishedLocally = true
	end
end

local function osdLabel(props: { [string]: any }, className: string?): any
	local label = Instance.new(className or "TextLabel") :: any
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Font = UI.FontArcade
	label.TextColor3 = OSD_WHITE
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextStrokeTransparency = 0.4
	label.TextStrokeColor3 = Color3.new(0, 0, 0)
	if className == "TextButton" then
		label.AutoButtonColor = false
	end
	return UI.apply(label, props)
end

local function build()
	gui = UI.screen("TutorialGui", 40)
	gui.Enabled = false

	highlight = UI.apply(Instance.new("Frame"), {
		Name = "Highlight",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		Parent = gui,
	})
	highlightStroke = UI.stroke(highlight, OSD_GREEN, 3, 0)

	card = UI.apply(Instance.new("Frame"), {
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.6, 0.44),
		Size = UDim2.fromOffset(460, 168),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Parent = gui,
	})
	UI.stroke(card, OSD_GREEN, 1.5, 0.15)
	cardScale = UI.apply(Instance.new("UIScale"), { Parent = card })

	counterLabel = osdLabel({
		Position = UDim2.fromOffset(20, 12),
		Size = UDim2.new(1, -40, 0, 18),
		Text = "",
		TextSize = 16,
		TextColor3 = OSD_GREEN,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = card,
	})
	titleLabel = osdLabel({
		Position = UDim2.fromOffset(20, 12),
		Size = UDim2.new(1, -110, 0, 24),
		Text = "",
		TextSize = 24,
		Parent = card,
	})
	bodyLabel = osdLabel({
		Position = UDim2.fromOffset(20, 44),
		Size = UDim2.new(1, -40, 0, 66),
		Text = "",
		TextSize = 16,
		Font = UI.FontRegular,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextStrokeTransparency = 1,
		TextColor3 = Color3.fromRGB(220, 224, 232),
		Parent = card,
	})
	skipButton = osdLabel({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 20, 1, -12),
		Size = UDim2.fromOffset(170, 34),
		Text = "SKIP TOUR",
		TextSize = 18,
		TextColor3 = OSD_DIM,
		Parent = card,
	}, "TextButton")
	nextButton = osdLabel({
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -12),
		Size = UDim2.fromOffset(170, 34),
		Text = "NEXT ▶",
		TextSize = 20,
		TextColor3 = OSD_GREEN,
		TextXAlignment = Enum.TextXAlignment.Center,
		BackgroundTransparency = 0.6,
		BackgroundColor3 = Color3.fromRGB(10, 40, 16),
		Parent = card,
	}, "TextButton")
	UI.stroke(nextButton, OSD_GREEN, 1.5, 0.2)

	local function clickAllowed(): boolean
		local now = os.clock()
		if now - lastClick < CLICK_DEBOUNCE then
			return false
		end
		lastClick = now
		return true
	end

	nextButton.Activated:Connect(function()
		local index = currentStep()
		if index == nil or not clickAllowed() then
			return
		end
		Sfx.play(if index >= stepCount() then "UI_QuestComplete" else "UI_Click")
		report(index)
	end)
	skipButton.Activated:Connect(function()
		if currentStep() == nil or not clickAllowed() then
			return
		end
		Sfx.play("UI_Click")
		report(stepCount())
	end)
end

-- The card sits in the open middle-right of the OSD: clear of the channel list (left),
-- the wallet and DAILY (top right) and the PLAY block (bottom right / bottom centre).
local CARD_POSITION = UDim2.fromScale(0.6, 0.44)

local function layout()
	local camera = workspace.CurrentCamera
	local viewport = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	cardScale.Scale = math.clamp(math.min(viewport.X / 900, viewport.Y / 620), 0.5, 1.2)
	card.Position = CARD_POSITION
end

local function render(index: number)
	local step = STEPS[index]
	titleLabel.Text = step.Title
	bodyLabel.Text = step.Body
	counterLabel.Text = `{index}/{stepCount()}`
	nextButton.Text = if index >= stepCount() then "FINISH ✓" else "NEXT ▶"
	skipButton.Visible = index < stepCount()
end

local function updateHighlight(index: number?)
	local target = if index ~= nil and STEPS[index].Target ~= nil
		then LobbyController.GetTutorialTarget(STEPS[index].Target :: string)
		else nil
	if target == nil then
		highlight.Visible = false
		return
	end
	local pad = 6
	-- AbsolutePosition is measured below the top-bar inset; this gui ignores the inset,
	-- so convert through the gui's own origin.
	local position = target.AbsolutePosition - gui.AbsolutePosition
	highlight.Position = UDim2.fromOffset(position.X - pad, position.Y - pad)
	highlight.Size = UDim2.fromOffset(target.AbsoluteSize.X + pad * 2, target.AbsoluteSize.Y + pad * 2)
	highlightStroke.Transparency = 0.15 + 0.45 * (0.5 + 0.5 * math.sin(os.clock() * 5))
	highlight.Visible = true
end

function TutorialController.Start()
	if started then
		return
	end
	started = true

	local isArena = GameConfigs.MATCH_PLACE_ID ~= 0 and game.PlaceId == GameConfigs.MATCH_PLACE_ID
	if isArena or workspace:FindFirstChild(GameConfigs.World.Altars) ~= nil then
		return -- the tour lives in the lobby only
	end

	build()
	layout()
	local camera = workspace.CurrentCamera
	if camera ~= nil then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(layout)
	end

	local shownIndex: number? = nil
	local accumulated = 0
	RunService.RenderStepped:Connect(function(dt: number)
		accumulated += dt
		if accumulated >= CHECK_INTERVAL then
			accumulated = 0
			local index = currentStep()
			local visible = index ~= nil and shouldShow()
			if visible and index ~= shownIndex then
				render(index :: number)
				if shownIndex == nil then
					card.Position = CARD_POSITION + UDim2.fromOffset(0, 12)
					UI.tween(card, 0.25, { Position = CARD_POSITION })
				end
			end
			shownIndex = if visible then index else nil
			gui.Enabled = visible
		end
		if gui.Enabled then
			updateHighlight(shownIndex)
		end
	end)
end

return TutorialController
