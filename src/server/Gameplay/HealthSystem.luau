--!strict
--[[
	HealthSystem (server, one instance per match)

	Healthy (rings > 0) --hit--> Injured: rings scattered, short speed boost
	Injured --ring pickup--> Healthy
	Injured --hit--> Downed (crawls)
	Downed --Killer hit--> Void Cocoon: stage 1 (35 s) -> stage 2 (35 s) -> Eliminated
	Cocoon --any teammate holds 3 s--> Injured. A survivor cocooned again resumes at the
	next stage; once past the last stage the next cocoon eliminates immediately.
	1 vs 1: when the cocooned survivor is the last one in play, they are eliminated at once.
	Escaped and Eliminated are final.

	Public state is mirrored into Player attributes (health is visible in-game anyway):
		HealthState, Rings, CocoonStage, CocoonEndsAt, SpeedBoostUntil (server time)

	Usage (GameManager):
		local health = HealthSystem.new(survivors, classes)
		health.Eliminated:Connect(function(player, reason) end)
		health:Start()
		health:ApplyHit(survivor, killer)
		health:Destroy()
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)

type HealthState = GameConfigs.HealthState
type SurvivorClass = GameConfigs.SurvivorClass

export type HitResult = "RingHit" | "Down" | "Cocoon"
export type EliminationReason = "Cocoon" | "Disconnect" | "Other"

local HealthConfig = GameConfigs.Health
local TICK_SECONDS = 0.1
local ATTRIBUTES = { "HealthState", "Rings", "CocoonStage", "CocoonEndsAt", "SpeedBoostUntil" }

type SurvivorRecord = {
	Player: Player,
	Class: SurvivorClass,
	State: HealthState,
	Rings: number,
	CocoonStage: number, -- current/last cocoon stage reached (persists between cocoons)
	CocoonEndsAt: number, -- os.clock()
	LastHitAt: number,
	CocoonPart: BasePart?,
}

local HealthSystem = {}
HealthSystem.__index = HealthSystem

type HealthFields = {
	-- (player, newState, oldState)
	StateChanged: Signal.Signal<Player, HealthState, HealthState>,
	-- (victim, attacker, result)
	Hit: Signal.Signal<Player, Player?, HitResult>,
	Eliminated: Signal.Signal<Player, EliminationReason>,
	-- (target, rescuer)
	Rescued: Signal.Signal<Player, Player>,
	-- (position, count) rings dropped by a Healthy survivor
	RingsScattered: Signal.Signal<Vector3, number>,
	_records: { [Player]: SurvivorRecord },
	_rescuers: { [Player]: Player }, -- rescuer -> target
	_rescueProgress: { [Player]: number }, -- rescuer -> seconds held
	_connections: { RBXScriptConnection },
	_running: boolean,
	_destroyed: boolean,
}

export type HealthSystem = typeof(setmetatable({} :: HealthFields, HealthSystem))

local function getRoot(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root ~= nil and root:IsA("BasePart") then root else nil
end

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

function HealthSystem.new(survivors: { Player }, classes: { [Player]: SurvivorClass }): HealthSystem
	local records: { [Player]: SurvivorRecord } = {}
	for _, player in survivors do
		records[player] = {
			Player = player,
			Class = classes[player] or "Runner",
			State = "Healthy",
			Rings = HealthConfig.StartingRings,
			CocoonStage = 0,
			CocoonEndsAt = 0,
			LastHitAt = -math.huge,
			CocoonPart = nil,
		}
	end

	local self = setmetatable({
		StateChanged = Signal.new(),
		Hit = Signal.new(),
		Eliminated = Signal.new(),
		Rescued = Signal.new(),
		RingsScattered = Signal.new(),
		_records = records,
		_rescuers = {},
		_rescueProgress = {},
		_connections = {},
		_running = false,
		_destroyed = false,
	} :: HealthFields, HealthSystem)

	for _, record in records do
		self:_publish(record)
	end
	return self
end

--------------------------------------------------------------------------------
-- Internals
--------------------------------------------------------------------------------

function HealthSystem._publish(self: HealthSystem, record: SurvivorRecord)
	local player = record.Player
	if player.Parent == nil then
		return
	end
	player:SetAttribute("HealthState", record.State)
	player:SetAttribute("Rings", record.Rings)
	player:SetAttribute("CocoonStage", if record.State == "Cocooned" then record.CocoonStage else 0)
	player:SetAttribute(
		"CocoonEndsAt",
		if record.State == "Cocooned" then serverNow() + (record.CocoonEndsAt - os.clock()) else 0
	)
end

function HealthSystem._setState(self: HealthSystem, record: SurvivorRecord, newState: HealthState)
	local oldState = record.State
	if oldState == newState then
		self:_publish(record)
		return
	end
	record.State = newState
	self:_publish(record)
	Remotes.Events.HealthStateChanged:FireAllClients(record.Player.UserId, newState)
	self.StateChanged:Fire(record.Player, newState, oldState)
end

function HealthSystem._setAnchored(self: HealthSystem, player: Player, anchored: boolean)
	local root = getRoot(player)
	if root ~= nil then
		root.Anchored = anchored
	end
end

function HealthSystem._removeCocoon(self: HealthSystem, record: SurvivorRecord)
	local part = record.CocoonPart
	if part ~= nil then
		part:Destroy()
		record.CocoonPart = nil
	end
	self:_setAnchored(record.Player, false)
	-- Drop rescuers working on this cocoon.
	for rescuer, target in self._rescuers do
		if target == record.Player then
			self._rescuers[rescuer] = nil
			self._rescueProgress[rescuer] = nil
		end
	end
end

function HealthSystem._enterCocoonStage(self: HealthSystem, record: SurvivorRecord, stage: number)
	record.CocoonStage = stage
	record.CocoonEndsAt = os.clock() + HealthConfig.CocoonStageSeconds
	-- Visual escalation on Stage 2: shift Void Crystal Prison from deep violet to danger crimson.
	local crystal = record.CocoonPart
	if crystal ~= nil and stage >= 2 then
		local dangerColor = Color3.fromRGB(215, 25, 65)
		crystal.Color = dangerColor
		for _, desc in crystal:GetDescendants() do
			if desc:IsA("BasePart") then
				desc.Color = dangerColor
			elseif desc:IsA("PointLight") then
				desc.Color = dangerColor
				desc.Brightness = 3
			end
		end
	end
	self:_publish(record)
	Remotes.Events.CocoonStateChanged:FireAllClients(
		record.Player.UserId,
		stage,
		serverNow() + HealthConfig.CocoonStageSeconds
	)
end

-- 1 vs 1: the last survivor in play has nobody left to break them out of a cocoon.
function HealthSystem._isLastInPlay(self: HealthSystem, record: SurvivorRecord): boolean
	for player, other in self._records do
		if other ~= record and self:IsInPlay(player) then
			return false
		end
	end
	return true
end

function HealthSystem._cocoon(self: HealthSystem, record: SurvivorRecord)
	local nextStage = record.CocoonStage + 1
	if nextStage > HealthConfig.CocoonStageCount or self:_isLastInPlay(record) then
		self:Eliminate(record.Player, "Cocoon")
		return
	end

	local root = getRoot(record.Player)
	if root ~= nil then
		root.Anchored = true
		local stageColor = if nextStage >= 2 then Color3.fromRGB(215, 25, 65) else Color3.fromRGB(130, 35, 220)
		local propsFolder = ServerStorage:FindFirstChild(GameConfigs.World.WorldProps)
		local meshTemplate = if propsFolder then propsFolder:FindFirstChild("VoidCocoonMesh") else nil

		local crystal: BasePart
		if meshTemplate ~= nil and meshTemplate:IsA("BasePart") then
			crystal = meshTemplate:Clone()
			crystal.Name = "VoidCocoon"
			crystal.CFrame = CFrame.new(root.Position)
			crystal.Anchored = true
			crystal.CanCollide = false
			crystal.CanQuery = false
			crystal.Transparency = 0.25
			crystal.Color = stageColor
		else
			local part = Instance.new("Part")
			part.Name = "VoidCocoon"
			part.Size = Vector3.new(4.4, 7.6, 4.4)
			part.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, math.rad(45), 0)
			part.Material = Enum.Material.Glass
			part.Color = stageColor
			part.Transparency = 0.32
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false

			for shardIdx = 1, 6 do
				local angle = (shardIdx / 6) * math.pi * 2
				local shard = Instance.new("WedgePart")
				shard.Name = `Shard_{shardIdx}`
				shard.Size = Vector3.new(1.2, 6.2, 1.5)
				shard.CFrame = CFrame.new(root.Position + Vector3.new(math.cos(angle) * 2.1, -0.3, math.sin(angle) * 2.1))
					* CFrame.Angles(math.rad(12), -angle, 0)
				shard.Material = Enum.Material.Neon
				shard.Color = stageColor
				shard.Transparency = 0.35
				shard.Anchored = true
				shard.CanCollide = false
				shard.CanQuery = false
				shard.Parent = part
			end
			crystal = part
		end

		crystal:SetAttribute("CocoonUserId", record.Player.UserId)

		local light = Instance.new("PointLight")
		light.Color = stageColor
		light.Brightness = 2.4
		light.Range = 24
		light.Parent = crystal

		local emitter = Instance.new("ParticleEmitter")
		emitter.Color = ColorSequence.new(stageColor, Color3.fromRGB(15, 10, 22))
		emitter.LightEmission = 0.8
		emitter.Rate = 18
		emitter.Lifetime = NumberRange.new(0.5, 1.0)
		emitter.Speed = NumberRange.new(2, 5)
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(1, 0),
		})
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Parent = crystal

		crystal.Parent = workspace
		record.CocoonPart = crystal
	end

	self:_setState(record, "Cocooned")
	self:_enterCocoonStage(record, nextStage)
end

function HealthSystem._update(self: HealthSystem, dt: number)
	local now = os.clock()

	-- Cocoon timers. A cocooned survivor left alone with the killer (everyone else
	-- eliminated or escaped) is eliminated at once: no one can rescue them any more.
	for _, record in self._records do
		if record.State == "Cocooned" and self:_isLastInPlay(record) then
			self:Eliminate(record.Player, "Cocoon")
		elseif record.State == "Cocooned" and now >= record.CocoonEndsAt then
			if record.CocoonStage < HealthConfig.CocoonStageCount then
				self:_enterCocoonStage(record, record.CocoonStage + 1)
			else
				self:Eliminate(record.Player, "Cocoon")
			end
		end
	end

	-- Rescues: the rescuer must stay close, able to act, and keep holding.
	for rescuer, target in table.clone(self._rescuers) do
		local rescuerRecord = self._records[rescuer]
		local targetRecord = self._records[target]
		local rescuerRoot = getRoot(rescuer)
		local cocoon = if targetRecord then targetRecord.CocoonPart else nil
		local valid = rescuerRecord ~= nil
			and targetRecord ~= nil
			and (rescuerRecord.State == "Healthy" or rescuerRecord.State == "Injured")
			and targetRecord.State == "Cocooned"
			and rescuerRoot ~= nil
			and cocoon ~= nil
			and (rescuerRoot.Position - cocoon.Position).Magnitude <= HealthConfig.RescueRange

		if not valid then
			self._rescuers[rescuer] = nil
			self._rescueProgress[rescuer] = nil
		else
			local progress = (self._rescueProgress[rescuer] or 0) + dt
			self._rescueProgress[rescuer] = progress
			if progress >= HealthConfig.CocoonBreakSeconds and targetRecord ~= nil then
				self._rescuers[rescuer] = nil
				self._rescueProgress[rescuer] = nil
				self:_removeCocoon(targetRecord)
				self:_setState(targetRecord, "Injured")
				self.Rescued:Fire(target, rescuer)
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Public API
--------------------------------------------------------------------------------

function HealthSystem.Start(self: HealthSystem)
	if self._running or self._destroyed then
		return
	end
	self._running = true

	table.insert(
		self._connections,
		Remotes.Events.CocoonBreak.OnServerEvent:Connect(function(player: Player, targetUserId: unknown, holding: unknown)
			if type(targetUserId) ~= "number" or type(holding) ~= "boolean" then
				return
			end
			local target = Players:GetPlayerByUserId(targetUserId)
			self:SetRescuing(player, target, holding)
		end)
	)

	task.spawn(function()
		local last = os.clock()
		while self._running do
			task.wait(TICK_SECONDS)
			local now = os.clock()
			self:_update(now - last)
			last = now
		end
	end)
end

function HealthSystem.GetState(self: HealthSystem, player: Player): HealthState?
	local record = self._records[player]
	return if record then record.State else nil
end

function HealthSystem.GetRings(self: HealthSystem, player: Player): number
	local record = self._records[player]
	return if record then record.Rings else 0
end

function HealthSystem.GetSurvivors(self: HealthSystem): { Player }
	local list: { Player } = {}
	for player in self._records do
		table.insert(list, player)
	end
	return list
end

-- Still taking part in the match (not eliminated, not escaped).
function HealthSystem.IsInPlay(self: HealthSystem, player: Player): boolean
	local record = self._records[player]
	return record ~= nil and record.State ~= "Eliminated" and record.State ~= "Escaped"
end

-- Can move and act (Healthy or Injured).
function HealthSystem.IsActive(self: HealthSystem, player: Player): boolean
	local record = self._records[player]
	return record ~= nil and (record.State == "Healthy" or record.State == "Injured")
end

function HealthSystem.CountInPlay(self: HealthSystem): number
	local count = 0
	for player in self._records do
		if self:IsInPlay(player) then
			count += 1
		end
	end
	return count
end

function HealthSystem.GetCocoonPositions(self: HealthSystem): { Vector3 }
	local positions: { Vector3 } = {}
	for _, record in self._records do
		local part = record.CocoonPart
		if record.State == "Cocooned" and part ~= nil then
			table.insert(positions, part.Position)
		end
	end
	return positions
end

-- Applies one Killer hit. Returns what happened, or nil if the hit was ignored.
function HealthSystem.ApplyHit(self: HealthSystem, player: Player, attacker: Player?): HitResult?
	local record = self._records[player]
	if record == nil or self._destroyed then
		return nil
	end
	local now = os.clock()
	if now - record.LastHitAt < HealthConfig.KillerHitRecoverySeconds then
		return nil
	end

	-- Energy Shield / Kinetic Barrier / Guardian Counter Guard absorbs 1 incoming Killer hit with zero ring loss!
	if record.State == "Healthy" or record.State == "Injured" then
		local shieldUntil = player:GetAttribute("EnergyShieldUntil")
		local shieldHits = player:GetAttribute("EnergyShieldHits")
		if type(shieldUntil) == "number" and serverNow() < shieldUntil and type(shieldHits) == "number" and shieldHits > 0 then
			record.LastHitAt = now
			local remaining = shieldHits - 1
			if remaining <= 0 then
				player:SetAttribute("EnergyShieldUntil", nil)
				player:SetAttribute("EnergyShieldHits", nil)
			else
				player:SetAttribute("EnergyShieldHits", remaining)
			end
			local counterUntil = player:GetAttribute("CounterGuardUntil")
			local isCounterParry = type(counterUntil) == "number" and serverNow() < counterUntil
			if isCounterParry then
				player:SetAttribute("CounterGuardUntil", nil)
			end
			player:SetAttribute("SpeedBoostUntil", serverNow() + (if isCounterParry then 1.8 else 1.2))
			local root = getRoot(player)
			if root ~= nil then
				Remotes.Events.GameVFX:FireAllClients(
					if isCounterParry then "CounterParry" else "ShieldBlock",
					root.Position,
					{ UserId = player.UserId }
				)
				if attacker ~= nil and attacker.Parent ~= nil then
					local aRoot = getRoot(attacker)
					local unstop = attacker:GetAttribute("UnstoppableUntil")
					local isUnstop = type(unstop) == "number" and serverNow() < unstop
					local heavyRes = if attacker:GetAttribute("KillerId") == "AncientX"
						then GameConfigs.Passives.HeavyPresence.StunResistance
						else 0
					if isCounterParry then
						local stunDur = 2.2 * (1 - heavyRes) * (if isUnstop then 0.35 else 1.0)
						attacker:SetAttribute("StunnedUntil", serverNow() + stunDur)
					end
					if aRoot ~= nil and (not isUnstop or isCounterParry) then
						local away = Vector3.new(aRoot.Position.X - root.Position.X, 0, aRoot.Position.Z - root.Position.Z)
						local dir = if away.Magnitude > 0.05 then away.Unit else -root.CFrame.LookVector
						local kbForce = if isCounterParry then 72 else 38
						if isUnstop then
							kbForce *= 0.4
						elseif heavyRes > 0 then
							kbForce *= (1 - GameConfigs.Passives.HeavyPresence.KnockbackResistance)
						end
						Remotes.Events.ApplyKnockback:FireClient(attacker, dir * kbForce + Vector3.new(0, if isCounterParry then 20 else 12, 0))
					end
				end
			end
			return nil
		end
	end

	local result: HitResult? = nil
	if record.State == "Healthy" then
		record.LastHitAt = now
		local ringsPerHit = HealthConfig.RingsLostPerHit or 10
		local boost = if record.Class == "Stunner"
			then HealthConfig.StunnerSpeedBoostSeconds
			else HealthConfig.HealthyHitSpeedBoostSeconds
		if player.Parent ~= nil then
			player:SetAttribute("SpeedBoostUntil", serverNow() + boost)
		end

		local root = getRoot(player)
		if record.Rings >= ringsPerHit then
			-- Ring-shield absorbs the blow: -10 rings, scatter pickups, stay Healthy!
			record.Rings -= ringsPerHit
			local scattered = math.min(ringsPerHit, HealthConfig.ScatteredRingsOnHit)
			if root ~= nil and scattered > 0 then
				self.RingsScattered:Fire(root.Position, scattered)
			end
			self:_publish(record)
		else
			-- Fewer than 10 rings remaining: drop remaining rings and transition to Injured!
			local scattered = math.min(record.Rings, HealthConfig.ScatteredRingsOnHit)
			record.Rings = 0
			if root ~= nil and scattered > 0 then
				self.RingsScattered:Fire(root.Position, scattered)
			end
			self:_setState(record, "Injured")
		end
		result = "RingHit"
	elseif record.State == "Injured" then
		record.LastHitAt = now
		self:_setState(record, "Downed")
		result = "Down"
	elseif record.State == "Downed" then
		record.LastHitAt = now
		self:_cocoon(record)
		result = "Cocoon"
	end

	if result ~= nil then
		self.Hit:Fire(player, attacker, result)
	end
	return result
end

-- Ring pickup. Injured survivors become Healthy again.
function HealthSystem.AddRings(self: HealthSystem, player: Player, amount: number)
	local record = self._records[player]
	if record == nil or amount <= 0 then
		return
	end
	if record.State ~= "Healthy" and record.State ~= "Injured" then
		return
	end
	record.Rings += math.floor(amount)
	local healNeeded = HealthConfig.RingsToHealInjured or 1
	if record.State == "Injured" and record.Rings >= healNeeded then
		self:_setState(record, "Healthy")
	else
		self:_publish(record)
	end
end

-- Spends rings (used by ModernSpeedster Ring Boost). Returns actual rings spent.
function HealthSystem.SpendRings(self: HealthSystem, player: Player, amount: number): number
	local record = self._records[player]
	if record == nil or amount <= 0 then
		return 0
	end
	local spend = math.min(record.Rings, amount)
	if spend <= 0 then
		return 0
	end
	record.Rings = math.max(0, record.Rings - spend)
	self:_publish(record)
	return spend
end

-- Restores an Injured survivor back to Healthy (used by Rabbit Heal Pulse).
function HealthSystem.HealToHealthy(self: HealthSystem, player: Player): boolean
	local record = self._records[player]
	if record == nil or record.State ~= "Injured" then
		return false
	end
	record.Rings = math.max(record.Rings, 1)
	self:_setState(record, "Healthy")
	return true
end

-- Starts/stops a rescuer holding the interaction on a cocooned teammate.
function HealthSystem.SetRescuing(self: HealthSystem, rescuer: Player, target: Player?, holding: boolean)
	if not holding or target == nil or target == rescuer then
		self._rescuers[rescuer] = nil
		self._rescueProgress[rescuer] = nil
		return
	end
	local rescuerRecord = self._records[rescuer]
	local targetRecord = self._records[target]
	if rescuerRecord == nil or targetRecord == nil or targetRecord.State ~= "Cocooned" then
		return
	end
	if self._rescuers[rescuer] ~= target then
		self._rescuers[rescuer] = target
		self._rescueProgress[rescuer] = 0
	end
end

-- Frees a Downed/Cocooned survivor back to Healthy (used when the Chosen transforms).
function HealthSystem.Revive(self: HealthSystem, player: Player)
	local record = self._records[player]
	if record == nil or not self:IsInPlay(player) then
		return
	end
	self:_removeCocoon(record)
	record.Rings = math.max(record.Rings, 1)
	self:_setState(record, "Healthy")
end

function HealthSystem.MarkEscaped(self: HealthSystem, player: Player)
	local record = self._records[player]
	if record == nil or not self:IsInPlay(player) then
		return
	end
	self:_removeCocoon(record)
	self:_setState(record, "Escaped")
end

function HealthSystem.Eliminate(self: HealthSystem, player: Player, reason: EliminationReason)
	local record = self._records[player]
	if record == nil or not self:IsInPlay(player) then
		return
	end
	self:_removeCocoon(record)
	self._rescuers[player] = nil
	self._rescueProgress[player] = nil
	self:_setState(record, "Eliminated")
	self.Eliminated:Fire(player, reason)
end

function HealthSystem.Destroy(self: HealthSystem)
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._running = false
	for _, connection in self._connections do
		connection:Disconnect()
	end
	for player, record in self._records do
		local part = record.CocoonPart
		if part ~= nil then
			part:Destroy()
			record.CocoonPart = nil
		end
		if player.Parent ~= nil then
			self:_setAnchored(player, false)
			for _, name in ATTRIBUTES do
				player:SetAttribute(name, nil)
			end
		end
	end
	self.StateChanged:DisconnectAll()
	self.Hit:DisconnectAll()
	self.Eliminated:DisconnectAll()
	self.Rescued:DisconnectAll()
	self.RingsScattered:DisconnectAll()
end

return HealthSystem
