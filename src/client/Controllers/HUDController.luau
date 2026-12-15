--!strict
--[[
	HUDController (client)
	Ultra-Minimalist Cinematic Horror HUD (CHOSEN.EXE):
	  - Bottom-Left: crisp pixel-art ring icon + modest crimson "RINGS: 12" counter (zero panels).
	  - Bottom-Center: ultra-thin crimson "STM" stamina bar with no border — invisible at rest,
	    smoothly fades in while sprinting/draining and fades back out once full.
	  - Top-Right: ultra-compact survivor column with real Roblox player avatars + crisp pixel-art
	    status icons ONLY (Full Heart, Cracked Heart, Bleeding Heart, Iron Cage, Skull, Escaped).
	    ZERO text. STRICT CHOSEN RULE: golden border + tiny pixel star shown ONLY to alive Survivors.
	  - Left-Middle: auto-hiding crimson monospace objectives ("[✓] SURVIVE THE ISLAND",
	    "[ ] AWAKEN THE SHRINE (1/7)") — flares in smoothly for ~4.8s on match start / progress
	    updates or via [Tab], leaving the left side completely empty otherwise.
	  - Bottom-Right: delicate glowing crimson outline ability icons with subtle labels & modest
	    keybind letters (no bulky stone/card boxes).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Locale = require(ReplicatedStorage.Shared.Util.Locale)
local SuperMoves = require(ReplicatedStorage.Shared.Util.SuperMoves)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)
local Sfx = require(script.Parent.Parent.Util.Sfx)
local MovementController = require(script.Parent.MovementController)
local SettingsController = require(script.Parent.SettingsController)
local CursorLock = require(script.Parent.Parent.Util.CursorLock)
local TouchLayout = require(script.Parent.Parent.Util.TouchLayout)

type PingType = GameConfigs.PingType

type MinimalAbilitySlot = {
	Root: Frame,
	TitleLabel: TextLabel,
	Box: Frame,
	Stroke: UIStroke,
	Icon: ImageLabel,
	KeyLabel: TextLabel,
	Sweep: Frame,
	TimerLabel: TextLabel,
	TapButton: TextButton,
	Key: string,
	SetState: (remaining: number, duration: number, title: string, keyText: string, col: number, row: number, accent: Color3) -> (),
}

type TeamRow = {
	UserId: number,
	Root: Frame,
	AvatarFrame: Frame,
	AvatarStroke: UIStroke,
	AvatarImage: ImageLabel,
	ChosenStar: ImageLabel,
	StatusIcon: ImageLabel,
	CocoonLineBg: Frame,
	CocoonLineFill: Frame,
	State: string,
	CocoonEndsAt: number,
}

local player = Players.LocalPlayer
local Colors = UI.Colors

-- Approved 512x256 pixel-art HUD icon sprite atlas (8 cols x 4 rows of 64x64 cells)
local ATLAS_IMAGE = "rbxassetid://105434553850070"
local CELL_SIZE = 64

local ICON = {
	-- Row 0: Full-color pixel status & ring icons
	Ring = { 0, 0 },
	HeartFull = { 1, 0 },
	HeartCracked = { 2, 0 },
	HeartDowned = { 3, 0 },
	Cage = { 4, 0 },
	Skull = { 5, 0 },
	Escaped = { 6, 0 },
	ChosenStar = { 7, 0 },
	-- Row 1: Tintable pixel-art Survivor & Super ability icons
	Speedo = { 0, 1 },
	Dash = { 1, 1 },
	Eye = { 2, 1 },
	Burst = { 3, 1 },
	Bolt = { 4, 1 },
	Ping = { 5, 1 },
	Flame = { 6, 1 },
	Ward = { 7, 1 },
	-- Row 2: Tintable pixel-art Killer ability icons
	Claw = { 0, 2 },
	Veil = { 1, 2 },
	Shock = { 2, 2 },
	Shell = { 3, 2 },
	Trap = { 4, 2 },
	Mask = { 5, 2 },
}

local CRIMSON = Color3.fromRGB(232, 38, 50)
local CRIMSON_DIM = Color3.fromRGB(110, 28, 34)
local CRIMSON_TEXT = Color3.fromRGB(242, 54, 64)
local GOLD_SUPER = Color3.fromRGB(255, 206, 54)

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
	AdminBusy = "Admin: the arena is busy, try again in a moment.",
	MatchCrashed = "The match failed to start. Back to the lobby.",
	MatchDataMissing = "That match could not be found. You are back in the lobby: press PLAY again.",
	NotInMatch = "That match server belongs to another group. Back to the lobby.",
	AdminNoMatch = "Admin: no queued match on this server. Start a test match from the admin panel.",
}

-- "+500 COINS · +1 SPIN" for a reward payload ({Coins?, NormalSpins?, LuckySpins?}).
local function rewardLine(info: { [string]: any }): string
	local parts: { string } = {}
	local coins = tonumber(info.Coins) or 0
	local spins = tonumber(info.NormalSpins) or 0
	local lucky = tonumber(info.LuckySpins) or 0
	if coins > 0 then
		table.insert(parts, `+{coins} COINS`)
	end
	if spins > 0 then
		table.insert(parts, `+{spins} SPIN{if spins > 1 then "S" else ""}`)
	end
	if lucky > 0 then
		table.insert(parts, `+{lucky} LUCKY SPIN{if lucky > 1 then "S" else ""}`)
	end
	return table.concat(parts, "  ·  ")
end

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
local superFormActive = false -- last SuperActive from MatchStateChanged
local superUserId = 0 -- last SuperUserId from MatchStateChanged (0 = unknown)
local superFormEnded = false -- the Super form ended this match (fade flash shown or the Super escaped)

-- Super strip clock/flight line: codes for "not shown", and the values last written to it
local CLOCK_HIDDEN = -1
local FLIGHT_HIDDEN = -1
local FLIGHT_LOCKED = -2
local shownClockLeft = CLOCK_HIDDEN
local shownFlightCode = FLIGHT_HIDDEN

-- Fade state for minimalist HUD
local stmAlpha = 0
local objAlpha = 0
local objRevealUntil = 0
local objPinned = false

-- Root UI refs
local gui: ScreenGui
local hudRoot: Frame

-- Top-Right: Ultra-compact real avatar + pixel status icon list (zero text)
local teamList: Frame
local teamRows: { [number]: TeamRow } = {}
local thumbnailCache: { [number]: string } = {}

-- Bottom-Left: Pixel ring icon + modest "RINGS: 12" (zero box)
local ringsHolder: Frame
local ringsLabel: TextLabel
local ringsIcon: ImageLabel

-- Bottom-Center: Auto-fading ultra-thin crimson STM bar (zero border)
local stmHolder: Frame
local stmText: TextLabel
local stmTrack: Frame
local stmFill: Frame

-- Left-Middle: Auto-hiding crimson objectives (Tab to toggle)
local objHolder: Frame
local objLine1: TextLabel
local objLine2: TextLabel

-- Bottom-Right: Delicate glowing crimson outline ability icons
local abilityRow: Frame
local abilitySlot1: MinimalAbilitySlot
local abilitySlot2: MinimalAbilitySlot
local abilitySlot3: MinimalAbilitySlot
local abilitySlot4: MinimalAbilitySlot
local stealthWhisper: TextLabel
local passiveStrip: Frame
local passiveLabel: TextLabel
local passiveFill: Frame
local passiveTrack: Frame
local ringBoostHint: TextLabel

-- Minimalist Showdown Super rings strip & 1v1 Duel top crimson bar
local superStrip: Frame
local superLabel: TextLabel
local superFill: Frame
local superClockLabel: TextLabel -- finale countdown (everyone) and flight meter (the Super)
local duelStrip: Frame
local duelLabel: TextLabel
local duelFill: Frame

-- Contextual overlays
-- Match intro countdown (big glitch number, one pip per second, role line, then GO)
local introRoot: Frame
local introScale: UIScale
local introScrim: Frame
local introCaption: TextLabel
local introNumber: TextLabel
local introGhostRed: TextLabel
local introGhostCyan: TextLabel
local introNumberScale: UIScale
local introRole: TextLabel
local introPips: { Frame } = {}
local introLastSec = -1
local introGoUntil = 0
local INTRO_NUMBER_SCALE = 2.1 -- TextSize stops at 100, so the number box is scaled up
local updateIntroCountdown: (introLeft: number, clock: number) -> ()
local toastList: Frame
local noiseOverlay: Frame
local pingWheel: Frame
local pingOptionLabels: { [string]: TextLabel } = {}
local resultsPanel: Frame? = nil

-- World indicators & class/rescue auras
local chosenBillboard: BillboardGui? = nil
local chosenCharacterConnection: RBXScriptConnection? = nil
local scannerHighlights: { [Instance]: Highlight } = {}
-- Survivors only see altar auras for a while after their own Emerald Link (Scanner F).
local altarRevealUntil = 0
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

local function setAtlasCell(img: ImageLabel, cell: { number })
	img.ImageRectOffset = Vector2.new(cell[1] * CELL_SIZE, cell[2] * CELL_SIZE)
	img.ImageRectSize = Vector2.new(CELL_SIZE, CELL_SIZE)
end

local function makeAtlasIcon(parent: Instance, cell: { number }, size: UDim2, tint: Color3?): ImageLabel
	local img = UI.apply(Instance.new("ImageLabel"), {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = size,
		Image = ATLAS_IMAGE,
		ImageColor3 = tint or Color3.new(1, 1, 1),
		ImageRectOffset = Vector2.new(cell[1] * CELL_SIZE, cell[2] * CELL_SIZE),
		ImageRectSize = Vector2.new(CELL_SIZE, CELL_SIZE),
		ResampleMode = Enum.ResamplerMode.Pixelated,
		ScaleType = Enum.ScaleType.Fit,
		Parent = parent,
	})
	return img
end

local function toast(text: string, color: Color3?)
	local label = UI.label({
		Size = UDim2.new(1, 0, 0, 22),
		Text = text,
		TextSize = 14,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = color or CRIMSON_TEXT,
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

local function revealObjectives(durationSeconds: number?)
	objRevealUntil = math.max(objRevealUntil, os.clock() + (durationSeconds or 4.8))
end

local function refreshObjectiveText()
	if isKiller() then
		if matchState == "Showdown" then
			if scenario == "Duel" then
				objLine1.Text = "[x] FINAL SHOWDOWN"
				objLine2.Text = "[ ] ELIMINATE THE CHOSEN"
			else
				objLine1.Text = "[x] SHRINE AWAKENED"
				objLine2.Text = "[ ] STOP THE ESCAPE"
			end
		else
			objLine1.Text = "[ ] HUNT THE SURVIVORS"
			objLine2.Text = `[ ] ALTARS AWAKENED ({emeraldsRestored}/{emeraldsRequired})`
		end
	else
		if matchState == "Showdown" then
			if scenario == "Duel" then
				objLine1.Text = `[x] AWAKEN THE SHRINE ({emeraldsRequired}/{emeraldsRequired})`
				objLine2.Text = "[ ] DEFEAT THE EXE"
			else
				objLine1.Text = `[x] AWAKEN THE SHRINE ({emeraldsRequired}/{emeraldsRequired})`
				objLine2.Text = "[ ] ESCAPE THROUGH PORTAL"
			end
		else
			objLine1.Text = "[x] FIND THE SHRINE"
			objLine2.Text = `[ ] AWAKEN THE SHRINE ({emeraldsRestored}/{emeraldsRequired})`
		end
	end
end

local function killerIconFor(killerId: string, slot: "Primary" | "Secondary"): { number }
	if killerId == "OriginalX" then
		return if slot == "Primary" then ICON.Claw else ICON.Veil
	elseif killerId == "ClassicX" then
		return if slot == "Primary" then ICON.Dash else ICON.Veil
	elseif killerId == "AncientX" then
		return if slot == "Primary" then ICON.Shock else ICON.Shell
	elseif killerId == "CursedPlush" then
		return if slot == "Primary" then ICON.Veil else ICON.Trap
	elseif killerId == "Mimic" then
		return if slot == "Primary" then ICON.Claw else ICON.Mask
	end
	return if slot == "Primary" then ICON.Claw else ICON.Veil
end

--------------------------------------------------------------------------------
-- Minimalist Glowing Outline Ability Slot (No Heavy Stone/Card Frames!)
--------------------------------------------------------------------------------

local function createMinimalAbilitySlot(parent: Instance, order: number): MinimalAbilitySlot
	local root = UI.apply(Instance.new("Frame"), {
		LayoutOrder = order,
		Size = UDim2.fromOffset(66, 86),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = parent,
	})

	local titleLabel = UI.label({
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 14),
		Text = "",
		TextSize = 10,
		Font = UI.FontMono,
		TextColor3 = CRIMSON_TEXT,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextStrokeColor3 = Color3.fromRGB(6, 2, 4),
		TextStrokeTransparency = 0.25,
		Parent = root,
	})

	-- Delicate glowing crimson outline square (translucent dark tint, zero heavy frame)
	local box = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 17),
		Size = UDim2.fromOffset(50, 50),
		BackgroundColor3 = Color3.fromRGB(16, 5, 8),
		BackgroundTransparency = 0.44,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = root,
	})
	UI.corner(box, 4)
	local stroke = UI.stroke(box, CRIMSON, 1.6, 0.08)

	local icon = makeAtlasIcon(box, ICON.Eye, UDim2.fromOffset(34, 34), CRIMSON_TEXT)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.ZIndex = 2

	local sweep = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = Color3.fromRGB(6, 3, 6),
		BackgroundTransparency = 0.22,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = box,
	})

	local timerLabel = UI.label({
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 17,
		Font = UI.FontMono,
		TextColor3 = Color3.fromRGB(246, 238, 240),
		TextStrokeTransparency = 0.15,
		ZIndex = 5,
		Visible = false,
		Parent = box,
	})

	local keyLabel = UI.label({
		Position = UDim2.fromOffset(0, 70),
		Size = UDim2.new(1, 0, 0, 16),
		Text = "",
		TextSize = 13,
		Font = UI.FontMono,
		TextColor3 = Color3.fromRGB(238, 230, 232),
		TextStrokeColor3 = Color3.fromRGB(4, 2, 4),
		TextStrokeTransparency = 0.25,
		Parent = root,
	})

	-- Phones tap the icon itself (HUDController wires it up; hidden on PC).
	local tapButton = UI.apply(Instance.new("TextButton"), {
		Name = "Tap",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 6,
		Visible = false,
		Parent = box,
	})

	local slot: MinimalAbilitySlot
	slot = {
		Root = root,
		TitleLabel = titleLabel,
		Box = box,
		Stroke = stroke,
		Icon = icon,
		KeyLabel = keyLabel,
		Sweep = sweep,
		TimerLabel = timerLabel,
		TapButton = tapButton,
		Key = "",
		SetState = function(remaining: number, duration: number, title: string, keyText: string, col: number, row: number, accent: Color3)
			root.Visible = true
			titleLabel.Text = string.upper(title)
			keyLabel.Text = keyText
			slot.Key = keyText
			icon.ImageRectOffset = Vector2.new(col * CELL_SIZE, row * CELL_SIZE)
			if remaining > 0.05 then
				local ratio = if duration > 0 then math.clamp(remaining / duration, 0, 1) else 1
				sweep.Size = UDim2.fromScale(1, ratio)
				timerLabel.Visible = true
				timerLabel.Text = string.format("%.1f", remaining)
				stroke.Color = CRIMSON_DIM
				stroke.Transparency = 0.45
				titleLabel.TextColor3 = Color3.fromRGB(145, 95, 100)
				icon.ImageColor3 = Color3.fromRGB(130, 68, 74)
			else
				sweep.Size = UDim2.fromScale(1, 0)
				timerLabel.Visible = false
				stroke.Color = accent
				stroke.Transparency = 0.06
				titleLabel.TextColor3 = accent
				icon.ImageColor3 = accent
			end
		end,
	}
	return slot
end

--------------------------------------------------------------------------------
-- Touch (phones only): the ability icons are the skill buttons
--------------------------------------------------------------------------------

local touchAbilityLayer: Frame
local touchSlotsApplied = false

-- Phones have no ping wheel: a tap on PING marks the spot in the middle of the screen.
local function quickPing()
	local camera = workspace.CurrentCamera
	local types = GameConfigs.Pings.Types
	if camera == nil or #types == 0 then
		return
	end
	local vp = camera.ViewportSize
	local ray = camera:ViewportPointToRay(vp.X / 2, vp.Y / 2)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = if player.Character then { player.Character } else {}
	local result = workspace:Raycast(ray.Origin, ray.Direction * GameConfigs.Pings.MaxDistance, params)
	local position = if result then result.Position else ray.Origin + ray.Direction * 60
	Remotes.Events.PingRequest:FireServer(types[1], position)
end

-- What a tap on an ability icon does, by the key the PC HUD shows under it.
local function onSlotTap(key: string)
	if not inMatch() then
		return
	end
	if isKiller() then
		if key == "Q" then
			MovementController.TriggerKillerAbility("Primary")
		elseif key == "R" or key == "E" then
			MovementController.TriggerKillerAbility("Secondary")
		end
	elseif player:GetAttribute("IsSuper") == true then
		if key == "LMB" then
			MovementController.TriggerSuperAbility("HomingStrike")
		elseif key == "Q" then
			MovementController.TriggerSuperAbility("ChaosBurst")
		elseif key == "E" then
			MovementController.TriggerSuperAbility("AuraDash")
		elseif key == "C" then
			MovementController.TriggerHeroAbility("C")
		end
	elseif key == "Q" or key == "E" or key == "F" or key == "C" then
		MovementController.TriggerHeroAbility(key :: any)
	elseif key == "G" then
		quickPing()
	end
end

-- Phones: move the visible icons onto the outer arc around the jump button (TouchLayout),
-- round and bigger, without key letters. PC keeps the bottom-right row untouched.
local function layoutAbilitySlots()
	local slots = { abilitySlot1, abilitySlot2, abilitySlot3, abilitySlot4 }
	if not TouchLayout.IsTouch() then
		if touchSlotsApplied then
			touchSlotsApplied = false
			for _, slot in slots do
				slot.Root.Parent = abilityRow
				slot.Root.AnchorPoint = Vector2.zero
				slot.Root.Position = UDim2.new()
				slot.Root.Size = UDim2.fromOffset(66, 86)
				slot.Box.Size = UDim2.fromOffset(50, 50)
				slot.Icon.Size = UDim2.fromOffset(34, 34)
				slot.TitleLabel.TextSize = 10
				slot.KeyLabel.Visible = true
				slot.TapButton.Visible = false
				local corner = slot.Box:FindFirstChildOfClass("UICorner")
				if corner ~= nil then
					corner.CornerRadius = UDim.new(0, 4)
				end
			end
			passiveStrip.AnchorPoint = Vector2.new(1, 1)
			passiveStrip.Position = UDim2.new(1, -20, 1, -106)
			stealthWhisper.AnchorPoint = Vector2.new(1, 1)
			stealthWhisper.Position = UDim2.new(1, -22, 1, -134)
			stealthWhisper.TextXAlignment = Enum.TextXAlignment.Right
		end
		return
	end
	touchSlotsApplied = true
	-- The passive strip and stealth tag move to the bottom centre, away from the buttons.
	passiveStrip.AnchorPoint = Vector2.new(0.5, 1)
	passiveStrip.Position = UDim2.new(0.5, 0, 1, -14)
	stealthWhisper.AnchorPoint = Vector2.new(0.5, 1)
	stealthWhisper.Position = UDim2.new(0.5, 0, 1, -40)
	stealthWhisper.TextXAlignment = Enum.TextXAlignment.Center
	-- Super form: HOMING is the big STRIKE button (TouchControlsController).
	local superNow = player:GetAttribute("IsSuper") == true and not isKiller()
	local index = 0
	for i, slot in slots do
		if superNow and i == 1 then
			slot.Root.Visible = false
		end
		if slot.Root.Parent ~= touchAbilityLayer then
			slot.Root.Parent = touchAbilityLayer
		end
		slot.KeyLabel.Visible = false
		slot.TapButton.Visible = slot.Root.Visible
		if slot.Root.Visible then
			index += 1
			local centre, size = TouchLayout.Slot(("Ability" .. index) :: any)
			local localPos = centre - touchAbilityLayer.AbsolutePosition
			slot.Root.AnchorPoint = Vector2.new(0.5, 0)
			slot.Root.Size = UDim2.fromOffset(size + 18, size + 17)
			slot.Root.Position = UDim2.fromOffset(localPos.X, localPos.Y - 17 - size / 2)
			slot.Box.Size = UDim2.fromOffset(size, size)
			local iconSize = math.floor(size * 0.62)
			slot.Icon.Size = UDim2.fromOffset(iconSize, iconSize)
			slot.TitleLabel.TextSize = 11
			local corner = slot.Box:FindFirstChildOfClass("UICorner")
			if corner ~= nil then
				corner.CornerRadius = UDim.new(0.5, 0)
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Build Ultra-Minimalist Cinematic Horror HUD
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

	-- 1. TOP-RIGHT: Ultra-compact real Roblox avatar + pixel status icon column (ZERO TEXT!)
	teamList = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 18),
		Size = UDim2.fromOffset(82, 340),
		BackgroundTransparency = 1,
		Parent = hudRoot,
	})
	local teamLayout = UI.list(teamList, 7)
	teamLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	teamLayout.VerticalAlignment = Enum.VerticalAlignment.Top

	-- 2. LEFT-MIDDLE: Auto-hiding crimson objectives (empty unless updated or [Tab] toggled)
	objHolder = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 24, 0.48, 0),
		Size = UDim2.fromOffset(390, 56),
		BackgroundTransparency = 1,
		Parent = hudRoot,
	})
	objLine1 = UI.label({
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 24),
		Text = "[x] FIND THE SHRINE",
		TextSize = 18,
		Font = UI.FontMono,
		TextColor3 = CRIMSON_TEXT,
		TextStrokeColor3 = Color3.fromRGB(10, 2, 4),
		TextStrokeTransparency = 1,
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = objHolder,
	})
	objLine2 = UI.label({
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(1, 0, 0, 24),
		Text = `[ ] AWAKEN THE SHRINE (0/{GameConfigs.Match.EmeraldsRequired})`,
		TextSize = 18,
		Font = UI.FontMono,
		TextColor3 = CRIMSON_TEXT,
		TextStrokeColor3 = Color3.fromRGB(10, 2, 4),
		TextStrokeTransparency = 1,
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = objHolder,
	})

	-- 3. BOTTOM-LEFT: Small pixel ring icon + modest "RINGS: 12" (NO BOX / NO FRAME!)
	ringsHolder = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 22, 1, -18),
		Size = UDim2.fromOffset(210, 34),
		BackgroundTransparency = 1,
		Parent = hudRoot,
	})
	ringsIcon = makeAtlasIcon(ringsHolder, ICON.Ring, UDim2.fromOffset(30, 30), Color3.new(1, 1, 1))
	ringsIcon.AnchorPoint = Vector2.new(0, 0.5)
	ringsIcon.Position = UDim2.new(0, 0, 0.5, 0)
	ringsLabel = UI.label({
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.new(1, -38, 1, 0),
		Text = "RINGS: 10",
		TextSize = 22,
		Font = UI.FontMono,
		TextColor3 = CRIMSON_TEXT,
		TextStrokeColor3 = Color3.fromRGB(8, 2, 4),
		TextStrokeTransparency = 0.25,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = ringsHolder,
	})
	ringBoostHint = UI.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 22, 1, -52),
		Size = UDim2.fromOffset(250, 18),
		Text = "",
		TextSize = 12,
		Font = UI.FontMono,
		TextColor3 = Color3.fromRGB(56, 210, 255),
		TextStrokeColor3 = Color3.fromRGB(4, 2, 6),
		TextStrokeTransparency = 0.2,
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = false,
		Parent = hudRoot,
	})

	-- 4. BOTTOM-CENTER: Auto-fading ultra-thin crimson STM bar (NO BORDER / NO FRAME!)
	stmHolder = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24),
		Size = UDim2.fromOffset(296, 18),
		BackgroundTransparency = 1,
		Parent = hudRoot,
	})
	stmText = UI.label({
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(36, 18),
		Text = "STM",
		TextSize = 13,
		Font = UI.FontMono,
		TextColor3 = CRIMSON_TEXT,
		TextStrokeColor3 = Color3.fromRGB(8, 2, 4),
		TextStrokeTransparency = 1,
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = stmHolder,
	})
	stmTrack = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 42, 0.5, 0),
		Size = UDim2.new(1, -42, 0, 6),
		BackgroundColor3 = Color3.fromRGB(72, 14, 20),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = stmHolder,
	})
	UI.corner(stmTrack, 2)
	stmFill = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = CRIMSON,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = stmTrack,
	})
	UI.corner(stmFill, 2)

	-- 5. BOTTOM-RIGHT: Delicate glowing crimson outline ability icons (up to 4 slots: Q / E / F / C!)
	abilityRow = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -18, 1, -14),
		Size = UDim2.fromOffset(304, 86),
		BackgroundTransparency = 1,
		Parent = hudRoot,
	})
	local abilityScale = Instance.new("UIScale")
	abilityScale.Parent = abilityRow
	local function syncMobileHUDScale()
		local cam = workspace.CurrentCamera
		if cam == nil then
			return
		end
		local vp = cam.ViewportSize
		local compact = vp.Y < 460 or vp.X < 840
		abilityScale.Scale = if compact then 0.72 else 1.0
	end
	syncMobileHUDScale()
	if workspace.CurrentCamera ~= nil then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(syncMobileHUDScale)
	end
	local abLayout = UI.list(abilityRow, 10, Enum.FillDirection.Horizontal)
	abLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	abLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom

	abilitySlot1 = createMinimalAbilitySlot(abilityRow, 1)
	abilitySlot2 = createMinimalAbilitySlot(abilityRow, 2)
	abilitySlot3 = createMinimalAbilitySlot(abilityRow, 3)
	abilitySlot4 = createMinimalAbilitySlot(abilityRow, 4)
	touchAbilityLayer = UI.apply(Instance.new("Frame"), {
		Name = "TouchAbilities",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = hudRoot,
	})
	for _, slot in { abilitySlot1, abilitySlot2, abilitySlot3, abilitySlot4 } do
		slot.TapButton.MouseButton1Down:Connect(function()
			onSlotTap(slot.Key)
		end)
	end

	stealthWhisper = UI.label({
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -22, 1, -134),
		Size = UDim2.fromOffset(180, 18),
		Text = "◈ STEALTH",
		TextSize = 12,
		Font = UI.FontMono,
		TextColor3 = Color3.fromRGB(186, 118, 255),
		TextXAlignment = Enum.TextXAlignment.Right,
		Visible = false,
		Parent = hudRoot,
	})

	-- Minimalist Killer Bloodlust / Mimic Beast Timer / SpinJump Passive strip above ability icons
	passiveStrip = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -106),
		Size = UDim2.fromOffset(184, 22),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = hudRoot,
	})
	passiveLabel = UI.label({
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 14),
		Text = "",
		TextSize = 11,
		Font = UI.FontMono,
		TextColor3 = CRIMSON_TEXT,
		TextStrokeColor3 = Color3.fromRGB(6, 2, 4),
		TextStrokeTransparency = 0.2,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = passiveStrip,
	})
	passiveTrack = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 16),
		Size = UDim2.new(1, 0, 0, 5),
		BackgroundColor3 = Color3.fromRGB(48, 12, 18),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = passiveStrip,
	})
	UI.corner(passiveTrack, 2)
	passiveFill = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = CRIMSON,
		BorderSizePixel = 0,
		Parent = passiveTrack,
	})
	UI.corner(passiveFill, 2)

	-- 6. Minimalist Showdown Super Rings Strip (bottom-center, zero box, zero clipping!)
	superStrip = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -22),
		Size = UDim2.fromOffset(300, 28),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = hudRoot,
	})
	superLabel = UI.label({
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 16),
		Text = "★ SUPER HP  150 / 150",
		TextSize = 14,
		Font = UI.FontMono,
		TextColor3 = GOLD_SUPER,
		TextStrokeColor3 = Color3.fromRGB(8, 4, 2),
		TextStrokeTransparency = 0.2,
		Parent = superStrip,
	})
	local superTrack = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = Color3.fromRGB(38, 24, 14),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = superStrip,
	})
	UI.corner(superTrack, 2)
	superFill = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = GOLD_SUPER,
		BorderSizePixel = 0,
		Parent = superTrack,
	})
	UI.corner(superFill, 2)
	-- Line above the HP label: finale countdown for everyone, flight meter for the Super.
	superClockLabel = UI.label({
		Position = UDim2.fromOffset(0, -18),
		Size = UDim2.new(1, 0, 0, 16),
		Text = "",
		TextSize = 13,
		Font = UI.FontMono,
		TextColor3 = GOLD_SUPER,
		TextStrokeColor3 = Color3.fromRGB(8, 4, 2),
		TextStrokeTransparency = 0.2,
		Visible = false,
		Parent = superStrip,
	})

	-- 7. Minimalist 1v1 Duel Boss HP Line (top-center, ultra-thin crimson, zero heavy box)
	duelStrip = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 16),
		Size = UDim2.fromOffset(340, 26),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = hudRoot,
	})
	duelLabel = UI.label({
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 16),
		Text = "EXE  300 / 300",
		TextSize = 13,
		Font = UI.FontMono,
		TextColor3 = CRIMSON_TEXT,
		TextStrokeColor3 = Color3.fromRGB(8, 2, 4),
		TextStrokeTransparency = 0.2,
		Parent = duelStrip,
	})
	local duelTrack = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 19),
		Size = UDim2.new(1, 0, 0, 5),
		BackgroundColor3 = Color3.fromRGB(58, 12, 18),
		BackgroundTransparency = 0.32,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = duelStrip,
	})
	UI.corner(duelTrack, 2)
	duelFill = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = CRIMSON,
		BorderSizePixel = 0,
		Parent = duelTrack,
	})
	UI.corner(duelFill, 2)

	-- Center intro countdown (only during the start; players are frozen by the server meanwhile)
	introScrim = UI.apply(Instance.new("Frame"), {
		Name = "IntroScrim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Visible = false,
		Parent = hudRoot,
	})
	UI.apply(Instance.new("UIGradient"), {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.3, 0.45),
			NumberSequenceKeypoint.new(0.7, 0.45),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Parent = introScrim,
	})
	introRoot = UI.apply(Instance.new("Frame"), {
		Name = "IntroCountdown",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(560, 360),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = hudRoot,
	})
	introScale = UI.apply(Instance.new("UIScale"), { Parent = introRoot })
	introCaption = UI.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.new(1, 0, 0, 24),
		Font = UI.FontMono,
		TextSize = 18,
		TextColor3 = CRIMSON_TEXT,
		Text = "SIGNAL LOCKED // MATCH STARTS IN",
		Parent = introRoot,
	})
	local numberBox = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 34),
		Size = UDim2.fromOffset(260, 100),
		BackgroundTransparency = 1,
		Parent = introRoot,
	})
	introNumberScale = UI.apply(Instance.new("UIScale"), { Scale = INTRO_NUMBER_SCALE, Parent = numberBox })
	local function bigNumber(name: string, color: Color3, offset: number, z: number): TextLabel
		return UI.label({
			Name = name,
			Position = UDim2.fromOffset(offset, 0),
			Size = UDim2.fromScale(1, 1),
			Font = UI.FontArcade,
			TextSize = 100, -- the engine's ceiling; INTRO_NUMBER_SCALE makes it bigger
			TextColor3 = color,
			TextStrokeTransparency = 1,
			ZIndex = z,
			Parent = numberBox,
		})
	end
	introGhostRed = bigNumber("GhostRed", Color3.fromRGB(255, 30, 60), -5, 1)
	introGhostCyan = bigNumber("GhostCyan", Color3.fromRGB(40, 230, 255), 5, 1)
	introGhostRed.TextTransparency = 0.35
	introGhostCyan.TextTransparency = 0.45
	introNumber = bigNumber("Number", Color3.fromRGB(255, 244, 240), 0, 2)
	UI.apply(Instance.new("UIStroke"), {
		Color = Color3.fromRGB(10, 4, 8),
		Thickness = 3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		Parent = introNumber,
	})
	local pipRow = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 270),
		Size = UDim2.fromOffset(260, 8),
		BackgroundTransparency = 1,
		Parent = introRoot,
	})
	local pipLayout = UI.list(pipRow, 8, Enum.FillDirection.Horizontal)
	pipLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	for i = 1, math.max(1, GameConfigs.MatchFlow.IntroSeconds) do
		local pip = UI.apply(Instance.new("Frame"), {
			Name = `Pip{i}`,
			LayoutOrder = i,
			Size = UDim2.fromOffset(40, 6),
			BackgroundColor3 = CRIMSON,
			BorderSizePixel = 0,
			Parent = pipRow,
		})
		table.insert(introPips, pip)
	end
	introRole = UI.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 292),
		Size = UDim2.new(1, 0, 0, 30),
		Font = UI.FontMono,
		TextSize = 22,
		TextColor3 = Color3.fromRGB(235, 235, 240),
		Parent = introRoot,
	})

	-- Toasts (top-left below TopBar, so they never overlap the top-right team icons)
	toastList = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, 22, 0, 68),
		Size = UDim2.fromOffset(380, 120),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	local toastLayout = UI.list(toastList, 2)
	toastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left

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
	CursorLock.Watch(pingWheel) -- the wheel is aimed with a free cursor
	local types = GameConfigs.Pings.Types
	for index, pingType in types do
		local angle = math.rad((index - 1) * (360 / #types) - 90)
		local option = UI.label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, math.cos(angle) * 88, 0.5, math.sin(angle) * 88),
			Size = UDim2.fromOffset(112, 30),
			BackgroundColor3 = Color3.fromRGB(16, 8, 12),
			BackgroundTransparency = 0.25,
			Text = PING_LABELS[pingType] or pingType,
			TextSize = 13,
			Font = UI.FontMono,
			TextColor3 = PING_COLORS[pingType] or Colors.Text,
			ZIndex = 31,
			Parent = pingWheel,
		})
		UI.corner(option, 4)
		UI.stroke(option, PING_COLORS[pingType] or CRIMSON, 1.4, 0.25)
		pingOptionLabels[pingType] = option
	end
end

--------------------------------------------------------------------------------
-- Top-Right Ultra-Compact Real-Avatar + Pixel-Icon Team Column (ZERO TEXT!)
--------------------------------------------------------------------------------

local function refreshTeamRow(row: TeamRow)
	local showChosen = not isKiller() and chosenUserId == row.UserId
	row.ChosenStar.Visible = showChosen
	row.AvatarStroke.Color = if showChosen
		then GOLD_SUPER
		elseif row.State == "Eliminated" then Color3.fromRGB(70, 72, 80)
		elseif row.State == "Cocooned" then Color3.fromRGB(185, 85, 255)
		elseif row.State == "Injured" or row.State == "Downed" then CRIMSON
		else Color3.fromRGB(155, 160, 172)
	row.AvatarStroke.Thickness = if showChosen then 2.2 else 1.5
	row.AvatarImage.ImageTransparency = if row.State == "Eliminated" then 0.52 else 0

	if row.State == "Healthy" then
		setAtlasCell(row.StatusIcon, ICON.HeartFull)
	elseif row.State == "Injured" then
		setAtlasCell(row.StatusIcon, ICON.HeartCracked)
	elseif row.State == "Downed" then
		setAtlasCell(row.StatusIcon, ICON.HeartDowned)
	elseif row.State == "Cocooned" then
		setAtlasCell(row.StatusIcon, ICON.Cage)
	elseif row.State == "Eliminated" then
		setAtlasCell(row.StatusIcon, ICON.Skull)
	elseif row.State == "Escaped" then
		setAtlasCell(row.StatusIcon, ICON.Escaped)
	else
		setAtlasCell(row.StatusIcon, ICON.HeartFull)
	end

	-- Ultra-thin silent cocoon progress hair-line beneath the cage icon (zero text)
	if row.State == "Cocooned" and row.CocoonEndsAt > 0 then
		local left = math.max(0, row.CocoonEndsAt - serverNow())
		local ratio = math.clamp(left / GameConfigs.Health.CocoonStageSeconds, 0, 1)
		row.CocoonLineBg.Visible = true
		row.CocoonLineFill.Size = UDim2.fromScale(ratio, 1)
	else
		row.CocoonLineBg.Visible = false
	end
end

local function rebuildTeam()
	for _, row in teamRows do
		row.Root:Destroy()
	end
	table.clear(teamRows)

	for order, userId in survivorUserIds do
		local target = Players:GetPlayerByUserId(userId)
		local initialState = if target then tostring(target:GetAttribute("HealthState") or "Healthy") else "Healthy"

		local root = UI.apply(Instance.new("Frame"), {
			LayoutOrder = order,
			Size = UDim2.fromOffset(78, 38),
			BackgroundTransparency = 1,
			Parent = teamList,
		})

		-- Real Roblox Player Avatar in crisp dark pixel-framed square
		local avatarFrame = UI.apply(Instance.new("Frame"), {
			Position = UDim2.fromOffset(0, 1),
			Size = UDim2.fromOffset(36, 36),
			BackgroundColor3 = Color3.fromRGB(12, 12, 18),
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = root,
		})
		UI.corner(avatarFrame, 3)
		local avatarStroke = UI.stroke(avatarFrame, Color3.fromRGB(155, 160, 172), 1.5, 0.15)

		local avatarImg = UI.apply(Instance.new("ImageLabel"), {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Crop,
			Parent = avatarFrame,
		})
		loadThumbnailAsync(userId, avatarImg)

		-- Tiny golden pixel star ONLY for alive Survivors when this player is Chosen (zero text!)
		local chosenStar = makeAtlasIcon(avatarFrame, ICON.ChosenStar, UDim2.fromOffset(14, 14), Color3.new(1, 1, 1))
		chosenStar.Position = UDim2.fromOffset(1, 1)
		chosenStar.Visible = false
		chosenStar.ZIndex = 4

		-- Tiny Hero Emblem badge in bottom-right corner of survivor avatar
		local heroId = if target then tostring(target:GetAttribute("HeroId") or "") else ""
		local emblemId = GameConfigs.Emblems[heroId]
		if type(emblemId) == "string" and emblemId ~= "" then
			UI.apply(Instance.new("ImageLabel"), {
				Name = "HeroEmblem",
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -1, 1, -1),
				Size = UDim2.fromOffset(15, 15),
				BackgroundColor3 = Color3.fromRGB(10, 10, 14),
				BackgroundTransparency = 0.25,
				BorderSizePixel = 0,
				Image = emblemId,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 4,
				Parent = avatarFrame,
			})
		end

		-- Crisp 32x32 pixel status symbol right beside the avatar (Heart / Cracked / Cage / Skull)
		local statusIcon = makeAtlasIcon(root, ICON.HeartFull, UDim2.fromOffset(32, 32), Color3.new(1, 1, 1))
		statusIcon.Position = UDim2.fromOffset(44, 3)

		-- Silent 3px cocoon decay line right below the cage icon
		local cBg = UI.apply(Instance.new("Frame"), {
			Position = UDim2.fromOffset(44, 35),
			Size = UDim2.fromOffset(32, 3),
			BackgroundColor3 = Color3.fromRGB(28, 12, 38),
			BorderSizePixel = 0,
			Visible = false,
			Parent = root,
		})
		local cFill = UI.apply(Instance.new("Frame"), {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(190, 82, 255),
			BorderSizePixel = 0,
			Parent = cBg,
		})

		local row: TeamRow = {
			UserId = userId,
			Root = root,
			AvatarFrame = avatarFrame,
			AvatarStroke = avatarStroke,
			AvatarImage = avatarImg,
			ChosenStar = chosenStar,
			StatusIcon = statusIcon,
			CocoonLineBg = cBg,
			CocoonLineFill = cFill,
			State = initialState,
			CocoonEndsAt = 0,
		}
		teamRows[userId] = row
		refreshTeamRow(row)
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

	for _, row in teamRows do
		refreshTeamRow(row)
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

	if os.clock() < altarRevealUntil and matchState == "InProgress" then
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
								FillColor = CRIMSON,
								FillTransparency = 0.72,
								OutlineColor = CRIMSON,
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

local RESULT_REASONS: { [string]: string } = {
	AllResolved = "EVERY SURVIVOR IS ACCOUNTED FOR",
	Duel = "THE FINAL DUEL IS OVER",
	Timeout = "THE SIGNAL RAN OUT OF TIME",
	KillerLeft = "THE KILLER LEFT THE BROADCAST",
}
local RESULT_VERDICTS: { [string]: string } = {
	Survivors = "SURVIVORS PREVAIL",
	Killer = "THE KILLER PREVAILS",
	Draw = "NO ONE PREVAILS",
}

-- Full-screen results: glitch title slams in, the reason and verdict underneath, your character,
-- then the rewards as chips one after another, and a bar that drains until the return to the hub.
local function showResults(results: { [string]: unknown })
	local existing = resultsPanel
	if existing ~= nil then
		existing:Destroy()
	end
	local outcome = results.Outcome
	local title = if outcome == "Win" then "VICTORY" elseif outcome == "Loss" then "DEFEAT" else "DRAW"
	local accent = if outcome == "Win" then Colors.Gold elseif outcome == "Loss" then Colors.Bad else Colors.TextDim
	if outcome == "Win" then
		Sfx.play("UI_QuestComplete")
	elseif outcome == "Loss" then
		Sfx.play("UI_Error")
	else
		Sfx.play("UI_OpenChannel")
	end
	local returnIn = tonumber(results.ReturnInSeconds) or 10

	local overlay = UI.apply(Instance.new("Frame"), {
		Name = "ResultsScreen",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(4, 3, 8),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 40,
		Parent = gui,
	})
	UI.tween(overlay, 0.5, { BackgroundTransparency = 0.22 })
	resultsPanel = overlay
	CursorLock.Watch(overlay)
	-- Accent haze rising from the bottom edge.
	local haze = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0.55),
		BackgroundColor3 = accent,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 40,
		Parent = overlay,
	})
	UI.apply(Instance.new("UIGradient"), {
		Rotation = -90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = haze,
	})
	UI.tween(haze, 0.8, { BackgroundTransparency = 0.35 })

	local content = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(640, 470),
		BackgroundTransparency = 1,
		ZIndex = 41,
		Parent = overlay,
	})
	local camera = workspace.CurrentCamera
	local shortSide = if camera then math.min(camera.ViewportSize.X, camera.ViewportSize.Y) else 720
	UI.apply(Instance.new("UIScale"), { Scale = math.clamp(shortSide / 560, 0.5, 1.3), Parent = content })

	-- Title with red / cyan ghosts.
	local titleBox = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(400, 100),
		BackgroundTransparency = 1,
		ZIndex = 41,
		Parent = content,
	})
	local titleScale = UI.apply(Instance.new("UIScale"), { Scale = 2.6, Parent = titleBox })
	UI.tween(titleScale, 0.35, { Scale = 1.15 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local function titleLayer(color: Color3, dx: number, transparency: number, z: number): TextLabel
		return UI.label({
			Position = UDim2.fromOffset(dx, 0),
			Size = UDim2.fromScale(1, 1),
			Text = title,
			Font = UI.FontArcade,
			TextSize = 100,
			TextColor3 = color,
			TextTransparency = transparency,
			TextStrokeTransparency = 1,
			ZIndex = z,
			Parent = titleBox,
		})
	end
	local ghostRed = titleLayer(Color3.fromRGB(255, 30, 60), -4, 0.4, 41)
	local ghostCyan = titleLayer(Color3.fromRGB(40, 230, 255), 4, 0.5, 41)
	local main = titleLayer(accent, 0, 0, 42)
	UI.apply(Instance.new("UIStroke"), {
		Color = Color3.fromRGB(8, 4, 8),
		Thickness = 3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		Parent = main,
	})
	task.spawn(function()
		-- A few glitch jolts on the title while the screen is up.
		local rng = Random.new()
		while overlay.Parent ~= nil do
			local jolt = rng:NextNumber(2, 9)
			ghostRed.Position = UDim2.fromOffset(-jolt, rng:NextNumber(-2, 2))
			ghostCyan.Position = UDim2.fromOffset(jolt, rng:NextNumber(-2, 2))
			task.wait(0.06)
			ghostRed.Position = UDim2.fromOffset(-3, 0)
			ghostCyan.Position = UDim2.fromOffset(3, 0)
			task.wait(rng:NextNumber(0.6, 1.6))
		end
	end)

	local reason = RESULT_REASONS[tostring(results.Reason or "")] or string.upper(tostring(results.Reason or ""))
	local verdict = RESULT_VERDICTS[tostring(results.Verdict or "")] or ""
	UI.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 128),
		Size = UDim2.new(1, 0, 0, 22),
		Text = `{verdict}  //  {reason}`,
		Font = UI.FontMono,
		TextSize = 17,
		TextColor3 = Colors.TextDim,
		ZIndex = 42,
		Parent = content,
	})

	-- Who you were this match.
	local role = tostring(results.Role or (if isKiller() then "Killer" else "Survivor"))
	local charKey = if role == "Killer"
		then tostring(player:GetAttribute("KillerId") or results.KillerId or "")
		else tostring(player:GetAttribute("HeroId") or "")
	local charCfg = if role == "Killer" then GameConfigs.Killers[charKey] else GameConfigs.SurvivorHeroes[charKey]
	local charName = if charCfg then string.upper(charCfg.DisplayName) else string.upper(charKey)
	local idRow = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 166),
		Size = UDim2.fromOffset(420, 64),
		BackgroundColor3 = Colors.Panel,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 41,
		Parent = content,
	})
	UI.corner(idRow, 6)
	UI.stroke(idRow, accent, 1.5, 0.35)
	local resEmblem = GameConfigs.Emblems[charKey]
	if type(resEmblem) == "string" and resEmblem ~= "" then
		UI.apply(Instance.new("ImageLabel"), {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0),
			Size = UDim2.fromOffset(50, 50),
			BackgroundTransparency = 1,
			Image = resEmblem,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 42,
			Parent = idRow,
		})
	end
	UI.label({
		Position = UDim2.fromOffset(72, 8),
		Size = UDim2.new(1, -82, 0, 26),
		Text = charName,
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.Text,
		ZIndex = 42,
		Parent = idRow,
	})
	UI.label({
		Position = UDim2.fromOffset(72, 34),
		Size = UDim2.new(1, -82, 0, 20),
		Text = if role == "Killer" then "KILLER" else "SURVIVOR",
		Font = UI.FontMono,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = if role == "Killer" then Colors.Killer else Colors.Survivor,
		ZIndex = 42,
		Parent = idRow,
	})

	-- Reward chips, appearing one by one.
	local chips: { { Text: string, Color: Color3 } } = {}
	local rankChange = results.RankChange
	if type(rankChange) == "table" then
		local change = rankChange :: { [string]: any }
		local delta = (tonumber(change.NewMMR) or 0) - (tonumber(change.OldMMR) or 0)
		table.insert(chips, {
			Text = `RANK {tostring(change.OldRank)} > {tostring(change.NewRank)}  {if delta >= 0 then "+" else ""}{delta} MMR`,
			Color = if delta >= 0 then Colors.Good else Colors.Bad,
		})
	end
	local coinsEarned = tonumber(results.CoinsEarned) or 0
	if coinsEarned > 0 then
		table.insert(chips, { Text = `+{coinsEarned} COINS`, Color = Colors.Gold })
	end
	local spinsEarned = tonumber(results.SpinsEarned) or 0
	if spinsEarned > 0 then
		table.insert(chips, { Text = `+{spinsEarned} SPIN`, Color = Colors.Gold })
	end
	local masteryLucky = tonumber(results.MasteryLuckySpins) or 0
	if masteryLucky > 0 then
		table.insert(chips, { Text = `+{masteryLucky} LUCKY SPIN`, Color = Colors.Chosen })
	end
	local mastery = tonumber(results.MasteryPoints) or 0
	if mastery > 0 then
		table.insert(chips, { Text = `+{mastery} MASTERY`, Color = Colors.AccentCyan })
	end
	local medals = results.Medals
	if type(medals) == "table" then
		local mine = (medals :: { [string]: any })[tostring(player.UserId)]
		if type(mine) == "table" then
			for _, medal in mine :: { any } do
				table.insert(chips, { Text = `MEDAL: {string.upper(tostring(medal))}`, Color = Colors.Chosen })
			end
		end
	end
	local chipArea = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 248),
		Size = UDim2.fromOffset(600, 130),
		BackgroundTransparency = 1,
		ZIndex = 41,
		Parent = content,
	})
	local grid = UI.apply(Instance.new("UIGridLayout"), {
		CellSize = UDim2.fromOffset(190, 38),
		CellPadding = UDim2.fromOffset(10, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = chipArea,
	})
	if #chips > 9 then
		grid.CellSize = UDim2.fromOffset(190, 30)
	end
	for index, chip in chips do
		local cell = UI.apply(Instance.new("Frame"), {
			LayoutOrder = index,
			BackgroundColor3 = Colors.Panel,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 42,
			Parent = chipArea,
		})
		UI.corner(cell, 4)
		local edge = UI.stroke(cell, chip.Color, 1.5, 1)
		local label = UI.label({
			Size = UDim2.fromScale(1, 1),
			Text = chip.Text,
			Font = UI.FontMono,
			TextSize = 15,
			TextColor3 = chip.Color,
			TextTransparency = 1,
			TextStrokeTransparency = 1,
			TextScaled = true,
			ZIndex = 43,
			Parent = cell,
		})
		UI.apply(Instance.new("UITextSizeConstraint"), { MaxTextSize = 15, MinTextSize = 8, Parent = label })
		UI.apply(Instance.new("UIPadding"), {
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
			Parent = label,
		})
		task.delay(0.45 + index * 0.14, function()
			if cell.Parent == nil then
				return
			end
			Sfx.play("UI_ChannelClick", 0.45, 1.1 + index * 0.04)
			UI.tween(cell, 0.2, { BackgroundTransparency = 0.2 })
			UI.tween(edge, 0.2, { Transparency = 0.2 })
			UI.tween(label, 0.2, { TextTransparency = 0 })
		end)
	end

	-- Return bar.
	local barBack = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.fromOffset(420, 4),
		BackgroundColor3 = Colors.BorderDim,
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		ZIndex = 41,
		Parent = content,
	})
	local barFill = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = accent,
		BorderSizePixel = 0,
		ZIndex = 42,
		Parent = barBack,
	})
	UI.tween(barFill, returnIn, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
	local returnLabel = UI.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -22),
		Size = UDim2.fromOffset(420, 20),
		Font = UI.FontMono,
		TextSize = 14,
		TextColor3 = Colors.TextDim,
		Text = `RETURNING TO HUB  {returnIn}`,
		ZIndex = 42,
		Parent = content,
	})
	task.spawn(function()
		for left = returnIn, 0, -1 do
			if overlay.Parent == nil then
				return
			end
			returnLabel.Text = `RETURNING TO HUB  {left}`
			task.wait(1)
		end
	end)

	task.delay(returnIn + 2, function()
		if resultsPanel == overlay then
			overlay:Destroy()
			resultsPanel = nil
		end
	end)
end

--------------------------------------------------------------------------------
-- State Updates & Per-Frame Minimalist Sync
--------------------------------------------------------------------------------

local function resetMatchView()
	matchState = "None"
	scenario = nil
	superMaxRings = 0
	superFormActive = false
	superUserId = 0
	superFormEnded = false
	shownClockLeft = CLOCK_HIDDEN
	shownFlightCode = FLIGHT_HIDDEN
	superClockLabel.Text = ""
	superClockLabel.Visible = false
	duelMaxHP = 0
	stmAlpha = 0
	objAlpha = 0
	objRevealUntil = 0
	objPinned = false
	setChosen(nil)
	clearClassAuras()
	survivorUserIds = {}
	rebuildTeam()
end

-- Shown once per Super form when it ends while the finale goes on (time out or HP 0).
local function flashSuperFaded()
	if superFormEnded then
		return
	end
	superFormEnded = true
	UI.flash(gui, "SUPER FORM FADED — PORTALS OPEN", Colors.Chosen, 3.5)
end

local function superEscaped(): boolean
	local superPlayer = if superUserId > 0 then Players:GetPlayerByUserId(superUserId) else nil
	return superPlayer ~= nil and superPlayer:GetAttribute("HealthState") == "Escaped"
end

local function onMatchState(payload: { [string]: any })
	local prevState = matchState
	local prevRestored = emeraldsRestored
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
	local scenarioChanged = false
	if type(newScenario) == "string" and newScenario ~= scenario then
		local previousScenario = scenario
		scenario = newScenario
		scenarioChanged = true
		if newScenario == "Evacuation" and previousScenario == "Duel" then
			-- A duel only goes back to evacuation when the Super form times out.
			flashSuperFaded()
		elseif newScenario == "Evacuation" then
			UI.flash(
				gui,
				if isKiller()
					then (if Locale.GetLanguage() == "ru" then "SUPER-ПРОБУЖДЕНИЕ — ОСТАНОВИ ПОБЕГ!" else "SUPER TRANSFORMED — STOP ESCAPE!")
					else Locale.T("HUD.PortalsOpen"),
				Colors.Chosen,
				3.5
			)
		elseif newScenario == "Duel" then
			UI.flash(
				gui,
				if Locale.GetLanguage() == "ru" then "ФИНАЛЬНАЯ ДУЭЛЬ — ПОРТАЛЫ ЗАКРЫТЫ" else "FINAL DUEL — PORTALS LOCKED",
				CRIMSON,
				3.5
			)
		end
	end

	-- SuperActive true -> false while the finale goes on: the form faded (unless the Super
	-- escaped through a portal).
	local superUserIdValue = payload.SuperUserId
	if type(superUserIdValue) == "number" and superUserIdValue > 0 then
		superUserId = superUserIdValue
	end
	local superActiveValue = payload.SuperActive
	if type(superActiveValue) == "boolean" then
		if superActiveValue and not superFormActive then
			superFormEnded = false
		elseif not superActiveValue and superFormActive then
			if newState == "Showdown" and not superEscaped() then
				flashSuperFaded()
			end
			superFormEnded = true
		end
		superFormActive = superActiveValue
	end

	refreshObjectiveText()
	if firstPayload or newState ~= prevState or emeraldsRestored ~= prevRestored or scenarioChanged then
		if newState == "InProgress" or newState == "Showdown" then
			revealObjectives(4.8)
		end
	end

	if newState == "Ended" then
		superStrip.Visible = false
		duelStrip.Visible = false
	end
end

local function setIntroNumber(text: string, color: Color3)
	introNumber.Text = text
	introGhostRed.Text = text
	introGhostCyan.Text = text
	introNumber.TextColor3 = color
end

-- Big glitch number that punches in every second, pips draining left to right, the role's goal
-- underneath, then GO / RUN / HUNT for a moment when the match starts.
updateIntroCountdown = function(introLeft: number, clock: number)
	local camera = workspace.CurrentCamera
	local shortSide = if camera then math.min(camera.ViewportSize.X, camera.ViewportSize.Y) else 720
	introScale.Scale = math.clamp(shortSide / 620, 0.55, 1.3)
	local killerRole = isKiller()
	if introLeft > 0 then
		local sec = math.ceil(introLeft)
		local frac = sec - introLeft -- 0 right after the tick, 1 just before the next
		introRoot.Visible = true
		introScrim.Visible = true
		introScrim.BackgroundTransparency = 0.2
		if sec ~= introLastSec then
			introLastSec = sec
			setIntroNumber(tostring(sec), if sec <= 3 then Color3.fromRGB(255, 70, 82) else Color3.fromRGB(255, 244, 240))
			introNumberScale.Scale = INTRO_NUMBER_SCALE * 1.6
			UI.tween(introNumberScale, 0.32, { Scale = INTRO_NUMBER_SCALE }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			Sfx.play("UI_ChannelClick", if sec <= 3 then 1 else 0.7, if sec <= 3 then 0.9 else 1.05)
			for i, pip in introPips do
				pip.BackgroundColor3 = if i <= sec then CRIMSON else CRIMSON_DIM
				pip.BackgroundTransparency = if i <= sec then 0 else 0.55
			end
		end
		-- The last lit pip drains with the second.
		local pip = introPips[sec]
		if pip ~= nil then
			pip.BackgroundTransparency = frac * 0.7
		end
		-- RGB split jitters, strongest just after each tick.
		local jitter = (1 - frac) * 6 + math.sin(clock * 37) * 1.5
		introGhostRed.Position = UDim2.fromOffset(-jitter, math.sin(clock * 23) * 1.5)
		introGhostCyan.Position = UDim2.fromOffset(jitter, -math.sin(clock * 29) * 1.5)
		introCaption.Text = Locale.T("HUD.IntroSignal")
		introCaption.TextTransparency = 0.15 + (math.sin(clock * 6) + 1) * 0.15
		introRole.Text = if killerRole then Locale.T("HUD.IntroHunt") else Locale.T("HUD.IntroSurvive")
		introRole.TextColor3 = if killerRole then CRIMSON_TEXT else Color3.fromRGB(235, 235, 240)
		return
	end
	if introLastSec ~= -1 then
		-- Countdown just ended: GO moment.
		introLastSec = -1
		introGoUntil = clock + 0.9
		local goWord = if killerRole
			then (if Locale.GetLanguage() == "ru" then "ОХОТА!" else "HUNT!")
			else (if Locale.GetLanguage() == "ru" then "БЕГИ!" else "RUN!")
		setIntroNumber(goWord, if killerRole then Color3.fromRGB(255, 60, 72) else Color3.fromRGB(255, 230, 90))
		introNumberScale.Scale = INTRO_NUMBER_SCALE * 0.6
		UI.tween(introNumberScale, 0.25, { Scale = INTRO_NUMBER_SCALE * 1.1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		UI.tween(introScrim, 0.6, { BackgroundTransparency = 1 })
		Sfx.play("UI_OpenChannel", 0.9, 1)
		introCaption.Text = ""
		introRole.Text = ""
		for _, pip in introPips do
			pip.BackgroundTransparency = 1
		end
	end
	if clock < introGoUntil then
		local fade = math.clamp((introGoUntil - clock) / 0.35, 0, 1)
		introNumber.TextTransparency = 1 - fade
		introGhostRed.TextTransparency = 1 - fade * 0.65
		introGhostCyan.TextTransparency = 1 - fade * 0.55
		introRoot.Visible = true
		return
	end
	if introRoot.Visible then
		introRoot.Visible = false
		introScrim.Visible = false
		introNumber.TextTransparency = 0
		introGhostRed.TextTransparency = 0.35
		introGhostCyan.TextTransparency = 0.45
	end
end

local function updateFrame(dt: number)
	local visible = inMatch()
	hudRoot.Visible = visible
	if not visible then
		noiseOverlay.BackgroundTransparency = 1
		hudRoot.Position = UDim2.fromScale(0, 0)
		introLastSec = -1
		introGoUntil = 0
		return
	end

	local clock = os.clock()
	updateIntroCountdown(introEndsAt - serverNow(), clock)

	local killerRole = isKiller()
	local isSuper = player:GetAttribute("IsSuper") == true

	-- 1. Top-Right Team Icons (real Roblox avatars + zero-text pixel icons)
	for _, row in teamRows do
		refreshTeamRow(row)
	end

	-- 2. Left-Middle Auto-Hiding Objectives (smooth alpha fade; empty when idle)
	local wantObj = objPinned or (clock < objRevealUntil)
	local targetObj = if wantObj then 1 else 0
	objAlpha += (targetObj - objAlpha) * math.min(1, dt * (if wantObj then 7 else 2.6))
	if objAlpha < 0.01 then
		objAlpha = 0
		objHolder.Visible = false
	else
		objHolder.Visible = true
		local tTrans = 1 - objAlpha
		local sTrans = 0.22 + 0.78 * tTrans
		objLine1.TextTransparency = tTrans
		objLine1.TextStrokeTransparency = sTrans
		objLine2.TextTransparency = tTrans
		objLine2.TextStrokeTransparency = sTrans
	end

	-- 3. Bottom-Left Rings & Bottom-Center Auto-Fading STM Bar
	-- Only while the form lasts: it ends on HP 0, on time out, or when the Super escapes.
	local showSuperStrip = superMaxRings > 0 and matchState == "Showdown" and superFormActive
	local showSurvivorVitals = (not killerRole) and (not isSuper)
	ringsHolder.Visible = showSurvivorVitals
	ringBoostHint.Visible = false
	if showSurvivorVitals then
		local ringsVal = player:GetAttribute("Rings")
		local ringCount = if type(ringsVal) == "number" then ringsVal else 0
		ringsLabel.Text = `{Locale.T("HUD.Rings")}: {ringCount}`
		local heroId = tostring(player:GetAttribute("HeroId") or "")
		if heroId == "ModernSpeedster" then
			local boosting = player:GetAttribute("RingBoostActive") == true
			local minRings = GameConfigs.Passives.RingBoost.MinRingsToStart
			local shieldRings = GameConfigs.Health.RingsLostPerHit
			ringBoostHint.Visible = true
			if boosting then
				ringBoostHint.Text = if ringCount < shieldRings then "⚡ RING BOOST [NO SHIELD!]" else "⚡ RING BOOST ACTIVE"
				ringBoostHint.TextColor3 = if ringCount < shieldRings then Color3.fromRGB(255, 86, 68) else Color3.fromRGB(56, 224, 255)
				ringsLabel.TextColor3 = Color3.fromRGB(56, 224, 255)
			elseif ringCount >= minRings then
				ringBoostHint.Text = if MovementController.UsesTouch() then "⚡ HOLD [BOOST] RING BOOST" else "⚡ HOLD [V] RING BOOST (READY)"
				ringBoostHint.TextColor3 = Color3.fromRGB(255, 218, 56)
				ringsLabel.TextColor3 = Color3.fromRGB(255, 218, 56)
			else
				ringBoostHint.Text = `RING BOOST: {ringCount}/{minRings} RINGS`
				ringBoostHint.TextColor3 = Color3.fromRGB(175, 92, 98)
				ringsLabel.TextColor3 = CRIMSON_TEXT
			end
		else
			ringsLabel.TextColor3 = if ringCount > 0 then CRIMSON_TEXT else Color3.fromRGB(165, 42, 48)
		end
		ringsIcon.ImageTransparency = if ringCount > 0 then 0 else 0.45

		local stamina, maxStamina = MovementController.GetStamina()
		local exhausted = MovementController.IsExhausted()
		local isUsingStm = MovementController.IsSprinting() or stamina < (maxStamina - 0.5) or exhausted
		local wantStm = if isUsingStm and not showSuperStrip then 1 else 0
		stmAlpha += (wantStm - stmAlpha) * math.min(1, dt * (if wantStm > 0 then 9 else 3.2))
		stmFill.Size = UDim2.fromScale(math.clamp(stamina / maxStamina, 0, 1), 1)
		stmFill.BackgroundColor3 = if exhausted then Color3.fromRGB(150, 22, 32) else CRIMSON
	else
		stmAlpha += (0 - stmAlpha) * math.min(1, dt * 6)
	end

	if stmAlpha < 0.01 then
		stmAlpha = 0
		stmHolder.Visible = false
	else
		stmHolder.Visible = true
		stmText.TextTransparency = 1 - stmAlpha
		stmText.TextStrokeTransparency = 0.25 + 0.75 * (1 - stmAlpha)
		stmTrack.BackgroundTransparency = 1 - (stmAlpha * 0.55)
		stmFill.BackgroundTransparency = 1 - stmAlpha
	end

	-- 4. Bottom-Right Delicate Glowing Ability Icons (Q / E / F / C!)
	abilitySlot1.Root.Visible = false
	abilitySlot2.Root.Visible = false
	abilitySlot3.Root.Visible = false
	abilitySlot4.Root.Visible = false
	stealthWhisper.Visible = false
	passiveStrip.Visible = false

	if killerRole then
		local killerId = tostring(player:GetAttribute("KillerId") or "")
		local pair = GameConfigs.KillerAbilities[killerId]
		if pair ~= nil then
			local ic1 = killerIconFor(killerId, "Primary")
			local ic2 = killerIconFor(killerId, "Secondary")
			local primarySpec = pair.Primary
			local secondaryTitle = pair.Secondary.ShortLabel or pair.Secondary.DisplayName
			local primaryAccent = CRIMSON
			local secondaryAccent = CRIMSON

			if killerId == "OriginalX" then
				local bl = tonumber(player:GetAttribute("KillerBloodlust")) or 0
				local ready = bl >= GameConfigs.Passives.Bloodlust.Max
				passiveStrip.Visible = true
				passiveTrack.Visible = true
				passiveFill.Size = UDim2.fromScale(math.clamp(bl / 100, 0, 1), 1)
				passiveFill.BackgroundColor3 = if ready then Color3.fromRGB(255, 48, 68) else Color3.fromRGB(190, 26, 44)
				local readyText = if TouchLayout.IsTouch() then "★ BLOODLUST 100% — PURSUIT READY!" else "★ BLOODLUST 100% — [Q] PURSUIT!"
				passiveLabel.Text = if ready then readyText else `BLOODLUST  {math.floor(bl)}%`
				passiveLabel.TextColor3 = if ready then Color3.fromRGB(255, 82, 92) else CRIMSON_TEXT
				if not ready then
					primaryAccent = Color3.fromRGB(128, 48, 56)
				end
			elseif killerId == "Mimic" then
				local form = tostring(player:GetAttribute("MimicForm") or "Disguise")
				if form == "TrueForm" then
					if pair.AlternatePrimary ~= nil then
						primarySpec = pair.AlternatePrimary
					end
					local endsAt = tonumber(player:GetAttribute("MimicBeastEndsAt")) or 0
					local left = math.max(0, endsAt - serverNow())
					secondaryTitle = "REVERT"
					secondaryAccent = Color3.fromRGB(255, 58, 92)
					passiveStrip.Visible = true
					passiveTrack.Visible = true
					passiveFill.Size = UDim2.fromScale(math.clamp(left / GameConfigs.Passives.MimicForm.BeastDurationSeconds, 0, 1), 1)
					passiveFill.BackgroundColor3 = Color3.fromRGB(238, 28, 64)
					passiveLabel.Text = string.format("BLACK SUN FORM  %.1fs", left)
					passiveLabel.TextColor3 = Color3.fromRGB(255, 76, 108)
				else
					secondaryTitle = "TRUE FORM"
					passiveStrip.Visible = true
					passiveTrack.Visible = false
					passiveLabel.Text = if TouchLayout.IsTouch() then "DISGUISE  ·  TAP TRUE FORM" else "DISGUISE  [R] TRANSFORM"
					passiveLabel.TextColor3 = Color3.fromRGB(98, 178, 255)
				end
			elseif killerId == "ClassicX" then
				local sjCd = MovementController.GetAbilityCooldownRemaining("Passive_SpinJump")
				passiveStrip.Visible = true
				passiveTrack.Visible = false
				passiveLabel.Text = if sjCd > 0.05
					then string.format("SPIN JUMP  %.1fs", sjCd)
					elseif TouchLayout.IsTouch() then "SPIN JUMP READY"
					else "[V / 2xSPACE] SPIN JUMP"
				passiveLabel.TextColor3 = CRIMSON_TEXT
			elseif killerId == "CursedPlush" then
				-- Passive flight: the meter, or LOCKED after a server snap-down.
				local kind, energy, maxEnergy = MovementController.GetFlightState()
				local locked = (tonumber(player:GetAttribute("FlightLockedUntil")) or 0) > serverNow()
				passiveStrip.Visible = kind ~= nil
				passiveTrack.Visible = not locked
				passiveFill.Size = UDim2.fromScale(math.clamp(energy / maxEnergy, 0, 1), 1)
				passiveFill.BackgroundColor3 = Color3.fromRGB(240, 40, 60)
				passiveLabel.Text = if locked
					then "FLIGHT LOCKED"
					elseif TouchLayout.IsTouch() then string.format("FLIGHT %d%%  ·  HOLD FLY", math.floor(energy / maxEnergy * 100 + 0.5))
					else string.format("FLIGHT %d%%  [HOLD SPACE]", math.floor(energy / maxEnergy * 100 + 0.5))
				passiveLabel.TextColor3 = CRIMSON_TEXT
			end

			abilitySlot1.SetState(
				MovementController.GetAbilityCooldownRemaining("Primary"),
				primarySpec.CooldownSeconds,
				primarySpec.ShortLabel or primarySpec.DisplayName,
				"Q",
				ic1[1], ic1[2],
				primaryAccent
			)
			local secondaryKey = if killerId == "OriginalX" then "E" else "R"
			abilitySlot2.SetState(
				MovementController.GetAbilityCooldownRemaining("Secondary"),
				pair.Secondary.CooldownSeconds,
				secondaryTitle,
				secondaryKey,
				ic2[1], ic2[2],
				secondaryAccent
			)
		end
		stealthWhisper.Visible = player:GetAttribute("KillerStealth") == true
	elseif isSuper then
		abilitySlot1.SetState(
			MovementController.GetSuperCooldownRemaining("HomingStrike"),
			GameConfigs.Super.HomingStrikeCooldownSeconds,
			"HOMING",
			"LMB",
			ICON.Speedo[1], ICON.Speedo[2],
			GOLD_SUPER
		)
		-- [Q] / [C]: the form's signature move or Overdrive's copy of the Killer kit.
		local moveQ = SuperMoves.ForPlayer(player, "Q")
		local moveC = SuperMoves.ForPlayer(player, "C")
		if moveQ ~= nil then
			abilitySlot2.SetState(
				MovementController.GetAbilityCooldownRemaining("Super_Q"),
				moveQ.CooldownSeconds,
				moveQ.ShortLabel,
				"Q",
				ICON.Burst[1], ICON.Burst[2],
				moveQ.Color
			)
		else
			abilitySlot2.SetState(
				MovementController.GetSuperCooldownRemaining("ChaosBurst"),
				GameConfigs.Super.ChaosBurstCooldownSeconds,
				"BURST",
				"Q",
				ICON.Burst[1], ICON.Burst[2],
				GOLD_SUPER
			)
		end
		abilitySlot3.SetState(
			MovementController.GetSuperCooldownRemaining("AuraDash"),
			GameConfigs.Super.AuraDashCooldownSeconds,
			"DASH",
			"E",
			ICON.Dash[1], ICON.Dash[2],
			GOLD_SUPER
		)
		abilitySlot4.SetState(
			MovementController.GetAbilityCooldownRemaining("Hero_C"),
			if moveC ~= nil then moveC.CooldownSeconds else GameConfigs.Super.OverdriveCooldownSeconds,
			if moveC ~= nil then moveC.ShortLabel else "AWAKEN",
			"C",
			ICON.Flame[1], ICON.Flame[2],
			if moveC ~= nil then moveC.Color else GOLD_SUPER
		)
	else
		local heroId = tostring(player:GetAttribute("HeroId") or "Speedster")
		if heroId == "Speedster" then
			local sjCd = MovementController.GetAbilityCooldownRemaining("Passive_SpinJump")
			passiveStrip.Visible = true
			passiveTrack.Visible = false
			passiveLabel.Text = if sjCd > 0.05
					then string.format("SPIN JUMP  %.1fs", sjCd)
					elseif TouchLayout.IsTouch() then "SPIN JUMP READY"
					else "[V / 2xSPACE] SPIN JUMP"
			passiveLabel.TextColor3 = Color3.fromRGB(72, 198, 255)
		end
		-- Propeller Lift / Ear Glide flight window: time left.
		local flightKind, flightLeft, flightWindow = MovementController.GetFlightState()
		if flightKind == "Ability" then
			passiveStrip.Visible = true
			passiveTrack.Visible = true
			passiveFill.Size = UDim2.fromScale(math.clamp(flightLeft / flightWindow, 0, 1), 1)
			passiveFill.BackgroundColor3 = Color3.fromRGB(255, 196, 72)
			passiveLabel.Text = if TouchLayout.IsTouch()
				then string.format("FLYING %.1fs  ·  HOLD FLY", flightLeft)
				else string.format("FLYING %.1fs  [HOLD SPACE]", flightLeft)
			passiveLabel.TextColor3 = Color3.fromRGB(255, 214, 120)
		end
		local kit = GameConfigs.HeroAbilities[heroId] or GameConfigs.HeroAbilities.Speedster
		if kit ~= nil then
			abilitySlot1.SetState(
				MovementController.GetAbilityCooldownRemaining("Hero_Q"),
				kit.Q.CooldownSeconds,
				kit.Q.ShortLabel,
				"Q",
				ICON.Dash[1], ICON.Dash[2],
				kit.Q.Color
			)
			abilitySlot2.SetState(
				MovementController.GetAbilityCooldownRemaining("Hero_E"),
				kit.E.CooldownSeconds,
				kit.E.ShortLabel,
				"E",
				ICON.Ward[1], ICON.Ward[2],
				kit.E.Color
			)
			abilitySlot3.SetState(
				MovementController.GetAbilityCooldownRemaining("Hero_F"),
				kit.F.CooldownSeconds,
				kit.F.ShortLabel,
				"F",
				ICON.Bolt[1], ICON.Bolt[2],
				kit.F.Color
			)
		end
		local awakenReady = player:GetAttribute("AwakenReady") == true
		if awakenReady then
			abilitySlot4.SetState(0, 1, "AWAKEN!", "C", ICON.Flame[1], ICON.Flame[2], GOLD_SUPER)
		elseif chosenUserId == player.UserId then
			abilitySlot4.SetState(0, 1, "7/7", "C", ICON.Flame[1], ICON.Flame[2], Color3.fromRGB(130, 108, 42))
		else
			abilitySlot4.SetState(0, 1, "PING", "G", ICON.Ping[1], ICON.Ping[2], CRIMSON)
		end
	end

	layoutAbilitySlots()

	-- 5. Minimalist Showdown Super HP Strip & 1v1 Duel Boss Bar
	if showSuperStrip then
		superStrip.Visible = true
		local ratio = math.clamp(superRings / superMaxRings, 0, 1)
		superFill.Size = UDim2.fromScale(ratio, 1)
		local lowHP = superRings <= 45
		local col = if lowHP then CRIMSON else GOLD_SUPER
		superFill.BackgroundColor3 = col
		superLabel.TextColor3 = col
		superLabel.Text = `★ SUPER HP  {math.ceil(superRings)} / {math.ceil(superMaxRings)}`

		-- Finale clock from workspace SuperEndsAt (server time) for everyone; when it passes,
		-- the form has faded. The Super also sees its predicted flight energy.
		local endsAtValue = workspace:GetAttribute("SuperEndsAt")
		local endsAt = if type(endsAtValue) == "number" then endsAtValue else 0
		local now = serverNow()
		local clockLeft = CLOCK_HIDDEN
		if endsAt > 0 and not superFormEnded then
			if now >= endsAt then
				-- Only a clock that was counting down fades the form (not a stale deadline).
				if shownClockLeft ~= CLOCK_HIDDEN then
					flashSuperFaded()
				end
			else
				clockLeft = math.ceil(endsAt - now)
			end
		end
		local flightCode = FLIGHT_HIDDEN
		if isSuper then
			local lockedUntil = player:GetAttribute("SuperFlightLockedUntil")
			if type(lockedUntil) == "number" and lockedUntil > now then
				flightCode = FLIGHT_LOCKED
			else
				local energy, maxEnergy = MovementController.GetSuperFlightEnergy()
				flightCode = math.floor(math.clamp(energy / maxEnergy, 0, 1) * 100 + 0.5)
			end
		end
		-- Rebuild the text only when the shown second or percent changes.
		if clockLeft ~= shownClockLeft or flightCode ~= shownFlightCode then
			shownClockLeft = clockLeft
			shownFlightCode = flightCode
			local clockText = if clockLeft ~= CLOCK_HIDDEN
				then string.format("FINALE %d:%02d", clockLeft // 60, clockLeft % 60)
				else ""
			local flightText = if flightCode == FLIGHT_LOCKED
				then "FLIGHT LOCKED"
				elseif flightCode ~= FLIGHT_HIDDEN then `FLIGHT {flightCode}%`
				else ""
			superClockLabel.Text = if clockText ~= "" and flightText ~= ""
				then `{clockText}  ·  {flightText}`
				else clockText .. flightText
			superClockLabel.Visible = clockText ~= "" or flightText ~= ""
			superClockLabel.TextColor3 = if clockLeft ~= CLOCK_HIDDEN
					and clockLeft <= GameConfigs.Super.ExpireWarningSeconds
				then CRIMSON
				else GOLD_SUPER
		end
	else
		superStrip.Visible = false
	end

	if duelMaxHP > 0 and scenario == "Duel" and matchState ~= "Ended" then
		duelStrip.Visible = true
		duelFill.Size = UDim2.fromScale(math.clamp(duelHP / duelMaxHP, 0, 1), 1)
		duelLabel.Text = `EXE  {math.ceil(duelHP)} / {duelMaxHP}`
	else
		duelStrip.Visible = false
	end

	-- 6. Class Auras, Void Cocoon Auras & Signal Jam flicker
	updateClassAuras()
	updateCocoonAuras()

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
	-- Disable default CoreGui PlayerList so it never overlaps top-right team icons or swallows [Tab]
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	end)
	buildHUD()
	refreshObjectiveText()

	local events = Remotes.Events

	events.MatchStateChanged.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) == "table" then
			onMatchState(payload :: { [string]: any })
		end
	end)

	events.AltarProgress.OnClientEvent:Connect(function(_altarId: unknown, _progress: unknown, restored: unknown)
		if type(restored) == "number" and restored ~= emeraldsRestored then
			emeraldsRestored = restored
			refreshObjectiveText()
			revealObjectives(4.8)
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
		local row = teamRows[userId]
		if row ~= nil then
			row.State = state
			if state ~= "Cocooned" then
				row.CocoonEndsAt = 0
			end
			refreshTeamRow(row)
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
			refreshTeamRow(row)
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

	events.MatchEventTriggered.OnClientEvent:Connect(function(eventId: unknown)
		UI.flash(gui, string.upper(eventName(eventId)), CRIMSON_TEXT, 3, 0.2)
	end)

	events.PingBroadcast.OnClientEvent:Connect(function(fromUserId: unknown, pingType: unknown, position: unknown)
		if type(fromUserId) == "number" and type(pingType) == "string" and typeof(position) == "Vector3" then
			showPingMarker(fromUserId, pingType, position)
		end
	end)

	events.GameVFX.OnClientEvent:Connect(function(effectType: unknown, _position: unknown, extra: unknown)
		if effectType == "HeroAbility" and type(extra) == "table" then
			local data = extra :: { [string]: unknown }
			if data.AbilityId == "EmeraldLink" and data.UserId == player.UserId then
				altarRevealUntil = os.clock() + GameConfigs.ClassAbilities.Scanner.AltarRevealSeconds
			end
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

	-- Login streak, tutorial and purchase rewards. Held back while the TV-room menu is up.
	local localPlayer = Players.LocalPlayer
	events.RewardToast.OnClientEvent:Connect(function(kind: unknown, info: unknown)
		if type(kind) ~= "string" or type(info) ~= "table" then
			return
		end
		local data = info :: { [string]: any }
		local title = if type(data.Title) == "string" then data.Title else "REWARD"
		local line = rewardLine(data)
		local color = if kind == "Purchase" then Color3.fromRGB(255, 206, 84) else Color3.fromRGB(125, 255, 138)
		task.spawn(function()
			while localPlayer:GetAttribute("InMainMenu") == true do
				task.wait(0.5)
			end
			UI.flash(gui, title, color, 3.4, 0.22)
			if line ~= "" then
				toast(line, color)
			end
			Sfx.play(if kind == "Purchase" then "UI_Purchase" else "UI_QuestComplete")
		end)
	end)

	-- A notice carried over from the arena (display only: known keys only).
	task.spawn(function()
		local ok, data = pcall(function()
			return TeleportService:GetLocalPlayerTeleportData()
		end)
		local notice = if ok and type(data) == "table" then (data :: any).Notice else nil
		if type(notice) == "string" and NOTIFY_TEXT[notice] ~= nil then
			task.wait(2)
			while localPlayer:GetAttribute("InMainMenu") == true do
				task.wait(0.5)
			end
			toast(NOTIFY_TEXT[notice])
		end
	end)

	events.AbilityFeedback.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) ~= "table" then
			return
		end
		local err = (payload :: { [string]: any }).Error
		if err == "NeedBloodlust" then
			toast("BLOODLUST MUST REACH 100% FOR CRIMSON PURSUIT!", CRIMSON_TEXT)
			Sfx.play("UI_Error")
		elseif err == "NoTargetLoS" then
			toast("NO SURVIVOR IN LINE OF SIGHT (15-65 STUDS)", Color3.fromRGB(255, 168, 72))
			Sfx.play("UI_Error")
		elseif err == "SuperNoTarget" then
			toast("KILLER OUT OF RANGE OR BEHIND COVER", Color3.fromRGB(255, 168, 72))
			Sfx.play("UI_Error")
		elseif err == "NeedRings" then
			toast(`NEED AT LEAST {GameConfigs.Passives.RingBoost.MinRingsToStart} RINGS FOR RING BOOST!`, Color3.fromRGB(255, 210, 64))
			Sfx.play("UI_Error")
		end
	end)

	events.MatchResults.OnClientEvent:Connect(function(results: unknown)
		if type(results) == "table" then
			showResults(results :: { [string]: unknown })
		end
	end)

	player:GetAttributeChangedSignal("AwakenReady"):Connect(function()
		if player:GetAttribute("AwakenReady") == true then
			local awakenText = if TouchLayout.IsTouch()
				then (if Locale.GetLanguage() == "ru" then "★ НАЖМИ ПРОБУЖДЕНИЕ — ВЫСВОБОДИ ХАОС!" else "★ TAP AWAKEN — UNLEASH CHAOS!")
				else Locale.T("HUD.AwakenPrompt")
			UI.flash(gui, awakenText, GOLD_SUPER, 4.5, 0.24)
			Sfx.play("ABL_Awaken", 0.75)
		end
	end)

	player:GetAttributeChangedSignal("InMatch"):Connect(function()
		if not inMatch() then
			resetMatchView()
		else
			refreshObjectiveText()
			revealObjectives(4.8)
		end
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if (input.KeyCode == Enum.KeyCode.Tab or (not gameProcessed and input.KeyCode == Enum.KeyCode.J)) and inMatch() then
			objPinned = not objPinned
			refreshObjectiveText()
			return
		end
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.G then
			openPingWheel()
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.KeyCode == Enum.KeyCode.G then
			closePingWheel()
		end
	end)

	-- Dev/test tools live in AdminPanelController (right side, arena only).

	RunService.RenderStepped:Connect(updateFrame)

	-- No name tags over anyone while we are in a match (horror: you read bodies, not names).
	-- Checked twice a second, so swapped morphs and new characters are covered too.
	task.spawn(function()
		while true do
			local hide = inMatch()
			local wanted = if hide then Enum.HumanoidDisplayDistanceType.None else Enum.HumanoidDisplayDistanceType.Viewer
			for _, other in Players:GetPlayers() do
				local character = other.Character
				local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
				if humanoid ~= nil and humanoid.DisplayDistanceType ~= wanted then
					humanoid.DisplayDistanceType = wanted
				end
			end
			task.wait(0.5)
		end
	end)
end

return HUDController
