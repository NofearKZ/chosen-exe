--!strict
--[[
	Remotes
	Single registry of every RemoteEvent / RemoteFunction, kept in ReplicatedStorage.Remotes.

	Server: the first require creates the folder and all remotes (reuses existing ones).
	Client: waits for each remote the server created.
	The server bootstrap requires this module before anything else, so clients never wait long.

	Usage:
		local Remotes = require(ReplicatedStorage.Shared.Remotes)
		Remotes.Events.JoinQueue:FireServer("Ranked")
		local ok, err = Remotes.Functions.EquipStyle:InvokeServer(1, "Speedster_Glitch")

	Direction legend: C->S client fires/invokes server, S->C server fires client.
	All C->S payloads are untrusted: validate types, ranges and ownership on the server.
	RemoteFunctions are only ever invoked by clients (never InvokeClient).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FOLDER_NAME = "Remotes"
local IS_SERVER = RunService:IsServer()

local function getFolder(): Folder
	if IS_SERVER then
		local existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
		if existing then
			assert(existing:IsA("Folder"), `ReplicatedStorage.{FOLDER_NAME} exists but is not a Folder`)
			return existing :: Folder
		end
		local folder = Instance.new("Folder")
		folder.Name = FOLDER_NAME
		folder.Parent = ReplicatedStorage
		return folder
	end

	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME)
	assert(folder:IsA("Folder"), `ReplicatedStorage.{FOLDER_NAME} is not a Folder`)
	return folder :: Folder
end

local folder = getFolder()

local function getRemote(name: string, className: "RemoteEvent" | "RemoteFunction"): Instance
	if IS_SERVER then
		local existing = folder:FindFirstChild(name)
		if existing then
			assert(existing.ClassName == className, `Remote {name} exists as {existing.ClassName}, expected {className}`)
			return existing
		end
		local remote = Instance.new(className)
		remote.Name = name
		remote.Parent = folder
		return remote
	end

	local remote = folder:WaitForChild(name)
	assert(remote.ClassName == className, `Remote {name} is {remote.ClassName}, expected {className}`)
	return remote
end

local function event(name: string): RemoteEvent
	return getRemote(name, "RemoteEvent") :: RemoteEvent
end

local function func(name: string): RemoteFunction
	return getRemote(name, "RemoteFunction") :: RemoteFunction
end

local Remotes = {
	Events = {
		-- General
		Notify = event("Notify"), -- S->C (messageKey: string, args: {any}?) toast / system message

		-- Lobby & matchmaking
		SelectRole = event("SelectRole"), -- C->S (role: "Survivor" | "Killer")
		JoinQueue = event("JoinQueue"), -- C->S (mode: "Casual" | "Ranked")
		LeaveQueue = event("LeaveQueue"), -- C->S ()
		QueueStatus = event("QueueStatus"), -- S->C (status table)
		ToggleLobbyReady = event("ToggleLobbyReady"), -- C->S (ready: boolean, mode: "Casual" | "Ranked", role: "Survivor" | "Killer"?)
		SetLobbyPrivacy = event("SetLobbyPrivacy"), -- C->S (privacy: "Open" | "Friends" | "Closed") Host only
		LobbyRoomUpdate = event("LobbyRoomUpdate"), -- S->C (room snapshot: players, ready flags, privacy, host, countdown)
		OpenLobbyModal = event("OpenLobbyModal"), -- S->C (tab: "Play" | "Gacha" | "Wardrobe" | "Mastery" | "Quests")
		QuestProgressUpdated = event("QuestProgressUpdated"), -- S->C (dailyQuests table)

		-- Retention (RetentionManager) & purchases (PurchaseManager)
		RewardToast = event("RewardToast"), -- S->C (kind: "Login" | "Tutorial" | "Purchase", info: {Title, Coins?, NormalSpins?, LuckySpins?, Streak?})
		TutorialStep = event("TutorialStep"), -- C->S (step: number) the next tutorial step the player reached
		SaveSettings = event("SaveSettings"), -- C->S (values: {[name]: number | boolean}) Settings menu, see SettingsSync

		-- Ranked draft (30s ban & pick)
		DraftStateChanged = event("DraftStateChanged"), -- S->C (draft state; Killer pick hidden from survivors)
		DraftAction = event("DraftAction"), -- C->S (action: "Ban" | "Pick", id: string)

		-- Match flow
		MatchStateChanged = event("MatchStateChanged"), -- S->C (state table; never contains the Chosen)
		TimerSync = event("TimerSync"), -- S->C (remainingSeconds: number, limitSeconds: number)
		MatchResults = event("MatchResults"), -- S->C (results table: outcome, medals, rank changes)
		PlayVictoryScene = event("PlayVictoryScene"), -- S->C (killerId, skinId, resultsData) play victory cutscene or fallback darken
		ResetVictoryScene = event("ResetVictoryScene"), -- S->C () clean up victory scene & overlays
		FadeVictoryText = event("FadeVictoryText"), -- S->C () smoothly fade out victory scene overlay text
		ShowMatchSummary = event("ShowMatchSummary"), -- S->C (personal match summary & rewards payload)
		CloseMatchSummary = event("CloseMatchSummary"), -- S->C () close match summary UI & cancel animations
		RequestReturnToLobby = event("RequestReturnToLobby"), -- C->S () player clicked "Return to Lobby" early

		-- Hidden Chosen: fired ONLY to alive survivors, never to the Killer
		UpdateChosenUI = event("UpdateChosenUI"), -- S->C (chosenUserId: number?)

		-- Altars & QTE
		AltarInteract = event("AltarInteract"), -- C->S (altarId: string, holding: boolean)
		AltarKick = event("AltarKick"), -- C->S (altarId: string) Killer only
		AltarProgress = event("AltarProgress"), -- S->C (altarId, progress, restoredCount)
		QTEPrompt = event("QTEPrompt"), -- S->C (prompt table: Id, WarningSeconds, NeedleSeconds, ZoneStart, ZoneSize, GreatSize)
		QTEResult = event("QTEResult"), -- C->S (qteId, needlePosition 0..1) - clamped to what the server clock allows
		QTEOutcome = event("QTEOutcome"), -- S->C (qteId, result: "Great" | "Good" | "Fail")
		LoudNoise = event("LoudNoise"), -- S->C Killer only (position: Vector3, source: string)

		-- Combat, health & Void Cocoons
		KillerAttack = event("KillerAttack"), -- C->S () - server picks the target in front of the Killer
		HealthStateChanged = event("HealthStateChanged"), -- S->C (userId, state)
		CocoonStateChanged = event("CocoonStateChanged"), -- S->C (userId, stage, endsAtServerTime)
		CocoonBreak = event("CocoonBreak"), -- C->S (targetUserId: number, holding: boolean)
		ApplyKnockback = event("ApplyKnockback"), -- S->C (velocity: Vector3) to the knocked-back player
		AuraReveal = event("AuraReveal"), -- S->C (userId, seconds) highlight a player through walls (Killer aura for survivors; Chosen/Super aura for the Killer in the finale)

		-- Final phase: Super form & duel
		SuperAbility = event("SuperAbility"), -- C->S (ability: "HomingStrike" | "SuperQ" | "AuraDash"; "SuperQ" = the form's [Q] move, "ChaosBurst" is accepted as an alias)
		SuperRingsChanged = event("SuperRingsChanged"), -- S->C (rings, maxRings)
		DuelStateChanged = event("DuelStateChanged"), -- S->C (killerHP, killerMaxHP)

		-- Dynamic match events
		MatchEventAnnounced = event("MatchEventAnnounced"), -- S->C (eventId, triggerAtSeconds) Ranked only
		MatchEventTriggered = event("MatchEventTriggered"), -- S->C (eventId, durationSeconds)

		-- Class, Hero & Killer abilities + VFX/SFX broadcast
		ClassAbility = event("ClassAbility"), -- C->S () legacy alias -> HeroAbility("F")
		HeroAbility = event("HeroAbility"), -- C->S (slot: "Q" | "E" | "F" | "C") survivor hero skill / Chosen Awaken
		KillerAbility = event("KillerAbility"), -- C->S (slot: "Primary" | "Secondary")
		PassiveAction = event("PassiveAction"), -- C->S (action: "SpinJump" | "RingBoostStart" | "RingBoostStop")
		AbilityFeedback = event("AbilityFeedback"), -- S->C (payload: {Key, CooldownSeconds, AbilityId, CasterUserId, StaminaRestore?})
		GameVFX = event("GameVFX"), -- S->C (effectType: string, position: Vector3, extra: any?)

		-- Team pings (survivors -> survivors only)
		PingRequest = event("PingRequest"), -- C->S (pingType: string, position: Vector3)
		PingBroadcast = event("PingBroadcast"), -- S->C (fromUserId, pingType, position)

		-- Studio-only solo dev testing (strictly ignored outside RunService:IsStudio())
		StudioDevAction = event("StudioDevAction"), -- C->S (action: string, payload: any?)

		-- Arena admin panel (server checks AdminAccess.IsAdmin on every call)
		AdminAction = event("AdminAction"), -- C->S (action: "Restart" | "SpawnDummy" | "TriggerSuper" | "EndMatch", payload: any?)
	},

	Functions = {
		-- Player data (PlayerDataManager)
		GetProfile = func("GetProfile"), -- C->S () -> profile snapshot | nil
		EquipStyle = func("EquipStyle"), -- C->S (slot: number, styleId: string) -> (ok, errorCode?)
		SetActiveStyleSlot = func("SetActiveStyleSlot"), -- C->S (slot: number) -> (ok, errorCode?)
		EquipKiller = func("EquipKiller"), -- C->S (killerId: string | "Random") -> (ok, errorCode?) killer for Casual

		-- Gacha & Shop (GachaManager)
		RequestSpin = func("RequestSpin"), -- C->S (lucky: boolean) -> spin result | (false, errorCode)
		BuySpin = func("BuySpin"), -- C->S (lucky: boolean) -> (true, {Coins, NormalSpins, LuckySpins}) | (false, errorCode)

		-- Daily Quests (DailyQuestsManager)
		ClaimQuest = func("ClaimQuest"), -- C->S (questId: string) -> (true, rewardTable) | (false, errorCode)

		-- TimeTrial Global Leaderboard (TimeTrial)
		GetTimeTrialLeaderboard = func("GetTimeTrialLeaderboard"), -- C->S () -> { Global: {...}, BestLap: number? }
	},
}

table.freeze(Remotes.Events)
table.freeze(Remotes.Functions)

return table.freeze(Remotes)
