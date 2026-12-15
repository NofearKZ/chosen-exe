--!strict
--[[
	CameraFeelController (client)
	Cinematic camera juice & spatial comfort without fighting Roblox's PlayerModule camera:
	  - Summed-sine trauma^2 shake (X/Y offset + Z roll) — smooth impact weight, exact 0 at rest.
	  - FPS-independent exponential dynamic FOV (base 70, sprint 79, Super 84, Boost/Loop 93,
	    Terror Radius claustrophobic tightening down to 65 when creeping near the Killer).
	  - High-speed banking roll (±2.5°), landing dip on cliff falls, 360° loop framing,
	    predatory Killer height offset (+0.6 Y), and subtle Injured breathing.
	  - Client-only micro hit-punch FOV kick (0.06s) on heavy combat impacts (no input drop).
	  - Soft radial crimson damage flash (WCAG-safe; honors ShakeStrength & ReduceGlitch).
	  - Match camera distance is fixed (no scroll / pinch zoom): set by role, pulls back a
	    little at speed and kicks out for a second when a Survivor takes a hit (KickZoomOut).
	    Outside a match the player's own zoom range comes back.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local UI = require(script.Parent.Parent.Util.UI)
local MovementController = require(script.Parent.MovementController)
local SettingsController = require(script.Parent.SettingsController)
local ShiftLockController = require(script.Parent.ShiftLockController)
local TransformCutscene = require(script.Parent.TransformCutscene)

local player = Players.LocalPlayer

local RADIAL_VIGNETTE_IMAGE = "rbxassetid://84294205992304"
local RENDER_STEP_NAME = "ChosenCameraFeel"

local BASE_FOV = 70
local SPRINT_FOV = 79
local SUPER_FOV = 84
local BUFF_FOV = 86
local BOOST_FOV = 93
local LOOP_FOV = 92
local TERROR_FOV_TIGHTEN = 5.0 -- narrows to ~65° when creeping near the Killer

-- Film grain: a faint moving noise layer over the whole screen. Damage thickens it for
-- a split second (GRAIN_BOOST_DECAY per second back to the base).
local GRAIN_BASE_TRANSPARENCY = 0.955
local GRAIN_HIT_TRANSPARENCY = 0.72
local GRAIN_REDUCED_HIT_TRANSPARENCY = 0.88 -- Reduce Glitch Flashes setting
local GRAIN_BOOST_DECAY = 3.2
local GRAIN_FPS = 24 -- the noise jumps like film frames, not every render frame
local GRAIN_TILE = 256

-- Match camera distance (studs). Min = Max zoom, so the wheel and pinch do nothing.
local MATCH_ZOOM_SURVIVOR = 12
local MATCH_ZOOM_KILLER = 13
local MATCH_ZOOM_SUPER = 15
local MATCH_ZOOM_SIZE_FACTOR = 1.6 -- extra studs per stud of tall-killer camera lift
local MATCH_ZOOM_SPEED_START = 24 -- horizontal speed where the pull-back begins
local MATCH_ZOOM_SPEED_FACTOR = 0.07
local MATCH_ZOOM_SPEED_MAX = 3
local HIT_ZOOM_OUT = 7 -- studs added at the peak of a Survivor hit
local HIT_ZOOM_SECONDS = 1
local HIT_ZOOM_ATTACK = 0.12 -- seconds to reach the peak, the rest eases back

local TRAUMA_DECAY = 1.35
local MAX_SHAKE_OFFSET = 1.15 -- studs at trauma = 1
local MAX_SHAKE_ROLL_DEG = 3.2 -- degrees at trauma = 1
local MAX_BANK_ROLL_DEG = 2.6 -- degrees on high-speed turns

local CameraFeelController = {}

local started = false
local elapsed = 0
local trauma = 0
local terrorLevel = 0
local damageFlash: ImageLabel? = nil
local flashAlpha = 0
local filmGrain: ImageLabel? = nil
local grainBoost = 0 -- 0..1, kicked by damage, decays in a fraction of a second
local grainNextShift = 0

-- Smooth dynamic camera state
local smoothedBankRoll = 0
local landingDipY = 0
local landingDipVel = 0
local roleOffsetY = 0
local microPunchFOV = 0

-- Match zoom lock
local defaultMinZoom = 0.5
local defaultMaxZoom = 128
local zoomLocked = false
local lockedZoom = MATCH_ZOOM_SURVIVOR
local hitZoomStartedAt = -math.huge

local function expAlpha(rate: number, dt: number): number
	return 1 - math.exp(-rate * math.clamp(dt, 0, 0.1))
end

local function effectiveShakeScale(): number
	local userScale = math.clamp(SettingsController.GetNumber("ShakeStrength", 1.0), 0, 1)
	if SettingsController.GetBool("ReduceGlitch", false) then
		userScale *= 0.25
	end
	return userScale
end

function CameraFeelController.AddTrauma(amount: number)
	if amount <= 0 then
		return
	end
	local scale = effectiveShakeScale()
	if scale <= 0.001 then
		return
	end
	trauma = math.clamp(trauma + amount * scale, 0, 1)
end

function CameraFeelController.TriggerMicroPunch(strength: number?)
	if SettingsController.GetBool("ReduceGlitch", false) then
		return
	end
	local s = math.clamp(strength or 1, 0.2, 1.5)
	microPunchFOV = math.max(microPunchFOV, 4.5 * s)
end

-- Survivor took a hit: the camera pulls out for HIT_ZOOM_SECONDS, then settles back.
function CameraFeelController.KickZoomOut()
	hitZoomStartedAt = os.clock()
end

local function setZoomRange(minZoom: number, maxZoom: number)
	-- Order matters: Min may never pass Max.
	if minZoom > player.CameraMaxZoomDistance then
		player.CameraMaxZoomDistance = maxZoom
		player.CameraMinZoomDistance = minZoom
	else
		player.CameraMinZoomDistance = minZoom
		player.CameraMaxZoomDistance = maxZoom
	end
end

local function hitZoomOffset(): number
	local t = os.clock() - hitZoomStartedAt
	if t < 0 or t >= HIT_ZOOM_SECONDS then
		return 0
	end
	if t < HIT_ZOOM_ATTACK then
		return HIT_ZOOM_OUT * (t / HIT_ZOOM_ATTACK)
	end
	local back = 1 - (t - HIT_ZOOM_ATTACK) / (HIT_ZOOM_SECONDS - HIT_ZOOM_ATTACK)
	return HIT_ZOOM_OUT * back * back
end

-- In a match the distance is ours; anywhere else the player's own range is restored.
local function updateMatchZoom(dt: number, active: boolean, isKiller: boolean, isSuper: boolean, sizeLift: number, hSpeed: number)
	if not active then
		if zoomLocked then
			zoomLocked = false
			setZoomRange(defaultMinZoom, defaultMaxZoom)
		end
		return
	end
	local base = if isKiller
		then MATCH_ZOOM_KILLER + sizeLift * MATCH_ZOOM_SIZE_FACTOR
		elseif isSuper then MATCH_ZOOM_SUPER
		else MATCH_ZOOM_SURVIVOR
	local speedPull = math.clamp((hSpeed - MATCH_ZOOM_SPEED_START) * MATCH_ZOOM_SPEED_FACTOR, 0, MATCH_ZOOM_SPEED_MAX)
	local target = base + speedPull + hitZoomOffset()
	if not zoomLocked then
		zoomLocked = true
		lockedZoom = target
	else
		-- Fast out, softer back in.
		local rate = if target > lockedZoom then 14 else 5
		lockedZoom += (target - lockedZoom) * expAlpha(rate, dt)
	end
	if math.abs(player.CameraMinZoomDistance - lockedZoom) > 0.03 or math.abs(player.CameraMaxZoomDistance - lockedZoom) > 0.03 then
		setZoomRange(lockedZoom, lockedZoom)
	end
end

function CameraFeelController.SetTerrorLevel(level: number)
	terrorLevel = math.clamp(level, 0, 1)
end

function CameraFeelController.GetTrauma(): number
	return trauma
end

local function triggerDamageFlash(intensity: number?)
	local mult = math.clamp(intensity or 1, 0.3, 1.2)
	if SettingsController.GetBool("ReduceGlitch", false) then
		flashAlpha = math.max(flashAlpha, 0.22 * mult)
	else
		flashAlpha = math.max(flashAlpha, 0.62 * mult)
	end
	grainBoost = math.max(grainBoost, math.clamp(mult, 0.5, 1))
end

-- Moves the grain tile to a new random offset at GRAIN_FPS and fades the damage boost.
local function updateFilmGrain(dt: number)
	local grain = filmGrain
	if grain == nil then
		return
	end
	if player:GetAttribute("InMainMenu") == true then
		grain.Visible = false
		return
	end
	grain.Visible = true
	grainBoost = math.max(0, grainBoost - dt * GRAIN_BOOST_DECAY)
	local hitTransparency = if SettingsController.GetBool("ReduceGlitch", false)
		then GRAIN_REDUCED_HIT_TRANSPARENCY
		else GRAIN_HIT_TRANSPARENCY
	local boost = grainBoost * grainBoost * (3 - 2 * grainBoost) -- smoothstep: holds, then drops off
	grain.ImageTransparency = GRAIN_BASE_TRANSPARENCY + (hitTransparency - GRAIN_BASE_TRANSPARENCY) * boost
	if elapsed >= grainNextShift then
		grainNextShift = elapsed + 1 / GRAIN_FPS
		grain.Position = UDim2.fromOffset(-math.random(0, GRAIN_TILE), -math.random(0, GRAIN_TILE))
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

local function canBindOwnCamera(): boolean
	if player:GetAttribute("InMainMenu") == true then
		return false
	end
	local healthState = player:GetAttribute("HealthState")
	if player:GetAttribute("InMatch") == true and (healthState == "Eliminated" or healthState == "Escaped") then
		return false
	end
	return true
end

local function bindCameraToCharacter(character: Model?)
	if character == nil or not canBindOwnCamera() then
		return
	end
	local hum = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
	if hum == nil or not hum:IsA("Humanoid") then
		return
	end
	if player.Character ~= character or not canBindOwnCamera() then
		return
	end
	local camera = workspace.CurrentCamera
	if camera ~= nil then
		camera.CameraType = Enum.CameraType.Custom
		camera.CameraSubject = hum
	end
end

function CameraFeelController.Start()
	if started then
		return
	end
	started = true

	-- The place's own zoom range (StarterPlayer), restored outside a match.
	defaultMinZoom = player.CameraMinZoomDistance
	defaultMaxZoom = player.CameraMaxZoomDistance

	player.CharacterAdded:Connect(function(character: Model)
		landingDipY = 0
		landingDipVel = 0
		task.spawn(bindCameraToCharacter, character)
	end)
	if player.Character ~= nil then
		task.spawn(bindCameraToCharacter, player.Character)
	end

	local gui = UI.screen("CameraFeelGui", 3)
	damageFlash = UI.apply(Instance.new("ImageLabel"), {
		Name = "RadialDamageFlash",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = RADIAL_VIGNETTE_IMAGE,
		ImageColor3 = Color3.fromRGB(215, 18, 36),
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Stretch,
		Active = false,
		Parent = gui,
	})
	-- Oversized by one tile so the random offset never shows an edge.
	filmGrain = UI.apply(Instance.new("ImageLabel"), {
		Name = "FilmGrain",
		Size = UDim2.new(1, GRAIN_TILE * 2, 1, GRAIN_TILE * 2),
		BackgroundTransparency = 1,
		Image = GameConfigs.Images.Static,
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ImageTransparency = GRAIN_BASE_TRANSPARENCY,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(GRAIN_TILE, GRAIN_TILE),
		Active = false,
		ZIndex = 0,
		Parent = gui,
	})

	-- Physics & traversal feel hooks from MovementController
	MovementController.OnMovementEvent(function(eventName, data)
		if eventName == "BoostPad" then
			CameraFeelController.AddTrauma(0.36)
			CameraFeelController.TriggerMicroPunch(0.75)
		elseif eventName == "SpringLaunch" then
			CameraFeelController.AddTrauma(0.32)
			landingDipVel -= 3.2
		elseif eventName == "LoopEnter" then
			CameraFeelController.AddTrauma(0.26)
		elseif eventName == "LoopExit" then
			CameraFeelController.AddTrauma(0.42)
			CameraFeelController.TriggerMicroPunch(0.95)
		elseif eventName == "Vault" then
			CameraFeelController.AddTrauma(0.14)
		elseif eventName == "AuraDash" then
			CameraFeelController.AddTrauma(0.34)
			CameraFeelController.TriggerMicroPunch(0.8)
		elseif eventName == "HardLand" then
			local intensity = if data and type(data.Intensity) == "number" then data.Intensity else 0.5
			CameraFeelController.AddTrauma(0.16 + intensity * 0.24)
			landingDipVel -= (4.5 + intensity * 7.5)
		end
	end)

	-- Combat & world VFX trauma hooks
	Remotes.Events.GameVFX.OnClientEvent:Connect(function(effectType: unknown, position: unknown, extra: unknown)
		if type(effectType) ~= "string" or typeof(position) ~= "Vector3" then
			return
		end
		if effectType == "SuperTransformStart" then
			local distStart = distanceToLocal(position)
			local isMe = type(extra) == "table" and (extra :: { [string]: any }).UserId == player.UserId
			-- Heroes with a cutscene (Overdrive) get the scripted camera instead of the shake.
			if isMe and type(extra) == "table" then
				local info = extra :: { [string]: any }
				if info.Cutscene == true and type(info.HeroId) == "string" and type(info.Duration) == "number" then
					TransformCutscene.Play(info.HeroId, info.Duration)
					return
				end
			end
			if isMe or distStart <= 75 then
				local dur = if type(extra) == "table" and type((extra :: { [string]: any }).Duration) == "number"
					then (extra :: { [string]: any }).Duration
					else 1.75
				task.spawn(function()
					local t0 = os.clock()
					while os.clock() - t0 < dur do
						local p = math.clamp((os.clock() - t0) / dur, 0, 1)
						CameraFeelController.AddTrauma((if isMe then 0.08 else 0.04) + p * (if isMe then 0.14 else 0.08))
						task.wait(0.14)
					end
				end)
			end
			return
		end
		if effectType == "SuperTransform" then
			CameraFeelController.AddTrauma(0.88)
			CameraFeelController.TriggerMicroPunch(1.45)
			return
		end
		local dist = distanceToLocal(position)
		if dist > 52 then
			return
		end
		local scale = math.clamp(1 - dist / 52, 0.2, 1)
		if effectType == "ChaosBurst" or effectType == "VoidShockwave" or effectType == "SuperHit" then
			CameraFeelController.AddTrauma(0.74 * scale)
			if dist <= 22 then
				CameraFeelController.TriggerMicroPunch(1.1 * scale)
			end
		elseif effectType == "Down" then
			CameraFeelController.AddTrauma(0.68 * scale)
			if dist <= 18 then
				CameraFeelController.TriggerMicroPunch(1.0 * scale)
			end
		elseif effectType == "RingHit" or effectType == "StunnerBash" or effectType == "AltarKick" or effectType == "TelekineticWave" then
			CameraFeelController.AddTrauma(0.46 * scale)
			if dist <= 16 then
				CameraFeelController.TriggerMicroPunch(0.7 * scale)
			end
		elseif effectType == "Cocoon" then
			CameraFeelController.AddTrauma(0.40 * scale)
		end
	end)

	Remotes.Events.HealthStateChanged.OnClientEvent:Connect(function(userId: unknown, state: unknown)
		if userId == player.UserId and (state == "Injured" or state == "Downed") then
			CameraFeelController.AddTrauma(if state == "Downed" then 0.78 else 0.52)
			CameraFeelController.TriggerMicroPunch(if state == "Downed" then 1.25 else 0.85)
			triggerDamageFlash(if state == "Downed" then 1.15 else 0.85)
		end
	end)

	-- Run right AFTER Roblox's PlayerModule camera update (Camera = 200 -> 201)
	-- so roll never drifts, fights mouse orbit, or breaks wall occlusion.
	RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, function(dt: number)
		local safeDt = math.clamp(dt, 0, 0.1)
		elapsed += safeDt

		updateFilmGrain(safeDt)

		-- 1. Soft radial damage flash decay
		local flash = damageFlash
		if flash ~= nil then
			if flashAlpha > 0.005 then
				flashAlpha = math.max(0, flashAlpha - safeDt * 2.1)
				flash.ImageTransparency = 1 - flashAlpha
			elseif flash.ImageTransparency < 1 then
				flash.ImageTransparency = 1
			end
		end

		if player:GetAttribute("InMainMenu") == true then
			updateMatchZoom(safeDt, false, false, false, 0, 0)
			return
		end
		if player:GetAttribute("VictorySceneActive") == true then
			return
		end
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end

		-- 2. FPS-independent exponential dynamic FOV
		local now = workspace:GetServerTimeNow()
		local speedBuff = player:GetAttribute("SpeedBuffUntil")
		local speedBoost = player:GetAttribute("SpeedBoostUntil")
		local hasBuff = (type(speedBuff) == "number" and speedBuff > now)
			or (type(speedBoost) == "number" and speedBoost > now)

		local isLooping = MovementController.IsLooping()
		local isBoosting = MovementController.IsBoosting()
		local isSuper = player:GetAttribute("IsSuper") == true
		local transformPhase = player:GetAttribute("SuperTransformPhase")
		local isSprinting = MovementController.IsSprinting()
		local hSpeed = MovementController.GetHorizontalSpeed()

		local targetFOV = BASE_FOV
		if transformPhase == "Curl" then
			targetFOV = 62 -- dramatic inward focus while 7 Emeralds spiral in
		elseif transformPhase == "Reveal" then
			targetFOV = 95 -- explosive golden reveal widen!
		elseif isLooping then
			targetFOV = LOOP_FOV
		elseif isBoosting then
			targetFOV = BOOST_FOV
		elseif isSuper then
			targetFOV = SUPER_FOV + math.clamp((hSpeed - 30) * 0.16, 0, 7)
		elseif hasBuff then
			targetFOV = BUFF_FOV
		elseif isSprinting then
			targetFOV = SPRINT_FOV + math.clamp((hSpeed - 28) * 0.25, 0, 5)
		else
			-- Downhill momentum slight widen OR Terror Radius claustrophobic tighten
			local slopeWiden = MovementController.GetSlopeBonus() * 24
			local terrorTighten = if terrorLevel > 0.08 then terrorLevel * TERROR_FOV_TIGHTEN else 0
			targetFOV = BASE_FOV + slopeWiden - terrorTighten
		end

		-- Client micro hit-punch decays over ~65ms without dropping input
		if microPunchFOV > 0.01 then
			targetFOV += microPunchFOV
			microPunchFOV *= math.exp(-32 * safeDt)
		else
			microPunchFOV = 0
		end

		local fovRate = if targetFOV > camera.FieldOfView then 9.5 else 6.5
		camera.FieldOfView += (math.clamp(targetFOV, 60, 102) - camera.FieldOfView) * expAlpha(fovRate, safeDt)

		-- 3. Character camera subject safety + damped landing dip + role vantage + summed-sine trauma^2
		local char = player.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		if hum == nil then
			return
		end

		if canBindOwnCamera() then
			local subj = camera.CameraSubject
			if subj == nil or not subj:IsDescendantOf(workspace) then
				camera.CameraType = Enum.CameraType.Custom
				camera.CameraSubject = hum
			end
		end

		-- Critically damped spring for cliff landing dip
		if math.abs(landingDipY) > 0.001 or math.abs(landingDipVel) > 0.001 then
			local k = 150
			local c = 22
			local acc = -k * landingDipY - c * landingDipVel
			landingDipVel += acc * safeDt
			landingDipY = math.clamp(landingDipY + landingDipVel * safeDt, -1.25, 0.35)
			if math.abs(landingDipY) < 0.002 and math.abs(landingDipVel) < 0.01 then
				landingDipY = 0
				landingDipVel = 0
			end
		end

		-- Predatory Killer vantage (+0.6 Y) & gentle 360° loop lift (+1.15 Y)
		local isKiller = player:GetAttribute("InMatch") == true and player:GetAttribute("MatchRole") == "Killer"
		-- Tall killer models lift the camera with them (KillerSizing).
		local morphScale = char:GetAttribute("MorphScale")
		local sizeLift = if type(morphScale) == "number" and morphScale > 1
			then (morphScale - 1) * GameConfigs.KillerSizing.SurvivorHeight * GameConfigs.KillerSizing.CameraLiftPerScale
			else 0
		local targetRoleY = if isLooping then 1.15 elseif isKiller then 0.60 + sizeLift else sizeLift
		updateMatchZoom(safeDt, player:GetAttribute("InMatch") == true and canBindOwnCamera(), isKiller, isSuper, sizeLift, hSpeed)
		roleOffsetY += (targetRoleY - roleOffsetY) * expAlpha(6, safeDt)

		-- Subtle Injured breathing offset when alive & not boosting/looping
		local breathY = 0
		if
			player:GetAttribute("InMatch") == true
			and player:GetAttribute("HealthState") == "Injured"
			and not isLooping
			and not isBoosting
			and not SettingsController.GetBool("ReduceGlitch", false)
		then
			breathY = math.sin(elapsed * 2.8) * 0.08
		end

		-- Summed-sine trauma^2 shake (zero random buzz, returns cleanly to exact 0)
		local shakeX = 0
		local shakeY = 0
		local shakeRoll = 0
		if trauma > 0.0005 then
			local sk = trauma * trauma
			shakeX = (math.sin(elapsed * 37.3) + 0.55 * math.sin(elapsed * 23.1 + 1.3)) * 0.65 * MAX_SHAKE_OFFSET * sk
			shakeY = (math.sin(elapsed * 43.7 + 0.6) + 0.55 * math.cos(elapsed * 19.7)) * 0.58 * MAX_SHAKE_OFFSET * sk
			shakeRoll = (math.sin(elapsed * 29.3 + 2.1) + 0.4 * math.sin(elapsed * 17.9)) * math.rad(MAX_SHAKE_ROLL_DEG) * sk
			trauma = math.max(0, trauma - safeDt * TRAUMA_DECAY)
		else
			trauma = 0
		end

		-- Subtle dread tremor at extreme Terror Radius (> 0.65)
		local dreadX = 0
		if terrorLevel > 0.65 and not SettingsController.GetBool("ReduceGlitch", false) then
			local dread = (terrorLevel - 0.65) / 0.35
			dreadX = math.sin(elapsed * 16.5) * 0.055 * dread * effectiveShakeScale()
		end

		-- + the match shift lock's right-shoulder offset.
		local desiredOffset = Vector3.new(shakeX + dreadX + ShiftLockController.GetShoulderOffset(), roleOffsetY + landingDipY + breathY + shakeY, 0)
		if desiredOffset.Magnitude > 0.0005 then
			hum.CameraOffset = desiredOffset
		elseif hum.CameraOffset.Magnitude > 0.0005 then
			hum.CameraOffset = Vector3.zero
		end

		-- 4. High-speed turn banking roll + loop dramatic tilt + trauma roll
		local targetBankRoll = 0
		if not SettingsController.GetBool("ReduceGlitch", false) and canBindOwnCamera() then
			if isLooping then
				local lp = MovementController.GetLoopProgress()
				if lp >= 0 then
					targetBankRoll = math.sin(lp * math.pi * 2) * math.rad(3.2)
				end
			elseif hSpeed > 26 then
				local speedFactor = math.clamp((hSpeed - 26) / 36, 0, 1)
				local turn = MovementController.GetTurnRate()
				targetBankRoll = math.clamp(turn * 0.015 * speedFactor, -math.rad(MAX_BANK_ROLL_DEG), math.rad(MAX_BANK_ROLL_DEG))
			end
		end
		smoothedBankRoll += (targetBankRoll - smoothedBankRoll) * expAlpha(8.5, safeDt)

		local totalRoll = smoothedBankRoll + shakeRoll
		if math.abs(totalRoll) > 0.0003 and camera.CameraType == Enum.CameraType.Custom then
			camera.CFrame = camera.CFrame * CFrame.Angles(0, 0, totalRoll)
		end
	end)
end

return CameraFeelController
