--!strict
--[[
	HUDController (client)
	Match HUD, built in code:
	  - 30:00 timer (TimerSync, counted down locally between syncs)
	  - 7 emeralds (MatchStateChanged / AltarProgress)
	  - 60/40 handicap bar (Workspace attributes HandicapKillerShare / HandicapSurvivorShare)
	  - own state: health, rings, stamina; team list with cocoon timers
	  - Chosen marker over an ally's head ONLY after UpdateChosenUI from the server
	    (the Killer never receives it, and this controller never shows it to a Killer)
	  - G ping wheel (survivors) and ping markers from PingBroadcast
	  - Super rings bar, duel HP bar, match event banners, aura reveal, loud noises (Killer)
	  - toasts (Notify) and the results screen (MatchResults)
	  - Signal Jam: HUD jitter + static while MatchEvent_HUDNoiseIntensity > 0
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)
local MovementController = require(script.Parent.MovementController)

type PingType = GameConfigs.PingType

type TeamRow = {
	Frame: Frame,
	NameLabel: TextLabel,
	StateLabel: TextLabel,
	State: string,
	CocoonEndsAt: number,
}

local player = Players.LocalPlayer
local Colors = UI.Colors

local PING_LABELS: { [string]: string } = {
	Help = "HELP!",
	KillerHere = "KILLER HERE",
	Altar = "ALTAR",
	OnMyWay = "ON MY WAY",
	Danger = "DANGER",
}
local PING_COLORS: { [string]: Color3 } = {
	Help = Color3.fromRGB(255, 120, 60),
	KillerHere = Color3.fromRGB(235, 50, 60),
	Altar = Color3.fromRGB(60, 230, 140),
	OnMyWay = Color3.fromRGB(80, 170, 255),
	Danger = Color3.fromRGB(255, 220, 60),
}
local NOTIFY_TEXT: { [string]: string } = {
	MatchBusy = "This server is already running a match.",
	MatchCrashed = "The match failed to start. Back to the lobby.",
}
local STATE_COLORS: { [string]: Color3 } = {
	Healthy = Color3.fromRGB(90, 220, 110),
	Injured = Color3.fromRGB(255, 190, 60),
	Downed = Color3.fromRGB(255, 110, 60),
	Cocooned = Color3.fromRGB(170, 80, 255),
	Eliminated = Color3.fromRGB(130, 130, 140),
	Escaped = Color3.fromRGB(80, 200, 255),
}

local HUDController = {}

local started = false

-- Match state (client view)
local matchState = "None"
local survivorUserIds: { number } = {}
local emeraldsRestored = 0
local emeraldsRequired = GameConfigs.Match.EmeraldsRequired
local timerRemaining = 0
local timerLimit = GameConfigs.Match.TimeLimitSeconds
local timerSyncedAt = 0
local timerRunning = false
local introEndsAt = 0 -- server time
local chosenUserId: number? = nil
local announcedEvent: { Name: string, TriggerAt: number }? = nil
local activeEvent: { Name: string, EndsAt: number }? = nil
local superRings = 0
local superMaxRings = 0
local duelHP = 0
local duelMaxHP = 0
local scenario: string? = nil

-- UI
local gui: ScreenGui
local hudRoot: Frame
local timerLabel: TextLabel
local emeraldIcons: { Frame } = {}
local handicapKillerFill: Frame
local handicapLabel: TextLabel
local statusLabel: TextLabel
local ringsLabel: TextLabel
local staminaBar: Frame
local staminaFill: Frame
local teamList: Frame
local teamRows: { [number]: TeamRow } = {}
local eventLabel: TextLabel
local introLabel: TextLabel
local chosenBanner: TextLabel
local superPanel: Frame
local superFill: Frame
local superLabel: TextLabel
local superHint: TextLabel
local duelPanel: Frame
local duelFill: Frame
local duelLabel: TextLabel
local toastList: Frame
local noiseOverlay: Frame
local pingWheel: Frame
local pingOptionLabels: { [string]: TextLabel } = {}
local resultsPanel: Frame? = nil

local chosenBillboard: BillboardGui? = nil
local chosenCharacterConnection: RBXScriptConnection? = nil
local abilityHintLabel: TextLabel
local scannerHighlights: { [Instance]: Highlight } = {}
local controllerLinkHighlight: Highlight? = nil
local pingWheelOpen = false
local pingWheelOrigin = Vector2.zero
local pingWorldPosition: Vector3? = nil

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

local function inMatch(): boolean
	return player:GetAttribute("InMatch") == true
end

local function isKiller(): boolean
	return player:GetAttribute("MatchRole") == "Killer"
end

local function nameOf(userId: number): string
	local other = Players:GetPlayerByUserId(userId)
	return if other then other.DisplayName else `#{userId}`
end

local function eventName(eventId: unknown): string
	if type(eventId) ~= "string" then
		return "Event"
	end
	for id, definition in GameConfigs.MatchEvents.Definitions do
		if id == eventId then
			return definition.DisplayName
		end
	end
	return eventId
end

local function toast(text: string, color: Color3?)
	local label = UI.label({
		Size = UDim2.new(1, 0, 0, 26),
		Text = text,
		TextSize = 17,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = color or Colors.Text,
		Parent = toastList,
	})
	task.delay(4, function()
		label:Destroy()
	end)
end

--------------------------------------------------------------------------------
-- Build
--------------------------------------------------------------------------------

local function buildHUD()
	gui = UI.screen("MatchHUD", 10)

	hudRoot = UI.apply(Instance.new("Frame"), {
		Name = "Root",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		Parent = gui,
	})

	-- Top center: timer, emeralds, handicap bar.
	local top = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(360, 110),
		BackgroundTransparency = 1,
		Parent = hudRoot,
	})
	timerLabel = UI.label({
		Size = UDim2.new(1, 0, 0, 40),
		Text = "30:00",
		TextSize = 36,
		Parent = top,
	})
	local emeraldRow = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		Parent = top,
	})
	UI.list(emeraldRow, 10, Enum.FillDirection.Horizontal)
	for index = 1, GameConfigs.Match.EmeraldsRequired do
		local icon = UI.apply(Instance.new("Frame"), {
			LayoutOrder = index,
			Size = UDim2.fromOffset(18, 18),
			Rotation = 45,
			BackgroundColor3 = Color3.fromRGB(40, 50, 45),
			BorderSizePixel = 0,
			Parent = emeraldRow,
		})
		UI.stroke(icon, Colors.Emerald, 1.5)
		table.insert(emeraldIcons, icon)
	end
	local handicapBar, killerFill = UI.bar({
		Position = UDim2.fromOffset(30, 80),
		Size = UDim2.new(1, -60, 0, 10),
		BackgroundColor3 = Colors.Survivor,
		BackgroundTransparency = 0,
		Parent = top,
	}, Colors.Killer)
	handicapKillerFill = killerFill
	handicapKillerFill.Size = UDim2.fromScale(0.6, 1)
	handicapLabel = UI.label({
		Position = UDim2.fromOffset(0, 92),
		Size = UDim2.new(1, 0, 0, 16),
		Text = "EXE 60% / 40% Survivors",
		TextSize = 13,
		TextColor3 = Colors.TextDim,
		Parent = top,
	})
	local _ = handicapBar

	-- Event line under the top block.
	eventLabel = UI.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 122),
		Size = UDim2.fromOffset(520, 22),
		TextSize = 16,
		TextColor3 = Colors.Gold,
		Parent = hudRoot,
	})

	-- Bottom left: own state + stamina.
	local me = UI.panel({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -16),
		Size = UDim2.fromOffset(260, 92),
		Parent = hudRoot,
	})
	statusLabel = UI.label({
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -24, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 20,
		Parent = me,
	})
	ringsLabel = UI.label({
		Position = UDim2.fromOffset(12, 34),
		Size = UDim2.new(1, -24, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 16,
		TextColor3 = Colors.Gold,
		Parent = me,
	})
	staminaBar, staminaFill = UI.bar({
		Position = UDim2.fromOffset(12, 64),
		Size = UDim2.new(1, -24, 0, 12),
		Parent = me,
	}, Colors.Stamina)

	-- Class / Killer active ability readout right above own status panel.
	abilityHintLabel = UI.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -114),
		Size = UDim2.fromOffset(390, 26),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 15,
		TextColor3 = Colors.Chosen,
		Parent = hudRoot,
	})

	-- Left: team list.
	teamList = UI.apply(Instance.new("Frame"), {
		Position = UDim2.new(0, 16, 0.3, 0),
		Size = UDim2.fromOffset(240, 300),
		BackgroundTransparency = 1,
		Parent = hudRoot,
	})
	local teamLayout = UI.list(teamList, 4)
	teamLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left

	-- Center: intro countdown and the "you are the Chosen" banner.
	introLabel = UI.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromOffset(600, 60),
		TextSize = 44,
		Visible = false,
		Parent = hudRoot,
	})
	chosenBanner = UI.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -110),
		Size = UDim2.fromOffset(500, 30),
		Text = "YOU ARE THE CHOSEN",
		TextSize = 24,
		TextColor3 = Colors.Chosen,
		Visible = false,
		Parent = hudRoot,
	})

	-- Super rings & duel HP.
	superPanel = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -40),
		Size = UDim2.fromOffset(420, 60),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = hudRoot,
	})
	local superBar
	superBar, superFill = UI.bar({ Size = UDim2.new(1, 0, 0, 16), Parent = superPanel }, Colors.Gold)
	local _ = superBar
	superLabel = UI.label({
		Position = UDim2.fromOffset(0, 18),
		Size = UDim2.new(1, 0, 0, 20),
		TextSize = 16,
		TextColor3 = Colors.Gold,
		Parent = superPanel,
	})
	superHint = UI.label({
		Position = UDim2.fromOffset(0, 38),
		Size = UDim2.new(1, 0, 0, 20),
		TextSize = 14,
		TextColor3 = Colors.TextDim,
		Parent = superPanel,
	})

	duelPanel = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 150),
		Size = UDim2.fromOffset(460, 40),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = hudRoot,
	})
	local duelBar
	duelBar, duelFill = UI.bar({ Size = UDim2.new(1, 0, 0, 18), Parent = duelPanel }, Colors.Killer)
	local _ = duelBar
	duelLabel = UI.label({
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 0, 18),
		TextSize = 15,
		Parent = duelPanel,
	})

	-- Toasts (top right, always visible).
	toastList = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 60),
		Size = UDim2.fromOffset(420, 200),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	local toastLayout = UI.list(toastList, 2)
	toastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

	-- Signal Jam static.
	noiseOverlay = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 50,
		Active = false,
		Parent = gui,
	})

	-- Ping wheel.
	pingWheel = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(260, 260),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 30,
		Parent = gui,
	})
	local types = GameConfigs.Pings.Types
	for index, pingType in types do
		local angle = math.rad(-90 + (index - 1) * 360 / #types)
		local option = UI.label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, math.cos(angle) * 95, 0.5, math.sin(angle) * 95),
			Size = UDim2.fromOffset(110, 34),
			BackgroundTransparency = 0.25,
			BackgroundColor3 = Colors.Panel,
			Text = PING_LABELS[pingType] or pingType,
			TextSize = 14,
			TextColor3 = PING_COLORS[pingType] or Colors.Text,
			ZIndex = 31,
			Parent = pingWheel,
		})
		UI.corner(option, 8)
		pingOptionLabels[pingType] = option
	end
	UI.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(120, 20),
		Text = "release to ping",
		TextSize = 12,
		TextColor3 = Colors.TextDim,
		ZIndex = 31,
		Parent = pingWheel,
	})
end

--------------------------------------------------------------------------------
-- Team list
--------------------------------------------------------------------------------

local function refreshRow(row: TeamRow)
	local text = row.State
	if row.State == "Cocooned" and row.CocoonEndsAt > 0 then
		text = `Cocoon {UI.formatTime(row.CocoonEndsAt - serverNow())}`
	end
	row.StateLabel.Text = text
	row.StateLabel.TextColor3 = STATE_COLORS[row.State] or Colors.Text
end

local function rebuildTeam()
	for _, row in teamRows do
		row.Frame:Destroy()
	end
	table.clear(teamRows)
	for index, userId in survivorUserIds do
		local frame = UI.panel({
			LayoutOrder = index,
			Size = UDim2.fromOffset(240, 28),
			BackgroundTransparency = 0.35,
			Parent = teamList,
		})
		local nameLabel = UI.label({
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(0.55, -10, 1, 0),
			Text = nameOf(userId),
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = frame,
		})
		local stateLabel = UI.label({
			Position = UDim2.fromScale(0.55, 0),
			Size = UDim2.new(0.45, -10, 1, 0),
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = frame,
		})
		local other = Players:GetPlayerByUserId(userId)
		local state = if other then other:GetAttribute("HealthState") else nil
		local row: TeamRow = {
			Frame = frame,
			NameLabel = nameLabel,
			StateLabel = stateLabel,
			State = if type(state) == "string" then state else "Healthy",
			CocoonEndsAt = 0,
		}
		teamRows[userId] = row
		refreshRow(row)
	end
end

--------------------------------------------------------------------------------
-- Chosen marker (survivor clients only, server-driven)
--------------------------------------------------------------------------------

local function clearChosenMarker()
	local billboard = chosenBillboard
	if billboard ~= nil then
		billboard:Destroy()
		chosenBillboard = nil
	end
	local connection = chosenCharacterConnection
	if connection ~= nil then
		connection:Disconnect()
		chosenCharacterConnection = nil
	end
	chosenBanner.Visible = false
end

local function attachChosenMarker(character: Model)
	local billboard = chosenBillboard
	if billboard ~= nil then
		billboard:Destroy()
	end
	local head = character:WaitForChild("Head", 5)
	if head == nil or not head:IsA("BasePart") then
		return
	end
	local newBillboard = UI.apply(Instance.new("BillboardGui"), {
		Name = "ChosenMarker",
		Adornee = head,
		AlwaysOnTop = true,
		Size = UDim2.fromOffset(120, 40),
		StudsOffset = Vector3.new(0, 2.6, 0),
		LightInfluence = 0,
		Parent = UI.getPlayerGui(), -- local UI: nobody else can see it
	})
	UI.label({
		Size = UDim2.fromScale(1, 1),
		Text = "★ CHOSEN",
		TextSize = 20,
		TextColor3 = Colors.Chosen,
		TextStrokeTransparency = 0.1,
		Parent = newBillboard,
	})
	chosenBillboard = newBillboard
end

local function setChosen(userId: number?)
	clearChosenMarker()
	chosenUserId = userId
	if userId == nil or isKiller() then
		return
	end
	if userId == player.UserId then
		chosenBanner.Visible = true
		return
	end
	local chosen = Players:GetPlayerByUserId(userId)
	if chosen == nil then
		return
	end
	local character = chosen.Character
	if character ~= nil then
		task.spawn(attachChosenMarker, character)
	end
	chosenCharacterConnection = chosen.CharacterAdded:Connect(function(newCharacter: Model)
		if chosenUserId == userId then
			attachChosenMarker(newCharacter)
		end
	end)
end

--------------------------------------------------------------------------------
-- Pings
--------------------------------------------------------------------------------

local function mouseWorldPosition(): Vector3?
	local camera = workspace.CurrentCamera
	if camera == nil then
		return nil
	end
	local mouse = UserInputService:GetMouseLocation()
	local ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = if player.Character then { player.Character } else {}
	local result = workspace:Raycast(ray.Origin, ray.Direction * GameConfigs.Pings.MaxDistance, params)
	return if result then result.Position else ray.Origin + ray.Direction * 60
end

local function selectedPing(): string?
	local mouse = UserInputService:GetMouseLocation()
	local offset = mouse - pingWheelOrigin
	if offset.Magnitude < 25 then
		return nil
	end
	local types = GameConfigs.Pings.Types
	local angle = math.deg(math.atan2(offset.Y, offset.X)) + 90 -- 0 = up
	local sector = 360 / #types
	local index = math.floor(((angle + sector / 2) % 360) / sector) + 1
	return types[index]
end

local function showPingMarker(fromUserId: number, pingType: string, position: Vector3)
	local anchor = UI.apply(Instance.new("Part"), {
		Name = "PingAnchor",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.one * 0.2,
		Position = position,
		Parent = workspace.CurrentCamera, -- local-only part
	})
	local billboard = UI.apply(Instance.new("BillboardGui"), {
		Adornee = anchor,
		AlwaysOnTop = true,
		Size = UDim2.fromOffset(150, 44),
		StudsOffset = Vector3.new(0, 2, 0),
		LightInfluence = 0,
		Parent = anchor,
	})
	UI.label({
		Size = UDim2.new(1, 0, 0.6, 0),
		Text = `▼ {PING_LABELS[pingType] or pingType}`,
		TextColor3 = PING_COLORS[pingType] or Colors.Text,
		TextSize = 18,
		TextStrokeTransparency = 0.1,
		Parent = billboard,
	})
	UI.label({
		Position = UDim2.fromScale(0, 0.6),
		Size = UDim2.new(1, 0, 0.4, 0),
		Text = nameOf(fromUserId),
		TextSize = 12,
		TextColor3 = Colors.TextDim,
		Parent = billboard,
	})
	task.delay(GameConfigs.Pings.LifetimeSeconds, function()
		anchor:Destroy()
	end)
end

local function openPingWheel()
	if pingWheelOpen or not inMatch() or isKiller() then
		return
	end
	local state = player:GetAttribute("HealthState")
	if state == "Eliminated" or state == "Escaped" then
		return
	end
	pingWheelOpen = true
	pingWorldPosition = mouseWorldPosition()
	pingWheelOrigin = UserInputService:GetMouseLocation()
	pingWheel.Position = UDim2.fromOffset(pingWheelOrigin.X, pingWheelOrigin.Y)
	pingWheel.Visible = true
end

local function closePingWheel()
	if not pingWheelOpen then
		return
	end
	pingWheelOpen = false
	pingWheel.Visible = false
	local pingType = selectedPing()
	local position = pingWorldPosition
	if pingType ~= nil and position ~= nil then
		Remotes.Events.PingRequest:FireServer(pingType, position)
	end
end

--------------------------------------------------------------------------------
-- Effects
--------------------------------------------------------------------------------

local function revealAura(userId: number, seconds: number)
	local target = Players:GetPlayerByUserId(userId)
	local character = if target then target.Character else nil
	if character == nil then
		return
	end
	local highlight = UI.apply(Instance.new("Highlight"), {
		Name = "AuraReveal",
		Adornee = character,
		FillColor = Colors.Killer,
		FillTransparency = 0.6,
		OutlineColor = Colors.Killer,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
		Parent = character, -- created on this client only
	})
	task.delay(math.clamp(seconds, 0, 15), function()
		highlight:Destroy()
	end)
end

local function showLoudNoise(position: Vector3)
	local anchor = UI.apply(Instance.new("Part"), {
		Name = "NoiseAnchor",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.one * 0.2,
		Position = position,
		Parent = workspace.CurrentCamera,
	})
	local billboard = UI.apply(Instance.new("BillboardGui"), {
		Adornee = anchor,
		AlwaysOnTop = true,
		Size = UDim2.fromOffset(60, 60),
		LightInfluence = 0,
		Parent = anchor,
	})
	UI.label({
		Size = UDim2.fromScale(1, 1),
		Text = "!",
		TextSize = 48,
		TextColor3 = Colors.Killer,
		TextStrokeTransparency = 0,
		Parent = billboard,
	})
	task.delay(3, function()
		anchor:Destroy()
	end)
end

local function showResults(results: { [string]: unknown })
	local existing = resultsPanel
	if existing ~= nil then
		existing:Destroy()
	end
	local outcome = results.Outcome
	local title = if outcome == "Win" then "VICTORY" elseif outcome == "Loss" then "DEFEAT" else "DRAW"
	local color = if outcome == "Win" then Colors.Good elseif outcome == "Loss" then Colors.Bad else Colors.Gold

	local panel = UI.panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(460, 320),
		BackgroundTransparency = 0.05,
		ZIndex = 40,
		Parent = gui,
	})
	resultsPanel = panel
	UI.padding(panel, 16)
	UI.list(panel, 8)

	local lines: { { Text: string, Size: number, Color: Color3 } } = {
		{ Text = title, Size = 40, Color = color },
		{ Text = `{tostring(results.Reason or "")} - verdict: {tostring(results.Verdict or "?")}`, Size = 16, Color = Colors.TextDim },
	}
	local rankChange = results.RankChange
	if type(rankChange) == "table" then
		local change = rankChange :: { [string]: any }
		local delta = (tonumber(change.NewMMR) or 0) - (tonumber(change.OldMMR) or 0)
		table.insert(lines, {
			Text = `Rank {tostring(change.OldRank)} -> {tostring(change.NewRank)}  ({if delta >= 0 then "+" else ""}{delta} MMR)`,
			Size = 20,
			Color = Colors.Text,
		})
	end
	local mastery = tonumber(results.MasteryPoints) or 0
	if mastery > 0 then
		table.insert(lines, { Text = `+{mastery} class mastery`, Size = 18, Color = Colors.Text })
	end
	local coinsEarned = tonumber(results.CoinsEarned) or 0
	local spinsEarned = tonumber(results.SpinsEarned) or 0
	local masteryLucky = tonumber(results.MasteryLuckySpins) or 0
	if coinsEarned > 0 or spinsEarned > 0 or masteryLucky > 0 then
		local parts: { string } = {}
		if coinsEarned > 0 then
			table.insert(parts, `+{coinsEarned} Coins`)
		end
		if spinsEarned > 0 then
			table.insert(parts, `+{spinsEarned} Spin`)
		end
		if masteryLucky > 0 then
			table.insert(parts, `+{masteryLucky} Lucky Spin (Mastery Tier-Up!)`)
		end
		table.insert(lines, { Text = table.concat(parts, "  •  "), Size = 17, Color = Colors.Gold })
	end
	local medals = results.Medals
	if type(medals) == "table" then
		local mine = (medals :: { [string]: any })[tostring(player.UserId)]
		if type(mine) == "table" and #mine > 0 then
			table.insert(lines, { Text = `Medals: {table.concat(mine :: { string }, ", ")}`, Size = 18, Color = Colors.Gold })
		end
	end
	local returnIn = tonumber(results.ReturnInSeconds) or 10
	table.insert(lines, { Text = `Back to the lobby in {returnIn} s`, Size = 14, Color = Colors.TextDim })

	for index, line in lines do
		UI.label({
			LayoutOrder = index,
			Size = UDim2.new(1, 0, 0, line.Size + 8),
			Text = line.Text,
			TextSize = line.Size,
			TextColor3 = line.Color,
			TextWrapped = true,
			ZIndex = 41,
			Parent = panel,
		})
	end
	task.delay(returnIn + 2, function()
		if resultsPanel == panel then
			panel:Destroy()
			resultsPanel = nil
		end
	end)
end

--------------------------------------------------------------------------------
-- State updates
--------------------------------------------------------------------------------

local function clearClassAuras()
	for instance, hl in scannerHighlights do
		hl:Destroy()
		scannerHighlights[instance] = nil
	end
	if controllerLinkHighlight ~= nil then
		controllerLinkHighlight:Destroy()
		controllerLinkHighlight = nil
	end
end

local function updateClassAuras()
	if not inMatch() or isKiller() or matchState == "Ended" then
		clearClassAuras()
		return
	end
	local aurasBlocked = workspace:GetAttribute("MatchEvent_AuraRevealEnabled") == 0
	if aurasBlocked then
		clearClassAuras()
		return
	end

	local survivorClass = player:GetAttribute("SurvivorClass")

	-- Scanner passive: detect uncompleted altars within AltarAuraRange.
	if survivorClass == "Scanner" and matchState == "InProgress" then
		local myChar = player.Character
		local myRoot = if myChar then myChar:FindFirstChild("HumanoidRootPart") else nil
		local folder = workspace:FindFirstChild(GameConfigs.World.Altars)
		local keep: { [Instance]: boolean } = {}
		if myRoot ~= nil and myRoot:IsA("BasePart") and folder ~= nil then
			local maxRange = GameConfigs.ClassAbilities.Scanner.AltarAuraRange
			for _, altar in folder:GetChildren() do
				if altar:GetAttribute("Completed") ~= true then
					local pos = if altar:IsA("Model")
						then altar:GetPivot().Position
						elseif altar:IsA("BasePart") then altar.Position
						else nil
					if pos ~= nil and (pos - myRoot.Position).Magnitude <= maxRange then
						keep[altar] = true
						if scannerHighlights[altar] == nil then
							scannerHighlights[altar] = UI.apply(Instance.new("Highlight"), {
								Name = "ScannerAltarAura",
								Adornee = altar,
								FillColor = Colors.Emerald,
								FillTransparency = 0.72,
								OutlineColor = Colors.Emerald,
								DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
								Parent = altar,
							})
						end
					end
				end
			end
		end
		for instance, hl in scannerHighlights do
			if not keep[instance] or instance.Parent == nil then
				hl:Destroy()
				scannerHighlights[instance] = nil
			end
		end
	else
		for instance, hl in scannerHighlights do
			hl:Destroy()
			scannerHighlights[instance] = nil
		end
	end

	-- Controller passive: permanent Aura Link to the Chosen (never visible to Killer).
	if survivorClass == "Controller" and chosenUserId ~= nil and chosenUserId ~= player.UserId then
		local chosenPlayer = Players:GetPlayerByUserId(chosenUserId)
		local chosenChar = if chosenPlayer then chosenPlayer.Character else nil
		if chosenChar ~= nil then
			if controllerLinkHighlight == nil or controllerLinkHighlight.Adornee ~= chosenChar then
				if controllerLinkHighlight ~= nil then
					controllerLinkHighlight:Destroy()
				end
				controllerLinkHighlight = UI.apply(Instance.new("Highlight"), {
					Name = "ControllerChosenLink",
					Adornee = chosenChar,
					FillColor = Colors.Chosen,
					FillTransparency = 0.78,
					OutlineColor = Colors.Chosen,
					DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
					Parent = chosenChar,
				})
			end
		elseif controllerLinkHighlight ~= nil then
			controllerLinkHighlight:Destroy()
			controllerLinkHighlight = nil
		end
	elseif controllerLinkHighlight ~= nil then
		controllerLinkHighlight:Destroy()
		controllerLinkHighlight = nil
	end
end

local function resetMatchView()
	matchState = "None"
	timerRunning = false
	scenario = nil
	announcedEvent = nil
	activeEvent = nil
	superMaxRings = 0
	duelMaxHP = 0
	setChosen(nil)
	clearClassAuras()
	survivorUserIds = {}
	rebuildTeam()
end

local function onMatchState(payload: { [string]: any })
	local newState = tostring(payload.State)
	local firstPayload = matchState == "None" or matchState == "Ended"
	matchState = newState
	emeraldsRestored = tonumber(payload.EmeraldsRestored) or emeraldsRestored
	emeraldsRequired = tonumber(payload.EmeraldsRequired) or emeraldsRequired

	local ids = payload.SurvivorUserIds
	if type(ids) == "table" and (firstPayload or #ids ~= #survivorUserIds) then
		survivorUserIds = {}
		for _, id in ids do
			if type(id) == "number" then
				table.insert(survivorUserIds, id)
			end
		end
		rebuildTeam()
	end

	local startsAt = tonumber(payload.StartsAt)
	if newState == "Waiting" and startsAt ~= nil then
		introEndsAt = startsAt
	end
	if newState == "InProgress" then
		introEndsAt = 0
	end

	local event = payload.Event
	if type(event) == "table" and announcedEvent == nil then
		local announcement = event :: { [string]: any }
		local triggerAt = tonumber(announcement.TriggerAtSeconds)
		if triggerAt ~= nil then
			announcedEvent = { Name = tostring(announcement.DisplayName or announcement.EventId), TriggerAt = triggerAt }
		end
	end

	local newScenario = payload.Scenario
	if type(newScenario) == "string" and newScenario ~= scenario then
		scenario = newScenario
		if newScenario == "Evacuation" then
			UI.flash(
				gui,
				if isKiller() then "THE CHOSEN HAS TRANSFORMED - stop the escape!" else "SUPER FORM! Reach the portals!",
				Colors.Chosen,
				4
			)
		elseif newScenario == "Duel" then
			UI.flash(gui, "FINAL DUEL - the portals are sealed", Colors.Killer, 4)
		end
	end

	if newState == "Ended" then
		timerRunning = false
		superPanel.Visible = false
		duelPanel.Visible = false
	end
end

local function updateEmeralds()
	for index, icon in emeraldIcons do
		icon.Visible = index <= emeraldsRequired
		icon.BackgroundColor3 = if index <= emeraldsRestored then Colors.Emerald else Color3.fromRGB(40, 50, 45)
	end
end

local function updateHandicap()
	local killerShare = workspace:GetAttribute("HandicapKillerShare")
	local survivorShare = workspace:GetAttribute("HandicapSurvivorShare")
	if type(killerShare) ~= "number" or type(survivorShare) ~= "number" then
		return
	end
	handicapKillerFill.Size = UDim2.fromScale(killerShare, 1)
	handicapLabel.Text =
		`EXE {math.floor(killerShare * 100 + 0.5)}% / {math.floor(survivorShare * 100 + 0.5)}% Survivors`
end

local function updateFrame()
	local visible = inMatch()
	hudRoot.Visible = visible
	if not visible then
		noiseOverlay.BackgroundTransparency = 1
		hudRoot.Position = UDim2.fromScale(0, 0)
		return
	end

	-- Timer
	local remaining = timerRemaining
	if timerRunning then
		remaining = math.max(0, timerRemaining - (os.clock() - timerSyncedAt))
	end
	timerLabel.Text = UI.formatTime(remaining)
	timerLabel.TextColor3 = if remaining <= 60 and timerRunning then Colors.Bad else Colors.Text

	-- Intro countdown
	local introLeft = introEndsAt - serverNow()
	introLabel.Visible = introLeft > 0
	if introLeft > 0 then
		introLabel.Text = `Match starts in {math.ceil(introLeft)}`
	end

	-- Events
	local active = activeEvent
	if active ~= nil and serverNow() >= active.EndsAt then
		activeEvent = nil
		active = nil
	end
	local announced = announcedEvent
	if active ~= nil then
		eventLabel.Text = `{active.Name}: {UI.formatTime(active.EndsAt - serverNow())} left`
	elseif announced ~= nil then
		eventLabel.Text = `{announced.Name} at {UI.formatTime(timerLimit - announced.TriggerAt)} on the timer`
	else
		eventLabel.Text = ""
	end

	-- Own state
	if isKiller() then
		local killerId = tostring(player:GetAttribute("KillerId") or "")
		statusLabel.Text = `EXE - {killerId}`
		statusLabel.TextColor3 = Colors.Killer
		ringsLabel.Text = "[LMB] attack   [E] kick altar"
		staminaBar.Visible = false

		local pair = GameConfigs.KillerAbilities[killerId]
		if pair ~= nil then
			local cd1 = MovementController.GetAbilityCooldownRemaining("Primary")
			local cd2 = MovementController.GetAbilityCooldownRemaining("Secondary")
			local pText = if cd1 > 0 then `[Q] {pair.Primary.DisplayName} ({string.format("%.1f", cd1)}s)` else `[Q] {pair.Primary.DisplayName}`
			local sText = if cd2 > 0 then `[R] {pair.Secondary.DisplayName} ({string.format("%.1f", cd2)}s)` else `[R] {pair.Secondary.DisplayName}`
			local stealthTag = if player:GetAttribute("KillerStealth") == true then "  [STEALTH]" else ""
			abilityHintLabel.Text = `{pText}   |   {sText}{stealthTag}`
			abilityHintLabel.TextColor3 = Colors.Killer
		else
			abilityHintLabel.Text = ""
		end
	else
		local state = player:GetAttribute("HealthState")
		local stateText = if type(state) == "string" then state else "-"
		statusLabel.Text = stateText
		statusLabel.TextColor3 = STATE_COLORS[stateText] or Colors.Text
		local rings = player:GetAttribute("Rings")
		ringsLabel.Text = `Rings: {if type(rings) == "number" then rings else 0}   [G] ping`
		staminaBar.Visible = player:GetAttribute("IsSuper") ~= true
		local stamina, maxStamina = MovementController.GetStamina()
		staminaFill.Size = UDim2.fromScale(stamina / maxStamina, 1)
		staminaFill.BackgroundColor3 = if MovementController.IsExhausted() then Colors.Bad else Colors.Stamina

		if player:GetAttribute("IsSuper") == true then
			abilityHintLabel.Text = ""
		else
			local className = tostring(player:GetAttribute("SurvivorClass") or "")
			if className == "Stunner" or className == "Controller" then
				local spec = if className == "Stunner"
					then GameConfigs.ClassAbilities.Stunner
					else GameConfigs.ClassAbilities.Controller
				local cd = MovementController.GetAbilityCooldownRemaining("Class")
				abilityHintLabel.Text = if cd > 0
					then `[F] {spec.DisplayName} ({string.format("%.1f", cd)}s)`
					else `[F] {spec.DisplayName} — READY`
				abilityHintLabel.TextColor3 = if cd > 0 then Colors.TextDim else Colors.Chosen
			elseif className == "Scanner" then
				abilityHintLabel.Text = "PASSIVE: Altar Aura Detection & Fast Solo Charge"
				abilityHintLabel.TextColor3 = Colors.Emerald
			elseif className == "Runner" then
				abilityHintLabel.Text = "PASSIVE: Fast Stamina Regen & Fast Vault"
				abilityHintLabel.TextColor3 = Colors.Survivor
			else
				abilityHintLabel.Text = ""
			end
		end
	end

	updateClassAuras()

	-- Team cocoon timers
	for _, row in teamRows do
		if row.State == "Cocooned" then
			refreshRow(row)
		end
	end

	-- Super
	if superMaxRings > 0 and matchState == "Showdown" then
		superPanel.Visible = true
		superFill.Size = UDim2.fromScale(math.clamp(superRings / superMaxRings, 0, 1), 1)
		superLabel.Text = `SUPER RINGS {superRings}/{superMaxRings}`
		if player:GetAttribute("IsSuper") == true then
			local function cooldown(ability: GameConfigs.SuperAbility, label: string): string
				local left = MovementController.GetSuperCooldownRemaining(ability)
				return if left > 0 then `{label} {string.format("%.1f", left)}s` else label
			end
			local dashLabel = `[E] Aura Dash ({GameConfigs.Super.AuraDashRingCost})`
			superHint.Text = table.concat({
				cooldown("HomingStrike", "[LMB] Homing"),
				cooldown("ChaosBurst", "[Q] Chaos Burst"),
				cooldown("AuraDash", dashLabel),
				"[Space] hover",
			}, "   ")
		else
			superHint.Text = ""
		end
	else
		superPanel.Visible = false
	end
	if duelMaxHP > 0 and scenario == "Duel" and matchState ~= "Ended" then
		duelPanel.Visible = true
		duelFill.Size = UDim2.fromScale(math.clamp(duelHP / duelMaxHP, 0, 1), 1)
		duelLabel.Text = `EXE {math.ceil(duelHP)}/{duelMaxHP}`
	else
		duelPanel.Visible = false
	end

	-- Signal Jam
	local noise = workspace:GetAttribute("MatchEvent_HUDNoiseIntensity")
	local intensity = if type(noise) == "number" then noise else 0
	if intensity > 0 then
		local jitter = math.max(1, math.floor(4 * intensity))
		hudRoot.Position = UDim2.fromOffset(math.random(-jitter, jitter), math.random(-jitter, jitter))
		noiseOverlay.BackgroundTransparency = 0.9 + math.random() * 0.1
		timerLabel.Text = if math.random() < 0.15 * intensity then "??:??" else timerLabel.Text
	else
		hudRoot.Position = UDim2.fromScale(0, 0)
		noiseOverlay.BackgroundTransparency = 1
	end

	-- Ping wheel highlight
	if pingWheelOpen then
		local selected = selectedPing()
		for pingType, option in pingOptionLabels do
			option.BackgroundTransparency = if pingType == selected then 0 else 0.45
		end
	end
end

--------------------------------------------------------------------------------
-- Lifecycle
--------------------------------------------------------------------------------

function HUDController.Start()
	if started then
		return
	end
	started = true
	buildHUD()
	updateEmeralds()
	updateHandicap()

	local events = Remotes.Events

	events.MatchStateChanged.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) == "table" then
			onMatchState(payload :: { [string]: any })
			updateEmeralds()
		end
	end)

	events.TimerSync.OnClientEvent:Connect(function(remaining: unknown, limit: unknown)
		if type(remaining) == "number" and type(limit) == "number" then
			timerRemaining = remaining
			timerLimit = limit
			timerSyncedAt = os.clock()
			timerRunning = remaining > 0
		end
	end)

	events.AltarProgress.OnClientEvent:Connect(function(_altarId: unknown, _progress: unknown, restored: unknown)
		if type(restored) == "number" then
			emeraldsRestored = restored
			updateEmeralds()
		end
	end)

	-- The server only ever sends this to living survivors.
	events.UpdateChosenUI.OnClientEvent:Connect(function(userId: unknown)
		setChosen(if type(userId) == "number" then userId else nil)
	end)

	events.HealthStateChanged.OnClientEvent:Connect(function(userId: unknown, state: unknown)
		if type(userId) ~= "number" or type(state) ~= "string" then
			return
		end
		local row = teamRows[userId]
		if row ~= nil then
			row.State = state
			if state ~= "Cocooned" then
				row.CocoonEndsAt = 0
			end
			refreshRow(row)
		end
		if userId == player.UserId and state == "Eliminated" then
			UI.flash(gui, "ELIMINATED", Colors.Bad, 3)
		elseif userId == player.UserId and state == "Escaped" then
			UI.flash(gui, "ESCAPED!", Colors.Good, 3)
		end
	end)

	events.CocoonStateChanged.OnClientEvent:Connect(function(userId: unknown, _stage: unknown, endsAt: unknown)
		if type(userId) ~= "number" then
			return
		end
		local row = teamRows[userId]
		if row ~= nil then
			row.State = "Cocooned"
			row.CocoonEndsAt = if type(endsAt) == "number" then endsAt else 0
			refreshRow(row)
		end
	end)

	events.SuperRingsChanged.OnClientEvent:Connect(function(rings: unknown, maxRings: unknown)
		if type(rings) == "number" and type(maxRings) == "number" then
			superRings = rings
			superMaxRings = maxRings
		end
	end)

	events.DuelStateChanged.OnClientEvent:Connect(function(hp: unknown, maxHP: unknown)
		if type(hp) == "number" and type(maxHP) == "number" then
			duelHP = hp
			duelMaxHP = maxHP
		end
	end)

	events.MatchEventAnnounced.OnClientEvent:Connect(function(eventId: unknown, triggerAt: unknown)
		if type(triggerAt) == "number" then
			announcedEvent = { Name = eventName(eventId), TriggerAt = triggerAt }
			toast(`Announced: {eventName(eventId)} at {UI.formatTime(timerLimit - triggerAt)}`, Colors.Gold)
		end
	end)

	events.MatchEventTriggered.OnClientEvent:Connect(function(eventId: unknown, duration: unknown)
		local seconds = if type(duration) == "number" then duration else 0
		announcedEvent = nil
		activeEvent = { Name = eventName(eventId), EndsAt = serverNow() + seconds }
		UI.flash(gui, string.upper(eventName(eventId)), Colors.Gold, 3, 0.22)
	end)

	events.PingBroadcast.OnClientEvent:Connect(function(fromUserId: unknown, pingType: unknown, position: unknown)
		if type(fromUserId) == "number" and type(pingType) == "string" and typeof(position) == "Vector3" then
			showPingMarker(fromUserId, pingType, position)
		end
	end)

	events.AuraReveal.OnClientEvent:Connect(function(userId: unknown, seconds: unknown)
		if type(userId) == "number" and type(seconds) == "number" then
			revealAura(userId, seconds)
		end
	end)

	events.LoudNoise.OnClientEvent:Connect(function(position: unknown, _source: unknown)
		if typeof(position) == "Vector3" then
			showLoudNoise(position)
		end
	end)

	events.Notify.OnClientEvent:Connect(function(messageKey: unknown)
		if type(messageKey) == "string" then
			toast(NOTIFY_TEXT[messageKey] or messageKey)
		end
	end)

	events.MatchResults.OnClientEvent:Connect(function(results: unknown)
		if type(results) == "table" then
			showResults(results :: { [string]: unknown })
		end
	end)

	workspace:GetAttributeChangedSignal("HandicapKillerShare"):Connect(updateHandicap)

	player:GetAttributeChangedSignal("InMatch"):Connect(function()
		if not inMatch() then
			resetMatchView()
		end
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if not gameProcessed and input.KeyCode == Enum.KeyCode.G then
			openPingWheel()
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.KeyCode == Enum.KeyCode.G then
			closePingWheel()
		end
	end)

	RunService.RenderStepped:Connect(updateFrame)
end

return HUDController
