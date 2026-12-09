--!strict
--[[
	WorldMoods: the arena's light presets.

	Day is the base look: a bright, saturated midday in which something is slightly off.
	Corrupted is where the world slides to as the match goes on. GameManager publishes the
	progress as the workspace attribute WorldCorruption (0..1); WorldMoodController blends the
	two on the client. BloodFog is laid over either while that match event is active.

	Brightness and the Grade* values are the baseline only: AudioVFXController writes them,
	adding lightning and the Terror Radius dread on top.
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
	MoteColor: Color3, -- drifting motes around the camera: pollen by day, ash when corrupted
}

local WorldMoods = {}

-- Instance names in Lighting
WorldMoods.Names = {
	Sky = "MoodSky",
	Atmosphere = "MoodAtmosphere",
	Grade = "MoodGrade",
	Bloom = "MoodBloom",
}

WorldMoods.CorruptionAttribute = "WorldCorruption"

-- Corruption reached through the match before the Showdown (which jumps to 1).
WorldMoods.MaxProgressCorruption = 0.8

-- Lightning and thunder only roll in once the world is this corrupted.
WorldMoods.StormFromCorruption = 0.5

WorldMoods.Day = {
	ClockTime = 13.8,
	Brightness = 2.15,
	Ambient = Color3.fromRGB(64, 70, 82),
	OutdoorAmbient = Color3.fromRGB(112, 126, 146),
	GradeSaturation = 0.06,
	GradeContrast = 0.12,
	GradeTint = Color3.fromRGB(242, 246, 255),
	AtmosphereDensity = 0.54,
	AtmosphereOffset = 0.04,
	AtmosphereHaze = 3.2,
	AtmosphereGlare = 0.14,
	AtmosphereColor = Color3.fromRGB(132, 148, 168),
	AtmosphereDecay = Color3.fromRGB(64, 78, 102),
	BloomIntensity = 0.35,
	BloomThreshold = 1.5,
	BloomSize = 24,
	CloudCover = 0.65,
	CloudDensity = 0.72,
	CloudColor = Color3.fromRGB(228, 234, 244),
	MoteColor = Color3.fromRGB(230, 238, 248),
} :: Mood

WorldMoods.Corrupted = {
	ClockTime = 16.5,
	Brightness = 2.05,
	Ambient = Color3.fromRGB(104, 72, 84),
	OutdoorAmbient = Color3.fromRGB(152, 98, 110),
	GradeSaturation = -0.14,
	GradeContrast = 0.12,
	GradeTint = Color3.fromRGB(255, 222, 224),
	AtmosphereDensity = 0.56,
	AtmosphereOffset = 0.06,
	AtmosphereHaze = 3.2,
	AtmosphereGlare = 0.34,
	AtmosphereColor = Color3.fromRGB(176, 78, 90),
	AtmosphereDecay = Color3.fromRGB(112, 52, 68),
	BloomIntensity = 0.58,
	BloomThreshold = 1.15,
	BloomSize = 26,
	CloudCover = 0.78,
	CloudDensity = 0.82,
	CloudColor = Color3.fromRGB(142, 60, 72),
	MoteColor = Color3.fromRGB(218, 134, 142),
} :: Mood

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
} :: Mood

-- Lobby "Red Eclipse": a dark island under a blacked-out sun with a red corona.
-- The lobby island builder sets workspace attribute LobbyMood = "Eclipse".
WorldMoods.Eclipse = {
	ClockTime = 16.4,
	Brightness = 2.6,
	Ambient = Color3.fromRGB(110, 78, 88),
	OutdoorAmbient = Color3.fromRGB(165, 100, 104),
	GradeSaturation = -0.1,
	GradeContrast = 0.2,
	GradeTint = Color3.fromRGB(255, 212, 212),
	AtmosphereDensity = 0.30,
	AtmosphereOffset = 0.08,
	AtmosphereHaze = 1.35,
	AtmosphereGlare = 0.4,
	AtmosphereColor = Color3.fromRGB(170, 46, 46),
	AtmosphereDecay = Color3.fromRGB(70, 14, 24),
	BloomIntensity = 0.8,
	BloomThreshold = 1.0,
	BloomSize = 28,
	CloudCover = 0,
	CloudDensity = 0,
	CloudColor = Color3.fromRGB(60, 16, 20),
	MoteColor = Color3.fromRGB(210, 70, 60),
} :: Mood

WorldMoods.SceneAttribute = "LobbyMood"

-- Laid over the blend while the BloodFog match event is active (eerie thick crimson mist, still readable!).
WorldMoods.BloodFog = {
	AtmosphereDensity = 0.66,
	AtmosphereOffset = 0.04,
	AtmosphereHaze = 4.0,
	AtmosphereColor = Color3.fromRGB(176, 56, 70),
	AtmosphereDecay = Color3.fromRGB(108, 38, 52),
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
