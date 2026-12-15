--!strict
--[[
	AltarSystem (server, one instance per match)

	Workspace.Altars holds 7 altars (Models with a PrimaryPart, or single BaseParts).
	Restoring 7 of them (GameConfigs.Match.EmeraldsRequired) starts the final phase.

	Charging: survivors hold the interaction (AltarInteract) within range.
	  - Solo rate ChargePercentPerSecond; Scanner charges faster solo.
	  - Co-op penalty: every extra survivor adds only CoopEfficiency of the base rate.
	Skill-checks (QTE): while charging, each second rolls the AltarQTEChance attribute
	  (HandicapManager) x event multiplier. Timing is checked on the server clock:
	  the client reports the needle position it saw, and the server only accepts values
	  inside the window that its own clock and the player's ping allow.
	    Great: +4%   Good: no change   Fail / timeout: -10% and a LoudNoise to the Killer.
	Killer kick (AltarKick): -15% and the altar is blocked for 10 s.

	Altar instances carry replicated attributes for the HUD:
		AltarId, Progress (0-100), Completed, BlockedUntil (server time)
]]

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)

type SurvivorClass = GameConfigs.SurvivorClass
type QTEResult = GameConfigs.QTEResult

local AltarConfig = GameConfigs.Altars
local MAX_COMPENSATED_RTT = 0.4
local LATENCY_SLACK_SECONDS = 0.05
local ATTRIBUTES = { "AltarId", "Progress", "Completed", "BlockedUntil" }

export type AltarContext = {
	Survivors: { Player },
	Killer: Player?,
	GetClass: (Player) -> SurvivorClass,
	CanCharge: (Player) -> boolean, -- e.g. Healthy or Injured
	GetModifier: (name: string, default: number) -> number, -- active match event modifiers
}

type Altar = {
	Id: string,
	Instance: Instance,
	VisualPart: BasePart?,
	OriginalColor: Color3?,
	OriginalMaterial: Enum.Material?,
	Position: Vector3,
	Progress: number,
	Completed: boolean,
	BlockedUntil: number, -- os.clock()
	LastProgressAt: number,
	PublishedProgress: number,
}

type PendingQTE = {
	Id: string,
	Player: Player,
	AltarId: string,
	SentAt: number,
	WarningSeconds: number,
	NeedleSeconds: number,
	ZoneStart: number,
	ZoneSize: number,
	GreatSize: number,
}

local AltarSystem = {}
AltarSystem.__index = AltarSystem

type AltarFields = {
	-- (player, percent) progress credited to a charger
	ProgressAdded: Signal.Signal<Player, number>,
	-- (player, result)
	QTEResolved: Signal.Signal<Player, QTEResult>,
	-- (altarId, restoredCount)
	AltarCompleted: Signal.Signal<string, number>,
	-- (killer, altarId, percentRemoved)
	AltarKicked: Signal.Signal<Player, string, number>,
	_context: AltarContext,
	_altars: { [string]: Altar },
	_order: { string },
	_chargers: { [Player]: string }, -- player -> altar id
	_pendingQTE: { [Player]: PendingQTE },
	_qteCooldownUntil: { [Player]: number },
	_kickCooldownUntil: number,
	_restored: number,
	_random: Random,
	_connections: { RBXScriptConnection },
	_running: boolean,
	_destroyed: boolean,
}

export type AltarSystem = typeof(setmetatable({} :: AltarFields, AltarSystem))

local function getRootPosition(player: Player): Vector3?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root ~= nil and root:IsA("BasePart") then root.Position else nil
end

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

local function discoverAltars(): ({ [string]: Altar }, { string })
	local altars: { [string]: Altar } = {}
	local order: { string } = {}
	local folder = workspace:FindFirstChild(GameConfigs.World.Altars)
	if folder == nil then
		warn(`[AltarSystem] Workspace.{GameConfigs.World.Altars} is missing (see SETUP_STUDIO.md)`)
		return altars, order
	end

	for _, child in folder:GetChildren() do
		local position: Vector3? = nil
		local visual: BasePart? = nil
		if child:IsA("Model") then
			position = child:GetPivot().Position
			visual = child.PrimaryPart
		elseif child:IsA("BasePart") then
			position = child.Position
			visual = child
		end
		if position ~= nil then
			local radius = Vector2.new(position.X, position.Z).Magnitude
			if radius > GameConfigs.Match.ArenaPlayableRadius then
				warn(`[AltarSystem] {child.Name} is at r={math.floor(radius)}, outside the playable radius {GameConfigs.Match.ArenaPlayableRadius}`)
			end
			local id = child.Name
			if altars[id] ~= nil then
				id = `{child.Name}_{#order + 1}`
			end
			altars[id] = {
				Id = id,
				Instance = child,
				VisualPart = visual,
				OriginalColor = if visual then visual.Color else nil,
				OriginalMaterial = if visual then visual.Material else nil,
				Position = position,
				Progress = 0,
				Completed = false,
				BlockedUntil = 0,
				LastProgressAt = -math.huge,
				PublishedProgress = -1,
			}
			table.insert(order, id)
		end
	end

	local count = #order
	if count < GameConfigs.Match.EmeraldsRequired then
		warn(`[AltarSystem] only {count} altar(s); {GameConfigs.Match.EmeraldsRequired} are needed to reach the final phase`)
	elseif count < GameConfigs.Match.AltarCountMin or count > GameConfigs.Match.AltarCountMax then
		warn(`[AltarSystem] {count} altars; the GDD expects {GameConfigs.Match.AltarCountMin}-{GameConfigs.Match.AltarCountMax}`)
	end
	return altars, order
end

function AltarSystem.new(context: AltarContext): AltarSystem
	local altars, order = discoverAltars()
	local self = setmetatable({
		ProgressAdded = Signal.new(),
		QTEResolved = Signal.new(),
		AltarCompleted = Signal.new(),
		AltarKicked = Signal.new(),
		_context = context,
		_altars = altars,
		_order = order,
		_chargers = {},
		_pendingQTE = {},
		_qteCooldownUntil = {},
		_kickCooldownUntil = 0,
		_restored = 0,
		_random = Random.new(),
		_connections = {},
		_running = false,
		_destroyed = false,
	} :: AltarFields, AltarSystem)

	workspace:SetAttribute("EmeraldsClaimed", false)
	for _, altar in altars do
		altar.Instance:SetAttribute("AltarId", altar.Id)
		altar.Instance:SetAttribute("Completed", false)
		altar.Instance:SetAttribute("BlockedUntil", 0)
		self:_publish(altar, true)
	end
	return self
end

--------------------------------------------------------------------------------
-- Internals
--------------------------------------------------------------------------------

function AltarSystem._publish(self: AltarSystem, altar: Altar, force: boolean)
	local rounded = math.floor(altar.Progress * 10) / 10
	if force or rounded ~= altar.PublishedProgress then
		altar.PublishedProgress = rounded
		altar.Instance:SetAttribute("Progress", rounded)
	end
end

function AltarSystem._isSurvivor(self: AltarSystem, player: Player): boolean
	return table.find(self._context.Survivors, player) ~= nil
end

function AltarSystem._sendNoiseToKiller(self: AltarSystem, position: Vector3)
	local killer = self._context.Killer
	if killer ~= nil and killer.Parent ~= nil then
		Remotes.Events.LoudNoise:FireClient(killer, position, "AltarFail")
	end
end

function AltarSystem._changeProgress(self: AltarSystem, altar: Altar, delta: number)
	if altar.Completed then
		return
	end
	altar.Progress = math.clamp(altar.Progress + delta, 0, 100)
	if delta > 0 then
		altar.LastProgressAt = os.clock()
	end
	if altar.Progress >= 100 then
		self:_complete(altar)
	else
		self:_publish(altar, false)
	end
end

function AltarSystem._complete(self: AltarSystem, altar: Altar)
	altar.Completed = true
	altar.Progress = 100
	self._restored += 1
	altar.Instance:SetAttribute("Completed", true)
	self:_publish(altar, true)

	local visual = altar.VisualPart
	if visual ~= nil then
		local emColorAttr = altar.Instance:GetAttribute("EmeraldColor")
		visual.Color = if typeof(emColorAttr) == "Color3" then emColorAttr else Color3.fromRGB(40, 255, 120)
		visual.Material = Enum.Material.Glass
		visual.Transparency = 0.08
		visual.Reflectance = 0.3
	end

	for player, altarId in table.clone(self._chargers) do
		if altarId == altar.Id then
			self._chargers[player] = nil
		end
	end
	for player, qte in table.clone(self._pendingQTE) do
		if qte.AltarId == altar.Id then
			self._pendingQTE[player] = nil
		end
	end

	Remotes.Events.AltarProgress:FireAllClients(altar.Id, 100, self._restored)
	self.AltarCompleted:Fire(altar.Id, self._restored)
end

function AltarSystem._sendQTE(self: AltarSystem, player: Player, altar: Altar)
	local zoneMultiplier = self._context.GetModifier("QTESuccessZoneMultiplier", 1)
	local qte: PendingQTE = {
		Id = HttpService:GenerateGUID(false),
		Player = player,
		AltarId = altar.Id,
		SentAt = os.clock(),
		WarningSeconds = AltarConfig.QTEWarningSeconds,
		NeedleSeconds = AltarConfig.QTENeedleSeconds,
		ZoneStart = self._random:NextNumber(AltarConfig.QTEZoneStartMin, AltarConfig.QTEZoneStartMax),
		ZoneSize = AltarConfig.QTEZoneSize * zoneMultiplier,
		GreatSize = AltarConfig.QTEGreatSize * zoneMultiplier,
	}
	self._pendingQTE[player] = qte

	Remotes.Events.QTEPrompt:FireClient(player, {
		Id = qte.Id,
		AltarId = altar.Id,
		WarningSeconds = qte.WarningSeconds,
		NeedleSeconds = qte.NeedleSeconds,
		ZoneStart = qte.ZoneStart,
		ZoneSize = qte.ZoneSize,
		GreatSize = qte.GreatSize,
	})

	-- No answer in time = Fail.
	local timeout = qte.WarningSeconds + qte.NeedleSeconds + MAX_COMPENSATED_RTT + 0.25
	task.delay(timeout, function()
		if self._pendingQTE[player] == qte then
			self:_resolveQTE(qte, "Fail")
		end
	end)
end

function AltarSystem._resolveQTE(self: AltarSystem, qte: PendingQTE, result: QTEResult)
	if self._pendingQTE[qte.Player] ~= qte then
		return
	end
	self._pendingQTE[qte.Player] = nil
	self._qteCooldownUntil[qte.Player] = os.clock() + AltarConfig.QTECooldownSeconds

	local altar = self._altars[qte.AltarId]
	if altar ~= nil and not altar.Completed then
		if result == "Great" then
			self:_changeProgress(altar, AltarConfig.QTEGreatBonusPercent)
			self.ProgressAdded:Fire(qte.Player, AltarConfig.QTEGreatBonusPercent)
		elseif result == "Fail" then
			self:_changeProgress(altar, -AltarConfig.QTEFailPenaltyPercent)
			self:_sendNoiseToKiller(altar.Position)
		end
		Remotes.Events.AltarProgress:FireAllClients(altar.Id, altar.Progress, self._restored)
	end

	if qte.Player.Parent ~= nil then
		Remotes.Events.QTEOutcome:FireClient(qte.Player, qte.Id, result)
	end
	self.QTEResolved:Fire(qte.Player, result)
end

-- Server-side timing check of a client's QTE answer.
function AltarSystem._judgeQTE(self: AltarSystem, qte: PendingQTE, claimedPosition: number): QTEResult
	local elapsed = os.clock() - qte.SentAt
	local rtt = math.clamp(qte.Player:GetNetworkPing() * 2, 0, MAX_COMPENSATED_RTT) + LATENCY_SLACK_SECONDS
	-- Needle position the server can vouch for: no latency (latest) .. full latency (earliest).
	local latest = (elapsed - qte.WarningSeconds) / qte.NeedleSeconds
	local earliest = (elapsed - rtt - qte.WarningSeconds) / qte.NeedleSeconds
	local position = math.clamp(claimedPosition, earliest, latest)

	local tolerance = AltarConfig.QTETolerance
	local zoneEnd = qte.ZoneStart + qte.ZoneSize
	local greatEnd = qte.ZoneStart + qte.GreatSize
	if position < 0 or position > 1 then
		return "Fail"
	end
	if position >= qte.ZoneStart - tolerance * 0.5 and position <= greatEnd + tolerance * 0.5 then
		return "Great"
	end
	if position >= qte.ZoneStart - tolerance and position <= zoneEnd + tolerance then
		return "Good"
	end
	return "Fail"
end

function AltarSystem._tick(self: AltarSystem, dt: number)
	local context = self._context
	local now = os.clock()
	local qteChance = (workspace:GetAttribute("AltarQTEChance") :: number?) or 0.1
	qteChance *= context.GetModifier("AltarQTEChanceMultiplier", 1)
	local eventChargeMultiplier = context.GetModifier("AltarChargeMultiplier", 1)

	-- Group valid chargers by altar.
	local byAltar: { [string]: { Player } } = {}
	for player, altarId in table.clone(self._chargers) do
		local altar = self._altars[altarId]
		local position = getRootPosition(player)
		local valid = altar ~= nil
			and not altar.Completed
			and player.Parent ~= nil
			and context.CanCharge(player)
			and position ~= nil
			and (position - altar.Position).Magnitude <= AltarConfig.InteractRange
		if not valid then
			self._chargers[player] = nil
		else
			local list = byAltar[altarId]
			if list == nil then
				list = {}
				byAltar[altarId] = list
			end
			table.insert(list, player)
		end
	end

	for altarId, chargers in byAltar do
		local altar = self._altars[altarId]
		if altar ~= nil and now >= altar.BlockedUntil then
			local count = #chargers
			local rate = AltarConfig.ChargePercentPerSecond * (1 + (count - 1) * AltarConfig.CoopEfficiency)
			if count == 1 and context.GetClass(chargers[1]) == "Scanner" then
				rate *= AltarConfig.ScannerSoloMultiplier
			end
			rate *= eventChargeMultiplier
			local delta = rate * dt
			self:_changeProgress(altar, delta)
			for _, player in chargers do
				self.ProgressAdded:Fire(player, delta / count)
			end

			if not altar.Completed then
				for _, player in chargers do
					if
						self._pendingQTE[player] == nil
						and now >= (self._qteCooldownUntil[player] or 0)
						and self._random:NextNumber() < qteChance * dt
					then
						self:_sendQTE(player, altar)
					end
				end
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Public API
--------------------------------------------------------------------------------

function AltarSystem.Start(self: AltarSystem)
	if self._running or self._destroyed then
		return
	end
	self._running = true

	table.insert(
		self._connections,
		Remotes.Events.AltarInteract.OnServerEvent:Connect(function(player: Player, altarId: unknown, holding: unknown)
			if not self:_isSurvivor(player) or type(altarId) ~= "string" or #altarId > 64 or type(holding) ~= "boolean" then
				return
			end
			if holding and self._altars[altarId] ~= nil then
				self._chargers[player] = altarId
			elseif self._chargers[player] == altarId or not holding then
				self._chargers[player] = nil
			end
		end)
	)

	table.insert(
		self._connections,
		Remotes.Events.QTEResult.OnServerEvent:Connect(function(player: Player, qteId: unknown, position: unknown)
			local qte = self._pendingQTE[player]
			if qte == nil or qteId ~= qte.Id or type(position) ~= "number" or position ~= position then
				return
			end
			self:_resolveQTE(qte, self:_judgeQTE(qte, position))
		end)
	)

	table.insert(
		self._connections,
		Remotes.Events.AltarKick.OnServerEvent:Connect(function(player: Player, altarId: unknown)
			if type(altarId) == "string" and #altarId <= 64 then
				self:Kick(player, altarId)
			end
		end)
	)

	task.spawn(function()
		local last = os.clock()
		while self._running do
			task.wait(AltarConfig.TickSeconds)
			local now = os.clock()
			self:_tick(now - last)
			last = now
		end
	end)
end

-- Killer kick: -15% and blocked for 10 s. Returns true if it landed.
function AltarSystem.Kick(self: AltarSystem, killer: Player, altarId: string): boolean
	if killer ~= self._context.Killer or self._destroyed then
		return false
	end
	local now = os.clock()
	local stunnedUntil = killer:GetAttribute("StunnedUntil")
	if now < self._kickCooldownUntil or (type(stunnedUntil) == "number" and serverNow() < stunnedUntil) then
		return false
	end
	local altar = self._altars[altarId]
	local position = getRootPosition(killer)
	if altar == nil or altar.Completed or now < altar.BlockedUntil or position == nil then
		return false
	end
	if (position - altar.Position).Magnitude > AltarConfig.KickRange then
		return false
	end

	self._kickCooldownUntil = now + AltarConfig.KickCooldownSeconds
	local removed = math.min(altar.Progress, AltarConfig.KickPenaltyPercent)
	self:_changeProgress(altar, -AltarConfig.KickPenaltyPercent)
	altar.BlockedUntil = now + AltarConfig.KickBlockSeconds
	altar.Instance:SetAttribute("BlockedUntil", serverNow() + AltarConfig.KickBlockSeconds)
	Remotes.Events.AltarProgress:FireAllClients(altar.Id, altar.Progress, self._restored)
	self.AltarKicked:Fire(killer, altar.Id, removed)
	return true
end

function AltarSystem.GetRestoredCount(self: AltarSystem): number
	return self._restored
end

-- World position of an altar (where its completion beam goes), or nil for an unknown id.
function AltarSystem.GetAltarPosition(self: AltarSystem, altarId: string): Vector3?
	local altar = self._altars[altarId]
	return if altar ~= nil then altar.Position else nil
end

function AltarSystem.GetAltarCount(self: AltarSystem): number
	return #self._order
end

-- Used by AncientX Void Shockwave to regress nearby uncompleted altars.
function AltarSystem.DamageNearbyAltars(self: AltarSystem, position: Vector3, radius: number, percent: number): number
	if not self._running or self._destroyed or percent <= 0 then
		return 0
	end
	local affected = 0
	for _, altar in self._altars do
		if not altar.Completed and altar.Progress > 0 and (altar.Position - position).Magnitude <= radius then
			self:_changeProgress(altar, -percent)
			Remotes.Events.AltarProgress:FireAllClients(altar.Id, altar.Progress, self._restored)
			affected += 1
		end
	end
	return affected
end

-- True if any altar gained progress within `windowSeconds`.
function AltarSystem.IsAnyAltarActive(self: AltarSystem, windowSeconds: number): boolean
	local now = os.clock()
	for _, altar in self._altars do
		if now - altar.LastProgressAt <= windowSeconds then
			return true
		end
	end
	return false
end

-- Stops charging (e.g. when the final phase starts). Attributes stay for the HUD.
function AltarSystem.Stop(self: AltarSystem)
	self._running = false
	table.clear(self._chargers)
	table.clear(self._pendingQTE)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
end

-- Restores the altars to their original look and clears attributes.
function AltarSystem.Destroy(self: AltarSystem)
	if self._destroyed then
		return
	end
	self:Stop()
	self._destroyed = true
	workspace:SetAttribute("EmeraldsClaimed", false)
	for _, altar in self._altars do
		local visual = altar.VisualPart
		if visual ~= nil then
			if altar.OriginalColor ~= nil then
				visual.Color = altar.OriginalColor
			end
			if altar.OriginalMaterial ~= nil then
				visual.Material = altar.OriginalMaterial
			end
			visual.Transparency = 0
			visual.Reflectance = 0.14
		end
		for _, name in ATTRIBUTES do
			altar.Instance:SetAttribute(name, nil)
		end
	end
	self.ProgressAdded:DisconnectAll()
	self.QTEResolved:DisconnectAll()
	self.AltarCompleted:DisconnectAll()
	self.AltarKicked:DisconnectAll()
end

return AltarSystem
