--!strict
--[[
	GameConfigs
	Single source of truth for every tunable value from the GDD (CHOSEN.EXE).

	Shared module: required by both server and client, so never put secrets here.
	The whole table is deep-frozen at load; any attempt to change it at runtime errors.
	Values marked PLACEHOLDER are not specified in the GDD and still need balancing.

	Brand-safety rule (GDD): only stylized codenames in identifiers, UI strings and asset names.
]]

--------------------------------------------------------------------------------
-- Types
--------------------------------------------------------------------------------

export type Role = "Survivor" | "Killer"
export type MatchMode = "Casual" | "Ranked"
export type Rarity = "Common" | "Rare" | "Epic" | "Legendary" | "Mythic" | "Hyper"
export type SurvivorClass = "Runner" | "Stunner" | "Scanner" | "Controller"
export type KillerClass = "Chaser" | "Stealth" | "Controller" | "Juggernaut"
export type RankId = "D" | "C" | "B" | "A" | "S" | "X"
export type MatchEventId = "BloodFog" | "ChaosOverload" | "SignalJam"
export type MatchState = "Waiting" | "Draft" | "InProgress" | "Showdown" | "Ended" | "Intermission"
export type HealthState = "Healthy" | "Injured" | "Downed" | "Cocooned" | "Eliminated" | "Escaped"
export type QTEResult = "Great" | "Good" | "Fail"
-- One card of a hero transformation cutscene (GameConfigs.Super.TransformCutscenes).
export type CutsceneCaption = { At: number, Until: number, Text: string, Glitch: boolean? }
export type SuperAbility = "HomingStrike" | "ChaosBurst" | "AuraDash"
-- What a Super signature (or an Overdrive copy of a killer ability) does.
export type SuperMoveKind = "Strikes" | "Overload" | "Hold" | "Stealth" | "SpinRush" | "Pounce" | "Shockwave" | "Shell" | "Snare" | "Eclipse"
export type SuperMoveConfig = {
	Id: string,
	DisplayName: string,
	ShortLabel: string,
	Kind: SuperMoveKind,
	CooldownSeconds: number,
	Color: Color3,
	Range: number?, -- target / effect radius
	DurationSeconds: number?,
	SpeedMultiplier: number?,
	DuelDamage: number?, -- per hit (Strikes: per strike)
	Strikes: number?,
	IntervalSeconds: number?,
	Visual: string?, -- Strikes: "Streak" (only trails) | "SpinBall" | "Crimson"
	ChargeSeconds: number?,
	TickSeconds: number?,
	TickDuelDamage: number?,
	SlowMultiplier: number?,
	TelegraphSeconds: number?,
	HoldSeconds: number?,
}
export type PingType = "Help" | "KillerHere" | "Altar" | "OnMyWay" | "Danger"
export type HandicapRule = "AltarQTEChance" | "RingSpawnInterval" | "AmbientNoiseHints"
export type KillerAbilitySlot = "Primary" | "Secondary"
export type HeroAbilitySlot = "Q" | "E" | "F" | "C"
export type LobbyTab = "Play" | "Gacha" | "Wardrobe" | "Mastery" | "Quests" | "Dossier"

export type DailyQuestDef = {
	Id: string,
	Title: string,
	Metric: "AltarPercent" | "GreatQTE" | "CocoonRescue" | "KillerHit" | "MatchPlayed" | "MatchWin",
	Goal: number,
	RewardCoins: number,
	RewardNormalSpins: number,
	RewardLuckySpins: number,
}

export type KillerAbilitySpec = {
	Id: string,
	DisplayName: string,
	ShortLabel: string?,
	Description: string,
	CooldownSeconds: number,
	DurationSeconds: number?,
	Range: number?,
	SpeedMultiplier: number?,
	RequiresBloodlust: boolean?,
}

export type KillerAbilityPair = {
	Primary: KillerAbilitySpec,
	Secondary: KillerAbilitySpec,
	AlternatePrimary: KillerAbilitySpec?, -- Mimic TrueForm Q override (BlackSunPounce)
}

export type HandicapRuleConfig = {
	AtStart: number, -- value at the starting 60/40 split
	AtBalanced: number, -- value at the 50/50 floor (linear in between)
}

export type SurvivorClassInfo = {
	DisplayName: string,
	Description: string,
}

export type DossierStats = {
	Speed: number, -- 1..5
	Utility: number, -- 1..5
	Control: number, -- 1..5
}

export type AuraConfig = {
	Primary: Color3,
	Secondary: Color3,
	Rate: number,
	LightBrightness: number,
	Style: "Sparks" | "Embers" | "Wisps" | "Pulse" | "Void",
}

export type HeroAbilitySpec = {
	Id: string,
	DisplayName: string,
	ShortLabel: string,
	Description: string,
	Sfx: string,
	CooldownSeconds: number,
	DurationSeconds: number?,
	Range: number?,
	SpeedMultiplier: number?,
	StaminaRestore: number?,
	DashDistance: number?,
	LiftSpeed: number?,
	FlightSeconds: number?, -- Super-style flight window (hold Jump to climb), see FlightRules
	SlowMultiplier: number?,
	KnockbackSpeed: number?,
	StunSeconds: number?,
	ShieldHits: number?,
	RevealSeconds: number?,
	RingBonus: number?,
	Color: Color3,
}

export type HeroAbilityKit = {
	Q: HeroAbilitySpec,
	E: HeroAbilitySpec,
	F: HeroAbilitySpec,
	C: HeroAbilitySpec,
}

export type SurvivorHeroConfig = {
	DisplayName: string,
	Class: SurvivorClass,
	Rarity: Rarity,
	Title: string,
	Lore: string,
	Stats: DossierStats,
	Passive: string?, -- Optional signature passive ("SpinJump" | "RingBoost")
	PassiveDescription: string?,
}

export type StyleConfig = {
	DisplayName: string,
	Hero: string, -- key in SurvivorHeroes
	Class: SurvivorClass, -- must match the hero's class (checked at load)
	Rarity: Rarity,
	-- Accessory instance names (Handle + standard Roblox Attachment points),
	-- looked up in the style asset folder when the style is applied.
	Accessories: { string },
	-- Model name of the Super Morph used in the final phase.
	SuperMorph: string,
	-- Optional custom Super form music rbxassetid:// (highest priority during Showdown/Duel).
	SuperTheme: string?,
	-- Optional GamePass key from GameConfigs.GamePasses (excluded from Gacha rolls when set).
	GamePassKey: string?,
	-- Optional Super aura preset override ("Hyper" | "Dark").
	AuraOverride: string?,
}

export type KillerConfig = {
	DisplayName: string,
	-- Hybrid archetypes; Class Mastery points are split 50/50 between them.
	PrimaryClass: KillerClass,
	SecondaryClass: KillerClass,
	Rarity: Rarity,
	Title: string,
	Lore: string,
	Stats: DossierStats,
	DuelMaxHP: number, -- HP bar in the 1v1 Last Man Standing duel
	BaseWalkSpeed: number, -- studs/s (Roblox default Humanoid.WalkSpeed is 16)
	Morph: string, -- Full rigged R15 model name in ServerStorage.KillerMorphs
	AlternateMorph: string?, -- Secondary form model (Mimic TrueForm)
	-- Model height as a multiple of KillerSizing.SurvivorHeight (the morph is scaled to it).
	HeightScale: number,
	AlternateHeightScale: number?, -- for AlternateMorph
	Passive: string?, -- Optional killer passive ("Bloodlust" | "SpinJump" | "WeightlessGlide" | "Metamorphosis" | "HeavyPresence")
	PassiveDescription: string?,
	TerrorRadiusMultiplier: number?, -- Optional per-killer base terror radius multiplier
	Accessories: { string }, -- fallback accessory names in ServerStorage.StyleAccessories
}

export type RankTier = {
	Id: RankId,
	MinMMR: number,
}

export type MasteryTier = {
	Id: string,
	DisplayName: string,
	MinPoints: number,
}

export type MatchEventConfig = {
	DisplayName: string,
	Description: string,
	Duration: number, -- seconds
	Weight: number, -- relative chance when an event is rolled
	-- Event-specific parameters, read by MatchEventsManager.
	Modifiers: { [string]: number },
}

--------------------------------------------------------------------------------
-- Places & monetization
--------------------------------------------------------------------------------

-- Set both to the real place ids before publishing.
local LOBBY_PLACE_ID = 134888536739708 -- Public hub (start place)
-- Arena sub-place: matches only, on reserved servers. In Studio, press Play there to test a match.
local MATCH_PLACE_ID = 131761986460291

local GamePasses = {
	ChosenBlessing = 0, -- PLACEHOLDER: game pass id
}

--------------------------------------------------------------------------------
-- Servers & matchmaking
--------------------------------------------------------------------------------

-- Arena admin panel (right side of the screen in the match place).
-- Always granted: Studio playtests and the experience owner (user, or group rank >= MinGroupRank).
-- Add extra Roblox UserIds here to give them the panel on live servers.
local Admin = {
	-- Public release: false turns the panel and every admin action off on live servers
	-- (owner and UserIds included). Studio playtests always keep it for testing.
	EnabledOnLiveServers = false,
	UserIds = {} :: { number },
	MinGroupRank = 254,
	ActionCooldownSeconds = 0.75,
	RestartWaitSeconds = 15, -- max wait for a finishing match before an admin restart gives up
}

local Lobby = {
	-- Informational: the real server size is set in Game Settings.
	MinPlayers = 20,
	MaxPlayers = 40,
}

local MatchModes: { MatchMode } = { "Casual", "Ranked" }

local Matchmaking = {
	Modes = MatchModes,
	-- Match validation metadata (MatchId, IsRanked, KillerUserId, SurvivorUserIds)
	-- is written to MemoryStoreService before teleporting.
	ReservationMapName = "MatchReservations",
	ReservationTTLSeconds = 300,
	-- Ranked pairs Killer and Survivors of the exact same rank.
	RankedRequireExactRank = true,
	TickSeconds = 1,
	-- A match starts at once with Match.MaxSurvivors, or with at least Match.MinSurvivors
	-- after the oldest player in the group has waited FillWaitSeconds and nobody joined
	-- for QueueSettleSeconds (friends pressing PLAY a few seconds apart stay together).
	-- FillWaitMaxSeconds starts it anyway.
	FillWaitSeconds = 15,
	QueueSettleSeconds = 6,
	FillWaitMaxSeconds = 40,
	-- Casual only: if nobody queued as Killer (or everyone did) for this long, the server
	-- picks a random Survivor to be the Killer (or moves extra Killers to Survivor).
	RoleFillSeconds = 10,
	ReserveRetryAttempts = 3,
	TeleportRetryAttempts = 3,
	MatchInfoFetchAttempts = 8,
	MatchInfoFetchDelaySeconds = 1.5,
	RemoteCooldownSeconds = 0.5,
	-- Profiles are saved and unlocked right before a teleport (at most this long), so the
	-- next server loads them at once.
	ProfileHandOffTimeoutSeconds = 12,
	-- A player still in the lobby this long after a successful TeleportAsync is set back to Idle.
	TeleportWatchdogSeconds = 45,
	-- Studio test mode only (IsStudioTestMode inside Studio):
	StudioTestMinSurvivors = 1, -- 1 Killer + 1 Survivor is enough
	StudioTestFillWaitSeconds = 3,
	-- A lone queued Survivor starts a match without a Killer (to test altars, HUD, showdown solo).
	StudioTestAllowSoloSurvivor = true,
	-- Studio, arena place: idle players present this long are queued automatically
	-- (the first to join is the Killer when two or more are waiting).
	StudioArenaGatherSeconds = 6,
}

local Match = {
	KillerCount = 1,
	MinSurvivors = 1, -- small friend groups: 1 Killer + 1 Survivor can play; raise once the game has a crowd
	MaxSurvivors = 6,
	TimeLimitSeconds = 1800, -- 30:00 hard limit, resolved by ImpactTracker (no automatic Killer win)
	AltarCountMin = 7,
	AltarCountMax = 7,
	-- Altars and cover must stay within this radius from the arena centre (the cliff guards sit at r=382).
	ArenaPlayableRadius = 350, -- the floor runs to ~r=385
	EmeraldsRequired = 7,
	EscapePortalCount = 2,
}

--------------------------------------------------------------------------------
-- Survivors: classes, heroes, styles
--------------------------------------------------------------------------------

local SurvivorClasses: { SurvivorClass } = { "Runner", "Stunner", "Scanner", "Controller" }

local SurvivorClassInfo: { [SurvivorClass]: SurvivorClassInfo } = {
	Runner = {
		DisplayName = "Runner",
		Description = "Faster stamina recovery and vaulting.",
	},
	Stunner = {
		DisplayName = "Stunner",
		Description = "Stun/knockback skills. Longer speed boost and Killer aura reveal when hit near the Chosen.",
	},
	Scanner = {
		DisplayName = "Scanner",
		Description = "Emerald Link reveals altar auras; faster solo charging.",
	},
	Controller = {
		DisplayName = "Controller",
		Description = "Telekinetic push and a permanent Aura Link to the Chosen.",
	},
}

local SurvivorHeroes: { [string]: SurvivorHeroConfig } = {
	Speedster = {
		DisplayName = "Classic Speedster",
		Class = "Runner",
		Rarity = "Mythic",
		Title = "Blue Blur of the Ruined Valley",
		Lore = "First to enter the corrupted broadcast. Uses pure kinetic bursts, curled Spin Jumps, and team adrenaline to break chases and draw heat off the Chosen.",
		Stats = { Speed = 5, Utility = 4, Control = 2 },
		Passive = "SpinJump",
		PassiveDescription = "Double-tap [Space] or press [V] to curl into a spinning ball for an ultra-high Spin Jump.",
	},
	ModernSpeedster = {
		DisplayName = "Modern Speedster",
		Class = "Runner",
		Rarity = "Legendary",
		Title = "Supersonic Horizon Runner",
		Lore = "An evolved high-velocity runner who channels collected Rings directly into a blistering Ring Boost—trading ring-shield safety for untouchable escape speed.",
		Stats = { Speed = 5, Utility = 4, Control = 3 },
		Passive = "RingBoost",
		PassiveDescription = "Hold [V] with 10+ Rings to ignite Ring Boost (drains 2.5 Rings/s for 160% speed—dropping below 10 Rings strips ring-shield protection!).",
	},
	Project50 = {
		DisplayName = "Project 50",
		Class = "Runner",
		Rarity = "Mythic",
		Title = "Ultimate Chaos Prototype",
		Lore = "Forged inside a sealed orbital vault. Channels forbidden chaos energy to snap-blink through ambushes and pierce pursuers with golden Chaos Spears.",
		Stats = { Speed = 5, Utility = 3, Control = 4 },
	},
	Overdrive = {
		DisplayName = "Overdrive",
		Class = "Runner",
		Rarity = "Hyper",
		Title = "Neon Velocity Hacker",
		Lore = "A rogue turbine-driven frame who hijacks the island's static frequency to overclock stamina and manifest kinetic barriers on impact.",
		Stats = { Speed = 5, Utility = 4, Control = 3 },
	},
	Guardian = {
		DisplayName = "Guardian",
		Class = "Stunner",
		Rarity = "Rare",
		Title = "Shrine Keeper of the Emeralds",
		Lore = "Sworn protector of the seven shattered shrines. Stands directly between the Killer and the Chosen with Counter Guard parries and Earthquake Slams.",
		Stats = { Speed = 3, Utility = 4, Control = 5 },
	},
	Hammer = {
		DisplayName = "Hammer",
		Class = "Stunner",
		Rarity = "Common",
		Title = "Fearless Shockwave Striker",
		Lore = "Refuses to leave a single teammate trapped in a Void Cocoon. Swings her signature Piko Hammer to smash pursuers away and vault across chasms.",
		Stats = { Speed = 3, Utility = 5, Control = 4 },
	},
	Crocodile = {
		DisplayName = "Crocodile",
		Class = "Stunner",
		Rarity = "Rare",
		Title = "Heavy Bass Investigator",
		Lore = "Tracks signal anomalies across the valley. Uses armored scales to soak hits and blasts low-frequency Bass Drops that rattle Killers.",
		Stats = { Speed = 3, Utility = 4, Control = 4 },
	},
	TwinTail = {
		DisplayName = "Twin Tail",
		Class = "Scanner",
		Rarity = "Common",
		Title = "Skyline Field Engineer",
		Lore = "Decodes shrine frequencies faster than anyone alive. Spins twin tails into a rotor lift to reach high ruins and drops emergency Rings for allies.",
		Stats = { Speed = 4, Utility = 5, Control = 3 },
	},
	Rabbit = {
		DisplayName = "Rabbit",
		Class = "Scanner",
		Rarity = "Common",
		Title = "Hopeful Signal Courier",
		Lore = "Quiet, swift, and fiercely protective. Pulses warm healing light to mend Injured teammates and glides over danger with nimble ear flaps.",
		Stats = { Speed = 4, Utility = 5, Control = 2 },
	},
	Sol = {
		DisplayName = "Sol",
		Class = "Scanner",
		Rarity = "Epic",
		Title = "Ember Keeper from Beyond the Rift",
		Lore = "Crossed from a burning parallel realm to seal the corruption. Unleashes spiraling Fire Tornadoes and blazing Flame Dashes.",
		Stats = { Speed = 4, Utility = 4, Control = 4 },
	},
	Psychic = {
		DisplayName = "Psychic",
		Class = "Controller",
		Rarity = "Legendary",
		Title = "Temporal Rift Weaver",
		Lore = "Bound to the Chosen by an unseen telekinetic thread. Levitates above traps and locks Killers inside a crushing Psychic Hold.",
		Stats = { Speed = 3, Utility = 4, Control = 5 },
	},
}

-- Gacha styles: STRICTLY ONE canonical style per Hero in its own Rarity (no duplicate copies!).
-- Only Classic Speedster & Project 50 are Gacha Mythics; Modern Speedster & Psychic are Legendaries.
-- All SuperMorphs map directly to our v5 Comic-A Skinned R15 models in ServerStorage.SuperMorphs.
local Styles: { [string]: StyleConfig } = {
	-- Common (3)
	Hammer_Default = {
		DisplayName = "Hammer",
		Hero = "Hammer",
		Class = "Stunner",
		Rarity = "Common",
		Accessories = {},
		SuperMorph = "CHOSEN_v5_Hammer_Super",
	},
	TwinTail_Default = {
		DisplayName = "Twin Tail",
		Hero = "TwinTail",
		Class = "Scanner",
		Rarity = "Common",
		Accessories = {},
		SuperMorph = "CHOSEN_v5_TwinTail_Super",
	},
	Rabbit_Default = {
		DisplayName = "Rabbit",
		Hero = "Rabbit",
		Class = "Scanner",
		Rarity = "Common",
		Accessories = {},
		SuperMorph = "CHOSEN_v5_Rabbit_Super",
	},

	-- Rare (2)
	Guardian_Default = {
		DisplayName = "Guardian",
		Hero = "Guardian",
		Class = "Stunner",
		Rarity = "Rare",
		Accessories = {},
		SuperMorph = "CHOSEN_v5_Guardian_Super",
	},
	Crocodile_Default = {
		DisplayName = "Crocodile",
		Hero = "Crocodile",
		Class = "Stunner",
		Rarity = "Rare",
		Accessories = {},
		SuperMorph = "CHOSEN_v5_Crocodile_Super",
	},

	-- Epic (1)
	Sol_Default = {
		DisplayName = "Sol",
		Hero = "Sol",
		Class = "Scanner",
		Rarity = "Epic",
		Accessories = {},
		SuperMorph = "CHOSEN_v5_Sol_Super",
	},

	-- Legendary (2)
	ModernSpeedster_Default = {
		DisplayName = "Modern Speedster",
		Hero = "ModernSpeedster",
		Class = "Runner",
		Rarity = "Legendary",
		Accessories = {},
		SuperMorph = "CHOSEN_v5_ModernSpeedster_Super",
	},
	Psychic_Default = {
		DisplayName = "Psychic",
		Hero = "Psychic",
		Class = "Controller",
		Rarity = "Legendary",
		Accessories = {},
		SuperMorph = "CHOSEN_v5_Psychic_Super",
	},

	-- Mythic (ONLY 2 Gacha Mythics: Classic Speedster & Project 50!)
	Speedster_Default = {
		DisplayName = "Classic Speedster",
		Hero = "Speedster",
		Class = "Runner",
		Rarity = "Mythic",
		Accessories = {},
		SuperMorph = "CHOSEN_v5_RetroSuper",
	},
	Project50_Default = {
		DisplayName = "Project 50",
		Hero = "Project50",
		Class = "Runner",
		Rarity = "Mythic",
		Accessories = {},
		SuperMorph = "CHOSEN_v5_Project50_Super",
	},

	-- Hyper (rarer than Mythic): only Overdrive.
	Overdrive_Default = {
		DisplayName = "Overdrive",
		Hero = "Overdrive",
		Class = "Runner",
		Rarity = "Hyper",
		Accessories = {},
		SuperMorph = "CHOSEN_v5_Overdrive_Super",
	},

}

--------------------------------------------------------------------------------
-- Killers (hybrid classes)
--------------------------------------------------------------------------------

local KillerClasses: { KillerClass } = { "Chaser", "Stealth", "Controller", "Juggernaut" }

-- DuelMaxHP from the GDD; all 5 Killers map to our v5 Skinned R15 models in ServerStorage.KillerMorphs.
local Killers: { [string]: KillerConfig } = {
	OriginalX = {
		DisplayName = "Original X",
		PrimaryClass = "Chaser",
		SecondaryClass = "Stealth",
		Rarity = "Mythic",
		Title = "The First Broadcast Anomaly",
		Lore = "Born from a haunted 2011 cartridge signal. Builds Bloodlust through relentless hunts, then takes flight in a terrifying Crimson Pursuit.",
		Stats = { Speed = 5, Utility = 4, Control = 4 },
		DuelMaxHP = 300,
		BaseWalkSpeed = 43,
		Morph = "CHOSEN_v5_OriginalX",
		HeightScale = 1.5,
		Passive = "Bloodlust",
		PassiveDescription = "Land hits (+35%) and sustain visible chases (+5%/s within 45 studs) to reach 100% Bloodlust and unlock [Q] Crimson Pursuit.",
		TerrorRadiusMultiplier = 1.0,
		Accessories = { "Acc_Killer_OriginalX_Head" },
	},
	ClassicX = {
		DisplayName = "Classic X",
		PrimaryClass = "Chaser",
		SecondaryClass = "Stealth",
		Rarity = "Epic",
		Title = "16-Bit Cursed Cartridge",
		Lore = "A retro-era shadow echoing the first hero's silhouette. Bounds across vertical ruins with a curled Spin Jump and ambushes behind Static Mirages.",
		Stats = { Speed = 5, Utility = 4, Control = 3 },
		DuelMaxHP = 295,
		BaseWalkSpeed = 42.5,
		Morph = "CHOSEN_v5_ClassicX",
		HeightScale = 1.25,
		Passive = "SpinJump",
		PassiveDescription = "Double-tap [Space] or press [V] to curl into a crimson spinning ball for a high-altitude Spin Jump. Land on a survivor from above to hit them and bounce off.",
		TerrorRadiusMultiplier = 0.92,
		Accessories = { "Acc_Killer_OriginalX_Head" },
	},
	AncientX = {
		DisplayName = "Ancient X",
		PrimaryClass = "Controller",
		SecondaryClass = "Juggernaut",
		Rarity = "Legendary",
		Title = "Sovereign of the Ruined Signal",
		Lore = "A towering, battle-scarred incarnation carved with an ancient X across its chest. Shrugs off stuns with Heavy Presence and shatters shrines with Void Shockwaves.",
		Stats = { Speed = 3, Utility = 4, Control = 5 },
		DuelMaxHP = 365,
		BaseWalkSpeed = 40.5,
		Morph = "CHOSEN_v5_AncientX",
		HeightScale = 1.4,
		Passive = "HeavyPresence",
		PassiveDescription = "Natural juggernaut frame reduces all incoming stun durations by 35% and knockback by 30%.",
		TerrorRadiusMultiplier = 1.15,
		Accessories = { "Acc_Killer_AncientX_Head" },
	},
	CursedPlush = {
		DisplayName = "Cursed Plush",
		PrimaryClass = "Stealth",
		SecondaryClass = "Controller",
		Rarity = "Epic",
		Title = "The Floating Stitched Vessel",
		Lore = "A silent, stitched doll guided by a crimson antenna crystal. Glides weightlessly over terrain, ambushing from silence and lacing choke points with Stitch Snares.",
		Stats = { Speed = 4, Utility = 5, Control = 5 },
		DuelMaxHP = 280,
		BaseWalkSpeed = 41.5,
		Morph = "CHOSEN_v5_CursedPlush",
		HeightScale = 1.2,
		Passive = "WeightlessGlide",
		PassiveDescription = "Hovers silently with a reduced Terror Radius and glides smoothly across elevation gaps.",
		TerrorRadiusMultiplier = 0.78,
		Accessories = { "Acc_Killer_CursedPlush_Head" },
	},
	Mimic = {
		DisplayName = "Mimic",
		PrimaryClass = "Stealth",
		SecondaryClass = "Chaser",
		Rarity = "Legendary",
		Title = "Eclipse Faker of the Black Sun",
		Lore = "Stalks silently in a deceptive hero-like Disguise with a muffled Terror Radius, then violently erupts into its towering Black Sun True Form on command.",
		Stats = { Speed = 5, Utility = 5, Control = 4 },
		DuelMaxHP = 310,
		BaseWalkSpeed = 42,
		Morph = "CHOSEN_v5_Mimic_Disguise",
		AlternateMorph = "CHOSEN_v5_Mimic_TrueForm",
		-- The Faker: its Disguise passes for a survivor, its True Form is twice that height.
		HeightScale = 1.0,
		AlternateHeightScale = 2.0,
		Passive = "Metamorphosis",
		PassiveDescription = "Press [R] to toggle between stealthy Disguise (55% Terror Radius) and monstrous True Form (faster, longer reach, Black Sun Pounce).",
		TerrorRadiusMultiplier = 0.55,
		Accessories = { "Acc_Killer_Mimic_Head" },
	},
}

-- Killers are taller than survivors (Killers[*].HeightScale). Only the look is scaled:
-- the collision body stays survivor-sized so every killer fits the same map gaps.
local KillerSizing = {
	SurvivorHeight = 5.2, -- studs, feet to head top of a survivor in a match
	-- Camera rises with the model: extra camera height = (scale - 1) * SurvivorHeight * this.
	CameraLiftPerScale = 0.7,
}

--------------------------------------------------------------------------------
-- Ranked MMR & Class Mastery
--------------------------------------------------------------------------------

-- Separate MMR per role (Survivor / Killer). Thresholds are PLACEHOLDERS; must be ascending.
local RankTiers: { RankTier } = {
	{ Id = "D", MinMMR = 0 },
	{ Id = "C", MinMMR = 1000 },
	{ Id = "B", MinMMR = 1500 },
	{ Id = "A", MinMMR = 2000 },
	{ Id = "S", MinMMR = 2500 },
	{ Id = "X", MinMMR = 3000 },
}

local Ranked = {
	Tiers = RankTiers,
	StartingMMR = 1000,
	MinMMR = 0,
	-- Only low ranks receive beginner noise-warning text hints (e.g. QTE fail noise reminder);
	-- medium & high ranks (B, A, S, X) get clean minimal feedback without hand-holding text.
	BeginnerHintRanks = {
		D = true,
		C = true,
	},
	-- Hidden Impact Score modifier applied on top of the base win/loss delta.
	ImpactModifierMin = -10,
	ImpactModifierMax = 12,
	-- Base MMR change per personal outcome. PLACEHOLDER.
	BaseDeltaWin = 20,
	BaseDeltaLoss = -15,
	BaseDeltaDraw = 0,
}

-- Points per class; Grandmaster at 5,000 (GDD). Lower thresholds are PLACEHOLDERS.
-- Mastery never affects matchmaking MMR.
local MasteryTiers: { MasteryTier } = {
	{ Id = "I", DisplayName = "Tier I", MinPoints = 0 },
	{ Id = "II", DisplayName = "Tier II", MinPoints = 1000 },
	{ Id = "III", DisplayName = "Tier III", MinPoints = 2500 },
	{ Id = "IV", DisplayName = "Tier IV Grandmaster", MinPoints = 5000 },
}

local ClassMastery = {
	Tiers = MasteryTiers,
	-- Share of a Killer's points that goes to the PrimaryClass; the rest goes to SecondaryClass.
	KillerPrimaryShare = 0.5,
}

--------------------------------------------------------------------------------
-- Gacha
--------------------------------------------------------------------------------

local RarityOrder: { Rarity } = { "Common", "Rare", "Epic", "Legendary", "Mythic", "Hyper" }

-- Percent odds, shown to players before a spin. Hyper is rarer than Mythic.
local RarityWeights: { [Rarity]: number } = {
	Common = 59.8,
	Rare = 25,
	Epic = 11,
	Legendary = 3.5,
	Mythic = 0.5,
	Hyper = 0.2,
}

-- Lucky Spins remove these rarities from the roll; remaining weights are renormalized.
local LuckySpinExcludedRarities: { Rarity } = { "Common" }

-- Coins refunded when a spin lands on an already owned style. PLACEHOLDER.
local DuplicateRefundCoins: { [Rarity]: number } = {
	Common = 10,
	Rare = 25,
	Epic = 60,
	Legendary = 150,
	Mythic = 400,
	Hyper = 900,
}

local Gacha = {
	RarityOrder = RarityOrder,
	Weights = RarityWeights, -- percent, sums to 100
	-- The 150th spin without a Mythic is a guaranteed Mythic. All spins (Normal and Lucky) count.
	-- A Hyper pull also resets the counter (it is rarer than Mythic).
	MythicPity = 150,
	LuckySpinExcludedRarities = LuckySpinExcludedRarities,
	DuplicateRefundCoins = DuplicateRefundCoins,
	SpinCooldownSeconds = 0.75,
}

--------------------------------------------------------------------------------
-- Match rules: Chosen, health, Super phase, handicap, draft, events, impact
--------------------------------------------------------------------------------

-- "Chosen Blessing" game pass multiplier per mode (100 -> 250 Casual, 100 -> 140 Ranked).
local BlessingMultiplier: { [MatchMode]: number } = { Casual = 2.5, Ranked = 1.4 }

local Chosen = {
	BaseWeight = 100,
	BlessingMultiplier = BlessingMultiplier,
	ReassignDelaySeconds = 3, -- after the Chosen dies or disconnects
}

-- Healthy (rings >= 10 -> hit subtracts 10 rings & stays Healthy; rings < 10 -> hit transitions to Injured)
-- -> hit -> Downed -> Killer seals -> Void Cocoon. Picking up a ring while Injured heals back to Healthy.
local Health = {
	StartingRings = 10,
	RingsLostPerHit = 10, -- Healthy hit consumes 10 rings; < 10 rings wounds to Injured
	RingsToHealInjured = 1, -- 1st ring picked up while Injured restores Healthy
	HealthyHitSpeedBoostSeconds = 2,
	StunnerSpeedBoostSeconds = 3.5, -- Stunner: longer speed boost
	ScatteredRingsOnHit = 5, -- pickups dropped around a Healthy survivor when hit
	-- Stunner hit within NearChosenRadius of the Chosen reveals the Killer's aura to survivors.
	NearChosenRadius = 20,
	KillerAuraRevealSeconds = 4,
	KillerAttackRange = 13.5,
	KillerAttackAngleDegrees = 95, -- half-angle of the hit cone in front of the Killer
	KillerAttackCooldownSeconds = 1.6,
	KillerHitRecoverySeconds = 0.6, -- survivor cannot be hit again during this window
	CocoonStageCount = 2,
	CocoonStageSeconds = 35,
	CocoonBreakSeconds = 3, -- teammate hold time to break a cocoon
	RescueRange = 8,
}

local Rings = {
	MaxMapRings = 45,
	PickupLifetimeSeconds = 90,
	ScatterLifetimeSeconds = 10,
	ScatterRadius = 8,
	PickupRadius = 4,
	RingMonitorReward = 10,
}

local Super = {
	MaxHP = 150,
	KillerHitDamage = 30, -- 5 clean hits; the form also ends after FormDurationSeconds
	HitInvulnerableSeconds = 0.85,
	KillerStunSeconds = 0.7, -- Scenario A (evacuation): Killer is stunned, never killed
	DuelHitStunSeconds = 0.4, -- Scenario B (duel): short flinch on each hit
	-- After a Super stun the Killer cannot be stunned again (by the Super or by survivor
	-- class abilities) for this long; hits still land with weaker knockback.
	KillerStunImmunitySeconds = 2.0,
	KnockbackSpeed = 50,
	ImmuneKnockbackMultiplier = 0.4, -- knockback share while the Killer is stun-immune
	-- Cooldown-based Super abilities (0 HP/ring cost).
	HomingStrikeRange = 46, -- max distance to lock on
	HomingStrikeHitRange = 18, -- server accepts the hit within this distance (accounts for rebound + latency)
	HomingStrikeCooldownSeconds = 4,
	HomingStrikeDuelDamage = 25,
	ChaosBurstRadius = 16,
	ChaosBurstCooldownSeconds = 8,
	ChaosBurstDuelDamage = 18,
	AuraDashCooldownSeconds = 5,
	AuraDashInvulnerableSeconds = 0.5,
	-- Aura Dash is ground-only: the server allows this many studs of root height above
	-- the normal standing height (latency slack).
	AuraDashMaxGroundGap = 4.5,
	-- Chaos Overdrive ([C] while Super).
	OverdriveCooldownSeconds = 20,
	OverdriveInvulnerableSeconds = 1.0,
	OverdriveSpeedSeconds = 2.4,
	OverdriveSpeedMultiplier = 1.15,
	OverdriveRadius = 22,
	OverdriveDuelDamage = 22,
	SuperWalkSpeed = 48, -- a little above the fastest killer (43)
	PortalTouchRange = 8,
	-- Finale clock: the Super form lasts this long after the reveal. A duel extends the
	-- deadline to at least DuelMinSeconds after the duel starts.
	FormDurationSeconds = 75,
	DuelMinSeconds = 60,
	-- Hero transformation cutscenes, by hero id. The Chosen's own camera plays a few
	-- shots while the hero's Super track starts with the cutscene; everyone else keeps
	-- playing (the Chosen is invulnerable through it). Heroes without an entry use the
	-- short default transform.
	--   Captions: { { At = seconds from the start, Text = "line" } } shown in sync with
	--   the track. Left empty here: put in the lines you want, timed to the track.
	TransformCutscenes = {
		-- Timed to the Overdrive theme (owner's lines). Each caption is a black card typed
		-- out live from At to Until (seconds from the start of the track); Glitch = the red,
		-- shaking final card. The morph swap lands at CurlSeconds (10.9, between the last two
		-- cards); the client cuts to gameplay when the last card ends (12.6 on the track; the
		-- theme is preloaded so it starts with the transform) and the server hands control
		-- back at CurlSeconds + RevealSeconds = 12.7.
		Overdrive = {
			CurlSeconds = 10.9,
			RevealSeconds = 1.8,
			Captions = {
				{ At = 2.294, Until = 3.64, Text = "ACTIVATING PROTOCOL" },
				{ At = 4.5, Until = 5.0, Text = "FAKER" },
				{ At = 6.0, Until = 7.0, Text = "ACTIVATING MODE" },
				{ At = 8.0, Until = 8.5, Text = "AGGRESSIVE" },
				{ At = 9.583, Until = 10.928, Text = "YOU WON'T GET AWAY FROM ME" },
				{ At = 11.6, Until = 12.6, Text = "YOU CHEAP C-C-COPY", Glitch = true },
			} :: { CutsceneCaption },
		},
	} :: { [string]: { CurlSeconds: number, RevealSeconds: number, Captions: { CutsceneCaption } } },
	ExpireWarningSeconds = 10, -- HUD warning before the form ends
	-- The Killer sees the Super through walls for KillerAuraPulseSeconds every interval.
	KillerAuraPulseIntervalSeconds = 6,
	KillerAuraPulseSeconds = 3,
	-- Signature moves of the Legendary+ Super forms, by hero id. They take the [C] slot
	-- (Chaos Overdrive) of their form; [Q] stays Chaos Burst. Duel damage only counts in a duel; in the evacuation
	-- every hit stuns / knocks back the Killer as usual (stun immunity still applies).
	Signatures = {
		ModernSpeedster = {
			Id = "SonicBarrage",
			DisplayName = "Sonic Barrage",
			ShortLabel = "BARRAGE",
			Kind = "Strikes",
			CooldownSeconds = 14,
			Color = Color3.fromRGB(70, 200, 255),
			Range = 40,
			Strikes = 5,
			IntervalSeconds = 0.22,
			DuelDamage = 7,
			Visual = "Streak",
		},
		Speedster = {
			Id = "HomingChain",
			DisplayName = "Homing Chain",
			ShortLabel = "CHAIN",
			Kind = "Strikes",
			CooldownSeconds = 14,
			Color = Color3.fromRGB(48, 140, 255),
			Range = 40,
			Strikes = 3,
			IntervalSeconds = 0.36,
			DuelDamage = 11,
			Visual = "SpinBall",
		},
		Project50 = {
			Id = "Overload",
			DisplayName = "Overload",
			ShortLabel = "OVERLOAD",
			Kind = "Overload",
			CooldownSeconds = 18,
			Color = Color3.fromRGB(255, 70, 70),
			Range = 18,
			ChargeSeconds = 0.8,
			DurationSeconds = 4,
			TickSeconds = 0.5,
			TickDuelDamage = 4,
			DuelDamage = 12, -- the release burst
			SlowMultiplier = 0.6, -- Killer speed inside the field
		},
		Psychic = {
			Id = "TelekineticHold",
			DisplayName = "Telekinetic Hold",
			ShortLabel = "HOLD",
			Kind = "Hold",
			CooldownSeconds = 16,
			Color = Color3.fromRGB(80, 255, 200),
			Range = 42,
			TelegraphSeconds = 0.4,
			HoldSeconds = 1.0,
			DuelDamage = 10,
		},
	} :: { [string]: SuperMoveConfig },
	-- Overdrive's Super copies the Killer's kit: [Q] = the Killer's Primary, [C] = the
	-- Killer's Secondary, turned against the Killer. Cooldowns are the Killer's x
	-- CooldownMultiplier, durations x DurationMultiplier.
	OverdriveCopy = {
		HeroId = "Overdrive",
		CooldownMultiplier = 0.8,
		DurationMultiplier = 0.8,
		Color = Color3.fromRGB(80, 255, 236),
		StrikeDuelDamage = 20, -- Crimson Pursuit copy
		SpinDuelDamage = 14, -- Spin / Lunge copies (contact hit)
		PounceDuelDamage = 18,
		ShockwaveDuelDamage = 16,
		SnareStunSeconds = 1.2,
		SnareLifetimeSeconds = 30,
		MaxSnares = 3,
		EclipseSeconds = 8,
		EclipseDamageMultiplier = 1.5,
		-- Killer ability id -> what the copy does.
		Kinds = {
			CrimsonPursuit = "Strikes",
			GodsTrickery = "Stealth",
			CrimsonSpin = "SpinRush",
			StaticMirage = "Stealth",
			VoidShockwave = "Shockwave",
			UnstoppableShell = "Shell",
			CrimsonLunge = "Stealth",
			StitchSnare = "Snare",
			FalseLunge = "SpinRush",
			BlackSunPounce = "Pounce",
			BlackSunAwakening = "Eclipse",
		} :: { [string]: SuperMoveKind },
	},
	-- A Killer hit grounds the Super (no flight, energy 0) and slows it briefly.
	KillerHitFlightLockSeconds = 1.5,
	KillerHitSlowSeconds = 1.0,
	KillerHitSlowMultiplier = 0.8,
	KillerHitMaxDY = 9, -- vertical reach of a Killer swing against the Super
	-- Server speed telemetry: allowed distance per ~1 s window is
	-- SuperWalkSpeed * buff * SpeedCheckTolerance * time + SpeedCheckSlackStuds.
	SpeedCheckTolerance = 1.35,
	SpeedCheckSlackStuds = 10,
	SpeedCheckExemptSeconds = 1.0, -- no speed or altitude-cap check this long after a dash or launch
	SpeedEnforce = false, -- false = log only; true = snap back to the last valid position
}

local HandicapRules: { [HandicapRule]: HandicapRuleConfig } = {
	AltarQTEChance = { AtStart = 0.12, AtBalanced = 0.08 }, -- chance per second of charging
	RingSpawnInterval = { AtStart = 20, AtBalanced = 14 }, -- seconds between map ring spawns
	AmbientNoiseHints = { AtStart = 0.25, AtBalanced = 0.5 }, -- chance of a cue near the Killer
}

local Handicap = {
	StartKillerShare = 0.60, -- 60% Killer / 40% Survivors
	ShiftPerSurvivorDeath = 0.05,
	MinKillerShare = 0.50,
	ForceBalancedAtAliveSurvivors = 2, -- 50/50 once 1-2 survivors are alive
	-- Environment rules only; NEVER movement speed or damage. Values are PLACEHOLDERS.
	Rules = HandicapRules,
}

local Draft = {
	-- Ranked only (no TournamentPool: all owned Styles & all Killers participate!).
	-- 12s style/killer ban + 15s owned-style pick + 5s reveal = 32s.
	TotalSeconds = 32,
	BanSeconds = 12,
	PickSeconds = 15,
	RevealSeconds = 5,
	KillerBansStyles = 2,
	SurvivorsVoteBanKillers = 1,
	UniqueStylesPerTeam = false, -- multiple players may use different or owned non-banned styles freely
	BlindKillerPick = true,
}

-- Event durations and modifiers are PLACEHOLDERS.
local MatchEventDefinitions: { [MatchEventId]: MatchEventConfig } = {
	BloodFog = {
		DisplayName = "Blood Fog",
		Description = "Thick red fog cuts visibility for everyone and muffles the Killer's terror radius.",
		Duration = 90,
		Weight = 1,
		Modifiers = {
			FogEndStuds = 45,
			TerrorRadiusMultiplier = 0.5,
		},
	},
	ChaosOverload = {
		DisplayName = "Chaos Overload",
		Description = "Altars surge: they charge faster, but skill-checks come more often and are harder.",
		Duration = 60,
		Weight = 1,
		Modifiers = {
			AltarChargeMultiplier = 1.5,
			AltarQTEChanceMultiplier = 2,
			QTESuccessZoneMultiplier = 0.7,
		},
	},
	SignalJam = {
		DisplayName = "Signal Jam",
		Description = "Interference disables aura reveals and scrambles the HUD.",
		Duration = 45,
		Weight = 1,
		Modifiers = {
			AuraRevealEnabled = 0, -- 0 = auras off for the duration
			HUDNoiseIntensity = 1,
		},
	},
}

local MatchEvents = {
	Definitions = MatchEventDefinitions,
	MaxPerMatch = 1, -- PLACEHOLDER
	-- Trigger time window, seconds after match start. PLACEHOLDER.
	TriggerWindowMin = 120,
	TriggerWindowMax = 900,
	-- Casual: random, no warning. Ranked: name + exact time (e.g. 02:30) announced at the draft screen.
	AnnounceInCasual = false,
	AnnounceInRanked = true,
}

-- Hidden scores; never sent to clients before the results screen. Point values are PLACEHOLDERS.
local Impact = {
	MMRModifierMin = Ranked.ImpactModifierMin,
	MMRModifierMax = Ranked.ImpactModifierMax,
	-- Score -> MMR modifier: (score - Baseline) / PointsPerStep, clamped to Min..Max.
	MMRModifierBaseline = 150,
	MMRModifierPointsPerStep = 25,
	Medals = { "MVP", "ChaosKeeper", "Elusive", "ChosenShield" },
	SurvivorPoints = {
		AltarPercent = 1, -- per 1% of altar progress
		GreatQTE = 15,
		ChaseSecond = 1, -- per second chased while any altar is progressing
		CocoonRescue = 60,
		BodyblockNearChosen = 25, -- taking a hit near the Chosen
		SuperEscape = 80,
	},
	KillerPoints = {
		RingHit = 20, -- hit on a Healthy survivor
		Down = 40,
		Cocoon = 50,
		AltarKick = 15,
		ChosenEliminated = 100,
		AntiCampPerSecond = -3,
	},
	ChaseRadius = 30,
	AltarActiveWindowSeconds = 5,
	AntiCampRadius = 12,
	AntiCampGraceSeconds = 15,
	-- 30:00 arbitration: scores within this relative margin are a Draw.
	DrawMargin = 0.1,
	-- Killer efficiency is compared against the team score normalized per starting survivor.
	MasteryPointsPerImpactPoint = 1,
}

local Altars = {
	InteractRange = 8,
	ChargePercentPerSecond = 2.5, -- solo, base: 40 s per altar (balanced for 7 emeralds; tune via playtests)
	ScannerSoloMultiplier = 1.3, -- Scanner: faster solo charging
	-- Co-op penalty: each extra survivor adds only this fraction of the base rate.
	CoopEfficiency = 0.6,
	TickSeconds = 0.25,
	QTECooldownSeconds = 3,
	QTEWarningSeconds = 0.6, -- prompt shown before the needle starts
	QTENeedleSeconds = 1.3, -- needle travel time across the bar
	QTEZoneSize = 0.16, -- fraction of the bar
	QTEGreatSize = 0.045, -- golden zone at the start of the normal zone
	QTEZoneStartMin = 0.45,
	QTEZoneStartMax = 0.8,
	QTETolerance = 0.03, -- extra bar fraction accepted for network jitter
	QTEGreatBonusPercent = 4,
	QTEFailPenaltyPercent = 10,
	KickPenaltyPercent = 15,
	KickBlockSeconds = 10,
	KickRange = 8,
	KickCooldownSeconds = 2,
}

local Movement = {
	-- Speedster-platformer pace (Roblox default is 16 / jump 7.2). Killer speeds are absolute
	-- (Killers[*].BaseWalkSpeed): killers run 1.55-1.65x this walk speed and stay faster
	-- than a sprint; change them together with this to keep the chase ratio.
	SurvivorWalkSpeed = 26,
	SprintMultiplier = 1.5, -- sprint 39: every killer (40.5-43) is faster, survivors escape with loops, pads and abilities
	-- Momentum: the first step starts at this share of the target speed and builds up.
	RunStartFraction = 0.6,
	RunAccelRate = 5,
	SuperRunStartFraction = 0.45,
	SuperRunAccelRate = 3.2,
	-- Jump heights in studs. Killers have no vault: they jump the low Barriers (3.6 studs).
	SurvivorJumpHeight = 7.5,
	KillerJumpHeight = 6,
	SuperJumpHeight = 10, -- jump apex stays below SuperFlightMaxAltitude
	JumpCutMultiplier = 0.5, -- releasing Space while rising keeps this share (short hop)
	StaminaMax = 100,
	StaminaDrainPerSecond = 12,
	StaminaRegenPerSecond = 10,
	RunnerStaminaRegenMultiplier = 1.5, -- Runner: faster stamina recovery
	StaminaRegenDelaySeconds = 0.8,
	ExhaustionSeconds = 2, -- no sprint after stamina hits 0
	SpeedBoostMultiplier = 1.35, -- after a hit while Healthy
	UnderwaterSpeedMultiplier = 0.55, -- head half under water (client WaterController sets the local "Underwater" flag)
	DownedWalkSpeed = 6,
	VaultRange = 4.5,
	VaultSeconds = 0.45,
	RunnerVaultSeconds = 0.3, -- Runner: faster vaulting
	SpringLaunchSpeed = 132, -- default; a spring part can override with attribute LaunchSpeed
	SpringLaunchMultiplier = 1.0, -- scales every spring, including per-part LaunchSpeed (arena springs carry 136-140)
	BoostPadDefaultSpeed = 88,
	BoostPadDurationSeconds = 0.72,
	-- Super flight: holding Jump climbs while energy lasts; energy refills only on the ground.
	SuperFlightClimbSpeed = 22, -- upward climb speed while flight thrust is active
	SuperFlightAccelRate = 10.5, -- responsiveness when reversing a fall into climb
	SuperFlightMaxAltitude = 15, -- legacy per-surface ref (kept for config assertions)
	FlightMaxWorldY = 74, -- universal world-Y flight ceiling across the entire map (no ground-plane drop!)
	SuperFlightEnergySeconds = 4, -- seconds of flight thrust on a full meter
	SuperFlightRefillPerSecond = 1.0, -- energy regained per second on the ground
	SuperFlightRefillDelaySeconds = 0.5, -- ground time before refill starts
	SuperFlightMinStartEnergy = 0.75, -- energy needed to take off from the ground
	-- Server referee (latency slack; the client predicts the same rules).
	SuperFlightAltitudeTolerance = 4, -- studs above SuperFlightMaxAltitude before a snap-down
	SuperFlightServerGraceSeconds = 0.8, -- airtime that costs no server energy (normal jumps are free)
	SuperFlightServerSlackSeconds = 1.0, -- extra airtime allowed after energy runs out
	SuperFlightLockSeconds = 1.5, -- no flight after a server snap-down
	-- Other flyers use the same controls (hold Jump to climb, Shared/Util/FlightRules picks the
	-- numbers). Twin Tail and Rabbit Supers fly longer and faster than other Supers.
	AerialSuperHeroes = { TwinTail = true, Rabbit = true } :: { [string]: boolean },
	AerialSuperFlightEnergySeconds = 7,
	AerialSuperFlightClimbSpeed = 30,
	AerialSuperFlightAirSpeedMultiplier = 1.25, -- horizontal speed while flying
	-- Killer passive flight (Cursed Plush): a Super-style meter.
	FlyingKillers = { CursedPlush = true } :: { [string]: boolean },
	KillerFlightEnergySeconds = 4,
	KillerFlightClimbSpeed = 22,
	-- Twin Tail [Q] Propeller Lift and Rabbit [E] Ear Glide: Super-style flight for the
	-- ability's window (FlightUntil), gliding when Jump is not held.
	AbilityFlightClimbSpeed = 22,
}

local PingTypes: { PingType } = { "Help", "KillerHere", "Altar", "OnMyWay", "Danger" }

local Pings = {
	Types = PingTypes,
	LifetimeSeconds = 5,
	CooldownSeconds = 1,
	MaxDistance = 2000,
}

local MatchFlow = {
	WaitForPlayersSeconds = 30, -- match server: wait for teleported players
	IntroSeconds = 5,
	ChosenWaitSeconds = 5, -- showdown waits for a Chosen (re)assignment
	ResultsSeconds = 12,
	TimerSyncSeconds = 1,
}

local ClassAbilities = {
	Runner = {
		DisplayName = "Breakaway Burst",
		CooldownSeconds = 16,
		DurationSeconds = 1.8,
		SpeedMultiplier = 1.40,
		StaminaRestore = 40,
	},
	Stunner = {
		DisplayName = "Guard Bash",
		CooldownSeconds = 18,
		Range = 12,
		StunSeconds = 1.6,
		KnockbackSpeed = 65,
	},
	Controller = {
		DisplayName = "Telekinetic Push",
		CooldownSeconds = 16,
		Range = 28,
		ConeAngleDegrees = 45,
		KnockbackSpeed = 85,
		SlowSeconds = 2.0,
		SlowMultiplier = 0.65,
		ChosenLinkEnabled = true,
	},
	Scanner = {
		DisplayName = "Emerald Link",
		CooldownSeconds = 18,
		AltarAuraRange = 420,
		AltarRevealSeconds = 6, -- altar auras stay visible this long after Emerald Link
		RevealRange = 135,
		RevealSeconds = 4.2,
		DurationSeconds = 2.0,
		SpeedMultiplier = 1.24,
	},
}

-- Shared Chosen Finale [C / Awaken] spec (unlocked ONLY when 7/7 Emeralds restore for the Chosen;
-- once already Super, [C] unleashes Chaos Overdrive surge).
local AWAKEN_SPEC: HeroAbilitySpec = {
	Id = "Awaken",
	DisplayName = "Awaken: Chaos Finale",
	ShortLabel = "AWAKEN",
	Description = "Chosen Finale: Press [C] at 7/7 Emeralds to unleash Super Form (auto-triggers after 5s). While Super, unleashes Chaos Overdrive.",
	Sfx = "ABL_Awaken",
	CooldownSeconds = 18,
	DurationSeconds = 2.4,
	Range = 22,
	SpeedMultiplier = 1.25,
	KnockbackSpeed = 75,
	Color = Color3.fromRGB(255, 214, 54),
}

local RUNNER_F_SPEC: HeroAbilitySpec = {
	Id = "BreakawayBurst",
	DisplayName = "Breakaway Burst",
	ShortLabel = "BREAK",
	Description = "Cleanse slows, recover stamina, and explode forward at 140% speed.",
	Sfx = "ABL_SpinCharge",
	CooldownSeconds = 16,
	DurationSeconds = 1.8,
	SpeedMultiplier = 1.40,
	StaminaRestore = 40,
	Color = Color3.fromRGB(56, 198, 255),
}

local STUNNER_F_SPEC: HeroAbilitySpec = {
	Id = "GuardBash",
	DisplayName = "Guard Bash",
	ShortLabel = "BASH",
	Description = "Close-range shockwave that stuns and knocks back the Killer.",
	Sfx = "ABL_RiftSpear",
	CooldownSeconds = 18,
	Range = 12,
	KnockbackSpeed = 65,
	Color = Color3.fromRGB(255, 92, 68),
}

local SCANNER_F_SPEC: HeroAbilitySpec = {
	Id = "EmeraldLink",
	DisplayName = "Emerald Link",
	ShortLabel = "LINK",
	Description = "Pulse altar resonance: shows you every altar's aura, reveals the nearby Killer to your team and grants brief haste.",
	Sfx = "ABL_TimeDistortion",
	CooldownSeconds = 18,
	DurationSeconds = 2.0,
	Range = 135,
	SpeedMultiplier = 1.24,
	RevealSeconds = 4.2,
	Color = Color3.fromRGB(64, 240, 148),
}

local CONTROLLER_F_SPEC: HeroAbilitySpec = {
	Id = "TelekineticPush",
	DisplayName = "Telekinetic Push",
	ShortLabel = "PUSH",
	Description = "Directional psychokinetic wave pushing and slowing the Killer.",
	Sfx = "ABL_KineticBarrier",
	CooldownSeconds = 16,
	DurationSeconds = 2.0,
	Range = 28,
	KnockbackSpeed = 85,
	SlowMultiplier = 0.65,
	Color = Color3.fromRGB(72, 255, 224),
}

-- Signature character passives (server-authoritative tuning).
local Passives = {
	SpinJump = {
		CooldownSeconds = 2.6,
		JumpHeightMultiplier = 1.52,
		SpinDurationSeconds = 0.78,
	},
	-- Classic X contact hits: landing on a survivor from a Spin Jump (stomp) or ramming one
	-- during [Q] Crimson Spin counts as a Killer hit, then Classic X bounces off.
	ClassicXContact = {
		StompWindowSeconds = 1.8, -- after a Spin Jump, until Classic X lands
		StompRadius = 6.5, -- horizontal reach under Classic X
		StompMinAbove = 0.5, -- Classic X's root must be this much above the survivor's root
		StompMaxAbove = 13,
		StompBounceUp = 58,
		StompBounceBack = 12,
		SpinRadius = 7,
		SpinMaxDY = 6.5,
		-- Server positions lag both screens: Classic X is swept ahead by its ping (capped)
		-- and the survivor is also tested where it was up to this long ago.
		MaxLeadSeconds = 0.3,
		MaxRewindSeconds = 0.45,
		SpinBounceBack = 44,
		SpinBounceUp = 22,
	},
	RingBoost = {
		-- Was 10 (= the whole Healthy shield): one boost left the player under 10 rings, so
		-- Ring Boost could not be lit again for the rest of the match.
		MinRingsToStart = 3,
		DrainRingsPerSecond = 2.5,
		SpeedMultiplier = 1.60,
		TickSeconds = 0.20,
	},
	Bloodlust = {
		Max = 100,
		GainPerHit = 35,
		ChaseGainPerSecond = 7,
		-- Gain while a survivor is within ChaseRange but behind cover (stalking).
		StalkGainPerSecond = 2.5,
		ChaseRange = 45,
		PursuitMinRange = 15,
		PursuitMaxRange = 65,
		TelegraphSeconds = 0.65,
		FlightSeconds = 3.8,
		FlightSpeed = 60,
		HitRadius = 5.2,
		FatigueSeconds = 1.4,
		MinCooldownSeconds = 28,
	},
	MimicForm = {
		TransformLockSeconds = 1.2,
		BeastDurationSeconds = 18.0,
		CooldownSeconds = 12.0,
		DisguiseTerrorMultiplier = 0.55,
		BeastTerrorMultiplier = 1.35,
		BeastSpeedMultiplier = 1.12,
		BeastAttackRange = 16,
	},
	HeavyPresence = {
		StunResistance = 0.35,
		KnockbackResistance = 0.30,
	},
}

-- Complete per-hero Q / E / F / C ability kits (reworked for all 11 Heroes; server-validated in AbilityManager).
local HeroAbilities: { [string]: HeroAbilityKit } = {
	Speedster = {
		Q = {
			Id = "SpinCharge",
			DisplayName = "Spin Dash",
			ShortLabel = "SPIN",
			Description = "Curl and rocket forward in a blue blur (150% speed for 2.1s). Passive: Spin Jump.",
			Sfx = "ABL_SpinCharge",
			CooldownSeconds = 13,
			DurationSeconds = 2.1,
			SpeedMultiplier = 1.50,
			Color = Color3.fromRGB(48, 178, 255),
		},
		E = {
			Id = "AdrenalineRush",
			DisplayName = "Adrenaline Rush",
			ShortLabel = "ADREN",
			Description = "Refill 60 stamina and share a 2.0s haste pulse with allies within 20 studs.",
			Sfx = "ABL_Adrenaline",
			CooldownSeconds = 17,
			DurationSeconds = 2.0,
			Range = 20,
			SpeedMultiplier = 1.25,
			StaminaRestore = 60,
			Color = Color3.fromRGB(96, 232, 255),
		},
		F = RUNNER_F_SPEC,
		C = AWAKEN_SPEC,
	},
	ModernSpeedster = {
		Q = {
			Id = "QuickStep",
			DisplayName = "Quick Step",
			ShortLabel = "QSTEP",
			Description = "Instant supersonic 22-stud dash forward with brief phase protection and speed carry.",
			Sfx = "ABL_SpinCharge",
			CooldownSeconds = 11,
			DurationSeconds = 0.9,
			DashDistance = 22,
			SpeedMultiplier = 1.32,
			Color = Color3.fromRGB(28, 152, 255),
		},
		E = {
			Id = "RingMagnet",
			DisplayName = "Ring Magnet",
			ShortLabel = "MAGNET",
			Description = "Magnetize all map Rings within 48 studs straight to you (+3 emergency Rings if under 10) to fuel Ring Boost.",
			Sfx = "ABL_Overclock",
			CooldownSeconds = 18,
			DurationSeconds = 2.0,
			Range = 48,
			RingBonus = 3,
			StaminaRestore = 35,
			Color = Color3.fromRGB(255, 214, 52),
		},
		F = RUNNER_F_SPEC,
		C = AWAKEN_SPEC,
	},
	Project50 = {
		Q = {
			Id = "PhaseWarp",
			DisplayName = "Chaos Snap",
			ShortLabel = "SNAP",
			Description = "Chaos-blink 32 studs forward with brief phase invulnerability and crimson afterimage.",
			Sfx = "ABL_PhaseWarp",
			CooldownSeconds = 15,
			DurationSeconds = 0.65,
			DashDistance = 32,
			Color = Color3.fromRGB(255, 52, 74),
		},
		E = {
			Id = "ChaosSpear",
			DisplayName = "Chaos Spear",
			ShortLabel = "SPEAR",
			Description = "Hurl a piercing 3D golden Chaos Spear (38 studs) that heavily slows and shoves the Killer.",
			Sfx = "ABL_RiftSpear",
			CooldownSeconds = 15,
			DurationSeconds = 2.6,
			Range = 38,
			SlowMultiplier = 0.60,
			KnockbackSpeed = 54,
			Color = Color3.fromRGB(255, 210, 56),
		},
		F = RUNNER_F_SPEC,
		C = AWAKEN_SPEC,
	},
	Overdrive = {
		Q = {
			Id = "Overclock",
			DisplayName = "Overdrive Charge",
			ShortLabel = "BOOST",
			Description = "Ignite chest turbine for full stamina refill and 148% jet speed for 2.6s.",
			Sfx = "ABL_Overclock",
			CooldownSeconds = 15,
			DurationSeconds = 2.6,
			SpeedMultiplier = 1.48,
			StaminaRestore = 100,
			Color = Color3.fromRGB(255, 68, 212),
		},
		E = {
			Id = "KineticBarrier",
			DisplayName = "Energy Shield",
			ShortLabel = "SHIELD",
			Description = "3.4s plasma barrier blocking the next Killer hit and repelling the attacker.",
			Sfx = "ABL_KineticBarrier",
			CooldownSeconds = 19,
			DurationSeconds = 3.4,
			ShieldHits = 1,
			Color = Color3.fromRGB(54, 234, 255),
		},
		F = RUNNER_F_SPEC,
		C = AWAKEN_SPEC,
	},
	Guardian = {
		Q = {
			Id = "CounterGuard",
			DisplayName = "Counter Guard",
			ShortLabel = "COUNTER",
			Description = "2.8s braced emerald parry stance: blocking a Killer hit negates damage and stuns them for 2.2s!",
			Sfx = "ABL_EnergyShield",
			CooldownSeconds = 18,
			DurationSeconds = 2.8,
			StunSeconds = 2.2,
			KnockbackSpeed = 76,
			ShieldHits = 1,
			Color = Color3.fromRGB(255, 76, 56),
		},
		E = {
			Id = "EarthquakeSlam",
			DisplayName = "Earthquake Slam",
			ShortLabel = "QUAKE",
			Description = "Slam fists into the earth (18 studs), knocking back and stunning nearby Killers.",
			Sfx = "ABL_RiftSpear",
			CooldownSeconds = 17,
			DurationSeconds = 2.2,
			Range = 18,
			StunSeconds = 1.3,
			SlowMultiplier = 0.65,
			KnockbackSpeed = 62,
			Color = Color3.fromRGB(68, 244, 138),
		},
		F = STUNNER_F_SPEC,
		C = AWAKEN_SPEC,
	},
	Hammer = {
		Q = {
			Id = "PikoHammerSmash",
			DisplayName = "Piko Smash",
			ShortLabel = "SMASH",
			Description = "Summon the 3D Piko Hammer and slam a 15-stud arc, stunning and launching the Killer back!",
			Sfx = "ABL_RiftSpear",
			CooldownSeconds = 16,
			DurationSeconds = 1.6,
			Range = 15,
			StunSeconds = 1.5,
			KnockbackSpeed = 72,
			Color = Color3.fromRGB(255, 92, 168),
		},
		E = {
			Id = "HammerVault",
			DisplayName = "Hammer Vault",
			ShortLabel = "VAULT",
			Description = "Spring high forward using the Piko Hammer and grant a 3.2s Heart Ward to the nearest ally.",
			Sfx = "ABL_KineticBarrier",
			CooldownSeconds = 17,
			DurationSeconds = 3.2,
			Range = 18,
			LiftSpeed = 58,
			SpeedMultiplier = 1.30,
			ShieldHits = 1,
			Color = Color3.fromRGB(255, 148, 212),
		},
		F = STUNNER_F_SPEC,
		C = AWAKEN_SPEC,
	},
	Crocodile = {
		Q = {
			Id = "BassDrop",
			DisplayName = "Bass Drop",
			ShortLabel = "BASS",
			Description = "36-stud expanding golden DJ shockwave that shoves, slows (66% for 2.4s), and reveals the Killer.",
			Sfx = "ABL_TimeDistortion",
			CooldownSeconds = 16,
			DurationSeconds = 2.4,
			Range = 36,
			SlowMultiplier = 0.66,
			KnockbackSpeed = 58,
			RevealSeconds = 4.5,
			Color = Color3.fromRGB(246, 226, 68),
		},
		E = {
			Id = "ScaleGuard",
			DisplayName = "Scale Guard",
			ShortLabel = "GUARD",
			Description = "3.8s heavy armored scale ward blocking 1 Killer hit and roaring back with a stamina surge.",
			Sfx = "ABL_EnergyShield",
			CooldownSeconds = 18,
			DurationSeconds = 3.8,
			ShieldHits = 1,
			StaminaRestore = 40,
			Color = Color3.fromRGB(64, 224, 102),
		},
		F = STUNNER_F_SPEC,
		C = AWAKEN_SPEC,
	},
	TwinTail = {
		Q = {
			Id = "PropellerLift",
			DisplayName = "Propeller Lift",
			ShortLabel = "ROTOR",
			Description = "Spin twin tails into a rotor and fly for 3.5s: hold Jump to climb over cliffs and above chases.",
			Sfx = "ABL_Levitate",
			CooldownSeconds = 14,
			DurationSeconds = 2.4,
			FlightSeconds = 3.5,
			LiftSpeed = 66,
			SpeedMultiplier = 1.24,
			Color = Color3.fromRGB(255, 184, 52),
		},
		E = {
			Id = "RingDrop",
			DisplayName = "Ring Drop",
			ShortLabel = "DROP",
			Description = "Drop 4 golden emergency Rings for allies and ping the Killer's aura across the entire valley (4.5s).",
			Sfx = "ABL_TimeDistortion",
			CooldownSeconds = 20,
			Range = 450,
			RingBonus = 4,
			RevealSeconds = 4.5,
			Color = Color3.fromRGB(255, 228, 108),
		},
		F = SCANNER_F_SPEC,
		C = AWAKEN_SPEC,
	},
	Rabbit = {
		Q = {
			Id = "HealPulse",
			DisplayName = "Heal Pulse",
			ShortLabel = "HEAL",
			Description = "22-stud warm healing aura restoring Injured allies back to Healthy + sharing haste & stamina!",
			Sfx = "ABL_Adrenaline",
			CooldownSeconds = 20,
			DurationSeconds = 2.2,
			Range = 22,
			SpeedMultiplier = 1.26,
			StaminaRestore = 50,
			Color = Color3.fromRGB(255, 206, 122),
		},
		E = {
			Id = "EarGlide",
			DisplayName = "Ear Glide",
			ShortLabel = "GLIDE",
			Description = "Flap ears and fly for 3s (hold Jump to climb), bestowing a 3.6s Guardian Charm onto the nearest ally.",
			Sfx = "ABL_EnergyShield",
			CooldownSeconds = 18,
			DurationSeconds = 3.6,
			FlightSeconds = 3.0,
			Range = 24,
			LiftSpeed = 52,
			SpeedMultiplier = 1.22,
			ShieldHits = 1,
			Color = Color3.fromRGB(132, 226, 255),
		},
		F = SCANNER_F_SPEC,
		C = AWAKEN_SPEC,
	},
	Sol = {
		Q = {
			Id = "FireTornado",
			DisplayName = "Fire Tornado",
			ShortLabel = "VORTEX",
			Description = "Unleash a 26-stud spiraling column of crimson-violet flames knocking back, slowing, and revealing the Killer.",
			Sfx = "ABL_RiftSpear",
			CooldownSeconds = 16,
			DurationSeconds = 2.2,
			Range = 26,
			SlowMultiplier = 0.68,
			KnockbackSpeed = 62,
			RevealSeconds = 4.0,
			Color = Color3.fromRGB(255, 118, 36),
		},
		E = {
			Id = "FlameDash",
			DisplayName = "Flame Dash",
			ShortLabel = "BLAZE",
			Description = "Ignite a blazing 2.2s fire-trail rush at 146% speed.",
			Sfx = "ABL_SpinCharge",
			CooldownSeconds = 14,
			DurationSeconds = 2.2,
			SpeedMultiplier = 1.46,
			Color = Color3.fromRGB(194, 72, 255),
		},
		F = SCANNER_F_SPEC,
		C = AWAKEN_SPEC,
	},
	Psychic = {
		Q = {
			Id = "Levitate",
			DisplayName = "Psychic Levitate",
			ShortLabel = "FLOAT",
			Description = "Rise in a cyan telekinetic field and glide effortlessly above hazards.",
			Sfx = "ABL_Levitate",
			CooldownSeconds = 14,
			DurationSeconds = 2.4,
			LiftSpeed = 68,
			SpeedMultiplier = 1.24,
			Color = Color3.fromRGB(72, 255, 220),
		},
		E = {
			Id = "PsychicHold",
			DisplayName = "Psychic Hold",
			ShortLabel = "HOLD",
			Description = "26-stud cyan telekinetic grip that freezes/crushes the Killer (35% speed for 2.6s) and hurls them back!",
			Sfx = "ABL_TimeDistortion",
			CooldownSeconds = 18,
			DurationSeconds = 2.6,
			Range = 26,
			StunSeconds = 0.85,
			SlowMultiplier = 0.35,
			KnockbackSpeed = 62,
			Color = Color3.fromRGB(112, 255, 240),
		},
		F = CONTROLLER_F_SPEC,
		C = AWAKEN_SPEC,
	},
}

-- Anime flame aura of the Chosen in Super form, by hero. Each layer is one AnimeVFX "AuraBurst"
-- tinted Color; Dark = flat colour without glow (so black reads as black). Heroes not listed
-- use their style's primary colour.
export type SuperAuraLayer = { Color: Color3, Dark: boolean?, Amount: number? }
local SuperAnimeAuras: { [string]: { SuperAuraLayer } } = {
	Speedster = { { Color = Color3.fromRGB(110, 205, 255) } }, -- light blue
	ModernSpeedster = { { Color = Color3.fromRGB(25, 70, 230) } }, -- deep blue
	Project50 = { -- black with red
		{ Color = Color3.fromRGB(12, 8, 12), Dark = true, Amount = 0.8 },
		{ Color = Color3.fromRGB(235, 25, 40), Amount = 0.55 },
	},
	Psychic = { { Color = Color3.fromRGB(40, 225, 200) } }, -- turquoise
	Overdrive = { -- red with blue
		{ Color = Color3.fromRGB(240, 30, 45), Amount = 0.6 },
		{ Color = Color3.fromRGB(35, 110, 255), Amount = 0.6 },
	},
}

-- Hero-tied & Killer-tied personal visual Auras (rendered on characters in-match; hidden during KillerStealth).
local CharacterAuras: { [string]: AuraConfig } = {
	-- Survivors
	Speedster = { Primary = Color3.fromRGB(40, 172, 255), Secondary = Color3.fromRGB(148, 242, 255), Rate = 10, LightBrightness = 0.7, Style = "Sparks" },
	ModernSpeedster = { Primary = Color3.fromRGB(24, 138, 255), Secondary = Color3.fromRGB(108, 242, 255), Rate = 12, LightBrightness = 0.85, Style = "Sparks" },
	Project50 = { Primary = Color3.fromRGB(255, 42, 68), Secondary = Color3.fromRGB(255, 212, 72), Rate = 12, LightBrightness = 0.9, Style = "Embers" },
	Overdrive = { Primary = Color3.fromRGB(255, 58, 210), Secondary = Color3.fromRGB(40, 232, 255), Rate = 12, LightBrightness = 0.85, Style = "Sparks" },
	Guardian = { Primary = Color3.fromRGB(255, 62, 46), Secondary = Color3.fromRGB(68, 248, 138), Rate = 10, LightBrightness = 0.75, Style = "Pulse" },
	Hammer = { Primary = Color3.fromRGB(255, 102, 180), Secondary = Color3.fromRGB(255, 224, 242), Rate = 9, LightBrightness = 0.65, Style = "Wisps" },
	Crocodile = { Primary = Color3.fromRGB(58, 228, 104), Secondary = Color3.fromRGB(255, 226, 66), Rate = 9, LightBrightness = 0.65, Style = "Pulse" },
	TwinTail = { Primary = Color3.fromRGB(255, 176, 44), Secondary = Color3.fromRGB(255, 240, 148), Rate = 9, LightBrightness = 0.65, Style = "Wisps" },
	Rabbit = { Primary = Color3.fromRGB(255, 186, 114), Secondary = Color3.fromRGB(148, 228, 255), Rate = 8, LightBrightness = 0.6, Style = "Wisps" },
	Sol = { Primary = Color3.fromRGB(255, 110, 32), Secondary = Color3.fromRGB(186, 66, 255), Rate = 12, LightBrightness = 0.85, Style = "Embers" },
	Psychic = { Primary = Color3.fromRGB(64, 255, 218), Secondary = Color3.fromRGB(186, 255, 244), Rate = 12, LightBrightness = 0.85, Style = "Pulse" },
	-- Special GamePass Super Aura Presets
	Hyper = { Primary = Color3.fromRGB(255, 255, 255), Secondary = Color3.fromRGB(142, 248, 255), Rate = 24, LightBrightness = 1.6, Style = "Sparks" },
	Dark = { Primary = Color3.fromRGB(24, 10, 38), Secondary = Color3.fromRGB(172, 46, 255), Rate = 22, LightBrightness = 1.25, Style = "Void" },
	-- Killers
	OriginalX = { Primary = Color3.fromRGB(224, 20, 42), Secondary = Color3.fromRGB(28, 8, 26), Rate = 16, LightBrightness = 1.0, Style = "Void" },
	ClassicX = { Primary = Color3.fromRGB(24, 72, 224), Secondary = Color3.fromRGB(238, 28, 48), Rate = 15, LightBrightness = 0.95, Style = "Sparks" },
	AncientX = { Primary = Color3.fromRGB(148, 28, 228), Secondary = Color3.fromRGB(245, 28, 56), Rate = 16, LightBrightness = 1.1, Style = "Void" },
	CursedPlush = { Primary = Color3.fromRGB(255, 76, 24), Secondary = Color3.fromRGB(240, 18, 44), Rate = 14, LightBrightness = 0.95, Style = "Embers" },
	Mimic = { Primary = Color3.fromRGB(48, 88, 255), Secondary = Color3.fromRGB(255, 42, 86), Rate = 14, LightBrightness = 0.95, Style = "Sparks" },
}

-- Lobby TimeTrial persistence, global OrderedDataStore & milestone rewards
local TimeTrial = {
	OrderedStoreName = "ChosenTimeTrialBestLap_v1",
	BoardRefreshSeconds = 30,
	FirstLapCoins = 60,
	PersonalBestCoins = 35,
	Medals = {
		{ Id = "Bronze", MaxSeconds = 48, Coins = 50, NormalSpins = 0, LuckySpins = 0 },
		{ Id = "Silver", MaxSeconds = 36, Coins = 90, NormalSpins = 1, LuckySpins = 0 },
		{ Id = "Gold", MaxSeconds = 28, Coins = 150, NormalSpins = 0, LuckySpins = 1 },
	},
}

local KillerAbilities: { [string]: KillerAbilityPair } = {
	OriginalX = {
		Primary = {
			Id = "CrimsonPursuit",
			DisplayName = "Crimson Pursuit",
			ShortLabel = "PURSUIT",
			Description = "Requires 100% Bloodlust + LoS (15-65 studs). Telegraph 0.65s then fly relentlessly at your target with outstretched claws for a guaranteed strike!",
			CooldownSeconds = 28,
			DurationSeconds = 3.8,
			Range = 65,
			SpeedMultiplier = 1.75,
			RequiresBloodlust = true,
		},
		Secondary = {
			Id = "GodsTrickery",
			DisplayName = "God's Trickery",
			ShortLabel = "TRICKERY",
			Description = "Fade into static stealth (6s), hiding Terror Radius while leaving a cursed decoy mirage and pinging the nearest survivor.",
			CooldownSeconds = 22,
			DurationSeconds = 6.0,
			Range = 140,
			SpeedMultiplier = 1.12,
		},
	},
	ClassicX = {
		Primary = {
			Id = "CrimsonSpin",
			DisplayName = "Crimson Spin",
			ShortLabel = "SPIN",
			Description = "Curl into a roaring crimson spin-ball surge (152% speed for 2.2s). Ramming a survivor hits them and bounces you back. Passive: Spin Jump stomp.",
			CooldownSeconds = 13,
			DurationSeconds = 2.2,
			SpeedMultiplier = 1.52,
		},
		Secondary = {
			Id = "StaticMirage",
			DisplayName = "Static Mirage",
			ShortLabel = "MIRAGE",
			Description = "Leave a glitching 16-bit decoy behind while entering 4.5s stealth to flank from blind angles.",
			CooldownSeconds = 19,
			DurationSeconds = 4.5,
			SpeedMultiplier = 1.14,
		},
	},
	AncientX = {
		Primary = {
			Id = "VoidShockwave",
			DisplayName = "Void Shockwave",
			ShortLabel = "SHOCK",
			Description = "26-stud corrupted blast that regresses nearby altars and heavily slows survivors (65% for 3.2s).",
			CooldownSeconds = 16,
			DurationSeconds = 3.2,
			Range = 26,
			SpeedMultiplier = 0.65,
		},
		Secondary = {
			Id = "UnstoppableShell",
			DisplayName = "Unstoppable Shell",
			ShortLabel = "SHELL",
			Description = "5.5s juggernaut armor that shrugs off stuns and knockback while pushing relentlessly forward.",
			CooldownSeconds = 22,
			DurationSeconds = 5.5,
			SpeedMultiplier = 1.14,
		},
	},
	CursedPlush = {
		Primary = {
			Id = "CrimsonLunge",
			DisplayName = "Crimson Lunge",
			ShortLabel = "LUNGE",
			Description = "Silent weightless glide surge (134% speed, 4.5s stealth) ending in a lethal ambush. Passive: hold Jump to fly.",
			CooldownSeconds = 16,
			DurationSeconds = 4.5,
			SpeedMultiplier = 1.34,
		},
		Secondary = {
			Id = "StitchSnare",
			DisplayName = "Stitch Snare",
			ShortLabel = "SNARE",
			Description = "Place up to 3 haunting stitch traps that slow (52%) and reveal any survivor who steps across them.",
			CooldownSeconds = 14,
			DurationSeconds = 48.0,
			Range = 6.5,
			SpeedMultiplier = 0.52,
		},
	},
	Mimic = {
		Primary = {
			Id = "FalseLunge",
			DisplayName = "False Lunge",
			ShortLabel = "LUNGE",
			Description = "Disguise Form: Silent deceptive speed burst (136% speed for 2.2s) with zero Terror Radius.",
			CooldownSeconds = 13,
			DurationSeconds = 2.2,
			SpeedMultiplier = 1.36,
		},
		AlternatePrimary = {
			Id = "BlackSunPounce",
			DisplayName = "Black Sun Pounce",
			ShortLabel = "POUNCE",
			Description = "True Form: Monstrous leaping pounce slamming the ground in a 15-stud Black Sun shockwave!",
			CooldownSeconds = 11,
			DurationSeconds = 2.4,
			Range = 15,
			SpeedMultiplier = 1.55,
		},
		Secondary = {
			Id = "BlackSunAwakening",
			DisplayName = "True Form",
			ShortLabel = "MORPH",
			Description = "Toggle live between Disguise (stealthy, 55% Terror Radius) and monstrous True Form (18s max, faster & wider reach).",
			CooldownSeconds = 12,
			DurationSeconds = 18.0,
			SpeedMultiplier = 1.12,
		},
	},
}

local Economy = {
	MatchCoins = {
		Win = 120,
		Draw = 75,
		Loss = 45,
	},
	CoinsPerImpactPoint = 0.2,
	MaxImpactBonusCoins = 80,
	MatchNormalSpinOnWin = 1,
	-- Awarded once when a class reaches a higher Mastery tier (GDD: Lucky Spin rewards).
	MasteryTierLuckySpins = {
		II = 1,
		III = 2,
		IV = 5,
	},
	NormalSpinCostCoins = 100,
	LuckySpinCostCoins = 350,
}

-- Daily login streak (lobby place). Day N of a streak gives Days[N]; after the last
-- entry the streak keeps counting and the rewards repeat from RepeatFromDay.
-- Missing a UTC day resets the streak to day 1.
export type WalletReward = { Coins: number?, NormalSpins: number?, LuckySpins: number? }

local LoginRewards = {
	Days = {
		{ Coins = 50 },
		{ Coins = 75 },
		{ NormalSpins = 1 },
		{ Coins = 100 },
		{ Coins = 125 },
		{ NormalSpins = 2 },
		{ Coins = 150, LuckySpins = 1 },
	} :: { WalletReward },
	RepeatFromDay = 4,
}

-- First-join tutorial (lobby OSD tour). Steps are shown in order; the reward is
-- granted once, when the last step is reached.
local Tutorial = {
	StepCount = 5,
	Reward = { Coins = 100, NormalSpins = 1 } :: WalletReward,
}

-- Badge ids (Creator Hub > Engagement > Badges). 0 = not created yet: never awarded.
local Badges = {
	FirstMatch = 0, -- finished a first match (any role)
	FirstEscape = 0, -- escaped through a portal as a Survivor
	KillerVictory = 0, -- won a match as the Killer
	ChosenAwakened = 0, -- became the Chosen's Super form
	MythicPull = 0, -- pulled a Mythic style from the gacha
	TimeTrialGold = 0, -- earned the gold medal on the lobby track
	LoginStreak7 = 0, -- 7-day login streak
}

-- Developer products (Creator Hub > Monetization > Developer Products).
-- Id 0 = the product does not exist yet: it is hidden in the shop and never granted.
export type DevProductConfig = { Id: number, Name: string, Reward: WalletReward, Order: number }

local DevProducts: { [string]: DevProductConfig } = {
	CoinsSmall = { Id = 0, Name = "500 Coins", Reward = { Coins = 500 }, Order = 1 },
	CoinsMedium = { Id = 0, Name = "1,400 Coins", Reward = { Coins = 1400 }, Order = 2 },
	CoinsLarge = { Id = 0, Name = "3,600 Coins", Reward = { Coins = 3600 }, Order = 3 },
}

local Audio = {
	-- Studs, scaled by MatchEvent_TerrorRadiusMultiplier (BloodFog). 64 -> 88 with the
	-- faster Phase 4 movement, so the warning still arrives about as early in seconds.
	BaseTerrorRadius = 88,
	AmbientNoiseIntervalSeconds = 11,
	AmbientNoiseRange = 140,
	-- Uploaded Roblox Audio rbxassetid:// strings;
	-- AudioVFXController crossfades smoothly between states, keeps shared tracks playing
	-- without restarting (Menu -> Lobby), falls back cleanly on empty optional slots, and
	-- honors Settings Music Volume.
	Music = {
		Menu = "rbxassetid://102565625241970", -- Track 1: assets/audio/01_menu_lobby.mp3
		Lobby = "rbxassetid://102565625241970", -- Track 1: assets/audio/01_menu_lobby.mp3 (shared with Menu, seamless)
		MatchAmbient = "rbxassetid://117612153709579", -- Track 2: assets/audio/02_match_ambient.mp3
		-- Plays once half of the altars are restored (>= 4 of 7, forest burning!).
		MatchWildfire = "rbxassetid://83736848987008", -- assets/audio/07_match_wildfire.mp3 (6:50)
		-- Chase music is layered on top of this bed by TerrorMusic (see Audio.TerrorMusic).
		SuperDefault = "rbxassetid://78825293794738", -- Track 3: assets/audio/03_super_default.mp3 (all non-Mythic Super forms)
		Showdown = "", -- Optional fallback alias if SuperDefault is empty
		Duel = "", -- Optional non-Mythic 1v1 Duel override; falls back to SuperDefault when empty
		Victory = "", -- Optional one-shot; skipped when empty
		Defeat = "", -- Optional one-shot; skipped when empty
	},
	-- Dedicated Super form themes, keyed by style id or hero id (style wins), any rarity.
	-- Heroes without an entry use Music.SuperDefault (Duel in a duel).
	SuperThemes = {
		ModernSpeedster = "rbxassetid://82966910106293", -- assets/audio/04_super_modern_speedster.mp3
		Overdrive = "rbxassetid://127289243463850", -- assets/audio/05_super_overdrive.mp3
		Project50 = "rbxassetid://125984967372384", -- assets/audio/06_super_project50.mp3
		Speedster = "", -- Classic Speedster: not set yet (uses SuperDefault)
	} :: { [string]: string },
	-- Per-category base music volume before Settings MusicVolume scaling.
	MusicVolumes = {
		Menu = 0.55,
		Lobby = 0.55,
		MatchAmbient = 0.48,
		MatchWildfire = 0.54,
		SuperDefault = 0.50,
		HeroSuper = 0.55,
		Duel = 0.54,
		Result = 0.55,
	},
	-- Terror radius / chase music (client TerrorMusic). Lurk, Chase and Lost are loops of the
	-- same length that play in lockstep and are only crossfaded, so every switch is seamless.
	-- Source: assets/audio/CHOSEN_MUS_*.ogg (built from the chase_theme stems).
	TerrorMusic = {
		Lurk = "rbxassetid://128032118438084", -- the chase theme heard from afar (inside the radius, no chase)
		Chase = "rbxassetid://128898082022284", -- full chase loop
		Lost = "rbxassetid://117222173734430", -- the Killer lost sight of you mid-chase
		Intro = "rbxassetid://107925213125026", -- stinger when a chase starts
		End = "rbxassetid://97641906476919", -- stinger when a chase ends
		LoopSeconds = 7.975,
		PulsesPerLoop = 8, -- stingers land on this grid (about one per second)
		IntroLeadSeconds = 1.0, -- the intro's hit sits 1 s into the file
		Volumes = { Lurk = 0.62, Chase = 0.62, Lost = 0.45, Intro = 0.6, End = 0.55 },
	},
	Chase = {
		StartCloseness = 0.45, -- within 55% of the terror radius ...
		StartSightSeconds = 0.35, -- ... and seen by the Killer this long
		LostAfterSeconds = 1.2, -- out of sight this long: "lost vision" layer
		EndAfterSeconds = 6, -- out of sight this long, or outside the radius: chase over
		SightCheckSeconds = 0.15,
	},
	-- One-shot UI / menu / lobby / ability sounds and ambience loops.
	-- All are public Creator Store audio: mostly the Roblox-licensed ProSoundEffects library,
	-- plus Roblox, AmbientSorcery and a few free community uploads (noted per line).
	-- Loudness differences are evened out by SfxGain below.
	Sfx = {
		UI_Click = "rbxassetid://15675059323", -- Roblox_UI_Bright_Click (Roblox)
		UI_ChannelClick = "rbxassetid://9117029050", -- Moviola Toggle Switch Single Click
		UI_OpenChannel = "rbxassetid://9125999159", -- Static Bursts Of Interference
		UI_Error = "rbxassetid://87519554692663", -- ui-simple-negative-error (AmbientSorcery)
		UI_Purchase = "rbxassetid://10066947742", -- RBLX UI Purchase (Roblox)
		UI_QuestComplete = "rbxassetid://9126073001", -- Synth Sparkle Tone Bell Ding
		MENU_PlayDive = "rbxassetid://9126228631", -- Whoosh Back Zoom Swoosh
		MENU_PlushCreak = "rbxassetid://9120222027", -- Toy Squeak 1
		AMB_MenuCRTHum = "rbxassetid://9114246115", -- Electric Hum 15
		AMB_MenuRain = "rbxassetid://6657181480", -- Rain loop (Creator Store)
		AMB_LobbyWind = "rbxassetid://93035214379043", -- wind_loop (Creator Store)
		AMB_PortalStatic = "rbxassetid://85775672653646", -- tv_static_loop (Creator Store)
		AMB_GlitchEvent = "rbxassetid://9125999683", -- Static Bursts Of Interference
		GACHA_Crank = "rbxassetid://9125626478", -- Lever Mechanism Crank Clicks
		GACHA_Reveal_Common = "rbxassetid://9119834248", -- Synth Sparkle Tone Burst 4
		GACHA_Reveal_Rare = "rbxassetid://9119834842", -- Synth Sparkle Tone Burst 13
		GACHA_Reveal_Epic = "rbxassetid://9126074189", -- Synth Sparkle Tone Burst Ding
		GACHA_Reveal_Legendary = "rbxassetid://9117297453", -- Phasey Synth Power Up Rise 2
		GACHA_Reveal_Mythic = "rbxassetid://9116384485", -- Magic Burst 1
		GACHA_Reveal_Hyper = "rbxassetid://9116384485", -- same sting as Mythic until a Hyper one exists
		QUEUE_Tick = "rbxassetid://15675032796", -- Roblox_UI_Small_Click (Roblox)
		QUEUE_Found = "rbxassetid://9126072453", -- Synth Sparkle Tone Bell Burst
		TT_Count = "rbxassetid://9117060349", -- Nasa Transmission Beep 2
		TT_Go = "rbxassetid://9113085764", -- Alarm Buzzer 5
		TT_Checkpoint = "rbxassetid://9126073026", -- Synth Sparkle Tone Bell Ding
		TT_Record = "rbxassetid://9117886786", -- Power Up Sweeteners 17
		ABL_SpinCharge = "rbxassetid://9125805579", -- Rising Whoosh Build Up
		ABL_Adrenaline = "rbxassetid://9114340693", -- Energy Pass By Sci Fi Whooshes 1
		ABL_EnergyShield = "rbxassetid://9114344079", -- Energy Presence 7
		ABL_ShieldBlock = "rbxassetid://9119072660", -- Shield Clang 1
		ABL_Overclock = "rbxassetid://9125980435", -- Spaceship Pre Blast Electric Charge Up
		ABL_PhaseWarp = "rbxassetid://9116411685", -- Magic Swoosh Fast Zooming 18
		ABL_RiftSpear = "rbxassetid://9118792593", -- Sci-Fi Weapon 12
		ABL_TimeDistortion = "rbxassetid://9126102694", -- Time Warp Searing Build Up
		ABL_Levitate = "rbxassetid://9125805094", -- Rising Synth Tone Ascending
		ABL_KineticBarrier = "rbxassetid://9114344219", -- Energy Presence 9
		ABL_Awaken = "rbxassetid://9126102254", -- Time Warp Big Explosion Blast
		ABL_CrimsonPursuitLock = "rbxassetid://9125981410", -- Spaceship Sonar Tonal
		ABL_CrimsonPursuitFlight = "rbxassetid://9119412790", -- Spaceship Hover Air Rush Drone 1 (loop)
		ABL_CrimsonPursuitImpact = "rbxassetid://9125404320", -- Boom Impact Deep Thumping
		ABL_MimicTransform = "rbxassetid://9125640290", -- Magic Poofs Breathy Bursts
		ABL_MimicRevert = "rbxassetid://9116406610", -- Magic Poofs Thumpy Exhale 1
		ABL_BlackSunPounce = "rbxassetid://9116302511", -- Lion Roar Short Blast Attack 4
		ABL_CursedPlushGiggle = "rbxassetid://9114571613", -- Ghost Giggle Breathy Creepy 10
		ABL_BloodlustReady = "rbxassetid://9125467848", -- Creature Growls Deep Guttural
		ABL_SpinJump = "rbxassetid://9113080660", -- Airy Pass By Fast Rush Of Air 1
		ABL_RingBoostIgnite = "rbxassetid://9114446852", -- Fire Whoosh 15
		ABL_RingBoostLoop = "rbxassetid://9119412790", -- Spaceship Hover Air Rush Drone 1 (loop)
		ABL_PikoHammerSmash = "rbxassetid://9113225986", -- Axe Impact Giant Thuddy Hit 5
		ABL_CounterGuardParry = "rbxassetid://9119072674", -- Shield Clang 2
		ABL_BassDrop = "rbxassetid://9119661508", -- Sub Boom Slapback Element 2
		ABL_FireTornado = "rbxassetid://9114428742", -- Fireball Burning Whoosh By 1
		ABL_PsychicHold = "rbxassetid://9114344363", -- Energy Presence 12
		ABL_HealPulse = "rbxassetid://9116395085", -- Magic Glows Soft Chiming 5
		ABL_PropellerLiftLoop = "rbxassetid://9113417759", -- Helicopter Rises For Takeoff 2 (loop)
		ABL_HoverSkateLoop = "rbxassetid://9119412790", -- Spaceship Hover Air Rush Drone 1 (loop)
		ABL_ComicHitConfirm = "rbxassetid://9117969687", -- Punch Kit Beefy Hit 2
		-- Killer laughs after a landed hit (Pro Sound Effects library, pitched per Killer).
		ABL_Laugh_OriginalX = "rbxassetid://9116239118", -- Laugh Evil Male Various Versions 1
		ABL_Laugh_ClassicX = "rbxassetid://9116239313", -- Laugh Evil Male Various Versions 4
		ABL_Laugh_AncientX = "rbxassetid://9116239130", -- Laugh Evil Male Various Versions 2
		ABL_Laugh_CursedPlush = "rbxassetid://9113784466", -- Child Giggle 1 (ProSoundEffects), first 2.6 s only
		ABL_Laugh_Mimic = "rbxassetid://9116239157", -- Laugh Evil Male Various Versions 3
		-- Classic Green Hill Zone interactive prop SFX
		GH_StarPost = "rbxassetid://140207476686730", -- Star Post checkpoint chime (played lowered pitch)
		GH_RingLoss = "rbxassetid://99200850658035", -- Classic Sonic Ring Loss / Scatter
		GH_MonitorBreak = "rbxassetid://82689011355732", -- Classic Sonic Monitor break
		GH_GoalPost = "rbxassetid://96848780146838", -- Goal Post spin chime (normal for Survivor, lowered pitch for Killer)
	} :: { [string]: string },
	-- Pitch of each Killer's laugh (ABL_Laugh_<KillerId>): one voice per Killer.
	KillerLaughPitch = {
		OriginalX = 0.9,
		ClassicX = 1.12,
		AncientX = 0.72,
		CursedPlush = 1.04,
		Mimic = 0.82,
	} :: { [string]: number },
	-- How the laugh is processed: "Devil" = reverb, light grit, echo and a second voice an octave
	-- down; "ChildEcho" = a short giggle with a long echo. Unlisted Killers use "Devil".
	KillerLaughStyle = {
		CursedPlush = "ChildEcho",
	} :: { [string]: string },
	-- Seconds of the laugh file to play (from the start); unlisted = the whole file.
	KillerLaughSeconds = {
		CursedPlush = 2.6,
	} :: { [string]: number },
	SfxVolumes = {
		UI = 0.5,
		Ambience = 0.35,
		Ability = 0.7,
	},
	-- Per-sound volume multiplier, keyed by SoundId. Matches the loudness of the public
	-- sounds to the old mix (measured peak and average loudness in Studio).
	SfxGain = {
		["rbxassetid://12222124"] = 1.45,
		["rbxassetid://687874741"] = 2.45,
		["rbxassetid://6657181480"] = 0.75,
		["rbxassetid://9113077334"] = 3,
		["rbxassetid://9113080660"] = 2.9,
		["rbxassetid://9113085764"] = 3,
		["rbxassetid://9113225986"] = 0.6,
		["rbxassetid://9113417759"] = 1.35,
		["rbxassetid://9113480915"] = 0.65,
		["rbxassetid://9113534108"] = 3,
		["rbxassetid://9113731775"] = 3,
		["rbxassetid://9113849583"] = 1.5,
		["rbxassetid://9114246115"] = 1.7,
		["rbxassetid://9114340693"] = 2.05,
		["rbxassetid://9114344079"] = 1.65,
		["rbxassetid://9114344219"] = 2.2,
		["rbxassetid://9114344363"] = 3,
		["rbxassetid://9114428742"] = 0.65,
		["rbxassetid://9114446852"] = 3,
		["rbxassetid://9114571613"] = 3,
		["rbxassetid://9116302511"] = 1.4,
		["rbxassetid://9116384485"] = 1.05,
		["rbxassetid://9116385087"] = 1.5,
		["rbxassetid://9116395085"] = 3,
		["rbxassetid://9116406610"] = 3,
		["rbxassetid://9116411685"] = 2.95,
		["rbxassetid://9116477297"] = 0.35,
		["rbxassetid://9116479357"] = 0.55,
		["rbxassetid://9117029050"] = 2.3,
		["rbxassetid://9117060349"] = 3,
		["rbxassetid://9117297453"] = 1.85,
		["rbxassetid://9117886786"] = 2.1,
		["rbxassetid://9117969687"] = 0.85,
		["rbxassetid://9117969717"] = 0.55,
		["rbxassetid://9118792593"] = 1.6,
		["rbxassetid://9119072660"] = 0.35,
		["rbxassetid://9119072674"] = 1.1,
		["rbxassetid://9119412790"] = 3,
		["rbxassetid://9119661508"] = 1.35,
		["rbxassetid://9119834248"] = 3,
		["rbxassetid://9119834842"] = 2.8,
		["rbxassetid://9120016738"] = 3,
		["rbxassetid://9120057087"] = 0.7,
		["rbxassetid://9120222027"] = 1.05,
		["rbxassetid://9120697823"] = 1.5,
		["rbxassetid://9120728815"] = 1.8,
		["rbxassetid://9125404320"] = 0.75,
		["rbxassetid://9125467848"] = 2.75,
		["rbxassetid://9125577419"] = 2.05,
		["rbxassetid://9125626478"] = 3,
		["rbxassetid://9125640290"] = 3,
		["rbxassetid://9125805094"] = 2.4,
		["rbxassetid://9125805579"] = 3,
		["rbxassetid://9125980435"] = 3,
		["rbxassetid://9125981410"] = 2.15,
		["rbxassetid://9125999159"] = 0.95,
		["rbxassetid://9125999683"] = 3,
		["rbxassetid://9126072453"] = 1.2,
		["rbxassetid://9126073001"] = 3,
		["rbxassetid://9126073026"] = 3,
		["rbxassetid://9126074189"] = 1.65,
		["rbxassetid://9126076030"] = 3,
		["rbxassetid://9126102254"] = 0.5,
		["rbxassetid://9126102694"] = 0.8,
		["rbxassetid://9126228625"] = 0.95,
		["rbxassetid://9126228631"] = 0.5,
		["rbxassetid://9126229280"] = 1.3,
		["rbxassetid://9126283592"] = 3,
		["rbxassetid://10066947742"] = 3,
		["rbxassetid://15675032796"] = 1.8,
		["rbxassetid://15675059323"] = 0.9,
		["rbxassetid://85775672653646"] = 0.7,
		["rbxassetid://87519554692663"] = 3,
		["rbxassetid://93035214379043"] = 3,
		["rbxassetid://116028889166618"] = 3,
		["rbxassetid://129956418693357"] = 3,
		["rbxassetid://133325104274958"] = 0.75,
	} :: { [string]: number },
}

-- Published R15 animation AssetIds (empty string = uses ReplicatedStorage.Animations clip + procedural Motor6D playback).
local Animations = {
	SprintRun = "",
	DashBurst = "",
	JumpAir = "",
	KillerSwing = "",
	SurvivorFall = "",
	SuperCurl = "",
	SuperReveal = "",
	AltarKick = "",
	AltarCharge = "",
	InjuredRun = "",
	DownedCrawl = "",
	Vault = "",
	SuperHover = "",
}

local DailyQuestPool: { DailyQuestDef } = {
	{
		Id = "AltarCharge150",
		Title = "Charge 150% total Altar progress",
		Metric = "AltarPercent",
		Goal = 150,
		RewardCoins = 120,
		RewardNormalSpins = 1,
		RewardLuckySpins = 0,
	},
	{
		Id = "GreatQTE3",
		Title = "Land 3 Great Skill-Checks",
		Metric = "GreatQTE",
		Goal = 3,
		RewardCoins = 100,
		RewardNormalSpins = 1,
		RewardLuckySpins = 0,
	},
	{
		Id = "Rescue1",
		Title = "Rescue 1 teammate from a Void Cocoon",
		Metric = "CocoonRescue",
		Goal = 1,
		RewardCoins = 150,
		RewardNormalSpins = 0,
		RewardLuckySpins = 1,
	},
	{
		Id = "KillerHits5",
		Title = "Land 5 hits as a Killer",
		Metric = "KillerHit",
		Goal = 5,
		RewardCoins = 140,
		RewardNormalSpins = 1,
		RewardLuckySpins = 0,
	},
	{
		Id = "PlayMatches2",
		Title = "Complete 2 matches",
		Metric = "MatchPlayed",
		Goal = 2,
		RewardCoins = 100,
		RewardNormalSpins = 1,
		RewardLuckySpins = 0,
	},
	{
		Id = "WinMatch1",
		Title = "Win 1 match (any role)",
		Metric = "MatchWin",
		Goal = 1,
		RewardCoins = 180,
		RewardNormalSpins = 0,
		RewardLuckySpins = 1,
	},
}

local DailyQuests = {
	ActiveCount = 3,
	Pool = DailyQuestPool,
}

-- Instance names the server and client look for.
local World = {
	-- Custom MaterialVariant name per base material (MaterialService in both places).
	-- Arena map parts carry them already; the lobby builder sets them on the parts it makes,
	-- skipping any variant the place does not have.
	MaterialVariants = {
		Rock = "ChosenRuinStone",
		Slate = "ChosenSlateCliff",
		Cobblestone = "ChosenCobble",
		WoodPlanks = "ChosenPlanks",
		Basalt = "ChosenBasalt",
		Metal = "ChosenDarkMetal",
	} :: { [string]: string },
	-- Workspace folders
	Altars = "Altars",
	Portals = "Portals",
	RingSpawns = "RingSpawns",
	RingMonitors = "RingMonitors",
	Barriers = "Barriers",
	Springs = "Springs",
	BoostPads = "BoostPads",
	Loops = "Loops",
	SurvivorSpawns = "SurvivorSpawns",
	KillerSpawns = "KillerSpawns",
	LobbyHub = "LobbyHub",
	-- ServerStorage folders
	StyleAccessories = "StyleAccessories",
	SuperMorphs = "SuperMorphs",
	KillerMorphs = "KillerMorphs",
	WorldProps = "WorldProps",
}

--------------------------------------------------------------------------------
-- Images (uploaded Decals; these are the Image ids inside them, for ImageLabels/Sky)
-- Source: assets/images/CHOSEN_*.png, generated by tools/images/make_textures.py.
--------------------------------------------------------------------------------

local Images = {
	Static = "rbxassetid://113302880809674", -- 512 TV static noise (tile, offset randomly)
	-- White paint splatters (Creator Store, free), tinted crimson for the Killer's hit splash.
	Splatters = {
		"rbxassetid://17364186013", -- White Paint Splatter (decal 17364186033)
		"rbxassetid://4184745966", -- White Paint Splatter (decal 4184745980)
	},
	Scanlines = "rbxassetid://91340505687806", -- 8x8 alpha scanline tile
	Vignette = "rbxassetid://83061436802730", -- soft dark edge
	EclipseSun = "rbxassetid://83133286783708", -- black disk with red corona (lobby sky)
	-- Lobby skybox: near-black night, red glow at the horizon (tools/images/make_sky.py).
	SkyEclipseSide = "rbxassetid://121235346810898",
	SkyEclipseUp = "rbxassetid://113630571339231",
	SkyEclipseDown = "rbxassetid://87455964303486",
	-- Arena panoramic mountain-horizon skybox (seamless 360° mountain range; Lf/Rt follow Roblox cubemap convention).
	SkyArenaFt = "rbxassetid://121282359336148",
	SkyArenaBk = "rbxassetid://138644224731181",
	SkyArenaLf = "rbxassetid://73784242461052",
	SkyArenaRt = "rbxassetid://90213246063122",
	SkyArenaUp = "rbxassetid://131066097395729",
	SkyArenaDn = "rbxassetid://87742566980865",
}

-- One badge per hero and killer (HeroId / KillerId -> image).
local Emblems: { [string]: string } = {
	Speedster = "rbxassetid://86253680241018",
	ModernSpeedster = "rbxassetid://86253680241018",
	TwinTail = "rbxassetid://127890897967849",
	Overdrive = "rbxassetid://76926376686242",
	Project50 = "rbxassetid://130001081097945",
	Guardian = "rbxassetid://140421734628124",
	Hammer = "rbxassetid://109207755556122",
	Crocodile = "rbxassetid://90912641047965",
	Rabbit = "rbxassetid://110389636582003",
	Sol = "rbxassetid://83845647237476",
	Psychic = "rbxassetid://73304788933750",
	OriginalX = "rbxassetid://118622403959495",
	ClassicX = "rbxassetid://118622403959495",
	AncientX = "rbxassetid://139171538432004",
	CursedPlush = "rbxassetid://86304252665986",
	Mimic = "rbxassetid://124093469966039",
}

--------------------------------------------------------------------------------
-- Persistent data (PlayerDataManager)
--------------------------------------------------------------------------------

local Data = {
	StoreName = "PlayerData", -- shared by lobby and match places (same universe)
	KeyPrefix = "Player_",
	SchemaVersion = 2, -- v2: migrates legacy 500-MMR testers up to StartingMMR (1000) once
	AutosaveIntervalSeconds = 120,
	-- Session lock: protects against two servers writing the same profile during teleports.
	SessionLockStaleSeconds = 600, -- a lock not refreshed for this long is considered dead
	SessionLockRetryAttempts = 10,
	SessionLockRetryDelaySeconds = 3,
	RequestRetryAttempts = 3,
	RequestRetryDelaySeconds = 2,
	-- New profile defaults (Common starter so Mythic Classic Speedster & Project 50 remain true Gacha pulls!).
	StarterStyles = { "TwinTail_Default" },
	StyleSlotCount = 3,
	StartingCoins = 200,
	StartingNormalSpins = 5,
	StartingLuckySpins = 1,
	-- Developer-product receipts remembered per profile (duplicate-grant protection).
	MaxStoredReceipts = 50,
}

--------------------------------------------------------------------------------
-- Assembly & validation
--------------------------------------------------------------------------------

-- Keyboard binds shared by the interaction prompts and help texts.
local Controls = {
	-- Hold to charge an altar or break a cocoon, tap to kick an altar (Killer).
	-- Not E: E is the second hero skill (and the Super's Aura Dash).
	InteractKey = Enum.KeyCode.T,
}

-- Player settings kept in the profile, so they follow the player from the lobby to
-- the arena (SettingsController saves, Systems/SettingsSync validates and restores).
-- "Volume" = a number 0..1 in 0.1 steps, "Toggle" = a boolean, "Language" = "en" | "ru".
local ClientSettings: { [string]: "Volume" | "Toggle" | "Language" } = {
	Language = "Language",
	MusicVolume = "Volume",
	SFXVolume = "Volume",
	TerrorVolume = "Volume",
	ShakeStrength = "Volume",
	ReduceGlitch = "Toggle",
	LowVFX = "Toggle",
	ShiftLock = "Toggle",
}

local GameConfigs = {
	-- Bypasses cross-place teleportation so matches run locally in Studio Playtest.
	-- Set to false before publishing.
	IsStudioTestMode = true,
	LOBBY_PLACE_ID = LOBBY_PLACE_ID,
	MATCH_PLACE_ID = MATCH_PLACE_ID,

	GamePasses = GamePasses,
	Admin = Admin,
	Lobby = Lobby,
	Matchmaking = Matchmaking,
	Match = Match,

	SurvivorClasses = SurvivorClasses,
	SurvivorClassInfo = SurvivorClassInfo,
	SurvivorHeroes = SurvivorHeroes,
	Styles = Styles,
	KillerClasses = KillerClasses,
	Killers = Killers,

	Ranked = Ranked,
	ClassMastery = ClassMastery,
	Gacha = Gacha,

	MatchFlow = MatchFlow,
	Chosen = Chosen,
	Health = Health,
	Rings = Rings,
	Super = Super,
	Handicap = Handicap,
	Altars = Altars,
	Draft = Draft,
	MatchEvents = MatchEvents,
	Impact = Impact,
	Movement = Movement,
	Pings = Pings,
	Controls = Controls,
	KillerSizing = KillerSizing,
	ClientSettings = ClientSettings,
	ClassAbilities = ClassAbilities,
	Passives = Passives,
	HeroAbilities = HeroAbilities,
	CharacterAuras = CharacterAuras,
	SuperAnimeAuras = SuperAnimeAuras,
	TimeTrial = TimeTrial,
	KillerAbilities = KillerAbilities,
	Economy = Economy,
	LoginRewards = LoginRewards,
	Tutorial = Tutorial,
	Badges = Badges,
	DevProducts = DevProducts,
	Audio = Audio,
	Animations = Animations,
	DailyQuests = DailyQuests,
	World = World,
	Images = Images,
	Emblems = Emblems,

	Data = Data,
}

-- Fails loudly at require time if the tables contradict each other.
local function validate()
	local weightSum = 0
	for _, rarity in RarityOrder do
		local weight = RarityWeights[rarity]
		assert(weight ~= nil and weight >= 0, `GameConfigs: missing weight for rarity {rarity}`)
		weightSum += weight
	end
	assert(math.abs(weightSum - 100) < 1e-6, `GameConfigs: rarity weights sum to {weightSum}, expected 100`)

	local raritiesWithStyles: { [string]: boolean } = {}
	for styleId, style in Styles do
		local hero = SurvivorHeroes[style.Hero]
		assert(hero ~= nil, `GameConfigs: style {styleId} references unknown hero {style.Hero}`)
		assert(hero.Class == style.Class, `GameConfigs: style {styleId} class {style.Class} ~= hero class {hero.Class}`)
		raritiesWithStyles[style.Rarity] = true
	end
	for _, rarity in RarityOrder do
		assert(raritiesWithStyles[rarity], `GameConfigs: no styles of rarity {rarity}; gacha could not roll it`)
	end

	for killerId, killer in Killers do
		assert(killer.PrimaryClass ~= killer.SecondaryClass, `GameConfigs: killer {killerId} needs two different classes`)
		assert(KillerAbilities[killerId] ~= nil, `GameConfigs: killer {killerId} missing KillerAbilities entry`)
		assert(CharacterAuras[killerId] ~= nil, `GameConfigs: killer {killerId} missing CharacterAuras entry`)
	end

	assert(Handicap.StartKillerShare >= Handicap.MinKillerShare, "GameConfigs: Handicap start share below minimum")
	assert(Handicap.ShiftPerSurvivorDeath > 0, "GameConfigs: Handicap shift must be positive")
	local requiredRules: { HandicapRule } = { "AltarQTEChance", "RingSpawnInterval", "AmbientNoiseHints" }
	for _, rule in requiredRules do
		assert(HandicapRules[rule] ~= nil, `GameConfigs: missing handicap rule {rule}`)
	end
	assert(Super.MaxHP > 0 and Super.KillerHitDamage > 0, "GameConfigs: Super HP config must be positive")
	assert(Super.FormDurationSeconds > 0 and Super.DuelMinSeconds > 0, "GameConfigs: Super form timers must be positive")
	assert(Super.KillerAuraPulseIntervalSeconds >= Super.KillerAuraPulseSeconds, "GameConfigs: Super aura pulses overlap")
	assert(Movement.SuperFlightEnergySeconds > 0, "GameConfigs: SuperFlightEnergySeconds must be positive")
	assert(
		Movement.SuperFlightMaxAltitude > Movement.SuperJumpHeight,
		"GameConfigs: SuperFlightMaxAltitude must exceed SuperJumpHeight"
	)
	assert(Altars.QTEGreatSize < Altars.QTEZoneSize, "GameConfigs: QTE great zone must fit in the normal zone")
	assert(Altars.QTEZoneStartMax + Altars.QTEZoneSize <= 1, "GameConfigs: QTE zone can overflow the bar")
	assert(Match.AltarCountMin >= Match.EmeraldsRequired, "GameConfigs: fewer altars than emeralds required")

	for i = 2, #RankTiers do
		assert(RankTiers[i].MinMMR > RankTiers[i - 1].MinMMR, "GameConfigs: rank tiers must be ascending")
	end
	assert(RankTiers[1].MinMMR <= Ranked.MinMMR, "GameConfigs: lowest rank must cover MinMMR")
	for i = 2, #MasteryTiers do
		assert(MasteryTiers[i].MinPoints > MasteryTiers[i - 1].MinPoints, "GameConfigs: mastery tiers must be ascending")
	end

	for _, styleId in Data.StarterStyles do
		assert(Styles[styleId] ~= nil, `GameConfigs: unknown starter style {styleId}`)
	end
	assert(#LoginRewards.Days >= 1, "GameConfigs: LoginRewards.Days is empty")
	assert(
		LoginRewards.RepeatFromDay >= 1 and LoginRewards.RepeatFromDay <= #LoginRewards.Days,
		"GameConfigs: LoginRewards.RepeatFromDay must point at a configured day"
	)
	assert(Tutorial.StepCount >= 1, "GameConfigs: Tutorial.StepCount must be >= 1")
	local productIds: { [number]: string } = {}
	for key, product in DevProducts do
		if product.Id > 0 then
			assert(productIds[product.Id] == nil, `GameConfigs: products {key} and {productIds[product.Id]} share id {product.Id}`)
			productIds[product.Id] = key
		end
	end
	assert(Data.StyleSlotCount >= 1, "GameConfigs: StyleSlotCount must be >= 1")

	for heroId in SurvivorHeroes do
		assert(HeroAbilities[heroId] ~= nil, `GameConfigs: hero {heroId} missing HeroAbilities entry`)
		assert(CharacterAuras[heroId] ~= nil, `GameConfigs: hero {heroId} missing CharacterAuras entry`)
	end
	assert(
		Draft.BanSeconds + Draft.PickSeconds + Draft.RevealSeconds == Draft.TotalSeconds,
		"GameConfigs: draft phases must add up to TotalSeconds"
	)
end

local function deepFreeze<T>(value: T): T
	local t = value :: any
	if type(t) == "table" and not table.isfrozen(t) then
		for _, child in t do
			deepFreeze(child)
		end
		table.freeze(t)
	end
	return value
end

validate()

return deepFreeze(GameConfigs)
