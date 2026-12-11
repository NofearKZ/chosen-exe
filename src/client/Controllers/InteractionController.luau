--!strict
--[[
	InteractionController (client)
	Context actions near objects; the server re-checks range, role and state.

	  Survivor  hold E at an altar (Workspace.Altars)      -> AltarInteract(altarId, holding)
	            hold E at a teammate's Void Cocoon          -> CocoonBreak(userId, holding)
	  Killer    LMB attack (server picks the target)        -> KillerAttack()
	            E at a charged altar                        -> AltarKick(altarId)

	Disabled in Super form (MovementController owns LMB/Q/E there).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TouchLayout = require(script.Parent.Parent.Util.TouchLayout)
local UI = require(script.Parent.Parent.Util.UI)

type TargetKind = "Altar" | "Cocoon" | "Kick"
type Target = {
	Kind: TargetKind,
	Id: string, -- altar id, or cocoon owner's UserId as a string
	Instance: Instance,
}

local AltarConfig = GameConfigs.Altars
local HealthConfig = GameConfigs.Health

local player = Players.LocalPlayer

local InteractionController = {}

local started = false
local holdingInteract = false
-- Altar / cocoon key (not E: E is a hero skill). Shown by key name, not by keyboard layout.
local INTERACT_KEY: Enum.KeyCode = GameConfigs.Controls.InteractKey
local INTERACT_LABEL = INTERACT_KEY.Name
local touchHoldingInteract = false
local activeHold: Target? = nil -- what the server currently thinks we are holding
local lastTarget: Target? = nil
local lastAttackAt = 0
local promptLabel: TextLabel? = nil

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

local function getRoot(): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root ~= nil and root:IsA("BasePart") then root else nil
end

local function positionOf(instance: Instance): Vector3?
	if instance:IsA("BasePart") then
		return instance.Position
	elseif instance:IsA("Model") then
		return instance:GetPivot().Position
	end
	return nil
end

local function inMatch(): boolean
	return player:GetAttribute("InMatch") == true and player:GetAttribute("IsSuper") ~= true
end

local function isKiller(): boolean
	return player:GetAttribute("MatchRole") == "Killer"
end

-- The server rejects swings while stunned or hauling over a barrier: don't spend the
-- cooldown (or flash the ATTACK button) on them.
local function canSwing(): boolean
	local now = workspace:GetServerTimeNow()
	local stunnedUntil = player:GetAttribute("StunnedUntil")
	if type(stunnedUntil) == "number" and now < stunnedUntil then
		return false
	end
	return true
end

local function survivorCanInteract(): boolean
	local state = player:GetAttribute("HealthState")
	return player:GetAttribute("MatchRole") == "Survivor" and (state == "Healthy" or state == "Injured")
end

local function findAltar(root: BasePart, range: number, needsProgress: boolean): Target?
	local folder = workspace:FindFirstChild(GameConfigs.World.Altars)
	if folder == nil then
		return nil
	end
	local best: Target? = nil
	local bestDistance = range
	for _, altar in folder:GetChildren() do
		local altarId = altar:GetAttribute("AltarId")
		local position = positionOf(altar)
		if type(altarId) == "string" and position ~= nil and altar:GetAttribute("Completed") ~= true then
			local progress = altar:GetAttribute("Progress")
			local hasProgress = type(progress) == "number" and progress > 0
			local distance = (position - root.Position).Magnitude
			if distance <= bestDistance and (not needsProgress or hasProgress) then
				best = { Kind = if needsProgress then "Kick" else "Altar", Id = altarId, Instance = altar }
				bestDistance = distance
			end
		end
	end
	return best
end

local function findCocoon(root: BasePart): Target?
	local best: Target? = nil
	local bestDistance = HealthConfig.RescueRange
	for _, child in workspace:GetChildren() do
		local userId = child:GetAttribute("CocoonUserId")
		if child:IsA("BasePart") and type(userId) == "number" and userId ~= player.UserId then
			local distance = (child.Position - root.Position).Magnitude
			if distance <= bestDistance then
				best = { Kind = "Cocoon", Id = tostring(userId), Instance = child }
				bestDistance = distance
			end
		end
	end
	return best
end

local function findTarget(): Target?
	local root = getRoot()
	if root == nil or not inMatch() then
		return nil
	end
	if isKiller() then
		return findAltar(root, AltarConfig.KickRange, true)
	end
	if not survivorCanInteract() then
		return nil
	end
	-- Rescuing a teammate takes priority over charging.
	return findCocoon(root) or findAltar(root, AltarConfig.InteractRange, false)
end

local function sameTarget(a: Target?, b: Target?): boolean
	if a == nil or b == nil then
		return a == b
	end
	return a.Kind == b.Kind and a.Id == b.Id
end

local function sendHold(target: Target, holding: boolean)
	if target.Kind == "Altar" then
		Remotes.Events.AltarInteract:FireServer(target.Id, holding)
	elseif target.Kind == "Cocoon" then
		local userId = tonumber(target.Id)
		if userId ~= nil then
			Remotes.Events.CocoonBreak:FireServer(userId, holding)
		end
	end
end

local function releaseHold()
	local current = activeHold
	if current ~= nil then
		activeHold = nil
		sendHold(current, false)
	end
end

local function promptText(target: Target): string
	-- Phones name the on-screen button instead of a keyboard key.
	local touch = TouchLayout.IsTouch()
	if target.Kind == "Kick" then
		return if touch then "Tap KICK to kick the altar" else `[{INTERACT_LABEL}] Kick altar`
	elseif target.Kind == "Cocoon" then
		local owner = Players:GetPlayerByUserId(tonumber(target.Id) or 0)
		local name = if owner then owner.DisplayName else "teammate"
		if activeHold ~= nil then
			return `Breaking {name}'s cocoon...`
		end
		return if touch then `Tap RESCUE to break {name}'s cocoon` else `Hold [{INTERACT_LABEL}] to break {name}'s cocoon`
	end
	local progress = target.Instance:GetAttribute("Progress")
	local percent = if type(progress) == "number" then math.floor(progress) else 0
	local blockedUntil = target.Instance:GetAttribute("BlockedUntil")
	if type(blockedUntil) == "number" and blockedUntil > workspace:GetServerTimeNow() then
		return `Altar blocked ({math.ceil(blockedUntil - workspace:GetServerTimeNow())}s) - {percent}%`
	end
	if activeHold ~= nil then
		return `Charging altar... {percent}%`
	end
	return if touch then `Tap CHARGE to charge the altar - {percent}%` else `Hold [{INTERACT_LABEL}] to charge altar - {percent}%`
end

local function triggerAttack(): boolean
	if not inMatch() or not isKiller() or not canSwing() then
		return false
	end
	local now = os.clock()
	if now - lastAttackAt >= HealthConfig.KillerAttackCooldownSeconds then
		lastAttackAt = now
		Remotes.Events.KillerAttack:FireServer()
		return true
	end
	return false
end

local function triggerKickIfReady()
	if not inMatch() then
		return
	end
	local target = findTarget()
	if target ~= nil and target.Kind == "Kick" then
		Remotes.Events.AltarKick:FireServer(target.Id)
	end
end

-- Phones: CHARGE / RESCUE is a toggle (tap to start, tap again to stop), so the thumb is
-- free for skill checks. Stops by itself when the altar or cocoon is out of reach.
function InteractionController.IsTouchInteracting(): boolean
	return touchHoldingInteract
end

function InteractionController.SetTouchInteract(held: boolean)
	touchHoldingInteract = held
	if held then
		triggerKickIfReady()
	elseif not holdingInteract then
		releaseHold()
	end
end

local function isPointerOverInteractiveUI(screenPos: Vector3): boolean
	if UserInputService:GetFocusedTextBox() ~= nil then
		return true
	end
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return false
	end
	local hits = playerGui:GetGuiObjectsAtPosition(screenPos.X, screenPos.Y)
	for _, obj in hits do
		if obj.Visible then
			if obj:IsA("GuiButton") or obj:IsA("TextBox") then
				return true
			end
			-- Treat visible modal panels (e.g. Settings, Lobby panels) as blocking clicks
			local guiRoot = obj:FindFirstAncestorOfClass("ScreenGui")
			if guiRoot ~= nil and (guiRoot.Name == "SettingsGui" or guiRoot.Name == "LobbyGui" or guiRoot.Name == "DraftGui") then
				if obj.BackgroundTransparency < 0.95 then
					return true
				end
			end
		end
	end
	return false
end

function InteractionController.TriggerKillerAttack(): boolean
	return triggerAttack()
end

function InteractionController.GetAttackCooldownRemaining(): number
	return math.max(0, (lastAttackAt + HealthConfig.KillerAttackCooldownSeconds) - os.clock())
end

-- os.clock() of the last swing this client sent (0 before the first). AnimationController uses it
-- to start the swing pose on the click frame instead of waiting for the server echo.
function InteractionController.GetLastAttackAt(): number
	return lastAttackAt
end

function InteractionController.GetActiveHoldKind(): TargetKind?
	return if activeHold then activeHold.Kind else nil
end

function InteractionController.GetTargetKind(): TargetKind?
	return if lastTarget then lastTarget.Kind else nil
end

--------------------------------------------------------------------------------
-- Lifecycle
--------------------------------------------------------------------------------

function InteractionController.Start()
	if started then
		return
	end
	started = true

	local gui = UI.screen("InteractionGui", 5)
	promptLabel = UI.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -150),
		Size = UDim2.fromOffset(460, 30),
		TextSize = 20,
		Visible = false,
		Parent = gui,
	})

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if not inMatch() then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 and isKiller() then
			-- Allow LMB Killer attack unless the user actually clicked a real UI button/textbox/modal
			if not gameProcessed or not isPointerOverInteractiveUI(input.Position) then
				triggerAttack()
			end
			return
		end
		if gameProcessed then
			return
		end
		if input.KeyCode == INTERACT_KEY then
			holdingInteract = true
			triggerKickIfReady()
		end
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.KeyCode == INTERACT_KEY then
			holdingInteract = false
			if not touchHoldingInteract then
				releaseHold()
			end
		end
	end)

	RunService.Heartbeat:Connect(function()
		local target = findTarget()
		lastTarget = target
		if touchHoldingInteract and (target == nil or target.Kind == "Kick") then
			touchHoldingInteract = false
		end

		-- Keep the server's view of our hold in sync with what we are looking at.
		local wanted: Target? = if (holdingInteract or touchHoldingInteract) and target ~= nil and target.Kind ~= "Kick" then target else nil
		if not sameTarget(wanted, activeHold) then
			releaseHold()
			if wanted ~= nil then
				activeHold = wanted
				sendHold(wanted, true)
			end
		end

		local label = promptLabel
		if label ~= nil then
			label.Visible = target ~= nil
			if target ~= nil then
				label.Text = promptText(target)
			end
		end
	end)

	player:GetAttributeChangedSignal("InMatch"):Connect(function()
		if player:GetAttribute("InMatch") ~= true then
			releaseHold()
		end
	end)
end

return InteractionController
