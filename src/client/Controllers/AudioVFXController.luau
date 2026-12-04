--!strict
--[[
	AudioVFXController (client)
	Atmosphere, feedback & GDD environmental rules:
	  - Terror Radius: heartbeat audio + pulsing crimson screen vignette scaled by distance
	    to the Killer, BloodFog's MatchEvent_TerrorRadiusMultiplier, and KillerStealth.
	  - AmbientNoiseHints: reads HandicapManager's Workspace attribute and periodically
	    plays spatial glitch cues near the Killer as survivors fall.
	  - Injured Glitch Trails: dark glitch-retro ParticleEmitter + Trail on any Injured survivor.
	  - Gameplay VFX & SFX: shockwaves, sparks and sounds for hits, rings, QTE, abilities,
	    cocoons, altar kicks/completions, and Super transformation.
]]

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)
local SettingsController = require(script.Parent.SettingsController)

local player = Players.LocalPlayer
local AudioConfig = GameConfigs.Audio

-- Verified free Creator Store & built-in Roblox sounds
local SOUNDS = {
	Heartbeat = "rbxassetid://9043365842", -- APMOfficial HEARTBEAT 02 96BPM
	GlitchStatic = "rbxassetid://6896112317", -- static and glitching
	RingPickup = "rbxassetid://93529351909119", -- retro coin pickup
	ElectricBlast = "rbxassetid://98888687839316", -- electric_blast
	Swing = "rbxasset://sounds/swoosh.wav",
	Impact = "rbxasset://sounds/impact_explosion_03.mp3",
	Ping = "rbxasset://sounds/electronicpingshort.wav",
	Click = "rbxasset://sounds/switch.wav",
}

local AudioVFXController = {}

local started = false
local heartbeatSound: Sound? = nil
local vignetteStroke: UIStroke? = nil
local vignetteFrame: Frame? = nil
local lastAmbientRollAt = 0
local injuredEffects: { [Player]: { Instance } } = {}

-- Adaptive Music Crossfader (uses user-supplied rbxassetid:// slots in GameConfigs.Audio.Music)
local musicChannelA: Sound? = nil
local musicChannelB: Sound? = nil
local activeMusicSlot = "A"
local currentMusicState = ""
local currentMusicId = ""
local matchMusicPhase = "None"
local matchMusicScenario = ""
local resultMusicTrack: string? = nil
local resultMusicUntil = 0
local inChase = false

--------------------------------------------------------------------------------
-- Sound helpers
--------------------------------------------------------------------------------

local function sfxScale(): number
	return SettingsController.GetNumber("SFXVolume", 0.85)
end

local function terrorScale(): number
	return SettingsController.GetNumber("TerrorVolume", 0.85)
end

local function musicScale(): number
	return SettingsController.GetNumber("MusicVolume", 0.7)
end

local function play2D(soundId: string, volume: number, speed: number?)
	local finalVol = volume * sfxScale()
	if finalVol <= 0.005 then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = finalVol
	sound.PlaybackSpeed = speed or 1
	sound.Parent = SoundService
	sound:Play()
	Debris:AddItem(sound, 4)
end

local function play3D(soundId: string, position: Vector3, volume: number, speed: number?, maxDist: number?)
	local finalVol = volume * sfxScale()
	if finalVol <= 0.005 then
		return
	end
	local anchor = Instance.new("Part")
	anchor.Name = "SFXAnchor"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 0.2
	anchor.Position = position
	anchor.Parent = workspace.CurrentCamera

	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = finalVol
	sound.PlaybackSpeed = speed or 1
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 8
	sound.RollOffMaxDistance = maxDist or 85
	sound.Parent = anchor
	sound:Play()
	Debris:AddItem(anchor, 4)
end

local function resolveDesiredMusicState(): string
	if resultMusicTrack ~= nil and os.clock() < resultMusicUntil then
		return resultMusicTrack
	end
	if player:GetAttribute("InMainMenu") == true then
		return "Menu"
	end
	if player:GetAttribute("InMatch") ~= true then
		return "Lobby"
	end
	if matchMusicPhase == "Showdown" then
		return if matchMusicScenario == "Duel" then "Duel" else "Showdown"
	end
	if inChase then
		return "Chase"
	end
	return "MatchAmbient"
end

local function updateAdaptiveMusic()
	local chA = musicChannelA
	local chB = musicChannelB
	if chA == nil or chB == nil then
		return
	end

	local desiredState = resolveDesiredMusicState()
	local musicTable = AudioConfig.Music :: { [string]: string }
	local desiredId = musicTable[desiredState] or ""
	local targetVol = 0.55 * musicScale()

	if desiredState ~= currentMusicState or desiredId ~= currentMusicId then
		currentMusicState = desiredState
		currentMusicId = desiredId

		local outgoing = if activeMusicSlot == "A" then chA else chB
		local incoming = if activeMusicSlot == "A" then chB else chA
		activeMusicSlot = if activeMusicSlot == "A" then "B" else "A"

		TweenService:Create(outgoing, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Volume = 0,
		}):Play()
		task.delay(0.9, function()
			if outgoing.Volume <= 0.01 then
				outgoing:Stop()
			end
		end)

		if desiredId ~= "" then
			incoming.SoundId = desiredId
			incoming.Looped = desiredState ~= "Victory" and desiredState ~= "Defeat"
			incoming.Volume = 0
			incoming:Play()
			TweenService:Create(incoming, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
				Volume = targetVol,
			}):Play()
		else
			incoming:Stop()
			incoming.Volume = 0
		end
	else
		-- Keep active channel synced when user adjusts Music Volume slider in Settings
		local currentChannel = if activeMusicSlot == "A" then chA else chB
		if currentChannel.IsPlaying and math.abs(currentChannel.Volume - targetVol) > 0.02 then
			currentChannel.Volume = targetVol
		end
	end
end

--------------------------------------------------------------------------------
-- VFX helpers
--------------------------------------------------------------------------------

local function spawnShockwave(position: Vector3, color: Color3, maxRadius: number, duration: number)
	if SettingsController.GetBool("LowVFX", false) then
		return
	end
	local part = Instance.new("Part")
	part.Name = "ShockwaveVFX"
	part.Shape = Enum.PartType.Ball
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Transparency = 0.35
	part.Size = Vector3.one * 2
	part.CFrame = CFrame.new(position)
	part.Parent = workspace.CurrentCamera

	local startedAt = os.clock()
	local conn: RBXScriptConnection? = nil
	conn = RunService.RenderStepped:Connect(function()
		local alpha = math.clamp((os.clock() - startedAt) / duration, 0, 1)
		local diameter = 2 + alpha * maxRadius * 2
		part.Size = Vector3.one * diameter
		part.Transparency = 0.35 + alpha * 0.65
		if alpha >= 1 then
			part:Destroy()
			if conn ~= nil then
				conn:Disconnect()
			end
		end
	end)
end

local function spawnBurst(position: Vector3, color: Color3, count: number, speed: number?, lifetime: number?)
	if SettingsController.GetBool("LowVFX", false) then
		return
	end
	local anchor = Instance.new("Part")
	anchor.Name = "BurstVFX"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 0.5
	anchor.Position = position
	anchor.Parent = workspace.CurrentCamera

	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(color, Color3.new(1, 1, 1))
	emitter.LightEmission = 1
	emitter.Speed = NumberRange.new((speed or 12) * 0.6, speed or 12)
	emitter.Lifetime = NumberRange.new((lifetime or 0.5) * 0.7, lifetime or 0.5)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.8),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Rate = 0
	emitter.Parent = anchor
	emitter:Emit(count)
	Debris:AddItem(anchor, (lifetime or 0.5) + 0.5)
end

local function spawnPillar(position: Vector3, color: Color3, height: number, duration: number)
	local part = Instance.new("Part")
	part.Name = "PillarVFX"
	part.Shape = Enum.PartType.Cylinder
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Transparency = 0.2
	part.Size = Vector3.new(height, 6, 6)
	part.CFrame = CFrame.new(position + Vector3.new(0, height * 0.5 - 3, 0)) * CFrame.Angles(0, 0, math.rad(90))
	part.Parent = workspace.CurrentCamera

	local startedAt = os.clock()
	local conn: RBXScriptConnection? = nil
	conn = RunService.RenderStepped:Connect(function()
		local alpha = math.clamp((os.clock() - startedAt) / duration, 0, 1)
		local width = 6 * (1 - alpha * 0.75)
		part.Size = Vector3.new(height, width, width)
		part.Transparency = 0.2 + alpha * 0.8
		if alpha >= 1 then
			part:Destroy()
			if conn ~= nil then
				conn:Disconnect()
			end
		end
	end)
end

--------------------------------------------------------------------------------
-- Injured dark glitch trails (GDD Section 2.3)
--------------------------------------------------------------------------------

local function clearInjuredTrail(target: Player)
	local list = injuredEffects[target]
	if list ~= nil then
		for _, item in list do
			if item.Parent ~= nil then
				item:Destroy()
			end
		end
		injuredEffects[target] = nil
	end
end

local function syncInjuredTrail(target: Player)
	local isInjured = target:GetAttribute("InMatch") == true and target:GetAttribute("HealthState") == "Injured"
	if not isInjured then
		clearInjuredTrail(target)
		return
	end

	local character = target.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root == nil or not root:IsA("BasePart") then
		clearInjuredTrail(target)
		return
	end

	-- Already attached to this character's root?
	local existing = injuredEffects[target]
	if existing ~= nil and existing[1] ~= nil and existing[1].Parent == root then
		return
	end
	clearInjuredTrail(target)

	local topAtt = Instance.new("Attachment")
	topAtt.Name = "GlitchTrailTop"
	topAtt.Position = Vector3.new(0, 1.2, 0)
	topAtt.Parent = root

	local botAtt = Instance.new("Attachment")
	botAtt.Name = "GlitchTrailBot"
	botAtt.Position = Vector3.new(0, -1.6, 0)
	botAtt.Parent = root

	local trail = Instance.new("Trail")
	trail.Name = "InjuredGlitchTrail"
	trail.Attachment0 = topAtt
	trail.Attachment1 = botAtt
	trail.Lifetime = 1.6
	trail.MinLength = 0.2
	trail.LightEmission = 0.2
	trail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(160, 15, 35)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 10, 25)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 14)),
	})
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.Parent = root

	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "InjuredGlitchSparks"
	emitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 20, 45)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 12, 24)),
	})
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.55),
		NumberSequenceKeypoint.new(1, 0.1),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(0.6, 1.2)
	emitter.Rate = 14
	emitter.Speed = NumberRange.new(0.5, 2.5)
	emitter.SpreadAngle = Vector2.new(35, 35)
	emitter.Parent = root

	injuredEffects[target] = { topAtt, botAtt, trail, emitter }
end

local function watchPlayerForTrails(target: Player)
	target.AttributeChanged:Connect(function(name: string)
		if name == "HealthState" or name == "InMatch" then
			syncInjuredTrail(target)
		end
	end)
	target.CharacterAdded:Connect(function(character: Model)
		character:WaitForChild("HumanoidRootPart", 5)
		syncInjuredTrail(target)
	end)
	syncInjuredTrail(target)
end

--------------------------------------------------------------------------------
-- Terror Radius & AmbientNoiseHints
--------------------------------------------------------------------------------

local function findActiveKiller(): (Player?, BasePart?)
	for _, other in Players:GetPlayers() do
		if other ~= player and other:GetAttribute("InMatch") == true and other:GetAttribute("MatchRole") == "Killer" then
			local character = other.Character
			local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
			if root ~= nil and root:IsA("BasePart") then
				return other, root
			end
		end
	end
	return nil, nil
end

local function updateTerrorAndAmbient()
	local sound = heartbeatSound
	local frame = vignetteFrame
	local stroke = vignetteStroke
	if sound == nil or frame == nil or stroke == nil then
		return
	end

	local inMatch = player:GetAttribute("InMatch") == true
	local isSurvivor = player:GetAttribute("MatchRole") == "Survivor"
	local state = player:GetAttribute("HealthState")
	local alive = state ~= "Eliminated" and state ~= "Escaped"
	local myChar = player.Character
	local myRoot = if myChar then myChar:FindFirstChild("HumanoidRootPart") else nil

	if not inMatch or not isSurvivor or not alive or myRoot == nil or not myRoot:IsA("BasePart") then
		sound.Volume = 0
		frame.Visible = false
		inChase = false
		updateAdaptiveMusic()
		return
	end

	local killer, killerRoot = findActiveKiller()
	if killer == nil or killerRoot == nil then
		sound.Volume = 0
		frame.Visible = false
		inChase = false
		updateAdaptiveMusic()
		return
	end

	local stealthed = killer:GetAttribute("KillerStealth") == true
	local distance = (killerRoot.Position - myRoot.Position).Magnitude
	local radiusMult = workspace:GetAttribute("MatchEvent_TerrorRadiusMultiplier")
	local mult = if type(radiusMult) == "number" and radiusMult > 0 then radiusMult else 1
	local radius = AudioConfig.BaseTerrorRadius * mult

	if stealthed or distance >= radius then
		sound.Volume = 0
		frame.Visible = false
		inChase = false
	else
		local closeness = math.clamp(1 - (distance / radius), 0, 1)
		inChase = closeness >= 0.35
		sound.Volume = (0.08 + closeness * 0.62) * terrorScale()
		sound.PlaybackSpeed = 0.85 + closeness * 0.65
		if not sound.IsPlaying and sound.Volume > 0.005 then
			sound:Play()
		end
		frame.Visible = true
		local reduceGlitch = SettingsController.GetBool("ReduceGlitch", false)
		local pulse = if reduceGlitch then 0.5 else (0.5 + 0.5 * math.sin(os.clock() * (4 + closeness * 7)))
		stroke.Transparency = math.clamp(0.95 - closeness * (if reduceGlitch then 0.4 else 0.65) * (0.6 + 0.4 * pulse), 0.15, 0.96)
		stroke.Thickness = 6 + closeness * (if reduceGlitch then 14 else 24)
	end

	updateAdaptiveMusic()

	-- AmbientNoiseHints from HandicapManager (spatial glitch whisper near Killer)
	local now = os.clock()
	if not stealthed and now - lastAmbientRollAt >= AudioConfig.AmbientNoiseIntervalSeconds then
		lastAmbientRollAt = now
		local chance = workspace:GetAttribute("AmbientNoiseHints")
		if
			type(chance) == "number"
			and distance <= AudioConfig.AmbientNoiseRange
			and distance > 18
			and math.random() <= chance
		then
			play3D(SOUNDS.GlitchStatic, killerRoot.Position, 0.35, 0.9 + math.random() * 0.3, AudioConfig.AmbientNoiseRange)
			spawnBurst(killerRoot.Position, Color3.fromRGB(190, 20, 50), 8, 6, 0.45)
		end
	end
end

--------------------------------------------------------------------------------
-- GameVFX dispatch
--------------------------------------------------------------------------------

local function handleVFX(effectType: string, position: Vector3, extra: any)
	local data = if type(extra) == "table" then extra :: { [string]: any } else nil
	if effectType == "RingPickup" then
		play3D(SOUNDS.RingPickup, position, 0.45, 1.15, 50)
		spawnBurst(position, Color3.fromRGB(255, 215, 45), 10, 9, 0.4)
	elseif effectType == "RingHit" then
		play3D(SOUNDS.Impact, position, 0.6, 1.25, 80)
		spawnBurst(position, Color3.fromRGB(255, 200, 40), 22, 18, 0.6)
	elseif effectType == "Down" then
		play3D(SOUNDS.Impact, position, 0.75, 0.85, 95)
		spawnShockwave(position, Color3.fromRGB(235, 45, 55), 8, 0.3)
		spawnBurst(position, Color3.fromRGB(235, 35, 50), 20, 14, 0.6)
	elseif effectType == "Cocoon" then
		play3D(SOUNDS.ElectricBlast, position, 0.65, 0.75, 100)
		spawnShockwave(position, Color3.fromRGB(150, 45, 225), 10, 0.4)
	elseif effectType == "CocoonRescue" then
		play3D(SOUNDS.RingPickup, position, 0.6, 1.35, 85)
		spawnBurst(position, Color3.fromRGB(80, 225, 255), 24, 16, 0.65)
	elseif effectType == "KillerSwing" then
		play3D(SOUNDS.Swing, position, 0.45, 0.95, 45)
	elseif effectType == "AltarKick" then
		play3D(SOUNDS.Impact, position, 0.6, 0.9, 80)
		spawnShockwave(position, Color3.fromRGB(230, 50, 50), 9, 0.3)
	elseif effectType == "AltarCompleted" then
		play2D(SOUNDS.RingPickup, 0.55, 0.85)
	elseif effectType == "SuperTransform" then
		play2D(SOUNDS.ElectricBlast, 0.75, 1.05)
		spawnPillar(position, Color3.fromRGB(255, 220, 60), 60, 1.0)
		spawnShockwave(position, Color3.fromRGB(255, 230, 80), 22, 0.55)
	elseif effectType == "SuperHit" then
		play3D(SOUNDS.Impact, position, 0.75, 1.1, 100)
		spawnShockwave(position, Color3.fromRGB(255, 210, 60), 10, 0.25)
		spawnBurst(position, Color3.fromRGB(255, 235, 100), 20, 20, 0.5)
	elseif effectType == "ChaosBurst" then
		local r = if data and type(data.Radius) == "number" then data.Radius else 16
		play3D(SOUNDS.ElectricBlast, position, 0.7, 1.15, 100)
		spawnShockwave(position, Color3.fromRGB(255, 215, 65), r, 0.35)
	elseif effectType == "AuraDash" then
		play3D(SOUNDS.Swing, position, 0.6, 1.4, 70)
		spawnBurst(position, Color3.fromRGB(255, 230, 90), 14, 14, 0.35)
	elseif effectType == "StunnerBash" then
		local r = if data and type(data.Radius) == "number" then data.Radius else 11
		play3D(SOUNDS.ElectricBlast, position, 0.65, 1.25, 85)
		spawnShockwave(position, Color3.fromRGB(255, 140, 45), r, 0.3)
	elseif effectType == "TelekineticWave" then
		play3D(SOUNDS.ElectricBlast, position, 0.6, 1.45, 85)
		spawnShockwave(position, Color3.fromRGB(100, 245, 235), 14, 0.35)
		spawnBurst(position, Color3.fromRGB(100, 245, 235), 18, 18, 0.45)
	elseif effectType == "KillerStunned" then
		play3D(SOUNDS.Impact, position, 0.65, 1.1, 85)
		spawnBurst(position, Color3.fromRGB(255, 220, 60), 16, 14, 0.5)
	elseif effectType == "KillerSurge" then
		local c = if data and typeof(data.Color) == "Color3" then data.Color else Color3.fromRGB(230, 35, 55)
		play3D(SOUNDS.Swing, position, 0.65, 0.75, 85)
		spawnBurst(position, c, 18, 16, 0.45)
	elseif effectType == "StealthSmoke" then
		play3D(SOUNDS.GlitchStatic, position, 0.45, 0.85, 70)
		spawnBurst(position, Color3.fromRGB(40, 20, 55), 22, 10, 0.7)
	elseif effectType == "VoidShockwave" then
		local r = if data and type(data.Radius) == "number" then data.Radius else 24
		play3D(SOUNDS.ElectricBlast, position, 0.75, 0.65, 110)
		spawnShockwave(position, Color3.fromRGB(155, 35, 210), r, 0.45)
	elseif effectType == "JuggernautShell" then
		play3D(SOUNDS.Impact, position, 0.6, 0.65, 80)
		spawnShockwave(position, Color3.fromRGB(190, 50, 255), 10, 0.35)
	elseif effectType == "SnarePlaced" then
		play3D(SOUNDS.Click, position, 0.45, 0.8, 50)
		spawnBurst(position, Color3.fromRGB(240, 105, 30), 10, 8, 0.4)
	elseif effectType == "SnareTriggered" then
		play3D(SOUNDS.GlitchStatic, position, 0.7, 1.2, 90)
		spawnShockwave(position, Color3.fromRGB(245, 95, 25), 8, 0.3)
	end
end

--------------------------------------------------------------------------------
-- Lifecycle
--------------------------------------------------------------------------------

function AudioVFXController.Start()
	if started then
		return
	end
	started = true

	-- Heartbeat sound for Terror Radius
	local hb = Instance.new("Sound")
	hb.Name = "TerrorHeartbeat"
	hb.SoundId = SOUNDS.Heartbeat
	hb.Looped = true
	hb.Volume = 0
	hb.Parent = SoundService
	heartbeatSound = hb

	-- Dual adaptive soundtrack channels (ready for user tracks in GameConfigs.Audio.Music)
	local chA = Instance.new("Sound")
	chA.Name = "MusicChannelA"
	chA.Looped = true
	chA.Volume = 0
	chA.Parent = SoundService
	musicChannelA = chA

	local chB = Instance.new("Sound")
	chB.Name = "MusicChannelB"
	chB.Looped = true
	chB.Volume = 0
	chB.Parent = SoundService
	musicChannelB = chB

	-- Crimson edge vignette for Terror Radius
	local gui = UI.screen("AtmosphereGui", 2)
	local frame = UI.apply(Instance.new("Frame"), {
		Name = "TerrorVignette",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Active = false,
		Parent = gui,
	})
	local stroke = UI.apply(Instance.new("UIStroke"), {
		Color = Color3.fromRGB(205, 15, 30),
		Thickness = 10,
		Transparency = 0.85,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = frame,
	})
	vignetteFrame = frame
	vignetteStroke = stroke

	-- Injured glitch trails for current and future players
	for _, other in Players:GetPlayers() do
		watchPlayerForTrails(other)
	end
	Players.PlayerAdded:Connect(watchPlayerForTrails)
	Players.PlayerRemoving:Connect(clearInjuredTrail)

	-- Gameplay SFX/VFX hooks
	Remotes.Events.GameVFX.OnClientEvent:Connect(function(effectType: unknown, position: unknown, extra: unknown)
		if type(effectType) == "string" and typeof(position) == "Vector3" then
			handleVFX(effectType, position, extra)
		end
	end)

	Remotes.Events.QTEPrompt.OnClientEvent:Connect(function()
		play2D(SOUNDS.Ping, 0.5, 1.25)
	end)

	Remotes.Events.QTEOutcome.OnClientEvent:Connect(function(_id: unknown, result: unknown)
		if result == "Great" then
			play2D(SOUNDS.RingPickup, 0.55, 1.45)
		elseif result == "Good" then
			play2D(SOUNDS.Click, 0.4, 1.15)
		else
			play2D(SOUNDS.GlitchStatic, 0.65, 1.1)
		end
	end)

	Remotes.Events.LoudNoise.OnClientEvent:Connect(function(position: unknown)
		if typeof(position) == "Vector3" then
			play3D(SOUNDS.GlitchStatic, position, 0.65, 1.0, 250)
			spawnShockwave(position, Color3.fromRGB(235, 40, 50), 12, 0.45)
		end
	end)

	Remotes.Events.MatchStateChanged.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) == "table" then
			local data = payload :: { [string]: any }
			matchMusicPhase = tostring(data.State or "None")
			matchMusicScenario = tostring(data.Scenario or "")
		end
	end)

	Remotes.Events.MatchResults.OnClientEvent:Connect(function(results: unknown)
		if type(results) == "table" then
			local outcome = (results :: { [string]: any }).Outcome
			resultMusicTrack = if outcome == "Win" then "Victory" else "Defeat"
			resultMusicUntil = os.clock() + 10
		end
	end)

	RunService.Heartbeat:Connect(updateTerrorAndAmbient)
end

return AudioVFXController
