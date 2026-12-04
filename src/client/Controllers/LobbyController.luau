--!strict
--[[
	LobbyController (client)
	Minimal lobby panel for testing: role, Casual/Ranked queue, queue status,
	profile summary and gacha spins. Hidden while the player is in a match.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)

type Role = GameConfigs.Role

local player = Players.LocalPlayer
local Colors = UI.Colors

local ERROR_TEXT: { [string]: string } = {
	LeaveQueueFirst = "Leave the queue first.",
	NotLobby = "Queues are only available in the lobby.",
	AlreadyQueued = "Already in a queue.",
	DataNotLoaded = "Your profile is still loading.",
	TooFast = "Slow down.",
	NoSpins = "No spins left.",
	NotLoaded = "Your profile is still loading.",
}

local LobbyController = {}

local started = false
local selectedRole: Role = "Survivor"
local panel: Frame
local roleButtons: { [Role]: TextButton } = {}
local statusLabel: TextLabel
local profileLabel: TextLabel
local spinLabel: TextLabel

local function refreshRoleButtons()
	for role, button in roleButtons do
		local active = role == selectedRole
		button.BackgroundColor3 = if not active
			then Colors.PanelLight
			elseif role == "Killer" then Colors.Killer
			else Colors.Survivor
	end
end

local function refreshProfile()
	local function attribute(name: string): string
		local value = player:GetAttribute(name)
		return if value == nil then "-" else tostring(value)
	end
	profileLabel.Text = table.concat({
		`Coins {attribute("Coins")}`,
		`Spins {attribute("NormalSpins")} / Lucky {attribute("LuckySpins")}`,
		`Mythic pity in {attribute("SpinsUntilMythicPity")}`,
		`Rank S {attribute("SurvivorRank")}  K {attribute("KillerRank")}`,
		`Style {attribute("EquippedStyle")}`,
	}, "\n")
end

local function onQueueStatus(status: { [string]: any })
	local state = tostring(status.State or "Idle")
	local text = state
	if state == "Queued" then
		text = `Queued: {tostring(status.Mode)} as {tostring(status.Role)}`
		local waited = tonumber(status.WaitSeconds)
		if waited ~= nil then
			text ..= ` ({math.floor(waited)}s)`
		end
		local killers, survivors = tonumber(status.QueuedKillers), tonumber(status.QueuedSurvivors)
		if killers ~= nil and survivors ~= nil then
			text ..= `\nIn queue: {killers} killer(s), {survivors} survivor(s)`
		end
	elseif state == "MatchFound" or state == "Teleporting" then
		text = "Match found!"
	end
	local errorCode = status.Error
	if type(errorCode) == "string" then
		text ..= `\n{ERROR_TEXT[errorCode] or errorCode}`
	end
	statusLabel.Text = text
end

local function spin(lucky: boolean)
	spinLabel.Text = "Spinning..."
	local ok, result = Remotes.Functions.RequestSpin:InvokeServer(lucky)
	if ok == true and type(result) == "table" then
		local spinResult = result :: { [string]: any }
		local extra = if spinResult.IsNew then "NEW!" else `duplicate, +{spinResult.RefundCoins} coins`
		local pity = if spinResult.WasPity then " (pity)" else ""
		spinLabel.Text = `{spinResult.Rarity}{pity}: {spinResult.StyleId} - {extra}`
	else
		spinLabel.Text = if type(result) == "string" then ERROR_TEXT[result] or result else "Spin failed"
	end
end

function LobbyController.Start()
	if started then
		return
	end
	started = true

	local gui = UI.screen("LobbyGui", 5)
	panel = UI.panel({
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(300, 410),
		Parent = gui,
	})
	UI.padding(panel, 12)
	UI.list(panel, 6)

	UI.label({ LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 26), Text = "CHOSEN.EXE", TextSize = 22, Parent = panel })

	local roleRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		Parent = panel,
	})
	UI.list(roleRow, 8, Enum.FillDirection.Horizontal)
	local roles: { Role } = { "Survivor", "Killer" }
	for index, role in roles do
		local button = UI.button({
			LayoutOrder = index,
			Size = UDim2.new(0.5, -4, 1, 0),
			Text = role,
			Parent = roleRow,
		})
		button.Activated:Connect(function()
			selectedRole = role
			refreshRoleButtons()
			Remotes.Events.SelectRole:FireServer(role)
		end)
		roleButtons[role] = button
	end
	refreshRoleButtons()

	local queueRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		Parent = panel,
	})
	UI.list(queueRow, 8, Enum.FillDirection.Horizontal)
	for index, mode in GameConfigs.Matchmaking.Modes do
		local button = UI.button({
			LayoutOrder = index,
			Size = UDim2.new(0.5, -4, 1, 0),
			Text = `Play {mode}`,
			BackgroundColor3 = Color3.fromRGB(45, 110, 70),
			Parent = queueRow,
		})
		button.Activated:Connect(function()
			Remotes.Events.SelectRole:FireServer(selectedRole)
			Remotes.Events.JoinQueue:FireServer(mode)
		end)
	end

	local leave = UI.button({
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 28),
		Text = "Leave queue",
		Parent = panel,
	})
	leave.Activated:Connect(function()
		Remotes.Events.LeaveQueue:FireServer()
	end)

	statusLabel = UI.label({
		LayoutOrder = 5,
		Size = UDim2.new(1, 0, 0, 44),
		Text = "Idle",
		TextSize = 15,
		TextWrapped = true,
		TextColor3 = Colors.TextDim,
		Parent = panel,
	})
	profileLabel = UI.label({
		LayoutOrder = 6,
		Size = UDim2.new(1, 0, 0, 100),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Font = UI.FontRegular,
		Parent = panel,
	})

	local spinRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 7,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Parent = panel,
	})
	UI.list(spinRow, 8, Enum.FillDirection.Horizontal)
	local normalSpin = UI.button({ LayoutOrder = 1, Size = UDim2.new(0.5, -4, 1, 0), Text = "Spin", Parent = spinRow })
	local luckySpin = UI.button({
		LayoutOrder = 2,
		Size = UDim2.new(0.5, -4, 1, 0),
		Text = "Lucky Spin",
		BackgroundColor3 = Color3.fromRGB(120, 90, 20),
		Parent = spinRow,
	})
	normalSpin.Activated:Connect(function()
		spin(false)
	end)
	luckySpin.Activated:Connect(function()
		spin(true)
	end)
	spinLabel = UI.label({
		LayoutOrder = 8,
		Size = UDim2.new(1, 0, 0, 40),
		TextSize = 14,
		TextWrapped = true,
		TextColor3 = Colors.Gold,
		Parent = panel,
	})

	Remotes.Events.QueueStatus.OnClientEvent:Connect(function(status: unknown)
		if type(status) == "table" then
			onQueueStatus(status :: { [string]: any })
		end
	end)

	local selected = player:GetAttribute("SelectedRole")
	if selected == "Killer" or selected == "Survivor" then
		selectedRole = selected
		refreshRoleButtons()
	end

	player.AttributeChanged:Connect(function(name: string)
		if name == "InMatch" then
			panel.Visible = player:GetAttribute("InMatch") ~= true
		else
			refreshProfile()
		end
	end)
	panel.Visible = player:GetAttribute("InMatch") ~= true
	refreshProfile()
end

return LobbyController
