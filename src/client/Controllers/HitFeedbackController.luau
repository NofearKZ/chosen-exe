--!strict
--[[
	HitFeedbackController (client)
	What a landed Killer hit feels like. The server sends GameVFX "SurvivorHit" with
	{ VictimUserId, KillerUserId, KillerId } (KillerUserId 0 = not a Killer hit).

	  Victim  the camera kicks out for a second (CameraFeelController.KickZoomOut).
	  Killer  crimson paint splashes on the screen edges, gone in a second.
	  Everyone near the Killer hears that Killer's own laugh (ABL_Laugh_<KillerId>, 3D).

	The splash is stylised paint (GameConfigs.Images.Splatters), not gore. Reduce Glitch
	Flashes makes it smaller and fainter.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)
local Sfx = require(script.Parent.Parent.Util.Sfx)
local CameraFeelController = require(script.Parent.CameraFeelController)
local SettingsController = require(script.Parent.SettingsController)

local player = Players.LocalPlayer

local SPLASH_SECONDS = 1
local SPLASH_COUNT = 5
local SPLASH_COLORS = {
	Color3.fromRGB(214, 14, 38),
	Color3.fromRGB(176, 8, 30),
	Color3.fromRGB(240, 32, 56),
}
local LAUGH_DELAY = 0.2 -- lets the hit sound land first
local LAUGH_COOLDOWN = 2.5 -- one laugh per Killer at a time, even on quick double hits
local LAUGH_RANGE = 150

local HitFeedbackController = {}

local started = false
local splashLayer: Frame? = nil
local lastLaughAt: { [number]: number } = {}

-- Screen-space spots for a splash: the edges and corners, never the middle of the view.
local function edgeSpot(rng: Random): Vector2
	local side = rng:NextInteger(1, 4)
	local along = rng:NextNumber(0.08, 0.92)
	local depth = rng:NextNumber(0.02, 0.16)
	if side == 1 then
		return Vector2.new(depth, along)
	elseif side == 2 then
		return Vector2.new(1 - depth, along)
	elseif side == 3 then
		return Vector2.new(along, depth)
	end
	return Vector2.new(along, 1 - depth)
end

local function showSplash()
	local layer = splashLayer
	local images = GameConfigs.Images.Splatters
	if layer == nil or #images == 0 then
		return
	end
	local reduced = SettingsController.GetBool("ReduceGlitch", false)
	local camera = workspace.CurrentCamera
	local shortSide = if camera then math.min(camera.ViewportSize.X, camera.ViewportSize.Y) else 400
	local rng = Random.new()
	local count = if reduced then 2 else SPLASH_COUNT
	local startAlpha = if reduced then 0.55 else 0.12
	for _ = 1, count do
		local spot = edgeSpot(rng)
		local size = shortSide * rng:NextNumber(0.32, 0.6) * (if reduced then 0.7 else 1)
		local splat = UI.apply(Instance.new("ImageLabel"), {
			Name = "Splat",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(spot.X, spot.Y),
			Size = UDim2.fromOffset(size * 0.85, size * 0.85),
			Rotation = rng:NextNumber(0, 360),
			BackgroundTransparency = 1,
			Image = images[rng:NextInteger(1, #images)],
			ImageColor3 = SPLASH_COLORS[rng:NextInteger(1, #SPLASH_COLORS)],
			ImageTransparency = startAlpha,
			Active = false,
			Parent = layer,
		})
		-- Hits the glass fast, then fades.
		TweenService:Create(splat, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(size, size),
		}):Play()
		local fade = TweenService:Create(
			splat,
			TweenInfo.new(SPLASH_SECONDS * 0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, SPLASH_SECONDS * 0.25),
			{ ImageTransparency = 1 }
		)
		fade.Completed:Connect(function()
			splat:Destroy()
		end)
		fade:Play()
	end
end

local function killerRoot(userId: number): BasePart?
	local killer = Players:GetPlayerByUserId(userId)
	local character = if killer then killer.Character else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root ~= nil and root:IsA("BasePart") then root else nil
end

local function playLaugh(killerUserId: number, killerId: string)
	local now = os.clock()
	if now - (lastLaughAt[killerUserId] or -math.huge) < LAUGH_COOLDOWN then
		return
	end
	lastLaughAt[killerUserId] = now
	local name = `ABL_Laugh_{killerId}`
	if not Sfx.has(name) then
		return
	end
	local pitches = (GameConfigs.Audio :: any).KillerLaughPitch :: { [string]: number }?
	local pitch = if pitches then pitches[killerId] else nil
	task.delay(LAUGH_DELAY, function()
		local root = killerRoot(killerUserId)
		if root ~= nil then
			Sfx.playAt(name, root, 1.1, pitch, LAUGH_RANGE)
		end
	end)
end

local function onSurvivorHit(info: { [string]: unknown })
	local victim = info.VictimUserId
	local killerUserId = info.KillerUserId
	local killerId = info.KillerId
	if type(victim) == "number" and victim == player.UserId then
		CameraFeelController.KickZoomOut()
	end
	if type(killerUserId) ~= "number" or killerUserId == 0 then
		return
	end
	if killerUserId == player.UserId then
		showSplash()
	end
	if type(killerId) == "string" and killerId ~= "" then
		playLaugh(killerUserId, killerId)
	end
end

function HitFeedbackController.Start()
	if started then
		return
	end
	started = true

	local gui = UI.screen("HitFeedbackGui", 4)
	splashLayer = UI.apply(Instance.new("Frame"), {
		Name = "Splash",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Active = false,
		Parent = gui,
	})

	Remotes.Events.GameVFX.OnClientEvent:Connect(function(effectType: unknown, _position: unknown, extra: unknown)
		if effectType == "SurvivorHit" and type(extra) == "table" then
			onSurvivorHit(extra :: { [string]: unknown })
		end
	end)

	Players.PlayerRemoving:Connect(function(leaving: Player)
		lastLaughAt[leaving.UserId] = nil
	end)
end

return HitFeedbackController
