--!strict
--[[
	TouchControlsController (client)
	Ergonomic mobile/tablet touch action buttons on the right side during matches:
	  - Automatically activates when UserInputService.TouchEnabled is true (or when
	    LocalPlayer attribute "ForceTouchUI" == true for Studio desktop testing).
	  - Adapts cleanly to Survivor (Sprint / Vault / Interact / Class Skill),
	    Super Form (Strike / Burst / Dash / Hover), and Killer (Attack / Kick / Q / R).
	  - Positioned above the bottom-right ability dock so it never overlaps the DBD sidebar
	    or Roblox's default bottom-left movement thumbstick.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local UI = require(script.Parent.Parent.Util.UI)
local MovementController = require(script.Parent.MovementController)
local InteractionController = require(script.Parent.InteractionController)
local SuperMoves = require(ReplicatedStorage.Shared.Util.SuperMoves)

local player = Players.LocalPlayer
local Colors = UI.Colors

local TouchControlsController = {}

local started = false
local gui: ScreenGui
local rootFrame: Frame

-- Role groups
local survivorGroup: Frame
local superGroup: Frame
local killerGroup: Frame

-- Dynamic buttons
local sprintBtn: TextButton
local interactBtn: TextButton
local skillQBtn: TextButton
local skillEBtn: TextButton
local classSkillBtn: TextButton
local awakenBtn: TextButton
local superCBtn: TextButton
local superQBtn: TextButton
local attackBtn: TextButton
local kickBtn: TextButton
local survivorPassiveBtn: TextButton
local killerSpinBtn: TextButton

local function makeTouchButton(parent: Instance, text: string, pos: UDim2, size: UDim2, accent: Color3): TextButton
	local btn = UI.apply(Instance.new("TextButton"), {
		AnchorPoint = Vector2.new(1, 1),
		Position = pos,
		Size = size,
		BackgroundColor3 = Colors.Panel,
		BackgroundTransparency = 0.24,
		BorderSizePixel = 0,
		AutoButtonColor = true,
		Font = UI.FontMono,
		Text = text,
		TextSize = 14,
		TextColor3 = Colors.Text,
		TextWrapped = true,
		Parent = parent,
	})
	UI.corner(btn, 12)
	UI.stroke(btn, accent, 2, 0.2)
	return btn
end

local function bindHold(btn: TextButton, onHold: (boolean) -> (), activeColor: Color3)
	btn.MouseButton1Down:Connect(function()
		btn.BackgroundColor3 = activeColor
		btn.TextColor3 = Colors.Background
		onHold(true)
	end)
	local function release()
		btn.BackgroundColor3 = Colors.Panel
		btn.TextColor3 = Colors.Text
		onHold(false)
	end
	btn.MouseButton1Up:Connect(release)
	btn.MouseLeave:Connect(release)
end

local function shouldShowTouch(): boolean
	if not (UserInputService.TouchEnabled or player:GetAttribute("ForceTouchUI") == true) then
		return false
	end
	if player:GetAttribute("InMatch") ~= true then
		return false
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
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = gui,
	})
	local touchScale = Instance.new("UIScale")
	touchScale.Parent = rootFrame
	local function syncTouchScale()
		local cam = workspace.CurrentCamera
		if cam == nil then
			return
		end
		local vp = cam.ViewportSize
		touchScale.Scale = if vp.Y < 460 or vp.X < 840 then 0.74 else 1.0
	end
	syncTouchScale()
	if workspace.CurrentCamera ~= nil then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(syncTouchScale)
	end

	-- SURVIVOR TOUCH CLUSTER (right side, above ability dock)
	survivorGroup = UI.apply(Instance.new("Frame"), {
		Name = "SurvivorTouch",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = rootFrame,
	})
	interactBtn = makeTouchButton(
		survivorGroup,
		"HOLD\nACT",
		UDim2.new(1, -18, 1, -118),
		UDim2.fromOffset(74, 74),
		Colors.Emerald
	)
	bindHold(interactBtn, InteractionController.SetTouchInteract, Colors.Emerald)

	sprintBtn = makeTouchButton(
		survivorGroup,
		"SPRINT",
		UDim2.new(1, -104, 1, -118),
		UDim2.fromOffset(66, 66),
		Colors.Stamina
	)
	bindHold(sprintBtn, MovementController.SetTouchSprint, Colors.Stamina)

	local vaultBtn = makeTouchButton(
		survivorGroup,
		"VAULT",
		UDim2.new(1, -18, 1, -204),
		UDim2.fromOffset(66, 56),
		Colors.AccentCyan
	)
	vaultBtn.MouseButton1Down:Connect(function()
		MovementController.TriggerVault()
	end)

	classSkillBtn = makeTouchButton(
		survivorGroup,
		"SKILL F",
		UDim2.new(1, -96, 1, -196),
		UDim2.fromOffset(66, 54),
		Colors.Gold
	)
	classSkillBtn.MouseButton1Down:Connect(function()
		MovementController.TriggerHeroAbility("F")
	end)

	skillQBtn = makeTouchButton(
		survivorGroup,
		"SKILL Q",
		UDim2.new(1, -172, 1, -118),
		UDim2.fromOffset(64, 54),
		Colors.AccentCyan
	)
	skillQBtn.MouseButton1Down:Connect(function()
		MovementController.TriggerHeroAbility("Q")
	end)

	skillEBtn = makeTouchButton(
		survivorGroup,
		"SKILL E",
		UDim2.new(1, -172, 1, -182),
		UDim2.fromOffset(64, 54),
		Colors.Emerald
	)
	skillEBtn.MouseButton1Down:Connect(function()
		MovementController.TriggerHeroAbility("E")
	end)

	-- Hero passive [V]: Ring Boost (hold, Modern Speedster) or Spin Jump (Classic Speedster).
	survivorPassiveBtn = makeTouchButton(
		survivorGroup,
		"BOOST",
		UDim2.new(1, -248, 1, -118),
		UDim2.fromOffset(64, 54),
		Colors.Gold
	)
	survivorPassiveBtn.Visible = false
	bindHold(survivorPassiveBtn, function(held: boolean)
		if player:GetAttribute("HeroId") == "ModernSpeedster" then
			MovementController.SetTouchRingBoost(held)
		elseif held then
			MovementController.TriggerPassiveSpinJump()
		end
	end, Colors.Gold)

	awakenBtn = makeTouchButton(
		survivorGroup,
		"★ AWAKEN",
		UDim2.new(1, -18, 1, -270),
		UDim2.fromOffset(108, 52),
		Colors.Chosen
	)
	awakenBtn.Visible = false
	awakenBtn.MouseButton1Down:Connect(function()
		MovementController.TriggerHeroAbility("C")
	end)

	-- SUPER FORM TOUCH CLUSTER
	superGroup = UI.apply(Instance.new("Frame"), {
		Name = "SuperTouch",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = rootFrame,
	})
	local strikeBtn = makeTouchButton(
		superGroup,
		"STRIKE",
		UDim2.new(1, -18, 1, -118),
		UDim2.fromOffset(76, 76),
		Colors.Gold
	)
	strikeBtn.MouseButton1Down:Connect(function()
		MovementController.TriggerSuperAbility("HomingStrike")
	end)

	local burstBtn = makeTouchButton(
		superGroup,
		"BURST",
		UDim2.new(1, -106, 1, -118),
		UDim2.fromOffset(66, 66),
		Colors.Gold
	)
	burstBtn.MouseButton1Down:Connect(function()
		MovementController.TriggerSuperAbility("ChaosBurst") -- the form's [Q] move
	end)
	superQBtn = burstBtn

	local dashBtn = makeTouchButton(
		superGroup,
		"DASH",
		UDim2.new(1, -18, 1, -206),
		UDim2.fromOffset(66, 56),
		Colors.AccentCyan
	)
	dashBtn.MouseButton1Down:Connect(function()
		MovementController.TriggerSuperAbility("AuraDash")
	end)

	local hoverBtn = makeTouchButton(
		superGroup,
		"FLY ▲",
		UDim2.new(1, -96, 1, -196),
		UDim2.fromOffset(66, 56),
		Colors.Chosen
	)
	bindHold(hoverBtn, MovementController.SetTouchHover, Colors.Chosen)

	superCBtn = makeTouchButton(
		superGroup,
		"AWAKEN C",
		UDim2.new(1, -172, 1, -118),
		UDim2.fromOffset(72, 56),
		Colors.Gold
	)
	superCBtn.MouseButton1Down:Connect(function()
		MovementController.TriggerHeroAbility("C")
	end)

	-- KILLER TOUCH CLUSTER
	killerGroup = UI.apply(Instance.new("Frame"), {
		Name = "KillerTouch",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = rootFrame,
	})
	attackBtn = makeTouchButton(
		killerGroup,
		"ATTACK",
		UDim2.new(1, -18, 1, -118),
		UDim2.fromOffset(86, 86),
		Colors.Killer
	)
	attackBtn.MouseButton1Down:Connect(function()
		if InteractionController.TriggerKillerAttack() then
			attackBtn.BackgroundColor3 = Colors.Killer
			attackBtn.TextColor3 = Colors.Background
			task.delay(0.14, function()
				if attackBtn.Parent ~= nil then
					attackBtn.BackgroundColor3 = Colors.Panel
					attackBtn.TextColor3 = Colors.Text
				end
			end)
		end
	end)

	local qBtn = makeTouchButton(
		killerGroup,
		"SKILL Q",
		UDim2.new(1, -112, 1, -118),
		UDim2.fromOffset(66, 62),
		Colors.Killer
	)
	qBtn.MouseButton1Down:Connect(function()
		MovementController.TriggerKillerAbility("Primary")
	end)

	local rBtn = makeTouchButton(
		killerGroup,
		"SKILL R",
		UDim2.new(1, -112, 1, -190),
		UDim2.fromOffset(66, 58),
		Colors.Killer
	)
	rBtn.MouseButton1Down:Connect(function()
		MovementController.TriggerKillerAbility("Secondary")
	end)

	-- Classic X passive [V]: Spin Jump (stomp a survivor from above).
	killerSpinBtn = makeTouchButton(
		killerGroup,
		"SPIN\nJUMP",
		UDim2.new(1, -186, 1, -118),
		UDim2.fromOffset(64, 58),
		Colors.Killer
	)
	killerSpinBtn.Visible = false
	killerSpinBtn.MouseButton1Down:Connect(function()
		MovementController.TriggerPassiveSpinJump()
	end)

	kickBtn = makeTouchButton(
		killerGroup,
		"KICK",
		UDim2.new(1, -18, 1, -210),
		UDim2.fromOffset(70, 56),
		Colors.Gold
	)
	kickBtn.MouseButton1Down:Connect(function()
		InteractionController.SetTouchInteract(true)
		task.defer(function()
			InteractionController.SetTouchInteract(false)
		end)
	end)

	RunService.Heartbeat:Connect(function()
		local show = shouldShowTouch()
		rootFrame.Visible = show
		if not show then
			return
		end

		local isKiller = player:GetAttribute("MatchRole") == "Killer"
		local isSuper = player:GetAttribute("IsSuper") == true
		killerGroup.Visible = isKiller
		superGroup.Visible = not isKiller and isSuper
		if superGroup.Visible then
			local moveQ = SuperMoves.ForPlayer(player, "Q")
			local moveC = SuperMoves.ForPlayer(player, "C")
			superQBtn.Text = if moveQ ~= nil then moveQ.ShortLabel else "BURST"
			superCBtn.Text = if moveC ~= nil then `{moveC.ShortLabel} C` else "AWAKEN C"
		end
		survivorGroup.Visible = not isKiller and not isSuper

		if survivorGroup.Visible then
			local targetKind = InteractionController.GetTargetKind()
			interactBtn.Visible = targetKind == "Altar" or targetKind == "Cocoon"
			interactBtn.Text = if targetKind == "Cocoon" then "HOLD\nRESCUE" else "HOLD\nCHARGE"

			skillQBtn.Visible = true
			skillEBtn.Visible = true
			classSkillBtn.Visible = true
			awakenBtn.Visible = player:GetAttribute("AwakenReady") == true
			local heroId = player:GetAttribute("HeroId")
			survivorPassiveBtn.Visible = heroId == "ModernSpeedster" or heroId == "Speedster"
			survivorPassiveBtn.Text = if heroId == "ModernSpeedster" then "BOOST" else "SPIN\nJUMP"
			if heroId ~= "ModernSpeedster" then
				MovementController.SetTouchRingBoost(false)
			end
		elseif killerGroup.Visible then
			kickBtn.Visible = InteractionController.GetTargetKind() == "Kick"
			killerSpinBtn.Visible = player:GetAttribute("KillerId") == "ClassicX"
			local cd = InteractionController.GetAttackCooldownRemaining()
			if cd > 0.05 then
				attackBtn.Text = string.format("ATTACK\n%.1fs", cd)
				attackBtn.BackgroundTransparency = 0.55
			else
				attackBtn.Text = "ATTACK"
				attackBtn.BackgroundTransparency = 0.24
			end
		end
	end)
end

return TouchControlsController
