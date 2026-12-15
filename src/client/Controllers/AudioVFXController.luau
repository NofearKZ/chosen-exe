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
local Sfx = require(script.Parent.Parent.Util.Sfx)
local AnimeVFX = require(script.Parent.Parent.Util.AnimeVFX)
local SettingsController = require(script.Parent.SettingsController)
local StyleAuraMotifs = require(script.Parent.StyleAuraMotifs)
local MovementController = require(script.Parent.MovementController)
local CameraFeelController = require(script.Parent.CameraFeelController)
local WorldMoodController = require(script.Parent.WorldMoodController)
local WorldMoods = require(ReplicatedStorage.Shared.Configs.WorldMoods)
local TerrorMusic = require(script.Parent.TerrorMusic)
local AbilityVFX = require(script.Parent.AbilityVFX)

local player = Players.LocalPlayer
local AudioConfig = GameConfigs.Audio

-- Approved VFX screen overlays
local RADIAL_VIGNETTE_IMAGE = "rbxassetid://84294205992304"
-- tools/images/make_grounding.py: smooth superelliptic falloff, darkest in the corners.
local CINEMATIC_VIGNETTE_IMAGE = "rbxassetid://132145297106047"
local CINEMATIC_VIGNETTE_MATCH = 0.3 -- ImageTransparency: the always-on lens darkening
local CINEMATIC_VIGNETTE_LOBBY = 0.42
local SPEED_LINES_IMAGE = "rbxassetid://135368271958656"

-- Custom CHOSEN.EXE SFX pack (HD Xbox 360 ear-verified + Genesis iconic chimes + synthesized storm/shrine)
local SOUNDS = {
	-- Public Creator Store SFX (ProSoundEffects library unless noted); loudness evened by Audio.SfxGain
	BoostPad = "rbxassetid://9126228625", -- Whoosh Back Zoom Swoosh
	HomingDash = "rbxassetid://9126229280", -- Whoosh By Fast Airy Swooshing
	Jump = "rbxassetid://9126283592", -- Wood Swish Ruler Whoosh
	Vault = "rbxassetid://9113534108", -- Body Pats Cloth Hits 24
	LoopRush = "rbxassetid://9120697823", -- Whoosh By Howling Wind 1
	HardLand = "rbxassetid://9113480915", -- Body Fall Thud 2
	FootstepStone = "rbxassetid://133325104274958", -- Stone Footstep 1 (Creator Store)
	FootstepWood = "rbxassetid://116028889166618", -- footstep wood 1 (Creator Store)
	FootstepGrass = "rbxassetid://129956418693357", -- footstep grass 1 (Creator Store)
	KillerSwing = "rbxassetid://9120728815", -- Whoosh Heavy Punches 1
	KillerSmash = "rbxassetid://9117969717", -- Punch Kit Beefy Hit 3
	Shockwave = "rbxassetid://9125577419", -- Giant Air Blast Low Bursts
	KillerSurge = "rbxassetid://9113077334", -- Air Whoosh Heavy Bys And Impacts 1
	KillerStepStone = "rbxassetid://9116477297", -- Massive Footstep Impact 10
	KillerStepWood = "rbxassetid://9116479357", -- Massive Footstep Impact 8
	Spring = "rbxassetid://9120371232", -- Vehicle Door Bump Slamming Metal Door 10: heavy mechanical clunk
	MonitorBreak = "rbxassetid://82689011355732", -- Classic Green Hill Monitor break
	RingPickup = "rbxassetid://9126076030", -- Synth Sparkle Tone Burst Pin
	RingScatter = "rbxassetid://99200850658035", -- Classic Sonic Ring Loss / Scatter
	SuperTransform = "rbxassetid://9120057087", -- Time Warp Build Up Boomy Explosion 5
	SuperRise = "rbxassetid://9125805094", -- ABL_Levitate
	SuperAwaken = "rbxassetid://9126102254", -- ABL_Awaken
	AltarComplete = "rbxassetid://9116385087", -- Magic Burst 5
	StormWind = "rbxassetid://687874741", -- Wind Loop (Creator Store)
	DistantThunder = "rbxassetid://9120016738", -- Thunder Distant Boom 2
	-- Verified existing Roblox sounds
	Heartbeat = "rbxassetid://9043365842", -- APMOfficial HEARTBEAT 02 96BPM
	GlitchStatic = "rbxassetid://6896112317", -- static and glitching
	ElectricBlast = "rbxassetid://98888687839316", -- electric_blast
	Ping = "rbxasset://sounds/electronicpingshort.wav",
	Click = "rbxasset://sounds/switch.wav",
}

-- Per-sound loudness match for the public SFX (GameConfigs.Audio.SfxGain).
local SFX_GAIN = GameConfigs.Audio.SfxGain :: { [string]: number }
local function gainOf(soundId: string): number
	return SFX_GAIN[soundId] or 1
end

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

-- Looping ambience, terror & character movement/ability sounds (all routed through SoundGroups!)
local heartbeatSound: Sound? = nil
local heartbeatEQ: EqualizerSoundEffect? = nil
local stormWindSound: Sound? = nil
local ringBoostLoopSound: Sound? = nil
local propellerLoopSound: Sound? = nil
local hoverGlideLoopSound: Sound? = nil
local pursuitFlightLoopSound: Sound? = nil
local wasBloodlustFull = false

-- Screen-space overlays (soft radial vignette + speed lines)
local vignetteImage: ImageLabel? = nil
local cinematicVignette: ImageLabel? = nil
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

-- Footsteps & local speed trail state.
-- A step sounds at heel strike, read from the animated feet: the moment a foot reaches the
-- front of its swing and starts travelling back under the body. One sound per foot plant,
-- in time with the walk and run animations (blocky rigs swing their legs like pendulums
-- and barely lift the feet, so foot height alone is not a usable signal).
type FootTrack = { part: BasePart, swinging: boolean, front: number, back: number, lastStepAt: number }
local footTracks: { FootTrack } = {}
local footTrackChar: Model? = nil
local lastFootBindAt = 0
local lastFootMotionAt = 0 -- last heel strike seen from the animation
local movingSince = 0
local lastAnyStepAt = 0
local lastAirborneAt = 0
local lastFootPos: Vector3? = nil
local distSinceFootMotion = 0
local lastFootPitch = 1
local speedTrailObj: Trail? = nil
local speedTrailChar: Model? = nil

-- Terror, injured, Lobby Rarity Auras & Match Movement Light Trails
local lastAmbientRollAt = 0
local currentTerrorCloseness = 0
local injuredEffects: { [Player]: { Instance } } = {}
local shieldVisuals: { [Player]: BasePart } = {}

type LobbyAuraRig = {
	Key: string,
	Root: BasePart,
	Rarity: string,
	Instances: { Instance },
	Rings: { { Part: BasePart, Speed: number, YOffset: number } },
	Shards: { { Part: BasePart, Radius: number, Height: number, Speed: number, Phase: number, Tilt: number } },
	Motif: StyleAuraMotifs.Motif?, -- the style's signature layer (nil for Common styles)
}
type MatchTrailRig = {
	Key: string,
	Root: BasePart,
	Rarity: string,
	IsMythicOrSuper: boolean,
	Instances: { Instance },
	Trails: { Trail },
	HelixAtts: { { Top: Attachment, Bot: Attachment, Phase: number, Radius: number } },
	WakeEmitter: ParticleEmitter?,
	GlowLight: PointLight?,
	Motif: StyleAuraMotifs.Motif?, -- Killer and Super signature layer in the match
}
local lobbyAuras: { [Player]: LobbyAuraRig } = {}
local matchTrails: { [Player]: MatchTrailRig } = {}
local lastLowVFXSynced: boolean? = nil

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
-- A hero transformation cutscene starts the hero's Super track early, so the cutscene
-- and the track line up; the Super state that follows asks for the same track.
local cutsceneMusicId = ""
local cutsceneMusicUntil = 0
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
	sound.Volume = volume * gainOf(soundId)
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
	sound.Volume = volume * gainOf(soundId)
	sound.PlaybackSpeed = speed or 1
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 8
	sound.RollOffMaxDistance = maxDist or 90
	sound.SoundGroup = targetBus
	sound.Parent = anchor
	sound:Play()
	Debris:AddItem(anchor, 5)
end

-- Plays a dedicated Phase 2 custom SFX from GameConfigs.Audio.Sfx when uploaded,
-- or falls back seamlessly to curated multi-layer verified Roblox SFX with anti-repetition pitch/vol jitter!
type SfxLayer = { Id: string, Vol: number, Pitch: number }
local function playPhase2Sfx(
	configKey: string,
	fallbacks: { SfxLayer },
	position: Vector3?,
	is2D: boolean,
	maxDist: number?,
	customVol: number?
)
	local pitchJitter = 0.96 + math.random() * 0.08
	local volJitter = 0.92 + math.random() * 0.14
	local customId = (GameConfigs.Audio.Sfx :: { [string]: string })[configKey]
	if type(customId) == "string" and customId ~= "" then
		local v = (customVol or 0.86) * volJitter
		if is2D or position == nil then
			play2D(customId, v, pitchJitter, busSFX)
		else
			play3D(customId, position, v, pitchJitter, maxDist or 140, busSFX)
		end
		return
	end
	for _, layer in fallbacks do
		local v = layer.Vol * volJitter
		local p = layer.Pitch * pitchJitter
		if is2D or position == nil then
			play2D(layer.Id, v, p, busSFX)
		else
			play3D(layer.Id, position, v, p, maxDist or 140, busSFX)
		end
	end
end

local function makeLoopSound(name: string, configKey: string, fallbackId: string, bus: SoundGroup): Sound
	local customId = (GameConfigs.Audio.Sfx :: { [string]: string })[configKey]
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = if type(customId) == "string" and customId ~= "" then customId else fallbackId
	s.Looped = true
	s.Volume = 0
	s:SetAttribute("Gain", gainOf(s.SoundId))
	s.SoundGroup = bus
	s.Parent = SoundService
	return s
end

local function updateLoopSound(sound: Sound?, targetVol: number, targetPitch: number, dt: number)
	if sound == nil then
		return
	end
	local gain = sound:GetAttribute("Gain")
	if type(gain) == "number" then
		targetVol *= gain
	end
	if targetVol > 0.01 and not sound.IsPlaying then
		sound:Play()
	end
	local rate = if targetVol > sound.Volume then 10 else 6
	sound.Volume += (targetVol - sound.Volume) * expAlpha(rate, dt)
	sound.PlaybackSpeed += (targetPitch - sound.PlaybackSpeed) * expAlpha(8, dt)
	if targetVol <= 0.005 and sound.Volume <= 0.008 and sound.IsPlaying then
		sound.Volume = 0
		sound:Stop()
	end
end

-- Drives live character movement & signature passive loops (RingBoost, PropellerLift, Air-Shoe Hover Skate, CrimsonPursuit flight & Bloodlust 100% cue!)
local function updateCharacterMovementLoops(dt: number)
	local char = player.Character
	local archAttr = if char then char:GetAttribute("MorphArchetype") else nil
	local arch = if type(archAttr) == "string" then archAttr else ""
	local hSpeed = MovementController.GetHorizontalSpeed()
	local sNow = workspace:GetServerTimeNow()
	local inMatch = player:GetAttribute("InMatch") == true

	-- 1. Modern Speedster Ring Boost supersonic turbine loop
	local ringBoostOn = player:GetAttribute("RingBoostActive") == true
	updateLoopSound(
		ringBoostLoopSound,
		if ringBoostOn then 0.44 else 0,
		if ringBoostOn then (1.08 + math.clamp(hSpeed / 70, 0, 0.28)) else 1.0,
		dt
	)

	-- 2. TwinTail helicopter PropellerLift rotor loop
	local levUntil = player:GetAttribute("LevitateUntil")
	local propActive = arch == "TwinTail" and type(levUntil) == "number" and sNow < levUntil
	updateLoopSound(
		propellerLoopSound,
		if propActive then 0.48 else 0,
		if propActive then 1.32 else 1.0,
		dt
	)

	-- 3. Hovering / Air-Shoe skating glide hum (Project50 Air Shoes, Psychic levitation, Overdrive turbine!)
	local isHoverArchetype = arch == "Project50" or arch == "Psychic" or arch == "Overdrive"
	local glideMoving = isHoverArchetype and hSpeed > 4.5 and not ringBoostOn
	local glideTarget = if glideMoving then math.clamp((hSpeed - 4) / 38, 0.08, 0.28) else 0
	local glidePitch = if arch == "Psychic" then (1.35 + hSpeed * 0.006) elseif arch == "Overdrive" then (1.18 + hSpeed * 0.005) else (0.96 + hSpeed * 0.007)
	updateLoopSound(hoverGlideLoopSound, glideTarget, glidePitch, dt)

	-- 4. OriginalX Crimson Pursuit terrifying swooping flight loop (audible to OriginalX & nearby prey!)
	local pursuitVol = 0
	local pursuitPitch = 0.86
	local myRoot = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local myPos = if myRoot ~= nil and myRoot:IsA("BasePart") then myRoot.Position else nil
	for _, plr in Players:GetPlayers() do
		if plr:GetAttribute("CrimsonPursuitState") == "Flying" then
			if plr == player then
				pursuitVol = 0.48
				pursuitPitch = 0.90
				break
			elseif myPos ~= nil and plr.Character ~= nil then
				local kRoot = plr.Character:FindFirstChild("HumanoidRootPart")
				if kRoot ~= nil and kRoot:IsA("BasePart") then
					local d = (kRoot.Position - myPos).Magnitude
					if d < 120 then
						pursuitVol = math.max(pursuitVol, (1 - d / 120) * 0.46)
						pursuitPitch = 0.84 + (1 - d / 120) * 0.22
					end
				end
			end
		end
	end
	updateLoopSound(pursuitFlightLoopSound, pursuitVol, pursuitPitch, dt)

	-- 5. OriginalX Bloodlust 100% Ready menacing heartbeat cue (plays once when hitting 100%!)
	local bl = player:GetAttribute("KillerBloodlust")
	local blFull = inMatch and player:GetAttribute("MatchRole") == "Killer" and type(bl) == "number" and bl >= 100
	if blFull and not wasBloodlustFull then
		playPhase2Sfx("ABL_BloodlustReady", {
			{ Id = SOUNDS.Heartbeat, Vol = 0.72, Pitch = 0.82 },
			{ Id = SOUNDS.ElectricBlast, Vol = 0.36, Pitch = 0.62 },
		}, nil, true, nil, 0.78)
		triggerMusicDuck(0.28, 0.55)
	end
	wasBloodlustFull = blFull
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
	local heroThemes = AudioConfig.SuperThemes :: { [string]: string }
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
		return style.SuperTheme, volumes.HeroSuper or 0.55
	end

	-- A hero's own Super theme (any rarity) plays in the evacuation and in the duel.
	local byStyle = if matchSuperStyleId ~= "" then heroThemes[matchSuperStyleId] else nil
	if type(byStyle) == "string" and byStyle ~= "" then
		return byStyle, volumes.HeroSuper or 0.55
	end
	local byHero = if heroId ~= "" then heroThemes[heroId] else nil
	if type(byHero) == "string" and byHero ~= "" then
		return byHero, volumes.HeroSuper or 0.55
	end
	if rarity == "Mythic" or rarity == "Hyper" then
		local warnKey = if matchSuperStyleId ~= "" then matchSuperStyleId else heroId
		if warnKey ~= "" and not warnedMissingMythicTheme[warnKey] then
			warnedMissingMythicTheme[warnKey] = true
			warn(
				`[AudioVFXController] Super theme not set for Mythic "{warnKey}" in GameConfigs.Audio.SuperThemes; falling back to SuperDefault`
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

local HALFWAY_ALTARS_THRESHOLD = math.ceil(GameConfigs.Match.EmeraldsRequired / 2)
local cachedRestoredAltars = 0
local lastRestoredCheckAt = 0

local function getRestoredAltarCount(): number
	local attr = workspace:GetAttribute("RestoredAltars")
	local fromAttr = if type(attr) == "number" then math.floor(attr) else 0
	local now = os.clock()
	if now - lastRestoredCheckAt >= 0.4 then
		lastRestoredCheckAt = now
		local completed = 0
		local altarsFolder = workspace:FindFirstChild(GameConfigs.World.Altars)
		if altarsFolder ~= nil then
			for _, altar in altarsFolder:GetChildren() do
				if altar:GetAttribute("Completed") == true then
					completed += 1
				end
			end
		end
		cachedRestoredAltars = completed
	end
	return math.max(fromAttr, cachedRestoredAltars)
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
	if cutsceneMusicId ~= "" and not matchSuperActive and os.clock() < cutsceneMusicUntil then
		return cutsceneMusicId, true, volumes.HeroSuper or 0.55
	end
	if matchMusicPhase == "Showdown" and matchSuperActive then
		local superId, superVol = resolveSuperMusic()
		if superId ~= "" then
			return superId, true, superVol
		end
	end
	-- Halfway-altars wildfire soundtrack (>= 4 of 7 restored altars): crossfades in over MatchAmbient!
	if getRestoredAltarCount() >= HALFWAY_ALTARS_THRESHOLD then
		local fireTrack = musicTable.MatchWildfire or ""
		if fireTrack ~= "" and fireTrack ~= "rbxassetid://0" then
			return fireTrack, true, volumes.MatchWildfire or 0.54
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

	local hSpeed = MovementController.GetHorizontalSpeed()
	local isBoosting = MovementController.IsBoosting()
	local isLooping = MovementController.IsLooping()
	local isSuper = player:GetAttribute("IsSuper") == true

	-- Screen-Space Radial Speed Lines (> 39 studs/s or Boosting / Looping)
	local sl = speedLinesImage
	if sl == nil then
		return
	end
	local wantRatio = 0
	if not lowVFX and not reduceGlitch and player:GetAttribute("InMainMenu") ~= true then
		if isLooping or isBoosting then
			wantRatio = 0.72
		elseif hSpeed > 39 then
			wantRatio = math.clamp((hSpeed - 39) / 42, 0, 0.75)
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

local FOOT_TURN = 0.03 -- studs (x leg scale) a foot must come back from its extreme to count as turned
local FOOT_MIN_SWING = 0.5 -- studs (x leg scale) of fore-aft swing for a real step (filters idle sway)
local FOOT_MIN_GAP_SAME = 0.16 -- seconds between two plants of the same foot
local FOOT_MIN_GAP_ANY = 0.09 -- seconds between any two steps
local FOOT_AFTER_LANDING = 0.2 -- the landing sound covers the first plant after a jump

local function bindFootTracks(char: Model)
	table.clear(footTracks)
	footTrackChar = char
	for _, names in { { "LeftFoot", "Left Leg" }, { "RightFoot", "Right Leg" } } do
		local part = char:FindFirstChild(names[1]) or char:FindFirstChild(names[2])
		if part ~= nil and part:IsA("BasePart") then
			table.insert(footTracks, { part = part, swinging = false, front = 0, back = math.huge, lastStepAt = 0 })
		end
	end
end

local function playFootstep(hum: Humanoid, footPos: Vector3, isKiller: boolean, source: string)
	local char = player.Character
	local archAttr = if char then char:GetAttribute("MorphArchetype") else nil
	local arch = if type(archAttr) == "string" then archAttr else ""

	-- Hovering / floating / Air-Shoe skating characters glide silently instead of loud stone stomps!
	if arch == "CursedPlush" then
		-- Weightless haunted plush doll: silent ominous creak on rare steps!
		if math.random() < 0.35 then
			local creakId = (GameConfigs.Audio.Sfx :: { [string]: string }).MENU_PlushCreak
			if type(creakId) == "string" and creakId ~= "" then
				play3D(creakId, footPos, 0.16, 0.90 + math.random() * 0.20, 36, busSFX)
			end
		end
		lastAnyStepAt = os.clock()
		return
	elseif arch == "Project50" or arch == "Psychic" or arch == "Overdrive" then
		-- HoverSkateLoop carries the continuous glide sound; emit subtle dust puff only!
		if MovementController.IsSprinting() or MovementController.IsBoosting() then
			spawnFootDust(footPos, 2, 4.5, Color3.fromRGB(165, 195, 225))
		end
		lastAnyStepAt = os.clock()
		return
	end

	local soundId, dustTint, matPitch = pickFootstepSound(hum.FloorMaterial, isKiller)

	-- Avoid identical back-to-back pitch ("machine-gun" repetition)
	local jitter = 0.91 + math.random() * 0.18
	if math.abs(jitter - lastFootPitch) < 0.04 then
		jitter = if jitter >= 1 then jitter - 0.07 else jitter + 0.07
	end
	lastFootPitch = jitter

	local sprinting = MovementController.IsSprinting()
	local isHeavyChar = arch == "AncientX" or arch == "Mimic_TrueForm" or arch == "Crocodile" or arch == "Guardian"
	local isLightChar = arch == "TwinTail" or arch == "Rabbit" or arch == "Hammer"
	local archPitch = if isHeavyChar then 0.80 elseif isLightChar then 1.15 else 1.0
	local archVol = if isHeavyChar then 1.22 elseif isLightChar then 0.82 else 1.0

	local basePitch = (if isKiller then 0.92 elseif sprinting then 1.06 else 0.98) * matPitch * archPitch
	local baseVol = (if isKiller then 0.62 elseif sprinting then 0.42 else 0.30) * archVol
	local volJitter = 0.88 + math.random() * 0.24

	play3D(soundId, footPos, baseVol * volJitter, basePitch * jitter, if isKiller or isHeavyChar then 78 else 44, busSFX)

	if isKiller or isHeavyChar then
		spawnFootDust(footPos, 3, 4.8, dustTint)
	elseif sprinting or MovementController.IsBoosting() then
		spawnFootDust(footPos, 2, 5.5, dustTint)
	end

	lastAnyStepAt = os.clock()
	if workspace:GetAttribute("DebugFootsteps") == true then
		print(string.format("[Footstep] %s (%s) t=%.3f", source, arch, lastAnyStepAt))
	end
end

local function updateFootsteps()
	local char = player.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if char == nil or hum == nil or root == nil or not root:IsA("BasePart") or hum.Health <= 0 then
		lastFootPos = nil
		return
	end

	-- (Re)bind the feet: new character, morph swapped the body parts, or none found yet
	local now = os.clock()
	local needsBind = footTrackChar ~= char
	for _, track in footTracks do
		if track.part.Parent ~= char then
			needsBind = true
		end
	end
	if #footTracks == 0 and now - lastFootBindAt > 1 then
		needsBind = true
	end
	if needsBind then
		bindFootTracks(char)
		lastFootBindAt = now
	end

	local pos = root.Position
	local deltaFlat = if lastFootPos ~= nil
		then Vector3.new(pos.X - lastFootPos.X, 0, pos.Z - lastFootPos.Z).Magnitude
		else 0
	lastFootPos = pos

	local airborne = hum.FloorMaterial == Enum.Material.Air
	if airborne then
		lastAirborneAt = now
	end

	-- Ignore teleports, airborne, loops, vaults, or cocooned
	if
		deltaFlat > 12
		or airborne
		or MovementController.IsLooping()
		or MovementController.IsVaulting()
		or player:GetAttribute("HealthState") == "Cocooned"
	then
		distSinceFootMotion = 0
		for _, track in footTracks do
			track.swinging = false
			track.back = math.huge
		end
		return
	end

	local isKiller = player:GetAttribute("InMatch") == true and player:GetAttribute("MatchRole") == "Killer"
	local vel = root.AssemblyLinearVelocity
	local moving = Vector3.new(vel.X, 0, vel.Z).Magnitude > 1.5
	if not moving then
		movingSince = now
	end
	local canStep = moving and now - lastAirborneAt > FOOT_AFTER_LANDING

	if #footTracks >= 2 then
		local legScale = if hum.RigType == Enum.HumanoidRigType.R15 then math.clamp(hum.HipHeight / 2, 0.5, 3) else 1
		local turn = FOOT_TURN * legScale
		local rootCF = root.CFrame
		for _, track in footTracks do
			-- how far ahead of the root the foot is, along the facing direction
			local fwd = -rootCF:PointToObjectSpace(track.part.Position).Z
			if track.swinging then
				if fwd > track.front then
					track.front = fwd
				elseif fwd < track.front - turn then
					-- front of the swing reached, the foot now travels back: heel strike
					local swing = track.front - track.back
					track.swinging = false
					track.back = fwd
					if swing > FOOT_MIN_SWING * legScale then
						lastFootMotionAt = now
						distSinceFootMotion = 0
						if
							canStep
							and now - track.lastStepAt > FOOT_MIN_GAP_SAME
							and now - lastAnyStepAt > FOOT_MIN_GAP_ANY
						then
							track.lastStepAt = now
							local p = track.part
							playFootstep(hum, p.Position - Vector3.new(0, p.Size.Y * 0.5, 0), isKiller, p.Name)
						end
					end
				end
			elseif fwd < track.back then
				track.back = fwd
			elseif fwd > track.back + turn then
				-- back of the stance reached, the foot swings forward again
				track.swinging = true
				track.front = fwd
			end
		end
	end

	-- Fallback for rigs without feet, or animations with no leg swing (slides, crawls):
	-- distance-based steps, only once the animation has shown no heel strike for a while.
	if moving then
		distSinceFootMotion += deltaFlat
	end
	if now - lastFootMotionAt > 0.9 and now - movingSince > 0.9 then
		local strideLen = if isKiller then 5.4 elseif MovementController.IsSprinting() then 4.8 else 4.1
		if distSinceFootMotion >= strideLen then
			distSinceFootMotion = 0
			if canStep and now - lastAnyStepAt > FOOT_MIN_GAP_ANY then
				playFootstep(hum, pos - Vector3.new(0, hum.HipHeight + root.Size.Y * 0.5, 0), isKiller, "stride")
			end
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
		targetVol *= gainOf(wind.SoundId)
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

	-- 4. Smooth ColorCorrection dread grade under Terror Radius & Injured state (clamped so shadows NEVER crush!)
	local cc = stormGrade
	if cc ~= nil and cc.Parent ~= nil then
		local isInjured = player:GetAttribute("InMatch") == true
			and (player:GetAttribute("HealthState") == "Injured" or player:GetAttribute("HealthState") == "Downed")
		local dread = math.clamp(currentTerrorCloseness + (if isInjured then 0.20 else 0), 0, 1)
		local targetContrast = math.min(0.18, baseGradeContrast + dread * 0.04)
		local targetSat = baseGradeSaturation - dread * 0.06
		local targetTint = baseGradeTint:Lerp(Color3.fromRGB(246, 214, 218), dread * 0.32)

		local a = expAlpha(5, dt)
		cc.Contrast += (targetContrast - cc.Contrast) * a
		cc.Saturation += (targetSat - cc.Saturation) * a
		cc.TintColor = cc.TintColor:Lerp(targetTint, a)
	end

	-- 5. Sync LowVFX onto ArenaSightlineBlockers ground mist pockets (60 FPS mobile optimization)
	if lastLowVFXSynced ~= lowVFX then
		lastLowVFXSynced = lowVFX
		local cover = workspace:FindFirstChild("ArenaSightlineBlockers")
		if cover ~= nil then
			for _, desc in cover:GetDescendants() do
				if desc:IsA("ParticleEmitter") and desc.Name == "GroundMist" then
					desc.Enabled = not lowVFX
				end
			end
		end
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

local function clearLobbyAura(target: Player)
	local rig = lobbyAuras[target]
	if rig ~= nil then
		for _, inst in rig.Instances do
			if inst.Parent ~= nil then
				inst:Destroy()
			end
		end
		lobbyAuras[target] = nil
	end
end

local function clearMatchTrail(target: Player)
	local rig = matchTrails[target]
	if rig ~= nil then
		for _, inst in rig.Instances do
			if inst.Parent ~= nil then
				inst:Destroy()
			end
		end
		matchTrails[target] = nil
	end
end

local function clearCharacterAura(target: Player)
	clearLobbyAura(target)
	clearMatchTrail(target)
	local sh = shieldVisuals[target]
	if sh ~= nil then
		if sh.Parent ~= nil then
			sh:Destroy()
		end
		shieldVisuals[target] = nil
	end
end

local function resolveStyleVisuals(target: Player, inMatch: boolean): (Color3, Color3, string, string, string)
	local isSuper = inMatch and target:GetAttribute("IsSuper") == true
	local role = target:GetAttribute("MatchRole")
	if inMatch and role == "Killer" then
		local killerId = tostring(target:GetAttribute("KillerId") or "OriginalX")
		if killerId == "Mimic" and target:GetAttribute("MimicForm") == "TrueForm" then
			return Color3.fromRGB(238, 18, 48), Color3.fromRGB(36, 8, 48), "Mythic", "Mimic_TrueForm", "Killer"
		end
		local cfg = GameConfigs.CharacterAuras[killerId]
		local p = if cfg then cfg.Primary else Color3.fromRGB(235, 34, 58)
		local s = if cfg then cfg.Secondary else Color3.fromRGB(255, 120, 140)
		return p, s, "Epic", killerId, "Killer"
	end

	local styleId = tostring(
		(if inMatch then target:GetAttribute("StyleId") else nil)
			or target:GetAttribute("EquippedStyle")
			or GameConfigs.Data.StarterStyles[1]
			or "TwinTail_Default"
	)
	local styleDef = GameConfigs.Styles[styleId]
	local heroId = tostring(
		(if inMatch then target:GetAttribute("HeroId") else nil)
			or target:GetAttribute("EquippedStyleHero")
			or (if styleDef then styleDef.Hero else "Speedster")
	)
	local rarity = tostring(
		(if inMatch then target:GetAttribute("StyleRarity") else nil)
			or target:GetAttribute("EquippedStyleRarity")
			or (if styleDef then styleDef.Rarity else "Common")
	)
	local auraCfg = GameConfigs.CharacterAuras[heroId]
	local primary = if auraCfg then auraCfg.Primary else Color3.fromRGB(72, 224, 255)
	local secondary = if auraCfg then auraCfg.Secondary else Color3.fromRGB(190, 245, 255)

	-- Bespoke signature Mythic / Hyper palettes
	if styleId == "Project50_Default" then
		primary = Color3.fromRGB(255, 198, 52)
		secondary = Color3.fromRGB(232, 34, 62)
	end

	if isSuper then
		if styleId == "Overdrive_Default" then
			return Color3.fromRGB(80, 255, 236), Color3.fromRGB(255, 70, 200), "Hyper", styleId, "Super"
		elseif styleId == "Project50_Default" then
			return Color3.fromRGB(255, 218, 72), Color3.fromRGB(255, 58, 72), "Mythic", styleId, "Super"
		end
		return Color3.fromRGB(255, 224, 64), Color3.fromRGB(255, 252, 200), "Legendary", styleId, "Super"
	end

	return primary, secondary, rarity, styleId, heroId
end

local function makeHaloRing(name: string, radius: number, color: Color3, transparency: number, parent: Instance): BasePart
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(0.16, radius * 2, radius * 2)
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Transparency = transparency
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function buildLobbyAura(target: Player, root: BasePart, primary: Color3, secondary: Color3, rarity: string, styleId: string, lowVFX: boolean)
	clearLobbyAura(target)
	local vfxFolder = getClientVFXFolder()
	local key = `L:{styleId}:{rarity}:{lowVFX}`
	local instances: { Instance } = {}
	local rings: { { Part: BasePart, Speed: number, YOffset: number } } = {}
	local shards: { { Part: BasePart, Radius: number, Height: number, Speed: number, Phase: number, Tilt: number } } = {}

	local att = Instance.new("Attachment")
	att.Name = "LobbyAuraAttachment"
	att.Parent = root
	table.insert(instances, att)

	local rank = if rarity == "Hyper" then 6
		elseif rarity == "Mythic" then 5
		elseif rarity == "Legendary" then 4
		elseif rarity == "Epic" then 3
		elseif rarity == "Rare" then 2
		else 1

	-- Tier 1..5 escalating primary particle aura
	local baseEmitter = Instance.new("ParticleEmitter")
	baseEmitter.Name = "LobbyAuraCore"
	baseEmitter.Color = if rank == 1
		then ColorSequence.new(primary)
		elseif rank >= 5 then ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 6, 20)),
			ColorSequenceKeypoint.new(0.35, primary),
			ColorSequenceKeypoint.new(0.8, secondary),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
		})
		else ColorSequence.new(primary, secondary)
	baseEmitter.LightEmission = if rank >= 3 then 0.96 else 0.72
	baseEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.22 + rank * 0.08),
		NumberSequenceKeypoint.new(0.5, 0.18 + rank * 0.09),
		NumberSequenceKeypoint.new(1, 0),
	})
	baseEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, if rank >= 4 then 0.14 else 0.34),
		NumberSequenceKeypoint.new(1, 1),
	})
	baseEmitter.Lifetime = NumberRange.new(0.55, 0.85 + rank * 0.14)
	baseEmitter.Speed = NumberRange.new(1.2 + rank * 0.4, 2.4 + rank * 0.85)
	baseEmitter.SpreadAngle = Vector2.new(180, 180)
	baseEmitter.Acceleration = Vector3.new(0, 2.8 + rank * 1.1, 0)
	baseEmitter.Rate = math.max(4, math.floor((5 + rank * 6) * (if lowVFX then 0.45 else 1)))
	baseEmitter.Parent = att
	table.insert(instances, baseEmitter)

	-- Soft rim PointLight scaling cleanly by rarity
	if not lowVFX or rank >= 4 then
		local light = Instance.new("PointLight")
		light.Name = "LobbyAuraLight"
		light.Color = primary
		light.Range = 8 + rank * 2.8
		light.Brightness = 0.65 + rank * 0.32
		light.Shadows = false
		light.Parent = att
		table.insert(instances, light)
	end

	-- Tier 2+ (Rare / Epic / Legendary / Mythic): Glowing floor halo ring
	if rank >= 2 and not lowVFX then
		local r1 = makeHaloRing("AuraHalo1", 2.3 + rank * 0.28, primary, if rank >= 4 then 0.58 else 0.74, vfxFolder)
		table.insert(instances, r1)
		table.insert(rings, { Part = r1, Speed = 1.4, YOffset = -2.65 })
	end

	-- Tier 3+ (Epic / Legendary / Mythic): Secondary crackling spark / ember layer
	if rank >= 3 and not lowVFX then
		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "LobbyAuraSparks"
		sparks.Color = ColorSequence.new(secondary, Color3.fromRGB(255, 255, 255))
		sparks.LightEmission = 1
		sparks.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.16 + (rank - 2) * 0.05),
			NumberSequenceKeypoint.new(1, 0),
		})
		sparks.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		})
		sparks.Lifetime = NumberRange.new(0.35, 0.75)
		sparks.Speed = NumberRange.new(3.5, 7.0 + rank)
		sparks.SpreadAngle = Vector2.new(180, 180)
		sparks.Drag = 3.5
		sparks.Rate = 6 + rank * 4
		sparks.Parent = att
		table.insert(instances, sparks)
	end

	-- Tier 4+ (Legendary / Mythic): Counter-rotating outer glyph ring + rising flare crown!
	if rank >= 4 and not lowVFX then
		local r2 = makeHaloRing(
			"AuraHalo2",
			3.8 + (rank - 4) * 0.5,
			if rank >= 5 then Color3.fromRGB(14, 6, 22) else secondary,
			if rank >= 5 then 0.42 else 0.68,
			vfxFolder
		)
		table.insert(instances, r2)
		table.insert(rings, { Part = r2, Speed = -2.2, YOffset = -2.72 })
	end

	-- Tier 5 (MYTHIC EXCLUSIVE!): 4 orbiting 3D Chaos/Glitch Rift Shards + Singularity vortex!
	if rank >= 5 and not lowVFX then
		local isFatal = false
		for i = 1, 4 do
			local shard = Instance.new("Part")
			shard.Name = `MythicShard_{i}`
			shard.Size = if isFatal then Vector3.new(0.42, 0.92, 0.42) else Vector3.new(0.48, 1.05, 0.48)
			shard.Material = Enum.Material.Neon
			shard.Color = if i % 2 == 1 then primary else (if isFatal then Color3.fromRGB(16, 6, 22) else secondary)
			shard.Transparency = 0.12
			shard.Anchored = true
			shard.CanCollide = false
			shard.CanQuery = false
			shard.CanTouch = false
			shard.CastShadow = false
			shard.Parent = vfxFolder
			table.insert(instances, shard)
			table.insert(shards, {
				Part = shard,
				Radius = 3.25 + (i % 2) * 0.55,
				Height = (i - 2.5) * 0.65,
				Speed = if i % 2 == 1 then 2.6 else -2.1,
				Phase = (i / 4) * math.pi * 2,
				Tilt = if i % 2 == 1 then 0.35 else -0.35,
			})
		end
	end

	-- Signature layer: every non-Common style has one of its own.
	local motif = StyleAuraMotifs.Build(styleId, nil, root, primary, secondary, lowVFX, vfxFolder)
	if motif ~= nil then
		for _, inst in motif.Instances do
			table.insert(instances, inst)
		end
	end

	lobbyAuras[target] = {
		Key = key,
		Root = root,
		Rarity = rarity,
		Instances = instances,
		Rings = rings,
		Shards = shards,
		Motif = motif,
	}
end

local function buildMatchTrail(target: Player, root: BasePart, primary: Color3, secondary: Color3, rarity: string, styleId: string, lowVFX: boolean)
	clearMatchTrail(target)
	local key = `M:{styleId}:{rarity}:{lowVFX}:{target:GetAttribute("IsSuper") == true}`
	local instances: { Instance } = {}
	local trails: { Trail } = {}
	local helixAtts: { { Top: Attachment, Bot: Attachment, Phase: number, Radius: number } } = {}
	local wakeEmitter: ParticleEmitter? = nil
	local glowLight: PointLight? = nil

	local rank = if rarity == "Hyper" then 6
		elseif rarity == "Mythic" then 5
		elseif rarity == "Legendary" then 4
		elseif rarity == "Epic" then 3
		elseif rarity == "Rare" then 2
		else 1

	local function addRibbon(name: string, halfH: number, colSeq: ColorSequence, life: number, trans0: number, lightEm: number): Trail
		local a0 = Instance.new("Attachment")
		a0.Name = `{name}_Top`
		a0.Position = Vector3.new(0, halfH, 0)
		a0.Parent = root
		local a1 = Instance.new("Attachment")
		a1.Name = `{name}_Bot`
		a1.Position = Vector3.new(0, -halfH, 0)
		a1.Parent = root

		local tr = Instance.new("Trail")
		tr.Name = name
		tr.Attachment0 = a0
		tr.Attachment1 = a1
		tr.Color = colSeq
		tr.Lifetime = life
		tr.MinLength = 0.12
		tr.LightEmission = lightEm
		tr.FaceCamera = true
		tr.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, trans0),
			NumberSequenceKeypoint.new(0.65, math.min(0.88, trans0 + 0.42)),
			NumberSequenceKeypoint.new(1, 1),
		})
		tr.WidthScale = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0.08),
		})
		tr.Enabled = false
		tr.Parent = root
		table.insert(instances, a0)
		table.insert(instances, a1)
		table.insert(instances, tr)
		table.insert(trails, tr)
		return tr
	end

	-- Tier 1..5 Main Light Ribbon
	local outerColor = if rank == 1
		then ColorSequence.new(primary)
		elseif rank >= 5 then ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 6, 20)),
			ColorSequenceKeypoint.new(0.28, primary),
			ColorSequenceKeypoint.new(0.75, secondary),
			ColorSequenceKeypoint.new(1, primary),
		})
		else ColorSequence.new(primary, secondary)

	addRibbon(
		"MatchTrailOuter",
		0.72 + rank * 0.18,
		outerColor,
		0.24 + rank * 0.06,
		math.max(0.12, 0.48 - rank * 0.08),
		if rank >= 2 then 0.94 else 0.65
	)

	-- Tier 3+ (Epic / Legendary / Mythic): Sharp white-hot inner plasma core filament!
	if rank >= 3 and not lowVFX then
		addRibbon(
			"MatchTrailCore",
			0.26 + (rank - 3) * 0.08,
			ColorSequence.new(Color3.fromRGB(255, 255, 255), secondary),
			0.20 + rank * 0.04,
			0.08,
			1.0
		)
	end

	-- Tier 5 (MYTHIC EXCLUSIVE!): Live 3D Double-Helix weaving ribbons!
	if rank >= 5 and not lowVFX then
		for hIdx = 1, 2 do
			local phase = (hIdx - 1) * math.pi
			local topA = Instance.new("Attachment")
			topA.Name = `MythicHelix{hIdx}_A`
			topA.Position = Vector3.new(1.1, 0.2, 0)
			topA.Parent = root
			local botA = Instance.new("Attachment")
			botA.Name = `MythicHelix{hIdx}_B`
			botA.Position = Vector3.new(1.1, -0.2, 0)
			botA.Parent = root

			local hTrail = Instance.new("Trail")
			hTrail.Name = `MythicHelixTrail_{hIdx}`
			hTrail.Attachment0 = topA
			hTrail.Attachment1 = botA
			hTrail.Color = if hIdx == 1
				then ColorSequence.new(primary, Color3.fromRGB(255, 255, 255))
				else ColorSequence.new(Color3.fromRGB(18, 6, 24), secondary)
			hTrail.Lifetime = 0.48
			hTrail.MinLength = 0.08
			hTrail.LightEmission = if hIdx == 1 then 1.0 else 0.7
			hTrail.FaceCamera = true
			hTrail.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.05),
				NumberSequenceKeypoint.new(1, 1),
			})
			hTrail.WidthScale = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1.0),
				NumberSequenceKeypoint.new(1, 0.05),
			})
			hTrail.Enabled = false
			hTrail.Parent = root

			table.insert(instances, topA)
			table.insert(instances, botA)
			table.insert(instances, hTrail)
			table.insert(trails, hTrail)
			table.insert(helixAtts, { Top = topA, Bot = botA, Phase = phase, Radius = 1.25 })
		end
	end

	-- Tier 3+ Spark / Stardust / Rift Wake Emitter while running!
	if rank >= 3 and not lowVFX then
		local wakeAtt = Instance.new("Attachment")
		wakeAtt.Name = "MatchTrailWakeAtt"
		wakeAtt.Position = Vector3.new(0, -1.2, 0.6)
		wakeAtt.Parent = root
		local em = Instance.new("ParticleEmitter")
		em.Name = "MatchTrailWake"
		em.Color = ColorSequence.new(primary, secondary)
		em.LightEmission = 1
		em.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.22 + (rank - 2) * 0.09),
			NumberSequenceKeypoint.new(1, 0),
		})
		em.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(1, 1),
		})
		em.Lifetime = NumberRange.new(0.28, 0.45 + (rank - 2) * 0.1)
		em.Speed = NumberRange.new(1.5, 4.5)
		em.SpreadAngle = Vector2.new(65, 65)
		em.Rate = if rank >= 5 then 32 elseif rank == 4 then 20 else 10
		em.Enabled = false
		em.Parent = wakeAtt
		table.insert(instances, wakeAtt)
		table.insert(instances, em)
		wakeEmitter = em
	end

	if rank >= 4 and not lowVFX then
		local gl = Instance.new("PointLight")
		gl.Name = "MatchTrailLight"
		gl.Color = primary
		gl.Range = 11 + (rank - 3) * 3
		gl.Brightness = 0
		gl.Shadows = false
		gl.Parent = root
		table.insert(instances, gl)
		glowLight = gl
	end

	-- In the match only the Super shows its signature (survivors stay low-key, killers run clean).
	local motif: StyleAuraMotifs.Motif? = nil
	if target:GetAttribute("IsSuper") == true then
		motif = StyleAuraMotifs.Build(styleId, nil, root, primary, secondary, lowVFX, getClientVFXFolder())
		if motif ~= nil then
			for _, inst in motif.Instances do
				table.insert(instances, inst)
			end
		end
	end

	matchTrails[target] = {
		Key = key,
		Root = root,
		Rarity = rarity,
		Motif = motif,
		IsMythicOrSuper = rank >= 5,
		Instances = instances,
		Trails = trails,
		HelixAtts = helixAtts,
		WakeEmitter = wakeEmitter,
		GlowLight = glowLight,
	}
end

local function syncCharacterAura(target: Player)
	local character = target.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root == nil or not root:IsA("BasePart") then
		clearCharacterAura(target)
		return
	end

	local inMatch = target:GetAttribute("InMatch") == true
	local inMenu = target:GetAttribute("InMainMenu") == true
	local stealthed = target:GetAttribute("KillerStealth") == true
	local healthState = target:GetAttribute("HealthState")
	local alive = healthState ~= "Eliminated" and healthState ~= "Escaped" and healthState ~= "Cocooned"
	local lowVFX = SettingsController.GetBool("LowVFX", false)

	local primary, secondary, rarity, styleId = resolveStyleVisuals(target, inMatch)

	if not inMatch then
		-- LOBBY MODE: 5-tier Rarity Aura around clean avatar (NO accessories!), no match trail
		clearMatchTrail(target)
		if inMenu then
			clearLobbyAura(target)
		else
			local wantKey = `L:{styleId}:{rarity}:{lowVFX}`
			local cur = lobbyAuras[target]
			if cur == nil or cur.Root ~= root or cur.Key ~= wantKey then
				buildLobbyAura(target, root, primary, secondary, rarity, styleId, lowVFX)
			end
		end
	else
		-- MATCH MODE: Static Lobby Aura OFF -> 5-tier Rarity Movement Light Trail!
		clearLobbyAura(target)
		-- Killers run clean: no aura and no movement trail at all.
		if stealthed or not alive or target:GetAttribute("MatchRole") == "Killer" then
			clearMatchTrail(target)
		else
			local wantKey = `M:{styleId}:{rarity}:{lowVFX}:{target:GetAttribute("IsSuper") == true}`
			local cur = matchTrails[target]
			if cur == nil or cur.Root ~= root or cur.Key ~= wantKey then
				buildMatchTrail(target, root, primary, secondary, rarity, styleId, lowVFX)
			end
		end
	end

	-- Energy Shield / Kinetic Barrier visual dome when active in match!
	local shieldUntil = target:GetAttribute("EnergyShieldUntil")
	local shieldHits = target:GetAttribute("EnergyShieldHits")
	local hasShield = inMatch and alive and type(shieldUntil) == "number" and workspace:GetServerTimeNow() < shieldUntil and type(shieldHits) == "number" and shieldHits > 0
	if hasShield then
		local dome = shieldVisuals[target]
		if dome == nil or dome.Parent ~= root then
			if dome ~= nil then dome:Destroy() end
			local sphere = Instance.new("Part")
			sphere.Name = "EnergyShieldDome"
			sphere.Shape = Enum.PartType.Ball
			sphere.Size = Vector3.new(7.2, 7.2, 7.2)
			sphere.Material = Enum.Material.ForceField
			sphere.Color = primary
			sphere.Transparency = 0.35
			sphere.CanCollide = false
			sphere.CanQuery = false
			sphere.CanTouch = false
			sphere.Massless = true
			sphere.CastShadow = false
			sphere.CFrame = root.CFrame
			sphere.Parent = root
			local wc = Instance.new("WeldConstraint")
			wc.Part0 = root
			wc.Part1 = sphere
			wc.Parent = sphere
			shieldVisuals[target] = sphere
		end
	elseif shieldVisuals[target] ~= nil then
		shieldVisuals[target]:Destroy()
		shieldVisuals[target] = nil
	end
end

-- Per-frame update for Lobby 3D Aura rings/Mythic orbiting shards & Match movement-driven Light Trails + 3D Helix!
-- Overdrive is a robot: its Super form flies on two thrusters in its upper back. Jets of
-- flame that grow with speed and flare in the air, drawn for every Overdrive on screen.
type ThrusterRig = { Root: BasePart, Emitters: { ParticleEmitter }, Attachments: { Attachment }, Light: PointLight }
local thrusterRigs: { [Model]: ThrusterRig } = {}
local THRUSTER_CORE = Color3.fromRGB(80, 255, 236)
local THRUSTER_EDGE = Color3.fromRGB(255, 70, 200)

local function buildThrusterRig(root: BasePart): ThrusterRig
	local rig: ThrusterRig = { Root = root, Emitters = {}, Attachments = {}, Light = Instance.new("PointLight") }
	for _, side in { -1, 1 } do
		-- Behind the shoulder blades (characters face -Z), nozzles tilted back and down.
		local nozzle = Instance.new("Attachment")
		nozzle.Name = "OverdriveThruster"
		nozzle.CFrame = CFrame.new(side * 0.42, 0.95, 0.7) * CFrame.Angles(math.rad(37), 0, 0)
		nozzle.Parent = root
		local flame = Instance.new("ParticleEmitter")
		flame.Name = "ThrusterFlame"
		flame.Texture = "rbxasset://textures/particles/fire_main.dds"
		flame.EmissionDirection = Enum.NormalId.Back
		flame.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(0.3, THRUSTER_CORE),
			ColorSequenceKeypoint.new(1, THRUSTER_EDGE),
		})
		flame.LightEmission = 1
		flame.Lifetime = NumberRange.new(0.12, 0.2)
		flame.SpreadAngle = Vector2.new(5, 5)
		flame.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.6, 0.4),
			NumberSequenceKeypoint.new(1, 1),
		})
		flame.Rate = 0
		flame.Parent = nozzle
		table.insert(rig.Attachments, nozzle)
		table.insert(rig.Emitters, flame)
	end
	rig.Light.Color = THRUSTER_CORE
	rig.Light.Range = 9
	rig.Light.Shadows = false
	rig.Light.Parent = rig.Attachments[1]
	return rig
end

local function destroyThrusterRig(rig: ThrusterRig)
	for _, nozzle in rig.Attachments do
		nozzle:Destroy()
	end
end

local function updateOverdriveThrusters()
	local seen: { [Model]: boolean } = {}
	local lowVfx = SettingsController.GetBool("LowVFX", false)
	for _, other in Players:GetPlayers() do
		local char = other.Character
		if char == nil or char:GetAttribute("MorphArchetype") ~= "Overdrive" then
			continue
		end
		local root = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if root == nil or not root:IsA("BasePart") or hum == nil or hum.Health <= 0 then
			continue
		end
		seen[char] = true
		local rig = thrusterRigs[char]
		if rig ~= nil and rig.Root ~= root then
			destroyThrusterRig(rig)
			rig = nil
		end
		if rig == nil then
			rig = buildThrusterRig(root)
			thrusterRigs[char] = rig
		end
		local vel = root.AssemblyLinearVelocity
		local hSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude
		local airborne = hum.FloorMaterial == Enum.Material.Air
		local power = math.clamp(0.3 + hSpeed / 55 + (if airborne then 0.35 + math.max(vel.Y, 0) / 60 else 0), 0.3, 1.5)
		local flicker = 0.9 + math.random() * 0.2
		for _, flame in rig.Emitters do
			flame.Rate = (40 + power * 110) * (if lowVfx then 0.4 else 1)
			flame.Speed = NumberRange.new(7 + power * 9, 10 + power * 14)
			flame.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, (0.32 + power * 0.28) * flicker),
				NumberSequenceKeypoint.new(1, 0.04),
			})
		end
		rig.Light.Brightness = (0.6 + power * 1.1) * flicker
	end
	for char, rig in thrusterRigs do
		if not seen[char] then
			destroyThrusterRig(rig)
			thrusterRigs[char] = nil
		end
	end
end

local function updateAurasAndTrails()
	local t = os.clock()

	for plr, rig in lobbyAuras do
		if plr.Parent == nil or rig.Root.Parent == nil then
			clearLobbyAura(plr)
		else
			local basePos = rig.Root.Position
			for _, ring in rig.Rings do
				if ring.Part.Parent ~= nil then
					local pulse = 1 + math.sin(t * 3.5 + ring.Speed) * 0.06
					ring.Part.CFrame = CFrame.new(basePos + Vector3.new(0, ring.YOffset, 0))
						* CFrame.Angles(0, t * ring.Speed, math.rad(90))
					ring.Part.Transparency = math.clamp(0.48 + math.sin(t * 4) * 0.12, 0.25, 0.85) * pulse
				end
			end
			for _, shard in rig.Shards do
				if shard.Part.Parent ~= nil then
					local a = t * shard.Speed + shard.Phase
					local localOff = Vector3.new(math.cos(a) * shard.Radius, shard.Height + math.sin(t * 3.2 + shard.Phase) * 0.35, math.sin(a) * shard.Radius)
					local tilted = CFrame.Angles(shard.Tilt, 0, shard.Tilt * 0.6):VectorToWorldSpace(localOff)
					shard.Part.CFrame = CFrame.new(basePos + tilted) * CFrame.Angles(t * 2.2, -a, t * 1.6)
				end
			end
			if rig.Motif ~= nil then
				rig.Motif.Update(t)
			end
		end
	end

	for plr, rig in matchTrails do
		if plr.Parent == nil or rig.Root.Parent == nil then
			clearMatchTrail(plr)
		else
			if rig.Motif ~= nil then
				rig.Motif.Update(t)
			end
			local vel = rig.Root.AssemblyLinearVelocity
			local speed = Vector3.new(vel.X, 0, vel.Z).Magnitude
			local moving = speed > 4.5 or math.abs(vel.Y) > 10
			local fast = speed > 24 or plr:GetAttribute("IsSuper") == true
			for _, tr in rig.Trails do
				if tr.Parent ~= nil then
					tr.Enabled = moving
				end
			end
			if rig.WakeEmitter ~= nil and rig.WakeEmitter.Parent ~= nil then
				rig.WakeEmitter.Enabled = fast
			end
			if rig.GlowLight ~= nil and rig.GlowLight.Parent ~= nil then
				rig.GlowLight.Brightness = if fast then 1.45 elseif moving then 0.75 else 0
			end
			if moving and #rig.HelixAtts > 0 then
				-- Real-time 3D Double-Helix oscillation around runner's body!
				for _, hx in rig.HelixAtts do
					local a = t * 13.5 + hx.Phase
					local ox = math.cos(a) * hx.Radius
					local oy = math.sin(a) * hx.Radius
					hx.Top.Position = Vector3.new(ox, oy + 0.18, 0.4)
					hx.Bot.Position = Vector3.new(ox, oy - 0.18, 0.4)
				end
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Anime particle layer (ReplicatedStorage.AnimeVFX) on top of the simple shapes below
--------------------------------------------------------------------------------

type AnimeLayer = { Name: string, Color: Color3?, Scale: number?, Amount: number?, Skip: { string }? }

local ANIME_CRIMSON = Color3.fromRGB(235, 30, 50)
local ANIME_GOLD = Color3.fromRGB(255, 205, 60)
local ANIME_CYAN = Color3.fromRGB(80, 225, 255)
local ANIME_VIOLET = Color3.fromRGB(165, 55, 235)

local ANIME_LAYERS: { [string]: { AnimeLayer } } = {
	RingPickup = { { Name = "SmallHit", Color = ANIME_GOLD, Scale = 0.45 } },
	RingHit = { { Name = "HeavyImpact" }, { Name = "SmallHit", Scale = 0.8 } },
	Down = { { Name = "Pull", Color = ANIME_CRIMSON }, { Name = "HeavyImpact", Scale = 1.3 } },
	Cocoon = { { Name = "Shockwave", Scale = 0.6 } },
	CocoonRescue = { { Name = "Parry", Color = ANIME_CYAN }, { Name = "Heal", Color = ANIME_CYAN, Scale = 0.6 } },
	KillerSwing = { { Name = "SlashHit", Color = ANIME_CRIMSON, Scale = 0.7, Amount = 0.6 } },
	AltarKick = { { Name = "GuardBreak", Color = ANIME_CRIMSON } },
	AltarCompleted = { { Name = "Crush", Color = ANIME_CRIMSON, Scale = 1.4 }, { Name = "Shockwave", Color = ANIME_GOLD } },
	SuperTransform = { { Name = "Crush", Scale = 1.8 }, { Name = "Shockwave", Color = ANIME_GOLD, Scale = 1.4 } },
	SuperHit = { { Name = "Punch", Color = ANIME_GOLD }, { Name = "SmallHit" } },
	SuperDamaged = { { Name = "HeavyImpact", Color = ANIME_CRIMSON }, { Name = "SlashHit", Color = ANIME_GOLD, Scale = 0.9 } },
	ChaosBurst = { { Name = "Crush", Scale = 1.2 } },
	AuraDash = { { Name = "Pull", Color = ANIME_GOLD, Scale = 0.8 } },
	StunnerBash = { { Name = "GuardBreak" } },
	TelekineticWave = { { Name = "Shockwave", Color = ANIME_CYAN } },
	KillerStunned = { { Name = "SwordSparks", Color = ANIME_GOLD } },
	VoidShockwave = { { Name = "Shockwave", Scale = 1.3 }, { Name = "Pull", Color = ANIME_VIOLET } },
	JuggernautShell = { { Name = "Parry", Color = ANIME_VIOLET } },
	SnareTriggered = { { Name = "SmallHit" } },
	CounterParry = { { Name = "Parry", Color = ANIME_CYAN }, { Name = "SwordSparks" } },
	ShieldBlock = { { Name = "BlockBreak", Color = ANIME_CYAN } },
	CrimsonPursuitImpact = { { Name = "HeavyImpact", Scale = 1.5 }, { Name = "Pull", Color = ANIME_CRIMSON } },
	BlackSunSlam = { { Name = "Crush", Color = ANIME_VIOLET, Scale = 1.3 } },
	-- No "Flare" (a huge glowing ball) or "Wind1" (stacked discs): the owner removed those, 2026-12-11.
	AwakenReady = { { Name = "Charge", Scale = 1.5, Amount = 3, Skip = { "Flare", "Wind1" } } },
}

local function playAnimeLayers(layers: { AnimeLayer }, position: Vector3)
	for _, layer in layers do
		AnimeVFX.Play(layer.Name, position, { Color = layer.Color, Scale = layer.Scale, Amount = layer.Amount, Skip = layer.Skip })
	end
end

local function playAnimeFor(effectType: string, position: Vector3, data: { [string]: any }?)
	local fixed = ANIME_LAYERS[effectType]
	if fixed ~= nil then
		playAnimeLayers(fixed, position)
		return
	end
	local color = if data and typeof(data.Color) == "Color3" then data.Color :: Color3 else nil
	if effectType == "KillerSurge" then
		AnimeVFX.Play("Pull", position, { Color = color or ANIME_CRIMSON })
	elseif effectType == "HeroAbility" then
		local abilityId = if data and type(data.AbilityId) == "string" then data.AbilityId else ""
		local col = color or ANIME_CYAN
		if abilityId == "HealPulse" then
			AnimeVFX.Play("Heal", position, { Color = col })
		elseif abilityId == "GuardBash" or abilityId == "EarthquakeSlam" then
			AnimeVFX.Play("GuardBreak", position, { Color = col, Scale = 1.2 })
		else
			AnimeVFX.Play("Parry", position, { Color = col })
		end
	end
end

-- Chosen in Super form wears an anime flame aura: per-hero colours (GameConfigs.SuperAnimeAuras),
-- otherwise the style's primary colour.
local superAnimeAuras: { [Player]: { () -> () } } = {}

local function syncSuperAnimeAura(target: Player)
	local stops = superAnimeAuras[target]
	if stops ~= nil then
		superAnimeAuras[target] = nil
		for _, stop in stops do
			stop()
		end
	end
	if target.Parent == nil or target:GetAttribute("InMatch") ~= true or target:GetAttribute("IsSuper") ~= true then
		return
	end
	local character = target.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root == nil or not root:IsA("BasePart") then
		return
	end
	local heroId = target:GetAttribute("HeroId")
	local layers = if type(heroId) == "string" then GameConfigs.SuperAnimeAuras[heroId] else nil
	local started = {}
	if layers ~= nil then
		for _, layer in layers do
			table.insert(started, AnimeVFX.Attach("AuraBurst", root, { Color = layer.Color, Dark = layer.Dark, Amount = layer.Amount, Scale = 1.5 }))
		end
	else
		local primary = resolveStyleVisuals(target, true)
		table.insert(started, AnimeVFX.Attach("AuraBurst", root, { Color = primary, Scale = 1.5 }))
	end
	superAnimeAuras[target] = started
end

local function watchPlayerForTrails(target: Player)
	target.AttributeChanged:Connect(function(name: string)
		if name == "HealthState" or name == "InMatch" or name == "InMainMenu" then
			syncInjuredTrail(target)
			syncCharacterAura(target)
			if name == "InMatch" then
				syncSuperAnimeAura(target)
			end
		elseif name == "IsSuper" then
			syncCharacterAura(target)
			syncSuperAnimeAura(target)
		elseif
			name == "HeroId"
			or name == "KillerId"
			or name == "StyleId"
			or name == "StyleRarity"
			or name == "EquippedStyle"
			or name == "EquippedStyleHero"
			or name == "EquippedStyleRarity"
			or name == "KillerStealth"
			or name == "EnergyShieldUntil"
			or name == "EnergyShieldHits"
		then
			syncCharacterAura(target)
		end
	end)
	target.CharacterAdded:Connect(function(character: Model)
		character:WaitForChild("HumanoidRootPart", 5)
		syncInjuredTrail(target)
		syncCharacterAura(target)
		syncSuperAnimeAura(target)
	end)
	syncInjuredTrail(target)
	syncCharacterAura(target)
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
			local killerRadiusMult = killer:GetAttribute("TerrorRadiusMultiplier")
			if type(killerRadiusMult) == "number" and killerRadiusMult > 0 then
				mult *= killerRadiusMult
			end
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
	local cinematic = cinematicVignette
	if cinematic ~= nil then
		-- the TV-room menu has its own CRT vignette
		cinematic.Visible = not inMenu
		cinematic.ImageTransparency = if inMatch then CINEMATIC_VIGNETTE_MATCH else CINEMATIC_VIGNETTE_LOBBY
	end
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

		local ambientEdge = 0 -- the cinematic vignette below carries the resting edge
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

local EMERALD_SPECS = {
	{ Name = "Emerald_Red", Color = Color3.fromRGB(255, 42, 58) },
	{ Name = "Emerald_Blue", Color = Color3.fromRGB(48, 130, 255) },
	{ Name = "Emerald_Yellow", Color = Color3.fromRGB(255, 225, 45) },
	{ Name = "Emerald_Green", Color = Color3.fromRGB(45, 235, 110) },
	{ Name = "Emerald_Cyan", Color = Color3.fromRGB(55, 240, 255) },
	{ Name = "Emerald_Purple", Color = Color3.fromRGB(185, 65, 255) },
	{ Name = "Emerald_White", Color = Color3.fromRGB(245, 250, 255) },
}

-- Variant A: All 7 Chaos Emeralds launch physically off their 7 Angel Island Altars with bright
-- colored trails across the sky, swoop into orbit around the Chosen One, and converge inward!
local function playSuperEmeraldOrbitVFX(startPos: Vector3, data: { [string]: any }?)
	local targetUserId = if data and type(data.UserId) == "number" then data.UserId else 0
	local duration = if data and type(data.Duration) == "number" then data.Duration else 1.75
	local liftY = if data and type(data.LiftY) == "number" then data.LiftY else 7.0
	local targetPlayer = if targetUserId ~= 0 then Players:GetPlayerByUserId(targetUserId) else nil

	-- Resolve the 7 launch origins from server-sent AltarOrigins (safe under StreamingEnabled) + local workspace fallback
	local originByName: { [string]: Vector3 } = {}
	if data ~= nil and type(data.AltarOrigins) == "table" then
		for name, pos in data.AltarOrigins :: { [string]: any } do
			if typeof(pos) == "Vector3" then
				originByName[name] = pos
			end
		end
	end
	local altarsFolder = workspace:FindFirstChild(GameConfigs.World.Altars)
	if altarsFolder ~= nil then
		for _, altar in altarsFolder:GetChildren() do
			local emName = altar:GetAttribute("EmeraldName")
			local core = if altar:IsA("Model")
				then (altar.PrimaryPart or altar:FindFirstChild("EmeraldCore"))
				elseif altar:IsA("BasePart") then altar
				else nil
			if type(emName) == "string" and originByName[emName] == nil and core ~= nil and core:IsA("BasePart") then
				originByName[emName] = core.Position
			end
		end
	end

	play2D(SOUNDS.SuperRise, 0.72, 0.94, busSFX)
	triggerMusicDuck(0.56, duration + 1.0)
	spawnRing(CFrame.new(startPos + Vector3.new(0, 0.5, 0)), Color3.fromRGB(255, 225, 85), 14, 0.55, 0.38)

	local container = Instance.new("Folder")
	container.Name = "SuperEmeraldOrbitVFX"
	container.Parent = getClientVFXFolder()

	local repProps = ReplicatedStorage:FindFirstChild("WorldProps")
	local emFolder = if repProps then repProps:FindFirstChild("ChaosEmeralds") else nil

	local gems: { BasePart } = {}
	local gemOrigins: { Vector3 } = {}
	local gemBaseSizes: { Vector3 } = {}
	for idx, spec in EMERALD_SPECS do
		local tmpl = if emFolder then emFolder:FindFirstChild(spec.Name) else nil
		local gem: BasePart
		if tmpl ~= nil and tmpl:IsA("BasePart") then
			gem = tmpl:Clone()
			gem.Size = tmpl.Size * 1.15
		else
			local fallback = Instance.new("Part")
			fallback.Shape = Enum.PartType.Ball
			fallback.Size = Vector3.new(1.5, 1.5, 1.5)
			fallback.Material = Enum.Material.Neon
			fallback.Color = spec.Color
			gem = fallback
		end
		gem.Name = `Orbit_{spec.Name}`
		gem.Anchored = true
		gem.CanCollide = false
		gem.CanQuery = false
		gem.CanTouch = false
		gem.CastShadow = false
		gem.Material = Enum.Material.Neon
		gem.Color = spec.Color
		gem.Transparency = 0

		local originPos = originByName[spec.Name]
		if originPos == nil then
			local fallbackAng = ((idx - 1) / 7) * math.pi * 2
			originPos = startPos + Vector3.new(math.cos(fallbackAng) * 55, 18, math.sin(fallbackAng) * 55)
		end
		gem.CFrame = CFrame.new(originPos)
		gem.Parent = container

		-- Launch sonic-ring burst right above each Angel Island altar stand!
		spawnRing(CFrame.new(originPos + Vector3.new(0, 0.6, 0)), spec.Color, 10.5, 0.45, 0.38)

		-- Long vibrant comet trail so all 7 colored Chaos Emeralds streak dramatically across the night sky!
		local a0 = Instance.new("Attachment")
		a0.Position = Vector3.new(0, 0.65, 0)
		a0.Parent = gem
		local a1 = Instance.new("Attachment")
		a1.Position = Vector3.new(0, -0.65, 0)
		a1.Parent = gem
		local trail = Instance.new("Trail")
		trail.Attachment0 = a0
		trail.Attachment1 = a1
		trail.Color = ColorSequence.new(spec.Color, Color3.new(1, 1, 1))
		trail.LightEmission = 1
		trail.Lifetime = 0.72
		trail.WidthScale = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.0),
			NumberSequenceKeypoint.new(0.65, 0.65),
			NumberSequenceKeypoint.new(1, 0),
		})
		trail.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(1, 1),
		})
		trail.Parent = gem

		if gem:FindFirstChildOfClass("PointLight") == nil then
			local pl = Instance.new("PointLight")
			pl.Color = spec.Color
			pl.Brightness = 2.6
			pl.Range = 22
			pl.Parent = gem
		end

		table.insert(gems, gem)
		table.insert(gemOrigins, originPos)
		table.insert(gemBaseSizes, gem.Size)
	end

	-- Rising golden aura sparks around the curled character
	local corePart = Instance.new("Part")
	corePart.Name = "TransformChargeCore"
	corePart.Anchored = true
	corePart.CanCollide = false
	corePart.CanQuery = false
	corePart.CanTouch = false
	corePart.Transparency = 1
	corePart.Size = Vector3.one
	corePart.Position = startPos
	corePart.Parent = container

	local chargeLight = Instance.new("PointLight")
	chargeLight.Color = Color3.fromRGB(255, 225, 80)
	chargeLight.Brightness = 1.5
	chargeLight.Range = 22
	chargeLight.Parent = corePart

	local chargeSparks = Instance.new("ParticleEmitter")
	chargeSparks.Color = ColorSequence.new(Color3.fromRGB(255, 235, 110), Color3.fromRGB(255, 180, 40))
	chargeSparks.LightEmission = 1
	chargeSparks.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.45),
		NumberSequenceKeypoint.new(1, 0),
	})
	chargeSparks.Lifetime = NumberRange.new(0.25, 0.55)
	chargeSparks.Speed = NumberRange.new(6, 16)
	chargeSparks.SpreadAngle = Vector2.new(180, 180)
	chargeSparks.Rate = 28
	chargeSparks.Parent = corePart

	local FLIGHT_END = 0.44 -- 0..44%: soar across Green Hill from the 7 Altars into orbit!
	local CONVERGE_START = 0.68 -- 44..68%: rapid orbit; 68..100%: explosive inward spiral!

	local startedAt = os.clock()
	local angle = 0
	local lastT = startedAt
	local conn: RBXScriptConnection? = nil
	conn = RunService.RenderStepped:Connect(function()
		local now = os.clock()
		local dt = math.clamp(now - lastT, 0.001, 0.05)
		lastT = now
		local elapsedT = now - startedAt
		local alpha = math.clamp(elapsedT / duration, 0, 1)

		-- Track the live levitating Chosen character position
		local center = startPos + Vector3.new(0, liftY * math.min(1, elapsedT / 0.85), 0)
		if targetPlayer ~= nil and targetPlayer.Character ~= nil then
			local r = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
			if r ~= nil and r:IsA("BasePart") then
				center = r.Position
			end
		end
		corePart.Position = center
		chargeLight.Brightness = 1.5 + alpha * 4.5
		chargeSparks.Rate = 24 + alpha * 55

		local omega: number
		local radius: number
		local tilt: number
		if alpha < FLIGHT_END then
			local p = alpha / FLIGHT_END
			omega = 2.6 + p * 1.8
			radius = 11.2
			tilt = p * 0.22
		elseif alpha < CONVERGE_START then
			local p = (alpha - FLIGHT_END) / (CONVERGE_START - FLIGHT_END)
			omega = 4.4 + p * 2.8
			radius = 11.2 - p * 1.4
			tilt = 0.22 + p * 0.12
		else
			local p = (alpha - CONVERGE_START) / (1 - CONVERGE_START)
			local easeIn = p * p
			omega = 7.2 + easeIn * 9.5
			radius = 9.8 * (1 - easeIn * 0.92)
			tilt = 0.34 + math.sin(p * math.pi) * 0.32
		end
		angle += omega * dt

		for idx, gem in gems do
			local a = angle + ((idx - 1) / 7) * math.pi * 2
			local yWave = math.sin(a * 2 + elapsedT * 4.5) * (1.3 * (1 - alpha * 0.7))
			local localOff = Vector3.new(math.cos(a) * radius, yWave, math.sin(a) * radius)
			local tiltedOff = (CFrame.Angles(tilt, 0, tilt * 0.5)):VectorToWorldSpace(localOff)
			local orbitPos = center + tiltedOff

			if alpha < FLIGHT_END then
				-- Quadratic Bezier high-sky comet arc from this Altar directly into the orbital ring!
				local u = alpha / FLIGHT_END
				local eased = if u < 0.5 then 4 * u * u * u else 1 - math.pow(-2 * u + 2, 3) / 2
				local p0 = gemOrigins[idx]
				local dist = (orbitPos - p0).Magnitude
				local arcHeight = math.clamp(dist * 0.22, 18, 52) + idx * 1.8
				local p1 = p0:Lerp(orbitPos, 0.45) + Vector3.new(0, arcHeight, 0)
				local inv = 1 - eased
				local flyPos = (inv * inv) * p0 + (2 * inv * eased) * p1 + (eased * eased) * orbitPos
				local scaleFactor = 1.0 - eased * 0.32
				gem.Size = gemBaseSizes[idx] * scaleFactor
				gem.CFrame = CFrame.new(flyPos) * CFrame.Angles(elapsedT * 3.0, -a * 2.2, elapsedT * 2.0)
			else
				gem.Size = gemBaseSizes[idx] * 0.68
				gem.CFrame = CFrame.new(orbitPos) * CFrame.Angles(0, -a * 1.8, elapsedT * 1.4)
			end
		end

		if alpha >= 1 or container.Parent == nil then
			if container.Parent ~= nil then
				container:Destroy()
			end
			if conn ~= nil then
				conn:Disconnect()
			end
		end
	end)
end

-- A short coloured flash over a player's whole character (hit confirmation).
local function flashCharacter(userId: unknown, color: Color3, seconds: number)
	if type(userId) ~= "number" then
		return
	end
	local target = Players:GetPlayerByUserId(userId)
	local character = if target then target.Character else nil
	if character == nil then
		return
	end
	local old = character:FindFirstChild("HitFlash")
	if old ~= nil then
		old:Destroy()
	end
	local flash = Instance.new("Highlight")
	flash.Name = "HitFlash"
	flash.FillColor = color
	flash.OutlineColor = Color3.new(1, 1, 1)
	flash.FillTransparency = 0.15
	flash.OutlineTransparency = 0
	flash.DepthMode = Enum.HighlightDepthMode.Occluded
	flash.Parent = character
	TweenService:Create(flash, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		FillTransparency = 1,
		OutlineTransparency = 1,
	}):Play()
	Debris:AddItem(flash, seconds + 0.05)
end

-- Text that pops up at a world position and floats away (damage numbers).
local function floatText(position: Vector3, text: string, color: Color3, size: number, subText: string?)
	local anchor = Instance.new("Part")
	anchor.Name = "FloatTextVFX"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.CFrame = CFrame.new(position + Vector3.new((math.random() - 0.5) * 2, 4.5, 0))
	anchor.Parent = workspace
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(220, 80)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.MaxDistance = 160
	bb.Parent = anchor
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0.62, 0)
	label.Font = Enum.Font.Arcade
	label.Text = text
	label.TextColor3 = color
	label.TextSize = size
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = Color3.fromRGB(20, 0, 4)
	label.Parent = bb
	local sub: TextLabel? = nil
	if subText ~= nil then
		local s2 = Instance.new("TextLabel")
		s2.BackgroundTransparency = 1
		s2.Position = UDim2.fromScale(0, 0.62)
		s2.Size = UDim2.new(1, 0, 0.38, 0)
		s2.Font = Enum.Font.Arcade
		s2.Text = subText
		s2.TextColor3 = Color3.fromRGB(255, 240, 200)
		s2.TextSize = math.floor(size * 0.5)
		s2.TextStrokeTransparency = 0.2
		s2.Parent = bb
		sub = s2
	end
	local scale = Instance.new("UIScale")
	scale.Scale = 1.7
	scale.Parent = bb
	TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	TweenService:Create(anchor, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = anchor.CFrame + Vector3.new(0, 3.5, 0),
	}):Play()
	task.delay(0.55, function()
		TweenService:Create(label, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		if sub ~= nil then
			TweenService:Create(sub, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
	end)
	Debris:AddItem(anchor, 1.2)
end

local function handleVFX(effectType: string, position: Vector3, extra: any)
	local data = if type(extra) == "table" then extra :: { [string]: any } else nil
	playAnimeFor(effectType, position, data)
	if effectType == "RingPickup" then
		play3D(SOUNDS.RingPickup, position, 0.48, 0.98 + math.random() * 0.08, 55, busSFX)
		spawnBurst(position, Color3.fromRGB(255, 215, 45), 10, 9, 0.4)
	elseif effectType == "RingHit" then
		play3D(SOUNDS.RingScatter, position, 0.85, 1.0, 110, busSFX)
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
	elseif effectType == "SuperTransformStart" then
		playSuperEmeraldOrbitVFX(position, data)
		if data ~= nil and data.Cutscene == true and type(data.HeroId) == "string" then
			local theme = (AudioConfig.SuperThemes :: { [string]: string })[data.HeroId]
			if type(theme) == "string" and theme ~= "" then
				cutsceneMusicId = theme
				cutsceneMusicUntil = os.clock() + (tonumber(data.Duration) or 2) + 6
				updateAdaptiveMusic()
			end
		end
	elseif effectType == "SuperTransform" then
		play2D(SOUNDS.SuperTransform, 0.86, 1.0, busSFX)
		play2D(SOUNDS.SuperAwaken, 0.72, 1.0, busSFX)
		spawnPillar(position, Color3.fromRGB(255, 224, 65), 88, 1.25)
		spawnShockwave(position, Color3.fromRGB(255, 230, 80), 28, 0.65)
		spawnShockwave(position, Color3.fromRGB(255, 252, 220), 20, 0.45)
		spawnBurst(position, Color3.fromRGB(255, 238, 130), 48, 28, 0.85)
		triggerMusicDuck(0.65, 1.25)
	elseif effectType == "SuperHit" then
		play3D(SOUNDS.Shockwave, position, 0.82, 1.12, 115, busSFX)
		spawnShockwave(position, Color3.fromRGB(255, 215, 65), 12, 0.28)
		spawnBurst(position, Color3.fromRGB(255, 235, 100), 26, 22, 0.55)
		triggerMusicDuck(0.36, 0.45)
	elseif effectType == "ChaosBurst" then
		local r = if data and type(data.Radius) == "number" then data.Radius else 16
		local isCaster = data ~= nil and data.UserId == player.UserId
		if isCaster then
			play2D(SOUNDS.Shockwave, 0.90, 1.02, busSFX)
			play2D(SOUNDS.ElectricBlast, 0.62, 1.18, busSFX)
		else
			play3D(SOUNDS.Shockwave, position, 0.86, 1.02, 140, busSFX)
			play3D(SOUNDS.ElectricBlast, position, 0.56, 1.15, 130, busSFX)
		end
		spawnShockwave(position, Color3.fromRGB(255, 215, 65), r, 0.38)
		spawnBurst(position, Color3.fromRGB(255, 230, 95), 28, 24, 0.55)
		triggerMusicDuck(0.42, 0.55)
	elseif effectType == "AuraDash" then
		local isCaster = data ~= nil and data.UserId == player.UserId
		if isCaster then
			play2D(SOUNDS.HomingDash, 0.82, 1.08, busSFX)
		else
			play3D(SOUNDS.HomingDash, position, 0.76, 1.08, 100, busSFX)
		end
		spawnRing(CFrame.new(position), Color3.fromRGB(255, 230, 90), 5.5, 0.24, 0.3)
		spawnBurst(position, Color3.fromRGB(255, 230, 90), 16, 16, 0.35)
	elseif effectType == "StunnerBash" then
		local r = if data and type(data.Radius) == "number" then data.Radius else 11
		play3D(SOUNDS.KillerSmash, position, 0.80, 1.12, 110, busSFX)
		spawnShockwave(position, Color3.fromRGB(255, 140, 45), r, 0.32)
		spawnBurst(position, Color3.fromRGB(255, 170, 65), 18, 16, 0.45)
	elseif effectType == "TelekineticWave" then
		play3D(SOUNDS.ElectricBlast, position, 0.72, 1.42, 110, busSFX)
		spawnShockwave(position, Color3.fromRGB(100, 245, 235), 14, 0.36)
		spawnBurst(position, Color3.fromRGB(100, 245, 235), 20, 18, 0.45)
	elseif effectType == "KillerStunned" then
		play3D(SOUNDS.KillerSmash, position, 0.76, 1.15, 110, busSFX)
		spawnBurst(position, Color3.fromRGB(255, 220, 60), 18, 15, 0.5)
	elseif effectType == "KillerSurge" then
		local c = if data and typeof(data.Color) == "Color3" then data.Color else Color3.fromRGB(230, 35, 55)
		local isCaster = data ~= nil and data.UserId == player.UserId
		if isCaster then
			play2D(SOUNDS.KillerSurge, 0.88, 0.96, busSFX)
			play2D(SOUNDS.BoostPad, 0.52, 0.84, busSFX)
		else
			play3D(SOUNDS.KillerSurge, position, 0.82, 0.96, 130, busSFX)
		end
		spawnRing(CFrame.new(position), c, 6.5, 0.28, 0.35)
		spawnBurst(position, c, 20, 16, 0.45)
	elseif effectType == "StealthSmoke" then
		local isCaster = data ~= nil and data.UserId == player.UserId
		if isCaster then
			play2D(SOUNDS.GlitchStatic, 0.65, 0.82, busSFX)
			play2D(SOUNDS.LoopRush, 0.45, 0.72, busSFX)
		else
			play3D(SOUNDS.GlitchStatic, position, 0.58, 0.85, 95, busSFX)
		end
		spawnBurst(position, Color3.fromRGB(40, 20, 55), 24, 10, 0.7)
	elseif effectType == "VoidShockwave" then
		local r = if data and type(data.Radius) == "number" then data.Radius else 24
		local isCaster = data ~= nil and data.UserId == player.UserId
		if isCaster then
			play2D(SOUNDS.Shockwave, 0.94, 0.82, busSFX)
			play2D(SOUNDS.ElectricBlast, 0.64, 0.68, busSFX)
		else
			play3D(SOUNDS.Shockwave, position, 0.88, 0.82, 140, busSFX)
			play3D(SOUNDS.ElectricBlast, position, 0.58, 0.68, 130, busSFX)
		end
		spawnShockwave(position, Color3.fromRGB(155, 35, 210), r, 0.48)
		spawnBurst(position, Color3.fromRGB(185, 55, 245), 28, 20, 0.6)
		triggerMusicDuck(0.45, 0.6)
	elseif effectType == "JuggernautShell" then
		local isCaster = data ~= nil and data.UserId == player.UserId
		if isCaster then
			play2D(SOUNDS.Shockwave, 0.82, 0.76, busSFX)
			play2D(SOUNDS.ElectricBlast, 0.48, 0.88, busSFX)
		else
			play3D(SOUNDS.Shockwave, position, 0.76, 0.78, 110, busSFX)
		end
		spawnShockwave(position, Color3.fromRGB(190, 50, 255), 10, 0.36)
	elseif effectType == "SnarePlaced" then
		local isCaster = data ~= nil and data.UserId == player.UserId
		playPhase2Sfx("ABL_CursedPlushGiggle", {
			{ Id = SOUNDS.GlitchStatic, Vol = 0.50, Pitch = 1.28 },
		}, position, isCaster, 85, 0.72)
		-- Quiet: a puff of dark thread dust where it was sewn in, nothing that glows.
		spawnBurst(position - Vector3.new(0, 2.5, 0), Color3.fromRGB(70, 16, 20), 10, 5, 0.45)
	elseif effectType == "SnareTriggered" then
		playPhase2Sfx("ABL_CursedPlushGiggle", {
			{ Id = SOUNDS.GlitchStatic, Vol = 0.74, Pitch = 1.18 },
		}, position, false, 110, 0.86)
		-- The stitches snap up around the victim's legs and hold on while the slow lasts.
		spawnShockwave(position - Vector3.new(0, 2.6, 0), Color3.fromRGB(150, 18, 32), 8, 0.32)
		spawnBurst(position - Vector3.new(0, 1.5, 0), Color3.fromRGB(190, 26, 40), 18, 14, 0.5)
		flashCharacter(data and data.VictimUserId, Color3.fromRGB(150, 18, 32), 0.5)
		local victim = if data and type(data.VictimUserId) == "number" then Players:GetPlayerByUserId(data.VictimUserId) else nil
		local vRoot = if victim and victim.Character then victim.Character:FindFirstChild("HumanoidRootPart") else nil
		if vRoot ~= nil then
			local holdSeconds = if data and type(data.Duration) == "number" then math.clamp(data.Duration, 0.5, 8) else 3.5
			local att = Instance.new("Attachment")
			att.Name = "SnareBindVFX"
			att.Position = Vector3.new(0, -2.4, 0)
			att.Parent = vRoot
			local threads = Instance.new("ParticleEmitter")
			threads.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			threads.Color = ColorSequence.new(Color3.fromRGB(200, 30, 44), Color3.fromRGB(60, 8, 12))
			threads.LightEmission = 0.2
			threads.Rate = 26
			threads.Lifetime = NumberRange.new(0.35, 0.6)
			threads.Speed = NumberRange.new(2, 4)
			threads.SpreadAngle = Vector2.new(180, 10)
			threads.Shape = Enum.ParticleEmitterShape.Cylinder
			threads.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
			threads.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
			threads.Parent = att
			Debris:AddItem(att, holdSeconds)
		end
	elseif effectType == "HeroAbility" then
		local sfxName = if data and type(data.Sfx) == "string" then data.Sfx else ""
		local abilityId = if data and type(data.AbilityId) == "string" then data.AbilityId else ""
		local casterUid = if data and type(data.UserId) == "number" then data.UserId else 0
		local isLocalCaster = casterUid ~= 0 and casterUid == player.UserId
		local col = if data and typeof(data.Color) == "Color3" then data.Color else Color3.fromRGB(72, 224, 255)
		local rng = if data and type(data.Range) == "number" then math.clamp(data.Range, 8, 28) else 12

		local casterPlr = if casterUid ~= 0 then Players:GetPlayerByUserId(casterUid) else nil
		local casterRoot = if casterPlr and casterPlr.Character then casterPlr.Character:FindFirstChild("HumanoidRootPart") else nil
		local function playAbilityLayer(soundId: string, vol: number, pitch: number)
			if soundId == "" then
				return
			end
			if isLocalCaster then
				play2D(soundId, vol, pitch, busSFX)
			elseif casterRoot ~= nil and casterRoot:IsA("BasePart") then
				-- Attach 3D sound directly to moving caster RootPart so it travels with them!
				local s = Instance.new("Sound")
				s.SoundId = soundId
				s.Volume = vol * 0.9 * gainOf(soundId)
				s.PlaybackSpeed = pitch
				s.RollOffMode = Enum.RollOffMode.InverseTapered
				s.RollOffMinDistance = 10
				s.RollOffMaxDistance = 140
				s.SoundGroup = busSFX
				s.Parent = casterRoot
				s:Play()
				s.Ended:Once(function()
					s:Destroy()
				end)
				Debris:AddItem(s, 8)
			else
				play3D(soundId, position, vol * 0.85, pitch, 140, busSFX)
			end
		end

		if sfxName ~= "" and Sfx.has(sfxName) then
			local soundId = (GameConfigs.Audio.Sfx :: { [string]: string })[sfxName]
			if soundId ~= nil and soundId ~= "" then
				playAbilityLayer(soundId, 0.92, 1.0)
			end
		end

		-- Punchy signature Phase 2 SFX layer tailored to each Hero's iconic skill!
		if abilityId == "PikoHammerSmash" then
			playPhase2Sfx("ABL_PikoHammerSmash", {
				{ Id = SOUNDS.KillerSmash, Vol = 0.86, Pitch = 1.08 },
				{ Id = SOUNDS.Spring, Vol = 0.38, Pitch = 1.32 },
			}, position, isLocalCaster, 140, 0.92)
			triggerMusicDuck(0.32, 0.48)
		elseif abilityId == "BassDrop" then
			playPhase2Sfx("ABL_BassDrop", {
				{ Id = SOUNDS.Shockwave, Vol = 0.90, Pitch = 0.72 },
				{ Id = SOUNDS.KillerSmash, Vol = 0.60, Pitch = 0.76 },
			}, position, isLocalCaster, 150, 0.94)
			triggerMusicDuck(0.36, 0.52)
		elseif abilityId == "FireTornado" then
			playPhase2Sfx("ABL_FireTornado", {
				{ Id = SOUNDS.LoopRush, Vol = 0.80, Pitch = 0.92 },
				{ Id = SOUNDS.Shockwave, Vol = 0.62, Pitch = 1.22 },
			}, position, isLocalCaster, 145, 0.90)
			triggerMusicDuck(0.28, 0.45)
		elseif abilityId == "PsychicHold" then
			playPhase2Sfx("ABL_PsychicHold", {
				{ Id = SOUNDS.ElectricBlast, Vol = 0.64, Pitch = 1.48 },
				{ Id = SOUNDS.SuperRise, Vol = 0.58, Pitch = 1.12 },
			}, position, isLocalCaster, 140, 0.88)
			triggerMusicDuck(0.26, 0.45)
		elseif abilityId == "HealPulse" then
			playPhase2Sfx("ABL_HealPulse", {
				{ Id = SOUNDS.AltarComplete, Vol = 0.62, Pitch = 1.28 },
				{ Id = SOUNDS.RingPickup, Vol = 0.52, Pitch = 1.18 },
			}, position, isLocalCaster, 130, 0.86)
		elseif abilityId == "SpinCharge" or abilityId == "Overclock" or abilityId == "FlameDash" or abilityId == "BreakawayBurst" or abilityId == "AdrenalineRush" or abilityId == "QuickStep" then
			playAbilityLayer(SOUNDS.BoostPad, 0.62, 1.12)
			spawnRing(CFrame.new(position + Vector3.new(0, 1, 0)), col, 7.5, 0.32, 0.36)
		elseif abilityId == "PhaseWarp" then
			playAbilityLayer(SOUNDS.HomingDash, 0.78, 1.24)
			playAbilityLayer(SOUNDS.ElectricBlast, 0.48, 1.32)
			spawnPillar(position, col, 32, 0.42)
		elseif abilityId == "CounterGuard" or abilityId == "KineticBarrier" or abilityId == "ScaleGuard" then
			playAbilityLayer(SOUNDS.ElectricBlast, 0.56, 1.38)
			spawnRing(CFrame.new(position + Vector3.new(0, 1.5, 0)), col, 9.0, 0.40, 0.38)
		elseif abilityId == "ChaosSpear" or abilityId == "TelekineticPush" then
			playAbilityLayer(SOUNDS.Shockwave, 0.72, 1.18)
			triggerMusicDuck(0.28, 0.45)
		elseif abilityId == "PropellerLift" or abilityId == "Levitate" or abilityId == "EarGlide" or abilityId == "HammerVault" then
			playAbilityLayer(SOUNDS.LoopRush, 0.66, 1.22)
		elseif abilityId == "RingDrop" or abilityId == "RingMagnet" or abilityId == "EmeraldLink" then
			playAbilityLayer(SOUNDS.Ping, 0.68, 1.15)
		elseif abilityId == "GuardBash" or abilityId == "EarthquakeSlam" then
			playAbilityLayer(SOUNDS.KillerSmash, 0.84, 1.02)
			triggerMusicDuck(0.32, 0.48)
		end

		AbilityVFX.Handle("HeroAbility", position, data)
		spawnShockwave(position, col, rng, 0.38)
		spawnBurst(position, col, 22, 18, 0.48)
	elseif effectType == "CounterParry" then
		playPhase2Sfx("ABL_CounterGuardParry", {
			{ Id = SOUNDS.KillerSmash, Vol = 0.88, Pitch = 1.22 },
			{ Id = SOUNDS.ElectricBlast, Vol = 0.74, Pitch = 1.42 },
		}, position, false, 150, 0.94)
		playPhase2Sfx("ABL_ComicHitConfirm", { { Id = SOUNDS.Click, Vol = 0.45, Pitch = 1.35 } }, position, false, 120, 0.72)
		AbilityVFX.Handle(effectType, position, data)
		triggerMusicDuck(0.38, 0.52)
	elseif effectType == "CrimsonPursuitTelegraph" then
		local isTarget = data ~= nil and data.TargetUserId == player.UserId
		local isCaster = data ~= nil and data.UserId == player.UserId
		playPhase2Sfx("ABL_CrimsonPursuitLock", {
			{ Id = SOUNDS.GlitchStatic, Vol = 0.88, Pitch = 0.72 },
			{ Id = SOUNDS.ElectricBlast, Vol = 0.64, Pitch = 0.62 },
		}, position, isTarget or isCaster, 170, 0.94)
		AbilityVFX.Handle(effectType, position, data)
		triggerMusicDuck(0.48, 0.82)
	elseif effectType == "CrimsonPursuitStart" then
		playPhase2Sfx("ABL_CrimsonPursuitFlight", {
			{ Id = SOUNDS.HomingDash, Vol = 0.92, Pitch = 0.74 },
			{ Id = SOUNDS.LoopRush, Vol = 0.82, Pitch = 0.82 },
		}, position, false, 185, 0.92)
		AbilityVFX.Handle(effectType, position, data)
	elseif effectType == "CrimsonPursuitImpact" then
		playPhase2Sfx("ABL_CrimsonPursuitImpact", {
			{ Id = SOUNDS.KillerSmash, Vol = 0.96, Pitch = 0.80 },
			{ Id = SOUNDS.Shockwave, Vol = 0.86, Pitch = 0.88 },
		}, position, false, 170, 0.98)
		playPhase2Sfx("ABL_ComicHitConfirm", { { Id = SOUNDS.Click, Vol = 0.50, Pitch = 1.10 } }, position, false, 140, 0.78)
		AbilityVFX.Handle(effectType, position, data)
		triggerMusicDuck(0.48, 0.62)
	elseif effectType == "CrimsonPursuitEnd" then
		play3D(SOUNDS.GlitchStatic, position, 0.62, 0.65, 120, busSFX)
		AbilityVFX.Handle(effectType, position, data)
	elseif effectType == "MimicTransform" then
		local toTrueForm = data ~= nil and (data.ToForm == "TrueForm" or data.ToTrueForm == true)
		if toTrueForm then
			playPhase2Sfx("ABL_MimicTransform", {
				{ Id = SOUNDS.Shockwave, Vol = 0.95, Pitch = 0.66 },
				{ Id = SOUNDS.GlitchStatic, Vol = 0.82, Pitch = 0.72 },
			}, position, false, 185, 0.96)
			triggerMusicDuck(0.55, 0.95)
		else
			playPhase2Sfx("ABL_MimicRevert", {
				{ Id = SOUNDS.LoopRush, Vol = 0.70, Pitch = 1.24 },
				{ Id = SOUNDS.GlitchStatic, Vol = 0.55, Pitch = 1.05 },
			}, position, false, 140, 0.82)
		end
		-- The cocoon breaks when the morph swaps (42% of the lock): a deep slam for the beast,
		-- a short glassy pop for the way back.
		local lock = if data and type(data.Duration) == "number" then math.clamp(data.Duration, 0.3, 3) else 1.2
		task.delay(lock * 0.42, function()
			if toTrueForm then
				play3D(SOUNDS.KillerSmash, position, 1, 0.55, 190, busSFX)
				play3D(SOUNDS.Shockwave, position, 0.8, 0.7, 190, busSFX)
			else
				play3D(SOUNDS.Shockwave, position, 0.6, 1.55, 130, busSFX)
			end
		end)
		AbilityVFX.Handle(effectType, position, data)
	elseif effectType == "BlackSunPounce" or effectType == "BlackSunSlam" then
		if effectType == "BlackSunSlam" then
			playPhase2Sfx("ABL_BlackSunPounce", {
				{ Id = SOUNDS.KillerSmash, Vol = 0.94, Pitch = 0.74 },
				{ Id = SOUNDS.Shockwave, Vol = 0.78, Pitch = 0.82 },
			}, position, false, 165, 0.96)
			triggerMusicDuck(0.44, 0.58)
		else
			play3D(SOUNDS.HomingDash, position, 0.86, 0.78, 150, busSFX)
		end
		AbilityVFX.Handle(effectType, position, data)
	elseif effectType == "SpinJump" or effectType == "CrimsonSpin" then
		local isCaster = data ~= nil and data.UserId == player.UserId
		playPhase2Sfx("ABL_SpinJump", {
			{ Id = SOUNDS.BoostPad, Vol = 0.56, Pitch = 1.32 },
			{ Id = SOUNDS.Jump, Vol = 0.50, Pitch = 1.18 },
		}, position, isCaster, 115, 0.84)
		AbilityVFX.Handle(effectType, position, data)
	elseif effectType == "RingBoostStart" or effectType == "RingBoostStop" or effectType == "QuickStepArrival" or effectType == "RingMagnetPulse" then
		local isCaster = data ~= nil and data.UserId == player.UserId
		if effectType == "RingBoostStart" then
			playPhase2Sfx("ABL_RingBoostIgnite", {
				{ Id = SOUNDS.BoostPad, Vol = 0.78, Pitch = 1.22 },
				{ Id = SOUNDS.Shockwave, Vol = 0.44, Pitch = 1.34 },
			}, position, isCaster, 130, 0.88)
		elseif effectType == "QuickStepArrival" then
			play3D(SOUNDS.HomingDash, position, 0.66, 1.26, 110, busSFX)
		elseif effectType == "RingMagnetPulse" then
			if isCaster then
				play2D(SOUNDS.RingPickup, 0.78, 1.16, busSFX)
			else
				play3D(SOUNDS.RingPickup, position, 0.65, 1.16, 100, busSFX)
			end
		end
		AbilityVFX.Handle(effectType, position, data)
	elseif effectType == "ShieldBlock" then
		local blockId = (GameConfigs.Audio.Sfx :: { [string]: string }).ABL_ShieldBlock
		if blockId ~= nil and blockId ~= "" then
			play3D(blockId, position, 0.92, 1.0, 130, busSFX)
		end
		play3D(SOUNDS.Shockwave, position, 0.65, 1.25, 120, busSFX)
		spawnShockwave(position, Color3.fromRGB(110, 245, 255), 11, 0.30)
		spawnBurst(position, Color3.fromRGB(255, 245, 165), 24, 20, 0.45)
	elseif effectType == "SuperDamaged" then
		-- The Killer landed a hit on the Super form: crimson impact, golden energy shards
		-- breaking off, a red flash over the Super and a floating damage number.
		play3D(SOUNDS.KillerSmash, position, 0.95, 0.82, 140, busSFX)
		play3D(SOUNDS.Shockwave, position, 0.7, 1.3, 140, busSFX)
		spawnShockwave(position, Color3.fromRGB(235, 30, 50), 13, 0.32)
		spawnShockwave(position, Color3.fromRGB(255, 205, 60), 8, 0.22)
		spawnBurst(position, Color3.fromRGB(255, 220, 90), 30, 26, 0.6)
		spawnBurst(position, Color3.fromRGB(235, 30, 50), 16, 18, 0.45)
		flashCharacter(data and data.VictimUserId, Color3.fromRGB(255, 40, 60), 0.45)
		local damage = if data and type(data.Damage) == "number" then data.Damage else 0
		local hp = if data and type(data.HP) == "number" then data.HP else nil
		local maxHp = if data and type(data.MaxHP) == "number" then data.MaxHP else nil
		floatText(
			position,
			`-{math.floor(damage)}`,
			Color3.fromRGB(255, 60, 72),
			46,
			if hp ~= nil and maxHp ~= nil then `{math.floor(hp)} / {math.floor(maxHp)} HP` else nil
		)
		triggerMusicDuck(0.4, 0.5)
	elseif effectType == "SuperHitBlocked" then
		-- A swing landed inside the Super's i-frames: sparks and "IMMUNE", no damage.
		play3D(SOUNDS.KillerSmash, position, 0.55, 1.45, 100, busSFX)
		spawnShockwave(position, Color3.fromRGB(255, 240, 170), 6, 0.2)
		spawnBurst(position, Color3.fromRGB(255, 245, 200), 12, 16, 0.3)
		flashCharacter(data and data.VictimUserId, Color3.fromRGB(255, 240, 170), 0.25)
		floatText(position, "IMMUNE", Color3.fromRGB(255, 236, 150), 28)
	elseif effectType == "AwakenReady" then
		spawnRing(CFrame.new(position), Color3.fromRGB(255, 218, 62), 10, 0.5, 0.55)
		spawnBurst(position, Color3.fromRGB(255, 232, 96), 24, 16, 0.65)
	elseif effectType == "MonitorBreak" then
		local isBreaker = data ~= nil and data.UserId == player.UserId
		local reward = if data and type(data.Rings) == "number" then math.floor(data.Rings) else 10
		if isBreaker then
			play2D(SOUNDS.MonitorBreak, 0.85, 1.0, busSFX)
			play2D(SOUNDS.RingPickup, 0.72, 1.05, busSFX)
		else
			play3D(SOUNDS.MonitorBreak, position, 0.78, 1.0, 145, busSFX)
			play3D(SOUNDS.RingPickup, position, 0.60, 1.05, 115, busSFX)
		end
		spawnShockwave(position + Vector3.new(0, 1.2, 0), Color3.fromRGB(255, 216, 56), 9.5, 0.34)
		spawnBurst(position + Vector3.new(0, 1.4, 0), Color3.fromRGB(255, 225, 85), 22, 18, 0.48)
		floatText(position + Vector3.new(0, 2.8, 0), `+{reward} RINGS`, Color3.fromRGB(255, 224, 64), 30)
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
		elseif attrName == "Setting_LowVFX" then
			for _, plr in Players:GetPlayers() do
				syncCharacterAura(plr)
			end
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

	-- Continuous character movement & signature passive audio loops (routed cleanly to SFX bus!)
	ringBoostLoopSound = makeLoopSound("RingBoostLoop", "ABL_RingBoostLoop", SOUNDS.LoopRush, busSFX :: SoundGroup)
	propellerLoopSound = makeLoopSound("PropellerLiftLoop", "ABL_PropellerLiftLoop", SOUNDS.LoopRush, busSFX :: SoundGroup)
	hoverGlideLoopSound = makeLoopSound("HoverSkateLoop", "ABL_HoverSkateLoop", SOUNDS.StormWind, busSFX :: SoundGroup)
	pursuitFlightLoopSound = makeLoopSound("CrimsonPursuitLoop", "ABL_CrimsonPursuitFlight", SOUNDS.LoopRush, busSFX :: SoundGroup)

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
	cinematicVignette = UI.apply(Instance.new("ImageLabel"), {
		Name = "CinematicVignette",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = CINEMATIC_VIGNETTE_IMAGE,
		ImageColor3 = Color3.fromRGB(0, 0, 0),
		ImageTransparency = CINEMATIC_VIGNETTE_LOBBY,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 0,
		Visible = false,
		Active = false,
		Parent = gui,
	})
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
		distSinceFootMotion = 0
		footTrackChar = nil
		speedTrailObj = nil
		speedTrailChar = nil
		task.spawn(muteDefaultRunningSound, character)
	end)

	-- Injured glitch trails & personal Hero/Killer auras for current and future players
	for _, other in Players:GetPlayers() do
		watchPlayerForTrails(other)
	end
	Players.PlayerAdded:Connect(watchPlayerForTrails)
	Players.PlayerRemoving:Connect(function(leaving: Player)
		clearInjuredTrail(leaving)
		clearCharacterAura(leaving)
		syncSuperAnimeAura(leaving)
	end)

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
			AnimeVFX.Play("Pull", pos + Vector3.new(0, 0.6, 0), { Color = Color3.fromRGB(255, 125, 45), Scale = 0.7 })
		elseif eventName == "SpringLaunch" then
			-- Launcher, not a toy: metal clunk + low air blast + a rush of wind.
			play2D(SOUNDS.Spring, 0.78, 0.82 + math.random() * 0.06, busSFX)
			play2D(SOUNDS.Shockwave, 0.42, 1.45 + math.random() * 0.08, busSFX)
			play2D(SOUNDS.HomingDash, 0.4, 0.78, busSFX)
			spawnRing(CFrame.new(pos + Vector3.new(0, 0.8, 0)), Color3.fromRGB(255, 200, 55), 5.6, 0.30, 0.35)
			spawnFootDust(pos, 8, 10, Color3.fromRGB(160, 165, 175))
			AnimeVFX.Play("Shockwave", pos, { Color = Color3.fromRGB(255, 200, 55), Scale = 0.55 })
		elseif eventName == "LoopEnter" then
			play2D(SOUNDS.LoopRush, 0.72, 1.0, busSFX)
			spawnRing(CFrame.new(pos + Vector3.new(0, 1.5, 0)), Color3.fromRGB(235, 50, 62), 6.5, 0.36, 0.34)
			triggerMusicDuck(0.24, 0.75)
		elseif eventName == "LoopExit" then
			play2D(SOUNDS.BoostPad, 0.68, 1.18, busSFX)
			spawnShockwave(pos + Vector3.new(0, 1.0, 0), Color3.fromRGB(255, 130, 55), 8.5, 0.32)
			spawnBurst(pos + Vector3.new(0, 1.0, 0), Color3.fromRGB(255, 185, 80), 18, 22, 0.45)
		elseif eventName == "Vault" then
			if data and data.Heavy == true then
				play2D(SOUNDS.Vault, 0.8, 0.68 + math.random() * 0.05, busSFX)
				spawnFootDust(pos - Vector3.new(0, 2.0, 0), 9, 10, nil)
			else
				play2D(SOUNDS.Vault, 0.56, 0.96 + math.random() * 0.08, busSFX)
				spawnFootDust(pos - Vector3.new(0, 2.0, 0), 5, 7, nil)
			end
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
		updateCharacterMovementLoops(safeDt)
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		local safeDt = math.clamp(dt, 0, 0.1)
		updateSpeedVisuals(safeDt)
		updateStormAtmosphere(safeDt)
		updateAurasAndTrails()
		updateOverdriveThrusters()
	end)
end

return AudioVFXController
