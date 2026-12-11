--!strict
--[[
	BadgeAwarder (server, both places)
	BadgeAwarder.Award(player, key) awards GameConfigs.Badges[key] once.
	Badges whose id is still 0 (not created in Creator Hub yet) are skipped silently.
	Calls never yield the caller and never throw.
]]

local BadgeService = game:GetService("BadgeService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local BadgeAwarder = {}

-- [userId][badgeId] = true once owned or awarded on this server.
local owned: { [number]: { [number]: boolean } } = {}

function BadgeAwarder.Award(player: Player, key: string)
	local badgeId = (GameConfigs.Badges :: { [string]: number })[key]
	if type(badgeId) ~= "number" or badgeId <= 0 or player.UserId <= 0 then
		return
	end
	local userId = player.UserId
	local cache = owned[userId]
	if cache == nil then
		cache = {}
		owned[userId] = cache
	end
	if cache[badgeId] then
		return
	end
	cache[badgeId] = true -- optimistic: stops double calls while the request runs

	task.spawn(function()
		local hasOk, has = pcall(function()
			return BadgeService:UserHasBadgeAsync(userId, badgeId)
		end)
		if hasOk and has then
			return
		end
		if player.Parent == nil then
			cache[badgeId] = nil
			return
		end
		local ok, err = pcall(function()
			return BadgeService:AwardBadge(userId, badgeId)
		end)
		if not ok then
			cache[badgeId] = nil -- allow a later retry
			warn(`[BadgeAwarder] {key} ({badgeId}) for {userId} failed: {err}`)
		end
	end)
end

Players.PlayerRemoving:Connect(function(player: Player)
	owned[player.UserId] = nil
end)

return BadgeAwarder
