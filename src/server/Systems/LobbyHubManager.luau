--!strict
--[[
	LobbyHubManager (server)
	Wires interactive 3D stations in Workspace.LobbyHub:
	  - ProximityPrompts tagged with attribute "LobbyTab" ("Play" | "Gacha" | "Wardrobe" | "Mastery")
	    open the matching client tab via Remotes.Events.OpenLobbyModal.
	  - Keeps the 3D Class Mastery & Rank Leaderboard SurfaceGui (LeaderboardBoard) updated
	    with every player currently on the server.
	  - Hall of Fame: stone statues of the top 3 of that board stand on StatueSpot1..3
	    (built by LobbyIsland). A statue is only rebuilt when its player changes.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local PlayerDataManager = require(script.Parent.Parent.Core.PlayerDataManager)

local REFRESH_SECONDS = 4
local STONE = Color3.fromRGB(150, 146, 156)

local LobbyHubManager = {}

local started = false
local statueOwners: { [number]: number } = {} -- rank -> UserId shown
local statueBusy: { [number]: boolean } = {}
local nameCache: { [number]: string } = {}

local function resolveDisplayName(userId: number): string
	local online = Players:GetPlayerByUserId(userId)
	if online ~= nil then
		nameCache[userId] = online.DisplayName
		return online.DisplayName
	end
	if nameCache[userId] ~= nil then
		return nameCache[userId]
	end
	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	local resolved = if ok and type(name) == "string" and name ~= "" then name else `Player_{userId}`
	nameCache[userId] = resolved
	return resolved
end

local function petrify(statue: Model, rank: number)
	for _, d in statue:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
			d.Material = Enum.Material.Marble
			d.Color = if rank == 1 then Color3.fromRGB(196, 170, 104) else STONE
			if d:IsA("MeshPart") then
				d.TextureID = ""
			end
		elseif d:IsA("SurfaceAppearance") or d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then
			d:Destroy()
		elseif d:IsA("Decal") then
			d.Color3 = Color3.fromRGB(60, 56, 66)
		elseif d:IsA("Script") or d:IsA("LocalScript") then
			d:Destroy()
		end
	end
	local humanoid = statue:FindFirstChildOfClass("Humanoid")
	if humanoid ~= nil then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.PlatformStand = true
	end
end

local function placeStatue(rank: number, userId: number?, displayName: string?, bestMMR: number?)
	local hub = workspace:FindFirstChild(GameConfigs.World.LobbyHub)
	local spot = if hub then hub:FindFirstChild(`StatueSpot{rank}`, true) else nil
	if spot == nil or not spot:IsA("BasePart") then
		return
	end
	local uid = userId or 0
	if statueOwners[rank] == uid then
		-- Same player still holds this Hall of Fame rank: refresh their live MMR on the nameplate!
		if uid > 0 then
			local existingPlate = spot:FindFirstChild("NamePlate")
			local existingLabel = if existingPlate then existingPlate:FindFirstChildOfClass("TextLabel") else nil
			if existingLabel ~= nil then
				local labelName = displayName or resolveDisplayName(uid)
				existingLabel.Text = if bestMMR ~= nil and bestMMR > 0
					then `#{rank} {labelName} ({bestMMR})`
					else `#{rank} {labelName}`
			end
		end
		return
	end
	if statueBusy[rank] then
		return
	end
	statueBusy[rank] = true
	statueOwners[rank] = uid

	local old = spot:FindFirstChild("Statue")
	if old ~= nil then
		old:Destroy()
	end
	local plate = spot:FindFirstChild("NamePlate")
	if plate ~= nil then
		plate:Destroy()
	end
	if uid <= 0 then
		statueBusy[rank] = false
		return
	end

	task.spawn(function()
		local labelName = displayName or resolveDisplayName(uid)
		local ok, statue = pcall(function()
			if uid > 0 then
				return Players:CreateHumanoidModelFromUserId(uid)
			end
			return Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
		end)
		statueBusy[rank] = false
		if not ok or statue == nil or statueOwners[rank] ~= uid or spot.Parent == nil then
			if statue ~= nil then
				statue:Destroy()
			end
			return
		end
		statue.Name = "Statue"
		local root = statue:FindFirstChild("HumanoidRootPart")
		if root ~= nil and root:IsA("BasePart") then
			root.Anchored = true
		end
		statue:PivotTo(CFrame.new(spot.Position + Vector3.new(0, 400, 0)))
		statue.Parent = workspace
		for _ = 1, 4 do
			RunService.Heartbeat:Wait()
		end
		if statueOwners[rank] ~= uid or spot.Parent == nil then
			statue:Destroy()
			return
		end
		petrify(statue, rank)
		local _, size = statue:GetBoundingBox()
		local scale = math.clamp(7.5 / math.max(size.Y, 1), 0.8, 1.6)
		statue:ScaleTo(scale)
		statue:PivotTo(CFrame.new(spot.Position) * spot.CFrame.Rotation)
		local box, scaled = statue:GetBoundingBox()
		local feetY = box.Position.Y - scaled.Y / 2
		local topY = spot.Position.Y - spot.Size.Y / 2
		local centreOffset = Vector3.new(spot.Position.X - box.Position.X, topY - feetY, spot.Position.Z - box.Position.Z)
		statue:PivotTo(statue:GetPivot() + centreOffset)
		statue.Parent = spot

		local billboard = Instance.new("BillboardGui")
		billboard.Name = "NamePlate"
		billboard.Size = UDim2.fromOffset(240, 44)
		billboard.StudsOffsetWorldSpace = Vector3.new(0, scaled.Y + 1.2, 0)
		billboard.MaxDistance = 95
		billboard.LightInfluence = 0
		billboard.Adornee = spot
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.Font = Enum.Font.Arcade
		label.TextScaled = true
		label.TextColor3 = if rank == 1 then Color3.fromRGB(255, 210, 80) else Color3.fromRGB(230, 230, 240)
		label.TextStrokeTransparency = 0.3
		label.Text = if bestMMR ~= nil and bestMMR > 0 then `#{rank} {labelName} ({bestMMR})` else `#{rank} {labelName}`
		label.Parent = billboard
		billboard.Parent = spot
	end)
end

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

	-- Global Top-3 MMR Hall of Fame Statues (OrderedDataStore + live server merge!)
	local globalTop = PlayerDataManager.GetGlobalTopMMR(10)
	for rank = 1, 3 do
		local gEntry = globalTop[rank]
		if gEntry ~= nil then
			placeStatue(rank, gEntry.UserId, nil, gEntry.MMR)
		else
			local fallback = entries[rank]
			if fallback ~= nil then
				placeStatue(rank, fallback.Player.UserId, fallback.Player.DisplayName, fallback.Score)
			else
				placeStatue(rank, nil, nil, nil)
			end
		end
	end

	-- Board lists Global Top MMR players (with online server detail if present)
	if #globalTop > 0 then
		for index, gEntry in globalTop do
			if index > 10 then
				break
			end
			local online = Players:GetPlayerByUserId(gEntry.UserId)
			local lineText: string
			if online ~= nil then
				local sRank = tostring(online:GetAttribute("SurvivorRank") or "D")
				local kRank = tostring(online:GetAttribute("KillerRank") or "D")
				lineText = `{online.DisplayName}  |  BEST {gEntry.MMR} MMR  (S:{sRank} K:{kRank})  [ONLINE]`
			else
				lineText = `{resolveDisplayName(gEntry.UserId)}  |  BEST {gEntry.MMR} MMR  [GLOBAL]`
			end
			local row = Instance.new("TextLabel")
			row.Name = `Row_{index}`
			row.LayoutOrder = index
			row.Size = UDim2.new(1, 0, 0, 42)
			row.BackgroundColor3 = if index == 1 then Color3.fromRGB(55, 45, 22) else Color3.fromRGB(24, 24, 36)
			row.BackgroundTransparency = 0.2
			row.BorderSizePixel = 0
			row.FontFace = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)
			row.TextSize = 24
			row.TextColor3 = if index == 1 then Color3.fromRGB(255, 215, 75) else Color3.fromRGB(235, 240, 250)
			row.TextXAlignment = Enum.TextXAlignment.Left
			row.Text = `  #{index}  {lineText}`
			row.Parent = listFrame
		end
		return
	end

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
		row.FontFace = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)
		row.TextSize = 24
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
			if tab == "Play" or tab == "Gacha" or tab == "Wardrobe" or tab == "Mastery" or tab == "Quests" or tab == "Dossier" then
				descendant.Triggered:Connect(function(player: Player)
					if player:GetAttribute("InMatch") ~= true then
						Remotes.Events.OpenLobbyModal:FireClient(player, tab)
					end
				end)
			end
		end
	end
end

--[[
	Lobby only: copies every killer model into ReplicatedStorage.KillerPreviews so the
	wardrobe can show the real killer in its 3D preview. The copies are anchored, carry
	no scripts or animation controllers, and are never used for gameplay.
]]
function LobbyHubManager.PublishKillerPreviews()
	local ServerStorage = game:GetService("ServerStorage")
	local source = ServerStorage:FindFirstChild(GameConfigs.World.KillerMorphs)
	if source == nil or ReplicatedStorage:FindFirstChild("KillerPreviews") ~= nil then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "KillerPreviews"
	for _, model in source:GetChildren() do
		if not model:IsA("Model") then
			continue
		end
		local copy = model:Clone()
		for _, d in copy:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
			elseif d:IsA("LuaSourceContainer") or d:IsA("AnimationController") or d:IsA("Humanoid") then
				d:Destroy()
			end
		end
		copy.Parent = folder
	end
	folder.Parent = ReplicatedStorage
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
