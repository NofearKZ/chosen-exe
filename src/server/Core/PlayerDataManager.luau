--!strict
--[[
	PlayerDataManager (server only)
	Owner of all persistent player data. Lobby and match places share one DataStore,
	so profiles are always loaded by UserId here (never trusted from TeleportData).

	- Session lock (UpdateAsync): a second server waits for the first to release the
	  profile during lobby <-> match teleports and takes over a stale lock after retries.
	  A server that loses its lock stops saving and kicks the player.
	- reconcileData: fills fields added in newer versions, keeps unknown fields.
	- Session cache: everything works on the in-memory copy; saved by autosave,
	  on leave and on shutdown (BindToClose).
	- Public values are mirrored into Player attributes for UI / leaderboards.
	- Studio without API access: falls back to an in-memory store (nothing is saved).

	Mutating functions must not yield. Use Update() for anything without a dedicated helper.

	Usage:
		local PlayerDataManager = require(ServerScriptService.Server.Core.PlayerDataManager)
		PlayerDataManager.Start() -- once, from the server bootstrap
		local data = PlayerDataManager.WaitForProfile(player)
		PlayerDataManager.AddCoins(player, 50)
]]

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

type Role = GameConfigs.Role
type Rarity = GameConfigs.Rarity
type SurvivorClass = GameConfigs.SurvivorClass
type RankTier = GameConfigs.RankTier
type MasteryTier = GameConfigs.MasteryTier

--------------------------------------------------------------------------------
-- Types
--------------------------------------------------------------------------------

export type MatchOutcome = "Win" | "Loss" | "Draw"

export type RoleStats = {
	MMR: number,
	Wins: number,
	Losses: number,
	Draws: number,
}

export type CharacterMasteryEntry = {
	Level: number,
	XP: number,
}

export type CharacterMasteryResult = {
	CharacterId: string,
	PrevLevel: number,
	PrevXP: number,
	NewLevel: number,
	NewXP: number,
	MaxXP: number,
	LeveledUp: boolean,
}

export type MatchMMRResult = {
	PrevMMR: number,
	NewMMR: number,
	Delta: number,
	OldRank: RankTier,
	NewRank: RankTier,
}

export type GachaData = {
	NormalSpins: number,
	LuckySpins: number,
	PityCounter: number, -- spins since the last Mythic
	TotalSpins: number,
}

export type DailyQuestProgress = {
	Id: string,
	Progress: number,
	Claimed: boolean,
}

export type DailyQuestsData = {
	DayKey: string,
	Quests: { DailyQuestProgress },
}

export type TimeTrialData = {
	BestLap: number, -- 0 = no recorded lap yet
	LapsCompleted: number,
	ClaimedMedals: { [string]: boolean },
}

export type TimeTrialLapReward = {
	IsNewBest: boolean,
	IsFirstLap: boolean,
	CoinsEarned: number,
	NormalSpinsEarned: number,
	LuckySpinsEarned: number,
	NewMedals: { string },
}

export type LoginData = {
	LastDayKey: string, -- UTC "YYYY-MM-DD" of the last daily login reward, "" = never
	Streak: number, -- consecutive days with a login reward
	BestStreak: number,
}

export type OnboardingData = {
	TutorialDone: boolean,
	TutorialStep: number, -- last tutorial step the player reached
}

-- Saved client settings (keys and kinds in GameConfigs.ClientSettings).
export type SettingsData = { [string]: number | boolean | string }

export type PurchasesData = {
	-- PurchaseIds of granted developer-product receipts (newest last, bounded), so a
	-- receipt that Roblox re-delivers is never granted twice.
	Receipts: { string },
}

export type PlayerData = {
	SchemaVersion: number,
	Coins: number,
	MMR: number,
	Mastery: { [string]: CharacterMasteryEntry },
	Gacha: GachaData,
	OwnedStyles: { [string]: boolean },
	StyleSlots: { string }, -- style id per slot, "" = empty
	ActiveStyleSlot: number,
	EquippedKiller: string, -- killer id played in Casual matches, or "Random"
	Ranked: {
		Survivor: RoleStats,
		Killer: RoleStats,
	},
	-- Points per class. Survivor and Killer are separate (both have a "Controller" class).
	ClassMastery: {
		Survivor: { [string]: number },
		Killer: { [string]: number },
	},
	DailyQuests: DailyQuestsData,
	TimeTrial: TimeTrialData,
	Login: LoginData,
	Onboarding: OnboardingData,
	Settings: SettingsData,
	Purchases: PurchasesData,
	Stats: {
		FirstJoin: number,
		LastJoin: number,
		MatchesPlayed: number,
	},
}

export type RankedResult = {
	OldMMR: number,
	NewMMR: number,
	OldRank: RankTier,
	NewRank: RankTier,
}

type SessionLock = {
	SessionId: string,
	JobId: string,
	PlaceId: number,
	Timestamp: number,
}

-- What is actually stored under the DataStore key.
type StoredRecord = {
	Data: PlayerData,
	Lock: SessionLock?,
}

type Session = {
	Player: Player,
	Key: string,
	Data: PlayerData,
	Saving: boolean,
	Releasing: boolean,
	-- Saved and unlocked for a teleport (ReleaseForTeleport): read-only until the player
	-- leaves, or until ReclaimAfterTeleport takes the lock back after a failed teleport.
	HandedOff: boolean,
	Lost: boolean, -- another server took the lock: never write this copy again
}

type Backend = {
	Name: string,
	Persistent: boolean,
	-- transform(old) returns the new value, or nil to cancel the write. Must not yield.
	Update: (key: string, transform: (old: any) -> any) -> (),
}

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

local DataConfig = GameConfigs.Data
local SESSION_ID = HttpService:GenerateGUID(false)
local REMOTE_COOLDOWN_SECONDS = 0.2
local SHUTDOWN_TIMEOUT_SECONDS = 25
local ROLES: { Role } = { "Survivor", "Killer" }

local backend: Backend? = nil
local started = false
local sessions: { [Player]: Session } = {}
local loadingPlayers: { [Player]: boolean } = {}
local activeReleases = 0
local lastRemoteCall: { [Player]: number } = {}
local profileFetchBuckets: { [Player]: { Tokens: number, At: number } } = {}

local profileLoadedEvent = Instance.new("BindableEvent")
local styleEquippedEvent = Instance.new("BindableEvent")

local PlayerDataManager = {}

-- Fires (player) once the profile is loaded and attributes are set.
PlayerDataManager.ProfileLoaded = profileLoadedEvent.Event
-- Fires (player, slot, styleId) after a style is equipped into a slot.
PlayerDataManager.StyleEquipped = styleEquippedEvent.Event

--------------------------------------------------------------------------------
-- Pure helpers
--------------------------------------------------------------------------------

local function deepCopy<T>(value: T): T
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, child in value :: any do
		copy[key] = deepCopy(child)
	end
	return (copy :: any) :: T
end

--[[
	Fills keys missing in `target` with copies from `template` (recursively) and
	replaces values whose type differs from the template. Keys that only exist in
	`target` are kept, so data written by a newer server version is never lost.
]]
local function reconcileData(target: { [any]: any }, template: { [any]: any }, path: string?)
	for key, templateValue in template do
		local current = target[key]
		if current == nil then
			target[key] = deepCopy(templateValue)
		elseif type(current) ~= type(templateValue) then
			warn(`[PlayerDataManager] {path or "data"}.{tostring(key)}: expected {type(templateValue)}, got {type(current)}; reset to default`)
			target[key] = deepCopy(templateValue)
		elseif type(templateValue) == "table" then
			reconcileData(current, templateValue, `{path or "data"}.{tostring(key)}`)
		end
	end
end

local function newRoleStats(): RoleStats
	return {
		MMR = GameConfigs.Ranked.StartingMMR,
		Wins = 0,
		Losses = 0,
		Draws = 0,
	}
end

local function createTemplate(): PlayerData
	local survivorMastery: { [string]: number } = {}
	for _, class in GameConfigs.SurvivorClasses do
		survivorMastery[class] = 0
	end

	local killerMastery: { [string]: number } = {}
	for _, class in GameConfigs.KillerClasses do
		killerMastery[class] = 0
	end

	local ownedStyles: { [string]: boolean } = {}
	for _, styleId in DataConfig.StarterStyles do
		ownedStyles[styleId] = true
	end

	local styleSlots = table.create(DataConfig.StyleSlotCount, "")
	styleSlots[1] = DataConfig.StarterStyles[1] or ""

	return {
		SchemaVersion = DataConfig.SchemaVersion,
		Coins = DataConfig.StartingCoins,
		MMR = GameConfigs.Ranked.StartingMMR,
		Mastery = {},
		Gacha = {
			NormalSpins = DataConfig.StartingNormalSpins,
			LuckySpins = DataConfig.StartingLuckySpins,
			PityCounter = 0,
			TotalSpins = 0,
		},
		OwnedStyles = ownedStyles,
		StyleSlots = styleSlots,
		ActiveStyleSlot = 1,
		EquippedKiller = "Random",
		Ranked = {
			Survivor = newRoleStats(),
			Killer = newRoleStats(),
		},
		ClassMastery = {
			Survivor = survivorMastery,
			Killer = killerMastery,
		},
		DailyQuests = {
			DayKey = "",
			Quests = {},
		},
		TimeTrial = {
			BestLap = 0,
			LapsCompleted = 0,
			ClaimedMedals = {},
		},
		Login = {
			LastDayKey = "",
			Streak = 0,
			BestStreak = 0,
		},
		Onboarding = {
			TutorialDone = false,
			TutorialStep = 0,
		},
		Settings = {},
		Purchases = {
			Receipts = {},
		},
		Stats = {
			FirstJoin = 0,
			LastJoin = 0,
			MatchesPlayed = 0,
		},
	}
end

local function isValidNumber(value: number): boolean
	return value == value and value ~= math.huge and value ~= -math.huge
end

-- Maps removed legacy duplicate-rarity style IDs -> each hero's single canonical style ID.
local LEGACY_STYLE_MIGRATION: { [string]: string } = {
	Speedster_Glitch = "Speedster_Default",
	Speedster_FatalError = "Speedster_Default",
	Guardian_Static = "Guardian_Default",
	Guardian_BrokenCartridge = "Guardian_Default",
	TwinTail_Pixel = "TwinTail_Default",
	Project50_Corrupted = "Project50_Default",
	Hammer_Cartridge = "Hammer_Default",
	Rabbit_Hollow = "Rabbit_Default",
	Overdrive_Vaporwave = "Overdrive_Default",
	Psychic_NullSignal = "Psychic_Default",
	-- Removed 2026-12-10: the Hyper / Dark Classic Speedster Super skins.
	Speedster_Hyper = "Speedster_Default",
	Speedster_Dark = "Speedster_Default",
}

-- Repairs values that reconcileData cannot (ranges, references to removed styles).
local function sanitizeData(data: PlayerData)
	local prevSchema = if isValidNumber(data.SchemaVersion) then math.floor(data.SchemaVersion) else 1
	-- Migrate any removed legacy duplicate-rarity style IDs cleanly to their hero's single canonical style.
	data.SchemaVersion = DataConfig.SchemaVersion
	for oldId, newId in LEGACY_STYLE_MIGRATION do
		if data.OwnedStyles[oldId] then
			data.OwnedStyles[oldId] = nil
			if GameConfigs.Styles[newId] ~= nil then
				data.OwnedStyles[newId] = true
			end
		end
	end
	for ownedId in table.clone(data.OwnedStyles) do
		if GameConfigs.Styles[ownedId] == nil then
			data.OwnedStyles[ownedId] = nil
		end
	end

	local slots = data.StyleSlots
	while #slots > DataConfig.StyleSlotCount do
		table.remove(slots)
	end
	local hasAnyEquipped = false
	for index = 1, DataConfig.StyleSlotCount do
		local styleId = slots[index]
		if styleId ~= "" and LEGACY_STYLE_MIGRATION[styleId] ~= nil then
			styleId = LEGACY_STYLE_MIGRATION[styleId]
			slots[index] = styleId
		end
		if styleId ~= "" and (GameConfigs.Styles[styleId] == nil or not data.OwnedStyles[styleId]) then
			slots[index] = ""
		elseif slots[index] ~= "" then
			hasAnyEquipped = true
		end
	end
	if not hasAnyEquipped then
		local starter = DataConfig.StarterStyles[1]
		if starter ~= nil and GameConfigs.Styles[starter] ~= nil then
			data.OwnedStyles[starter] = true
			slots[1] = starter
		end
	end
	if not isValidNumber(data.ActiveStyleSlot) then
		data.ActiveStyleSlot = 1
	end
	data.ActiveStyleSlot = math.clamp(math.floor(data.ActiveStyleSlot), 1, DataConfig.StyleSlotCount)
	if data.EquippedKiller ~= "Random" and GameConfigs.Killers[data.EquippedKiller] == nil then
		data.EquippedKiller = "Random" -- a killer that was removed from the game
	end

	if not isValidNumber(data.MMR) then
		data.MMR = GameConfigs.Ranked.StartingMMR
	end
	if prevSchema < 2 and data.MMR < GameConfigs.Ranked.StartingMMR then
		data.MMR = GameConfigs.Ranked.StartingMMR
	end
	data.MMR = math.max(GameConfigs.Ranked.MinMMR, math.floor(data.MMR))

	if type(data.Mastery) ~= "table" then
		data.Mastery = {}
	end
	for charId, entry in table.clone(data.Mastery) do
		if type(charId) ~= "string" or type(entry) ~= "table" then
			data.Mastery[charId] = nil
		else
			local lvl = if isValidNumber(entry.Level) and entry.Level >= 1 then math.floor(entry.Level) else 1
			local xp = if isValidNumber(entry.XP) and entry.XP >= 0 then math.floor(entry.XP) else 0
			entry.Level = lvl
			entry.XP = xp
		end
	end

	for _, stats in { data.Ranked.Survivor, data.Ranked.Killer } do
		if not isValidNumber(stats.MMR) then
			stats.MMR = GameConfigs.Ranked.StartingMMR
		end
		if prevSchema < 2 and stats.MMR < GameConfigs.Ranked.StartingMMR then
			stats.MMR = GameConfigs.Ranked.StartingMMR
		end
		stats.MMR = math.max(GameConfigs.Ranked.MinMMR, stats.MMR)
	end

	local gacha = data.Gacha
	gacha.NormalSpins = math.max(0, gacha.NormalSpins)
	gacha.LuckySpins = math.max(0, gacha.LuckySpins)
	gacha.PityCounter = math.clamp(gacha.PityCounter, 0, GameConfigs.Gacha.MythicPity - 1)

	local tt = data.TimeTrial
	if not isValidNumber(tt.BestLap) or tt.BestLap < 0 then
		tt.BestLap = 0
	end
	if not isValidNumber(tt.LapsCompleted) or tt.LapsCompleted < 0 then
		tt.LapsCompleted = 0
	else
		tt.LapsCompleted = math.floor(tt.LapsCompleted)
	end
	if type(tt.ClaimedMedals) ~= "table" then
		tt.ClaimedMedals = {}
	end

	local login = data.Login
	if not isValidNumber(login.Streak) or login.Streak < 0 then
		login.Streak = 0
	end
	if not isValidNumber(login.BestStreak) or login.BestStreak < login.Streak then
		login.BestStreak = login.Streak
	end

	-- Profiles that already played before the tutorial existed skip it.
	local onboarding = data.Onboarding
	if not onboarding.TutorialDone and onboarding.TutorialStep == 0 then
		local veteran = data.Gacha.TotalSpins > 0 or tt.LapsCompleted > 0
		for _, stats in { data.Ranked.Survivor, data.Ranked.Killer } do
			if stats.Wins + stats.Losses + stats.Draws > 0 then
				veteran = true
			end
		end
		if veteran then
			onboarding.TutorialDone = true
		end
	end

	local receipts = data.Purchases.Receipts
	while #receipts > DataConfig.MaxStoredReceipts do
		table.remove(receipts, 1)
	end
end

local function getRankForMMR(mmr: number): RankTier
	local tiers = GameConfigs.Ranked.Tiers
	local result = tiers[1]
	for _, tier in tiers do
		if mmr >= tier.MinMMR then
			result = tier
		else
			break
		end
	end
	return result
end

local function getMasteryTier(points: number): MasteryTier
	local tiers = GameConfigs.ClassMastery.Tiers
	local result = tiers[1]
	for _, tier in tiers do
		if points >= tier.MinPoints then
			result = tier
		else
			break
		end
	end
	return result
end

local function getRoleStats(data: PlayerData, role: Role): RoleStats
	if role == "Survivor" then
		return data.Ranked.Survivor
	end
	return data.Ranked.Killer
end

local function getEquippedStyleId(data: PlayerData): string?
	local styleId = data.StyleSlots[data.ActiveStyleSlot]
	if styleId == nil or styleId == "" then
		return nil
	end
	return styleId
end

local function isValidSlot(slot: number): boolean
	return isValidNumber(slot) and slot % 1 == 0 and slot >= 1 and slot <= DataConfig.StyleSlotCount
end

--------------------------------------------------------------------------------
-- Player attributes (read-only mirror for UI / other scripts)
--------------------------------------------------------------------------------

local function syncAttributes(player: Player, data: PlayerData)
	player:SetAttribute("Coins", data.Coins)
	player:SetAttribute("MMR", data.MMR)
	player:SetAttribute("NormalSpins", data.Gacha.NormalSpins)
	player:SetAttribute("LuckySpins", data.Gacha.LuckySpins)
	player:SetAttribute("MythicPityCounter", data.Gacha.PityCounter)
	player:SetAttribute("SpinsUntilMythicPity", GameConfigs.Gacha.MythicPity - data.Gacha.PityCounter)

	for _, role in ROLES do
		local stats = getRoleStats(data, role)
		player:SetAttribute(`{role}MMR`, stats.MMR)
		player:SetAttribute(`{role}Rank`, getRankForMMR(stats.MMR).Id)
	end

	for index = 1, DataConfig.StyleSlotCount do
		player:SetAttribute(`StyleSlot{index}`, data.StyleSlots[index] or "")
	end
	player:SetAttribute("ActiveStyleSlot", data.ActiveStyleSlot)
	player:SetAttribute("EquippedKiller", data.EquippedKiller)
	local eqStyle = getEquippedStyleId(data) or GameConfigs.Data.StarterStyles[1] or "Speedster_Default"
	local eqDef = GameConfigs.Styles[eqStyle]
	player:SetAttribute("EquippedStyle", eqStyle)
	player:SetAttribute("EquippedStyleHero", if eqDef then eqDef.Hero else "Speedster")
	player:SetAttribute("EquippedStyleRarity", if eqDef then eqDef.Rarity else "Common")

	for class, points in data.ClassMastery.Survivor do
		player:SetAttribute(`Mastery_Survivor_{class}`, points)
		player:SetAttribute(`MasteryTier_Survivor_{class}`, getMasteryTier(points).Id)
	end
	for class, points in data.ClassMastery.Killer do
		player:SetAttribute(`Mastery_Killer_{class}`, points)
		player:SetAttribute(`MasteryTier_Killer_{class}`, getMasteryTier(points).Id)
	end

	player:SetAttribute("TT_Laps", data.TimeTrial.LapsCompleted)
	if data.TimeTrial.BestLap > 0 then
		player:SetAttribute("TT_Best", data.TimeTrial.BestLap)
	end
end

--------------------------------------------------------------------------------
-- Storage backends
--------------------------------------------------------------------------------

local function createDataStoreBackend(): Backend
	local store = DataStoreService:GetDataStore(DataConfig.StoreName)
	return {
		Name = `DataStore "{DataConfig.StoreName}"`,
		Persistent = true,
		Update = function(key: string, transform: (old: any) -> any)
			store:UpdateAsync(key, function(old: any)
				return transform(old)
			end)
		end,
	}
end

local function createMemoryBackend(): Backend
	local storage: { [string]: any } = {}
	return {
		Name = "in-memory (not saved)",
		Persistent = false,
		Update = function(key: string, transform: (old: any) -> any)
			local result = transform(deepCopy(storage[key]))
			if result ~= nil then
				storage[key] = deepCopy(result)
			end
		end,
	}
end

local function resolveBackend(): Backend
	local ok, result = pcall(createDataStoreBackend)
	if not RunService:IsStudio() then
		-- Live servers must never silently run without persistence.
		assert(ok, `[PlayerDataManager] DataStore unavailable: {tostring(result)}`)
		return result
	end

	local reason: string = tostring(result)
	if ok then
		-- Probe: a transform returning nil reads without writing.
		local probeOk, probeError = pcall(result.Update, "__studio_probe", function(_old: any)
			return nil
		end)
		if probeOk then
			return result
		end
		reason = tostring(probeError)
	end

	warn(
		`[PlayerDataManager] DataStore is not available in Studio ({reason}). `
			.. "Using an in-memory store: progress will NOT be saved. "
			.. "To test real saving, publish the place and enable "
			.. "Game Settings > Security > 'Enable Studio Access to API Services'."
	)
	return createMemoryBackend()
end

local function getBackend(): Backend
	local current = backend
	assert(current, "[PlayerDataManager] Start() has not been called")
	return current
end

-- Runs fn with retries; returns success and the last error.
local function withRetries(label: string, fn: () -> ()): (boolean, string?)
	local lastError: string? = nil
	for attempt = 1, DataConfig.RequestRetryAttempts do
		local ok, err = pcall(fn)
		if ok then
			return true, nil
		end
		lastError = tostring(err)
		warn(`[PlayerDataManager] {label} failed (attempt {attempt}/{DataConfig.RequestRetryAttempts}): {lastError}`)
		if attempt < DataConfig.RequestRetryAttempts then
			task.wait(DataConfig.RequestRetryDelaySeconds * attempt)
		end
	end
	return false, lastError
end

local function newLock(): SessionLock
	return {
		SessionId = SESSION_ID,
		JobId = game.JobId,
		PlaceId = game.PlaceId,
		Timestamp = os.time(),
	}
end

--------------------------------------------------------------------------------
-- Load / save / release
--------------------------------------------------------------------------------

-- allowTakeover = false never steals a lock another server still refreshes (used when
-- reclaiming after a failed teleport: the player may already be on the other server).
local function loadData(player: Player, key: string, allowTakeover: boolean?): (PlayerData?, string?)
	local store = getBackend()
	-- In Studio there is no other server to wait for; take the lock immediately.
	local attempts = if RunService:IsStudio() then 1 else DataConfig.SessionLockRetryAttempts
	local takeoverAllowed = allowTakeover ~= false

	for attempt = 1, attempts do
		local forceTakeover = takeoverAllowed and attempt == attempts
		local loaded: PlayerData? = nil
		local lockedElsewhere = false
		local corrupted = false

		local ok, err = withRetries(`load {key}`, function()
			store.Update(key, function(old: any): any
				-- UpdateAsync may run the transform more than once: reset outputs each time.
				loaded = nil
				lockedElsewhere = false
				corrupted = false

				local record: StoredRecord
				if old == nil then
					record = { Data = createTemplate(), Lock = nil }
				elseif type(old) == "table" and type(old.Data) == "table" then
					record = old
				else
					corrupted = true
					return nil -- never overwrite data we do not understand
				end

				local lock = record.Lock
				if
					not forceTakeover
					and type(lock) == "table"
					and lock.SessionId ~= SESSION_ID
					and os.time() - (tonumber(lock.Timestamp) or 0) < DataConfig.SessionLockStaleSeconds
				then
					lockedElsewhere = true
					return nil
				end

				local data = record.Data
				reconcileData(data :: any, createTemplate() :: any)
				sanitizeData(data)
				local now = os.time()
				if data.Stats.FirstJoin == 0 then
					data.Stats.FirstJoin = now
				end
				data.Stats.LastJoin = now

				record.Lock = newLock()
				loaded = data
				return record
			end)
		end)

		if not ok then
			return nil, err
		end
		if corrupted then
			return nil, "corrupted record"
		end
		if loaded then
			if forceTakeover and attempts > 1 then
				warn(`[PlayerDataManager] {key}: took over a session lock still held by another server`)
			end
			return loaded, nil
		end
		if player.Parent == nil then
			return nil, "player left during load"
		end
		if lockedElsewhere then
			task.wait(DataConfig.SessionLockRetryDelaySeconds)
		end
	end

	return nil, "session lock not acquired"
end

local function onSessionLost(session: Session)
	warn(`[PlayerDataManager] {session.Key}: session lock lost to another server; this server stops saving it`)
	session.Releasing = true
	session.Lost = true
	if sessions[session.Player] == session then
		sessions[session.Player] = nil
	end
	-- After a teleport hand-off the destination server is meant to own the profile: the
	-- player is on the way there, so never kick them out of the teleport.
	if session.Player.Parent ~= nil and not session.HandedOff then
		-- The hand-off save can fail (e.g. DataStore throttling) while the teleport goes
		-- ahead anyway: the destination server then takes over the profile while this
		-- player is still mid-teleport. Kicking here would throw them out of a match
		-- they are loading into, so only kick when they are truly stationary.
		local midTeleport = session.Player:GetAttribute("DataTeleportPending") == true
			or session.Player:GetAttribute("QueueState") == "Teleporting"
		if midTeleport then
			warn(`[PlayerDataManager] {session.Key}: lock lost during a teleport; not kicking {session.Player.Name}`)
		else
			session.Player:Kick("Your data was opened on another server. Please rejoin.")
		end
	end
end

-- Writes the cached data. release = true also frees the session lock (final save).
local function saveSession(session: Session, release: boolean): boolean
	-- A handed-off profile was saved and unlocked for a teleport: a normal save now
	-- (autosave, a queued SaveNow / receipt) would find the lock gone or taken by the
	-- destination server and kick the player mid-teleport. Only the release may write.
	if session.Lost or (session.HandedOff and not release) then
		return false
	end
	local store = getBackend()
	session.Saving = true

	local snapshot = deepCopy(session.Data)
	local lockLost = false

	local ok = withRetries(`save {session.Key}`, function()
		store.Update(session.Key, function(old: any): any
			lockLost = false
			if type(old) == "table" then
				local lock = old.Lock
				if type(lock) ~= "table" or lock.SessionId ~= SESSION_ID then
					-- Another server took (or took and released) the profile: our copy is stale.
					lockLost = true
					return nil
				end
			end
			local record: StoredRecord = {
				Data = snapshot,
				Lock = if release then nil else newLock(),
			}
			return record
		end)
	end)

	session.Saving = false

	if lockLost then
		onSessionLost(session)
		return false
	end
	if not ok then
		warn(`[PlayerDataManager] {session.Key}: save failed, data kept in cache for the next attempt`)
	end
	return ok
end

-- Final save + lock release. Safe to call more than once.
local function releaseSession(session: Session)
	if session.Releasing then
		return
	end
	session.Releasing = true
	activeReleases += 1

	while session.Saving do
		task.wait()
	end
	-- A teleport hand-off already saved and unlocked it (and nothing could change since).
	if not session.HandedOff and not session.Lost then
		saveSession(session, true)
	end

	activeReleases -= 1
end

local function onPlayerAdded(player: Player)
	if sessions[player] or loadingPlayers[player] then
		return
	end
	loadingPlayers[player] = true

	local key = DataConfig.KeyPrefix .. tostring(player.UserId)
	local data, err = loadData(player, key)
	loadingPlayers[player] = nil

	if not data then
		warn(`[PlayerDataManager] {key}: load failed ({err})`)
		if player.Parent ~= nil then
			player:Kick("Could not load your data. Please rejoin in a moment.")
		end
		return
	end

	local session: Session = {
		Player = player,
		Key = key,
		Data = data,
		Saving = false,
		Releasing = false,
		HandedOff = false,
		Lost = false,
	}

	if player.Parent == nil then
		-- Left while loading: free the lock we just took.
		releaseSession(session)
		return
	end

	sessions[player] = session
	syncAttributes(player, data)
	player:SetAttribute("DataPersistent", getBackend().Persistent)
	player:SetAttribute("DataLoaded", true)
	profileLoadedEvent:Fire(player)
	PlayerDataManager.SyncGlobalMMR(player)

	-- Grant any GamePass-exclusive styles (e.g. Hyper / Dark Speedster) asynchronously.
	task.spawn(function()
		for styleId, style in GameConfigs.Styles do
			local passKey = style.GamePassKey
			if passKey ~= nil and player.Parent ~= nil then
				local passId = (GameConfigs.GamePasses :: { [string]: number })[passKey] or 0
				local owns = false
				if passId > 0 then
					local ok, result = pcall(function()
						return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
					end)
					owns = ok and result == true
				elseif RunService:IsStudio() and GameConfigs.IsStudioTestMode then
					owns = true
				end
				if owns and player.Parent ~= nil and not PlayerDataManager.OwnsStyle(player, styleId) then
					PlayerDataManager.GrantStyle(player, styleId)
				end
			end
		end
	end)
end

local function onPlayerRemoving(player: Player)
	lastRemoteCall[player] = nil
	profileFetchBuckets[player] = nil
	local session = sessions[player]
	if session then
		sessions[player] = nil
		releaseSession(session)
	end
end

local function onServerClose()
	for player, session in sessions do
		sessions[player] = nil
		task.spawn(releaseSession, session)
	end

	local deadline = os.clock() + SHUTDOWN_TIMEOUT_SECONDS
	while (activeReleases > 0 or next(loadingPlayers) ~= nil) and os.clock() < deadline do
		task.wait()
	end
	if activeReleases > 0 then
		warn(`[PlayerDataManager] shutdown: {activeReleases} profile(s) may not have been saved`)
	end
end

local function runAutosave()
	while true do
		task.wait(DataConfig.AutosaveIntervalSeconds)
		for _, session in sessions do
			if not session.Saving and not session.Releasing and not session.HandedOff and not session.Lost then
				task.spawn(saveSession, session, false)
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Internal mutation entry point
--------------------------------------------------------------------------------

local function getActiveSession(player: Player): Session?
	local session = sessions[player]
	if session == nil or session.Releasing or session.HandedOff then
		return nil
	end
	return session
end

local function assertAmount(amount: number, name: string)
	assert(isValidNumber(amount) and amount >= 0, `[PlayerDataManager] {name} must be a finite number >= 0, got {amount}`)
end

--------------------------------------------------------------------------------
-- Public API: profile access
--------------------------------------------------------------------------------

function PlayerDataManager.IsLoaded(player: Player): boolean
	return getActiveSession(player) ~= nil
end

-- Returns the live cached profile. Treat it as read-only; change it via Update() or helpers.
function PlayerDataManager.GetProfile(player: Player): PlayerData?
	local session = getActiveSession(player)
	return if session then session.Data else nil
end

-- Yields until the profile is loaded, the player leaves, or the timeout passes.
function PlayerDataManager.WaitForProfile(player: Player, timeoutSeconds: number?): PlayerData?
	local deadline = os.clock() + (timeoutSeconds or 60)
	while player.Parent ~= nil and os.clock() < deadline do
		local session = getActiveSession(player)
		if session then
			return session.Data
		end
		task.wait(0.1)
	end
	return nil
end

-- Generic mutation. The mutator must not yield. Attributes are re-synced afterwards.
function PlayerDataManager.Update(player: Player, mutator: (data: PlayerData) -> ()): boolean
	local session = getActiveSession(player)
	if session == nil then
		return false
	end
	mutator(session.Data)
	syncAttributes(player, session.Data)
	return true
end

-- Forces an immediate save. Yields.
function PlayerDataManager.SaveNow(player: Player): boolean
	local session = getActiveSession(player)
	if session == nil then
		return false
	end
	while session.Saving do
		task.wait()
	end
	return saveSession(session, false)
end

--[[
	Teleport hand-off. Call right before TeleportAsync: saves the profile and frees the
	session lock, so the destination server loads it at once instead of waiting until
	this server notices the player left. From then on the profile is read-only here
	(GetProfile returns nil, every change is refused). If the teleport fails and the
	player stays, call ReclaimAfterTeleport. Yields. Returns false if the profile could
	not be saved: it then stays live here and is saved when the player leaves.
]]
function PlayerDataManager.ReleaseForTeleport(player: Player): boolean
	local session = getActiveSession(player)
	if session == nil then
		return false
	end
	player:SetAttribute("DataTeleportPending", true)
	session.HandedOff = true -- refuses changes from now on
	activeReleases += 1
	while session.Saving do
		task.wait()
	end
	local ok = saveSession(session, true)
	activeReleases -= 1
	if not ok and not session.Lost then
		-- Not written, so the lock is still ours: keep it live (a pending final release saves it).
		session.HandedOff = false
		player:SetAttribute("DataTeleportPending", nil)
	end
	return ok
end

--[[
	After a failed teleport: takes the lock back so the profile is live again here.
	Never steals a lock another server still holds (the player may have arrived there
	after all); then the player is asked to rejoin. Yields. Returns true when live.
]]
function PlayerDataManager.ReclaimAfterTeleport(player: Player): boolean
	local session = sessions[player]
	if session == nil or session.Releasing or session.Lost then
		return false
	end
	if not session.HandedOff then
		return true
	end
	local data, err = loadData(player, session.Key, false)
	if data ~= nil then
		session.Data = data
		session.HandedOff = false
		player:SetAttribute("DataTeleportPending", nil)
	end
	if sessions[player] ~= session or session.Releasing or player.Parent == nil then
		-- The player left while we reloaded: free the lock we may have just taken.
		if data ~= nil then
			activeReleases += 1
			while session.Saving do
				task.wait()
			end
			saveSession(session, true)
			activeReleases -= 1
		end
		return false
	end
	if data == nil then
		warn(`[PlayerDataManager] {session.Key}: could not reclaim after a failed teleport ({err})`)
		player:Kick("Your data is moving between servers. Please rejoin in a moment.")
		return false
	end
	syncAttributes(player, data)
	return true
end

--------------------------------------------------------------------------------
-- Public API: currency & gacha
--------------------------------------------------------------------------------

function PlayerDataManager.AddCoins(player: Player, amount: number): boolean
	assertAmount(amount, "amount")
	return PlayerDataManager.Update(player, function(data)
		data.Coins += math.floor(amount)
	end)
end

function PlayerDataManager.TrySpendCoins(player: Player, amount: number): boolean
	assertAmount(amount, "amount")
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil or profile.Coins < amount then
		return false
	end
	return PlayerDataManager.Update(player, function(data)
		data.Coins -= math.floor(amount)
	end)
end

function PlayerDataManager.AddSpins(player: Player, amount: number, lucky: boolean?): boolean
	assertAmount(amount, "amount")
	return PlayerDataManager.Update(player, function(data)
		if lucky then
			data.Gacha.LuckySpins += math.floor(amount)
		else
			data.Gacha.NormalSpins += math.floor(amount)
		end
	end)
end

-- True if the next spin is the guaranteed Mythic (pity).
function PlayerDataManager.IsMythicGuaranteed(player: Player): boolean
	local profile = PlayerDataManager.GetProfile(player)
	return profile ~= nil and profile.Gacha.PityCounter + 1 >= GameConfigs.Gacha.MythicPity
end

--[[
	Commits one spin atomically: consumes a (lucky) spin, applies the Mythic pity
	guarantee and updates the pity counter.
	`rolledRarity` is the GachaManager's weighted roll; the returned rarity is final
	(Mythic when pity triggers). Returns nil if the player has no spin of that kind.
]]
function PlayerDataManager.CommitSpin(player: Player, rolledRarity: Rarity, lucky: boolean): Rarity?
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil then
		return nil
	end
	local available = if lucky then profile.Gacha.LuckySpins else profile.Gacha.NormalSpins
	if available < 1 then
		return nil
	end

	local finalRarity: Rarity = rolledRarity
	PlayerDataManager.Update(player, function(data)
		local gacha = data.Gacha
		if lucky then
			gacha.LuckySpins -= 1
		else
			gacha.NormalSpins -= 1
		end
		gacha.TotalSpins += 1

		if gacha.PityCounter + 1 >= GameConfigs.Gacha.MythicPity then
			finalRarity = "Mythic"
		end
		if finalRarity == "Mythic" or finalRarity == "Hyper" then
			gacha.PityCounter = 0
		else
			gacha.PityCounter += 1
		end
	end)
	return finalRarity
end

--------------------------------------------------------------------------------
-- Public API: styles & slots
--------------------------------------------------------------------------------

function PlayerDataManager.OwnsStyle(player: Player, styleId: string): boolean
	local profile = PlayerDataManager.GetProfile(player)
	return profile ~= nil and profile.OwnedStyles[styleId] == true
end

-- Returns (granted, isNew). Unknown style ids are rejected.
function PlayerDataManager.GrantStyle(player: Player, styleId: string): (boolean, boolean)
	if GameConfigs.Styles[styleId] == nil then
		warn(`[PlayerDataManager] GrantStyle: unknown style {styleId}`)
		return false, false
	end
	local isNew = not PlayerDataManager.OwnsStyle(player, styleId)
	local ok = PlayerDataManager.Update(player, function(data)
		data.OwnedStyles[styleId] = true
	end)
	return ok, ok and isNew
end

-- Puts an owned style into a slot; "" clears the slot.
-- Error codes: NotLoaded, InvalidSlot, UnknownStyle, NotOwned.
function PlayerDataManager.EquipStyle(player: Player, slot: number, styleId: string): (boolean, string?)
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil then
		return false, "NotLoaded"
	end
	if not isValidSlot(slot) then
		return false, "InvalidSlot"
	end
	if styleId ~= "" then
		if GameConfigs.Styles[styleId] == nil then
			return false, "UnknownStyle"
		end
		if not profile.OwnedStyles[styleId] then
			return false, "NotOwned"
		end
	end
	PlayerDataManager.Update(player, function(data)
		data.StyleSlots[slot] = styleId
	end)
	if styleId ~= "" then
		styleEquippedEvent:Fire(player, slot, styleId)
	end
	return true, nil
end

-- Error codes: NotLoaded, InvalidSlot.
function PlayerDataManager.SetActiveStyleSlot(player: Player, slot: number): (boolean, string?)
	if not PlayerDataManager.IsLoaded(player) then
		return false, "NotLoaded"
	end
	if not isValidSlot(slot) then
		return false, "InvalidSlot"
	end
	PlayerDataManager.Update(player, function(data)
		data.ActiveStyleSlot = slot
	end)
	return true, nil
end

-- Error codes: NotLoaded, UnknownKiller. `killerId` is a GameConfigs.Killers id or "Random".
function PlayerDataManager.EquipKiller(player: Player, killerId: string): (boolean, string?)
	if not PlayerDataManager.IsLoaded(player) then
		return false, "NotLoaded"
	end
	if killerId ~= "Random" and GameConfigs.Killers[killerId] == nil then
		return false, "UnknownKiller"
	end
	PlayerDataManager.Update(player, function(data)
		data.EquippedKiller = killerId
	end)
	return true, nil
end

-- The killer this player plays in Casual matches, or nil for a random one.
function PlayerDataManager.GetEquippedKiller(player: Player): string?
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil or GameConfigs.Killers[profile.EquippedKiller] == nil then
		return nil
	end
	return profile.EquippedKiller
end

-- Style id in the active slot, or nil if that slot is empty.
function PlayerDataManager.GetEquippedStyle(player: Player): string?
	local profile = PlayerDataManager.GetProfile(player)
	return if profile then getEquippedStyleId(profile) else nil
end

--------------------------------------------------------------------------------
-- Public API: ranked MMR (separate per role)
--------------------------------------------------------------------------------

function PlayerDataManager.GetRankForMMR(mmr: number): RankTier
	return getRankForMMR(mmr)
end

function PlayerDataManager.GetMMR(player: Player, role: Role): number?
	local profile = PlayerDataManager.GetProfile(player)
	return if profile then getRoleStats(profile, role).MMR else nil
end

function PlayerDataManager.GetRank(player: Player, role: Role): RankTier?
	local mmr = PlayerDataManager.GetMMR(player, role)
	return if mmr then getRankForMMR(mmr) else nil
end

--[[
	Applies a ranked match result to one role's MMR.
	impactModifier comes from ImpactTracker and is clamped to the GDD range (-10..+12).
]]
function PlayerDataManager.ApplyRankedResult(
	player: Player,
	role: Role,
	outcome: MatchOutcome,
	baseDelta: number,
	impactModifier: number?
): RankedResult?
	assert(isValidNumber(baseDelta), "[PlayerDataManager] baseDelta must be finite")
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil then
		return nil
	end

	local ranked = GameConfigs.Ranked
	local impact = math.clamp(impactModifier or 0, ranked.ImpactModifierMin, ranked.ImpactModifierMax)
	local oldMMR = getRoleStats(profile, role).MMR
	local newMMR = math.max(ranked.MinMMR, math.round(oldMMR + baseDelta + impact))

	PlayerDataManager.Update(player, function(data)
		local stats = getRoleStats(data, role)
		stats.MMR = newMMR
		data.MMR = newMMR
		if outcome == "Win" then
			stats.Wins += 1
		elseif outcome == "Loss" then
			stats.Losses += 1
		else
			stats.Draws += 1
		end
	end)

	return {
		OldMMR = oldMMR,
		NewMMR = newMMR,
		OldRank = getRankForMMR(oldMMR),
		NewRank = getRankForMMR(newMMR),
	}
end

-- Applies a direct Ranked MMR delta (clamped >= MinMMR = 0) and updates both RoleStats and top-level MMR.
function PlayerDataManager.ApplyMatchMMRDelta(
	player: Player,
	role: Role,
	outcome: MatchOutcome,
	delta: number
): MatchMMRResult?
	assert(isValidNumber(delta), "[PlayerDataManager] delta must be finite")
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil then
		return nil
	end

	local minMMR = GameConfigs.Ranked.MinMMR
	local prevMMR = getRoleStats(profile, role).MMR
	local newMMR = math.max(minMMR, math.round(prevMMR + delta))
	local actualDelta = newMMR - prevMMR

	PlayerDataManager.Update(player, function(data)
		local stats = getRoleStats(data, role)
		stats.MMR = newMMR
		data.MMR = newMMR
		if outcome == "Win" then
			stats.Wins += 1
		elseif outcome == "Loss" then
			stats.Losses += 1
		else
			stats.Draws += 1
		end
	end)

	return {
		PrevMMR = prevMMR,
		NewMMR = newMMR,
		Delta = actualDelta,
		OldRank = getRankForMMR(prevMMR),
		NewRank = getRankForMMR(newMMR),
	}
end

-- Deducts Ranked disconnect penalty (-25 MMR, clamped >= 0). Safe to call inside PlayerRemoving
-- even if the session has already begun releasing for final save.
function PlayerDataManager.ApplyRankedDisconnectPenalty(
	player: Player,
	role: Role,
	penalty: number
): MatchMMRResult?
	assert(isValidNumber(penalty) and penalty >= 0, "[PlayerDataManager] penalty must be non-negative")
	local session = sessions[player]
	if session == nil or session.Lost or session.HandedOff then
		return nil
	end

	local minMMR = GameConfigs.Ranked.MinMMR
	local stats = getRoleStats(session.Data, role)
	local prevMMR = stats.MMR
	local newMMR = math.max(minMMR, math.round(prevMMR - penalty))
	local actualDelta = newMMR - prevMMR

	stats.MMR = newMMR
	stats.Losses += 1
	session.Data.MMR = newMMR

	if player.Parent ~= nil then
		syncAttributes(player, session.Data)
	end
	PlayerDataManager.SyncGlobalMMR(player)
	if not session.Releasing then
		task.spawn(PlayerDataManager.SaveNow, player)
	end

	return {
		PrevMMR = prevMMR,
		NewMMR = newMMR,
		Delta = actualDelta,
		OldRank = getRankForMMR(prevMMR),
		NewRank = getRankForMMR(newMMR),
	}
end

--------------------------------------------------------------------------------
-- Public API: per-character Mastery (Level + XP stored in profile.Mastery)
--------------------------------------------------------------------------------

function PlayerDataManager.GetMaxMasteryXP(level: number): number
	local clamped = math.max(1, math.floor(level))
	return 100 + (clamped - 1) * 50
end

function PlayerDataManager.GetCharacterMastery(player: Player, characterId: string): (number, number, number)
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil then
		return 1, 0, PlayerDataManager.GetMaxMasteryXP(1)
	end
	local entry = profile.Mastery[characterId]
	if entry == nil then
		return 1, 0, PlayerDataManager.GetMaxMasteryXP(1)
	end
	local lvl = math.max(1, math.floor(entry.Level))
	local xp = math.max(0, math.floor(entry.XP))
	return lvl, xp, PlayerDataManager.GetMaxMasteryXP(lvl)
end

function PlayerDataManager.AddCharacterMasteryXP(
	player: Player,
	characterId: string,
	xpGain: number
): CharacterMasteryResult?
	assert(isValidNumber(xpGain) and xpGain >= 0, "[PlayerDataManager] xpGain must be non-negative")
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil then
		return nil
	end

	local prevLevel, prevXP = PlayerDataManager.GetCharacterMastery(player, characterId)
	local newLevel = prevLevel
	local newXP = prevXP + math.floor(xpGain)
	local maxXP = PlayerDataManager.GetMaxMasteryXP(newLevel)

	while newXP >= maxXP do
		newXP -= maxXP
		newLevel += 1
		maxXP = PlayerDataManager.GetMaxMasteryXP(newLevel)
	end

	PlayerDataManager.Update(player, function(data)
		data.Mastery[characterId] = {
			Level = newLevel,
			XP = newXP,
		}
	end)

	return {
		CharacterId = characterId,
		PrevLevel = prevLevel,
		PrevXP = prevXP,
		NewLevel = newLevel,
		NewXP = newXP,
		MaxXP = maxXP,
		LeveledUp = newLevel > prevLevel,
	}
end

--------------------------------------------------------------------------------
-- Public API: class mastery (does not affect MMR)
--------------------------------------------------------------------------------

function PlayerDataManager.GetMasteryTier(points: number): MasteryTier
	return getMasteryTier(points)
end

local function luckySpinsForCrossedTiers(oldPoints: number, newPoints: number): number
	local rewards = GameConfigs.Economy.MasteryTierLuckySpins
	local bonus = 0
	for _, tier in GameConfigs.ClassMastery.Tiers do
		if oldPoints < tier.MinPoints and newPoints >= tier.MinPoints then
			local amount = (rewards :: { [string]: number })[tier.Id]
			if type(amount) == "number" and amount > 0 then
				bonus += amount
			end
		end
	end
	return bonus
end

-- Returns (ok, luckySpinsAwardedFromTierUps).
function PlayerDataManager.AddSurvivorMastery(player: Player, class: SurvivorClass, points: number): (boolean, number)
	assertAmount(points, "points")
	local bonusLuckySpins = 0
	local ok = PlayerDataManager.Update(player, function(data)
		local mastery = data.ClassMastery.Survivor
		local before = mastery[class] or 0
		local after = before + math.floor(points)
		mastery[class] = after
		bonusLuckySpins = luckySpinsForCrossedTiers(before, after)
		if bonusLuckySpins > 0 then
			data.Gacha.LuckySpins += bonusLuckySpins
		end
	end)
	return ok, bonusLuckySpins
end

-- Splits points between the killer's two hybrid classes (50/50 by default; odd point goes to the secondary).
-- Returns (ok, luckySpinsAwardedFromTierUps).
function PlayerDataManager.AddKillerMastery(player: Player, killerId: string, points: number): (boolean, number)
	assertAmount(points, "points")
	local killer = GameConfigs.Killers[killerId]
	if killer == nil then
		warn(`[PlayerDataManager] AddKillerMastery: unknown killer {killerId}`)
		return false, 0
	end

	local total = math.floor(points)
	local primaryPoints = math.floor(total * GameConfigs.ClassMastery.KillerPrimaryShare)
	local secondaryPoints = total - primaryPoints

	local bonusLuckySpins = 0
	local ok = PlayerDataManager.Update(player, function(data)
		local mastery = data.ClassMastery.Killer
		local primaryBefore = mastery[killer.PrimaryClass] or 0
		local primaryAfter = primaryBefore + primaryPoints
		mastery[killer.PrimaryClass] = primaryAfter
		bonusLuckySpins += luckySpinsForCrossedTiers(primaryBefore, primaryAfter)

		local secondaryBefore = mastery[killer.SecondaryClass] or 0
		local secondaryAfter = secondaryBefore + secondaryPoints
		mastery[killer.SecondaryClass] = secondaryAfter
		bonusLuckySpins += luckySpinsForCrossedTiers(secondaryBefore, secondaryAfter)

		if bonusLuckySpins > 0 then
			data.Gacha.LuckySpins += bonusLuckySpins
		end
	end)
	return ok, bonusLuckySpins
end

--------------------------------------------------------------------------------
-- Public API: TimeTrial persistence & rewards
--------------------------------------------------------------------------------

function PlayerDataManager.RecordTimeTrialLap(player: Player, lapSeconds: number): TimeTrialLapReward?
	if not isValidNumber(lapSeconds) or lapSeconds <= 0 then
		return nil
	end
	if not PlayerDataManager.IsLoaded(player) then
		return nil
	end

	local ttCfg = GameConfigs.TimeTrial
	local reward: TimeTrialLapReward = {
		IsNewBest = false,
		IsFirstLap = false,
		CoinsEarned = 0,
		NormalSpinsEarned = 0,
		LuckySpinsEarned = 0,
		NewMedals = {},
	}

	local ok = PlayerDataManager.Update(player, function(data)
		local tt = data.TimeTrial
		local isFirst = tt.LapsCompleted == 0
		local isNewBest = tt.BestLap <= 0 or lapSeconds < tt.BestLap

		tt.LapsCompleted += 1
		if isNewBest then
			tt.BestLap = lapSeconds
		end

		reward.IsFirstLap = isFirst
		reward.IsNewBest = isNewBest

		if isFirst then
			reward.CoinsEarned += ttCfg.FirstLapCoins
		elseif isNewBest then
			reward.CoinsEarned += ttCfg.PersonalBestCoins
		end

		for _, medal in ttCfg.Medals do
			if lapSeconds <= medal.MaxSeconds and not tt.ClaimedMedals[medal.Id] then
				tt.ClaimedMedals[medal.Id] = true
				reward.CoinsEarned += medal.Coins
				reward.NormalSpinsEarned += medal.NormalSpins
				reward.LuckySpinsEarned += medal.LuckySpins
				table.insert(reward.NewMedals, medal.Id)
			end
		end

		if reward.CoinsEarned > 0 then
			data.Coins += reward.CoinsEarned
		end
		if reward.NormalSpinsEarned > 0 then
			data.Gacha.NormalSpins += reward.NormalSpinsEarned
		end
		if reward.LuckySpinsEarned > 0 then
			data.Gacha.LuckySpins += reward.LuckySpinsEarned
		end
	end)

	return if ok then reward else nil
end

--------------------------------------------------------------------------------
-- Public API: developer-product receipts
--------------------------------------------------------------------------------

export type ReceiptGrantResult = "Granted" | "AlreadyGranted" | "NotLoaded" | "SaveFailed"

--[[
	Grants one developer-product receipt exactly once.
	`mutator` applies the reward to the profile (must not yield). The receipt id is
	stored in the same change and the profile is saved before this returns, so the
	caller may answer PurchaseGranted only when the result is "Granted" or
	"AlreadyGranted". Yields (DataStore save).
]]
function PlayerDataManager.GrantReceipt(player: Player, purchaseId: string, mutator: (data: PlayerData) -> ()): ReceiptGrantResult
	local session = getActiveSession(player)
	if session == nil then
		return "NotLoaded"
	end
	if table.find(session.Data.Purchases.Receipts, purchaseId) ~= nil then
		return "AlreadyGranted"
	end
	PlayerDataManager.Update(player, function(data)
		mutator(data)
		local receipts = data.Purchases.Receipts
		table.insert(receipts, purchaseId)
		while #receipts > DataConfig.MaxStoredReceipts do
			table.remove(receipts, 1)
		end
	end)
	while session.Saving do
		task.wait()
	end
	if session.Releasing or session.HandedOff or sessions[player] ~= session then
		-- The player is leaving (or the lock was lost): we cannot confirm the write here.
		-- NotProcessedYet makes Roblox retry; the receipt id makes the retry safe.
		return "SaveFailed"
	end
	return if saveSession(session, false) then "Granted" else "SaveFailed"
end

--------------------------------------------------------------------------------
-- Global Best MMR Hall of Fame Leaderboard (OrderedDataStore with Studio fallback)
--------------------------------------------------------------------------------

export type GlobalMMREntry = {
	UserId: number,
	MMR: number,
}

local GLOBAL_MMR_STORE = "ChosenBestMMR_v1"
local globalMMRStore: OrderedDataStore? = nil
local globalMMRResolved = false
local globalMMRCache: { GlobalMMREntry } = {}
local globalMMRLastFetchAt = 0
local localBestMMR: { [number]: number } = {}

local function getGlobalMMRStore(): OrderedDataStore?
	if globalMMRResolved then
		return globalMMRStore
	end
	globalMMRResolved = true
	if getBackend().Persistent then
		local ok, store = pcall(function()
			return DataStoreService:GetOrderedDataStore(GLOBAL_MMR_STORE)
		end)
		if ok then
			globalMMRStore = store
		end
	end
	return globalMMRStore
end

function PlayerDataManager.SyncGlobalMMR(player: Player)
	local session = sessions[player]
	if session == nil or player.UserId <= 0 then
		return
	end
	local best = math.max(session.Data.Ranked.Survivor.MMR, session.Data.Ranked.Killer.MMR)
	local prev = localBestMMR[player.UserId]
	if prev ~= nil and prev == best then
		return
	end
	localBestMMR[player.UserId] = best
	local store = getGlobalMMRStore()
	if store ~= nil then
		local userId = player.UserId
		task.spawn(function()
			local ok = withRetries(`global MMR {userId}`, function()
				store:SetAsync(tostring(userId), math.floor(best))
			end)
			if not ok and localBestMMR[userId] == best then
				-- Let the next sync (next match or join) try again.
				localBestMMR[userId] = nil
			end
		end)
	end
end

function PlayerDataManager.GetGlobalTopMMR(limit: number?): { GlobalMMREntry }
	local maxCount = math.clamp(limit or 3, 1, 10)
	local now = os.clock()
	local store = getGlobalMMRStore()
	if store ~= nil and (now - globalMMRLastFetchAt >= 45 or #globalMMRCache == 0) then
		globalMMRLastFetchAt = now
		local ok, pages = pcall(function()
			return store:GetSortedAsync(false, maxCount)
		end)
		if ok and pages ~= nil then
			local fresh: { GlobalMMREntry } = {}
			local pageOk, items = pcall(function()
				return pages:GetCurrentPage()
			end)
			if pageOk and type(items) == "table" then
				for _, entry in items do
					local uid = tonumber(entry.key)
					local mmr = tonumber(entry.value)
					if uid ~= nil and uid > 0 and mmr ~= nil then
						table.insert(fresh, { UserId = uid, MMR = mmr })
					end
				end
			end
			if #fresh > 0 then
				globalMMRCache = fresh
			end
		end
	end

	local mergedByUid: { [number]: number } = {}
	for _, e in globalMMRCache do
		mergedByUid[e.UserId] = math.max(mergedByUid[e.UserId] or 0, e.MMR)
	end
	for _, plr in Players:GetPlayers() do
		local s = sessions[plr]
		if s ~= nil and plr.UserId > 0 then
			local best = math.max(s.Data.Ranked.Survivor.MMR, s.Data.Ranked.Killer.MMR)
			mergedByUid[plr.UserId] = best
		end
	end

	local list: { GlobalMMREntry } = {}
	for uid, mmr in mergedByUid do
		table.insert(list, { UserId = uid, MMR = mmr })
	end
	table.sort(list, function(a, b)
		if a.MMR ~= b.MMR then
			return a.MMR > b.MMR
		end
		return a.UserId < b.UserId
	end)
	while #list > maxCount do
		table.remove(list)
	end
	return list
end

--------------------------------------------------------------------------------
-- Remotes (client requests are untrusted)
--------------------------------------------------------------------------------

local function passesCooldown(player: Player): boolean
	local now = os.clock()
	local last = lastRemoteCall[player]
	if last ~= nil and now - last < REMOTE_COOLDOWN_SECONDS then
		return false
	end
	lastRemoteCall[player] = now
	return true
end

-- GetProfile token bucket: a burst for UI start-up, then a steady trickle.
local PROFILE_FETCH_BURST = 6
local PROFILE_FETCH_PER_SECOND = 2

local function allowProfileFetch(player: Player): boolean
	local now = os.clock()
	local bucket = profileFetchBuckets[player]
	if bucket == nil then
		bucket = { Tokens = PROFILE_FETCH_BURST, At = now }
		profileFetchBuckets[player] = bucket
	end
	bucket.Tokens = math.min(PROFILE_FETCH_BURST, bucket.Tokens + (now - bucket.At) * PROFILE_FETCH_PER_SECOND)
	bucket.At = now
	if bucket.Tokens < 1 then
		return false
	end
	bucket.Tokens -= 1
	return true
end

local function bindRemotes()
	Remotes.Functions.GetProfile.OnServerInvoke = function(player: Player)
		if not allowProfileFetch(player) then
			return nil
		end
		local profile = PlayerDataManager.GetProfile(player)
		return if profile then deepCopy(profile) else nil
	end

	Remotes.Functions.EquipStyle.OnServerInvoke = function(player: Player, slot: unknown, styleId: unknown)
		if not passesCooldown(player) then
			return false, "TooFast"
		end
		if type(slot) ~= "number" or type(styleId) ~= "string" or #styleId > 64 then
			return false, "BadRequest"
		end
		return PlayerDataManager.EquipStyle(player, slot, styleId)
	end

	Remotes.Functions.EquipKiller.OnServerInvoke = function(player: Player, killerId: unknown)
		if not passesCooldown(player) then
			return false, "TooFast"
		end
		if type(killerId) ~= "string" or #killerId > 64 then
			return false, "BadRequest"
		end
		return PlayerDataManager.EquipKiller(player, killerId)
	end

	Remotes.Functions.SetActiveStyleSlot.OnServerInvoke = function(player: Player, slot: unknown)
		if not passesCooldown(player) then
			return false, "TooFast"
		end
		if type(slot) ~= "number" then
			return false, "BadRequest"
		end
		return PlayerDataManager.SetActiveStyleSlot(player, slot)
	end
end

--------------------------------------------------------------------------------
-- Lifecycle
--------------------------------------------------------------------------------

local MMR_BACKFILL_MARKER_KEY = "__Migration_MMR1000_v2"

-- One-time universe-wide backfill for legacy testers who played when StartingMMR was 500:
-- raises every offline PlayerData profile (< 1000 MMR, SchemaVersion < 2) and ChosenBestMMR_v1
-- OrderedDataStore entry (< 1000) cleanly up to StartingMMR (1000). Runs strictly once.
local function runLegacyMMR1000Backfill()
	if not getBackend().Persistent then
		return
	end
	local targetMMR = GameConfigs.Ranked.StartingMMR
	local okStore, store = pcall(function()
		return DataStoreService:GetDataStore(DataConfig.StoreName)
	end)
	if not okStore or store == nil then
		return
	end
	local okDone, alreadyDone = pcall(function()
		return store:GetAsync(MMR_BACKFILL_MARKER_KEY)
	end)
	if okDone and alreadyDone == true then
		return
	end

	print(`[PlayerDataManager] Running one-time MMR -> {targetMMR} backfill for legacy testers...`)
	local updatedProfiles = 0
	local profilesScanOk = false
	local okList, pages = pcall(function()
		return store:ListKeysAsync(DataConfig.KeyPrefix, 100)
	end)
	if okList and pages ~= nil then
		profilesScanOk = true
		while true do
			local okPage, items = pcall(function()
				return pages:GetCurrentPage()
			end)
			if not okPage or type(items) ~= "table" then
				profilesScanOk = false
				break
			end
			for _, keyInfo in items do
				local keyName = keyInfo.KeyName
				if type(keyName) == "string" then
					local changed = false
					pcall(function()
						store:UpdateAsync(keyName, function(raw: any): any
							changed = false
							if type(raw) ~= "table" or type(raw.Data) ~= "table" then
								return nil
							end
							-- Skip active session-locked profiles; sanitizeData migrates them on load.
							if raw.Lock ~= nil and type(raw.Lock.Timestamp) == "number"
								and (os.time() - raw.Lock.Timestamp) < DataConfig.SessionLockStaleSeconds
							then
								return nil
							end
							local d = raw.Data
							local prevSchema = if type(d.SchemaVersion) == "number" then d.SchemaVersion else 1
							if prevSchema >= 2 then
								return nil
							end
							if type(d.MMR) == "number" and d.MMR < targetMMR then
								d.MMR = targetMMR
								changed = true
							end
							if type(d.Ranked) == "table" then
								for _, rKey in { "Survivor", "Killer" } do
									local rs = d.Ranked[rKey]
									if type(rs) == "table" and type(rs.MMR) == "number" and rs.MMR < targetMMR then
										rs.MMR = targetMMR
										changed = true
									end
								end
							end
							d.SchemaVersion = DataConfig.SchemaVersion
							if not changed then
								return nil
							end
							return raw
						end)
					end)
					if changed then
						updatedProfiles += 1
						task.wait(0.2)
					end
				end
			end
			if pages.IsFinished then
				break
			end
			local okNext = pcall(function()
				pages:AdvanceToNextPageAsync()
			end)
			if not okNext then
				profilesScanOk = false
				break
			end
		end
	end

	-- Also bump any legacy < 1000 entries on the global ChosenBestMMR_v1 Hall of Fame OrderedDataStore!
	local updatedBoard = 0
	local boardScanOk = true
	local ordered = getGlobalMMRStore()
	if ordered ~= nil then
		boardScanOk = false
		local okBoard, bPages = pcall(function()
			return ordered:GetSortedAsync(true, 100)
		end)
		if okBoard and bPages ~= nil then
			boardScanOk = true
			while true do
				local okP, entries = pcall(function()
					return bPages:GetCurrentPage()
				end)
				if not okP or type(entries) ~= "table" then
					boardScanOk = false
					break
				end
				local hitCeiling = false
				for _, entry in entries do
					local val = tonumber(entry.value)
					if val ~= nil and val < targetMMR then
						pcall(function()
							ordered:SetAsync(tostring(entry.key), math.floor(targetMMR))
						end)
						updatedBoard += 1
						task.wait(0.15)
					elseif val ~= nil and val >= targetMMR then
						hitCeiling = true
						break
					end
				end
				if hitCeiling or bPages.IsFinished then
					break
				end
				local okN = pcall(function()
					bPages:AdvanceToNextPageAsync()
				end)
				if not okN then
					boardScanOk = false
					break
				end
			end
		end
	end

	if profilesScanOk and boardScanOk then
		pcall(function()
			store:SetAsync(MMR_BACKFILL_MARKER_KEY, true)
		end)
	end
	print(`[PlayerDataManager] MMR backfill complete (marker={profilesScanOk and boardScanOk}): {updatedProfiles} profile(s), {updatedBoard} leaderboard entry(s) bumped to {targetMMR}.`)
end

function PlayerDataManager.Start()
	if started then
		return
	end
	started = true

	local resolved = resolveBackend()
	backend = resolved
	print(`[PlayerDataManager] started, storage: {resolved.Name}`)

	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	game:BindToClose(onServerClose)
	bindRemotes()
	task.spawn(runAutosave)
	task.spawn(runLegacyMMR1000Backfill)
end

return PlayerDataManager
