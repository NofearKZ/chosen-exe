--!strict
--[[
	Matchmaker (server)

	Lobby server:
	  - Players pick a role (SelectRole) and join a queue (JoinQueue: "Casual" | "Ranked").
	  - Ranked only groups players of the EXACT same rank for their queued role
	    (Killer by KillerRank, Survivors by SurvivorRank).
	  - A match is 1 Killer + MinSurvivors..MaxSurvivors: it starts at once when the
	    group is full, or with at least MinSurvivors once the oldest player waited FillWaitSeconds.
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

-- Lobby
local selectedRoles: { [Player]: Role } = {}
local states: { [Player]: QueueState } = {}
local queue: { [Player]: QueueEntry } = {}
local lastRemoteCall: { [Player]: { [string]: number } } = {}
local localMatches: { [string]: MatchInfo } = {}
local playerLocalMatch: { [Player]: string } = {}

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

-- True on a reserved match server (never in Studio test mode).
function Matchmaker.IsMatchServer(): boolean
	return not isLocalTestMode() and GameConfigs.MATCH_PLACE_ID ~= 0 and game.PlaceId == GameConfigs.MATCH_PLACE_ID
end

function Matchmaker.IsLocalTestMode(): boolean
	return localTestMode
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
	sendStatus(player, { State = "Idle", Role = selectedRoles[player], Error = errorCode })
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
			local oldest = math.min(bucket.Killers[killerIndex].JoinedAt, bucket.Survivors[survivorIndex].JoinedAt)
			if available < settings.MaxSurvivors and now - oldest < settings.FillWaitSeconds then
				break
			end
			local count = math.min(available, settings.MaxSurvivors)
			table.insert(groups, {
				Mode = bucket.Mode,
				Rank = bucket.Rank,
				Killer = bucket.Killers[killerIndex],
				Survivors = table.move(bucket.Survivors, survivorIndex, survivorIndex + count - 1, 1, {}),
			})
			killerIndex += 1
			survivorIndex += count
		end

		-- Studio solo test: survivors left without a Killer start alone after the fill wait.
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

-- Error codes: NotLobby, AlreadyQueued, DataNotLoaded.
function Matchmaker.JoinQueue(player: Player, mode: MatchMode): (boolean, string?)
	if Matchmaker.IsMatchServer() then
		return false, "NotLobby"
	end
	if (states[player] or "Idle") ~= "Idle" then
		return false, "AlreadyQueued"
	end
	if not PlayerDataManager.IsLoaded(player) then
		return false, "DataNotLoaded"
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
	states[player] = "Queued"
	sendStatus(player, { State = "Queued", Mode = mode, Role = role, Rank = rank, WaitSeconds = 0 })
	return true, nil
end

function Matchmaker.LeaveQueue(player: Player): boolean
	if states[player] ~= "Queued" then
		return false
	end
	setIdle(player)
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

local function launchMatch(group: MatchGroup)
	local info = createMatchInfo(group)
	local players: { Player } = {}
	for _, entry in entriesOf(group) do
		table.insert(players, entry.Player)
		states[entry.Player] = "MatchFound"
		sendStatus(entry.Player, { State = "MatchFound", Mode = info.Mode, Role = entry.Role, MatchId = info.MatchId })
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
	end

	local options = Instance.new("TeleportOptions")
	options.ReservedServerAccessCode = reservation.AccessCode
	options:SetTeleportData({ MatchId = info.MatchId }) -- display only; the match server never trusts it

	local ok = teleportPlayers(GameConfigs.MATCH_PLACE_ID, players, options)
	if not ok then
		abortLaunch(group, "TeleportFailed", false)
	end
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

local function lobbyTick()
	local settings = getSettings()
	local now = os.clock()

	local entries: { QueueEntry } = {}
	for player, entry in queue do
		if player.Parent ~= nil then
			table.insert(entries, entry)
		end
	end

	for _, group in Matchmaker.FindMatches(entries, now, settings) do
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
	warn(`[Matchmaker] {player.Name} is not a participant of this match; returning to lobby`)
	task.spawn(Matchmaker.ReturnToLobby, { player })
end

local function startMatchServer()
	Players.PlayerAdded:Connect(validateParticipant)
	task.spawn(function()
		currentMatch = fetchMatchInfo()
		matchInfoResolved = true
		for _, player in Players:GetPlayers() do
			validateParticipant(player)
		end
		local info = currentMatch
		if info ~= nil then
			print(`[Matchmaker] match {info.MatchId} loaded ({info.Mode})`)
			matchInfoLoaded:Fire(info)
		else
			warn("[Matchmaker] no valid match metadata for this server")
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
	queue state goes back to Idle.
]]
function Matchmaker.ReturnToLobby(players: { Player }): boolean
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
		ok = teleportPlayers(GameConfigs.LOBBY_PLACE_ID, present, nil)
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
		selectedRoles[player] = "Survivor"
		player:SetAttribute("SelectedRole", "Survivor")
		setIdle(player)
	end

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		queue[player] = nil
		states[player] = nil
		selectedRoles[player] = nil
		lastRemoteCall[player] = nil
		local matchId = playerLocalMatch[player]
		playerLocalMatch[player] = nil
		if matchId ~= nil then
			releaseLocalMatchIfEmpty(matchId)
		end
	end)

	Remotes.Events.SelectRole.OnServerEvent:Connect(function(player: Player, role: unknown)
		if not passesCooldown(player, "SelectRole") or (role ~= "Survivor" and role ~= "Killer") then
			return
		end
		local ok, err = Matchmaker.SelectRole(player, if role == "Killer" then "Killer" else "Survivor")
		if ok then
			sendStatus(player, { State = "Idle", Role = selectedRoles[player] })
		else
			sendStatus(player, { State = states[player] or "Idle", Role = selectedRoles[player], Error = err })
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

function Matchmaker.Start()
	if started then
		return
	end
	started = true
	localTestMode = isLocalTestMode()

	if GameConfigs.IsStudioTestMode and not RunService:IsStudio() then
		warn("[Matchmaker] IsStudioTestMode is ignored on live servers (real teleports are used); set it to false")
	end

	if Matchmaker.IsMatchServer() then
		print("[Matchmaker] running as match server")
		startMatchServer()
		return
	end

	if localTestMode then
		print("[Matchmaker] running as lobby, Studio test mode: matches run in this server")
	else
		print("[Matchmaker] running as lobby")
		if GameConfigs.LOBBY_PLACE_ID == 0 or GameConfigs.MATCH_PLACE_ID == 0 then
			warn("[Matchmaker] LOBBY_PLACE_ID / MATCH_PLACE_ID are not set: matches cannot be reserved")
		end
	end
	startLobby()
end

return Matchmaker
