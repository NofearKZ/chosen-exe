--!strict
--[[
	AbilityManager (server, one instance per match)
	Server-authoritative Phase 2 ability, passive, and Bloodlust/Metamorphosis engine.

	5 Killers:
	  - OriginalX   Passive: Bloodlust (0-100%, +35% hit, +5%/s visible chase <=45st)
	                [Q] Crimson Pursuit (100% Bloodlust + LoS 15-65st -> 0.65s telegraph -> 3.8s homing flight; 1.4s fatigue on block/stun/wall/miss)
	                [R] God's Trickery (6s static stealth + illusory decoy + survivor ping)
	  - ClassicX    Passive: Spin Jump (high curled jump)
	                [Q] Crimson Spin (spinning crimson ball surge) / [R] Static Mirage (glitch decoy + stealth)
	  - CursedPlush Passive: Weightless Glide
	                [Q] Crimson Lunge (silent stealth glide surge) / [R] Stitch Snare (up to 3 snares)
	  - Mimic       Passive: Metamorphosis (live Disguise <-> TrueForm model & kit swap)
	                [Q] False Lunge (Disguise) / Black Sun Pounce (TrueForm)
	                [R] Black Sun Awakening (1.2s transform lock, 18s Beast duration or manual revert)
	  - AncientX    Passive: Heavy Presence (-35% stun duration, -30% knockback)
	                [Q] Void Shockwave (altar regression + slow) / [R] Unstoppable Shell

	11 Survivors:
	  - Speedster (Spin Jump), ModernSpeedster (Ring Boost >=10 rings, 2.5 rings/s),
	    Project50, Overdrive, Guardian (Counter Guard + Earthquake Slam),
	    Hammer (Piko Hammer Smash + Hammer Vault), Crocodile (Bass Drop + Scale Guard),
	    TwinTail (Propeller Lift + Ring Drop), Rabbit (Heal Pulse + Ear Glide),
	    Sol (Fire Tornado + Flame Dash), Psychic (Levitate + Psychic Hold).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local AltarSystem = require(script.Parent.AltarSystem)
local HealthSystem = require(script.Parent.HealthSystem)
local RingField = require(script.Parent.RingField)
local StyleApplier = require(script.Parent.StyleApplier)
local FlightReferee = require(script.Parent.FlightReferee)

type SurvivorClass = GameConfigs.SurvivorClass
type KillerAbilitySlot = GameConfigs.KillerAbilitySlot
type HeroAbilitySlot = GameConfigs.HeroAbilitySlot

export type AbilityContext = {
	Killer: Player?,
	KillerId: string,
	Survivors: { Player },
	HeroOf: { [Player]: string },
	ClassOf: { [Player]: SurvivorClass },
	Health: HealthSystem.HealthSystem,
	Altars: AltarSystem.AltarSystem,
	Rings: RingField.RingField?,
	GetRecipients: () -> { Player },
	IsSuper: (Player) -> boolean,
	CanUseAbilities: () -> boolean,
	AurasEnabled: () -> boolean,
	OnPursuitHit: ((Player) -> boolean)?,
	TriggerAwaken: ((Player) -> boolean)?,
	TriggerSuperOverdrive: ((Player) -> (boolean, number))?, -- (used, cooldownSeconds)
}

type Snare = {
	Part: Instance, -- the snare Model
	Position: Vector3,
	ExpiresAt: number,
	Radius: number,
	SlowMultiplier: number,
}

type PursuitState = {
	Target: Player?,
	TargetModel: Model?,
	Phase: "Telegraph" | "Flying",
	PhaseEndsAt: number,
	FlightEndsAt: number,
	Connection: RBXScriptConnection?,
}

local MAX_SNARES = 3
local SNARE_SLOW_SECONDS = 3.5
local TICK_SECONDS = 0.1
local PLAYER_ABILITY_ATTRIBUTES = {
	"KillerStealth",
	"SpeedBuffUntil",
	"SpeedBuffMultiplier",
	"SlowedUntil",
	"SlowMultiplier",
	"UnstoppableUntil",
	"EnergyShieldUntil",
	"EnergyShieldHits",
	"CounterGuardUntil",
	"LevitateUntil",
	"SpinJumpUntil",
	"SpinDashUntil",
	"RingBoostActive",
	"KillerBloodlust",
	"CrimsonPursuitState",
	"CrimsonPursuitTargetUserId",
	"MimicForm",
	"MimicBeastEndsAt",
	"MimicTransformingUntil",
	"TerrorRadiusMultiplier",
	"FlightUntil",
	"FlightWindow",
	"FlightLockedUntil",
}

local AbilityManager = {}
AbilityManager.__index = AbilityManager

type AbilityFields = {
	_context: AbilityContext,
	_cooldowns: { [string]: number }, -- "<userId>:<key>" -> os.clock()
	_stealthEndsAt: number,
	_stealthBonusOnAttack: boolean,
	_stealthSavedTransparencies: { [BasePart]: number },
	_snares: { Snare },
	_snareFolder: Folder,
	_decoyFolder: Folder,
	-- OriginalX Bloodlust & Crimson Pursuit
	_bloodlust: number,
	_pursuit: PursuitState?,
	-- Mimic Metamorphosis
	_mimicForm: "Disguise" | "TrueForm",
	_mimicBeastEndsAt: number,
	_mimicTransforming: boolean,
	-- ModernSpeedster Ring Boost drain accumulators
	_ringBoostActive: { [Player]: boolean },
	_ringDrainAccum: { [Player]: number },
	-- ClassicX stomp / Crimson Spin contact watch (one at a time)
	_classicContact: RBXScriptConnection?,
	-- Non-Super flight (Cursed Plush passive, Propeller Lift / Ear Glide windows)
	_flightReferee: FlightReferee.FlightReferee,
	_running: boolean,
	_destroyed: boolean,
}

export type AbilityManager = typeof(setmetatable({} :: AbilityFields, AbilityManager))

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

local function getRoot(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root ~= nil and root:IsA("BasePart") then root else nil
end

local function getLiveDummy(): (Model?, BasePart?, Humanoid?)
	local dummy = workspace:FindFirstChild("StudioTestDummy")
	if dummy == nil or not dummy:IsA("Model") then
		return nil, nil, nil
	end
	local dRoot = dummy:FindFirstChild("HumanoidRootPart")
	local dHum = dummy:FindFirstChildOfClass("Humanoid")
	if dRoot ~= nil and dRoot:IsA("BasePart") and dHum ~= nil and dHum.Health > 0 then
		return dummy, dRoot, dHum
	end
	return nil, nil, nil
end

local function horizontal(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function hasLineOfSight(origin: Vector3, targetPos: Vector3, ignoreInstances: { Instance }): boolean
	local diff = targetPos - origin
	if diff.Magnitude < 1.5 then
		return true
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = ignoreInstances
	-- Only solid geometry blocks sight: fog volumes, markers, decals-on-parts and other
	-- non-collidable decor must not hide a survivor.
	rp.RespectCanCollide = true
	rp.IgnoreWater = true
	local result = workspace:Raycast(origin, diff, rp)
	return result == nil
end

function AbilityManager.new(context: AbilityContext): AbilityManager
	local snareFolder = Instance.new("Folder")
	snareFolder.Name = "MatchSnares"
	snareFolder.Parent = workspace

	local decoyFolder = Instance.new("Folder")
	decoyFolder.Name = "MatchDecoys"
	decoyFolder.Parent = workspace

	local self = setmetatable({
		_context = context,
		_cooldowns = {},
		_stealthEndsAt = 0,
		_stealthBonusOnAttack = false,
		_stealthSavedTransparencies = {},
		_snares = {},
		_snareFolder = snareFolder,
		_decoyFolder = decoyFolder,
		_bloodlust = 0,
		_pursuit = nil,
		_mimicForm = "Disguise",
		_mimicBeastEndsAt = 0,
		_mimicTransforming = false,
		_ringBoostActive = {},
		_ringDrainAccum = {},
		_classicContact = nil,
		_flightReferee = FlightReferee.new(),
		_running = false,
		_destroyed = false,
	} :: AbilityFields, AbilityManager)

	-- Initialize killer passive attributes right at match start
	local killer = context.Killer
	local killerCfg = GameConfigs.Killers[context.KillerId]
	if killer ~= nil and killer.Parent ~= nil then
		if context.KillerId == "OriginalX" then
			killer:SetAttribute("KillerBloodlust", 0)
		elseif context.KillerId == "Mimic" then
			killer:SetAttribute("MimicForm", "Disguise")
			killer:SetAttribute("TerrorRadiusMultiplier", GameConfigs.Passives.MimicForm.DisguiseTerrorMultiplier)
		elseif killerCfg ~= nil and killerCfg.TerrorRadiusMultiplier ~= nil then
			killer:SetAttribute("TerrorRadiusMultiplier", killerCfg.TerrorRadiusMultiplier)
		end
	end

	return self
end

--------------------------------------------------------------------------------
-- Helpers, Mitigation & VFX
--------------------------------------------------------------------------------

function AbilityManager._broadcastVFX(self: AbilityManager, effectType: string, position: Vector3, extra: any?)
	for _, recipient in self._context.GetRecipients() do
		if recipient.Parent ~= nil then
			Remotes.Events.GameVFX:FireClient(recipient, effectType, position, extra)
		end
	end
end

function AbilityManager._sendCooldown(
	self: AbilityManager,
	caster: Player,
	key: string,
	cooldownSeconds: number,
	abilityId: string,
	staminaRestore: number?,
	errorCode: string?
)
	if caster.Parent ~= nil then
		Remotes.Events.AbilityFeedback:FireClient(caster, {
			Key = key,
			CooldownSeconds = cooldownSeconds,
			AbilityId = abilityId,
			CasterUserId = caster.UserId,
			StaminaRestore = staminaRestore,
			Error = errorCode,
		})
	end
end

function AbilityManager._applyShield(_self: AbilityManager, player: Player, duration: number, hits: number)
	if player.Parent == nil then
		return
	end
	player:SetAttribute("EnergyShieldUntil", serverNow() + duration)
	player:SetAttribute("EnergyShieldHits", hits)
end

function AbilityManager._revealKillerToSurvivors(self: AbilityManager, seconds: number, maxRange: number?, origin: Vector3?)
	if not self._context.AurasEnabled() then
		return
	end
	local killer = self._context.Killer
	if killer == nil or killer.Parent == nil then
		return
	end
	if maxRange ~= nil and origin ~= nil then
		local kRoot = getRoot(killer)
		if kRoot == nil or (kRoot.Position - origin).Magnitude > maxRange then
			return
		end
	end
	for _, surv in self._context.Survivors do
		if surv.Parent ~= nil and self._context.Health:IsInPlay(surv) then
			Remotes.Events.AuraReveal:FireClient(surv, killer.UserId, seconds)
		end
	end
end

function AbilityManager._applySpeedBuff(_self: AbilityManager, player: Player, duration: number, multiplier: number)
	if player.Parent == nil then
		return
	end
	player:SetAttribute("SpeedBuffUntil", serverNow() + duration)
	player:SetAttribute("SpeedBuffMultiplier", multiplier)
end

function AbilityManager._applySlow(_self: AbilityManager, player: Player, duration: number, multiplier: number)
	if player.Parent == nil then
		return
	end
	player:SetAttribute("SlowedUntil", serverNow() + duration)
	player:SetAttribute("SlowMultiplier", multiplier)
end

function AbilityManager.IsKillerUnstoppable(self: AbilityManager): boolean
	local killer = self._context.Killer
	if killer == nil then
		return false
	end
	local untilTime = killer:GetAttribute("UnstoppableUntil")
	return type(untilTime) == "number" and serverNow() < untilTime
end

-- Applies stun & knockback to Killer while honoring AncientX Heavy Presence (-35% stun / -30% KB),
-- Unstoppable Shell, and interrupting OriginalX Crimson Pursuit with 1.4s fatigue!
function AbilityManager._hitKillerControl(
	self: AbilityManager,
	stunSeconds: number,
	slowSeconds: number,
	slowMult: number?,
	kbDir: Vector3?,
	kbSpeed: number,
	upSpeed: number?
)
	local killer = self._context.Killer
	if killer == nil or killer.Parent == nil then
		return
	end
	local unstoppable = self:IsKillerUnstoppable()
	local isAncient = self._context.KillerId == "AncientX"
	local stunMult = 1.0
	local kbMult = 1.0
	if isAncient then
		stunMult *= (1 - GameConfigs.Passives.HeavyPresence.StunResistance)
		kbMult *= (1 - GameConfigs.Passives.HeavyPresence.KnockbackResistance)
	end
	if unstoppable then
		stunMult *= 0.25
		kbMult *= 0.35
	end

	-- After a Super stun the Killer is stun-immune for a moment (ShowdownCombat sets
	-- StunImmuneUntil). While immune, survivor stuns neither stun him nor end his Pursuit.
	local immuneUntil = killer:GetAttribute("StunImmuneUntil")
	local stunImmune = type(immuneUntil) == "number" and serverNow() < immuneUntil

	-- Interrupt active Crimson Pursuit with mandatory 1.4s fatigue!
	if self._pursuit ~= nil and stunSeconds > 0 and not stunImmune then
		self:_endPursuit(true, "Stunned")
	end

	if stunSeconds > 0 and not stunImmune then
		local finalStun = stunSeconds * stunMult
		local existing = killer:GetAttribute("StunnedUntil")
		local targetUntil = serverNow() + finalStun
		if type(existing) ~= "number" or targetUntil > existing then
			killer:SetAttribute("StunnedUntil", targetUntil)
		end
	end
	if slowSeconds > 0 and slowMult ~= nil and not unstoppable then
		self:_applySlow(killer, slowSeconds * (if isAncient then 0.75 else 1.0), slowMult)
	end
	if kbDir ~= nil and kbSpeed > 0 then
		local finalKB = kbSpeed * kbMult
		Remotes.Events.ApplyKnockback:FireClient(killer, kbDir * finalKB + Vector3.new(0, upSpeed or 14, 0))
	end
end

function AbilityManager._setKillerStealth(self: AbilityManager, enabled: boolean, duration: number?, bonusOnAttack: boolean?)
	local killer = self._context.Killer
	if killer == nil or killer.Parent == nil then
		return
	end
	if enabled then
		self._stealthEndsAt = os.clock() + (duration or 5)
		self._stealthBonusOnAttack = bonusOnAttack == true
		killer:SetAttribute("KillerStealth", true)
		local character = killer.Character
		if character ~= nil then
			for _, desc in character:GetDescendants() do
				if desc:IsA("BasePart") and desc.Name ~= "HumanoidRootPart" then
					if self._stealthSavedTransparencies[desc] == nil then
						self._stealthSavedTransparencies[desc] = desc.Transparency
					end
					desc.Transparency = math.max(desc.Transparency, 0.72)
				end
			end
		end
	else
		self._stealthEndsAt = 0
		self._stealthBonusOnAttack = false
		killer:SetAttribute("KillerStealth", nil)
		for part, original in self._stealthSavedTransparencies do
			if part.Parent ~= nil then
				part.Transparency = original
			end
		end
		table.clear(self._stealthSavedTransparencies)
	end
end

function AbilityManager._spawnDecoy(self: AbilityManager, cframe: CFrame, color: Color3, lifetime: number)
	local decoy = Instance.new("Part")
	decoy.Name = "StaticDecoy"
	decoy.Size = Vector3.new(2.2, 4.8, 1.4)
	decoy.CFrame = cframe
	decoy.Material = Enum.Material.Neon
	decoy.Color = color
	decoy.Transparency = 0.35
	decoy.Anchored = true
	decoy.CanCollide = false
	decoy.CanQuery = false
	decoy.CanTouch = false
	decoy.CastShadow = false
	decoy.Parent = self._decoyFolder

	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 14
	light.Brightness = 2.0
	light.Parent = decoy

	task.delay(lifetime, function()
		if decoy.Parent ~= nil then
			self:_broadcastVFX("StealthSmoke", decoy.Position, { Color = color })
			decoy:Destroy()
		end
	end)
end

--------------------------------------------------------------------------------
-- OriginalX Bloodlust & Crimson Pursuit (Server-Authoritative Homing Flight)
--------------------------------------------------------------------------------

function AbilityManager._setBloodlust(self: AbilityManager, value: number)
	if self._context.KillerId ~= "OriginalX" then
		return
	end
	local maxBL = GameConfigs.Passives.Bloodlust.Max
	local clamped = math.clamp(value, 0, maxBL)
	if math.abs(clamped - self._bloodlust) < 0.01 then
		return
	end
	self._bloodlust = clamped
	local killer = self._context.Killer
	if killer ~= nil and killer.Parent ~= nil then
		killer:SetAttribute("KillerBloodlust", math.floor(clamped + 0.5))
	end
end

function AbilityManager._endPursuit(self: AbilityManager, applyFatigue: boolean, reason: string)
	local p = self._pursuit
	if p == nil then
		return
	end
	self._pursuit = nil
	if p.Connection ~= nil then
		p.Connection:Disconnect()
		p.Connection = nil
	end
	local killer = self._context.Killer
	if killer ~= nil and killer.Parent ~= nil then
		killer:SetAttribute("CrimsonPursuitState", nil)
		killer:SetAttribute("CrimsonPursuitTargetUserId", nil)
		local kRoot = getRoot(killer)
		local kHum = if killer.Character then killer.Character:FindFirstChildOfClass("Humanoid") else nil
		if kHum ~= nil then
			kHum.PlatformStand = false
		end
		if kRoot ~= nil then
			kRoot.Anchored = false
			kRoot.AssemblyLinearVelocity = Vector3.zero
			if reason == "Wall" or reason == "Miss" or reason == "Blocked" or reason == "Stunned" then
				self:_broadcastVFX("CrimsonPursuitEnd", kRoot.Position, {
					UserId = killer.UserId,
					Reason = reason,
				})
			end
		end
		if applyFatigue then
			local fatigue = GameConfigs.Passives.Bloodlust.FatigueSeconds
			killer:SetAttribute("StunnedUntil", serverNow() + fatigue)
		end
	end
end

function AbilityManager._findCrimsonPursuitTarget(self: AbilityManager, killer: Player, kRoot: BasePart): (Player?, Model?)
	local cfg = GameConfigs.Passives.Bloodlust
	local look = horizontal(kRoot.CFrame.LookVector)
	local dir = if look.Magnitude > 0.05 then look.Unit else Vector3.new(0, 0, -1)

	local dummy, dummyRoot = getLiveDummy()
	local ignoreList: { Instance } = {}
	if killer.Character ~= nil then
		table.insert(ignoreList, killer.Character)
	end
	for _, s in self._context.Survivors do
		if s.Character ~= nil then
			table.insert(ignoreList, s.Character)
		end
	end
	if dummy ~= nil then
		table.insert(ignoreList, dummy)
	end

	local bestTarget: Player? = nil
	local bestDummy: Model? = nil
	local bestScore = -math.huge
	for _, surv in self._context.Survivors do
		if surv.Parent ~= nil and (self._context.Health:IsActive(surv) or self._context.IsSuper(surv)) then
			local sRoot = getRoot(surv)
			if sRoot ~= nil then
				local offset = sRoot.Position - kRoot.Position
				local dist = offset.Magnitude
				if dist >= cfg.PursuitMinRange and dist <= cfg.PursuitMaxRange then
					local flat = horizontal(offset)
					local facingDot = if flat.Magnitude > 0.1 then dir:Dot(flat.Unit) else 1
					-- Must be roughly in front of Killer (within 130° forward cone) AND clear server LoS!
					if facingDot >= -0.25 and hasLineOfSight(kRoot.Position + Vector3.new(0, 1.8, 0), sRoot.Position + Vector3.new(0, 1.5, 0), ignoreList) then
						local score = facingDot * 2.0 - (dist / cfg.PursuitMaxRange)
						if score > bestScore then
							bestScore = score
							bestTarget = surv
							bestDummy = nil
						end
					end
				end
			end
		end
	end

	-- Studio / admin solo tests: allow targeting StudioTestDummy (relaxed min range so freshly spawned bots work immediately)
	if dummy ~= nil and dummyRoot ~= nil then
		local offset = dummyRoot.Position - kRoot.Position
		local dist = offset.Magnitude
		local dummyMinRange = math.min(cfg.PursuitMinRange, 8)
		if dist >= dummyMinRange and dist <= cfg.PursuitMaxRange then
			local flat = horizontal(offset)
			local facingDot = if flat.Magnitude > 0.1 then dir:Dot(flat.Unit) else 1
			if facingDot >= -0.25 and hasLineOfSight(kRoot.Position + Vector3.new(0, 1.8, 0), dummyRoot.Position + Vector3.new(0, 1.5, 0), ignoreList) then
				local score = facingDot * 2.0 - (dist / cfg.PursuitMaxRange)
				if score > bestScore then
					bestScore = score
					bestTarget = nil
					bestDummy = dummy
				end
			end
		end
	end

	return bestTarget, bestDummy
end

function AbilityManager._startCrimsonPursuit(
	self: AbilityManager,
	killer: Player,
	kRoot: BasePart,
	target: Player?,
	targetModel: Model?,
	spec: GameConfigs.KillerAbilitySpec
)
	local cfg = GameConfigs.Passives.Bloodlust
	local now = os.clock()
	local isDummyTarget = target == nil and targetModel ~= nil
	local targetUid = if target ~= nil then target.UserId else 0

	local function getTargetRoot(): BasePart?
		if target ~= nil then
			return getRoot(target)
		elseif targetModel ~= nil and targetModel.Parent ~= nil then
			local dRoot = targetModel:FindFirstChild("HumanoidRootPart")
			return if dRoot ~= nil and dRoot:IsA("BasePart") then dRoot else nil
		end
		return nil
	end

	-- Consume 100% Bloodlust and enforce >=28s minimum cooldown immediately
	self:_setBloodlust(0)
	local cd = math.max(cfg.MinCooldownSeconds, spec.CooldownSeconds)
	self._cooldowns[`{killer.UserId}:Primary`] = now + cd
	self:_sendCooldown(killer, "Primary", cd, spec.Id)

	self:_setKillerStealth(false)

	local state: PursuitState = {
		Target = target,
		TargetModel = targetModel,
		Phase = "Telegraph",
		PhaseEndsAt = now + cfg.TelegraphSeconds,
		FlightEndsAt = now + cfg.TelegraphSeconds + cfg.FlightSeconds,
		Connection = nil,
	}
	self._pursuit = state

	killer:SetAttribute("CrimsonPursuitState", "Telegraph")
	killer:SetAttribute("CrimsonPursuitTargetUserId", targetUid)

	-- Brief menacing telegraph freeze facing the locked-on target!
	local tRoot0 = getTargetRoot()
	if tRoot0 ~= nil then
		local toTarget = horizontal(tRoot0.Position - kRoot.Position)
		if toTarget.Magnitude > 0.1 then
			kRoot.CFrame = CFrame.lookAt(kRoot.Position, kRoot.Position + toTarget.Unit)
		end
	end
	kRoot.Anchored = true
	kRoot.AssemblyLinearVelocity = Vector3.zero

	self:_broadcastVFX("CrimsonPursuitTelegraph", kRoot.Position, {
		UserId = killer.UserId,
		TargetUserId = targetUid,
		TargetDummy = isDummyTarget,
		Duration = cfg.TelegraphSeconds,
	})

	local wallParams = RaycastParams.new()
	wallParams.FilterType = Enum.RaycastFilterType.Exclude

	state.Connection = RunService.Heartbeat:Connect(function(dt: number)
		if self._destroyed or self._pursuit ~= state or not self._running then
			self:_endPursuit(false, "Cancelled")
			return
		end
		if killer.Parent == nil then
			self:_endPursuit(false, "Left")
			return
		end
		if target ~= nil and target.Parent == nil then
			self:_endPursuit(false, "Left")
			return
		end
		if target == nil and (targetModel == nil or targetModel.Parent == nil) then
			self:_endPursuit(false, "Left")
			return
		end
		local root = getRoot(killer)
		local tRoot = getTargetRoot()
		if root == nil or tRoot == nil then
			self:_endPursuit(false, "NoRoot")
			return
		end

		local curNow = os.clock()
		local stunnedUntil = killer:GetAttribute("StunnedUntil")
		if type(stunnedUntil) == "number" and serverNow() < stunnedUntil then
			self:_endPursuit(true, "Stunned")
			return
		end

		if state.Phase == "Telegraph" then
			local aimFlat = horizontal(tRoot.Position - root.Position)
			if aimFlat.Magnitude > 0.1 then
				root.CFrame = CFrame.lookAt(root.Position, root.Position + aimFlat.Unit)
			end
			if curNow >= state.PhaseEndsAt then
				state.Phase = "Flying"
				killer:SetAttribute("CrimsonPursuitState", "Flying")
				root.Anchored = false
				local hum = if killer.Character then killer.Character:FindFirstChildOfClass("Humanoid") else nil
				if hum ~= nil then
					hum.PlatformStand = true
				end
				self:_broadcastVFX("CrimsonPursuitStart", root.Position, {
					UserId = killer.UserId,
					TargetUserId = targetUid,
					TargetDummy = isDummyTarget,
					Duration = cfg.FlightSeconds,
				})
			end
			return
		end

		-- Active homing flight phase!
		local targetAlive = if target ~= nil
			then (self._context.Health:IsActive(target) or self._context.IsSuper(target))
			else (targetModel ~= nil and (function(): boolean
				local dHum = targetModel:FindFirstChildOfClass("Humanoid")
				return dHum ~= nil and dHum.Health > 0
			end)())
		if curNow >= state.FlightEndsAt or not targetAlive then
			self:_endPursuit(true, "Miss")
			return
		end

		local goalPos = tRoot.Position + Vector3.new(0, 0.8, 0)
		local toGoal = goalPos - root.Position
		local dist = toGoal.Magnitude
		if dist <= cfg.HitRadius then
			if target ~= nil then
				-- Guaranteed strike on contact! (If blocked by Shield/Counter, OnPursuitHit returns false -> 1.4s fatigue!)
				local hitFn = self._context.OnPursuitHit
				local landed = if hitFn ~= nil then hitFn(target) else (self._context.Health:ApplyHit(target, killer) ~= nil)
				self:_broadcastVFX("CrimsonPursuitImpact", tRoot.Position, {
					UserId = killer.UserId,
					TargetUserId = target.UserId,
					Blocked = not landed,
				})
				self:_endPursuit(not landed, if landed then "Hit" else "Blocked")
				return
			elseif targetModel ~= nil then
				local dHum = targetModel:FindFirstChildOfClass("Humanoid")
				local hitDir = if dist > 0.1 then horizontal(toGoal).Unit else horizontal(root.CFrame.LookVector).Unit
				if hitDir.Magnitude < 0.05 then
					hitDir = Vector3.new(0, 0, -1)
				end
				if dHum ~= nil then
					local hp = math.max(0, dHum.Health - 60)
					dHum.Health = hp
					tRoot.AssemblyLinearVelocity = hitDir * 52 + Vector3.new(0, 18, 0)
					local lbl = targetModel:FindFirstChild("DummyStatusLabel", true)
					if lbl ~= nil and lbl:IsA("TextLabel") then
						lbl.Text = if hp > 0
							then `DUMMY BOT  {math.ceil(hp)} / {math.ceil(dHum.MaxHealth)} HP`
							else "DUMMY DOWN! (Resetting...)"
					end
					if hp <= 0 then
						task.delay(1.8, function()
							if dHum.Parent ~= nil then
								dHum.Health = dHum.MaxHealth
								if lbl ~= nil and lbl:IsA("TextLabel") then
									lbl.Text = `DUMMY BOT  {math.ceil(dHum.MaxHealth)} / {math.ceil(dHum.MaxHealth)} HP`
								end
							end
						end)
					end
				end
				self:_broadcastVFX("CrimsonPursuitImpact", tRoot.Position, {
					UserId = killer.UserId,
					TargetUserId = 0,
					TargetDummy = true,
					Blocked = false,
				})
				self:_endPursuit(false, "Hit")
				return
			end
		end

		local moveDir = toGoal.Unit
		local stepDist = cfg.FlightSpeed * math.clamp(dt, 0.005, 0.05)

		-- Solid wall collision check -> crash with 1.4s fatigue so survivors can outplay around tight corners!
		local exclude: { Instance } = {}
		if killer.Character ~= nil then table.insert(exclude, killer.Character) end
		if target ~= nil and target.Character ~= nil then
			table.insert(exclude, target.Character)
		elseif targetModel ~= nil then
			table.insert(exclude, targetModel)
		end
		wallParams.FilterDescendantsInstances = exclude
		local wallHit = workspace:Raycast(root.Position, moveDir * math.max(2.6, stepDist + 1.2), wallParams)
		if wallHit ~= nil and wallHit.Instance.CanCollide then
			self:_endPursuit(true, "Wall")
			return
		end

		local nextPos = root.Position + moveDir * stepDist
		root.CFrame = CFrame.lookAt(nextPos, nextPos + moveDir)
		root.AssemblyLinearVelocity = moveDir * cfg.FlightSpeed
		root.AssemblyAngularVelocity = Vector3.zero
	end)
end

--------------------------------------------------------------------------------
-- Mimic Live 2-Form Metamorphosis (Disguise <-> TrueForm)
--------------------------------------------------------------------------------

function AbilityManager._toggleMimicForm(self: AbilityManager, killer: Player, targetForm: "Disguise" | "TrueForm", startCooldown: boolean)
	if self._context.KillerId ~= "Mimic" or self._mimicTransforming then
		return
	end
	if self._mimicForm == targetForm then
		return
	end
	local killerCfg = GameConfigs.Killers.Mimic
	local formCfg = GameConfigs.Passives.MimicForm
	local root = getRoot(killer)

	self._mimicTransforming = true
	self:_setKillerStealth(false)

	local lockDur = if targetForm == "TrueForm" then formCfg.TransformLockSeconds else 0.75
	killer:SetAttribute("MimicTransformingUntil", serverNow() + lockDur)
	killer:SetAttribute("StunnedUntil", serverNow() + lockDur)

	if root ~= nil then
		self:_broadcastVFX("MimicTransform", root.Position, {
			UserId = killer.UserId,
			ToForm = targetForm,
			Duration = lockDur,
		})
	end

	task.delay(lockDur * 0.42, function()
		if self._destroyed or killer.Parent == nil then
			return
		end
		self._mimicForm = targetForm
		local morphName = if targetForm == "TrueForm"
			then (killerCfg.AlternateMorph or "CHOSEN_v5_Mimic_TrueForm")
			else killerCfg.Morph
		StyleApplier.SwapKillerForm(killer, morphName)
		killer:SetAttribute("MimicForm", targetForm)
		if targetForm == "TrueForm" then
			self._mimicBeastEndsAt = os.clock() + formCfg.BeastDurationSeconds
			killer:SetAttribute("MimicBeastEndsAt", serverNow() + formCfg.BeastDurationSeconds)
			killer:SetAttribute("TerrorRadiusMultiplier", formCfg.BeastTerrorMultiplier)
			killer:SetAttribute("BaseWalkSpeed", killerCfg.BaseWalkSpeed * formCfg.BeastSpeedMultiplier)
		else
			self._mimicBeastEndsAt = 0
			killer:SetAttribute("MimicBeastEndsAt", nil)
			killer:SetAttribute("TerrorRadiusMultiplier", formCfg.DisguiseTerrorMultiplier)
			killer:SetAttribute("BaseWalkSpeed", killerCfg.BaseWalkSpeed)
			if startCooldown then
				self._cooldowns[`{killer.UserId}:Secondary`] = os.clock() + formCfg.CooldownSeconds
				self:_sendCooldown(killer, "Secondary", formCfg.CooldownSeconds, "BlackSunAwakening")
			end
		end
	end)

	task.delay(lockDur, function()
		self._mimicTransforming = false
		if killer.Parent ~= nil then
			killer:SetAttribute("MimicTransformingUntil", nil)
		end
	end)
end

function AbilityManager.GetMimicForm(self: AbilityManager): "Disguise" | "TrueForm"
	return self._mimicForm
end

--------------------------------------------------------------------------------
-- Killer Attack / Hit Hooks
--------------------------------------------------------------------------------

-- Breaks Killer stealth when attacking; grants Mimic haste on Disguise ambush.
function AbilityManager.OnKillerAttack(self: AbilityManager)
	local killer = self._context.Killer
	if killer == nil or self._stealthEndsAt <= 0 then
		return
	end
	local grantBonus = self._stealthBonusOnAttack
	self:_setKillerStealth(false)
	if grantBonus then
		self:_applySpeedBuff(killer, 1.5, 1.3)
		local root = getRoot(killer)
		if root ~= nil then
			self:_broadcastVFX("KillerSurge", root.Position, { Color = Color3.fromRGB(220, 235, 255), UserId = killer.UserId })
		end
	end
end

-- Called by GameManager whenever the Killer lands an LMB hit (+35% Bloodlust for OriginalX!).
function AbilityManager.OnKillerHitLanded(self: AbilityManager)
	if self._context.KillerId == "OriginalX" and self._pursuit == nil then
		self:_setBloodlust(self._bloodlust + GameConfigs.Passives.Bloodlust.GainPerHit)
	end
end

--------------------------------------------------------------------------------
-- Signature Passive Actions (Spin Jump & Modern Ring Boost)
--------------------------------------------------------------------------------

function AbilityManager._stopRingBoost(self: AbilityManager, player: Player)
	if not self._ringBoostActive[player] then
		return
	end
	self._ringBoostActive[player] = nil
	self._ringDrainAccum[player] = nil
	if player.Parent ~= nil then
		player:SetAttribute("RingBoostActive", nil)
		local root = getRoot(player)
		if root ~= nil then
			self:_broadcastVFX("RingBoostStop", root.Position, { UserId = player.UserId })
		end
	end
end

function AbilityManager._stopClassicContact(self: AbilityManager)
	local conn = self._classicContact
	if conn ~= nil then
		conn:Disconnect()
		self._classicContact = nil
	end
end

--[[
	Classic X contact hits. "Stomp": after a Spin Jump, landing on a survivor from above.
	"Spin": running into a survivor during [Q] Crimson Spin. Either one counts as a normal
	Killer hit (HealthSystem.ApplyHit keeps shields and hit recovery), then Classic X
	bounces off: straight up after a stomp, backwards after a spin (which ends it).
	One contact per activation; the watch ends at the deadline or when Classic X lands.
]]
function AbilityManager._watchClassicContact(self: AbilityManager, killer: Player, mode: "Stomp" | "Spin", seconds: number)
	self:_stopClassicContact()
	local cfg = GameConfigs.Passives.ClassicXContact
	local endsAt = os.clock() + seconds
	local leftGround = false
	local lastKillerPos: Vector3? = nil

	-- Closest horizontal distance between point p and the segment a-b.
	local function segmentDistance(p: Vector3, a: Vector3, b: Vector3): number
		local ab = horizontal(b - a)
		local ap = horizontal(p - a)
		local len2 = ab:Dot(ab)
		local t = if len2 > 1e-4 then math.clamp(ap:Dot(ab) / len2, 0, 1) else 0
		return (ap - ab * t).Magnitude
	end

	-- Is a target (root position + velocity) under / against Classic X this frame? Positions
	-- on the server lag behind both players' screens, so the test sweeps Classic X from its
	-- last position to where its own screen shows it (ping lead) and also tries where the
	-- target was a moment ago.
	local function touches(kRoot: BasePart, sPos: Vector3, sVel: Vector3, from: Vector3, to: Vector3): boolean
		local rewind = math.min(killer:GetNetworkPing() * 2 + 0.1, cfg.MaxRewindSeconds)
		for _, point in { sPos, sPos - horizontal(sVel) * rewind } do
			local dy = kRoot.Position.Y - point.Y
			local flat = segmentDistance(point, from, to)
			local ok = if mode == "Stomp"
				then flat <= cfg.StompRadius and dy >= cfg.StompMinAbove and dy <= cfg.StompMaxAbove
				else flat <= cfg.SpinRadius and math.abs(dy) <= cfg.SpinMaxDY
			if ok then
				return true
			end
		end
		return false
	end

	local function bounceOff(kRoot: BasePart, targetPos: Vector3)
		self:_stopClassicContact()
		local flat = horizontal(kRoot.Position - targetPos)
		local away = if flat.Magnitude > 0.1 then flat.Unit else -horizontal(kRoot.CFrame.LookVector).Unit
		local bounce = if mode == "Stomp"
			then away * cfg.StompBounceBack + Vector3.new(0, cfg.StompBounceUp, 0)
			else away * cfg.SpinBounceBack + Vector3.new(0, cfg.SpinBounceUp, 0)
		if mode == "Spin" then
			killer:SetAttribute("SpinDashUntil", nil)
			killer:SetAttribute("SpeedBuffUntil", nil)
		end
		Remotes.Events.ApplyKnockback:FireClient(killer, bounce)
	end

	self._classicContact = RunService.Heartbeat:Connect(function()
		if self._destroyed or not self._running or killer.Parent == nil or os.clock() > endsAt then
			self:_stopClassicContact()
			return
		end
		local kRoot = getRoot(killer)
		if kRoot == nil then
			self:_stopClassicContact()
			return
		end
		local kVel = kRoot.AssemblyLinearVelocity
		local from = lastKillerPos or kRoot.Position
		lastKillerPos = kRoot.Position
		local to = kRoot.Position + horizontal(kVel) * math.min(killer:GetNetworkPing(), cfg.MaxLeadSeconds)
		local landed = false
		if mode == "Stomp" then
			-- The stomp is over once Classic X is back on the ground, but the landing frame
			-- itself still counts (landing on a survivor's head stops the fall at once).
			local character = killer.Character
			local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
			local airborne = humanoid ~= nil and humanoid.FloorMaterial == Enum.Material.Air
			if airborne then
				leftGround = true
			elseif leftGround then
				landed = true
			end
			if not landed and kVel.Y > -2 then
				return -- only while coming down
			end
		end
		for _, survivor in self._context.Survivors do
			local state = survivor:GetAttribute("HealthState")
			if (state ~= "Healthy" and state ~= "Injured") or self._context.IsSuper(survivor) then
				continue
			end
			local sRoot = getRoot(survivor)
			if sRoot == nil or not touches(kRoot, sRoot.Position, sRoot.AssemblyLinearVelocity, from, to) then
				continue
			end
			bounceOff(kRoot, sRoot.Position)
			local result = self._context.Health:ApplyHit(survivor, killer)
			if result ~= nil then
				self:OnKillerHitLanded()
			end
			self:_broadcastVFX("RingHit", sRoot.Position, { UserId = killer.UserId, AbilityId = `ClassicX{mode}` })
			return
		end
		-- Studio / admin solo tests: the StudioTestDummy bot (only exists in test matches).
		local dummy = workspace:FindFirstChild("StudioTestDummy")
		local dRoot = if dummy then dummy:FindFirstChild("HumanoidRootPart") else nil
		local dHum = if dummy then dummy:FindFirstChildOfClass("Humanoid") else nil
		if dRoot ~= nil and dRoot:IsA("BasePart") and dHum ~= nil and dHum.Health > 0
			and touches(kRoot, dRoot.Position, dRoot.AssemblyLinearVelocity, from, to)
		then
			bounceOff(kRoot, dRoot.Position)
			dHum.Health = math.max(0, dHum.Health - 30)
			self:_broadcastVFX(if dHum.Health > 0 then "RingHit" else "Down", dRoot.Position, { UserId = killer.UserId, AbilityId = `ClassicX{mode}` })
			return
		end
		if landed then
			self:_stopClassicContact()
		end
	end)
end

function AbilityManager.UsePassiveAction(self: AbilityManager, player: Player, action: string)
	if not self._running or self._destroyed or not self._context.CanUseAbilities() then
		return
	end
	local root = getRoot(player)
	if root == nil then
		return
	end
	local stunnedUntil = player:GetAttribute("StunnedUntil")
	if type(stunnedUntil) == "number" and serverNow() < stunnedUntil then
		return
	end

	local isKiller = player == self._context.Killer
	if action == "SpinJump" then
		-- Exclusive to Classic Speedster (Survivor) and ClassicX (Killer)!
		local allowed = false
		local spinColor = Color3.fromRGB(48, 178, 255)
		if isKiller and self._context.KillerId == "ClassicX" then
			allowed = true
			spinColor = Color3.fromRGB(235, 34, 52)
		elseif not isKiller and self._context.HeroOf[player] == "Speedster" and self._context.Health:IsActive(player) then
			allowed = true
			if self._context.IsSuper(player) then
				spinColor = Color3.fromRGB(255, 218, 56)
			end
		end
		if not allowed then
			return
		end
		local now = os.clock()
		local cdKey = `{player.UserId}:Passive_SpinJump`
		local cfg = GameConfigs.Passives.SpinJump
		if now < (self._cooldowns[cdKey] or 0) then
			return
		end
		self._cooldowns[cdKey] = now + cfg.CooldownSeconds
		player:SetAttribute("SpinJumpUntil", serverNow() + cfg.SpinDurationSeconds)
		self:_sendCooldown(player, "Passive_SpinJump", cfg.CooldownSeconds, "SpinJump")
		self:_broadcastVFX("SpinJump", root.Position, {
			UserId = player.UserId,
			Color = spinColor,
			Duration = cfg.SpinDurationSeconds,
		})
		if isKiller then
			-- Classic X can stomp a survivor on the way down.
			self:_watchClassicContact(player, "Stomp", GameConfigs.Passives.ClassicXContact.StompWindowSeconds)
		end
	elseif action == "RingBoostStart" then
		-- Exclusive to ModernSpeedster Survivor with >= 10 Rings!
		if isKiller or self._context.HeroOf[player] ~= "ModernSpeedster" then
			return
		end
		if self._context.IsSuper(player) or not self._context.Health:IsActive(player) then
			return
		end
		if self._ringBoostActive[player] then
			return
		end
		local cfg = GameConfigs.Passives.RingBoost
		local currentRings = self._context.Health:GetRings(player)
		if currentRings < cfg.MinRingsToStart then
			self:_sendCooldown(player, "Passive_RingBoost", 0, "RingBoost", nil, "NeedRings")
			return
		end
		self._ringBoostActive[player] = true
		self._ringDrainAccum[player] = 0
		player:SetAttribute("RingBoostActive", true)
		-- Immediately consume 1 ring on ignition so toggling cannot bypass ring-shield risk!
		self._context.Health:SpendRings(player, 1)
		self:_broadcastVFX("RingBoostStart", root.Position, { UserId = player.UserId })
	elseif action == "RingBoostStop" then
		self:_stopRingBoost(player)
	end
end

--------------------------------------------------------------------------------
-- Survivor Hero Abilities ([Q] / [E] / [F] / [C Awaken])
--------------------------------------------------------------------------------

function AbilityManager.UseHeroAbility(self: AbilityManager, player: Player, slot: HeroAbilitySlot)
	if not self._running or self._destroyed or not self._context.CanUseAbilities() then
		return
	end
	if not table.find(self._context.Survivors, player) then
		return
	end
	if not self._context.Health:IsActive(player) then
		return
	end

	-- [C / Awaken]: Chosen Finale trigger (or Chaos Overdrive while already Super)
	if slot == "C" then
		if player:GetAttribute("AwakenReady") == true then
			self:_stopRingBoost(player)
			local fn = self._context.TriggerAwaken
			if fn ~= nil then
				fn(player)
			end
			return
		end
		if self._context.IsSuper(player) then
			local fn = self._context.TriggerSuperOverdrive
			if fn ~= nil then
				local used, cooldown = fn(player)
				if used then
					self:_sendCooldown(player, "Hero_C", cooldown, "Awaken")
				end
			end
		end
		return
	end

	if self._context.IsSuper(player) then
		return
	end
	local stunnedUntil = player:GetAttribute("StunnedUntil")
	if type(stunnedUntil) == "number" and serverNow() < stunnedUntil then
		return
	end

	local heroId = self._context.HeroOf[player] or "Speedster"
	local kit = GameConfigs.HeroAbilities[heroId]
	if kit == nil then
		return
	end
	local spec = if slot == "Q" then kit.Q elseif slot == "E" then kit.E else kit.F
	local root = getRoot(player)
	if root == nil then
		return
	end

	local now = os.clock()
	local cdKey = `{player.UserId}:Hero_{slot}`
	if now < (self._cooldowns[cdKey] or 0) then
		return
	end
	self._cooldowns[cdKey] = now + spec.CooldownSeconds
	self:_sendCooldown(player, `Hero_{slot}`, spec.CooldownSeconds, spec.Id, spec.StaminaRestore)
	if slot == "F" then
		self:_sendCooldown(player, "Class", spec.CooldownSeconds, spec.Id, spec.StaminaRestore)
	end

	local killer = self._context.Killer
	local killerRoot = if killer then getRoot(killer) else nil
	local id = spec.Id
	local look = horizontal(root.CFrame.LookVector)
	local fwdDir = if look.Magnitude > 0.05 then look.Unit else Vector3.new(0, 0, -1)

	self:_broadcastVFX("HeroAbility", root.Position, {
		AbilityId = id,
		Sfx = spec.Sfx,
		Color = spec.Color,
		Range = spec.Range or 12,
		Direction = fwdDir,
		UserId = player.UserId,
	})

	if id == "SpinCharge" or id == "Overclock" or id == "FlameDash" or id == "BreakawayBurst" then
		if id == "BreakawayBurst" then
			player:SetAttribute("SlowedUntil", nil)
			player:SetAttribute("SlowMultiplier", nil)
		end
		if id == "SpinCharge" then
			player:SetAttribute("SpinDashUntil", serverNow() + (spec.DurationSeconds or 2.1))
		end
		self:_applySpeedBuff(player, spec.DurationSeconds or 2.0, spec.SpeedMultiplier or 1.44)
	elseif id == "QuickStep" then
		-- Instant supersonic 22-stud blink-dash with wall safety + brief speed carry!
		local dist = spec.DashDistance or 22
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = if player.Character then { player.Character } else {}
		local hit = workspace:Raycast(root.Position + Vector3.new(0, 0.5, 0), fwdDir * dist, rp)
		local safeDist = if hit ~= nil then math.max(2, (hit.Position - root.Position).Magnitude - 2.2) else dist
		local dest = root.Position + fwdDir * safeDist + Vector3.new(0, 0.6, 0)
		root.CFrame = CFrame.lookAt(dest, dest + fwdDir)
		self:_applyShield(player, 0.45, 1)
		self:_applySpeedBuff(player, spec.DurationSeconds or 0.9, spec.SpeedMultiplier or 1.32)
		self:_broadcastVFX("QuickStepArrival", dest, { Direction = fwdDir, Color = spec.Color, UserId = player.UserId })
	elseif id == "RingMagnet" then
		local range = spec.Range or 48
		local pulled = 0
		if self._context.Rings ~= nil then
			pulled = self._context.Rings:PullRingsToward(player, root.Position, range)
		end
		-- Emergency boost: if player is under 10 rings, also synthesize RingBonus emergency rings!
		if self._context.Health:GetRings(player) < GameConfigs.Passives.RingBoost.MinRingsToStart then
			self._context.Health:AddRings(player, spec.RingBonus or 3)
		end
		self:_broadcastVFX("RingMagnetPulse", root.Position, { Radius = range, Pulled = pulled, UserId = player.UserId })
	elseif id == "AdrenalineRush" then
		local dur = spec.DurationSeconds or 2.0
		local mult = spec.SpeedMultiplier or 1.25
		self:_applySpeedBuff(player, dur, mult)
		local range = spec.Range or 20
		for _, ally in self._context.Survivors do
			if ally ~= player and self._context.Health:IsActive(ally) then
				local aRoot = getRoot(ally)
				if aRoot ~= nil and (aRoot.Position - root.Position).Magnitude <= range then
					self:_applySpeedBuff(ally, dur, mult)
					if spec.StaminaRestore then
						self:_sendCooldown(ally, "AllyPulse", 0, id, math.floor(spec.StaminaRestore * 0.6))
					end
				end
			end
		end
	elseif id == "HealPulse" then
		-- Rabbit's warm healing wave: restores Injured allies (and self!) back to Healthy + haste & stamina!
		local dur = spec.DurationSeconds or 2.2
		local mult = spec.SpeedMultiplier or 1.26
		local range = spec.Range or 22
		self._context.Health:HealToHealthy(player)
		self:_applySpeedBuff(player, dur, mult)
		for _, ally in self._context.Survivors do
			if ally ~= player and self._context.Health:IsActive(ally) then
				local aRoot = getRoot(ally)
				if aRoot ~= nil and (aRoot.Position - root.Position).Magnitude <= range then
					self._context.Health:HealToHealthy(ally)
					self:_applySpeedBuff(ally, dur, mult)
					if spec.StaminaRestore then
						self:_sendCooldown(ally, "AllyPulse", 0, id, math.floor(spec.StaminaRestore * 0.65))
					end
				end
			end
		end
	elseif id == "PhaseWarp" then
		local dist = spec.DashDistance or 32
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = if player.Character then { player.Character } else {}
		local hit = workspace:Raycast(root.Position + Vector3.new(0, 0.5, 0), fwdDir * dist, rp)
		local safeDist = if hit ~= nil then math.max(2, (hit.Position - root.Position).Magnitude - 2.5) else dist
		local dest = root.Position + fwdDir * safeDist + Vector3.new(0, 1.2, 0)
		root.CFrame = CFrame.lookAt(dest, dest + fwdDir)
		self:_applyShield(player, spec.DurationSeconds or 0.65, 1)
		self:_broadcastVFX("HeroAbility", dest, { AbilityId = id, Sfx = "", Color = spec.Color, Range = 10, Direction = fwdDir, UserId = player.UserId })
	elseif id == "CounterGuard" then
		-- Guardian's braced parry stance: HealthSystem detects CounterGuardUntil and triggers a 2.2s counter-stun!
		local dur = spec.DurationSeconds or 2.8
		self:_applyShield(player, dur, spec.ShieldHits or 1)
		player:SetAttribute("CounterGuardUntil", serverNow() + dur)
	elseif id == "KineticBarrier" or id == "ScaleGuard" then
		self:_applyShield(player, spec.DurationSeconds or 3.5, spec.ShieldHits or 1)
	elseif id == "HammerVault" or id == "EarGlide" then
		-- Aerial vault / ear glide + shield nearest ally!
		local dur = spec.DurationSeconds or 3.2
		local hits = spec.ShieldHits or 1
		local range = spec.Range or 20
		local glideDur = if id == "EarGlide" then (spec.FlightSeconds or 2.2) else 1.2
		player:SetAttribute("LevitateUntil", serverNow() + glideDur)
		if id == "EarGlide" then
			self:_grantFlight(player, glideDur)
		end
		self:_applySpeedBuff(player, glideDur, spec.SpeedMultiplier or 1.26)
		Remotes.Events.ApplyKnockback:FireClient(player, fwdDir * (if id == "HammerVault" then 42 else 26) + Vector3.new(0, spec.LiftSpeed or 54, 0))
		local nearestAlly: Player? = nil
		local nearestDist = range
		for _, ally in self._context.Survivors do
			if ally ~= player and self._context.Health:IsActive(ally) then
				local aRoot = getRoot(ally)
				if aRoot ~= nil then
					local d = (aRoot.Position - root.Position).Magnitude
					if d <= nearestDist then
						nearestDist = d
						nearestAlly = ally
					end
				end
			end
		end
		if nearestAlly ~= nil then
			self:_applyShield(nearestAlly, dur, hits)
		else
			self:_applyShield(player, dur, hits)
		end
	elseif id == "PropellerLift" or id == "Levitate" then
		local dur = spec.DurationSeconds or 2.4
		if id == "PropellerLift" and spec.FlightSeconds ~= nil then
			-- Twin Tail flies like a Super for the window (hold Jump to climb, glide otherwise).
			dur = spec.FlightSeconds
			self:_grantFlight(player, dur)
		end
		player:SetAttribute("LevitateUntil", serverNow() + dur)
		self:_applySpeedBuff(player, dur, spec.SpeedMultiplier or 1.24)
		Remotes.Events.ApplyKnockback:FireClient(player, fwdDir * 24 + Vector3.new(0, spec.LiftSpeed or 66, 0))
	elseif id == "RingDrop" then
		-- TwinTail drops 4 emergency Rings on the ground for teammates + valley-wide Killer radar reveal!
		if self._context.Rings ~= nil then
			self._context.Rings:ScatterAt(root.Position + fwdDir * 3, spec.RingBonus or 4)
		end
		self:_revealKillerToSurvivors(spec.RevealSeconds or 4.5, spec.Range, root.Position)
	elseif id == "ChaosSpear" then
		local range = spec.Range or 38
		if killer ~= nil and killerRoot ~= nil then
			local flat = horizontal(killerRoot.Position - root.Position)
			local d = flat.Magnitude
			if d <= range and (d < 1.5 or fwdDir:Dot(flat.Unit) >= math.cos(math.rad(36))) then
				local pushDir = if d > 0.1 then flat.Unit else fwdDir
				self:_hitKillerControl(0, spec.DurationSeconds or 2.6, spec.SlowMultiplier or 0.60, pushDir, spec.KnockbackSpeed or 54, 12)
				self:_broadcastVFX("KillerStunned", killerRoot.Position)
			end
		end
	elseif id == "PikoHammerSmash" or id == "EarthquakeSlam" then
		local range = spec.Range or 16
		if killer ~= nil and killerRoot ~= nil then
			local flat = horizontal(killerRoot.Position - root.Position)
			local d = flat.Magnitude
			local inArc = id == "EarthquakeSlam" or d < 2.2 or fwdDir:Dot(flat.Unit) >= math.cos(math.rad(75))
			if d <= range and inArc then
				local pushDir = if d > 0.1 then flat.Unit else fwdDir
				self:_hitKillerControl(
					spec.StunSeconds or 1.4,
					spec.DurationSeconds or 2.0,
					spec.SlowMultiplier,
					pushDir,
					spec.KnockbackSpeed or 68,
					20
				)
				self:_broadcastVFX("KillerStunned", killerRoot.Position)
			end
		end
	elseif id == "BassDrop" or id == "FireTornado" or id == "PsychicHold" then
		local range = spec.Range or 26
		if spec.RevealSeconds then
			self:_revealKillerToSurvivors(spec.RevealSeconds, range * 3, root.Position)
		end
		if killer ~= nil and killerRoot ~= nil then
			local flat = horizontal(killerRoot.Position - root.Position)
			local d = flat.Magnitude
			if d <= range then
				local pushDir = if d > 0.05 then flat.Unit else fwdDir
				self:_hitKillerControl(
					spec.StunSeconds or 0,
					spec.DurationSeconds or 2.4,
					spec.SlowMultiplier,
					pushDir,
					spec.KnockbackSpeed or 58,
					16
				)
				self:_broadcastVFX("KillerStunned", killerRoot.Position)
			end
		end
	elseif id == "EmeraldLink" then
		self:_revealKillerToSurvivors(spec.RevealSeconds or 4.2, spec.Range, root.Position)
		if spec.SpeedMultiplier and spec.DurationSeconds then
			self:_applySpeedBuff(player, spec.DurationSeconds, spec.SpeedMultiplier)
		end
	elseif id == "GuardBash" then
		local cfg = GameConfigs.ClassAbilities.Stunner
		self:_broadcastVFX("StunnerBash", root.Position, { Radius = cfg.Range, UserId = player.UserId })
		if killer ~= nil and killerRoot ~= nil then
			local offset = killerRoot.Position - root.Position
			if offset.Magnitude <= cfg.Range then
				local flat = horizontal(offset)
				local dir = if flat.Magnitude > 0.01 then flat.Unit else fwdDir
				self:_hitKillerControl(cfg.StunSeconds, 0, nil, dir, cfg.KnockbackSpeed, 18)
				self:_broadcastVFX("KillerStunned", killerRoot.Position)
			end
		end
	elseif id == "TelekineticPush" then
		local cfg = GameConfigs.ClassAbilities.Controller
		self:_broadcastVFX("TelekineticWave", root.Position + fwdDir * 4, { Direction = fwdDir, Range = cfg.Range, UserId = player.UserId })
		if killer ~= nil and killerRoot ~= nil then
			local offset = killerRoot.Position - root.Position
			local flat = horizontal(offset)
			local dist = flat.Magnitude
			local cosLimit = math.cos(math.rad(cfg.ConeAngleDegrees))
			if dist <= cfg.Range and (dist < 1 or fwdDir:Dot(flat.Unit) >= cosLimit) then
				local pushDir = if dist > 0.01 then flat.Unit else fwdDir
				self:_hitKillerControl(0, cfg.SlowSeconds, cfg.SlowMultiplier, pushDir, cfg.KnockbackSpeed, 14)
				self:_broadcastVFX("KillerStunned", killerRoot.Position)
			end
		end
	end
end

-- Legacy entry point: maps directly to Hero [F] signature class skill
function AbilityManager.UseSurvivorAbility(self: AbilityManager, player: Player)
	self:UseHeroAbility(player, "F")
end

--------------------------------------------------------------------------------
-- Killer Hybrid Abilities ([Q] Primary / [R] Secondary)
--------------------------------------------------------------------------------

--[[
	Stitch Snare: a dark stitched patch on the ground, not a glowing disc. Survivors only
	make it out up close (SnareController fades it in by distance); the Killer always sees
	its own snares. Never collides or blocks raycasts.
]]
function AbilityManager._spawnSnare(self: AbilityManager, position: Vector3, spec: GameConfigs.KillerAbilitySpec)
	while #self._snares >= MAX_SNARES do
		local oldest = table.remove(self._snares, 1)
		if oldest ~= nil then
			oldest.Part:Destroy()
		end
	end

	local radius = spec.Range or 6.5
	-- Lie on whatever is under the Killer (terrain, a deck, a ramp).
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { self._snareFolder }
	for _, p in Players:GetPlayers() do
		if p.Character ~= nil then
			table.insert(ignore, p.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(position, Vector3.new(0, -14, 0), params)
	local ground = if hit then hit.Position else position - Vector3.new(0, 3, 0)
	local up = if hit then hit.Normal else Vector3.yAxis
	local right = up:Cross(Vector3.zAxis)
	if right.Magnitude < 0.1 then
		right = up:Cross(Vector3.xAxis)
	end
	right = right.Unit
	local base = CFrame.fromMatrix(ground + up * 0.06, right, up)

	local model = Instance.new("Model")
	model.Name = "StitchSnare"
	model:SetAttribute("Radius", radius)
	local killer = self._context.Killer
	model:SetAttribute("OwnerUserId", if killer then killer.UserId else 0)

	local function piece(name: string, size: Vector3, cf: CFrame, color: Color3, transparency: number, shape: Enum.PartType?): Part
		local part = Instance.new("Part")
		part.Name = name
		if shape ~= nil then
			part.Shape = shape
		end
		part.Size = size
		part.CFrame = cf
		part.Color = color
		part.Material = Enum.Material.Fabric
		part.Transparency = transparency
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part:SetAttribute("BaseTransparency", transparency)
		part.Parent = model
		return part
	end

	-- Faint dark patch of cloth over the whole trigger area.
	local patch = piece(
		"Patch",
		Vector3.new(0.06, radius * 2, radius * 2),
		base * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(30, 10, 12),
		0.86,
		Enum.PartType.Cylinder
	)
	model.PrimaryPart = patch
	-- A ring of cross-stitches along the edge and two long stitches across it.
	local stitchColor = Color3.fromRGB(96, 18, 22)
	local count = 10
	for k = 1, count do
		local angle = (k / count) * math.pi * 2
		local at = base * CFrame.new(math.cos(angle) * radius * 0.82, 0.04, math.sin(angle) * radius * 0.82)
			* CFrame.Angles(0, -angle, 0)
		piece(`Stitch{k}a`, Vector3.new(0.14, 0.05, 1.5), at * CFrame.Angles(0, math.rad(45), 0), stitchColor, 0.3)
		piece(`Stitch{k}b`, Vector3.new(0.14, 0.05, 1.5), at * CFrame.Angles(0, math.rad(-45), 0), stitchColor, 0.3)
	end
	piece("SeamA", Vector3.new(0.12, 0.05, radius * 1.3), base * CFrame.new(0, 0.04, 0) * CFrame.Angles(0, math.rad(30), 0), stitchColor, 0.45)
	piece("SeamB", Vector3.new(0.12, 0.05, radius * 1.3), base * CFrame.new(0, 0.04, 0) * CFrame.Angles(0, math.rad(-60), 0), stitchColor, 0.45)
	-- The button eye in the middle.
	piece("Button", Vector3.new(0.12, 1.3, 1.3), base * CFrame.new(0, 0.06, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(16, 6, 8), 0.15, Enum.PartType.Cylinder)
	model.Parent = self._snareFolder

	table.insert(self._snares, {
		Part = model,
		Position = position,
		ExpiresAt = os.clock() + (spec.DurationSeconds or 48),
		Radius = radius,
		SlowMultiplier = spec.SpeedMultiplier or 0.52,
	})
end

function AbilityManager.UseKillerAbility(self: AbilityManager, player: Player, slot: KillerAbilitySlot)
	if not self._running or self._destroyed or not self._context.CanUseAbilities() then
		return
	end
	local killer = self._context.Killer
	if killer == nil or player ~= killer then
		return
	end
	if self._pursuit ~= nil or self._mimicTransforming then
		return
	end
	local stunnedUntil = killer:GetAttribute("StunnedUntil")
	if type(stunnedUntil) == "number" and serverNow() < stunnedUntil then
		return
	end

	local pair = GameConfigs.KillerAbilities[self._context.KillerId]
	if pair == nil then
		return
	end

	-- Mimic uses AlternatePrimary (BlackSunPounce) while in TrueForm!
	local spec: GameConfigs.KillerAbilitySpec
	if slot == "Primary" then
		if self._context.KillerId == "Mimic" and self._mimicForm == "TrueForm" and pair.AlternatePrimary ~= nil then
			spec = pair.AlternatePrimary
		else
			spec = pair.Primary
		end
	else
		spec = pair.Secondary
	end

	local now = os.clock()
	local cdKey = `{killer.UserId}:{slot}`
	-- Mimic allows manual early revert on [R] while in TrueForm without waiting for CD!
	local isManualMimicRevert = self._context.KillerId == "Mimic" and slot == "Secondary" and self._mimicForm == "TrueForm"
	if not isManualMimicRevert and now < (self._cooldowns[cdKey] or 0) then
		return
	end

	local root = getRoot(killer)
	if root == nil then
		return
	end

	local id = spec.Id
	local kUid = killer.UserId

	-- OriginalX [Q] Crimson Pursuit: strictly gated by 100% Bloodlust + LoS target in 15..65 studs (or StudioTestDummy bot)!
	if id == "CrimsonPursuit" then
		if self._bloodlust < GameConfigs.Passives.Bloodlust.Max then
			self:_sendCooldown(killer, slot, 0, id, nil, "NeedBloodlust")
			return
		end
		local target, dummyTarget = self:_findCrimsonPursuitTarget(killer, root)
		if target == nil and dummyTarget == nil then
			self:_sendCooldown(killer, slot, 0, id, nil, "NoTargetLoS")
			return
		end
		self:_startCrimsonPursuit(killer, root, target, dummyTarget, spec)
		return
	end

	-- Mimic [R] BlackSunAwakening: live toggle Disguise <-> TrueForm!
	if id == "BlackSunAwakening" then
		if self._mimicForm == "Disguise" then
			self:_toggleMimicForm(killer, "TrueForm", false)
		else
			self:_toggleMimicForm(killer, "Disguise", true)
		end
		return
	end

	self._cooldowns[cdKey] = now + spec.CooldownSeconds
	self:_sendCooldown(killer, slot, spec.CooldownSeconds, id)

	if id == "GodsTrickery" then
		local dur = spec.DurationSeconds or 6.0
		self:_spawnDecoy(root.CFrame, Color3.fromRGB(220, 22, 42), dur)
		self:_setKillerStealth(true, dur, true)
		self:_applySpeedBuff(killer, dur, spec.SpeedMultiplier or 1.12)
		self:_broadcastVFX("StealthSmoke", root.Position, { UserId = kUid, AbilityId = id, Color = Color3.fromRGB(220, 22, 42) })
		-- Ping nearest survivor (or StudioTestDummy in solo tests) so OriginalX can stalk & build Bloodlust
		local nearestPos: Vector3? = nil
		local nearestDist = spec.Range or 140
		for _, surv in self._context.Survivors do
			if self._context.Health:IsActive(surv) then
				local sRoot = getRoot(surv)
				if sRoot ~= nil then
					local d = (sRoot.Position - root.Position).Magnitude
					if d <= nearestDist then
						nearestDist = d
						nearestPos = sRoot.Position
					end
				end
			end
		end
		if nearestPos == nil then
			local _, dummyRoot = getLiveDummy()
			if dummyRoot ~= nil and (dummyRoot.Position - root.Position).Magnitude <= nearestDist then
				nearestPos = dummyRoot.Position
			end
		end
		if nearestPos ~= nil then
			Remotes.Events.LoudNoise:FireClient(killer, nearestPos, "GodsTrickery")
		end
	elseif id == "CrimsonSpin" then
		local dur = spec.DurationSeconds or 2.2
		killer:SetAttribute("SpinDashUntil", serverNow() + dur)
		self:_applySpeedBuff(killer, dur, spec.SpeedMultiplier or 1.52)
		self:_broadcastVFX("CrimsonSpin", root.Position, { Color = Color3.fromRGB(238, 28, 48), Duration = dur, UserId = kUid, AbilityId = id })
		-- Ramming a survivor mid-spin hits them and bounces Classic X back.
		self:_watchClassicContact(killer, "Spin", dur)
	elseif id == "StaticMirage" then
		local dur = spec.DurationSeconds or 4.5
		self:_spawnDecoy(root.CFrame, Color3.fromRGB(32, 92, 245), dur)
		self:_setKillerStealth(true, dur, true)
		self:_applySpeedBuff(killer, dur, spec.SpeedMultiplier or 1.14)
		self:_broadcastVFX("StealthSmoke", root.Position, { UserId = kUid, AbilityId = id, Color = Color3.fromRGB(45, 95, 255) })
	elseif id == "VoidShockwave" then
		local radius = spec.Range or 26
		self:_broadcastVFX("VoidShockwave", root.Position, { Radius = radius, UserId = kUid, AbilityId = id })
		self._context.Altars:DamageNearbyAltars(root.Position, radius, 10)
		for _, survivor in self._context.Survivors do
			if self._context.Health:IsActive(survivor) and not self._context.IsSuper(survivor) then
				local sRoot = getRoot(survivor)
				if sRoot ~= nil and (sRoot.Position - root.Position).Magnitude <= radius then
					self:_applySlow(survivor, spec.DurationSeconds or 3.2, spec.SpeedMultiplier or 0.65)
				end
			end
		end
	elseif id == "UnstoppableShell" then
		local dur = spec.DurationSeconds or 5.5
		killer:SetAttribute("UnstoppableUntil", serverNow() + dur)
		self:_applySpeedBuff(killer, dur, spec.SpeedMultiplier or 1.14)
		self:_broadcastVFX("JuggernautShell", root.Position, { UserId = kUid, AbilityId = id })
	elseif id == "CrimsonLunge" then
		local dur = spec.DurationSeconds or 4.5
		self:_setKillerStealth(true, dur, true)
		self:_applySpeedBuff(killer, dur, spec.SpeedMultiplier or 1.34)
		self:_broadcastVFX("StealthSmoke", root.Position, { UserId = kUid, AbilityId = id, Color = Color3.fromRGB(245, 76, 26) })
	elseif id == "StitchSnare" then
		self:_spawnSnare(root.Position, spec)
		self:_broadcastVFX("SnarePlaced", root.Position, { UserId = kUid, AbilityId = id })
	elseif id == "FalseLunge" then
		local dur = spec.DurationSeconds or 2.2
		self:_setKillerStealth(true, dur, true)
		self:_applySpeedBuff(killer, dur, spec.SpeedMultiplier or 1.36)
		self:_broadcastVFX("KillerSurge", root.Position, { Color = Color3.fromRGB(48, 120, 255), UserId = kUid, AbilityId = id })
	elseif id == "BlackSunPounce" then
		local dur = spec.DurationSeconds or 2.4
		local radius = spec.Range or 15
		local look = horizontal(root.CFrame.LookVector)
		local dir = if look.Magnitude > 0.05 then look.Unit else Vector3.new(0, 0, -1)
		self:_applySpeedBuff(killer, dur, spec.SpeedMultiplier or 1.55)
		Remotes.Events.ApplyKnockback:FireClient(killer, dir * 68 + Vector3.new(0, 18, 0))
		self:_broadcastVFX("BlackSunPounce", root.Position, { Direction = dir, Radius = radius, UserId = kUid, AbilityId = id })
		-- Ground impact slam after leap arc!
		task.delay(0.38, function()
			if self._destroyed or killer.Parent == nil then
				return
			end
			local landRoot = getRoot(killer)
			if landRoot == nil then
				return
			end
			self:_broadcastVFX("BlackSunSlam", landRoot.Position, { Radius = radius, UserId = kUid })
			for _, surv in self._context.Survivors do
				if self._context.Health:IsActive(surv) and not self._context.IsSuper(surv) then
					local sRoot = getRoot(surv)
					if sRoot ~= nil and (sRoot.Position - landRoot.Position).Magnitude <= radius then
						self:_applySlow(surv, 2.5, 0.58)
					end
				end
			end
		end)
	end
end

--------------------------------------------------------------------------------
-- Update loop (Bloodlust chase gain, Mimic Beast timer, Ring Boost drain, Snares)
--------------------------------------------------------------------------------

-- Opens a Super-style flight window for a survivor (FlightRules "Ability" profile).
function AbilityManager._grantFlight(self: AbilityManager, player: Player, seconds: number)
	if seconds <= 0 or self._context.IsSuper(player) then
		return
	end
	player:SetAttribute("FlightWindow", seconds)
	player:SetAttribute("FlightUntil", serverNow() + seconds)
end

function AbilityManager._update(self: AbilityManager, dt: number)
	local now = os.clock()
	local sNow = serverNow()

	-- Flight referee for killers and survivors who may fly (the Super has its own).
	local flyers: { Player } = table.clone(self._context.Survivors)
	if self._context.Killer ~= nil then
		table.insert(flyers, self._context.Killer)
	end
	self._flightReferee:Update(flyers, dt)

	if self._stealthEndsAt > 0 and now >= self._stealthEndsAt then
		self:_setKillerStealth(false)
	end

	-- Mimic TrueForm auto-revert after 18s
	if self._context.KillerId == "Mimic" and self._mimicForm == "TrueForm" and self._mimicBeastEndsAt > 0 and now >= self._mimicBeastEndsAt then
		local killer = self._context.Killer
		if killer ~= nil and killer.Parent ~= nil then
			self:_toggleMimicForm(killer, "Disguise", true)
		end
	end

	-- OriginalX Bloodlust passive: +7%/sec while visibly chasing a survivor (or StudioTestDummy bot) within 45 studs!
	if self._context.KillerId == "OriginalX" and self._pursuit == nil and self._bloodlust < GameConfigs.Passives.Bloodlust.Max then
		local killer = self._context.Killer
		local kRoot = if killer then getRoot(killer) else nil
		if killer ~= nil and kRoot ~= nil then
			local cfg = GameConfigs.Passives.Bloodlust
			local dummy, dummyRoot = getLiveDummy()
			local ignoreList: { Instance } = {}
			if killer.Character ~= nil then table.insert(ignoreList, killer.Character) end
			for _, s in self._context.Survivors do
				if s.Character ~= nil then table.insert(ignoreList, s.Character) end
			end
			if dummy ~= nil then table.insert(ignoreList, dummy) end
			local chasing = false
			local stalking = false
			for _, surv in self._context.Survivors do
				if self._context.Health:IsActive(surv) or self._context.IsSuper(surv) then
					local sRoot = getRoot(surv)
					if sRoot ~= nil and (sRoot.Position - kRoot.Position).Magnitude <= cfg.ChaseRange then
						stalking = true
						if hasLineOfSight(kRoot.Position + Vector3.new(0, 1.8, 0), sRoot.Position + Vector3.new(0, 1.5, 0), ignoreList) then
							chasing = true
							break
						end
					end
				end
			end
			if not chasing and dummyRoot ~= nil and (dummyRoot.Position - kRoot.Position).Magnitude <= cfg.ChaseRange then
				stalking = true
				if hasLineOfSight(kRoot.Position + Vector3.new(0, 1.8, 0), dummyRoot.Position + Vector3.new(0, 1.5, 0), ignoreList) then
					chasing = true
				end
			end
			if chasing then
				self:_setBloodlust(self._bloodlust + cfg.ChaseGainPerSecond * dt)
			elseif stalking then
				self:_setBloodlust(self._bloodlust + cfg.StalkGainPerSecond * dt)
			end
		end
	end

	-- Expire shields, counter guards & tick ModernSpeedster Ring Boost drain (2.5 rings/s)
	local rbCfg = GameConfigs.Passives.RingBoost
	for _, surv in self._context.Survivors do
		if surv.Parent ~= nil then
			local shUntil = surv:GetAttribute("EnergyShieldUntil")
			if type(shUntil) == "number" and sNow >= shUntil then
				surv:SetAttribute("EnergyShieldUntil", nil)
				surv:SetAttribute("EnergyShieldHits", nil)
			end
			local cgUntil = surv:GetAttribute("CounterGuardUntil")
			if type(cgUntil) == "number" and sNow >= cgUntil then
				surv:SetAttribute("CounterGuardUntil", nil)
			end
			if self._ringBoostActive[surv] then
				local stunned = surv:GetAttribute("StunnedUntil")
				local isStunned = type(stunned) == "number" and sNow < stunned
				if not self._context.Health:IsActive(surv) or self._context.IsSuper(surv) or isStunned then
					self:_stopRingBoost(surv)
				else
					local accum = (self._ringDrainAccum[surv] or 0) + rbCfg.DrainRingsPerSecond * dt
					if accum >= 1 then
						local whole = math.floor(accum)
						self._ringDrainAccum[surv] = accum - whole
						self._context.Health:SpendRings(surv, whole)
						if self._context.Health:GetRings(surv) <= 0 then
							self:_stopRingBoost(surv)
						end
					else
						self._ringDrainAccum[surv] = accum
					end
				end
			end
		else
			self._ringBoostActive[surv] = nil
			self._ringDrainAccum[surv] = nil
		end
	end

	-- Stitch Snares
	local killer = self._context.Killer
	for i = #self._snares, 1, -1 do
		local snare = self._snares[i]
		local triggeredBy: Player? = nil
		if now < snare.ExpiresAt then
			for _, survivor in self._context.Survivors do
				if self._context.Health:IsActive(survivor) and not self._context.IsSuper(survivor) then
					local sRoot = getRoot(survivor)
					if sRoot ~= nil and (horizontal(sRoot.Position - snare.Position)).Magnitude <= snare.Radius then
						triggeredBy = survivor
						break
					end
				end
			end
		end

		if triggeredBy ~= nil or now >= snare.ExpiresAt then
			snare.Part:Destroy()
			table.remove(self._snares, i)
			if triggeredBy ~= nil then
				self:_applySlow(triggeredBy, SNARE_SLOW_SECONDS, snare.SlowMultiplier)
				local victimRoot = getRoot(triggeredBy)
				self:_broadcastVFX("SnareTriggered", if victimRoot then victimRoot.Position else snare.Position, {
					VictimUserId = triggeredBy.UserId,
					Duration = SNARE_SLOW_SECONDS,
				})
				if killer ~= nil and killer.Parent ~= nil then
					Remotes.Events.LoudNoise:FireClient(killer, snare.Position, "StitchSnare")
					if self._context.AurasEnabled() then
						Remotes.Events.AuraReveal:FireClient(killer, triggeredBy.UserId, 4)
					end
				end
			end
		end
	end
end

function AbilityManager.Start(self: AbilityManager)
	if self._running or self._destroyed then
		return
	end
	self._running = true
	task.spawn(function()
		local last = os.clock()
		while self._running do
			task.wait(TICK_SECONDS)
			local now = os.clock()
			self:_update(math.clamp(now - last, 0.02, 0.5))
			last = now
		end
	end)
end

function AbilityManager.Destroy(self: AbilityManager)
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._running = false
	self:_stopClassicContact()
	self._flightReferee:Clear()
	self:_endPursuit(false, "Destroy")
	self:_setKillerStealth(false)
	for _, snare in self._snares do
		snare.Part:Destroy()
	end
	table.clear(self._snares)
	table.clear(self._ringBoostActive)
	table.clear(self._ringDrainAccum)
	self._snareFolder:Destroy()
	self._decoyFolder:Destroy()

	local participants: { Player } = table.clone(self._context.Survivors)
	if self._context.Killer ~= nil then
		table.insert(participants, self._context.Killer)
	end
	for _, player in participants do
		if player.Parent ~= nil then
			for _, attr in PLAYER_ABILITY_ATTRIBUTES do
				player:SetAttribute(attr, nil)
			end
		end
	end
end

return AbilityManager
