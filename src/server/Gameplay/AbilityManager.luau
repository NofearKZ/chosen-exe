--!strict
--[[
	AbilityManager (server, one instance per match)
	Server-authoritative Survivor Class Abilities and Killer Hybrid Archetype Abilities.

	Survivor active skills (ClassAbility remote, [F]):
	  - Stunner    Guard Bash: short-range shockwave that stuns & knocks back the Killer.
	  - Controller Telekinetic Push: medium-range directional wave pushing & slowing the Killer.
	  (Runner & Scanner benefits are passive / client aura detection.)

	Killer hybrid abilities (KillerAbility remote, [Q] Primary / [R] Secondary):
	  - OriginalX   Phantom Dash (Chaser) / Shadow Veil (Stealth)
	  - AncientX    Void Shockwave (Controller) / Unstoppable Shell (Juggernaut)
	  - CursedPlush Static Ambush (Stealth) / Glitch Snare (Controller)
	  - Mimic       Hollow Mask (Stealth) / Predator Surge (Chaser)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local AltarSystem = require(script.Parent.AltarSystem)
local HealthSystem = require(script.Parent.HealthSystem)

type SurvivorClass = GameConfigs.SurvivorClass
type KillerAbilitySlot = GameConfigs.KillerAbilitySlot

export type AbilityContext = {
	Killer: Player?,
	KillerId: string,
	Survivors: { Player },
	ClassOf: { [Player]: SurvivorClass },
	Health: HealthSystem.HealthSystem,
	Altars: AltarSystem.AltarSystem,
	GetRecipients: () -> { Player },
	IsSuper: (Player) -> boolean,
	CanUseAbilities: () -> boolean,
	AurasEnabled: () -> boolean,
}

type Snare = {
	Part: BasePart,
	Position: Vector3,
	ExpiresAt: number,
	Radius: number,
	SlowMultiplier: number,
}

local MAX_SNARES = 3
local SNARE_SLOW_SECONDS = 3.5
local TICK_SECONDS = 0.15
local PLAYER_ABILITY_ATTRIBUTES = {
	"KillerStealth",
	"SpeedBuffUntil",
	"SpeedBuffMultiplier",
	"SlowedUntil",
	"SlowMultiplier",
	"UnstoppableUntil",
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

local function horizontal(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

function AbilityManager.new(context: AbilityContext): AbilityManager
	local folder = Instance.new("Folder")
	folder.Name = "MatchSnares"
	folder.Parent = workspace

	return setmetatable({
		_context = context,
		_cooldowns = {},
		_stealthEndsAt = 0,
		_stealthBonusOnAttack = false,
		_stealthSavedTransparencies = {},
		_snares = {},
		_snareFolder = folder,
		_running = false,
		_destroyed = false,
	} :: AbilityFields, AbilityManager)
end

--------------------------------------------------------------------------------
-- Helpers & VFX
--------------------------------------------------------------------------------

function AbilityManager._broadcastVFX(self: AbilityManager, effectType: string, position: Vector3, extra: any?)
	for _, recipient in self._context.GetRecipients() do
		if recipient.Parent ~= nil then
			Remotes.Events.GameVFX:FireClient(recipient, effectType, position, extra)
		end
	end
end

function AbilityManager._sendCooldown(self: AbilityManager, caster: Player, key: string, cooldownSeconds: number, abilityId: string)
	if caster.Parent ~= nil then
		Remotes.Events.AbilityFeedback:FireClient(caster, {
			Key = key,
			CooldownSeconds = cooldownSeconds,
			AbilityId = abilityId,
			CasterUserId = caster.UserId,
		})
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

function AbilityManager.IsKillerUnstoppable(self: AbilityManager): boolean
	local killer = self._context.Killer
	if killer == nil then
		return false
	end
	local untilTime = killer:GetAttribute("UnstoppableUntil")
	return type(untilTime) == "number" and serverNow() < untilTime
end

-- Breaks Killer stealth when attacking; Mimic gets a brief haste when breaking Hollow Mask.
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
			self:_broadcastVFX("KillerSurge", root.Position, { Color = Color3.fromRGB(220, 235, 255) })
		end
	end
end

--------------------------------------------------------------------------------
-- Survivor Class Abilities ([F])
--------------------------------------------------------------------------------

function AbilityManager.UseSurvivorAbility(self: AbilityManager, player: Player)
	if not self._running or self._destroyed or not self._context.CanUseAbilities() then
		return
	end
	if not table.find(self._context.Survivors, player) then
		return
	end
	if self._context.IsSuper(player) or not self._context.Health:IsActive(player) then
		return
	end
	local stunnedUntil = player:GetAttribute("StunnedUntil")
	if type(stunnedUntil) == "number" and serverNow() < stunnedUntil then
		return
	end

	local class = self._context.ClassOf[player]
	local root = getRoot(player)
	if root == nil then
		return
	end

	local killer = self._context.Killer
	local killerRoot = if killer then getRoot(killer) else nil
	local now = os.clock()

	if class == "Stunner" then
		local cfg = GameConfigs.ClassAbilities.Stunner
		local cdKey = `{player.UserId}:Class`
		if now < (self._cooldowns[cdKey] or 0) then
			return
		end
		self._cooldowns[cdKey] = now + cfg.CooldownSeconds
		self:_sendCooldown(player, "Class", cfg.CooldownSeconds, "GuardBash")
		self:_broadcastVFX("StunnerBash", root.Position, { Radius = cfg.Range })

		if killer ~= nil and killerRoot ~= nil then
			local offset = killerRoot.Position - root.Position
			if offset.Magnitude <= cfg.Range then
				local unstoppable = self:IsKillerUnstoppable()
				local stunDur = if unstoppable then cfg.StunSeconds * 0.25 else cfg.StunSeconds
				local knockSpeed = if unstoppable then cfg.KnockbackSpeed * 0.35 else cfg.KnockbackSpeed
				killer:SetAttribute("StunnedUntil", serverNow() + stunDur)
				local flat = horizontal(offset)
				local dir = if flat.Magnitude > 0.01 then flat.Unit else horizontal(root.CFrame.LookVector).Unit
				Remotes.Events.ApplyKnockback:FireClient(killer, dir * knockSpeed + Vector3.new(0, 18, 0))
				self:_broadcastVFX("KillerStunned", killerRoot.Position)
			end
		end
	elseif class == "Controller" then
		local cfg = GameConfigs.ClassAbilities.Controller
		local cdKey = `{player.UserId}:Class`
		if now < (self._cooldowns[cdKey] or 0) then
			return
		end
		self._cooldowns[cdKey] = now + cfg.CooldownSeconds
		self:_sendCooldown(player, "Class", cfg.CooldownSeconds, "TelekineticPush")

		local look = horizontal(root.CFrame.LookVector)
		local dir = if look.Magnitude > 0.01 then look.Unit else Vector3.new(0, 0, -1)
		self:_broadcastVFX("TelekineticWave", root.Position + dir * 4, { Direction = dir, Range = cfg.Range })

		if killer ~= nil and killerRoot ~= nil then
			local offset = killerRoot.Position - root.Position
			local flat = horizontal(offset)
			local dist = flat.Magnitude
			local cosLimit = math.cos(math.rad(cfg.ConeAngleDegrees))
			if dist <= cfg.Range and (dist < 1 or dir:Dot(flat.Unit) >= cosLimit) then
				local unstoppable = self:IsKillerUnstoppable()
				local pushSpeed = if unstoppable then cfg.KnockbackSpeed * 0.3 else cfg.KnockbackSpeed
				local pushDir = if dist > 0.01 then flat.Unit else dir
				Remotes.Events.ApplyKnockback:FireClient(killer, pushDir * pushSpeed + Vector3.new(0, 14, 0))
				if not unstoppable then
					self:_applySlow(killer, cfg.SlowSeconds, cfg.SlowMultiplier)
				end
				self:_broadcastVFX("KillerStunned", killerRoot.Position)
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Killer Hybrid Abilities ([Q] Primary / [R] Secondary)
--------------------------------------------------------------------------------

function AbilityManager._spawnSnare(self: AbilityManager, position: Vector3, spec: GameConfigs.KillerAbilitySpec)
	while #self._snares >= MAX_SNARES do
		local oldest = table.remove(self._snares, 1)
		if oldest ~= nil then
			oldest.Part:Destroy()
		end
	end

	local part = Instance.new("Part")
	part.Name = "GlitchSnare"
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(0.25, (spec.Range or 6) * 2, (spec.Range or 6) * 2)
	part.CFrame = CFrame.new(position.X, position.Y - 2.6, position.Z) * CFrame.Angles(0, 0, math.rad(90))
	part.Color = Color3.fromRGB(235, 95, 25)
	part.Material = Enum.Material.Neon
	part.Transparency = 0.55
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = self._snareFolder

	table.insert(self._snares, {
		Part = part,
		Position = position,
		ExpiresAt = os.clock() + (spec.DurationSeconds or 45),
		Radius = spec.Range or 6,
		SlowMultiplier = spec.SpeedMultiplier or 0.55,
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
	local stunnedUntil = killer:GetAttribute("StunnedUntil")
	if type(stunnedUntil) == "number" and serverNow() < stunnedUntil then
		return
	end

	local pair = GameConfigs.KillerAbilities[self._context.KillerId]
	if pair == nil then
		return
	end
	local spec = if slot == "Primary" then pair.Primary else pair.Secondary
	local now = os.clock()
	local cdKey = `{killer.UserId}:{slot}`
	if now < (self._cooldowns[cdKey] or 0) then
		return
	end

	local root = getRoot(killer)
	if root == nil then
		return
	end

	self._cooldowns[cdKey] = now + spec.CooldownSeconds
	self:_sendCooldown(killer, slot, spec.CooldownSeconds, spec.Id)

	local id = spec.Id
	if id == "PhantomDash" then
		self:_applySpeedBuff(killer, spec.DurationSeconds or 2.2, spec.SpeedMultiplier or 1.45)
		self:_broadcastVFX("KillerSurge", root.Position, { Color = Color3.fromRGB(230, 35, 55) })
	elseif id == "ShadowVeil" then
		self:_setKillerStealth(true, spec.DurationSeconds or 6, false)
		self:_applySpeedBuff(killer, spec.DurationSeconds or 6, spec.SpeedMultiplier or 1.08)
		self:_broadcastVFX("StealthSmoke", root.Position)
	elseif id == "VoidShockwave" then
		local radius = spec.Range or 24
		self:_broadcastVFX("VoidShockwave", root.Position, { Radius = radius })
		self._context.Altars:DamageNearbyAltars(root.Position, radius, 8)
		for _, survivor in self._context.Survivors do
			if self._context.Health:IsActive(survivor) and not self._context.IsSuper(survivor) then
				local sRoot = getRoot(survivor)
				if sRoot ~= nil and (sRoot.Position - root.Position).Magnitude <= radius then
					self:_applySlow(survivor, spec.DurationSeconds or 3.0, spec.SpeedMultiplier or 0.7)
				end
			end
		end
	elseif id == "UnstoppableShell" then
		local dur = spec.DurationSeconds or 5.0
		killer:SetAttribute("UnstoppableUntil", serverNow() + dur)
		self:_applySpeedBuff(killer, dur, spec.SpeedMultiplier or 1.12)
		self:_broadcastVFX("JuggernautShell", root.Position)
	elseif id == "StaticAmbush" then
		local dur = spec.DurationSeconds or 5.0
		self:_setKillerStealth(true, dur, false)
		self:_applySpeedBuff(killer, dur, spec.SpeedMultiplier or 1.25)
		self:_broadcastVFX("StealthSmoke", root.Position)
	elseif id == "GlitchSnare" then
		self:_spawnSnare(root.Position, spec)
		self:_broadcastVFX("SnarePlaced", root.Position)
	elseif id == "HollowMask" then
		local dur = spec.DurationSeconds or 6.0
		self:_setKillerStealth(true, dur, true)
		self:_applySpeedBuff(killer, dur, spec.SpeedMultiplier or 1.05)
		self:_broadcastVFX("StealthSmoke", root.Position)
	elseif id == "PredatorSurge" then
		local dur = spec.DurationSeconds or 3.5
		local range = spec.Range or 130
		self:_applySpeedBuff(killer, dur, spec.SpeedMultiplier or 1.32)
		self:_broadcastVFX("KillerSurge", root.Position, { Color = Color3.fromRGB(200, 225, 255) })
		-- Reveal nearest active survivor via LoudNoise (never reveals Chosen identity).
		local nearestPos: Vector3? = nil
		local nearestDist = range
		for _, survivor in self._context.Survivors do
			if self._context.Health:IsActive(survivor) then
				local sRoot = getRoot(survivor)
				if sRoot ~= nil then
					local d = (sRoot.Position - root.Position).Magnitude
					if d <= nearestDist then
						nearestDist = d
						nearestPos = sRoot.Position
					end
				end
			end
		end
		if nearestPos ~= nil then
			Remotes.Events.LoudNoise:FireClient(killer, nearestPos, "PredatorSurge")
		end
	end
end

--------------------------------------------------------------------------------
-- Update loop (stealth expiry & Glitch Snares)
--------------------------------------------------------------------------------

function AbilityManager._update(self: AbilityManager)
	local now = os.clock()
	if self._stealthEndsAt > 0 and now >= self._stealthEndsAt then
		self:_setKillerStealth(false)
	end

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
				self:_broadcastVFX("SnareTriggered", snare.Position)
				if killer ~= nil and killer.Parent ~= nil then
					Remotes.Events.LoudNoise:FireClient(killer, snare.Position, "GlitchSnare")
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
		while self._running do
			self:_update()
			task.wait(TICK_SECONDS)
		end
	end)
end

function AbilityManager.Destroy(self: AbilityManager)
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._running = false
	self:_setKillerStealth(false)
	for _, snare in self._snares do
		snare.Part:Destroy()
	end
	table.clear(self._snares)
	self._snareFolder:Destroy()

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
