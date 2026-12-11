--!strict
--[[
	DraftManager (server, Ranked only, one instance per match)
	32-second Ranked Style-Ban Draft (NO TournamentPool — all 26 Styles & all 4 Killers participate!):

	  Ban (12 s):    Killer bans up to 2 Survivor Styles from the full Style catalog;
	                 Survivors vote to ban 1 Killer out of all 4 Killers.
	  Pick (15 s):   Survivors pick any of their OWNED non-banned Styles (with starter Styles
	                 always available as fallback if a player's owned styles were banned);
	                 Killer blind-picks any non-banned Killer.
	  Reveal (5 s):  Full lineup of Styles and Killer is revealed.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local PlayerDataManager = require(script.Parent.Parent.Core.PlayerDataManager)
local MatchEventsManager = require(script.Parent.MatchEventsManager)

type Announcement = MatchEventsManager.Announcement

export type Phase = "Ban" | "Pick" | "Reveal"

export type DraftResult = {
	SurvivorStyles: { [Player]: string },
	SurvivorHeroes: { [Player]: string },
	KillerId: string,
	BannedStyles: { string },
	BannedKiller: string?,
}

local DraftConfig = GameConfigs.Draft
local MAX_STYLE_BANS = (DraftConfig :: any).KillerBansStyles or 2

local RARITY_RANK: { [string]: number } = {
	Hyper = 6,
	Mythic = 5,
	Legendary = 4,
	Epic = 3,
	Rare = 2,
	Common = 1,
}

local ALL_STYLES: { string } = {}
for styleId in GameConfigs.Styles do
	table.insert(ALL_STYLES, styleId)
end
table.sort(ALL_STYLES, function(a, b)
	local sa = GameConfigs.Styles[a]
	local sb = GameConfigs.Styles[b]
	local ra = if sa then (RARITY_RANK[sa.Rarity] or 0) else 0
	local rb = if sb then (RARITY_RANK[sb.Rarity] or 0) else 0
	if ra ~= rb then
		return ra > rb
	end
	return a < b
end)

local ALL_KILLERS: { string } = {}
for killerId in GameConfigs.Killers do
	table.insert(ALL_KILLERS, killerId)
end
table.sort(ALL_KILLERS)

local FALLBACK_STYLES = { "TwinTail_Default", "Hammer_Default", "Rabbit_Default" }

local DraftManager = {}
DraftManager.__index = DraftManager

type DraftFields = {
	Killer: Player?,
	Survivors: { Player },
	Announcement: Announcement?,
	_ownedByPlayer: { [Player]: { string } },
	_phase: Phase,
	_phaseEndsAt: number,
	_killerBans: { string },
	_survivorVotes: { [Player]: string },
	_bannedKiller: string?,
	_picks: { [Player]: string }, -- survivor -> styleId
	_killerPick: string?,
	_random: Random,
	_connections: { RBXScriptConnection },
	_destroyed: boolean,
}

export type DraftManager = typeof(setmetatable({} :: DraftFields, DraftManager))

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

local function collectOwnedStyles(player: Player): { string }
	PlayerDataManager.WaitForProfile(player, 4)
	local profile = PlayerDataManager.GetProfile(player)
	local ownedSet: { [string]: boolean } = {}
	if profile ~= nil and type(profile.OwnedStyles) == "table" then
		for styleId, owned in profile.OwnedStyles do
			if owned == true and GameConfigs.Styles[styleId] ~= nil then
				ownedSet[styleId] = true
			end
		end
	end
	-- Always ensure at least 3 starter styles are available so 2 bans can NEVER lock a player out!
	for _, fallbackId in FALLBACK_STYLES do
		if GameConfigs.Styles[fallbackId] ~= nil then
			ownedSet[fallbackId] = true
		end
	end
	local list: { string } = {}
	for _, styleId in ALL_STYLES do
		if ownedSet[styleId] then
			table.insert(list, styleId)
		end
	end
	return list
end

function DraftManager.new(killer: Player?, survivors: { Player }, announcement: Announcement?): DraftManager
	local ownedMap: { [Player]: { string } } = {}
	for _, surv in survivors do
		ownedMap[surv] = collectOwnedStyles(surv)
	end
	return setmetatable({
		Killer = killer,
		Survivors = table.clone(survivors),
		Announcement = announcement,
		_ownedByPlayer = ownedMap,
		_phase = "Ban",
		_phaseEndsAt = 0,
		_killerBans = {},
		_survivorVotes = {},
		_bannedKiller = nil,
		_picks = {},
		_killerPick = nil,
		_random = Random.new(),
		_connections = {},
		_destroyed = false,
	} :: DraftFields, DraftManager)
end

function DraftManager._isSurvivor(self: DraftManager, player: Player): boolean
	return table.find(self.Survivors, player) ~= nil
end

function DraftManager._isStyleBanned(self: DraftManager, styleId: string): boolean
	return table.find(self._killerBans, styleId) ~= nil
end

function DraftManager._availableStylesFor(self: DraftManager, survivor: Player): { string }
	local owned = self._ownedByPlayer[survivor] or FALLBACK_STYLES
	local list: { string } = {}
	for _, styleId in owned do
		if not self:_isStyleBanned(styleId) then
			table.insert(list, styleId)
		end
	end
	if #list == 0 then
		for _, styleId in ALL_STYLES do
			if not self:_isStyleBanned(styleId) then
				table.insert(list, styleId)
			end
		end
	end
	return list
end

function DraftManager._availableKillers(self: DraftManager): { string }
	local list: { string } = {}
	for _, killerId in ALL_KILLERS do
		if killerId ~= self._bannedKiller then
			table.insert(list, killerId)
		end
	end
	return list
end

function DraftManager._resolveVote(self: DraftManager)
	local counts: { [string]: number } = {}
	local top = 0
	for _, killerId in self._survivorVotes do
		counts[killerId] = (counts[killerId] or 0) + 1
		top = math.max(top, counts[killerId])
	end
	if top == 0 then
		self._bannedKiller = nil
		return
	end
	local tied: { string } = {}
	for _, killerId in ALL_KILLERS do
		if counts[killerId] == top then
			table.insert(tied, killerId)
		end
	end
	self._bannedKiller = tied[self._random:NextInteger(1, #tied)]
	if #self:_availableKillers() == 0 then
		self._bannedKiller = nil
	end
end

function DraftManager._autoPick(self: DraftManager)
	for _, survivor in self.Survivors do
		if self._picks[survivor] == nil or self:_isStyleBanned(self._picks[survivor]) then
			local eq = PlayerDataManager.GetEquippedStyle(survivor)
			if eq ~= nil and GameConfigs.Styles[eq] ~= nil and not self:_isStyleBanned(eq) then
				self._picks[survivor] = eq
			else
				local options = self:_availableStylesFor(survivor)
				self._picks[survivor] = options[self._random:NextInteger(1, #options)] or "Speedster_Default"
			end
		end
	end
	if self._killerPick == nil or self._killerPick == self._bannedKiller then
		local options = self:_availableKillers()
		self._killerPick = options[self._random:NextInteger(1, #options)] or "OriginalX"
	end
end

function DraftManager._handleAction(self: DraftManager, player: Player, action: string, id: string)
	local isKiller = player == self.Killer
	local isSurvivor = self:_isSurvivor(player)
	if not isKiller and not isSurvivor then
		return
	end

	if self._phase == "Ban" and action == "Ban" then
		if isKiller and GameConfigs.Styles[id] ~= nil then
			local existingIdx = table.find(self._killerBans, id)
			if existingIdx ~= nil then
				table.remove(self._killerBans, existingIdx)
			else
				if #self._killerBans >= MAX_STYLE_BANS then
					table.remove(self._killerBans, 1)
				end
				table.insert(self._killerBans, id)
			end
		elseif isSurvivor and GameConfigs.Killers[id] ~= nil then
			self._survivorVotes[player] = id
		else
			return
		end
	elseif self._phase == "Pick" and action == "Pick" then
		if isKiller then
			if GameConfigs.Killers[id] == nil or id == self._bannedKiller then
				return
			end
			self._killerPick = id
		else
			local owned = self._ownedByPlayer[player] or FALLBACK_STYLES
			if table.find(owned, id) == nil or self:_isStyleBanned(id) then
				return
			end
			self._picks[player] = id
		end
	else
		return
	end
	self:_broadcast()
end

function DraftManager._payloadFor(self: DraftManager, player: Player): { [string]: any }
	local isKiller = player == self.Killer
	local reveal = self._phase == "Reveal"
	local banLocked = self._phase ~= "Ban"

	local picks: { [string]: string } = {}
	for survivor, styleId in self._picks do
		picks[tostring(survivor.UserId)] = styleId
	end

	-- Killer sees ALL 26 styles to ban from; Survivors see ALL 26 styles during Ban (with Owned tagged)
	-- and can pick from their Owned non-banned styles during Pick!
	local ownedStyles = if isKiller then {} else (self._ownedByPlayer[player] or FALLBACK_STYLES)

	local payload: { [string]: any } = {
		Phase = self._phase,
		EndsAt = self._phaseEndsAt,
		Role = if isKiller then "Killer" else "Survivor",
		MaxStyleBans = MAX_STYLE_BANS,
		Pool = { Styles = ALL_STYLES, OwnedStyles = ownedStyles, Killers = ALL_KILLERS },
		SurvivorPicks = picks,
		KillerUserId = if self.Killer then self.Killer.UserId else 0,
		BannedStyles = if isKiller or banLocked then table.clone(self._killerBans) else {},
		BannedKiller = if banLocked then self._bannedKiller else nil,
		KillerPick = if isKiller or reveal then self._killerPick else nil,
		Event = self.Announcement,
	}

	if not isKiller then
		local votes: { [string]: number } = {}
		for _, killerId in self._survivorVotes do
			votes[killerId] = (votes[killerId] or 0) + 1
		end
		payload.MyVote = self._survivorVotes[player]
		payload.VoteCounts = votes
	end
	return payload
end

function DraftManager._broadcast(self: DraftManager)
	local recipients = table.clone(self.Survivors)
	if self.Killer ~= nil then
		table.insert(recipients, self.Killer)
	end
	for _, player in recipients do
		if player.Parent ~= nil then
			Remotes.Events.DraftStateChanged:FireClient(player, self:_payloadFor(player))
		end
	end
end

function DraftManager._runPhase(self: DraftManager, phase: Phase, durationSeconds: number)
	if self._destroyed then
		return
	end
	self._phase = phase
	self._phaseEndsAt = serverNow() + durationSeconds
	self:_broadcast()

	local deadline = os.clock() + durationSeconds
	while not self._destroyed and os.clock() < deadline do
		task.wait(0.25)
	end
end

function DraftManager.Run(self: DraftManager): DraftResult
	table.insert(
		self._connections,
		Remotes.Events.DraftAction.OnServerEvent:Connect(function(player: Player, action: unknown, id: unknown)
			if type(action) == "string" and type(id) == "string" and #id <= 64 then
				self:_handleAction(player, action, id)
			end
		end)
	)

	self:_runPhase("Ban", DraftConfig.BanSeconds)
	self:_resolveVote()
	self:_runPhase("Pick", DraftConfig.PickSeconds)
	self:_autoPick()
	self:_runPhase("Reveal", DraftConfig.RevealSeconds)

	local survivorStyles: { [Player]: string } = {}
	local survivorHeroes: { [Player]: string } = {}
	for _, survivor in self.Survivors do
		local sid = self._picks[survivor] or "Speedster_Default"
		local sDef = GameConfigs.Styles[sid]
		survivorStyles[survivor] = sid
		survivorHeroes[survivor] = if sDef then sDef.Hero else "Speedster"
	end

	return {
		SurvivorStyles = survivorStyles,
		SurvivorHeroes = survivorHeroes,
		KillerId = self._killerPick or "OriginalX",
		BannedStyles = table.clone(self._killerBans),
		BannedKiller = self._bannedKiller,
	}
end

function DraftManager.Destroy(self: DraftManager)
	if self._destroyed then
		return
	end
	self._destroyed = true
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
end

return DraftManager
