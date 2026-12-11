--!strict
--[[
	DailyQuestsManager (server)
	Manages 3 UTC-daily quests per player stored inside PlayerDataManager.DailyQuests.
	  - Automatically refreshes quests when the UTC date (YYYY-MM-DD) rolls over.
	  - RecordMetric(player, metric, delta) updates progress and pushes QuestProgressUpdated.
	  - Remotes.Functions.ClaimQuest(questId) validates completion and grants Coins / Spins.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local PlayerDataManager = require(script.Parent.Parent.Core.PlayerDataManager)
local Analytics = require(script.Parent.Analytics)

type DailyQuestDef = GameConfigs.DailyQuestDef

local DailyQuestsManager = {}

local started = false
local defById: { [string]: DailyQuestDef } = {}
for _, def in GameConfigs.DailyQuests.Pool do
	defById[def.Id] = def
end

local function utcDayKey(): string
	local t = os.date("!*t") :: { [string]: number }
	return string.format("%04d-%02d-%02d", t.year, t.month, t.day)
end

local function pickDailyQuests(seed: number): { PlayerDataManager.DailyQuestProgress }
	local pool = table.clone(GameConfigs.DailyQuests.Pool)
	local rng = Random.new(seed)
	local chosen: { PlayerDataManager.DailyQuestProgress } = {}
	local count = math.min(GameConfigs.DailyQuests.ActiveCount, #pool)
	for _ = 1, count do
		local idx = rng:NextInteger(1, #pool)
		local def = table.remove(pool, idx)
		if def ~= nil then
			table.insert(chosen, {
				Id = def.Id,
				Progress = 0,
				Claimed = false,
			})
		end
	end
	return chosen
end

local function pushToClient(player: Player)
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil or player.Parent == nil then
		return
	end
	Remotes.Events.QuestProgressUpdated:FireClient(player, profile.DailyQuests)
end

function DailyQuestsManager.EnsureRefreshed(player: Player)
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil then
		return
	end
	local today = utcDayKey()
	local dq = profile.DailyQuests
	if dq.DayKey ~= today or #dq.Quests == 0 then
		-- Deterministic per-player per-day seed
		local seed = player.UserId + os.time() // 86400
		PlayerDataManager.Update(player, function(data)
			data.DailyQuests = {
				DayKey = today,
				Quests = pickDailyQuests(seed),
			}
		end)
	end
	pushToClient(player)
end

function DailyQuestsManager.RecordMetric(player: Player, metric: string, delta: number)
	if delta <= 0 or not PlayerDataManager.IsLoaded(player) then
		return
	end
	local changed = false
	PlayerDataManager.Update(player, function(data)
		local dq = data.DailyQuests
		if dq == nil or type(dq.Quests) ~= "table" then
			return
		end
		for _, q in dq.Quests do
			local def = defById[q.Id]
			if def ~= nil and def.Metric == metric and not q.Claimed and q.Progress < def.Goal then
				q.Progress = math.min(def.Goal, q.Progress + delta)
				changed = true
			end
		end
	end)
	if changed then
		pushToClient(player)
	end
end

function DailyQuestsManager.Claim(player: Player, questId: string): (boolean, { [string]: any } | string)
	if not PlayerDataManager.IsLoaded(player) then
		return false, "NotLoaded"
	end
	local def = defById[questId]
	if def == nil then
		return false, "UnknownQuest"
	end

	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil then
		return false, "NotLoaded"
	end

	local foundIndex: number? = nil
	for idx, q in profile.DailyQuests.Quests do
		if q.Id == questId then
			foundIndex = idx
			if q.Claimed then
				return false, "AlreadyClaimed"
			end
			if q.Progress < def.Goal then
				return false, "NotComplete"
			end
			break
		end
	end
	if foundIndex == nil then
		return false, "NotActive"
	end

	PlayerDataManager.Update(player, function(data)
		local q = data.DailyQuests.Quests[foundIndex :: number]
		if q ~= nil then
			q.Claimed = true
		end
		data.Coins += def.RewardCoins
		data.Gacha.NormalSpins += def.RewardNormalSpins
		data.Gacha.LuckySpins += def.RewardLuckySpins
	end)
	Analytics.Wallet(player, {
		Coins = def.RewardCoins,
		NormalSpins = def.RewardNormalSpins,
		LuckySpins = def.RewardLuckySpins,
	}, "Gameplay", questId)

	pushToClient(player)
	return true,
		{
			QuestId = questId,
			Coins = def.RewardCoins,
			NormalSpins = def.RewardNormalSpins,
			LuckySpins = def.RewardLuckySpins,
		}
end

function DailyQuestsManager.Start()
	if started then
		return
	end
	started = true

	PlayerDataManager.ProfileLoaded:Connect(function(player: Player)
		DailyQuestsManager.EnsureRefreshed(player)
	end)
	for _, player in Players:GetPlayers() do
		if PlayerDataManager.IsLoaded(player) then
			task.spawn(DailyQuestsManager.EnsureRefreshed, player)
		end
	end

	Remotes.Functions.ClaimQuest.OnServerInvoke = function(player: Player, questId: unknown)
		if type(questId) ~= "string" or #questId > 64 then
			return false, "BadRequest"
		end
		return DailyQuestsManager.Claim(player, questId)
	end
end

return DailyQuestsManager
