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
local Locale = require(ReplicatedStorage.Shared.Util.Locale)
local UI = require(script.Parent.Parent.Util.UI)
local Sfx = require(script.Parent.Parent.Util.Sfx)
local SettingsController = require(script.Parent.SettingsController)
local TouchLayout = require(script.Parent.Parent.Util.TouchLayout)
local UserInputService = game:GetService("UserInputService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local TeleportService = game:GetService("TeleportService")
local MarketplaceService = game:GetService("MarketplaceService")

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
	{ Id = "Dossier", Label = "DOSSIER", Accent = Color3.fromRGB(255, 76, 98) },
}

local ERROR_TEXT: { [string]: string } = {
	LeaveQueueFirst = "Leave the queue first.",
	NotLobby = "Queues are only available in the lobby.",
	NoArenaHere = "Studio: test matches by pressing Play in the arena place.",
	AlreadyQueued = "Already in a queue.",
	DataNotLoaded = "Profile still loading...",
	TooFast = "Slow down.",
	NoSpins = "No spins left.",
	NotEnoughCoins = "Not enough coins.",
	NotLoaded = "Profile still loading...",
	NotOwned = "You do not own this style.",
	InvalidSlot = "Invalid style slot.",
	UnknownKiller = "That killer is not available.",
	RoleFilledKiller = "Nobody picked Killer: you are the KILLER this round!",
	RoleFilledSurvivor = "Too many Killers: you play SURVIVOR this round.",
	ReserveFailed = "Could not open a match server. Press PLAY again.",
	MatchStoreFailed = "Could not open a match server. Press PLAY again.",
	TeleportFailed = "Teleport failed. Press PLAY again.",
	PlayerLeft = "A player left. Back in the queue.",
	Restricted = "Spins can't be bought with Coins here. Earn them from matches, quests and daily bonuses.",
}

local function errorText(code: string): string
	local key = `Err.{code}`
	local translated = Locale.T(key)
	if translated ~= key then
		return translated
	end
	return ERROR_TEXT[code] or code
end

local SocialService = game:GetService("SocialService")

local LobbyController = {}

local started = false
local selectedRole: Role = "Survivor"
local activeTab: LobbyTab? = nil
local selectedPreviewStyle: string = "TwinTail_Default"
local spinning = false
local cachedProfile: { [string]: any }? = nil
local cachedDailyQuests: { [string]: any }? = nil

-- Root UI
local gui: ScreenGui
local topStrip: Frame -- full-screen OSD layer
local refreshOSD: () -> () = function() end
local modalFrame: Frame
local modalTitle: TextLabel
local modalStroke: UIStroke
local tabPages: { [LobbyTab]: Frame } = {}

-- Play / CRT Matchmaking Lobby Room (Concept 1)
local roleButtons: { [Role]: TextButton } = {}
local modeButtons: { [string]: TextButton } = {}
local privacyButtons: { [string]: TextButton } = {}
local statusLabel: TextLabel
local playStatsLabel: TextLabel
local roomBannerLabel: TextLabel
local roomRosterScroll: ScrollingFrame
local roomReadyBtn: TextButton
local roomWalk3DBtn: TextButton
local roomWardrobeBtn: TextButton
local roomInviteBtn: TextButton
local roomRoleHeader: TextLabel
local roomModeHeader: TextLabel
local roomPrivacyHeader: TextLabel
local roomLoadoutHeader: TextLabel
local roomRosterHeader: TextLabel
local roomStyleLabel: TextLabel
local roomKillerLabel: TextLabel
local lobbyMiniBar: Frame
local miniStatusLabel: TextLabel
local miniOpenBtn: TextButton
local miniReadyBtn: TextButton
local miniLangBtn: TextButton
local playBlockFrame: Frame? = nil
local localLobbyReady = false
local lobbyPrivacy: string = "Open"
local lobbyHostUserId = 0
local cachedRoomSnapshot: { [string]: any }? = nil
local roomCameraActive = false
local killerQuickOrder: { string } = { "Random" }
do
	local kIds: { string } = {}
	for kId in GameConfigs.Killers do
		table.insert(kIds, kId)
	end
	table.sort(kIds)
	for _, kId in kIds do
		table.insert(killerQuickOrder, kId)
	end
end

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
local previewEmblem: ImageLabel
local previewNameLabel: TextLabel
local previewMetaLabel: TextLabel
local previewSkillsScroll: ScrollingFrame
local previewEquipBtn: TextButton
local previewAngle = 0
local previewCam: Camera? = nil
-- Rotation pivot of the preview model (survivor mannequin: root at y 3; killer: feet at y 0)
local previewPivotY = 3
local previewYawOffset = 0
-- The wardrobe dresses survivors (style slots) or picks the killer you play.
local wardrobeMode: "Survivor" | "Killer" = "Survivor"
local selectedPreviewKiller = "Random"
local killerModeBtn: TextButton? = nil
local DEFAULT_PREVIEW_CAM = CFrame.lookAt(Vector3.new(0, 3.6, -6.5), Vector3.new(0, 3.2, 0))

-- Mastery page
local masteryScroll: ScrollingFrame

-- Quests page
local questsScroll: ScrollingFrame
local questsHeaderLabel: TextLabel

-- Dossier page
local dossierMode: "Survivors" | "Killers" | "TimeTrial" = "Survivors"
local selectedDossierId = "Speedster"
local dossierRosterScroll: ScrollingFrame
local dossierDetailScroll: ScrollingFrame
local dossierTabBtns: { [string]: TextButton } = {}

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
		return Locale.T("Common.Empty")
	end
	local s = GameConfigs.Styles[styleId]
	return if s then s.DisplayName else styleId
end

local function killerDisplayName(killerId: string): string
	if killerId == "" or killerId == "Random" then
		return Locale.T("Common.Random")
	end
	local k = GameConfigs.Killers[killerId]
	return if k then k.DisplayName else killerId
end

local function refreshTopStrip()
	refreshOSD()
end

local function refreshRoleButtons()
	for role, btn in roleButtons do
		local active = role == selectedRole
		btn.Text = if role == "Survivor" then Locale.T("Common.Survivor") else Locale.T("Common.Killer")
		btn.BackgroundColor3 = if not active
			then Colors.PanelLight
			elseif role == "Killer" then Colors.Killer
			else Colors.Survivor
	end
	for mode, btn in modeButtons do
		local active = mode == selectedMode
		btn.Text = if mode == "Ranked" then Locale.T("Common.Ranked") else Locale.T("Common.Casual")
		btn.BackgroundColor3 = if not active
			then Colors.PanelLight
			elseif mode == "Ranked" then Color3.fromRGB(165, 68, 28)
			else Color3.fromRGB(32, 130, 82)
	end
end

local refreshLobbyRoomUI: () -> () = function() end

local function refreshPlayPage()
	if playStatsLabel ~= nil then
		local eq = attrText("EquippedStyle", "")
		local startMMR = tostring(GameConfigs.Ranked.StartingMMR)
		playStatsLabel.Text = table.concat({
			`{Locale.T("Common.Survivor")}: {attrText("SurvivorRank", "C")} ({attrText("SurvivorMMR", startMMR)} MMR)  |  {Locale.T("Common.Killer")}: {attrText("KillerRank", "C")} ({attrText("KillerMMR", startMMR)} MMR)`,
			`{styleName(eq)}  ·  {Locale.T("Room.KillerPick")}: {killerDisplayName(attrText("EquippedKiller", "Random"))}`,
		}, "\n")
	end
	refreshRoleButtons()
	refreshLobbyRoomUI()
end

-- "Common 60% • Rare 25% • ..." from GameConfigs.Gacha (lucky spins drop the excluded rarities).
local function oddsLine(lucky: boolean): string
	local gacha = GameConfigs.Gacha
	local function included(rarity: string): boolean
		return not (lucky and table.find(gacha.LuckySpinExcludedRarities, rarity :: any) ~= nil)
	end
	local total = 0
	for _, rarity in gacha.RarityOrder do
		if included(rarity) then
			total += gacha.Weights[rarity] or 0
		end
	end
	local parts: { string } = {}
	for _, rarity in gacha.RarityOrder do
		if included(rarity) and total > 0 then
			local percent = string.gsub(string.format("%.2f", (gacha.Weights[rarity] or 0) / total * 100), "%.?0+$", "")
			table.insert(parts, `{rarity} {percent}%`)
		end
	end
	return table.concat(parts, " • ")
end

local function refreshGachaPage()
	local coins = tonumber(player:GetAttribute("Coins")) or 0
	local nSpins = tonumber(player:GetAttribute("NormalSpins")) or 0
	local lSpins = tonumber(player:GetAttribute("LuckySpins")) or 0
	local pity = tonumber(player:GetAttribute("MythicPityCounter")) or 0
	local maxPity = GameConfigs.Gacha.MythicPity

	gachaBalanceLabel.Text = Locale.F("Gacha.Balance", { coins = coins, normal = nSpins, lucky = lSpins })
	pityFill.Size = UDim2.fromScale(math.clamp(pity / maxPity, 0, 1), 1)
	pityLabel.Text = Locale.F("Gacha.Pity", { cur = pity, max = maxPity, left = maxPity - pity })
end

--------------------------------------------------------------------------------
-- OSD HUD ("screen inside a screen"): channel list, top line, currency, daily
-- volume bars, VCR play block, station hints, scanlines and a tracking line.
--------------------------------------------------------------------------------

local OSD_WHITE = Color3.fromRGB(244, 244, 244)
local OSD_GREEN = Color3.fromRGB(125, 255, 138)
local OSD_RED = Color3.fromRGB(255, 107, 125)
local OSD_FONT = Enum.Font.Arcade
local DAILY_SEGMENTS = 12

local CHANNELS: { { Id: string, Label: string } } = {
	{ Id = "Play", Label = "PLAY" },
	{ Id = "Gacha", Label = "GACHA" },
	{ Id = "Wardrobe", Label = "STYLES" },
	{ Id = "Mastery", Label = "MASTERY" },
	{ Id = "Quests", Label = "QUESTS" },
	{ Id = "Dossier", Label = "DOSSIER" },
	{ Id = "Settings", Label = "SETTINGS" },
}

local QUEST_SHORT: { [string]: string } = {
	AltarCharge150 = "ALTARS",
	GreatQTE3 = "GREAT CHECKS",
	Rescue1 = "RESCUE",
	KillerHits5 = "KILLER HITS",
	PlayMatches2 = "MATCHES",
	WinMatch1 = "WINS",
}

local STATION_NAMES: { [string]: string } = {
	Play = "PORTAL",
	Gacha = "CAPSULE MACHINE",
	Wardrobe = "STYLE CLOSET",
	Quests = "QUEST BOARD",
	Mastery = "MASTERY SHRINE",
	Dossier = "ARCHIVE TERMINAL",
}

local osdScales: { UIScale } = {}
-- Phones (touch): the channel list folds into a MENU drop-down and the play block is
-- centred with big role / mode buttons. PC and gamepad keep the original layout.
local phoneMenu = false
local menuOpen = false
local menuToggleText: any = nil
local applyMenuState: () -> () = function() end
local compactOSD = false -- phone-sized screen: DAILY folds into channel 05
local channelRows: { [string]: { Button: any, Holder: Frame, Bar: Frame } } = {}
-- OSD blocks the first-join tutorial points at (TutorialController).
local tutorialTargets: { [string]: GuiObject } = {}
local osdTimeLabel: any
local osdIdLabel: any
local currencyLabels: { [string]: any } = {}
local roleButton: any
local modeButton: any
local playButton: any
local playStroke: UIStroke
local playStateLabel: any
local dailyPanel: Frame
local dailyClock: any
local dailyRows: { { Name: any, Count: any, Segments: { Frame } } } = {}
local hintFrame: Frame
local hintButton: any
local hintPrompt: ProximityPrompt? = nil
local trackingBar: Frame
local loadingGui: ScreenGui? = nil
local selectedMode = "Casual"
local queueState = "Idle"
local readyQuests = 0
local sessionStart = os.clock()

-- OSD text: a pink copy left, a cyan copy right and the main text on top (colour fringe).
local function osdText(parent: Instance, props: { [string]: any }, className: string?): any
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	for _, key in { "Size", "Position", "AnchorPoint", "LayoutOrder", "Name" } do
		if props[key] ~= nil then
			(holder :: any)[key] = props[key]
			props[key] = nil
		end
	end
	local function make(class: string, color: Color3, dx: number, transparency: number): any
		local t = Instance.new(class) :: any
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Position = UDim2.fromOffset(dx, 0)
		t.Font = Locale.ArcadeFont()
		t.TextSize = 18
		t.TextXAlignment = Enum.TextXAlignment.Left
		for key, value in props do
			t[key] = value
		end
		t.TextColor3 = color
		t.TextTransparency = transparency
		t.Parent = holder
		return t
	end
	local pink = make("TextLabel", Color3.fromRGB(255, 61, 139), -1.5, 0.35)
	local cyan = make("TextLabel", Color3.fromRGB(0, 229, 255), 1.5, 0.35)
	local main = make(className or "TextLabel", props.TextColor3 or OSD_WHITE, 0, 0)
	if className == "TextButton" then
		main.AutoButtonColor = false
	end
	main:GetPropertyChangedSignal("Text"):Connect(function()
		pink.Text = main.Text
		cyan.Text = main.Text
	end)
	Locale.OnChanged(function()
		local f = Locale.ArcadeFont()
		if main.Parent ~= nil then
			pink.Font = f
			cyan.Font = f
			main.Font = f
		end
	end)
	holder.Parent = parent
	return main
end

local function osdBlock(name: string, anchor: Vector2, position: UDim2, size: Vector2, transparency: number?): Frame
	local frame = UI.apply(Instance.new("Frame"), {
		Name = name,
		AnchorPoint = anchor,
		Position = position,
		Size = UDim2.fromOffset(size.X, size.Y),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = transparency or 1,
		BorderSizePixel = 0,
		Parent = topStrip,
	})
	local scale = Instance.new("UIScale")
	scale.Parent = frame
	table.insert(osdScales, scale)
	return frame
end

local function segmentBar(parent: Instance, y: number, width: number): { Frame }
	local segments: { Frame } = {}
	local w = (width - (DAILY_SEGMENTS - 1) * 3) / DAILY_SEGMENTS
	for i = 1, DAILY_SEGMENTS do
		segments[i] = UI.apply(Instance.new("Frame"), {
			Position = UDim2.fromOffset((i - 1) * (w + 3), y),
			Size = UDim2.fromOffset(w, 10),
			BackgroundColor3 = OSD_WHITE,
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
			Parent = parent,
		})
	end
	return segments
end

local function setSegments(segments: { Frame }, fraction: number, color: Color3)
	local lit = math.floor(math.clamp(fraction, 0, 1) * #segments + 1e-4)
	for i, s in segments do
		s.BackgroundColor3 = if i <= lit then color else OSD_WHITE
		s.BackgroundTransparency = if i <= lit then 0.05 else 0.8
	end
end

local function bestClassText(): string
	local best, bestPoints, bestTier = "ROOKIE", 0, ""
	for _, group in { { "Survivor", GameConfigs.SurvivorClasses }, { "Killer", GameConfigs.KillerClasses } } :: { any } do
		for _, class in group[2] do
			local points = tonumber(player:GetAttribute(`Mastery_{group[1]}_{class}`)) or 0
			if points > bestPoints then
				bestPoints = points
				best = string.upper(class)
				bestTier = tostring(player:GetAttribute(`MasteryTier_{group[1]}_{class}`) or "I")
			end
		end
	end
	return if bestTier == "" then best else `{best} {bestTier}`
end

local function channelLabel(id: string): string
	local key = `Channel.{id}`
	local t = Locale.T(key)
	if t ~= key then
		return t
	end
	return string.upper(id)
end

local function stationLabel(id: string): string
	local key = `Station.{id}`
	local t = Locale.T(key)
	if t ~= key then
		return t
	end
	return STATION_NAMES[id] or string.upper(id)
end

local function questShortLabel(id: string): string
	local key = `Quest.{id}`
	local t = Locale.T(key)
	if t ~= key then
		return t
	end
	return QUEST_SHORT[id] or string.upper(id)
end

local function refreshChannels()
	for index, spec in CHANNELS do
		local row = channelRows[spec.Id]
		if row ~= nil then
			local on = activeTab == spec.Id
			local badge = if spec.Id == "Quests" and readyQuests > 0 then ` ·{readyQuests}` else ""
			row.Button.Text = `{if on then "▶ " else ""}0{index} {channelLabel(spec.Id)}{badge}`
			row.Button.TextColor3 = if on then OSD_GREEN else OSD_WHITE
			row.Holder.BackgroundColor3 = if on then OSD_GREEN else Color3.new(0, 0, 0)
			row.Holder.BackgroundTransparency = if on then 0.82 else 0.62
			row.Bar.BackgroundTransparency = if on then 0 else 1
		end
	end
	applyMenuState()
end

local function refreshDaily()
	local dq = cachedDailyQuests
	if dq == nil and cachedProfile ~= nil and type(cachedProfile.DailyQuests) == "table" then
		dq = cachedProfile.DailyQuests :: { [string]: any }
	end
	local list: { { [string]: any } } = if dq and type(dq.Quests) == "table" then dq.Quests else {}
	readyQuests = 0
	for i, row in dailyRows do
		local entry = list[i]
		local def = if entry then questDefById[tostring(entry.Id)] else nil
		if entry == nil or def == nil then
			row.Name.Text = if i == 1 then Locale.T("Lobby.Tuning") else ""
			row.Count.Text = ""
			setSegments(row.Segments, 0, OSD_GREEN)
		else
			local progress = math.min(def.Goal, tonumber(entry.Progress) or 0)
			local claimed = entry.Claimed == true
			if progress >= def.Goal and not claimed then
				readyQuests += 1
			end
			row.Name.Text = questShortLabel(def.Id)
			row.Count.Text = if claimed then Locale.T("Common.Done") else `{math.floor(progress)}/{def.Goal}`
			setSegments(row.Segments, progress / def.Goal, if progress >= def.Goal then Colors.Gold else OSD_GREEN)
		end
	end
	refreshChannels()
end

local function refreshPlayBlock(status: { [string]: any }?)
	if playButton == nil then
		return
	end
	local color = OSD_WHITE
	if queueState == "Queued" or localLobbyReady then
		color = OSD_GREEN
		playButton.Text = `✔ {Locale.T("Room.ReadyBtn")}`
		local waited = tonumber(status and status.WaitSeconds) or 0
		local killers = tonumber(status and status.QueuedKillers)
		local survivors = tonumber(status and status.QueuedSurvivors)
		playStateLabel.Text = `● {Locale.T("Room.StatusReady")} {UI.formatTime(waited)}`
			.. (if killers ~= nil and survivors ~= nil then ` · {killers}K / {survivors}S` else "")
	elseif queueState == "MatchFound" or queueState == "Teleporting" or queueState == "InMatch" then
		color = OSD_GREEN
		playButton.Text = Locale.T("Room.FoundBtn")
		playStateLabel.Text = `CH 07 · {Locale.T("Common.Loading")}`
	else
		playButton.Text = Locale.T("Room.PlayBtn")
		playStateLabel.Text = Locale.F("Room.FormatLine", { min = GameConfigs.Match.MinSurvivors, max = GameConfigs.Match.MaxSurvivors })
	end
	playButton.TextColor3 = color
	playStateLabel.TextColor3 = color
	playStroke.Color = color
end

refreshOSD = function()
	if currencyLabels.Coins == nil then
		return
	end
	currencyLabels.Coins.Text = `◎{attrText("Coins", "0")}`
	currencyLabels.NormalSpins.Text = `▣{attrText("NormalSpins", "0")}`
	currencyLabels.LuckySpins.Text = `✦{attrText("LuckySpins", "0")}`
	osdIdLabel.Text = `{string.upper(player.DisplayName)} · {bestClassText()}`
	local roleText = if selectedRole == "Killer" then Locale.T("Common.Killer") else Locale.T("Common.Survivor")
	local modeText = if selectedMode == "Ranked" then Locale.T("Common.Ranked") else Locale.T("Common.Casual")
	roleButton.Text = `◀ {roleText} ▶`
	roleButton.TextColor3 = if selectedRole == "Killer" then OSD_RED else OSD_GREEN
	modeButton.Text = if phoneMenu then `◀ {modeText} ▶` else `· {modeText}`
end

-- "CH 07 · LOADING": covers the screen when a match is found and rides along the teleport.
local function showLoading(on: boolean)
	if loadingGui == nil then
		local g = UI.screen("OsdLoadingGui", 400)
		g.Enabled = false
		local bg = UI.apply(Instance.new("Frame"), {
			Name = "Back",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
			Parent = g,
		})
		UI.apply(Instance.new("ImageLabel"), {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = GameConfigs.Images.Static,
			ImageTransparency = 0.82,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(256, 256),
			Parent = bg,
		})
		osdText(bg, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(600, 90), Text = "CH 07", TextSize = 84, TextXAlignment = Enum.TextXAlignment.Center })
		osdText(bg, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.56), Size = UDim2.fromOffset(600, 30), Text = "MATCH FOUND · LOADING", TextSize = 26, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = OSD_GREEN })
		loadingGui = g
	end
	local g = loadingGui :: ScreenGui
	if on and not g.Enabled then
		g.Enabled = true
		local back = g:FindFirstChild("Back") :: Frame
		back.BackgroundTransparency = 1
		UI.tween(back, 0.6, { BackgroundTransparency = 0 })
		pcall(function()
			local copy = g:Clone()
			copy.Enabled = true;
			(copy:FindFirstChild("Back") :: Frame).BackgroundTransparency = 0
			TeleportService:SetTeleportGui(copy)
		end)
	elseif not on then
		g.Enabled = false
	end
end

-- Gacha reveal in four beats: crank and drop, colour tease, flash, card.
local function playReveal(rarity: string, styleId: string, isNew: boolean, refund: number, wasPity: boolean)
	local color = RarityColors[rarity] or Colors.Gold
	local style = GameConfigs.Styles[styleId]
	local overlay = UI.apply(Instance.new("TextButton"), {
		Name = "GachaReveal",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.2,
		ZIndex = 60,
		Parent = gui,
	})
	local capsule = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, -0.2),
		Size = UDim2.fromOffset(150, 150),
		BackgroundColor3 = Color3.fromRGB(225, 225, 235),
		ZIndex = 61,
		Parent = overlay,
	})
	UI.corner(capsule, 75)
	local capsuleStroke = UI.stroke(capsule, OSD_WHITE, 4)
	local caption = osdText(overlay, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.8),
		Size = UDim2.fromOffset(700, 36),
		Text = "INSERT COIN...",
		TextSize = 28,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	-- 1: crank and drop
	Sfx.play("GACHA_Crank")
	UI.tween(capsule, 0.75, { Position = UDim2.fromScale(0.5, 0.45) }, Enum.EasingStyle.Bounce)
	task.wait(0.95)
	-- 2: the capsule glows in the rarity colour and shakes
	caption.Text = "..."
	capsule.BackgroundColor3 = color:Lerp(Color3.new(1, 1, 1), 0.35)
	capsuleStroke.Color = color
	for i = 1, 12 do
		capsule.Rotation = (if i % 2 == 0 then 1 else -1) * (3 + i)
		task.wait(0.06)
	end
	capsule.Rotation = 0
	-- 3: flash
	Sfx.play(`GACHA_Reveal_{rarity}`)
	capsule.Visible = false
	local flash = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color:Lerp(Color3.new(1, 1, 1), 0.6),
		BorderSizePixel = 0,
		ZIndex = 64,
		Parent = overlay,
	})
	UI.tween(flash, 0.5, { BackgroundTransparency = 1 })
	-- 4: the card with the hero emblem
	local card = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(340, 400),
		BackgroundColor3 = Color3.fromRGB(8, 8, 12),
		BorderSizePixel = 0,
		ZIndex = 62,
		Parent = overlay,
	})
	-- Fit small (phone / docked Studio) viewports.
	local cardScale = Instance.new("UIScale")
	cardScale.Scale = math.clamp((workspace.CurrentCamera.ViewportSize.Y * 0.86) / 400, 0.5, 1)
	cardScale.Parent = card
	UI.stroke(card, color, 4)
	local emblem = if style then (GameConfigs.Emblems :: any)[style.Hero] else nil
	UI.apply(Instance.new("ImageLabel"), {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 24),
		Size = UDim2.fromOffset(200, 200),
		BackgroundTransparency = 1,
		Image = emblem or "",
		ZIndex = 63,
		Parent = card,
	})
	osdText(card, { Position = UDim2.fromOffset(0, 240), Size = UDim2.new(1, 0, 0, 34), Text = string.upper(rarity) .. (if wasPity then " · PITY" else ""), TextSize = 30, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Center })
	osdText(card, { Position = UDim2.fromOffset(10, 284), Size = UDim2.new(1, -20, 0, 50), Text = string.upper(styleName(styleId)), TextSize = 22, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center })
	osdText(card, { Position = UDim2.fromOffset(0, 350), Size = UDim2.new(1, 0, 0, 26), Text = if isNew then "NEW!" else `DUPLICATE · +{refund} COINS`, TextSize = 20, TextColor3 = if isNew then OSD_GREEN else Colors.Gold, TextXAlignment = Enum.TextXAlignment.Center })
	caption.Text = "CLICK TO CLOSE"
	local closed = false
	overlay.Activated:Connect(function()
		closed = true
	end)
	local shownAt = os.clock()
	while not closed and os.clock() - shownAt < 8 do
		task.wait(0.1)
	end
	overlay:Destroy()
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

local function clearPreviewSkills()
	if previewSkillsScroll == nil then
		return
	end
	for _, ch in previewSkillsScroll:GetChildren() do
		if ch:IsA("GuiObject") then
			ch:Destroy()
		end
	end
end

local function addPreviewSkillCard(order: number, keyStr: string, nameStr: string, cdSec: number, descStr: string, col: Color3)
	if previewSkillsScroll == nil then
		return
	end
	local card = UI.panel({
		LayoutOrder = order,
		Size = UDim2.new(1, -6, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Colors.PanelLight,
		Parent = previewSkillsScroll,
	})
	UI.stroke(card, col, 1, 0.35)
	UI.padding(card, 6)
	UI.list(card, 2)
	local cdLabel = `{cdSec}{Locale.T("Common.Sec")} {Locale.T("Common.CD")}`
	UI.label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 15),
		Text = if TouchLayout.IsTouch()
			then `{string.upper(nameStr)}  ({cdLabel})`
			else `[{keyStr}] {string.upper(nameStr)}  ({cdLabel})`,
		TextSize = 11,
		Font = UI.FontMono,
		TextColor3 = col,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = card,
	})
	UI.label({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = descStr,
		TextSize = 11,
		TextWrapped = true,
		Font = UI.FontRegular,
		TextColor3 = Colors.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = card,
	})
end

local function attachPreviewRarityAura(rig: Model, styleRarity: string, col: Color3)
	-- Hyper builds the full Mythic set (its colours come from the style).
	local rarity = if styleRarity == "Hyper" then "Mythic" else styleRarity
	local secondary = Color3.new(
		math.min(1, col.R * 0.5 + 0.5),
		math.min(1, col.G * 0.5 + 0.5),
		math.min(1, col.B * 0.5 + 0.5)
	)
	local function neonPart(name: string, size: Vector3, cf: CFrame, c: Color3, tr: number, shape: Enum.PartType?)
		local p = Instance.new("Part")
		p.Name = name
		if shape ~= nil then
			p.Shape = shape
		end
		p.Size = size
		p.CFrame = cf
		p.Color = c
		p.Material = Enum.Material.Neon
		p.Transparency = tr
		p.Anchored = true
		p.CanCollide = false
		p.Parent = rig
		return p
	end

	-- Base ground aura ring (all rarities, thicker/brighter by tier)
	local ringRad = if rarity == "Mythic" then 2.35 elseif rarity == "Legendary" then 2.15 elseif rarity == "Epic" then 1.95 elseif rarity == "Rare" then 1.75 else 1.55
	local ringSegs = 16
	for i = 1, ringSegs do
		local a = (i / ringSegs) * math.pi * 2
		local nextA = ((i + 1) / ringSegs) * math.pi * 2
		local p0 = Vector3.new(math.cos(a) * ringRad, 0.2, math.sin(a) * ringRad)
		local p1 = Vector3.new(math.cos(nextA) * ringRad, 0.2, math.sin(nextA) * ringRad)
		local len = (p1 - p0).Magnitude
		local mid = (p0 + p1) * 0.5
		local thick = if rarity == "Common" then 0.08 elseif rarity == "Rare" then 0.11 else 0.15
		neonPart(`AuraBase_{i}`, Vector3.new(thick, thick, len + 0.04), CFrame.lookAt(mid, p1), col, if rarity == "Common" then 0.45 else 0.18)
	end

	-- Rear curved light-trail preview ribbon
	local trailCount = if rarity == "Mythic" then 10 elseif rarity == "Legendary" then 8 elseif rarity == "Epic" then 6 elseif rarity == "Rare" then 4 else 3
	for i = 1, trailCount do
		local t = i / trailCount
		local zOff = 0.9 + t * 2.2
		local yOff = 2.6 + math.sin(t * math.pi) * 0.5
		local w = (1 - t * 0.6) * (if rarity == "Mythic" then 0.36 elseif rarity == "Legendary" then 0.28 else 0.18)
		neonPart(`TrailRibbon_{i}`, Vector3.new(w, w * 1.4, 0.42), CFrame.new(0, yOff, zOff), if i % 2 == 0 then secondary else col, 0.22 + t * 0.55)
	end

	if rarity == "Rare" or rarity == "Epic" or rarity == "Legendary" or rarity == "Mythic" then
		-- Tilted upright energy halo
		for i = 1, 14 do
			local a = (i / 14) * math.pi * 2
			local nextA = ((i + 1) / 14) * math.pi * 2
			local p0 = Vector3.new(math.cos(a) * 1.85, 3.0 + math.sin(a) * 0.55, math.sin(a) * 1.85)
			local p1 = Vector3.new(math.cos(nextA) * 1.85, 3.0 + math.sin(nextA) * 0.55, math.sin(nextA) * 1.85)
			neonPart(`Halo1_{i}`, Vector3.new(0.09, 0.09, (p1 - p0).Magnitude + 0.03), CFrame.lookAt((p0 + p1) * 0.5, p1), secondary, 0.25)
		end
	end

	if rarity == "Epic" or rarity == "Legendary" or rarity == "Mythic" then
		-- Orbiting crystal prisms
		local shardCount = if rarity == "Mythic" then 6 elseif rarity == "Legendary" then 4 else 3
		for i = 1, shardCount do
			local a = (i / shardCount) * math.pi * 2
			local rad = if rarity == "Mythic" then 2.25 else 2.0
			local y = 2.6 + (if i % 2 == 0 then 0.9 else -0.45)
			local cf = CFrame.new(math.cos(a) * rad, y, math.sin(a) * rad) * CFrame.Angles(math.rad(35), a, math.rad(45))
			local sz = if rarity == "Mythic" then Vector3.new(0.36, 0.72, 0.36) else Vector3.new(0.28, 0.48, 0.28)
			neonPart(`OrbitShard_{i}`, sz, cf, if i % 2 == 0 then col else secondary, 0.08)
		end
	end

	if rarity == "Legendary" or rarity == "Mythic" then
		-- Radiant shoulder crown halo
		for i = 1, 14 do
			local a = (i / 14) * math.pi * 2
			local nextA = ((i + 1) / 14) * math.pi * 2
			local p0 = Vector3.new(math.cos(a) * 1.75, 3.2 - math.sin(a) * 0.75, math.sin(a) * 1.75)
			local p1 = Vector3.new(math.cos(nextA) * 1.75, 3.2 - math.sin(nextA) * 0.75, math.sin(nextA) * 1.75)
			neonPart(`Halo2_{i}`, Vector3.new(0.11, 0.11, (p1 - p0).Magnitude + 0.03), CFrame.lookAt((p0 + p1) * 0.5, p1), col, 0.14)
		end
	end

	if rarity == "Mythic" then
		-- Special Mythic 3D Double-Helix Rift Wake spiraling behind the rig
		for strand = 0, 1 do
			local phase = strand * math.pi
			for i = 1, 10 do
				local t = i / 10
				local ang = t * math.pi * 3.0 + phase
				local z = 0.8 + t * 2.5
				local x = math.cos(ang) * 0.65
				local y = 2.9 + math.sin(ang) * 0.65
				neonPart(
					`MythicHelix_{strand}_{i}`,
					Vector3.new(0.22, 0.22, 0.22),
					CFrame.new(x, y, z) * CFrame.Angles(ang, ang * 0.5, 0),
					if strand == 0 then Color3.fromRGB(255, 65, 110) else Color3.fromRGB(70, 245, 255),
					0.06,
					Enum.PartType.Ball
				)
			end
		end
	end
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
	local emb = GameConfigs.Emblems[style.Hero]
	if previewEmblem ~= nil then
		previewEmblem.Image = if type(emb) == "string" then emb else ""
		previewEmblem.Visible = type(emb) == "string" and emb ~= ""
	end
	local kit = GameConfigs.HeroAbilities[style.Hero]
	clearPreviewSkills()
	if kit ~= nil then
		addPreviewSkillCard(1, "Q", kit.Q.DisplayName, kit.Q.CooldownSeconds, Locale.SkillDesc(kit.Q.Id, kit.Q.Description), kit.Q.Color)
		addPreviewSkillCard(2, "E", kit.E.DisplayName, kit.E.CooldownSeconds, Locale.SkillDesc(kit.E.Id, kit.E.Description), kit.E.Color)
		addPreviewSkillCard(3, "F", kit.F.DisplayName, kit.F.CooldownSeconds, Locale.SkillDesc(kit.F.Id, kit.F.Description), kit.F.Color)
		addPreviewSkillCard(4, "C", kit.C.DisplayName, kit.C.CooldownSeconds, Locale.SkillDesc(kit.C.Id, kit.C.Description), kit.C.Color)
	end

	local activeSlot = tonumber(player:GetAttribute("ActiveStyleSlot")) or 1
	local equippedInSlot = tostring(player:GetAttribute(`StyleSlot{activeSlot}`) or "")
	if equippedInSlot == styleId then
		previewEquipBtn.Text = Locale.F("Wardrobe.EquippedSlot", { slot = activeSlot })
		previewEquipBtn.BackgroundColor3 = Color3.fromRGB(36, 120, 72)
	else
		previewEquipBtn.Text = Locale.F("Wardrobe.EquipSlot", { slot = activeSlot })
		previewEquipBtn.BackgroundColor3 = Colors.Survivor
	end

	-- Rebuild 3D rig inside ViewportFrame with Rarity Aura & Light Trail preview (no accessories)
	if previewRig ~= nil then
		previewRig:Destroy()
		previewRig = nil
	end
	local rig = buildPreviewRig()
	attachPreviewRarityAura(rig, style.Rarity, rCol)
	rig.Parent = previewWorld
	previewRig = rig
end

local function refreshSlotButtons()
	local activeSlot = tonumber(player:GetAttribute("ActiveStyleSlot")) or 1
	local survivorMode = wardrobeMode == "Survivor"
	for index, button in slotButtons do
		local slotStyle = tostring(player:GetAttribute(`StyleSlot{index}`) or "")
		button.BackgroundColor3 = if survivorMode and index == activeSlot then Colors.Survivor else Colors.PanelLight
		button.Text = `SLOT {index}: {styleName(slotStyle)}`
	end
	local killerBtn = killerModeBtn
	if killerBtn ~= nil then
		killerBtn.BackgroundColor3 = if survivorMode then Colors.PanelLight else Colors.Killer
		local picked = tostring(player:GetAttribute("EquippedKiller") or "Random")
		local cfg = GameConfigs.Killers[picked]
		killerBtn.Text = `KILLER: {if cfg then string.upper(cfg.DisplayName) else "RANDOM"}`
	end
end

--------------------------------------------------------------------------------
-- Wardrobe: killer mode (pick the killer you play in Casual matches)
--------------------------------------------------------------------------------

local function sortedKillerIds(): { string }
	local ids: { string } = {}
	for id in GameConfigs.Killers do
		table.insert(ids, id)
	end
	table.sort(ids, function(a: string, b: string): boolean
		return GameConfigs.Killers[a].DisplayName < GameConfigs.Killers[b].DisplayName
	end)
	return ids
end

local function setPreviewCamera(cf: CFrame)
	local cam = previewCam
	if cam ~= nil then
		cam.CFrame = cf
	end
end

-- Real killer model from ReplicatedStorage.KillerPreviews (lobby server copies them),
-- shown at its in-match height; nil if the copy is not there.
local function buildKillerPreviewModel(killerId: string): (Model?, number)
	local cfg = GameConfigs.Killers[killerId]
	local folder = ReplicatedStorage:FindFirstChild("KillerPreviews")
	local template = if cfg and folder then folder:FindFirstChild(cfg.Morph) else nil
	local height = GameConfigs.KillerSizing.SurvivorHeight * (if cfg then cfg.HeightScale else 1)
	if template == nil or not template:IsA("Model") then
		return nil, height
	end
	local model = template:Clone()
	local _, size = model:GetBoundingBox()
	if size.Y > 0.5 then
		model:ScaleTo(model:GetScale() * height / size.Y)
	end
	local bboxCF, bboxSize = model:GetBoundingBox()
	-- Feet = the lowest visible point (the invisible RootPart hangs below the feet).
	local feetY = math.huge
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 and d.Name ~= "RootPart" and d.Name ~= "HumanoidRootPart" then
			local cf, s = d.CFrame, d.Size
			local half = math.abs(cf.RightVector.Y) * s.X * 0.5 + math.abs(cf.UpVector.Y) * s.Y * 0.5 + math.abs(cf.LookVector.Y) * s.Z * 0.5
			feetY = math.min(feetY, cf.Position.Y - half)
		end
	end
	if feetY == math.huge then
		feetY = bboxCF.Position.Y - bboxSize.Y * 0.5
	end
	-- Pivot at the feet, upright, so the turntable spins it in place.
	model.WorldPivot = CFrame.new(bboxCF.Position.X, feetY, bboxCF.Position.Z)
	return model, height
end

local function updateKillerPreview(killerId: string)
	selectedPreviewKiller = killerId
	local cfg = GameConfigs.Killers[killerId]
	local picked = tostring(player:GetAttribute("EquippedKiller") or "Random")
	if previewEmblem ~= nil then
		previewEmblem.Visible = false
	end
	clearPreviewSkills()
	if cfg ~= nil then
		local rCol = RarityColors[cfg.Rarity] or Colors.Text
		previewNameLabel.Text = cfg.DisplayName
		previewNameLabel.TextColor3 = rCol
		previewMetaLabel.Text = `{string.upper(cfg.Rarity)} • {cfg.PrimaryClass} • {cfg.Title}`
		local kit = GameConfigs.KillerAbilities[killerId]
		if kit ~= nil then
			addPreviewSkillCard(1, "Q", kit.Primary.DisplayName, kit.Primary.CooldownSeconds, Locale.SkillDesc(kit.Primary.Id, kit.Primary.Description), Colors.Killer)
			local alt = (kit :: any).AlternatePrimary
			if alt ~= nil then
				addPreviewSkillCard(2, "Q★", alt.DisplayName, alt.CooldownSeconds, Locale.SkillDesc(alt.Id, alt.Description), Color3.fromRGB(255, 110, 48))
			end
			addPreviewSkillCard(3, "R", kit.Secondary.DisplayName, kit.Secondary.CooldownSeconds, Locale.SkillDesc(kit.Secondary.Id, kit.Secondary.Description), Colors.Killer)
		end
	else
		previewNameLabel.Text = Locale.T("Wardrobe.RandomTitle")
		previewNameLabel.TextColor3 = Colors.Killer
		previewMetaLabel.Text = Locale.T("Wardrobe.RandomMeta")
		if previewSkillsScroll ~= nil then
			UI.label({
				LayoutOrder = 1,
				Size = UDim2.new(1, -6, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = Locale.T("Wardrobe.RandomDesc"),
				TextSize = 11,
				TextWrapped = true,
				Font = UI.FontRegular,
				TextColor3 = Colors.TextDim,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = previewSkillsScroll,
			})
		end
	end
	if picked == killerId then
		previewEquipBtn.Text = Locale.T("Wardrobe.YourKiller")
		previewEquipBtn.BackgroundColor3 = Color3.fromRGB(36, 120, 72)
	else
		previewEquipBtn.Text = if cfg
			then Locale.F("Wardrobe.PlayAs", { name = string.upper(cfg.DisplayName) })
			else Locale.T("Wardrobe.PlayRandom")
		previewEquipBtn.BackgroundColor3 = Colors.Killer
	end

	if previewRig ~= nil then
		previewRig:Destroy()
		previewRig = nil
	end
	local model, height = buildKillerPreviewModel(killerId)
	if model == nil then
		-- No model copy (or Random): a dark crimson mannequin of the right height.
		local rig = buildPreviewRig()
		for _, d in rig:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 1 then
				d.Color = Color3.fromRGB(70, 16, 24)
			end
		end
		rig:ScaleTo(height / GameConfigs.KillerSizing.SurvivorHeight)
		rig.WorldPivot = CFrame.new(0, 0, 0)
		model = rig
		previewYawOffset = 0
	else
		previewYawOffset = math.pi -- imported killer models face +Z
	end
	previewPivotY = 0
	local finalModel = model :: Model
	finalModel:PivotTo(CFrame.Angles(0, previewAngle + previewYawOffset, 0))
	finalModel.Parent = previewWorld
	previewRig = finalModel
	local dist = height * 1.6 + 1
	setPreviewCamera(CFrame.lookAt(Vector3.new(0, height * 0.6, -dist), Vector3.new(0, height * 0.48, 0)))
end

local function rebuildKillerList()
	for _, child in styleScroll:GetChildren() do
		if child:IsA("Frame") or child:IsA("TextLabel") or child:IsA("TextButton") then
			child:Destroy()
		end
	end
	local picked = tostring(player:GetAttribute("EquippedKiller") or "Random")
	local ids = sortedKillerIds()
	table.insert(ids, 1, "Random")
	for order, killerId in ids do
		local cfg = GameConfigs.Killers[killerId]
		local rCol = if cfg then (RarityColors[cfg.Rarity] or Colors.Text) else Colors.Killer
		local isPicked = killerId == picked
		local isSelected = killerId == selectedPreviewKiller
		local card = UI.button({
			LayoutOrder = order,
			Size = UDim2.new(1, -8, 0, 52),
			BackgroundColor3 = if isSelected then Color3.fromRGB(56, 22, 30) else Colors.PanelLight,
			Text = "",
			Parent = styleScroll,
		})
		UI.stroke(card, if isPicked then Colors.Good elseif isSelected then Colors.Killer else rCol, if isSelected or isPicked then 2 else 1)
		UI.label({
			Position = UDim2.fromOffset(12, 5),
			Size = UDim2.new(1, -90, 0, 20),
			Text = if cfg then cfg.DisplayName else "Random",
			TextSize = 14,
			TextColor3 = rCol,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		UI.label({
			Position = UDim2.fromOffset(12, 27),
			Size = UDim2.new(1, -90, 0, 18),
			Text = if cfg then `{cfg.Rarity}  •  {cfg.Title}` else "Surprise every match",
			TextSize = 12,
			TextColor3 = Colors.TextDim,
			Font = UI.FontRegular,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		if isPicked then
			UI.badge({
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.fromOffset(60, 22),
				Text = "PICKED",
				TextColor3 = Colors.Background,
				Parent = card,
			}, Colors.Good)
		end
		card.Activated:Connect(function()
			Sfx.play("UI_Click")
			selectedPreviewKiller = killerId
			rebuildKillerList()
		end)
	end
	updateKillerPreview(selectedPreviewKiller)
end

local function rebuildWardrobeList()
	if wardrobeMode == "Killer" then
		rebuildKillerList()
		return
	end
	previewPivotY = 3
	previewYawOffset = 0
	setPreviewCamera(DEFAULT_PREVIEW_CAM)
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

	local rarityRank: { [string]: number } = { Hyper = 6, Mythic = 5, Legendary = 4, Epic = 3, Rare = 2, Common = 1 }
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

		local embId = GameConfigs.Emblems[style.Hero]
		if type(embId) == "string" and embId ~= "" then
			UI.apply(Instance.new("ImageLabel"), {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 8, 0.5, 0),
				Size = UDim2.fromOffset(36, 36),
				BackgroundTransparency = 1,
				Image = embId,
				ScaleType = Enum.ScaleType.Fit,
				Parent = card,
			})
		end

		UI.label({
			Position = UDim2.fromOffset(52, 5),
			Size = UDim2.new(1, -120, 0, 20),
			Text = style.DisplayName,
			TextSize = 14,
			TextColor3 = rCol,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		UI.label({
			Position = UDim2.fromOffset(52, 27),
			Size = UDim2.new(1, -120, 0, 18),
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
			Sfx.play("UI_Click")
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
						Sfx.play("UI_QuestComplete")
						UI.flash(gui, `QUEST CLAIMED: {table.concat(rewardParts, " + ")}!`, Colors.Gold, 2.5, 0.2)
						refreshTopStrip()
						refreshQuestsPage()
					else
						Sfx.play("UI_Error")
						actionBtn.Text = tostring(result or "ERR")
					end
				end)
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Dossier Archive (Survivors, Killers, Q/E/F/C Skills, Auras, Emblems & TimeTrial Top)
--------------------------------------------------------------------------------

local function clearScroll(frame: ScrollingFrame)
	for _, child in frame:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local function formatLapDossier(seconds: number): string
	local m = math.floor(seconds / 60)
	return string.format("%02d:%05.2f", m, seconds - m * 60)
end

local function refreshDossierDetail()
	clearScroll(dossierDetailScroll)

	if dossierMode == "TimeTrial" then
		UI.label({
			LayoutOrder = 1,
			Size = UDim2.new(1, -8, 0, 26),
			Text = "GLOBAL TIME TRIAL LEADERBOARD",
			TextSize = 16,
			Font = UI.FontMono,
			TextColor3 = Colors.Gold,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = dossierDetailScroll,
		})
		local myBest = player:GetAttribute("TT_Best")
		UI.label({
			LayoutOrder = 2,
			Size = UDim2.new(1, -8, 0, 22),
			Text = if type(myBest) == "number" and myBest > 0
				then `YOUR PERSONAL BEST: {formatLapDossier(myBest)}`
				else "YOUR PERSONAL BEST: NO LAP RECORDED YET",
			TextSize = 13,
			Font = UI.FontMono,
			TextColor3 = Colors.AccentCyan,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = dossierDetailScroll,
		})
		local medalLines: { string } = {}
		for _, m in GameConfigs.TimeTrial.Medals do
			local rw = `+{m.Coins}c`
			if m.NormalSpins > 0 then rw ..= ` +{m.NormalSpins} Spin` end
			if m.LuckySpins > 0 then rw ..= ` +{m.LuckySpins} Lucky` end
			table.insert(medalLines, `{string.upper(m.Id)} (<{m.MaxSeconds}s): {rw}`)
		end
		UI.label({
			LayoutOrder = 3,
			Size = UDim2.new(1, -8, 0, 38),
			Text = "MEDAL REWARDS:\n" .. table.concat(medalLines, "  •  "),
			TextSize = 11,
			Font = UI.FontMono,
			TextColor3 = Colors.TextDim,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = dossierDetailScroll,
		})

		local loadingLbl = UI.label({
			LayoutOrder = 4,
			Size = UDim2.new(1, -8, 0, 24),
			Text = "Fetching global records...",
			TextSize = 13,
			TextColor3 = Colors.TextDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = dossierDetailScroll,
		})
		task.spawn(function()
			local ok, payload = pcall(function()
				return Remotes.Functions.GetTimeTrialLeaderboard:InvokeServer()
			end)
			if loadingLbl.Parent == nil then
				return
			end
			loadingLbl:Destroy()
			local list = if ok and type(payload) == "table" and type((payload :: any).Global) == "table"
				then ((payload :: any).Global :: { { Name: string, Time: number } })
				else {}
			if #list == 0 then
				UI.label({
					LayoutOrder = 5,
					Size = UDim2.new(1, -8, 0, 26),
					Text = "No laps recorded yet. Hit the Lobby Track to set the first record!",
					TextSize = 13,
					TextWrapped = true,
					TextColor3 = Colors.TextDim,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = dossierDetailScroll,
				})
				return
			end
			for i, entry in list do
				local row = UI.panel({
					LayoutOrder = 4 + i,
					Size = UDim2.new(1, -8, 0, 34),
					BackgroundColor3 = Colors.PanelLight,
					Parent = dossierDetailScroll,
				})
				UI.stroke(row, if i == 1 then Colors.Gold else Colors.BorderDim, 1, 0.3)
				UI.label({
					Position = UDim2.fromOffset(10, 0),
					Size = UDim2.new(0.65, -10, 1, 0),
					Text = `#{i}  {tostring(entry.Name)}`,
					TextSize = 13,
					Font = UI.FontMono,
					TextColor3 = if i == 1 then Colors.Gold else Colors.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = row,
				})
				UI.label({
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -10, 0, 0),
					Size = UDim2.new(0.35, 0, 1, 0),
					Text = formatLapDossier(tonumber(entry.Time) or 0),
					TextSize = 13,
					Font = UI.FontMono,
					TextColor3 = Colors.AccentCyan,
					TextXAlignment = Enum.TextXAlignment.Right,
					Parent = row,
				})
			end
		end)
		return
	end

	local isKillerTab = dossierMode == "Killers"
	local entryHero = if not isKillerTab then GameConfigs.SurvivorHeroes[selectedDossierId] else nil
	local entryKiller = if isKillerTab then GameConfigs.Killers[selectedDossierId] else nil
	if entryHero == nil and entryKiller == nil then
		return
	end

	local displayName = if entryHero then entryHero.DisplayName else (entryKiller :: GameConfigs.KillerConfig).DisplayName
	local rarity = if entryHero then entryHero.Rarity else (entryKiller :: GameConfigs.KillerConfig).Rarity
	local title = if entryHero then entryHero.Title else (entryKiller :: GameConfigs.KillerConfig).Title
	local lore = if entryHero then entryHero.Lore else (entryKiller :: GameConfigs.KillerConfig).Lore
	local stats = if entryHero then entryHero.Stats else (entryKiller :: GameConfigs.KillerConfig).Stats
	local rCol = RarityColors[rarity] or Colors.Text
	local auraCfg = GameConfigs.CharacterAuras[selectedDossierId]
	local embId = GameConfigs.Emblems[selectedDossierId]

	-- Header with Emblem + Name + Rarity + Class/Mastery
	local header = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 1,
		Size = UDim2.new(1, -8, 0, 70),
		BackgroundTransparency = 1,
		Parent = dossierDetailScroll,
	})
	if type(embId) == "string" and embId ~= "" then
		local embFrame = UI.panel({
			Size = UDim2.fromOffset(64, 64),
			BackgroundColor3 = Colors.PanelLight,
			Parent = header,
		})
		UI.stroke(embFrame, rCol, 1.5, 0.2)
		UI.apply(Instance.new("ImageLabel"), {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(54, 54),
			BackgroundTransparency = 1,
			Image = embId,
			ScaleType = Enum.ScaleType.Fit,
			Parent = embFrame,
		})
	end
	UI.label({
		Position = UDim2.fromOffset(74, 2),
		Size = UDim2.new(1, -78, 0, 24),
		Text = string.upper(displayName),
		TextSize = 20,
		Font = UI.FontMono,
		TextColor3 = rCol,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = header,
	})
	UI.label({
		Position = UDim2.fromOffset(74, 26),
		Size = UDim2.new(1, -78, 0, 18),
		Text = title,
		TextSize = 12,
		TextColor3 = Colors.Text,
		Font = UI.FontRegular,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = header,
	})
	local classSummary: string
	if entryHero ~= nil then
		local mTier = tostring(player:GetAttribute(`MasteryTier_Survivor_{entryHero.Class}`) or "I")
		classSummary = `{string.upper(rarity)}  •  {entryHero.Class}  •  MASTERY {mTier}`
	else
		local k = entryKiller :: GameConfigs.KillerConfig
		classSummary = `{string.upper(rarity)}  •  {k.PrimaryClass}/{k.SecondaryClass}  •  DUEL HP {k.DuelMaxHP}  •  SPD {k.BaseWalkSpeed}`
	end
	UI.label({
		Position = UDim2.fromOffset(74, 46),
		Size = UDim2.new(1, -78, 0, 18),
		Text = classSummary,
		TextSize = 11,
		Font = UI.FontMono,
		TextColor3 = Colors.TextDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = header,
	})

	-- Lore paragraph (aura signature description removed per user request — focus on lore & skills!)
	UI.label({
		LayoutOrder = 3,
		Size = UDim2.new(1, -8, 0, 48),
		Text = lore,
		TextSize = 12,
		TextWrapped = true,
		Font = UI.FontRegular,
		TextColor3 = Colors.TextDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = dossierDetailScroll,
	})

	-- Stats row (SPEED / UTILITY / CONTROL)
	local statRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 4,
		Size = UDim2.new(1, -8, 0, 28),
		BackgroundTransparency = 1,
		Parent = dossierDetailScroll,
	})
	UI.list(statRow, 8, Enum.FillDirection.Horizontal)
	for i, sItem in {
		{ Label = "SPD", Val = stats.Speed, Col = Colors.AccentCyan },
		{ Label = "UTL", Val = stats.Utility, Col = Colors.Emerald },
		{ Label = "CTL", Val = stats.Control, Col = Colors.Gold },
	} do
		local box = UI.panel({
			LayoutOrder = i,
			Size = UDim2.new(1 / 3, -6, 1, 0),
			BackgroundColor3 = Colors.PanelLight,
			Parent = statRow,
		})
		UI.label({
			Position = UDim2.fromOffset(6, 0),
			Size = UDim2.new(1, -12, 1, 0),
			Text = `{sItem.Label}: {string.rep("█", sItem.Val)}{string.rep("░", 5 - sItem.Val)}`,
			TextSize = 11,
			Font = UI.FontMono,
			TextColor3 = sItem.Col,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = box,
		})
	end

	-- Abilities list (Q / E / F / C for Survivors; Q / Q★ / R for Killers — with full EN/RU descriptions!)
	local order = 5
	local function addSkillCard(keyStr: string, skillId: string, nameStr: string, cdSec: number, descStr: string, col: Color3)
		order += 1
		local card = UI.panel({
			LayoutOrder = order,
			Size = UDim2.new(1, -8, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Colors.PanelLight,
			Parent = dossierDetailScroll,
		})
		UI.stroke(card, col, 1, 0.35)
		UI.padding(card, 7)
		UI.list(card, 3)
		local cdLabel = `{cdSec}{Locale.T("Common.Sec")} {Locale.T("Common.CD")}`
		UI.label({
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 16),
			Text = if TouchLayout.IsTouch()
				then `{string.upper(nameStr)}   ({cdLabel})`
				else `[{keyStr}] {string.upper(nameStr)}   ({cdLabel})`,
			TextSize = 12,
			Font = UI.FontMono,
			TextColor3 = col,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		UI.label({
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = Locale.SkillDesc(skillId, descStr),
			TextSize = 11,
			TextWrapped = true,
			Font = UI.FontRegular,
			TextColor3 = Colors.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = card,
		})
	end

	if entryHero ~= nil then
		local kit = GameConfigs.HeroAbilities[selectedDossierId]
		if kit ~= nil then
			addSkillCard("Q", kit.Q.Id, kit.Q.DisplayName, kit.Q.CooldownSeconds, kit.Q.Description, kit.Q.Color)
			addSkillCard("E", kit.E.Id, kit.E.DisplayName, kit.E.CooldownSeconds, kit.E.Description, kit.E.Color)
			addSkillCard("F", kit.F.Id, kit.F.DisplayName, kit.F.CooldownSeconds, kit.F.Description, kit.F.Color)
			addSkillCard("C", kit.C.Id, kit.C.DisplayName, kit.C.CooldownSeconds, kit.C.Description, kit.C.Color)
		end
	else
		local pair = GameConfigs.KillerAbilities[selectedDossierId]
		if pair ~= nil then
			addSkillCard("Q", pair.Primary.Id, pair.Primary.DisplayName, pair.Primary.CooldownSeconds, pair.Primary.Description, Colors.Killer)
			local alt = (pair :: any).AlternatePrimary
			if alt ~= nil then
				addSkillCard("Q★", alt.Id, alt.DisplayName, alt.CooldownSeconds, alt.Description, Color3.fromRGB(255, 110, 48))
			end
			addSkillCard("R", pair.Secondary.Id, pair.Secondary.DisplayName, pair.Secondary.CooldownSeconds, pair.Secondary.Description, Colors.Killer)
		end
	end
end

local function refreshDossierPage()
	for modeKey, btn in dossierTabBtns do
		local active = modeKey == dossierMode
		btn.BackgroundColor3 = if active then Color3.fromRGB(220, 48, 68) else Colors.PanelLight
	end

	clearScroll(dossierRosterScroll)
	if dossierMode == "TimeTrial" then
		UI.label({
			Size = UDim2.new(1, -8, 0, 64),
			Text = "RACE THE LOBBY TRACK!\n\nCross START → CP1 → CP2 → CP3 → FINISH.\nBeat records to earn Coins & Spins!",
			TextSize = 12,
			TextWrapped = true,
			Font = UI.FontMono,
			TextColor3 = Colors.Gold,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = dossierRosterScroll,
		})
		refreshDossierDetail()
		return
	end

	local ids: { string } = {}
	if dossierMode == "Survivors" then
		for id in GameConfigs.SurvivorHeroes do
			table.insert(ids, id)
		end
		if GameConfigs.SurvivorHeroes[selectedDossierId] == nil then
			selectedDossierId = "Speedster"
		end
	else
		for id in GameConfigs.Killers do
			table.insert(ids, id)
		end
		if GameConfigs.Killers[selectedDossierId] == nil then
			selectedDossierId = "OriginalX"
		end
	end
	table.sort(ids)

	for order, id in ids do
		local isSel = id == selectedDossierId
		local cfgHero = if dossierMode == "Survivors" then GameConfigs.SurvivorHeroes[id] else nil
		local cfgKiller = if dossierMode == "Killers" then GameConfigs.Killers[id] else nil
		local name = if cfgHero then cfgHero.DisplayName else (cfgKiller :: GameConfigs.KillerConfig).DisplayName
		local rarity = if cfgHero then cfgHero.Rarity else (cfgKiller :: GameConfigs.KillerConfig).Rarity
		local sub = if cfgHero then `{rarity} • {cfgHero.Class}` else `{rarity} • {(cfgKiller :: GameConfigs.KillerConfig).PrimaryClass}`
		local rCol = RarityColors[rarity] or Colors.Text
		local embId = GameConfigs.Emblems[id]

		local card = UI.button({
			LayoutOrder = order,
			Size = UDim2.new(1, -8, 0, 46),
			BackgroundColor3 = if isSel then Color3.fromRGB(36, 44, 68) else Colors.PanelLight,
			Text = "",
			Parent = dossierRosterScroll,
		})
		UI.stroke(card, if isSel then Colors.AccentCyan else rCol, if isSel then 2 else 1)

		if type(embId) == "string" and embId ~= "" then
			UI.apply(Instance.new("ImageLabel"), {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 6, 0.5, 0),
				Size = UDim2.fromOffset(32, 32),
				BackgroundTransparency = 1,
				Image = embId,
				ScaleType = Enum.ScaleType.Fit,
				Parent = card,
			})
		end
		UI.label({
			Position = UDim2.fromOffset(44, 4),
			Size = UDim2.new(1, -48, 0, 18),
			Text = name,
			TextSize = 13,
			TextColor3 = rCol,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		UI.label({
			Position = UDim2.fromOffset(44, 24),
			Size = UDim2.new(1, -48, 0, 16),
			Text = sub,
			TextSize = 11,
			Font = UI.FontRegular,
			TextColor3 = Colors.TextDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})
		card.Activated:Connect(function()
			Sfx.play("UI_Click")
			selectedDossierId = id
			refreshDossierPage()
		end)
	end

	refreshDossierDetail()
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
			refreshDaily()
			if activeTab == "Wardrobe" then
				rebuildWardrobeList()
			elseif activeTab == "Quests" then
				refreshQuestsPage()
			end
		end
		-- The profile may still be loading on the server right after join.
		if not ok or type(snapshot) ~= "table" or type((snapshot :: any).DailyQuests) ~= "table"
			or #(((snapshot :: any).DailyQuests.Quests or {}) :: { any }) == 0 then
			task.delay(2, fetchProfileAsync)
		end
	end)
end

--------------------------------------------------------------------------------
-- Navigation & Modal Control
--------------------------------------------------------------------------------

local IS_MATCH_PLACE = GameConfigs.MATCH_PLACE_ID ~= 0 and game.PlaceId == GameConfigs.MATCH_PLACE_ID

local function syncLobbyVisibility()
	local hidden = IS_MATCH_PLACE or player:GetAttribute("InMatch") == true or player:GetAttribute("InMainMenu") == true
	topStrip.Visible = not hidden
	modalFrame.Visible = not hidden and activeTab ~= nil
	dailyPanel.Visible = activeTab == nil and not compactOSD
	hintFrame.Visible = activeTab == nil and hintPrompt ~= nil
	if lobbyMiniBar ~= nil then
		lobbyMiniBar.Visible = not hidden and activeTab == nil
	end
	if playBlockFrame ~= nil then
		playBlockFrame.Visible = activeTab ~= "Play"
	end
	player:SetAttribute("LobbyOSD", not hidden)
end

local function setLobbyRoomCamera(enable: boolean)
	if enable == roomCameraActive then
		return
	end
	local cam = workspace.CurrentCamera
	if cam == nil then
		return
	end
	if enable then
		if player:GetAttribute("InMatch") == true or player:GetAttribute("InMainMenu") == true then
			return
		end
		local hub = workspace:FindFirstChild(GameConfigs.World.LobbyHub)
		local portalStation = if hub then hub:FindFirstChild("PortalStation") else nil
		local screen = if portalStation then portalStation:FindFirstChild("PortalScreen") else nil
		if screen ~= nil and screen:IsA("BasePart") then
			roomCameraActive = true
			cam.CameraType = Enum.CameraType.Scriptable
			local targetCF = CFrame.lookAt(
				screen.Position + screen.CFrame.LookVector * 28 + Vector3.new(0, 3.5, 0),
				screen.Position + Vector3.new(0, 1.5, 0)
			)
			UI.tween(cam, 0.45, { CFrame = targetCF }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	else
		roomCameraActive = false
		if player:GetAttribute("InMainMenu") ~= true then
			cam.CameraType = Enum.CameraType.Custom
		end
	end
end

local function openTab(tab: LobbyTab?)
	local previous = activeTab
	activeTab = tab
	for _, spec in TABS do
		local page = tabPages[spec.Id]
		if page ~= nil then
			page.Visible = spec.Id == tab
		end
	end
	refreshChannels()
	setLobbyRoomCamera(tab == "Play")

	if tab ~= nil then
		local index = 1
		for i, channel in CHANNELS do
			if channel.Id == tab then
				index = i
			end
		end
		modalTitle.Text = if tab == "Play" then Locale.T("Room.Title") else `CH 0{index} · {channelLabel(CHANNELS[index].Id)}`
		if previous ~= tab then
			-- channel switch: click and a burst of static
			Sfx.play("UI_OpenChannel")
			local burst = modalFrame:FindFirstChild("SwitchStatic")
			if burst ~= nil and burst:IsA("ImageLabel") then
				burst.ImageTransparency = 0.1
				UI.tween(burst, 0.25, { ImageTransparency = 1 })
			end
		end

		if tab == "Wardrobe" then
			refreshSlotButtons()
			rebuildWardrobeList()
			fetchProfileAsync()
		elseif tab == "Mastery" then
			refreshMasteryPage()
		elseif tab == "Quests" then
			refreshQuestsPage()
			fetchProfileAsync()
		elseif tab == "Dossier" then
			refreshDossierPage()
		elseif tab == "Gacha" then
			refreshGachaPage()
		else
			refreshPlayPage()
		end
	elseif previous ~= nil then
		Sfx.play("UI_Click")
	end

	syncLobbyVisibility()
end

local function openChannel(id: string)
	if phoneMenu and menuOpen then
		menuOpen = false
		applyMenuState()
	end
	if id == "Settings" then
		openTab(nil)
		Sfx.play("UI_ChannelClick")
		SettingsController.Toggle()
	elseif activeTab == id then
		openTab(nil)
	else
		openTab(id :: any)
	end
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
	elseif state == "MatchFound" or state == "Teleporting" then
		text = "MATCH FOUND — LOADING ARENA..."
	end
	local previous = queueState
	queueState = state
	localLobbyReady = state == "Queued" or state == "MatchFound" or state == "Teleporting" or player:GetAttribute("LobbyReady") == true
	if state == "Queued" and previous ~= "Queued" then
		Sfx.play("QUEUE_Tick")
	elseif state == "MatchFound" and previous ~= "MatchFound" then
		Sfx.play("QUEUE_Found")
	end
	showLoading(state == "MatchFound" or state == "Teleporting")
	-- The server can change the queued role (Casual role fill): follow it.
	local role = status.Role
	if (role == "Survivor" or role == "Killer") and role ~= selectedRole then
		selectedRole = role
		refreshRoleButtons()
	end
	local errCode = status.Error
	if type(errCode) == "string" then
		local msg = errorText(errCode)
		text ..= `\n{msg}`
		if errCode == "RoleFilledKiller" or errCode == "RoleFilledSurvivor" then
			Sfx.play("QUEUE_Tick")
			UI.flash(gui, msg, if errCode == "RoleFilledKiller" then Colors.Killer else Colors.Survivor, 4, 0.3)
		else
			Sfx.play("UI_Error")
		end
	end
	if statusLabel ~= nil then
		statusLabel.Text = text
	end
	refreshPlayBlock(status)
	refreshLobbyRoomUI()
	refreshOSD()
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
		local rarity = tostring(spinResult.Rarity)
		local styleId = tostring(spinResult.StyleId)
		local color = RarityColors[rarity] or Colors.Gold
		local pityTag = if spinResult.WasPity then " [MYTHIC PITY!]" else ""
		rouletteTitle.Text = `{string.upper(rarity)}{pityTag}: {styleName(styleId)}`
		rouletteTitle.TextColor3 = color
		rouletteStroke.Color = color
		rouletteStroke.Thickness = if rarity == "Hyper" then 4 elseif rarity == "Mythic" or rarity == "Legendary" then 3 else 2
		rouletteSub.Text = if spinResult.IsNew
			then "NEW STYLE UNLOCKED! Open Wardrobe to preview in 3D & equip."
			else `Duplicate — refunded +{tostring(spinResult.RefundCoins)} Coins`
		fetchProfileAsync()
		playReveal(rarity, styleId, spinResult.IsNew == true, tonumber(spinResult.RefundCoins) or 0, spinResult.WasPity == true)
	else
		Sfx.play("UI_Error")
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
		Sfx.play("UI_Purchase")
		rouletteTitle.Text = if lucky then "+1 LUCKY SPIN PURCHASED" else "+1 NORMAL SPIN PURCHASED"
		rouletteTitle.TextColor3 = Colors.Good
		rouletteStroke.Color = Colors.Good
		rouletteSub.Text = "Ready to roll!"
	else
		Sfx.play("UI_Error")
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

-- The OSD block a tutorial step points at: "PlayBlock", "Wallet", "LapBlock", "Daily",
-- "Channel<Id>" (e.g. "ChannelGacha"). Nil before Start or when it is hidden.
function LobbyController.GetTutorialTarget(name: string): GuiObject?
	if phoneMenu and not menuOpen and string.sub(name, 1, 7) == "Channel" and activeTab == nil then
		menuOpen = true -- the tutorial points at a channel row: unfold the phone menu
		applyMenuState()
	end
	local target = tutorialTargets[name]
	if target == nil or target.Parent == nil or not target.Visible or not topStrip.Visible then
		return nil
	end
	return target
end

-- Opens a lobby channel by id ("Play", "Gacha", ...), or closes the open one with nil.
function LobbyController.OpenChannel(id: string?)
	if id == nil then
		openTab(nil)
	elseif activeTab ~= id then
		openChannel(id)
	end
end

-- True while the lobby OSD is on screen (not in the menu, a match or the arena place).
function LobbyController.IsOSDVisible(): boolean
	return topStrip ~= nil and topStrip.Visible
end

-- The open channel (modal) id, or nil.
function LobbyController.GetActiveChannel(): string?
	return activeTab
end

function LobbyController.Start()
	if started then
		return
	end
	started = true

	gui = UI.screen("LobbyGui", 5)

	-- OSD layer: everything of the lobby HUD lives in this full-screen frame.
	topStrip = UI.apply(Instance.new("Frame"), {
		Name = "OSD",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = gui,
	})

	-- Top-left: channel number, server, timecode, name and best class.
	local chBlock = osdBlock("Channel", Vector2.new(0, 0), UDim2.fromOffset(28, 64), Vector2.new(460, 118))
	osdText(chBlock, { Size = UDim2.fromOffset(460, 44), Text = "CH 03", TextSize = 44 })
	local server = if game.JobId ~= "" then string.upper(string.sub(game.JobId, 1, 4)) else "LOCAL"
	osdText(chBlock, { Position = UDim2.fromOffset(0, 50), Size = UDim2.fromOffset(460, 20), Text = `LOBBY · SRV {server}`, TextSize = 16 })
	osdTimeLabel = osdText(chBlock, { Position = UDim2.fromOffset(0, 72), Size = UDim2.fromOffset(460, 20), Text = "▶ 00:00:00", TextSize = 16 })
	osdIdLabel = osdText(chBlock, { Position = UDim2.fromOffset(0, 94), Size = UDim2.fromOffset(460, 20), Text = "", TextSize = 16 })

	-- Top-center Compact 3D Lobby Bar (Concept 1): quick status, [OPEN LOBBY], quick [READY], and [EN/RU] toggle!
	lobbyMiniBar = osdBlock("LobbyMiniBar", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 56), Vector2.new(540, 44), 0.36)
	UI.stroke(lobbyMiniBar, Colors.AccentCyan, 1.8, 0.22)
	UI.corner(lobbyMiniBar, 4)

	miniStatusLabel = UI.label({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0, 212, 1, 0),
		Text = "LOBBY 1/7 · READY 0/1",
		TextSize = 13,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = OSD_WHITE,
		Parent = lobbyMiniBar,
	})
	miniOpenBtn = UI.button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -182, 0.5, 0),
		Size = UDim2.fromOffset(126, 30),
		Text = Locale.T("Room.MiniOpen"),
		TextSize = 12,
		Font = UI.FontMono,
		BackgroundColor3 = Color3.fromRGB(28, 62, 82),
		TextColor3 = Colors.AccentCyan,
		Parent = lobbyMiniBar,
	})
	miniOpenBtn.Activated:Connect(function()
		openTab("Play")
	end)
	miniReadyBtn = UI.button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -68, 0.5, 0),
		Size = UDim2.fromOffset(106, 30),
		Text = `✔ {Locale.T("Room.ReadyBtn")}`,
		TextSize = 12,
		Font = UI.FontMono,
		BackgroundColor3 = Color3.fromRGB(28, 132, 72),
		TextColor3 = Color3.new(1, 1, 1),
		Parent = lobbyMiniBar,
	})
	miniReadyBtn.Activated:Connect(function()
		Sfx.play("UI_Click")
		Remotes.Events.ToggleLobbyReady:FireServer(not localLobbyReady, selectedMode, selectedRole)
	end)
	miniLangBtn = UI.button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(50, 30),
		Text = Locale.T("Lang.Short"),
		TextSize = 13,
		Font = UI.FontMono,
		BackgroundColor3 = Color3.fromRGB(40, 42, 54),
		TextColor3 = Colors.Gold,
		Parent = lobbyMiniBar,
	})
	miniLangBtn.Activated:Connect(function()
		Sfx.play("UI_Click")
		SettingsController.ToggleLanguage()
	end)

	-- Top-centre: race-track lap clock, driven by the server TimeTrial attributes.
	local lapBlock = osdBlock("Lap", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 64), Vector2.new(420, 70))
	tutorialTargets.LapBlock = lapBlock
	lapBlock.Visible = false
	local lapTime = osdText(lapBlock, { Size = UDim2.fromOffset(420, 40), TextSize = 40, TextXAlignment = Enum.TextXAlignment.Center, Text = "" })
	local lapInfo = osdText(lapBlock, { Position = UDim2.fromOffset(0, 46), Size = UDim2.fromOffset(420, 20), TextSize = 16, TextXAlignment = Enum.TextXAlignment.Center, Text = "" })
	local lapFlashUntil = 0
	local function fmtLap(t: number): string
		local m = math.floor(t / 60)
		return string.format("%02d:%05.2f", m, t - m * 60)
	end
	player:GetAttributeChangedSignal("TT_Running"):Connect(function()
		if player:GetAttribute("TT_Running") == true then
			Sfx.play("TT_Go")
		end
	end)
	player:GetAttributeChangedSignal("TT_Next"):Connect(function()
		if player:GetAttribute("TT_Running") == true then
			Sfx.play("TT_Checkpoint")
		end
	end)
	player:GetAttributeChangedSignal("TT_Last"):Connect(function()
		task.defer(function()
			local last = player:GetAttribute("TT_Last")
			local bestLap = player:GetAttribute("TT_Best")
			if type(last) ~= "number" then
				return
			end
			local isBest = type(bestLap) == "number" and math.abs(bestLap - last) < 0.001
			lapFlashUntil = os.clock() + 4
			lapTime.Text = fmtLap(last)
			lapTime.TextColor3 = if isBest then Colors.Gold else OSD_GREEN
			lapInfo.Text = if isBest then "NEW BEST LAP!" else `LAP · BEST {fmtLap(if type(bestLap) == "number" then bestLap else last)}`
			Sfx.play(if isBest then "TT_Record" else "TT_Checkpoint")
		end)
	end)
	RunService.RenderStepped:Connect(function()
		local running = player:GetAttribute("TT_Running") == true
		local flashing = os.clock() < lapFlashUntil
		lapBlock.Visible = running or flashing
		if running and not flashing then
			local startedAt = player:GetAttribute("TT_StartedAt")
			local nextCp = player:GetAttribute("TT_Next")
			if type(startedAt) == "number" then
				lapTime.Text = fmtLap(math.max(0, workspace:GetServerTimeNow() - startedAt))
			end
			lapTime.TextColor3 = OSD_WHITE
			lapInfo.Text = if nextCp == 0 then "▶ FINISH LINE" else `● REC · CP {nextCp}/3`
		end
	end)

	-- Top-right: currency as screen digits, [+] opens the gacha channel.
	local wallet = osdBlock("Wallet", Vector2.new(1, 0), UDim2.new(1, -28, 0, 64), Vector2.new(440, 60))
	tutorialTargets.Wallet = wallet
	for index, spec in { { "Coins", "COINS [+]" }, { "NormalSpins", "SPINS [+]" }, { "LuckySpins", "LUCKY [+]" } } do
		local x = 440 - (4 - index) * 146
		currencyLabels[spec[1]] = osdText(wallet, { Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(140, 32), TextSize = 30, TextXAlignment = Enum.TextXAlignment.Right })
		local plus = osdText(wallet, { Position = UDim2.fromOffset(x, 36), Size = UDim2.fromOffset(140, 16), Text = spec[2], TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right }, "TextButton")
		plus.Activated:Connect(function()
			openChannel("Gacha")
		end)
	end

	-- Left: the channel list (01..07 including DOSSIER).
	local list = osdBlock("Channels", Vector2.new(0, 0.5), UDim2.new(0, 28, 0.5, 20), Vector2.new(250, 316))
	UI.list(list, 8)
	for index, spec in CHANNELS do
		local holder = UI.apply(Instance.new("Frame"), {
			LayoutOrder = index,
			Size = UDim2.fromOffset(250, 38),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.62,
			BorderSizePixel = 0,
			Parent = list,
		})
		local bar = UI.apply(Instance.new("Frame"), {
			Size = UDim2.new(0, 6, 1, 0),
			BackgroundColor3 = OSD_GREEN,
			BorderSizePixel = 0,
			Parent = holder,
		})
		local button = osdText(holder, { Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -18, 1, 0), Text = spec.Label, TextSize = 19 }, "TextButton")
		button.Activated:Connect(function()
			openChannel(spec.Id)
		end)
		channelRows[spec.Id] = { Button = button, Holder = holder, Bar = bar }
		tutorialTargets[`Channel{spec.Id}`] = holder
	end

	-- Phones: a MENU drop-down that folds the channel list away.
	local menuToggle = osdBlock("MenuToggle", Vector2.new(0, 0), UDim2.fromOffset(20, 110), Vector2.new(250, 48))
	menuToggle.Visible = false
	local toggleHolder = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		Parent = menuToggle,
	})
	UI.stroke(toggleHolder, OSD_GREEN, 2)
	menuToggleText = osdText(toggleHolder, { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -16, 1, 0), Text = "≡ MENU ▼", TextSize = 24 }, "TextButton")
	menuToggleText.Activated:Connect(function()
		menuOpen = not menuOpen
		Sfx.play("UI_ChannelClick")
		applyMenuState()
	end)
	applyMenuState = function()
		menuToggle.Visible = phoneMenu
		list.Visible = not phoneMenu or menuOpen
		local badge = if readyQuests > 0 then ` ·{readyQuests}` else ""
		menuToggleText.Text = if menuOpen then "≡ MENU ▲" else `≡ MENU ▼{badge}`
	end

	-- Right: daily quests as volume bars.
	dailyPanel = osdBlock("Daily", Vector2.new(1, 0), UDim2.new(1, -28, 0, 150), Vector2.new(400, 176), 0.6)
	tutorialTargets.Daily = dailyPanel
	osdText(dailyPanel, { Position = UDim2.fromOffset(18, 14), Size = UDim2.fromOffset(200, 20), Text = "DAILY", TextSize = 18 })
	dailyClock = osdText(dailyPanel, { Position = UDim2.fromOffset(182, 14), Size = UDim2.fromOffset(200, 20), Text = "", TextSize = 18, TextXAlignment = Enum.TextXAlignment.Right })
	for i = 1, GameConfigs.DailyQuests.ActiveCount do
		local y = 44 + (i - 1) * 42
		local name = osdText(dailyPanel, { Position = UDim2.fromOffset(18, y), Size = UDim2.fromOffset(250, 16), Text = "", TextSize = 13 })
		local count = osdText(dailyPanel, { Position = UDim2.fromOffset(232, y), Size = UDim2.fromOffset(150, 16), Text = "", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right })
		local segmentsHolder = UI.apply(Instance.new("Frame"), {
			Position = UDim2.fromOffset(18, y + 20),
			Size = UDim2.fromOffset(364, 10),
			BackgroundTransparency = 1,
			Parent = dailyPanel,
		})
		table.insert(dailyRows, { Name = name, Count = count, Segments = segmentBar(segmentsHolder, 0, 364) })
	end
	dailyPanel.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			openChannel("Quests")
		end
	end)

	-- Bottom-right: the VCR play block.
	local play = osdBlock("Play", Vector2.new(1, 1), UDim2.new(1, -28, 1, -30), Vector2.new(440, 158))
	playBlockFrame = play
	tutorialTargets.PlayBlock = play
	local invite = osdText(play, { Size = UDim2.fromOffset(440, 18), Text = "[+] INVITE FRIENDS", TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right }, "TextButton")
	invite.Activated:Connect(function()
		task.spawn(function()
			local ok, canInvite = pcall(function()
				return SocialService:CanSendGameInviteAsync(player)
			end)
			if ok and canInvite then
				pcall(function()
					SocialService:PromptGameInvite(player)
				end)
			else
				UI.flash(gui, "INVITES ARE NOT AVAILABLE ON THIS ACCOUNT", OSD_RED, 2.5, 0.3)
			end
		end)
	end)
	roleButton = osdText(play, { Position = UDim2.fromOffset(0, 28), Size = UDim2.fromOffset(300, 24), TextSize = 20, TextXAlignment = Enum.TextXAlignment.Right }, "TextButton")
	modeButton = osdText(play, { Position = UDim2.fromOffset(306, 28), Size = UDim2.fromOffset(134, 24), TextSize = 20 }, "TextButton")
	roleButton.Activated:Connect(function()
		if queueState ~= "Idle" then
			return
		end
		selectedRole = if selectedRole == "Survivor" then "Killer" else "Survivor"
		Sfx.play("UI_ChannelClick")
		refreshRoleButtons()
		Remotes.Events.SelectRole:FireServer(selectedRole)
		refreshOSD()
	end)
	modeButton.Activated:Connect(function()
		if queueState ~= "Idle" then
			return
		end
		selectedMode = if selectedMode == "Casual" then "Ranked" else "Casual"
		Sfx.play("UI_ChannelClick")
		refreshOSD()
	end)
	local playBox = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromOffset(440, 62),
		Size = UDim2.fromOffset(250, 60),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Parent = play,
	})
	playStroke = UI.stroke(playBox, OSD_WHITE, 3)
	playButton = osdText(playBox, { Size = UDim2.fromScale(1, 1), Text = Locale.T("Room.PlayBtn"), TextSize = 32, TextXAlignment = Enum.TextXAlignment.Center }, "TextButton")
	playButton.Activated:Connect(function()
		Sfx.play("UI_Click")
		if activeTab ~= "Play" and not localLobbyReady and queueState == "Idle" then
			-- Opening the CRT Matchmaking Room lets players see the roster and hit READY (or click PLAY again)!
			openTab("Play")
		elseif localLobbyReady or queueState == "Queued" then
			Remotes.Events.ToggleLobbyReady:FireServer(false, selectedMode, selectedRole)
		elseif queueState == "Idle" then
			Remotes.Events.ToggleLobbyReady:FireServer(true, selectedMode, selectedRole)
		end
	end)
	playStateLabel = osdText(play, { Position = UDim2.fromOffset(0, 134), Size = UDim2.fromOffset(440, 20), Text = "", TextSize = 16, TextXAlignment = Enum.TextXAlignment.Right })

	-- Phone layout of the play block: everything centred, role and mode as big boxed
	-- buttons side by side above PLAY. layoutPlayBlock(false) restores the PC layout.
	local roleHolder = roleButton.Parent :: Frame
	local modeHolder = modeButton.Parent :: Frame
	local inviteHolder = invite.Parent :: Frame
	local stateHolder = playStateLabel.Parent :: Frame
	local roleStroke = UI.stroke(roleHolder, OSD_WHITE, 2)
	local modeStroke = UI.stroke(modeHolder, OSD_WHITE, 2)
	local function setText(holder: Frame, size: number, align: Enum.TextXAlignment)
		for _, child in holder:GetChildren() do
			if child:IsA("TextLabel") or child:IsA("TextButton") then
				child.TextSize = size
				child.TextXAlignment = align
			end
		end
	end
	local function boxed(holder: Frame, stroke: UIStroke, on: boolean)
		holder.BackgroundColor3 = Color3.new(0, 0, 0)
		holder.BackgroundTransparency = if on then 0.45 else 1
		stroke.Enabled = on
	end
	local function layoutPlayBlock(phone: boolean)
		local center = Enum.TextXAlignment.Center
		if phone then
			play.Size = UDim2.fromOffset(440, 178)
			inviteHolder.Position = UDim2.fromOffset(0, 0)
			setText(inviteHolder, 15, center)
			roleHolder.Position = UDim2.fromOffset(12, 26)
			roleHolder.Size = UDim2.fromOffset(204, 52)
			setText(roleHolder, 25, center)
			modeHolder.Position = UDim2.fromOffset(224, 26)
			modeHolder.Size = UDim2.fromOffset(204, 52)
			setText(modeHolder, 25, center)
			playBox.AnchorPoint = Vector2.new(0.5, 0)
			playBox.Position = UDim2.fromOffset(220, 88)
			playBox.Size = UDim2.fromOffset(300, 62)
			stateHolder.Position = UDim2.fromOffset(0, 156)
			setText(stateHolder, 16, center)
		else
			play.Size = UDim2.fromOffset(440, 158)
			inviteHolder.Position = UDim2.fromOffset(0, 0)
			setText(inviteHolder, 14, Enum.TextXAlignment.Right)
			roleHolder.Position = UDim2.fromOffset(0, 28)
			roleHolder.Size = UDim2.fromOffset(300, 24)
			setText(roleHolder, 20, Enum.TextXAlignment.Right)
			modeHolder.Position = UDim2.fromOffset(306, 28)
			modeHolder.Size = UDim2.fromOffset(134, 24)
			setText(modeHolder, 20, Enum.TextXAlignment.Left)
			playBox.AnchorPoint = Vector2.new(1, 0)
			playBox.Position = UDim2.fromOffset(440, 62)
			playBox.Size = UDim2.fromOffset(250, 60)
			stateHolder.Position = UDim2.fromOffset(0, 134)
			setText(stateHolder, 16, Enum.TextXAlignment.Right)
		end
		boxed(roleHolder, roleStroke, phone)
		boxed(modeHolder, modeStroke, phone)
	end

	-- Bottom-left: station hint (the stations use the Custom prompt style).
	hintFrame = osdBlock("Hint", Vector2.new(0, 1), UDim2.new(0, 28, 1, -30), Vector2.new(420, 40), 0.55)
	hintFrame.Visible = false
	hintButton = osdText(hintFrame, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -14, 1, 0), Text = "", TextSize = 17 }, "TextButton")
	hintButton.Activated:Connect(function()
		local prompt = hintPrompt
		if prompt ~= nil then
			prompt:InputHoldBegin()
			task.wait()
			prompt:InputHoldEnd()
		end
	end)
	ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt, inputType: Enum.ProximityPromptInputType)
		local tab = prompt:GetAttribute("LobbyTab")
		if type(tab) ~= "string" then
			return
		end
		hintPrompt = prompt
		local key = if inputType == Enum.ProximityPromptInputType.Touch
			then "TAP"
			elseif inputType == Enum.ProximityPromptInputType.Gamepad then prompt.GamepadKeyCode.Name
			else prompt.KeyboardKeyCode.Name
		hintButton.Text = `[{key}] {stationLabel(tab)}`
		syncLobbyVisibility()
	end)
	ProximityPromptService.PromptHidden:Connect(function(prompt: ProximityPrompt)
		if prompt == hintPrompt then
			hintPrompt = nil
			syncLobbyVisibility()
		end
	end)

	-- Over everything: scanlines and a rolling tracking line.
	UI.apply(Instance.new("ImageLabel"), {
		Name = "Scanlines",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = GameConfigs.Images.Scanlines,
		ImageTransparency = 0.93,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(8, 6),
		ZIndex = 0, -- under the buttons and panels, not over them
		Parent = topStrip,
	})
	trackingBar = UI.apply(Instance.new("Frame"), {
		Name = "Tracking",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundColor3 = OSD_WHITE,
		BackgroundTransparency = 0.95,
		BorderSizePixel = 0,
		ZIndex = 51,
		Parent = topStrip,
	})


	-- Keys 1-7 switch channels, Backspace closes the open one.
	local numberKeys: { [Enum.KeyCode]: number } = {
		[Enum.KeyCode.One] = 1,
		[Enum.KeyCode.Two] = 2,
		[Enum.KeyCode.Three] = 3,
		[Enum.KeyCode.Four] = 4,
		[Enum.KeyCode.Five] = 5,
		[Enum.KeyCode.Six] = 6,
		[Enum.KeyCode.Seven] = 7,
	}
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if processed or not topStrip.Visible then
			return
		end
		local index = numberKeys[input.KeyCode]
		if index ~= nil then
			openChannel(CHANNELS[index].Id)
		elseif input.KeyCode == Enum.KeyCode.Backspace and activeTab == nil then
			SettingsController.Close()
		elseif input.KeyCode == Enum.KeyCode.Backspace and activeTab ~= nil then
			openTab(nil)
		end
	end)

	-- Timecode, daily reset countdown and the tracking line.
	task.spawn(function()
		while true do
			local session = math.floor(os.clock() - sessionStart)
			osdTimeLabel.Text = string.format("▶ %02d:%02d:%02d", session // 3600, (session // 60) % 60, session % 60)
			local left = 86400 - (os.time() % 86400)
			dailyClock.Text = string.format("%02d:%02d:%02d", left // 3600, (left // 60) % 60, left % 60)
			task.wait(1)
		end
	end)
	RunService.RenderStepped:Connect(function()
		if topStrip.Visible then
			trackingBar.Visible = not SettingsController.GetBool("ReduceGlitch", false)
			trackingBar.Position = UDim2.fromScale(0, (os.clock() % 7) / 7)
		end
	end)

	-- Centered Responsive Modal (scaled neatly with size constraint for mobile/tablet/desktop)
	modalFrame = UI.glitchPanel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.48, 0),
		Size = UDim2.new(0.86, 0, 0.72, 0),
		BackgroundTransparency = 0.04,
		Parent = gui,
	}, Colors.AccentCyan)
	UI.apply(Instance.new("UISizeConstraint"), {
		MinSize = Vector2.new(340, 340),
		MaxSize = Vector2.new(820, 530),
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
		FontFace = UI.FaceBold,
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
	-- PLAY PAGE — CONCEPT 1: CRT MATCHMAKING LOBBY ROOM (READY / NOT READY)
	----------------------------------------------------------------------------
	local playPage = makePage("Play")

	-- Top live status / countdown banner
	local roomBanner = UI.panel({
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = Color3.fromRGB(16, 22, 30),
		Parent = playPage,
	})
	UI.stroke(roomBanner, Colors.AccentCyan, 1.2, 0.35)
	roomBannerLabel = UI.label({
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.fromOffset(8, 0),
		Text = Locale.F("Room.WaitMore", { ready = 0, min = 2 }),
		TextSize = 14,
		Font = UI.FontMono,
		TextColor3 = Colors.AccentCyan,
		Parent = roomBanner,
	})

	-- Two-column body: Left = 7-Slot Player Roster, Right = Quick Role/Mode/Loadout + Big READY!
	local roomCols = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 1, -44),
		BackgroundTransparency = 1,
		Parent = playPage,
	})

	-- LEFT COLUMN: 7-Slot Live Player Roster + Lobby Access (Open / Friends / Closed)
	local rosterCol = UI.panel({
		Size = UDim2.new(0.57, -6, 1, 0),
		BackgroundColor3 = Color3.fromRGB(10, 12, 18),
		Parent = roomCols,
	})
	UI.padding(rosterCol, 8)
	roomRosterHeader = UI.label({
		Size = UDim2.new(1, 0, 0, 20),
		Text = Locale.T("Room.PlayersHeader"),
		TextSize = 13,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.TextDim,
		Parent = rosterCol,
	})
	roomRosterScroll = UI.apply(Instance.new("ScrollingFrame"), {
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(1, 0, 1, -76),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Colors.AccentCyan,
		CanvasSize = UDim2.fromOffset(0, 0),
		Parent = rosterCol,
	}) :: ScrollingFrame
	UI.list(roomRosterScroll, 6)

	-- Lobby Access (Open / Friends / Closed) bar anchored at bottom of left column
	local privacyBox = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		Parent = rosterCol,
	})
	roomPrivacyHeader = UI.label({
		Size = UDim2.new(1, 0, 0, 16),
		Text = Locale.T("Room.PrivacyLabel"),
		TextSize = 11,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.TextDim,
		Parent = privacyBox,
	})
	local privacyRow = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 18),
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		Parent = privacyBox,
	})
	UI.list(privacyRow, 6, Enum.FillDirection.Horizontal)
	local privacySpecs = {
		{ Id = "Open", Key = "Room.PrivacyOpen" },
		{ Id = "Friends", Key = "Room.PrivacyFriends" },
		{ Id = "Closed", Key = "Room.PrivacyClosed" },
	}
	for idx, spec in privacySpecs do
		local pBtn = UI.button({
			LayoutOrder = idx,
			Size = UDim2.new(1 / 3, -4, 1, 0),
			Text = Locale.T(spec.Key),
			TextSize = 11,
			Font = UI.FontMono,
			Parent = privacyRow,
		})
		pBtn.Activated:Connect(function()
			if lobbyHostUserId ~= 0 and lobbyHostUserId ~= player.UserId then
				statusLabel.Text = Locale.T("Room.HostOnlyPrivacy")
				Sfx.play("UI_Error")
				return
			end
			Sfx.play("UI_ChannelClick")
			lobbyPrivacy = spec.Id
			Remotes.Events.SetLobbyPrivacy:FireServer(spec.Id)
			refreshLobbyRoomUI()
		end)
		privacyButtons[spec.Id] = pBtn
	end

	-- RIGHT COLUMN: Controls & Quick Loadout (compact vertical rhythm so all buttons fit cleanly on every screen!)
	local ctrlCol = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0.43, -6, 1, 0),
		BackgroundTransparency = 1,
		Parent = roomCols,
	})
	UI.list(ctrlCol, 4)

	roomRoleHeader = UI.label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 14),
		Text = Locale.T("Room.RoleLabel"),
		TextSize = 11,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.TextDim,
		Parent = ctrlCol,
	})
	local roleRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Parent = ctrlCol,
	})
	UI.list(roleRow, 8, Enum.FillDirection.Horizontal)
	local roles: { Role } = { "Survivor", "Killer" }
	for idx, role in roles do
		local btn = UI.button({
			LayoutOrder = idx,
			Size = UDim2.new(0.5, -4, 1, 0),
			Text = if role == "Survivor" then Locale.T("Common.Survivor") else Locale.T("Common.Killer"),
			TextSize = 13,
			Font = UI.FontMono,
			Parent = roleRow,
		})
		btn.Activated:Connect(function()
			if localLobbyReady or queueState ~= "Idle" then
				statusLabel.Text = Locale.T("Room.UnreadyToSwitch")
				Sfx.play("UI_Error")
				return
			end
			selectedRole = role
			Sfx.play("UI_ChannelClick")
			refreshRoleButtons()
			Remotes.Events.SelectRole:FireServer(role)
			refreshOSD()
		end)
		roleButtons[role] = btn
	end

	roomModeHeader = UI.label({
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 14),
		Text = Locale.T("Room.ModeLabel"),
		TextSize = 11,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.TextDim,
		Parent = ctrlCol,
	})
	local modeRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		Parent = ctrlCol,
	})
	UI.list(modeRow, 8, Enum.FillDirection.Horizontal)
	for idx, mode in GameConfigs.Matchmaking.Modes do
		local btn = UI.button({
			LayoutOrder = idx,
			Size = UDim2.new(0.5, -4, 1, 0),
			Text = if mode == "Ranked" then Locale.T("Common.Ranked") else Locale.T("Common.Casual"),
			TextSize = 13,
			Font = UI.FontMono,
			Parent = modeRow,
		})
		btn.Activated:Connect(function()
			if localLobbyReady or queueState ~= "Idle" then
				statusLabel.Text = Locale.T("Room.UnreadyToSwitch")
				Sfx.play("UI_Error")
				return
			end
			selectedMode = mode
			Sfx.play("UI_ChannelClick")
			refreshRoleButtons()
			refreshOSD()
		end)
		modeButtons[mode] = btn
	end
	refreshRoleButtons()

	-- Quick Loadout Switcher (Style Slot 1-3 + Killer selector right inside the Lobby Room!)
	roomLoadoutHeader = UI.label({
		LayoutOrder = 5,
		Size = UDim2.new(1, 0, 0, 14),
		Text = Locale.T("Room.LoadoutLabel"),
		TextSize = 11,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.TextDim,
		Parent = ctrlCol,
	})
	local loadoutCard = UI.panel({
		LayoutOrder = 6,
		Size = UDim2.new(1, 0, 0, 84),
		BackgroundColor3 = Color3.fromRGB(14, 16, 24),
		Parent = ctrlCol,
	})
	UI.padding(loadoutCard, 5)
	UI.list(loadoutCard, 4)

	-- Style Slot Quick Switcher
	local styleSwitchRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		Parent = loadoutCard,
	})
	local prevSlotBtn = UI.button({
		Size = UDim2.fromOffset(26, 22),
		Text = "◀",
		TextSize = 12,
		Parent = styleSwitchRow,
	})
	roomStyleLabel = UI.label({
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -60, 1, 0),
		Text = "",
		TextSize = 11,
		Font = UI.FontMono,
		TextColor3 = Colors.AccentCyan,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = styleSwitchRow,
	})
	local nextSlotBtn = UI.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(26, 22),
		Text = "▶",
		TextSize = 12,
		Parent = styleSwitchRow,
	})
	local function cycleStyleSlot(delta: number)
		local maxSlots = GameConfigs.StyleSlots.UnlockedSlots or 3
		local curSlot = tonumber(player:GetAttribute("ActiveStyleSlot")) or 1
		local nextSlot = ((curSlot - 1 + delta) % maxSlots) + 1
		Sfx.play("UI_Click")
		task.spawn(function()
			Remotes.Functions.SetActiveStyleSlot:InvokeServer(nextSlot)
		end)
	end
	prevSlotBtn.Activated:Connect(function() cycleStyleSlot(-1) end)
	nextSlotBtn.Activated:Connect(function() cycleStyleSlot(1) end)

	-- Killer Quick Switcher
	local killerSwitchRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		Parent = loadoutCard,
	})
	local prevKillerBtn = UI.button({
		Size = UDim2.fromOffset(26, 22),
		Text = "◀",
		TextSize = 12,
		Parent = killerSwitchRow,
	})
	roomKillerLabel = UI.label({
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -60, 1, 0),
		Text = "",
		TextSize = 11,
		Font = UI.FontMono,
		TextColor3 = Colors.Killer,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = killerSwitchRow,
	})
	local nextKillerBtn = UI.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(26, 22),
		Text = "▶",
		TextSize = 12,
		Parent = killerSwitchRow,
	})
	local function cycleKiller(delta: number)
		local cur = attrText("EquippedKiller", "Random")
		local curIdx = table.find(killerQuickOrder, cur) or 1
		local nextIdx = ((curIdx - 1 + delta) % #killerQuickOrder) + 1
		Sfx.play("UI_Click")
		task.spawn(function()
			Remotes.Functions.EquipKiller:InvokeServer(killerQuickOrder[nextIdx])
		end)
	end
	prevKillerBtn.Activated:Connect(function() cycleKiller(-1) end)
	nextKillerBtn.Activated:Connect(function() cycleKiller(1) end)

	roomWardrobeBtn = UI.button({
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 22),
		Text = Locale.T("Room.FullWardrobe"),
		TextSize = 11,
		Font = UI.FontMono,
		BackgroundColor3 = Color3.fromRGB(46, 28, 72),
		TextColor3 = Color3.fromRGB(220, 180, 255),
		Parent = loadoutCard,
	})
	roomWardrobeBtn.Activated:Connect(function()
		openTab("Wardrobe")
	end)

	-- BIG READY / UNREADY BUTTON
	roomReadyBtn = UI.button({
		LayoutOrder = 7,
		Size = UDim2.new(1, 0, 0, 40),
		Text = `✔  {Locale.T("Room.ReadyBtn")}`,
		TextSize = 17,
		Font = UI.FontMono,
		BackgroundColor3 = Color3.fromRGB(28, 148, 82),
		TextColor3 = Color3.new(1, 1, 1),
		Parent = ctrlCol,
	})
	UI.stroke(roomReadyBtn, OSD_GREEN, 2, 0.15)
	roomReadyBtn.Activated:Connect(function()
		Sfx.play("UI_Click")
		Remotes.Events.ToggleLobbyReady:FireServer(not localLobbyReady, selectedMode, selectedRole)
	end)

	-- Compact status + rank summary
	statusLabel = UI.label({
		LayoutOrder = 8,
		Size = UDim2.new(1, 0, 0, 16),
		Text = "",
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = UI.FontRegular,
		TextColor3 = Colors.AccentCyan,
		Parent = ctrlCol,
	})
	playStatsLabel = UI.label({
		LayoutOrder = 9,
		Size = UDim2.new(1, 0, 0, 24),
		Text = "",
		TextSize = 10,
		Font = UI.FontMono,
		TextColor3 = Colors.TextDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = ctrlCol,
	})

	-- Footer row: [WALK IN 3D LOBBY] + [INVITE FRIENDS]
	local footerRow = UI.apply(Instance.new("Frame"), {
		LayoutOrder = 10,
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		Parent = ctrlCol,
	})
	UI.list(footerRow, 8, Enum.FillDirection.Horizontal)
	roomWalk3DBtn = UI.button({
		LayoutOrder = 1,
		Size = UDim2.new(0.58, -4, 1, 0),
		Text = Locale.T("Room.Walk3D"),
		TextSize = 12,
		Font = UI.FontMono,
		BackgroundColor3 = Color3.fromRGB(34, 42, 56),
		TextColor3 = OSD_WHITE,
		Parent = footerRow,
	})
	roomWalk3DBtn.Activated:Connect(function()
		openTab(nil)
	end)
	roomInviteBtn = UI.button({
		LayoutOrder = 2,
		Size = UDim2.new(0.42, -4, 1, 0),
		Text = Locale.T("Lobby.InviteFriends"),
		TextSize = 11,
		Font = UI.FontMono,
		BackgroundColor3 = Color3.fromRGB(40, 70, 150),
		Parent = footerRow,
	})
	roomInviteBtn.Activated:Connect(function()
		task.spawn(function()
			local ok, canInvite = pcall(function()
				return SocialService:CanSendGameInviteAsync(player)
			end)
			if ok and canInvite then
				pcall(function()
					SocialService:PromptGameInvite(player)
				end)
			else
				statusLabel.Text = "Invites are not available on this account right now."
			end
		end)
	end)

	-- Live Roster & Mini-Bar Renderer (Concept 1)
	refreshLobbyRoomUI = function()
		if roomRosterScroll == nil then
			return
		end
		local snap = cachedRoomSnapshot
		local playersList: { { [string]: any } } = if snap and type(snap.Players) == "table" then snap.Players else {}
		local maxPlayers = if snap and type(snap.MaxPlayers) == "number" then snap.MaxPlayers else 7
		local minToStart = if snap and type(snap.MinToStart) == "number" then snap.MinToStart else 2
		local totalCount = #playersList
		local readyCount = if snap and type(snap.ReadyCount) == "number" then snap.ReadyCount else 0
		local countdown = if snap and type(snap.CountdownSeconds) == "number" then snap.CountdownSeconds else nil
		local allReady = snap ~= nil and snap.AllReady == true
		local launching = snap ~= nil and snap.Launching == true
		local studioPrev = snap ~= nil and snap.StudioPreview == true
		if snap ~= nil and type(snap.Privacy) == "string" then
			lobbyPrivacy = snap.Privacy
		end
		if snap ~= nil and type(snap.HostUserId) == "number" then
			lobbyHostUserId = snap.HostUserId
		end

		-- Fallback local entry before first server broadcast arrives
		if totalCount == 0 then
			totalCount = 1
			readyCount = if localLobbyReady then 1 else 0
			lobbyHostUserId = player.UserId
			playersList = {
				{
					UserId = player.UserId,
					DisplayName = player.DisplayName,
					Role = selectedRole,
					Ready = localLobbyReady,
					EquippedStyle = attrText("EquippedStyle", "Speedster_Default"),
					EquippedKiller = attrText("EquippedKiller", "Random"),
					SurvivorRank = attrText("SurvivorRank", "C"),
					KillerRank = attrText("KillerRank", "C"),
				},
			}
		end

		-- Sync local ready flag from authoritative snapshot
		for _, entry in playersList do
			if entry.UserId == player.UserId then
				localLobbyReady = entry.Ready == true
				break
			end
		end

		-- Update static labels (for instant EN/RU switch!)
		local accessBadge = if lobbyPrivacy == "Friends"
			then Locale.T("Room.AccessBadgeFriends")
			elseif lobbyPrivacy == "Closed" then Locale.T("Room.AccessBadgeClosed")
			else Locale.T("Room.AccessBadgeOpen")
		roomRosterHeader.Text = `{Locale.T("Room.PlayersHeader")} ({totalCount}/{maxPlayers})  ·  {accessBadge}`
		roomPrivacyHeader.Text = Locale.T("Room.PrivacyLabel")
		for pId, pBtn in privacyButtons do
			local active = pId == lobbyPrivacy
			pBtn.Text = Locale.T(`Room.Privacy{pId}`)
			if active then
				pBtn.BackgroundColor3 = if pId == "Open"
					then Color3.fromRGB(28, 132, 72)
					elseif pId == "Friends" then Color3.fromRGB(28, 108, 152)
					else Color3.fromRGB(162, 34, 48)
				pBtn.TextColor3 = Color3.new(1, 1, 1)
			else
				pBtn.BackgroundColor3 = Colors.PanelLight
				pBtn.TextColor3 = Colors.TextDim
			end
		end
		roomRoleHeader.Text = Locale.T("Room.RoleLabel")
		roomModeHeader.Text = Locale.T("Room.ModeLabel")
		roomLoadoutHeader.Text = Locale.T("Room.LoadoutLabel")
		roomWardrobeBtn.Text = Locale.T("Room.FullWardrobe")
		roomWalk3DBtn.Text = Locale.T("Room.Walk3D")
		roomInviteBtn.Text = Locale.T("Lobby.InviteFriends")

		local activeSlot = tonumber(player:GetAttribute("ActiveStyleSlot")) or 1
		roomStyleLabel.Text = `{Locale.T("Room.SlotPrefix")} {activeSlot}: {styleName(attrText("EquippedStyle", ""))}`
		roomKillerLabel.Text = `{Locale.T("Room.KillerPick")}: {killerDisplayName(attrText("EquippedKiller", "Random"))}`

		-- Update Ready buttons (both inside CRT Room AND on 3D Mini-Bar!)
		if localLobbyReady then
			roomReadyBtn.Text = `✕  {Locale.T("Room.UnreadyBtn")}`
			roomReadyBtn.BackgroundColor3 = Color3.fromRGB(162, 34, 48)
			miniReadyBtn.Text = `✔ {Locale.T("Room.StatusReady")}`
			miniReadyBtn.BackgroundColor3 = Color3.fromRGB(32, 152, 82)
		else
			roomReadyBtn.Text = `✔  {Locale.T("Room.ReadyBtn")}`
			roomReadyBtn.BackgroundColor3 = Color3.fromRGB(28, 148, 82)
			miniReadyBtn.Text = Locale.T("Room.ReadyBtn")
			miniReadyBtn.BackgroundColor3 = Color3.fromRGB(48, 56, 72)
		end
		miniOpenBtn.Text = Locale.T("Room.MiniOpen")
		miniLangBtn.Text = Locale.T("Lang.Short")

		-- Update Countdown / Banner + Mini-Bar status
		if launching then
			roomBannerLabel.Text = Locale.T("Room.Launching")
			roomBannerLabel.TextColor3 = OSD_GREEN
			miniStatusLabel.Text = Locale.T("Room.Launching")
			miniStatusLabel.TextColor3 = OSD_GREEN
		elseif studioPrev and localLobbyReady then
			roomBannerLabel.Text = Locale.T("Room.StudioPreview")
			roomBannerLabel.TextColor3 = Colors.Gold
			miniStatusLabel.Text = Locale.F("Room.MiniHeader", { total = totalCount, max = maxPlayers, ready = readyCount })
			miniStatusLabel.TextColor3 = OSD_GREEN
		elseif countdown ~= nil then
			roomBannerLabel.Text = if allReady
				then Locale.F("Room.AllReadyCountdown", { sec = countdown })
				else Locale.F("Room.FillCountdown", { sec = countdown })
			roomBannerLabel.TextColor3 = if allReady then OSD_GREEN else Colors.Gold
			miniStatusLabel.Text = Locale.F("Room.MiniCountdown", { sec = countdown, ready = readyCount, total = totalCount })
			miniStatusLabel.TextColor3 = OSD_GREEN
		else
			roomBannerLabel.Text = Locale.F("Room.WaitMore", { ready = readyCount, min = minToStart })
			roomBannerLabel.TextColor3 = Colors.AccentCyan
			miniStatusLabel.Text = Locale.F("Room.MiniHeader", { total = totalCount, max = maxPlayers, ready = readyCount })
			miniStatusLabel.TextColor3 = OSD_WHITE
		end

		-- Rebuild 7 player slot cards cleanly
		for _, child in roomRosterScroll:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		for slotIdx = 1, maxPlayers do
			local entry = playersList[slotIdx]
			if entry ~= nil then
				local isReady = entry.Ready == true
				local isKillerRole = entry.Role == "Killer"
				local isSelf = entry.UserId == player.UserId
				local card = UI.panel({
					LayoutOrder = slotIdx,
					Size = UDim2.new(1, -6, 0, 50),
					BackgroundColor3 = if isReady then Color3.fromRGB(18, 34, 28) else Color3.fromRGB(18, 20, 28),
					Parent = roomRosterScroll,
				})
				UI.stroke(card, if isReady then OSD_GREEN elseif isSelf then Colors.AccentCyan else Colors.BorderDim, 1.3, 0.25)

				-- Avatar Headshot
				local avatar = UI.apply(Instance.new("ImageLabel"), {
					Position = UDim2.fromOffset(6, 5),
					Size = UDim2.fromOffset(40, 40),
					BackgroundColor3 = Color3.fromRGB(26, 28, 38),
					Image = `rbxthumb://type=AvatarHeadShot&id={tostring(entry.UserId)}&w=100&h=100`,
					Parent = card,
				})
				UI.corner(avatar, 6)

				-- Player Name + (YOU) + ★ HOST
				local dispName = tostring(entry.DisplayName or entry.Name or "Player")
				if isSelf then
					dispName ..= ` ({Locale.T("Common.You")})`
				end
				if lobbyHostUserId ~= 0 and entry.UserId == lobbyHostUserId then
					dispName ..= ` ★ {Locale.T("Room.HostTag")}`
				end
				UI.label({
					Position = UDim2.fromOffset(54, 4),
					Size = UDim2.new(1, -152, 0, 20),
					Text = dispName,
					TextSize = 14,
					Font = UI.FontMono,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = if isSelf then Colors.Gold else OSD_WHITE,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Parent = card,
				})

				-- Role + Loadout + Rank subtitle
				local roleLabelStr = if isKillerRole then Locale.T("Common.Killer") else Locale.T("Common.Survivor")
				local loadStr = if isKillerRole
					then killerDisplayName(tostring(entry.EquippedKiller or "Random"))
					else styleName(tostring(entry.EquippedStyle or ""))
				local rankStr = if isKillerRole
					then tostring(entry.KillerRank or "C")
					else tostring(entry.SurvivorRank or "C")
				UI.label({
					Position = UDim2.fromOffset(54, 24),
					Size = UDim2.new(1, -152, 0, 20),
					Text = `{roleLabelStr} · {loadStr}  [{rankStr}]`,
					TextSize = 11,
					Font = UI.FontRegular,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = if isKillerRole then OSD_RED else Colors.AccentCyan,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Parent = card,
				})

				-- READY / NOT READY Badge
				local badge = UI.panel({
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -8, 0.5, 0),
					Size = UDim2.fromOffset(88, 28),
					BackgroundColor3 = if isReady then Color3.fromRGB(24, 138, 72) else Color3.fromRGB(48, 42, 34),
					Parent = card,
				})
				UI.label({
					Size = UDim2.fromScale(1, 1),
					Text = if isReady then `✔ {Locale.T("Room.StatusReady")}` else Locale.T("Room.StatusWaiting"),
					TextSize = 11,
					Font = UI.FontMono,
					TextColor3 = if isReady then Color3.new(1, 1, 1) else Color3.fromRGB(220, 195, 135),
					Parent = badge,
				})
			else
				local emptyCard = UI.panel({
					LayoutOrder = slotIdx,
					Size = UDim2.new(1, -6, 0, 38),
					BackgroundColor3 = Color3.fromRGB(12, 13, 19),
					BackgroundTransparency = 0.25,
					Parent = roomRosterScroll,
				})
				UI.stroke(emptyCard, Color3.fromRGB(54, 58, 72), 1, 0.65)
				UI.label({
					Position = UDim2.fromOffset(12, 0),
					Size = UDim2.new(1, -24, 1, 0),
					Text = `0{slotIdx}  —  {Locale.T("Room.OpenSlot")}`,
					TextSize = 11,
					Font = UI.FontMono,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = Color3.fromRGB(98, 104, 122),
					Parent = emptyCard,
				})
			end
		end
		roomRosterScroll.CanvasSize = UDim2.fromOffset(0, maxPlayers * 56)
	end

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
		Text = "Ready to roll!",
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

	-- Once Coins can be bought with Robux, spins bought with Coins are paid random items:
	-- hide the buy row where they are restricted (the server refuses them there too).
	local coinsForSale = false
	for _, product in GameConfigs.DevProducts do
		if product.Id > 0 and (product.Reward.Coins or 0) > 0 then
			coinsForSale = true
		end
	end
	if coinsForSale then
		task.spawn(function()
			local ok, policy = pcall(function()
				return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(player)
			end)
			local restricted = not ok or type(policy) ~= "table" or (policy :: any).ArePaidRandomItemsRestricted == true
			buyRow.Visible = not restricted
		end)
	end

	-- Odds are always on screen before any spin (Roblox paid random item policy).
	UI.label({
		LayoutOrder = 6,
		Size = UDim2.new(1, 0, 0, 46),
		Text = `ODDS  NORMAL: {oddsLine(false)}\nLUCKY: {oddsLine(true)}  ·  Mythic guaranteed by spin {GameConfigs.Gacha.MythicPity}`,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.TextDim,
		Font = UI.FontMono,
		Parent = gachaPage,
	})

	-- Coin packs (developer products). Only products with a real id are shown.
	local packs: { { Key: string, Config: GameConfigs.DevProductConfig } } = {}
	for key, product in GameConfigs.DevProducts do
		if product.Id > 0 then
			table.insert(packs, { Key = key, Config = product })
		end
	end
	table.sort(packs, function(a, b)
		return a.Config.Order < b.Config.Order
	end)
	if #packs > 0 then
		local packRow = UI.apply(Instance.new("Frame"), {
			LayoutOrder = 7,
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundTransparency = 1,
			Parent = gachaPage,
		})
		UI.list(packRow, 10, Enum.FillDirection.Horizontal)
		for index, pack in packs do
			local packButton = UI.button({
				LayoutOrder = index,
				Size = UDim2.new(1 / #packs, -7, 1, 0),
				Text = string.upper(pack.Config.Name),
				TextSize = 13,
				BackgroundColor3 = Color3.fromRGB(150, 110, 20),
				Parent = packRow,
			})
			task.spawn(function()
				local ok, info = pcall(function()
					return MarketplaceService:GetProductInfoAsync(pack.Config.Id, Enum.InfoType.Product)
				end)
				if ok and type(info) == "table" and type((info :: any).PriceInRobux) == "number" then
					packButton.Text = `{string.upper(pack.Config.Name)}  ·  R$ {(info :: any).PriceInRobux}`
				end
			end)
			packButton.Activated:Connect(function()
				Sfx.play("UI_Click")
				MarketplaceService:PromptProductPurchase(player, pack.Config.Id)
			end)
		end
	end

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
	-- One column per style slot plus one for the killer picker.
	local slotColumns = GameConfigs.Data.StyleSlotCount + 1
	for slot = 1, GameConfigs.Data.StyleSlotCount do
		local slotBtn = UI.button({
			LayoutOrder = slot,
			Size = UDim2.new(1 / slotColumns, -4, 1, 0),
			Text = `SLOT {slot}`,
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = slotRow,
		})
		slotBtn.Activated:Connect(function()
			wardrobeMode = "Survivor"
			local ok, err = Remotes.Functions.SetActiveStyleSlot:InvokeServer(slot)
			if ok == true then
				Sfx.play("UI_Click")
				wardrobeInfoLabel.Text = `Active load slot set to Slot {slot}`
				wardrobeInfoLabel.TextColor3 = Colors.AccentCyan
				refreshSlotButtons()
				rebuildWardrobeList()
			else
				Sfx.play("UI_Error")
				wardrobeInfoLabel.Text = ERROR_TEXT[tostring(err)] or tostring(err or "Failed")
				wardrobeInfoLabel.TextColor3 = Colors.Bad
			end
		end)
		table.insert(slotButtons, slotBtn)
	end
	local killerBtn = UI.button({
		LayoutOrder = GameConfigs.Data.StyleSlotCount + 1,
		Size = UDim2.new(1 / slotColumns, -4, 1, 0),
		Text = "KILLER: RANDOM",
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = slotRow,
	})
	killerModeBtn = killerBtn
	killerBtn.Activated:Connect(function()
		Sfx.play("UI_Click")
		wardrobeMode = "Killer"
		selectedPreviewKiller = tostring(player:GetAttribute("EquippedKiller") or "Random")
		wardrobeInfoLabel.Text = Locale.T("Wardrobe.HintKiller")
		wardrobeInfoLabel.TextColor3 = Colors.TextDim
		refreshSlotButtons()
		rebuildWardrobeList()
	end)

	wardrobeInfoLabel = UI.label({
		Position = UDim2.fromOffset(0, 36),
		Size = UDim2.new(1, 0, 0, 18),
		Text = Locale.T("Wardrobe.HintSurvivor"),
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
		Size = UDim2.new(1, 0, 0.40, 0),
		BackgroundColor3 = Color3.fromRGB(16, 18, 28),
		BackgroundTransparency = 0.1,
		LightDirection = Vector3.new(-1, -1, -1),
		Ambient = Color3.fromRGB(165, 175, 200),
		LightColor = Color3.fromRGB(255, 250, 245),
		Parent = previewCol,
	})
	UI.corner(previewViewport, 6)
	previewEmblem = UI.apply(Instance.new("ImageLabel"), {
		Name = "PreviewEmblem",
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.fromOffset(38, 38),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 4,
		Parent = previewViewport,
	})
	previewWorld = Instance.new("WorldModel")
	previewWorld.Parent = previewViewport
	local vpCam = Instance.new("Camera")
	vpCam.FieldOfView = 42
	vpCam.CFrame = DEFAULT_PREVIEW_CAM
	vpCam.Parent = previewViewport
	previewCam = vpCam
	previewViewport.CurrentCamera = vpCam

	previewNameLabel = UI.label({
		Position = UDim2.new(0, 0, 0.41, 0),
		Size = UDim2.new(1, 0, 0, 20),
		Text = "Speedster",
		TextSize = 16,
		Parent = previewCol,
	})
	previewMetaLabel = UI.label({
		Position = UDim2.new(0, 0, 0.41, 20),
		Size = UDim2.new(1, 0, 0, 15),
		Text = "COMMON • Runner",
		TextSize = 11,
		Font = UI.FontMono,
		TextColor3 = Colors.TextDim,
		Parent = previewCol,
	})
	previewSkillsScroll = UI.apply(Instance.new("ScrollingFrame"), {
		Position = UDim2.new(0, 0, 0.41, 38),
		Size = UDim2.new(1, 0, 0.59, -78),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Colors.AccentCyan,
		Parent = previewCol,
	}) :: ScrollingFrame
	UI.list(previewSkillsScroll, 5)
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
		if wardrobeMode == "Killer" then
			local killerId = selectedPreviewKiller
			local ok, err = Remotes.Functions.EquipKiller:InvokeServer(killerId)
			if ok == true then
				Sfx.play("UI_Purchase")
				local cfg = GameConfigs.Killers[killerId]
				wardrobeInfoLabel.Text = if cfg then `You play {cfg.DisplayName} in Casual matches.` else "You play a random killer."
				wardrobeInfoLabel.TextColor3 = Colors.Good
			else
				Sfx.play("UI_Error")
				wardrobeInfoLabel.Text = ERROR_TEXT[tostring(err)] or tostring(err or "Failed")
				wardrobeInfoLabel.TextColor3 = Colors.Bad
			end
			return -- the EquippedKiller attribute change refreshes the list
		end
		local slot = tonumber(player:GetAttribute("ActiveStyleSlot")) or 1
		local ok, err = Remotes.Functions.EquipStyle:InvokeServer(slot, selectedPreviewStyle)
		if ok == true then
			Sfx.play("UI_Purchase")
			wardrobeInfoLabel.Text = `Equipped {styleName(selectedPreviewStyle)} into Slot {slot}!`
			wardrobeInfoLabel.TextColor3 = Colors.Good
			refreshSlotButtons()
			rebuildWardrobeList()
		else
			Sfx.play("UI_Error")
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
	-- DOSSIER PAGE (Hero & Killer Archive + Skills + Auras + TimeTrial Top)
	----------------------------------------------------------------------------
	local dossierPage = makePage("Dossier")
	local dFilterRow = UI.apply(Instance.new("Frame"), {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		Parent = dossierPage,
	})
	UI.list(dFilterRow, 6, Enum.FillDirection.Horizontal)
	for i, tabSpec in {
		{ Key = "Survivors", Label = "SURVIVORS (10)" },
		{ Key = "Killers", Label = "KILLERS (4)" },
		{ Key = "TimeTrial", Label = "TIME TRIAL TOP" },
	} do
		local btn = UI.button({
			LayoutOrder = i,
			Size = UDim2.new(1 / 3, -4, 1, 0),
			Text = tabSpec.Label,
			TextSize = 12,
			Font = UI.FontMono,
			Parent = dFilterRow,
		})
		btn.Activated:Connect(function()
			Sfx.play("UI_ChannelClick")
			dossierMode = tabSpec.Key :: any
			refreshDossierPage()
		end)
		dossierTabBtns[tabSpec.Key] = btn
	end

	dossierRosterScroll = UI.apply(Instance.new("ScrollingFrame"), {
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(0.38, -6, 1, -40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 5,
		Parent = dossierPage,
	})
	UI.list(dossierRosterScroll, 6)

	dossierDetailScroll = UI.apply(Instance.new("ScrollingFrame"), {
		Position = UDim2.new(0.38, 6, 0, 40),
		Size = UDim2.new(0.62, -6, 1, -40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 5,
		Parent = dossierPage,
	})
	UI.list(dossierDetailScroll, 6)

	Sfx.preload({
		"UI_Click", "UI_ChannelClick", "UI_OpenChannel", "UI_Error",
		"UI_Purchase", "UI_QuestComplete", "TT_Checkpoint", "TT_Record", "TT_Go",
	})

	----------------------------------------------------------------------------
	-- Events, Attributes & 3D Preview Spin
	----------------------------------------------------------------------------
	Remotes.Events.QueueStatus.OnClientEvent:Connect(function(status: unknown)
		if type(status) == "table" then
			onQueueStatus(status :: { [string]: any })
		end
	end)

	Remotes.Events.OpenLobbyModal.OnClientEvent:Connect(function(tab: unknown)
		if tab == "Play" or tab == "Gacha" or tab == "Wardrobe" or tab == "Mastery" or tab == "Quests" or tab == "Dossier" then
			openTab(tab :: LobbyTab)
		end
	end)

	Remotes.Events.LobbyRoomUpdate.OnClientEvent:Connect(function(snapshot: unknown)
		if type(snapshot) == "table" then
			cachedRoomSnapshot = snapshot :: { [string]: any }
			refreshLobbyRoomUI()
			refreshPlayBlock(nil)
		end
	end)

	Locale.OnChanged(function()
		refreshChannels()
		refreshOSD()
		refreshDaily()
		refreshPlayBlock(nil)
		refreshPlayPage()
		refreshGachaPage()
		if activeTab == "Wardrobe" then
			wardrobeInfoLabel.Text = if wardrobeMode == "Killer" then Locale.T("Wardrobe.HintKiller") else Locale.T("Wardrobe.HintSurvivor")
			if wardrobeMode == "Killer" then
				updateKillerPreview(selectedPreviewKiller)
			else
				updateWardrobePreview(selectedPreviewStyle)
			end
		elseif activeTab == "Dossier" then
			refreshDossierPage()
		end
		if activeTab ~= nil then
			local index = 1
			for i, channel in CHANNELS do
				if channel.Id == activeTab then
					index = i
				end
			end
			modalTitle.Text = if activeTab == "Play" then Locale.T("Room.Title") else `CH 0{index} · {channelLabel(CHANNELS[index].Id)}`
		end
	end)

	Remotes.Events.QuestProgressUpdated.OnClientEvent:Connect(function(dailyQuests: unknown)
		if type(dailyQuests) == "table" then
			cachedDailyQuests = dailyQuests :: { [string]: any }
			refreshDaily()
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
			if wardrobeMode == "Killer" then
				if name == "EquippedKiller" then
					rebuildKillerList()
				end
			else
				updateWardrobePreview(selectedPreviewStyle)
			end
		elseif activeTab == "Mastery" then
			refreshMasteryPage()
		elseif activeTab == "Quests" then
			refreshQuestsPage()
		end
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		if activeTab == "Wardrobe" and modalFrame.Visible and previewRig ~= nil then
			previewAngle += dt * 0.9
			previewRig:PivotTo(CFrame.new(0, previewPivotY, 0) * CFrame.Angles(0, previewAngle + previewYawOffset, 0))
		end
	end)

	modalFrame.BackgroundColor3 = Color3.new(0, 0, 0)
	modalFrame.BackgroundTransparency = 0.18
	modalStroke.Color = OSD_WHITE
	modalStroke.Transparency = 0.45
	local accent = modalFrame:FindFirstChild("AccentLaser")
	if accent ~= nil and accent:IsA("Frame") then
		accent.BackgroundColor3 = OSD_GREEN
	end
	UI.apply(Instance.new("ImageLabel"), {
		Name = "SwitchStatic",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = GameConfigs.Images.Static,
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(256, 256),
		ZIndex = 40,
		Parent = modalFrame,
	})
	UI.osdify(modalFrame)

	-- Screen-size layout. Phones get a compact OSD: smaller blocks, PLAY moved to
	-- the bottom centre (clear of the thumbstick and the jump button), the prompt
	-- hint on the right, DAILY folded into channel 05, menus scaled to fit.
	local modalScale = Instance.new("UIScale")
	modalScale.Parent = modalFrame
	local chTitleHolder: Instance? = nil
	for _, child in chBlock:GetChildren() do
		if child:IsA("Frame") and child.Position.Y.Offset == 0 then
			chTitleHolder = child
		end
	end
	local function layoutForScreen()
		local vp = workspace.CurrentCamera.ViewportSize
		compactOSD = vp.Y < 600
		local s = if compactOSD then math.clamp(vp.Y / 580, 0.48, 0.92) else math.clamp(math.min(vp.X / 1600, vp.Y / 900), 0.55, 1.3)
		for _, sc in osdScales do
			sc.Scale = s
		end
		for _, child in chBlock:GetChildren() do
			if child:IsA("Frame") and child ~= chTitleHolder then
				child.Visible = not compactOSD
			end
		end
		local chBottom = 64 + (if compactOSD then 40 else 118) * s
		list.AnchorPoint = if compactOSD then Vector2.new(0, 0) else Vector2.new(0, 0.5)
		list.Position = if compactOSD then UDim2.fromOffset(20, chBottom + 6) else UDim2.new(0, 28, 0.5, 20)
		-- Phones: the list hangs under a MENU toggle; the play block goes centred and bigger.
		local wasPhone = phoneMenu
		phoneMenu = TouchLayout.IsTouch()
		if phoneMenu then
			local menuToggle = topStrip:FindFirstChild("MenuToggle") :: Frame
			local top = if compactOSD then chBottom + 6 else 64 + 118 * s + 10
			menuToggle.Position = UDim2.fromOffset(20, top)
			list.AnchorPoint = Vector2.new(0, 0)
			list.Position = UDim2.fromOffset(20, top + 56 * s)
			if not wasPhone then
				menuOpen = false
			end
		end
		applyMenuState()
		layoutPlayBlock(phoneMenu)
		local playScale = play:FindFirstChildOfClass("UIScale")
		if playScale ~= nil and phoneMenu then
			playScale.Scale = math.min(s * 1.15, 1.2)
		end
		refreshOSD()
		lapBlock.Position = UDim2.new(0.5, 0, 0, if compactOSD then 60 + 58 * s else 64)
		if UserInputService.TouchEnabled or phoneMenu then
			play.AnchorPoint = Vector2.new(0.5, 1)
			play.Position = UDim2.new(0.5, 0, 1, -10)
			hintFrame.AnchorPoint = Vector2.new(1, 0.5)
			hintFrame.Position = UDim2.new(1, -28, 0.45, 0)
		else
			play.AnchorPoint = Vector2.new(1, 1)
			play.Position = UDim2.new(1, -28, 1, -30)
			hintFrame.AnchorPoint = Vector2.new(0, 1)
			hintFrame.Position = UDim2.new(0, 28, 1, -30)
		end
		local ms = if compactOSD then math.clamp(vp.Y / 490, 0.52, 1) else 1
		modalScale.Scale = ms
		-- Compact: hang the panel below Roblox's top bar (~60 px) down to the bottom edge.
		modalFrame.AnchorPoint = if compactOSD then Vector2.new(0.5, 1) else Vector2.new(0.5, 0.5)
		modalFrame.Size = if compactOSD then UDim2.new(0.95 / ms, 0, 0, (vp.Y - 68) / ms) else UDim2.new(0.86, 0, 0.72, 0)
		modalFrame.Position = if compactOSD then UDim2.new(0.5, 0, 1, -6) else UDim2.new(0.5, 0, 0.48, 0)
		syncLobbyVisibility()
	end
	layoutForScreen()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(layoutForScreen)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(layoutForScreen)
	player:GetAttributeChangedSignal("ForceTouchUI"):Connect(layoutForScreen)

	refreshTopStrip()
	refreshPlayBlock(nil)
	refreshDaily()
	refreshLobbyRoomUI()
	openTab(nil)
	fetchProfileAsync()
end

return LobbyController
