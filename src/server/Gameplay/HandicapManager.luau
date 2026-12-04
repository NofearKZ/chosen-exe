--!strict
--[[
	HandicapManager (server, one instance per match)

	60/40 dynamic handicap: starts at 60% Killer / 40% Survivors and shifts 5% toward
	the survivors with every survivor death (60/40 -> 55/45 -> 50/50), forced to 50/50
	once 1-2 survivors are alive.

	It changes ENVIRONMENT rules only, published as attributes on the target
	instance (Workspace by default) for the systems that use them:
		AltarQTEChance     - AltarSystem: chance per second of charging to trigger a skill-check
		RingSpawnInterval  - RingField: seconds between map ring spawns
		AmbientNoiseHints  - client audio: chance of an ambient cue near the Killer
		HandicapKillerShare / HandicapSurvivorShare - HUD bar
	It NEVER touches Humanoids, walk speed, damage or any other player stat.

	Usage (GameManager):
		local handicap = HandicapManager.new(#survivors)
		handicap:RegisterSurvivorDeath()
		handicap:Destroy() -- clears the attributes
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)

type HandicapRule = GameConfigs.HandicapRule

local RULES: { HandicapRule } = { "AltarQTEChance", "RingSpawnInterval", "AmbientNoiseHints" }
local SHARE_ATTRIBUTES = { "HandicapKillerShare", "HandicapSurvivorShare" }

local HandicapManager = {}
HandicapManager.__index = HandicapManager

type HandicapFields = {
	InitialSurvivors: number,
	AliveSurvivors: number,
	KillerShare: number,
	Target: Instance,
	-- Fires (killerShare, survivorShare) whenever the split changes.
	Changed: Signal.Signal<number, number>,
	_destroyed: boolean,
}

export type HandicapManager = typeof(setmetatable({} :: HandicapFields, HandicapManager))

local function round(value: number, decimals: number): number
	local factor = 10 ^ decimals
	return math.round(value * factor) / factor
end

--------------------------------------------------------------------------------
-- Pure rules (exposed for tests)
--------------------------------------------------------------------------------

function HandicapManager.ComputeKillerShare(deaths: number, aliveSurvivors: number): number
	local config = GameConfigs.Handicap
	if aliveSurvivors <= config.ForceBalancedAtAliveSurvivors then
		return config.MinKillerShare
	end
	local share = round(config.StartKillerShare - config.ShiftPerSurvivorDeath * math.max(0, deaths), 4)
	return math.max(config.MinKillerShare, share)
end

-- Linear interpolation between the rule's value at the start split and at 50/50.
function HandicapManager.ComputeRuleValue(rule: HandicapRule, killerShare: number): number
	local config = GameConfigs.Handicap
	local ruleConfig = config.Rules[rule]
	local range = config.StartKillerShare - config.MinKillerShare
	local t = if range > 0 then math.clamp((config.StartKillerShare - killerShare) / range, 0, 1) else 1
	return round(ruleConfig.AtStart + (ruleConfig.AtBalanced - ruleConfig.AtStart) * t, 4)
end

--------------------------------------------------------------------------------
-- Instance
--------------------------------------------------------------------------------

function HandicapManager.new(initialSurvivors: number, target: Instance?): HandicapManager
	assert(initialSurvivors >= 1, "HandicapManager: needs at least one survivor")
	local self = setmetatable({
		InitialSurvivors = initialSurvivors,
		AliveSurvivors = initialSurvivors,
		KillerShare = GameConfigs.Handicap.StartKillerShare,
		Target = target or workspace,
		Changed = Signal.new(),
		_destroyed = false,
	} :: HandicapFields, HandicapManager)
	self:_recompute(true)
	return self
end

function HandicapManager._recompute(self: HandicapManager, force: boolean)
	local deaths = self.InitialSurvivors - self.AliveSurvivors
	local share = HandicapManager.ComputeKillerShare(deaths, self.AliveSurvivors)
	local changed = share ~= self.KillerShare
	self.KillerShare = share

	local target = self.Target
	target:SetAttribute("HandicapKillerShare", share)
	target:SetAttribute("HandicapSurvivorShare", round(1 - share, 4))
	for _, rule in RULES do
		target:SetAttribute(rule, HandicapManager.ComputeRuleValue(rule, share))
	end

	if changed or force then
		self.Changed:Fire(share, round(1 - share, 4))
	end
end

-- One survivor was eliminated (or left for good).
function HandicapManager.RegisterSurvivorDeath(self: HandicapManager)
	self:SetAliveSurvivors(self.AliveSurvivors - 1)
end

function HandicapManager.SetAliveSurvivors(self: HandicapManager, alive: number)
	if self._destroyed then
		return
	end
	local clamped = math.clamp(math.floor(alive), 0, self.InitialSurvivors)
	if clamped == self.AliveSurvivors then
		return
	end
	self.AliveSurvivors = clamped
	self:_recompute(false)
end

function HandicapManager.GetShares(self: HandicapManager): (number, number)
	return self.KillerShare, round(1 - self.KillerShare, 4)
end

function HandicapManager.GetRuleValue(self: HandicapManager, rule: HandicapRule): number
	return HandicapManager.ComputeRuleValue(rule, self.KillerShare)
end

function HandicapManager.Destroy(self: HandicapManager)
	if self._destroyed then
		return
	end
	self._destroyed = true
	for _, name in SHARE_ATTRIBUTES do
		self.Target:SetAttribute(name, nil)
	end
	for _, rule in RULES do
		self.Target:SetAttribute(rule, nil)
	end
	self.Changed:DisconnectAll()
end

return HandicapManager
