--!strict
--[[
	SpectatorController (client)
	When a survivor Escapes or is Eliminated while the match is still running,
	lets them spectate living teammates cleanly instead of idling in the lobby.
	  [A] / [D] or buttons  cycle alive survivors
	  [FREE HUB]            returns camera to own avatar in LobbyHub
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)

local player = Players.LocalPlayer
local Colors = UI.Colors

local SpectatorController = {}

local started = false
local spectating = false
local optedOut = false
local targetIndex = 1
local survivorIds: { number } = {}

local bar: Frame
local nameLabel: TextLabel

local function getAliveTargets(): { Player }
	local list: { Player } = {}
	for _, userId in survivorIds do
		if userId ~= player.UserId then
			local other = Players:GetPlayerByUserId(userId)
			if other ~= nil and other.Parent ~= nil then
				local st = other:GetAttribute("HealthState")
				if st ~= "Eliminated" and st ~= "Escaped" and other.Character ~= nil then
					table.insert(list, other)
				end
			end
		end
	end
	return list
end

local function restoreOwnCamera()
	local wasSpectating = spectating
	spectating = false
	bar.Visible = false
	if not wasSpectating or player:GetAttribute("VictorySceneActive") == true then
		return
	end
	local cam = workspace.CurrentCamera
	local char = player.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if cam ~= nil and hum ~= nil then
		cam.CameraType = Enum.CameraType.Custom
		cam.CameraSubject = hum
	end
end

local function applyTarget(delta: number)
	local targets = getAliveTargets()
	if #targets == 0 then
		restoreOwnCamera()
		return
	end
	targetIndex = ((targetIndex - 1 + delta) % #targets) + 1
	local target = targets[targetIndex]
	local hum = if target.Character then target.Character:FindFirstChildOfClass("Humanoid") else nil
	local cam = workspace.CurrentCamera
	if hum ~= nil and cam ~= nil then
		cam.CameraType = Enum.CameraType.Custom
		cam.CameraSubject = hum
		spectating = true
		bar.Visible = true
		local st = tostring(target:GetAttribute("HealthState") or "Healthy")
		nameLabel.Text = `SPECTATING  {target.DisplayName}  [{string.upper(st)}]`
	end
end

function SpectatorController.Start()
	if started then
		return
	end
	started = true

	local gui = UI.screen("SpectatorGui", 15)
	bar = UI.glitchPanel({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24),
		Size = UDim2.fromOffset(470, 50),
		Visible = false,
		Parent = gui,
	}, Colors.AccentCyan)
	UI.padding(bar, 6)

	local prevBtn = UI.button({
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(68, 36),
		Text = "◀ PREV",
		TextSize = 12,
		Font = UI.FontMono,
		Parent = bar,
	})
	nameLabel = UI.label({
		Position = UDim2.fromOffset(74, 0),
		Size = UDim2.new(1, -238, 1, 0),
		Text = "SPECTATING",
		TextSize = 13,
		Font = UI.FontMono,
		TextColor3 = Colors.AccentCyan,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = bar,
	})
	local nextBtn = UI.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -92, 0, 0),
		Size = UDim2.fromOffset(68, 36),
		Text = "NEXT ▶",
		TextSize = 12,
		Font = UI.FontMono,
		Parent = bar,
	})
	local hubBtn = UI.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(86, 36),
		Text = "FREE HUB",
		TextSize = 11,
		Font = UI.FontMono,
		BackgroundColor3 = Color3.fromRGB(65, 35, 45),
		Parent = bar,
	})

	prevBtn.Activated:Connect(function()
		applyTarget(-1)
	end)
	nextBtn.Activated:Connect(function()
		applyTarget(1)
	end)
	hubBtn.Activated:Connect(function()
		optedOut = true
		restoreOwnCamera()
	end)

	Remotes.Events.MatchStateChanged.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) ~= "table" then
			return
		end
		local data = payload :: { [string]: any }
		if type(data.SurvivorUserIds) == "table" then
			survivorIds = {}
			for _, id in data.SurvivorUserIds do
				if type(id) == "number" then
					table.insert(survivorIds, id)
				end
			end
		end
		if data.State == "Ended" then
			optedOut = false
			restoreOwnCamera()
		end
	end)

	player.AttributeChanged:Connect(function(name: string)
		if name == "InMatch" and player:GetAttribute("InMatch") ~= true then
			optedOut = false
			restoreOwnCamera()
		elseif name == "HealthState" then
			local st = player:GetAttribute("HealthState")
			if player:GetAttribute("InMatch") == true and (st == "Eliminated" or st == "Escaped") and not optedOut then
				task.delay(1.2, function()
					if player:GetAttribute("InMatch") == true and not optedOut then
						applyTarget(0)
					end
				end)
			end
		end
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed or not spectating then
			return
		end
		if input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.Left then
			applyTarget(-1)
		elseif input.KeyCode == Enum.KeyCode.D or input.KeyCode == Enum.KeyCode.Right then
			applyTarget(1)
		end
	end)

	RunService.Heartbeat:Connect(function()
		if not spectating then
			return
		end
		if player:GetAttribute("InMatch") ~= true then
			restoreOwnCamera()
			return
		end
		local targets = getAliveTargets()
		if #targets == 0 then
			restoreOwnCamera()
			return
		end
		local target = targets[((targetIndex - 1) % #targets) + 1]
		local st = tostring(target:GetAttribute("HealthState") or "Healthy")
		nameLabel.Text = `SPECTATING  {target.DisplayName}  [{string.upper(st)}]`
	end)
end

return SpectatorController
