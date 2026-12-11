--!strict
--[[
	SuperMoves (shared)
	Which special move a Super form has on [Q] and [C]:
	  - Legendary+ heroes with a signature (GameConfigs.Super.Signatures) put it on [C]
	    in place of Chaos Overdrive; [Q] stays Chaos Burst.
	  - Overdrive copies the Killer's kit: [Q] = Killer Primary (Mimic: the current form's
	    primary), [C] = Killer Secondary (GameConfigs.Super.OverdriveCopy).
	The server runs the moves (ShowdownCombat); the client reads the same answer for its
	HUD labels and cooldowns.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

type SuperMoveConfig = GameConfigs.SuperMoveConfig
export type Slot = "Q" | "C"

local SuperMoves = {}

local function copyOf(spec: GameConfigs.KillerAbilitySpec): SuperMoveConfig?
	local copy = GameConfigs.Super.OverdriveCopy
	local kind = copy.Kinds[spec.Id]
	if kind == nil then
		return nil
	end
	local duration = (spec.DurationSeconds or 3) * copy.DurationMultiplier
	local damage = if kind == "Strikes"
		then copy.StrikeDuelDamage
		elseif kind == "SpinRush" then copy.SpinDuelDamage
		elseif kind == "Pounce" then copy.PounceDuelDamage
		elseif kind == "Shockwave" then copy.ShockwaveDuelDamage
		else nil
	return {
		Id = `Copy_{spec.Id}`,
		DisplayName = `Copy: {spec.DisplayName}`,
		ShortLabel = if kind == "Eclipse" then "ECLIPSE" else spec.ShortLabel or string.upper(spec.DisplayName),
		Kind = kind,
		-- Eclipse must not be up most of the time: at least 2.5x its own length.
		CooldownSeconds = if kind == "Eclipse"
			then math.max(copy.EclipseSeconds * 2.5, spec.CooldownSeconds * copy.CooldownMultiplier)
			else math.max(4, spec.CooldownSeconds * copy.CooldownMultiplier),
		Color = copy.Color,
		Range = if kind == "Eclipse" then nil else spec.Range,
		DurationSeconds = if kind == "Eclipse" then copy.EclipseSeconds else duration,
		SpeedMultiplier = spec.SpeedMultiplier,
		DuelDamage = damage,
		Strikes = if kind == "Strikes" then 1 else nil,
		IntervalSeconds = if kind == "Strikes" then 0.1 else nil,
		Visual = if kind == "Strikes" then "Crimson" else nil,
		SlowMultiplier = if kind == "Shockwave" then spec.SpeedMultiplier else nil,
		HoldSeconds = if kind == "Snare" then copy.SnareStunSeconds else nil,
	}
end

-- The move on `slot` for a Super of `heroId`, or nil for the standard move
-- (Chaos Burst on [Q], Chaos Overdrive on [C]).
function SuperMoves.Get(heroId: string, slot: Slot, killerId: string?, mimicForm: string?): SuperMoveConfig?
	if heroId == GameConfigs.Super.OverdriveCopy.HeroId then
		local kit = if killerId ~= nil then GameConfigs.KillerAbilities[killerId] else nil
		if kit == nil then
			return nil
		end
		if slot == "Q" then
			local primary = if mimicForm == "TrueForm" and kit.AlternatePrimary ~= nil then kit.AlternatePrimary else kit.Primary
			return copyOf(primary)
		end
		return copyOf(kit.Secondary)
	end
	if slot == "C" then
		return GameConfigs.Super.Signatures[heroId]
	end
	return nil
end

-- Same answer from player attributes (client HUD / input): HeroId of the Super, and the
-- KillerId / MimicForm of whoever has MatchRole "Killer".
function SuperMoves.ForPlayer(player: Player, slot: Slot): SuperMoveConfig?
	local heroId = player:GetAttribute("HeroId")
	if type(heroId) ~= "string" then
		return nil
	end
	local killerId: string? = nil
	local mimicForm: string? = nil
	for _, other in Players:GetPlayers() do
		if other:GetAttribute("MatchRole") == "Killer" then
			local id = other:GetAttribute("KillerId")
			local form = other:GetAttribute("MimicForm")
			killerId = if type(id) == "string" then id else nil
			mimicForm = if type(form) == "string" then form else nil
			break
		end
	end
	return SuperMoves.Get(heroId, slot, killerId, mimicForm)
end

return SuperMoves
