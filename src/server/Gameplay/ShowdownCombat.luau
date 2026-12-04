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
local PLAYER_ATTRIBUTES = { "IsSuper", "SuperRings", "SuperMaxRings" }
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

-- Teammates (or the Super) collected map rings.
function ShowdownCombat.AddSuperRings(self: ShowdownCombat, amount: number)
	if amount > 0 then
		self:_changeRings(math.floor(amount) * SuperConfig.SuperRingsPerPickup)
	end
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

-- The Killer hit the Super: -8 rings (unless Aura Dash invulnerability is active).
function ShowdownCombat.OnKillerHitSuper(self: ShowdownCombat)
	if not self._superActive or os.clock() < self._invulnerableUntil then
		return
	end
	self:_changeRings(-SuperConfig.RingsLostPerKillerHit)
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
	if unstoppable then
		stunSeconds *= 0.35
	end
	killer:SetAttribute("StunnedUntil", serverNow() + stunSeconds)

	if killerRoot ~= nil then
		local away = killerRoot.Position - fromPosition
		local flat = Vector3.new(away.X, 0, away.Z)
		local direction = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(0, 0, 1)
		local kbSpeed = if unstoppable then SuperConfig.KnockbackSpeed * 0.4 else SuperConfig.KnockbackSpeed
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
	local distance = if killerRoot then (killerRoot.Position - root.Position).Magnitude else math.huge

	if ability == "HomingStrike" then
		-- The client dashes first; the server accepts the hit only when close enough.
		self._cooldowns[ability] = now + SuperConfig.HomingStrikeCooldownSeconds
		if distance <= SuperConfig.HomingStrikeHitRange then
			self:_hitKiller(root.Position, SuperConfig.HomingStrikeDuelDamage)
		end
	elseif ability == "ChaosBurst" then
		self._cooldowns[ability] = now + SuperConfig.ChaosBurstCooldownSeconds
		for _, recipient in self._context.GetRecipients() do
			if recipient.Parent ~= nil then
				Remotes.Events.GameVFX:FireClient(recipient, "ChaosBurst", root.Position, { Radius = SuperConfig.ChaosBurstRadius })
			end
		end
		if distance <= SuperConfig.ChaosBurstRadius then
			self:_hitKiller(root.Position, SuperConfig.ChaosBurstDuelDamage)
		end
	elseif ability == "AuraDash" then
		if self._rings <= SuperConfig.AuraDashRingCost then
			return
		end
		self._cooldowns[ability] = now + SuperConfig.AuraDashCooldownSeconds
		self._invulnerableUntil = now + SuperConfig.AuraDashInvulnerableSeconds
		self:_changeRings(-SuperConfig.AuraDashRingCost)
		for _, recipient in self._context.GetRecipients() do
			if recipient.Parent ~= nil then
				Remotes.Events.GameVFX:FireClient(recipient, "AuraDash", root.Position)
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

-- Transforms the Chosen (if any) and opens the portals.
function ShowdownCombat.Start(self: ShowdownCombat, chosen: Player?)
	if self._running or self._finished then
		return
	end
	self._running = true
	self:_setPortals("Open")

	if chosen ~= nil and chosen.Parent ~= nil and self._context.Health:IsInPlay(chosen) then
		self._context.Health:Revive(chosen)
		self._super = chosen
		self._superActive = true
		-- Set before the swap so CharacterAdded handlers know this is the Super morph.
		chosen:SetAttribute("IsSuper", true)

		local morphName = self._context.GetSuperMorph(chosen)
		local morph = if morphName then StyleApplier.SwapToMorph(chosen, morphName) else nil
		if morph == nil and chosen.Character ~= nil then
			-- Fallback visual so the phase stays testable without morph assets.
			local highlight = Instance.new("Highlight")
			highlight.Name = "SuperAura"
			highlight.FillColor = Color3.fromRGB(255, 215, 0)
			highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
			highlight.FillTransparency = 0.4
			highlight.Parent = chosen.Character
			self._highlight = highlight
		end

		local random = Random.new()
		self._maxRings = random:NextInteger(SuperConfig.StartRingsMin, SuperConfig.StartRingsMax)
		self._rings = self._maxRings
		chosen:SetAttribute("BaseWalkSpeed", SuperConfig.SuperWalkSpeed)
		self:_publishRings()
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
		local drainAccumulator = 0
		while self._running do
			task.wait(TICK_SECONDS)
			if not self._running then
				break
			end
			self:_checkPortals()
			drainAccumulator += TICK_SECONDS
			if drainAccumulator >= 1 then
				drainAccumulator -= 1
				self:_changeRings(-SuperConfig.RingDrainPerSecond)
			end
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
	local super = self._super
	if super ~= nil and super.Parent ~= nil then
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
