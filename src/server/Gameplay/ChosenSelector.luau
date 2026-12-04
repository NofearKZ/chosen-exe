--!strict
--[[
	ChosenSelector (server, one instance per match)

	Picks the hidden Chosen survivor by weighted random and reassigns the role
	3 seconds after the Chosen dies or disconnects.

	STRICT VISIBILITY RULE: the Chosen is sent ONLY to alive survivors through
	Remotes.Events.UpdateChosenUI:FireClient. Never write the Chosen into attributes,
	values, server-created BillboardGuis or any other replicated instance: everything
	replicated also reaches the Killer. Survivor clients build the marker locally.

	Weight: base 100. With the "Chosen Blessing" game pass or a boost the weight is
	multiplied by 2.5 in Casual and 1.4 in Ranked. Boosts are passed in by the server
	(not read from attributes, which would leak to the Killer who is likely Chosen).

	Usage (GameManager):
		local selector = ChosenSelector.new(mode, survivors, killer, boostedPlayers)
		selector.ChosenChanged:Connect(function(chosen, reason) end) -- server-only signal
		selector:Start() -- yields briefly to check game passes
		selector:HandleSurvivorDeath(player)
		selector:Destroy()
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)

type MatchMode = GameConfigs.MatchMode

export type ChangeReason = "Initial" | "Death" | "Disconnect" | "Reassigned"

local BLESSING_CHECK_TIMEOUT_SECONDS = 5

local ChosenSelector = {}
ChosenSelector.__index = ChosenSelector

type SelectorFields = {
	Mode: MatchMode,
	Killer: Player?,
	Survivors: { Player },
	-- Server-only. Fires (chosen, reason); chosen is nil while a reassignment is pending.
	ChosenChanged: Signal.Signal<Player?, ChangeReason>,
	_alive: { [Player]: boolean },
	_blessed: { [Player]: boolean },
	_chosen: Player?,
	_random: Random,
	_reassignToken: number,
	_started: boolean,
	_destroyed: boolean,
	_connections: { RBXScriptConnection },
}

export type ChosenSelector = typeof(setmetatable({} :: SelectorFields, ChosenSelector))

--------------------------------------------------------------------------------
-- Static helpers
--------------------------------------------------------------------------------

function ChosenSelector.GetWeight(mode: MatchMode, blessed: boolean): number
	local config = GameConfigs.Chosen
	if not blessed then
		return config.BaseWeight
	end
	return config.BaseWeight * (config.BlessingMultiplier[mode] or 1)
end

-- Weighted random pick. Returns nil when all weights are zero.
function ChosenSelector.PickWeighted<T>(items: { T }, weightOf: (T) -> number, random: Random): T?
	local total = 0
	for _, item in items do
		total += math.max(0, weightOf(item))
	end
	if total <= 0 then
		return nil
	end

	local roll = random:NextNumber() * total
	local last: T? = nil
	for _, item in items do
		local weight = math.max(0, weightOf(item))
		if weight > 0 then
			last = item
			if roll < weight then
				return item
			end
			roll -= weight
		end
	end
	return last -- floating point edge case
end

-- Yields (MarketplaceService). False on errors or when the pass id is not configured.
function ChosenSelector.OwnsBlessingPass(player: Player): boolean
	local passId = GameConfigs.GamePasses.ChosenBlessing
	if passId == 0 then
		return false
	end
	local ok, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
	end)
	return ok and owns == true
end

--------------------------------------------------------------------------------
-- Construction
--------------------------------------------------------------------------------

function ChosenSelector.new(
	mode: MatchMode,
	survivors: { Player },
	killer: Player?,
	boostedPlayers: { [Player]: boolean }?
): ChosenSelector
	local alive: { [Player]: boolean } = {}
	local blessed: { [Player]: boolean } = {}
	for _, survivor in survivors do
		assert(survivor ~= killer, "ChosenSelector: the Killer cannot be a survivor")
		alive[survivor] = true
		blessed[survivor] = boostedPlayers ~= nil and boostedPlayers[survivor] == true
	end

	local self = setmetatable({
		Mode = mode,
		Killer = killer,
		Survivors = table.clone(survivors),
		ChosenChanged = Signal.new(),
		_alive = alive,
		_blessed = blessed,
		_chosen = nil,
		_random = Random.new(),
		_reassignToken = 0,
		_started = false,
		_destroyed = false,
		_connections = {},
	} :: SelectorFields, ChosenSelector)

	table.insert(
		self._connections,
		Players.PlayerRemoving:Connect(function(player: Player)
			self:_onSurvivorGone(player, "Disconnect")
		end)
	)

	return self
end

--------------------------------------------------------------------------------
-- Internals
--------------------------------------------------------------------------------

-- Sends the current Chosen to every alive survivor. The Killer is never a recipient.
function ChosenSelector._broadcast(self: ChosenSelector)
	local chosen = self._chosen
	local chosenUserId = if chosen then chosen.UserId else nil
	for _, survivor in self.Survivors do
		if self._alive[survivor] and survivor ~= self.Killer and survivor.Parent ~= nil then
			Remotes.Events.UpdateChosenUI:FireClient(survivor, chosenUserId)
		end
	end
end

function ChosenSelector._pick(self: ChosenSelector): Player?
	local candidates: { Player } = {}
	for _, survivor in self.Survivors do
		if self._alive[survivor] and survivor.Parent ~= nil then
			table.insert(candidates, survivor)
		end
	end
	return ChosenSelector.PickWeighted(candidates, function(player: Player): number
		return ChosenSelector.GetWeight(self.Mode, self._blessed[player] == true)
	end, self._random)
end

function ChosenSelector._assign(self: ChosenSelector, chosen: Player?, reason: ChangeReason)
	self._chosen = chosen
	self:_broadcast()
	self.ChosenChanged:Fire(chosen, reason)
end

function ChosenSelector._scheduleReassign(self: ChosenSelector)
	self._reassignToken += 1
	local token = self._reassignToken
	task.delay(GameConfigs.Chosen.ReassignDelaySeconds, function()
		if self._destroyed or self._reassignToken ~= token or self._chosen ~= nil then
			return
		end
		local nextChosen = self:_pick()
		if nextChosen ~= nil then
			self:_assign(nextChosen, "Reassigned")
		end
	end)
end

function ChosenSelector._onSurvivorGone(self: ChosenSelector, player: Player, reason: ChangeReason)
	if self._destroyed or not self._alive[player] then
		return
	end
	self._alive[player] = false

	-- Dead survivors stop seeing the marker.
	if player.Parent ~= nil then
		Remotes.Events.UpdateChosenUI:FireClient(player, nil)
	end

	if self._chosen == player then
		self._chosen = nil
		self:_broadcast() -- marker disappears for everyone until the reassignment
		self.ChosenChanged:Fire(nil, reason)
		self:_scheduleReassign()
	end
end

--------------------------------------------------------------------------------
-- Public API
--------------------------------------------------------------------------------

-- Checks game passes (yields up to 5 s), then picks the first Chosen.
function ChosenSelector.Start(self: ChosenSelector): Player?
	assert(not self._started, "ChosenSelector: Start() called twice")
	self._started = true

	local pending = 0
	for _, survivor in self.Survivors do
		if not self._blessed[survivor] then
			pending += 1
			task.spawn(function()
				if ChosenSelector.OwnsBlessingPass(survivor) then
					self._blessed[survivor] = true
				end
				pending -= 1
			end)
		end
	end
	local deadline = os.clock() + BLESSING_CHECK_TIMEOUT_SECONDS
	while pending > 0 and os.clock() < deadline do
		task.wait()
	end

	if self._destroyed then
		return nil
	end
	self:_assign(self:_pick(), "Initial")
	return self._chosen
end

function ChosenSelector.GetChosen(self: ChosenSelector): Player?
	return self._chosen
end

function ChosenSelector.IsAlive(self: ChosenSelector, player: Player): boolean
	return self._alive[player] == true
end

-- Call when a survivor is eliminated (not merely injured or downed).
function ChosenSelector.HandleSurvivorDeath(self: ChosenSelector, player: Player)
	self:_onSurvivorGone(player, "Death")
end

-- Re-sends the current state to one survivor (e.g. after their HUD loaded). Ignored for anyone else.
function ChosenSelector.ResendTo(self: ChosenSelector, player: Player)
	if self._destroyed or not self._alive[player] or player == self.Killer then
		return
	end
	local chosen = self._chosen
	Remotes.Events.UpdateChosenUI:FireClient(player, if chosen then chosen.UserId else nil)
end

function ChosenSelector.Destroy(self: ChosenSelector)
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._reassignToken += 1
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)

	-- Clear markers on survivor clients.
	for _, survivor in self.Survivors do
		if self._alive[survivor] and survivor.Parent ~= nil then
			Remotes.Events.UpdateChosenUI:FireClient(survivor, nil)
		end
	end
	self._chosen = nil
	self.ChosenChanged:DisconnectAll()
end

return ChosenSelector
