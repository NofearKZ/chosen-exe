--!strict
--[[
	HitFeedbackController (client)
	What a landed Killer hit feels like. The server sends GameVFX "SurvivorHit" with
	{ VictimUserId, KillerUserId, KillerId } (KillerUserId 0 = not a Killer hit).

	  Victim  the camera kicks out for a second (CameraFeelController.KickZoomOut).
	  Killer  crimson paint splashes on the screen edges, gone in a second.
	  Everyone near the Killer hears that Killer's own laugh (ABL_Laugh_<KillerId>, 3D),
	  processed as a demonic double voice, or for Cursed Doll a child's giggle with an echo
	  (GameConfigs.Audio.KillerLaughStyle).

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

local function addEffect(sound: Sound, className: string, props: { [string]: any })
	local effect = Instance.new(className)
	for key, value in props do
		(effect :: any)[key] = value
	end
	effect.Parent = sound
end

-- Plays only the first `seconds` of the file, with a short fade at the end.
local function clip(sound: Sound, seconds: number)
	sound.PlaybackRegionsEnabled = true
	sound.PlaybackRegion = NumberRange.new(0, seconds)
	local full = sound.Volume
	task.delay(math.max(0, seconds / math.max(sound.PlaybackSpeed, 0.1) - 0.35), function()
		if sound.Parent ~= nil then
			TweenService:Create(sound, TweenInfo.new(0.35), { Volume = full * 0.15 }):Play()
		end
	end)
end

local function styleLaugh(sound: Sound, style: string)
	if style == "ChildEcho" then
		addEffect(sound, "EchoSoundEffect", { Delay = 0.24, Feedback = 0.55, WetLevel = -2, DryLevel = 0 })
		addEffect(sound, "ReverbSoundEffect", { DecayTime = 2.4, Density = 0.8, Diffusion = 1, WetLevel = -8, DryLevel = 0 })
	else
		addEffect(sound, "DistortionSoundEffect", { Level = 0.18 })
		addEffect(sound, "ReverbSoundEffect", { DecayTime = 3.2, Density = 1, Diffusion = 1, WetLevel = -4, DryLevel = 0 })
		addEffect(sound, "EchoSoundEffect", { Delay = 0.16, Feedback = 0.3, WetLevel = -10, DryLevel = 0 })
	end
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
	local audio = GameConfigs.Audio :: any
	local pitch = (audio.KillerLaughPitch :: { [string]: number })[killerId] or 1
	local style = (audio.KillerLaughStyle :: { [string]: string })[killerId] or "Devil"
	local seconds = (audio.KillerLaughSeconds :: { [string]: number })[killerId]
	task.delay(LAUGH_DELAY, function()
		local root = killerRoot(killerUserId)
		if root == nil then
			return
		end
		local main = Sfx.playAt(name, root, 1.1, pitch, LAUGH_RANGE)
		if main ~= nil then
			styleLaugh(main, style)
			if seconds ~= nil then
				clip(main, seconds)
			end
		end
		if style == "Devil" then
			-- The same laugh an octave down, under the first: a second, inhuman voice.
			local low = Sfx.playAt(name, root, 0.75, pitch, LAUGH_RANGE)
			if low ~= nil then
				addEffect(low, "PitchShiftSoundEffect", { Octave = 0.5 })
				addEffect(low, "ReverbSoundEffect", { DecayTime = 3.6, Density = 1, Diffusion = 1, WetLevel = -3, DryLevel = -2 })
				if seconds ~= nil then
					clip(low, seconds)
				end
			end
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
