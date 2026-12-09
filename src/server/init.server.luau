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
local LobbyIsland = require(script.Systems.LobbyIsland)
local ArenaCoverBuilder = require(script.Systems.ArenaCoverBuilder)
local TimeTrial = require(script.Systems.TimeTrial)
local DailyQuestsManager = require(script.Systems.DailyQuestsManager)
local BarrierGuard = require(script.Gameplay.BarrierGuard)
local AdminAccess = require(script.Systems.AdminAccess)

PlayerDataManager.Start()
-- Arena admin panel permissions (sets the IsAdmin attribute in the arena place only).
AdminAccess.Start(Matchmaker.IsArenaPlace())
BarrierGuard.Start()
GachaManager.Start()
DailyQuestsManager.Start()
-- Builds the lobby island (lobby place only) before its prompts are wired.
LobbyIsland.Start()
-- Builds Arena sightline blockers (Arena place only, idempotent if baked in Edit).
ArenaCoverBuilder.Start()
TimeTrial.Start()
LobbyHubManager.Start()
-- GameManager listens to Matchmaker signals, so it starts first.
GameManager.Start()
Matchmaker.Start()
