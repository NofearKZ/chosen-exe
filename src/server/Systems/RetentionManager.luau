--!strict
--[[
	RetentionManager (server, lobby place only)

	Daily login streak
	  On the first lobby join of a UTC day the player receives
	  GameConfigs.LoginRewards.Days[day]. A join on the next UTC day continues the
	  streak; a missed day starts again at day 1. After the last configured day the
	  rewards repeat from LoginRewards.RepeatFromDay. The reward is pushed to the
	  client with Remotes.Events.RewardToast("Login", info).

	First-join tutorial
	  Profiles with Onboarding.TutorialDone = false see the lobby OSD tour. The client
	  reports each step it reaches with Remotes.Events.TutorialStep(step); the server
	  only accepts the next step (or a skip to the last one), so the reward
	  (GameConfigs.Tutorial.Reward) is granted exactly once.
	  Player attributes for the client: TutorialDone (bool), TutorialStep (number).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local PlayerDataManager = require(script.Parent.Parent.Core.PlayerDataManager)
local Analytics = require(script.Parent.Analytics)
local BadgeAwarder = require(script.Parent.BadgeAwarder)

type WalletReward = GameConfigs.WalletReward

local RetentionManager = {}

local started = false
local lastTutorialEvent: { [Player]: number } = {}
local TUTORIAL_EVENT_COOLDOWN = 0.25

local function utcDayKey(offsetDays: number?): string
	local t = os.date("!*t", os.time() + (offsetDays or 0) * 86400) :: { [string]: number }
	return string.format("%04d-%02d-%02d", t.year, t.month, t.day)
end

-- Reward for a streak day (1-based), repeating from RepeatFromDay after the last entry.
function RetentionManager.RewardForDay(day: number): WalletReward
	local days = GameConfigs.LoginRewards.Days
	local count = #days
	if day <= count then
		return days[math.max(1, day)]
	end
	local repeatFrom = math.clamp(GameConfigs.LoginRewards.RepeatFromDay, 1, count)
	local cycle = count - repeatFrom + 1
	return days[repeatFrom + (day - count - 1) % cycle]
end

local function applyWallet(data: PlayerDataManager.PlayerData, reward: WalletReward)
	data.Coins += reward.Coins or 0
	data.Gacha.NormalSpins += reward.NormalSpins or 0
	data.Gacha.LuckySpins += reward.LuckySpins or 0
end

local function toastInfo(title: string, reward: WalletReward, extra: { [string]: any }?): { [string]: any }
	local info: { [string]: any } = {
		Title = title,
		Coins = reward.Coins or 0,
		NormalSpins = reward.NormalSpins or 0,
		LuckySpins = reward.LuckySpins or 0,
	}
	if extra ~= nil then
		for key, value in extra do
			info[key] = value
		end
	end
	return info
end

--------------------------------------------------------------------------------
-- Daily login streak
--------------------------------------------------------------------------------

local function grantDailyLogin(player: Player)
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil then
		return
	end
	local today = utcDayKey()
	if profile.Login.LastDayKey == today then
		player:SetAttribute("LoginStreak", profile.Login.Streak)
		return
	end

	local streak = if profile.Login.LastDayKey == utcDayKey(-1) then profile.Login.Streak + 1 else 1
	local reward = RetentionManager.RewardForDay(streak)
	local ok = PlayerDataManager.Update(player, function(data)
		data.Login.LastDayKey = today
		data.Login.Streak = streak
		data.Login.BestStreak = math.max(data.Login.BestStreak, streak)
		applyWallet(data, reward)
	end)
	if not ok then
		return
	end
	player:SetAttribute("LoginStreak", streak)
	Analytics.Wallet(player, reward :: any, "TimedReward", "DailyLogin", Analytics.Fields(`Day - {math.min(streak, 30)}`))
	Remotes.Events.RewardToast:FireClient(player, "Login", toastInfo(`DAY {streak} LOGIN BONUS`, reward, { Streak = streak }))
	if streak >= 7 then
		BadgeAwarder.Award(player, "LoginStreak7")
	end
end

--------------------------------------------------------------------------------
-- Tutorial
--------------------------------------------------------------------------------

local function syncTutorialAttributes(player: Player)
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil then
		return
	end
	player:SetAttribute("TutorialDone", profile.Onboarding.TutorialDone)
	player:SetAttribute("TutorialStep", profile.Onboarding.TutorialStep)
end

local function onTutorialStep(player: Player, step: unknown)
	local now = os.clock()
	if now - (lastTutorialEvent[player] or -math.huge) < TUTORIAL_EVENT_COOLDOWN then
		return
	end
	lastTutorialEvent[player] = now
	if type(step) ~= "number" or step ~= step or step % 1 ~= 0 then
		return
	end
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil or profile.Onboarding.TutorialDone then
		return
	end
	local stepCount = GameConfigs.Tutorial.StepCount
	local current = profile.Onboarding.TutorialStep
	-- Only the next step, or a skip straight to the end, is accepted.
	if step ~= current + 1 and step ~= stepCount then
		return
	end
	if step < 1 or step > stepCount then
		return
	end

	local finished = step == stepCount
	local reward = GameConfigs.Tutorial.Reward
	PlayerDataManager.Update(player, function(data)
		data.Onboarding.TutorialStep = step
		if finished then
			data.Onboarding.TutorialDone = true
			applyWallet(data, reward)
		end
	end)
	syncTutorialAttributes(player)

	if current == 0 then
		Analytics.Onboarding(player, Analytics.OnboardingSteps.TutorialStarted)
	end
	if finished then
		Analytics.Onboarding(player, Analytics.OnboardingSteps.TutorialFinished)
		Analytics.Wallet(player, reward :: any, "Onboarding", "Tutorial")
		Remotes.Events.RewardToast:FireClient(player, "Tutorial", toastInfo("TUTORIAL COMPLETE", reward))
	end
end

--------------------------------------------------------------------------------
-- Lifecycle
--------------------------------------------------------------------------------

local function onProfileLoaded(player: Player)
	Analytics.Onboarding(player, Analytics.OnboardingSteps.ProfileLoaded)
	syncTutorialAttributes(player)
	grantDailyLogin(player)
end

function RetentionManager.Start()
	if started then
		return
	end
	started = true

	Players.PlayerAdded:Connect(function(player: Player)
		Analytics.Onboarding(player, Analytics.OnboardingSteps.PlayerJoined)
	end)
	for _, player in Players:GetPlayers() do
		Analytics.Onboarding(player, Analytics.OnboardingSteps.PlayerJoined)
	end

	PlayerDataManager.ProfileLoaded:Connect(onProfileLoaded)
	for _, player in Players:GetPlayers() do
		if PlayerDataManager.IsLoaded(player) then
			task.spawn(onProfileLoaded, player)
		end
	end

	Remotes.Events.TutorialStep.OnServerEvent:Connect(onTutorialStep)
	PlayerDataManager.StyleEquipped:Connect(function(player: Player)
		Analytics.Onboarding(player, Analytics.OnboardingSteps.FirstStyleEquipped)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		lastTutorialEvent[player] = nil
	end)
end

return RetentionManager
