--!strict
--[[
	TimeTrial (server, lobby place only)
	Laps on the lobby race track with persistent Personal Bests (PlayerDataManager),
	Global OrderedDataStore Top-10 leaderboard (graceful Studio fallback),
	and Coins / Spins rewards for First Lap, Personal Best, and Bronze/Silver/Gold medals.

	Player attributes read by the client OSD & Dossier:
	  TT_Running   boolean  a lap is in progress
	  TT_StartedAt number   workspace:GetServerTimeNow() at the lap start
	  TT_Next      number   next checkpoint index (1..3, 0 = finish line)
	  TT_Last      number   last finished lap time (seconds)
	  TT_Best      number   persistent personal best lap (seconds)
	  TT_Laps      number   total completed laps
	The 3D "BEST LAPS" board shows the top 5 (global + server merged).
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local PlayerDataManager = require(script.Parent.Parent.Core.PlayerDataManager)
local Analytics = require(script.Parent.Analytics)
local BadgeAwarder = require(script.Parent.BadgeAwarder)

local TimeTrial = {}

local CHECKPOINTS = 3
local LAP_TIMEOUT = 180
local MIN_VALID_LAP = 1.0
local BOARD_SIZE = 5
local GLOBAL_TOP_SIZE = 10
local REMOTE_COOLDOWN = 0.5

type Run = { Next: number, StartedAt: number }
type BoardEntry = { UserId: number, Name: string, Time: number }

local runs: { [Player]: Run } = {}
local localBest: { [number]: BoardEntry } = {}
local globalTop: { BoardEntry } = {}
local nameCache: { [number]: string } = {}
local lastRemoteCall: { [Player]: number } = {}
local orderedStore: OrderedDataStore? = nil
local storeChecked = false
local boardRows: Instance? = nil
local started = false

local function formatTime(seconds: number): string
	local minutes = math.floor(seconds / 60)
	local rest = seconds - minutes * 60
	return string.format("%02d:%05.2f", minutes, rest)
end

local function resolveUserName(userId: number): string
	local online = Players:GetPlayerByUserId(userId)
	if online ~= nil then
		nameCache[userId] = online.DisplayName
		return online.DisplayName
	end
	local cached = nameCache[userId]
	if cached ~= nil then
		return cached
	end
	if userId > 0 then
		local ok, name = pcall(Players.GetNameFromUserIdAsync, Players, userId)
		if ok and type(name) == "string" and name ~= "" then
			nameCache[userId] = name
			return name
		end
	end
	local fallback = `RUNNER #{math.abs(userId)}`
	nameCache[userId] = fallback
	return fallback
end

local function getOrderedStore(): OrderedDataStore?
	if storeChecked then
		return orderedStore
	end
	storeChecked = true
	local ok, store = pcall(function()
		return DataStoreService:GetOrderedDataStore(GameConfigs.TimeTrial.OrderedStoreName)
	end)
	if ok and store ~= nil then
		-- Probe read once in Studio so we degrade gracefully without log spam.
		if RunService:IsStudio() then
			local probeOk = pcall(function()
				store:GetSortedAsync(true, 1)
			end)
			if not probeOk then
				orderedStore = nil
				return nil
			end
		end
		orderedStore = store
	else
		orderedStore = nil
	end
	return orderedStore
end

local function buildMergedTop(limit: number): { BoardEntry }
	local byId: { [number]: BoardEntry } = {}
	for _, entry in globalTop do
		local existing = byId[entry.UserId]
		if existing == nil or entry.Time < existing.Time then
			byId[entry.UserId] = {
				UserId = entry.UserId,
				Name = entry.Name,
				Time = entry.Time,
			}
		end
	end
	for userId, entry in localBest do
		local existing = byId[userId]
		if existing == nil or entry.Time < existing.Time then
			byId[userId] = {
				UserId = userId,
				Name = entry.Name,
				Time = entry.Time,
			}
		end
	end

	local list: { BoardEntry } = {}
	for _, entry in byId do
		table.insert(list, entry)
	end
	table.sort(list, function(a, b)
		return a.Time < b.Time
	end)

	local trimmed: { BoardEntry } = {}
	for i = 1, math.min(limit, #list) do
		trimmed[i] = list[i]
	end
	return trimmed
end

local function refreshBoard(rows: Instance?)
	if rows == nil then
		return
	end
	for _, child in rows:GetChildren() do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	local list = buildMergedTop(BOARD_SIZE)
	for i = 1, #list do
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, 0, 0, 40)
		label.LayoutOrder = i
		label.Font = Enum.Font.Arcade
		label.TextScaled = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextColor3 = if i == 1 then Color3.fromRGB(255, 200, 60) else Color3.fromRGB(230, 230, 240)
		label.Text = `{i}. {string.upper(list[i].Name)}  {formatTime(list[i].Time)}`
		label.Parent = rows
	end
	if #list == 0 then
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, 0, 0, 40)
		label.Font = Enum.Font.Arcade
		label.TextScaled = true
		label.TextColor3 = Color3.fromRGB(150, 150, 160)
		label.Text = "NO LAPS YET"
		label.Parent = rows
	end
end

local function refreshGlobalLeaderboard()
	local store = getOrderedStore()
	if store == nil then
		refreshBoard(boardRows)
		return
	end
	local ok, pages = pcall(function()
		return store:GetSortedAsync(true, GLOBAL_TOP_SIZE)
	end)
	if not ok or pages == nil then
		return
	end
	local pageOk, entries = pcall(function()
		return pages:GetCurrentPage()
	end)
	if not pageOk or type(entries) ~= "table" then
		return
	end
	local updated: { BoardEntry } = {}
	for _, item in entries do
		local keyStr = tostring(item.key)
		local uid = tonumber(keyStr) or tonumber(string.match(keyStr, "(%d+)"))
		local cs = tonumber(item.value)
		if uid ~= nil and cs ~= nil and cs > 0 then
			table.insert(updated, {
				UserId = uid,
				Name = resolveUserName(uid),
				Time = cs / 100,
			})
		end
	end
	globalTop = updated
	refreshBoard(boardRows)
end

local function submitGlobalBest(player: Player, lapSeconds: number)
	if player.UserId <= 0 then
		return
	end
	local store = getOrderedStore()
	if store == nil then
		return
	end
	local centiseconds = math.max(1, math.round(lapSeconds * 100))
	local key = tostring(player.UserId)
	local ok = pcall(function()
		store:UpdateAsync(key, function(old: any): any
			if type(old) == "number" and old > 0 and old <= centiseconds then
				return nil
			end
			return centiseconds
		end)
	end)
	if ok then
		refreshGlobalLeaderboard()
	end
end

local function syncProfileRecord(player: Player)
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil then
		return
	end
	local savedBest = profile.TimeTrial.BestLap
	if type(savedBest) == "number" and savedBest > 0 then
		player:SetAttribute("TT_Best", savedBest)
		localBest[player.UserId] = {
			UserId = player.UserId,
			Name = player.DisplayName,
			Time = savedBest,
		}
		refreshBoard(boardRows)
	end
end

local function stopRun(player: Player)
	runs[player] = nil
	player:SetAttribute("TT_Running", false)
end

local function startRun(player: Player)
	local now = workspace:GetServerTimeNow()
	runs[player] = { Next = 1, StartedAt = now }
	player:SetAttribute("TT_StartedAt", now)
	player:SetAttribute("TT_Next", 1)
	player:SetAttribute("TT_Running", true)
end

local function buildRewardMessage(lap: number, reward: PlayerDataManager.TimeTrialLapReward): string?
	local tags: { string } = {}
	if reward.IsFirstLap then
		table.insert(tags, "FIRST LAP")
	elseif reward.IsNewBest then
		table.insert(tags, "NEW RECORD")
	end
	if #reward.NewMedals > 0 then
		table.insert(tags, string.upper(table.concat(reward.NewMedals, "/")) .. " MEDAL")
	end

	local gains: { string } = {}
	if reward.CoinsEarned > 0 then
		table.insert(gains, `+{reward.CoinsEarned} Coins`)
	end
	if reward.NormalSpinsEarned > 0 then
		table.insert(gains, `+{reward.NormalSpinsEarned} Spin`)
	end
	if reward.LuckySpinsEarned > 0 then
		table.insert(gains, `+{reward.LuckySpinsEarned} Lucky Spin`)
	end
	if #gains == 0 then
		return nil
	end

	local prefix = if #tags > 0 then `TIME TRIAL {formatTime(lap)} • {table.concat(tags, " + ")}!` else `TIME TRIAL {formatTime(lap)}`
	return `{prefix} ({table.concat(gains, ", ")})`
end

local function onGate(player: Player, index: number, rows: Instance?)
	if player:GetAttribute("InMatch") == true then
		return
	end
	local run = runs[player]
	if index == 0 then
		if run ~= nil and run.Next == 0 then
			local lap = workspace:GetServerTimeNow() - run.StartedAt
			if lap >= MIN_VALID_LAP then
				player:SetAttribute("TT_Last", lap)
				local reward = PlayerDataManager.RecordTimeTrialLap(player, lap)
				local isNewBest: boolean
				if reward ~= nil then
					isNewBest = reward.IsNewBest
					Analytics.Wallet(player, {
						Coins = reward.CoinsEarned,
						NormalSpins = reward.NormalSpinsEarned,
						LuckySpins = reward.LuckySpinsEarned,
					}, "Gameplay", "TimeTrial")
					if table.find(reward.NewMedals, "Gold") ~= nil then
						BadgeAwarder.Award(player, "TimeTrialGold")
					end
					local msg = buildRewardMessage(lap, reward)
					if msg ~= nil then
						Remotes.Events.Notify:FireClient(player, msg)
					end
				else
					local prev = player:GetAttribute("TT_Best")
					isNewBest = type(prev) ~= "number" or prev <= 0 or lap < prev
					if isNewBest then
						player:SetAttribute("TT_Best", lap)
					end
				end

				if isNewBest then
					localBest[player.UserId] = {
						UserId = player.UserId,
						Name = player.DisplayName,
						Time = lap,
					}
					refreshBoard(rows)
					task.spawn(submitGlobalBest, player, lap)
				end
			end
		end
		-- Standing in the start trigger keeps the clock at zero until you leave it.
		startRun(player)
	elseif run ~= nil and run.Next == index then
		run.Next = if index >= CHECKPOINTS then 0 else index + 1
		player:SetAttribute("TT_Next", run.Next)
	end
end

function TimeTrial.Start()
	if started then
		return
	end
	started = true

	Remotes.Functions.GetTimeTrialLeaderboard.OnServerInvoke = function(player: Player)
		local now = os.clock()
		local last = lastRemoteCall[player]
		if last == nil or now - last >= REMOTE_COOLDOWN then
			lastRemoteCall[player] = now
		end
		local merged = buildMergedTop(GLOBAL_TOP_SIZE)
		local rowsOut: { { Name: string, Time: number } } = {}
		for i, entry in merged do
			rowsOut[i] = { Name = entry.Name, Time = entry.Time }
		end
		return {
			Global = rowsOut,
			BestLap = player:GetAttribute("TT_Best"),
		}
	end

	PlayerDataManager.ProfileLoaded:Connect(syncProfileRecord)
	for _, player in Players:GetPlayers() do
		if PlayerDataManager.IsLoaded(player) then
			syncProfileRecord(player)
		end
	end

	task.spawn(function()
		local hub = workspace:WaitForChild(GameConfigs.World.LobbyHub, 30)
		local track = if hub ~= nil then hub:WaitForChild("TimeTrial", 30) else nil
		local gates = if track ~= nil then track:WaitForChild("Checkpoints", 10) else nil
		if gates == nil or track == nil then
			return
		end
		local board = track:FindFirstChild("TimeTrialBoard")
		boardRows = if board ~= nil then board:FindFirstChild("Rows", true) else nil
		refreshBoard(boardRows)

		task.spawn(function()
			refreshGlobalLeaderboard()
			while true do
				task.wait(GameConfigs.TimeTrial.BoardRefreshSeconds)
				refreshGlobalLeaderboard()
			end
		end)

		for _, trigger in gates:GetDescendants() do
			local index = trigger:GetAttribute("CheckpointIndex")
			if trigger:IsA("BasePart") and type(index) == "number" then
				trigger.Touched:Connect(function(hit: BasePart)
					local character = hit.Parent
					local player = if character ~= nil then Players:GetPlayerFromCharacter(character) else nil
					if player ~= nil and hit.Name == "HumanoidRootPart" then
						onGate(player, index, boardRows)
					end
				end)
			end
		end

		local accumulated = 0
		RunService.Heartbeat:Connect(function(dt: number)
			accumulated += dt
			if accumulated < 1 then
				return
			end
			accumulated = 0
			local now = workspace:GetServerTimeNow()
			for player, run in runs do
				if now - run.StartedAt > LAP_TIMEOUT or player:GetAttribute("InMatch") == true then
					stopRun(player)
				end
			end
		end)
	end)

	local function hook(player: Player)
		player.CharacterAdded:Connect(function()
			stopRun(player)
		end)
	end
	Players.PlayerAdded:Connect(hook)
	for _, player in Players:GetPlayers() do
		hook(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		runs[player] = nil
		lastRemoteCall[player] = nil
	end)
end

return TimeTrial
