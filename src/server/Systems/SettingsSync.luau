--!strict
--[[
	SettingsSync (server, both places)
	Keeps the player's Settings menu choices in their profile so they carry over from
	the lobby to the arena (each place is a different server).

	  - On profile load: every saved, still-valid value is set as the Setting_<Name>
	    attribute on the Player; it replicates and overrides the client default.
	  - Remotes.Events.SaveSettings(values): the client sends its settings after a
	    change. Only keys listed in GameConfigs.ClientSettings are kept; volumes are
	    clamped to 0..1 in 0.1 steps; one save per second per player.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local PlayerDataManager = require(script.Parent.Parent.Core.PlayerDataManager)

local SAVE_COOLDOWN = 1

local SettingsSync = {}

local started = false
local lastSaveAt: { [Player]: number } = {}

-- The stored form of `value` for setting `name`, or nil if it is not allowed.
local function sanitize(name: unknown, value: unknown): (string?, (number | boolean | string)?)
	if type(name) ~= "string" then
		return nil, nil
	end
	local kind = GameConfigs.ClientSettings[name]
	if kind == "Toggle" then
		if type(value) == "boolean" then
			return name, value
		end
	elseif kind == "Volume" then
		if type(value) == "number" and value == value then
			return name, math.clamp(math.round(value * 10) / 10, 0, 1)
		end
	elseif kind == "Language" then
		if value == "en" or value == "ru" then
			return name, value
		end
	end
	return nil, nil
end

local function applyToPlayer(player: Player)
	local profile = PlayerDataManager.GetProfile(player)
	if profile == nil or type(profile.Settings) ~= "table" then
		return
	end
	for name, value in profile.Settings do
		local key, clean = sanitize(name, value)
		if key ~= nil and clean ~= nil then
			player:SetAttribute(`Setting_{key}`, clean)
		end
	end
end

local function onSaveSettings(player: Player, values: unknown)
	local now = os.clock()
	if now - (lastSaveAt[player] or -math.huge) < SAVE_COOLDOWN then
		return
	end
	lastSaveAt[player] = now
	if type(values) ~= "table" or not PlayerDataManager.IsLoaded(player) then
		return
	end
	local cleaned: { [string]: number | boolean | string } = {}
	local count = 0
	for name, value in values :: { [unknown]: unknown } do
		count += 1
		if count > 32 then
			break
		end
		local key, clean = sanitize(name, value)
		if key ~= nil and clean ~= nil then
			cleaned[key] = clean
		end
	end
	if next(cleaned) == nil then
		return
	end
	PlayerDataManager.Update(player, function(data)
		if type(data.Settings) ~= "table" then
			data.Settings = {}
		end
		for key, value in cleaned do
			data.Settings[key] = value
		end
	end)
end

function SettingsSync.Start()
	if started then
		return
	end
	started = true

	PlayerDataManager.ProfileLoaded:Connect(applyToPlayer)
	for _, player in Players:GetPlayers() do
		if PlayerDataManager.IsLoaded(player) then
			task.spawn(applyToPlayer, player)
		end
	end

	Remotes.Events.SaveSettings.OnServerEvent:Connect(onSaveSettings)
	Players.PlayerRemoving:Connect(function(player: Player)
		lastSaveAt[player] = nil
	end)
end

return SettingsSync
