--!strict
--[[
	WorldMoods: the light presets.

	The arena is always NIGHT: a cool, moonlit night that stays readable (silhouettes and
	ground visible, warm lights on altars, pads and springs as landmarks). The time of day
	never changes during a match.

	"Day for night": the engine blacks out any skybox after dusk, so the arena runs at a
	morning ClockTime with a dim, cold sun drawn as the moon (NightSky.SunTextureId) over a
	painted night skybox with its own stars. Brightness, ColorShiftTop and the ambients make
	it read as moonlight. Tension rises only through NightTense: thicker haze, a
	harsher grade and a faint red tint. GameManager publishes match progress as the workspace
	attribute WorldCorruption (0..1, the finale jumps to 1); WorldMoodController blends Night
	toward NightTense by it. BloodFog is laid over either while that match event is active.

	Brightness and the Grade* values are the baseline only: AudioVFXController writes them,
	adding lightning and the Terror Radius dread on top.

	Fog is layered: the Atmosphere (distance fog, kept low so it pools in the valleys), a
	ground mist that follows the camera (big soft sprites a few studs over the terrain,
	MistOpacity / MistColor) and the hand-placed ValleyMist volumes in the arena. A faint
	depth of field softens the far distance and the moon/corona casts light shafts.
	WorldMoods.Render holds the renderer settings shared by every scene (realistic lighting
	style, soft moon shadows, full environment reflections).
]]

export type Mood = {
	ClockTime: number,
	Brightness: number,
	Ambient: Color3,
	OutdoorAmbient: Color3,
	GradeSaturation: number,
	GradeContrast: number,
	GradeTint: Color3,
	AtmosphereDensity: number,
	AtmosphereOffset: number,
	AtmosphereHaze: number,
	AtmosphereGlare: number,
	AtmosphereColor: Color3,
	AtmosphereDecay: Color3,
	BloomIntensity: number,
	BloomThreshold: number,
	BloomSize: number,
	CloudCover: number,
	CloudDensity: number,
	CloudColor: Color3,
	MoteColor: Color3, -- drifting motes around the camera: dust at night, ash when tense
	Exposure: number, -- Lighting.ExposureCompensation (keeps the night readable on phones)
	ColorShiftTop: Color3, -- Lighting.ColorShift_Top: the colour of the key light (moon / sun)
	MistOpacity: number, -- ground mist around the camera, 0 (none) .. 1 (thick)
	MistColor: Color3,
	DofFarIntensity: number, -- depth of field blur on the far distance (0 = off)
	SunRaysIntensity: number, -- light shafts from the moon / eclipse corona
}

local WorldMoods = {}

-- Instance names in Lighting
WorldMoods.Names = {
	Sky = "MoodSky",
	Atmosphere = "MoodAtmosphere",
	Grade = "MoodGrade",
	Bloom = "MoodBloom",
	Dof = "MoodDepthOfField",
	SunRays = "MoodSunRays",
	Mist = "MoodGroundMist",
}

-- Renderer settings for every scene (Lighting.Technology is deprecated: LightingStyle and
-- PrioritizeLightingQuality replace it).
WorldMoods.Render = {
	LightingStyle = Enum.LightingStyle.Realistic,
	PrioritizeLightingQuality = true,
	ShadowSoftness = 0.32, -- moonlight: soft-edged shadows
	EnvironmentDiffuseScale = 1,
	EnvironmentSpecularScale = 1,
	AmbientOcclusionIntensity = 1,
}

WorldMoods.CorruptionAttribute = "WorldCorruption"

-- Corruption reached through the match before the Showdown (which jumps to 1).
WorldMoods.MaxProgressCorruption = 0.8

-- Lightning and thunder only roll in once the world is this corrupted.
WorldMoods.StormFromCorruption = 0.5

WorldMoods.Night = {
	ClockTime = 9.2, -- the "sun" is the moon (see NightSky): high in the east, long soft shadows
	Brightness = 1.9,
	Ambient = Color3.fromRGB(58, 62, 78),
	OutdoorAmbient = Color3.fromRGB(94, 104, 132),
	GradeSaturation = -0.06,
	GradeContrast = 0.14,
	GradeTint = Color3.fromRGB(232, 238, 255),
	AtmosphereDensity = 0.42, -- moonlit fog: far ruins and hills fade to blue-grey
	AtmosphereOffset = 0.05,
	AtmosphereHaze = 2.2,
	AtmosphereGlare = 0,
	AtmosphereColor = Color3.fromRGB(88, 100, 132),
	AtmosphereDecay = Color3.fromRGB(46, 54, 84),
	BloomIntensity = 0.55,
	BloomThreshold = 1.3,
	BloomSize = 22,
	CloudCover = 0.45,
	CloudDensity = 0.3,
	CloudColor = Color3.fromRGB(40, 46, 64),
	MoteColor = Color3.fromRGB(176, 196, 255),
	Exposure = 0.35,
	ColorShiftTop = Color3.fromRGB(150, 172, 230),
	MistOpacity = 0.85,
	MistColor = Color3.fromRGB(150, 165, 200),
	DofFarIntensity = 0.12,
	SunRaysIntensity = 0.035,
} :: Mood

-- Same night, later in the match: denser haze, harsher contrast, a red cast in the
-- moonlight and the mist. Still readable: the ambients stay close to Night.
WorldMoods.NightTense = {
	ClockTime = 9.2,
	Brightness = 1.7,
	Ambient = Color3.fromRGB(64, 54, 64),
	OutdoorAmbient = Color3.fromRGB(102, 86, 104),
	GradeSaturation = -0.08,
	GradeContrast = 0.2,
	GradeTint = Color3.fromRGB(255, 222, 228),
	AtmosphereDensity = 0.46,
	AtmosphereOffset = 0.05,
	AtmosphereHaze = 2.4,
	AtmosphereGlare = 0,
	AtmosphereColor = Color3.fromRGB(96, 54, 66),
	AtmosphereDecay = Color3.fromRGB(52, 24, 34),
	BloomIntensity = 0.65,
	BloomThreshold = 1.2,
	BloomSize = 24,
	CloudCover = 0.6,
	CloudDensity = 0.45,
	CloudColor = Color3.fromRGB(70, 34, 44),
	MoteColor = Color3.fromRGB(232, 128, 138),
	Exposure = 0.3,
	ColorShiftTop = Color3.fromRGB(196, 150, 170),
	MistOpacity = 1,
	MistColor = Color3.fromRGB(170, 118, 132),
	DofFarIntensity = 0.16,
	SunRaysIntensity = 0.03,
} :: Mood

-- The night sky of the arena: a painted night skybox (gradient, low cloud bands, stars,
-- a faint crimson glow on the far horizon; tools: scratchpad skygen) and the moon drawn
-- as the sun. Roblox's Lf face is the +X side, Rt the -X side.
WorldMoods.NightSky = {
	Skybox = {
		Bk = "rbxassetid://77225691361602",
		Dn = "rbxassetid://115375949961476",
		Ft = "rbxassetid://97046376839150",
		Lf = "rbxassetid://95778914619950",
		Rt = "rbxassetid://75318415956699",
		Up = "rbxassetid://74514753663267",
	} :: { Bk: string, Dn: string, Ft: string, Lf: string, Rt: string, Up: string }?,
	StarCount = 0, -- the skybox carries the stars (the engine shows none in daylight)
	SunTextureId = "rbxasset://sky/moon.jpg",
	SunAngularSize = 11,
	MoonAngularSize = 14,
	CelestialBodiesShown = true,
}

-- Main menu: a dark bedroom at night, lit by the CRT, a lamp and the moon through the window.
WorldMoods.MenuRoom = {
	ClockTime = 0.0,
	Brightness = 1.0,
	Ambient = Color3.fromRGB(78, 76, 100),
	OutdoorAmbient = Color3.fromRGB(70, 74, 104),
	GradeSaturation = -0.08,
	GradeContrast = 0.14,
	GradeTint = Color3.fromRGB(226, 234, 255),
	AtmosphereDensity = 0,
	AtmosphereOffset = 0,
	AtmosphereHaze = 0,
	AtmosphereGlare = 0,
	AtmosphereColor = Color3.fromRGB(20, 24, 40),
	AtmosphereDecay = Color3.fromRGB(10, 12, 20),
	BloomIntensity = 0.9,
	BloomThreshold = 0.9,
	BloomSize = 28,
	CloudCover = 0,
	CloudDensity = 0,
	CloudColor = Color3.fromRGB(40, 40, 52),
	MoteColor = Color3.fromRGB(190, 200, 230),
	Exposure = 0,
	ColorShiftTop = Color3.fromRGB(178, 186, 198),
	MistOpacity = 0,
	MistColor = Color3.fromRGB(120, 124, 150),
	DofFarIntensity = 0,
	SunRaysIntensity = 0,
} :: Mood

-- Lobby "Red Eclipse": a dark island under a blacked-out sun with a red corona.
-- The lobby island builder sets workspace attribute LobbyMood = "Eclipse".
-- Neutral, dark base (the eclipse dims the day to a star-lit dusk); red is only the
-- accent: the corona, the low key light, the far haze and the island's own lamps.
WorldMoods.Eclipse = {
	ClockTime = 16.4,
	Brightness = 1.6,
	Ambient = Color3.fromRGB(66, 62, 72),
	OutdoorAmbient = Color3.fromRGB(104, 98, 112),
	GradeSaturation = -0.12,
	GradeContrast = 0.18,
	GradeTint = Color3.fromRGB(246, 236, 238),
	AtmosphereDensity = 0.34,
	AtmosphereOffset = 0.08,
	AtmosphereHaze = 1.5,
	AtmosphereGlare = 0.3,
	AtmosphereColor = Color3.fromRGB(72, 40, 48),
	AtmosphereDecay = Color3.fromRGB(34, 16, 24),
	BloomIntensity = 0.6,
	BloomThreshold = 1.15,
	BloomSize = 24,
	CloudCover = 0,
	CloudDensity = 0,
	CloudColor = Color3.fromRGB(60, 16, 20),
	MoteColor = Color3.fromRGB(200, 90, 84),
	Exposure = 0.1,
	ColorShiftTop = Color3.fromRGB(255, 168, 150),
	MistOpacity = 0.6,
	MistColor = Color3.fromRGB(170, 112, 116),
	DofFarIntensity = 0.1,
	SunRaysIntensity = 0.09, -- shafts from the red corona
} :: Mood

WorldMoods.SceneAttribute = "LobbyMood"

-- Laid over the blend while the BloodFog match event is active (eerie thick crimson mist, still readable!).
WorldMoods.BloodFog = {
	AtmosphereDensity = 0.66,
	AtmosphereOffset = 0.04,
	AtmosphereHaze = 4.0,
	AtmosphereColor = Color3.fromRGB(176, 56, 70),
	AtmosphereDecay = Color3.fromRGB(108, 38, 52),
	MistOpacity = 1,
	MistColor = Color3.fromRGB(190, 62, 76),
}

-- Blend two moods field by field (numbers lerp, colours lerp).
function WorldMoods.Blend(a: Mood, b: Mood, t: number): Mood
	local out = {}
	for key, value in a :: any do
		local other = (b :: any)[key]
		if typeof(value) == "number" then
			out[key] = value + (other - value) * t
		elseif typeof(value) == "Color3" then
			out[key] = value:Lerp(other, t)
		end
	end
	return (out :: any) :: Mood
end

return WorldMoods
