--!strict
--[[
	DraftUIController (client, Ranked only)
	Renders the Ranked Style-Ban Draft (NO TournamentPool!):
	  Ban    Killer: ban up to 2 Survivor Styles from all 26 Styles.  Survivors: vote to ban 1 Killer.
	  Pick   Survivors: pick any of their OWNED non-banned Styles.    Killer: blind pick from remaining Killers.
	  Reveal Final lineup of Styles & Killer.
	Includes automatic responsive UIScale for narrow phone viewports (705x338 / 844x390).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)
local Sfx = require(script.Parent.Parent.Util.Sfx)
local CursorLock = require(script.Parent.Parent.Util.CursorLock)

type Payload = { [string]: any }

local player = Players.LocalPlayer
local Colors = UI.Colors

local DraftUIController = {}

local started = false
local current: Payload? = nil
local lastPhase: string = ""
local lastCountdownSec: number = -1
local gui: ScreenGui
local panel: Frame
local panelScale: UIScale
local titleLabel: TextLabel
local timerLabel: TextLabel
local timerBarFill: Frame
local infoLabel: TextLabel
local eventLabel: TextLabel
local styleScroll: ScrollingFrame
local killerGrid: Frame

local RARITY_COLORS: { [string]: Color3 } = {
	Common = Color3.fromRGB(165, 175, 195),
	Rare = Color3.fromRGB(70, 175, 255),
	Epic = Color3.fromRGB(185, 85, 255),
	Legendary = Color3.fromRGB(255, 196, 48),
	Mythic = Color3.fromRGB(255, 42, 78),
	Hyper = Color3.fromRGB(80, 255, 236),
}

local function killerName(killerId: string): string
	local killer = GameConfigs.Killers[killerId]
	return if killer then killer.DisplayName else killerId
end

local function clearGrid(container: GuiObject)
	for _, child in container:GetChildren() do
		if child:IsA("GuiButton") then
			child:Destroy()
		end
	end
end

local function addOption(
	parent: GuiObject,
	order: number,
	emblemId: string?,
	text: string,
	subtext: string,
	color: Color3,
	accentColor: Color3,
	enabled: boolean,
	onClick: () -> ()
)
	local button = UI.button({
		LayoutOrder = order,
		Text = "",
		BackgroundColor3 = color,
		AutoButtonColor = enabled,
		Parent = parent,
	})
	UI.stroke(button, accentColor, if enabled then 1.6 else 1, if enabled then 0.2 else 0.68)
	local textLeft = 8
	if type(emblemId) == "string" and emblemId ~= "" then
		textLeft = 38
		UI.apply(Instance.new("ImageLabel"), {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			BackgroundTransparency = 1,
			Image = emblemId,
			ImageTransparency = if enabled then 0 else 0.45,
			ScaleType = Enum.ScaleType.Fit,
			Parent = button,
		})
	end
	UI.label({
		Position = UDim2.fromOffset(textLeft, 5),
		Size = UDim2.new(1, -(textLeft + 6), 0, 20),
		Text = text,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = if enabled then Colors.Text else Colors.TextDim,
		Parent = button,
	})
	UI.label({
		Position = UDim2.fromOffset(textLeft, 26),
		Size = UDim2.new(1, -(textLeft + 6), 0, 18),
		Text = subtext,
		TextSize = 10,
		Font = UI.FontMono,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = if enabled then accentColor else Colors.TextDim,
		Parent = button,
	})
	if enabled then
		button.Activated:Connect(function()
			Sfx.play("UI_Click")
			onClick()
		end)
	end
end

local function render(payload: Payload)
	local phase = tostring(payload.Phase)
	local isKiller = payload.Role == "Killer"
	local pool = payload.Pool or {}
	local picks: { [string]: string } = payload.SurvivorPicks or {}
	local bannedStylesList: { string } = payload.BannedStyles or {}
	local maxStyleBans = tonumber(payload.MaxStyleBans) or 2
	local bannedKiller: string? = payload.BannedKiller
	local killerPick: string? = payload.KillerPick
	local myVote: string? = payload.MyVote
	local voteCounts: { [string]: number } = payload.VoteCounts or {}
	local myPick = picks[tostring(player.UserId)]

	local bannedSet: { [string]: boolean } = {}
	for _, sid in bannedStylesList do
		bannedSet[sid] = true
	end
	local ownedSet: { [string]: boolean } = {}
	for _, sid in (pool.OwnedStyles or {}) :: { string } do
		ownedSet[sid] = true
	end

	titleLabel.Text = `RANKED STYLE DRAFT - {string.upper(phase)}`
	if phase == "Ban" then
		infoLabel.Text = if isKiller
			then `Ban up to {maxStyleBans} Survivor Styles ({#bannedStylesList}/{maxStyleBans} selected). Hidden until Ban ends.`
			else "Vote to ban 1 Killer. You will pick from your owned non-banned Styles next."
	elseif phase == "Pick" then
		infoLabel.Text = if isKiller
			then "Pick your Killer (blind pick, hidden until Reveal)."
			else "Pick any of your owned non-banned Styles (starter Styles always unlocked)."
	else
		infoLabel.Text = "Final Ranked Style Lineup."
	end

	local event = payload.Event
	if type(event) == "table" then
		local triggerAt = tonumber(event.TriggerAtSeconds) or 0
		eventLabel.Text =
			`Match event: {tostring(event.DisplayName or event.EventId)} at {UI.formatTime(GameConfigs.Match.TimeLimitSeconds - triggerAt)}`
	else
		eventLabel.Text = ""
	end

	local pickedByStyle: { [string]: { string } } = {}
	for userIdText, styleId in picks do
		local owner = Players:GetPlayerByUserId(tonumber(userIdText) or 0)
		local list = pickedByStyle[styleId]
		if list == nil then
			list = {}
			pickedByStyle[styleId] = list
		end
		table.insert(list, if owner then owner.DisplayName else userIdText)
	end

	-- During Pick phase, show Survivors their own Owned Styles first for effortless selection!
	local displayStyles: { string } = if not isKiller and phase == "Pick"
		then (pool.OwnedStyles or {}) :: { string }
		else (pool.Styles or {}) :: { string }

	clearGrid(styleScroll)
	for index, styleId in displayStyles do
		local sDef = GameConfigs.Styles[styleId]
		if sDef == nil then
			continue
		end
		local banned = bannedSet[styleId] == true
		local owned = isKiller or ownedSet[styleId] == true
		local pickers = pickedByStyle[styleId]
		local enabled = false
		local action = ""
		if phase == "Ban" and isKiller then
			enabled, action = true, "Ban"
		elseif phase == "Pick" and not isKiller then
			enabled, action = not banned and owned, "Pick"
		end

		local color = Colors.PanelLight
		if banned then
			color = Color3.fromRGB(96, 26, 34)
		elseif styleId == myPick then
			color = Color3.fromRGB(36, 92, 168)
		elseif pickers ~= nil and #pickers > 0 then
			color = Color3.fromRGB(32, 54, 84)
		elseif not owned then
			color = Color3.fromRGB(24, 26, 34)
		end

		local rarityCol = RARITY_COLORS[sDef.Rarity] or Colors.Survivor
		local accent = if banned then Colors.Bad else rarityCol
		local subtext = if banned
			then "BANNED"
			elseif pickers ~= nil and #pickers > 0 then `PICKED: {table.concat(pickers, ", ")}`
			elseif not owned then `{sDef.Rarity} • LOCKED`
			else `{sDef.Rarity} • {sDef.Hero}`

		addOption(styleScroll, index, GameConfigs.Emblems[sDef.Hero], sDef.DisplayName, subtext, color, accent, enabled, function()
			Remotes.Events.DraftAction:FireServer(action, styleId)
		end)
	end

	clearGrid(killerGrid)
	for index, killerId in (pool.Killers or {}) :: { string } do
		local banned = killerId == bannedKiller
		local enabled = false
		local action = ""
		if phase == "Ban" and not isKiller then
			enabled, action = true, "Ban"
		elseif phase == "Pick" and isKiller then
			enabled, action = not banned, "Pick"
		end
		local color = Colors.PanelLight
		if banned then
			color = Color3.fromRGB(96, 26, 34)
		elseif killerId == killerPick then
			color = Color3.fromRGB(145, 28, 42)
		elseif killerId == myVote then
			color = Color3.fromRGB(115, 62, 28)
		end
		local kCfg = GameConfigs.Killers[killerId]
		local arch = if kCfg then `{kCfg.PrimaryClass}/{kCfg.SecondaryClass}` else ""
		local subtext = arch
		if banned then
			subtext = "BANNED"
		elseif killerId == killerPick then
			subtext = "PICKED"
		elseif not isKiller and phase == "Ban" then
			subtext = `{voteCounts[killerId] or 0} vote(s) • {arch}`
		end
		addOption(killerGrid, index, GameConfigs.Emblems[killerId], killerName(killerId), subtext, color, Colors.Killer, enabled, function()
			Remotes.Events.DraftAction:FireServer(action, killerId)
		end)
	end
end

local function updateResponsiveScale()
	local cam = workspace.CurrentCamera
	if cam == nil then
		return
	end
	local vp = cam.ViewportSize
	local sx = vp.X / 1080
	local sy = vp.Y / 620
	panelScale.Scale = math.clamp(math.min(sx, sy), 0.56, 1.0)
end

function DraftUIController.Start()
	if started then
		return
	end
	started = true

	gui = UI.screen("DraftGui", 30)
	panel = UI.glitchPanel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(960, 520),
		BackgroundColor3 = Colors.Background,
		BackgroundTransparency = 0.04,
		Visible = false,
		Parent = gui,
	}, Colors.Gold)
	CursorLock.Watch(panel)
	panelScale = Instance.new("UIScale")
	panelScale.Parent = panel
	updateResponsiveScale()

	titleLabel = UI.label({
		Position = UDim2.fromOffset(22, 14),
		Size = UDim2.new(1, -210, 0, 32),
		TextSize = 24,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = panel,
	})
	timerLabel = UI.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -22, 0, 12),
		Size = UDim2.fromOffset(170, 32),
		TextSize = 28,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = Colors.Gold,
		Parent = panel,
	})
	local _, tFill = UI.bar({
		Position = UDim2.fromOffset(22, 48),
		Size = UDim2.new(1, -44, 0, 6),
		Parent = panel,
	}, Colors.Gold)
	timerBarFill = tFill
	infoLabel = UI.label({
		Position = UDim2.fromOffset(22, 60),
		Size = UDim2.new(1, -44, 0, 20),
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = UI.FontRegular,
		Parent = panel,
	})
	eventLabel = UI.label({
		Position = UDim2.fromOffset(22, 82),
		Size = UDim2.new(1, -44, 0, 20),
		TextSize = 14,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.Gold,
		Parent = panel,
	})

	-- Left: Scrollable Survivor Styles Grid (all 26 styles in Ban / owned styles in Pick)
	UI.label({
		Position = UDim2.fromOffset(22, 114),
		Size = UDim2.fromOffset(580, 22),
		Text = "SURVIVOR STYLES (ALL RARITIES)",
		TextSize = 15,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.TextDim,
		Parent = panel,
	})
	styleScroll = UI.apply(Instance.new("ScrollingFrame"), {
		Position = UDim2.fromOffset(22, 140),
		Size = UDim2.fromOffset(596, 360),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = panel,
	})
	UI.apply(Instance.new("UIGridLayout"), {
		CellSize = UDim2.fromOffset(186, 50),
		CellPadding = UDim2.fromOffset(8, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = styleScroll,
	})

	-- Right: All 4 Killers Grid
	UI.label({
		Position = UDim2.fromOffset(634, 114),
		Size = UDim2.fromOffset(304, 22),
		Text = "KILLERS",
		TextSize = 15,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.TextDim,
		Parent = panel,
	})
	killerGrid = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(634, 140),
		Size = UDim2.fromOffset(304, 360),
		BackgroundTransparency = 1,
		Parent = panel,
	})
	UI.apply(Instance.new("UIGridLayout"), {
		CellSize = UDim2.fromOffset(296, 58),
		CellPadding = UDim2.fromOffset(8, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = killerGrid,
	})

	Remotes.Events.DraftStateChanged.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) ~= "table" then
			return
		end
		local tbl = payload :: Payload
		local phase = tostring(tbl.Phase)
		if phase ~= lastPhase then
			lastPhase = phase
			lastCountdownSec = -1
			Sfx.play("UI_OpenChannel", 0.85)
		end
		current = tbl
		panel.Visible = true
		updateResponsiveScale()
		render(tbl)
	end)

	Remotes.Events.MatchStateChanged.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) == "table" and (payload :: Payload).State ~= "Draft" then
			current = nil
			lastPhase = ""
			panel.Visible = false
		end
	end)

	player:GetAttributeChangedSignal("InMatch"):Connect(function()
		if player:GetAttribute("InMatch") ~= true then
			current = nil
			lastPhase = ""
			panel.Visible = false
		end
	end)

	RunService.RenderStepped:Connect(function()
		local payload = current
		if payload ~= nil then
			local endsAt = tonumber(payload.EndsAt) or 0
			local left = math.max(0, endsAt - workspace:GetServerTimeNow())
			local sec = math.ceil(left)
			timerLabel.Text = `{sec}s`
			if sec ~= lastCountdownSec then
				lastCountdownSec = sec
				if sec >= 1 and sec <= 5 then
					Sfx.play("QUEUE_Tick", 0.65)
				end
			end
			local phase = tostring(payload.Phase)
			local total = if phase == "Ban"
				then GameConfigs.Draft.BanSeconds
				elseif phase == "Pick" then GameConfigs.Draft.PickSeconds
				else GameConfigs.Draft.RevealSeconds
			timerBarFill.Size = UDim2.fromScale(math.clamp(if total > 0 then left / total else 0, 0, 1), 1)
		end
	end)
end

return DraftUIController
