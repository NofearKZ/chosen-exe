--!strict
--[[
	WorldMoodController (client)
	Blends the arena light from WorldMoods.Day toward WorldMoods.Corrupted by the
	WorldCorruption workspace attribute (set by GameManager), and lays WorldMoods.BloodFog
	over it while that match event is active.

	Scenes override the arena light: the TV-room main menu (LocalPlayer attribute
	InMainMenu) uses WorldMoods.MenuRoom, and the lobby island uses the preset named by the
	workspace attribute LobbyMood (e.g. "Eclipse"). Switching scenes blends over ~0.4 s.

	It writes ClockTime, ambient colours, the atmosphere, bloom and clouds. Brightness and the
	colour grade are only published (GetBase): AudioVFXController writes those, adding
	lightning and the Terror Radius dread on top.
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local WorldMoods = require(ReplicatedStorage.Shared.Configs.WorldMoods)

type Mood = WorldMoods.Mood

local CORRUPTION_RATE = 0.35 -- share of the gap closed per second (about 3 s to settle)
local FOG_RATE = 0.8
local UPDATE_INTERVAL = 0.1
local SCENE_RATE = 8 -- share of the gap between scenes closed per second

local WorldMoodController = {}

local started = false
local corruption = 0
local fogWeight = 0
local current: Mood = WorldMoods.Day
local player = Players.LocalPlayer

local function readTargetCorruption(): number
	local value = workspace:GetAttribute(WorldMoods.CorruptionAttribute)
	return if type(value) == "number" then math.clamp(value, 0, 1) else 0
end

local function scenePreset(): Mood?
	if player ~= nil and player:GetAttribute("InMainMenu") == true then
		return WorldMoods.MenuRoom
	end
	local sceneName = workspace:GetAttribute(WorldMoods.SceneAttribute)
	if type(sceneName) == "string" then
		local preset = (WorldMoods :: any)[sceneName]
		if type(preset) == "table" and preset.ClockTime ~= nil then
			return preset :: Mood
		end
	end
	return nil
end

local function compute(): Mood
	local scene = scenePreset()
	if scene ~= nil then
		return WorldMoods.Blend(scene, scene, 0)
	end
	local mood = WorldMoods.Blend(WorldMoods.Day, WorldMoods.Corrupted, corruption)
	if fogWeight > 0.001 then
		local fog = WorldMoods.BloodFog
		mood.AtmosphereDensity += (fog.AtmosphereDensity - mood.AtmosphereDensity) * fogWeight
		if type(fog.AtmosphereOffset) == "number" then
			mood.AtmosphereOffset += (fog.AtmosphereOffset - mood.AtmosphereOffset) * fogWeight
		end
		mood.AtmosphereHaze += (fog.AtmosphereHaze - mood.AtmosphereHaze) * fogWeight
		mood.AtmosphereColor = mood.AtmosphereColor:Lerp(fog.AtmosphereColor, fogWeight)
		mood.AtmosphereDecay = mood.AtmosphereDecay:Lerp(fog.AtmosphereDecay, fogWeight)
	end
	return mood
end

local function setNumber(instance: Instance, property: string, value: number, epsilon: number)
	local target = instance :: any
	if math.abs(target[property] - value) > epsilon then
		target[property] = value
	end
end

local function setColor(instance: Instance, property: string, value: Color3)
	local target = instance :: any
	local now: Color3 = target[property]
	if math.abs(now.R - value.R) + math.abs(now.G - value.G) + math.abs(now.B - value.B) > 0.004 then
		target[property] = value
	end
end

local function apply(mood: Mood)
	setNumber(Lighting, "ClockTime", mood.ClockTime, 0.005)
	setColor(Lighting, "Ambient", mood.Ambient)
	setColor(Lighting, "OutdoorAmbient", mood.OutdoorAmbient)

	local atmosphere = Lighting:FindFirstChild(WorldMoods.Names.Atmosphere) or Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere == nil then
		local created = Instance.new("Atmosphere")
		created.Name = WorldMoods.Names.Atmosphere
		created.Parent = Lighting
		atmosphere = created
	end
	if atmosphere ~= nil and atmosphere:IsA("Atmosphere") then
		setNumber(atmosphere, "Density", mood.AtmosphereDensity, 0.002)
		setNumber(atmosphere, "Offset", mood.AtmosphereOffset, 0.002)
		setNumber(atmosphere, "Haze", mood.AtmosphereHaze, 0.01)
		setNumber(atmosphere, "Glare", mood.AtmosphereGlare, 0.005)
		setColor(atmosphere, "Color", mood.AtmosphereColor)
		setColor(atmosphere, "Decay", mood.AtmosphereDecay)
	end

	local bloom = Lighting:FindFirstChild(WorldMoods.Names.Bloom) or Lighting:FindFirstChildOfClass("BloomEffect")
	if bloom ~= nil and bloom:IsA("BloomEffect") then
		setNumber(bloom, "Intensity", mood.BloomIntensity, 0.005)
		setNumber(bloom, "Threshold", mood.BloomThreshold, 0.005)
		setNumber(bloom, "Size", math.floor(mood.BloomSize + 0.5), 0.5)
	end

	local sky = Lighting:FindFirstChild(WorldMoods.Names.Sky) or Lighting:FindFirstChildOfClass("Sky")
	if sky ~= nil and sky:IsA("Sky") and scenePreset() == nil then
		local imgs = GameConfigs.Images
		if type(imgs.SkyArenaFt) == "string" and imgs.SkyArenaFt ~= "" and sky.SkyboxFt ~= imgs.SkyArenaFt then
			sky.SkyboxFt = imgs.SkyArenaFt
			sky.SkyboxBk = imgs.SkyArenaBk
			sky.SkyboxLf = imgs.SkyArenaLf
			sky.SkyboxRt = imgs.SkyArenaRt
			sky.SkyboxUp = imgs.SkyArenaUp
			sky.SkyboxDn = imgs.SkyArenaDn
		end
	end

	local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if clouds ~= nil then
		setNumber(clouds, "Cover", mood.CloudCover, 0.003)
		setNumber(clouds, "Density", mood.CloudDensity, 0.003)
		setColor(clouds, "Color", mood.CloudColor)
	end
end

-- Baseline for the values AudioVFXController owns (Brightness and the colour grade).
function WorldMoodController.GetBase(): Mood
	return current
end

-- Smoothed corruption, 0 (Day) .. 1 (Corrupted).
function WorldMoodController.GetCorruption(): number
	return corruption
end

-- The ColorCorrectionEffect that carries the mood grade.
function WorldMoodController.GetGrade(): ColorCorrectionEffect?
	local grade = Lighting:FindFirstChild(WorldMoods.Names.Grade) or Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	return if grade ~= nil and grade:IsA("ColorCorrectionEffect") then grade else nil
end

function WorldMoodController.Start()
	if started then
		return
	end
	started = true

	corruption = readTargetCorruption()
	current = compute()
	apply(current)

	local accumulated = 0
	RunService.Heartbeat:Connect(function(dt: number)
		accumulated += dt
		if accumulated < UPDATE_INTERVAL then
			return
		end
		local step = accumulated
		accumulated = 0

		local target = readTargetCorruption()
		corruption += (target - corruption) * (1 - math.exp(-CORRUPTION_RATE * 3 * step))
		if math.abs(target - corruption) < 0.002 then
			corruption = target
		end
		local fogTarget = if workspace:GetAttribute("ActiveMatchEvent") == "BloodFog" then 1 else 0
		fogWeight += (fogTarget - fogWeight) * (1 - math.exp(-FOG_RATE * 3 * step))

		current = WorldMoods.Blend(current, compute(), 1 - math.exp(-SCENE_RATE * step))
		apply(current)
	end)
end

return WorldMoodController
