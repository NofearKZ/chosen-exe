--!strict
--[[
	ShiftLockController (client)
	Always-on shift lock in a match, for Survivors and Killers alike: the mouse is
	locked to the screen centre, the character faces where the camera looks, and the
	camera sits over the right shoulder (CameraFeelController adds GetShoulderOffset()).

	Roblox's own Shift Lock toggle is switched off (StarterPlayer.EnableMouseLockOption
	= false in default.project.json), because Shift is sprint. The only way to turn the
	lock off is the game's own Settings: "Match Shift Lock" (Setting_ShiftLock).

	The cursor is free while:
	  - a registered screen is open (Util/CursorLock: settings, draft, results, ping wheel, admin);
	  - the Roblox menu is open, or Left Alt is held;
	  - the player is spectating (Eliminated / Escaped) or the camera is scripted (cutscenes).
	Keyboard/mouse and gamepad only: touch screens keep their normal controls.
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local SettingsController = require(script.Parent.SettingsController)
local MovementController = require(script.Parent.MovementController)
local CursorLock = require(script.Parent.Parent.Util.CursorLock)

local UserGameSettings = UserSettings():GetService("UserGameSettings")

local RENDER_STEP_NAME = "ChosenShiftLock"
local SHOULDER_OFFSET = 1.75 -- studs to the right, same as Roblox's Shift Lock
local FREE_CURSOR_KEY = Enum.KeyCode.LeftAlt

local player = Players.LocalPlayer

local ShiftLockController = {}

local started = false
local locked = false
local shoulder = 0
local freeKeyHeld = false

-- Touch screens keep their normal thumb camera; keyboard/mouse and gamepad get the lock.
local function usesTouch(): boolean
	local ok, preferred = pcall(function()
		return UserInputService.PreferredInput
	end)
	if ok then
		return preferred == Enum.PreferredInput.Touch
	end
	return UserInputService.TouchEnabled and not UserInputService.MouseEnabled
end

local function wantsLock(): boolean
	if not SettingsController.GetBool("ShiftLock", true) then
		return false
	end
	if player:GetAttribute("InMatch") ~= true or player:GetAttribute("InMainMenu") == true then
		return false
	end
	local healthState = player:GetAttribute("HealthState")
	if healthState == "Eliminated" or healthState == "Escaped" then
		return false
	end
	if usesTouch() then
		return false
	end
	local camera = workspace.CurrentCamera
	if camera == nil or camera.CameraType ~= Enum.CameraType.Custom then
		return false
	end
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid == nil or humanoid.Health <= 0 or camera.CameraSubject ~= humanoid then
		return false
	end
	if freeKeyHeld or GuiService.MenuIsOpen or CursorLock.IsCursorNeeded() then
		return false
	end
	return true
end

-- Right-shoulder camera offset (in the character's space) for CameraFeelController.
function ShiftLockController.GetShoulderOffset(): number
	return shoulder
end

function ShiftLockController.IsLocked(): boolean
	return locked
end

function ShiftLockController.Start()
	if started then
		return
	end
	started = true

	UserInputService.InputBegan:Connect(function(input: InputObject)
		if input.KeyCode == FREE_CURSOR_KEY then
			freeKeyHeld = true
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.KeyCode == FREE_CURSOR_KEY then
			freeKeyHeld = false
		end
	end)
	UserInputService.WindowFocusReleased:Connect(function()
		freeKeyHeld = false
	end)

	-- Right after Roblox's camera (Camera = 200), which resets the mouse each frame
	-- when its own Shift Lock is off.
	RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, function(dt: number)
		local want = wantsLock()
		if want then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			UserGameSettings.RotationType = Enum.RotationType.CameraRelative
			locked = true
		elseif locked then
			locked = false
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			UserGameSettings.RotationType = Enum.RotationType.MovementRelative
		end

		-- Wider shoulder offset for tall killer models.
		local character = player.Character
		local morphScale = if character then character:GetAttribute("MorphScale") else nil
		local sizeMul = if type(morphScale) == "number" then math.max(1, morphScale) else 1
		local target = if want and not MovementController.IsLooping() then SHOULDER_OFFSET * sizeMul else 0
		shoulder += (target - shoulder) * (1 - math.exp(-10 * math.clamp(dt, 0, 0.1)))
		if math.abs(shoulder - target) < 0.002 then
			shoulder = target
		end
	end)
end

return ShiftLockController
