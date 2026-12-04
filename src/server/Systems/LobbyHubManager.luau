--!strict
--[[
	LobbyHubManager (server)
	Wires interactive 3D stations in Workspace.LobbyHub:
	  - ProximityPrompts tagged with attribute "LobbyTab" ("Play" | "Gacha" | "Wardrobe" | "Mastery")
	    open the matching client tab via Remotes.Events.OpenLobbyModal.
	  - Keeps the 3D Class Mastery & Rank Leaderboard SurfaceGui (LeaderboardBoard) updated
	    with every player currently on the server.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local REFRESH_SECONDS = 3

local LobbyHubManager = {}

local started = false

local function topMasterySummary(player: Player): string
	local bestName = "-"
	local bestPoints = -1
	local bestTier = "I"

	for _, class in GameConfigs.SurvivorClasses do
		local pts = player:GetAttribute(`Mastery_Survivor_{class}`)
		if type(pts) == "number" and pts > bestPoints then
			bestPoints = pts
			bestName = `S:{class}`
			bestTier = tostring(player:GetAttribute(`MasteryTier_Survivor_{class}`) or "I")
		end
	end
	for _, class in GameConfigs.KillerClasses do
		local pts = player:GetAttribute(`Mastery_Killer_{class}`)
		if type(pts) == "number" and pts > bestPoints then
			bestPoints = pts
			bestName = `K:{class}`
			bestTier = tostring(player:GetAttribute(`MasteryTier_Killer_{class}`) or "I")
		end
	end

	if bestPoints <= 0 then
		return "Tier I (0)"
	end
	return `{bestName} T-{bestTier} ({bestPoints})`
end

local function updateLeaderboard()
	local hub = workspace:FindFirstChild(GameConfigs.World.LobbyHub)
	if hub == nil then
		return
	end
	local board = hub:FindFirstChild("LeaderboardBoard", true)
	if board == nil then
		return
	end
	local surfaceGui = board:FindFirstChildOfClass("SurfaceGui")
	if surfaceGui == nil then
		return
	end
	local listFrame = surfaceGui:FindFirstChild("Rows", true)
	if listFrame == nil or not listFrame:IsA("Frame") then
		return
	end

	for _, child in listFrame:GetChildren() do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	type Entry = { Player: Player, Score: number, Line: string }
	local entries: { Entry } = {}
	for _, player in Players:GetPlayers() do
		local sRank = tostring(player:GetAttribute("SurvivorRank") or "D")
		local kRank = tostring(player:GetAttribute("KillerRank") or "D")
		local sMMR = tonumber(player:GetAttribute("SurvivorMMR")) or 0
		local kMMR = tonumber(player:GetAttribute("KillerMMR")) or 0
		local bestMMR = math.max(sMMR, kMMR)
		local mastery = topMasterySummary(player)
		table.insert(entries, {
			Player = player,
			Score = bestMMR,
			Line = `{player.DisplayName}  |  S:{sRank} ({sMMR})  K:{kRank} ({kMMR})  |  {mastery}`,
		})
	end

	table.sort(entries, function(a: Entry, b: Entry): boolean
		return a.Score > b.Score
	end)

	for index, entry in entries do
		if index > 10 then
			break
		end
		local row = Instance.new("TextLabel")
		row.Name = `Row_{index}`
		row.LayoutOrder = index
		row.Size = UDim2.new(1, 0, 0, 42)
		row.BackgroundColor3 = if index == 1 then Color3.fromRGB(55, 45, 22) else Color3.fromRGB(24, 24, 36)
		row.BackgroundTransparency = 0.2
		row.BorderSizePixel = 0
		row.Font = Enum.Font.Code
		row.TextSize = 22
		row.TextColor3 = if index == 1 then Color3.fromRGB(255, 215, 75) else Color3.fromRGB(235, 240, 250)
		row.TextXAlignment = Enum.TextXAlignment.Left
		row.Text = `  #{index}  {entry.Line}`
		row.Parent = listFrame
	end
end

local function bindHubPrompts()
	local hub = workspace:FindFirstChild(GameConfigs.World.LobbyHub)
	if hub == nil then
		return
	end
	for _, descendant in hub:GetDescendants() do
		if descendant:IsA("ProximityPrompt") then
			local tab = descendant:GetAttribute("LobbyTab")
			if tab == "Play" or tab == "Gacha" or tab == "Wardrobe" or tab == "Mastery" or tab == "Quests" then
				descendant.Triggered:Connect(function(player: Player)
					if player:GetAttribute("InMatch") ~= true then
						Remotes.Events.OpenLobbyModal:FireClient(player, tab)
					end
				end)
			end
		end
	end
end

function LobbyHubManager.Start()
	if started then
		return
	end
	started = true

	bindHubPrompts()
	task.spawn(function()
		while true do
			updateLeaderboard()
			task.wait(REFRESH_SECONDS)
		end
	end)
end

return LobbyHubManager
