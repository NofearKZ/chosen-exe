--!strict
--[[
	WorldMoodController (client)
	The arena is always night: it blends WorldMoods.Night toward WorldMoods.NightTense by
	the WorldCorruption workspace attribute (set by GameManager; the time of day never
	changes), and lays WorldMoods.BloodFog over it while that match event is active.

	Scenes override the arena light: the TV-room main menu (LocalPlayer attribute
	InMainMenu) uses WorldMoods.MenuRoom, and the lobby island uses the preset named by the
	workspace attribute LobbyMood (e.g. "Eclipse"). Switching scenes blends over ~0.4 s.

	It writes ClockTime, exposure, ambient and key-light colours, the atmosphere, bloom, clouds and the
	night sky (WorldMoods.NightSky; scenes keep their own sky), the renderer settings
	(WorldMoods.Render), the far depth of field, the moon's light shafts and the ground mist that
	drifts around the camera. Brightness and the
	colour grade are only published (GetBase): AudioVFXController writes those, adding
	lightning and the Terror Radius dread on top.
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local WorldMoods = require(ReplicatedStorage.Shared.Configs.WorldMoods)

type Mood = WorldMoods.Mood

local CORRUPTION_RATE = 0.35 -- share of the gap closed per second (about 3 s to settle)
local FOG_RATE = 0.8
local UPDATE_INTERVAL = 0.1
local SCENE_RATE = 8 -- share of the gap between scenes closed per second

-- Ground mist: one emitter box that follows the camera a few studs over the terrain.
local MIST_TEXTURE = "rbxasset://textures/particles/smoke_main.dds"
local MIST_BOX = Vector3.new(200, 7, 200)
local MIST_RATE = 7
local MIST_PEAK_ALPHA = 0.36 -- opacity of one sprite at MistOpacity 1

local WorldMoodController = {}

local started = false
local corruption = 0
local fogWeight = 0
local current: Mood = WorldMoods.Night
local player = Players.LocalPlayer
local mistPart: Part? = nil
local mistEmitter: ParticleEmitter? = nil
local mistShownAlpha = -1
local mistShownColor: Color3? = nil

local mistRayParams = RaycastParams.new()
mistRayParams.FilterType = Enum.RaycastFilterType.Exclude
mistRayParams.IgnoreWater = false
mistRayParams.RespectCanCollide = true -- the floor, not decals, foliage or effect parts

local function readTargetCorruption(): number
	local value = workspace:GetAttribute(WorldMoods.CorruptionAttribute)
	local base = if type(value) == "number" then math.clamp(value, 0, 1) else 0
	local restoredAttr = workspace:GetAttribute("RestoredAltars")
	local restoredCount = if type(restoredAttr) == "number" then math.floor(restoredAttr) else 0
	local altarsFolder = workspace:FindFirstChild("Altars")
	if altarsFolder ~= nil then
		local completed = 0
		for _, altar in altarsFolder:GetChildren() do
			if altar:GetAttribute("Completed") == true then
				completed += 1
			end
		end
		if completed > restoredCount then
			restoredCount = completed
		end
	end
	if restoredCount > 0 then
		local byFire = math.clamp(restoredCount / 7, 0, 1)
		return math.max(base, byFire)
	end
	return base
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
	local mood = WorldMoods.Blend(WorldMoods.Night, WorldMoods.NightTense, corruption)
	if fogWeight > 0.001 then
		local fog = WorldMoods.BloodFog
		mood.AtmosphereDensity += (fog.AtmosphereDensity - mood.AtmosphereDensity) * fogWeight
		if type(fog.AtmosphereOffset) == "number" then
			mood.AtmosphereOffset += (fog.AtmosphereOffset - mood.AtmosphereOffset) * fogWeight
		end
		mood.AtmosphereHaze += (fog.AtmosphereHaze - mood.AtmosphereHaze) * fogWeight
		mood.AtmosphereColor = mood.AtmosphereColor:Lerp(fog.AtmosphereColor, fogWeight)
		mood.AtmosphereDecay = mood.AtmosphereDecay:Lerp(fog.AtmosphereDecay, fogWeight)
		mood.MistOpacity += (fog.MistOpacity - mood.MistOpacity) * fogWeight
		mood.MistColor = mood.MistColor:Lerp(fog.MistColor, fogWeight)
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

-- The engine's default sky faces (darkened by the engine at night).
local DEFAULT_SKY = {
	Bk = "rbxasset://textures/sky/sky512_bk.tex",
	Dn = "rbxasset://textures/sky/sky512_dn.tex",
	Ft = "rbxasset://textures/sky/sky512_ft.tex",
	Lf = "rbxasset://textures/sky/sky512_lf.tex",
	Rt = "rbxasset://textures/sky/sky512_rt.tex",
	Up = "rbxasset://textures/sky/sky512_up.tex",
}

local function applyNightSky(sky: Sky)
	local spec = WorldMoods.NightSky
	local faces = spec.Skybox or DEFAULT_SKY
	if sky.SkyboxBk ~= faces.Bk then
		sky.SkyboxBk = faces.Bk
		sky.SkyboxDn = faces.Dn
		sky.SkyboxFt = faces.Ft
		sky.SkyboxLf = faces.Lf
		sky.SkyboxRt = faces.Rt
		sky.SkyboxUp = faces.Up
	end
	if sky.StarCount ~= spec.StarCount then
		sky.StarCount = spec.StarCount
	end
	if sky.CelestialBodiesShown ~= spec.CelestialBodiesShown then
		sky.CelestialBodiesShown = spec.CelestialBodiesShown
	end
	if sky.MoonAngularSize ~= spec.MoonAngularSize then
		sky.MoonAngularSize = spec.MoonAngularSize
	end
	if sky.SunTextureId ~= spec.SunTextureId then
		sky.SunTextureId = spec.SunTextureId
	end
	if sky.SunAngularSize ~= spec.SunAngularSize then
		sky.SunAngularSize = spec.SunAngularSize
	end
end

local function applyRender()
	local render = WorldMoods.Render
	local lighting = Lighting :: any
	for key, value in render :: any do
		local ok, now = pcall(function()
			return lighting[key]
		end)
		if ok and now ~= value then
			pcall(function()
				lighting[key] = value
			end)
		end
	end
end

local function ensureEffect(name: string, className: string): Instance
	local existing = Lighting:FindFirstChild(name)
	if existing ~= nil and existing.ClassName == className then
		return existing
	end
	local created = Instance.new(className)
	created.Name = name
	if created:IsA("DepthOfFieldEffect") then
		created.NearIntensity = 0.05
		created.FocusDistance = 28
		created.InFocusRadius = 64
		created.FarIntensity = 0.24
	elseif created:IsA("SunRaysEffect") then
		created.Spread = 0.82
		created.Intensity = 0.14
	end
	created.Parent = Lighting
	return created
end

local function ensureMist(): (Part, ParticleEmitter)
	if mistPart ~= nil and mistEmitter ~= nil and mistPart.Parent ~= nil then
		return mistPart, mistEmitter
	end
	local part = Instance.new("Part")
	part.Name = WorldMoods.Names.Mist
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = MIST_BOX
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "Mist"
	emitter.Texture = MIST_TEXTURE
	emitter.Shape = Enum.ParticleEmitterShape.Box
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	emitter.Rate = MIST_RATE
	emitter.Lifetime = NumberRange.new(10, 15)
	emitter.Speed = NumberRange.new(0.3, 1.1)
	emitter.SpreadAngle = Vector2.new(180, 8)
	emitter.Acceleration = Vector3.new(0.25, 0, 0.1) -- a slow drift with the wind
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 16),
		NumberSequenceKeypoint.new(1, 30),
	})
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-5, 5)
	emitter.LightInfluence = 0.55 -- catches wildfire glow & altar lights while staying visible at night
	emitter.LightEmission = 0.06
	emitter.Brightness = 1
	emitter.Parent = part
	part.Parent = workspace.CurrentCamera
	mistPart = part
	mistEmitter = emitter
	mistShownAlpha = -1
	mistShownColor = nil
	return part, emitter
end

local function applyMist(mood: Mood)
	local part, emitter = ensureMist()
	local alpha = math.clamp(mood.MistOpacity, 0, 1) * MIST_PEAK_ALPHA
	emitter.Enabled = alpha > 0.004
	if math.abs(alpha - mistShownAlpha) > 0.004 then
		mistShownAlpha = alpha
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 1 - alpha),
			NumberSequenceKeypoint.new(0.7, 1 - alpha),
			NumberSequenceKeypoint.new(1, 1),
		})
	end
	if mistShownColor == nil or (mistShownColor :: Color3):ToHex() ~= mood.MistColor:ToHex() then
		mistShownColor = mood.MistColor
		emitter.Color = ColorSequence.new(mood.MistColor)
	end
	-- Hover the box over the ground under the camera (or the water surface).
	local camera = workspace.CurrentCamera
	if camera ~= nil and emitter.Enabled then
		local at = camera.CFrame.Position
		local ignore: { Instance } = { camera }
		for _, other in Players:GetPlayers() do
			if other.Character ~= nil then
				table.insert(ignore, other.Character)
			end
		end
		mistRayParams.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(at + Vector3.new(0, 4, 0), Vector3.new(0, -400, 0), mistRayParams)
		local groundY = if hit then hit.Position.Y else at.Y - 10
		part.CFrame = CFrame.new(at.X, groundY + MIST_BOX.Y * 0.5 + 0.5, at.Z)
	end
end

local function apply(mood: Mood)
	setNumber(Lighting, "ClockTime", mood.ClockTime, 0.005)
	setNumber(Lighting, "ExposureCompensation", mood.Exposure, 0.005)
	setColor(Lighting, "Ambient", mood.Ambient)
	setColor(Lighting, "OutdoorAmbient", mood.OutdoorAmbient)
	setColor(Lighting, "ColorShift_Top", mood.ColorShiftTop)
	if mood.ColorShiftBottom ~= nil then
		setColor(Lighting, "ColorShift_Bottom", mood.ColorShiftBottom)
	end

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
		applyNightSky(sky)
	end

	local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if clouds ~= nil then
		setNumber(clouds, "Cover", mood.CloudCover, 0.003)
		setNumber(clouds, "Density", mood.CloudDensity, 0.003)
		setColor(clouds, "Color", mood.CloudColor)
	end

	local grade = Lighting:FindFirstChild(WorldMoods.Names.Grade) or Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	if grade ~= nil and grade:IsA("ColorCorrectionEffect") and type(mood.GradeBrightness) == "number" then
		setNumber(grade, "Brightness", mood.GradeBrightness, 0.003)
	end

	local dof = ensureEffect(WorldMoods.Names.Dof, "DepthOfFieldEffect")
	if dof:IsA("DepthOfFieldEffect") then
		setNumber(dof, "FarIntensity", mood.DofFarIntensity, 0.003)
		if type(mood.DofNearIntensity) == "number" then
			setNumber(dof, "NearIntensity", mood.DofNearIntensity, 0.003)
		end
		if type(mood.DofInFocusRadius) == "number" then
			setNumber(dof, "InFocusRadius", mood.DofInFocusRadius, 0.25)
		end
		-- Dynamic camera-to-character autofocus so gameplay stays razor-sharp while distant horror fog softens
		local targetFocus = 28
		local cam = workspace.CurrentCamera
		local char = if player ~= nil then player.Character else nil
		local hrp = if char ~= nil then char:FindFirstChild("HumanoidRootPart") else nil
		if cam ~= nil and hrp ~= nil and hrp:IsA("BasePart") then
			local dist = (cam.CFrame.Position - hrp.Position).Magnitude
			targetFocus = math.clamp(dist + 8, 16, 65)
		end
		setNumber(dof, "FocusDistance", targetFocus, 0.4)
	end
	local rays = ensureEffect(WorldMoods.Names.SunRays, "SunRaysEffect")
	if rays:IsA("SunRaysEffect") then
		setNumber(rays, "Intensity", mood.SunRaysIntensity, 0.002)
		setNumber(rays, "Spread", 0.82, 0.01)
	end
	applyMist(mood)
end

-- Baseline for the values AudioVFXController owns (Brightness and the colour grade).
function WorldMoodController.GetBase(): Mood
	return current
end

-- Smoothed tension, 0 (Night) .. 1 (NightTense).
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

	applyRender()
	corruption = readTargetCorruption()
	current = compute()
	apply(current)

	local accumulated = 0
	local renderCheck = 0
	RunService.Heartbeat:Connect(function(dt: number)
		accumulated += dt
		if accumulated < UPDATE_INTERVAL then
			return
		end
		local step = accumulated
		accumulated = 0
		-- The engine can drop renderer settings written while the place is still loading.
		renderCheck += step
		if renderCheck >= 2 then
			renderCheck = 0
			applyRender()
		end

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
