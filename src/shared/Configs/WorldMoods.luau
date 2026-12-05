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
	ClockTime = 13.0,
	Brightness = 2.6,
	Ambient = Color3.fromRGB(70, 74, 84),
	OutdoorAmbient = Color3.fromRGB(128, 140, 160),
	GradeSaturation = 0.15,
	GradeContrast = 0.08,
	GradeTint = Color3.fromRGB(255, 250, 240),
	AtmosphereDensity = 0.22,
	AtmosphereOffset = 0.1,
	AtmosphereHaze = 0.4,
	AtmosphereGlare = 0.2,
	AtmosphereColor = Color3.fromRGB(199, 220, 255),
	AtmosphereDecay = Color3.fromRGB(106, 142, 196),
	BloomIntensity = 0.35,
	BloomThreshold = 1.6,
	BloomSize = 24,
	CloudCover = 0.5,
	CloudDensity = 0.6,
	CloudColor = Color3.fromRGB(255, 255, 255),
	MoteColor = Color3.fromRGB(255, 246, 220),
} :: Mood

WorldMoods.Corrupted = {
	ClockTime = 18.2,
	Brightness = 1.4,
	Ambient = Color3.fromRGB(60, 30, 30),
	OutdoorAmbient = Color3.fromRGB(90, 40, 40),
	GradeSaturation = -0.35,
	GradeContrast = 0.3,
	GradeTint = Color3.fromRGB(255, 170, 160),
	AtmosphereDensity = 0.38,
	AtmosphereOffset = 0.2,
	AtmosphereHaze = 2.0,
	AtmosphereGlare = 0.4,
	AtmosphereColor = Color3.fromRGB(160, 40, 30),
	AtmosphereDecay = Color3.fromRGB(60, 10, 20),
	BloomIntensity = 0.7,
	BloomThreshold = 1.0,
	BloomSize = 28,
	CloudCover = 0.75,
	CloudDensity = 0.8,
	CloudColor = Color3.fromRGB(90, 20, 20),
	MoteColor = Color3.fromRGB(120, 90, 90),
} :: Mood

-- Laid over the blend while the BloodFog match event is active.
WorldMoods.BloodFog = {
	AtmosphereDensity = 0.75,
	AtmosphereHaze = 3.0,
	AtmosphereColor = Color3.fromRGB(120, 10, 20),
	AtmosphereDecay = Color3.fromRGB(60, 5, 10),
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
