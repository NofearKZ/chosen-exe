--!strict
--[[
	LobbyController (client)
	Full tabbed lobby hub UI (Play | Gacha | Wardrobe | Mastery).
	Also responds to Remotes.Events.OpenLobbyModal from 3D LobbyHub ProximityPrompts.
	Hidden automatically while player:GetAttribute("InMatch") == true.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)

type Role = GameConfigs.Role
type LobbyTab = GameConfigs.LobbyTab

local player = Players.LocalPlayer
local Colors = UI.Colors

local TABS: { LobbyTab } = { "Play", "Gacha", "Wardrobe", "Mastery" }

local RARITY_COLORS: { [string]: Color3 } = {
	Common = Color3.fromRGB(170, 180, 195),
	Rare = Color3.fromRGB(65, 185, 255),
	Epic = Color3.fromRGB(185, 80, 255),
	Legendary = Color3.fromRGB(255, 200, 50),
	Mythic = Color3.fromRGB(255, 60, 120),
}

local ERROR_TEXT: { [string]: string } = {
	LeaveQueueFirst = "Leave the queue first.",
	NotLobby = "Queues are only available in the lobby.",
	AlreadyQueued = "Already in a queue.",
	DataNotLoaded = "Your profile is still loading.",
	TooFast = "Slow down.",
	NoSpins = "No spins left.",
	NotEnoughCoins = "Not enough coins.",
	NotLoaded = "Your profile is still loading.",
	NotOwned = "You do not own this style.",
	InvalidSlot = "Invalid style slot.",
}

local LobbyController = {}

local started = false
local selectedRole: Role = "Survivor"
local activeTab: LobbyTab = "Play"
local panelExpanded = true

local gui: ScreenGui
local panel: Frame
local reopenButton: TextButton
local headerSummary: TextLabel
local tabButtons: { [LobbyTab]: TextButton } = {}
local tabPages: { [LobbyTab]: Frame } = {}

-- Play page
local roleButtons: { [Role]: TextButton } = {}
local statusLabel: TextLabel
local playProfileLabel: TextLabel

-- Gacha page
local gachaBalanceLabel: TextLabel
local pityFill: Frame
local pityLabel: TextLabel
local spinResultCard: Frame
local spinResultTitle: TextLabel
local spinResultSub: TextLabel

-- Wardrobe page
local slotButtons: { TextButton } = {}
local wardrobeInfoLabel: TextLabel
local styleScroll: ScrollingFrame

-- Mastery page
local masteryScroll: ScrollingFrame

local cachedProfile: { [string]: any }? = nil

local function attributeText(name: string, fallback: string?): string
	local value = player:GetAttribute(name)
	return if value == nil then (fallback or "-") else tostring(value)
end

local function styleDisplayName(styleId: string): string
	if styleId == "" then
		return "(Empty)"
	end
	local style = GameConfigs.Styles[styleId]
	return if style then style.DisplayName else styleId
end

local function refreshHeader()
	headerSummary.Text =
		`Coins: {attributeText("Coins", "0")}   |   Spins: {attributeText("NormalSpins", "0")} / Lucky: {attributeText("LuckySpins", "0")}`
end

local function refreshRoleButtons()
	for role, button in roleButtons do
		local active = role == selectedRole
		button.BackgroundColor3 = if not active
			then Colors.PanelLight
			elseif role == "Killer" then Colors.Killer
			else Colors.Survivor
	end
end

local function refreshPlayTab()
	local equipped = attributeText("EquippedStyle", "")
	playProfileLabel.Text = table.concat({
		`Survivor Rank: {attributeText("SurvivorRank", "D")} ({attributeText("SurvivorMMR", "500")} MMR)`,
		`Killer Rank: {attributeText("KillerRank", "D")} ({attributeText("KillerMMR", "500")} MMR)`,
		`Equipped Style: {styleDisplayName(equipped)}`,
	}, "\n")
end

local function refreshGachaTab()
	local normalSpins = tonumber(player:GetAttribute("NormalSpins")) or 0
	local luckySpins = tonumber(player:GetAttribute("LuckySpins")) or 0
	local coins = tonumber(player:GetAttribute("Coins")) or 0
	local pity = tonumber(player:GetAttribute("MythicPityCounter")) or 0
	local maxPity = GameConfigs.Gacha.MythicPity

	gachaBalanceLabel.Text = `Coins: {coins}  |  Normal: {normalSpins}  |  Lucky: {luckySpins}`
	pityFill.Size = UDim2.fromScale(math.clamp(pity / maxPity, 0, 1), 1)
	pityLabel.Text = `Mythic Pity: {pity} / {maxPity} ({maxPity - pity} left)`
end

local function refreshMasteryTab()
	for _, child in masteryScroll:GetChildren() do
		if child:IsA("Frame") or child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	local order = 0
	local function addSection(title: string, color: Color3, roleKey: "Survivor" | "Killer", classes: { string })
		order += 1
		UI.label({
			LayoutOrder = order,
			Size = UDim2.new(1, -8, 0, 22),
			Text = title,
			TextSize = 15,
			TextColor3 = color,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = masteryScroll,
		})
		for _, className in classes do
			order += 1
			local pts = tonumber(player:GetAttribute(`Mastery_{roleKey}_{className}`)) or 0
			local tierId = tostring(player:GetAttribute(`MasteryTier_{roleKey}_{className}`) or "I")
			local nextMin = GameConfigs.ClassMastery.Tiers[#GameConfigs.ClassMastery.Tiers].MinPoints
			for _, tier in GameConfigs.ClassMastery.Tiers do
				if pts < tier.MinPoints then
					nextMin = tier.MinPoints
					break
				end
			end

			local card = UI.panel({
				LayoutOrder = order,
				Size = UDim2.new(1, -8, 0, 44),
				BackgroundColor3 = Colors.PanelLight,
				Parent = masteryScroll,
			})
			UI.label({
				Position = UDim2.fromOffset(10, 4),
				Size = UDim2.new(1, -20, 0, 18),
				Text = `{className}  —  Tier {tierId} ({pts} / {nextMin})`,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = card,
			})
			local _, fill = UI.bar({
				Position = UDim2.fromOffset(10, 26),
				Size = UDim2.new(1, -20, 0, 10),
				Parent = card,
			}, color)
			fill.Size = UDim2.fromScale(math.clamp(if nextMin > 0 then pts / nextMin else 1, 0, 1), 1)
		end
	end

	addSection("SURVIVOR MASTERY", Colors.Survivor, "Survivor", GameConfigs.SurvivorClasses)
	addSection("KILLER MASTERY", Colors.Killer, "Killer", GameConfigs.KillerClasses)
end

local function refreshSlotButtons()
	local activeSlot = tonumber(player:GetAttribute("ActiveStyleSlot")) or 1
	for index, button in slotButtons do
		local slotStyle = tostring(player:GetAttribute(`StyleSlot{index}`) or "")
		local isSelected = index == activeSlot
		button.BackgroundColor3 = if isSelected then Colors.Survivor else Colors.PanelLight
		button.Text = `Slot {index}: {styleDisplayName(slotStyle)}`
	end
end

local function rebuildWardrobeList()
	for _, child in styleScroll:GetChildren() do
		if child:IsA("Frame") or child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	local profile = cachedProfile
	local owned: { [string]: boolean } = if profile and type(profile.OwnedStyles) == "table"
		then profile.OwnedStyles
		else {}

	local activeSlot = tonumber(player:GetAttribute("ActiveStyleSlot")) or 1
	local equippedInActive = tostring(player:GetAttribute(`StyleSlot{activeSlot}`) or "")

	local ownedIds: { string } = {}
	for styleId, hasStyle in owned do
		if hasStyle == true and GameConfigs.Styles[styleId] ~= nil then
			table.insert(ownedIds, styleId)
		end
	end

	local rarityRank: { [string]: number } = {
		Mythic = 5,
		Legendary = 4,
		Epic = 3,
		Rare = 2,
		Common = 1,
	}
	table.sort(ownedIds, function(a: string, b: string): boolean
		local sa, sb = GameConfigs.Styles[a], GameConfigs.Styles[b]
		local ra, rb = rarityRank[sa.Rarity] or 0, rarityRank[sb.Rarity] or 0
		if ra ~= rb then
			return ra > rb
		end
		return sa.DisplayName < sb.DisplayName
	end)

	if #ownedIds == 0 then
		UI.label({
			Size = UDim2.new(1, -8, 0, 30),
			Text = "Loading owned styles...",
			TextSize = 14,
			TextColor3 = Colors.TextDim,
			Parent = styleScroll,
		})
		return
	end

	for order, styleId in ownedIds do
		local style = GameConfigs.Styles[styleId]
		local rarityColor = RARITY_COLORS[style.Rarity] or Colors.Text
		local isEquipped = styleId == equippedInActive

		local card = UI.panel({
			LayoutOrder = order,
			Size = UDim2.new(1, -8, 0, 50),
			BackgroundColor3 = Colors.PanelLight,
			Parent = styleScroll,
		})
		UI.stroke(card, if isEquipped then Colors.Good else rarityColor, if isEquipped then 2 else 1)

		UI.label({
			Position = UDim2.fromOffset(10, 5),
			Size = UDim2.new(1, -96, 0, 20),
			Text = style.DisplayName,
			TextSize = 15,
			TextColor3 = rarityColor,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		UI.label({
			Position = UDim2.fromOffset(10, 26),
			Size = UDim2.new(1, -96, 0, 18),
			Text = `{style.Rarity}  •  {style.Class} ({style.Hero})`,
			TextSize = 12,
			TextColor3 = Colors.TextDim,
			Font = UI.FontRegular,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})

		local btn = UI.button({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(76, 32),
			Text = if isEquipped then "ACTIVE" else "EQUIP",
			TextSize = 13,
			BackgroundColor3 = if isEquipped then Color3.fromRGB(40, 120, 70) else Colors.Panel,
			Parent = card,
		})
		btn.Activated:Connect(function()
			local slot = tonumber(player:GetAttribute("ActiveStyleSlot")) or 1
			local ok, err = Remotes.Functions.EquipStyle:InvokeServer(slot, styleId)
			if ok == true then
				wardrobeInfoLabel.Text = `Equipped {style.DisplayName} in Slot {slot}`
				wardrobeInfoLabel.TextColor3 = Colors.Good
				refreshSlotButtons()
				rebuildWardrobeList()
			else
				wardrobeInfoLabel.Text = ERROR_TEXT[tostring(err)] or tostring(err or "Failed")
				wardrobeInfoLabel.TextColor3 = Colors.Bad
			end
		end)
	end
end

local function fetchProfileAsync()
	task.spawn(function()
		local ok, snapshot = pcall(function()
			return Remotes.Functions.GetProfile:InvokeServer()
		end)
		if ok and type(snapshot) == "table" then
			cachedProfile = snapshot :: { [string]: any }
			refreshSlotButtons()
			rebuildWardrobeList()
		end
	end)
end

local function selectTab(tab: LobbyTab)
	activeTab = tab
	for _, name in TABS do
		local page = tabPages[name]
		local btn = tabButtons[name]
		if page ~= nil then
			page.Visible = name == tab
		end
		if btn ~= nil then
			btn.BackgroundColor3 = if name == tab then Colors.Survivor else Colors.PanelLight
		end
	end
	if tab == "Wardrobe" then
		fetchProfileAsync()
		refreshSlotButtons()
	elseif tab == "Mastery" then
		refreshMasteryTab()
	elseif tab == "Gacha" then
		refreshGachaTab()
	else
		refreshPlayTab()
	end
end

local function setVisibleInLobby()
	local inMatch = player:GetAttribute("InMatch") == true
	panel.Visible = not inMatch and panelExpanded
	reopenButton.Visible = not inMatch and not panelExpanded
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
		text = "Match found! Preparing arena..."
	end
	local errorCode = status.Error
	if type(errorCode) == "string" then
		text ..= `\n{ERROR_TEXT[errorCode] or errorCode}`
	end
	statusLabel.Text = text
end

local function doSpin(lucky: boolean)
	spinResultTitle.Text = "ROLLING..."
	spinResultTitle.TextColor3 = Colors.Gold
	spinResultSub.Text = ""
	local ok, result = Remotes.Functions.RequestSpin:InvokeServer(lucky)
	if ok == true and type(result) == "table" then
		local spinResult = result :: { [string]: any }
		local rarity = tostring(spinResult.Rarity)
		local styleId = tostring(spinResult.StyleId)
		local color = RARITY_COLORS[rarity] or Colors.Gold
		local pityTag = if spinResult.WasPity then " [MYTHIC PITY!]" else ""
		spinResultTitle.Text = `{string.upper(rarity)}{pityTag}: {styleDisplayName(styleId)}`
		spinResultTitle.TextColor3 = color
		spinResultSub.Text = if spinResult.IsNew
			then "NEW STYLE UNLOCKED! Check Wardrobe to equip."
			else `Duplicate — refunded +{tostring(spinResult.RefundCoins)} Coins`
		UI.stroke(spinResultCard, color, 2)
		fetchProfileAsync()
	else
		spinResultTitle.Text = "SPIN FAILED"
		spinResultTitle.TextColor3 = Colors.Bad
		spinResultSub.Text = if type(result) == "string" then ERROR_TEXT[result] or result else "Try again"
	end
	refreshHeader()
	refreshGachaTab()
end

local function doBuySpin(lucky: boolean)
	local ok, result = Remotes.Functions.BuySpin:InvokeServer(lucky)
	if ok == true then
		spinResultTitle.Text = if lucky then "PURCHASED 1 LUCKY SPIN" else "PURCHASED 1 NORMAL SPIN"
		spinResultTitle.TextColor3 = Colors.Good
		spinResultSub.Text = "Ready to roll!"
	else
		spinResultTitle.Text = "PURCHASE FAILED"
		spinResultTitle.TextColor3 = Colors.Bad
		spinResultSub.Text = if type(result) == "string" then ERROR_TEXT[result] or result else "Insufficient coins"
	end
	refreshHeader()
	refreshGachaTab()
end

function LobbyController.Start()
	if started then
		return
	end
	started = true

	gui = UI.screen("LobbyGui", 5)

	reopenButton = UI.button({
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(150, 38),
		Text = "OPEN MENU",
		BackgroundColor3 = Colors.Survivor,
		Visible = false,
		Parent = gui,
	})
	reopenButton.Activated:Connect(function()
		panelExpanded = true
		setVisibleInLobby()
	end)

	panel = UI.panel({
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(370, 470),
		Parent = gui,
	})
	UI.stroke(panel, Color3.fromRGB(0, 200, 180), 1.5)
	UI.padding(panel, 10)

	-- Title & minimize button
	local titleBar = UI.apply(Instance.new("Frame"), {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		Parent = panel,
	})
	UI.label({
		Size = UDim2.new(1, -34, 1, 0),
		Text = "CHOSEN.EXE // HUB",
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.Chosen,
		Parent = titleBar,
	})
	local closeBtn = UI.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(28, 26),
		Text = "—",
		TextSize = 16,
		Parent = titleBar,
	})
	closeBtn.Activated:Connect(function()
		panelExpanded = false
		setVisibleInLobby()
	end)

	headerSummary = UI.label({
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, 18),
		TextSize = 13,
		TextColor3 = Colors.Gold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = UI.FontRegular,
		Parent = panel,
	})

	-- Tab bar
	local tabBar = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 52),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Parent = panel,
	})
	UI.list(tabBar, 6, Enum.FillDirection.Horizontal)
	for index, tabName in TABS do
		local btn = UI.button({
			LayoutOrder = index,
			Size = UDim2.new(0.25, -5, 1, 0),
			Text = tabName,
			TextSize = 13,
			Parent = tabBar,
		})
		btn.Activated:Connect(function()
			selectTab(tabName)
		end)
		tabButtons[tabName] = btn
	end

	-- Content container
	local content = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 90),
		Size = UDim2.new(1, 0, 1, -90),
		BackgroundTransparency = 1,
		Parent = panel,
	})

	local function makePage(name: LobbyTab): Frame
		local page = UI.apply(Instance.new("Frame"), {
			Name = name,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = content,
		})
		tabPages[name] = page
		return page
	end

	----------------------------------------------------------------------------
	-- PLAY PAGE
	----------------------------------------------------------------------------
	local playPage = makePage("Play")
	UI.list(playPage, 8)

	local roleRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		Parent = playPage,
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
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		Parent = playPage,
	})
	UI.list(queueRow, 8, Enum.FillDirection.Horizontal)
	for index, mode in GameConfigs.Matchmaking.Modes do
		local button = UI.button({
			LayoutOrder = index,
			Size = UDim2.new(0.5, -4, 1, 0),
			Text = `Play {mode}`,
			BackgroundColor3 = if mode == "Ranked" then Color3.fromRGB(145, 70, 30) else Color3.fromRGB(45, 120, 75),
			Parent = queueRow,
		})
		button.Activated:Connect(function()
			Remotes.Events.SelectRole:FireServer(selectedRole)
			Remotes.Events.JoinQueue:FireServer(mode)
		end)
	end

	local leave = UI.button({
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 30),
		Text = "Leave Queue",
		Parent = playPage,
	})
	leave.Activated:Connect(function()
		Remotes.Events.LeaveQueue:FireServer()
	end)

	statusLabel = UI.label({
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 54),
		Text = "Idle — select role & join a queue.",
		TextSize = 14,
		TextWrapped = true,
		TextColor3 = Colors.TextDim,
		Parent = playPage,
	})

	playProfileLabel = UI.label({
		LayoutOrder = 5,
		Size = UDim2.new(1, 0, 0, 84),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Font = UI.FontRegular,
		Parent = playPage,
	})

	UI.label({
		LayoutOrder = 6,
		Size = UDim2.new(1, 0, 0, 72),
		Text = "Controls: [Shift] Sprint  •  [Space] Vault / QTE\n[E] Altar / Rescue  •  [F] Class Skill  •  [G] Ping\nKiller: [LMB] Attack  •  [Q] / [R] Abilities",
		TextSize = 12,
		TextWrapped = true,
		TextColor3 = Colors.TextDim,
		Font = UI.FontRegular,
		Parent = playPage,
	})

	----------------------------------------------------------------------------
	-- GACHA PAGE
	----------------------------------------------------------------------------
	local gachaPage = makePage("Gacha")
	UI.list(gachaPage, 8)

	gachaBalanceLabel = UI.label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 22),
		TextSize = 14,
		TextColor3 = Colors.Gold,
		Parent = gachaPage,
	})

	local pityContainer = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		Parent = gachaPage,
	})
	local _, pFill = UI.bar({ Size = UDim2.new(1, 0, 0, 12), Parent = pityContainer }, RARITY_COLORS.Mythic)
	pityFill = pFill
	pityLabel = UI.label({
		Position = UDim2.fromOffset(0, 14),
		Size = UDim2.new(1, 0, 0, 18),
		TextSize = 12,
		TextColor3 = Colors.TextDim,
		Parent = pityContainer,
	})

	local spinRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		Parent = gachaPage,
	})
	UI.list(spinRow, 8, Enum.FillDirection.Horizontal)
	local normalSpinBtn = UI.button({
		LayoutOrder = 1,
		Size = UDim2.new(0.5, -4, 1, 0),
		Text = "Normal Spin",
		BackgroundColor3 = Color3.fromRGB(50, 95, 165),
		Parent = spinRow,
	})
	local luckySpinBtn = UI.button({
		LayoutOrder = 2,
		Size = UDim2.new(0.5, -4, 1, 0),
		Text = "Lucky Spin (No Common)",
		TextSize = 13,
		BackgroundColor3 = Color3.fromRGB(160, 110, 20),
		Parent = spinRow,
	})
	normalSpinBtn.Activated:Connect(function()
		doSpin(false)
	end)
	luckySpinBtn.Activated:Connect(function()
		doSpin(true)
	end)

	local buyRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		Parent = gachaPage,
	})
	UI.list(buyRow, 8, Enum.FillDirection.Horizontal)
	local buyNormalBtn = UI.button({
		LayoutOrder = 1,
		Size = UDim2.new(0.5, -4, 1, 0),
		Text = `Buy Spin ({GameConfigs.Economy.NormalSpinCostCoins}c)`,
		TextSize = 13,
		Parent = buyRow,
	})
	local buyLuckyBtn = UI.button({
		LayoutOrder = 2,
		Size = UDim2.new(0.5, -4, 1, 0),
		Text = `Buy Lucky ({GameConfigs.Economy.LuckySpinCostCoins}c)`,
		TextSize = 13,
		Parent = buyRow,
	})
	buyNormalBtn.Activated:Connect(function()
		doBuySpin(false)
	end)
	buyLuckyBtn.Activated:Connect(function()
		doBuySpin(true)
	end)

	spinResultCard = UI.panel({
		LayoutOrder = 5,
		Size = UDim2.new(1, 0, 0, 96),
		BackgroundColor3 = Colors.Background,
		Parent = gachaPage,
	})
	UI.padding(spinResultCard, 10)
	spinResultTitle = UI.label({
		Size = UDim2.new(1, 0, 0, 28),
		Text = "READY TO SPIN",
		TextSize = 17,
		TextColor3 = Colors.Text,
		Parent = spinResultCard,
	})
	spinResultSub = UI.label({
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 0, 44),
		Text = "Rates: Common 60% • Rare 25% • Epic 11% • Leg 3.5% • Mythic 0.5%",
		TextSize = 12,
		TextWrapped = true,
		TextColor3 = Colors.TextDim,
		Font = UI.FontRegular,
		Parent = spinResultCard,
	})

	----------------------------------------------------------------------------
	-- WARDROBE PAGE
	----------------------------------------------------------------------------
	local wardrobePage = makePage("Wardrobe")

	local slotRow = UI.apply(Instance.new("Frame"), {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		Parent = wardrobePage,
	})
	UI.list(slotRow, 6, Enum.FillDirection.Horizontal)
	for slot = 1, GameConfigs.Data.StyleSlotCount do
		local slotBtn = UI.button({
			LayoutOrder = slot,
			Size = UDim2.new(1 / GameConfigs.Data.StyleSlotCount, -4, 1, 0),
			Text = `Slot {slot}`,
			TextSize = 11,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = slotRow,
		})
		slotBtn.Activated:Connect(function()
			local ok, err = Remotes.Functions.SetActiveStyleSlot:InvokeServer(slot)
			if ok == true then
				wardrobeInfoLabel.Text = `Selected Style Slot {slot}`
				wardrobeInfoLabel.TextColor3 = Colors.Text
				refreshSlotButtons()
				rebuildWardrobeList()
			else
				wardrobeInfoLabel.Text = ERROR_TEXT[tostring(err)] or tostring(err or "Failed")
				wardrobeInfoLabel.TextColor3 = Colors.Bad
			end
		end)
		table.insert(slotButtons, slotBtn)
	end

	wardrobeInfoLabel = UI.label({
		Position = UDim2.fromOffset(0, 36),
		Size = UDim2.new(1, 0, 0, 20),
		Text = "Select a slot above, then equip any owned style below.",
		TextSize = 12,
		TextColor3 = Colors.TextDim,
		Parent = wardrobePage,
	})

	styleScroll = UI.apply(Instance.new("ScrollingFrame"), {
		Position = UDim2.fromOffset(0, 60),
		Size = UDim2.new(1, 0, 1, -60),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 5,
		Parent = wardrobePage,
	})
	UI.list(styleScroll, 6)

	----------------------------------------------------------------------------
	-- MASTERY PAGE
	----------------------------------------------------------------------------
	local masteryPage = makePage("Mastery")
	masteryScroll = UI.apply(Instance.new("ScrollingFrame"), {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 5,
		Parent = masteryPage,
	})
	UI.list(masteryScroll, 6)

	----------------------------------------------------------------------------
	-- Remotes & Attributes
	----------------------------------------------------------------------------
	Remotes.Events.QueueStatus.OnClientEvent:Connect(function(status: unknown)
		if type(status) == "table" then
			onQueueStatus(status :: { [string]: any })
		end
	end)

	Remotes.Events.OpenLobbyModal.OnClientEvent:Connect(function(tab: unknown)
		if tab == "Play" or tab == "Gacha" or tab == "Wardrobe" or tab == "Mastery" then
			panelExpanded = true
			setVisibleInLobby()
			selectTab(tab :: LobbyTab)
		end
	end)

	local selected = player:GetAttribute("SelectedRole")
	if selected == "Killer" or selected == "Survivor" then
		selectedRole = selected
		refreshRoleButtons()
	end

	player.AttributeChanged:Connect(function(name: string)
		if name == "InMatch" then
			setVisibleInLobby()
			return
		end
		refreshHeader()
		refreshPlayTab()
		refreshGachaTab()
		if activeTab == "Wardrobe" then
			refreshSlotButtons()
		elseif activeTab == "Mastery" then
			refreshMasteryTab()
		end
	end)

	setVisibleInLobby()
	refreshHeader()
	selectTab("Play")
	fetchProfileAsync()
end

return LobbyController
