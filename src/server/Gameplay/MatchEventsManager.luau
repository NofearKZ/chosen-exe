--!strict
--[[
	MatchEventsManager (server, one instance per match)

	Rolls one dynamic event (BloodFog / ChaosOverload / SignalJam) and its trigger time.
	  Casual: triggers suddenly, with no warning.
	  Ranked: the event name and exact time (e.g. 02:30) are announced up front
	          (draft screen / match start) through MatchEventAnnounced.

	While an event is active its modifiers are published as Workspace attributes
	(ActiveMatchEvent = id, MatchEvent_<Modifier> = value) for clients and other systems,
	and GetModifier() serves server systems (AltarSystem reads ChaosOverload multipliers).
	BloodFog also changes Lighting fog and restores it afterwards.

	Usage (GameManager):
		local events = MatchEventsManager.new(mode, getRecipients)
		events:Announce()            -- Ranked only; no-op in Casual
		timer.Tick:Connect(function(elapsed) events:Update(elapsed) end)
		events:Destroy()
]]

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)

type MatchMode = GameConfigs.MatchMode
type MatchEventId = GameConfigs.MatchEventId

export type Announcement = {
	EventId: MatchEventId,
	DisplayName: string,
	TriggerAtSeconds: number,
}

type SavedLighting = {
	FogStart: number,
	FogEnd: number,
	FogColor: Color3,
	AtmosphereDensity: number?,
	AtmosphereColor: Color3?,
}

local EventsConfig = GameConfigs.MatchEvents
local EVENT_IDS: { MatchEventId } = { "BloodFog", "ChaosOverload", "SignalJam" }

local MatchEventsManager = {}
MatchEventsManager.__index = MatchEventsManager

type EventsFields = {
	Mode: MatchMode,
	EventId: MatchEventId,
	TriggerAtSeconds: number,
	EventStarted: Signal.Signal<MatchEventId>,
	EventEnded: Signal.Signal<MatchEventId>,
	_getRecipients: () -> { Player },
	_active: MatchEventId?,
	_triggered: boolean,
	_endsAtSeconds: number,
	_savedLighting: SavedLighting?,
	_destroyed: boolean,
}

export type MatchEventsManager = typeof(setmetatable({} :: EventsFields, MatchEventsManager))

local function rollEvent(random: Random): MatchEventId
	local total = 0
	for _, id in EVENT_IDS do
		total += EventsConfig.Definitions[id].Weight
	end
	local roll = random:NextNumber() * total
	for _, id in EVENT_IDS do
		roll -= EventsConfig.Definitions[id].Weight
		if roll < 0 then
			return id
		end
	end
	return EVENT_IDS[#EVENT_IDS]
end

function MatchEventsManager.new(mode: MatchMode, getRecipients: () -> { Player }): MatchEventsManager
	local random = Random.new()
	local latest = math.min(EventsConfig.TriggerWindowMax, GameConfigs.Match.TimeLimitSeconds - 60)
	local earliest = math.min(EventsConfig.TriggerWindowMin, latest)

	return setmetatable({
		Mode = mode,
		EventId = rollEvent(random),
		TriggerAtSeconds = random:NextInteger(earliest, latest),
		EventStarted = Signal.new(),
		EventEnded = Signal.new(),
		_getRecipients = getRecipients,
		_active = nil,
		_triggered = false,
		_endsAtSeconds = 0,
		_savedLighting = nil,
		_destroyed = false,
	} :: EventsFields, MatchEventsManager)
end

-- Ranked: what to show on the draft screen. Casual: nil (events are a surprise).
function MatchEventsManager.GetAnnouncement(self: MatchEventsManager): Announcement?
	if self.Mode ~= "Ranked" or not EventsConfig.AnnounceInRanked then
		return nil
	end
	return {
		EventId = self.EventId,
		DisplayName = EventsConfig.Definitions[self.EventId].DisplayName,
		TriggerAtSeconds = self.TriggerAtSeconds,
	}
end

function MatchEventsManager.Announce(self: MatchEventsManager)
	local announcement = self:GetAnnouncement()
	if announcement == nil then
		return
	end
	for _, player in self._getRecipients() do
		if player.Parent ~= nil then
			Remotes.Events.MatchEventAnnounced:FireClient(player, announcement.EventId, announcement.TriggerAtSeconds)
		end
	end
end

function MatchEventsManager.GetActiveEvent(self: MatchEventsManager): MatchEventId?
	return self._active
end

-- Current value of an active event modifier, or `default` when no event uses it.
function MatchEventsManager.GetModifier(self: MatchEventsManager, name: string, default: number): number
	local active = self._active
	if active == nil then
		return default
	end
	local value = EventsConfig.Definitions[active].Modifiers[name]
	return if value ~= nil then value else default
end

function MatchEventsManager._applyLighting(self: MatchEventsManager, fogEnd: number)
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	self._savedLighting = {
		FogStart = Lighting.FogStart,
		FogEnd = Lighting.FogEnd,
		FogColor = Lighting.FogColor,
		AtmosphereDensity = if atmosphere then atmosphere.Density else nil,
		AtmosphereColor = if atmosphere then atmosphere.Color else nil,
	}
	local fogColor = Color3.fromRGB(120, 10, 20)
	Lighting.FogStart = 0
	Lighting.FogEnd = fogEnd
	Lighting.FogColor = fogColor
	-- With an Atmosphere object, Lighting fog is ignored: thicken the atmosphere instead.
	if atmosphere ~= nil then
		atmosphere.Density = 0.75
		atmosphere.Color = fogColor
	end
end

function MatchEventsManager._restoreLighting(self: MatchEventsManager)
	local saved = self._savedLighting
	if saved == nil then
		return
	end
	Lighting.FogStart = saved.FogStart
	Lighting.FogEnd = saved.FogEnd
	Lighting.FogColor = saved.FogColor
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere ~= nil then
		if saved.AtmosphereDensity ~= nil then
			atmosphere.Density = saved.AtmosphereDensity
		end
		if saved.AtmosphereColor ~= nil then
			atmosphere.Color = saved.AtmosphereColor
		end
	end
	self._savedLighting = nil
end

function MatchEventsManager._start(self: MatchEventsManager, elapsedSeconds: number)
	local id = self.EventId
	local definition = EventsConfig.Definitions[id]
	self._triggered = true
	self._active = id
	self._endsAtSeconds = elapsedSeconds + definition.Duration

	workspace:SetAttribute("ActiveMatchEvent", id)
	for name, value in definition.Modifiers do
		workspace:SetAttribute(`MatchEvent_{name}`, value)
	end
	if id == "BloodFog" then
		self:_applyLighting(definition.Modifiers.FogEndStuds or 45)
	end

	for _, player in self._getRecipients() do
		if player.Parent ~= nil then
			Remotes.Events.MatchEventTriggered:FireClient(player, id, definition.Duration)
		end
	end
	print(`[MatchEvents] {id} started at {math.floor(elapsedSeconds)}s for {definition.Duration}s`)
	self.EventStarted:Fire(id)
end

function MatchEventsManager._finish(self: MatchEventsManager)
	local id = self._active
	if id == nil then
		return
	end
	self._active = nil
	workspace:SetAttribute("ActiveMatchEvent", nil)
	for name in EventsConfig.Definitions[id].Modifiers do
		workspace:SetAttribute(`MatchEvent_{name}`, nil)
	end
	self:_restoreLighting()
	self.EventEnded:Fire(id)
end

-- Drive with the match clock (seconds since InProgress began).
function MatchEventsManager.Update(self: MatchEventsManager, elapsedSeconds: number)
	if self._destroyed then
		return
	end
	if not self._triggered and elapsedSeconds >= self.TriggerAtSeconds then
		self:_start(elapsedSeconds)
	elseif self._active ~= nil and elapsedSeconds >= self._endsAtSeconds then
		self:_finish()
	end
end

function MatchEventsManager.Destroy(self: MatchEventsManager)
	if self._destroyed then
		return
	end
	self:_finish()
	self._destroyed = true
	self.EventStarted:DisconnectAll()
	self.EventEnded:DisconnectAll()
end

return MatchEventsManager
