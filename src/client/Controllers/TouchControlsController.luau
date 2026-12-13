--!strict
--[[
	TouchControlsController (client)
	Phone/tablet match buttons. Only shown when TouchLayout.IsTouch() (PreferredInput is Touch,
	or the LocalPlayer attribute "ForceTouchUI" is true for Studio testing). PC never sees it.

	One button per action, round, placed in arcs around the Roblox jump button (TouchLayout):
	  Survivor  Action = CHARGE / RESCUE (tap to start, tap again to stop; becomes TAP! during a
	            skill check), Secondary = VAULT, Sprint = SPRINT (hold), Extra = BOOST / SPIN JUMP
	  Super     Action = STRIKE, Sprint = FLY (hold)
	  Killer    Action = ATTACK, Secondary = KICK (near a charged altar), Extra = SPIN JUMP
	  Lobby     Sprint = SPRINT only (hidden while a lobby menu or Settings is open)
	Hero / Killer / Super skills are the HUD ability icons themselves (HUDController makes them
	tappable on touch), so there is no second set of "SKILL Q/E/F" buttons.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local UI = require(script.Parent.Parent.Util.UI)
local TouchLayout = require(script.Parent.Parent.Util.TouchLayout)
local MovementController = require(script.Parent.MovementController)
local InteractionController = require(script.Parent.InteractionController)
local AltarQTEClient = require(script.Parent.AltarQTEClient)
local LobbyController = require(script.Parent.LobbyController)
local SettingsController = require(script.Parent.SettingsController)

local player = Players.LocalPlayer
local Colors = UI.Colors

local TouchControlsController = {}

type Slot = TouchLayout.SlotName

type TouchButton = {
	Button: TextButton,
	Stroke: UIStroke,
	Slot: Slot,
	Accent: Color3,
	Pressed: boolean,
}

local started = false
local gui: ScreenGui
local rootFrame: Frame

local function setPressed(b: TouchButton, pressed: boolean)
	b.Pressed = pressed
	b.Button.BackgroundColor3 = if pressed then b.Accent else Colors.Panel
	b.Button.BackgroundTransparency = if pressed then 0.1 else 0.28
	b.Button.TextColor3 = if pressed then Colors.Background else Colors.Text
end

local function makeButton(text: string, slot: Slot, accent: Color3): TouchButton
	local btn = UI.apply(Instance.new("TextButton"), {
		Name = slot,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Colors.Panel,
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		FontFace = UI.FaceBold,
		Text = text,
		TextSize = 13,
		TextColor3 = Colors.Text,
		TextWrapped = true,
		Visible = false,
		Parent = rootFrame,
	})
	UI.corner(btn, 999)
	local stroke = UI.stroke(btn, accent, 2.5, 0.05)
	return { Button = btn, Stroke = stroke, Slot = slot, Accent = accent, Pressed = false }
end

-- Hold buttons: active while the finger is down.
local function bindHold(b: TouchButton, onHold: (boolean) -> ())
	b.Button.MouseButton1Down:Connect(function()
		setPressed(b, true)
		onHold(true)
	end)
	local function release()
		if b.Pressed then
			setPressed(b, false)
			onHold(false)
		end
	end
	b.Button.MouseButton1Up:Connect(release)
	b.Button.MouseLeave:Connect(release)
end

-- Tap buttons: a short flash so the player sees the tap landed.
local function bindTap(b: TouchButton, onTap: () -> ())
	b.Button.MouseButton1Down:Connect(function()
		setPressed(b, true)
		onTap()
		task.delay(0.12, function()
			if b.Button.Parent ~= nil then
				setPressed(b, false)
			end
		end)
	end)
end

local function place(b: TouchButton, visible: boolean)
	b.Button.Visible = visible
	if visible then
		local pos, size = TouchLayout.Offset(rootFrame, b.Slot)
		b.Button.Position = pos
		b.Button.Size = UDim2.fromOffset(size, size)
		b.Button.TextSize = if size >= 64 then 15 else 12
	end
end

local function shouldShowTouch(): boolean
	if not TouchLayout.IsTouch() then
		return false
	end
	if player:GetAttribute("InMatch") ~= true then
		-- Lobby: only SPRINT, while the lobby OSD is up and no menu covers the screen.
		return player:GetAttribute("LobbyOSD") == true
			and LobbyController.GetActiveChannel() == nil
			and not SettingsController.IsOpen()
	end
	local state = player:GetAttribute("HealthState")
	return state ~= "Eliminated" and state ~= "Escaped"
end

function TouchControlsController.Start()
	if started then
		return
	end
	started = true

	gui = UI.screen("TouchControlsGui", 15)
	rootFrame = UI.apply(Instance.new("Frame"), {
		Name = "TouchRoot",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = gui,
	})

	-- SURVIVOR
	local interactBtn = makeButton("CHARGE", "Action", Colors.Emerald)
	bindTap(interactBtn, function()
		if AltarQTEClient.IsActive() then
			AltarQTEClient.AnswerTouch()
		else
			InteractionController.SetTouchInteract(not InteractionController.IsTouchInteracting())
		end
	end)
	local vaultBtn = makeButton("VAULT", "Secondary", Colors.AccentCyan)
	bindTap(vaultBtn, function()
		MovementController.TriggerVault()
	end)
	local sprintBtn = makeButton("SPRINT", "Sprint", Colors.Stamina)
	bindHold(sprintBtn, MovementController.SetTouchSprint)
	-- Hero passive: Ring Boost (hold, Modern Speedster) or Spin Jump (Classic Speedster).
	local passiveBtn = makeButton("BOOST", "Extra", Colors.Gold)
	bindHold(passiveBtn, function(held: boolean)
		if player:GetAttribute("HeroId") == "ModernSpeedster" then
			MovementController.SetTouchRingBoost(held)
		elseif held then
			MovementController.TriggerPassiveSpinJump()
		end
	end)

	-- SUPER FORM
	local strikeBtn = makeButton("STRIKE", "Action", Colors.Gold)
	bindTap(strikeBtn, function()
		MovementController.TriggerSuperAbility("HomingStrike")
	end)
	local flyBtn = makeButton("FLY", "Sprint", Colors.Chosen)
	bindHold(flyBtn, MovementController.SetTouchHover)

	-- KILLER
	local attackBtn = makeButton("ATTACK", "Action", Colors.Killer)
	attackBtn.Button.MouseButton1Down:Connect(function()
		if InteractionController.TriggerKillerAttack() then
			setPressed(attackBtn, true)
			task.delay(0.14, function()
				if attackBtn.Button.Parent ~= nil then
					setPressed(attackBtn, false)
				end
			end)
		end
	end)
	local kickBtn = makeButton("KICK", "Secondary", Colors.Gold)
	bindTap(kickBtn, function()
		InteractionController.SetTouchInteract(true)
		task.defer(function()
			InteractionController.SetTouchInteract(false)
		end)
	end)
	local killerSpinBtn = makeButton("SPIN\nJUMP", "Extra", Colors.Killer)
	bindTap(killerSpinBtn, function()
		MovementController.TriggerPassiveSpinJump()
	end)

	local all = { interactBtn, vaultBtn, sprintBtn, passiveBtn, strikeBtn, flyBtn, attackBtn, kickBtn, killerSpinBtn }

	local wasShown = false
	RunService.Heartbeat:Connect(function()
		local show = shouldShowTouch()
		rootFrame.Visible = show
		if not show then
			-- Never leave a touch hold stuck on when the buttons disappear. Only on the frame
			-- they hide, so keyboard holds on a PC are never touched.
			if wasShown then
				wasShown = false
				if InteractionController.IsTouchInteracting() then
					InteractionController.SetTouchInteract(false)
				end
				for _, b in all do
					if b.Pressed then
						setPressed(b, false)
					end
				end
				MovementController.SetTouchSprint(false)
				MovementController.SetTouchHover(false)
				if passiveBtn.Pressed then
					MovementController.SetTouchRingBoost(false)
				end
			end
			return
		end
		wasShown = true

		local inLobby = player:GetAttribute("InMatch") ~= true
		local isKiller = not inLobby and player:GetAttribute("MatchRole") == "Killer"
		local isSuper = not inLobby and player:GetAttribute("IsSuper") == true
		local survivor = not isKiller and not isSuper
		local matchSurvivor = survivor and not inLobby

		-- Survivor
		local targetKind = InteractionController.GetTargetKind()
		local charging = InteractionController.IsTouchInteracting()
		local qte = AltarQTEClient.IsActive()
		local showInteract = matchSurvivor and (qte or charging or targetKind == "Altar" or targetKind == "Cocoon")
		place(interactBtn, showInteract)
		if showInteract then
			if qte then
				interactBtn.Button.Text = "TAP!"
				interactBtn.Stroke.Color = Colors.AccentCyan
			elseif charging then
				interactBtn.Button.Text = "STOP"
				interactBtn.Stroke.Color = Colors.Gold
			else
				interactBtn.Button.Text = if targetKind == "Cocoon" then "RESCUE" else "CHARGE"
				interactBtn.Stroke.Color = Colors.Emerald
			end
		end
		-- A flight window (Propeller Lift / Ear Glide) swaps SPRINT for FLY in the same slot;
		-- a flying killer (Cursed Plush) gets FLY there too.
		local flightKind = MovementController.GetFlightState()
		local abilityFlight = survivor and flightKind == "Ability"
		local showFly = (not isKiller and isSuper) or abilityFlight or (isKiller and flightKind == "Killer")
		place(vaultBtn, matchSurvivor)
		local showSprint = survivor and not abilityFlight
		if not showSprint and sprintBtn.Pressed then
			setPressed(sprintBtn, false)
			MovementController.SetTouchSprint(false)
		end
		place(sprintBtn, showSprint)
		local heroId = player:GetAttribute("HeroId")
		local hasPassive = matchSurvivor and (heroId == "ModernSpeedster" or heroId == "Speedster")
		place(passiveBtn, hasPassive)
		if hasPassive then
			passiveBtn.Button.Text = if heroId == "ModernSpeedster" then "BOOST" else "SPIN\nJUMP"
		end

		-- Super
		place(strikeBtn, not isKiller and isSuper)
		if not showFly and flyBtn.Pressed then
			setPressed(flyBtn, false)
			MovementController.SetTouchHover(false)
		end
		place(flyBtn, showFly)

		-- Killer
		place(attackBtn, isKiller)
		place(kickBtn, isKiller and targetKind == "Kick")
		place(killerSpinBtn, isKiller and player:GetAttribute("KillerId") == "ClassicX")
		if isKiller then
			local cd = InteractionController.GetAttackCooldownRemaining()
			if cd > 0.05 then
				attackBtn.Button.Text = string.format("%.1f", cd)
				attackBtn.Button.BackgroundTransparency = 0.6
			elseif not attackBtn.Pressed then
				attackBtn.Button.Text = "ATTACK"
				attackBtn.Button.BackgroundTransparency = 0.28
			end
		end
	end)
end

return TouchControlsController
