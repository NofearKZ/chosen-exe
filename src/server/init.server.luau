--!strict
--[[
	Server bootstrap (ServerScriptService.Server).
	Starts core services in dependency order. Add new services here, not as
	independent Scripts, so start order stays explicit.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create every RemoteEvent/RemoteFunction before clients start waiting for them.
require(ReplicatedStorage.Shared.Remotes)

local PlayerDataManager = require(script.Core.PlayerDataManager)
local GameManager = require(script.Core.GameManager)
local Matchmaker = require(script.Core.Matchmaker)
local GachaManager = require(script.Systems.GachaManager)
local LobbyHubManager = require(script.Systems.LobbyHubManager)
local DailyQuestsManager = require(script.Systems.DailyQuestsManager)
local BarrierGuard = require(script.Gameplay.BarrierGuard)

PlayerDataManager.Start()
BarrierGuard.Start()
GachaManager.Start()
DailyQuestsManager.Start()
LobbyHubManager.Start()
-- GameManager listens to Matchmaker signals, so it starts first.
GameManager.Start()
Matchmaker.Start()
