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
local CameraFeelController = require(script.Parent.CameraFeelController)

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

-- 1. OriginalX: Crimson Pursuit Telegraph (pulsing red reticle locked on target or StudioTestDummy!)
local function vfxCrimsonPursuitTelegraph(pos: Vector3, data: { [string]: any }?)
	local dur = if data and type(data.Duration) == "number" then data.Duration else 0.65
	local targetUid = if data and type(data.TargetUserId) == "number" then data.TargetUserId else 0
	local targetDummy = data ~= nil and data.TargetDummy == true
	local crimson = Color3.fromRGB(245, 22, 46)

	spawnSpherePulse(pos + Vector3.new(0, 1.5, 0), crimson, 2.0, 12.0, dur, 0.25)
	spawnRing(CFrame.new(pos), crimson, 1.5, 11.0, 0.35, dur)

	local _, tRoot = getPlayerRoot(targetUid)
	if tRoot == nil and targetDummy then
		local dummy = workspace:FindFirstChild("StudioTestDummy")
		local dRoot = if dummy then dummy:FindFirstChild("HumanoidRootPart") else nil
		if dRoot ~= nil and dRoot:IsA("BasePart") then
			tRoot = dRoot
		end
	end
	if tRoot ~= nil then
		-- Red lock-on reticle hovering around the targeted survivor or bot during telegraph!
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

-- Spawns a translucent glowing speed-light afterimage copy of OriginalX frozen in its live flight pose.
local function spawnPursuitAfterimage(killerChar: Model, kRoot: BasePart, isLocalCaster: boolean, low: boolean)
	local life = if low then 0.28 else 0.42
	local startTrans = if isLocalCaster then 0.42 else 0.30
	local brightColor = Color3.fromRGB(255, 68, 96)
	local fadeColor = Color3.fromRGB(118, 6, 24)

	local vel = kRoot.AssemblyLinearVelocity
	local backDir = if vel.Magnitude > 2 then -vel.Unit else -kRoot.CFrame.LookVector
	local backOffset = backDir * (if isLocalCaster then 0.95 else 0.35)

	local morph = killerChar:FindFirstChild("SkinnedMorph")
	if morph ~= nil and morph:IsA("Model") then
		local srcRoot = morph:FindFirstChild("RootPart")
		if srcRoot == nil or not srcRoot:IsA("BasePart") then
			return
		end

		local srcBones: { [string]: CFrame } = {}
		for _, desc in morph:GetDescendants() do
			if desc:IsA("Bone") then
				srcBones[desc.Name] = desc.Transform
			end
		end

		local ghost = morph:Clone()
		ghost.Name = "PursuitAfterimage"

		local ghostRoot: BasePart? = nil
		local ghostMeshes: { BasePart } = {}

		for _, desc in ghost:GetDescendants() do
			if
				desc.Name == "SkinnedMorphWeld"
				or desc.Name == "InitialPoses"
				or desc:IsA("SurfaceAppearance")
				or desc:IsA("Decal")
				or desc:IsA("Texture")
				or desc:IsA("Script")
				or desc:IsA("LocalScript")
				or desc:IsA("Humanoid")
				or desc:IsA("Animator")
				or desc:IsA("AnimationController")
				or desc:IsA("Sound")
				or desc:IsA("Light")
				or desc:IsA("ParticleEmitter")
				or desc:IsA("Trail")
				or desc:IsA("Beam")
				or desc:IsA("BillboardGui")
				or desc:IsA("Highlight")
			then
				desc:Destroy()
			end
		end

		local rp = ghost:FindFirstChild("RootPart")
		if rp ~= nil and rp:IsA("BasePart") then
			ghostRoot = rp
			rp.CFrame = srcRoot.CFrame + backOffset
			rp.Anchored = true
			rp.CanCollide = false
			rp.CanTouch = false
			rp.CanQuery = false
			rp.CastShadow = false
			rp.Transparency = 1
		end

		for _, desc in ghost:GetDescendants() do
			if desc:IsA("Bone") then
				local tf = srcBones[desc.Name]
				if tf ~= nil then
					desc.Transform = tf
				end
			elseif desc:IsA("BasePart") and desc ~= ghostRoot then
				desc.Anchored = false
				desc.CanCollide = false
				desc.CanTouch = false
				desc.CanQuery = false
				desc.CastShadow = false
				desc.Massless = true
				desc.Material = Enum.Material.Neon
				desc.Color = brightColor
				desc.Transparency = startTrans
				table.insert(ghostMeshes, desc)
			end
		end

		if ghostRoot == nil or #ghostMeshes == 0 then
			ghost:Destroy()
			return
		end

		ghost.Parent = getFolder()

		local twInfo = TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		for index, meshPart in ghostMeshes do
			local tw = TweenService:Create(meshPart, twInfo, {
				Transparency = 1,
				Color = fadeColor,
			})
			tw:Play()
			if index == 1 then
				tw.Completed:Once(function()
					if ghost.Parent ~= nil then
						ghost:Destroy()
					end
				end)
			end
		end
		Debris:AddItem(ghost, life + 0.18)
		return
	end

	-- Fallback for non-skinned R15 avatars
	local folder = Instance.new("Model")
	folder.Name = "PursuitAfterimage"
	local clonedParts: { BasePart } = {}
	for _, desc in killerChar:GetDescendants() do
		if desc:IsA("BasePart") and desc.Name ~= "HumanoidRootPart" and desc.Transparency < 0.95 then
			local p = Instance.new("Part")
			p.Size = desc.Size
			p.CFrame = desc.CFrame + backOffset
			p.Material = Enum.Material.Neon
			p.Color = brightColor
			p.Transparency = startTrans
			p.Anchored = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.CastShadow = false
			p.Parent = folder
			table.insert(clonedParts, p)
		end
	end
	if #clonedParts == 0 then
		folder:Destroy()
		return
	end
	folder.Parent = getFolder()
	local twInfo = TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for index, p in clonedParts do
		local tw = TweenService:Create(p, twInfo, {
			Transparency = 1,
			Color = fadeColor,
		})
		tw:Play()
		if index == 1 then
			tw.Completed:Once(function()
				if folder.Parent ~= nil then
					folder:Destroy()
				end
			end)
		end
	end
	Debris:AddItem(folder, life + 0.18)
end

-- 2. OriginalX: Active Crimson Pursuit Homing Flight ribbon, speed-light afterimages & claw rings!
local function vfxCrimsonPursuitFlight(data: { [string]: any }?)
	local killerUid = if data and type(data.UserId) == "number" then data.UserId else 0
	local dur = if data and type(data.Duration) == "number" then data.Duration else 3.8
	local killerPlr, kRoot = getPlayerRoot(killerUid)
	if killerPlr == nil or kRoot == nil then
		return
	end
	local isLocalCaster = killerPlr == Players.LocalPlayer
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
	local sawFlying = false
	local lastRing = 0
	local lastGhost = 0
	local lastGhostPos: Vector3? = nil
	local ghostInterval = if low then 0.09 else 0.045
	local conn: RBXScriptConnection? = nil
	conn = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local stateAttr = if killerPlr.Parent ~= nil then killerPlr:GetAttribute("CrimsonPursuitState") else nil
		if stateAttr == "Flying" then
			sawFlying = true
		end
		-- Grace window in case GameVFX("CrimsonPursuitStart") arrives 1-2 frames before the attribute replicates
		local waitingForRep = (not sawFlying) and (now - started) < 0.40 and stateAttr == "Telegraph"
		local active = killerPlr.Parent ~= nil and (stateAttr == "Flying" or waitingForRep)
		if not active or (now - started) > dur + 0.3 or kRoot.Parent == nil then
			if conn ~= nil then conn:Disconnect() end
			trail.Enabled = false
			Debris:AddItem(trail, 0.6)
			Debris:AddItem(a0, 0.6)
			Debris:AddItem(a1, 0.6)
			return
		end
		if (now - lastGhost) >= ghostInterval then
			local curPos = kRoot.Position
			if lastGhostPos == nil or (curPos - lastGhostPos).Magnitude >= 1.0 then
				lastGhost = now
				lastGhostPos = curPos
				local killerChar = killerPlr.Character
				if killerChar ~= nil then
					spawnPursuitAfterimage(killerChar, kRoot, isLocalCaster, low)
				end
			end
		end
		if not low and (now - lastRing) >= 0.14 then
			lastRing = now
			spawnRing(kRoot.CFrame * CFrame.Angles(math.rad(90), 0, 0), crimson, 1.8, 4.4, 0.2, 0.28)
		end
	end)
end

-- 3. Mimic Metamorphosis. The body sinks into a shadow cocoon that grows to the beast's size
-- (or condenses back to the disguise), crackles while it holds, and shatters on the frame the
-- server swaps the morph (42% of the lock, see AbilityManager._toggleMimicForm), so the size
-- jump happens out of sight. The new body steps out of a dark silhouette that fades.
local MIMIC_CRIMSON = Color3.fromRGB(238, 22, 54)
local MIMIC_VOID = Color3.fromRGB(14, 3, 18)
local MIMIC_BLUE = Color3.fromRGB(70, 150, 255)
local MIMIC_ICE = Color3.fromRGB(175, 228, 255)
local MIMIC_SWAP_SHARE = 0.42

local function groundBelow(pos: Vector3): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { getFolder() }
	for _, p in Players:GetPlayers() do
		if p.Character ~= nil then
			table.insert(ignore, p.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(pos + Vector3.new(0, 1, 0), Vector3.new(0, -24, 0), params)
	return if hit then hit.Position else pos - Vector3.new(0, 3, 0)
end

-- 1 when the camera is on top of `pos`, 0 at `range` studs and beyond.
local function nearness(pos: Vector3, range: number): number
	local cam = workspace.CurrentCamera
	if cam == nil then
		return 0
	end
	return math.clamp(1 - (cam.CFrame.Position - pos).Magnitude / range, 0, 1)
end

-- A jagged bolt between two points that flickers out.
local function spawnBolt(a: Vector3, b: Vector3, color: Color3, life: number)
	local prev = a
	for i = 1, 4 do
		local point = a:Lerp(b, i / 4)
		if i < 4 then
			point += Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2.4
		end
		local len = (point - prev).Magnitude
		if len > 0.05 then
			local seg = makePart("MimicBolt", Enum.PartType.Block, Vector3.new(0.16, 0.16, len), CFrame.lookAt((prev + point) / 2, point), color, 0.05)
			tweenDestroy(seg, TweenInfo.new(life, Enum.EasingStyle.Linear), { Transparency = 1, Size = Vector3.new(0.04, 0.04, len) })
		end
		prev = point
	end
end

-- A short-lived particle emitter filling an invisible ball (Inward pulls into the centre).
local function spawnVolumeEmitter(cf: CFrame, diameter: number, props: { [string]: any }, seconds: number)
	local holder = makePart("MimicEmitterVolume", Enum.PartType.Ball, Vector3.one * diameter, cf, Color3.new(0, 0, 0), 1)
	local emitter = Instance.new("ParticleEmitter")
	for key, value in props do
		(emitter :: any)[key] = value
	end
	emitter.Parent = holder
	task.delay(seconds, function()
		emitter.Enabled = false
	end)
	Debris:AddItem(holder, seconds + 2.5)
end

-- An egg-shaped shell (a sphere mesh can be stretched, a Ball part cannot).
local function makeShell(name: string, size: Vector3, cf: CFrame, color: Color3, transparency: number, material: Enum.Material): Part
	local shell = makePart(name, Enum.PartType.Block, size, cf, color, transparency)
	shell.Material = material
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = shell
	return shell
end

local function vfxMimicTransform(pos: Vector3, data: { [string]: any }?)
	local toBeast = not (data ~= nil and data.ToForm == "Disguise")
	local dur = if data and type(data.Duration) == "number" then math.clamp(data.Duration, 0.3, 3) else (if toBeast then 1.2 else 0.75)
	local swapAt = dur * MIMIC_SWAP_SHARE
	local uid = if data and type(data.UserId) == "number" then data.UserId else 0
	local plr, root = getPlayerRoot(uid)
	local isCaster = plr ~= nil and plr == Players.LocalPlayer
	local low = isLowVFX()
	local ground = groundBelow(pos)
	local rim = if toBeast then MIMIC_CRIMSON else MIMIC_BLUE
	-- Cocoon height: the disguise is ~5.4 studs tall, the beast ~14.7.
	local fromH = if toBeast then 6.5 else 16
	local toH = if toBeast then 16 else 6.5
	-- The caster sees through its own cocoon a little more.
	local shellMin = if isCaster then 0.45 else 0.12
	local started = os.clock()

	local function shellCF(h: number): CFrame
		local at = if root ~= nil and root.Parent ~= nil then groundBelow(root.Position) else ground
		return CFrame.new(at + Vector3.new(0, h * 0.5 - 0.4, 0))
	end

	-- Shadow gathering on the ground: low dark fog (follows slopes, unlike a flat disc) and a
	-- thin glowing ring running out from the feet.
	local fogSize = if toBeast then 20 else 12
	local fogHolder = makePart("MimicGroundFog", Enum.PartType.Cylinder, Vector3.new(0.2, fogSize, fogSize),
		CFrame.new(ground + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, 0, math.rad(90)), MIMIC_VOID, 1)
	local fog = Instance.new("ParticleEmitter")
	fog.Texture = "rbxasset://textures/particles/smoke_main.dds"
	fog.Color = ColorSequence.new(MIMIC_VOID)
	fog.LightEmission = 0
	fog.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.25), NumberSequenceKeypoint.new(1, 1) })
	fog.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.5), NumberSequenceKeypoint.new(1, 5) })
	fog.Lifetime = NumberRange.new(0.7, 1.1)
	fog.Speed = NumberRange.new(0.5, 1.5)
	fog.EmissionDirection = Enum.NormalId.Right -- the cylinder's axis points up
	fog.Shape = Enum.ParticleEmitterShape.Disc
	fog.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	fog.Rate = if low then 20 else 55
	fog.Parent = fogHolder
	task.delay(swapAt + 0.2, function()
		fog.Enabled = false
	end)
	Debris:AddItem(fogHolder, swapAt + 2)
	spawnRing(CFrame.new(ground + Vector3.new(0, 0.25, 0)), rim, 1, fogSize * 0.55, 0.18, math.max(swapAt, 0.25))

	-- The cocoon of shadow, and a faint glowing shell just outside it.
	local cocoon = makeShell("MimicCocoon", Vector3.new(fromH * 0.6, fromH, fromH * 0.6), shellCF(fromH), MIMIC_VOID, 0.8, Enum.Material.SmoothPlastic)
	local glow = makeShell("MimicCocoonGlow", Vector3.new(fromH * 0.66, fromH * 1.05, fromH * 0.66), shellCF(fromH), rim, 0.92, Enum.Material.ForceField)

	-- Darkness pulled inward from all around (smoke and embers).
	local charge = math.max(swapAt, 0.2)
	spawnVolumeEmitter(shellCF(toH), toH * 1.6, {
		Texture = "rbxasset://textures/particles/smoke_main.dds",
		Color = ColorSequence.new(MIMIC_VOID),
		LightEmission = 0,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(1, 1) }),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3.5), NumberSequenceKeypoint.new(1, 0.8) }),
		Lifetime = NumberRange.new(0.4, 0.55),
		Speed = NumberRange.new(toH * 1.2, toH * 1.6),
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
		Rate = if low then 30 else 80,
	}, charge)
	if not low then
		spawnVolumeEmitter(shellCF(toH), toH * 1.4, {
			Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Color = ColorSequence.new(rim, if toBeast then Color3.fromRGB(255, 150, 120) else MIMIC_ICE),
			LightEmission = 1,
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0.1) }),
			Lifetime = NumberRange.new(0.35, 0.5),
			Speed = NumberRange.new(toH * 1.4, toH * 1.9),
			Shape = Enum.ParticleEmitterShape.Sphere,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
			Rate = 60,
		}, charge)
	end
	AnimeVFX.Play("Charge", pos, { Color = rim, Scale = if toBeast then 1.3 else 0.8, Amount = 0.8, Skip = { "Flare", "Wind1" } })

	-- Ground debris lifted while the beast forms.
	local rocks: { { Part: Part, Dir: Vector3, Lift: number, Spin: Vector3 } } = {}
	if toBeast and not low then
		for i = 1, 8 do
			local angle = (i / 8) * math.pi * 2 + math.random() * 0.5
			local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local s = 0.4 + math.random() * 0.6
			local rock = makePart("MimicRock", if i % 2 == 0 then Enum.PartType.Wedge else Enum.PartType.Block, Vector3.new(s, s * 0.7, s * 1.2), CFrame.new(ground + dir * (4 + math.random() * 4)), Color3.fromRGB(32, 27, 30), 0)
			rock.Material = Enum.Material.Slate
			table.insert(rocks, { Part = rock, Dir = dir, Lift = 2 + math.random() * 5, Spin = Vector3.new(math.random(), math.random(), math.random()) * 4 })
		end
	end

	-- The whole body darkens into a silhouette with a glowing outline, then the new body
	-- steps out of it.
	local shroud: Highlight? = nil
	if plr ~= nil and plr.Character ~= nil then
		local h = Instance.new("Highlight")
		h.Name = "MimicShroud"
		h.FillColor = MIMIC_VOID
		h.OutlineColor = rim
		h.FillTransparency = 1
		h.OutlineTransparency = 0.2
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = plr.Character
		shroud = h
	end

	local burst = false
	local nextBolt = 0
	local nextRumble = 0
	local fadeOut = if toBeast then 0.9 else 0.6
	local conn: RBXScriptConnection? = nil
	conn = RunService.Heartbeat:Connect(function()
		local t = os.clock() - started
		local h = shroud
		if h ~= nil and plr ~= nil and plr.Character ~= nil and h.Parent ~= plr.Character then
			h.Parent = plr.Character -- the morph swap may rebuild the character
		end

		if t < swapAt then
			local a = t / math.max(swapAt, 0.01)
			local eased = 1 - (1 - a) * (1 - a)
			local height = fromH + (toH - fromH) * eased
			local wobble = 1 + math.sin(t * 38) * 0.04
			if cocoon.Parent ~= nil then
				cocoon.Size = Vector3.new(height * 0.6 * wobble, height, height * 0.6 * wobble)
				cocoon.CFrame = shellCF(height)
				cocoon.Transparency = 0.8 - (0.8 - shellMin) * a
			end
			if glow.Parent ~= nil then
				glow.Size = Vector3.new(height * 0.66, height * 1.05, height * 0.66)
				glow.CFrame = shellCF(height)
				glow.Transparency = 0.92 - 0.35 * a
			end
			if h ~= nil then
				h.FillTransparency = 1 - 0.95 * a
				h.OutlineTransparency = if math.floor(t * 20) % 2 == 0 then 0 else 0.4 -- flicker
			end
			for _, r in rocks do
				local up = r.Lift * eased
				r.Part.CFrame = CFrame.new(ground + r.Dir * (4 + up * 0.4) + Vector3.new(0, 0.4 + up, 0))
					* CFrame.Angles(r.Spin.X * t, r.Spin.Y * t, r.Spin.Z * t)
			end
			if not low and t >= nextBolt then
				nextBolt = t + (if toBeast then 0.06 else 0.05)
				local center = shellCF(height).Position
				if toBeast then
					local dir = Vector3.new(math.random() - 0.5, math.random() * 0.8 - 0.2, math.random() - 0.5).Unit
					spawnBolt(center + dir * height * 0.55, center + dir * height * 0.12, MIMIC_CRIMSON, 0.09)
				else
					-- Glitch slices: thin flat bands flashing at random heights.
					local y = (math.random() - 0.5) * height * 0.8
					local band = makePart("MimicGlitchBand", Enum.PartType.Block, Vector3.new(height * 0.75, 0.12, height * 0.75), CFrame.new(center + Vector3.new(0, y, 0)) * CFrame.Angles(0, math.random() * math.pi, 0), if math.random() < 0.5 then MIMIC_BLUE else MIMIC_CRIMSON, 0.2)
					tweenDestroy(band, TweenInfo.new(0.08, Enum.EasingStyle.Linear), { Transparency = 1 })
				end
			end
			if t >= nextRumble then
				nextRumble = t + 0.15
				CameraFeelController.AddTrauma((if toBeast then 0.06 else 0.03) * nearness(pos, 70))
			end
			return
		end

		if not burst then
			burst = true
			local center = shellCF(toH).Position
			-- The cocoon shatters outward.
			tweenDestroy(cocoon, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = cocoon.Size * 1.35,
				Transparency = 1,
			})
			tweenDestroy(glow, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = glow.Size * 1.6,
				Transparency = 1,
			})
			local shardCount = if low then 6 else 14
			for i = 1, shardCount do
				local dir = Vector3.new(math.random() - 0.5, math.random() * 0.9 - 0.25, math.random() - 0.5).Unit
				local from = center + dir * toH * 0.3
				local glowing = i % 3 == 0
				local shard = makePart("MimicShard", Enum.PartType.Block, Vector3.new(0.2, 1.1 + math.random(), 0.7 + math.random() * 0.6),
					CFrame.lookAt(from, from + dir), if glowing then rim else MIMIC_VOID, 0)
				if not glowing then
					shard.Material = Enum.Material.Glass
				end
				local fly = 8 + math.random() * (if toBeast then 12 else 6)
				tweenDestroy(shard, TweenInfo.new(0.55 + math.random() * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					CFrame = CFrame.lookAt(from + dir * fly - Vector3.new(0, 2, 0), from + dir * (fly + 1)) * CFrame.Angles(math.random() * 6, math.random() * 6, 0),
					Size = Vector3.new(0.05, 0.3, 0.2),
					Transparency = 1,
				})
			end

			if toBeast then
				-- Black sun: a dark core with a crimson corona, shock rings, ground fissures.
				spawnSpherePulse(center, MIMIC_VOID, 3, 26, 0.5, 0.05)
				spawnSpherePulse(center, MIMIC_CRIMSON, 4, 30, 0.42, 0.55)
				spawnRing(CFrame.new(ground + Vector3.new(0, 0.3, 0)), MIMIC_CRIMSON, 2, 30, 0.5, 0.55)
				spawnRing(CFrame.new(ground + Vector3.new(0, 0.5, 0)), MIMIC_VOID, 2, 22, 0.8, 0.42)
				spawnRing(CFrame.new(center) * CFrame.Angles(math.rad(90), 0, 0), MIMIC_CRIMSON, 3, 20, 0.3, 0.38)
				AnimeVFX.Play("Crush", ground + Vector3.new(0, 1, 0), { Color = MIMIC_CRIMSON, Scale = 1.5 })
				AnimeVFX.Play("Shockwave", ground + Vector3.new(0, 0.5, 0), { Color = Color3.fromRGB(120, 20, 160), Scale = 1.5 })
				for i = 1, (if low then 4 else 9) do
					local angle = (i / 9) * math.pi * 2 + math.random() * 0.35
					local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
					local base = ground + Vector3.new(0, 0.08, 0)
					local length = 10 + math.random() * 8
					local crack = makePart("BlackSunCrack", Enum.PartType.Block, Vector3.new(0.5, 0.12, 1),
						CFrame.lookAt(base + dir * 2.5, base + dir * 10), MIMIC_CRIMSON, 0.05)
					TweenService:Create(crack, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Size = Vector3.new(0.45, 0.12, length),
						CFrame = CFrame.lookAt(base + dir * (2.5 + length * 0.5), base + dir * (3 + length)),
					}):Play()
					task.delay(0.9, function()
						tweenDestroy(crack, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1, Size = Vector3.new(0.1, 0.1, length) })
					end)
				end
				for _, r in rocks do
					local out = r.Dir * (10 + math.random() * 8)
					tweenDestroy(r.Part, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						CFrame = r.Part.CFrame + out + Vector3.new(0, 1.5, 0),
						Transparency = 1,
					})
				end
				CameraFeelController.AddTrauma(0.55 * nearness(pos, 90))
				local punch = nearness(pos, 60)
				if punch > 0 then
					CameraFeelController.TriggerMicroPunch(0.3 + punch)
				end
				-- A red eclipse flash on the screens of everyone close by.
				local near = nearness(pos, 80)
				if near > 0.05 then
					local cc = Instance.new("ColorCorrectionEffect")
					cc.Name = "MimicEclipseFlash"
					cc.TintColor = Color3.fromRGB(255, 120, 130)
					cc.Contrast = 0.35 * near
					cc.Saturation = -0.35 * near
					cc.Brightness = -0.08 * near
					cc.Parent = game:GetService("Lighting")
					tweenDestroy(cc, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						TintColor = Color3.new(1, 1, 1),
						Contrast = 0,
						Saturation = 0,
						Brightness = 0,
					})
				end
			else
				-- Back to the disguise: the shadow collapses with a cold blue pop.
				spawnSpherePulse(center, MIMIC_ICE, 1.5, 12, 0.3, 0.2)
				spawnSpherePulse(center, MIMIC_VOID, 9, 1, 0.22, 0.3)
				spawnRing(CFrame.new(ground + Vector3.new(0, 0.3, 0)), MIMIC_BLUE, 1.5, 14, 0.35, 0.4)
				spawnRing(CFrame.new(center) * CFrame.Angles(math.rad(90), 0, 0), MIMIC_ICE, 1, 9, 0.22, 0.3)
				AnimeVFX.Play("Pull", center, { Color = MIMIC_BLUE, Scale = 0.9 })
				AnimeVFX.Play("SmallHit", center, { Color = MIMIC_ICE })
				CameraFeelController.AddTrauma(0.22 * nearness(pos, 60))
			end
			-- The new body sheds what is left: dark smoke and embers (beast) or blue static.
			local nowRoot = if plr ~= nil and plr.Character ~= nil then plr.Character:FindFirstChild("HumanoidRootPart") else nil
			if nowRoot ~= nil and nowRoot:IsA("BasePart") then
				local att = Instance.new("Attachment")
				att.Name = "MimicShedVFX"
				att.Parent = nowRoot
				local smoke = Instance.new("ParticleEmitter")
				smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
				smoke.Color = ColorSequence.new(MIMIC_VOID)
				smoke.LightEmission = 0
				smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) })
				smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, toH * 0.18), NumberSequenceKeypoint.new(1, toH * 0.35) })
				smoke.Lifetime = NumberRange.new(0.8, 1.2)
				smoke.Speed = NumberRange.new(3, 6)
				smoke.SpreadAngle = Vector2.new(70, 70)
				smoke.Acceleration = Vector3.new(0, 5, 0)
				smoke.Rate = if low then 10 else 26
				smoke.Parent = att
				local sparks = Instance.new("ParticleEmitter")
				sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
				sparks.Color = ColorSequence.new(rim)
				sparks.LightEmission = 1
				sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0) })
				sparks.Lifetime = NumberRange.new(0.5, 0.9)
				sparks.Speed = NumberRange.new(4, 9)
				sparks.SpreadAngle = Vector2.new(180, 180)
				sparks.Acceleration = Vector3.new(0, 6, 0)
				sparks.Rate = if low then 8 else 22
				sparks.Parent = att
				task.delay(if toBeast then 1.3 else 0.7, function()
					smoke.Enabled = false
					sparks.Enabled = false
				end)
				Debris:AddItem(att, 2.6)
			end
		end

		-- The silhouette fades off the new body.
		local a = math.clamp((t - swapAt) / fadeOut, 0, 1)
		if h ~= nil then
			h.FillTransparency = 0.05 + 0.95 * a
			h.OutlineTransparency = a
		end
		if a >= 1 then
			if conn ~= nil then
				conn:Disconnect()
			end
			if h ~= nil then
				h:Destroy()
			end
		end
	end)
	-- Safety net if the Heartbeat loop never reaches its end (caster left, etc.).
	task.delay(dur + 3, function()
		if conn ~= nil and conn.Connected then
			conn:Disconnect()
		end
		if shroud ~= nil then
			shroud:Destroy()
		end
		for _, inst in { cocoon :: Instance, glow } do
			if inst.Parent ~= nil then
				inst:Destroy()
			end
		end
		for _, r in rocks do
			if r.Part.Parent ~= nil then
				r.Part:Destroy()
			end
		end
	end)
end

-- 4. Spin Jump / Spin Dash / Crimson Spin: a spin-ball of swirling wind wheels around the curled
-- body (AnimeVFX "SpinVortex", Creator Store pack 138274836177012), a launch burst, and for
-- Classic.EXE a dark smoke layer under the crimson. Falls back to a ground ring if the
-- templates are missing.
local function vfxSpinBallAura(data: { [string]: any }?, defaultColor: Color3, defaultDur: number, corrupted: boolean?)
	local uid = if data and type(data.UserId) == "number" then data.UserId else 0
	local col = if data and typeof(data.Color) == "Color3" then data.Color else defaultColor
	local dur = if data and type(data.Duration) == "number" then math.clamp(data.Duration, 0.2, 6) else defaultDur
	local _, root = getPlayerRoot(uid)
	if root == nil then
		return
	end
	-- Classic.EXE's Spin Jump arrives crimson (the server picks the colour per character)
	local crimson = col.R > 0.75 and col.G < 0.3 and col.B < 0.35
	if not AnimeVFX.Has("SpinVortex") then
		spawnRing(CFrame.new(root.Position - Vector3.new(0, 2.0, 0)), col, 1.2, 7.5, 0.28, 0.34)
		return
	end
	AnimeVFX.Play("SpinBurst", root.CFrame, { Color = col, Scale = 0.9 })
	local stops = {
		AnimeVFX.Attach("SpinVortex", root, { Color = col, Scale = 0.85 }),
	}
	if (corrupted or crimson) and not isLowVFX() then
		table.insert(stops, AnimeVFX.Attach("SpinVortex", root, {
			Color = Color3.fromRGB(16, 4, 8),
			Dark = true,
			Scale = 1.05,
			Amount = 0.5,
			Skip = { "Crackle", "WindRing", "Swirl1", "Swirl2", "Swirl3" }, -- only the camera-facing swirl
		}))
	end
	task.delay(dur, function()
		for _, stop in stops do
			stop()
		end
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
		vfxSpinBallAura(data, Color3.fromRGB(238, 28, 48), 2.2, true)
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
