--!strict
--[[
	LobbyController (client)
	Glitch-Retro Hub UI:
	  - Compact bottom Dock Bar (Play | Gacha | Wardrobe | Mastery) + top-right currency strip,
	    keeping the 3D Lobby Hub unobstructed.
	  - Centered animated modal triggered by the Dock or 3D LobbyHub ProximityPrompts.
	  - Gacha Roulette reveal animation with rarity flash & Mythic Pity meter.
	  - Wardrobe with live rotating 3D ViewportFrame preview (using ReplicatedStorage.StylePreviews).
	  - Mastery overview across Survivor & Killer archetypes.
	Hidden automatically while player:GetAttribute("InMatch") == true.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)

type Role = GameConfigs.Role
type LobbyTab = GameConfigs.LobbyTab

local player = Players.LocalPlayer
local Colors = UI.Colors
local RarityColors = UI.RarityColors

local TABS: { { Id: LobbyTab, Label: string, Accent: Color3 } } = {
	{ Id = "Play", Label = "PLAY", Accent = Colors.AccentCyan },
	{ Id = "Gacha", Label = "GACHA", Accent = Colors.Gold },
	{ Id = "Wardrobe", Label = "WARDROBE", Accent = Color3.fromRGB(180, 90, 255) },
	{ Id = "Mastery", Label = "MASTERY", Accent = Colors.Emerald },
	{ Id = "Quests", Label = "QUESTS", Accent = Color3.fromRGB(255, 140, 55) },
}

local ERROR_TEXT: { [string]: string } = {
	LeaveQueueFirst = "Leave the queue first.",
	NotLobby = "Queues are only available in the lobby.",
	AlreadyQueued = "Already in a queue.",
	DataNotLoaded = "Profile still loading...",
	TooFast = "Slow down.",
	NoSpins = "No spins left.",
	NotEnoughCoins = "Not enough coins.",
	NotLoaded = "Profile still loading...",
	NotOwned = "You do not own this style.",
	InvalidSlot = "Invalid style slot.",
}

local LobbyController = {}

local started = false
local selectedRole: Role = "Survivor"
local activeTab: LobbyTab? = nil
local selectedPreviewStyle: string = "Speedster_Default"
local spinning = false
local cachedProfile: { [string]: any }? = nil
local cachedDailyQuests: { [string]: any }? = nil

-- Root UI
local gui: ScreenGui
local dockFrame: Frame
local topStrip: Frame
local topCoinsLabel: TextLabel
local topSpinsLabel: TextLabel
local queueBanner: TextLabel
local modalFrame: Frame
local modalTitle: TextLabel
local modalStroke: UIStroke
local dockButtons: { [LobbyTab]: TextButton } = {}
local tabPages: { [LobbyTab]: Frame } = {}

-- Play page
local roleButtons: { [Role]: TextButton } = {}
local statusLabel: TextLabel
local playStatsLabel: TextLabel

-- Gacha page
local gachaBalanceLabel: TextLabel
local pityFill: Frame
local pityLabel: TextLabel
local rouletteBox: Frame
local rouletteStroke: UIStroke
local rouletteTitle: TextLabel
local rouletteSub: TextLabel

-- Wardrobe page
local slotButtons: { TextButton } = {}
local wardrobeInfoLabel: TextLabel
local styleScroll: ScrollingFrame
local previewViewport: ViewportFrame
local previewWorld: WorldModel
local previewRig: Model? = nil
local previewNameLabel: TextLabel
local previewMetaLabel: TextLabel
local previewDescLabel: TextLabel
local previewEquipBtn: TextButton
local previewAngle = 0

-- Mastery page
local masteryScroll: ScrollingFrame

-- Quests page
local questsScroll: ScrollingFrame
local questsHeaderLabel: TextLabel

-- Lookup map for DailyQuest definitions
local questDefById: { [string]: GameConfigs.DailyQuestDef } = {}
for _, def in GameConfigs.DailyQuests.Pool do
	questDefById[def.Id] = def
end

-- Cached list of all style IDs for roulette animation
local allStyleIds: { string } = {}
for id in GameConfigs.Styles do
	table.insert(allStyleIds, id)
end
table.sort(allStyleIds)

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

local function attrText(name: string, fallback: string): string
	local v = player:GetAttribute(name)
	return if v == nil then fallback else tostring(v)
end

local function styleName(styleId: string): string
	if styleId == "" then
		return "(Empty)"
	end
	local s = GameConfigs.Styles[styleId]
	return if s then s.DisplayName else styleId
end

local function refreshTopStrip()
	topCoinsLabel.Text = `◈  COINS  {attrText("Coins", "0")}`
	topSpinsLabel.Text = `★  SPINS  {attrText("NormalSpins", "0")}   •   LUCKY  {attrText("LuckySpins", "0")}`
end

local function refreshRoleButtons()
	for role, btn in roleButtons do
		local active = role == selectedRole
		btn.BackgroundColor3 = if not active
			then Colors.PanelLight
			elseif role == "Killer" then Colors.Killer
			else Colors.Survivor
	end
end

local function refreshPlayPage()
	local eq = attrText("EquippedStyle", "")
	playStatsLabel.Text = table.concat({
		`SURVIVOR RANK:  {attrText("SurvivorRank", "D")}  ({attrText("SurvivorMMR", "500")} MMR)`,
		`KILLER RANK:    {attrText("KillerRank", "D")}  ({attrText("KillerMMR", "500")} MMR)`,
		`ACTIVE STYLE:   {styleName(eq)}`,
	}, "\n")
end

local function refreshGachaPage()
	local coins = tonumber(player:GetAttribute("Coins")) or 0
	local nSpins = tonumber(player:GetAttribute("NormalSpins")) or 0
	local lSpins = tonumber(player:GetAttribute("LuckySpins")) or 0
	local pity = tonumber(player:GetAttribute("MythicPityCounter")) or 0
	local maxPity = GameConfigs.Gacha.MythicPity

	gachaBalanceLabel.Text = `Coins: {coins}   |   Normal Spins: {nSpins}   |   Lucky Spins: {lSpins}`
	pityFill.Size = UDim2.fromScale(math.clamp(pity / maxPity, 0, 1), 1)
	pityLabel.Text = `MYTHIC PITY  {pity} / {maxPity}   ({maxPity - pity} until guaranteed Mythic)`
end

--------------------------------------------------------------------------------
-- 3D Wardrobe ViewportFrame Preview
--------------------------------------------------------------------------------

local function buildPreviewRig(): Model
	local rig = Instance.new("Model")
	rig.Name = "PreviewMannequin"

	local function part(name: string, size: Vector3, cf: CFrame, col: Color3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = cf
		p.Color = col
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = rig
		return p
	end

	local torsoCol = Color3.fromRGB(42, 48, 66)
	local limbCol = Color3.fromRGB(62, 72, 96)
	local root = part("HumanoidRootPart", Vector3.new(2, 2, 1), CFrame.new(0, 3, 0), torsoCol)
	root.Transparency = 1
	local head = part("Head", Vector3.new(1.2, 1.2, 1.2), CFrame.new(0, 4.6, 0), limbCol)
	local torso = part("UpperTorso", Vector3.new(2, 2, 1), CFrame.new(0, 3, 0), torsoCol)
	local rArm = part("RightHand", Vector3.new(0.95, 2, 0.95), CFrame.new(1.5, 3, 0), limbCol)
	part("LeftHand", Vector3.new(0.95, 2, 0.95), CFrame.new(-1.5, 3, 0), limbCol)
	local rLeg = part("RightFoot", Vector3.new(0.95, 2, 0.95), CFrame.new(0.5, 1, 0), torsoCol)
	part("LeftFoot", Vector3.new(0.95, 2, 0.95), CFrame.new(-0.5, 1, 0), torsoCol)

	local function att(parent: BasePart, name: string, pos: Vector3)
		local a = Instance.new("Attachment")
		a.Name = name
		a.Position = pos
		a.Parent = parent
	end
	att(head, "HatAttachment", Vector3.new(0, 0.6, 0))
	att(head, "HairAttachment", Vector3.new(0, 0.6, 0))
	att(torso, "BodyBackAttachment", Vector3.new(0, 0.1, 0.5))
	att(torso, "WaistBackAttachment", Vector3.new(0, -0.75, 0.5))
	att(rArm, "RightGripAttachment", Vector3.new(0, -0.95, 0))
	att(rLeg, "RightFootAttachment", Vector3.new(0, -0.8, 0))

	rig.PrimaryPart = root
	return rig
end

local function attachPreviewAccessory(rig: Model, template: Instance)
	if not template:IsA("Accessory") then
		return
	end
	local clone = template:Clone()
	local handle = clone:FindFirstChild("Handle")
	if handle == nil or not handle:IsA("BasePart") then
		clone:Destroy()
		return
	end
	local handleAtt = handle:FindFirstChildOfClass("Attachment")
	local rigAtt: Attachment? = nil
	if handleAtt ~= nil then
		for _, desc in rig:GetDescendants() do
			if desc:IsA("Attachment") and desc.Name == handleAtt.Name then
				rigAtt = desc
				break
			end
		end
	end
	if rigAtt ~= nil and handleAtt ~= nil then
		local targetCF = rigAtt.WorldCFrame * handleAtt.CFrame:Inverse()
		local delta = targetCF * handle.CFrame:Inverse()
		for _, desc in clone:GetDescendants() do
			if desc:IsA("BasePart") then
				desc.Anchored = true
				desc.CFrame = delta * desc.CFrame
			elseif desc:IsA("WeldConstraint") or desc:IsA("ParticleEmitter") then
				desc:Destroy()
			end
		end
	else
		for _, desc in clone:GetDescendants() do
			if desc:IsA("BasePart") then
				desc.Anchored = true
			end
		end
	end
	clone.Parent = rig
end

local function updateWardrobePreview(styleId: string)
	selectedPreviewStyle = styleId
	local style = GameConfigs.Styles[styleId]
	if style == nil then
		return
	end

	local rCol = RarityColors[style.Rarity] or Colors.Text
	previewNameLabel.Text = style.DisplayName
	previewNameLabel.TextColor3 = rCol
	previewMetaLabel.Text = `{string.upper(style.Rarity)}  •  {style.Class}  ({style.Hero})`
	local classInfo = GameConfigs.SurvivorClassInfo[style.Class]
	previewDescLabel.Text = if classInfo then classInfo.Description else ""

	local activeSlot = tonumber(player:GetAttribute("ActiveStyleSlot")) or 1
	local equippedInSlot = tostring(player:GetAttribute(`StyleSlot{activeSlot}`) or "")
	if equippedInSlot == styleId then
		previewEquipBtn.Text = `EQUIPPED IN SLOT {activeSlot}`
		previewEquipBtn.BackgroundColor3 = Color3.fromRGB(36, 120, 72)
	else
		previewEquipBtn.Text = `EQUIP TO SLOT {activeSlot}`
		previewEquipBtn.BackgroundColor3 = Colors.Survivor
	end

	-- Rebuild 3D rig inside ViewportFrame
	if previewRig ~= nil then
		previewRig:Destroy()
		previewRig = nil
	end
	local rig = buildPreviewRig()
	local previews = ReplicatedStorage:FindFirstChild("StylePreviews")
	if previews ~= nil then
		for _, accName in style.Accessories do
			local tmpl = previews:FindFirstChild(accName)
			if tmpl ~= nil then
				attachPreviewAccessory(rig, tmpl)
			end
		end
	end
	rig.Parent = previewWorld
	previewRig = rig
end

local function refreshSlotButtons()
	local activeSlot = tonumber(player:GetAttribute("ActiveStyleSlot")) or 1
	for index, button in slotButtons do
		local slotStyle = tostring(player:GetAttribute(`StyleSlot{index}`) or "")
		button.BackgroundColor3 = if index == activeSlot then Colors.Survivor else Colors.PanelLight
		button.Text = `SLOT {index}: {styleName(slotStyle)}`
	end
end

local function rebuildWardrobeList()
	for _, child in styleScroll:GetChildren() do
		if child:IsA("Frame") or child:IsA("TextLabel") or child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local profile = cachedProfile
	local owned: { [string]: boolean } = if profile and type(profile.OwnedStyles) == "table"
		then profile.OwnedStyles
		else {}

	local activeSlot = tonumber(player:GetAttribute("ActiveStyleSlot")) or 1
	local equippedInSlot = tostring(player:GetAttribute(`StyleSlot{activeSlot}`) or "")

	local ownedIds: { string } = {}
	for styleId, hasStyle in owned do
		if hasStyle == true and GameConfigs.Styles[styleId] ~= nil then
			table.insert(ownedIds, styleId)
		end
	end

	local rarityRank: { [string]: number } = { Mythic = 5, Legendary = 4, Epic = 3, Rare = 2, Common = 1 }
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
			Text = "Loading styles...",
			TextSize = 14,
			TextColor3 = Colors.TextDim,
			Parent = styleScroll,
		})
		return
	end

	local previewOwned = false
	for _, id in ownedIds do
		if id == selectedPreviewStyle then
			previewOwned = true
			break
		end
	end
	if not previewOwned then
		selectedPreviewStyle = if equippedInSlot ~= "" and GameConfigs.Styles[equippedInSlot] ~= nil
			then equippedInSlot
			else ownedIds[1]
	end

	for order, styleId in ownedIds do
		local style = GameConfigs.Styles[styleId]
		local rCol = RarityColors[style.Rarity] or Colors.Text
		local isEquipped = styleId == equippedInSlot
		local isSelected = styleId == selectedPreviewStyle

		local card = UI.button({
			LayoutOrder = order,
			Size = UDim2.new(1, -8, 0, 52),
			BackgroundColor3 = if isSelected then Color3.fromRGB(36, 44, 68) else Colors.PanelLight,
			Text = "",
			Parent = styleScroll,
		})
		UI.stroke(card, if isEquipped then Colors.Good elseif isSelected then Colors.AccentCyan else rCol, if isSelected or isEquipped then 2 else 1)

		UI.label({
			Position = UDim2.fromOffset(10, 5),
			Size = UDim2.new(1, -78, 0, 20),
			Text = style.DisplayName,
			TextSize = 14,
			TextColor3 = rCol,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		UI.label({
			Position = UDim2.fromOffset(10, 27),
			Size = UDim2.new(1, -78, 0, 18),
			Text = `{style.Rarity}  •  {style.Class}`,
			TextSize = 12,
			TextColor3 = Colors.TextDim,
			Font = UI.FontRegular,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		if isEquipped then
			UI.badge({
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.fromOffset(60, 22),
				Text = "ACTIVE",
				TextColor3 = Colors.Background,
				Parent = card,
			}, Colors.Good)
		end

		card.Activated:Connect(function()
			updateWardrobePreview(styleId)
			rebuildWardrobeList()
		end)
	end

	updateWardrobePreview(selectedPreviewStyle)
end

local function refreshMasteryPage()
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
			Size = UDim2.new(1, -8, 0, 24),
			Text = title,
			TextSize = 14,
			Font = UI.FontMono,
			TextColor3 = color,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = masteryScroll,
		})
		for _, className in classes do
			order += 1
			local pts = tonumber(player:GetAttribute(`Mastery_{roleKey}_{className}`)) or 0
			local tierId = tostring(player:GetAttribute(`MasteryTier_{roleKey}_{className}`) or "I")
			local nextMin = GameConfigs.ClassMastery.Tiers[#GameConfigs.ClassMastery.Tiers].MinPoints
			local nextReward = 0
			for _, tier in GameConfigs.ClassMastery.Tiers do
				if pts < tier.MinPoints then
					nextMin = tier.MinPoints
					nextReward = ((GameConfigs.Economy.MasteryTierLuckySpins :: any)[tier.Id] :: number?) or 0
					break
				end
			end

			local card = UI.panel({
				LayoutOrder = order,
				Size = UDim2.new(1, -8, 0, 48),
				BackgroundColor3 = Colors.PanelLight,
				Parent = masteryScroll,
			})
			UI.stroke(card, color, 1, 0.65)
			local rewardText = if nextReward > 0 then `Next: +{nextReward} Lucky Spin` else "MAX GRANDMASTER"
			UI.label({
				Position = UDim2.fromOffset(10, 5),
				Size = UDim2.new(0.6, 0, 0, 18),
				Text = `{className}  —  Tier {tierId} ({pts}/{nextMin})`,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = card,
			})
			UI.label({
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -10, 0, 5),
				Size = UDim2.new(0.38, 0, 0, 18),
				Text = rewardText,
				TextSize = 11,
				Font = UI.FontMono,
				TextColor3 = Colors.Gold,
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = card,
			})
			local _, fill = UI.bar({
				Position = UDim2.fromOffset(10, 29),
				Size = UDim2.new(1, -20, 0, 10),
				Parent = card,
			}, color)
			fill.Size = UDim2.fromScale(math.clamp(if nextMin > 0 then pts / nextMin else 1, 0, 1), 1)
		end
	end

	addSection("// SURVIVOR CLASSES", Colors.Survivor, "Survivor", GameConfigs.SurvivorClasses)
	addSection("// KILLER ARCHETYPES", Colors.Killer, "Killer", GameConfigs.KillerClasses)
end

local function refreshQuestsPage()
	for _, child in questsScroll:GetChildren() do
		if child:IsA("Frame") or child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	local dq = cachedDailyQuests
	if dq == nil and cachedProfile ~= nil and type(cachedProfile.DailyQuests) == "table" then
		dq = cachedProfile.DailyQuests :: { [string]: any }
	end

	local dayKey = if dq and type(dq.DayKey) == "string" and dq.DayKey ~= "" then dq.DayKey else "TODAY"
	questsHeaderLabel.Text = `DAILY MISSIONS  //  UTC {dayKey}  (Resets 00:00 UTC)`

	local list = if dq and type(dq.Quests) == "table" then (dq.Quests :: { { [string]: any } }) else nil
	if list == nil or #list == 0 then
		UI.label({
			Size = UDim2.new(1, -8, 0, 36),
			Text = "Loading daily quests...",
			TextSize = 14,
			TextColor3 = Colors.TextDim,
			Parent = questsScroll,
		})
		return
	end

	for order, entry in list do
		local qId = tostring(entry.Id or "")
		local def = questDefById[qId]
		if def ~= nil then
			local progress = math.min(def.Goal, tonumber(entry.Progress) or 0)
			local claimed = entry.Claimed == true
			local ready = progress >= def.Goal and not claimed

			local rewardParts: { string } = {}
			if def.RewardCoins > 0 then
				table.insert(rewardParts, `+{def.RewardCoins} Coins`)
			end
			if def.RewardNormalSpins > 0 then
				table.insert(rewardParts, `+{def.RewardNormalSpins} Spin`)
			end
			if def.RewardLuckySpins > 0 then
				table.insert(rewardParts, `+{def.RewardLuckySpins} Lucky Spin`)
			end

			local card = UI.panel({
				LayoutOrder = order,
				Size = UDim2.new(1, -8, 0, 82),
				BackgroundColor3 = Colors.PanelLight,
				Parent = questsScroll,
			})
			UI.stroke(
				card,
				if claimed then Colors.BorderDim elseif ready then Colors.Gold else Color3.fromRGB(255, 140, 55),
				if ready then 2 else 1.2,
				if claimed then 0.55 else 0.2
			)

			UI.label({
				Position = UDim2.fromOffset(12, 8),
				Size = UDim2.new(1, -124, 0, 20),
				Text = def.Title,
				TextSize = 14,
				TextColor3 = if claimed then Colors.TextDim else Colors.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = card,
			})
			UI.label({
				Position = UDim2.fromOffset(12, 30),
				Size = UDim2.new(1, -124, 0, 16),
				Text = `REWARD: {table.concat(rewardParts, "  •  ")}`,
				TextSize = 11,
				Font = UI.FontMono,
				TextColor3 = Colors.Gold,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = card,
			})

			local _, fill = UI.bar({
				Position = UDim2.fromOffset(12, 54),
				Size = UDim2.new(1, -134, 0, 14),
				Parent = card,
			}, if claimed then Colors.TextDim elseif ready then Colors.Good else Color3.fromRGB(255, 140, 55))
			fill.Size = UDim2.fromScale(math.clamp(progress / def.Goal, 0, 1), 1)

			UI.label({
				Position = UDim2.fromOffset(12, 54),
				Size = UDim2.new(1, -134, 0, 14),
				Text = `{math.floor(progress)} / {def.Goal}`,
				TextSize = 11,
				Font = UI.FontMono,
				TextColor3 = Colors.Text,
				Parent = card,
			})

			local actionBtn = UI.button({
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(96, 36),
				Text = if claimed then "CLAIMED" elseif ready then "CLAIM" else `{math.floor((progress / def.Goal) * 100)}%`,
				TextSize = 13,
				Font = UI.FontMono,
				BackgroundColor3 = if claimed
					then Colors.Panel
					elseif ready then Colors.Gold
					else Colors.Background,
				TextColor3 = if ready then Colors.Background else Colors.TextDim,
				Parent = card,
			})
			if ready then
				actionBtn.Activated:Connect(function()
					actionBtn.Text = "..."
					local ok, result = Remotes.Functions.ClaimQuest:InvokeServer(def.Id)
					if ok == true then
						UI.flash(gui, `QUEST CLAIMED: {table.concat(rewardParts, " + ")}!`, Colors.Gold, 2.5, 0.2)
						refreshTopStrip()
						refreshQuestsPage()
					else
						actionBtn.Text = tostring(result or "ERR")
					end
				end)
			end
		end
	end
end

local function fetchProfileAsync()
	task.spawn(function()
		local ok, snapshot = pcall(function()
			return Remotes.Functions.GetProfile:InvokeServer()
		end)
		if ok and type(snapshot) == "table" then
			cachedProfile = snapshot :: { [string]: any }
			if type((snapshot :: any).DailyQuests) == "table" then
				cachedDailyQuests = (snapshot :: any).DailyQuests
			end
			refreshSlotButtons()
			if activeTab == "Wardrobe" then
				rebuildWardrobeList()
			elseif activeTab == "Quests" then
				refreshQuestsPage()
			end
		end
	end)
end

--------------------------------------------------------------------------------
-- Navigation & Modal Control
--------------------------------------------------------------------------------

local function syncLobbyVisibility()
	local hidden = player:GetAttribute("InMatch") == true or player:GetAttribute("InMainMenu") == true
	dockFrame.Visible = not hidden
	topStrip.Visible = not hidden
	modalFrame.Visible = not hidden and activeTab ~= nil
	if hidden then
		queueBanner.Visible = false
	end
end

local function openTab(tab: LobbyTab?)
	activeTab = tab
	local accent = Colors.AccentCyan
	for _, spec in TABS do
		local btn = dockButtons[spec.Id]
		local page = tabPages[spec.Id]
		local isSelected = spec.Id == tab
		if btn ~= nil then
			btn.BackgroundColor3 = if isSelected then spec.Accent else Colors.Panel
			btn.TextColor3 = if isSelected then Colors.Background else Colors.Text
		end
		if page ~= nil then
			page.Visible = isSelected
		end
		if isSelected then
			accent = spec.Accent
		end
	end

	if tab ~= nil then
		local modalBar = modalFrame:FindFirstChild("AccentLaser")
		if modalBar ~= nil and modalBar:IsA("Frame") then
			modalBar.BackgroundColor3 = accent
		end
		modalTitle.Text = `CHOSEN.EXE  //  {string.upper(tab)}`
		modalStroke.Color = accent
		modalFrame.Position = UDim2.new(0.5, 0, 0.51, 0)
		UI.tween(modalFrame, 0.16, { Position = UDim2.new(0.5, 0, 0.48, 0) })

		if tab == "Wardrobe" then
			refreshSlotButtons()
			rebuildWardrobeList()
			fetchProfileAsync()
		elseif tab == "Mastery" then
			refreshMasteryPage()
		elseif tab == "Quests" then
			refreshQuestsPage()
			fetchProfileAsync()
		elseif tab == "Gacha" then
			refreshGachaPage()
		else
			refreshPlayPage()
		end
	end

	syncLobbyVisibility()
end

--------------------------------------------------------------------------------
-- Queue & Gacha Actions
--------------------------------------------------------------------------------

local function onQueueStatus(status: { [string]: any })
	local state = tostring(status.State or "Idle")
	local text = state
	if state == "Queued" then
		text = `QUEUED: {tostring(status.Mode)} ({tostring(status.Role)})`
		local waited = tonumber(status.WaitSeconds)
		if waited ~= nil then
			text ..= `  •  {math.floor(waited)}s`
		end
		local killers, survivors = tonumber(status.QueuedKillers), tonumber(status.QueuedSurvivors)
		if killers ~= nil and survivors ~= nil then
			text ..= `\nPlayers in queue: {killers} Killer / {survivors} Survivor(s)`
		end
		queueBanner.Visible = true
		queueBanner.Text = text
	elseif state == "MatchFound" or state == "Teleporting" then
		text = "MATCH FOUND — LOADING ARENA..."
		queueBanner.Visible = true
		queueBanner.Text = text
	else
		queueBanner.Visible = false
	end
	local errCode = status.Error
	if type(errCode) == "string" then
		text ..= `\n{ERROR_TEXT[errCode] or errCode}`
	end
	statusLabel.Text = text
end

local function doSpin(lucky: boolean)
	if spinning then
		return
	end
	spinning = true
	rouletteTitle.Text = "CONNECTING..."
	rouletteTitle.TextColor3 = Colors.Gold
	rouletteSub.Text = "Rolling style matrix..."

	local ok, result = Remotes.Functions.RequestSpin:InvokeServer(lucky)
	if ok == true and type(result) == "table" then
		local spinResult = result :: { [string]: any }
		-- Animated glitch roulette reveal
		for step = 1, 12 do
			local fakeId = allStyleIds[math.random(1, #allStyleIds)]
			local fakeStyle = GameConfigs.Styles[fakeId]
			local fakeCol = RarityColors[fakeStyle.Rarity] or Colors.Text
			rouletteTitle.Text = string.upper(fakeStyle.DisplayName)
			rouletteTitle.TextColor3 = fakeCol
			rouletteStroke.Color = fakeCol
			task.wait(0.04 + step * 0.008)
		end

		local rarity = tostring(spinResult.Rarity)
		local styleId = tostring(spinResult.StyleId)
		local color = RarityColors[rarity] or Colors.Gold
		local pityTag = if spinResult.WasPity then " [MYTHIC PITY!]" else ""
		rouletteTitle.Text = `{string.upper(rarity)}{pityTag}: {styleName(styleId)}`
		rouletteTitle.TextColor3 = color
		rouletteStroke.Color = color
		rouletteStroke.Thickness = if rarity == "Mythic" or rarity == "Legendary" then 3 else 2
		rouletteSub.Text = if spinResult.IsNew
			then "NEW STYLE UNLOCKED! Open Wardrobe to preview in 3D & equip."
			else `Duplicate — refunded +{tostring(spinResult.RefundCoins)} Coins`
		if rarity == "Mythic" or rarity == "Legendary" then
			UI.flash(gui, `{string.upper(rarity)} UNLOCKED: {styleName(styleId)}!`, color, 2.5, 0.2)
		end
		fetchProfileAsync()
	else
		rouletteTitle.Text = "SPIN UNAVAILABLE"
		rouletteTitle.TextColor3 = Colors.Bad
		rouletteStroke.Color = Colors.Bad
		rouletteSub.Text = if type(result) == "string" then ERROR_TEXT[result] or result else "Try again"
	end

	spinning = false
	refreshTopStrip()
	refreshGachaPage()
end

local function doBuySpin(lucky: boolean)
	if spinning then
		return
	end
	local ok, result = Remotes.Functions.BuySpin:InvokeServer(lucky)
	if ok == true then
		rouletteTitle.Text = if lucky then "+1 LUCKY SPIN PURCHASED" else "+1 NORMAL SPIN PURCHASED"
		rouletteTitle.TextColor3 = Colors.Good
		rouletteStroke.Color = Colors.Good
		rouletteSub.Text = "Ready to roll!"
	else
		rouletteTitle.Text = "PURCHASE FAILED"
		rouletteTitle.TextColor3 = Colors.Bad
		rouletteStroke.Color = Colors.Bad
		rouletteSub.Text = if type(result) == "string" then ERROR_TEXT[result] or result else "Not enough coins"
	end
	refreshTopStrip()
	refreshGachaPage()
end

--------------------------------------------------------------------------------
-- Build UI & Lifecycle
--------------------------------------------------------------------------------

function LobbyController.Start()
	if started then
		return
	end
	started = true

	gui = UI.screen("LobbyGui", 5)

	-- Top-right sleek currency telemetry strip
	topStrip = UI.glitchPanel({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 14),
		Size = UDim2.fromOffset(344, 52),
		BackgroundTransparency = 0.08,
		Parent = gui,
	}, Colors.Gold)
	UI.accentBar(topStrip, Colors.Gold, 2, 5)
	topCoinsLabel = UI.label({
		Position = UDim2.fromOffset(14, 7),
		Size = UDim2.new(1, -28, 0, 18),
		TextSize = 14,
		Font = UI.FontBlack,
		TextColor3 = Colors.Gold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = topStrip,
	})
	topSpinsLabel = UI.label({
		Position = UDim2.fromOffset(14, 27),
		Size = UDim2.new(1, -28, 0, 18),
		TextSize = 12,
		Font = UI.FontMono,
		TextColor3 = Colors.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = topStrip,
	})

	-- Floating queue banner when queued & modal minimized
	queueBanner = UI.badge({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		Size = UDim2.fromOffset(390, 42),
		Text = "",
		TextSize = 13,
		TextColor3 = Colors.AccentCyan,
		Visible = false,
		Parent = gui,
	}, Colors.Panel)
	UI.stroke(queueBanner, Colors.AccentCyan, 1.6)

	-- Bottom-center Dock Bar (layout-safe & responsive with safe-area padding)
	dockFrame = UI.glitchPanel({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -20),
		Size = UDim2.new(0.92, 0, 0, 54),
		BackgroundTransparency = 0.06,
		Parent = gui,
	}, Colors.AccentCyan)
	UI.apply(Instance.new("UISizeConstraint"), {
		MinSize = Vector2.new(340, 50),
		MaxSize = Vector2.new(610, 56),
		Parent = dockFrame,
	})
	UI.padding(dockFrame, 6)
	UI.list(dockFrame, 7, Enum.FillDirection.Horizontal)

	for index, spec in TABS do
		local btn = UI.button({
			LayoutOrder = index,
			Size = UDim2.new(1 / #TABS, -6, 1, 0),
			Text = spec.Label,
			TextSize = 13,
			Font = UI.FontBlack,
			Parent = dockFrame,
		})
		UI.stroke(btn, spec.Accent, 1.2, 0.55)
		btn.Activated:Connect(function()
			if activeTab == spec.Id then
				openTab(nil)
			else
				openTab(spec.Id)
			end
		end)
		dockButtons[spec.Id] = btn
	end

	-- Centered Responsive Modal (scaled neatly with size constraint for mobile/tablet/desktop)
	modalFrame = UI.glitchPanel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.48, 0),
		Size = UDim2.new(0.86, 0, 0.72, 0),
		BackgroundTransparency = 0.04,
		Parent = gui,
	}, Colors.AccentCyan)
	UI.apply(Instance.new("UISizeConstraint"), {
		MinSize = Vector2.new(340, 320),
		MaxSize = Vector2.new(680, 486),
		Parent = modalFrame,
	})
	modalStroke = modalFrame:FindFirstChildOfClass("UIStroke") :: UIStroke
	UI.accentBar(modalFrame, Colors.AccentCyan, 3, 5)
	local modalContent = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(16, 16),
		Size = UDim2.new(1, -32, 1, -32),
		BackgroundTransparency = 1,
		Parent = modalFrame,
	})

	-- Modal Header
	local header = UI.apply(Instance.new("Frame"), {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		Parent = modalContent,
	})
	modalTitle = UI.label({
		Size = UDim2.new(1, -44, 1, 0),
		Text = "CHOSEN.EXE  //  PLAY",
		TextSize = 21,
		Font = UI.FontBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.Text,
		Parent = header,
	})
	local closeBtn = UI.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(34, 30),
		Text = "X",
		TextSize = 15,
		BackgroundColor3 = Color3.fromRGB(115, 28, 44),
		Parent = header,
	})
	UI.stroke(closeBtn, Colors.AccentCrimson, 1.2, 0.25)
	closeBtn.Activated:Connect(function()
		openTab(nil)
	end)

	local body = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 1, -44),
		BackgroundTransparency = 1,
		Parent = modalContent,
	})

	local function makePage(id: LobbyTab): Frame
		local page = UI.apply(Instance.new("Frame"), {
			Name = id,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = body,
		})
		tabPages[id] = page
		return page
	end

	----------------------------------------------------------------------------
	-- PLAY PAGE
	----------------------------------------------------------------------------
	local playPage = makePage("Play")
	UI.list(playPage, 10)

	local roleRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		Parent = playPage,
	})
	UI.list(roleRow, 10, Enum.FillDirection.Horizontal)
	local roles: { Role } = { "Survivor", "Killer" }
	for idx, role in roles do
		local btn = UI.button({
			LayoutOrder = idx,
			Size = UDim2.new(0.5, -5, 1, 0),
			Text = if role == "Survivor" then "SURVIVOR" else "KILLER (EXE)",
			TextSize = 16,
			Parent = roleRow,
		})
		btn.Activated:Connect(function()
			selectedRole = role
			refreshRoleButtons()
			Remotes.Events.SelectRole:FireServer(role)
		end)
		roleButtons[role] = btn
	end
	refreshRoleButtons()

	local modeRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		Parent = playPage,
	})
	UI.list(modeRow, 10, Enum.FillDirection.Horizontal)
	for idx, mode in GameConfigs.Matchmaking.Modes do
		local btn = UI.button({
			LayoutOrder = idx,
			Size = UDim2.new(0.5, -5, 1, 0),
			Text = if mode == "Casual" then "PLAY CASUAL\n(Gacha Styles)" else "PLAY RANKED\n(30s Draft + MMR)",
			TextSize = 14,
			BackgroundColor3 = if mode == "Ranked" then Color3.fromRGB(165, 68, 28) else Color3.fromRGB(32, 130, 82),
			Parent = modeRow,
		})
		btn.Activated:Connect(function()
			statusLabel.Text = `Joining {mode} queue as {selectedRole}...`
			Remotes.Events.JoinQueue:FireServer(mode, selectedRole)
		end)
	end

	local leaveBtn = UI.button({
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 32),
		Text = "LEAVE QUEUE",
		TextSize = 13,
		Parent = playPage,
	})
	leaveBtn.Activated:Connect(function()
		Remotes.Events.LeaveQueue:FireServer()
	end)

	statusLabel = UI.label({
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 46),
		Text = "Select your role and enter Casual or Ranked matchmaking.",
		TextSize = 14,
		TextWrapped = true,
		TextColor3 = Colors.AccentCyan,
		Parent = playPage,
	})

	local statsCard = UI.panel({
		LayoutOrder = 5,
		Size = UDim2.new(1, 0, 0, 84),
		BackgroundColor3 = Colors.Background,
		Parent = playPage,
	})
	UI.padding(statsCard, 10)
	playStatsLabel = UI.label({
		Size = UDim2.fromScale(1, 1),
		TextSize = 14,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = statsCard,
	})

	UI.label({
		LayoutOrder = 6,
		Size = UDim2.new(1, 0, 0, 52),
		Text = "SURVIVOR: [Shift] Sprint • [Space] Vault/QTE • [E] Altar/Rescue • [F] Class Skill • [G] Ping\nKILLER: [LMB] Attack • [E] Kick Altar • [Q] / [R] Archetype Abilities",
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
	UI.list(gachaPage, 10)

	gachaBalanceLabel = UI.label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 22),
		TextSize = 14,
		Font = UI.FontMono,
		TextColor3 = Colors.Gold,
		Parent = gachaPage,
	})

	local pityBox = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		Parent = gachaPage,
	})
	local _, pFill = UI.bar({ Size = UDim2.new(1, 0, 0, 12), Parent = pityBox }, RarityColors.Mythic)
	pityFill = pFill
	pityLabel = UI.label({
		Position = UDim2.fromOffset(0, 15),
		Size = UDim2.new(1, 0, 0, 18),
		TextSize = 12,
		Font = UI.FontMono,
		TextColor3 = Colors.TextDim,
		Parent = pityBox,
	})

	rouletteBox = UI.panel({
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 118),
		BackgroundColor3 = Colors.Background,
		Parent = gachaPage,
	})
	rouletteStroke = UI.stroke(rouletteBox, Colors.Gold, 2)
	UI.padding(rouletteBox, 12)
	rouletteTitle = UI.label({
		Size = UDim2.new(1, 0, 0, 44),
		Text = "READY TO SPIN",
		TextSize = 24,
		Font = UI.FontMono,
		TextColor3 = Colors.Gold,
		Parent = rouletteBox,
	})
	rouletteSub = UI.label({
		Position = UDim2.fromOffset(0, 48),
		Size = UDim2.new(1, 0, 0, 44),
		Text = "Common 60% • Rare 25% • Epic 11% • Legendary 3.5% • Mythic 0.5%",
		TextSize = 13,
		TextWrapped = true,
		TextColor3 = Colors.TextDim,
		Font = UI.FontRegular,
		Parent = rouletteBox,
	})

	local spinRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		Parent = gachaPage,
	})
	UI.list(spinRow, 10, Enum.FillDirection.Horizontal)
	local nSpinBtn = UI.button({
		LayoutOrder = 1,
		Size = UDim2.new(0.5, -5, 1, 0),
		Text = "NORMAL SPIN",
		TextSize = 15,
		BackgroundColor3 = Color3.fromRGB(48, 95, 175),
		Parent = spinRow,
	})
	local lSpinBtn = UI.button({
		LayoutOrder = 2,
		Size = UDim2.new(0.5, -5, 1, 0),
		Text = "LUCKY SPIN (NO COMMON)",
		TextSize = 14,
		BackgroundColor3 = Color3.fromRGB(170, 115, 18),
		Parent = spinRow,
	})
	nSpinBtn.Activated:Connect(function()
		doSpin(false)
	end)
	lSpinBtn.Activated:Connect(function()
		doSpin(true)
	end)

	local buyRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 5,
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		Parent = gachaPage,
	})
	UI.list(buyRow, 10, Enum.FillDirection.Horizontal)
	local buyN = UI.button({
		LayoutOrder = 1,
		Size = UDim2.new(0.5, -5, 1, 0),
		Text = `BUY NORMAL SPIN ({GameConfigs.Economy.NormalSpinCostCoins} COINS)`,
		TextSize = 13,
		Parent = buyRow,
	})
	local buyL = UI.button({
		LayoutOrder = 2,
		Size = UDim2.new(0.5, -5, 1, 0),
		Text = `BUY LUCKY SPIN ({GameConfigs.Economy.LuckySpinCostCoins} COINS)`,
		TextSize = 13,
		Parent = buyRow,
	})
	buyN.Activated:Connect(function()
		doBuySpin(false)
	end)
	buyL.Activated:Connect(function()
		doBuySpin(true)
	end)

	----------------------------------------------------------------------------
	-- WARDROBE PAGE (Left: slots + owned styles | Right: live 3D ViewportFrame)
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
			Text = `SLOT {slot}`,
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = slotRow,
		})
		slotBtn.Activated:Connect(function()
			local ok, err = Remotes.Functions.SetActiveStyleSlot:InvokeServer(slot)
			if ok == true then
				wardrobeInfoLabel.Text = `Active load slot set to Slot {slot}`
				wardrobeInfoLabel.TextColor3 = Colors.AccentCyan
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
		Size = UDim2.new(1, 0, 0, 18),
		Text = "Pick a style to preview its accessories.",
		TextSize = 12,
		TextColor3 = Colors.TextDim,
		Parent = wardrobePage,
	})

	-- Left column: owned styles list
	styleScroll = UI.apply(Instance.new("ScrollingFrame"), {
		Position = UDim2.fromOffset(0, 58),
		Size = UDim2.new(0.52, -6, 1, -58),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 5,
		Parent = wardrobePage,
	})
	UI.list(styleScroll, 6)

	-- Right column: 3D ViewportFrame preview + Equip CTA
	local previewCol = UI.panel({
		Position = UDim2.new(0.52, 6, 0, 58),
		Size = UDim2.new(0.48, -6, 1, -58),
		BackgroundColor3 = Colors.Background,
		Parent = wardrobePage,
	})
	UI.stroke(previewCol, Color3.fromRGB(165, 85, 255), 1.5, 0.35)
	UI.padding(previewCol, 8)

	previewViewport = UI.apply(Instance.new("ViewportFrame"), {
		Size = UDim2.new(1, 0, 0.56, 0),
		BackgroundColor3 = Color3.fromRGB(16, 18, 28),
		BackgroundTransparency = 0.1,
		LightDirection = Vector3.new(-1, -1, -1),
		Ambient = Color3.fromRGB(165, 175, 200),
		LightColor = Color3.fromRGB(255, 250, 245),
		Parent = previewCol,
	})
	UI.corner(previewViewport, 6)
	previewWorld = Instance.new("WorldModel")
	previewWorld.Parent = previewViewport
	local vpCam = Instance.new("Camera")
	vpCam.FieldOfView = 42
	vpCam.CFrame = CFrame.lookAt(Vector3.new(0, 3.6, -6.5), Vector3.new(0, 3.2, 0))
	vpCam.Parent = previewViewport
	previewViewport.CurrentCamera = vpCam

	previewNameLabel = UI.label({
		Position = UDim2.new(0, 0, 0.58, 0),
		Size = UDim2.new(1, 0, 0, 22),
		Text = "Speedster",
		TextSize = 17,
		Parent = previewCol,
	})
	previewMetaLabel = UI.label({
		Position = UDim2.new(0, 0, 0.58, 22),
		Size = UDim2.new(1, 0, 0, 16),
		Text = "COMMON • Runner",
		TextSize = 11,
		Font = UI.FontMono,
		TextColor3 = Colors.TextDim,
		Parent = previewCol,
	})
	previewDescLabel = UI.label({
		Position = UDim2.new(0, 0, 0.58, 40),
		Size = UDim2.new(1, 0, 0, 36),
		Text = "",
		TextSize = 11,
		TextWrapped = true,
		Font = UI.FontRegular,
		TextColor3 = Colors.TextDim,
		Parent = previewCol,
	})
	previewEquipBtn = UI.button({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 36),
		Text = "EQUIP TO SLOT 1",
		TextSize = 13,
		BackgroundColor3 = Colors.Survivor,
		Parent = previewCol,
	})
	previewEquipBtn.Activated:Connect(function()
		local slot = tonumber(player:GetAttribute("ActiveStyleSlot")) or 1
		local ok, err = Remotes.Functions.EquipStyle:InvokeServer(slot, selectedPreviewStyle)
		if ok == true then
			wardrobeInfoLabel.Text = `Equipped {styleName(selectedPreviewStyle)} into Slot {slot}!`
			wardrobeInfoLabel.TextColor3 = Colors.Good
			refreshSlotButtons()
			rebuildWardrobeList()
		else
			wardrobeInfoLabel.Text = ERROR_TEXT[tostring(err)] or tostring(err or "Failed")
			wardrobeInfoLabel.TextColor3 = Colors.Bad
		end
	end)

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
	-- QUESTS PAGE
	----------------------------------------------------------------------------
	local questsPage = makePage("Quests")
	questsHeaderLabel = UI.label({
		Size = UDim2.new(1, 0, 0, 22),
		Text = "DAILY MISSIONS  //  RESETS 00:00 UTC",
		TextSize = 13,
		Font = UI.FontMono,
		TextColor3 = Color3.fromRGB(255, 160, 75),
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = questsPage,
	})
	questsScroll = UI.apply(Instance.new("ScrollingFrame"), {
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 1, -28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 5,
		Parent = questsPage,
	})
	UI.list(questsScroll, 8)

	----------------------------------------------------------------------------
	-- Events, Attributes & 3D Preview Spin
	----------------------------------------------------------------------------
	Remotes.Events.QueueStatus.OnClientEvent:Connect(function(status: unknown)
		if type(status) == "table" then
			onQueueStatus(status :: { [string]: any })
		end
	end)

	Remotes.Events.OpenLobbyModal.OnClientEvent:Connect(function(tab: unknown)
		if tab == "Play" or tab == "Gacha" or tab == "Wardrobe" or tab == "Mastery" or tab == "Quests" then
			openTab(tab :: LobbyTab)
		end
	end)

	Remotes.Events.QuestProgressUpdated.OnClientEvent:Connect(function(dailyQuests: unknown)
		if type(dailyQuests) == "table" then
			cachedDailyQuests = dailyQuests :: { [string]: any }
			if activeTab == "Quests" then
				refreshQuestsPage()
			end
		end
	end)

	local selected = player:GetAttribute("SelectedRole")
	if selected == "Killer" or selected == "Survivor" then
		selectedRole = selected
		refreshRoleButtons()
	end

	player.AttributeChanged:Connect(function(name: string)
		if name == "InMatch" or name == "InMainMenu" then
			syncLobbyVisibility()
			return
		end
		refreshTopStrip()
		refreshPlayPage()
		refreshGachaPage()
		if activeTab == "Wardrobe" then
			refreshSlotButtons()
			updateWardrobePreview(selectedPreviewStyle)
		elseif activeTab == "Mastery" then
			refreshMasteryPage()
		elseif activeTab == "Quests" then
			refreshQuestsPage()
		end
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		if activeTab == "Wardrobe" and modalFrame.Visible and previewRig ~= nil then
			previewAngle += dt * 0.9
			previewRig:PivotTo(CFrame.new(0, 3, 0) * CFrame.Angles(0, previewAngle, 0))
		end
	end)

	refreshTopStrip()
	openTab(nil)
	fetchProfileAsync()
end

return LobbyController
