--!strict
--[[
	AltarQTEClient (client)
	Skill-check while charging an altar.

	QTEPrompt {Id, AltarId, WarningSeconds, NeedleSeconds, ZoneStart, ZoneSize, GreatSize}
	  1. warning: the bar appears, the needle waits at 0 for WarningSeconds;
	  2. the needle sweeps 0 -> 1 over NeedleSeconds;
	  3. Space reports the needle position -> QTEResult(id, position).
	Zones: normal zone [ZoneStart, ZoneStart + ZoneSize], golden zone at its start
	[ZoneStart, ZoneStart + GreatSize]. The server clamps the claim to what its clock
	allows and answers with QTEOutcome(id, "Great" | "Good" | "Fail").
	No press before the needle reaches the end = Fail (server timeout).

	Rank-aware feedback: beginner "(the Killer heard you)" hint is shown ONLY on low
	ranks (GameConfigs.Ranked.BeginnerHintRanks: D / C). Medium and higher ranks (B+)
	receive clean minimal penalty feedback only.
]]

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)
local TouchLayout = require(script.Parent.Parent.Util.TouchLayout)

type Prompt = {
	Id: string,
	WarningSeconds: number,
	NeedleSeconds: number,
	ZoneStart: number,
	ZoneSize: number,
	GreatSize: number,
	ReceivedAt: number, -- os.clock()
	Answered: boolean,
}

local QTE_ACTION = "ChosenAltarQTE"
-- Above the vault binding so Space never jumps or vaults during a skill-check.
local QTE_PRIORITY = Enum.ContextActionPriority.High.Value + 10
local BAR_WIDTH = 440

local AltarQTEClient = {}

local started = false
local current: Prompt? = nil
local gui: ScreenGui? = nil
local container: Frame? = nil
local trackFrame: Frame? = nil
local zoneFrame: Frame? = nil
local greatFrame: Frame? = nil
local needle: Frame? = nil
local hintLabel: TextLabel? = nil
local frameStroke: UIStroke? = nil

local function needlePosition(prompt: Prompt): number
	return (os.clock() - prompt.ReceivedAt - prompt.WarningSeconds) / prompt.NeedleSeconds
end

local function isLowRank(): boolean
	local rankId = tostring(Players.LocalPlayer:GetAttribute("SurvivorRank") or "D")
	local hints = (GameConfigs.Ranked :: any).BeginnerHintRanks
	return type(hints) == "table" and hints[rankId] == true
end

local function hide()
	current = nil
	ContextActionService:UnbindAction(QTE_ACTION)
	local frame = container
	if frame ~= nil then
		frame.Visible = false
	end
end

local function answer(prompt: Prompt)
	if prompt.Answered then
		return
	end
	prompt.Answered = true
	local position = math.clamp(needlePosition(prompt), 0, 1)
	Remotes.Events.QTEResult:FireServer(prompt.Id, position)
end

local function onAction(_name: string, inputState: Enum.UserInputState, _input: InputObject): Enum.ContextActionResult
	local prompt = current
	if prompt == nil then
		return Enum.ContextActionResult.Pass
	end
	if inputState == Enum.UserInputState.Begin and needlePosition(prompt) >= 0 then
		answer(prompt)
	end
	return Enum.ContextActionResult.Sink
end

local function readNumber(payload: { [string]: unknown }, key: string): number?
	local value = payload[key]
	return if type(value) == "number" and value == value then value else nil
end

-- Phones: the bar sits higher (clear of the thumbs and the altar prompt) and narrower.
local function applyLayout()
	local frame = container
	local track = trackFrame
	if frame == nil or track == nil then
		return
	end
	local width = BAR_WIDTH
	if TouchLayout.IsTouch() then
		local camera = workspace.CurrentCamera
		local vpX = if camera then camera.ViewportSize.X else 844
		width = math.min(BAR_WIDTH, math.floor(vpX * 0.42))
		frame.Position = UDim2.fromScale(0.5, 0.3)
	else
		frame.Position = UDim2.fromScale(0.5, 0.69)
	end
	frame.Size = UDim2.fromOffset(width + 24, 68)
	track.Size = UDim2.fromOffset(width, 24)
end

local function show(payload: { [string]: unknown })
	local id = payload.Id
	local warningSeconds = readNumber(payload, "WarningSeconds")
	local needleSeconds = readNumber(payload, "NeedleSeconds")
	local zoneStart = readNumber(payload, "ZoneStart")
	local zoneSize = readNumber(payload, "ZoneSize")
	local greatSize = readNumber(payload, "GreatSize")
	if
		type(id) ~= "string"
		or warningSeconds == nil
		or needleSeconds == nil
		or needleSeconds <= 0
		or zoneStart == nil
		or zoneSize == nil
		or greatSize == nil
	then
		return
	end

	current = {
		Id = id,
		WarningSeconds = warningSeconds,
		NeedleSeconds = needleSeconds,
		ZoneStart = zoneStart,
		ZoneSize = zoneSize,
		GreatSize = greatSize,
		ReceivedAt = os.clock(),
		Answered = false,
	}

	local zone, great, frame = zoneFrame, greatFrame, container
	if zone == nil or great == nil or frame == nil then
		return
	end
	zone.Position = UDim2.fromScale(zoneStart, 0)
	zone.Size = UDim2.fromScale(math.min(zoneSize, 1 - zoneStart), 1)
	great.Position = UDim2.fromScale(zoneStart, 0)
	great.Size = UDim2.fromScale(math.min(greatSize, 1 - zoneStart), 1)
	applyLayout()
	frame.Visible = true

	ContextActionService:BindActionAtPriority(QTE_ACTION, onAction, false, QTE_PRIORITY, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
end

local function showOutcome(result: string)
	local screen = gui
	if screen == nil then
		return
	end
	local AltarConfig = GameConfigs.Altars
	if result == "Great" then
		UI.flash(screen, `GREAT!  +{AltarConfig.QTEGreatBonusPercent}%`, UI.Colors.Gold, 0.95, 0.62)
	elseif result == "Good" then
		UI.flash(screen, "GOOD", UI.Colors.Good, 0.75, 0.62)
	else
		local failText = if isLowRank()
			then `FAILED  -{AltarConfig.QTEFailPenaltyPercent}%  (the Killer heard you)`
			else `FAILED  -{AltarConfig.QTEFailPenaltyPercent}%`
		UI.flash(screen, failText, UI.Colors.Bad, 1.15, 0.62)
	end
end

function AltarQTEClient.IsActive(): boolean
	return current ~= nil
end

-- Touch answer (the TAP! button, or tapping the bar). Same rule as Space: ignored during
-- the warning, before the needle starts.
function AltarQTEClient.AnswerTouch()
	local prompt = current
	if prompt ~= nil and needlePosition(prompt) >= 0 then
		answer(prompt)
	end
end

function AltarQTEClient.Start()
	if started then
		return
	end
	started = true

	local screen = UI.screen("AltarQTEGui", 20)
	gui = screen

	local frame = UI.glitchPanel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.69),
		Size = UDim2.fromOffset(BAR_WIDTH + 24, 68),
		BackgroundTransparency = 0.06,
		Visible = false,
		Parent = screen,
	}, UI.Colors.AccentCyan)
	container = frame
	frameStroke = frame:FindFirstChildOfClass("UIStroke")
	UI.accentBar(frame, UI.Colors.AccentCyan, 2, 5)

	hintLabel = UI.label({
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.new(1, -24, 0, 20),
		Text = "SKILL CHECK",
		TextSize = 14,
		Font = UI.FontMono,
		TextColor3 = UI.Colors.AccentCyan,
		ZIndex = 4,
		Parent = frame,
	})

	local track = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(12, 32),
		Size = UDim2.fromOffset(BAR_WIDTH, 24),
		BackgroundColor3 = Color3.fromRGB(7, 8, 14),
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = frame,
	})
	UI.corner(track, 4)
	UI.stroke(track, UI.Colors.BorderDim, 1.2, 0.25)
	trackFrame = track

	-- Phones can also tap the bar itself.
	local tapArea = UI.apply(Instance.new("TextButton"), {
		Name = "TapArea",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 8,
		Parent = frame,
	})
	tapArea.MouseButton1Down:Connect(function()
		if TouchLayout.IsTouch() then
			AltarQTEClient.AnswerTouch()
		end
	end)

	zoneFrame = UI.apply(Instance.new("Frame"), {
		BackgroundColor3 = Color3.fromRGB(220, 238, 255),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = track,
	})
	UI.corner(zoneFrame, 3)

	greatFrame = UI.apply(Instance.new("Frame"), {
		BackgroundColor3 = UI.Colors.Gold,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = track,
	})
	UI.corner(greatFrame, 3)

	needle = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(0, 6, 1, 14),
		BackgroundColor3 = UI.Colors.AccentCrimson,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = track,
	})
	UI.corner(needle, 2)
	UI.stroke(needle, Color3.new(1, 1, 1), 1, 0.3)

	Remotes.Events.QTEPrompt.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) == "table" then
			show(payload :: { [string]: unknown })
		end
	end)

	Remotes.Events.QTEOutcome.OnClientEvent:Connect(function(qteId: unknown, result: unknown)
		local prompt = current
		if prompt ~= nil and prompt.Id == qteId then
			hide()
		end
		if type(result) == "string" then
			showOutcome(result)
		end
	end)

	RunService.RenderStepped:Connect(function()
		local prompt = current
		local needleFrame = needle
		if prompt == nil or needleFrame == nil then
			return
		end
		local position = needlePosition(prompt)
		local hint = hintLabel
		if hint ~= nil then
			local hitText = if TouchLayout.IsTouch() then "◈  TAP INSIDE THE ZONE" else "◈  HIT [SPACE] INSIDE THE ZONE"
			hint.Text = if position < 0 then "[!]  SKILL CHECK INCOMING..." else hitText
			hint.TextColor3 = if position < 0 then UI.Colors.Gold else UI.Colors.AccentCyan
		end
		local stroke = frameStroke
		if stroke ~= nil then
			stroke.Color = if position < 0 then UI.Colors.Gold else UI.Colors.AccentCyan
		end
		if not prompt.Answered then
			needleFrame.Position = UDim2.fromScale(math.clamp(position, 0, 1), 0.5)
		end
		-- Missed it: the server resolves the timeout as a Fail.
		if position > 1.35 then
			hide()
		end
	end)

	Players.LocalPlayer:GetAttributeChangedSignal("InMatch"):Connect(hide)
end

return AltarQTEClient
