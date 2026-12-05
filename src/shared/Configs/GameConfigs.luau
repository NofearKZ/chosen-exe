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
export type Rarity = "Common" | "Rare" | "Epic" | "Legendary" | "Mythic"
export type SurvivorClass = "Runner" | "Stunner" | "Scanner" | "Controller"
export type KillerClass = "Chaser" | "Stealth" | "Controller" | "Juggernaut"
export type RankId = "D" | "C" | "B" | "A" | "S" | "X"
export type MatchEventId = "BloodFog" | "ChaosOverload" | "SignalJam"
export type MatchState = "Waiting" | "Draft" | "InProgress" | "Showdown" | "Ended"
export type HealthState = "Healthy" | "Injured" | "Downed" | "Cocooned" | "Eliminated" | "Escaped"
export type QTEResult = "Great" | "Good" | "Fail"
export type SuperAbility = "HomingStrike" | "ChaosBurst" | "AuraDash"
export type PingType = "Help" | "KillerHere" | "Altar" | "OnMyWay" | "Danger"
export type HandicapRule = "AltarQTEChance" | "RingSpawnInterval" | "AmbientNoiseHints"
export type KillerAbilitySlot = "Primary" | "Secondary"
export type LobbyTab = "Play" | "Gacha" | "Wardrobe" | "Mastery" | "Quests"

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
	Description: string,
	CooldownSeconds: number,
	DurationSeconds: number?,
	Range: number?,
	SpeedMultiplier: number?,
}

export type KillerAbilityPair = {
	Primary: KillerAbilitySpec,
	Secondary: KillerAbilitySpec,
}

export type HandicapRuleConfig = {
	AtStart: number, -- value at the starting 60/40 split
	AtBalanced: number, -- value at the 50/50 floor (linear in between)
}

export type SurvivorClassInfo = {
	DisplayName: string,
	Description: string,
}

export type SurvivorHeroConfig = {
	DisplayName: string,
	Class: SurvivorClass,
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
}

export type KillerConfig = {
	DisplayName: string,
	-- Hybrid archetypes; Class Mastery points are split 50/50 between them.
	PrimaryClass: KillerClass,
	SecondaryClass: KillerClass,
	DuelMaxHP: number, -- HP bar in the 1v1 Last Man Standing duel
	BaseWalkSpeed: number, -- studs/s (Roblox default Humanoid.WalkSpeed is 16)
	Morph: string, -- Full rigged R15 model name in ServerStorage.KillerMorphs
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
local MATCH_PLACE_ID = 0 -- PLACEHOLDER: create private arena sub-place in universe 10781046712 (ReserveServer only)

local GamePasses = {
	ChosenBlessing = 0, -- PLACEHOLDER: game pass id
}

--------------------------------------------------------------------------------
-- Servers & matchmaking
--------------------------------------------------------------------------------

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
	ReservationTTLSeconds = 120,
	-- Ranked pairs Killer and Survivors of the exact same rank.
	RankedRequireExactRank = true,
	TickSeconds = 1,
	-- A match starts at once with Match.MaxSurvivors, or with at least Match.MinSurvivors
	-- after the oldest player in the group has waited this long. PLACEHOLDER.
	FillWaitSeconds = 20,
	ReserveRetryAttempts = 3,
	TeleportRetryAttempts = 3,
	MatchInfoFetchAttempts = 5,
	MatchInfoFetchDelaySeconds = 2,
	RemoteCooldownSeconds = 0.5,
	-- Studio test mode only (IsStudioTestMode inside Studio):
	StudioTestMinSurvivors = 1, -- 1 Killer + 1 Survivor is enough
	StudioTestFillWaitSeconds = 3,
	-- A lone queued Survivor starts a match without a Killer (to test altars, HUD, showdown solo).
	StudioTestAllowSoloSurvivor = true,
}

local Match = {
	KillerCount = 1,
	MinSurvivors = 2, -- TEMP for a 3-player friends test; restore to 4 before release
	MaxSurvivors = 6,
	TimeLimitSeconds = 1800, -- 30:00 hard limit, resolved by ImpactTracker (no automatic Killer win)
	AltarCountMin = 9,
	AltarCountMax = 10,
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
		Description = "Altar aura detection and faster solo charging.",
	},
	Controller = {
		DisplayName = "Controller",
		Description = "Telekinetic push and a permanent Aura Link to the Chosen.",
	},
}

local SurvivorHeroes: { [string]: SurvivorHeroConfig } = {
	Speedster = { DisplayName = "Speedster", Class = "Runner" },
	Project50 = { DisplayName = "Project 50", Class = "Runner" },
	Overdrive = { DisplayName = "Overdrive", Class = "Runner" },
	Guardian = { DisplayName = "Guardian", Class = "Stunner" },
	Hammer = { DisplayName = "Hammer", Class = "Stunner" },
	Crocodile = { DisplayName = "Crocodile", Class = "Stunner" },
	TwinTail = { DisplayName = "Twin Tail", Class = "Scanner" },
	Rabbit = { DisplayName = "Rabbit", Class = "Scanner" },
	Sol = { DisplayName = "Sol", Class = "Scanner" },
	Psychic = { DisplayName = "Psychic", Class = "Controller" },
}

-- Gacha styles (Casual only; Ranked uses the Tournament Pool).
-- Naming: style id = "<Hero>_<Style>", accessories = "Acc_<StyleId>_<Part>", morph = "Morph_<StyleId>".
-- PLACEHOLDER catalogue: one Common default per hero plus starter premium styles.
local Styles: { [string]: StyleConfig } = {
	-- Common (hero defaults)
	Speedster_Default = {
		DisplayName = "Speedster",
		Hero = "Speedster",
		Class = "Runner",
		Rarity = "Common",
		Accessories = { "Acc_Speedster_Default_Head" },
		SuperMorph = "Morph_Speedster_Default",
	},
	Project50_Default = {
		DisplayName = "Project 50",
		Hero = "Project50",
		Class = "Runner",
		Rarity = "Common",
		Accessories = { "Acc_Project50_Default_Head" },
		SuperMorph = "Morph_Project50_Default",
	},
	Overdrive_Default = {
		DisplayName = "Overdrive",
		Hero = "Overdrive",
		Class = "Runner",
		Rarity = "Common",
		Accessories = { "Acc_Overdrive_Default_Head" },
		SuperMorph = "Morph_Overdrive_Default",
	},
	Guardian_Default = {
		DisplayName = "Guardian",
		Hero = "Guardian",
		Class = "Stunner",
		Rarity = "Common",
		Accessories = { "Acc_Guardian_Default_Head" },
		SuperMorph = "Morph_Guardian_Default",
	},
	Hammer_Default = {
		DisplayName = "Hammer",
		Hero = "Hammer",
		Class = "Stunner",
		Rarity = "Common",
		Accessories = { "Acc_Hammer_Default_Head" },
		SuperMorph = "Morph_Hammer_Default",
	},
	Crocodile_Default = {
		DisplayName = "Crocodile",
		Hero = "Crocodile",
		Class = "Stunner",
		Rarity = "Common",
		Accessories = { "Acc_Crocodile_Default_Head" },
		SuperMorph = "Morph_Crocodile_Default",
	},
	TwinTail_Default = {
		DisplayName = "Twin Tail",
		Hero = "TwinTail",
		Class = "Scanner",
		Rarity = "Common",
		Accessories = { "Acc_TwinTail_Default_Head", "Acc_TwinTail_Default_Tails" },
		SuperMorph = "Morph_TwinTail_Default",
	},
	Rabbit_Default = {
		DisplayName = "Rabbit",
		Hero = "Rabbit",
		Class = "Scanner",
		Rarity = "Common",
		Accessories = { "Acc_Rabbit_Default_Ears" },
		SuperMorph = "Morph_Rabbit_Default",
	},
	Sol_Default = {
		DisplayName = "Sol",
		Hero = "Sol",
		Class = "Scanner",
		Rarity = "Common",
		Accessories = { "Acc_Sol_Default_Head" },
		SuperMorph = "Morph_Sol_Default",
	},
	Psychic_Default = {
		DisplayName = "Psychic",
		Hero = "Psychic",
		Class = "Controller",
		Rarity = "Common",
		Accessories = { "Acc_Psychic_Default_Head" },
		SuperMorph = "Morph_Psychic_Default",
	},

	-- Rare
	Speedster_Glitch = {
		DisplayName = "Glitch Runner",
		Hero = "Speedster",
		Class = "Runner",
		Rarity = "Rare",
		Accessories = { "Acc_Speedster_Glitch_Head", "Acc_Speedster_Glitch_Back" },
		SuperMorph = "Morph_Speedster_Glitch",
	},
	Guardian_Static = {
		DisplayName = "Static Guardian",
		Hero = "Guardian",
		Class = "Stunner",
		Rarity = "Rare",
		Accessories = { "Acc_Guardian_Static_Head", "Acc_Guardian_Static_Gloves" },
		SuperMorph = "Morph_Guardian_Static",
	},
	TwinTail_Pixel = {
		DisplayName = "8-Bit Twin Tail",
		Hero = "TwinTail",
		Class = "Scanner",
		Rarity = "Rare",
		Accessories = { "Acc_TwinTail_Pixel_Head", "Acc_TwinTail_Pixel_Tails" },
		SuperMorph = "Morph_TwinTail_Pixel",
	},

	-- Epic
	Project50_Corrupted = {
		DisplayName = "Corrupted Unit",
		Hero = "Project50",
		Class = "Runner",
		Rarity = "Epic",
		Accessories = { "Acc_Project50_Corrupted_Head", "Acc_Project50_Corrupted_Shoes" },
		SuperMorph = "Morph_Project50_Corrupted",
	},
	Hammer_Cartridge = {
		DisplayName = "Cartridge Hammer",
		Hero = "Hammer",
		Class = "Stunner",
		Rarity = "Epic",
		Accessories = { "Acc_Hammer_Cartridge_Head", "Acc_Hammer_Cartridge_Weapon" },
		SuperMorph = "Morph_Hammer_Cartridge",
	},
	Rabbit_Hollow = {
		DisplayName = "Hollow Rabbit",
		Hero = "Rabbit",
		Class = "Scanner",
		Rarity = "Epic",
		Accessories = { "Acc_Rabbit_Hollow_Ears", "Acc_Rabbit_Hollow_Companion" },
		SuperMorph = "Morph_Rabbit_Hollow",
	},

	-- Legendary
	Overdrive_Vaporwave = {
		DisplayName = "Vaporwave Overdrive",
		Hero = "Overdrive",
		Class = "Runner",
		Rarity = "Legendary",
		Accessories = { "Acc_Overdrive_Vaporwave_Head", "Acc_Overdrive_Vaporwave_Back", "Acc_Overdrive_Vaporwave_Shoes" },
		SuperMorph = "Morph_Overdrive_Vaporwave",
	},
	Psychic_NullSignal = {
		DisplayName = "Null Signal",
		Hero = "Psychic",
		Class = "Controller",
		Rarity = "Legendary",
		Accessories = { "Acc_Psychic_NullSignal_Head", "Acc_Psychic_NullSignal_Aura" },
		SuperMorph = "Morph_Psychic_NullSignal",
	},

	-- Mythic
	Speedster_FatalError = {
		DisplayName = "Fatal Error",
		Hero = "Speedster",
		Class = "Runner",
		Rarity = "Mythic",
		Accessories = { "Acc_Speedster_FatalError_Head", "Acc_Speedster_FatalError_Back", "Acc_Speedster_FatalError_Aura" },
		SuperMorph = "Morph_Speedster_FatalError",
	},
	Guardian_BrokenCartridge = {
		DisplayName = "Broken Cartridge",
		Hero = "Guardian",
		Class = "Stunner",
		Rarity = "Mythic",
		Accessories = { "Acc_Guardian_BrokenCartridge_Head", "Acc_Guardian_BrokenCartridge_Gloves", "Acc_Guardian_BrokenCartridge_Aura" },
		SuperMorph = "Morph_Guardian_BrokenCartridge",
	},
}

--------------------------------------------------------------------------------
-- Killers (hybrid classes)
--------------------------------------------------------------------------------

local KillerClasses: { KillerClass } = { "Chaser", "Stealth", "Controller", "Juggernaut" }

-- DuelMaxHP from the GDD; BaseWalkSpeed is a PLACEHOLDER (about 1.1x Survivor walk, below sprint).
local Killers: { [string]: KillerConfig } = {
	OriginalX = {
		DisplayName = "Original X",
		PrimaryClass = "Chaser",
		SecondaryClass = "Stealth",
		DuelMaxHP = 300,
		BaseWalkSpeed = 24.5,
		Morph = "Morph_Killer_OriginalX",
		Accessories = { "Acc_Killer_OriginalX_Head" },
	},
	AncientX = {
		DisplayName = "Ancient X",
		PrimaryClass = "Controller",
		SecondaryClass = "Juggernaut",
		DuelMaxHP = 360,
		BaseWalkSpeed = 22.5,
		Morph = "Morph_Killer_AncientX",
		Accessories = { "Acc_Killer_AncientX_Head" },
	},
	CursedPlush = {
		DisplayName = "Cursed Plush",
		PrimaryClass = "Stealth",
		SecondaryClass = "Controller",
		DuelMaxHP = 280,
		BaseWalkSpeed = 23.5,
		Morph = "Morph_Killer_CursedPlush",
		Accessories = { "Acc_Killer_CursedPlush_Head" },
	},
	Mimic = {
		DisplayName = "Mimic",
		PrimaryClass = "Stealth",
		SecondaryClass = "Chaser",
		DuelMaxHP = 290,
		BaseWalkSpeed = 23.5,
		Morph = "Morph_Killer_Mimic",
		Accessories = { "Acc_Killer_Mimic_Head" },
	},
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
	StartingMMR = 500, -- PLACEHOLDER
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

local RarityOrder: { Rarity } = { "Common", "Rare", "Epic", "Legendary", "Mythic" }

local RarityWeights: { [Rarity]: number } = {
	Common = 60,
	Rare = 25,
	Epic = 11,
	Legendary = 3.5,
	Mythic = 0.5,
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
}

local Gacha = {
	RarityOrder = RarityOrder,
	Weights = RarityWeights, -- percent, sums to 100
	-- The 150th spin without a Mythic is a guaranteed Mythic. All spins (Normal and Lucky) count.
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

-- Healthy (has rings) -> hit -> Injured (no rings) -> hit -> Downed -> Killer seals -> Void Cocoon.
-- Picking up a ring while Injured makes the survivor Healthy again.
local Health = {
	StartingRings = 10, -- PLACEHOLDER
	HealthyHitSpeedBoostSeconds = 2,
	StunnerSpeedBoostSeconds = 3.5, -- Stunner: longer speed boost. PLACEHOLDER
	ScatteredRingsOnHit = 5, -- pickups dropped around a Healthy survivor when hit
	-- Stunner hit within NearChosenRadius of the Chosen reveals the Killer's aura to survivors.
	NearChosenRadius = 20,
	KillerAuraRevealSeconds = 4,
	KillerAttackRange = 7,
	KillerAttackAngleDegrees = 70, -- half-angle of the hit cone in front of the Killer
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
}

local Super = {
	StartRingsMin = 50,
	StartRingsMax = 60,
	RingDrainPerSecond = 1,
	RingsLostPerKillerHit = 8,
	SuperRingsPerPickup = 1, -- map rings collected by teammates extend the Super timer
	AuraDashRingCost = 3,
	KillerStunSeconds = 1.2, -- Scenario A (evacuation): Killer is stunned, never killed
	DuelHitStunSeconds = 0.4, -- Scenario B (duel): short flinch on each hit
	KnockbackSpeed = 70,
	-- Abilities. PLACEHOLDERS.
	HomingStrikeRange = 40, -- max distance to lock on
	HomingStrikeHitRange = 12, -- server accepts the hit within this distance
	HomingStrikeCooldownSeconds = 1.5,
	HomingStrikeDuelDamage = 25,
	ChaosBurstRadius = 16,
	ChaosBurstCooldownSeconds = 6,
	ChaosBurstDuelDamage = 18,
	AuraDashCooldownSeconds = 2,
	AuraDashInvulnerableSeconds = 0.5,
	SuperWalkSpeed = 52,
	PortalTouchRange = 8,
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
	-- Ranked only. 10s ban + 15s pick + 5s reveal = 30s.
	TotalSeconds = 30,
	BanSeconds = 10,
	PickSeconds = 15,
	RevealSeconds = 5,
	KillerBansSurvivors = 1,
	SurvivorsVoteBanKillers = 1,
	UniquePicksPerTeam = true,
	BlindKillerPick = true,
	-- Fixed Tournament Pool (Ranked disables gacha styles).
	TournamentPool = {
		Survivors = {
			"Speedster",
			"Project50",
			"Overdrive",
			"Guardian",
			"Hammer",
			"Crocodile",
			"TwinTail",
			"Rabbit",
			"Sol",
			"Psychic",
		},
		Killers = { "OriginalX", "AncientX", "CursedPlush", "Mimic" },
	},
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
	-- Speedster-platformer pace (Roblox default is 16 / jump 7.2). Killers scale with this.
	SurvivorWalkSpeed = 22,
	SprintMultiplier = 1.5,
	-- Momentum: the first step starts at this share of the target speed and builds up.
	RunStartFraction = 0.6,
	RunAccelRate = 5,
	SuperRunStartFraction = 0.45,
	SuperRunAccelRate = 3.2,
	-- Jump heights in studs. Barriers stay closed to Killers: BarrierGuard puts a
	-- Killer-only collision cap on top of each one, so only Survivors get over them.
	SurvivorJumpHeight = 7.5,
	KillerJumpHeight = 6,
	SuperJumpHeight = 13,
	JumpCutMultiplier = 0.5, -- releasing Space while rising keeps this share (short hop)
	BarrierCapHeight = 16,
	StaminaMax = 100,
	StaminaDrainPerSecond = 12,
	StaminaRegenPerSecond = 10,
	RunnerStaminaRegenMultiplier = 1.5, -- Runner: faster stamina recovery
	StaminaRegenDelaySeconds = 0.8,
	ExhaustionSeconds = 2, -- no sprint after stamina hits 0
	SpeedBoostMultiplier = 1.35, -- after a hit while Healthy
	DownedWalkSpeed = 5,
	VaultRange = 4.5,
	VaultSeconds = 0.45,
	RunnerVaultSeconds = 0.3, -- Runner: faster vaulting
	SpringLaunchSpeed = 90, -- default; a spring part can override with attribute LaunchSpeed
	BoostPadDefaultSpeed = 76,
	BoostPadDurationSeconds = 0.85,
	SuperHoverLift = 0.92, -- share of gravity cancelled while hovering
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
	Stunner = {
		DisplayName = "Guard Bash",
		CooldownSeconds = 18,
		Range = 11,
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
		AltarAuraRange = 420,
	},
}

local KillerAbilities: { [string]: KillerAbilityPair } = {
	OriginalX = {
		Primary = {
			Id = "PhantomDash",
			DisplayName = "Phantom Dash",
			Description = "Short burst of chasing speed.",
			CooldownSeconds = 14,
			DurationSeconds = 2.2,
			SpeedMultiplier = 1.45,
		},
		Secondary = {
			Id = "ShadowVeil",
			DisplayName = "Shadow Veil",
			Description = "Fade into static, hiding your Terror Radius until you attack.",
			CooldownSeconds = 22,
			DurationSeconds = 6.0,
			SpeedMultiplier = 1.08,
		},
	},
	AncientX = {
		Primary = {
			Id = "VoidShockwave",
			DisplayName = "Void Shockwave",
			Description = "Disrupt nearby altars and slow survivors in range.",
			CooldownSeconds = 16,
			DurationSeconds = 3.0,
			Range = 24,
			SpeedMultiplier = 0.7,
		},
		Secondary = {
			Id = "UnstoppableShell",
			DisplayName = "Unstoppable Shell",
			Description = "Resist stuns and knockback while pushing forward.",
			CooldownSeconds = 22,
			DurationSeconds = 5.0,
			SpeedMultiplier = 1.12,
		},
	},
	CursedPlush = {
		Primary = {
			Id = "StaticAmbush",
			DisplayName = "Static Ambush",
			Description = "Quiet stealth stalk with increased speed; ends on attack.",
			CooldownSeconds = 18,
			DurationSeconds = 5.0,
			SpeedMultiplier = 1.25,
		},
		Secondary = {
			Id = "GlitchSnare",
			DisplayName = "Glitch Snare",
			Description = "Place a void snare that slows and reveals stepping survivors.",
			CooldownSeconds = 15,
			DurationSeconds = 45.0,
			Range = 6,
			SpeedMultiplier = 0.55,
		},
	},
	Mimic = {
		Primary = {
			Id = "HollowMask",
			DisplayName = "Hollow Mask",
			Description = "Suppress Terror Radius; striking out of stealth grants brief haste.",
			CooldownSeconds = 18,
			DurationSeconds = 6.0,
			SpeedMultiplier = 1.05,
		},
		Secondary = {
			Id = "PredatorSurge",
			DisplayName = "Predator Surge",
			Description = "Ping the nearest active survivor and surge forward.",
			CooldownSeconds = 20,
			DurationSeconds = 3.5,
			Range = 130,
			SpeedMultiplier = 1.32,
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
		-- Chase music is layered on top of this bed by TerrorMusic (see Audio.TerrorMusic).
		SuperDefault = "rbxassetid://78825293794738", -- Track 3: assets/audio/03_super_default.mp3 (all non-Mythic Super forms)
		Showdown = "", -- Optional fallback alias if SuperDefault is empty
		Duel = "", -- Optional non-Mythic 1v1 Duel override; falls back to SuperDefault when empty
		Victory = "", -- Optional one-shot; skipped when empty
		Defeat = "", -- Optional one-shot; skipped when empty
	},
	-- Dedicated Super themes for Mythic forms (always take priority over SuperDefault & Duel).
	-- Looked up by StyleId first, then by HeroId (Mythic trio: Speedster / Project50 / Overdrive).
	MythicSuperThemes = {
		Speedster = "", -- Mythic Speedster Super theme
		Project50 = "", -- Mythic Project 50 Super theme
		Overdrive = "", -- Mythic Overdrive Super theme
	} :: { [string]: string },
	-- Per-category base music volume before Settings MusicVolume scaling.
	MusicVolumes = {
		Menu = 0.55,
		Lobby = 0.55,
		MatchAmbient = 0.48,
		SuperDefault = 0.50,
		MythicSuper = 0.55,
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
}

-- Published R15 animation AssetIds (empty string = automatically uses ReplicatedStorage.Animations clip in Studio).
local Animations = {
	KillerSwing = "",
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
	-- Workspace folders
	Altars = "Altars",
	Portals = "Portals",
	RingSpawns = "RingSpawns",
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
-- Persistent data (PlayerDataManager)
--------------------------------------------------------------------------------

local Data = {
	StoreName = "PlayerData", -- shared by lobby and match places (same universe)
	KeyPrefix = "Player_",
	SchemaVersion = 1,
	AutosaveIntervalSeconds = 120,
	-- Session lock: protects against two servers writing the same profile during teleports.
	SessionLockStaleSeconds = 600, -- a lock not refreshed for this long is considered dead
	SessionLockRetryAttempts = 10,
	SessionLockRetryDelaySeconds = 3,
	RequestRetryAttempts = 3,
	RequestRetryDelaySeconds = 2,
	-- New profile defaults.
	StarterStyles = { "Speedster_Default" },
	StyleSlotCount = 3,
	StartingCoins = 200,
	StartingNormalSpins = 5,
	StartingLuckySpins = 1,
}

--------------------------------------------------------------------------------
-- Assembly & validation
--------------------------------------------------------------------------------

local GameConfigs = {
	-- Bypasses cross-place teleportation so matches run locally in Studio Playtest.
	-- Set to false before publishing.
	IsStudioTestMode = true,
	LOBBY_PLACE_ID = LOBBY_PLACE_ID,
	MATCH_PLACE_ID = MATCH_PLACE_ID,

	GamePasses = GamePasses,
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
	ClassAbilities = ClassAbilities,
	KillerAbilities = KillerAbilities,
	Economy = Economy,
	Audio = Audio,
	Animations = Animations,
	DailyQuests = DailyQuests,
	World = World,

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
		assert(#style.Accessories > 0, `GameConfigs: style {styleId} has no accessories`)
		raritiesWithStyles[style.Rarity] = true
	end
	for _, rarity in RarityOrder do
		assert(raritiesWithStyles[rarity], `GameConfigs: no styles of rarity {rarity}; gacha could not roll it`)
	end

	for killerId, killer in Killers do
		assert(killer.PrimaryClass ~= killer.SecondaryClass, `GameConfigs: killer {killerId} needs two different classes`)
		assert(#killer.Accessories > 0, `GameConfigs: killer {killerId} has no accessories`)
		assert(KillerAbilities[killerId] ~= nil, `GameConfigs: killer {killerId} missing KillerAbilities entry`)
	end

	assert(Handicap.StartKillerShare >= Handicap.MinKillerShare, "GameConfigs: Handicap start share below minimum")
	assert(Handicap.ShiftPerSurvivorDeath > 0, "GameConfigs: Handicap shift must be positive")
	local requiredRules: { HandicapRule } = { "AltarQTEChance", "RingSpawnInterval", "AmbientNoiseHints" }
	for _, rule in requiredRules do
		assert(HandicapRules[rule] ~= nil, `GameConfigs: missing handicap rule {rule}`)
	end
	assert(Super.StartRingsMin <= Super.StartRingsMax, "GameConfigs: Super ring range inverted")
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
	assert(Data.StyleSlotCount >= 1, "GameConfigs: StyleSlotCount must be >= 1")

	for _, heroId in Draft.TournamentPool.Survivors do
		assert(SurvivorHeroes[heroId] ~= nil, `GameConfigs: unknown survivor {heroId} in TournamentPool`)
	end
	for _, killerId in Draft.TournamentPool.Killers do
		assert(Killers[killerId] ~= nil, `GameConfigs: unknown killer {killerId} in TournamentPool`)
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
