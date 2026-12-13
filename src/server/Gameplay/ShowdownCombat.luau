--!strict
--[[
	ShowdownCombat (server, one instance per match)
	Final phase after 7 restored emeralds.

	- The Chosen awakens ([C] or a 5 s auto-trigger) and transforms: player.Character is
	  swapped for the style's model from ServerStorage.SuperMorphs (fallback: golden
	  highlight if the model is missing). SuperAwakened fires when control is released.
	- The Super has SuperConfig.MaxHP. Each Killer hit costs KillerHitDamage, grounds it
	  (flight lock, flight energy 0) and slows it briefly. The form lasts
	  FormDurationSeconds (SuperEndsAt); then the Chosen reverts to a normal survivor.
	- Abilities (SuperAbility remote, server-validated, cooldowns only): LMB Homing Strike
	  (needs line of sight), Q Chaos Burst, E Aura Dash (ground only, short
	  invulnerability); [C] Chaos Overdrive comes through AbilityManager.
	- Signature moves (Shared/Util/SuperMoves): Legendary+ forms put their own move on
	  [C] in place of Chaos Overdrive (Sonic Barrage, Homing Chain, Overload, Telekinetic
	  Hold), Q stays Chaos Burst; Overdrive copies the Killer's kit onto Q (Primary) and
	  C (Secondary). See UseMove.
	- Every Super stun gives the Killer KillerStunImmunitySeconds of stun immunity
	  (StunImmuneUntil) after it ends.
	- Referee (every tick): finale clock, flight energy and altitude cap (snap-down plus
	  SuperFlightLockedUntil), log-only speed telemetry, and a pulsing aura of the Super
	  for the Killer (AuraReveal).

	Scenario A, Evacuation (teammates alive): two portals open. The Killer cannot die;
	  Super attacks stun (KillerStunSeconds) and knock him back. Teammates escape through
	  the portals; the Super player may only exit last. If the Super's HP runs out, the
	  Chosen reverts to a normal survivor.
	Scenario B, Duel (the Super is the last survivor in play and nobody escaped): portals
	  lock, the Killer gets an HP bar (DuelMaxHP) and becomes killable, and the form lasts
	  at least DuelMinSeconds from the duel start. Killer HP 0 -> survivors win; Super HP
	  0 -> the Super is eliminated, Killer wins. If the form times out, the portals reopen,
	  the scenario returns to Evacuation and the Chosen reverts to a normal survivor.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)
local HealthSystem = require(script.Parent.HealthSystem)
local StyleApplier = require(script.Parent.StyleApplier)
local SuperMoves = require(ReplicatedStorage.Shared.Util.SuperMoves)
local FlightRules = require(ReplicatedStorage.Shared.Util.FlightRules)

type SuperAbility = GameConfigs.SuperAbility
type SuperMoveConfig = GameConfigs.SuperMoveConfig

export type Scenario = "Evacuation" | "Duel"
export type DuelWinner = "Survivors" | "Killer"

export type ShowdownContext = {
	Killer: Player?,
	KillerId: string,
	Survivors: { Player },
	Health: HealthSystem.HealthSystem,
	GetSuperMorph: (Player) -> string?,
	GetSuperHero: (Player) -> string?, -- hero id of the Chosen's style (cutscene lookup)
	-- Respawns a reverted Super as a normal survivor at `cframe` (accessories included).
	RestoreNormal: (Player, CFrame) -> (),
	GetRecipients: () -> { Player },
	-- False while a match event (Signal Jam) turns aura reveals off.
	AurasEnabled: () -> boolean,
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
local MovementConfig = GameConfigs.Movement
local TICK_SECONDS = 0.2
local AWAKEN_WINDOW_SECONDS = 5.0
local TRANSFORM_CURL_SECONDS = 1.75
local TRANSFORM_REVEAL_SECONDS = 0.65
local TRANSFORM_LIFT_STUDS = 7.0
-- Referee detection details (balance values live in GameConfigs.Super / Movement).
local AIRBORNE_SLACK_STUDS = 1.5 -- root height above standing height that counts as airborne
local GROUND_PROBE_EXTRA_STUDS = 40 -- the ground probe reaches this far below the altitude cap
local GROUND_PROBE_THICKNESS = 0.2
local ALTITUDE_STRIKE_TICKS = 2 -- ticks in a row over the cap before a snap-down
local LAUNCH_CLIMB_FACTOR = 1.5 -- rising faster than flight climb x this is a launch (spring)
local FALLING_SPEED = 20 -- sinking faster than this is a fall (e.g. off a high deck), not a hover
local SPEED_WINDOW_SECONDS = 1.0 -- speed telemetry window; also throttles snap-down logs
local SPEED_TELEPORT_STUDS = 25 -- a longer one-tick move is a respawn or teleport, not running
local R6_LEG_HEIGHT = 2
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
	"SuperEndsAt",
	"SuperFlightEnergy",
	"SuperFlightLockedUntil",
	"SuperHiddenUntil",
	"SuperStealthUntil",
	"SuperShellUntil",
	"SuperEclipseUntil",
	"SuperOverloadUntil",
}
local KILLER_ATTRIBUTES = { "StunnedUntil", "StunImmuneUntil", "DuelHP", "DuelMaxHP" }

local ShowdownCombat = {}
ShowdownCombat.__index = ShowdownCombat

type ShowdownFields = {
	ScenarioChanged: Signal.Signal<Scenario>,
	-- (player, wasSuper)
	SurvivorEscaped: Signal.Signal<Player, boolean>,
	DuelFinished: Signal.Signal<DuelWinner>,
	-- (player) the Super lost all HP during the evacuation, or its form timed out, and reverted
	SuperReverted: Signal.Signal<Player>,
	-- (player) the reveal released control; the form clock (SuperEndsAt) is running
	SuperAwakened: Signal.Signal<Player>,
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
	-- Referee state. Deadlines: _superEndsAt uses serverNow(); _exemptUntil, _auraPulseAt
	-- and _refereeLogAt use os.clock().
	_superEndsAt: number, -- end of the Super form; 0 = form clock not running
	_flightEnergy: number, -- seconds of flight left
	_flightProfileKey: string, -- FlightRules profile the meter belongs to (Aerial Supers fly longer)
	_publishedEnergy: number, -- last SuperFlightEnergy attribute value (-1 = none)
	_airborneFor: number,
	_groundedFor: number,
	_overCapTicks: number,
	_exemptUntil: number, -- no altitude-cap or speed checks before this
	_auraPulseAt: number, -- next Killer aura pulse
	_refereeLogAt: number,
	_lastSamplePos: Vector3?,
	_lastValidPos: Vector3?,
	_speedWinDist: number,
	_speedWinTime: number,
	_speedWinAllowed: number,
	-- Signature / copied moves (os.clock() deadlines).
	_moveBusyUntil: number, -- a multi-step move (strike series, pounce) is running
	_damageBoostUntil: number, -- Eclipse copy: duel damage x EclipseDamageMultiplier
	_stealthUntil: number, -- Stealth copy: no Killer aura pulses
	_snares: { { Position: Vector3, Radius: number, ExpiresAt: number, Id: number } },
	_snareSeq: number,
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

-- Root height above the floor while the character stands.
local function standingHeight(humanoid: Humanoid, root: BasePart): number
	local legs = if humanoid.RigType == Enum.HumanoidRigType.R6 then R6_LEG_HEIGHT else humanoid.HipHeight
	return legs + root.Size.Y / 2
end

-- Sets a serverNow() deadline attribute unless the current one runs longer.
local function extendDeadline(instance: Instance, name: string, untilTime: number)
	local existing = instance:GetAttribute(name)
	if type(existing) ~= "number" or untilTime > existing then
		instance:SetAttribute(name, untilTime)
	end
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
		SuperAwakened = Signal.new(),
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
		_superEndsAt = 0,
		_flightEnergy = MovementConfig.SuperFlightEnergySeconds,
		_flightProfileKey = "",
		_publishedEnergy = -1,
		_airborneFor = 0,
		_groundedFor = 0,
		_overCapTicks = 0,
		_exemptUntil = 0,
		_auraPulseAt = 0,
		_refereeLogAt = 0,
		_lastSamplePos = nil,
		_lastValidPos = nil,
		_speedWinDist = 0,
		_speedWinTime = 0,
		_speedWinAllowed = 0,
		_moveBusyUntil = 0,
		_damageBoostUntil = 0,
		_stealthUntil = 0,
		_snares = {},
		_snareSeq = 0,
	} :: ShowdownFields, ShowdownCombat)
end

-- Characters, the Studio dummy and non-collidable parts are ignored. Water counts as a
-- surface unless `ignoreWater` is set.
function ShowdownCombat._worldRayParams(self: ShowdownCombat, ignoreWater: boolean): RaycastParams
	local ignore: { Instance } = {}
	for _, player in self._context.GetRecipients() do
		local character = player.Character
		if character ~= nil then
			table.insert(ignore, character)
		end
	end
	local killer = self._context.Killer
	local killerCharacter = if killer then killer.Character else nil
	if killerCharacter ~= nil then
		table.insert(ignore, killerCharacter)
	end
	local dummy = workspace:FindFirstChild("StudioTestDummy")
	if dummy ~= nil then
		table.insert(ignore, dummy)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	params.IgnoreWater = ignoreWater
	return params
end

-- Root height above the highest surface (water included) under the root's footprint,
-- and that hit. Returns math.huge and nil when nothing is within `maxDistance` below.
function ShowdownCombat._probeGround(self: ShowdownCombat, root: BasePart, maxDistance: number): (number, RaycastResult?)
	local width = math.max(root.Size.X, root.Size.Z)
	local hit = workspace:Blockcast(
		CFrame.new(root.Position),
		Vector3.new(width, GROUND_PROBE_THICKNESS, width),
		Vector3.new(0, -maxDistance, 0),
		self:_worldRayParams(false)
	)
	if hit == nil then
		return math.huge, nil
	end
	return root.Position.Y - hit.Position.Y, hit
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

-- Publishes the form deadline on the Super and on workspace (serverNow() time base).
function ShowdownCombat._publishSuperClock(self: ShowdownCombat)
	local super = self._super
	if super ~= nil and super.Parent ~= nil then
		super:SetAttribute("SuperEndsAt", self._superEndsAt)
	end
	workspace:SetAttribute("SuperEndsAt", self._superEndsAt)
end

function ShowdownCombat._clearSuperClock(self: ShowdownCombat)
	self._superEndsAt = 0
	local super = self._super
	if super ~= nil and super.Parent ~= nil then
		super:SetAttribute("SuperEndsAt", nil)
	end
	workspace:SetAttribute("SuperEndsAt", nil)
end

-- Publishes SuperFlightEnergy (seconds left, rounded to 0.1) when the value changes.
function ShowdownCombat._publishFlightEnergy(self: ShowdownCombat)
	local super = self._super
	if super == nil or super.Parent == nil then
		return
	end
	local rounded = math.floor(self._flightEnergy * 10 + 0.5) / 10
	if rounded ~= self._publishedEnergy then
		self._publishedEnergy = rounded
		super:SetAttribute("SuperFlightEnergy", rounded)
	end
end

function ShowdownCombat._revertSuper(self: ShowdownCombat)
	local super = self._super
	if super == nil or not self._superActive then
		return
	end
	self._superActive = false
	self:_clearSuperClock()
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
			self:_clearSuperClock()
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

-- serverNow() time when the Super form ends; 0 when no form clock is running.
function ShowdownCombat.GetSuperEndsAt(self: ShowdownCombat): number
	return self._superEndsAt
end

-- The Killer hit the Super (unless invulnerable from a recent hit, the reveal or a dash):
-- KillerHitDamage HP, then the Super is grounded (energy 0, flight lock) and slowed.
function ShowdownCombat.OnKillerHitSuper(self: ShowdownCombat)
	local now = os.clock()
	local target = self._super
	local targetRoot = if target ~= nil then getRoot(target) else nil
	if not self._superActive then
		return
	end
	if now < self._invulnerableUntil then
		-- Still in its i-frames: show that the swing connected but did nothing.
		if targetRoot ~= nil and target ~= nil then
			self:_broadcast("SuperHitBlocked", targetRoot.Position, { VictimUserId = target.UserId })
		end
		return
	end
	self._invulnerableUntil = now + SuperConfig.HitInvulnerableSeconds
	self:_changeRings(-SuperConfig.KillerHitDamage)

	-- Everyone sees the Super take the hit (impact, damage number, flash); the Killer also
	-- gets the normal hit feedback (splash, laugh) and the Super's camera kicks.
	if targetRoot ~= nil and target ~= nil then
		local killer = self._context.Killer
		self:_broadcast("SuperDamaged", targetRoot.Position, {
			VictimUserId = target.UserId,
			Damage = SuperConfig.KillerHitDamage,
			HP = self._rings,
			MaxHP = SuperConfig.MaxHP,
		})
		self:_broadcast("SurvivorHit", targetRoot.Position, {
			VictimUserId = target.UserId,
			KillerUserId = if killer ~= nil then killer.UserId else 0,
			KillerId = self._context.KillerId,
		})
	end

	local super = self._super
	if not self._superActive or self._finished or super == nil or super.Parent == nil then
		return
	end
	local t = serverNow()
	self._flightEnergy = 0
	self:_publishFlightEnergy()
	extendDeadline(super, "SuperFlightLockedUntil", t + SuperConfig.KillerHitFlightLockSeconds)
	super:SetAttribute("SlowedUntil", t + SuperConfig.KillerHitSlowSeconds)
	super:SetAttribute("SlowMultiplier", SuperConfig.KillerHitSlowMultiplier)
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
	-- Stun immunity: after a Super stun ends the Killer cannot be stunned again for
	-- KillerStunImmunitySeconds. Hits during that window still knock back (weaker) and
	-- still deal duel damage.
	local now = serverNow()
	local immuneUntil = killer:GetAttribute("StunImmuneUntil")
	local immune = type(immuneUntil) == "number" and now < immuneUntil
	if not immune and stunSeconds > 0 then
		local stunUntil = now + stunSeconds
		local existing = killer:GetAttribute("StunnedUntil")
		if type(existing) == "number" and existing > stunUntil then
			stunUntil = existing
		else
			killer:SetAttribute("StunnedUntil", stunUntil)
		end
		killer:SetAttribute("StunImmuneUntil", stunUntil + SuperConfig.KillerStunImmunitySeconds)
	end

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
		if immune then
			kbSpeed *= SuperConfig.ImmuneKnockbackMultiplier
		end
		Remotes.Events.ApplyKnockback:FireClient(killer, direction * kbSpeed + Vector3.new(0, 25, 0))
		for _, recipient in self._context.GetRecipients() do
			if recipient.Parent ~= nil then
				Remotes.Events.GameVFX:FireClient(recipient, "SuperHit", killerRoot.Position)
			end
		end
	end

	if self._scenario == "Duel" then
		local multiplier = if os.clock() < self._damageBoostUntil then SuperConfig.OverdriveCopy.EclipseDamageMultiplier else 1
		self:_damageKiller(duelDamage * multiplier)
	end
end

-- Duel only: takes HP off the Killer (no stun or knockback).
function ShowdownCombat._damageKiller(self: ShowdownCombat, amount: number)
	if self._scenario ~= "Duel" or self._finished or amount <= 0 then
		return
	end
	self._killerHP = math.max(0, self._killerHP - amount)
	self:_publishDuel()
	if self._killerHP <= 0 then
		self:_finish("Survivors")
	end
end

-- Root of what the Super fights: the Killer, or the Studio test dummy when there is no Killer.
function ShowdownCombat._targetRoot(self: ShowdownCombat): BasePart?
	local killer = self._context.Killer
	if killer ~= nil then
		return getRoot(killer)
	end
	local d = workspace:FindFirstChild("StudioTestDummy") -- Studio / admin tests only
	if d ~= nil and d:IsA("Model") then
		local dr = d:FindFirstChild("HumanoidRootPart")
		if dr ~= nil and dr:IsA("BasePart") then
			return dr
		end
	end
	return nil
end

-- A Super hit on the target: stun + knockback (+ duel damage) on the Killer, or HP off the dummy.
function ShowdownCombat._strikeTarget(self: ShowdownCombat, fromPos: Vector3, damage: number)
	if self._context.Killer ~= nil then
		self:_hitKiller(fromPos, damage)
		return
	end
	local dummyRoot = self:_targetRoot()
	local dummy = if dummyRoot then dummyRoot.Parent else nil
	if dummyRoot == nil or dummy == nil then
		return
	end
	local bHum = dummy:FindFirstChildOfClass("Humanoid")
	if bHum ~= nil then
		bHum.Health = math.max(0, bHum.Health - damage)
		local lbl = dummy:FindFirstChild("DummyStatusLabel", true)
		if lbl ~= nil and lbl:IsA("TextLabel") then
			lbl.Text = string.format("DUMMY BOT  %d / %d HP", math.ceil(bHum.Health), math.ceil(bHum.MaxHealth))
		end
	end
	self:_broadcast("SuperHit", dummyRoot.Position, nil)
end

function ShowdownCombat._broadcast(self: ShowdownCombat, effect: string, position: Vector3, data: { [string]: any }?)
	for _, recipient in self._context.GetRecipients() do
		if recipient.Parent ~= nil then
			Remotes.Events.GameVFX:FireClient(recipient, effect, position, data)
		end
	end
end

function ShowdownCombat._useAbility(self: ShowdownCombat, player: Player, ability: SuperAbility)
	if not self:IsSuper(player) or self._finished or os.clock() < self._moveBusyUntil then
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
	local killerRoot = self:_targetRoot()
	local distance = if killerRoot then (killerRoot.Position - root.Position).Magnitude else math.huge

	local function applyTargetHit(fromPos: Vector3, damage: number)
		self:_strikeTarget(fromPos, damage)
	end

	if ability == "HomingStrike" then
		-- The client dashes at 140 studs/s and fires on impact; a Reliable RemoteEvent can outrun
		-- client-owned character physics replication by 1-4 ticks, so if the player is within valid
		-- lock-on range, watch briefly (0.45s) for their replicated root to arrive within HitRange.
		-- A hit also needs a clear line of sight (characters and non-collidable parts ignored).
		self._cooldowns[ability] = now + SuperConfig.HomingStrikeCooldownSeconds
		self._exemptUntil = math.max(self._exemptUntil, now + SuperConfig.SpeedCheckExemptSeconds)
		-- Pose only (the client draws the dash itself): everyone sees the flying kick.
		self:_broadcast("SuperHomingStrike", root.Position, { UserId = player.UserId })
		local losParams = self:_worldRayParams(true)
		local function clearLine(from: Vector3, to: Vector3): boolean
			return workspace:Raycast(from, to - from, losParams) == nil
		end
		if killerRoot ~= nil and distance <= SuperConfig.HomingStrikeHitRange then
			if clearLine(root.Position, killerRoot.Position) then
				applyTargetHit(root.Position, SuperConfig.HomingStrikeDuelDamage)
			end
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
				local curTarget = self:_targetRoot()
				if curRoot == nil or curTarget == nil or curTarget.Parent == nil then
					if conn ~= nil then
						conn:Disconnect()
					end
					return
				end
				if
					(curTarget.Position - curRoot.Position).Magnitude <= SuperConfig.HomingStrikeHitRange
					and clearLine(curRoot.Position, curTarget.Position)
				then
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
		-- Ground only: the root may be at most AuraDashMaxGroundGap above standing height.
		local character = player.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		if humanoid == nil then
			return
		end
		local maxHeight = standingHeight(humanoid, root) + SuperConfig.AuraDashMaxGroundGap
		local height = self:_probeGround(root, maxHeight)
		if height > maxHeight then
			return
		end
		self._cooldowns[ability] = now + SuperConfig.AuraDashCooldownSeconds
		self._exemptUntil = math.max(self._exemptUntil, now + SuperConfig.SpeedCheckExemptSeconds)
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
-- Signature moves (Legendary+ Supers) and Overdrive's copies of the Killer kit
-- (GameConfigs.Super.Signatures / OverdriveCopy, picked by Shared/Util/SuperMoves)
--------------------------------------------------------------------------------

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- True when nothing solid is between the two points (characters ignored).
function ShowdownCombat._clearLine(self: ShowdownCombat, from: Vector3, to: Vector3): boolean
	return workspace:Raycast(from, to - from, self:_worldRayParams(true)) == nil
end

function ShowdownCombat._moveFor(self: ShowdownCombat, player: Player, slot: SuperMoves.Slot): SuperMoveConfig?
	local heroId = self._context.GetSuperHero(player)
	if heroId == nil then
		return nil
	end
	local killer = self._context.Killer
	local form = if killer then killer:GetAttribute("MimicForm") else nil
	return SuperMoves.Get(heroId, slot, self._context.KillerId, if type(form) == "string" then form else nil)
end

-- Stuns the Killer for `seconds` (Ancient X resists, Unstoppable Shell mostly ignores it,
-- and the usual stun immunity applies). Returns false when only a slow landed.
function ShowdownCombat._stunKiller(self: ShowdownCombat, seconds: number): boolean
	local killer = self._context.Killer
	if killer == nil or killer.Parent == nil then
		return false
	end
	local now = serverNow()
	if self._context.KillerId == "AncientX" then
		seconds *= (1 - GameConfigs.Passives.HeavyPresence.StunResistance)
	end
	local unstoppable = killer:GetAttribute("UnstoppableUntil")
	if type(unstoppable) == "number" and now < unstoppable then
		seconds *= 0.35
	end
	local immuneUntil = killer:GetAttribute("StunImmuneUntil")
	if type(immuneUntil) == "number" and now < immuneUntil then
		killer:SetAttribute("SlowedUntil", now + seconds)
		killer:SetAttribute("SlowMultiplier", 0.5)
		return false
	end
	local existing = killer:GetAttribute("StunnedUntil")
	local stunUntil = math.max(now + seconds, if type(existing) == "number" then existing else 0)
	killer:SetAttribute("StunnedUntil", stunUntil)
	killer:SetAttribute("StunImmuneUntil", stunUntil + SuperConfig.KillerStunImmunitySeconds)
	return true
end

local function setSpeedBuff(player: Player, seconds: number, multiplier: number)
	player:SetAttribute("SpeedBuffUntil", serverNow() + seconds)
	player:SetAttribute("SpeedBuffMultiplier", multiplier)
end

-- A series of strikes on the target from different sides. The Super is hidden and
-- anchored while it runs and lands behind the target at the end.
function ShowdownCombat._moveStrikes(self: ShowdownCombat, player: Player, root: BasePart, move: SuperMoveConfig): boolean
	local target = self:_targetRoot()
	local range = move.Range or 40
	if target == nil or (target.Position - root.Position).Magnitude > range then
		return false
	end
	if not self:_clearLine(root.Position, target.Position) then
		return false
	end
	local strikes = math.max(1, move.Strikes or 1)
	local interval = move.IntervalSeconds or 0.25
	local total = strikes * interval + 0.3
	local now = os.clock()
	self._moveBusyUntil = now + total
	self._invulnerableUntil = math.max(self._invulnerableUntil, now + total + 0.4)
	self._exemptUntil = math.max(self._exemptUntil, now + total + SuperConfig.SpeedCheckExemptSeconds)
	player:SetAttribute("SuperHiddenUntil", serverNow() + total)
	root.Anchored = true
	root.AssemblyLinearVelocity = Vector3.zero
	local away = flat(root.Position - target.Position)
	local baseAngle = if away.Magnitude > 0.1 then math.atan2(away.X, away.Z) else 0
	local damage = move.DuelDamage or 8
	local visual = move.Visual or "Streak"
	self:_broadcast("HeroAbility", root.Position, {
		AbilityId = move.Id,
		Sfx = "ABL_Awaken",
		Color = move.Color,
		Range = 10,
		UserId = player.UserId,
	})
	task.spawn(function()
		local lastDir = Vector3.new(math.sin(baseAngle), 0, math.cos(baseAngle))
		for i = 1, strikes do
			if not self._running or self._finished or not self:IsSuper(player) then
				break
			end
			local t = self:_targetRoot()
			local r = getRoot(player)
			if t == nil or r == nil then
				break
			end
			-- Each strike comes from a new side (golden-angle steps around the target).
			local angle = baseAngle + (i - 1) * 2.4
			local dir = Vector3.new(math.sin(angle), 0, math.cos(angle))
			local height = if visual == "SpinBall" then 9 else 2.5 + (i % 3) * 2.2
			local from = t.Position + dir * 11 + Vector3.new(0, height, 0)
			local to = t.Position - dir * 9 + Vector3.new(0, 1.5, 0)
			r.CFrame = CFrame.lookAt(to, to - dir)
			self:_broadcast("SuperStrike", t.Position, {
				From = from,
				To = to,
				Color = move.Color,
				Visual = visual,
				UserId = player.UserId,
				Index = i,
			})
			self:_strikeTarget(from, damage)
			lastDir = dir
			task.wait(interval)
		end
		local r = getRoot(player)
		if r ~= nil and player.Parent ~= nil then
			local t = self:_targetRoot()
			local base = if t ~= nil then t.Position else r.Position
			local land = base - lastDir * 8 + Vector3.new(0, 1.5, 0)
			-- Do not land inside a wall.
			local hit = workspace:Raycast(base, land - base, self:_worldRayParams(true))
			if hit ~= nil then
				land = hit.Position + hit.Normal * 2.5
			end
			r.CFrame = CFrame.lookAt(land, Vector3.new(base.X, land.Y, base.Z))
			r.Anchored = false
			r.AssemblyLinearVelocity = Vector3.zero
			player:SetAttribute("SuperHiddenUntil", nil)
		end
		self._moveBusyUntil = 0
	end)
	return true
end

-- Charge, a release burst, then a damaging field that follows the Super.
function ShowdownCombat._moveOverload(self: ShowdownCombat, player: Player, root: BasePart, move: SuperMoveConfig): boolean
	local charge = move.ChargeSeconds or 0.8
	local fieldSeconds = move.DurationSeconds or 4
	local radius = move.Range or 18
	local tickSeconds = move.TickSeconds or 0.5
	local t0 = serverNow()
	player:SetAttribute("SlowedUntil", t0 + charge)
	player:SetAttribute("SlowMultiplier", 0.5)
	player:SetAttribute("SuperOverloadUntil", t0 + charge + fieldSeconds)
	self:_broadcast("SuperOverload", root.Position, {
		UserId = player.UserId,
		Color = move.Color,
		Radius = radius,
		ChargeSeconds = charge,
		FieldSeconds = fieldSeconds,
	})
	task.spawn(function()
		task.wait(charge)
		if not self._running or self._finished or not self:IsSuper(player) then
			return
		end
		local r = getRoot(player)
		if r == nil then
			return
		end
		self:_broadcast("HeroAbility", r.Position, {
			AbilityId = move.Id,
			Sfx = "ABL_Awaken",
			Color = move.Color,
			Range = radius,
			UserId = player.UserId,
		})
		local t = self:_targetRoot()
		if t ~= nil and (t.Position - r.Position).Magnitude <= radius then
			self:_strikeTarget(r.Position, move.DuelDamage or 12)
		end
		local endsAt = os.clock() + fieldSeconds
		while os.clock() < endsAt do
			task.wait(tickSeconds)
			if not self._running or self._finished or not self:IsSuper(player) then
				break
			end
			local cur = getRoot(player)
			local tgt = self:_targetRoot()
			if cur ~= nil and tgt ~= nil and (tgt.Position - cur.Position).Magnitude <= radius then
				local killer = self._context.Killer
				local damage = move.TickDuelDamage or 4
				if killer ~= nil then
					killer:SetAttribute("SlowedUntil", serverNow() + tickSeconds + 0.15)
					killer:SetAttribute("SlowMultiplier", move.SlowMultiplier or 0.6)
					self:_damageKiller(damage)
				else
					self:_strikeTarget(cur.Position, damage)
				end
				self:_broadcast("SuperOverloadTick", tgt.Position, { Color = move.Color })
			end
		end
		if player.Parent ~= nil then
			player:SetAttribute("SuperOverloadUntil", nil)
		end
	end)
	return true
end

-- Telegraph, then the Killer is lifted and held in place.
function ShowdownCombat._moveHold(self: ShowdownCombat, player: Player, root: BasePart, move: SuperMoveConfig): boolean
	local target = self:_targetRoot()
	local range = move.Range or 42
	if target == nil or (target.Position - root.Position).Magnitude > range then
		return false
	end
	if not self:_clearLine(root.Position, target.Position) then
		return false
	end
	local telegraph = move.TelegraphSeconds or 0.4
	local hold = move.HoldSeconds or 1
	self:_broadcast("SuperHold", target.Position, {
		Phase = "Telegraph",
		Duration = telegraph,
		Color = move.Color,
		UserId = player.UserId,
	})
	task.delay(telegraph, function()
		if not self._running or self._finished or not self:IsSuper(player) then
			return
		end
		local r = getRoot(player)
		local t = self:_targetRoot()
		if r == nil or t == nil or (t.Position - r.Position).Magnitude > range * 1.25 then
			return
		end
		local killer = self._context.Killer
		if killer ~= nil then
			if self:_stunKiller(hold) then
				Remotes.Events.ApplyKnockback:FireClient(killer, Vector3.new(0, 22, 0))
			end
			self:_damageKiller(move.DuelDamage or 10)
		else
			self:_strikeTarget(r.Position, move.DuelDamage or 10)
		end
		self:_broadcast("SuperHold", t.Position, {
			Phase = "Hold",
			Duration = hold,
			Color = move.Color,
			UserId = player.UserId,
		})
	end)
	return true
end

-- Copy of a stealth ability: hidden from the Killer (no aura pulses either) and faster.
function ShowdownCombat._moveStealth(self: ShowdownCombat, player: Player, root: BasePart, move: SuperMoveConfig): boolean
	local duration = move.DurationSeconds or 4
	self._stealthUntil = os.clock() + duration
	player:SetAttribute("SuperStealthUntil", serverNow() + duration)
	setSpeedBuff(player, duration, move.SpeedMultiplier or 1.12)
	self._exemptUntil = math.max(self._exemptUntil, os.clock() + SuperConfig.SpeedCheckExemptSeconds)
	self:_broadcast("SuperStealth", root.Position, {
		UserId = player.UserId,
		Color = move.Color,
		Duration = duration,
	})
	return true
end

-- Copy of a spin / lunge: a speed burst that hits the target on contact.
function ShowdownCombat._moveSpinRush(self: ShowdownCombat, player: Player, root: BasePart, move: SuperMoveConfig): boolean
	local duration = move.DurationSeconds or 2
	setSpeedBuff(player, duration, move.SpeedMultiplier or 1.4)
	self._exemptUntil = math.max(self._exemptUntil, os.clock() + duration + SuperConfig.SpeedCheckExemptSeconds)
	self:_broadcast("SuperSpinRush", root.Position, {
		UserId = player.UserId,
		Color = move.Color,
		Duration = duration,
	})
	local endsAt = os.clock() + duration
	local conn: RBXScriptConnection? = nil
	conn = RunService.Heartbeat:Connect(function()
		local r = getRoot(player)
		local t = self:_targetRoot()
		local stop = os.clock() > endsAt or not self._running or self._finished or not self:IsSuper(player) or r == nil
		if not stop and r ~= nil and t ~= nil then
			local offset = t.Position - r.Position
			if flat(offset).Magnitude <= 6 and math.abs(offset.Y) <= 6 then
				self:_strikeTarget(r.Position, move.DuelDamage or 14)
				local back = flat(r.Position - t.Position)
				local dir = if back.Magnitude > 0.1 then back.Unit else Vector3.zAxis
				Remotes.Events.ApplyKnockback:FireClient(player, dir * 40 + Vector3.new(0, 20, 0))
				player:SetAttribute("SpeedBuffUntil", nil)
				stop = true
			end
		end
		if stop and conn ~= nil then
			conn:Disconnect()
			conn = nil
		end
	end)
	if conn ~= nil then
		table.insert(self._connections, conn)
	end
	return true
end

-- Copy of Black Sun Pounce: a leap forward and a slam shockwave on landing.
function ShowdownCombat._movePounce(self: ShowdownCombat, player: Player, root: BasePart, move: SuperMoveConfig): boolean
	local radius = move.Range or 15
	local look = flat(root.CFrame.LookVector)
	local t = self:_targetRoot()
	if t ~= nil and (t.Position - root.Position).Magnitude <= 40 then
		look = flat(t.Position - root.Position)
	end
	local dir = if look.Magnitude > 0.1 then look.Unit else Vector3.new(0, 0, -1)
	self._exemptUntil = math.max(self._exemptUntil, os.clock() + 1.2 + SuperConfig.SpeedCheckExemptSeconds)
	self._moveBusyUntil = os.clock() + 0.8
	Remotes.Events.ApplyKnockback:FireClient(player, dir * 58 + Vector3.new(0, 46, 0))
	self:_broadcast("BlackSunPounce", root.Position, { UserId = player.UserId })
	task.delay(0.75, function()
		self._moveBusyUntil = 0
		if not self._running or self._finished or not self:IsSuper(player) then
			return
		end
		local r = getRoot(player)
		if r == nil then
			return
		end
		self:_broadcast("BlackSunSlam", r.Position, { Radius = radius, UserId = player.UserId })
		self:_broadcast("HeroAbility", r.Position, {
			AbilityId = move.Id,
			Sfx = "ABL_Awaken",
			Color = move.Color,
			Range = radius,
			UserId = player.UserId,
		})
		local tgt = self:_targetRoot()
		if tgt ~= nil and (tgt.Position - r.Position).Magnitude <= radius then
			self:_strikeTarget(r.Position, move.DuelDamage or 18)
		end
	end)
	return true
end

-- Copy of Void Shockwave: a blast that hits and slows the Killer.
function ShowdownCombat._moveShockwave(self: ShowdownCombat, player: Player, root: BasePart, move: SuperMoveConfig): boolean
	local radius = move.Range or 26
	self:_broadcast("SuperShockwave", root.Position, { Radius = radius, Color = move.Color, UserId = player.UserId })
	self:_broadcast("HeroAbility", root.Position, {
		AbilityId = move.Id,
		Sfx = "ABL_Awaken",
		Color = move.Color,
		Range = radius,
		UserId = player.UserId,
	})
	local t = self:_targetRoot()
	if t ~= nil and (t.Position - root.Position).Magnitude <= radius then
		self:_strikeTarget(root.Position, move.DuelDamage or 16)
		local killer = self._context.Killer
		if killer ~= nil then
			killer:SetAttribute("SlowedUntil", serverNow() + (move.DurationSeconds or 3))
			killer:SetAttribute("SlowMultiplier", move.SlowMultiplier or 0.65)
		end
	end
	return true
end

-- Copy of Unstoppable Shell: Killer hits do nothing for a while.
function ShowdownCombat._moveShell(self: ShowdownCombat, player: Player, root: BasePart, move: SuperMoveConfig): boolean
	local duration = move.DurationSeconds or 4
	self._invulnerableUntil = math.max(self._invulnerableUntil, os.clock() + duration)
	player:SetAttribute("SuperShellUntil", serverNow() + duration)
	setSpeedBuff(player, duration, move.SpeedMultiplier or 1.1)
	self:_broadcast("HeroAbility", root.Position, {
		AbilityId = move.Id,
		Sfx = "ABL_Awaken",
		Color = move.Color,
		Range = 10,
		UserId = player.UserId,
	})
	return true
end

-- Copy of Stitch Snare: a trap that stuns the Killer when he steps on it.
function ShowdownCombat._moveSnare(self: ShowdownCombat, player: Player, root: BasePart, move: SuperMoveConfig): boolean
	local copy = SuperConfig.OverdriveCopy
	while #self._snares >= copy.MaxSnares do
		local old = table.remove(self._snares, 1)
		if old ~= nil then
			self:_broadcast("SuperSnare", old.Position, { Phase = "Remove", Id = old.Id })
		end
	end
	self._snareSeq += 1
	local ground = workspace:Raycast(root.Position, Vector3.new(0, -12, 0), self:_worldRayParams(false))
	local position = if ground ~= nil then ground.Position else root.Position - Vector3.new(0, 2.5, 0)
	local snare = {
		Position = position,
		Radius = move.Range or 6.5,
		ExpiresAt = os.clock() + copy.SnareLifetimeSeconds,
		Id = self._snareSeq,
	}
	table.insert(self._snares, snare)
	self:_broadcast("SuperSnare", position, {
		Phase = "Place",
		Id = snare.Id,
		Radius = snare.Radius,
		Lifetime = copy.SnareLifetimeSeconds,
		Color = move.Color,
		UserId = player.UserId,
	})
	return true
end

-- Copy of True Form: a stronger Super for a while (duel damage x EclipseDamageMultiplier).
function ShowdownCombat._moveEclipse(self: ShowdownCombat, player: Player, root: BasePart, move: SuperMoveConfig): boolean
	local duration = move.DurationSeconds or 8
	self._damageBoostUntil = os.clock() + duration
	player:SetAttribute("SuperEclipseUntil", serverNow() + duration)
	setSpeedBuff(player, duration, move.SpeedMultiplier or 1.12)
	self:_broadcast("HeroAbility", root.Position, {
		AbilityId = move.Id,
		Sfx = "ABL_Awaken",
		Color = Color3.fromRGB(150, 30, 70),
		Range = 14,
		UserId = player.UserId,
	})
	return true
end

-- Snare triggers and expiry (called from the referee loop).
function ShowdownCombat._tickMoves(self: ShowdownCombat)
	if #self._snares == 0 then
		return
	end
	local now = os.clock()
	local target = self:_targetRoot()
	for i = #self._snares, 1, -1 do
		local snare = self._snares[i]
		local triggered = false
		if target ~= nil and now < snare.ExpiresAt then
			local offset = target.Position - snare.Position
			triggered = flat(offset).Magnitude <= snare.Radius and math.abs(offset.Y) <= 6
		end
		if triggered or now >= snare.ExpiresAt then
			table.remove(self._snares, i)
			self:_broadcast("SuperSnare", snare.Position, { Phase = if triggered then "Trigger" else "Remove", Id = snare.Id })
			if triggered then
				local killer = self._context.Killer
				if killer ~= nil then
					self:_stunKiller(SuperConfig.OverdriveCopy.SnareStunSeconds)
					local super = self._super
					if super ~= nil and super.Parent ~= nil then
						Remotes.Events.AuraReveal:FireClient(super, killer.UserId, 4)
					end
				else
					self:_strikeTarget(snare.Position, 10)
				end
			end
		end
	end
end

local MOVE_RUNNERS: { [string]: (ShowdownCombat, Player, BasePart, SuperMoveConfig) -> boolean } = {
	Strikes = ShowdownCombat._moveStrikes,
	Overload = ShowdownCombat._moveOverload,
	Hold = ShowdownCombat._moveHold,
	Stealth = ShowdownCombat._moveStealth,
	SpinRush = ShowdownCombat._moveSpinRush,
	Pounce = ShowdownCombat._movePounce,
	Shockwave = ShowdownCombat._moveShockwave,
	Shell = ShowdownCombat._moveShell,
	Snare = ShowdownCombat._moveSnare,
	Eclipse = ShowdownCombat._moveEclipse,
}

-- Runs the Super's special move on `slot`. Returns (used, cooldownSeconds, errorCode).
function ShowdownCombat.UseMove(self: ShowdownCombat, player: Player, slot: SuperMoves.Slot): (boolean, number, string?)
	if not self:IsSuper(player) or self._finished or player:GetAttribute("SuperTransforming") == true then
		return false, 0, nil
	end
	local move = self:_moveFor(player, slot)
	if move == nil then
		return false, 0, nil
	end
	local now = os.clock()
	local key = `Move_{slot}`
	if now < (self._cooldowns[key] or 0) or now < self._moveBusyUntil then
		return false, 0, nil
	end
	local root = getRoot(player)
	local runner = MOVE_RUNNERS[move.Kind]
	if root == nil or root.Anchored or runner == nil then
		return false, 0, nil
	end
	if not runner(self, player, root, move) then
		return false, 0, "SuperNoTarget"
	end
	self._cooldowns[key] = now + move.CooldownSeconds
	return true, move.CooldownSeconds, nil
end

-- True when the Super's [slot] runs a special move instead of the standard one.
function ShowdownCombat.HasMove(self: ShowdownCombat, player: Player, slot: SuperMoves.Slot): boolean
	return self:_moveFor(player, slot) ~= nil
end

--------------------------------------------------------------------------------
-- Scenario & escapes
--------------------------------------------------------------------------------

function ShowdownCombat._startDuel(self: ShowdownCombat)
	if self._scenario == "Duel" then
		return
	end
	self._scenario = "Duel"
	-- The duel gets at least DuelMinSeconds before the form can time out. A duel that
	-- starts during the transform needs nothing here: the clock starts after it.
	if self._superEndsAt > 0 then
		self._superEndsAt = math.max(self._superEndsAt, serverNow() + SuperConfig.DuelMinSeconds)
		self:_publishSuperClock()
	end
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
								self:_clearSuperClock()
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
-- Referee: finale clock, flight, speed, Killer aura
--------------------------------------------------------------------------------

-- The Super form timed out. In a duel the portals reopen and the scenario returns to
-- Evacuation; then the Chosen reverts to a normal survivor.
function ShowdownCombat._expireSuper(self: ShowdownCombat)
	if not self._superActive or self._finished then
		return
	end
	self:_clearSuperClock()
	if self._scenario == "Duel" then
		self._scenario = "Evacuation"
		self:_setPortals("Open")
		self.ScenarioChanged:Fire("Evacuation")
	end
	self:_revertSuper()
end

-- Clears the flight and speed referee state (new form, or after the reveal).
function ShowdownCombat._resetReferee(self: ShowdownCombat)
	self._flightEnergy = MovementConfig.SuperFlightEnergySeconds
	self._flightProfileKey = ""
	self._publishedEnergy = -1
	self._airborneFor = 0
	self._groundedFor = 0
	self._overCapTicks = 0
	self._exemptUntil = 0
	self._auraPulseAt = 0
	self._lastSamplePos = nil
	self._lastValidPos = nil
	self._speedWinDist = 0
	self._speedWinTime = 0
	self._speedWinAllowed = 0
end

-- Runs every tick while the Super form is active (after the reveal). The character is
-- client-owned, so the server checks after the fact and corrects.
function ShowdownCombat._refereeSuper(self: ShowdownCombat, dt: number)
	local super = self._super
	if super == nil or not self._superActive or self._finished or super.Parent == nil then
		return
	end
	if super:GetAttribute("SuperTransforming") == true or self._superEndsAt <= 0 then
		return
	end

	-- 1. Finale clock.
	if serverNow() >= self._superEndsAt then
		self:_expireSuper()
		return
	end

	-- 2. Killer aura pulse (skipped while a match event turns auras off).
	local clock = os.clock()
	if clock >= self._auraPulseAt then
		self._auraPulseAt = clock + SuperConfig.KillerAuraPulseIntervalSeconds
		local killer = self._context.Killer
		if killer ~= nil and killer.Parent ~= nil and self._context.AurasEnabled() and clock >= self._stealthUntil then
			Remotes.Events.AuraReveal:FireClient(killer, super.UserId, SuperConfig.KillerAuraPulseSeconds)
		end
	end

	local character = super.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = getRoot(super)
	if humanoid == nil or root == nil or root.Anchored then
		return
	end

	-- Flight numbers for this Super (FlightRules: Twin Tail / Rabbit fly longer and faster).
	local profile = FlightRules.ForPlayer(super, serverNow())
	local maxEnergy = if profile ~= nil then profile.EnergySeconds else MovementConfig.SuperFlightEnergySeconds
	local climbSpeed = if profile ~= nil then profile.ClimbSpeed else MovementConfig.SuperFlightClimbSpeed
	local airSpeedMultiplier = if profile ~= nil then profile.AirSpeedMultiplier else 1
	local profileKey = if profile ~= nil then profile.Key else "Super"
	if profileKey ~= self._flightProfileKey then
		self._flightProfileKey = profileKey
		self._flightEnergy = maxEnergy
	end

	-- 3. Ground probe. Altitude is the root's height above the surface below (the same
	-- measure as SuperFlightMaxAltitude and the client's flight cap).
	local altitudeCap = if profile ~= nil then profile.MaxAltitude else MovementConfig.SuperFlightMaxAltitude
	local capTolerance = MovementConfig.SuperFlightAltitudeTolerance
	local standHeight = standingHeight(humanoid, root)
	local altitude, ground = self:_probeGround(root, altitudeCap + capTolerance + GROUND_PROBE_EXTRA_STUDS)
	local airborne = altitude > standHeight + AIRBORNE_SLACK_STUDS

	-- 4. Flight energy. Airtime drains it once the jump grace has passed (so normal jumps
	-- are free); ground time refills it after the refill delay.
	if airborne then
		self._groundedFor = 0
		self._airborneFor += dt
		local drain = math.min(dt, math.max(0, self._airborneFor - MovementConfig.SuperFlightServerGraceSeconds))
		self._flightEnergy = math.max(0, self._flightEnergy - drain)
	else
		self._airborneFor = 0
		self._groundedFor += dt
		if self._groundedFor >= MovementConfig.SuperFlightRefillDelaySeconds then
			self._flightEnergy = math.min(maxEnergy, self._flightEnergy + MovementConfig.SuperFlightRefillPerSecond * dt)
		end
	end
	self:_publishFlightEnergy()

	-- 5. Enforcement. A rise much faster than flight can climb is a launch (spring): its
	-- arc is exempt from the altitude cap and the speed check.
	local riseSpeed = root.AssemblyLinearVelocity.Y
	if riseSpeed > climbSpeed * LAUNCH_CLIMB_FACTOR then
		local arcSeconds = 2 * riseSpeed / math.max(workspace.Gravity, 1)
		self._exemptUntil = math.max(self._exemptUntil, clock + arcSeconds + SuperConfig.SpeedCheckExemptSeconds)
	end
	local exempt = clock < self._exemptUntil
	local snapY: number? = nil
	if ground ~= nil then
		if not exempt and riseSpeed > -FALLING_SPEED and altitude > altitudeCap + capTolerance then
			self._overCapTicks += 1
		else
			self._overCapTicks = 0
		end
		-- Out of energy and still in the air long after the client would have landed.
		-- Not exempt: no legal move keeps the Super up this long.
		local airtimeLimit = maxEnergy
			+ MovementConfig.SuperFlightServerGraceSeconds
			+ MovementConfig.SuperFlightServerSlackSeconds
		if self._overCapTicks >= ALTITUDE_STRIKE_TICKS then
			snapY = ground.Position.Y + altitudeCap
		elseif self._flightEnergy <= 0 and self._airborneFor > airtimeLimit then
			snapY = ground.Position.Y + standHeight
		end
	else
		self._overCapTicks = 0
	end
	if snapY ~= nil then
		local velocity = root.AssemblyLinearVelocity
		root.CFrame = CFrame.new(root.Position.X, snapY, root.Position.Z) * root.CFrame.Rotation
		root.AssemblyLinearVelocity = Vector3.new(velocity.X, math.min(velocity.Y, 0), velocity.Z)
		self._overCapTicks = 0
		self._lastSamplePos = nil
		extendDeadline(super, "SuperFlightLockedUntil", serverNow() + MovementConfig.SuperFlightLockSeconds)
		if clock >= self._refereeLogAt then
			self._refereeLogAt = clock + SPEED_WINDOW_SECONDS
			warn(
				string.format(
					"[ShowdownCombat] Super %s snapped down (altitude %.1f, airtime %.1fs, energy %.1fs)",
					super.Name,
					altitude,
					self._airborneFor,
					self._flightEnergy
				)
			)
		end
		return
	end

	-- 6. Speed telemetry over ~1 s windows of horizontal travel. Logs only unless
	-- SuperConfig.SpeedEnforce is on, which moves the Super back to the last valid sample.
	local position = root.Position
	local last = self._lastSamplePos
	self._lastSamplePos = position
	local step = if last ~= nil then Vector3.new(position.X - last.X, 0, position.Z - last.Z).Magnitude else math.huge
	if exempt or step > SPEED_TELEPORT_STUDS then
		self._speedWinDist = 0
		self._speedWinTime = 0
		self._speedWinAllowed = 0
		self._lastValidPos = position
		return
	end
	local now = serverNow()
	local multiplier = 1
	local buffUntil = super:GetAttribute("SpeedBuffUntil")
	local buffMultiplier = super:GetAttribute("SpeedBuffMultiplier")
	if type(buffUntil) == "number" and buffUntil > now and type(buffMultiplier) == "number" then
		multiplier *= math.max(buffMultiplier, 1)
	end
	local boostUntil = super:GetAttribute("SpeedBoostUntil")
	if type(boostUntil) == "number" and boostUntil > now then
		multiplier *= MovementConfig.SpeedBoostMultiplier
	end
	if airborne then
		multiplier *= airSpeedMultiplier
	end
	self._speedWinDist += step
	self._speedWinTime += dt
	self._speedWinAllowed += SuperConfig.SuperWalkSpeed * multiplier * SuperConfig.SpeedCheckTolerance * dt
	if self._speedWinTime < SPEED_WINDOW_SECONDS then
		return
	end
	local allowed = self._speedWinAllowed + SuperConfig.SpeedCheckSlackStuds
	if self._speedWinDist > allowed then
		warn(
			string.format(
				"[ShowdownCombat] Super %s moved %.0f studs in %.1fs (allowed %.0f)",
				super.Name,
				self._speedWinDist,
				self._speedWinTime,
				allowed
			)
		)
		local valid = self._lastValidPos
		if SuperConfig.SpeedEnforce and valid ~= nil then
			root.CFrame = CFrame.new(valid) * root.CFrame.Rotation
			self._lastSamplePos = valid
		end
	else
		self._lastValidPos = position
	end
	self._speedWinDist = 0
	self._speedWinTime = 0
	self._speedWinAllowed = 0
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
	-- Heroes with a transformation cutscene (GameConfigs.Super.TransformCutscenes) take longer.
	local heroId = self._context.GetSuperHero(chosen)
	local cutscene = if heroId ~= nil then SuperConfig.TransformCutscenes[heroId] else nil
	local curlSeconds = if cutscene then cutscene.CurlSeconds else TRANSFORM_CURL_SECONDS
	local revealSeconds = if cutscene then cutscene.RevealSeconds else TRANSFORM_REVEAL_SECONDS
	self._invulnerableUntil = os.clock() + curlSeconds + revealSeconds + 0.6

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
				Duration = curlSeconds,
				HeroId = heroId,
				Cutscene = cutscene ~= nil,
			})
		end
	end

	-- Beat 3 (1.75s -> 2.40s): Golden burst peak -> swap into Super Morph mid-air -> heroic SuperReveal pose -> release control!
	task.spawn(function()
		task.wait(curlSeconds)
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

		task.wait(revealSeconds)
		if chosen.Parent ~= nil then
			chosen:SetAttribute("SuperTransforming", nil)
			chosen:SetAttribute("SuperTransformPhase", nil)
			local finalRoot = getRoot(chosen)
			if finalRoot ~= nil then
				finalRoot.Anchored = false
				finalRoot.AssemblyLinearVelocity = Vector3.zero
			end
		end
		-- Control is back: start the form clock and the referee, then announce the Super.
		-- A duel that started during the transform still gets at least DuelMinSeconds.
		if self._running and not self._finished and self._superActive and self._super == chosen and chosen.Parent ~= nil then
			self:_resetReferee()
			local duration = SuperConfig.FormDurationSeconds
			if self._scenario == "Duel" then
				duration = math.max(duration, SuperConfig.DuelMinSeconds)
			end
			self._superEndsAt = serverNow() + duration
			self:_publishSuperClock()
			self:_publishFlightEnergy()
			self.SuperAwakened:Fire(chosen)
		end
		self:Evaluate()
	end)

	return true
end

-- While already Super, [C] unleashes Chaos Overdrive (cooldown only, no HP cost): a
-- shockwave of OverdriveRadius, brief invulnerability and a short speed buff.
-- [C] while Super. Returns (used, cooldownSeconds). Overdrive runs its copy of the
-- Killer's Secondary here instead of Chaos Overdrive.
function ShowdownCombat.TriggerSuperOverdrive(self: ShowdownCombat, player: Player): (boolean, number)
	if not self:IsSuper(player) or self._finished then
		return false, 0
	end
	if self:HasMove(player, "C") then
		local used, cooldown, err = self:UseMove(player, "C")
		if err ~= nil then
			Remotes.Events.AbilityFeedback:FireClient(player, { Key = "Hero_C", CooldownSeconds = 0, Error = err })
		end
		return used, cooldown
	end
	local now = os.clock()
	if now < (self._cooldowns["ChaosOverdrive"] or 0) or now < self._moveBusyUntil then
		return false, 0
	end
	local root = getRoot(player)
	if root == nil then
		return false, 0
	end
	self._cooldowns["ChaosOverdrive"] = now + SuperConfig.OverdriveCooldownSeconds
	self._invulnerableUntil = math.max(self._invulnerableUntil, now + SuperConfig.OverdriveInvulnerableSeconds)
	self._exemptUntil = math.max(self._exemptUntil, now + SuperConfig.OverdriveSpeedSeconds)
	player:SetAttribute("SpeedBuffUntil", serverNow() + SuperConfig.OverdriveSpeedSeconds)
	player:SetAttribute("SpeedBuffMultiplier", SuperConfig.OverdriveSpeedMultiplier)
	for _, recipient in self._context.GetRecipients() do
		if recipient.Parent ~= nil then
			Remotes.Events.GameVFX:FireClient(recipient, "HeroAbility", root.Position, {
				AbilityId = "ChaosOverdrive",
				Sfx = "ABL_Awaken",
				Color = Color3.fromRGB(255, 214, 54),
				Range = SuperConfig.OverdriveRadius,
				UserId = player.UserId,
			})
		end
	end
	local killer = self._context.Killer
	local killerRoot = if killer then getRoot(killer) else nil
	if killerRoot ~= nil and (killerRoot.Position - root.Position).Magnitude <= SuperConfig.OverdriveRadius then
		self:_hitKiller(root.Position, SuperConfig.OverdriveDuelDamage)
	end
	return true, SuperConfig.OverdriveCooldownSeconds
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
			if ability == "HomingStrike" or ability == "AuraDash" then
				self:_useAbility(player, ability :: SuperAbility)
			elseif ability == "SuperQ" or ability == "ChaosBurst" then
				-- [Q]: Overdrive's copied Primary, or Chaos Burst for everyone else.
				if self:HasMove(player, "Q") then
					local used, cooldown, err = self:UseMove(player, "Q")
					if used or err ~= nil then
						Remotes.Events.AbilityFeedback:FireClient(player, {
							Key = "Super_Q",
							CooldownSeconds = cooldown,
							Error = err,
						})
					end
				else
					self:_useAbility(player, "ChaosBurst")
				end
			end
		end)
	)

	self:Evaluate()

	task.spawn(function()
		while self._running do
			local elapsed = task.wait(TICK_SECONDS)
			if not self._running then
				break
			end
			-- A referee error must not stop the portal checks.
			local ok, err = pcall(self._refereeSuper, self, elapsed)
			if not ok then
				warn(`[ShowdownCombat] referee error: {err}`)
			end
			if not self._running then
				break
			end
			local okMoves, errMoves = pcall(self._tickMoves, self)
			if not okMoves then
				warn(`[ShowdownCombat] move tick error: {errMoves}`)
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
	self._superEndsAt = 0
	workspace:SetAttribute("SuperEndsAt", nil)

	self.ScenarioChanged:DisconnectAll()
	self.SurvivorEscaped:DisconnectAll()
	self.DuelFinished:DisconnectAll()
	self.SuperReverted:DisconnectAll()
	self.SuperAwakened:DisconnectAll()
end

return ShowdownCombat
