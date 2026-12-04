--!strict
--[[
	HUDController (client)
	Minimalist DBD-inspired Glitch-Retro Match HUD:
	  - Match timer (30:00) and handicap bar are intentionally HIDDEN for a clean horror HUD
	    (server MatchTimer & HandicapManager continue running silently).
	  - Left sidebar: DBD-style survivor cards (avatar headshot, name, health state + cocoon
	    stage timer bar, ring count).
	  - STRICT CHOSEN RULE: golden icon glow + star badge on the Chosen's sidebar card and
	    world marker are shown ONLY to Survivors (never sent to or rendered for the Killer).
	  - Survivor sees ONLY: sidebar players (+ Chosen), own rings, altar count (0/7), stamina,
	    class/Super ability slots (plus contextual QTE / ping wheel / prompts).
	  - Killer sees ONLY: altar count (0/7), [Q]/[R] archetype ability slots (+ 1v1 Duel HP),
	    and sidebar survivors with health state & ring count (no Chosen mark).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)
local MovementController = require(script.Parent.MovementController)
local SettingsController = require(script.Parent.SettingsController)

type PingType = GameConfigs.PingType
type CooldownSlotHandle = UI.CooldownSlotHandle

type SurvivorCard = {
	UserId: number,
	Root: Frame,
	CardStroke: UIStroke,
	AvatarFrame: Frame,
	AvatarStroke: UIStroke,
	AvatarImage: ImageLabel,
	ChosenStar: TextLabel,
	NameLabel: TextLabel,
	StateLabel: TextLabel,
	RingsLabel: TextLabel,
	CocoonBarBg: Frame,
	CocoonBarFill: Frame,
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
	Healthy = Color3.fromRGB(80, 228, 120),
	Injured = Color3.fromRGB(255, 185, 52),
	Downed = Color3.fromRGB(255, 95, 52),
	Cocooned = Color3.fromRGB(175, 78, 255),
	Eliminated = Color3.fromRGB(115, 118, 132),
	Escaped = Color3.fromRGB(70, 205, 255),
}

local HUDController = {}

local started = false

-- Match state
local matchState = "None"
local survivorUserIds: { number } = {}
local emeraldsRestored = 0
local emeraldsRequired = GameConfigs.Match.EmeraldsRequired
local introEndsAt = 0
local chosenUserId: number? = nil
local superRings = 0
local superMaxRings = 0
local duelHP = 0
local duelMaxHP = 0
local scenario: string? = nil

-- UI refs
local gui: ScreenGui
local hudRoot: Frame
local emeraldIcons: { Frame } = {}
local altarCountLabel: TextLabel

-- Left DBD survivor sidebar
local teamList: Frame
local teamCards: { [number]: SurvivorCard } = {}
local thumbnailCache: { [number]: string } = {}

-- Bottom-left survivor essentials (Rings + Stamina ONLY; hidden for Killer)
local survivorVitalPanel: Frame
local ownRingsLabel: TextLabel
local staminaBar: Frame
local staminaFill: Frame

-- Bottom-right ability dock
local abilityDock: Frame
local survivorSkillSlot: CooldownSlotHandle
local survivorPassiveCard: Frame
local survivorPassiveLabel: TextLabel
local killerPrimarySlot: CooldownSlotHandle
local killerSecondarySlot: CooldownSlotHandle
local killerStealthBadge: TextLabel

-- Showdown (Super form bar + 3 Super ability slots; 1v1 Duel HP bar)
local superBarPanel: Frame
local superFill: Frame
local superRingsLabel: TextLabel
local superAbilityDock: Frame
local superHomingSlot: CooldownSlotHandle
local superBurstSlot: CooldownSlotHandle
local superDashSlot: CooldownSlotHandle
local duelPanel: Frame
local duelFill: Frame
local duelLabel: TextLabel

-- Contextual overlays
local introLabel: TextLabel
local toastList: Frame
local noiseOverlay: Frame
local pingWheel: Frame
local pingOptionLabels: { [string]: TextLabel } = {}
local resultsPanel: Frame? = nil

-- World indicators & class/rescue auras
local chosenBillboard: BillboardGui? = nil
local chosenCharacterConnection: RBXScriptConnection? = nil
local scannerHighlights: { [Instance]: Highlight } = {}
local controllerLinkHighlight: Highlight? = nil
local cocoonAuras: { [Instance]: { Highlight: Highlight, Billboard: BillboardGui, Label: TextLabel } } = {}

-- Ping wheel state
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
		Size = UDim2.new(1, 0, 0, 24),
		Text = text,
		TextSize = 15,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = color or Colors.Text,
		Parent = toastList,
	})
	task.delay(4, function()
		label:Destroy()
	end)
end

local function loadThumbnailAsync(userId: number, img: ImageLabel)
	local cached = thumbnailCache[userId]
	if cached ~= nil then
		img.Image = cached
		return
	end
	task.spawn(function()
		local ok, content = pcall(function()
			return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and type(content) == "string" and content ~= "" then
			thumbnailCache[userId] = content
			if img.Parent ~= nil then
				img.Image = content
			end
		end
	end)
end

--------------------------------------------------------------------------------
-- Build Minimalist DBD-Style HUD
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

	-- Top center: Compact Altars / Emeralds counter ONLY (no timer, no handicap bar)
	local topAltarFrame = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12),
		Size = UDim2.fromOffset(290, 50),
		BackgroundTransparency = 1,
		Parent = hudRoot,
	})
	local emeraldRow = UI.apply(Instance.new("Frame"), {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		Parent = topAltarFrame,
	})
	UI.list(emeraldRow, 10, Enum.FillDirection.Horizontal)
	for index = 1, GameConfigs.Match.EmeraldsRequired do
		local cell = UI.apply(Instance.new("Frame"), {
			LayoutOrder = index,
			Size = UDim2.fromOffset(22, 22),
			BackgroundTransparency = 1,
			Parent = emeraldRow,
		})
		local icon = UI.apply(Instance.new("Frame"), {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(14, 14),
			Rotation = 45,
			BackgroundColor3 = Color3.fromRGB(28, 34, 34),
			BorderSizePixel = 0,
			Parent = cell,
		})
		UI.stroke(icon, Colors.Emerald, 1.5, 0.25)
		table.insert(emeraldIcons, icon)
	end
	altarCountLabel = UI.label({
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 0, 18),
		Text = `ALTARS 0 / {GameConfigs.Match.EmeraldsRequired}`,
		TextSize = 13,
		Font = UI.FontMono,
		TextColor3 = Colors.TextDim,
		Parent = topAltarFrame,
	})

	-- 1v1 Duel Killer HP bar (only visible in Scenario B: Duel)
	duelPanel = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 68),
		Size = UDim2.fromOffset(420, 38),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = hudRoot,
	})
	local _, dFill = UI.bar({ Size = UDim2.new(1, 0, 0, 16), Parent = duelPanel }, Colors.Killer)
	duelFill = dFill
	duelLabel = UI.label({
		Position = UDim2.fromOffset(0, 18),
		Size = UDim2.new(1, 0, 0, 18),
		TextSize = 14,
		Font = UI.FontMono,
		TextColor3 = Colors.Killer,
		Parent = duelPanel,
	})

	-- Left Sidebar (DBD Reference): vertical stack of Survivor cards
	teamList = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.48, 0),
		Size = UDim2.fromOffset(236, 380),
		BackgroundTransparency = 1,
		Parent = hudRoot,
	})
	local teamLayout = UI.list(teamList, 6)
	teamLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	teamLayout.VerticalAlignment = Enum.VerticalAlignment.Center

	-- Bottom-Left (Survivors ONLY): Own Rings + Stamina bar
	survivorVitalPanel = UI.glitchPanel({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -16),
		Size = UDim2.fromOffset(236, 66),
		Parent = hudRoot,
	}, Colors.Gold)
	ownRingsLabel = UI.label({
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -24, 0, 26),
		Text = "O  10 RINGS",
		TextSize = 18,
		Font = UI.FontMono,
		TextColor3 = Colors.Gold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = survivorVitalPanel,
	})
	staminaBar, staminaFill = UI.bar({
		Position = UDim2.fromOffset(12, 42),
		Size = UDim2.new(1, -24, 0, 12),
		Parent = survivorVitalPanel,
	}, Colors.Stamina)

	-- Bottom-Right: Minimalist Graphic Ability Dock (Adapts to Survivor / Killer)
	abilityDock = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(250, 96),
		BackgroundTransparency = 1,
		Parent = hudRoot,
	})

	local slotRow = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(232, 68),
		BackgroundTransparency = 1,
		Parent = abilityDock,
	})
	local slotLayout = UI.list(slotRow, 10, Enum.FillDirection.Horizontal)
	slotLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

	survivorSkillSlot = UI.cooldownSlot(slotRow, "F", "Skill", Colors.AccentCyan)
	survivorSkillSlot.Root.Visible = false

	survivorPassiveCard = UI.glitchPanel({
		Size = UDim2.fromOffset(180, 52),
		Visible = false,
		Parent = slotRow,
	}, Colors.Survivor)
	survivorPassiveLabel = UI.label({
		Position = UDim2.fromOffset(8, 6),
		Size = UDim2.new(1, -16, 1, -12),
		Text = "",
		TextSize = 12,
		TextWrapped = true,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = survivorPassiveCard,
	})

	killerPrimarySlot = UI.cooldownSlot(slotRow, "Q", "Ability 1", Colors.Killer)
	killerPrimarySlot.Root.Visible = false
	killerSecondarySlot = UI.cooldownSlot(slotRow, "R", "Ability 2", Colors.Killer)
	killerSecondarySlot.Root.Visible = false

	killerStealthBadge = UI.badge({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(104, 22),
		Text = "STEALTH",
		TextColor3 = Colors.Text,
		Visible = false,
		Parent = abilityDock,
	}, Color3.fromRGB(90, 28, 130))

	-- Showdown Super Form Bar & 3 Super Ability Slots (bottom center)
	superBarPanel = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.fromOffset(380, 114),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = hudRoot,
	})
	local _, sFill = UI.bar({ Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 14), Parent = superBarPanel }, Colors.Gold)
	superFill = sFill
	superRingsLabel = UI.label({
		Position = UDim2.fromOffset(0, 16),
		Size = UDim2.new(1, 0, 0, 18),
		TextSize = 14,
		Font = UI.FontMono,
		TextColor3 = Colors.Gold,
		Parent = superBarPanel,
	})
	superAbilityDock = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 0, 68),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = superBarPanel,
	})
	UI.list(superAbilityDock, 10, Enum.FillDirection.Horizontal)
	superHomingSlot = UI.cooldownSlot(superAbilityDock, "LMB", "Homing Strike", Colors.Gold)
	superBurstSlot = UI.cooldownSlot(superAbilityDock, "Q", "Chaos Burst", Colors.Gold)
	superDashSlot = UI.cooldownSlot(superAbilityDock, "E", "Aura Dash (-3)", Colors.Gold)

	-- Center intro countdown (only during 5s start)
	introLabel = UI.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.38),
		Size = UDim2.fromOffset(500, 64),
		TextSize = 44,
		Font = UI.FontMono,
		Visible = false,
		Parent = hudRoot,
	})

	-- Toasts (top right, transient events only)
	toastList = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 16),
		Size = UDim2.fromOffset(380, 140),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	local toastLayout = UI.list(toastList, 2)
	toastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

	-- Signal Jam static flicker overlay
	noiseOverlay = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 50,
		Active = false,
		Parent = gui,
	})

	-- Ping Wheel (contextual: only when holding G as Survivor)
	pingWheel = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(250, 250),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 30,
		Parent = gui,
	})
	local types = GameConfigs.Pings.Types
	for index, pingType in types do
		local angle = math.rad((index - 1) * (360 / #types) - 90)
		local option = UI.label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, math.cos(angle) * 88, 0.5, math.sin(angle) * 88),
			Size = UDim2.fromOffset(112, 30),
			BackgroundColor3 = Colors.Panel,
			BackgroundTransparency = 0.25,
			Text = PING_LABELS[pingType] or pingType,
			TextSize = 13,
			Font = UI.FontMono,
			TextColor3 = PING_COLORS[pingType] or Colors.Text,
			ZIndex = 31,
			Parent = pingWheel,
		})
		UI.corner(option, 6)
		UI.stroke(option, PING_COLORS[pingType] or Colors.BorderDim, 1.5, 0.35)
		pingOptionLabels[pingType] = option
	end
end

--------------------------------------------------------------------------------
-- DBD-Style Left Survivor Sidebar
--------------------------------------------------------------------------------

local function refreshCard(card: SurvivorCard)
	local targetPlayer = Players:GetPlayerByUserId(card.UserId)
	local stateColor = STATE_COLORS[card.State] or Colors.Text
	local showChosen = not isKiller() and chosenUserId == card.UserId

	card.ChosenStar.Visible = showChosen
	card.AvatarStroke.Color = if showChosen then Colors.Chosen else stateColor
	card.AvatarStroke.Thickness = if showChosen then 2.5 else 1.5
	card.CardStroke.Color = if showChosen then Colors.Chosen else Colors.BorderDim
	card.CardStroke.Transparency = if showChosen then 0.05 else 0.55

	card.NameLabel.Text = nameOf(card.UserId)
	card.NameLabel.TextColor3 = if showChosen then Colors.Chosen else Colors.Text

	-- Health state + cocoon countdown
	local stateText = card.State
	if card.State == "Cocooned" and card.CocoonEndsAt > 0 then
		local left = math.max(0, card.CocoonEndsAt - serverNow())
		stateText = `COCOON {math.ceil(left)}s`
		card.CocoonBarBg.Visible = true
		local ratio = math.clamp(left / GameConfigs.Health.CocoonStageSeconds, 0, 1)
		card.CocoonBarFill.Size = UDim2.fromScale(ratio, 1)
	else
		card.CocoonBarBg.Visible = false
	end
	card.StateLabel.Text = string.upper(stateText)
	card.StateLabel.TextColor3 = stateColor

	-- Ring count (visible to BOTH Survivors and Killer)
	local ringsVal = if targetPlayer then targetPlayer:GetAttribute("Rings") else 0
	local ringCount = if type(ringsVal) == "number" then ringsVal else 0
	if card.State == "Eliminated" or card.State == "Escaped" then
		card.RingsLabel.Text = "-"
		card.RingsLabel.TextColor3 = Colors.TextDim
	else
		card.RingsLabel.Text = `O {ringCount}`
		card.RingsLabel.TextColor3 = if ringCount > 0 then Colors.Gold else Colors.Bad
	end
end

local function rebuildTeam()
	for _, card in teamCards do
		card.Root:Destroy()
	end
	table.clear(teamCards)

	for order, userId in survivorUserIds do
		local target = Players:GetPlayerByUserId(userId)
		local initialState = if target then tostring(target:GetAttribute("HealthState") or "Healthy") else "Healthy"

		local root = UI.panel({
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 54),
			BackgroundTransparency = 0.16,
			Parent = teamList,
		})
		local cardStroke = UI.stroke(root, Colors.BorderDim, 1.5, 0.55)

		-- DBD Portrait Box
		local avatarFrame = UI.apply(Instance.new("Frame"), {
			Position = UDim2.fromOffset(6, 5),
			Size = UDim2.fromOffset(44, 44),
			BackgroundColor3 = Colors.Background,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = root,
		})
		UI.corner(avatarFrame, 5)
		local avatarStroke = UI.stroke(avatarFrame, Colors.Good, 1.5)

		local avatarImg = UI.apply(Instance.new("ImageLabel"), {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Crop,
			Parent = avatarFrame,
		})
		loadThumbnailAsync(userId, avatarImg)

		-- Golden Star Badge on icon corner (ONLY visible to Survivors for the Chosen!)
		local chosenStar = UI.badge({
			Position = UDim2.fromOffset(2, 2),
			Size = UDim2.fromOffset(18, 18),
			Text = "★",
			TextSize = 13,
			TextColor3 = Colors.Background,
			Visible = false,
			ZIndex = 4,
			Parent = avatarFrame,
		}, Colors.Chosen)

		local nameLabel = UI.label({
			Position = UDim2.fromOffset(58, 6),
			Size = UDim2.new(1, -114, 0, 18),
			Text = nameOf(userId),
			TextSize = 14,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = root,
		})

		local stateLabel = UI.label({
			Position = UDim2.fromOffset(58, 25),
			Size = UDim2.new(1, -114, 0, 16),
			Text = "HEALTHY",
			TextSize = 11,
			Font = UI.FontMono,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = root,
		})

		local ringsLabel = UI.label({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(46, 24),
			Text = "O 10",
			TextSize = 14,
			Font = UI.FontMono,
			TextColor3 = Colors.Gold,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = root,
		})

		local cocoonBg, cocoonFill = UI.bar({
			Position = UDim2.fromOffset(58, 44),
			Size = UDim2.new(1, -66, 0, 5),
			Visible = false,
			Parent = root,
		}, STATE_COLORS.Cocooned)

		local card: SurvivorCard = {
			UserId = userId,
			Root = root,
			CardStroke = cardStroke,
			AvatarFrame = avatarFrame,
			AvatarStroke = avatarStroke,
			AvatarImage = avatarImg,
			ChosenStar = chosenStar,
			NameLabel = nameLabel,
			StateLabel = stateLabel,
			RingsLabel = ringsLabel,
			CocoonBarBg = cocoonBg,
			CocoonBarFill = cocoonFill,
			State = initialState,
			CocoonEndsAt = 0,
		}
		teamCards[userId] = card
		refreshCard(card)
	end
end

--------------------------------------------------------------------------------
-- Hidden Chosen (Survivors ONLY; Killer NEVER sees it)
--------------------------------------------------------------------------------

local function clearChosenBillboard()
	if chosenCharacterConnection ~= nil then
		chosenCharacterConnection:Disconnect()
		chosenCharacterConnection = nil
	end
	if chosenBillboard ~= nil then
		chosenBillboard:Destroy()
		chosenBillboard = nil
	end
end

local function attachChosenMarker(character: Model)
	if isKiller() then
		return
	end
	local head = character:WaitForChild("Head", 5)
	if head == nil or not head:IsA("BasePart") then
		return
	end
	if chosenBillboard ~= nil then
		chosenBillboard:Destroy()
	end
	local billboard = UI.apply(Instance.new("BillboardGui"), {
		Name = "ChosenMarker",
		Adornee = head,
		AlwaysOnTop = true,
		Size = UDim2.fromOffset(130, 32),
		StudsOffset = Vector3.new(0, 2.5, 0),
		LightInfluence = 0,
		Parent = head,
	})
	UI.label({
		Size = UDim2.fromScale(1, 1),
		Text = "★ CHOSEN",
		TextColor3 = Colors.Chosen,
		TextSize = 17,
		Font = UI.FontMono,
		TextStrokeTransparency = 0.1,
		Parent = billboard,
	})
	chosenBillboard = billboard
end

local function setChosen(userId: number?)
	clearChosenBillboard()
	if isKiller() then
		chosenUserId = nil
		return
	end
	local changed = userId ~= chosenUserId
	chosenUserId = userId

	if userId ~= nil then
		if userId == player.UserId then
			if changed then
				UI.flash(gui, "★ YOU ARE THE CHOSEN", Colors.Chosen, 3.5, 0.25)
			end
		else
			local chosenPlayer = Players:GetPlayerByUserId(userId)
			if chosenPlayer ~= nil then
				if chosenPlayer.Character ~= nil then
					task.spawn(attachChosenMarker, chosenPlayer.Character)
				end
				chosenCharacterConnection = chosenPlayer.CharacterAdded:Connect(function(character: Model)
					if chosenUserId == userId and not isKiller() then
						attachChosenMarker(character)
					end
				end)
			end
		end
	end

	for _, card in teamCards do
		refreshCard(card)
	end
end

--------------------------------------------------------------------------------
-- Team Pings (Survivors only)
--------------------------------------------------------------------------------

local function mouseWorldPosition(): Vector3
	local camera = workspace.CurrentCamera
	if camera == nil then
		return Vector3.zero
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
	local angle = math.deg(math.atan2(offset.Y, offset.X)) + 90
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
		Parent = workspace.CurrentCamera,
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
		TextSize = 17,
		Font = UI.FontMono,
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
-- Auras, Loud Noise & Match Results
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
		Parent = character,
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

local function clearCocoonAuras()
	for inst, entry in cocoonAuras do
		entry.Highlight:Destroy()
		entry.Billboard:Destroy()
		cocoonAuras[inst] = nil
	end
end

local function clearClassAuras()
	for instance, hl in scannerHighlights do
		hl:Destroy()
		scannerHighlights[instance] = nil
	end
	if controllerLinkHighlight ~= nil then
		controllerLinkHighlight:Destroy()
		controllerLinkHighlight = nil
	end
	clearCocoonAuras()
end

-- DBD-style Void Cocoon aura through walls (Survivors ONLY; suppressed during Signal Jam)
local function updateCocoonAuras()
	if not inMatch() or isKiller() or matchState == "Ended" then
		clearCocoonAuras()
		return
	end
	if workspace:GetAttribute("MatchEvent_AuraRevealEnabled") == 0 then
		clearCocoonAuras()
		return
	end

	local keep: { [Instance]: boolean } = {}
	for _, child in workspace:GetChildren() do
		local userId = child:GetAttribute("CocoonUserId")
		if child:IsA("BasePart") and type(userId) == "number" and userId ~= player.UserId then
			keep[child] = true
			local owner = Players:GetPlayerByUserId(userId)
			local stage = if owner then tonumber(owner:GetAttribute("CocoonStage")) or 1 else 1
			local endsAt = if owner then tonumber(owner:GetAttribute("CocoonEndsAt")) or 0 else 0
			local left = math.max(0, math.ceil(endsAt - serverNow()))
			local auraColor = if stage >= 2 then Color3.fromRGB(235, 35, 70) else Color3.fromRGB(185, 85, 255)

			local entry = cocoonAuras[child]
			if entry == nil then
				local hl = UI.apply(Instance.new("Highlight"), {
					Name = "CocoonRescueAura",
					Adornee = child,
					FillColor = auraColor,
					FillTransparency = 0.55,
					OutlineColor = auraColor,
					DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
					Parent = child,
				})
				local bb = UI.apply(Instance.new("BillboardGui"), {
					Name = "CocoonRescueMarker",
					Adornee = child,
					AlwaysOnTop = true,
					Size = UDim2.fromOffset(148, 36),
					StudsOffset = Vector3.new(0, 4.8, 0),
					LightInfluence = 0,
					Parent = child,
				})
				local lbl = UI.label({
					Size = UDim2.fromScale(1, 1),
					Text = "◈ RESCUE",
					TextColor3 = auraColor,
					TextSize = 15,
					Font = UI.FontMono,
					TextStrokeTransparency = 0.05,
					Parent = bb,
				})
				entry = { Highlight = hl, Billboard = bb, Label = lbl }
				cocoonAuras[child] = entry
			end
			entry.Highlight.FillColor = auraColor
			entry.Highlight.OutlineColor = auraColor
			entry.Label.TextColor3 = auraColor
			entry.Label.Text = if left > 0 then `◈ RESCUE ({left}s)` else "◈ RESCUE"
		end
	end

	for inst, entry in cocoonAuras do
		if not keep[inst] or inst.Parent == nil then
			entry.Highlight:Destroy()
			entry.Billboard:Destroy()
			cocoonAuras[inst] = nil
		end
	end
end

local function updateClassAuras()
	if not inMatch() or isKiller() or matchState == "Ended" then
		clearClassAuras()
		return
	end
	if workspace:GetAttribute("MatchEvent_AuraRevealEnabled") == 0 then
		clearClassAuras()
		return
	end

	local survivorClass = player:GetAttribute("SurvivorClass")

	-- Scanner passive: detect uncompleted altars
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

	-- Controller passive: permanent Aura Link to the Chosen (Survivors only)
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

local function showResults(results: { [string]: unknown })
	local existing = resultsPanel
	if existing ~= nil then
		existing:Destroy()
	end
	local outcome = results.Outcome
	local title = if outcome == "Win" then "VICTORY" elseif outcome == "Loss" then "DEFEAT" else "DRAW"
	local accent = if outcome == "Win" then Colors.Good elseif outcome == "Loss" then Colors.Bad else Colors.Gold

	local panel = UI.glitchPanel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.54),
		Size = UDim2.fromOffset(480, 340),
		BackgroundTransparency = 0.04,
		ZIndex = 40,
		Parent = gui,
	}, accent)
	UI.tween(panel, 0.22, { Position = UDim2.fromScale(0.5, 0.5) })
	resultsPanel = panel
	UI.padding(panel, 18)
	UI.list(panel, 8)

	local lines: { { Text: string, Size: number, Color: Color3 } } = {
		{ Text = title, Size = 38, Color = accent },
		{ Text = `{tostring(results.Reason or "")}  •  VERDICT: {tostring(results.Verdict or "?")}`, Size = 14, Color = Colors.TextDim },
	}
	local rankChange = results.RankChange
	if type(rankChange) == "table" then
		local change = rankChange :: { [string]: any }
		local delta = (tonumber(change.NewMMR) or 0) - (tonumber(change.OldMMR) or 0)
		table.insert(lines, {
			Text = `RANK {tostring(change.OldRank)} → {tostring(change.NewRank)}  ({if delta >= 0 then "+" else ""}{delta} MMR)`,
			Size = 19,
			Color = Colors.Text,
		})
	end
	local mastery = tonumber(results.MasteryPoints) or 0
	if mastery > 0 then
		table.insert(lines, { Text = `+{mastery} Class Mastery`, Size = 16, Color = Colors.AccentCyan })
	end
	local coinsEarned = tonumber(results.CoinsEarned) or 0
	local spinsEarned = tonumber(results.SpinsEarned) or 0
	local masteryLucky = tonumber(results.MasteryLuckySpins) or 0
	if coinsEarned > 0 or spinsEarned > 0 or masteryLucky > 0 then
		local parts: { string } = {}
		if coinsEarned > 0 then table.insert(parts, `+{coinsEarned} Coins`) end
		if spinsEarned > 0 then table.insert(parts, `+{spinsEarned} Spin`) end
		if masteryLucky > 0 then table.insert(parts, `+{masteryLucky} Lucky Spin!`) end
		table.insert(lines, { Text = table.concat(parts, "  •  "), Size = 17, Color = Colors.Gold })
	end
	local medals = results.Medals
	if type(medals) == "table" then
		local mine = (medals :: { [string]: any })[tostring(player.UserId)]
		if type(mine) == "table" and #mine > 0 then
			table.insert(lines, { Text = `MEDALS: {table.concat(mine :: { string }, ", ")}`, Size = 16, Color = Colors.Chosen })
		end
	end
	local returnIn = tonumber(results.ReturnInSeconds) or 10
	table.insert(lines, { Text = `Returning to Hub in {returnIn}s...`, Size = 13, Color = Colors.TextDim })

	for index, line in lines do
		UI.label({
			LayoutOrder = index,
			Size = UDim2.new(1, 0, 0, line.Size + 8),
			Text = line.Text,
			TextSize = line.Size,
			Font = if index <= 2 then UI.Font else UI.FontMono,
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
-- State Updates & Per-Frame Sync
--------------------------------------------------------------------------------

local function resetMatchView()
	matchState = "None"
	scenario = nil
	superMaxRings = 0
	duelMaxHP = 0
	setChosen(nil)
	clearClassAuras()
	survivorUserIds = {}
	rebuildTeam()
end

local function updateEmeralds()
	for index, icon in emeraldIcons do
		icon.Visible = index <= emeraldsRequired
		icon.BackgroundColor3 = if index <= emeraldsRestored then Colors.Emerald else Color3.fromRGB(28, 34, 34)
	end
	altarCountLabel.Text = `ALTARS {emeraldsRestored} / {emeraldsRequired}`
	altarCountLabel.TextColor3 = if emeraldsRestored >= emeraldsRequired then Colors.Emerald else Colors.TextDim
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

	local newScenario = payload.Scenario
	if type(newScenario) == "string" and newScenario ~= scenario then
		scenario = newScenario
		if newScenario == "Evacuation" then
			UI.flash(
				gui,
				if isKiller() then "SUPER TRANSFORMED — STOP ESCAPE!" else "PORTALS OPEN — ESCAPE!",
				Colors.Chosen,
				3.5
			)
		elseif newScenario == "Duel" then
			UI.flash(gui, "FINAL DUEL — PORTALS LOCKED", Colors.Killer, 3.5)
		end
	end

	if newState == "Ended" then
		superBarPanel.Visible = false
		duelPanel.Visible = false
	end
end

local function updateFrame()
	local visible = inMatch()
	hudRoot.Visible = visible
	if not visible then
		noiseOverlay.BackgroundTransparency = 1
		hudRoot.Position = UDim2.fromScale(0, 0)
		return
	end

	-- Intro countdown
	local introLeft = introEndsAt - serverNow()
	introLabel.Visible = introLeft > 0
	if introLeft > 0 then
		introLabel.Text = `{math.ceil(introLeft)}`
	end

	local killerRole = isKiller()
	local isSuper = player:GetAttribute("IsSuper") == true

	-- Left DBD Survivor Cards: keep rings + cocoon timers fresh for BOTH roles
	for _, card in teamCards do
		refreshCard(card)
	end

	-- Bottom-Left Vitals (Survivors ONLY) & Bottom-Right Ability Slots
	if killerRole then
		survivorVitalPanel.Visible = false
		survivorSkillSlot.Root.Visible = false
		survivorPassiveCard.Visible = false

		local killerId = tostring(player:GetAttribute("KillerId") or "")
		local pair = GameConfigs.KillerAbilities[killerId]
		if pair ~= nil then
			killerPrimarySlot.Root.Visible = true
			killerSecondarySlot.Root.Visible = true
			killerPrimarySlot.SetCooldown(
				MovementController.GetAbilityCooldownRemaining("Primary"),
				pair.Primary.CooldownSeconds,
				pair.Primary.DisplayName,
				Colors.Killer
			)
			killerSecondarySlot.SetCooldown(
				MovementController.GetAbilityCooldownRemaining("Secondary"),
				pair.Secondary.CooldownSeconds,
				pair.Secondary.DisplayName,
				Colors.Killer
			)
		else
			killerPrimarySlot.Root.Visible = false
			killerSecondarySlot.Root.Visible = false
		end
		killerStealthBadge.Visible = player:GetAttribute("KillerStealth") == true
	else
		killerPrimarySlot.Root.Visible = false
		killerSecondarySlot.Root.Visible = false
		killerStealthBadge.Visible = false

		-- Own Rings + Stamina (hidden only when Super takes over bottom-center)
		survivorVitalPanel.Visible = not isSuper
		if not isSuper then
			local ringsVal = player:GetAttribute("Rings")
			local ringCount = if type(ringsVal) == "number" then ringsVal else 0
			ownRingsLabel.Text = `O  {ringCount} RINGS`
			ownRingsLabel.TextColor3 = if ringCount > 0 then Colors.Gold else Colors.Bad

			local stamina, maxStamina = MovementController.GetStamina()
			staminaFill.Size = UDim2.fromScale(stamina / maxStamina, 1)
			staminaFill.BackgroundColor3 = if MovementController.IsExhausted() then Colors.Bad else Colors.Stamina
		end

		-- Class Ability Slot (normal survivor phase)
		if isSuper then
			survivorSkillSlot.Root.Visible = false
			survivorPassiveCard.Visible = false
		else
			local className = tostring(player:GetAttribute("SurvivorClass") or "")
			if className == "Stunner" or className == "Controller" then
				local spec = if className == "Stunner"
					then GameConfigs.ClassAbilities.Stunner
					else GameConfigs.ClassAbilities.Controller
				survivorSkillSlot.Root.Visible = true
				survivorPassiveCard.Visible = false
				survivorSkillSlot.SetCooldown(
					MovementController.GetAbilityCooldownRemaining("Class"),
					spec.CooldownSeconds,
					spec.DisplayName,
					if className == "Stunner" then Colors.Gold else Colors.AccentCyan
				)
			elseif className == "Scanner" or className == "Runner" then
				survivorSkillSlot.Root.Visible = false
				survivorPassiveCard.Visible = true
				survivorPassiveLabel.Text = if className == "Scanner"
					then "SCANNER PASSIVE\nAltar Aura & Fast Solo"
					else "RUNNER PASSIVE\nFast Stamina & Vault"
				survivorPassiveLabel.TextColor3 = if className == "Scanner" then Colors.Emerald else Colors.Survivor
			else
				survivorSkillSlot.Root.Visible = false
				survivorPassiveCard.Visible = false
			end
		end
	end

	-- Showdown Super Form panel
	if superMaxRings > 0 and matchState == "Showdown" then
		superBarPanel.Visible = true
		superFill.Size = UDim2.fromScale(math.clamp(superRings / superMaxRings, 0, 1), 1)
		superRingsLabel.Text = `SUPER RINGS  {superRings} / {superMaxRings}`
		superAbilityDock.Visible = isSuper
		if isSuper then
			superHomingSlot.SetCooldown(
				MovementController.GetSuperCooldownRemaining("HomingStrike"),
				GameConfigs.Super.HomingStrikeCooldownSeconds,
				"Homing Strike",
				Colors.Gold
			)
			superBurstSlot.SetCooldown(
				MovementController.GetSuperCooldownRemaining("ChaosBurst"),
				GameConfigs.Super.ChaosBurstCooldownSeconds,
				"Chaos Burst",
				Colors.Gold
			)
			superDashSlot.SetCooldown(
				MovementController.GetSuperCooldownRemaining("AuraDash"),
				GameConfigs.Super.AuraDashCooldownSeconds,
				`Aura Dash (-{GameConfigs.Super.AuraDashRingCost})`,
				Colors.Gold
			)
		end
	else
		superBarPanel.Visible = false
	end

	-- 1v1 Duel HP bar
	if duelMaxHP > 0 and scenario == "Duel" and matchState ~= "Ended" then
		duelPanel.Visible = true
		duelFill.Size = UDim2.fromScale(math.clamp(duelHP / duelMaxHP, 0, 1), 1)
		duelLabel.Text = `EXE  {math.ceil(duelHP)} / {duelMaxHP}`
	else
		duelPanel.Visible = false
	end

	-- Class Auras (Scanner altars & Controller Chosen link) & DBD Void Cocoon rescue auras
	updateClassAuras()
	updateCocoonAuras()

	-- Signal Jam HUD jitter (honors Settings ReduceGlitch)
	local noise = workspace:GetAttribute("MatchEvent_HUDNoiseIntensity")
	local intensity = if type(noise) == "number" then noise else 0
	if intensity > 0 and not SettingsController.GetBool("ReduceGlitch", false) then
		local jitter = math.max(1, math.floor(4 * intensity))
		hudRoot.Position = UDim2.fromOffset(math.random(-jitter, jitter), math.random(-jitter, jitter))
		noiseOverlay.BackgroundTransparency = 0.9 + math.random() * 0.1
	else
		hudRoot.Position = UDim2.fromScale(0, 0)
		noiseOverlay.BackgroundTransparency = 1
	end

	-- Ping wheel highlight
	if pingWheelOpen then
		local selected = selectedPing()
		for pingType, option in pingOptionLabels do
			option.BackgroundTransparency = if pingType == selected then 0 else 0.35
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

	local events = Remotes.Events

	events.MatchStateChanged.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) == "table" then
			onMatchState(payload :: { [string]: any })
			updateEmeralds()
		end
	end)

	events.AltarProgress.OnClientEvent:Connect(function(_altarId: unknown, _progress: unknown, restored: unknown)
		if type(restored) == "number" then
			emeraldsRestored = restored
			updateEmeralds()
		end
	end)

	-- Strictly fired ONLY to alive survivors; Killer never receives it.
	events.UpdateChosenUI.OnClientEvent:Connect(function(userId: unknown)
		setChosen(if type(userId) == "number" then userId else nil)
	end)

	events.HealthStateChanged.OnClientEvent:Connect(function(userId: unknown, state: unknown)
		if type(userId) ~= "number" or type(state) ~= "string" then
			return
		end
		local card = teamCards[userId]
		if card ~= nil then
			card.State = state
			if state ~= "Cocooned" then
				card.CocoonEndsAt = 0
			end
			refreshCard(card)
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
		local card = teamCards[userId]
		if card ~= nil then
			card.State = "Cocooned"
			card.CocoonEndsAt = if type(endsAt) == "number" then endsAt else 0
			refreshCard(card)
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

	-- Transient banner when a dynamic event triggers (minimalist: no persistent clock on HUD)
	events.MatchEventTriggered.OnClientEvent:Connect(function(eventId: unknown)
		UI.flash(gui, string.upper(eventName(eventId)), Colors.Gold, 3, 0.2)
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

	events.LoudNoise.OnClientEvent:Connect(function(position: unknown)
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
