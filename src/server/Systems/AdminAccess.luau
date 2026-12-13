--!strict
--[[
	AdminAccess (server)
	Who may use the Arena admin panel.

	GameConfigs.Admin.EnabledOnLiveServers = false switches it off on live servers for
	everyone (the public release); Studio playtests keep it.

	Admins: every player in a Studio playtest, the experience owner (user-owned game),
	group members of rank >= GameConfigs.Admin.MinGroupRank (group-owned game) and
	the UserIds listed in GameConfigs.Admin.UserIds.

	In the arena place the server sets the replicated player attribute "IsAdmin" = true,
	which the client uses only to show the panel. Every AdminAction is re-checked here,
	so the attribute grants nothing by itself.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local ATTRIBUTE = "IsAdmin"

local AdminAccess = {}

local cache: { [Player]: boolean } = {}
local started = false

local function compute(player: Player): boolean
	if RunService:IsStudio() then
		return true
	end
	if not GameConfigs.Admin.EnabledOnLiveServers then
		return false -- public release: no admin panel or admin actions on live servers
	end
	if table.find(GameConfigs.Admin.UserIds, player.UserId) ~= nil then
		return true
	end
	if game.CreatorType == Enum.CreatorType.User then
		return player.UserId == game.CreatorId
	end
	if game.CreatorType == Enum.CreatorType.Group then
		local ok, rank = pcall(function()
			return player:GetRankInGroup(game.CreatorId)
		end)
		return ok and type(rank) == "number" and rank >= GameConfigs.Admin.MinGroupRank
	end
	return false
end

function AdminAccess.IsAdmin(player: Player): boolean
	local cached = cache[player]
	if cached == nil then
		cached = compute(player)
		if player.Parent ~= nil then
			cache[player] = cached
		end
	end
	return cached :: boolean
end

-- isArena: only the arena place shows the panel (the attribute is never set in the lobby).
function AdminAccess.Start(isArena: boolean)
	if started then
		return
	end
	started = true

	Players.PlayerRemoving:Connect(function(player: Player)
		cache[player] = nil
	end)

	if not isArena then
		return
	end

	local function grant(player: Player)
		if AdminAccess.IsAdmin(player) then
			player:SetAttribute(ATTRIBUTE, true)
		end
	end
	Players.PlayerAdded:Connect(function(player: Player)
		task.spawn(grant, player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(grant, player)
	end
end

return AdminAccess
