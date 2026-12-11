--!strict
--[[
	GachaManager (server)
	Server-only style gacha. The client only asks; every roll happens here.

	  NormalSpins  roll over all rarities with GameConfigs.Gacha.Weights.
	  LuckySpins   same roll without LuckySpinExcludedRarities (weights renormalized).
	  Pity         every spin (Normal and Lucky) counts; the 150th spin without a Mythic
	               is a guaranteed Mythic (PlayerDataManager.CommitSpin applies it atomically).
	  Duplicates   an already owned style refunds DuplicateRefundCoins[rarity].

	Remote: Remotes.Functions.RequestSpin(lucky: boolean) -> (true, SpinResult) | (false, errorCode)
	Error codes: NotLoaded, BadRequest, TooFast, NoSpins.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local PlayerDataManager = require(script.Parent.Parent.Core.PlayerDataManager)
local Analytics = require(script.Parent.Analytics)
local BadgeAwarder = require(script.Parent.BadgeAwarder)
local PurchaseManager = require(script.Parent.PurchaseManager)

type Rarity = GameConfigs.Rarity

export type SpinResult = {
	StyleId: string,
	Rarity: Rarity,
	IsNew: boolean,
	RefundCoins: number,
	WasPity: boolean, -- Mythic granted by the 150-spin guarantee
	PityCounter: number, -- spins since the last Mythic, after this spin
	NormalSpins: number,
	LuckySpins: number,
}

local GachaConfig = GameConfigs.Gacha

local GachaManager = {}

local started = false
local random = Random.new()
local lastSpinAt: { [Player]: number } = {}

-- Style ids grouped by rarity, sorted so rolls do not depend on table iteration order.
local stylesByRarity: { [Rarity]: { string } } = {}
do
	for styleId, style in GameConfigs.Styles do
		-- GamePass-exclusive Super skins (e.g. Hyper / Dark Speedster) are never rolled in Gacha.
		if style.GamePassKey == nil then
			local list = stylesByRarity[style.Rarity]
			if list == nil then
				list = {}
				stylesByRarity[style.Rarity] = list
			end
			table.insert(list, styleId)
		end
	end
	for _, list in stylesByRarity do
		table.sort(list)
	end
end

--------------------------------------------------------------------------------
-- Pure rolls (exposed for tests)
--------------------------------------------------------------------------------

-- Weighted rarity roll. Lucky spins skip LuckySpinExcludedRarities.
function GachaManager.RollRarity(lucky: boolean, rng: Random?): Rarity
	local source = rng or random
	local total = 0
	local candidates: { Rarity } = {}
	for _, rarity in GachaConfig.RarityOrder do
		local excluded = lucky and table.find(GachaConfig.LuckySpinExcludedRarities, rarity) ~= nil
		if not excluded and (GachaConfig.Weights[rarity] or 0) > 0 then
			table.insert(candidates, rarity)
			total += GachaConfig.Weights[rarity]
		end
	end
	assert(total > 0, "GachaManager: no rollable rarity")

	local roll = source:NextNumber() * total
	for _, rarity in candidates do
		roll -= GachaConfig.Weights[rarity]
		if roll < 0 then
			return rarity
		end
	end
	return candidates[#candidates] -- floating point edge
end

-- Uniform pick among the styles of a rarity.
function GachaManager.PickStyle(rarity: Rarity, rng: Random?): string
	local list = stylesByRarity[rarity]
	assert(list ~= nil and #list > 0, `GachaManager: no styles of rarity {rarity}`)
	return list[(rng or random):NextInteger(1, #list)]
end

--------------------------------------------------------------------------------
-- Spin
--------------------------------------------------------------------------------

function GachaManager.Spin(player: Player, lucky: boolean): (boolean, SpinResult | string)
	if not PlayerDataManager.IsLoaded(player) then
		return false, "NotLoaded"
	end
	local now = os.clock()
	if now - (lastSpinAt[player] or -math.huge) < GachaConfig.SpinCooldownSeconds then
		return false, "TooFast"
	end

	local wasPity = PlayerDataManager.IsMythicGuaranteed(player)
	local rolled = GachaManager.RollRarity(lucky)
	local rarity = PlayerDataManager.CommitSpin(player, rolled, lucky)
	if rarity == nil then
		return false, "NoSpins"
	end
	lastSpinAt[player] = now

	local styleId = GachaManager.PickStyle(rarity)
	local _, isNew = PlayerDataManager.GrantStyle(player, styleId)
	local refund = 0
	if not isNew then
		refund = GachaConfig.DuplicateRefundCoins[rarity] or 0
		if refund > 0 then
			PlayerDataManager.AddCoins(player, refund)
		end
	end

	local spinCurrency = if lucky then "LuckySpins" else "NormalSpins"
	Analytics.Wallet(player, { [spinCurrency] = -1 } :: any, "Gacha", rarity)
	if refund > 0 then
		Analytics.Wallet(player, { Coins = refund }, "Gameplay", "DuplicateRefund")
	end
	Analytics.Onboarding(player, Analytics.OnboardingSteps.FirstSpin)
	if rarity == "Mythic" or rarity == "Hyper" then
		BadgeAwarder.Award(player, "MythicPull")
	end

	local profile = PlayerDataManager.GetProfile(player)
	local gacha = if profile then profile.Gacha else nil
	return true,
		{
			StyleId = styleId,
			Rarity = rarity,
			IsNew = isNew,
			RefundCoins = refund,
			WasPity = wasPity and rarity == "Mythic",
			PityCounter = if gacha then gacha.PityCounter else 0,
			NormalSpins = if gacha then gacha.NormalSpins else 0,
			LuckySpins = if gacha then gacha.LuckySpins else 0,
		}
end

function GachaManager.BuySpin(player: Player, lucky: boolean): (boolean, { [string]: number } | string)
	if not PlayerDataManager.IsLoaded(player) then
		return false, "NotLoaded"
	end
	local now = os.clock()
	if now - (lastSpinAt[player] or -math.huge) < GachaConfig.SpinCooldownSeconds then
		return false, "TooFast"
	end
	if not PurchaseManager.IsSpinPurchaseAllowed(player) then
		return false, "Restricted"
	end
	local cost = if lucky then GameConfigs.Economy.LuckySpinCostCoins else GameConfigs.Economy.NormalSpinCostCoins
	if not PlayerDataManager.TrySpendCoins(player, cost) then
		return false, "NotEnoughCoins"
	end
	lastSpinAt[player] = now
	PlayerDataManager.AddSpins(player, 1, lucky)
	local sku = if lucky then "LuckySpin" else "NormalSpin"
	Analytics.Wallet(player, { Coins = -cost }, "Shop", sku)
	Analytics.Wallet(player, { [if lucky then "LuckySpins" else "NormalSpins"] = 1 } :: any, "Shop", sku)
	local profile = PlayerDataManager.GetProfile(player)
	return true,
		{
			Coins = if profile then profile.Coins else 0,
			NormalSpins = if profile then profile.Gacha.NormalSpins else 0,
			LuckySpins = if profile then profile.Gacha.LuckySpins else 0,
		}
end

function GachaManager.Start()
	if started then
		return
	end
	started = true

	Remotes.Functions.RequestSpin.OnServerInvoke = function(player: Player, lucky: unknown)
		if type(lucky) ~= "boolean" then
			return false, "BadRequest"
		end
		local ok, result = GachaManager.Spin(player, lucky)
		if ok and RunService:IsStudio() then
			print(`[GachaManager] {player.Name} spun {(result :: SpinResult).StyleId}`)
		end
		return ok, result
	end

	Remotes.Functions.BuySpin.OnServerInvoke = function(player: Player, lucky: unknown)
		if type(lucky) ~= "boolean" then
			return false, "BadRequest"
		end
		return GachaManager.BuySpin(player, lucky)
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		lastSpinAt[player] = nil
	end)
end

return GachaManager
