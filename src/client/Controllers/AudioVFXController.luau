--!strict
--[[
	AudioVFXController (client)
	Full audio mixing, spatial atmosphere, surface footsteps & cinematic VFX for CHOSEN.EXE:
	  - SoundGroup Bus Hierarchy (SoundService):
	      Master (with gentle CompressorSoundEffect limiter)
	        ├── Music ── MusicDuck (auto-ducks on heavy impacts, Super)
	        │              ├── MusicBed (menu / lobby / match / Super tracks, A/B crossfader;
	        │              │            fades out under the terror music)
	        │              └── MusicTerror (TerrorMusic: synced Lurk / Chase / Lost loops + stingers)
	        ├── SFX
	        ├── Ambience (altitude/speed-reactive StormWind, DistantThunder, Shrine Hums)
	        ├── Terror (Heartbeat: louder, faster and less muffled as the Killer nears)
	        └── UI (QTE / clicks)
	  - Perceptual quadratic volume taper (slider^2, exact 0 at 0%).
	  - Custom CHOSEN.EXE SFX pack (from uploaded Genesis archive + synthesized atmospheric/surface SFX).
	  - Material-aware varied footsteps (Stone / Wooden Bridges / Damp Grass) with pitch/volume jitter
	    and deep heavy Killer stomps; replaces Roblox's monotonous default Running loop.
	  - High-speed VFX: radial Speed Lines (> 32 studs/s), dynamic Speed Trail, Boost/Spring/Loop rings,
	    foot dust puffs, drifting mist/ash motes around camera, and WCAG-safe rare distant lightning + thunder.
	  - Soft radial horror & pulsing crimson Terror vignette + smooth ColorCorrection dread shift.
	  - Multi-layer energy shockwaves (dual rings + flash light + sparks) on combat & Super events.
]]

local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)
local SettingsController = require(script.Parent.SettingsController)
local MovementController = require(script.Parent.MovementController)
local CameraFeelController = require(script.Parent.CameraFeelController)
local WorldMoodController = require(script.Parent.WorldMoodController)
local WorldMoods = require(ReplicatedStorage.Shared.Configs.WorldMoods)
local TerrorMusic = require(script.Parent.TerrorMusic)

local player = Players.LocalPlayer
local AudioConfig = GameConfigs.Audio

-- Approved VFX screen overlays
local RADIAL_VIGNETTE_IMAGE = "rbxassetid://84294205992304"
local SPEED_LINES_IMAGE = "rbxassetid://135368271958656"

-- Custom CHOSEN.EXE SFX pack (HD Xbox 360 ear-verified + Genesis iconic chimes + synthesized storm/shrine)
local SOUNDS = {
	-- Ear-verified HD traversal, footsteps & dark combat SFX
	BoostPad = "rbxassetid://119289045933673", -- CHOSEN_SFX_HD_Boost
	HomingDash = "rbxassetid://106610825965662", -- CHOSEN_SFX_HD_HomingDash
	Jump = "rbxassetid://124501484681581", -- CHOSEN_SFX_HD_Jump
	Vault = "rbxassetid://119878441979835", -- CHOSEN_SFX_HD_Vault
	LoopRush = "rbxassetid://98733426931725", -- CHOSEN_SFX_HD_LoopWind
	HardLand = "rbxassetid://79892526761013", -- CHOSEN_SFX_HD_HardLand
	FootstepStone = "rbxassetid://126520204177143", -- CHOSEN_SFX_HD_StepStone
	FootstepWood = "rbxassetid://79954465794907", -- CHOSEN_SFX_HD_StepWood
	FootstepGrass = "rbxassetid://80658801510723", -- CHOSEN_SFX_HD_StepGrass
	KillerSwing = "rbxassetid://119768859185645", -- CHOSEN_SFX_HD_KillerSwing
	KillerSmash = "rbxassetid://72538241977831", -- CHOSEN_SFX_HD_KillerSmash
	Shockwave = "rbxassetid://125220192356643", -- CHOSEN_SFX_HD_Shockwave
	KillerSurge = "rbxassetid://114015681882670", -- CHOSEN_SFX_HD_KillerSurge
	KillerStepStone = "rbxassetid://88800559268175", -- CHOSEN_SFX_HD_KillerStepStone
	KillerStepWood = "rbxassetid://113583145312650", -- CHOSEN_SFX_HD_KillerStepWood
	-- Iconic Genesis chimes, spring & Super transformation + storm synthesis
	Spring = "rbxassetid://137444066561013",
	RingPickup = "rbxassetid://71438089326884",
	RingScatter = "rbxassetid://85140085310070",
	SuperTransform = "rbxassetid://135900887102076",
	AltarComplete = "rbxassetid://117614987860006",
	StormWind = "rbxassetid://90036473827436",
	DistantThunder = "rbxassetid://97697617259404",
	-- Verified existing Roblox sounds
	Heartbeat = "rbxassetid://9043365842", -- APMOfficial HEARTBEAT 02 96BPM
	GlitchStatic = "rbxassetid://6896112317", -- static and glitching
	ElectricBlast = "rbxassetid://98888687839316", -- electric_blast
	Ping = "rbxasset://sounds/electronicpingshort.wav",
	Click = "rbxasset://sounds/switch.wav",
}

local AudioVFXController = {}

local started = false

-- SoundGroup bus hierarchy
local busMaster: SoundGroup? = nil
local busMusic: SoundGroup? = nil
local busMusicDuck: SoundGroup? = nil
local busMusicBed: SoundGroup? = nil
local busMusicTerror: SoundGroup? = nil
local busSFX: SoundGroup? = nil
local busAmbience: SoundGroup? = nil
local busTerror: SoundGroup? = nil
local busUI: SoundGroup? = nil

-- Music ducking state
local duckTarget = 1.0
local duckHoldUntil = 0
local currentDuckVolume = 1.0

-- Looping ambience & terror sounds
local heartbeatSound: Sound? = nil
local heartbeatEQ: EqualizerSoundEffect? = nil
local stormWindSound: Sound? = nil

-- Screen-space overlays (soft radial vignette + speed lines)
local vignetteImage: ImageLabel? = nil
local speedLinesImage: ImageLabel? = nil
local speedLinesAlpha = 0

-- Atmospheric world weather (light mist/ash motes + rare distant lightning — no rain!)
local stormMotesPart: Part? = nil
local stormMotesEmitter: ParticleEmitter? = nil
local nextLightningAt = 0
local lightningPulse = 0
local motesCorruption = -1 -- corruption the mote colour was last set for
local baseLightingBrightness = Lighting.Brightness

-- ColorCorrection dread tint baseline
local stormGrade: ColorCorrectionEffect? = nil
local baseGradeContrast = 0.08
local baseGradeSaturation = -0.35
local baseGradeTint = Color3.fromRGB(224, 232, 245)

-- Footsteps & local speed trail state
local lastFootPos: Vector3? = nil
local strideAccum = 0
local lastFootPitch = 1
local speedTrailObj: Trail? = nil
local speedTrailChar: Model? = nil

-- Terror & injured effects
local lastAmbientRollAt = 0
local currentTerrorCloseness = 0
local injuredEffects: { [Player]: { Instance } } = {}

-- Adaptive Music Crossfader
local CROSSFADE_SECONDS = 0.85
local musicChannelA: Sound? = nil
local musicChannelB: Sound? = nil
local activeMusicSlot = "A"
local channelTweens: { [Sound]: Tween } = {}
local channelTokens: { [Sound]: number } = {}
local currentMusicId = ""
local currentMusicLooped = true
local currentBaseVolume = 0.55
local matchMusicPhase = "None"
local matchMusicScenario = ""
local matchSuperActive = false
local matchSuperStyleId = ""
local matchSuperHeroId = ""
local matchSuperRarity = ""
local resultMusicTrack: string? = nil
local resultMusicUntil = 0
local warnedMissingMythicTheme: { [string]: boolean } = {}

--------------------------------------------------------------------------------
-- Audio bus & mixing helpers
--------------------------------------------------------------------------------

local function perceptualGain(slider: number): number
	local clamped = math.clamp(slider, 0, 1)
	if clamped <= 0.001 then
		return 0
	end
	return clamped * clamped
end

local function expAlpha(rate: number, dt: number): number
	return 1 - math.exp(-rate * math.clamp(dt, 0, 0.1))
end

local function ensureSoundGroup(name: string, parent: Instance): SoundGroup
	local existing = parent:FindFirstChild(name)
	if existing ~= nil and existing:IsA("SoundGroup") then
		return existing
	end
	local g = Instance.new("SoundGroup")
	g.Name = name
	g.Volume = 1
	g.Parent = parent
	return g
end

local function setupAudioBuses()
	local master = ensureSoundGroup("Master", SoundService)
	if master:FindFirstChild("MasterLimiter") == nil then
		local comp = Instance.new("CompressorSoundEffect")
		comp.Name = "MasterLimiter"
		comp.Threshold = -6
		comp.Ratio = 4.5
		comp.Attack = 0.01
		comp.Release = 0.16
		comp.GainMakeup = 0
		comp.Parent = master
	end

	busMaster = master
	busMusic = ensureSoundGroup("Music", master)
	busMusicDuck = ensureSoundGroup("MusicDuck", busMusic :: SoundGroup)
	busMusicBed = ensureSoundGroup("MusicBed", busMusicDuck :: SoundGroup)
	busMusicTerror = ensureSoundGroup("MusicTerror", busMusicDuck :: SoundGroup)
	busSFX = ensureSoundGroup("SFX", master)
	busAmbience = ensureSoundGroup("Ambience", master)
	busTerror = ensureSoundGroup("Terror", master)
	busUI = ensureSoundGroup("UI", master)
end

local function syncBusVolumes()
	local mGain = perceptualGain(SettingsController.GetNumber("MusicVolume", 0.7))
	local sGain = perceptualGain(SettingsController.GetNumber("SFXVolume", 0.85))
	local tGain = perceptualGain(SettingsController.GetNumber("TerrorVolume", 0.85))

	if busMusic ~= nil then
		busMusic.Volume = mGain
	end
	if busSFX ~= nil then
		busSFX.Volume = sGain
	end
	if busAmbience ~= nil then
		busAmbience.Volume = sGain * 0.85
	end
	if busUI ~= nil then
		busUI.Volume = sGain
	end
	if busTerror ~= nil then
		busTerror.Volume = tGain
	end
end

local function triggerMusicDuck(depth: number, holdSeconds: number)
	local target = math.clamp(1 - depth, 0.28, 1.0)
	if target < duckTarget or os.clock() >= duckHoldUntil then
		duckTarget = math.min(duckTarget, target)
	end
	duckHoldUntil = math.max(duckHoldUntil, os.clock() + holdSeconds)
end

local function updateMusicDuck(dt: number)
	local duck = busMusicDuck
	if duck == nil then
		return
	end
	local clock = os.clock()
	if clock >= duckHoldUntil then
		duckTarget = 1.0
	end
	-- (Terror Radius no longer ducks here: TerrorMusic fades the MusicBed out itself.)
	local rate = if duckTarget < currentDuckVolume then 18 else 2.8
	currentDuckVolume += (duckTarget - currentDuckVolume) * expAlpha(rate, dt)
	duck.Volume = currentDuckVolume
end

local function play2D(soundId: string, volume: number, speed: number?, bus: SoundGroup?)
	local targetBus = bus or busSFX
	if volume <= 0.005 then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = volume
	sound.PlaybackSpeed = speed or 1
	sound.SoundGroup = targetBus
	sound.Parent = SoundService
	sound:Play()
	Debris:AddItem(sound, 6)
end

local function play3D(soundId: string, position: Vector3, volume: number, speed: number?, maxDist: number?, bus: SoundGroup?)
	local targetBus = bus or busSFX
	if volume <= 0.005 then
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
	sound.Volume = volume
	sound.PlaybackSpeed = speed or 1
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 8
	sound.RollOffMaxDistance = maxDist or 90
	sound.SoundGroup = targetBus
	sound.Parent = anchor
	sound:Play()
	Debris:AddItem(anchor, 5)
end

--------------------------------------------------------------------------------
-- Adaptive Music Crossfader (uses busMusic + busMusicDuck for clean mixing)
--------------------------------------------------------------------------------

local function resetMatchMusicState()
	matchMusicPhase = "None"
	matchMusicScenario = ""
	matchSuperActive = false
	matchSuperStyleId = ""
	matchSuperHeroId = ""
	matchSuperRarity = ""
end

local function resolveSuperMusic(): (string, number)
	local musicTable = AudioConfig.Music :: { [string]: string }
	local mythicThemes = AudioConfig.MythicSuperThemes :: { [string]: string }
	local volumes = AudioConfig.MusicVolumes :: { [string]: number }

	local style = if matchSuperStyleId ~= "" then GameConfigs.Styles[matchSuperStyleId] else nil
	local heroId = if matchSuperHeroId ~= ""
		then matchSuperHeroId
		elseif style ~= nil then style.Hero
		else ""
	local rarity = if matchSuperRarity ~= ""
		then matchSuperRarity
		elseif style ~= nil then style.Rarity
		else ""

	if style ~= nil and type(style.SuperTheme) == "string" and style.SuperTheme ~= "" then
		return style.SuperTheme, volumes.MythicSuper or 0.55
	end

	if rarity == "Mythic" then
		local byStyle = if matchSuperStyleId ~= "" then mythicThemes[matchSuperStyleId] else nil
		if type(byStyle) == "string" and byStyle ~= "" then
			return byStyle, volumes.MythicSuper or 0.55
		end
		local byHero = if heroId ~= "" then mythicThemes[heroId] else nil
		if type(byHero) == "string" and byHero ~= "" then
			return byHero, volumes.MythicSuper or 0.55
		end
		local warnKey = if matchSuperStyleId ~= "" then matchSuperStyleId else heroId
		if warnKey ~= "" and not warnedMissingMythicTheme[warnKey] then
			warnedMissingMythicTheme[warnKey] = true
			warn(
				`[AudioVFXController] Mythic Super theme not set for "{warnKey}" in GameConfigs.Audio.MythicSuperThemes; falling back to SuperDefault`
			)
		end
	end

	if matchMusicScenario == "Duel" and type(musicTable.Duel) == "string" and musicTable.Duel ~= "" then
		return musicTable.Duel, volumes.Duel or 0.54
	end
	if type(musicTable.SuperDefault) == "string" and musicTable.SuperDefault ~= "" then
		return musicTable.SuperDefault, volumes.SuperDefault or 0.50
	end
	if type(musicTable.Showdown) == "string" and musicTable.Showdown ~= "" then
		return musicTable.Showdown, volumes.SuperDefault or 0.50
	end
	return "", volumes.SuperDefault or 0.50
end

local function resolveDesiredMusic(): (string, boolean, number)
	local musicTable = AudioConfig.Music :: { [string]: string }
	local volumes = AudioConfig.MusicVolumes :: { [string]: number }

	if resultMusicTrack ~= nil and os.clock() < resultMusicUntil then
		local resultId = musicTable[resultMusicTrack] or ""
		if resultId ~= "" then
			return resultId, false, volumes.Result or 0.55
		end
	end
	if player:GetAttribute("InMainMenu") == true then
		local id = if (musicTable.Menu or "") ~= "" then musicTable.Menu else (musicTable.Lobby or "")
		return id, true, volumes.Menu or 0.55
	end
	if player:GetAttribute("InMatch") ~= true then
		local id = if (musicTable.Lobby or "") ~= "" then musicTable.Lobby else (musicTable.Menu or "")
		return id, true, volumes.Lobby or 0.55
	end
	if matchMusicPhase == "Showdown" and matchSuperActive then
		local superId, superVol = resolveSuperMusic()
		if superId ~= "" then
			return superId, true, superVol
		end
	end
	-- Chase music is not a bed track: TerrorMusic layers it on top and fades this bed out.
	return musicTable.MatchAmbient or "", true, volumes.MatchAmbient or 0.48
end

local function tweenChannelVolume(channel: Sound, targetVolume: number, duration: number, stopWhenSilent: boolean)
	local prevTween = channelTweens[channel]
	if prevTween ~= nil then
		prevTween:Cancel()
		channelTweens[channel] = nil
	end

	local token = (channelTokens[channel] or 0) + 1
	channelTokens[channel] = token

	if duration <= 0 then
		channel.Volume = targetVolume
		if stopWhenSilent and targetVolume <= 0.005 then
			channel:Stop()
		end
		return
	end

	local direction = if stopWhenSilent then Enum.EasingDirection.Out else Enum.EasingDirection.In
	local tween = TweenService:Create(channel, TweenInfo.new(duration, Enum.EasingStyle.Sine, direction), {
		Volume = targetVolume,
	})
	channelTweens[channel] = tween
	tween.Completed:Connect(function(playbackState: Enum.PlaybackState)
		if channelTokens[channel] ~= token then
			return
		end
		if channelTweens[channel] == tween then
			channelTweens[channel] = nil
		end
		if stopWhenSilent and playbackState == Enum.PlaybackState.Completed and channel.Volume <= 0.01 then
			channel:Stop()
		end
	end)
	tween:Play()
end

local function updateAdaptiveMusic()
	local chA = musicChannelA
	local chB = musicChannelB
	if chA == nil or chB == nil then
		return
	end

	local desiredId, desiredLooped, baseVolume = resolveDesiredMusic()
	local currentChannel = if activeMusicSlot == "A" then chA else chB

	if desiredId ~= currentMusicId or desiredLooped ~= currentMusicLooped then
		currentMusicId = desiredId
		currentMusicLooped = desiredLooped
		currentBaseVolume = baseVolume

		local outgoing = currentChannel
		local incoming = if activeMusicSlot == "A" then chB else chA
		activeMusicSlot = if activeMusicSlot == "A" then "B" else "A"

		tweenChannelVolume(outgoing, 0, CROSSFADE_SECONDS, true)

		if desiredId ~= "" then
			local prevIn = channelTweens[incoming]
			if prevIn ~= nil then
				prevIn:Cancel()
				channelTweens[incoming] = nil
			end
			channelTokens[incoming] = (channelTokens[incoming] or 0) + 1
			incoming:Stop()
			incoming.SoundId = desiredId
			incoming.Looped = desiredLooped
			incoming.TimePosition = 0
			incoming.Volume = 0
			incoming:Play()
			tweenChannelVolume(incoming, baseVolume, CROSSFADE_SECONDS, false)
		else
			tweenChannelVolume(incoming, 0, 0, true)
		end
	elseif math.abs(baseVolume - currentBaseVolume) > 0.001 then
		currentBaseVolume = baseVolume
		if currentMusicId ~= "" and currentChannel.IsPlaying then
			tweenChannelVolume(currentChannel, baseVolume, 0.25, false)
		end
	end
end

--------------------------------------------------------------------------------
-- Multi-layer VFX helpers (rings, sparks, foot dust, pillars)
--------------------------------------------------------------------------------

local function getClientVFXFolder(): Folder
	local existing = workspace:FindFirstChild("ClientVFX")
	if existing ~= nil and existing:IsA("Folder") then
		return existing
	end
	local f = Instance.new("Folder")
	f.Name = "ClientVFX"
	f.Parent = workspace
	return f
end

local function spawnRing(cframe: CFrame, color: Color3, maxRadius: number, duration: number, thickness: number?)
	if SettingsController.GetBool("LowVFX", false) then
		return
	end
	local thick = (thickness or 0.42) * 2.4
	local holder = Instance.new("Part")
	holder.Name = "EnergyRingVFX"
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.CanTouch = false
	holder.CastShadow = false
	holder.Transparency = 1
	holder.Size = Vector3.one * 0.2
	holder.CFrame = cframe
	holder.Parent = getClientVFXFolder()

	-- Two opposite Attachments (+X axis oriented along +Z via -90° Y) + two cubic Bezier Beams (k = 4/3) = hollow glowing circle!
	local rotZ = CFrame.Angles(0, -math.pi * 0.5, 0)
	local att0 = Instance.new("Attachment")
	att0.CFrame = CFrame.new(-1, 0, 0) * rotZ
	att0.Parent = holder

	local att1 = Instance.new("Attachment")
	att1.CFrame = CFrame.new(1, 0, 0) * rotZ
	att1.Parent = holder

	local function makeHalfBeam(sign: number): Beam
		local b = Instance.new("Beam")
		b.Attachment0 = att0
		b.Attachment1 = att1
		b.Color = ColorSequence.new(color)
		b.LightEmission = 1
		b.LightInfluence = 0
		b.FaceCamera = true
		b.Segments = 24
		b.Width0 = thick
		b.Width1 = thick
		b.CurveSize0 = 1.3333 * sign
		b.CurveSize1 = -1.3333 * sign
		b.Transparency = NumberSequence.new(0.1)
		b.Parent = holder
		return b
	end

	local beamA = makeHalfBeam(1)
	local beamB = makeHalfBeam(-1)

	local startedAt = os.clock()
	local conn: RBXScriptConnection? = nil
	conn = RunService.RenderStepped:Connect(function()
		local alpha = math.clamp((os.clock() - startedAt) / duration, 0, 1)
		local eased = 1 - (1 - alpha) ^ 3
		local radius = 1.1 + eased * maxRadius
		att0.CFrame = CFrame.new(-radius, 0, 0) * rotZ
		att1.CFrame = CFrame.new(radius, 0, 0) * rotZ
		local curve = radius * 1.3333
		local w = math.max(0.08, thick * (1 - alpha * 0.72))
		local tr = NumberSequence.new(0.1 + alpha * 0.9)

		beamA.CurveSize0 = curve
		beamA.CurveSize1 = -curve
		beamA.Width0 = w
		beamA.Width1 = w
		beamA.Transparency = tr

		beamB.CurveSize0 = -curve
		beamB.CurveSize1 = curve
		beamB.Width0 = w
		beamB.Width1 = w
		beamB.Transparency = tr

		if alpha >= 1 or holder.Parent == nil then
			if holder.Parent ~= nil then
				holder:Destroy()
			end
			if conn ~= nil then
				conn:Disconnect()
			end
		end
	end)
end

-- Multi-layer shockwave: flat expanding wave + tilted bright inner core + brief PointLight flash
local function spawnShockwave(position: Vector3, color: Color3, maxRadius: number, duration: number)
	if SettingsController.GetBool("LowVFX", false) then
		return
	end
	spawnRing(CFrame.new(position), color, maxRadius, duration, 0.48)
	local coreColor = color:Lerp(Color3.new(1, 1, 1), 0.45)
	spawnRing(
		CFrame.new(position) * CFrame.Angles(math.rad(28), math.random() * math.pi * 2, math.rad(-18)),
		coreColor,
		maxRadius * 0.72,
		duration * 0.78,
		0.32
	)

	if not SettingsController.GetBool("ReduceGlitch", false) then
		local flashAnchor = Instance.new("Part")
		flashAnchor.Name = "ShockFlash"
		flashAnchor.Anchored = true
		flashAnchor.CanCollide = false
		flashAnchor.CanQuery = false
		flashAnchor.CanTouch = false
		flashAnchor.Transparency = 1
		flashAnchor.Size = Vector3.one * 0.2
		flashAnchor.Position = position
		flashAnchor.Parent = workspace.CurrentCamera

		local light = Instance.new("PointLight")
		light.Color = color
		light.Brightness = 4.0
		light.Range = math.clamp(maxRadius * 1.8, 12, 48)
		light.Parent = flashAnchor

		TweenService:Create(light, TweenInfo.new(math.min(0.24, duration * 0.7), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Brightness = 0,
		}):Play()
		Debris:AddItem(flashAnchor, 0.35)
	end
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
	emitter.LightEmission = 0.95
	emitter.Speed = NumberRange.new((speed or 12) * 0.55, speed or 12)
	emitter.Lifetime = NumberRange.new((lifetime or 0.5) * 0.65, lifetime or 0.5)
	emitter.Drag = 3.5
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.75),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Rate = 0
	emitter.Parent = anchor
	emitter:Emit(count)
	Debris:AddItem(anchor, (lifetime or 0.5) + 0.5)
end

local function spawnFootDust(position: Vector3, count: number, spreadSpeed: number, tint: Color3?)
	if SettingsController.GetBool("LowVFX", false) then
		return
	end
	local anchor = Instance.new("Part")
	anchor.Name = "DustPuffVFX"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 0.4
	anchor.Position = position
	anchor.Parent = workspace.CurrentCamera

	local col = tint or Color3.fromRGB(145, 150, 160)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(col, Color3.fromRGB(70, 74, 82))
	emitter.LightEmission = 0.05
	emitter.Speed = NumberRange.new(spreadSpeed * 0.45, spreadSpeed)
	emitter.Lifetime = NumberRange.new(0.28, 0.55)
	emitter.Drag = 4.5
	emitter.Acceleration = Vector3.new(0, 2.5, 0)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.55),
		NumberSequenceKeypoint.new(0.6, 1.35),
		NumberSequenceKeypoint.new(1, 1.9),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.42),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.SpreadAngle = Vector2.new(75, 75)
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Rate = 0
	emitter.Parent = anchor
	emitter:Emit(count)
	Debris:AddItem(anchor, 0.8)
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
	part.Transparency = 0.18
	part.Size = Vector3.new(height, 6.5, 6.5)
	part.CFrame = CFrame.new(position + Vector3.new(0, height * 0.5 - 3, 0)) * CFrame.Angles(0, 0, math.rad(90))
	part.Parent = workspace.CurrentCamera

	local startedAt = os.clock()
	local conn: RBXScriptConnection? = nil
	conn = RunService.RenderStepped:Connect(function()
		local alpha = math.clamp((os.clock() - startedAt) / duration, 0, 1)
		local width = 6.5 * (1 - alpha * 0.78)
		part.Size = Vector3.new(height, width, width)
		part.Transparency = 0.18 + alpha * 0.82
		if alpha >= 1 or part.Parent == nil then
			if part.Parent ~= nil then
				part:Destroy()
			end
			if conn ~= nil then
				conn:Disconnect()
			end
		end
	end)
end

--------------------------------------------------------------------------------
-- Local Character Speed Trail & Material-Aware Footsteps
--------------------------------------------------------------------------------

local function muteDefaultRunningSound(character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 5)
	if root == nil or not root:IsA("BasePart") then
		return
	end
	local running = root:FindFirstChild("Running")
	if running ~= nil and running:IsA("Sound") then
		running.Volume = 0
	end
	root.ChildAdded:Connect(function(child: Instance)
		if child.Name == "Running" and child:IsA("Sound") then
			child.Volume = 0
		end
	end)
end

local function ensureSpeedTrail(character: Model, root: BasePart): Trail?
	if speedTrailObj ~= nil and speedTrailChar == character and speedTrailObj.Parent == root then
		return speedTrailObj
	end
	speedTrailChar = character
	local topAtt = Instance.new("Attachment")
	topAtt.Name = "SpeedTrailTop"
	topAtt.Position = Vector3.new(0, 1.35, 0)
	topAtt.Parent = root

	local botAtt = Instance.new("Attachment")
	botAtt.Name = "SpeedTrailBot"
	botAtt.Position = Vector3.new(0, -1.35, 0)
	botAtt.Parent = root

	local trail = Instance.new("Trail")
	trail.Name = "ChosenSpeedTrail"
	trail.Attachment0 = topAtt
	trail.Attachment1 = botAtt
	trail.Lifetime = 0.36
	trail.MinLength = 0.15
	trail.LightEmission = 0.85
	trail.FaceCamera = true
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(0.6, 0.65),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.WidthScale = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 0.15),
	})
	trail.Enabled = false
	trail.Parent = root
	speedTrailObj = trail
	return trail
end

local function updateSpeedVisuals(dt: number)
	local lowVFX = SettingsController.GetBool("LowVFX", false)
	local reduceGlitch = SettingsController.GetBool("ReduceGlitch", false)

	local char = player.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local hSpeed = MovementController.GetHorizontalSpeed()
	local isBoosting = MovementController.IsBoosting()
	local isLooping = MovementController.IsLooping()
	local isSuper = player:GetAttribute("IsSuper") == true

	-- 1. Character Speed Trail
	if char ~= nil and root ~= nil and root:IsA("BasePart") then
		local trail = ensureSpeedTrail(char, root)
		if trail ~= nil then
			local wantTrail = not lowVFX and (isBoosting or isLooping or (isSuper and hSpeed > 18))
			trail.Enabled = wantTrail
			if wantTrail then
				if isSuper then
					trail.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 232, 105)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 165, 35)),
					})
					trail.Lifetime = 0.42
				else
					trail.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 95, 55)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(210, 22, 42)),
					})
					trail.Lifetime = 0.34
				end
			end
		end
	end

	-- 2. Screen-Space Radial Speed Lines (> 32 studs/s or Boosting / Looping)
	local sl = speedLinesImage
	if sl == nil then
		return
	end
	local wantRatio = 0
	if not lowVFX and not reduceGlitch and player:GetAttribute("InMainMenu") ~= true then
		if isLooping or isBoosting then
			wantRatio = 0.72
		elseif hSpeed > 32 then
			wantRatio = math.clamp((hSpeed - 32) / 42, 0, 0.75)
		end
	end
	speedLinesAlpha += (wantRatio - speedLinesAlpha) * expAlpha(10, dt)
	if speedLinesAlpha > 0.01 then
		sl.Visible = true
		sl.ImageTransparency = 1 - speedLinesAlpha * 0.62
		sl.ImageColor3 = if isSuper then Color3.fromRGB(255, 225, 110) else Color3.fromRGB(255, 140, 95)
		sl.Rotation = math.sin(os.clock() * 24) * 2.2
	else
		sl.Visible = false
	end
end

local function pickFootstepSound(material: Enum.Material, isKiller: boolean): (string, Color3, number)
	if material == Enum.Material.Wood or material == Enum.Material.WoodPlanks then
		return if isKiller then SOUNDS.KillerStepWood else SOUNDS.FootstepWood, Color3.fromRGB(130, 105, 82), 1.0
	elseif
		material == Enum.Material.Grass
		or material == Enum.Material.LeafyGrass
		or material == Enum.Material.Ground
		or material == Enum.Material.Mud
	then
		if isKiller then
			return SOUNDS.KillerStepStone, Color3.fromRGB(92, 98, 90), 0.84
		end
		return SOUNDS.FootstepGrass, Color3.fromRGB(92, 98, 90), 1.0
	end
	return if isKiller then SOUNDS.KillerStepStone else SOUNDS.FootstepStone, Color3.fromRGB(142, 146, 155), 1.0
end

local function updateFootsteps()
	local char = player.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if hum == nil or root == nil or not root:IsA("BasePart") or hum.Health <= 0 then
		lastFootPos = nil
		return
	end

	local pos = root.Position
	if lastFootPos == nil then
		lastFootPos = pos
		return
	end

	local deltaFlat = Vector3.new(pos.X - lastFootPos.X, 0, pos.Z - lastFootPos.Z).Magnitude
	lastFootPos = pos

	-- Ignore teleports, airborne, loops, vaults, or downed crawling
	if
		deltaFlat > 12
		or hum.FloorMaterial == Enum.Material.Air
		or MovementController.IsLooping()
		or MovementController.IsVaulting()
		or player:GetAttribute("HealthState") == "Cocooned"
	then
		return
	end

	local isKiller = player:GetAttribute("InMatch") == true and player:GetAttribute("MatchRole") == "Killer"
	local strideLen = if isKiller then 5.4 elseif MovementController.IsSprinting() then 4.8 else 4.1
	strideAccum += deltaFlat

	if strideAccum >= strideLen then
		strideAccum %= strideLen
		local soundId, dustTint, matPitch = pickFootstepSound(hum.FloorMaterial, isKiller)

		-- Avoid identical back-to-back pitch ("machine-gun" repetition)
		local jitter = 0.91 + math.random() * 0.18
		if math.abs(jitter - lastFootPitch) < 0.04 then
			jitter = if jitter >= 1 then jitter - 0.07 else jitter + 0.07
		end
		lastFootPitch = jitter

		local basePitch = (if isKiller then 0.92 elseif MovementController.IsSprinting() then 1.06 else 0.98) * matPitch
		local baseVol = if isKiller then 0.62 elseif MovementController.IsSprinting() then 0.42 else 0.30
		local volJitter = 0.88 + math.random() * 0.24
		local footPos = pos - Vector3.new(0, hum.HipHeight + root.Size.Y * 0.5, 0)

		play3D(soundId, footPos, baseVol * volJitter, basePitch * jitter, if isKiller then 75 else 44, busSFX)

		if isKiller then
			spawnFootDust(footPos, 3, 4.5, dustTint)
		elseif MovementController.IsSprinting() or MovementController.IsBoosting() then
			spawnFootDust(footPos, 2, 5.5, dustTint)
		end
	end
end

--------------------------------------------------------------------------------
-- Storm Mist/Ash Motes, Altitude-Reactive Wind & Rare Distant Lightning
--------------------------------------------------------------------------------

local function setupStormAtmosphere()
	-- Brightness and the colour grade follow the world mood (WorldMoodController); dread and
	-- lightning are added on top of that baseline every frame.
	local base = WorldMoodController.GetBase()
	baseLightingBrightness = base.Brightness
	baseGradeContrast = base.GradeContrast
	baseGradeSaturation = base.GradeSaturation
	baseGradeTint = base.GradeTint
	stormGrade = WorldMoodController.GetGrade()

	-- Looping cliff wind routed to Ambience bus
	local wind = Instance.new("Sound")
	wind.Name = "StormCliffWind"
	wind.SoundId = SOUNDS.StormWind
	wind.Looped = true
	wind.Volume = 0
	wind.SoundGroup = busAmbience
	wind.Parent = SoundService
	wind:Play()
	stormWindSound = wind

	-- Camera-local drifting ash & mist motes (NO rain — strictly Reference 1 mist atmosphere!)
	local p = Instance.new("Part")
	p.Name = "StormMotesBubble"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = Vector3.new(64, 28, 64)
	p.Parent = workspace.CurrentCamera

	local pe = Instance.new("ParticleEmitter")
	pe.Name = "MistAshMotes"
	pe.Color = ColorSequence.new(Color3.fromRGB(185, 194, 210), Color3.fromRGB(110, 118, 132))
	pe.LightEmission = 0.08
	pe.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(0.5, 0.24),
		NumberSequenceKeypoint.new(1, 0.06),
	})
	pe.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.56),
		NumberSequenceKeypoint.new(0.75, 0.65),
		NumberSequenceKeypoint.new(1, 1),
	})
	pe.Lifetime = NumberRange.new(3.5, 6.5)
	pe.Speed = NumberRange.new(2.0, 5.5)
	pe.Acceleration = Vector3.new(-3.2, -0.55, 1.4)
	pe.SpreadAngle = Vector2.new(35, 35)
	pe.Rate = 18
	pe.Enabled = false
	pe.Parent = p

	stormMotesPart = p
	stormMotesEmitter = pe
	nextLightningAt = os.clock() + 18 + math.random() * 18
end

local function updateStormAtmosphere(dt: number)
	local camera = workspace.CurrentCamera
	if camera == nil then
		return
	end
	local camPos = camera.CFrame.Position
	local onIsland = camPos.Z > -1400 -- LobbyHub sits at Z = -2100
	local lowVFX = SettingsController.GetBool("LowVFX", false)
	local reduceGlitch = SettingsController.GetBool("ReduceGlitch", false)

	-- Baseline from the world mood (Day .. Corrupted)
	local base = WorldMoodController.GetBase()
	local corruption = WorldMoodController.GetCorruption()
	baseLightingBrightness = base.Brightness
	baseGradeContrast = base.GradeContrast
	baseGradeSaturation = base.GradeSaturation
	baseGradeTint = base.GradeTint
	if stormGrade == nil or stormGrade.Parent == nil then
		stormGrade = WorldMoodController.GetGrade()
	end

	-- 1. Camera-bubble drifting motes: pollen by day, ash as the world corrupts
	if stormMotesEmitter ~= nil and math.abs(corruption - motesCorruption) > 0.04 then
		motesCorruption = corruption
		local mote = base.MoteColor
		stormMotesEmitter.Color = ColorSequence.new(mote, mote:Lerp(Color3.new(0, 0, 0), 0.35))
	end
	if stormMotesPart ~= nil and stormMotesEmitter ~= nil then
		if onIsland and not lowVFX then
			stormMotesPart.CFrame = CFrame.new(camPos + camera.CFrame.LookVector * 14 + Vector3.new(0, 6, 0))
			stormMotesEmitter.Enabled = true
		else
			stormMotesEmitter.Enabled = false
		end
	end

	-- 2. Altitude & speed-reactive storm wind
	local wind = stormWindSound
	if wind ~= nil then
		local targetVol = 0
		local targetPitch = 1.0
		if onIsland then
			local altNorm = math.clamp((camPos.Y - 4) / 44, 0, 1)
			local speedNorm = math.clamp((MovementController.GetHorizontalSpeed() - 22) / 55, 0, 1)
			if player:GetAttribute("InMainMenu") == true then
				targetVol = 0.16
				targetPitch = 0.94
			else
				targetVol = 0.15 + altNorm * 0.28 + speedNorm * 0.24
				targetPitch = 0.92 + altNorm * 0.16 + speedNorm * 0.26
			end
		end
		wind.Volume += (targetVol - wind.Volume) * expAlpha(3.5, dt)
		wind.PlaybackSpeed += (targetPitch - wind.PlaybackSpeed) * expAlpha(4.0, dt)
	end

	-- 3. Rare distant storm lightning (soft WCAG-safe sky swell + delayed distant thunder!)
	local clock = os.clock()
	local stormy = corruption >= WorldMoods.StormFromCorruption
	if onIsland and stormy and not reduceGlitch and not lowVFX and clock >= nextLightningAt then
		nextLightningAt = clock + 28 + math.random() * 24
		lightningPulse = 1.0
		local thunderDelay = 1.4 + math.random() * 1.4
		task.delay(thunderDelay, function()
			if workspace.CurrentCamera ~= nil and workspace.CurrentCamera.CFrame.Position.Z > -1400 then
				play2D(SOUNDS.DistantThunder, 0.42 + math.random() * 0.16, 0.86 + math.random() * 0.22, busAmbience)
				CameraFeelController.AddTrauma(0.14)
			end
		end)
	end

	if lightningPulse > 0.002 then
		lightningPulse = math.max(0, lightningPulse - dt * 2.2)
		Lighting.Brightness = baseLightingBrightness + (lightningPulse * lightningPulse) * 0.58
	elseif math.abs(Lighting.Brightness - baseLightingBrightness) > 0.005 then
		Lighting.Brightness = baseLightingBrightness
	end

	-- 4. Smooth ColorCorrection dread grade under Terror Radius & Injured state
	local cc = stormGrade
	if cc ~= nil and cc.Parent ~= nil then
		local isInjured = player:GetAttribute("InMatch") == true
			and (player:GetAttribute("HealthState") == "Injured" or player:GetAttribute("HealthState") == "Downed")
		local dread = math.clamp(currentTerrorCloseness + (if isInjured then 0.25 else 0), 0, 1)
		local targetContrast = baseGradeContrast + dread * 0.12
		local targetSat = baseGradeSaturation - dread * 0.10
		local targetTint = baseGradeTint:Lerp(Color3.fromRGB(235, 198, 204), dread * 0.45)

		local a = expAlpha(5, dt)
		cc.Contrast += (targetContrast - cc.Contrast) * a
		cc.Saturation += (targetSat - cc.Saturation) * a
		cc.TintColor = cc.TintColor:Lerp(targetTint, a)
	end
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
-- Terror Radius, Soft Radial Vignette & AmbientNoiseHints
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

local function updateTerrorAndAmbient(dt: number)
	local sound = heartbeatSound
	local vig = vignetteImage
	if sound == nil or vig == nil then
		return
	end

	local inMatch = player:GetAttribute("InMatch") == true
	local isSurvivor = player:GetAttribute("MatchRole") == "Survivor"
	local state = player:GetAttribute("HealthState")
	local alive = state ~= "Eliminated" and state ~= "Escaped"
	local myChar = player.Character
	local myRoot = if myChar then myChar:FindFirstChild("HumanoidRootPart") else nil

	local targetCloseness = 0
	local killer: Player? = nil
	local killerRoot: BasePart? = nil
	local stealthed = false
	local distance = math.huge
	local inRadius = false

	if inMatch and isSurvivor and alive and myRoot ~= nil and myRoot:IsA("BasePart") then
		killer, killerRoot = findActiveKiller()
		if killer ~= nil and killerRoot ~= nil then
			stealthed = killer:GetAttribute("KillerStealth") == true
			distance = (killerRoot.Position - myRoot.Position).Magnitude
			local radiusMult = workspace:GetAttribute("MatchEvent_TerrorRadiusMultiplier")
			local mult = if type(radiusMult) == "number" and radiusMult > 0 then radiusMult else 1
			local radius = AudioConfig.BaseTerrorRadius * mult
			if not stealthed and distance < radius then
				inRadius = true
				targetCloseness = math.clamp(1 - (distance / radius), 0, 1)
			end
		end
	end

	currentTerrorCloseness += (targetCloseness - currentTerrorCloseness) * expAlpha(6, dt)
	CameraFeelController.SetTerrorLevel(currentTerrorCloseness)

	-- Heartbeat: louder, faster and less muffled the closer the Killer is (Terror bus)
	local c = currentTerrorCloseness
	if c > 0.01 then
		sound.Volume = 0.1 + c * 0.85
		sound.PlaybackSpeed = 0.82 + c * 0.68
		local eq = heartbeatEQ
		if eq ~= nil then
			eq.HighGain = -20 + 20 * c
			eq.MidGain = -8 + 8 * c
			eq.LowGain = 3 * c
		end
		if not sound.IsPlaying then
			sound:Play()
		end
	else
		sound.Volume = 0
	end

	-- Terror radius / chase music layers; the regular match bed fades out under them
	local resultPlaying = resultMusicTrack ~= nil and os.clock() < resultMusicUntil
	local superThemePlaying = matchMusicPhase == "Showdown" and matchSuperActive
	local bedLevel = TerrorMusic.Update(dt, {
		InMatch = inMatch and isSurvivor,
		Active = inMatch and isSurvivor and alive and not resultPlaying and not superThemePlaying,
		Chaseable = state ~= "Downed" and state ~= "Cocooned",
		Closeness = c,
		InRadius = inRadius,
		KillerRoot = if inRadius then killerRoot else nil,
		MyRoot = if myRoot ~= nil and myRoot:IsA("BasePart") then myRoot else nil,
	})
	local bed = busMusicBed
	if bed ~= nil then
		bed.Volume = bedLevel
	end

	-- Soft radial cinematic vignette (subtle dark horror edge in match -> pulsing crimson in Terror Radius / Injured)
	local inMenu = player:GetAttribute("InMainMenu") == true
	if inMenu then
		vig.Visible = false
	else
		vig.Visible = true
		local reduceGlitch = SettingsController.GetBool("ReduceGlitch", false)
		local pulse = if reduceGlitch then 0.5 else (0.5 + 0.5 * math.sin(os.clock() * (4.2 + currentTerrorCloseness * 7.5)))
		local injuredBoost = if inMatch and (state == "Injured" or state == "Downed") then 0.28 else 0
		local redBlend = math.clamp(currentTerrorCloseness * 1.15 + injuredBoost, 0, 1)

		local baseDark = Color3.fromRGB(6, 7, 12)
		local dreadRed = Color3.fromRGB(178, 14, 28)
		vig.ImageColor3 = baseDark:Lerp(dreadRed, redBlend)

		local ambientEdge = if inMatch then 0.24 else 0.14
		local terrorAlpha = currentTerrorCloseness * (if reduceGlitch then 0.36 else (0.42 + 0.24 * pulse))
		local totalAlpha = math.clamp(math.max(ambientEdge, terrorAlpha + injuredBoost * 0.45), 0, 0.78)
		vig.ImageTransparency = 1 - totalAlpha
	end

	updateAdaptiveMusic()

	-- AmbientNoiseHints from HandicapManager (spatial glitch whisper near Killer)
	if killerRoot ~= nil and not stealthed then
		local now = os.clock()
		if now - lastAmbientRollAt >= AudioConfig.AmbientNoiseIntervalSeconds then
			lastAmbientRollAt = now
			local chance = workspace:GetAttribute("AmbientNoiseHints")
			if
				type(chance) == "number"
				and distance <= AudioConfig.AmbientNoiseRange
				and distance > 18
				and math.random() <= chance
			then
				play3D(SOUNDS.GlitchStatic, killerRoot.Position, 0.36, 0.9 + math.random() * 0.3, AudioConfig.AmbientNoiseRange, busSFX)
				spawnBurst(killerRoot.Position, Color3.fromRGB(190, 20, 50), 8, 6, 0.45)
			end
		end
	end
end

--------------------------------------------------------------------------------
-- GameVFX dispatch (upgraded with custom SFX, multi-layer rings & music ducking)
--------------------------------------------------------------------------------

local function handleVFX(effectType: string, position: Vector3, extra: any)
	local data = if type(extra) == "table" then extra :: { [string]: any } else nil
	if effectType == "RingPickup" then
		play3D(SOUNDS.RingPickup, position, 0.48, 0.98 + math.random() * 0.08, 55, busSFX)
		spawnBurst(position, Color3.fromRGB(255, 215, 45), 10, 9, 0.4)
	elseif effectType == "RingHit" then
		play3D(SOUNDS.RingScatter, position, 0.72, 0.98 + math.random() * 0.06, 90, busSFX)
		play3D(SOUNDS.KillerSmash, position, 0.44, 1.15, 85, busSFX)
		spawnShockwave(position, Color3.fromRGB(255, 195, 45), 7, 0.28)
		spawnBurst(position, Color3.fromRGB(255, 205, 45), 24, 20, 0.6)
		triggerMusicDuck(0.32, 0.45)
	elseif effectType == "Down" then
		play3D(SOUNDS.KillerSmash, position, 0.86, 0.88, 110, busSFX)
		spawnShockwave(position, Color3.fromRGB(235, 35, 48), 11, 0.36)
		spawnBurst(position, Color3.fromRGB(235, 35, 50), 26, 16, 0.65)
		triggerMusicDuck(0.50, 0.85)
	elseif effectType == "Cocoon" then
		play3D(SOUNDS.ElectricBlast, position, 0.68, 0.74, 110, busSFX)
		spawnShockwave(position, Color3.fromRGB(150, 45, 225), 11, 0.42)
		triggerMusicDuck(0.45, 0.80)
	elseif effectType == "CocoonRescue" then
		play3D(SOUNDS.AltarComplete, position, 0.70, 1.08, 95, busSFX)
		spawnShockwave(position, Color3.fromRGB(80, 225, 255), 10, 0.35)
		spawnBurst(position, Color3.fromRGB(80, 225, 255), 24, 16, 0.65)
	elseif effectType == "KillerSwing" then
		play3D(SOUNDS.KillerSwing, position, 0.62, 0.94 + math.random() * 0.14, 52, busSFX)
	elseif effectType == "AltarKick" then
		play3D(SOUNDS.KillerSmash, position, 0.78, 0.94, 95, busSFX)
		spawnShockwave(position, Color3.fromRGB(230, 42, 48), 9.5, 0.32)
		spawnBurst(position, Color3.fromRGB(230, 55, 45), 16, 14, 0.45)
	elseif effectType == "AltarCompleted" then
		play2D(SOUNDS.AltarComplete, 0.62, 0.96, busSFX)
		spawnPillar(position, Color3.fromRGB(235, 45, 55), 55, 0.9)
		spawnShockwave(position, Color3.fromRGB(255, 195, 70), 18, 0.48)
		triggerMusicDuck(0.42, 0.75)
	elseif effectType == "SuperTransform" then
		play2D(SOUNDS.SuperTransform, 0.82, 1.0, busSFX)
		spawnPillar(position, Color3.fromRGB(255, 220, 60), 72, 1.15)
		spawnShockwave(position, Color3.fromRGB(255, 230, 80), 26, 0.6)
		spawnBurst(position, Color3.fromRGB(255, 235, 120), 34, 24, 0.75)
		triggerMusicDuck(0.62, 1.15)
	elseif effectType == "SuperHit" then
		play3D(SOUNDS.Shockwave, position, 0.82, 1.12, 115, busSFX)
		spawnShockwave(position, Color3.fromRGB(255, 215, 65), 12, 0.28)
		spawnBurst(position, Color3.fromRGB(255, 235, 100), 26, 22, 0.55)
		triggerMusicDuck(0.36, 0.45)
	elseif effectType == "ChaosBurst" then
		local r = if data and type(data.Radius) == "number" then data.Radius else 16
		play3D(SOUNDS.Shockwave, position, 0.84, 1.02, 120, busSFX)
		play3D(SOUNDS.ElectricBlast, position, 0.52, 1.15, 110, busSFX)
		spawnShockwave(position, Color3.fromRGB(255, 215, 65), r, 0.38)
		spawnBurst(position, Color3.fromRGB(255, 230, 95), 28, 24, 0.55)
		triggerMusicDuck(0.42, 0.55)
	elseif effectType == "AuraDash" then
		play3D(SOUNDS.HomingDash, position, 0.72, 1.08, 85, busSFX)
		spawnRing(CFrame.new(position), Color3.fromRGB(255, 230, 90), 5.5, 0.24, 0.3)
		spawnBurst(position, Color3.fromRGB(255, 230, 90), 16, 16, 0.35)
	elseif effectType == "StunnerBash" then
		local r = if data and type(data.Radius) == "number" then data.Radius else 11
		play3D(SOUNDS.KillerSmash, position, 0.76, 1.12, 95, busSFX)
		spawnShockwave(position, Color3.fromRGB(255, 140, 45), r, 0.32)
		spawnBurst(position, Color3.fromRGB(255, 170, 65), 18, 16, 0.45)
	elseif effectType == "TelekineticWave" then
		play3D(SOUNDS.ElectricBlast, position, 0.64, 1.42, 95, busSFX)
		spawnShockwave(position, Color3.fromRGB(100, 245, 235), 14, 0.36)
		spawnBurst(position, Color3.fromRGB(100, 245, 235), 20, 18, 0.45)
	elseif effectType == "KillerStunned" then
		play3D(SOUNDS.KillerSmash, position, 0.70, 1.15, 95, busSFX)
		spawnBurst(position, Color3.fromRGB(255, 220, 60), 18, 15, 0.5)
	elseif effectType == "KillerSurge" then
		local c = if data and typeof(data.Color) == "Color3" then data.Color else Color3.fromRGB(230, 35, 55)
		play3D(SOUNDS.KillerSurge, position, 0.74, 0.96, 105, busSFX)
		spawnRing(CFrame.new(position), c, 6.5, 0.28, 0.35)
		spawnBurst(position, c, 20, 16, 0.45)
	elseif effectType == "StealthSmoke" then
		play3D(SOUNDS.GlitchStatic, position, 0.48, 0.85, 75, busSFX)
		spawnBurst(position, Color3.fromRGB(40, 20, 55), 24, 10, 0.7)
	elseif effectType == "VoidShockwave" then
		local r = if data and type(data.Radius) == "number" then data.Radius else 24
		play3D(SOUNDS.Shockwave, position, 0.88, 0.82, 130, busSFX)
		play3D(SOUNDS.ElectricBlast, position, 0.52, 0.68, 120, busSFX)
		spawnShockwave(position, Color3.fromRGB(155, 35, 210), r, 0.48)
		spawnBurst(position, Color3.fromRGB(185, 55, 245), 28, 20, 0.6)
		triggerMusicDuck(0.45, 0.6)
	elseif effectType == "JuggernautShell" then
		play3D(SOUNDS.Shockwave, position, 0.70, 0.78, 95, busSFX)
		spawnShockwave(position, Color3.fromRGB(190, 50, 255), 10, 0.36)
	elseif effectType == "SnarePlaced" then
		play3D(SOUNDS.Click, position, 0.45, 0.8, 55, busSFX)
		spawnBurst(position, Color3.fromRGB(240, 105, 30), 10, 8, 0.4)
	elseif effectType == "SnareTriggered" then
		play3D(SOUNDS.GlitchStatic, position, 0.72, 1.18, 95, busSFX)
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

	setupAudioBuses()
	syncBusVolumes()

	player.AttributeChanged:Connect(function(attrName: string)
		if attrName == "Setting_MusicVolume" or attrName == "Setting_SFXVolume" or attrName == "Setting_TerrorVolume" then
			syncBusVolumes()
		end
	end)

	-- Heartbeat sound for Terror Radius (routed to Terror bus)
	local hb = Instance.new("Sound")
	hb.Name = "TerrorHeartbeat"
	hb.SoundId = SOUNDS.Heartbeat
	hb.Looped = true
	hb.Volume = 0
	hb.SoundGroup = busTerror
	hb.Parent = SoundService
	heartbeatSound = hb
	local hbEQ = Instance.new("EqualizerSoundEffect")
	hbEQ.Name = "DistanceMuffle"
	hbEQ.HighGain = -20
	hbEQ.MidGain = -8
	hbEQ.LowGain = 0
	hbEQ.Parent = hb
	heartbeatEQ = hbEQ

	-- Dual adaptive soundtrack channels (routed through MusicDuck -> Music -> Master)
	local chA = Instance.new("Sound")
	chA.Name = "MusicChannelA"
	chA.Looped = true
	chA.Volume = 0
	chA.SoundGroup = busMusicBed
	chA.Parent = SoundService
	musicChannelA = chA

	local chB = Instance.new("Sound")
	chB.Name = "MusicChannelB"
	chB.Looped = true
	chB.Volume = 0
	chB.SoundGroup = busMusicBed
	chB.Parent = SoundService
	musicChannelB = chB

	TerrorMusic.Init(busMusicTerror :: SoundGroup)

	-- Screen-space atmosphere overlays: soft radial horror/Terror vignette + high-speed radial lines
	local gui = UI.screen("AtmosphereGui", 2)
	vignetteImage = UI.apply(Instance.new("ImageLabel"), {
		Name = "TerrorRadialVignette",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = RADIAL_VIGNETTE_IMAGE,
		ImageColor3 = Color3.fromRGB(6, 7, 12),
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Stretch,
		Visible = false,
		Active = false,
		Parent = gui,
	})

	speedLinesImage = UI.apply(Instance.new("ImageLabel"), {
		Name = "RadialSpeedLines",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.12, 1.12),
		BackgroundTransparency = 1,
		Image = SPEED_LINES_IMAGE,
		ImageColor3 = Color3.fromRGB(255, 140, 95),
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Stretch,
		Visible = false,
		Active = false,
		Parent = gui,
	})

	setupStormAtmosphere()

	-- Mute Roblox default Running sound on local character so custom material footsteps shine
	if player.Character ~= nil then
		task.spawn(muteDefaultRunningSound, player.Character)
	end
	player.CharacterAdded:Connect(function(character: Model)
		lastFootPos = nil
		strideAccum = 0
		speedTrailObj = nil
		speedTrailChar = nil
		task.spawn(muteDefaultRunningSound, character)
	end)

	-- Injured glitch trails for current and future players
	for _, other in Players:GetPlayers() do
		watchPlayerForTrails(other)
	end
	Players.PlayerAdded:Connect(watchPlayerForTrails)
	Players.PlayerRemoving:Connect(clearInjuredTrail)

	-- Traversal & physics SFX / VFX hooks from MovementController
	MovementController.OnMovementEvent(function(eventName, data)
		local pos = if data and typeof(data.Position) == "Vector3" then data.Position :: Vector3 else nil
		local dir = if data and typeof(data.Direction) == "Vector3" then data.Direction :: Vector3 else nil
		if pos == nil then
			local char = player.Character
			local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
			if root ~= nil and root:IsA("BasePart") then
				pos = root.Position
			end
		end
		if pos == nil then
			return
		end

		if eventName == "BoostPad" then
			play2D(SOUNDS.BoostPad, 0.70, 0.96 + math.random() * 0.10, busSFX)
			local ringCF = if dir ~= nil and dir.Magnitude > 0.01
				then CFrame.lookAt(pos + Vector3.new(0, 1.2, 0), pos + Vector3.new(0, 1.2, 0) + dir) * CFrame.Angles(math.rad(90), 0, 0)
				else CFrame.new(pos)
			spawnRing(ringCF, Color3.fromRGB(255, 105, 45), 6.2, 0.32, 0.34)
			spawnBurst(pos + Vector3.new(0, 0.6, 0), Color3.fromRGB(255, 145, 55), 14, 18, 0.38)
		elseif eventName == "SpringLaunch" then
			play2D(SOUNDS.Spring, 0.74, 0.96 + math.random() * 0.08, busSFX)
			spawnRing(CFrame.new(pos + Vector3.new(0, 0.8, 0)), Color3.fromRGB(255, 200, 55), 5.6, 0.30, 0.35)
			spawnFootDust(pos, 8, 10, Color3.fromRGB(160, 165, 175))
		elseif eventName == "LoopEnter" then
			play2D(SOUNDS.LoopRush, 0.72, 1.0, busSFX)
			spawnRing(CFrame.new(pos + Vector3.new(0, 1.5, 0)), Color3.fromRGB(235, 50, 62), 6.5, 0.36, 0.34)
			triggerMusicDuck(0.24, 0.75)
		elseif eventName == "LoopExit" then
			play2D(SOUNDS.BoostPad, 0.68, 1.18, busSFX)
			spawnShockwave(pos + Vector3.new(0, 1.0, 0), Color3.fromRGB(255, 130, 55), 8.5, 0.32)
			spawnBurst(pos + Vector3.new(0, 1.0, 0), Color3.fromRGB(255, 185, 80), 18, 22, 0.45)
		elseif eventName == "Vault" then
			play2D(SOUNDS.Vault, 0.56, 0.96 + math.random() * 0.08, busSFX)
			spawnFootDust(pos - Vector3.new(0, 2.0, 0), 5, 7, nil)
		elseif eventName == "Jump" then
			play2D(SOUNDS.Jump, 0.36, 0.96 + math.random() * 0.10, busSFX)
		elseif eventName == "HardLand" then
			local intensity = if data and type(data.Intensity) == "number" then data.Intensity else 0.5
			play2D(SOUNDS.HardLand, 0.50 + intensity * 0.36, 0.92 + math.random() * 0.14, busSFX)
			spawnFootDust(pos - Vector3.new(0, 2.2, 0), math.round(6 + intensity * 10), 8 + intensity * 8, nil)
		elseif eventName == "Exhausted" then
			play2D(SOUNDS.GlitchStatic, 0.16, 0.62, busSFX)
		elseif eventName == "AuraDash" or eventName == "HomingStrike" then
			play2D(SOUNDS.HomingDash, 0.70, 1.0 + math.random() * 0.08, busSFX)
			spawnRing(CFrame.new(pos), Color3.fromRGB(255, 225, 85), 5.5, 0.25, 0.3)
		end
	end)

	-- Gameplay SFX/VFX hooks
	Remotes.Events.GameVFX.OnClientEvent:Connect(function(effectType: unknown, position: unknown, extra: unknown)
		if type(effectType) == "string" and typeof(position) == "Vector3" then
			handleVFX(effectType, position, extra)
		end
	end)

	Remotes.Events.QTEPrompt.OnClientEvent:Connect(function()
		play2D(SOUNDS.Ping, 0.48, 1.25, busUI)
	end)

	Remotes.Events.QTEOutcome.OnClientEvent:Connect(function(_id: unknown, result: unknown)
		if result == "Great" then
			play2D(SOUNDS.AltarComplete, 0.50, 1.35, busUI)
		elseif result == "Good" then
			play2D(SOUNDS.Click, 0.40, 1.15, busUI)
		else
			play2D(SOUNDS.GlitchStatic, 0.62, 1.08, busUI)
		end
	end)

	Remotes.Events.LoudNoise.OnClientEvent:Connect(function(position: unknown)
		if typeof(position) == "Vector3" then
			play3D(SOUNDS.GlitchStatic, position, 0.65, 1.0, 250, busSFX)
			spawnShockwave(position, Color3.fromRGB(235, 40, 50), 12, 0.45)
		end
	end)

	Remotes.Events.MatchStateChanged.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) == "table" then
			local data = payload :: { [string]: any }
			local nextPhase = tostring(data.State or "None")
			matchMusicPhase = nextPhase
			matchMusicScenario = tostring(data.Scenario or "")
			if nextPhase == "Waiting" or nextPhase == "Draft" or nextPhase == "InProgress" then
				matchSuperActive = false
				matchSuperStyleId = ""
				matchSuperHeroId = ""
				matchSuperRarity = ""
				resultMusicTrack = nil
			else
				if type(data.SuperActive) == "boolean" then
					matchSuperActive = data.SuperActive
				elseif nextPhase ~= "Showdown" then
					matchSuperActive = false
				end
				if type(data.SuperStyleId) == "string" then
					matchSuperStyleId = data.SuperStyleId
				end
				if type(data.SuperHeroId) == "string" then
					matchSuperHeroId = data.SuperHeroId
				end
				if type(data.SuperRarity) == "string" then
					matchSuperRarity = data.SuperRarity
				end
			end
		end
	end)

	player:GetAttributeChangedSignal("InMatch"):Connect(function()
		if player:GetAttribute("InMatch") ~= true then
			resetMatchMusicState()
			resultMusicTrack = nil
		end
	end)

	Remotes.Events.MatchResults.OnClientEvent:Connect(function(results: unknown)
		if type(results) == "table" then
			local outcome = (results :: { [string]: any }).Outcome
			resultMusicTrack = if outcome == "Win" then "Victory" else "Defeat"
			resultMusicUntil = os.clock() + 10
		end
	end)

	RunService.Heartbeat:Connect(function(dt: number)
		local safeDt = math.clamp(dt, 0, 0.1)
		updateTerrorAndAmbient(safeDt)
		updateMusicDuck(safeDt)
		updateFootsteps()
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		local safeDt = math.clamp(dt, 0, 0.1)
		updateSpeedVisuals(safeDt)
		updateStormAtmosphere(safeDt)
	end)
end

return AudioVFXController
