--!strict
--[[
	ShowdownCombat (server, one instance per match)
	Final phase after 7 restored emeralds.

	- The Chosen transforms: player.Character is swapped for the style's model from
	  ServerStorage.SuperMorphs (fallback: golden highlight if the model is missing).
	- Super Ring timer: starts at 50-60, drains 1/s, -8 per Killer hit; teammates
	  collecting map rings extend it (AddSuperRings).
	- Abilities (SuperAbility remote, server-validated): LMB Homing Strike, Q Chaos Burst,
	  E Aura Dash (costs 3 rings, short invulnerability).

	Scenario A, Evacuation (teammates alive): two portals open. The Killer cannot die;
	  Super attacks stun (1.2 s) and knock him back. Teammates escape through the portals;
	  the Super player may only exit last. If the Super rings run out, the Chosen reverts
	  to a normal survivor.
	Scenario B, Duel (the Super is the last survivor in play and nobody escaped): portals
	  lock, the Killer gets an HP bar (DuelMaxHP) and becomes killable. Killer HP 0 ->
	  survivors win; Super rings 0 -> the Super is eliminated, Killer wins.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)
local HealthSystem = require(script.Parent.HealthSystem)
local StyleApplier = require(script.Parent.StyleApplier)

type SuperAbility = GameConfigs.SuperAbility

export type Scenario = "Evacuation" | "Duel"
export type DuelWinner = "Survivors" | "Killer"

export type ShowdownContext = {
	Killer: Player?,
	KillerId: string,
	Survivors: { Player },
	Health: HealthSystem.HealthSystem,
	GetSuperMorph: (Player) -> string?,
	-- Respawns a reverted Super as a normal survivor at `cframe` (accessories included).
	RestoreNormal: (Player, CFrame) -> (),
	GetRecipients: () -> { Player },
}

type Portal = {
	Instance: Instance,
	Visual: BasePart?,
	Position: Vector3,
	OriginalColor: Color3?,
	OriginalTransparency: number?,
	OriginalMaterial: Enum.Material?,
}

local SuperConfig = GameConfigs.Super
local TICK_SECONDS = 0.2
local AWAKEN_WINDOW_SECONDS = 5.0
local TRANSFORM_CURL_SECONDS = 1.75
local TRANSFORM_REVEAL_SECONDS = 0.65
local TRANSFORM_LIFT_STUDS = 7.0
local PLAYER_ATTRIBUTES = {
	"IsSuper",
	"SuperHP",
	"SuperMaxHP",
	"SuperRings",
	"SuperMaxRings",
	"SuperTransforming",
	"SuperTransformPhase",
	"AwakenReady",
	"AwakenDeadline",
}
local KILLER_ATTRIBUTES = { "StunnedUntil", "DuelHP", "DuelMaxHP" }

local ShowdownCombat = {}
ShowdownCombat.__index = ShowdownCombat

type ShowdownFields = {
	ScenarioChanged: Signal.Signal<Scenario>,
	-- (player, wasSuper)
	SurvivorEscaped: Signal.Signal<Player, boolean>,
	DuelFinished: Signal.Signal<DuelWinner>,
	-- (player) Super ran out of rings during the evacuation and reverted
	SuperReverted: Signal.Signal<Player>,
	_context: ShowdownContext,
	_super: Player?,
	_pendingChosen: Player?,
	_awakened: boolean,
	_superActive: boolean,
	_rings: number,
	_maxRings: number,
	_scenario: Scenario,
	_killerHP: number,
	_killerMaxHP: number,
	_anyEscaped: boolean,
	_portals: { Portal },
	_cooldowns: { [string]: number },
	_invulnerableUntil: number,
	_highlight: Highlight?,
	_connections: { RBXScriptConnection },
	_running: boolean,
	_finished: boolean,
}

export type ShowdownCombat = typeof(setmetatable({} :: ShowdownFields, ShowdownCombat))

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

local function getRoot(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root ~= nil and root:IsA("BasePart") then root else nil
end

local function discoverPortals(): { Portal }
	local portals: { Portal } = {}
	local folder = workspace:FindFirstChild(GameConfigs.World.Portals)
	if folder == nil then
		warn(`[ShowdownCombat] Workspace.{GameConfigs.World.Portals} is missing (see SETUP_STUDIO.md)`)
		return portals
	end
	for _, child in folder:GetChildren() do
		local visual: BasePart? = nil
		local position: Vector3? = nil
		if child:IsA("BasePart") then
			visual = child
			position = child.Position
		elseif child:IsA("Model") then
			visual = child.PrimaryPart
			position = child:GetPivot().Position
		end
		if position ~= nil then
			table.insert(portals, {
				Instance = child,
				Visual = visual,
				Position = position,
				OriginalColor = if visual then visual.Color else nil,
				OriginalTransparency = if visual then visual.Transparency else nil,
				OriginalMaterial = if visual then visual.Material else nil,
			})
		end
	end
	return portals
end

function ShowdownCombat.new(context: ShowdownContext): ShowdownCombat
	local killerConfig = GameConfigs.Killers[context.KillerId]
	local maxHP = if killerConfig then killerConfig.DuelMaxHP else 300
	return setmetatable({
		ScenarioChanged = Signal.new(),
		SurvivorEscaped = Signal.new(),
		DuelFinished = Signal.new(),
		SuperReverted = Signal.new(),
		_context = context,
		_super = nil,
		_pendingChosen = nil,
		_awakened = false,
		_superActive = false,
		_rings = 0,
		_maxRings = 0,
		_scenario = "Evacuation",
		_killerHP = maxHP,
		_killerMaxHP = maxHP,
		_anyEscaped = false,
		_portals = discoverPortals(),
		_cooldowns = {},
		_invulnerableUntil = 0,
		_highlight = nil,
		_connections = {},
		_running = false,
		_finished = false,
	} :: ShowdownFields, ShowdownCombat)
end

--------------------------------------------------------------------------------
-- Portals
--------------------------------------------------------------------------------

function ShowdownCombat._setPortals(self: ShowdownCombat, mode: "Open" | "Locked" | "Closed")
	for _, portal in self._portals do
		portal.Instance:SetAttribute("PortalState", if mode == "Closed" then nil else mode)
		local visual = portal.Visual
		if visual ~= nil then
			if mode == "Open" then
				visual.Color = Color3.fromRGB(80, 200, 255)
				visual.Material = Enum.Material.Neon
				visual.Transparency = 0.25
			elseif mode == "Locked" then
				visual.Color = Color3.fromRGB(200, 20, 30)
				visual.Material = Enum.Material.Neon
				visual.Transparency = 0.4
			else
				if portal.OriginalColor ~= nil then
					visual.Color = portal.OriginalColor
				end
				if portal.OriginalMaterial ~= nil then
					visual.Material = portal.OriginalMaterial
				end
				if portal.OriginalTransparency ~= nil then
					visual.Transparency = portal.OriginalTransparency
				end
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Rings & Killer state
--------------------------------------------------------------------------------

function ShowdownCombat._publishRings(self: ShowdownCombat)
	local super = self._super
	if super ~= nil and super.Parent ~= nil then
		super:SetAttribute("SuperHP", self._rings)
		super:SetAttribute("SuperMaxHP", self._maxRings)
		super:SetAttribute("SuperRings", self._rings)
		super:SetAttribute("SuperMaxRings", self._maxRings)
	end
	for _, player in self._context.GetRecipients() do
		if player.Parent ~= nil then
			Remotes.Events.SuperRingsChanged:FireClient(player, self._rings, self._maxRings)
		end
	end
end

function ShowdownCombat._publishDuel(self: ShowdownCombat)
	local killer = self._context.Killer
	if killer ~= nil and killer.Parent ~= nil then
		killer:SetAttribute("DuelHP", self._killerHP)
		killer:SetAttribute("DuelMaxHP", self._killerMaxHP)
	end
	for _, player in self._context.GetRecipients() do
		if player.Parent ~= nil then
			Remotes.Events.DuelStateChanged:FireClient(player, self._killerHP, self._killerMaxHP)
		end
	end
end

function ShowdownCombat._finish(self: ShowdownCombat, winner: DuelWinner)
	if self._finished then
		return
	end
	self._finished = true
	self._running = false
	self.DuelFinished:Fire(winner)
end

function ShowdownCombat._revertSuper(self: ShowdownCombat)
	local super = self._super
	if super == nil or not self._superActive then
		return
	end
	self._superActive = false
	for _, name in PLAYER_ATTRIBUTES do
		super:SetAttribute(name, nil)
	end
	local highlight = self._highlight
	if highlight ~= nil then
		highlight:Destroy()
		self._highlight = nil
	end
	local root = getRoot(super)
	local cframe = if root then root.CFrame else CFrame.new()
	self.SuperReverted:Fire(super)
	task.spawn(self._context.RestoreNormal, super, cframe)
end

function ShowdownCombat._changeRings(self: ShowdownCombat, delta: number)
	if not self._superActive or self._finished then
		return
	end
	self._rings = math.max(0, self._rings + delta)
	self:_publishRings()
	if self._rings > 0 then
		return
	end

	local super = self._super
	if self._scenario == "Duel" then
		if super ~= nil then
			self._superActive = false
			self._context.Health:Eliminate(super, "Other")
		end
		self:_finish("Killer")
	else
		self:_revertSuper()
	end
end

-- Super uses pure HP (not rings); map rings stay for normal Survivors.
function ShowdownCombat.AddSuperRings(_self: ShowdownCombat, _amount: number)
end

function ShowdownCombat.IsSuper(self: ShowdownCombat, player: Player): boolean
	return self._superActive and self._super == player
end

function ShowdownCombat.GetScenario(self: ShowdownCombat): Scenario
	return self._scenario
end

function ShowdownCombat.GetSuper(self: ShowdownCombat): Player?
	return if self._superActive then self._super else nil
end

-- For 30:00 arbitration during the duel.
function ShowdownCombat.GetDuelFractions(self: ShowdownCombat): (number, number)
	local rings = if self._maxRings > 0 then self._rings / self._maxRings else 0
	local hp = if self._killerMaxHP > 0 then self._killerHP / self._killerMaxHP else 0
	return rings, hp
end

-- The Killer hit the Super: -30 Super HP (unless invulnerable from recent hit or Aura Dash).
function ShowdownCombat.OnKillerHitSuper(self: ShowdownCombat)
	local now = os.clock()
	if not self._superActive or now < self._invulnerableUntil then
		return
	end
	self._invulnerableUntil = now + (SuperConfig.HitInvulnerableSeconds or 0.85)
	self:_changeRings(-(SuperConfig.KillerHitDamage or 30))
end

--------------------------------------------------------------------------------
-- Super abilities
--------------------------------------------------------------------------------

function ShowdownCombat._hitKiller(self: ShowdownCombat, fromPosition: Vector3, duelDamage: number)
	local killer = self._context.Killer
	if killer == nil then
		return
	end
	local killerRoot = getRoot(killer)

	local stunSeconds = if self._scenario == "Duel" then SuperConfig.DuelHitStunSeconds else SuperConfig.KillerStunSeconds
	local unstoppableUntil = killer:GetAttribute("UnstoppableUntil")
	local unstoppable = type(unstoppableUntil) == "number" and serverNow() < unstoppableUntil
	local isAncient = self._context.KillerId == "AncientX"
	if isAncient then
		stunSeconds *= (1 - GameConfigs.Passives.HeavyPresence.StunResistance)
	end
	if unstoppable then
		stunSeconds *= 0.35
	end
	killer:SetAttribute("StunnedUntil", serverNow() + stunSeconds)

	if killerRoot ~= nil then
		local away = killerRoot.Position - fromPosition
		local flat = Vector3.new(away.X, 0, away.Z)
		local direction = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(0, 0, 1)
		local kbSpeed = SuperConfig.KnockbackSpeed
		if isAncient then
			kbSpeed *= (1 - GameConfigs.Passives.HeavyPresence.KnockbackResistance)
		end
		if unstoppable then
			kbSpeed *= 0.4
		end
		Remotes.Events.ApplyKnockback:FireClient(killer, direction * kbSpeed + Vector3.new(0, 25, 0))
		for _, recipient in self._context.GetRecipients() do
			if recipient.Parent ~= nil then
				Remotes.Events.GameVFX:FireClient(recipient, "SuperHit", killerRoot.Position)
			end
		end
	end

	if self._scenario == "Duel" then
		self._killerHP = math.max(0, self._killerHP - duelDamage)
		self:_publishDuel()
		if self._killerHP <= 0 then
			self:_finish("Survivors")
		end
	end
end

function ShowdownCombat._useAbility(self: ShowdownCombat, player: Player, ability: SuperAbility)
	if not self:IsSuper(player) or self._finished then
		return
	end
	local now = os.clock()
	if now < (self._cooldowns[ability] or 0) then
		return
	end
	local root = getRoot(player)
	if root == nil then
		return
	end
	local killer = self._context.Killer
	local killerRoot = if killer then getRoot(killer) else nil
	local studioDummy: Model? = nil
	if killerRoot == nil then -- the dummy exists only in Studio / admin tests
		local d = workspace:FindFirstChild("StudioTestDummy")
		if d ~= nil and d:IsA("Model") then
			local dr = d:FindFirstChild("HumanoidRootPart")
			if dr ~= nil and dr:IsA("BasePart") then
				studioDummy = d
				killerRoot = dr
			end
		end
	end
	local distance = if killerRoot then (killerRoot.Position - root.Position).Magnitude else math.huge

	local function applyTargetHit(fromPos: Vector3, damage: number)
		if killer ~= nil then
			self:_hitKiller(fromPos, damage)
		elseif studioDummy ~= nil and killerRoot ~= nil and killerRoot.Parent ~= nil then
			local bHum = studioDummy:FindFirstChildOfClass("Humanoid")
			if bHum ~= nil then
				bHum.Health = math.max(0, bHum.Health - damage)
				local lbl = studioDummy:FindFirstChild("DummyStatusLabel", true)
				if lbl ~= nil and lbl:IsA("TextLabel") then
					lbl.Text = string.format("DUMMY BOT  %d / %d HP", math.ceil(bHum.Health), math.ceil(bHum.MaxHealth))
				end
			end
			for _, recipient in self._context.GetRecipients() do
				if recipient.Parent ~= nil then
					Remotes.Events.GameVFX:FireClient(recipient, "SuperHit", killerRoot.Position)
				end
			end
		end
	end

	if ability == "HomingStrike" then
		-- The client dashes at 140 studs/s and fires on impact; a Reliable RemoteEvent can outrun
		-- client-owned character physics replication by 1-4 ticks, so if the player is within valid
		-- lock-on range, watch briefly (0.45s) for their replicated root to arrive within HitRange.
		self._cooldowns[ability] = now + SuperConfig.HomingStrikeCooldownSeconds
		if distance <= SuperConfig.HomingStrikeHitRange then
			applyTargetHit(root.Position, SuperConfig.HomingStrikeDuelDamage)
		elseif killerRoot ~= nil and distance <= SuperConfig.HomingStrikeRange + 8 then
			local deadline = os.clock() + 0.45
			local conn: RBXScriptConnection? = nil
			conn = RunService.Heartbeat:Connect(function()
				if self._finished or not self._running or not self:IsSuper(player) or os.clock() >= deadline then
					if conn ~= nil then
						conn:Disconnect()
					end
					return
				end
				local curRoot = getRoot(player)
				local curTarget = if killer ~= nil then getRoot(killer) else killerRoot
				if curRoot == nil or curTarget == nil or curTarget.Parent == nil then
					if conn ~= nil then
						conn:Disconnect()
					end
					return
				end
				if (curTarget.Position - curRoot.Position).Magnitude <= SuperConfig.HomingStrikeHitRange then
					if conn ~= nil then
						conn:Disconnect()
					end
					applyTargetHit(curRoot.Position, SuperConfig.HomingStrikeDuelDamage)
				end
			end)
			if conn ~= nil then
				table.insert(self._connections, conn)
			end
		end
	elseif ability == "ChaosBurst" then
		self._cooldowns[ability] = now + SuperConfig.ChaosBurstCooldownSeconds
		for _, recipient in self._context.GetRecipients() do
			if recipient.Parent ~= nil then
				Remotes.Events.GameVFX:FireClient(recipient, "ChaosBurst", root.Position, {
					Radius = SuperConfig.ChaosBurstRadius,
					UserId = player.UserId,
				})
			end
		end
		if distance <= SuperConfig.ChaosBurstRadius then
			applyTargetHit(root.Position, SuperConfig.ChaosBurstDuelDamage)
		end
	elseif ability == "AuraDash" then
		self._cooldowns[ability] = now + SuperConfig.AuraDashCooldownSeconds
		self._invulnerableUntil = math.max(self._invulnerableUntil, now + SuperConfig.AuraDashInvulnerableSeconds)
		for _, recipient in self._context.GetRecipients() do
			if recipient.Parent ~= nil then
				Remotes.Events.GameVFX:FireClient(recipient, "AuraDash", root.Position, {
					UserId = player.UserId,
				})
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Scenario & escapes
--------------------------------------------------------------------------------

function ShowdownCombat._startDuel(self: ShowdownCombat)
	if self._scenario == "Duel" then
		return
	end
	self._scenario = "Duel"
	self:_setPortals("Locked")
	self:_publishDuel()
	self.ScenarioChanged:Fire("Duel")
end

-- Re-checks the scenario; call when survivors change state.
function ShowdownCombat.Evaluate(self: ShowdownCombat)
	if self._finished or self._scenario == "Duel" then
		return
	end
	local super = self._super
	if super == nil or not self._superActive or self._context.Killer == nil then
		return
	end
	local health = self._context.Health
	if not health:IsInPlay(super) then
		return
	end
	for _, survivor in self._context.Survivors do
		if survivor ~= super and health:IsInPlay(survivor) then
			return
		end
	end
	if not self._anyEscaped then
		self:_startDuel()
	end
end

function ShowdownCombat._checkPortals(self: ShowdownCombat)
	if self._scenario == "Duel" or #self._portals == 0 then
		return
	end
	local health = self._context.Health
	local super = self._super
	for _, survivor in self._context.Survivors do
		if health:IsActive(survivor) then
			local root = getRoot(survivor)
			if root ~= nil then
				for _, portal in self._portals do
					if (root.Position - portal.Position).Magnitude <= SuperConfig.PortalTouchRange then
						local isSuper = self:IsSuper(survivor)
						local othersInPlay = false
						if isSuper then
							for _, other in self._context.Survivors do
								if other ~= survivor and health:IsInPlay(other) then
									othersInPlay = true
									break
								end
							end
						end
						-- The Super exits last.
						if not (isSuper and othersInPlay) then
							self._anyEscaped = true
							if isSuper then
								self._superActive = false
								for _, name in PLAYER_ATTRIBUTES do
									survivor:SetAttribute(name, nil)
								end
							end
							health:MarkEscaped(survivor)
							self.SurvivorEscaped:Fire(survivor, isSuper)
						end
						break
					end
				end
			end
		end
	end
	if super ~= nil then
		self:Evaluate()
	end
end

--------------------------------------------------------------------------------
-- Lifecycle
--------------------------------------------------------------------------------

-- Executes the 3-beat 7 Rift Shards awakening (called on Chosen pressing [C] or 5s auto-fallback).
function ShowdownCombat.TriggerAwaken(self: ShowdownCombat, player: Player): boolean
	if self._finished or not self._running or self._awakened then
		return false
	end
	local chosen = self._pendingChosen
	if chosen == nil or player ~= chosen or chosen.Parent == nil or not self._context.Health:IsInPlay(chosen) then
		return false
	end
	self._awakened = true
	self._pendingChosen = nil
	chosen:SetAttribute("AwakenReady", nil)
	chosen:SetAttribute("AwakenDeadline", nil)

	self._context.Health:Revive(chosen)
	self._super = chosen
	self._superActive = true
	self._invulnerableUntil = os.clock() + TRANSFORM_CURL_SECONDS + TRANSFORM_REVEAL_SECONDS + 0.6

	self._maxRings = SuperConfig.MaxHP or 150
	self._rings = self._maxRings
	self:_publishRings()

	-- Beat 1 & 2 (0.0 -> 1.75s): Levitate Chosen +7 studs mid-air in SuperCurl while 7 Rift Shards orbit & spiral inward!
	chosen:SetAttribute("SuperTransforming", true)
	chosen:SetAttribute("SuperTransformPhase", "Curl")

	local startRoot = getRoot(chosen)
	local startCF = if startRoot ~= nil then startRoot.CFrame else CFrame.new(0, 12, 0)
	local flatLook = Vector3.new(startCF.LookVector.X, 0, startCF.LookVector.Z)
	local uprightLook = if flatLook.Magnitude > 0.05 then flatLook.Unit else Vector3.new(0, 0, -1)
	local liftTargetCF = CFrame.lookAt(
		startCF.Position + Vector3.new(0, TRANSFORM_LIFT_STUDS, 0),
		startCF.Position + Vector3.new(0, TRANSFORM_LIFT_STUDS, 0) + uprightLook
	)

	if startRoot ~= nil then
		startRoot.Anchored = true
		startRoot.AssemblyLinearVelocity = Vector3.zero
		startRoot.AssemblyAngularVelocity = Vector3.zero
		TweenService:Create(
			startRoot,
			TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ CFrame = liftTargetCF }
		):Play()
	end

	for _, recipient in self._context.GetRecipients() do
		if recipient.Parent ~= nil then
			Remotes.Events.GameVFX:FireClient(recipient, "SuperTransformStart", startCF.Position, {
				UserId = chosen.UserId,
				LiftY = TRANSFORM_LIFT_STUDS,
				Duration = TRANSFORM_CURL_SECONDS,
			})
		end
	end

	-- Beat 3 (1.75s -> 2.40s): Golden burst peak -> swap into Super Morph mid-air -> heroic SuperReveal pose -> release control!
	task.spawn(function()
		task.wait(TRANSFORM_CURL_SECONDS)
		if not self._running or self._finished or not self._superActive or chosen.Parent == nil then
			if chosen.Parent ~= nil then
				chosen:SetAttribute("SuperTransforming", nil)
				chosen:SetAttribute("SuperTransformPhase", nil)
				local r = getRoot(chosen)
				if r ~= nil then
					r.Anchored = false
				end
			end
			return
		end

		local curRoot = getRoot(chosen)
		local burstCF = if curRoot ~= nil then curRoot.CFrame else liftTargetCF
		chosen:SetAttribute("IsSuper", true)
		chosen:SetAttribute("SuperTransformPhase", "Reveal")

		local morphName = self._context.GetSuperMorph(chosen)
		local morph = if morphName then StyleApplier.SwapToMorph(chosen, morphName, burstCF) else nil
		if morph == nil and chosen.Character ~= nil then
			local highlight = Instance.new("Highlight")
			highlight.Name = "SuperAura"
			highlight.FillColor = Color3.fromRGB(255, 215, 0)
			highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
			highlight.FillTransparency = 0.4
			highlight.Parent = chosen.Character
			self._highlight = highlight
		end

		local newRoot = getRoot(chosen)
		if newRoot ~= nil then
			newRoot.CFrame = burstCF
			newRoot.Anchored = true
			newRoot.AssemblyLinearVelocity = Vector3.zero
			newRoot.AssemblyAngularVelocity = Vector3.zero
		end
		chosen:SetAttribute("BaseWalkSpeed", SuperConfig.SuperWalkSpeed)

		for _, recipient in self._context.GetRecipients() do
			if recipient.Parent ~= nil then
				Remotes.Events.GameVFX:FireClient(recipient, "SuperTransform", burstCF.Position, {
					UserId = chosen.UserId,
				})
			end
		end

		task.wait(TRANSFORM_REVEAL_SECONDS)
		if chosen.Parent ~= nil then
			chosen:SetAttribute("SuperTransforming", nil)
			chosen:SetAttribute("SuperTransformPhase", nil)
			local finalRoot = getRoot(chosen)
			if finalRoot ~= nil then
				finalRoot.Anchored = false
				finalRoot.AssemblyLinearVelocity = Vector3.zero
			end
		end
		self:Evaluate()
	end)

	return true
end

-- While already Super, [C] unleashes Chaos Overdrive (cooldown-only, 0 HP cost: 22-stud radiant shockwave + haste!).
function ShowdownCombat.TriggerSuperOverdrive(self: ShowdownCombat, player: Player): boolean
	if not self:IsSuper(player) or self._finished then
		return false
	end
	local now = os.clock()
	if now < (self._cooldowns["ChaosOverdrive"] or 0) then
		return false
	end
	local root = getRoot(player)
	if root == nil then
		return false
	end
	self._cooldowns["ChaosOverdrive"] = now + (SuperConfig.OverdriveCooldownSeconds or 16)
	self._invulnerableUntil = math.max(self._invulnerableUntil, now + 1.0)
	player:SetAttribute("SpeedBuffUntil", serverNow() + 2.4)
	player:SetAttribute("SpeedBuffMultiplier", 1.24)
	for _, recipient in self._context.GetRecipients() do
		if recipient.Parent ~= nil then
			Remotes.Events.GameVFX:FireClient(recipient, "HeroAbility", root.Position, {
				AbilityId = "ChaosOverdrive",
				Sfx = "ABL_Awaken",
				Color = Color3.fromRGB(255, 214, 54),
				Range = 22,
				UserId = player.UserId,
			})
		end
	end
	local killer = self._context.Killer
	local killerRoot = if killer then getRoot(killer) else nil
	if killerRoot ~= nil and (killerRoot.Position - root.Position).Magnitude <= 22 then
		self:_hitKiller(root.Position, 22)
	end
	return true
end

-- Opens the portals and arms [C / Awaken] for the Chosen (auto-triggers after 5s if not pressed).
function ShowdownCombat.Start(self: ShowdownCombat, chosen: Player?)
	if self._running or self._finished then
		return
	end
	self._running = true
	self:_setPortals("Open")

	if chosen ~= nil and chosen.Parent ~= nil and self._context.Health:IsInPlay(chosen) then
		self._pendingChosen = chosen
		self._awakened = false
		chosen:SetAttribute("AwakenReady", true)
		chosen:SetAttribute("AwakenDeadline", serverNow() + AWAKEN_WINDOW_SECONDS)
		local r = getRoot(chosen)
		if r ~= nil then
			Remotes.Events.GameVFX:FireClient(chosen, "AwakenReady", r.Position, {
				UserId = chosen.UserId,
				Duration = AWAKEN_WINDOW_SECONDS,
			})
		end
		-- Safety net: auto-trigger awakening after 5.0s if the Chosen doesn't press [C] manually.
		task.delay(AWAKEN_WINDOW_SECONDS, function()
			if self._running and not self._finished and not self._awakened and self._pendingChosen == chosen then
				self:TriggerAwaken(chosen)
			end
		end)
	end

	table.insert(
		self._connections,
		Remotes.Events.SuperAbility.OnServerEvent:Connect(function(player: Player, ability: unknown)
			if ability == "HomingStrike" or ability == "ChaosBurst" or ability == "AuraDash" then
				self:_useAbility(player, ability :: SuperAbility)
			end
		end)
	)

	self:Evaluate()

	task.spawn(function()
		while self._running do
			task.wait(TICK_SECONDS)
			if not self._running then
				break
			end
			self:_checkPortals()
		end
	end)
end

function ShowdownCombat.Destroy(self: ShowdownCombat)
	self._running = false
	self._finished = true
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self:_setPortals("Closed")

	local highlight = self._highlight
	if highlight ~= nil then
		highlight:Destroy()
		self._highlight = nil
	end
	local super = self._super or self._pendingChosen
	if super ~= nil and super.Parent ~= nil then
		local r = getRoot(super)
		if r ~= nil then
			r.Anchored = false
		end
		for _, name in PLAYER_ATTRIBUTES do
			super:SetAttribute(name, nil)
		end
	end
	local killer = self._context.Killer
	if killer ~= nil and killer.Parent ~= nil then
		for _, name in KILLER_ATTRIBUTES do
			killer:SetAttribute(name, nil)
		end
	end

	self.ScenarioChanged:DisconnectAll()
	self.SurvivorEscaped:DisconnectAll()
	self.DuelFinished:DisconnectAll()
	self.SuperReverted:DisconnectAll()
end

return ShowdownCombat
