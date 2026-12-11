--!strict
--[[
	PurchaseManager (server, both places)

	Developer products
	  MarketplaceService.ProcessReceipt grants GameConfigs.DevProducts (Id > 0) exactly
	  once: PlayerDataManager.GrantReceipt stores the PurchaseId in the profile and saves
	  it before we answer PurchaseGranted. Anything uncertain answers NotProcessedYet, so
	  Roblox retries later (the stored PurchaseId makes the retry safe).

	Game passes
	  A pass bought during the session immediately grants its pass-exclusive styles
	  (PlayerDataManager also checks ownership on every join).

	Paid random items (Roblox policy)
	  Once Coins can be bought with Robux, gacha spins bought with Coins count as paid
	  random items. Players for whom PolicyService reports ArePaidRandomItemsRestricted
	  may then only use spins they earned; GachaManager asks IsSpinPurchaseAllowed.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local PlayerDataManager = require(script.Parent.Parent.Core.PlayerDataManager)
local Analytics = require(script.Parent.Analytics)

type DevProductConfig = GameConfigs.DevProductConfig

local PurchaseManager = {}

local started = false
local productsById: { [number]: { Key: string, Config: DevProductConfig } } = {}
local paidCurrencyEnabled = false
for key, product in GameConfigs.DevProducts do
	if product.Id > 0 then
		productsById[product.Id] = { Key = key, Config = product }
		if (product.Reward.Coins or 0) > 0 then
			paidCurrencyEnabled = true
		end
	end
end

-- [Player] = restricted?  (nil = not asked yet)
local randomItemPolicy: { [Player]: boolean } = {}

-- True when Coins can be bought with Robux (some coin product has a real id).
function PurchaseManager.PaidCurrencyEnabled(): boolean
	return paidCurrencyEnabled
end

-- Yields on the first call per player (PolicyService request).
function PurchaseManager.IsSpinPurchaseAllowed(player: Player): boolean
	if not paidCurrencyEnabled then
		return true -- Coins are earned only: spins bought with them are not paid random items
	end
	local cached = randomItemPolicy[player]
	if cached == nil then
		local ok, info = pcall(function()
			return PolicyService:GetPolicyInfoForPlayerAsync(player)
		end)
		-- If the policy cannot be read, stay on the safe side.
		cached = if ok and type(info) == "table" then info.ArePaidRandomItemsRestricted == true else true
		if player.Parent ~= nil then
			randomItemPolicy[player] = cached
		end
	end
	return not cached
end

local function grantPassStyles(player: Player, passId: number)
	for styleId, style in GameConfigs.Styles do
		local passKey = style.GamePassKey
		if passKey ~= nil and (GameConfigs.GamePasses :: { [string]: number })[passKey] == passId then
			if not PlayerDataManager.OwnsStyle(player, styleId) then
				PlayerDataManager.GrantStyle(player, styleId)
			end
		end
	end
end

local function processReceipt(receiptInfo: { [string]: any }): Enum.ProductPurchaseDecision
	local productId = receiptInfo.ProductId :: number
	local entry = productsById[productId]
	if entry == nil then
		warn(`[PurchaseManager] receipt for unknown product {productId}; not granted yet`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId :: number)
	if player == nil then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if PlayerDataManager.WaitForProfile(player, 20) == nil then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local reward = entry.Config.Reward
	local purchaseId = tostring(receiptInfo.PurchaseId)
	local result = PlayerDataManager.GrantReceipt(player, purchaseId, function(data)
		data.Coins += reward.Coins or 0
		data.Gacha.NormalSpins += reward.NormalSpins or 0
		data.Gacha.LuckySpins += reward.LuckySpins or 0
	end)

	if result == "Granted" then
		Analytics.Wallet(player, reward, "IAP", entry.Key)
		Remotes.Events.RewardToast:FireClient(player, "Purchase", {
			Title = entry.Config.Name,
			Coins = reward.Coins or 0,
			NormalSpins = reward.NormalSpins or 0,
			LuckySpins = reward.LuckySpins or 0,
		})
		return Enum.ProductPurchaseDecision.PurchaseGranted
	elseif result == "AlreadyGranted" then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	warn(`[PurchaseManager] receipt {purchaseId} ({entry.Key}) for {player.Name}: {result}, will retry`)
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

function PurchaseManager.Start()
	if started then
		return
	end
	started = true

	-- Only one script may own ProcessReceipt; this is it.
	MarketplaceService.ProcessReceipt = processReceipt

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, passId: number, purchased: boolean)
		if purchased then
			grantPassStyles(player, passId)
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		randomItemPolicy[player] = nil
	end)

	if RunService:IsStudio() and next(productsById) == nil then
		print("[PurchaseManager] no developer products configured (GameConfigs.DevProducts ids are 0)")
	end
end

return PurchaseManager
