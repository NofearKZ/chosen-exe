--!strict
--[[
	ImpactTracker (server, one instance per match)

	Hidden Impact Score. Nothing here is sent to clients before the results screen.
	  Survivor utility: altar progress, Great QTEs, chase time while altars progress,
	    Void Cocoon rescues, taking hits near the Chosen (bodyblocking), Super escapes.
	  Killer efficiency: ring hits, downs, cocoons, altar kicks, eliminating the Chosen,
	    minus an anti-camp penalty for staying next to cocoons.

	Uses:
	  - GetMMRModifier(): -10..+12 added to the ranked MMR change.
	  - AwardMedals(): MVP, ChaosKeeper, Elusive, ChosenShield.
	  - Arbitrate(): winner at the 30:00 limit. Killer efficiency vs the team score
	    normalized per starting survivor; during the 1v1 duel, % Super rings vs % Killer HP.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local ImpactConfig = GameConfigs.Impact
local SurvivorPoints = ImpactConfig.SurvivorPoints
local KillerPoints = ImpactConfig.KillerPoints

export type Verdict = "Survivors" | "Killer" | "Draw"
export type KillerEvent = "RingHit" | "Down" | "Cocoon" | "AltarKick" | "ChosenEliminated"

export type DuelSnapshot = {
	SuperRingsFraction: number, -- 0..1
	KillerHPFraction: number, -- 0..1
}

export type SampleSnapshot = {
	KillerPosition: Vector3?,
	SurvivorPositions: { [Player]: Vector3 },
	AltarActive: boolean, -- any altar progressed within AltarActiveWindowSeconds
	CocoonPositions: { Vector3 },
}

type SurvivorStats = {
	AltarPercent: number,
	GreatQTEs: number,
	ChaseSeconds: number,
	Rescues: number,
	Bodyblocks: number,
	SuperEscape: boolean,
}

type KillerStats = {
	RingHits: number,
	Downs: number,
	Cocoons: number,
	AltarKicks: number,
	ChosenEliminated: number,
	CampPenaltySeconds: number,
	ConsecutiveCampSeconds: number,
}

local ImpactTracker = {}
ImpactTracker.__index = ImpactTracker

type TrackerFields = {
	Killer: Player?,
	Survivors: { Player },
	_survivorStats: { [Player]: SurvivorStats },
	_killerStats: KillerStats,
}

export type ImpactTracker = typeof(setmetatable({} :: TrackerFields, ImpactTracker))

function ImpactTracker.new(survivors: { Player }, killer: Player?): ImpactTracker
	local stats: { [Player]: SurvivorStats } = {}
	for _, survivor in survivors do
		stats[survivor] = {
			AltarPercent = 0,
			GreatQTEs = 0,
			ChaseSeconds = 0,
			Rescues = 0,
			Bodyblocks = 0,
			SuperEscape = false,
		}
	end
	return setmetatable({
		Killer = killer,
		Survivors = table.clone(survivors),
		_survivorStats = stats,
		_killerStats = {
			RingHits = 0,
			Downs = 0,
			Cocoons = 0,
			AltarKicks = 0,
			ChosenEliminated = 0,
			CampPenaltySeconds = 0,
			ConsecutiveCampSeconds = 0,
		},
	} :: TrackerFields, ImpactTracker)
end

--------------------------------------------------------------------------------
-- Recording
--------------------------------------------------------------------------------

function ImpactTracker.RecordAltarProgress(self: ImpactTracker, player: Player, percent: number)
	local stats = self._survivorStats[player]
	if stats ~= nil and percent > 0 then
		stats.AltarPercent += percent
	end
end

function ImpactTracker.RecordGreatQTE(self: ImpactTracker, player: Player)
	local stats = self._survivorStats[player]
	if stats ~= nil then
		stats.GreatQTEs += 1
	end
end

function ImpactTracker.RecordRescue(self: ImpactTracker, rescuer: Player)
	local stats = self._survivorStats[rescuer]
	if stats ~= nil then
		stats.Rescues += 1
	end
end

function ImpactTracker.RecordBodyblock(self: ImpactTracker, player: Player)
	local stats = self._survivorStats[player]
	if stats ~= nil then
		stats.Bodyblocks += 1
	end
end

function ImpactTracker.RecordSuperEscape(self: ImpactTracker, player: Player)
	local stats = self._survivorStats[player]
	if stats ~= nil then
		stats.SuperEscape = true
	end
end

function ImpactTracker.RecordKiller(self: ImpactTracker, event: KillerEvent)
	local stats = self._killerStats
	if event == "RingHit" then
		stats.RingHits += 1
	elseif event == "Down" then
		stats.Downs += 1
	elseif event == "Cocoon" then
		stats.Cocoons += 1
	elseif event == "AltarKick" then
		stats.AltarKicks += 1
	elseif event == "ChosenEliminated" then
		stats.ChosenEliminated += 1
	end
end

-- Called once per second by GameManager with current positions.
function ImpactTracker.SampleSecond(self: ImpactTracker, snapshot: SampleSnapshot)
	local killerPosition = snapshot.KillerPosition
	if killerPosition == nil then
		return
	end

	-- Chase: survivors near the Killer while the team is making altar progress.
	if snapshot.AltarActive then
		for player, position in snapshot.SurvivorPositions do
			local stats = self._survivorStats[player]
			if stats ~= nil and (position - killerPosition).Magnitude <= ImpactConfig.ChaseRadius then
				stats.ChaseSeconds += 1
			end
		end
	end

	-- Anti-camp: penalty for every second beyond the grace period next to a cocoon.
	local camping = false
	for _, cocoonPosition in snapshot.CocoonPositions do
		if (cocoonPosition - killerPosition).Magnitude <= ImpactConfig.AntiCampRadius then
			camping = true
			break
		end
	end
	local killerStats = self._killerStats
	if camping then
		killerStats.ConsecutiveCampSeconds += 1
		if killerStats.ConsecutiveCampSeconds > ImpactConfig.AntiCampGraceSeconds then
			killerStats.CampPenaltySeconds += 1
		end
	else
		killerStats.ConsecutiveCampSeconds = 0
	end
end

--------------------------------------------------------------------------------
-- Scores
--------------------------------------------------------------------------------

function ImpactTracker.GetSurvivorScore(self: ImpactTracker, player: Player): number
	local stats = self._survivorStats[player]
	if stats == nil then
		return 0
	end
	return stats.AltarPercent * SurvivorPoints.AltarPercent
		+ stats.GreatQTEs * SurvivorPoints.GreatQTE
		+ stats.ChaseSeconds * SurvivorPoints.ChaseSecond
		+ stats.Rescues * SurvivorPoints.CocoonRescue
		+ stats.Bodyblocks * SurvivorPoints.BodyblockNearChosen
		+ (if stats.SuperEscape then SurvivorPoints.SuperEscape else 0)
end

-- Team utility normalized per starting survivor, comparable with the Killer score.
function ImpactTracker.GetTeamScore(self: ImpactTracker): number
	if #self.Survivors == 0 then
		return 0
	end
	local total = 0
	for _, survivor in self.Survivors do
		total += self:GetSurvivorScore(survivor)
	end
	return total / #self.Survivors
end

function ImpactTracker.GetKillerScore(self: ImpactTracker): number
	local stats = self._killerStats
	local score = stats.RingHits * KillerPoints.RingHit
		+ stats.Downs * KillerPoints.Down
		+ stats.Cocoons * KillerPoints.Cocoon
		+ stats.AltarKicks * KillerPoints.AltarKick
		+ stats.ChosenEliminated * KillerPoints.ChosenEliminated
		+ stats.CampPenaltySeconds * KillerPoints.AntiCampPerSecond
	return math.max(0, score)
end

function ImpactTracker.GetScore(self: ImpactTracker, player: Player): number
	if player == self.Killer then
		return self:GetKillerScore()
	end
	return self:GetSurvivorScore(player)
end

-- Performance modifier for ranked MMR: -10..+12.
function ImpactTracker.GetMMRModifier(self: ImpactTracker, player: Player): number
	local score = self:GetScore(player)
	local steps = (score - ImpactConfig.MMRModifierBaseline) / ImpactConfig.MMRModifierPointsPerStep
	return math.clamp(math.round(steps), ImpactConfig.MMRModifierMin, ImpactConfig.MMRModifierMax)
end

--[[
	Winner at the 30:00 limit (no automatic Killer win).
	Duel active: % Super rings left vs % Killer HP left. Otherwise Killer efficiency vs
	team score per survivor. Differences within DrawMargin are a Draw.
]]
function ImpactTracker.Arbitrate(self: ImpactTracker, duel: DuelSnapshot?): Verdict
	local survivorSide: number
	local killerSide: number
	if duel ~= nil then
		survivorSide = math.clamp(duel.SuperRingsFraction, 0, 1)
		killerSide = math.clamp(duel.KillerHPFraction, 0, 1)
	else
		survivorSide = self:GetTeamScore()
		killerSide = self:GetKillerScore()
	end

	local largest = math.max(survivorSide, killerSide)
	if largest <= 0 then
		return "Draw"
	end
	local difference = (survivorSide - killerSide) / largest
	if math.abs(difference) <= ImpactConfig.DrawMargin then
		return "Draw"
	end
	return if difference > 0 then "Survivors" else "Killer"
end

-- Post-match medals. MVP compares everyone; the others are survivor-only.
function ImpactTracker.AwardMedals(self: ImpactTracker): { [Player]: { string } }
	local medals: { [Player]: { string } } = {}
	local function give(player: Player?, medal: string)
		if player == nil then
			return
		end
		local list = medals[player]
		if list == nil then
			list = {}
			medals[player] = list
		end
		table.insert(list, medal)
	end

	local function best(metric: (Player) -> number, includeKiller: boolean): Player?
		local bestPlayer: Player? = nil
		local bestValue = 0
		local candidates = table.clone(self.Survivors)
		local killer = self.Killer
		if includeKiller and killer ~= nil then
			table.insert(candidates, killer)
		end
		for _, player in candidates do
			local value = metric(player)
			if value > bestValue then
				bestValue = value
				bestPlayer = player
			end
		end
		return bestPlayer
	end

	give(best(function(player)
		return self:GetScore(player)
	end, true), "MVP")
	give(best(function(player)
		local stats = self._survivorStats[player]
		return if stats then stats.AltarPercent else 0
	end, false), "ChaosKeeper")
	give(best(function(player)
		local stats = self._survivorStats[player]
		return if stats then stats.ChaseSeconds else 0
	end, false), "Elusive")
	give(best(function(player)
		local stats = self._survivorStats[player]
		return if stats then stats.Bodyblocks else 0
	end, false), "ChosenShield")

	return medals
end

return ImpactTracker
