--!strict
--[[
	FlightRules: who may fly right now and with which numbers. The client (MovementController)
	predicts with these and the server referees (ShowdownCombat for the Super, FlightReferee
	for everyone else) check with the same ones. Everything is read from attributes the server
	sets, so a client cannot grant itself flight.

	  Super    the Chosen's Super form (IsSuper). Twin Tail and Rabbit Supers get the Aerial
	           numbers: a longer meter, a faster climb and faster horizontal flight.
	  Killer   a killer with passive flight (Movement.FlyingKillers: Cursed Plush).
	  Ability  a survivor inside a flight ability's window (FlightUntil / FlightWindow, set by
	           AbilityManager for Propeller Lift and Ear Glide). The meter is the window's time.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local Movement = GameConfigs.Movement

export type Kind = "Super" | "Killer" | "Ability"

export type Profile = {
	Kind: Kind,
	Key: string, -- changes when the player switches profile (the meter starts full)
	EnergySeconds: number, -- full meter; for Ability: the window's length
	ClimbSpeed: number,
	MaxAltitude: number,
	MaxWorldY: number, -- universal world-Y ceiling across the map
	AirSpeedMultiplier: number, -- horizontal speed while flying
	Refills: boolean, -- the meter refills on the ground (not for an ability window)
}

local FlightRules = {}

local SUPER: Profile = table.freeze({
	Kind = "Super" :: Kind,
	Key = "Super",
	EnergySeconds = Movement.SuperFlightEnergySeconds,
	ClimbSpeed = Movement.SuperFlightClimbSpeed,
	MaxAltitude = Movement.SuperFlightMaxAltitude,
	MaxWorldY = Movement.FlightMaxWorldY,
	AirSpeedMultiplier = 1,
	Refills = true,
})

local AERIAL_SUPER: Profile = table.freeze({
	Kind = "Super" :: Kind,
	Key = "AerialSuper",
	EnergySeconds = Movement.AerialSuperFlightEnergySeconds,
	ClimbSpeed = Movement.AerialSuperFlightClimbSpeed,
	MaxAltitude = Movement.SuperFlightMaxAltitude,
	MaxWorldY = Movement.FlightMaxWorldY,
	AirSpeedMultiplier = Movement.AerialSuperFlightAirSpeedMultiplier,
	Refills = true,
})

local KILLER: Profile = table.freeze({
	Kind = "Killer" :: Kind,
	Key = "Killer",
	EnergySeconds = Movement.KillerFlightEnergySeconds,
	ClimbSpeed = Movement.KillerFlightClimbSpeed,
	MaxAltitude = Movement.SuperFlightMaxAltitude,
	MaxWorldY = Movement.FlightMaxWorldY,
	AirSpeedMultiplier = 1,
	Refills = true,
})

local function stringAttribute(player: Player, name: string): string?
	local value = player:GetAttribute(name)
	return if type(value) == "string" then value else nil
end

local function numberAttribute(player: Player, name: string): number?
	local value = player:GetAttribute(name)
	return if type(value) == "number" then value else nil
end

-- True when this player's Super form uses the Aerial numbers.
function FlightRules.IsAerialHero(heroId: string?): boolean
	return heroId ~= nil and Movement.AerialSuperHeroes[heroId] == true
end

-- The flight profile for `player` at server time `now`, or nil when it may not fly.
function FlightRules.ForPlayer(player: Player, now: number): Profile?
	if player:GetAttribute("IsSuper") == true then
		return if FlightRules.IsAerialHero(stringAttribute(player, "HeroId")) then AERIAL_SUPER else SUPER
	end
	if player:GetAttribute("MatchRole") == "Killer" then
		local killerId = stringAttribute(player, "KillerId")
		if killerId ~= nil and Movement.FlyingKillers[killerId] == true then
			return KILLER
		end
		return nil
	end
	local untilAt = numberAttribute(player, "FlightUntil")
	if untilAt == nil or untilAt <= now then
		return nil
	end
	local window = math.max(numberAttribute(player, "FlightWindow") or 0, untilAt - now, 0.1)
	return {
		Kind = "Ability",
		Key = `Ability:{untilAt}`,
		EnergySeconds = window,
		ClimbSpeed = Movement.AbilityFlightClimbSpeed,
		MaxAltitude = Movement.SuperFlightMaxAltitude,
		MaxWorldY = Movement.FlightMaxWorldY,
		AirSpeedMultiplier = 1,
		Refills = false,
	}
end

return FlightRules
