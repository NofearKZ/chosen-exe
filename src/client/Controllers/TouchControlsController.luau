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
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local UI = require(script.Parent.Parent.Util.UI)
local MovementController = require(script.Parent.MovementController)
local InteractionController = require(script.Parent.InteractionController)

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
local classSkillBtn: TextButton
local kickBtn: TextButton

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
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = gui,
	})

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
	vaultBtn.Activated:Connect(function()
		MovementController.TriggerVault()
	end)

	classSkillBtn = makeTouchButton(
		survivorGroup,
		"SKILL",
		UDim2.new(1, -96, 1, -196),
		UDim2.fromOffset(66, 56),
		Colors.Gold
	)
	classSkillBtn.Activated:Connect(function()
		MovementController.TriggerClassAbility()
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
	strikeBtn.Activated:Connect(function()
		MovementController.TriggerSuperAbility("HomingStrike")
	end)

	local burstBtn = makeTouchButton(
		superGroup,
		"BURST",
		UDim2.new(1, -106, 1, -118),
		UDim2.fromOffset(66, 66),
		Colors.Gold
	)
	burstBtn.Activated:Connect(function()
		MovementController.TriggerSuperAbility("ChaosBurst")
	end)

	local dashBtn = makeTouchButton(
		superGroup,
		"DASH",
		UDim2.new(1, -18, 1, -206),
		UDim2.fromOffset(66, 56),
		Colors.AccentCyan
	)
	dashBtn.Activated:Connect(function()
		MovementController.TriggerSuperAbility("AuraDash")
	end)

	local hoverBtn = makeTouchButton(
		superGroup,
		"HOVER",
		UDim2.new(1, -96, 1, -196),
		UDim2.fromOffset(66, 56),
		Colors.Chosen
	)
	bindHold(hoverBtn, MovementController.SetTouchHover, Colors.Chosen)

	-- KILLER TOUCH CLUSTER
	killerGroup = UI.apply(Instance.new("Frame"), {
		Name = "KillerTouch",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = rootFrame,
	})
	local attackBtn = makeTouchButton(
		killerGroup,
		"ATTACK",
		UDim2.new(1, -18, 1, -118),
		UDim2.fromOffset(82, 82),
		Colors.Killer
	)
	attackBtn.Activated:Connect(function()
		InteractionController.TriggerKillerAttack()
	end)

	local qBtn = makeTouchButton(
		killerGroup,
		"SKILL Q",
		UDim2.new(1, -112, 1, -118),
		UDim2.fromOffset(66, 62),
		Colors.Killer
	)
	qBtn.Activated:Connect(function()
		MovementController.TriggerKillerAbility("Primary")
	end)

	local rBtn = makeTouchButton(
		killerGroup,
		"SKILL R",
		UDim2.new(1, -112, 1, -190),
		UDim2.fromOffset(66, 58),
		Colors.Killer
	)
	rBtn.Activated:Connect(function()
		MovementController.TriggerKillerAbility("Secondary")
	end)

	kickBtn = makeTouchButton(
		killerGroup,
		"KICK",
		UDim2.new(1, -18, 1, -210),
		UDim2.fromOffset(70, 56),
		Colors.Gold
	)
	kickBtn.Activated:Connect(function()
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
		survivorGroup.Visible = not isKiller and not isSuper

		if survivorGroup.Visible then
			local targetKind = InteractionController.GetTargetKind()
			interactBtn.Visible = targetKind == "Altar" or targetKind == "Cocoon"
			interactBtn.Text = if targetKind == "Cocoon" then "HOLD\nRESCUE" else "HOLD\nCHARGE"

			local class = player:GetAttribute("SurvivorClass")
			classSkillBtn.Visible = class == "Stunner" or class == "Controller"
		elseif killerGroup.Visible then
			kickBtn.Visible = InteractionController.GetTargetKind() == "Kick"
		end
	end)
end

return TouchControlsController
