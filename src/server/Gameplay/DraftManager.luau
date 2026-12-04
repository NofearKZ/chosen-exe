--!strict
--[[
	DraftManager (server, Ranked only, one instance per match)
	30-second draft over the fixed Tournament Pool (gacha styles are disabled in Ranked):

	  Ban (10 s):    the Killer bans 1 survivor hero; survivors vote to ban 1 killer
	                 (most votes wins, ties are random, no votes = no ban).
	  Pick (15 s):   survivors pick unique heroes (first come, no duplicates, not banned);
	                 the Killer picks blind (hidden from survivors until the reveal).
	  Reveal (5 s):  everything is shown. Players who did not pick get a random valid choice.

	Each player gets a tailored DraftStateChanged payload, so nothing hidden leaks:
	survivors never see the Killer's ban choice or pick before it is locked/revealed,
	and the Killer never sees the survivors' vote.

	Usage:
		local draft = DraftManager.new(killer, survivors, announcement)
		local result = draft:Run() -- yields ~30 s
		draft:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local MatchEventsManager = require(script.Parent.MatchEventsManager)

type Announcement = MatchEventsManager.Announcement

export type Phase = "Ban" | "Pick" | "Reveal"

export type DraftResult = {
	SurvivorHeroes: { [Player]: string },
	KillerId: string,
	BannedSurvivorHero: string?,
	BannedKiller: string?,
}

local DraftConfig = GameConfigs.Draft
local POOL = DraftConfig.TournamentPool

local DraftManager = {}
DraftManager.__index = DraftManager

type DraftFields = {
	Killer: Player?,
	Survivors: { Player },
	Announcement: Announcement?,
	_phase: Phase,
	_phaseEndsAt: number, -- server time
	_killerBan: string?,
	_survivorVotes: { [Player]: string },
	_bannedKiller: string?,
	_picks: { [Player]: string },
	_killerPick: string?,
	_random: Random,
	_connections: { RBXScriptConnection },
	_destroyed: boolean,
}

export type DraftManager = typeof(setmetatable({} :: DraftFields, DraftManager))

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

function DraftManager.new(killer: Player?, survivors: { Player }, announcement: Announcement?): DraftManager
	return setmetatable({
		Killer = killer,
		Survivors = table.clone(survivors),
		Announcement = announcement,
		_phase = "Ban",
		_phaseEndsAt = 0,
		_killerBan = nil,
		_survivorVotes = {},
		_bannedKiller = nil,
		_picks = {},
		_killerPick = nil,
		_random = Random.new(),
		_connections = {},
		_destroyed = false,
	} :: DraftFields, DraftManager)
end

--------------------------------------------------------------------------------
-- Rules
--------------------------------------------------------------------------------

function DraftManager._isSurvivor(self: DraftManager, player: Player): boolean
	return table.find(self.Survivors, player) ~= nil
end

function DraftManager._isHeroTaken(self: DraftManager, heroId: string, except: Player?): boolean
	for player, picked in self._picks do
		if picked == heroId and player ~= except then
			return true
		end
	end
	return false
end

function DraftManager._availableHeroes(self: DraftManager, except: Player?): { string }
	local list: { string } = {}
	for _, heroId in POOL.Survivors do
		if heroId ~= self._killerBan and not self:_isHeroTaken(heroId, except) then
			table.insert(list, heroId)
		end
	end
	return list
end

function DraftManager._availableKillers(self: DraftManager): { string }
	local list: { string } = {}
	for _, killerId in POOL.Killers do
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
	for _, killerId in POOL.Killers do
		if counts[killerId] == top then
			table.insert(tied, killerId)
		end
	end
	self._bannedKiller = tied[self._random:NextInteger(1, #tied)]
	-- Never ban the last selectable killer.
	if #self:_availableKillers() == 0 then
		self._bannedKiller = nil
	end
end

function DraftManager._autoPick(self: DraftManager)
	for _, survivor in self.Survivors do
		if self._picks[survivor] == nil then
			local options = self:_availableHeroes(survivor)
			if #options == 0 then
				-- More survivors than unique heroes: allow a duplicate rather than leaving them empty.
				options = table.clone(POOL.Survivors)
			end
			self._picks[survivor] = options[self._random:NextInteger(1, #options)]
		end
	end
	if self._killerPick == nil then
		local options = self:_availableKillers()
		self._killerPick = options[self._random:NextInteger(1, #options)]
	end
end

function DraftManager._handleAction(self: DraftManager, player: Player, action: string, id: string)
	local isKiller = player == self.Killer
	local isSurvivor = self:_isSurvivor(player)
	if not isKiller and not isSurvivor then
		return
	end

	if self._phase == "Ban" and action == "Ban" then
		if isKiller and table.find(POOL.Survivors, id) then
			self._killerBan = id
		elseif isSurvivor and table.find(POOL.Killers, id) then
			self._survivorVotes[player] = id
		else
			return
		end
	elseif self._phase == "Pick" and action == "Pick" then
		if isKiller then
			if not table.find(POOL.Killers, id) or id == self._bannedKiller then
				return
			end
			self._killerPick = id
		else
			if not table.find(POOL.Survivors, id) or id == self._killerBan or self:_isHeroTaken(id, player) then
				return
			end
			self._picks[player] = id
		end
	else
		return
	end
	self:_broadcast()
end

--------------------------------------------------------------------------------
-- Payloads (tailored per player)
--------------------------------------------------------------------------------

function DraftManager._payloadFor(self: DraftManager, player: Player): { [string]: any }
	local isKiller = player == self.Killer
	local reveal = self._phase == "Reveal"
	local banLocked = self._phase ~= "Ban"

	local picks: { [string]: string } = {}
	for survivor, heroId in self._picks do
		picks[tostring(survivor.UserId)] = heroId
	end

	local payload: { [string]: any } = {
		Phase = self._phase,
		EndsAt = self._phaseEndsAt,
		Role = if isKiller then "Killer" else "Survivor",
		Pool = { Survivors = POOL.Survivors, Killers = POOL.Killers },
		SurvivorPicks = picks,
		KillerUserId = if self.Killer then self.Killer.UserId else 0,
		-- The Killer's survivor ban: only the Killer sees it before the ban phase ends.
		BannedSurvivorHero = if isKiller or banLocked then self._killerBan else nil,
		BannedKiller = if banLocked then self._bannedKiller else nil,
		-- Blind Killer pick: hidden from survivors until the reveal.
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

--------------------------------------------------------------------------------
-- Flow
--------------------------------------------------------------------------------

function DraftManager._runPhase(self: DraftManager, phase: Phase, seconds: number)
	self._phase = phase
	self._phaseEndsAt = serverNow() + seconds
	self:_broadcast()
	local endsAt = os.clock() + seconds
	while os.clock() < endsAt and not self._destroyed do
		task.wait(0.25)
	end
end

-- Runs the whole draft (yields TotalSeconds) and returns the final picks.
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

	local heroes: { [Player]: string } = {}
	for survivor, heroId in self._picks do
		heroes[survivor] = heroId
	end
	return {
		SurvivorHeroes = heroes,
		KillerId = self._killerPick or POOL.Killers[1],
		BannedSurvivorHero = self._killerBan,
		BannedKiller = self._bannedKiller,
	}
end

function DraftManager.Destroy(self: DraftManager)
	self._destroyed = true
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
end

return DraftManager
