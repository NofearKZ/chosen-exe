--!strict
--[[
	GreenHillWorldController (client)
	Brings the Green Hill Zone arena to life at 60 FPS with zero network jitter:
	  1) Classic Sonic Green Hill suspension bridge sag physics:
	     When any player steps onto or lands on a SkyBridge_*, the wooden logs, smooth
	     colliders, fence posts, ropes, and bridge boost pads realistically flex downward
	     under their feet with spring-damper bounce (deepest near center, rigid at cliff
	     anchor posts), and spring back smoothly when stepped off.
	  2) Eerie night-wind sway on collapsed/hanging bridge tails (SkyBridge_South BrokenTail).
	  3) Classic Sonic 1 Green Hill flower animation on all Sunflowers & Purple 6-petal
	     flowers: rhythmic up-down bobbing + snappy eased head rotation on every up-down beat,
	     with stem squash/stretch and lively leaf tilt.
	  4) Floating Green Hill islands (FloatingPlatform_*): gentle hover bobbing in idle +
	     spring-damper landing dip & subtle tilt when players land or stand on top.
	  5) Breakable Ring Monitor CRT static flicker + Broken Checkpoints + Corrupted Goal Posts.
]]

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local STAR_POST_SFX = (GameConfigs.Audio.Sfx :: { [string]: string }).GH_StarPost or "rbxassetid://140207476686730"
local GOAL_POST_SFX = (GameConfigs.Audio.Sfx :: { [string]: string }).GH_GoalPost or "rbxassetid://96848780146838"
local STAR_POST_PITCH = 0.68 -- eerie lowered pitch for broken Green Hill Star Posts
local GOAL_POST_SURVIVOR_PITCH = 1.0 -- normal pitch when a Survivor passes a Goal Post
local GOAL_POST_KILLER_PITCH = 0.64 -- lowered ominous pitch when the Killer passes a Goal Post

local function getSfxBus(): SoundGroup?
	local master = SoundService:FindFirstChild("Master")
	if master ~= nil then
		local sfx = master:FindFirstChild("SFX")
		if sfx ~= nil and sfx:IsA("SoundGroup") then
			return sfx
		end
	end
	local direct = SoundService:FindFirstChild("SFX")
	return if direct ~= nil and direct:IsA("SoundGroup") then direct else nil
end

local function playProp3D(soundId: string, position: Vector3, volume: number, speed: number, maxDist: number)
	if soundId == "" then
		return
	end
	local anchor = Instance.new("Part")
	anchor.Name = "GHPropSFX"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CastShadow = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 0.2
	anchor.Position = position
	anchor.Parent = workspace.CurrentCamera

	local snd = Instance.new("Sound")
	snd.SoundId = soundId
	snd.Volume = volume
	snd.PlaybackSpeed = speed
	snd.RollOffMode = Enum.RollOffMode.InverseTapered
	snd.RollOffMinDistance = 10
	snd.RollOffMaxDistance = maxDist
	snd.SoundGroup = getSfxBus()
	snd.Parent = anchor
	snd:Play()
	Debris:AddItem(anchor, 4)
end

local GreenHillWorldController = {}

local FLOWER_CULL_DIST = 260
local BRIDGE_CULL_DIST = 340
local PLATFORM_CULL_DIST = 340
local PROP_CULL_DIST = 260
local MONITOR_CULL_DIST = 180
local BRIDGE_STIFFNESS = 68
local BRIDGE_DAMPING = 9.5
local PLATFORM_STIFFNESS = 56
local PLATFORM_DAMPING = 8.0
local RESCAN_INTERVAL = 0.5

-- Classic Sonic Green Hill flower rhythm: ~1.55 half-beats/sec (up -> spin, down -> spin!)
local FLOWER_BEAT_RATE = 1.65

type FlexPart = {
	Part: BasePart,
	BaseCF: CFrame,
	U: number,
}

type RopeSeg = {
	Part: BasePart,
	U0: number,
	U1: number,
	SideX: number,
	BaseY: number,
	RestS0: number,
	RestS1: number,
	Diam: number,
}

type BoostRig = {
	Root: BasePart,
	BaseCF: CFrame,
	U: number,
	Children: { { Part: BasePart, RelCF: CFrame } },
}

type TailPart = {
	Part: BasePart,
	BaseCF: CFrame,
	SwayWeight: number,
}

type BridgeRig = {
	Model: Model,
	OriginCF: CFrame,
	StartPt: Vector3,
	FwdDir: Vector3,
	RightDir: Vector3,
	SpanLen: number,
	Width: number,
	SagMax: number,
	MidPt: Vector3,
	Logs: { FlexPart },
	Colliders: { FlexPart },
	Posts: { FlexPart },
	Ropes: { RopeSeg },
	BoostPad: BoostRig?,
	-- Spring-damper state for active depression
	SagDepth: number,
	SagVel: number,
	SagU: number,
	TiltRad: number,
	WasOccupied: boolean,
	DirtyRest: boolean,
	-- Optional collapsed hanging tail (SkyBridge_South)
	TailPivot: Vector3?,
	TailRight: Vector3?,
	TailParts: { TailPart },
}

type FlowerHeadPiece = {
	Part: BasePart,
	RelCF: CFrame,
}

type FlowerLeafPiece = {
	Part: BasePart,
	BaseCF: CFrame,
	Side: number,
}

type FlowerRig = {
	Model: Model,
	AnchorPos: Vector3,
	HeadPivotCF: CFrame,
	HeadPieces: { FlowerHeadPiece },
	Stem: BasePart?,
	StemBaseCF: CFrame,
	StemBaseLen: number,
	Leaves: { FlowerLeafPiece },
	PhaseOffset: number,
	StepAngle: number, -- rad per up/down beat (45 deg sunflower, 60 deg 6-petal purple)
	BobAmp: number,
}

type PlatformPiece = {
	Part: BasePart,
	RelCF: CFrame,
}

type PlatformRig = {
	Model: Model,
	BaseCF: CFrame,
	AnchorPos: Vector3,
	HalfX: number,
	HalfZ: number,
	DipMax: number,
	HoverAmp: number,
	PhaseOffset: number,
	Pieces: { PlatformPiece },
	DipDepth: number,
	DipVel: number,
	PitchRad: number,
	RollRad: number,
	WasOccupied: boolean,
}

type PhysicalHeadPiece = {
	Part: BasePart,
	RelCF: CFrame, -- relative to SignBoard CFrame
}

type GoalPostRig = {
	Model: Model,
	AnchorPos: Vector3,
	SignPivotCF: CFrame,
	SignBoard: BasePart?,
	Pieces: { PlatformPiece },
	BgFrame: Frame?,
	Viewport: ViewportFrame?,
	FallbackImg: ImageLabel?,
	StaticOverlay: ImageLabel?,
	PhysicalHeadModel: Model?,
	PhysicalHeadPieces: { PhysicalHeadPiece },
	ShownUserId: number,
	ShownWasKiller: boolean?,
	CurrentAngle: number,
	TargetAngle: number,
	SpinVel: number,
	LastSoundAt: number,
	Phase: number,
}

type CheckpointRig = {
	Model: Model,
	AnchorPos: Vector3,
	HeadPivotCF: CFrame?,
	Pieces: { PlatformPiece },
	Bulb: BasePart?,
	BulbLight: PointLight?,
	Sparks: ParticleEmitter?,
	IsSnapped: boolean,
	Phase: number,
	Activated: boolean,
	SpinAngle: number,
	TargetSpin: number,
	SpinVel: number,
	ActivatedAt: number,
}

type RingMonitorVisualRig = {
	Model: Model,
	AnchorPos: Vector3,
	StaticOverlays: { ImageLabel },
	Guis: { SurfaceGui },
}

local started = false
local bridges: { BridgeRig } = {}
local seenBridges: { [Instance]: boolean } = {}
local flowers: { FlowerRig } = {}
local seenFlowers: { [Instance]: boolean } = {}
local platforms: { PlatformRig } = {}
local seenPlatforms: { [Instance]: boolean } = {}
local goalPosts: { GoalPostRig } = {}
local seenGoalPosts: { [Instance]: boolean } = {}
local checkpoints: { CheckpointRig } = {}
local seenCheckpoints: { [Instance]: boolean } = {}
local ringMonitors: { RingMonitorVisualRig } = {}
local seenMonitors: { [Instance]: boolean } = {}

--------------------------------------------------------------------------------
-- Discovery (incremental so streamed-in Arena parts bind automatically)
--------------------------------------------------------------------------------

local function collectBridge(model: Model)
	if seenBridges[model] then
		return
	end
	local root = model:FindFirstChild("GreenHillBridge")
	if root == nil then
		return
	end
	local startPt = model:GetAttribute("BridgeStart")
	local endPt = model:GetAttribute("BridgeEnd")
	local rightDir = model:GetAttribute("BridgeRight")
	local spanLen = model:GetAttribute("BridgeSpanLen")
	local width = model:GetAttribute("BridgeWidth")
	local sagMax = model:GetAttribute("BridgeSagMax")
	if typeof(startPt) ~= "Vector3" or typeof(endPt) ~= "Vector3" or type(spanLen) ~= "number" or spanLen < 4 then
		return
	end

	local logsF = root:FindFirstChild("Logs")
	local colsF = root:FindFirstChild("Colliders")
	if logsF == nil or colsF == nil or #logsF:GetChildren() < 4 or #colsF:GetChildren() < 4 then
		-- Wait until StreamingEnabled finishes replicating bridge logs & colliders before locking in!
		return
	end
	if model:GetAttribute("BridgeIsBroken") == true then
		local tf = root:FindFirstChild("BrokenTail")
		if tf == nil or #tf:GetChildren() < 4 then
			return
		end
	end

	seenBridges[model] = true
	local fwdDir = (endPt - startPt).Unit
	local rightV: Vector3 = if typeof(rightDir) == "Vector3" then rightDir.Unit else fwdDir:Cross(Vector3.yAxis).Unit
	local upV = rightV:Cross(fwdDir).Unit
	local originCF = CFrame.fromMatrix(startPt, rightV, upV, -fwdDir)

	local rig: BridgeRig = {
		Model = model,
		OriginCF = originCF,
		StartPt = startPt,
		FwdDir = fwdDir,
		RightDir = rightV,
		SpanLen = spanLen,
		Width = if type(width) == "number" then width else 11.5,
		SagMax = if type(sagMax) == "number" then sagMax else 2.2,
		MidPt = (startPt + endPt) * 0.5,
		Logs = {},
		Colliders = {},
		Posts = {},
		Ropes = {},
		BoostPad = nil,
		SagDepth = 0,
		SagVel = 0,
		SagU = 0.5,
		TiltRad = 0,
		WasOccupied = false,
		DirtyRest = false,
		TailPivot = nil,
		TailRight = nil,
		TailParts = {},
	}

	local function loadFlex(folderName: string, dest: { FlexPart })
		local f = root:FindFirstChild(folderName)
		if f == nil then
			return
		end
		for _, ch in f:GetChildren() do
			if ch:IsA("BasePart") then
				local bcf = ch:GetAttribute("BaseCF")
				local u = ch:GetAttribute("U")
				if typeof(bcf) == "CFrame" and type(u) == "number" then
					table.insert(dest, { Part = ch, BaseCF = bcf, U = u })
				end
			end
		end
	end

	loadFlex("Logs", rig.Logs)
	loadFlex("Colliders", rig.Colliders)
	loadFlex("Posts", rig.Posts)

	local ropesFolder = root:FindFirstChild("Ropes")
	if ropesFolder ~= nil then
		for _, ch in ropesFolder:GetChildren() do
			if ch:IsA("BasePart") then
				local u0 = ch:GetAttribute("U0")
				local u1 = ch:GetAttribute("U1")
				local sx = ch:GetAttribute("SideX")
				local by = ch:GetAttribute("BaseY")
				local s0 = ch:GetAttribute("RestS0")
				local s1 = ch:GetAttribute("RestS1")
				local diam = ch:GetAttribute("Diam")
				if type(u0) == "number" and type(u1) == "number" and type(sx) == "number" and type(by) == "number" then
					table.insert(rig.Ropes, {
						Part = ch,
						U0 = u0,
						U1 = u1,
						SideX = sx,
						BaseY = by,
						RestS0 = if type(s0) == "number" then s0 else 0,
						RestS1 = if type(s1) == "number" then s1 else 0,
						Diam = if type(diam) == "number" then diam else 0.32,
					})
				end
			end
		end
	end

	-- Bind matching BoostPad if tagged onto this bridge
	local pads = workspace:FindFirstChild("BoostPads")
	if pads ~= nil then
		local pad = pads:FindFirstChild("Boost_" .. model.Name)
		if pad ~= nil and pad:IsA("BasePart") and pad:GetAttribute("BridgeModel") == model.Name then
			local bcf = pad:GetAttribute("BridgeBaseCF")
			local bu = pad:GetAttribute("BridgeU")
			if typeof(bcf) == "CFrame" and type(bu) == "number" then
				local children = {}
				for _, d in pad:GetDescendants() do
					if d:IsA("BasePart") then
						table.insert(children, { Part = d, RelCF = bcf:ToObjectSpace(d.CFrame) })
					end
				end
				rig.BoostPad = {
					Root = pad,
					BaseCF = bcf,
					U = bu,
					Children = children,
				}
			end
		end
	end

	-- Bind collapsed hanging tail if present (SkyBridge_South)
	local tailFolder = root:FindFirstChild("BrokenTail")
	if tailFolder ~= nil then
		local piv = tailFolder:GetAttribute("PivotPos")
		local tRight = tailFolder:GetAttribute("TailRight")
		if typeof(piv) == "Vector3" and typeof(tRight) == "Vector3" then
			rig.TailPivot = piv
			rig.TailRight = tRight.Unit
			for _, ch in tailFolder:GetChildren() do
				if ch:IsA("BasePart") then
					local bcf = ch:GetAttribute("BaseCF")
					local sw = ch:GetAttribute("SwayWeight")
					if typeof(bcf) == "CFrame" and type(sw) == "number" then
						table.insert(rig.TailParts, { Part = ch, BaseCF = bcf, SwayWeight = sw })
					end
				end
			end
		end
	end

	table.insert(bridges, rig)
end

local function collectFlower(model: Model)
	if seenFlowers[model] then
		return
	end
	local isSun = string.sub(model.Name, 1, 13) == "GH_Sunflower_"
	local isPurp = string.sub(model.Name, 1, 16) == "GH_PurpleFlower_"
	if not isSun and not isPurp then
		return
	end

	local centerPart: BasePart? = nil
	if isSun then
		local cd = model:FindFirstChild("CenterDisc")
		if cd ~= nil and cd:IsA("BasePart") then
			centerPart = cd
		end
	else
		local lc = model:FindFirstChild("LimeCenter")
		if lc ~= nil and lc:IsA("BasePart") then
			centerPart = lc
		end
	end
	if centerPart == nil then
		return
	end

	seenFlowers[model] = true

	-- Note: CenterDisc & LimeCenter cylinders are rotated Y by 90 deg so their X-axis is the flower face normal!
	-- Build clean HeadPivotCF where +Z is the flower face normal (so CFrame.Angles(0, 0, spin) spins petals cleanly in-plane!)
	local headAxis = centerPart.CFrame.RightVector -- Cylinder's X-axis points straight out of the flower face!
	local headUp = centerPart.CFrame.UpVector
	local headRight = headUp:Cross(headAxis).Unit
	local headPivotCF = CFrame.fromMatrix(centerPart.Position, headRight, headUp, headAxis)

	local headPieces: { FlowerHeadPiece } = {}
	local leaves: { FlowerLeafPiece } = {}
	local stem: BasePart? = nil
	local stemBaseCF = CFrame.new()
	local stemBaseLen = 6

	for _, ch in model:GetChildren() do
		if not ch:IsA("BasePart") then
			continue
		end
		local n = ch.Name
		if n == "Stem" then
			stem = ch
			stemBaseCF = ch.CFrame
			stemBaseLen = ch.Size.X -- Cylinder length is Size.X
		elseif string.sub(n, 1, 5) == "Leaf_" or string.sub(n, 1, 10) == "SpikyLeaf_" then
			local side = if string.find(n, "-1", 1, true) ~= nil then -1 else 1
			table.insert(leaves, { Part = ch, BaseCF = ch.CFrame, Side = side })
		else
			-- All petal & center parts belong to the spinning bobbing flower head!
			table.insert(headPieces, {
				Part = ch,
				RelCF = headPivotCF:ToObjectSpace(ch.CFrame),
			})
		end
	end

	if #headPieces == 0 then
		return
	end

	-- Gentle deterministic spatial phase so nearby flowers feel lively yet harmonious
	local pos = centerPart.Position
	local phaseOffset = ((math.floor(pos.X * 0.04) + math.floor(pos.Z * 0.04)) % 4) * 0.18

	table.insert(flowers, {
		Model = model,
		AnchorPos = pos,
		HeadPivotCF = headPivotCF,
		HeadPieces = headPieces,
		Stem = stem,
		StemBaseCF = stemBaseCF,
		StemBaseLen = stemBaseLen,
		Leaves = leaves,
		PhaseOffset = phaseOffset,
		StepAngle = if isSun then math.rad(45) else math.rad(60),
		BobAmp = if isSun then 0.56 else 0.46,
	})
end

local function collectFloatingPlatform(model: Model)
	if seenPlatforms[model] or model:GetAttribute("IsFloatingPlatform") ~= true then
		return
	end
	local baseCF = model:GetAttribute("FloatingBaseCF")
	local halfX = model:GetAttribute("PlatformHalfX")
	local halfZ = model:GetAttribute("PlatformHalfZ")
	if typeof(baseCF) ~= "CFrame" or type(halfX) ~= "number" or type(halfZ) ~= "number" then
		return
	end
	local pieces: { PlatformPiece } = {}
	for _, desc in model:GetDescendants() do
		if desc:IsA("BasePart") then
			local relCF = desc:GetAttribute("RelCF")
			if typeof(relCF) == "CFrame" then
				table.insert(pieces, { Part = desc, RelCF = relCF })
			end
		end
	end
	if #pieces < 4 then
		return
	end
	seenPlatforms[model] = true
	local dipMax = model:GetAttribute("DipMax")
	local hoverAmp = model:GetAttribute("HoverAmp")
	local phase = model:GetAttribute("PhaseOffset")
	table.insert(platforms, {
		Model = model,
		BaseCF = baseCF,
		AnchorPos = baseCF.Position,
		HalfX = halfX,
		HalfZ = halfZ,
		DipMax = if type(dipMax) == "number" then dipMax else 2.15,
		HoverAmp = if type(hoverAmp) == "number" then hoverAmp else 0.34,
		PhaseOffset = if type(phase) == "number" then phase else 0,
		Pieces = pieces,
		DipDepth = 0,
		DipVel = 0,
		PitchRad = 0,
		RollRad = 0,
		WasOccupied = false,
	})
end

local function collectGoalPost(model: Model)
	if seenGoalPosts[model] then
		return
	end
	local piv = model:GetAttribute("SignPivotCF")
	if typeof(piv) ~= "CFrame" then
		return
	end
	local pieces: { PlatformPiece } = {}
	local bgFrame: Frame? = nil
	local vp: ViewportFrame? = nil
	local fallbackImg: ImageLabel? = nil
	local staticOv: ImageLabel? = nil
	local signBoard: BasePart? = nil
	local signGui: SurfaceGui? = nil
	for _, desc in model:GetDescendants() do
		if desc:IsA("BasePart") then
			local rel = desc:GetAttribute("RelCF")
			if typeof(rel) == "CFrame" then
				table.insert(pieces, { Part = desc, RelCF = rel })
			end
			if desc.Name == "SignBoard" then
				signBoard = desc
			end
		elseif desc:IsA("SurfaceGui") and desc.Name == "GoalSignGui" then
			signGui = desc
		elseif desc:IsA("ViewportFrame") and desc.Name == "HeadViewport" then
			vp = desc
		elseif desc:IsA("Frame") and desc.Name == "PortraitBg" then
			bgFrame = desc
		elseif desc:IsA("ImageLabel") and desc.Name == "FallbackPortrait" then
			fallbackImg = desc
		elseif desc:IsA("ImageLabel") and desc.Name == "PortraitStatic" then
			staticOv = desc
		end
	end
	if #pieces == 0 then
		return
	end
	-- CRITICAL: ViewportFrames inside SurfaceGuis ONLY render in Roblox when the SurfaceGui
	-- lives in LocalPlayer.PlayerGui with Adornee = SignBoard!
	if signGui ~= nil and signBoard ~= nil then
		local lp = Players.LocalPlayer
		local pgui = if lp ~= nil then lp:FindFirstChildOfClass("PlayerGui") else nil
		if pgui ~= nil then
			signGui.Adornee = signBoard
			signGui.ResetOnSpawn = false
			signGui.Parent = pgui
		end
	end
	seenGoalPosts[model] = true
	local phase = model:GetAttribute("Phase")
	table.insert(goalPosts, {
		Model = model,
		AnchorPos = piv.Position,
		SignPivotCF = piv,
		SignBoard = signBoard,
		Pieces = pieces,
		BgFrame = bgFrame,
		Viewport = vp,
		FallbackImg = fallbackImg,
		StaticOverlay = staticOv,
		PhysicalHeadModel = nil,
		PhysicalHeadPieces = {},
		ShownUserId = 0,
		ShownWasKiller = nil,
		CurrentAngle = 0,
		TargetAngle = 0,
		SpinVel = 0,
		LastSoundAt = 0,
		Phase = if type(phase) == "number" then phase else 0,
	})
end

local function collectCheckpoint(model: Model)
	if seenCheckpoints[model] then
		return
	end
	local isSnapped = model:GetAttribute("IsSnapped") == true
	local piv = model:GetAttribute("HeadPivotCF")
	local anchor = if typeof(piv) == "CFrame" then piv.Position else model:GetPivot().Position
	local pieces: { PlatformPiece } = {}
	local bulb: BasePart? = nil
	local bulbLight: PointLight? = nil
	local sparks: ParticleEmitter? = nil
	for _, desc in model:GetDescendants() do
		if desc:IsA("BasePart") then
			local rel = desc:GetAttribute("RelCF")
			if typeof(rel) == "CFrame" then
				table.insert(pieces, { Part = desc, RelCF = rel })
			end
			if desc.Name == "HeadBulb" then
				bulb = desc
				local pl = desc:FindFirstChildOfClass("PointLight")
				if pl ~= nil then
					bulbLight = pl
				end
				local existingPe = desc:FindFirstChild("StarPostSparks")
				if existingPe ~= nil and existingPe:IsA("ParticleEmitter") then
					sparks = existingPe
				else
					local pe = Instance.new("ParticleEmitter")
					pe.Name = "StarPostSparks"
					pe.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 245, 160)),
						ColorSequenceKeypoint.new(0.45, Color3.fromRGB(85, 210, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 120, 255)),
					})
					pe.LightEmission = 1
					pe.Size = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0.35),
						NumberSequenceKeypoint.new(0.5, 0.22),
						NumberSequenceKeypoint.new(1, 0),
					})
					pe.Lifetime = NumberRange.new(0.45, 0.95)
					pe.Speed = NumberRange.new(6, 15)
					pe.Acceleration = Vector3.new(0, -14, 0)
					pe.SpreadAngle = Vector2.new(180, 180)
					pe.Rate = 0
					pe.Parent = desc
					sparks = pe
				end
			end
		end
	end
	seenCheckpoints[model] = true
	local phase = model:GetAttribute("Phase")
	table.insert(checkpoints, {
		Model = model,
		AnchorPos = anchor,
		HeadPivotCF = if typeof(piv) == "CFrame" then piv else nil,
		Pieces = pieces,
		Bulb = bulb,
		BulbLight = bulbLight,
		Sparks = sparks,
		IsSnapped = isSnapped,
		Phase = if type(phase) == "number" then phase else 0,
		Activated = false,
		SpinAngle = 0,
		TargetSpin = 0,
		SpinVel = 0,
		ActivatedAt = 0,
	})
end

local function collectMonitorVisual(model: Model)
	if seenMonitors[model] then
		return
	end
	local intact = model:FindFirstChild("IntactVisual")
	if intact == nil then
		return
	end
	local overlays: { ImageLabel } = {}
	local guis: { SurfaceGui } = {}
	for _, desc in intact:GetDescendants() do
		if desc:IsA("SurfaceGui") then
			table.insert(guis, desc)
			local st = desc:FindFirstChild("StaticOverlay")
			if st ~= nil and st:IsA("ImageLabel") then
				table.insert(overlays, st)
			end
		end
	end
	if #guis == 0 then
		return
	end
	seenMonitors[model] = true
	table.insert(ringMonitors, {
		Model = model,
		AnchorPos = model:GetPivot().Position,
		StaticOverlays = overlays,
		Guis = guis,
	})
end

local function scanWorld()
	local av = workspace:FindFirstChild("ArenaVerticality")
	if av ~= nil then
		for _, m in av:GetChildren() do
			if m:IsA("Model") then
				if string.sub(m.Name, 1, 10) == "SkyBridge_" then
					collectBridge(m)
				elseif string.sub(m.Name, 1, 17) == "FloatingPlatform_" then
					collectFloatingPlatform(m)
				end
			end
		end
	end
	local dressing = workspace:FindFirstChild("ArenaDressing")
	if dressing ~= nil then
		local flora = dressing:FindFirstChild("GreenHillFlora")
		if flora ~= nil then
			for _, m in flora:GetChildren() do
				if m:IsA("Model") then
					collectFlower(m)
				end
			end
		end
		local props = dressing:FindFirstChild("GreenHillProps")
		if props ~= nil then
			for _, m in props:GetChildren() do
				if m:IsA("Model") then
					if string.sub(m.Name, 1, 9) == "GoalPost_" then
						collectGoalPost(m)
					elseif string.sub(m.Name, 1, 17) == "BrokenCheckpoint_" then
						collectCheckpoint(m)
					end
				end
			end
		end
	end
	local rms = workspace:FindFirstChild("RingMonitors")
	if rms ~= nil then
		for _, m in rms:GetChildren() do
			if m:IsA("Model") then
				collectMonitorVisual(m)
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Per-frame updates
--------------------------------------------------------------------------------

-- Classic Sonic Green Hill tent-sine sag curve: peaks cleanly at uPeak, exact 0 at u=0 and u=1!
local function sagAt(u: number, uPeak: number, depth: number): number
	if depth <= 0.001 then
		return 0
	end
	local clampedPeak = math.clamp(uPeak, 0.06, 0.94)
	local tent = if u <= clampedPeak then (u / clampedPeak) else ((1 - u) / (1 - clampedPeak))
	-- Blend tent with sine bell so nearby logs bend organically without a sharp crease
	local smooth = math.sin(math.clamp(tent, 0, 1) * math.pi * 0.5)
	return -depth * smooth
end

local function updateBridge(rig: BridgeRig, dt: number, now: number, camPos: Vector3)
	if rig.Model.Parent == nil then
		return
	end
	if (camPos - rig.MidPt).Magnitude > BRIDGE_CULL_DIST then
		return
	end

	-- 1) Detect all players currently standing on or landing on this bridge span
	local maxWeight = 0
	local weightedU = 0
	local weightedX = 0
	local totalW = 0
	local landingImpulse = 0

	for _, plr in Players:GetPlayers() do
		local char = plr.Character
		if char == nil then
			continue
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp == nil or not hrp:IsA("BasePart") then
			continue
		end
		local rel = rig.OriginCF:PointToObjectSpace(hrp.Position)
		-- In OriginCF, forward along span is -Z (from 0 to -SpanLen)
		local distAlong = -rel.Z
		if distAlong >= -1.0 and distAlong <= rig.SpanLen + 1.0 and math.abs(rel.X) <= rig.Width * 0.62 then
			-- Allow vertical tolerance for player standing on top of sagged deck (~2..7 studs above span line)
			if rel.Y >= -4.5 and rel.Y <= 7.5 then
				local u = math.clamp(distAlong / rig.SpanLen, 0.04, 0.96)
				local spanFactor = math.sin(u * math.pi) -- 0 at cliff ends, 1 at bridge center
				-- Smoothly fade weight if slightly jumping just above bridge
				local hFactor = 1 - math.clamp((rel.Y - 4.2) / 3.3, 0, 1)
				local w = spanFactor * hFactor
				if w > 0.01 then
					if w > maxWeight then
						maxWeight = w
					end
					weightedU += u * w
					weightedX += rel.X * w
					totalW += w
					-- Extra bounce impulse when landing onto the bridge from above!
					if not rig.WasOccupied and hrp.AssemblyLinearVelocity.Y < -8 then
						landingImpulse = math.max(landingImpulse, math.min(9, -hrp.AssemblyLinearVelocity.Y * 0.25))
					end
				end
			end
		end
	end

	local occupied = totalW > 0.02
	local targetSag = 0
	local targetTilt = 0
	if occupied then
		local avgU = weightedU / totalW
		local avgX = weightedX / totalW
		-- Multiple players weigh the bridge down even more (clamped safely)
		local massScale = math.min(1.32, 0.92 + totalW * 0.22)
		targetSag = rig.SagMax * maxWeight * massScale
		rig.SagU += (avgU - rig.SagU) * math.min(1, dt * 10)
		targetTilt = math.clamp((avgX / (rig.Width * 0.5)) * math.rad(4.2), -math.rad(4.5), math.rad(4.5))
		if landingImpulse > 0 then
			rig.SagVel += landingImpulse
		end
	end
	rig.WasOccupied = occupied

	-- Spring-damper integration for elastic suspension bridge bounce!
	local force = (targetSag - rig.SagDepth) * BRIDGE_STIFFNESS - rig.SagVel * BRIDGE_DAMPING
	rig.SagVel += force * dt
	rig.SagDepth = math.clamp(rig.SagDepth + rig.SagVel * dt, -0.35, rig.SagMax * 1.55)
	rig.TiltRad += (targetTilt - rig.TiltRad) * math.min(1, dt * 8)

	local isMoving = math.abs(rig.SagDepth) > 0.004 or math.abs(rig.SagVel) > 0.01 or math.abs(rig.TiltRad) > 0.002
	if isMoving or rig.DirtyRest then
		rig.DirtyRest = isMoving
		local activeDepth = if isMoving then rig.SagDepth else 0
		local activeTilt = if isMoving then rig.TiltRad else 0
		local uPeak = rig.SagU

		-- Apply sag + subtle lateral roll tilt to wooden Logs (world-Y offset so rotated cylinders always dip straight down!)
		for _, item in rig.Logs do
			local dy = sagAt(item.U, uPeak, activeDepth)
			local tilt = activeTilt * math.sin(item.U * math.pi)
			item.Part.CFrame = CFrame.new(item.BaseCF.Position + Vector3.new(0, dy, 0)) * item.BaseCF.Rotation * CFrame.Angles(0, 0, -tilt)
		end
		-- Apply identical sag to smooth invisible Colliders so player physically dips with the bridge!
		for _, item in rig.Colliders do
			local dy = sagAt(item.U, uPeak, activeDepth)
			item.Part.CFrame = CFrame.new(item.BaseCF.Position + Vector3.new(0, dy, 0)) * item.BaseCF.Rotation
		end
		-- Apply sag to intermediate fence posts & golden finials (world-Y offset handles rotated post cylinders cleanly!)
		for _, item in rig.Posts do
			local dy = sagAt(item.U, uPeak, activeDepth)
			item.Part.CFrame = CFrame.new(item.BaseCF.Position + Vector3.new(0, dy, 0)) * item.BaseCF.Rotation
		end
		-- Re-stretch segmented suspension ropes smoothly between flexed bay points!
		for _, r in rig.Ropes do
			local dy0 = sagAt(r.U0, uPeak, activeDepth)
			local dy1 = sagAt(r.U1, uPeak, activeDepth)
			local p0 = (rig.OriginCF * CFrame.new(r.SideX, r.BaseY + r.RestS0 + dy0, -r.U0 * rig.SpanLen)).Position
			local p1 = (rig.OriginCF * CFrame.new(r.SideX, r.BaseY + r.RestS1 + dy1, -r.U1 * rig.SpanLen)).Position
			local segLen = (p1 - p0).Magnitude
			if segLen > 0.05 then
				r.Part.Size = Vector3.new(segLen + 0.15, r.Diam, r.Diam)
				r.Part.CFrame = CFrame.lookAt((p0 + p1) * 0.5, p1) * CFrame.Angles(0, math.pi * 0.5, 0)
			end
		end
		-- Ride bridge BoostPad smoothly on top of flexing logs!
		local bp = rig.BoostPad
		if bp ~= nil and bp.Root.Parent ~= nil then
			local dy = sagAt(bp.U, uPeak, activeDepth)
			local newPadCF = CFrame.new(bp.BaseCF.Position + Vector3.new(0, dy, 0)) * bp.BaseCF.Rotation
			bp.Root.CFrame = newPadCF
			for _, ch in bp.Children do
				if ch.Part.Parent ~= nil then
					ch.Part.CFrame = newPadCF * ch.RelCF
				end
			end
		end
	end

	-- 2) Gentle eerie wind sway on collapsed hanging bridge tail (SkyBridge_South!)
	if rig.TailPivot ~= nil and rig.TailRight ~= nil and #rig.TailParts > 0 then
		local pivot = rig.TailPivot
		local swayBase = math.sin(now * 1.15) * 0.042 + math.sin(now * 2.4 + 1.1) * 0.016
		local twistBase = math.sin(now * 0.82 + 0.7) * 0.022
		for _, tp in rig.TailParts do
			if tp.Part.Parent ~= nil then
				local ang = swayBase * tp.SwayWeight
				local twist = twistBase * tp.SwayWeight
				-- Rotate hanging plank around the snapped cliff break pivot!
				local offset = tp.BaseCF.Position - pivot
				local rotCF = CFrame.fromAxisAngle(rig.TailRight, ang) * CFrame.Angles(0, twist, 0)
				tp.Part.CFrame = CFrame.new(pivot + rotCF:VectorToWorldSpace(offset)) * (rotCF * tp.BaseCF.Rotation)
			end
		end
	end
end

local function updateFlowers(now: number, camPos: Vector3)
	for _, fl in flowers do
		if fl.Model.Parent == nil then
			continue
		end
		if (camPos - fl.AnchorPos).Magnitude > FLOWER_CULL_DIST then
			continue
		end

		-- Beat phase: each integer increment is one up-or-down bounce beat!
		local beatPhase = now * FLOWER_BEAT_RATE + fl.PhaseOffset
		local beatIdx = math.floor(beatPhase)
		local beatFrac = beatPhase - beatIdx

		-- Classic bouncy up-down motion (smooth sinusoidal groove synced to every beat!)
		-- beatIdx even = rising/high, odd = dipping/low -> math.sin(beatPhase * pi) peaks every half-cycle!
		local bobNorm = math.sin(beatPhase * math.pi)
		local bobY = bobNorm * fl.BobAmp

		-- Snappy classic Sonic flower head spin synchronized to EVERY up/down beat!
		-- Smoothstep concentrates the turn smoothly onto each beat transition (0 -> 1 per beat)
		local turnT = math.clamp((beatFrac - 0.12) / 0.76, 0, 1)
		local eased = turnT * turnT * (3 - 2 * turnT)
		local spinAngle = (beatIdx + eased) * fl.StepAngle

		-- Subtle lively head nod synced with bob
		local nodAngle = bobNorm * math.rad(5)
		local animatedHeadCF = (fl.HeadPivotCF + Vector3.new(0, bobY, 0)) * CFrame.Angles(nodAngle, 0, spinAngle)

		for _, piece in fl.HeadPieces do
			piece.Part.CFrame = animatedHeadCF * piece.RelCF
		end

		-- Gently stretch/compress stem so it stays anchored in the ground & joined to the bobbing flower head!
		if fl.Stem ~= nil then
			local newLen = math.max(1.0, fl.StemBaseLen + bobY)
			fl.Stem.Size = Vector3.new(newLen, fl.Stem.Size.Y, fl.Stem.Size.Z)
			fl.Stem.CFrame = fl.StemBaseCF + Vector3.new(0, bobY * 0.5, 0)
		end

		-- Playful leaf bounce in sync with up-down rhythm
		local leafTilt = bobNorm * math.rad(9)
		for _, lf in fl.Leaves do
			lf.Part.CFrame = (lf.BaseCF + Vector3.new(0, bobY * 0.42, 0)) * CFrame.Angles(0, 0, lf.Side * leafTilt)
		end
	end
end

local function updateFloatingPlatform(rig: PlatformRig, dt: number, now: number, camPos: Vector3)
	if rig.Model.Parent == nil then
		return
	end
	if (camPos - rig.AnchorPos).Magnitude > PLATFORM_CULL_DIST then
		return
	end

	local occupied = false
	local avgRelX = 0
	local avgRelZ = 0
	local count = 0
	local landingImpulse = 0

	for _, plr in Players:GetPlayers() do
		local char = plr.Character
		if char == nil then
			continue
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp == nil or not hrp:IsA("BasePart") then
			continue
		end
		local rel = rig.BaseCF:PointToObjectSpace(hrp.Position)
		if math.abs(rel.X) <= rig.HalfX + 1.1 and math.abs(rel.Z) <= rig.HalfZ + 1.1 and rel.Y >= -2.5 and rel.Y <= 7.0 then
			occupied = true
			avgRelX += rel.X
			avgRelZ += rel.Z
			count += 1
			if not rig.WasOccupied and hrp.AssemblyLinearVelocity.Y < -6 then
				landingImpulse = math.max(landingImpulse, math.clamp(-hrp.AssemblyLinearVelocity.Y * 0.28, 3.5, 10.5))
			end
		end
	end

	local targetDip = 0
	local targetPitch = 0
	local targetRoll = 0
	if occupied and count > 0 then
		local mx = avgRelX / count
		local mz = avgRelZ / count
		targetDip = rig.DipMax * math.min(1.25, 0.92 + count * 0.16)
		targetPitch = math.clamp((mz / rig.HalfZ) * math.rad(3.8), -math.rad(4), math.rad(4))
		targetRoll = math.clamp((mx / rig.HalfX) * math.rad(3.8), -math.rad(4), math.rad(4))
		if landingImpulse > 0 then
			rig.DipVel += landingImpulse
		end
	end
	rig.WasOccupied = occupied

	local force = (targetDip - rig.DipDepth) * PLATFORM_STIFFNESS - rig.DipVel * PLATFORM_DAMPING
	rig.DipVel += force * dt
	rig.DipDepth = math.clamp(rig.DipDepth + rig.DipVel * dt, -0.45, rig.DipMax * 1.55)
	rig.PitchRad += (targetPitch - rig.PitchRad) * math.min(1, dt * 8)
	rig.RollRad += (targetRoll - rig.RollRad) * math.min(1, dt * 8)

	local idleY = math.sin(now * 1.45 + rig.PhaseOffset) * rig.HoverAmp
	local newRootCF = CFrame.new(rig.BaseCF.Position + Vector3.new(0, idleY - rig.DipDepth, 0))
		* rig.BaseCF.Rotation
		* CFrame.Angles(rig.PitchRad, 0, -rig.RollRad)

	for _, piece in rig.Pieces do
		if piece.Part.Parent ~= nil then
			piece.Part.CFrame = newRootCF * piece.RelCF
		end
	end
end

local HEAD_ATTACHMENT_NAMES: { [string]: boolean } = {
	HatAttachment = true,
	HairAttachment = true,
	FaceFrontAttachment = true,
	FaceCenterAttachment = true,
}

local function clearPhysicalGoalHead(gp: GoalPostRig)
	if gp.PhysicalHeadModel ~= nil then
		gp.PhysicalHeadModel:Destroy()
		gp.PhysicalHeadModel = nil
	end
	table.clear(gp.PhysicalHeadPieces)
end

-- Mounts the character's ACTUAL physical 3D Head (+ Hair/Hat/Face Accessories) protruding out
-- of the front of SignBoard! Returns true if a clean physical 3D head was built, false for
-- single-mesh skinned Killer rigs (which fall back to the live 3D HeadViewport so no limbs clip).
local function buildPhysicalGoalHead(gp: GoalPostRig, char: Model): boolean
	clearPhysicalGoalHead(gp)
	local sb = gp.SignBoard
	if sb == nil then
		return false
	end
	local srcHead = char:FindFirstChild("Head")
	if srcHead == nil or not srcHead:IsA("BasePart") or srcHead.Transparency >= 0.9 then
		return false
	end

	local prevArch = char.Archivable
	char.Archivable = true
	local headCloneOk, headCloneRes = pcall(function()
		return srcHead:Clone()
	end)
	local accClones: { Accessory } = {}
	for _, child in char:GetChildren() do
		if child:IsA("Accessory") then
			local h = child:FindFirstChild("Handle")
			if h ~= nil and h:IsA("BasePart") then
				local isHeadAcc = false
				for _, att in h:GetChildren() do
					if att:IsA("Attachment") and HEAD_ATTACHMENT_NAMES[att.Name] then
						isHeadAcc = true
						break
					end
				end
				if isHeadAcc then
					local okA, resA = pcall(function()
						return child:Clone()
					end)
					if okA and resA ~= nil and resA:IsA("Accessory") then
						table.insert(accClones, resA)
					end
				end
			end
		end
	end
	char.Archivable = prevArch

	if not headCloneOk or headCloneRes == nil or not headCloneRes:IsA("BasePart") then
		for _, a in accClones do
			a:Destroy()
		end
		return false
	end

	local headModel = Instance.new("Model")
	headModel.Name = "PhysicalGoalHead"

	local scale = math.clamp(3.35 / math.max(srcHead.Size.Y, 1.0), 1.75, 2.55)
	local headBaseCF = srcHead.CFrame

	local function cleanAndScalePart(p: BasePart, srcWorldCF: CFrame)
		for _, d in p:GetDescendants() do
			if
				d:IsA("LuaSourceContainer")
				or d:IsA("Sound")
				or d:IsA("ForceField")
				or d:IsA("Highlight")
				or d:IsA("BillboardGui")
				or d:IsA("SurfaceGui")
				or d:IsA("ParticleEmitter")
				or d:IsA("Trail")
				or d:IsA("Beam")
				or d:IsA("JointInstance")
				or d:IsA("WeldConstraint")
				or d:IsA("Constraint")
			then
				d:Destroy()
			elseif d:IsA("SpecialMesh") then
				d.Scale = d.Scale * scale
				d.Offset = d.Offset * scale
			end
		end
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = true
		p.Size = p.Size * scale

		-- Relative CFrame in head-local space (scaled), mounted poking boldly forward out of SignBoard's Front (-Z)!
		local relToHead = headBaseCF:ToObjectSpace(srcWorldCF)
		local scaledPos = relToHead.Position * scale
		local scaledRel = CFrame.new(scaledPos) * relToHead.Rotation
		-- SignBoard NormalId.Front faces -Z (LookVector); place the 3D head centered on the board poking outward (-Z)!
		local mountCF = CFrame.new(0, -0.25, -0.95) * scaledRel
		table.insert(gp.PhysicalHeadPieces, { Part = p, RelCF = mountCF })
	end

	headCloneRes.Parent = headModel
	cleanAndScalePart(headCloneRes, headBaseCF)

	for _, acc in accClones do
		local srcAcc = char:FindFirstChild(acc.Name)
		local srcHandle = if srcAcc ~= nil then srcAcc:FindFirstChild("Handle") else nil
		local h = acc:FindFirstChild("Handle")
		if h ~= nil and h:IsA("BasePart") and srcHandle ~= nil and srcHandle:IsA("BasePart") then
			h.Parent = headModel
			cleanAndScalePart(h, srcHandle.CFrame)
		end
		acc:Destroy()
	end

	headModel.Parent = gp.Model
	gp.PhysicalHeadModel = headModel
	-- Snap immediately to current SignBoard orientation
	for _, hp in gp.PhysicalHeadPieces do
		hp.Part.CFrame = sb.CFrame * hp.RelCF
	end
	return true
end

local function setGoalPostPortrait(gp: GoalPostRig, targetPlayer: Player, isKiller: boolean)
	gp.ShownUserId = targetPlayer.UserId
	gp.ShownWasKiller = isKiller

	if gp.BgFrame ~= nil then
		gp.BgFrame.BackgroundColor3 = if isKiller
			then Color3.fromRGB(162, 18, 28)
			else Color3.fromRGB(252, 206, 20)
	end
	if gp.StaticOverlay ~= nil then
		gp.StaticOverlay.ImageTransparency = if isKiller then 0.56 else 0.90
	end

	local vp = gp.Viewport
	if vp ~= nil then
		for _, ch in vp:GetChildren() do
			ch:Destroy()
		end
		vp.Visible = false
	end
	if gp.FallbackImg ~= nil then
		gp.FallbackImg.Visible = false
	end

	local char = targetPlayer.Character
	-- 1) Prefer mounting the ACTUAL physical 3D Head poking straight out of the Goal Post!
	if char ~= nil and buildPhysicalGoalHead(gp, char) then
		return
	end

	-- 2) For single-mesh skinned Killer rigs (no detachable Head part), fall back to live 3D HeadViewport!
	clearPhysicalGoalHead(gp)
	if vp == nil then
		return
	end
	vp.Visible = true

	local clone: Model? = nil
	if char ~= nil then
		local prevArch = char.Archivable
		char.Archivable = true
		local ok, res = pcall(function()
			return char:Clone()
		end)
		char.Archivable = prevArch
		if ok and res ~= nil and res:IsA("Model") then
			clone = res
		end
	end

	if clone ~= nil then
		for _, desc in clone:GetDescendants() do
			if
				desc:IsA("LuaSourceContainer")
				or desc:IsA("Sound")
				or desc:IsA("ForceField")
				or desc:IsA("Highlight")
				or desc:IsA("BillboardGui")
				or desc:IsA("SurfaceGui")
				or desc:IsA("ParticleEmitter")
				or desc:IsA("Trail")
				or desc:IsA("Beam")
			then
				desc:Destroy()
			elseif desc:IsA("Humanoid") then
				desc.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			elseif desc:IsA("BasePart") then
				desc.Anchored = true
				desc.CanCollide = false
			end
		end

		local head = clone:FindFirstChild("Head")
		local focusPart: BasePart? = if head ~= nil and head:IsA("BasePart")
			then head
			elseif clone.PrimaryPart ~= nil then clone.PrimaryPart
			else nil

		if focusPart ~= nil then
			local wm = Instance.new("WorldModel")
			wm.Parent = vp
			clone.Parent = wm

			local headCF = focusPart.CFrame
			local sz = focusPart.Size
			local rad = math.clamp(math.max(sz.X, sz.Y, sz.Z), 1.35, 3.6)
			local camDist = rad * (if isKiller then 1.85 else 1.65)
			local lookTarget = headCF.Position + Vector3.new(0, rad * 0.04, 0)
			local camPos = lookTarget + headCF.LookVector * camDist + Vector3.new(0, rad * 0.08, 0)

			local cam = Instance.new("Camera")
			cam.FieldOfView = 38
			cam.CFrame = CFrame.lookAt(camPos, lookTarget)
			cam.Parent = vp
			vp.CurrentCamera = cam
			return
		else
			clone:Destroy()
		end
	end

	-- Fallback to Roblox headshot thumbnail if character clone wasn't ready
	if gp.FallbackImg ~= nil then
		local fb = gp.FallbackImg
		task.spawn(function()
			local ok, url = pcall(function()
				return Players:GetUserThumbnailAsync(
					targetPlayer.UserId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size420x420
				)
			end)
			if ok and type(url) == "string" and fb.Parent ~= nil then
				fb.Image = url
				fb.Visible = true
			end
		end)
	end
end

local function updatePropsAndMonitors(dt: number, now: number, camPos: Vector3)
	-- 1) Ring Monitor CRT static flicker on intact monitors
	for _, mon in ringMonitors do
		if mon.Model.Parent == nil or mon.Model:GetAttribute("Broken") == true then
			continue
		end
		if (camPos - mon.AnchorPos).Magnitude > MONITOR_CULL_DIST then
			continue
		end
		local jitterX = (math.random() - 0.5) * 0.16 - 0.15
		local jitterY = (math.random() - 0.5) * 0.16 - 0.15
		for _, img in mon.StaticOverlays do
			img.Position = UDim2.fromScale(jitterX, jitterY)
		end
		local pulse = 1.85 + 0.35 * math.sin(now * 11) + (math.random() - 0.5) * 0.2
		for _, gui in mon.Guis do
			gui.Brightness = pulse
		end
	end

	-- Gather player root positions & roles once for proximity triggers (Goal Posts & Checkpoints)
	local playerEntries: { { Player: Player, Pos: Vector3, IsKiller: boolean } } = {}
	local matchKiller: Player? = nil
	for _, plr in Players:GetPlayers() do
		local isKiller = plr:GetAttribute("MatchRole") == "Killer"
		if isKiller and plr.Character ~= nil then
			matchKiller = plr
		end
		local char = plr.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if hrp ~= nil and hrp:IsA("BasePart") then
			table.insert(playerEntries, {
				Player = plr,
				Pos = hrp.Position,
				IsKiller = isKiller,
			})
		end
	end

	-- 2) Goal Posts: single portrait side displays live 3D head of the Survivor (or Killer) who ran past!
	for _, gp in goalPosts do
		if gp.Model.Parent == nil then
			continue
		end
		if (camPos - gp.AnchorPos).Magnitude > PROP_CULL_DIST then
			continue
		end

		-- Initialize idle Goal Post to the match Killer's head (like Sonic 1's Eggman face!) once available
		if gp.ShownUserId == 0 and matchKiller ~= nil then
			setGoalPostPortrait(gp, matchKiller, true)
		end

		if now - gp.LastSoundAt > 2.6 then
			for _, pe in playerEntries do
				if (pe.Pos - gp.AnchorPos).Magnitude <= 12.5 then
					gp.LastSoundAt = now
					-- Always spin full 720 deg (2 revolutions) so the ONE portrait face ends facing front!
					gp.TargetAngle += math.pi * 4
					local pitch = if pe.IsKiller then GOAL_POST_KILLER_PITCH else GOAL_POST_SURVIVOR_PITCH
					playProp3D(GOAL_POST_SFX, gp.AnchorPos, 0.85, pitch, 115)
					if gp.ShownUserId ~= pe.Player.UserId or gp.ShownWasKiller ~= pe.IsKiller then
						setGoalPostPortrait(gp, pe.Player, pe.IsKiller)
					end
					break
				end
			end
		end

		local springF = (gp.TargetAngle - gp.CurrentAngle) * 32 - gp.SpinVel * 5.8
		gp.SpinVel += springF * dt
		gp.CurrentAngle += gp.SpinVel * dt
		local sway = math.sin(now * 1.6 + gp.Phase) * 0.025
		local signCF = gp.SignPivotCF * CFrame.Angles(sway, gp.CurrentAngle, 0)
		for _, piece in gp.Pieces do
			if piece.Part.Parent ~= nil then
				piece.Part.CFrame = signCF * piece.RelCF
			end
		end
		if gp.SignBoard ~= nil and #gp.PhysicalHeadPieces > 0 then
			local sbCF = gp.SignBoard.CFrame
			for _, hp in gp.PhysicalHeadPieces do
				if hp.Part.Parent ~= nil then
					hp.Part.CFrame = sbCF * hp.RelCF
				end
			end
		end
	end

	-- 3) Star Posts (BrokenCheckpoints): activatable ONLY ONCE per match + classic Sonic Star Post spin animation!
	for _, cp in checkpoints do
		if cp.Model.Parent == nil or cp.IsSnapped or cp.HeadPivotCF == nil then
			continue
		end
		if (camPos - cp.AnchorPos).Magnitude > PROP_CULL_DIST then
			continue
		end

		if not cp.Activated then
			for _, pe in playerEntries do
				if (pe.Pos - cp.AnchorPos).Magnitude <= 9.5 then
					cp.Activated = true
					cp.ActivatedAt = now
					-- 4 crisp full revolutions with spring-damper settle (classic Sonic Star Post whirl!)
					cp.TargetSpin = math.pi * 8
					cp.SpinVel = 34
					playProp3D(STAR_POST_SFX, cp.AnchorPos, 0.82, STAR_POST_PITCH, 95)
					if cp.Sparks ~= nil then
						cp.Sparks:Emit(24)
					end
					break
				end
			end
		end

		-- Smooth spring-damper spin animation (whirls rapidly on activation, then settles cleanly!)
		local spinForce = (cp.TargetSpin - cp.SpinAngle) * 24 - cp.SpinVel * 4.6
		cp.SpinVel += spinForce * dt
		cp.SpinAngle += cp.SpinVel * dt

		local activeSpin = math.abs(cp.TargetSpin - cp.SpinAngle) > 0.08 or math.abs(cp.SpinVel) > 0.25
		local headCF: CFrame
		if cp.Activated then
			-- Tilt outward slightly while spinning fast, settling upright into a calm blue beacon!
			local whipTilt = math.clamp(math.abs(cp.SpinVel) * 0.018, 0, 0.42)
			local idleBob = math.sin(now * 2.6 + cp.Phase) * 0.06
			headCF = cp.HeadPivotCF * CFrame.Angles(0, cp.SpinAngle, whipTilt + idleBob)
		else
			local idleWobble = math.sin(now * 2.0 + cp.Phase) * 0.10
			headCF = cp.HeadPivotCF * CFrame.Angles(0, idleWobble, 0)
		end

		for _, piece in cp.Pieces do
			if piece.Part.Parent ~= nil then
				piece.Part.CFrame = headCF * piece.RelCF
			end
		end

		if cp.Bulb ~= nil then
			if cp.Activated then
				local pulse = 0.5 + 0.5 * math.sin(now * 5.5 + cp.Phase)
				if activeSpin then
					cp.Bulb.Color = if math.sin(now * 28) > 0
						then Color3.fromRGB(255, 248, 165)
						else Color3.fromRGB(72, 205, 255)
					if cp.BulbLight ~= nil then
						cp.BulbLight.Color = cp.Bulb.Color
						cp.BulbLight.Brightness = 2.1
					end
				else
					cp.Bulb.Color = Color3.fromRGB(68, 198, 255):Lerp(Color3.fromRGB(160, 232, 255), pulse * 0.35)
					if cp.BulbLight ~= nil then
						cp.BulbLight.Color = Color3.fromRGB(72, 200, 255)
						cp.BulbLight.Brightness = 1.25 + pulse * 0.45
					end
				end
			else
				local glitchFlicker = math.sin(now * 17 + cp.Phase * 3.1) > 0.35
				cp.Bulb.Color = if glitchFlicker then Color3.fromRGB(215, 44, 54) else Color3.fromRGB(64, 18, 26)
				if cp.BulbLight ~= nil then
					cp.BulbLight.Color = Color3.fromRGB(220, 48, 58)
					cp.BulbLight.Brightness = if glitchFlicker then 0.75 else 0.12
				end
			end
		end
	end
end

--------------------------------------------------------------------------------
-- Lifecycle
--------------------------------------------------------------------------------

function GreenHillWorldController.Start()
	if started then
		return
	end
	started = true

	local function resetMatchProps()
		for _, cp in checkpoints do
			cp.Activated = false
			cp.SpinAngle = 0
			cp.TargetSpin = 0
			cp.SpinVel = 0
			cp.ActivatedAt = 0
		end
	end
	local lp = Players.LocalPlayer
	if lp ~= nil then
		lp:GetAttributeChangedSignal("InMatch"):Connect(function()
			if lp:GetAttribute("InMatch") == true then
				resetMatchProps()
			end
		end)
	end

	scanWorld()

	local rescanAccum = 0
	RunService.RenderStepped:Connect(function(dt: number)
		local clampedDt = math.min(dt, 0.05)
		rescanAccum += clampedDt
		if rescanAccum >= RESCAN_INTERVAL then
			rescanAccum = 0
			scanWorld()
		end

		local cam = workspace.CurrentCamera
		if cam == nil then
			return
		end
		local camPos = cam.CFrame.Position
		local now = os.clock()

		for _, rig in bridges do
			updateBridge(rig, clampedDt, now, camPos)
		end
		for _, plat in platforms do
			updateFloatingPlatform(plat, clampedDt, now, camPos)
		end
		updateFlowers(now, camPos)
		updatePropsAndMonitors(clampedDt, now, camPos)
	end)
end

return GreenHillWorldController
