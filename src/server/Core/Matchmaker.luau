--!strict
--[[
	Matchmaker (server)

	Lobby server:
	  - Players pick a role (SelectRole) and join a queue (JoinQueue: "Casual" | "Ranked").
	  - Ranked only groups players of the EXACT same rank for their queued role
	    (Killer by KillerRank, Survivors by SurvivorRank).
	  - A match is 1 Killer + MinSurvivors..MaxSurvivors: it starts at once when the
	    group is full, or with at least MinSurvivors once the oldest player waited FillWaitSeconds
	    and nobody joined for QueueSettleSeconds (FillWaitMaxSeconds starts it anyway).
	  - Casual role fill: with no Killer (or only Killers) queued for RoleFillSeconds, a random
	    Survivor becomes the Killer (or extra Killers become Survivors).
	  - Live: TeleportService:ReserveServer(MATCH_PLACE_ID) -> match metadata (MatchId,
	    IsRanked, KillerUserId, SurvivorUserIds) written to MemoryStoreService with a
	    120 s TTL under the reserved server's PrivateServerId -> TeleportAsync.

	Match server (game.PlaceId == MATCH_PLACE_ID):
	  - Reads the metadata by game.PrivateServerId. TeleportData is never trusted.
	  - Anyone who is not a participant is sent back to the lobby.
	  - ReturnToLobby(players) teleports players to LOBBY_PLACE_ID after the final.

	Studio test mode (GameConfigs.IsStudioTestMode while running in Studio):
	  - No ReserveServer / MemoryStore / teleports. The match runs in this server:
	    LocalMatchStarted fires and GameManager picks it up. ReturnToLobby resets queue state.
	  - Smaller groups are allowed (StudioTestMinSurvivors, solo survivor).
	  - The flag is ignored on live servers.
	  - The arena map exists only in the match place. Playtesting the lobby place cannot
	    start a match (NoArenaHere); playtesting the match place queues everyone present
	    after StudioArenaGatherSeconds, the first to join as Killer when two or more wait.
]]

local HttpService = game:GetService("HttpService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)
local PlayerDataManager = require(script.Parent.PlayerDataManager)
local AdminAccess = require(script.Parent.Parent.Systems.AdminAccess)
local Analytics = require(script.Parent.Parent.Systems.Analytics)

type Role = GameConfigs.Role
type MatchMode = GameConfigs.MatchMode
type RankId = GameConfigs.RankId

--------------------------------------------------------------------------------
-- Types
--------------------------------------------------------------------------------

export type QueueState = "Idle" | "Queued" | "MatchFound" | "Teleporting" | "InMatch"

export type MatchInfo = {
	MatchId: string,
	Mode: MatchMode,
	IsRanked: boolean,
	Rank: RankId?, -- shared rank of a Ranked match
	KillerUserId: number, -- 0 = no Killer (Studio solo test only)
	SurvivorUserIds: { number },
	CreatedAt: number,
	-- Admin test matches (AdminAccess / Arena admin panel) only:
	AdminTest: boolean?, -- no rewards, admins stay in the arena when it ends
	AdminKillerId: string?, -- forced Killer id
	AdminStyles: { [string]: string }?, -- tostring(userId) -> forced survivor style id
}

export type QueueEntry = {
	Player: Player,
	Mode: MatchMode,
	Role: Role,
	Rank: RankId?,
	JoinedAt: number, -- os.clock()
}

export type MatchGroup = {
	Mode: MatchMode,
	Rank: RankId?,
	Killer: QueueEntry?,
	Survivors: { QueueEntry },
}

export type MatchSettings = {
	MinSurvivors: number,
	MaxSurvivors: number,
	FillWaitSeconds: number,
	QueueSettleSeconds: number,
	FillWaitMaxSeconds: number,
	RoleFillSeconds: number, -- math.huge = never reassign roles
	RequireExactRank: boolean,
	AllowSoloSurvivor: boolean,
}

export type QueueStatus = {
	State: QueueState,
	Mode: MatchMode?,
	Role: Role?,
	Rank: RankId?,
	WaitSeconds: number?,
	QueuedKillers: number?,
	QueuedSurvivors: number?,
	MatchId: string?,
	Error: string?,
}

type Bucket = {
	Mode: MatchMode,
	Rank: RankId?,
	Killers: { QueueEntry },
	Survivors: { QueueEntry },
}

type Reservation = {
	AccessCode: string,
	PrivateServerId: string,
}

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

local MatchmakingConfig = GameConfigs.Matchmaking
local MatchConfig = GameConfigs.Match

local Matchmaker = {}

-- Studio test mode: a match was formed and must run in this server.
local localMatchStarted: Signal.Signal<MatchInfo> = Signal.new()
Matchmaker.LocalMatchStarted = localMatchStarted

-- Match server: participants validated against MemoryStore metadata.
local matchInfoLoaded: Signal.Signal<MatchInfo> = Signal.new()
Matchmaker.MatchInfoLoaded = matchInfoLoaded

local started = false
local localTestMode = false
local joinCounter = 0
local joinOrder: { [Player]: number } = {}

-- Lobby
export type LobbyPrivacy = "Open" | "Friends" | "Closed"
local selectedRoles: { [Player]: Role } = {}
local selectedModes: { [Player]: MatchMode } = {}
local lobbyReady: { [Player]: boolean } = {}
local lobbyHost: Player? = nil
local lobbyPrivacy: LobbyPrivacy = "Open"
local friendCache: { [string]: boolean } = {}
local states: { [Player]: QueueState } = {}
local queue: { [Player]: QueueEntry } = {}
local lastRemoteCall: { [Player]: { [string]: number } } = {}
local localMatches: { [string]: MatchInfo } = {}
local playerLocalMatch: { [Player]: string } = {}
local allReadySince: number? = nil
local ALL_READY_COUNTDOWN = 5

local function refreshLobbyHost()
	if lobbyHost ~= nil and lobbyHost.Parent ~= nil then
		return
	end
	lobbyHost = nil
	local bestOrder = math.huge
	for _, p in Players:GetPlayers() do
		local ord = joinOrder[p] or math.huge
		if ord < bestOrder then
			bestOrder = ord
			lobbyHost = p
		end
	end
end

local function canJoinLobbyMatch(player: Player): (boolean, string?)
	refreshLobbyHost()
	local host = lobbyHost
	if host == nil or player == host then
		return true, nil
	end
	if lobbyPrivacy == "Closed" then
		return false, "LobbyClosed"
	end
	if lobbyPrivacy == "Friends" then
		local cacheKey = `{player.UserId}:{host.UserId}`
		local cached = friendCache[cacheKey]
		if cached == nil then
			local ok, isFriend = pcall(function()
				return player:IsFriendsWith(host.UserId)
			end)
			cached = ok and isFriend == true
			friendCache[cacheKey] = cached
		end
		if not cached then
			return false, "LobbyFriendsOnly"
		end
	end
	return true, nil
end

-- Match server
local currentMatch: MatchInfo? = nil
local matchInfoResolved = false

local reservationMap: MemoryStoreHashMap? = nil

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

local function isLocalTestMode(): boolean
	return GameConfigs.IsStudioTestMode and RunService:IsStudio()
end

local function isMatchPlace(): boolean
	return GameConfigs.MATCH_PLACE_ID ~= 0 and game.PlaceId == GameConfigs.MATCH_PLACE_ID
end

-- The arena map lives only in the match place.
local function arenaPresent(): boolean
	return workspace:FindFirstChild(GameConfigs.World.Altars) ~= nil
end

-- True on a reserved match server (never in Studio test mode).
function Matchmaker.IsMatchServer(): boolean
	return not isLocalTestMode() and isMatchPlace()
end

function Matchmaker.IsLocalTestMode(): boolean
	return localTestMode
end

-- The arena (match) place, live or in Studio (an unsaved copy is detected by its map).
function Matchmaker.IsArenaPlace(): boolean
	return isMatchPlace() or (RunService:IsStudio() and arenaPresent())
end

-- While an admin test match runs, the Studio arena auto-queue must not start its own match.
local autoQueueHeld = false
function Matchmaker.SetAutoQueueHeld(held: boolean)
	autoQueueHeld = held
end

local function getReservationMap(): MemoryStoreHashMap
	if reservationMap == nil then
		reservationMap = MemoryStoreService:GetHashMap(MatchmakingConfig.ReservationMapName)
	end
	return reservationMap :: MemoryStoreHashMap
end

local function getSettings(): MatchSettings
	return {
		MinSurvivors = if localTestMode then MatchmakingConfig.StudioTestMinSurvivors else MatchConfig.MinSurvivors,
		MaxSurvivors = MatchConfig.MaxSurvivors,
		FillWaitSeconds = if localTestMode
			then MatchmakingConfig.StudioTestFillWaitSeconds
			else MatchmakingConfig.FillWaitSeconds,
		QueueSettleSeconds = if localTestMode then 0 else MatchmakingConfig.QueueSettleSeconds,
		FillWaitMaxSeconds = if localTestMode
			then MatchmakingConfig.StudioTestFillWaitSeconds
			else MatchmakingConfig.FillWaitMaxSeconds,
		RoleFillSeconds = if localTestMode then math.huge else MatchmakingConfig.RoleFillSeconds,
		RequireExactRank = MatchmakingConfig.RankedRequireExactRank,
		AllowSoloSurvivor = localTestMode and MatchmakingConfig.StudioTestAllowSoloSurvivor,
	}
end

local function sendStatus(player: Player, status: QueueStatus)
	if player.Parent == nil then
		return
	end
	player:SetAttribute("QueueState", status.State)
	Remotes.Events.QueueStatus:FireClient(player, status)
end

local function setIdle(player: Player, errorCode: string?)
	states[player] = "Idle"
	queue[player] = nil
	lobbyReady[player] = false
	player:SetAttribute("LobbyReady", false)
	sendStatus(player, { State = "Idle", Role = selectedRoles[player], Error = errorCode })
end

local function buildLobbyRoomSnapshot(now: number): { [string]: any }
	local settings = getSettings()
	local maxPlayers = 1 + settings.MaxSurvivors
	local minToStart = if settings.AllowSoloSurvivor then 1 else (1 + settings.MinSurvivors)
	local roster: { { [string]: any } } = {}
	local readyCount = 0
	local launching = false

	local allPlayers = Players:GetPlayers()
	table.sort(allPlayers, function(a: Player, b: Player): boolean
		return (joinOrder[a] or 0) < (joinOrder[b] or 0)
	end)

	local oldestWait = 0
	for _, p in allPlayers do
		local st = states[p] or "Idle"
		local isReady = lobbyReady[p] == true or st == "Queued" or st == "MatchFound" or st == "Teleporting"
		if isReady then
			readyCount += 1
		end
		if st == "MatchFound" or st == "Teleporting" then
			launching = true
		end
		local qEntry = queue[p]
		if qEntry ~= nil then
			oldestWait = math.max(oldestWait, now - qEntry.JoinedAt)
		end
		table.insert(roster, {
			UserId = p.UserId,
			Name = p.Name,
			DisplayName = p.DisplayName,
			Role = selectedRoles[p] or "Survivor",
			Mode = selectedModes[p] or "Casual",
			Ready = isReady,
			QueueState = st,
			EquippedStyle = tostring(p:GetAttribute("EquippedStyle") or "Speedster_Default"),
			EquippedKiller = tostring(p:GetAttribute("EquippedKiller") or "Random"),
			SurvivorRank = tostring(p:GetAttribute("SurvivorRank") or "C"),
			KillerRank = tostring(p:GetAttribute("KillerRank") or "C"),
		})
	end

	local totalCount = #roster
	local allReady = totalCount >= minToStart and readyCount == totalCount and not launching
	local countdownSeconds: number? = nil
	if allReady and allReadySince ~= nil then
		countdownSeconds = math.max(0, math.ceil(ALL_READY_COUNTDOWN - (now - allReadySince)))
	elseif readyCount >= minToStart and not launching and oldestWait > 0 then
		countdownSeconds = math.max(0, math.ceil(settings.FillWaitSeconds - oldestWait))
	end

	refreshLobbyHost()
	return {
		Players = roster,
		ReadyCount = readyCount,
		TotalCount = totalCount,
		MinToStart = minToStart,
		MaxPlayers = maxPlayers,
		AllReady = allReady,
		CountdownSeconds = countdownSeconds,
		Launching = launching,
		StudioPreview = localTestMode and not arenaPresent(),
		Privacy = lobbyPrivacy,
		HostUserId = if lobbyHost ~= nil then lobbyHost.UserId else 0,
	}
end

local function broadcastLobbyRoom()
	if Matchmaker.IsMatchServer() then
		return
	end
	local snapshot = buildLobbyRoomSnapshot(os.clock())
	Remotes.Events.LobbyRoomUpdate:FireAllClients(snapshot)
end

local function passesCooldown(player: Player, action: string): boolean
	local now = os.clock()
	local perPlayer = lastRemoteCall[player]
	if perPlayer == nil then
		perPlayer = {}
		lastRemoteCall[player] = perPlayer
	end
	local last = perPlayer[action]
	if last ~= nil and now - last < MatchmakingConfig.RemoteCooldownSeconds then
		return false
	end
	perPlayer[action] = now
	return true
end

local function entriesOf(group: MatchGroup): { QueueEntry }
	local entries = table.clone(group.Survivors)
	if group.Killer then
		table.insert(entries, 1, group.Killer)
	end
	return entries
end

local function bucketKey(entry: QueueEntry, settings: MatchSettings): string
	if entry.Mode == "Ranked" and settings.RequireExactRank then
		return `Ranked:{entry.Rank or "?"}`
	end
	return entry.Mode
end

local function byJoinTime(a: QueueEntry, b: QueueEntry): boolean
	return a.JoinedAt < b.JoinedAt
end

function Matchmaker.GetRoleInMatch(info: MatchInfo, userId: number): Role?
	if info.KillerUserId ~= 0 and info.KillerUserId == userId then
		return "Killer"
	end
	if table.find(info.SurvivorUserIds, userId) then
		return "Survivor"
	end
	return nil
end

--------------------------------------------------------------------------------
-- Matching (pure, exposed for tests)
--------------------------------------------------------------------------------

--[[
	Groups queue entries into matches. Ranked entries only meet entries of the same
	rank. Inside a bucket the longest-waiting players go first.
]]
function Matchmaker.FindMatches(entries: { QueueEntry }, now: number, settings: MatchSettings): { MatchGroup }
	local buckets: { [string]: Bucket } = {}
	for _, entry in entries do
		local key = bucketKey(entry, settings)
		local bucket = buckets[key]
		if bucket == nil then
			bucket = {
				Mode = entry.Mode,
				Rank = if entry.Mode == "Ranked" and settings.RequireExactRank then entry.Rank else nil,
				Killers = {},
				Survivors = {},
			}
			buckets[key] = bucket
		end
		if entry.Role == "Killer" then
			table.insert(bucket.Killers, entry)
		else
			table.insert(bucket.Survivors, entry)
		end
	end

	local groups: { MatchGroup } = {}
	for _, bucket in buckets do
		table.sort(bucket.Killers, byJoinTime)
		table.sort(bucket.Survivors, byJoinTime)

		local killerIndex, survivorIndex = 1, 1
		while killerIndex <= #bucket.Killers do
			local available = #bucket.Survivors - survivorIndex + 1
			if available < settings.MinSurvivors then
				break
			end
			local count = math.min(available, settings.MaxSurvivors)
			if available < settings.MaxSurvivors then
				-- Not full: wait for FillWaitSeconds, and until the queue has been quiet for
				-- QueueSettleSeconds so a group of friends joining a few seconds apart stays together.
				local killerJoined = bucket.Killers[killerIndex].JoinedAt
				local oldest, newest = killerJoined, killerJoined
				for index = survivorIndex, survivorIndex + count - 1 do
					local joined = bucket.Survivors[index].JoinedAt
					oldest = math.min(oldest, joined)
					newest = math.max(newest, joined)
				end
				local waited = now - oldest
				local settled = now - newest >= settings.QueueSettleSeconds
				if waited < settings.FillWaitSeconds or (not settled and waited < settings.FillWaitMaxSeconds) then
					break
				end
			end
			table.insert(groups, {
				Mode = bucket.Mode,
				Rank = bucket.Rank,
				Killer = bucket.Killers[killerIndex],
				Survivors = table.move(bucket.Survivors, survivorIndex, survivorIndex + count - 1, 1, {}),
			})
			killerIndex += 1
			survivorIndex += count
		end

		-- Studio solo test: lone survivors OR a lone Killer can start solo after the fill wait.
		if settings.AllowSoloSurvivor and killerIndex > #bucket.Killers and survivorIndex <= #bucket.Survivors then
			local oldest = bucket.Survivors[survivorIndex].JoinedAt
			if now - oldest >= settings.FillWaitSeconds then
				local count = math.min(#bucket.Survivors - survivorIndex + 1, settings.MaxSurvivors)
				table.insert(groups, {
					Mode = bucket.Mode,
					Rank = bucket.Rank,
					Killer = nil,
					Survivors = table.move(bucket.Survivors, survivorIndex, survivorIndex + count - 1, 1, {}),
				})
			end
		elseif settings.AllowSoloSurvivor and killerIndex <= #bucket.Killers and survivorIndex > #bucket.Survivors then
			local oldest = bucket.Killers[killerIndex].JoinedAt
			if now - oldest >= settings.FillWaitSeconds then
				table.insert(groups, {
					Mode = bucket.Mode,
					Rank = bucket.Rank,
					Killer = bucket.Killers[killerIndex],
					Survivors = {},
				})
				killerIndex += 1
			end
		end
	end
	return groups
end

--------------------------------------------------------------------------------
-- Lobby: queue API
--------------------------------------------------------------------------------

-- Error codes: LeaveQueueFirst.
function Matchmaker.SelectRole(player: Player, role: Role): (boolean, string?)
	if (states[player] or "Idle") ~= "Idle" then
		return false, "LeaveQueueFirst"
	end
	selectedRoles[player] = role
	player:SetAttribute("SelectedRole", role)
	return true, nil
end

-- Error codes: NotLobby, NoArenaHere, AlreadyQueued, DataNotLoaded.
function Matchmaker.JoinQueue(player: Player, mode: MatchMode): (boolean, string?)
	if Matchmaker.IsMatchServer() then
		return false, "NotLobby"
	end
	if localTestMode and not arenaPresent() then
		return false, "NoArenaHere"
	end
	if (states[player] or "Idle") ~= "Idle" then
		return false, "AlreadyQueued"
	end
	if not PlayerDataManager.IsLoaded(player) then
		return false, "DataNotLoaded"
	end
	local allowed, privacyErr = canJoinLobbyMatch(player)
	if not allowed then
		return false, privacyErr
	end

	local role = selectedRoles[player] or "Survivor"
	local rank: RankId? = nil
	if mode == "Ranked" then
		local tier = PlayerDataManager.GetRank(player, role)
		if tier == nil then
			return false, "DataNotLoaded"
		end
		rank = tier.Id
	end

	queue[player] = {
		Player = player,
		Mode = mode,
		Role = role,
		Rank = rank,
		JoinedAt = os.clock(),
	}
	selectedModes[player] = mode
	lobbyReady[player] = true
	player:SetAttribute("LobbyReady", true)
	states[player] = "Queued"
	sendStatus(player, { State = "Queued", Mode = mode, Role = role, Rank = rank, WaitSeconds = 0 })
	broadcastLobbyRoom()
	Analytics.Onboarding(player, Analytics.OnboardingSteps.FirstQueue)
	Analytics.FunnelStart(player, "Queue")
	Analytics.FunnelStep(player, "Queue", 1, "Queued", Analytics.Fields(`Mode - {mode}`, `Role - {role}`))
	return true, nil
end

function Matchmaker.LeaveQueue(player: Player): boolean
	if states[player] ~= "Queued" and lobbyReady[player] ~= true then
		return false
	end
	setIdle(player)
	broadcastLobbyRoom()
	Analytics.FunnelEnd(player, "Queue")
	return true
end

function Matchmaker.GetQueueState(player: Player): QueueState
	return states[player] or "Idle"
end

--------------------------------------------------------------------------------
-- Lobby: launching matches
--------------------------------------------------------------------------------

local function createMatchInfo(group: MatchGroup): MatchInfo
	local survivorIds = {}
	for _, entry in group.Survivors do
		table.insert(survivorIds, entry.Player.UserId)
	end
	local killer = group.Killer
	return {
		MatchId = HttpService:GenerateGUID(false),
		Mode = group.Mode,
		IsRanked = group.Mode == "Ranked",
		Rank = group.Rank,
		KillerUserId = if killer then killer.Player.UserId else 0,
		SurvivorUserIds = survivorIds,
		CreatedAt = os.time(),
	}
end

-- Puts players of a failed launch back in the queue (keeping their wait time) or to Idle.
local function abortLaunch(group: MatchGroup, errorCode: string, requeue: boolean)
	for _, entry in entriesOf(group) do
		local player = entry.Player
		local state = states[player]
		if player.Parent ~= nil and (state == "MatchFound" or state == "Teleporting") then
			if requeue then
				queue[player] = entry
				states[player] = "Queued"
				sendStatus(player, {
					State = "Queued",
					Mode = entry.Mode,
					Role = entry.Role,
					Rank = entry.Rank,
					Error = errorCode,
				})
			else
				setIdle(player, errorCode)
			end
		end
	end
end

local function reserveMatchServer(): Reservation?
	for attempt = 1, MatchmakingConfig.ReserveRetryAttempts do
		local ok, accessCode, privateServerId = pcall(function()
			return TeleportService:ReserveServer(GameConfigs.MATCH_PLACE_ID)
		end)
		if ok then
			return { AccessCode = accessCode, PrivateServerId = privateServerId }
		end
		warn(`[Matchmaker] ReserveServer failed (attempt {attempt}): {accessCode}`)
		task.wait(attempt)
	end
	return nil
end

local function storeMatchInfo(privateServerId: string, info: MatchInfo): boolean
	for attempt = 1, MatchmakingConfig.ReserveRetryAttempts do
		local ok, err = pcall(function()
			getReservationMap():SetAsync(privateServerId, info, MatchmakingConfig.ReservationTTLSeconds)
		end)
		if ok then
			return true
		end
		warn(`[Matchmaker] MemoryStore SetAsync failed (attempt {attempt}): {err}`)
		task.wait(attempt)
	end
	return false
end

local function teleportPlayers(placeId: number, players: { Player }, options: TeleportOptions?): (boolean, string?)
	local lastError: string? = nil
	for attempt = 1, MatchmakingConfig.TeleportRetryAttempts do
		local ok, err = pcall(function()
			TeleportService:TeleportAsync(placeId, players, options)
		end)
		if ok then
			return true, nil
		end
		lastError = tostring(err)
		warn(`[Matchmaker] TeleportAsync to {placeId} failed (attempt {attempt}): {lastError}`)
		task.wait(attempt)
	end
	return false, lastError
end

local function allPresent(players: { Player }): boolean
	for _, player in players do
		if player.Parent == nil then
			return false
		end
	end
	return true
end

-- Saves and unlocks every profile right before a teleport (in parallel), so the
-- destination server loads them at once instead of waiting for this server to let go.
local function handOffProfiles(players: { Player })
	local pending = #players
	for _, player in players do
		task.spawn(function()
			PlayerDataManager.ReleaseForTeleport(player)
			pending -= 1
		end)
	end
	local deadline = os.clock() + MatchmakingConfig.ProfileHandOffTimeoutSeconds
	while pending > 0 and os.clock() < deadline do
		task.wait()
	end
end

-- A teleport failed: make the profiles of the players still here live again.
local function reclaimProfiles(players: { Player })
	for _, player in players do
		if player.Parent ~= nil then
			task.spawn(PlayerDataManager.ReclaimAfterTeleport, player)
		end
	end
end

local function launchMatch(group: MatchGroup)
	local info = createMatchInfo(group)
	local players: { Player } = {}
	for _, entry in entriesOf(group) do
		table.insert(players, entry.Player)
		states[entry.Player] = "MatchFound"
		sendStatus(entry.Player, { State = "MatchFound", Mode = info.Mode, Role = entry.Role, MatchId = info.MatchId })
		Analytics.FunnelStep(entry.Player, "Queue", 2, "MatchFound")
	end

	if localTestMode then
		localMatches[info.MatchId] = info
		for _, player in players do
			states[player] = "InMatch"
			playerLocalMatch[player] = info.MatchId
			sendStatus(player, { State = "InMatch", Mode = info.Mode, MatchId = info.MatchId })
		end
		print(`[Matchmaker] Studio test match {info.MatchId}: {info.Mode}, {#info.SurvivorUserIds} survivor(s), killer {info.KillerUserId}`)
		localMatchStarted:Fire(info)
		return
	end

	local reservation = reserveMatchServer()
	if reservation == nil then
		abortLaunch(group, "ReserveFailed", false)
		return
	end
	if not storeMatchInfo(reservation.PrivateServerId, info) then
		abortLaunch(group, "MatchStoreFailed", false)
		return
	end
	if not allPresent(players) then
		abortLaunch(group, "PlayerLeft", true)
		return
	end

	for _, player in players do
		states[player] = "Teleporting"
		sendStatus(player, { State = "Teleporting", Mode = info.Mode, MatchId = info.MatchId })
		Analytics.FunnelStep(player, "Queue", 3, "Teleporting")
	end

	handOffProfiles(players)

	local options = Instance.new("TeleportOptions")
	options.ReservedServerAccessCode = reservation.AccessCode
	options:SetTeleportData({ MatchId = info.MatchId }) -- display only; the match server never trusts it

	local ok = teleportPlayers(GameConfigs.MATCH_PLACE_ID, players, options)
	if not ok then
		reclaimProfiles(players)
		abortLaunch(group, "TeleportFailed", false)
		return
	end

	-- Watchdog: a player still here long after a successful TeleportAsync never left.
	task.delay(MatchmakingConfig.TeleportWatchdogSeconds, function()
		for _, player in players do
			if player.Parent ~= nil and states[player] == "Teleporting" then
				warn(`[Matchmaker] {player.Name} did not leave after the match teleport; back to Idle`)
				task.spawn(PlayerDataManager.ReclaimAfterTeleport, player)
				setIdle(player, "TeleportFailed")
			end
		end
	end)
end

local function sendQueuedStatuses(entries: { QueueEntry }, settings: MatchSettings, now: number)
	local killers: { [string]: number } = {}
	local survivors: { [string]: number } = {}
	for _, entry in entries do
		local key = bucketKey(entry, settings)
		if entry.Role == "Killer" then
			killers[key] = (killers[key] or 0) + 1
		else
			survivors[key] = (survivors[key] or 0) + 1
		end
	end
	for _, entry in entries do
		local key = bucketKey(entry, settings)
		sendStatus(entry.Player, {
			State = "Queued",
			Mode = entry.Mode,
			Role = entry.Role,
			Rank = entry.Rank,
			WaitSeconds = math.floor(now - entry.JoinedAt),
			QueuedKillers = killers[key] or 0,
			QueuedSurvivors = survivors[key] or 0,
		})
	end
end

-- Moves a queued player to another role (Casual role fill). Keeps their wait time.
local function setQueuedRole(entry: QueueEntry, role: Role)
	entry.Role = role
	selectedRoles[entry.Player] = role
	entry.Player:SetAttribute("SelectedRole", role)
	sendStatus(entry.Player, {
		State = "Queued",
		Mode = entry.Mode,
		Role = role,
		Error = if role == "Killer" then "RoleFilledKiller" else "RoleFilledSurvivor",
	})
end

--[[
	Casual only. A group of friends where nobody picked Killer (or everybody did) would
	wait forever: after RoleFillSeconds a random Survivor becomes the Killer, or the
	newest Killers become Survivors until one match can start.
]]
local function fillRoles(settings: MatchSettings, now: number)
	if settings.RoleFillSeconds == math.huge then
		return
	end
	local killers: { QueueEntry } = {}
	local survivors: { QueueEntry } = {}
	local oldest = math.huge
	for player, entry in queue do
		if player.Parent ~= nil and entry.Mode == "Casual" then
			table.insert(if entry.Role == "Killer" then killers else survivors, entry)
			oldest = math.min(oldest, entry.JoinedAt)
		end
	end
	if #killers + #survivors < 1 + settings.MinSurvivors or now - oldest < settings.RoleFillSeconds then
		return
	end
	if #killers == 0 then
		local pick = survivors[math.random(1, #survivors)]
		setQueuedRole(pick, "Killer")
		print(`[Matchmaker] role fill: {pick.Player.Name} is the Killer (nobody queued as Killer)`)
	elseif #survivors < settings.MinSurvivors then
		table.sort(killers, byJoinTime)
		local survivorCount = #survivors
		for index = #killers, 2, -1 do
			if survivorCount >= settings.MaxSurvivors then
				break
			end
			setQueuedRole(killers[index], "Survivor")
			survivorCount += 1
		end
		print(`[Matchmaker] role fill: {#killers - 1} extra Killer(s) moved to Survivor`)
	end
end

local function lobbyTick()
	local settings = getSettings()
	local now = os.clock()

	-- Track accelerated 5-second countdown when EVERY player in the lobby is Ready!
	local allPlayers = Players:GetPlayers()
	local minToStart = if settings.AllowSoloSurvivor then 1 else (1 + settings.MinSurvivors)
	local readyInServer = 0
	for _, p in allPlayers do
		if lobbyReady[p] == true or states[p] == "Queued" then
			readyInServer += 1
		end
	end
	if #allPlayers >= minToStart and readyInServer == #allPlayers then
		allReadySince = allReadySince or now
		if now - (allReadySince :: number) >= ALL_READY_COUNTDOWN then
			-- Accelerate FillWaitSeconds so the all-ready group launches immediately!
			settings.FillWaitSeconds = 0
			settings.QueueSettleSeconds = 0
		end
	else
		allReadySince = nil
	end

	fillRoles(settings, now)

	local entries: { QueueEntry } = {}
	for player, entry in queue do
		if player.Parent ~= nil then
			table.insert(entries, entry)
		end
	end

	for _, group in Matchmaker.FindMatches(entries, now, settings) do
		allReadySince = nil
		for _, entry in entriesOf(group) do
			queue[entry.Player] = nil
			states[entry.Player] = "MatchFound"
		end
		task.spawn(launchMatch, group)
	end

	local remaining: { QueueEntry } = {}
	for _, entry in queue do
		table.insert(remaining, entry)
	end
	sendQueuedStatuses(remaining, settings, now)
	broadcastLobbyRoom()
end

--------------------------------------------------------------------------------
-- Match server
--------------------------------------------------------------------------------

local function isValidMatchInfo(value: any): boolean
	return type(value) == "table"
		and type(value.MatchId) == "string"
		and type(value.KillerUserId) == "number"
		and type(value.SurvivorUserIds) == "table"
		and (value.Mode == "Casual" or value.Mode == "Ranked")
end

local function fetchMatchInfo(): MatchInfo?
	local key = game.PrivateServerId
	if key == "" then
		warn("[Matchmaker] match place is not running in a reserved server")
		return nil
	end
	for attempt = 1, MatchmakingConfig.MatchInfoFetchAttempts do
		local ok, value = pcall(function()
			return getReservationMap():GetAsync(key)
		end)
		if ok and isValidMatchInfo(value) then
			return value :: MatchInfo
		end
		if not ok then
			warn(`[Matchmaker] MemoryStore GetAsync failed (attempt {attempt}): {value}`)
		end
		task.wait(MatchmakingConfig.MatchInfoFetchDelaySeconds)
	end
	return nil
end

local function validateParticipant(player: Player)
	if not matchInfoResolved or player.Parent == nil then
		return
	end
	local info = currentMatch
	if info ~= nil and Matchmaker.GetRoleInMatch(info, player.UserId) ~= nil then
		return
	end
	if info == nil and AdminAccess.IsAdmin(player) then
		-- An admin opened the arena directly (no queued match): stay and use the admin panel.
		Remotes.Events.Notify:FireClient(player, "AdminNoMatch")
		return
	end
	local notice = if info == nil then "MatchDataMissing" else "NotInMatch"
	warn(`[Matchmaker] {player.Name} has no place in this server ({notice}); returning to lobby`)
	Remotes.Events.Notify:FireClient(player, notice)
	task.spawn(Matchmaker.ReturnToLobby, { player }, notice)
end

local function startMatchServer()
	Players.PlayerAdded:Connect(validateParticipant)

	-- A failed return teleport: the profile is already saved, so a kick loses nothing.
	TeleportService.TeleportInitFailed:Connect(function(instance: Instance, result: Enum.TeleportResult, message: string)
		if instance:IsA("Player") and instance.Parent ~= nil then
			local player = instance :: Player
			warn(`[Matchmaker] return teleport of {player.Name} failed: {result.Name} {message}`)
			player:Kick("The match is over. Please rejoin the lobby.")
		end
	end)

	task.spawn(function()
		currentMatch = fetchMatchInfo()
		matchInfoResolved = true
		local info = currentMatch
		if info ~= nil then
			print(`[Matchmaker] match {info.MatchId} loaded ({info.Mode})`)
		else
			-- Usually the arena place was opened directly instead of through the lobby queue.
			warn(`[Matchmaker] no match metadata for this server (private server id "{game.PrivateServerId}")`)
		end
		for _, player in Players:GetPlayers() do
			task.spawn(validateParticipant, player)
		end
		if info ~= nil then
			matchInfoLoaded:Fire(info)
		end
	end)
end

-- Match server: the validated metadata (nil until loaded or in the lobby).
function Matchmaker.GetCurrentMatch(): MatchInfo?
	return currentMatch
end

--------------------------------------------------------------------------------
-- Returning to the lobby
--------------------------------------------------------------------------------

local function releaseLocalMatchIfEmpty(matchId: string)
	for _, id in playerLocalMatch do
		if id == matchId then
			return
		end
	end
	localMatches[matchId] = nil
end

--[[
	After the final: match server -> teleport to LOBBY_PLACE_ID (kicks with a message if
	the teleport fails). Lobby / Studio test mode -> the players are already here: their
	queue state goes back to Idle. notice: optional Notify key the lobby shows on arrival.
]]
function Matchmaker.ReturnToLobby(players: { Player }, notice: string?): boolean
	local present: { Player } = {}
	for _, player in players do
		if player.Parent ~= nil then
			table.insert(present, player)
		end
	end
	if #present == 0 then
		return true
	end

	if not Matchmaker.IsMatchServer() then
		for _, player in present do
			local matchId = playerLocalMatch[player]
			playerLocalMatch[player] = nil
			setIdle(player)
			if matchId ~= nil then
				releaseLocalMatchIfEmpty(matchId)
			end
		end
		return true
	end

	local ok = false
	if GameConfigs.LOBBY_PLACE_ID ~= 0 then
		handOffProfiles(present)
		-- Display only: the lobby client skips the TV-room menu after a match and shows the notice.
		local options = Instance.new("TeleportOptions")
		options:SetTeleportData({ ReturnFromMatch = true, Notice = notice })
		ok = teleportPlayers(GameConfigs.LOBBY_PLACE_ID, present, options)
	else
		warn("[Matchmaker] LOBBY_PLACE_ID is not set")
	end
	if not ok then
		for _, player in present do
			if player.Parent ~= nil then
				player:Kick("The match is over. Please rejoin the lobby.")
			end
		end
	end
	return ok
end

--------------------------------------------------------------------------------
-- Lifecycle
--------------------------------------------------------------------------------

local function startLobby()
	local function onPlayerAdded(player: Player)
		joinCounter += 1
		joinOrder[player] = joinCounter
		selectedRoles[player] = "Survivor"
		selectedModes[player] = "Casual"
		lobbyReady[player] = false
		player:SetAttribute("SelectedRole", "Survivor")
		player:SetAttribute("LobbyReady", false)
		refreshLobbyHost()
		setIdle(player)
		broadcastLobbyRoom()
	end

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		queue[player] = nil
		states[player] = nil
		selectedRoles[player] = nil
		selectedModes[player] = nil
		lobbyReady[player] = nil
		lastRemoteCall[player] = nil
		joinOrder[player] = nil
		if lobbyHost == player then
			lobbyHost = nil
			refreshLobbyHost()
		end
		local matchId = playerLocalMatch[player]
		playerLocalMatch[player] = nil
		if matchId ~= nil then
			releaseLocalMatchIfEmpty(matchId)
		end
		broadcastLobbyRoom()
	end)

	Remotes.Events.SetLobbyPrivacy.OnServerEvent:Connect(function(player: Player, privacy: unknown)
		if not passesCooldown(player, "SetLobbyPrivacy") then
			return
		end
		refreshLobbyHost()
		if player ~= lobbyHost then
			sendStatus(player, { State = states[player] or "Idle", Role = selectedRoles[player], Error = "NotHost" })
			return
		end
		if privacy ~= "Open" and privacy ~= "Friends" and privacy ~= "Closed" then
			return
		end
		lobbyPrivacy = privacy :: LobbyPrivacy
		-- If host switches to Closed or Friends, unready any non-permitted players cleanly
		if lobbyPrivacy ~= "Open" then
			for _, other in Players:GetPlayers() do
				if other ~= lobbyHost then
					local allowed = canJoinLobbyMatch(other)
					if not allowed and (lobbyReady[other] == true or states[other] == "Queued") then
						Matchmaker.LeaveQueue(other)
					end
				end
			end
		end
		broadcastLobbyRoom()
	end)

	Remotes.Events.SelectRole.OnServerEvent:Connect(function(player: Player, role: unknown)
		if not passesCooldown(player, "SelectRole") or (role ~= "Survivor" and role ~= "Killer") then
			return
		end
		local ok, err = Matchmaker.SelectRole(player, if role == "Killer" then "Killer" else "Survivor")
		if ok then
			sendStatus(player, { State = "Idle", Role = selectedRoles[player] })
			broadcastLobbyRoom()
		else
			sendStatus(player, { State = states[player] or "Idle", Role = selectedRoles[player], Error = err })
		end
	end)

	Remotes.Events.ToggleLobbyReady.OnServerEvent:Connect(function(player: Player, ready: unknown, mode: unknown, role: unknown)
		if not passesCooldown(player, "ToggleLobbyReady") or type(ready) ~= "boolean" then
			return
		end
		local chosenMode: MatchMode = if mode == "Ranked" then "Ranked" else "Casual"
		selectedModes[player] = chosenMode
		if ready then
			local allowed, privacyErr = canJoinLobbyMatch(player)
			if not allowed then
				sendStatus(player, { State = states[player] or "Idle", Role = selectedRoles[player], Error = privacyErr })
				broadcastLobbyRoom()
				return
			end
			if (role == "Survivor" or role == "Killer") and (states[player] or "Idle") == "Idle" then
				Matchmaker.SelectRole(player, if role == "Killer" then "Killer" else "Survivor")
			end
			-- In Studio lobby place (where Arena map isn't present), allow visual Ready preview!
			if localTestMode and not arenaPresent() then
				lobbyReady[player] = true
				player:SetAttribute("LobbyReady", true)
				sendStatus(player, { State = "Queued", Mode = chosenMode, Role = selectedRoles[player], WaitSeconds = 0 })
				broadcastLobbyRoom()
				return
			end
			local ok, err = Matchmaker.JoinQueue(player, chosenMode)
			if not ok then
				sendStatus(player, { State = states[player] or "Idle", Role = selectedRoles[player], Error = err })
			end
			broadcastLobbyRoom()
		else
			Matchmaker.LeaveQueue(player)
		end
	end)

	Remotes.Events.JoinQueue.OnServerEvent:Connect(function(player: Player, mode: unknown, role: unknown)
		if not passesCooldown(player, "JoinQueue") or (mode ~= "Casual" and mode ~= "Ranked") then
			return
		end
		if (role == "Survivor" or role == "Killer") and (states[player] or "Idle") == "Idle" then
			Matchmaker.SelectRole(player, if role == "Killer" then "Killer" else "Survivor")
		end
		local ok, err = Matchmaker.JoinQueue(player, if mode == "Ranked" then "Ranked" else "Casual")
		if not ok then
			sendStatus(player, { State = states[player] or "Idle", Role = selectedRoles[player], Error = err })
		end
	end)

	Remotes.Events.LeaveQueue.OnServerEvent:Connect(function(player: Player)
		if passesCooldown(player, "LeaveQueue") then
			Matchmaker.LeaveQueue(player)
		end
	end)

	TeleportService.TeleportInitFailed:Connect(function(player: Instance, result: Enum.TeleportResult, message: string)
		if player:IsA("Player") and states[player :: Player] == "Teleporting" then
			warn(`[Matchmaker] teleport of {player.Name} failed: {result.Name} {message}`)
			task.spawn(PlayerDataManager.ReclaimAfterTeleport, player :: Player)
			setIdle(player :: Player, "TeleportFailed")
		end
	end)

	task.spawn(function()
		while true do
			task.wait(MatchmakingConfig.TickSeconds)
			lobbyTick()
		end
	end)
end

--[[
	Studio, match place: there is no lobby UI here, so idle players who have been waiting
	StudioArenaGatherSeconds are queued for Casual. The earliest to join is the Killer when
	two or more wait; a lone player plays a solo Survivor match. Repeats after each match.
]]
local function runArenaTestQueue()
	local waitingSince: number? = nil
	while true do
		task.wait(1)
		local idle: { Player } = {}
		for _, player in Players:GetPlayers() do
			if (states[player] or "Idle") == "Idle" and PlayerDataManager.IsLoaded(player) then
				table.insert(idle, player)
			end
		end
		if #idle == 0 or next(localMatches) ~= nil or autoQueueHeld then
			waitingSince = nil
			continue
		end
		local now = os.clock()
		waitingSince = waitingSince or now
		if now - (waitingSince :: number) < MatchmakingConfig.StudioArenaGatherSeconds then
			continue
		end
		waitingSince = nil
		table.sort(idle, function(a: Player, b: Player): boolean
			return (joinOrder[a] or 0) < (joinOrder[b] or 0)
		end)
		for index, player in idle do
			local desired = workspace:GetAttribute("StudioTestRole")
			local role: Role
			if #idle >= 2 and index == 1 then
				role = "Killer"
			elseif #idle == 1 and (desired == "Killer" or desired == "Survivor") then
				role = desired :: Role
			else
				role = "Survivor"
			end
			Matchmaker.SelectRole(player, role)
			Matchmaker.JoinQueue(player, "Casual")
			print(`[Matchmaker] arena test: {player.Name} queued as {role}`)
		end
	end
end

function Matchmaker.Start()
	if started then
		return
	end
	started = true
	localTestMode = isLocalTestMode()

	if GameConfigs.IsStudioTestMode and not RunService:IsStudio() then
		print("[Matchmaker] live server: IsStudioTestMode only affects Studio playtests")
	end

	if Matchmaker.IsMatchServer() then
		print("[Matchmaker] running as match server")
		startMatchServer()
		return
	end

	if localTestMode and isMatchPlace() then
		print("[Matchmaker] running as arena, Studio test mode: players are queued automatically")
		startLobby()
		task.spawn(runArenaTestQueue)
		return
	elseif localTestMode then
		print("[Matchmaker] running as lobby, Studio test mode: matches are tested in the arena place")
	else
		print("[Matchmaker] running as lobby")
		if GameConfigs.LOBBY_PLACE_ID == 0 or GameConfigs.MATCH_PLACE_ID == 0 then
			warn("[Matchmaker] LOBBY_PLACE_ID / MATCH_PLACE_ID are not set: matches cannot be reserved")
		end
	end
	startLobby()
end

return Matchmaker
