--!strict
--[[
	CameraFeelController (client)
	Juice & impact feedback without ever touching server rules:
	  - Smooth dynamic FOV on sprint, speed boosts, dashes, and Super form.
	  - Trauma-based screen shake on hits, shockwaves, altar kicks, and Super transformation.
	  - Brief crimson damage flash when taking a RingHit / Down.
	Respects SettingsController.GetBool("ReduceGlitch", false).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)
local MovementController = require(script.Parent.MovementController)
local SettingsController = require(script.Parent.SettingsController)

local player = Players.LocalPlayer

local BASE_FOV = 70
local SPRINT_FOV = 79
local SUPER_FOV = 83
local BUFF_FOV = 84
local TRAUMA_DECAY = 2.4

local CameraFeelController = {}

local started = false
local trauma = 0
local damageFlash: Frame? = nil
local flashAlpha = 0

function CameraFeelController.AddTrauma(amount: number)
	if SettingsController.GetBool("ReduceGlitch", false) then
		amount *= 0.25
	end
	trauma = math.clamp(trauma + amount, 0, 1)
end

local function triggerDamageFlash()
	if SettingsController.GetBool("ReduceGlitch", false) then
		flashAlpha = 0.25
	else
		flashAlpha = 0.65
	end
end

local function distanceToLocal(position: Vector3): number
	local char = player.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if root ~= nil and root:IsA("BasePart") then
		return (root.Position - position).Magnitude
	end
	return math.huge
end

function CameraFeelController.Start()
	if started then
		return
	end
	started = true

	local gui = UI.screen("CameraFeelGui", 3)
	damageFlash = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(220, 20, 40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Parent = gui,
	})

	Remotes.Events.GameVFX.OnClientEvent:Connect(function(effectType: unknown, position: unknown)
		if type(effectType) ~= "string" or typeof(position) ~= "Vector3" then
			return
		end
		if effectType == "SuperTransform" then
			CameraFeelController.AddTrauma(0.75)
			return
		end
		local dist = distanceToLocal(position)
		if dist > 45 then
			return
		end
		local scale = math.clamp(1 - dist / 45, 0.2, 1)
		if effectType == "ChaosBurst" or effectType == "VoidShockwave" or effectType == "SuperHit" then
			CameraFeelController.AddTrauma(0.65 * scale)
		elseif effectType == "RingHit" or effectType == "Down" or effectType == "StunnerBash" or effectType == "AltarKick" then
			CameraFeelController.AddTrauma(0.45 * scale)
		end
	end)

	Remotes.Events.HealthStateChanged.OnClientEvent:Connect(function(userId: unknown, state: unknown)
		if userId == player.UserId and (state == "Injured" or state == "Downed") then
			CameraFeelController.AddTrauma(0.55)
			triggerDamageFlash()
		end
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		-- Damage flash fade
		if damageFlash ~= nil then
			if flashAlpha > 0.01 then
				flashAlpha = math.max(0, flashAlpha - dt * 2.2)
				damageFlash.BackgroundTransparency = 1 - flashAlpha * 0.45
			else
				damageFlash.BackgroundTransparency = 1
			end
		end

		if player:GetAttribute("InMainMenu") == true then
			return
		end
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end

		-- Smooth dynamic FOV
		local now = workspace:GetServerTimeNow()
		local speedBuff = player:GetAttribute("SpeedBuffUntil")
		local speedBoost = player:GetAttribute("SpeedBoostUntil")
		local hasBuff = (type(speedBuff) == "number" and speedBuff > now) or (type(speedBoost) == "number" and speedBoost > now)

		local targetFOV = BASE_FOV
		if player:GetAttribute("IsSuper") == true then
			targetFOV = SUPER_FOV
		elseif hasBuff then
			targetFOV = BUFF_FOV
		elseif MovementController.IsSprinting() then
			targetFOV = SPRINT_FOV
		end
		camera.FieldOfView += (targetFOV - camera.FieldOfView) * math.clamp(dt * 8, 0, 1)

		-- Trauma screen shake applied to Humanoid.CameraOffset (never fights camera scripts)
		local char = player.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		if hum ~= nil then
			if trauma > 0.001 then
				local shake = trauma * trauma
				local ox = (math.random() * 2 - 1) * 1.4 * shake
				local oy = (math.random() * 2 - 1) * 1.4 * shake
				hum.CameraOffset = Vector3.new(ox, oy, 0)
				trauma = math.max(0, trauma - dt * TRAUMA_DECAY)
			elseif hum.CameraOffset.Magnitude > 0.001 then
				hum.CameraOffset = Vector3.zero
			end
		end
	end)
end

return CameraFeelController
