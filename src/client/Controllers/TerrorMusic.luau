--!strict
--[[
	TerrorMusic (client library, driven by AudioVFXController; not in the start ORDER)
	Layered terror radius and chase music. The three loops (Lurk, Chase, Lost) have the
	same length, start together and stay in lockstep for the whole match. A state change
	only moves their volumes, so every switch is a crossfade inside the same bar and the
	music never restarts. The Intro and End stingers are scheduled on the loop's pulse grid.

	  Calm   no Killer in range: layers silent, the match music bed plays
	  Lurk   inside the terror radius: the distant version of the theme, louder as the
	         Killer comes closer; the bed fades out under it
	  Chase  close and in the Killer's line of sight: full chase loop (+ Intro stinger)
	  Lost   the Killer lost sight of you mid-chase: lost-vision loop. Seen again: back to
	         Chase. Unseen for Chase.EndAfterSeconds, or out of the radius: chase over
	         (+ End stinger), back to Lurk or Calm.
]]

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local Config = GameConfigs.Audio.TerrorMusic
local ChaseConfig = GameConfigs.Audio.Chase

export type State = "Calm" | "Lurk" | "Chase" | "Lost"

export type Input = {
	InMatch: boolean, -- survivor in a match: keep the loops running (silent when not needed)
	Active: boolean, -- terror logic applies (alive, no Super/result music on top)
	Chaseable: boolean, -- false while Downed / Cocooned: a running chase ends
	Closeness: number, -- 0 at the radius edge .. 1 next to the Killer (smoothed)
	InRadius: boolean,
	KillerRoot: BasePart?,
	MyRoot: BasePart?,
}

type LayerName = "Lurk" | "Chase" | "Lost"

local LAYER_NAMES: { LayerName } = { "Lurk", "Chase", "Lost" }
-- Per-second exponential rates. Chase comes in fast; everything leaves more gently.
local FADE_IN_RATE: { [LayerName]: number } = { Lurk = 2.2, Chase = 7, Lost = 2.6 }
local FADE_OUT_RATE: { [LayerName]: number } = { Lurk = 5, Chase = 1.6, Lost = 2.2 }
local BED_IN_RATE = 1.2
local BED_OUT_RATE = 3.5
local BED_GONE_AT = 0.3 -- closeness where the match bed is fully faded out (two melodies never sit together long)
local OUT_OF_RADIUS_END_SECONDS = 2
local INTRO_COOLDOWN_SECONDS = 4 -- no new Intro stinger this soon after a chase ended
local RESYNC_INTERVAL = 2
local RESYNC_TOLERANCE = 0.04

local TerrorMusic = {}

local layers: { [LayerName]: Sound } = {}
local stingers: { [string]: Sound } = {}
local levels: { [LayerName]: number } = { Lurk = 0, Chase = 0, Lost = 0 }
local running = false
local state: State = "Calm"
local bedLevel = 1
local sighted = false
local seenSince = 0 -- os.clock() when the current unbroken sight began, 0 = not seen
local lastSeenAt = -math.huge
local outOfRadiusSince = 0
local nextSightCheckAt = 0
local chaseEndedAt = -math.huge
local stingerToken = 0
local nextResyncAt = 0

local sightParams = RaycastParams.new()
sightParams.FilterType = Enum.RaycastFilterType.Exclude
sightParams.IgnoreWater = true

local function expAlpha(rate: number, dt: number): number
	return 1 - math.exp(-rate * math.clamp(dt, 0, 0.1))
end

local function makeSound(name: string, soundId: string, looped: boolean, bus: SoundGroup): Sound
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = soundId
	sound.Looped = looped
	sound.Volume = 0
	sound.SoundGroup = bus
	sound.Parent = SoundService
	return sound
end

local function loopLength(): number
	local reference = layers.Chase
	if reference ~= nil and reference.TimeLength > 0 then
		return reference.TimeLength
	end
	return Config.LoopSeconds
end

-- The loudest playing layer is the clock the others follow.
local function referenceLayer(): Sound?
	local best: Sound? = nil
	local bestLevel = -1
	for _, name in LAYER_NAMES do
		local sound = layers[name]
		if sound ~= nil and sound.IsPlaying and sound.TimeLength > 0 and levels[name] > bestLevel then
			best = sound
			bestLevel = levels[name]
		end
	end
	return best
end

local function cancelStingers()
	stingerToken += 1
end

-- Plays a stinger so that the point `lead` seconds into it lands on the next pulse.
local function scheduleStinger(name: string, lead: number)
	local sound = stingers[name]
	if sound == nil then
		return
	end
	stingerToken += 1
	local token = stingerToken
	local reference = referenceLayer()
	local wait = 0
	if reference ~= nil then
		local pulse = loopLength() / Config.PulsesPerLoop
		wait = (pulse - ((reference.TimePosition + lead) % pulse)) % pulse
	end
	task.delay(wait, function()
		if token ~= stingerToken or not running then
			return
		end
		local volumes = Config.Volumes :: { [string]: number }
		sound.TimePosition = 0
		sound.Volume = volumes[name] or 0.6
		sound:Play()
	end)
end

local function startLayers()
	for _, name in LAYER_NAMES do
		local sound = layers[name]
		sound:Stop()
		sound.TimePosition = 0
		sound.Volume = 0
		levels[name] = 0
	end
	-- Started in the same frame so they share one clock from the first sample.
	for _, name in LAYER_NAMES do
		layers[name]:Play()
	end
	running = true
	nextResyncAt = os.clock() + RESYNC_INTERVAL
end

local function stopLayers()
	cancelStingers()
	for _, name in LAYER_NAMES do
		layers[name]:Stop()
		levels[name] = 0
	end
	running = false
	state = "Calm"
	bedLevel = 1
	seenSince = 0
	sighted = false
end

-- Loops that loaded late, or drifted, are pulled back onto the reference clock.
local function resync()
	local reference = referenceLayer()
	if reference == nil then
		return
	end
	local length = loopLength()
	for _, name in LAYER_NAMES do
		local sound = layers[name]
		if sound ~= reference and sound.TimeLength > 0 then
			if not sound.IsPlaying then
				sound:Play()
			end
			local drift = (sound.TimePosition - reference.TimePosition + length / 2) % length - length / 2
			if math.abs(drift) > RESYNC_TOLERANCE then
				sound.TimePosition = reference.TimePosition
			end
		end
	end
end

local function killerSees(input: Input): boolean
	local killerRoot, myRoot = input.KillerRoot, input.MyRoot
	if killerRoot == nil or myRoot == nil then
		return false
	end
	local ignore: { Instance } = {}
	for _, other in Players:GetPlayers() do
		if other.Character ~= nil then
			table.insert(ignore, other.Character)
		end
	end
	local vfx = workspace:FindFirstChild("ClientVFX")
	if vfx ~= nil then
		table.insert(ignore, vfx)
	end
	sightParams.FilterDescendantsInstances = ignore
	local eye = killerRoot.Position + Vector3.new(0, 1.5, 0)
	local target = myRoot.Position + Vector3.new(0, 0.5, 0)
	return workspace:Raycast(eye, target - eye, sightParams) == nil
end

local function endChase(input: Input, withStinger: boolean)
	state = if input.InRadius then "Lurk" else "Calm"
	chaseEndedAt = os.clock()
	if withStinger then
		scheduleStinger("End", 0)
	else
		cancelStingers()
	end
end

local function updateState(input: Input)
	local clock = os.clock()

	if not input.Active then
		if state == "Chase" or state == "Lost" then
			cancelStingers()
		end
		state = "Calm"
		seenSince = 0
		sighted = false
		return
	end

	if clock >= nextSightCheckAt then
		nextSightCheckAt = clock + ChaseConfig.SightCheckSeconds
		sighted = input.InRadius and killerSees(input)
	end
	if sighted then
		if seenSince == 0 then
			seenSince = clock
		end
		lastSeenAt = clock
	else
		seenSince = 0
	end
	if input.InRadius then
		outOfRadiusSince = 0
	elseif outOfRadiusSince == 0 then
		outOfRadiusSince = clock
	end

	if state == "Calm" or state == "Lurk" then
		local spotted = seenSince > 0 and clock - seenSince >= ChaseConfig.StartSightSeconds
		if input.Chaseable and spotted and input.Closeness >= ChaseConfig.StartCloseness then
			state = "Chase"
			if clock - chaseEndedAt >= INTRO_COOLDOWN_SECONDS then
				scheduleStinger("Intro", Config.IntroLeadSeconds)
			end
		else
			state = if input.InRadius then "Lurk" else "Calm"
		end
		return
	end

	-- Chase / Lost
	local unseenFor = clock - lastSeenAt
	local leftRadius = outOfRadiusSince > 0 and clock - outOfRadiusSince >= OUT_OF_RADIUS_END_SECONDS
	if not input.Chaseable or unseenFor >= ChaseConfig.EndAfterSeconds or leftRadius then
		endChase(input, true)
	elseif unseenFor >= ChaseConfig.LostAfterSeconds then
		state = "Lost"
	else
		state = "Chase"
	end
end

local function smoothstep(edge0: number, edge1: number, x: number): number
	local t = math.clamp((x - edge0) / (edge1 - edge0), 0, 1)
	return t * t * (3 - 2 * t)
end

function TerrorMusic.Init(bus: SoundGroup)
	if next(layers) ~= nil then
		return
	end
	layers.Lurk = makeSound("TerrorLurk", Config.Lurk, true, bus)
	layers.Chase = makeSound("TerrorChase", Config.Chase, true, bus)
	layers.Lost = makeSound("TerrorLost", Config.Lost, true, bus)
	stingers.Intro = makeSound("TerrorChaseIntro", Config.Intro, false, bus)
	stingers.End = makeSound("TerrorChaseEnd", Config.End, false, bus)
	task.spawn(function()
		local all: { Instance } = {}
		for _, sound in layers do
			table.insert(all, sound)
		end
		for _, sound in stingers do
			table.insert(all, sound)
		end
		pcall(function()
			ContentProvider:PreloadAsync(all)
		end)
	end)
end

--[[
	Call every frame. Returns the level (0..1) for the regular match music bed, which
	fades out as the terror music takes over.
]]
function TerrorMusic.Update(dt: number, input: Input): number
	if next(layers) == nil then
		return 1
	end
	if not input.InMatch then
		if running then
			stopLayers()
		end
		return 1
	end
	if not running then
		startLayers()
	end

	updateState(input)

	local closeness = math.clamp(input.Closeness, 0, 1)
	local targets: { [LayerName]: number } = { Lurk = 0, Chase = 0, Lost = 0 }
	local bedTarget = 1
	if state == "Lurk" then
		targets.Lurk = closeness ^ 0.75
		bedTarget = 1 - smoothstep(0, BED_GONE_AT, closeness)
	elseif state == "Chase" then
		targets.Chase = 0.8 + 0.2 * closeness
		bedTarget = 0
	elseif state == "Lost" then
		targets.Lost = 0.75 + 0.25 * closeness
		bedTarget = 0
	end

	local volumes = Config.Volumes :: { [string]: number }
	for _, name in LAYER_NAMES do
		local target = targets[name]
		local rate = if target > levels[name] then FADE_IN_RATE[name] else FADE_OUT_RATE[name]
		levels[name] += (target - levels[name]) * expAlpha(rate, dt)
		layers[name].Volume = levels[name] * (volumes[name] or 0.6)
	end
	bedLevel += (bedTarget - bedLevel) * expAlpha(if bedTarget > bedLevel then BED_IN_RATE else BED_OUT_RATE, dt)

	local clock = os.clock()
	if clock >= nextResyncAt then
		nextResyncAt = clock + RESYNC_INTERVAL
		resync()
	end
	return bedLevel
end

function TerrorMusic.GetState(): State
	return state
end

return TerrorMusic
