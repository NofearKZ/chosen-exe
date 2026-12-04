--!strict
--[[
	DraftUIController (client, Ranked only)
	Renders DraftStateChanged payloads (already tailored by the server, so hidden
	information never reaches this client) and sends DraftAction(action, id).

	  Ban    Killer: ban 1 survivor hero.  Survivors: vote to ban 1 killer.
	  Pick   Survivors: unique heroes (taken/banned are disabled).  Killer: blind pick.
	  Reveal everything is shown for a few seconds.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)

type Payload = { [string]: any }

local player = Players.LocalPlayer
local Colors = UI.Colors

local DraftUIController = {}

local started = false
local current: Payload? = nil
local gui: ScreenGui
local panel: Frame
local titleLabel: TextLabel
local timerLabel: TextLabel
local timerBarFill: Frame
local infoLabel: TextLabel
local eventLabel: TextLabel
local heroGrid: Frame
local killerGrid: Frame

local CLASS_COLORS: { [string]: Color3 } = {
	Runner = Color3.fromRGB(55, 165, 255),
	Stunner = Color3.fromRGB(255, 165, 55),
	Scanner = Color3.fromRGB(45, 225, 130),
	Controller = Color3.fromRGB(70, 240, 235),
}

local function heroName(heroId: string): string
	local hero = GameConfigs.SurvivorHeroes[heroId]
	return if hero then hero.DisplayName else heroId
end

local function killerName(killerId: string): string
	local killer = GameConfigs.Killers[killerId]
	return if killer then killer.DisplayName else killerId
end

local function clearGrid(grid: Frame)
	for _, child in grid:GetChildren() do
		if child:IsA("GuiButton") then
			child:Destroy()
		end
	end
end

local function makeGrid(title: string, position: UDim2): Frame
	UI.label({
		Position = position - UDim2.fromOffset(0, 26),
		Size = UDim2.new(0.5, -24, 0, 24),
		Text = title,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.TextDim,
		Parent = panel,
	})
	local grid = UI.apply(Instance.new("Frame"), {
		Position = position,
		Size = UDim2.new(0.5, -24, 1, -190),
		BackgroundTransparency = 1,
		Parent = panel,
	})
	UI.apply(Instance.new("UIGridLayout"), {
		CellSize = UDim2.fromOffset(150, 54),
		CellPadding = UDim2.fromOffset(8, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	return grid
end

local function addOption(
	grid: Frame,
	order: number,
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
		Parent = grid,
	})
	UI.stroke(button, accentColor, if enabled then 1.5 else 1, if enabled then 0.25 else 0.7)
	UI.label({
		Position = UDim2.fromOffset(8, 6),
		Size = UDim2.new(1, -16, 0, 22),
		Text = text,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = if enabled then Colors.Text else Colors.TextDim,
		Parent = button,
	})
	UI.label({
		Position = UDim2.fromOffset(8, 29),
		Size = UDim2.new(1, -16, 0, 18),
		Text = subtext,
		TextSize = 12,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = if enabled then accentColor else Colors.TextDim,
		Parent = button,
	})
	if enabled then
		button.Activated:Connect(onClick)
	end
end

local function render(payload: Payload)
	local phase = tostring(payload.Phase)
	local isKiller = payload.Role == "Killer"
	local pool = payload.Pool or {}
	local picks: { [string]: string } = payload.SurvivorPicks or {}
	local bannedHero: string? = payload.BannedSurvivorHero
	local bannedKiller: string? = payload.BannedKiller
	local killerPick: string? = payload.KillerPick
	local myVote: string? = payload.MyVote
	local voteCounts: { [string]: number } = payload.VoteCounts or {}
	local myPick = picks[tostring(player.UserId)]

	titleLabel.Text = `RANKED DRAFT - {string.upper(phase)}`
	if phase == "Ban" then
		infoLabel.Text = if isKiller
			then "Ban one survivor hero (hidden from survivors until the ban ends)."
			else "Vote to ban one killer. Most votes wins; ties are random."
	elseif phase == "Pick" then
		infoLabel.Text = if isKiller
			then "Pick your killer. Survivors will not see it until the reveal."
			else "Pick a unique hero. Taken and banned heroes are locked."
	else
		infoLabel.Text = "Final lineup."
	end

	local event = payload.Event
	if type(event) == "table" then
		local triggerAt = tonumber(event.TriggerAtSeconds) or 0
		eventLabel.Text =
			`Match event: {tostring(event.DisplayName or event.EventId)} at {UI.formatTime(GameConfigs.Match.TimeLimitSeconds - triggerAt)} on the timer`
	else
		eventLabel.Text = ""
	end

	-- Who picked which hero.
	local pickedBy: { [string]: string } = {}
	for userIdText, heroId in picks do
		local owner = Players:GetPlayerByUserId(tonumber(userIdText) or 0)
		pickedBy[heroId] = if owner then owner.DisplayName else userIdText
	end

	clearGrid(heroGrid)
	for index, heroId in (pool.Survivors or {}) :: { string } do
		local banned = heroId == bannedHero
		local takenBy = pickedBy[heroId]
		local enabled = false
		local action = ""
		if phase == "Ban" and isKiller then
			enabled, action = true, "Ban"
		elseif phase == "Pick" and not isKiller then
			enabled, action = not banned and (takenBy == nil or heroId == myPick), "Pick"
		end
		local color = Colors.PanelLight
		if banned then
			color = Color3.fromRGB(90, 30, 35)
		elseif heroId == myPick then
			color = Color3.fromRGB(40, 90, 160)
		elseif takenBy ~= nil then
			color = Color3.fromRGB(35, 55, 80)
		end
		local hero = GameConfigs.SurvivorHeroes[heroId]
		local className = if hero then hero.Class else ""
		local accent = if banned then Colors.Bad else (CLASS_COLORS[className] or Colors.Survivor)
		local subtext = if banned then "BANNED" elseif takenBy then `PICKED: {takenBy}` else className
		addOption(heroGrid, index, heroName(heroId), subtext, color, accent, enabled, function()
			Remotes.Events.DraftAction:FireServer(action, heroId)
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
			color = Color3.fromRGB(90, 30, 35)
		elseif killerId == killerPick then
			color = Color3.fromRGB(140, 30, 40)
		elseif killerId == myVote then
			color = Color3.fromRGB(110, 60, 30)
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
		addOption(killerGrid, index, killerName(killerId), subtext, color, Colors.Killer, enabled, function()
			Remotes.Events.DraftAction:FireServer(action, killerId)
		end)
	end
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
		Size = UDim2.new(0.9, 0, 0.85, 0),
		BackgroundColor3 = Colors.Background,
		BackgroundTransparency = 0.04,
		Visible = false,
		Parent = gui,
	}, Colors.Gold)
	titleLabel = UI.label({
		Position = UDim2.fromOffset(24, 16),
		Size = UDim2.new(1, -220, 0, 36),
		TextSize = 28,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = panel,
	})
	timerLabel = UI.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, 14),
		Size = UDim2.fromOffset(180, 36),
		TextSize = 30,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = Colors.Gold,
		Parent = panel,
	})
	local _, tFill = UI.bar({
		Position = UDim2.fromOffset(24, 54),
		Size = UDim2.new(1, -48, 0, 6),
		Parent = panel,
	}, Colors.Gold)
	timerBarFill = tFill
	infoLabel = UI.label({
		Position = UDim2.fromOffset(24, 66),
		Size = UDim2.new(1, -48, 0, 22),
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = UI.FontRegular,
		Parent = panel,
	})
	eventLabel = UI.label({
		Position = UDim2.fromOffset(24, 90),
		Size = UDim2.new(1, -48, 0, 22),
		TextSize = 15,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.Gold,
		Parent = panel,
	})
	heroGrid = makeGrid("SURVIVOR HEROES", UDim2.fromOffset(24, 150))
	killerGrid = makeGrid("KILLERS", UDim2.new(0.5, 12, 0, 150))

	Remotes.Events.DraftStateChanged.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) ~= "table" then
			return
		end
		current = payload :: Payload
		panel.Visible = true
		render(payload :: Payload)
	end)

	Remotes.Events.MatchStateChanged.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) == "table" and (payload :: Payload).State ~= "Draft" then
			current = nil
			panel.Visible = false
		end
	end)

	player:GetAttributeChangedSignal("InMatch"):Connect(function()
		if player:GetAttribute("InMatch") ~= true then
			current = nil
			panel.Visible = false
		end
	end)

	RunService.RenderStepped:Connect(function()
		local payload = current
		if payload ~= nil then
			local endsAt = tonumber(payload.EndsAt) or 0
			local left = math.max(0, endsAt - workspace:GetServerTimeNow())
			timerLabel.Text = `{math.ceil(left)}s`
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
