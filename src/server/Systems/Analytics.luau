--!strict
--[[
	Analytics (server)
	One gateway for every AnalyticsService call, so event names, currencies and
	funnel steps stay consistent across the lobby and the arena place.

	AnalyticsService only records events from published servers; in Studio the calls
	are dropped, so everything here is safe to call anywhere. Every call is wrapped in
	pcall: analytics must never break gameplay.

	Built-in dashboards already cover joins, session length, retention, Robux revenue,
	product sales, crashes and script errors, so none of those are logged here.

	Currencies (3 of the 10 allowed): Coins, NormalSpins, LuckySpins.
	Funnels (recurring): "Queue" (lobby), "Match" (arena). Onboarding: Onboarding.STEPS.
]]

local AnalyticsService = game:GetService("AnalyticsService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local PlayerDataManager = require(script.Parent.Parent.Core.PlayerDataManager)

local Analytics = {}

export type Wallet = {
	Coins: number?,
	NormalSpins: number?,
	LuckySpins: number?,
}

export type Fields = { [string]: string }

local FIELD_KEYS = {
	Enum.AnalyticsCustomFieldKeys.CustomField01.Name,
	Enum.AnalyticsCustomFieldKeys.CustomField02.Name,
	Enum.AnalyticsCustomFieldKeys.CustomField03.Name,
}

-- Builds the customFields table from up to three "Label - value" strings.
function Analytics.Fields(a: string?, b: string?, c: string?): Fields
	local fields: Fields = {}
	local values = { a, b, c }
	for index, key in FIELD_KEYS do
		local value = values[index]
		if value ~= nil and value ~= "" then
			fields[key] = value
		end
	end
	return fields
end

local function safe(label: string, fn: () -> ())
	local ok, err = pcall(fn)
	if not ok then
		warn(`[Analytics] {label} failed: {err}`)
	end
end

local function isLoggable(player: Player?): boolean
	return player ~= nil and player.Parent ~= nil and player.UserId > 0
end

--------------------------------------------------------------------------------
-- Economy
--------------------------------------------------------------------------------

local function balanceOf(player: Player, currency: string): number?
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil then
		return nil
	end
	if currency == "Coins" then
		return profile.Coins
	elseif currency == "NormalSpins" then
		return profile.Gacha.NormalSpins
	elseif currency == "LuckySpins" then
		return profile.Gacha.LuckySpins
	end
	return nil
end

local CURRENCIES = { "Coins", "NormalSpins", "LuckySpins" }

--[[
	Logs every non-zero entry of `delta` (positive = gained, negative = spent) as one
	economy event. Call it AFTER the profile was changed: the ending balance is read
	from the live profile.
	transactionType: an Enum.AnalyticsEconomyTransactionType name ("Gameplay",
	"TimedReward", "Onboarding", "Shop", "IAP", "ContextualPurchase") or a short
	custom string.
]]
function Analytics.Wallet(player: Player, delta: Wallet, transactionType: string, itemSku: string?, fields: Fields?)
	if not isLoggable(player) then
		return
	end
	for _, currency in CURRENCIES do
		local amount = (delta :: any)[currency]
		if type(amount) == "number" and amount ~= 0 and amount == amount then
			local balance = balanceOf(player, currency)
			if balance ~= nil then
				local flow = if amount > 0
					then Enum.AnalyticsEconomyFlowType.Source
					else Enum.AnalyticsEconomyFlowType.Sink
				safe(`economy {currency}`, function()
					AnalyticsService:LogEconomyEvent(
						player,
						flow,
						currency,
						math.abs(amount),
						balance,
						transactionType,
						itemSku,
						fields
					)
				end)
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Onboarding (one-time FTUE funnel, shared by both places)
--------------------------------------------------------------------------------

Analytics.OnboardingSteps = {
	PlayerJoined = 1,
	ProfileLoaded = 2,
	TutorialStarted = 3,
	TutorialFinished = 4,
	FirstQueue = 5,
	FirstMatchJoined = 6,
	FirstMatchFinished = 7,
	FirstSpin = 8,
	FirstStyleEquipped = 9,
}

local STEP_NAMES: { [number]: string } = {}
for name, step in Analytics.OnboardingSteps do
	STEP_NAMES[step] = name
end

-- Repeated calls are ignored by Roblox after the first, so this is safe to call often.
function Analytics.Onboarding(player: Player, step: number)
	if not isLoggable(player) then
		return
	end
	local name = STEP_NAMES[step]
	if name == nil then
		warn(`[Analytics] unknown onboarding step {step}`)
		return
	end
	safe("onboarding", function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, step, name)
	end)
end

--------------------------------------------------------------------------------
-- Recurring funnels
--------------------------------------------------------------------------------

local funnelSessions: { [string]: { [Player]: string } } = {}

-- Starts (or restarts) a funnel session; returns its id.
function Analytics.FunnelStart(player: Player, funnelName: string, sessionId: string?): string
	local bucket = funnelSessions[funnelName]
	if bucket == nil then
		bucket = {}
		funnelSessions[funnelName] = bucket
	end
	local id = sessionId or HttpService:GenerateGUID(false)
	bucket[player] = id
	return id
end

function Analytics.FunnelEnd(player: Player, funnelName: string)
	local bucket = funnelSessions[funnelName]
	if bucket ~= nil then
		bucket[player] = nil
	end
end

function Analytics.FunnelStep(player: Player, funnelName: string, step: number, stepName: string, fields: Fields?)
	if not isLoggable(player) then
		return
	end
	local bucket = funnelSessions[funnelName]
	local sessionId = if bucket then bucket[player] else nil
	if sessionId == nil then
		return
	end
	safe(`funnel {funnelName}`, function()
		AnalyticsService:LogFunnelStepEvent(player, funnelName, sessionId, step, stepName, fields)
	end)
end

--------------------------------------------------------------------------------
-- Custom events
--------------------------------------------------------------------------------

-- One value event (e.g. a duration) or a counter (value omitted = 1).
function Analytics.Custom(player: Player, eventName: string, value: number?, fields: Fields?)
	if not isLoggable(player) then
		return
	end
	safe(`custom {eventName}`, function()
		AnalyticsService:LogCustomEvent(player, eventName, value or 1, fields)
	end)
end

-- Batched counters: many bumps become one event per player every FLUSH_SECONDS.
local FLUSH_SECONDS = 30
type Pending = { Name: string, Value: number, Fields: Fields? }
local pending: { [Player]: { [string]: Pending } } = {}

function Analytics.Bump(player: Player, eventName: string, fields: Fields?)
	if not isLoggable(player) then
		return
	end
	local key = eventName
	if fields ~= nil then
		for _, fieldKey in FIELD_KEYS do
			key ..= "|" .. (fields[fieldKey] or "")
		end
	end
	local byPlayer = pending[player]
	if byPlayer == nil then
		byPlayer = {}
		pending[player] = byPlayer
	end
	local entry = byPlayer[key]
	if entry == nil then
		byPlayer[key] = { Name = eventName, Value = 1, Fields = fields }
	else
		entry.Value += 1
	end
end

local function flush(player: Player)
	local byPlayer = pending[player]
	pending[player] = nil
	if byPlayer == nil then
		return
	end
	for _, entry in byPlayer do
		safe(`custom {entry.Name}`, function()
			AnalyticsService:LogCustomEvent(player, entry.Name, entry.Value, entry.Fields)
		end)
	end
end

local started = false

function Analytics.Start()
	if started then
		return
	end
	started = true
	Players.PlayerRemoving:Connect(function(player: Player)
		flush(player)
		for _, bucket in funnelSessions do
			bucket[player] = nil
		end
	end)
	task.spawn(function()
		while true do
			task.wait(FLUSH_SECONDS)
			for player in pending do
				flush(player)
			end
		end
	end)
end

return Analytics
