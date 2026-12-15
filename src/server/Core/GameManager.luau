--!strict
--[[
	GameManager (server)
	Runs one match at a time through the state machine:

	  Waiting    participants arrive (match server) and spawn in the arena with their
	             class accessories from ServerStorage.StyleAccessories; intro countdown.
	  Draft      Ranked only: 30 s ban & pick (DraftManager); the event is announced.
	  InProgress altars, health (Healthy -> Injured -> Downed -> Void Cocoon), hidden Chosen,
	             60/40 handicap, dynamic events, rings, 30:00 timer, hidden impact.
	  Showdown   7 emeralds restored: Super form, evacuation portals or the 1v1 duel.
	  Ended      results, ranked MMR, class mastery, medals, then back to the lobby.

	Match sources: Matchmaker.LocalMatchStarted (Studio test mode, same server) and
	Matchmaker.MatchInfoLoaded (reserved match server).
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local WorldMoods = require(ReplicatedStorage.Shared.Configs.WorldMoods)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local ImpactTracker = require(script.Parent.ImpactTracker)
local Matchmaker = require(script.Parent.Matchmaker)
local PlayerDataManager = require(script.Parent.PlayerDataManager)
local DailyQuestsManager = require(script.Parent.Parent.Systems.DailyQuestsManager)
local AdminAccess = require(script.Parent.Parent.Systems.AdminAccess)
local Analytics = require(script.Parent.Parent.Systems.Analytics)
local BadgeAwarder = require(script.Parent.Parent.Systems.BadgeAwarder)
local MatchVictoryHandler = require(script.Parent.Parent.Systems.MatchVictoryHandler)

local Gameplay = script.Parent.Parent.Gameplay
local AbilityManager = require(Gameplay.AbilityManager)
local AltarSystem = require(Gameplay.AltarSystem)
local ChosenSelector = require(Gameplay.ChosenSelector)
local DraftManager = require(Gameplay.DraftManager)
local HandicapManager = require(Gameplay.HandicapManager)
local HealthSystem = require(Gameplay.HealthSystem)
local MatchEventsManager = require(Gameplay.MatchEventsManager)
local MatchTimer = require(Gameplay.MatchTimer)
local RingField = require(Gameplay.RingField)
local RingMonitorSystem = require(Gameplay.RingMonitorSystem)
local ShowdownCombat = require(Gameplay.ShowdownCombat)
local StyleApplier = require(Gameplay.StyleApplier)

type MatchInfo = Matchmaker.MatchInfo
type MatchState = GameConfigs.MatchState
type Role = GameConfigs.Role
type SurvivorClass = GameConfigs.SurvivorClass
type MatchOutcome = PlayerDataManager.MatchOutcome
type Verdict = ImpactTracker.Verdict

export type EndReason = "AllResolved" | "Duel" | "Timeout" | "KillerLeft"

type ActiveMatch = {
	Info: MatchInfo,
	OnKillerAttack: (Player) -> (),
	OnPing: (Player, unknown, unknown) -> (),
	OnClassAbility: (Player) -> (),
	OnHeroAbility: (Player, unknown) -> (),
	OnKillerAbility: (Player, unknown) -> (),
	OnPassiveAction: (Player, unknown) -> (),
	OnRequestReturnToLobby: (Player) -> (),
	AbortForStudio: () -> (),
	AdminAbort: (keepPlayers: boolean) -> (),
	StudioSpawnDummy: (Player) -> (),
	StudioTriggerSuper: (Player) -> (),
}

local HealthConfig = GameConfigs.Health
local MatchFlow = GameConfigs.MatchFlow
local MATCH_ATTRIBUTES = {
	"InMatch",
	"MatchId",
	"MatchRole",
	"HeroId",
	"StyleId",
	"StyleRarity",
	"KillerId",
	"SurvivorClass",
	"BaseWalkSpeed",
	"StunnedUntil",
	"StunImmuneUntil",
	"SlowedUntil",
	"SlowMultiplier",
	"SpeedBoostUntil",
}

-- Killer melee. The Killer aims at where survivors were on its own screen (one round trip
-- plus the interpolation buffer in the past), so the server also tests each survivor
-- rewound along its velocity by that delay. The rewind is capped so speed boosts and
-- springs cannot create huge reach.
local ATTACK_COOLDOWN_SLACK = 0.25 -- remote arrival jitter; the client still waits the full cooldown
local ATTACK_INTERP_SECONDS = 0.1 -- other characters render about this far in the past
local ATTACK_MAX_REWIND = 0.45 -- seconds of survivor movement we rewind at most
local ATTACK_MAX_REWIND_STUDS = 10
local ATTACK_POINT_BLANK = 5 -- inside this horizontal distance any facing counts
local ATTACK_MAX_DY = 9
local ATTACK_KILLER_LEAD = 0.3 -- seconds: the server sees the Killer this far behind its own screen
local SUMMARY_TEXT_SECONDS_CASUAL = 7.7
local SUMMARY_TEXT_SECONDS_RANKED = 11.1
local SUMMARY_LOBBY_SECONDS = 10
local RANKED_LEAVE_PENALTY = 25
local RANKED_SUPER_LMS_BONUS = 15

local GameManager = {}

local started = false
local busy = false
local activeMatch: ActiveMatch? = nil

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

local function getRoot(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root ~= nil and root:IsA("BasePart") then root else nil
end

local function horizontal(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

local function getSpawnCFrames(folderName: string): { CFrame }
	local cframes: { CFrame } = {}
	local folder = workspace:FindFirstChild(folderName)
	if folder ~= nil then
		for _, child in folder:GetChildren() do
			if child:IsA("BasePart") then
				table.insert(cframes, child.CFrame + Vector3.new(0, 3, 0))
			end
		end
	end
	if #cframes == 0 then
		warn(`[GameManager] Workspace.{folderName} has no spawn parts (see SETUP_STUDIO.md); using the origin`)
		table.insert(cframes, CFrame.new(0, 10, 0))
	end
	return cframes
end

local function sortedKeys<T>(dictionary: { [string]: T }): { string }
	local keys: { string } = {}
	for key in dictionary do
		table.insert(keys, key)
	end
	table.sort(keys)
	return keys
end

local function outcomeForVerdict(verdict: Verdict, role: Role): MatchOutcome
	if verdict == "Draw" then
		return "Draw"
	end
	if (verdict == "Survivors") == (role == "Survivor") then
		return "Win"
	end
	return "Loss"
end

local function clearMatchAttributes(player: Player)
	for _, name in MATCH_ATTRIBUTES do
		player:SetAttribute(name, nil)
	end
end

local function waitForParticipants(info: MatchInfo): (Player?, { Player })
	local waitSeconds = if Matchmaker.IsMatchServer() then MatchFlow.WaitForPlayersSeconds else 0
	local deadline = os.clock() + waitSeconds
	while true do
		local killer = if info.KillerUserId ~= 0 then Players:GetPlayerByUserId(info.KillerUserId) else nil
		local survivors: { Player } = {}
		for _, userId in info.SurvivorUserIds do
			local player = Players:GetPlayerByUserId(userId)
			if player ~= nil then
				table.insert(survivors, player)
			end
		end
		local everyone = #survivors == #info.SurvivorUserIds and (info.KillerUserId == 0 or killer ~= nil)
		if everyone or os.clock() >= deadline then
			return killer, survivors
		end
		task.wait(0.5)
	end
end

--------------------------------------------------------------------------------
-- One match
--------------------------------------------------------------------------------

local function runMatch(info: MatchInfo)
	local killer, survivors = waitForParticipants(info)
	local participants: { Player } = table.clone(survivors)
	if killer ~= nil then
		table.insert(participants, 1, killer)
	end
	local testMatch = RunService:IsStudio() or info.AdminTest == true
	if #survivors == 0 and not (testMatch and killer ~= nil) then
		warn(`[GameManager] match {info.MatchId}: no survivors arrived, cancelling`)
		busy = false
		Matchmaker.ReturnToLobby(participants)
		return
	end

	local state: MatchState = "Waiting"
	local ended = false
	local victoryCutscenePlaying = false
	local cleanedUp = false
	local matchMode: "Casual" | "Ranked" = if info.IsRanked then "Ranked" else "Casual"
	local emeraldsRestored = 0
	local extraState: { [string]: any } = {}
	local connections: { RBXScriptConnection } = {}
	local expectRespawn: { [Player]: boolean } = {}
	local altarPercentByPlayer: { [Player]: number } = {}
	local superFormPlayers: { [Player]: boolean } = {}
	local returnedPlayers: { [Player]: boolean } = {}
	-- Admin restart: the next match starts on this server, so nobody is sent to the lobby.
	local keepPlayers = false

	local function getRecipients(): { Player }
		local list: { Player } = {}
		for _, player in participants do
			if player.Parent ~= nil then
				table.insert(list, player)
			end
		end
		return list
	end

	-- MatchStateChanged never contains the Chosen.
	local function broadcastState(extra: { [string]: any }?)
		if extra ~= nil then
			for key, value in extra do
				extraState[key] = value
			end
		end
		local payload: { [string]: any } = {
			State = state,
			MatchId = info.MatchId,
			Mode = info.Mode,
			KillerUserId = info.KillerUserId,
			SurvivorUserIds = info.SurvivorUserIds,
			EmeraldsRestored = emeraldsRestored,
			EmeraldsRequired = GameConfigs.Match.EmeraldsRequired,
		}
		for key, value in extraState do
			payload[key] = value
		end
		for _, player in getRecipients() do
			Remotes.Events.MatchStateChanged:FireClient(player, payload)
		end
	end

	for _, player in participants do
		player:SetAttribute("InMatch", true)
		player:SetAttribute("MatchId", info.MatchId)
		player:SetAttribute("MatchRole", if player == killer then "Killer" else "Survivor")
	end
	broadcastState()

	-- Analytics funnel + the Chosen's badge (real matches only).
	if info.AdminTest ~= true then
		for _, player in participants do
			local role = if player == killer then "Killer" else "Survivor"
			Analytics.Onboarding(player, Analytics.OnboardingSteps.FirstMatchJoined)
			Analytics.FunnelStart(player, "Match", info.MatchId)
			Analytics.FunnelStep(player, "Match", 1, "Started", Analytics.Fields(`Role - {role}`, `Mode - {info.Mode}`))
			table.insert(
				connections,
				player:GetAttributeChangedSignal("IsSuper"):Connect(function()
					if player:GetAttribute("IsSuper") == true then
						BadgeAwarder.Award(player, "ChosenAwakened")
					end
				end)
			)
		end
	end

	----------------------------------------------------------------------------
	-- Heroes, styles and killer: Ranked draft or Casual loadouts
	----------------------------------------------------------------------------

	local events = MatchEventsManager.new(info.Mode, getRecipients)
	local heroOf: { [Player]: string } = {}
	local styleOf: { [Player]: string } = {}
	local classOf: { [Player]: SurvivorClass } = {}
	local killerId: string

	if info.IsRanked then
		state = "Draft"
		broadcastState({ Event = events:GetAnnouncement() })
		events:Announce()
		local draft = DraftManager.new(killer, survivors, events:GetAnnouncement())
		local result = draft:Run()
		draft:Destroy()
		killerId = result.KillerId
		for _, survivor in survivors do
			local styleId = result.SurvivorStyles[survivor] or "Speedster_Default"
			if GameConfigs.Styles[styleId] == nil then
				styleId = "Speedster_Default"
			end
			styleOf[survivor] = styleId
			heroOf[survivor] = GameConfigs.Styles[styleId].Hero
		end
	else
		local studioKillerAttr = if RunService:IsStudio() then workspace:GetAttribute("StudioTestKiller") else nil
		if info.AdminKillerId ~= nil and GameConfigs.Killers[info.AdminKillerId] ~= nil then
			killerId = info.AdminKillerId
		elseif type(studioKillerAttr) == "string" and GameConfigs.Killers[studioKillerAttr] ~= nil then
			killerId = studioKillerAttr
		else
			-- The killer the player picked in the lobby, or a random one.
			if killer ~= nil then
				PlayerDataManager.WaitForProfile(killer, 10)
			end
			local picked = if killer ~= nil then PlayerDataManager.GetEquippedKiller(killer) else nil
			if picked ~= nil then
				killerId = picked
			else
				local killerIds = sortedKeys(GameConfigs.Killers)
				killerId = killerIds[Random.new():NextInteger(1, #killerIds)]
			end
		end
		for _, survivor in survivors do
			PlayerDataManager.WaitForProfile(survivor, 10)
			local forced = if info.AdminStyles ~= nil then info.AdminStyles[tostring(survivor.UserId)] else nil
			local styleId = forced or PlayerDataManager.GetEquippedStyle(survivor) or GameConfigs.Data.StarterStyles[1]
			if GameConfigs.Styles[styleId] == nil then
				styleId = "Speedster_Default"
			end
			styleOf[survivor] = styleId
			heroOf[survivor] = GameConfigs.Styles[styleId].Hero
		end
	end

	for _, survivor in survivors do
		local hero = GameConfigs.SurvivorHeroes[heroOf[survivor]]
		classOf[survivor] = if hero then hero.Class else "Runner"
	end

	----------------------------------------------------------------------------
	-- Subsystems
	----------------------------------------------------------------------------

	-- A solo Killer Studio test has no survivors; the handicap still needs a count.
	local handicap = HandicapManager.new(math.max(#survivors, 1))
	local chosen = ChosenSelector.new(info.Mode, survivors, killer)
	local health = HealthSystem.new(survivors, classOf)
	local impact = ImpactTracker.new(survivors, killer)
	local timer = MatchTimer.new(GameConfigs.Match.TimeLimitSeconds, getRecipients)
	local showdown: ShowdownCombat.ShowdownCombat? = nil

	-- World mood: the arena is always night. Tension (Night -> NightTense) rises with match
	-- time and restored emeralds (whichever is further along) and peaks in the Showdown.
	local function publishCorruption(elapsedSeconds: number)
		local value
		if state == "Showdown" then
			value = 1
		else
			local byTime = elapsedSeconds / GameConfigs.Match.TimeLimitSeconds
			local byEmeralds = emeraldsRestored / GameConfigs.Match.EmeraldsRequired
			value = math.clamp(math.max(byTime, byEmeralds), 0, 1) * WorldMoods.MaxProgressCorruption
		end
		value = math.floor(value * 1000 + 0.5) / 1000
		if workspace:GetAttribute(WorldMoods.CorruptionAttribute) ~= value then
			workspace:SetAttribute(WorldMoods.CorruptionAttribute, value)
		end
		if workspace:GetAttribute("RestoredAltars") ~= emeraldsRestored then
			workspace:SetAttribute("RestoredAltars", emeraldsRestored)
		end
	end
	local lastElapsed = 0
	publishCorruption(0)

	local function broadcastVFX(effectType: string, position: Vector3, extra: any?)
		for _, recipient in getRecipients() do
			Remotes.Events.GameVFX:FireClient(recipient, effectType, position, extra)
		end
	end

	local rings = RingField.new(function(player: Player): boolean
		local currentShowdown = showdown
		if currentShowdown ~= nil and currentShowdown:IsSuper(player) then
			return true
		end
		return health:IsActive(player)
	end, function(player: Player, amount: number)
		local root = getRoot(player)
		if root ~= nil then
			broadcastVFX("RingPickup", root.Position)
		end
		local currentShowdown = showdown
		if currentShowdown ~= nil and currentShowdown:GetSuper() ~= nil then
			currentShowdown:AddSuperRings(amount)
		else
			health:AddRings(player, amount)
		end
	end)

	local ringMonitors = RingMonitorSystem.new({
		CanBreak = function(player: Player): boolean
			if state ~= "InProgress" and state ~= "Showdown" then
				return false
			end
			local currentShowdown = showdown
			if currentShowdown ~= nil and currentShowdown:IsSuper(player) then
				return true
			end
			return health:IsActive(player)
		end,
		GrantRings = function(player: Player, amount: number, pos: Vector3)
			local currentShowdown = showdown
			if currentShowdown ~= nil and currentShowdown:GetSuper() ~= nil then
				currentShowdown:AddSuperRings(amount)
			else
				health:AddRings(player, amount)
			end
			broadcastVFX("MonitorBreak", pos, { UserId = player.UserId, Rings = amount })
		end,
	})

	local altars = AltarSystem.new({
		Survivors = survivors,
		Killer = killer,
		GetClass = function(player: Player): SurvivorClass
			return classOf[player] or "Runner"
		end,
		CanCharge = function(player: Player): boolean
			return state == "InProgress" and health:IsActive(player)
		end,
		GetModifier = function(name: string, default: number): number
			return events:GetModifier(name, default)
		end,
	})

	local abilities = AbilityManager.new({
		Killer = killer,
		KillerId = killerId,
		Survivors = survivors,
		HeroOf = heroOf,
		ClassOf = classOf,
		Health = health,
		Altars = altars,
		Rings = rings,
		GetRecipients = getRecipients,
		IsSuper = function(player: Player): boolean
			local currentShowdown = showdown
			return currentShowdown ~= nil and currentShowdown:IsSuper(player)
		end,
		CanUseAbilities = function(): boolean
			return not ended and not victoryCutscenePlaying and (state == "InProgress" or state == "Showdown")
		end,
		AurasEnabled = function(): boolean
			return events:GetModifier("AuraRevealEnabled", 1) ~= 0
		end,
		OnPursuitHit = function(target: Player): boolean
			local currentShowdown = showdown
			if currentShowdown ~= nil and currentShowdown:IsSuper(target) then
				currentShowdown:OnKillerHitSuper()
				return true
			end
			return health:ApplyHit(target, killer) ~= nil
		end,
		TriggerAwaken = function(player: Player): boolean
			local currentShowdown = showdown
			return currentShowdown ~= nil and currentShowdown:TriggerAwaken(player)
		end,
		TriggerSuperOverdrive = function(player: Player): (boolean, number)
			local currentShowdown = showdown
			if currentShowdown == nil then
				return false, 0
			end
			return currentShowdown:TriggerSuperOverdrive(player)
		end,
	})

	----------------------------------------------------------------------------
	-- Characters: spawn, accessories, respawns
	----------------------------------------------------------------------------

	local survivorSpawns = getSpawnCFrames(GameConfigs.World.SurvivorSpawns)
	local killerSpawns = getSpawnCFrames(GameConfigs.World.KillerSpawns)
	local spawnOf: { [Player]: CFrame } = {}
	for index, survivor in survivors do
		spawnOf[survivor] = survivorSpawns[(index - 1) % #survivorSpawns + 1]
	end
	if killer ~= nil then
		spawnOf[killer] = killerSpawns[1]
	end

	local function prepareCharacter(player: Player, cframe: CFrame?)
		if player == killer then
			local killerCfg = GameConfigs.Killers[killerId]
			local morphName = if killerCfg then killerCfg.Morph else ""
			if morphName ~= "" then
				expectRespawn[player] = true
				local before = player.Character
				local morphed = StyleApplier.SwapToKillerMorph(player, morphName, cframe)
				if morphed ~= nil then
					if morphed == before then
						-- Mesh skin on the same character: no respawn will follow.
						expectRespawn[player] = nil
					end
					return
				end
				expectRespawn[player] = nil
			end
		end
		local character = player.Character
		if character == nil then
			return
		end
		-- Style accessories are disabled: characters keep clean avatar + Match Movement Light Trails!
		StyleApplier.RemoveMatchAccessories(character)
		if cframe ~= nil then
			character:PivotTo(cframe)
		end
	end

	local function sendToSpectator(player: Player)
		if player.Parent == nil then
			return
		end
		expectRespawn[player] = true
		task.spawn(function()
			pcall(function()
				player:LoadCharacter() -- respawns at the SpawnLocation (lobby / spectator area)
			end)
		end)
	end

	for _, player in participants do
		if player == killer then
			player:SetAttribute("KillerId", killerId)
			player:SetAttribute("BaseWalkSpeed", GameConfigs.Killers[killerId].BaseWalkSpeed)
		else
			local sId = styleOf[player] or "Speedster_Default"
			local sDef = GameConfigs.Styles[sId]
			player:SetAttribute("HeroId", heroOf[player])
			player:SetAttribute("StyleId", sId)
			player:SetAttribute("StyleRarity", if sDef then sDef.Rarity else "Common")
			player:SetAttribute("SurvivorClass", classOf[player])
			player:SetAttribute("BaseWalkSpeed", GameConfigs.Movement.SurvivorWalkSpeed)
		end

		table.insert(
			connections,
			player.CharacterAdded:Connect(function(character: Model)
				if ended then
					return
				end
				if expectRespawn[player] then
					expectRespawn[player] = nil
					return
				end
				if player:GetAttribute("IsSuper") == true then
					return
				end
				if player ~= killer and not health:IsInPlay(player) then
					return
				end
				-- Respawned mid-match (e.g. fell out of the map): back to the team spawn.
				character:WaitForChild("HumanoidRootPart", 5)
				prepareCharacter(player, spawnOf[player])
			end)
		)

		if player.Character == nil then
			expectRespawn[player] = true
			pcall(function()
				player:LoadCharacter()
			end)
		end
		prepareCharacter(player, spawnOf[player])
	end

	----------------------------------------------------------------------------
	-- End of match
	----------------------------------------------------------------------------

	local endMatch: (EndReason, Verdict) -> ()
	local startShowdown: () -> ()

	local function finishMatch(reason: EndReason, verdict: Verdict)
		if verdict == "Killer" and killer ~= nil then
			if victoryCutscenePlaying or ended then
				return
			end
			victoryCutscenePlaying = true
			timer:Stop()
			altars:Stop()
			MatchVictoryHandler.PlayKillerCutscene(killer, killerId, "Default", function()
				endMatch(reason, verdict)
			end)
			return
		end
		endMatch(reason, verdict)
	end

	local function checkEnd()
		if ended or victoryCutscenePlaying or (state ~= "InProgress" and state ~= "Showdown") then
			return
		end
		if killer ~= nil and killer.Parent == nil then
			endMatch("KillerLeft", "Survivors")
			return
		end
		-- Allow solo Killer Studio testing (#survivors == 0) without immediately ending the match!
		if #survivors > 0 and health:CountInPlay() == 0 then
			local escaped, eliminated = 0, 0
			for _, survivor in survivors do
				local survivorState = health:GetState(survivor)
				if survivorState == "Escaped" then
					escaped += 1
				elseif survivorState == "Eliminated" then
					eliminated += 1
				end
			end
			local verdict: Verdict = if escaped > eliminated
				then "Survivors"
				elseif escaped < eliminated then "Killer"
				else "Draw"
			finishMatch("AllResolved", verdict)
		end
	end

	local function isPlayerStayingLocally(player: Player): boolean
		return keepPlayers
			or not Matchmaker.IsMatchServer()
			or (info.AdminTest == true and AdminAccess.IsAdmin(player))
	end

	local function cleanup()
		if cleanedUp then
			return
		end
		cleanedUp = true

		state = "Intermission"
		broadcastState({ State = "Intermission" })

		MatchVictoryHandler.CleanupClients()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		activeMatch = nil

		local currentShowdown = showdown
		if currentShowdown ~= nil then
			currentShowdown:Destroy()
		end
		abilities:Destroy()
		ringMonitors:Destroy()
		rings:Destroy()
		altars:Destroy()
		health:Destroy()
		chosen:Destroy()
		handicap:Destroy()
		events:Destroy()
		timer:Destroy()
		workspace:SetAttribute(WorldMoods.CorruptionAttribute, 0)
		workspace:SetAttribute("RestoredAltars", 0)
		local oldDummy = workspace:FindFirstChild("StudioTestDummy")
		if oldDummy ~= nil then
			oldDummy:Destroy()
		end

		local returning: { Player } = {}
		for _, player in participants do
			if player.Parent ~= nil and not returnedPlayers[player] then
				returnedPlayers[player] = true
				clearMatchAttributes(player)
				-- Studio test mode, admin restarts and admins after an admin test stay here
				-- (back to the spawn with the normal avatar); everyone else goes to the lobby.
				local stays = isPlayerStayingLocally(player)
				if stays then
					pcall(function()
						player:LoadCharacter()
					end)
				end
				if not keepPlayers and not (stays and Matchmaker.IsMatchServer()) then
					table.insert(returning, player)
				end
			end
		end

		busy = false
		if info.AdminTest == true and not keepPlayers then
			Matchmaker.SetAutoQueueHeld(false)
		end
		if #returning > 0 then
			Matchmaker.ReturnToLobby(returning)
		end
	end

	local function onRequestReturnToLobby(player: Player)
		if not ended or cleanedUp or returnedPlayers[player] then
			return
		end
		if table.find(participants, player) == nil then
			return
		end

		returnedPlayers[player] = true
		MatchVictoryHandler.CleanupClient(player)
		clearMatchAttributes(player)

		local stays = isPlayerStayingLocally(player)
		if stays then
			pcall(function()
				player:LoadCharacter()
			end)
		elseif not keepPlayers then
			task.spawn(function()
				Matchmaker.ReturnToLobby({ player })
			end)
		end

		-- If every connected participant has already returned early, finish cleanup & enter Intermission now.
		local anyRemaining = false
		for _, participant in participants do
			if participant.Parent ~= nil and not returnedPlayers[participant] then
				anyRemaining = true
				break
			end
		end
		if not anyRemaining then
			cleanup()
		end
	end

	endMatch = function(reason: EndReason, verdict: Verdict)
		if ended then
			return
		end
		ended = true
		state = "Ended"
		timer:Stop()
		altars:Stop()

		-- Personal outcomes.
		local outcomes: { [Player]: MatchOutcome } = {}
		local eliminatedCount = 0
		for _, survivor in survivors do
			local survivorState = health:GetState(survivor)
			if survivorState == "Eliminated" then
				eliminatedCount += 1
			end
			if reason == "Timeout" then
				outcomes[survivor] = outcomeForVerdict(verdict, "Survivor")
			elseif reason == "Duel" then
				outcomes[survivor] = if verdict == "Survivors" and survivorState ~= "Eliminated" then "Win" else "Loss"
			elseif reason == "KillerLeft" then
				outcomes[survivor] = if survivorState == "Eliminated" then "Loss" else "Win"
			else
				outcomes[survivor] = if survivorState == "Escaped" then "Win" else "Loss"
			end
		end
		if killer ~= nil then
			if reason == "Timeout" or reason == "Duel" then
				outcomes[killer] = outcomeForVerdict(verdict, "Killer")
			elseif reason == "KillerLeft" then
				outcomes[killer] = "Loss"
			else
				local half = #survivors / 2
				outcomes[killer] = if eliminatedCount > half
					then "Win"
					elseif eliminatedCount < half then "Loss"
					else "Draw"
			end
		end

		-- Rewards and results.
		local medalsByUser: { [string]: { string } } = {}
		for player, list in impact:AwardMedals() do
			medalsByUser[tostring(player.UserId)] = list
		end

		for _, player in participants do
			local outcome = outcomes[player]
			if player.Parent ~= nil and outcome ~= nil then
				local role: Role = if player == killer then "Killer" else "Survivor"
				local isWinner = outcome == "Win"
				local survivorState = if role == "Survivor" then health:GetState(player) else nil
				local impactScore = impact:GetScore(player)
				local altarPercent = altarPercentByPlayer[player] or 0

				-- Character / entity identifier & display name for Mastery tracking.
				local characterId = if role == "Killer" then killerId else (heroOf[player] or "Speedster")
				local characterName = characterId
				if role == "Killer" then
					local killerCfg = GameConfigs.Killers[characterId]
					if killerCfg ~= nil then
						characterName = killerCfg.DisplayName
					end
				else
					local heroCfg = GameConfigs.SurvivorHeroes[characterId]
					if heroCfg ~= nil then
						characterName = heroCfg.DisplayName
					end
				end

				-- 1. MMR (Ranked only; Casual never changes MMR).
				local prevMMR = PlayerDataManager.GetMMR(player, role) or GameConfigs.Ranked.StartingMMR
				local newMMR = prevMMR
				local mmrDelta = 0
				local superLmsBonus = false
				if matchMode == "Ranked" and info.AdminTest ~= true then
					local ranked = GameConfigs.Ranked
					local baseDelta: number
					if role == "Killer" then
						baseDelta = if outcome == "Win"
							then 25
							elseif outcome == "Loss" then -18
							else 0
					else
						baseDelta = if outcome == "Win"
							then 22
							elseif outcome == "Loss" then -16
							else 0
					end

					local impactMod = math.clamp(
						impact:GetMMRModifier(player),
						ranked.ImpactModifierMin,
						ranked.ImpactModifierMax
					)
					local totalDelta = baseDelta + impactMod

					-- Bonus MMR for winning in Super Form during LMS Duel.
					local wasDuel = reason == "Duel" or (showdown ~= nil and showdown:GetScenario() == "Duel")
					if role == "Survivor" and isWinner and superFormPlayers[player] and wasDuel then
						totalDelta += RANKED_SUPER_LMS_BONUS
						superLmsBonus = true
					end

					local mmrResult = PlayerDataManager.ApplyMatchMMRDelta(player, role, outcome, totalDelta)
					if mmrResult ~= nil then
						PlayerDataManager.SyncGlobalMMR(player)
						prevMMR = mmrResult.PrevMMR
						newMMR = mmrResult.NewMMR
						mmrDelta = mmrResult.Delta
					end
				end

				-- 2. Coins (both Casual and Ranked: participation + survival/escape + altars/eliminations).
				local economy = GameConfigs.Economy
				local participationCoins = 35
				local outcomeCoins = if outcome == "Win"
					then (if role == "Killer" then 75 else 60)
					elseif outcome == "Draw" then 25
					else 10
				local objectiveCoins = if role == "Killer"
					then eliminatedCount * 30
					else (math.min(90, math.floor(altarPercent * 0.45)) + (if survivorState == "Escaped" then 35 else 0))
				local impactCoins = math.min(
					economy.MaxImpactBonusCoins,
					math.max(0, math.floor(impactScore * economy.CoinsPerImpactPoint))
				)
				local earnedCoins = if info.AdminTest == true
					then 0
					else participationCoins + outcomeCoins + objectiveCoins + impactCoins
				local spinsEarned = if outcome == "Win" and info.AdminTest ~= true then economy.MatchNormalSpinOnWin else 0
				if earnedCoins > 0 then
					PlayerDataManager.AddCoins(player, earnedCoins)
				end
				if spinsEarned > 0 then
					PlayerDataManager.AddSpins(player, spinsEarned, false)
				end

				-- 3. Per-character Mastery XP (both Casual and Ranked) + legacy ClassMastery sync.
				local prevMasteryLevel, prevMasteryXP, maxMasteryXP =
					PlayerDataManager.GetCharacterMastery(player, characterId)
				local newMasteryLevel = prevMasteryLevel
				local newMasteryXP = prevMasteryXP

				local masteryXPGain = if info.AdminTest == true
					then 0
					else (
						40 -- participation XP
						+ (if isWinner then 55 elseif outcome == "Draw" then 25 else 15)
						+ (if role == "Killer"
							then eliminatedCount * 35
							else (math.min(110, math.floor(altarPercent * 0.55))
								+ (if survivorState == "Escaped" then 30 else 0)
								+ (if superLmsBonus then 35 else 0)))
					)

				if masteryXPGain > 0 then
					local masteryResult = PlayerDataManager.AddCharacterMasteryXP(player, characterId, masteryXPGain)
					if masteryResult ~= nil then
						prevMasteryLevel = masteryResult.PrevLevel
						prevMasteryXP = masteryResult.PrevXP
						newMasteryLevel = masteryResult.NewLevel
						newMasteryXP = masteryResult.NewXP
						maxMasteryXP = masteryResult.MaxXP
					end
				end

				local masteryPoints = if info.AdminTest == true
					then 0
					else math.floor(impactScore * GameConfigs.Impact.MasteryPointsPerImpactPoint)
				local masteryLuckySpins = 0
				if masteryPoints > 0 then
					if role == "Killer" then
						local _, bonusSpins = PlayerDataManager.AddKillerMastery(player, killerId, masteryPoints)
						masteryLuckySpins = bonusSpins
					else
						local _, bonusSpins =
							PlayerDataManager.AddSurvivorMastery(player, classOf[player] or "Runner", masteryPoints)
						masteryLuckySpins = bonusSpins
					end
				end

				if info.AdminTest ~= true then
					PlayerDataManager.Update(player, function(data)
						data.Stats.MatchesPlayed += 1
					end)
					Analytics.Wallet(player, { Coins = earnedCoins, NormalSpins = spinsEarned }, "Gameplay", `Match{outcome}`)
					if masteryLuckySpins > 0 then
						Analytics.Wallet(player, { LuckySpins = masteryLuckySpins }, "Gameplay", "MasteryTier")
					end
					Analytics.Onboarding(player, Analytics.OnboardingSteps.FirstMatchFinished)
					Analytics.FunnelStep(
						player,
						"Match",
						3,
						"Finished",
						Analytics.Fields(`Role - {role}`, `Outcome - {outcome}`, `Reason - {reason}`)
					)
					Analytics.FunnelEnd(player, "Match")
					Analytics.Custom(
						player,
						"MatchLength",
						math.floor(lastElapsed),
						Analytics.Fields(`Role - {role}`, `Outcome - {outcome}`, `Mode - {info.Mode}`)
					)
					BadgeAwarder.Award(player, "FirstMatch")
					if role == "Survivor" and survivorState == "Escaped" then
						BadgeAwarder.Award(player, "FirstEscape")
					elseif role == "Killer" and isWinner then
						BadgeAwarder.Award(player, "KillerVictory")
					end
					DailyQuestsManager.RecordMetric(player, "MatchPlayed", 1)
					if isWinner then
						DailyQuestsManager.RecordMetric(player, "MatchWin", 1)
					end
				end

				-- Persist updated Coins, Mastery & MMR immediately to DataStore.
				task.spawn(PlayerDataManager.SaveNow, player)

				-- Send personal Match Summary payload via ShowMatchSummary RemoteEvent.
				MatchVictoryHandler.ShowSummaryToPlayer(player, {
					matchMode = matchMode,
					isWinner = isWinner,
					outcome = outcome,
					role = role,
					reason = reason,
					earnedCoins = earnedCoins,
					characterId = characterId,
					characterName = characterName,
					prevMasteryLevel = prevMasteryLevel,
					prevMasteryXP = prevMasteryXP,
					newMasteryLevel = newMasteryLevel,
					newMasteryXP = newMasteryXP,
					maxMasteryXP = maxMasteryXP,
					prevMMR = prevMMR,
					newMMR = newMMR,
					mmrDelta = mmrDelta,
					superLmsBonus = superLmsBonus,
					lobbyTimer = SUMMARY_LOBBY_SECONDS,
				})
			end
		end

		broadcastState({ Verdict = verdict, Reason = reason })
		print(`[GameManager] match {info.MatchId} ({matchMode}) ended: {reason}, verdict {verdict}`)

		-- Authoritative return to lobby: wait for all summary text stages to finish, then allow full 10s lobby countdown.
		local textQueueSeconds = if matchMode == "Ranked"
			then SUMMARY_TEXT_SECONDS_RANKED
			else SUMMARY_TEXT_SECONDS_CASUAL
		task.delay(textQueueSeconds + SUMMARY_LOBBY_SECONDS, cleanup)
	end

	----------------------------------------------------------------------------
	-- Wiring
	----------------------------------------------------------------------------

	health.Hit:Connect(function(victim: Player, attacker: Player?, result: HealthSystem.HitResult)
		local hitRoot = getRoot(victim)
		if hitRoot ~= nil then
			broadcastVFX(result, hitRoot.Position)
			-- Hit feedback: the victim's camera kicks out, the Killer gets the crimson splash,
			-- everyone near the Killer hears its laugh (HitFeedbackController). Cocooning is
			-- not a new hit.
			if result ~= "Cocoon" then
				local byKiller = attacker ~= nil and attacker == killer
				broadcastVFX("SurvivorHit", hitRoot.Position, {
					VictimUserId = victim.UserId,
					KillerUserId = if byKiller and attacker ~= nil then attacker.UserId else 0,
					KillerId = if byKiller then killerId else "",
				})
			end
		end
		if attacker ~= nil and attacker == killer then
			DailyQuestsManager.RecordMetric(attacker, "KillerHit", 1)
		end
		if result == "RingHit" then
			impact:RecordKiller("RingHit")
		elseif result == "Down" then
			impact:RecordKiller("Down")
		elseif result == "Cocoon" then
			impact:RecordKiller("Cocoon")
			return
		end

		-- Hits taken near the Chosen: bodyblock credit; a Stunner also reveals the Killer.
		local current = chosen:GetChosen()
		if current == nil or current == victim then
			return
		end
		local victimRoot, chosenRoot = getRoot(victim), getRoot(current)
		if victimRoot == nil or chosenRoot == nil then
			return
		end
		if (victimRoot.Position - chosenRoot.Position).Magnitude > HealthConfig.NearChosenRadius then
			return
		end
		impact:RecordBodyblock(victim)
		local aurasEnabled = events:GetModifier("AuraRevealEnabled", 1) ~= 0 -- Signal Jam turns auras off
		if classOf[victim] == "Stunner" and killer ~= nil and aurasEnabled then
			for _, survivor in survivors do
				if survivor.Parent ~= nil and health:IsInPlay(survivor) then
					Remotes.Events.AuraReveal:FireClient(survivor, killer.UserId, HealthConfig.KillerAuraRevealSeconds)
				end
			end
		end
	end)

	health.RingsScattered:Connect(function(position: Vector3, count: number)
		rings:ScatterAt(position, count)
	end)

	health.Rescued:Connect(function(target: Player, rescuer: Player)
		impact:RecordRescue(rescuer)
		DailyQuestsManager.RecordMetric(rescuer, "CocoonRescue", 1)
		local targetRoot = getRoot(target)
		if targetRoot ~= nil then
			broadcastVFX("CocoonRescue", targetRoot.Position)
		end
	end)

	health.Eliminated:Connect(function(player: Player)
		if chosen:GetChosen() == player then
			impact:RecordKiller("ChosenEliminated")
		end
		chosen:HandleSurvivorDeath(player)
		handicap:RegisterSurvivorDeath()
	end)

	health.StateChanged:Connect(function(player: Player, newState: GameConfigs.HealthState)
		if newState == "Eliminated" or newState == "Escaped" then
			sendToSpectator(player)
		end
		local currentShowdown = showdown
		if currentShowdown ~= nil then
			currentShowdown:Evaluate()
		end
		task.defer(checkEnd)
	end)

	altars.ProgressAdded:Connect(function(player: Player, percent: number)
		altarPercentByPlayer[player] = (altarPercentByPlayer[player] or 0) + percent
		impact:RecordAltarProgress(player, percent)
		DailyQuestsManager.RecordMetric(player, "AltarPercent", percent)
	end)
	altars.QTEResolved:Connect(function(player: Player, result: GameConfigs.QTEResult)
		if result == "Great" then
			impact:RecordGreatQTE(player)
			DailyQuestsManager.RecordMetric(player, "GreatQTE", 1)
		end
	end)
	altars.AltarKicked:Connect(function(kicker: Player, _altarId: string, removed: number)
		if removed > 0 then
			impact:RecordKiller("AltarKick")
			local kRoot = getRoot(kicker)
			if kRoot ~= nil then
				broadcastVFX("AltarKick", kRoot.Position)
			end
		end
	end)
	altars.AltarCompleted:Connect(function(altarId: string, restored: number)
		emeraldsRestored = restored
		publishCorruption(lastElapsed)
		broadcastState()
		-- The beam rises from the altar that was just restored.
		broadcastVFX("AltarCompleted", altars:GetAltarPosition(altarId) or Vector3.zero)
		if restored >= GameConfigs.Match.EmeraldsRequired and state == "InProgress" then
			startShowdown()
		end
	end)

	timer.Tick:Connect(function(elapsed: number)
		lastElapsed = elapsed
		publishCorruption(elapsed)
		events:Update(elapsed)
		local killerRoot = if killer then getRoot(killer) else nil
		local positions: { [Player]: Vector3 } = {}
		for _, survivor in survivors do
			local root = getRoot(survivor)
			if root ~= nil and health:IsActive(survivor) then
				positions[survivor] = root.Position
			end
		end
		impact:SampleSecond({
			KillerPosition = if killerRoot then killerRoot.Position else nil,
			SurvivorPositions = positions,
			AltarActive = altars:IsAnyAltarActive(GameConfigs.Impact.AltarActiveWindowSeconds),
			CocoonPositions = health:GetCocoonPositions(),
		})
	end)

	timer.Expired:Connect(function()
		local duel: ImpactTracker.DuelSnapshot? = nil
		local currentShowdown = showdown
		if currentShowdown ~= nil and currentShowdown:GetScenario() == "Duel" then
			local ringsFraction, hpFraction = currentShowdown:GetDuelFractions()
			duel = { SuperRingsFraction = ringsFraction, KillerHPFraction = hpFraction }
		end
		finishMatch("Timeout", impact:Arbitrate(duel))
	end)

	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player: Player)
			local isActiveMatch = not ended
				and not victoryCutscenePlaying
				and (state == "Draft" or state == "InProgress" or state == "Showdown")

			-- Ranked disconnect penalty (-25 MMR) only during an active Ranked match; Casual never penalizes.
			if isActiveMatch and matchMode == "Ranked" and info.AdminTest ~= true and not returnedPlayers[player] then
				if player == killer then
					PlayerDataManager.ApplyRankedDisconnectPenalty(player, "Killer", RANKED_LEAVE_PENALTY)
				elseif table.find(survivors, player) ~= nil and health:IsInPlay(player) then
					PlayerDataManager.ApplyRankedDisconnectPenalty(player, "Survivor", RANKED_LEAVE_PENALTY)
				end
			end

			if player == killer then
				task.defer(checkEnd)
			elseif table.find(survivors, player) then
				health:Eliminate(player, "Disconnect")
			end
		end)
	)

	startShowdown = function()
		if state ~= "InProgress" or ended or victoryCutscenePlaying then
			return
		end
		state = "Showdown"
		altars:Stop()
		publishCorruption(lastElapsed)
		broadcastState({ Scenario = "Evacuation" })
		if info.AdminTest ~= true then
			for _, player in getRecipients() do
				Analytics.FunnelStep(player, "Match", 2, "Finale")
			end
		end

		-- The Chosen may be mid-reassignment: wait briefly.
		local current = chosen:GetChosen()
		local deadline = os.clock() + MatchFlow.ChosenWaitSeconds
		while current == nil and os.clock() < deadline and not ended do
			task.wait(0.25)
			current = chosen:GetChosen()
		end
		if ended then
			return
		end

		local newShowdown = ShowdownCombat.new({
			Killer = killer,
			KillerId = killerId,
			Survivors = survivors,
			Health = health,
			GetSuperMorph = function(player: Player): string?
				local style = GameConfigs.Styles[styleOf[player] or ""]
				return if style then style.SuperMorph else nil
			end,
			GetSuperHero = function(player: Player): string?
				return heroOf[player]
			end,
			RestoreNormal = function(player: Player, cframe: CFrame)
				expectRespawn[player] = true
				player:SetAttribute("BaseWalkSpeed", GameConfigs.Movement.SurvivorWalkSpeed)
				StyleApplier.RespawnAt(player, cframe)
				prepareCharacter(player, nil)
			end,
			GetRecipients = getRecipients,
			AurasEnabled = function(): boolean
				return events:GetModifier("AuraRevealEnabled", 1) ~= 0
			end,
		})
		showdown = newShowdown

		-- SuperEndsAt (serverNow() time, 0 = no form clock) rides along with every Super
		-- state change; clients also read workspace attribute SuperEndsAt.
		newShowdown.ScenarioChanged:Connect(function(scenario: ShowdownCombat.Scenario)
			broadcastState({ Scenario = scenario, SuperEndsAt = newShowdown:GetSuperEndsAt() })
		end)
		newShowdown.SurvivorEscaped:Connect(function(player: Player, wasSuper: boolean)
			if wasSuper then
				impact:RecordSuperEscape(player)
				broadcastState({ SuperActive = false, SuperEndsAt = 0 })
			end
		end)
		newShowdown.SuperReverted:Connect(function(_player: Player)
			broadcastState({ SuperActive = false, SuperEndsAt = 0 })
		end)
		newShowdown.DuelFinished:Connect(function(winner: ShowdownCombat.DuelWinner)
			finishMatch("Duel", if winner == "Survivors" then "Survivors" else "Killer")
		end)
		-- The Super exists only after the reveal, so the Super state is announced here.
		newShowdown.SuperAwakened:Connect(function(superPlayer: Player)
			if ended then
				return
			end
			superFormPlayers[superPlayer] = true
			local superStyleId = styleOf[superPlayer] or ""
			local superStyle = if superStyleId ~= "" then GameConfigs.Styles[superStyleId] else nil
			local superHeroId = heroOf[superPlayer] or (if superStyle ~= nil then superStyle.Hero else "")
			local superRarity = if superStyle ~= nil then superStyle.Rarity else ""
			broadcastState({
				SuperActive = true,
				SuperUserId = superPlayer.UserId,
				SuperStyleId = superStyleId,
				SuperHeroId = superHeroId,
				SuperRarity = superRarity,
				SuperEndsAt = newShowdown:GetSuperEndsAt(),
			})
		end)

		newShowdown:Start(current)
	end

	----------------------------------------------------------------------------
	-- Remote handlers (dispatched while this match is active)
	----------------------------------------------------------------------------

	local killerReadyAt = 0
	local function onKillerAttack(player: Player)
		if victoryCutscenePlaying then
			return
		end
		local debugAttack = testMatch or workspace:GetAttribute("DebugKillerAttack") == true
		local function reject(reason: string)
			if debugAttack then
				print(`[KillerAttack] REJECT {player.Name}: {reason} (state {state})`)
			end
		end
		if player ~= killer or ended or (state ~= "InProgress" and state ~= "Showdown") then
			reject("role/phase")
			return
		end
		local now = os.clock()
		if now < killerReadyAt - ATTACK_COOLDOWN_SLACK then
			reject(string.format("cooldown %.2fs", killerReadyAt - now))
			return
		end
		local stunnedUntil = player:GetAttribute("StunnedUntil")
		if type(stunnedUntil) == "number" and serverNow() < stunnedUntil then
			reject(string.format("stunned %.2fs", stunnedUntil - serverNow()))
			return
		end
		local root = getRoot(player)
		if root == nil then
			reject("no HumanoidRootPart")
			return
		end
		killerReadyAt = now + HealthConfig.KillerAttackCooldownSeconds
		abilities:OnKillerAttack()
		broadcastVFX("KillerSwing", root.Position + root.CFrame.LookVector * 3, { UserId = player.UserId })

		local rawLook = horizontal(root.CFrame.LookVector)
		local look = if rawLook.Magnitude > 0.01 then rawLook.Unit else Vector3.new(0, 0, -1)
		local cosLimit = math.cos(math.rad(HealthConfig.KillerAttackAngleDegrees))
		local attackRange = if killerId == "Mimic" and abilities:GetMimicForm() == "TrueForm"
			then GameConfigs.Passives.MimicForm.BeastAttackRange
			else HealthConfig.KillerAttackRange
		local rewind = math.min(player:GetNetworkPing() * 2 + ATTACK_INTERP_SECONDS, ATTACK_MAX_REWIND)

		-- The Killer swings where its own screen shows it, which runs ahead of the server's
		-- copy by about its ping: the swing is also measured from that point.
		local lead = horizontal(root.AssemblyLinearVelocity) * math.min(player:GetNetworkPing(), ATTACK_KILLER_LEAD)
		local origins = { root.Position, root.Position + lead }

		-- Is a point within the swing (range, height up to maxDY and the forward cone)?
		-- Returns the distance.
		local function inReach(position: Vector3, maxDY: number): (boolean, number)
			local best, bestDistance = false, math.huge
			for _, origin in origins do
				local offset = position - origin
				local flat = horizontal(offset)
				local distance = flat.Magnitude
				local inFront = distance < ATTACK_POINT_BLANK or look:Dot(flat.Unit) >= cosLimit
				local ok = distance <= attackRange and math.abs(offset.Y) <= maxDY and inFront
				if ok and (not best or distance < bestDistance) then
					best, bestDistance = true, distance
				elseif not best then
					bestDistance = math.min(bestDistance, distance)
				end
			end
			return best, bestDistance
		end

		local currentShowdown = showdown
		local target: Player? = nil
		local targetDistance = math.huge
		for _, survivor in survivors do
			local isSuper = currentShowdown ~= nil and currentShowdown:IsSuper(survivor)
			local survivorState = health:GetState(survivor)
			if isSuper or survivorState == "Healthy" or survivorState == "Injured" or survivorState == "Downed" then
				local survivorRoot = getRoot(survivor)
				if survivorRoot ~= nil then
					local back = horizontal(survivorRoot.AssemblyLinearVelocity) * rewind
					if back.Magnitude > ATTACK_MAX_REWIND_STUDS then
						back = back.Unit * ATTACK_MAX_REWIND_STUDS
					end
					-- The Super can fly, so the swing reaches a little higher against it.
					local maxDY = if isSuper then GameConfigs.Super.KillerHitMaxDY else ATTACK_MAX_DY
					local okNow, distanceNow = inReach(survivorRoot.Position, maxDY)
					local okPast, distancePast = inReach(survivorRoot.Position - back, maxDY)
					local distance = math.min(if okNow then distanceNow else math.huge, if okPast then distancePast else math.huge)
					if debugAttack then
						print(
							string.format(
								"[KillerAttack]   %s %s now=%.1f past=%.1f dy=%.1f range=%.1f rewind=%.2fs -> %s",
								survivor.Name,
								tostring(survivorState),
								distanceNow,
								distancePast,
								survivorRoot.Position.Y - root.Position.Y,
								attackRange,
								rewind,
								tostring(okNow or okPast)
							)
						)
					end
					if distance < targetDistance then
						target = survivor
						targetDistance = distance
					end
				end
			end
		end

		if target == nil then
			if debugAttack then
				print(`[KillerAttack] MISS {player.Name}: no survivor in reach`)
			end
			-- Studio / admin solo Killer test: allow hitting the interactive StudioTestDummy target bot!
			if testMatch then
				local dummy = workspace:FindFirstChild("StudioTestDummy")
				local dRoot = if dummy then dummy:FindFirstChild("HumanoidRootPart") else nil
				local dHum = if dummy then dummy:FindFirstChildOfClass("Humanoid") else nil
				if dummy ~= nil and dRoot ~= nil and dRoot:IsA("BasePart") and dHum ~= nil then
					local flat = horizontal(dRoot.Position - root.Position)
					local inSwing, dist = inReach(dRoot.Position, ATTACK_MAX_DY)
					if debugAttack then
						print(string.format("[KillerAttack]   dummy dist=%.1f -> %s", dist, if inSwing then "HIT" else "MISS"))
					end
					if inSwing then
						local hp = math.max(0, dHum.Health - 30)
						dHum.Health = hp
						abilities:OnKillerHitLanded()
						local pushDir = if dist > 0.1 then flat.Unit else look
						dRoot.AssemblyLinearVelocity = pushDir * 44 + Vector3.new(0, 14, 0)
						local lbl = dummy:FindFirstChild("DummyStatusLabel", true)
						if lbl ~= nil and lbl:IsA("TextLabel") then
							lbl.Text = if hp > 0 then `DUMMY BOT  {math.ceil(hp)} / {math.ceil(dHum.MaxHealth)} HP` else "DUMMY DOWN! (Resetting...)"
						end
						broadcastVFX(if hp > 0 then "RingHit" else "Down", dRoot.Position)
						broadcastVFX("SurvivorHit", dRoot.Position, { VictimUserId = 0, KillerUserId = player.UserId, KillerId = killerId })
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
				end
			end
			return
		end
		if currentShowdown ~= nil and currentShowdown:IsSuper(target) then
			currentShowdown:OnKillerHitSuper()
			abilities:OnKillerHitLanded()
		else
			local hitRes = health:ApplyHit(target, player)
			if debugAttack then
				print(`[KillerAttack] HIT {target.Name} -> {tostring(hitRes)}`)
			end
			if hitRes ~= nil then
				abilities:OnKillerHitLanded()
			end
		end
	end

	local lastPingAt: { [Player]: number } = {}
	local function onPing(player: Player, pingType: unknown, position: unknown)
		if not table.find(survivors, player) or not health:IsInPlay(player) then
			return
		end
		if type(pingType) ~= "string" or typeof(position) ~= "Vector3" then
			return
		end
		local magnitude = (position :: Vector3).Magnitude
		if magnitude ~= magnitude or magnitude == math.huge then
			return -- NaN / infinite position
		end
		local known = false
		for _, name in GameConfigs.Pings.Types do
			if name == pingType then
				known = true
				break
			end
		end
		local now = os.clock()
		if not known or now - (lastPingAt[player] or 0) < GameConfigs.Pings.CooldownSeconds then
			return
		end
		local root = getRoot(player)
		if root ~= nil and (position - root.Position).Magnitude > GameConfigs.Pings.MaxDistance then
			return
		end
		lastPingAt[player] = now
		-- Survivors only: the Killer never receives team pings.
		for _, survivor in survivors do
			if survivor.Parent ~= nil and health:IsInPlay(survivor) then
				Remotes.Events.PingBroadcast:FireClient(survivor, player.UserId, pingType, position)
			end
		end
	end

	local function spawnStudioDummy(requester: Player)
		if not testMatch and not AdminAccess.IsAdmin(requester) then
			return
		end
		local existing = workspace:FindFirstChild("StudioTestDummy")
		if existing ~= nil then
			existing:Destroy()
		end
		local reqRoot = getRoot(requester)
		local spawnPos = if reqRoot ~= nil
			then reqRoot.Position + horizontal(reqRoot.CFrame.LookVector).Unit * 14 + Vector3.new(0, 2, 0)
			else Vector3.new(0, 16, 0)

		local ok, bot = pcall(function()
			return Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
		end)
		if not ok or bot == nil then
			return
		end
		bot.Name = "StudioTestDummy"
		local bHum = bot:FindFirstChildOfClass("Humanoid")
		if bHum ~= nil then
			bHum.MaxHealth = 150
			bHum.Health = 150
			bHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
		local head = bot:FindFirstChild("Head")
		if head ~= nil and head:IsA("BasePart") then
			local bb = Instance.new("BillboardGui")
			bb.Size = UDim2.fromOffset(220, 34)
			bb.StudsOffsetWorldSpace = Vector3.new(0, 2.8, 0)
			bb.AlwaysOnTop = true
			bb.Parent = head
			local lbl = Instance.new("TextLabel")
			lbl.Name = "DummyStatusLabel"
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
			lbl.BackgroundTransparency = 0.25
			lbl.Font = Enum.Font.RobotoMono
			lbl.TextSize = 14
			lbl.TextColor3 = Color3.fromRGB(255, 224, 92)
			lbl.Text = "DUMMY BOT  150 / 150 HP"
			lbl.Parent = bb
		end
		bot:PivotTo(CFrame.new(spawnPos))
		bot.Parent = workspace
	end

	activeMatch = {
		Info = info,
		OnKillerAttack = onKillerAttack,
		OnPing = onPing,
		OnClassAbility = function(player: Player)
			abilities:UseHeroAbility(player, "F")
		end,
		OnHeroAbility = function(player: Player, slot: unknown)
			if slot == "Q" or slot == "E" or slot == "F" or slot == "C" then
				abilities:UseHeroAbility(player, slot)
			end
		end,
		OnKillerAbility = function(player: Player, slot: unknown)
			if slot == "Primary" or slot == "Secondary" then
				abilities:UseKillerAbility(player, slot)
			end
		end,
		OnPassiveAction = function(player: Player, action: unknown)
			if action == "SpinJump" or action == "RingBoostStart" or action == "RingBoostStop" then
				abilities:UsePassiveAction(player, action)
			end
		end,
		OnRequestReturnToLobby = onRequestReturnToLobby,
		AbortForStudio = function()
			if not RunService:IsStudio() or ended then
				return
			end
			ended = true
			state = "Ended"
			timer:Stop()
			altars:Stop()
			cleanup()
		end,
		-- Admin: stop now (or let the results screen finish). keep = an admin restart follows,
		-- so nobody leaves the arena; otherwise it ends like a normal match.
		AdminAbort = function(keep: boolean)
			if keep then
				keepPlayers = true
			end
			if ended then
				return -- the results delay calls cleanup soon
			end
			ended = true
			state = "Ended"
			timer:Stop()
			altars:Stop()
			cleanup()
		end,
		StudioSpawnDummy = spawnStudioDummy,
		StudioTriggerSuper = function(requester: Player)
			if ended or not (RunService:IsStudio() or AdminAccess.IsAdmin(requester)) then
				return
			end
			if state == "InProgress" and table.find(survivors, requester) ~= nil then
				emeraldsRestored = GameConfigs.Match.EmeraldsRequired
				publishCorruption(lastElapsed)
				startShowdown()
				task.defer(function()
					local currentShowdown = showdown
					if currentShowdown ~= nil then
						currentShowdown:TriggerAwaken(requester)
					end
				end)
			end
		end,
	}

	----------------------------------------------------------------------------
	-- Intro -> InProgress
	----------------------------------------------------------------------------

	-- Nobody moves during the countdown: the server anchors every participant's root (and
	-- re-anchors a character that is swapped or respawned meanwhile), then lets go at the start.
	local function setFrozen(frozen: boolean)
		for _, player in participants do
			if player.Parent == nil then
				continue
			end
			player:SetAttribute("MatchFrozen", if frozen then true else nil)
			local character = player.Character
			local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
			if root ~= nil and root:IsA("BasePart") and root.Anchored ~= frozen then
				root.Anchored = frozen
				if frozen then
					root.AssemblyLinearVelocity = Vector3.zero
				end
			end
		end
	end

	state = "Waiting"
	local introEndsAt = serverNow() + MatchFlow.IntroSeconds
	broadcastState({ StartsAt = introEndsAt, KillerId = killerId })
	local introDeadline = os.clock() + MatchFlow.IntroSeconds
	while os.clock() < introDeadline and not ended do
		setFrozen(true)
		task.wait(0.1)
	end
	setFrozen(false)
	if ended then
		return
	end

	state = "InProgress"
	health:Start()
	rings:Start()
	ringMonitors:Start()
	altars:Start()
	abilities:Start()
	timer:Start()
	broadcastState()
	print(`[GameManager] match {info.MatchId} in progress: {#survivors} survivor(s), killer {killerId}`)

	task.spawn(function()
		chosen:Start() -- yields briefly for game pass checks
	end)
	task.defer(checkEnd)
end

--------------------------------------------------------------------------------
-- Lifecycle
--------------------------------------------------------------------------------

local function playersOf(info: MatchInfo): { Player }
	local players: { Player } = {}
	for _, userId in info.SurvivorUserIds do
		local player = Players:GetPlayerByUserId(userId)
		if player ~= nil then
			table.insert(players, player)
		end
	end
	local killer = if info.KillerUserId ~= 0 then Players:GetPlayerByUserId(info.KillerUserId) else nil
	if killer ~= nil then
		table.insert(players, killer)
	end
	return players
end

local function onMatch(info: MatchInfo)
	if busy then
		warn(`[GameManager] match {info.MatchId} refused: another match is running on this server`)
		local players = playersOf(info)
		for _, player in players do
			Remotes.Events.Notify:FireClient(player, "MatchBusy")
		end
		Matchmaker.ReturnToLobby(players)
		return
	end

	busy = true
	local ok, err = pcall(runMatch, info)
	if not ok then
		warn(`[GameManager] match {info.MatchId} crashed during setup: {err}`)
		busy = false
		activeMatch = nil
		local players = playersOf(info)
		for _, player in players do
			clearMatchAttributes(player)
			Remotes.Events.Notify:FireClient(player, "MatchCrashed")
		end
		Matchmaker.ReturnToLobby(players)
	end
end

--------------------------------------------------------------------------------
-- Arena admin panel: restart as any Killer / survivor style (no rewards)
--------------------------------------------------------------------------------

local adminRestarting = false
local adminLastAction: { [Player]: number } = {}

local function adminRestart(admin: Player, role: Role, pickId: string)
	if adminRestarting then
		Remotes.Events.Notify:FireClient(admin, "AdminBusy")
		return
	end
	adminRestarting = true

	-- Keep the other players' current roles and styles where possible.
	local match = activeMatch
	local currentKiller: Player? = nil
	local currentKillerId: string? = nil
	if match ~= nil and match.Info.KillerUserId ~= 0 then
		currentKiller = Players:GetPlayerByUserId(match.Info.KillerUserId)
		local attr = if currentKiller then currentKiller:GetAttribute("KillerId") else nil
		currentKillerId = if type(attr) == "string" then attr else nil
	end
	local styles: { [string]: string } = {}
	for _, player in Players:GetPlayers() do
		local styleId = player:GetAttribute("StyleId")
		if type(styleId) == "string" and GameConfigs.Styles[styleId] ~= nil then
			styles[tostring(player.UserId)] = styleId
		end
	end

	Matchmaker.SetAutoQueueHeld(true)
	for _, player in Players:GetPlayers() do
		Matchmaker.LeaveQueue(player)
	end
	if match ~= nil then
		match.AdminAbort(true)
	end
	local deadline = os.clock() + GameConfigs.Admin.RestartWaitSeconds
	while busy and os.clock() < deadline do
		task.wait(0.25)
	end
	if busy or admin.Parent == nil then
		adminRestarting = false
		if admin.Parent ~= nil then
			Remotes.Events.Notify:FireClient(admin, "AdminBusy")
		end
		return
	end
	task.wait(0.75) -- let the respawned characters settle

	local others: { Player } = {}
	for _, player in Players:GetPlayers() do
		if player ~= admin then
			table.insert(others, player)
		end
	end

	local killerPlayer: Player? = nil
	local killerId: string? = nil
	local survivorIds: { number } = {}
	if role == "Killer" then
		killerPlayer = admin
		killerId = pickId
		for _, player in others do
			table.insert(survivorIds, player.UserId)
		end
	else
		styles[tostring(admin.UserId)] = pickId
		if currentKiller ~= nil and currentKiller ~= admin and currentKiller.Parent ~= nil then
			killerPlayer = currentKiller
			killerId = currentKillerId
		elseif #others > 0 then
			killerPlayer = others[1]
		end
		table.insert(survivorIds, admin.UserId)
		for _, player in others do
			if player ~= killerPlayer then
				table.insert(survivorIds, player.UserId)
			end
		end
	end

	local info: MatchInfo = {
		MatchId = `ADMIN-{string.sub(HttpService:GenerateGUID(false), 1, 8)}`,
		Mode = "Casual",
		IsRanked = false,
		KillerUserId = if killerPlayer then killerPlayer.UserId else 0,
		SurvivorUserIds = survivorIds,
		CreatedAt = os.time(),
		AdminTest = true,
		AdminKillerId = killerId,
		AdminStyles = styles,
	}
	print(`[GameManager] admin {admin.Name} restarts the arena as {role} ({pickId})`)
	adminRestarting = false
	onMatch(info)
end

local function onAdminAction(player: Player, action: unknown, payload: unknown)
	if not Matchmaker.IsArenaPlace() or not AdminAccess.IsAdmin(player) then
		return
	end
	local now = os.clock()
	if now - (adminLastAction[player] or 0) < GameConfigs.Admin.ActionCooldownSeconds then
		return
	end
	adminLastAction[player] = now

	local match = activeMatch
	if action == "Restart" and type(payload) == "table" then
		local data = payload :: { [string]: any }
		local id = data.Id
		if type(id) ~= "string" then
			return
		end
		if data.Role == "Killer" and GameConfigs.Killers[id] ~= nil then
			task.spawn(adminRestart, player, "Killer", id)
		elseif data.Role == "Survivor" and GameConfigs.Styles[id] ~= nil then
			task.spawn(adminRestart, player, "Survivor", id)
		end
	elseif action == "SpawnDummy" then
		if match ~= nil then
			match.StudioSpawnDummy(player)
		end
	elseif action == "TriggerSuper" then
		if match ~= nil then
			match.StudioTriggerSuper(player)
		end
	elseif action == "EndMatch" then
		if match ~= nil then
			match.AdminAbort(false)
		end
	end
end

function GameManager.IsBusy(): boolean
	return busy
end

function GameManager.Start()
	if started then
		return
	end
	started = true

	Matchmaker.LocalMatchStarted:Connect(onMatch)
	Matchmaker.MatchInfoLoaded:Connect(onMatch)

	Remotes.Events.AdminAction.OnServerEvent:Connect(onAdminAction)
	Players.PlayerRemoving:Connect(function(player: Player)
		adminLastAction[player] = nil
	end)

	Remotes.Events.KillerAttack.OnServerEvent:Connect(function(player: Player)
		local match = activeMatch
		if match ~= nil then
			match.OnKillerAttack(player)
		end
	end)

	Remotes.Events.PingRequest.OnServerEvent:Connect(function(player: Player, pingType: unknown, position: unknown)
		local match = activeMatch
		if match ~= nil then
			match.OnPing(player, pingType, position)
		end
	end)

	Remotes.Events.ClassAbility.OnServerEvent:Connect(function(player: Player)
		local match = activeMatch
		if match ~= nil then
			match.OnClassAbility(player)
		end
	end)

	Remotes.Events.HeroAbility.OnServerEvent:Connect(function(player: Player, slot: unknown)
		local match = activeMatch
		if match ~= nil then
			match.OnHeroAbility(player, slot)
		end
	end)

	Remotes.Events.KillerAbility.OnServerEvent:Connect(function(player: Player, slot: unknown)
		local match = activeMatch
		if match ~= nil then
			match.OnKillerAbility(player, slot)
		end
	end)

	Remotes.Events.PassiveAction.OnServerEvent:Connect(function(player: Player, action: unknown)
		local match = activeMatch
		if match ~= nil then
			match.OnPassiveAction(player, action)
		end
	end)

	Remotes.Events.RequestReturnToLobby.OnServerEvent:Connect(function(player: Player)
		local match = activeMatch
		if match ~= nil then
			match.OnRequestReturnToLobby(player)
		end
	end)

	-- Studio-only solo dev testing actions (strictly ignored on live Roblox servers!)
	Remotes.Events.StudioDevAction.OnServerEvent:Connect(function(player: Player, action: unknown, payload: unknown)
		if not RunService:IsStudio() then
			return
		end
		local match = activeMatch
		if action == "SwitchRole" and type(payload) == "table" then
			local data = payload :: { [string]: any }
			local wantRole = if data.Role == "Killer" then "Killer" else "Survivor"
			workspace:SetAttribute("StudioTestRole", wantRole)
			if type(data.KillerId) == "string" and GameConfigs.Killers[data.KillerId] ~= nil then
				workspace:SetAttribute("StudioTestKiller", data.KillerId)
			end
			if match ~= nil then
				match.AbortForStudio()
			end
			task.delay(0.3, function()
				if player.Parent ~= nil then
					Matchmaker.SelectRole(player, wantRole :: any)
					Matchmaker.JoinQueue(player, "Casual")
				end
			end)
		elseif action == "SpawnDummy" then
			if match ~= nil then
				match.StudioSpawnDummy(player)
			end
		elseif action == "TriggerSuper" then
			if match ~= nil then
				match.StudioTriggerSuper(player)
			end
		end
	end)
end

return GameManager
