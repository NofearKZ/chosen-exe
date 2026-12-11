--!strict
--[[
	AbilityVFX (client)
	Modular 3D VFX renderer for all CHOSEN.EXE Phase 2 Killer, Survivor, Passive, and
	GamePass Super abilities. Strictly honors SettingsController.GetBool("LowVFX", false).

	Called from AudioVFXController.handleVFX(effectType, position, extra).
]]

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local SettingsController = require(script.Parent.SettingsController)
local AnimeVFX = require(script.Parent.Parent.Util.AnimeVFX)

local AbilityVFX = {}

local vfxFolder: Folder? = nil

local function getFolder(): Folder
	if vfxFolder ~= nil and vfxFolder.Parent ~= nil then
		return vfxFolder
	end
	local existing = workspace:FindFirstChild("ClientAbilityVFX")
	if existing ~= nil and existing:IsA("Folder") then
		vfxFolder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "ClientAbilityVFX"
	folder.Parent = workspace
	vfxFolder = folder
	return folder
end

local function isLowVFX(): boolean
	return SettingsController.GetBool("LowVFX", false)
end

local function getPlayerRoot(userId: number): (Player?, BasePart?)
	if userId == 0 then
		return nil, nil
	end
	local plr = Players:GetPlayerByUserId(userId)
	local char = if plr then plr.Character else nil
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if root ~= nil and root:IsA("BasePart") then
		return plr, root
	end
	return plr, nil
end

local function makePart(name: string, shape: Enum.PartType, size: Vector3, cf: CFrame, color: Color3, transparency: number): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape
	p.Size = size
	p.CFrame = cf
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Transparency = transparency
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Parent = getFolder()
	return p
end

local function tweenDestroy(inst: Instance, info: TweenInfo, props: { [string]: any })
	local tw = TweenService:Create(inst, info, props)
	tw:Play()
	tw.Completed:Once(function()
		if inst.Parent ~= nil then
			inst:Destroy()
		end
	end)
	Debris:AddItem(inst, info.Time + 0.25)
end

local function spawnRing(cf: CFrame, color: Color3, startRadius: number, endRadius: number, thickness: number, duration: number)
	local ring = makePart("AbilityRing", Enum.PartType.Cylinder, Vector3.new(thickness, startRadius * 2, startRadius * 2), cf * CFrame.Angles(0, 0, math.rad(90)), color, 0.25)
	tweenDestroy(ring, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(thickness * 0.4, endRadius * 2, endRadius * 2),
		Transparency = 1,
	})
end

local function spawnSpherePulse(pos: Vector3, color: Color3, startDiam: number, endDiam: number, duration: number, startTrans: number?)
	local ball = makePart("AbilitySphere", Enum.PartType.Ball, Vector3.one * startDiam, CFrame.new(pos), color, startTrans or 0.35)
	tweenDestroy(ball, TweenInfo.new(duration, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
		Size = Vector3.one * endDiam,
		Transparency = 1,
	})
end

--------------------------------------------------------------------------------
-- Specific Rich 3D Ability VFX Builders
--------------------------------------------------------------------------------

-- 1. OriginalX: Crimson Pursuit Telegraph (pulsing red reticle locked on target!)
local function vfxCrimsonPursuitTelegraph(pos: Vector3, data: { [string]: any }?)
	local dur = if data and type(data.Duration) == "number" then data.Duration else 0.65
	local targetUid = if data and type(data.TargetUserId) == "number" then data.TargetUserId else 0
	local crimson = Color3.fromRGB(245, 22, 46)

	spawnSpherePulse(pos + Vector3.new(0, 1.5, 0), crimson, 2.0, 12.0, dur, 0.25)
	spawnRing(CFrame.new(pos), crimson, 1.5, 11.0, 0.35, dur)

	local _, tRoot = getPlayerRoot(targetUid)
	if tRoot ~= nil then
		-- Red lock-on reticle hovering around the targeted survivor during telegraph!
		local reticle = makePart("PursuitReticle", Enum.PartType.Cylinder, Vector3.new(0.25, 7.5, 7.5), CFrame.new(tRoot.Position) * CFrame.Angles(0, 0, math.rad(90)), crimson, 0.2)
		local beam = makePart("PursuitBeam", Enum.PartType.Cylinder, Vector3.new(42, 0.65, 0.65), CFrame.new(tRoot.Position + Vector3.new(0, 21, 0)) * CFrame.Angles(0, 0, math.rad(90)), crimson, 0.45)
		local started = os.clock()
		local conn: RBXScriptConnection? = nil
		conn = RunService.RenderStepped:Connect(function()
			local a = (os.clock() - started) / math.max(0.05, dur)
			if a >= 1 or tRoot.Parent == nil or reticle.Parent == nil then
				if conn ~= nil then conn:Disconnect() end
				reticle:Destroy()
				beam:Destroy()
				return
			end
			local shrink = 7.5 - a * 3.2
			reticle.Size = Vector3.new(0.25, shrink, shrink)
			reticle.CFrame = CFrame.new(tRoot.Position - Vector3.new(0, 2.2, 0)) * CFrame.Angles(0, a * 10, math.rad(90))
			beam.CFrame = CFrame.new(tRoot.Position + Vector3.new(0, 21, 0)) * CFrame.Angles(0, 0, math.rad(90))
			beam.Transparency = 0.35 + 0.45 * a
		end)
	end
end

-- 2. OriginalX: Active Crimson Pursuit Homing Flight ribbon & streaming claw rings!
local function vfxCrimsonPursuitFlight(data: { [string]: any }?)
	local killerUid = if data and type(data.UserId) == "number" then data.UserId else 0
	local dur = if data and type(data.Duration) == "number" then data.Duration else 3.8
	local killerPlr, kRoot = getPlayerRoot(killerUid)
	if killerPlr == nil or kRoot == nil then
		return
	end
	local crimson = Color3.fromRGB(245, 20, 42)
	local low = isLowVFX()

	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 1.4, 0)
	a0.Parent = kRoot
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -1.2, 0)
	a1.Parent = kRoot

	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 45, 65), Color3.fromRGB(90, 6, 18))
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	trail.Lifetime = if low then 0.28 else 0.52
	trail.LightEmission = 1
	trail.Parent = kRoot

	local started = os.clock()
	local lastRing = 0
	local conn: RBXScriptConnection? = nil
	conn = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local active = killerPlr.Parent ~= nil and killerPlr:GetAttribute("CrimsonPursuitState") == "Flying"
		if not active or (now - started) > dur + 0.3 or kRoot.Parent == nil then
			if conn ~= nil then conn:Disconnect() end
			trail.Enabled = false
			Debris:AddItem(trail, 0.6)
			Debris:AddItem(a0, 0.6)
			Debris:AddItem(a1, 0.6)
			return
		end
		if not low and (now - lastRing) >= 0.14 then
			lastRing = now
			spawnRing(kRoot.CFrame * CFrame.Angles(math.rad(90), 0, 0), crimson, 1.8, 4.4, 0.2, 0.28)
		end
	end)
end

-- 3. Mimic: Black Sun Awakening (eclipse burst + radiating neon ground cracks!)
local function vfxMimicTransform(pos: Vector3, data: { [string]: any }?)
	local toForm = if data and type(data.ToForm) == "string" then data.ToForm else "TrueForm"
	local dur = if data and type(data.Duration) == "number" then data.Duration else 1.2
	local coreCol = if toForm == "TrueForm" then Color3.fromRGB(28, 6, 36) else Color3.fromRGB(48, 120, 255)
	local rimCol = if toForm == "TrueForm" then Color3.fromRGB(238, 22, 54) else Color3.fromRGB(165, 225, 255)

	spawnSpherePulse(pos + Vector3.new(0, 1.5, 0), coreCol, 1.5, 16.0, dur * 0.85, 0.15)
	spawnRing(CFrame.new(pos - Vector3.new(0, 2.0, 0)), rimCol, 1.5, 18.0, 0.45, dur * 0.9)

	if not isLowVFX() and toForm == "TrueForm" then
		-- Radiating Black Sun crimson ground fissures!
		for i = 1, 6 do
			local ang = (i / 6) * math.pi * 2 + math.random() * 0.3
			local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
			local crack = makePart("BlackSunCrack", Enum.PartType.Block, Vector3.new(0.45, 0.18, 2.0), CFrame.lookAt(pos + Vector3.new(0, -2.2, 0) + dir * 2, pos + Vector3.new(0, -2.2, 0) + dir * 10), rimCol, 0.15)
			tweenDestroy(crack, TweenInfo.new(dur * 1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = Vector3.new(0.18, 0.12, 16.0),
				CFrame = CFrame.lookAt(pos + Vector3.new(0, -2.2, 0) + dir * 8.5, pos + Vector3.new(0, -2.2, 0) + dir * 18),
				Transparency = 1,
			})
		end
	end
end

-- 4. Spin Jump / Crimson Spin: glowing spinning energy sphere around curled jumper!
local function vfxSpinBallAura(data: { [string]: any }?, defaultColor: Color3, defaultDur: number)
	local uid = if data and type(data.UserId) == "number" then data.UserId else 0
	local col = if data and typeof(data.Color) == "Color3" then data.Color else defaultColor
	local dur = if data and type(data.Duration) == "number" then data.Duration else defaultDur
	local _, root = getPlayerRoot(uid)
	if root == nil then
		return
	end
	spawnRing(CFrame.new(root.Position - Vector3.new(0, 2.0, 0)), col, 1.2, 7.5, 0.28, 0.34)
	if isLowVFX() then
		return
	end

	local sphere = makePart("SpinBallAura", Enum.PartType.Ball, Vector3.one * 4.4, root.CFrame, col, 0.56)
	local started = os.clock()
	local conn: RBXScriptConnection? = nil
	conn = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - started
		if elapsed >= dur or root.Parent == nil or sphere.Parent == nil then
			if conn ~= nil then conn:Disconnect() end
			sphere:Destroy()
			return
		end
		local pulse = 4.2 + math.sin(elapsed * 40) * 0.35
		sphere.Size = Vector3.one * pulse
		sphere.CFrame = CFrame.new(root.Position) * CFrame.Angles(-elapsed * 24, 0, 0)
		sphere.Transparency = 0.54 + 0.38 * math.clamp(elapsed / dur, 0, 1)
	end)
end

-- 5. ModernSpeedster: Ring Boost. A blue anime energy aura while it lasts, a speed-line burst on
-- ignition and every half second, plus thin shock rings behind.
local function vfxRingBoostAura(data: { [string]: any }?)
	local uid = if data and type(data.UserId) == "number" then data.UserId else 0
	local plr, root = getPlayerRoot(uid)
	if plr == nil or root == nil then
		return
	end
	local boostBlue = Color3.fromRGB(28, 178, 255)
	local gold = Color3.fromRGB(255, 218, 56)
	spawnRing(root.CFrame * CFrame.Angles(math.rad(90), 0, 0), boostBlue, 1.5, 9.0, 0.3, 0.32)
	AnimeVFX.Play("Pull", root.Position, { Color = boostBlue, Scale = 0.8 })
	AnimeVFX.Play("Shockwave", root.Position - Vector3.new(0, 2, 0), { Color = boostBlue, Scale = 0.5 })
	local stopAura = AnimeVFX.Attach("Charge", root, { Color = boostBlue, Scale = 0.9, Amount = 0.7, Skip = { "Flare", "Wind1" } })
	local low = isLowVFX()

	local lastRing = os.clock()
	local lastLines = os.clock()
	local conn: RBXScriptConnection? = nil
	conn = RunService.RenderStepped:Connect(function()
		local now = os.clock()
		local active = plr.Parent ~= nil and plr:GetAttribute("RingBoostActive") == true
		if not active or root.Parent == nil then
			if conn ~= nil then
				conn:Disconnect()
			end
			stopAura()
			return
		end
		if not low and (now - lastRing) >= 0.3 then
			lastRing = now
			spawnRing(root.CFrame * CFrame.Angles(math.rad(90), 0, 0), if math.random() < 0.35 then gold else boostBlue, 1.4, 5.2, 0.18, 0.24)
		end
		if (now - lastLines) >= 0.5 then
			lastLines = now
			AnimeVFX.Play("Pull", root.Position, { Color = boostBlue, Scale = 0.55, Amount = 0.5 })
		end
	end)
end

-- 6. Project50: Glowing 3D Golden Chaos Spear projectile shooting 38 studs forward!
local function vfxChaosSpear(pos: Vector3, data: { [string]: any }?)
	local dir = if data and typeof(data.Direction) == "Vector3" and data.Direction.Magnitude > 0.05
		then data.Direction.Unit
		else Vector3.new(0, 0, -1)
	local range = if data and type(data.Range) == "number" then data.Range else 38
	local gold = Color3.fromRGB(255, 218, 56)

	local startPos = pos + Vector3.new(0, 1.2, 0) + dir * 2.5
	local endPos = startPos + dir * range
	local spear = makePart("ChaosSpearBolt", Enum.PartType.Cylinder, Vector3.new(5.5, 0.48, 0.48), CFrame.lookAt(startPos, endPos) * CFrame.Angles(0, math.rad(90), 0), gold, 0.1)
	local light = Instance.new("PointLight")
	light.Color = gold
	light.Brightness = 3
	light.Range = 16
	light.Parent = spear

	tweenDestroy(spear, TweenInfo.new(0.28, Enum.EasingStyle.Linear), {
		CFrame = CFrame.lookAt(endPos, endPos + dir) * CFrame.Angles(0, math.rad(90), 0),
		Transparency = 0.65,
	})
	task.delay(0.25, function()
		spawnSpherePulse(endPos, gold, 1.5, 9.0, 0.28, 0.25)
	end)
end

-- 7. Hammer: 3D Piko Hammer (clones CHOSEN_v5_Prop_PikoHammer from ReplicatedStorage.WorldProps, else procedural!)
local function vfxPikoHammerSmash(pos: Vector3, data: { [string]: any }?)
	local uid = if data and type(data.UserId) == "number" then data.UserId else 0
	local pink = Color3.fromRGB(255, 92, 168)
	local gold = Color3.fromRGB(255, 214, 58)
	local _, root = getPlayerRoot(uid)
	local dir = if data and typeof(data.Direction) == "Vector3" and data.Direction.Magnitude > 0.05
		then data.Direction.Unit
		elseif root ~= nil then Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
		else Vector3.new(0, 0, -1)

	local impactPos = pos + dir * 6.5 - Vector3.new(0, 1.8, 0)
	spawnRing(CFrame.new(impactPos), pink, 1.5, 16.0, 0.42, 0.42)
	spawnRing(CFrame.new(impactPos + Vector3.new(0, 0.4, 0)), gold, 1.0, 11.5, 0.28, 0.34)

	if isLowVFX() or root == nil then
		return
	end

	-- Spawn visual 3D Piko Hammer swinging overhead -> ground impact!
	local props = ReplicatedStorage:FindFirstChild("WorldProps")
	local propTemplate = if props then props:FindFirstChild("CHOSEN_v5_Prop_PikoHammer") else nil
	local hammerModel: Model
	if propTemplate ~= nil and propTemplate:IsA("Model") then
		hammerModel = propTemplate:Clone()
		for _, d in hammerModel:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
			end
		end
	else
		hammerModel = Instance.new("Model")
		hammerModel.Name = "ProceduralPikoHammer"
		local handle = makePart("Handle", Enum.PartType.Cylinder, Vector3.new(3.2, 0.28, 0.28), CFrame.identity, Color3.fromRGB(245, 206, 56), 0)
		handle.Material = Enum.Material.SmoothPlastic
		handle.CFrame = CFrame.new(0, 1.6, 0) * CFrame.Angles(0, 0, math.rad(90))
		handle.Parent = hammerModel
		local head = makePart("Head", Enum.PartType.Cylinder, Vector3.new(2.2, 1.35, 1.35), CFrame.new(0, 3.1, 0), Color3.fromRGB(235, 36, 56), 0)
		head.Material = Enum.Material.SmoothPlastic
		head.Parent = hammerModel
		local capL = makePart("CapL", Enum.PartType.Cylinder, Vector3.new(0.24, 1.42, 1.42), CFrame.new(-1.12, 3.1, 0), gold, 0)
		capL.Parent = hammerModel
		local capR = makePart("CapR", Enum.PartType.Cylinder, Vector3.new(0.24, 1.42, 1.42), CFrame.new(1.12, 3.1, 0), gold, 0)
		capR.Parent = hammerModel
		hammerModel.PrimaryPart = handle
	end
	hammerModel.Parent = getFolder()

	local started = os.clock()
	local swingDur = 0.56
	local conn: RBXScriptConnection? = nil
	conn = RunService.RenderStepped:Connect(function()
		local a = (os.clock() - started) / swingDur
		if a >= 1 or root.Parent == nil or hammerModel.Parent == nil then
			if conn ~= nil then conn:Disconnect() end
			hammerModel:Destroy()
			return
		end
		-- Overhead wind-up (-50°) -> explosive slam (+105° forward!)
		local pitch: number
		if a < 0.30 then
			pitch = math.rad(-55 * (a / 0.30))
		else
			local p = math.clamp((a - 0.30) / 0.45, 0, 1)
			local ease = 1 - (1 - p) ^ 3
			pitch = math.rad(-55 + 165 * ease)
		end
		local baseCF = root.CFrame * CFrame.new(0.9, 0.5, -1.2) * CFrame.Angles(-pitch, 0, 0)
		hammerModel:PivotTo(baseCF)
	end)
end

-- 8. Crocodile: Bass Drop expanding golden/cyan DJ equalizer soundwave rings!
local function vfxBassDrop(pos: Vector3, range: number)
	local gold = Color3.fromRGB(255, 224, 58)
	local cyan = Color3.fromRGB(54, 242, 255)
	local count = if isLowVFX() then 1 else 3
	for i = 1, count do
		task.delay((i - 1) * 0.11, function()
			local col = if i % 2 == 1 then gold else cyan
			spawnRing(CFrame.new(pos + Vector3.new(0, -1.5 + i * 0.9, 0)), col, 2.0, math.min(range, 36), 0.38, 0.48)
		end)
	end
end

-- 9. Sol: Spiraling Fire Tornado column!
local function vfxFireTornado(pos: Vector3, range: number)
	local orange = Color3.fromRGB(255, 118, 28)
	local violet = Color3.fromRGB(194, 56, 255)
	local layers = if isLowVFX() then 2 else 6
	for i = 1, layers do
		local h = (i - 1) * 2.1
		local col = if i % 2 == 1 then orange else violet
		task.delay((i - 1) * 0.05, function()
			spawnRing(
				CFrame.new(pos + Vector3.new(0, h - 1.5, 0)) * CFrame.Angles(math.rad(8), i * 0.8, 0),
				col,
				1.5 + i * 0.5,
				math.min(range, 10 + i * 2.8),
				0.48,
				0.55
			)
		end)
	end
end

-- 10. Psychic: Cyan telekinetic hold dome!
local function vfxPsychicHold(pos: Vector3, range: number)
	local cyan = Color3.fromRGB(84, 255, 232)
	spawnSpherePulse(pos + Vector3.new(0, 1.5, 0), cyan, 2.5, math.min(range * 1.15, 28), 0.52, 0.42)
	spawnRing(CFrame.new(pos), cyan, 2.0, math.min(range, 26), 0.32, 0.48)
	if not isLowVFX() then
		spawnRing(CFrame.new(pos + Vector3.new(0, 2.0, 0)) * CFrame.Angles(math.rad(45), 0, 0), cyan, 2.0, math.min(range * 0.8, 20), 0.24, 0.48)
	end
end

-- 11. Rabbit: Warm golden Heal Pulse wave!
local function vfxHealPulse(pos: Vector3, range: number)
	local warmGold = Color3.fromRGB(255, 224, 118)
	local mint = Color3.fromRGB(132, 255, 188)
	spawnSpherePulse(pos + Vector3.new(0, 1.2, 0), warmGold, 2.0, math.min(range * 1.4, 26), 0.55, 0.45)
	spawnRing(CFrame.new(pos - Vector3.new(0, 1.8, 0)), mint, 1.5, math.min(range, 22), 0.30, 0.50)
end

-- 12. Guardian: Counter Guard & Counter Parry!
local function vfxCounterParry(pos: Vector3)
	local emerald = Color3.fromRGB(68, 255, 148)
	local crimson = Color3.fromRGB(255, 72, 58)
	spawnSpherePulse(pos + Vector3.new(0, 1.2, 0), emerald, 2.5, 16.0, 0.38, 0.2)
	spawnRing(CFrame.new(pos), crimson, 2.0, 15.0, 0.42, 0.36)
end

--------------------------------------------------------------------------------
-- Public Dispatcher (called from AudioVFXController.handleVFX)
--------------------------------------------------------------------------------

function AbilityVFX.Handle(effectType: string, position: Vector3, data: { [string]: any }?): boolean
	if effectType == "CrimsonPursuitTelegraph" then
		vfxCrimsonPursuitTelegraph(position, data)
		return true
	elseif effectType == "CrimsonPursuitStart" then
		vfxCrimsonPursuitFlight(data)
		return true
	elseif effectType == "CrimsonPursuitImpact" then
		local blocked = data ~= nil and data.Blocked == true
		local col = if blocked then Color3.fromRGB(110, 245, 255) else Color3.fromRGB(245, 20, 42)
		spawnSpherePulse(position, col, 2.0, 14.0, 0.38, 0.18)
		spawnRing(CFrame.new(position), col, 1.5, 13.0, 0.38, 0.36)
		return true
	elseif effectType == "CrimsonPursuitEnd" then
		spawnSpherePulse(position, Color3.fromRGB(185, 24, 38), 1.5, 9.0, 0.32, 0.42)
		return true
	elseif effectType == "MimicTransform" then
		vfxMimicTransform(position, data)
		return true
	elseif effectType == "BlackSunPounce" then
		spawnRing(CFrame.new(position), Color3.fromRGB(185, 18, 48), 2.0, 10.0, 0.32, 0.32)
		return true
	elseif effectType == "BlackSunSlam" then
		local rad = if data and type(data.Radius) == "number" then data.Radius else 15
		spawnSpherePulse(position, Color3.fromRGB(32, 6, 42), 2.5, rad * 1.4, 0.42, 0.25)
		spawnRing(CFrame.new(position - Vector3.new(0, 1.8, 0)), Color3.fromRGB(238, 22, 54), 2.0, rad, 0.48, 0.44)
		return true
	elseif effectType == "SpinJump" then
		vfxSpinBallAura(data, Color3.fromRGB(48, 178, 255), 0.78)
		return true
	elseif effectType == "CrimsonSpin" then
		vfxSpinBallAura(data, Color3.fromRGB(238, 28, 48), 2.2)
		return true
	elseif effectType == "RingBoostStart" then
		vfxRingBoostAura(data)
		return true
	elseif effectType == "RingBoostStop" then
		spawnRing(CFrame.new(position), Color3.fromRGB(48, 178, 255), 1.0, 5.5, 0.2, 0.22)
		return true
	elseif effectType == "QuickStepArrival" then
		spawnRing(CFrame.new(position), Color3.fromRGB(28, 168, 255), 1.2, 8.5, 0.28, 0.28)
		return true
	elseif effectType == "RingMagnetPulse" then
		local rad = if data and type(data.Radius) == "number" then math.min(data.Radius, 32) else 22
		spawnRing(CFrame.new(position), Color3.fromRGB(255, 214, 52), rad, 1.5, 0.35, 0.42)
		return true
	elseif effectType == "CounterParry" then
		vfxCounterParry(position)
		return true
	elseif effectType == "HeroAbility" and data ~= nil then
		local abilityId = tostring(data.AbilityId or "")
		local range = if type(data.Range) == "number" then data.Range else 16
		if abilityId == "ChaosSpear" then
			vfxChaosSpear(position, data)
			return true
		elseif abilityId == "PikoHammerSmash" then
			vfxPikoHammerSmash(position, data)
			return true
		elseif abilityId == "BassDrop" then
			vfxBassDrop(position, range)
			return true
		elseif abilityId == "FireTornado" then
			vfxFireTornado(position, range)
			return true
		elseif abilityId == "PsychicHold" then
			vfxPsychicHold(position, range)
			return true
		elseif abilityId == "HealPulse" then
			vfxHealPulse(position, range)
			return true
		elseif abilityId == "EarthquakeSlam" then
			spawnRing(CFrame.new(position - Vector3.new(0, 1.8, 0)), Color3.fromRGB(68, 244, 138), 2.0, range, 0.50, 0.42)
			spawnRing(CFrame.new(position - Vector3.new(0, 1.5, 0)), Color3.fromRGB(255, 82, 56), 1.2, range * 0.72, 0.35, 0.36)
			return true
		elseif abilityId == "CounterGuard" then
			spawnSpherePulse(position + Vector3.new(0, 1.2, 0), Color3.fromRGB(68, 248, 138), 2.0, 9.0, 0.38, 0.38)
			return true
		elseif abilityId == "SpinCharge" then
			vfxSpinBallAura(data, Color3.fromRGB(48, 178, 255), 2.0)
			return true
		elseif abilityId == "PropellerLift" or abilityId == "EarGlide" or abilityId == "HammerVault" then
			local col = if typeof(data.Color) == "Color3" then data.Color else Color3.fromRGB(255, 198, 72)
			spawnRing(CFrame.new(position - Vector3.new(0, 1.2, 0)), col, 1.5, 8.5, 0.25, 0.35)
			spawnRing(CFrame.new(position + Vector3.new(0, 0.8, 0)), col, 1.0, 6.5, 0.20, 0.30)
			return true
		end
	end
	return false
end

return AbilityVFX
