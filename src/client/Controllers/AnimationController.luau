--!strict
--[[
	AnimationController (client)
	Full Skinned Mesh R15 (Bone) + Motor6D animation engine for CHOSEN.EXE:
	  - Drives ALL 16 playable archetypes (11 Super Heroes + 5 Killers + Mimic 2 forms) natively
	    on Skinned Mesh R15 `Bone.Transform` (with Motor6D / AnimationConstraint fallback) on
	    RunService.PreSimulation (strictly AFTER Roblox Animator, so zero frozen A-poses!).
	  - Per-character iconic Idle Stances:
	      • Speedsters / Hyper / Dark: buoyant Super hover idle (Dark twitching aura)
	      • Project50 (Super Shadow): brooding poised Air-Shoe hover stance
	      • Psychic (Super Silver): telekinetic levitation palms-forward stance
	      • Overdrive (Super Neo Metal): rigid hovering turbine overlord stance
	      • Guardian (Super Knuckles): bouncing boxing brawler guard idle
	      • Hammer (Super Amy): energetic rhythmic bounce ready-swing idle
	      • Crocodile (Super Vector): DJ-groove head-bobbing bruiser stance + breathing Jaw
	      • TwinTail (Super Tails): cheerful buoyant stance + spinning twin tails
	      • Rabbit (Super Cream): light floating idle + soft floppy ear bob
	      • Sol (Burning Blaze): upright poised feline martial-arts stance
	      • OriginalX / ClassicX / AncientX / CursedPlush / Mimic_Disguise / Mimic_TrueForm:
	        distinct horror stances (cocked-head twitch, 16-bit glitch snap, juggernaut heave,
	        haunted plush float, uncanny disguise neck-snap, towering feral Beast hunch!)
	  - Per-character Locomotion Styles (Local AND Remote!):
	      • Air-Shoe Hover Skate (Project50)
	      • Telekinetic / Mechanical / Haunted Plush Glide (Psychic / Overdrive / CursedPlush)
	      • Supersonic Jet-Arm Dash & Ring Boost Lean (Speedsters / RingBoost / Super)
	      • Heavy Bruiser / Juggernaut Charge (Crocodile / Guardian / AncientX / Mimic_TrueForm)
	      • Graceful Martial Stride (Sol) / Predatory Killer Lope / Agile Hero Sprint
	  - Full Skinned R15 procedural states for Vault, AltarCharge, DownedCrawl, InjuredLimp,
	    Stunned, Cocooned, AltarKick, per-Killer KillerSwing (local & remote!), 15 comic-snappy
	    Skill Cast poses, SuperCurl/SuperReveal, CrimsonPursuit, MimicTransform, SpinBall,
	    CounterGuard, and live secondary bones (Jaw, Tail, TailL/TailR, EarL/EarR, Antenna)!
]]

local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local MovementController = require(script.Parent.MovementController)
local InteractionController = require(script.Parent.InteractionController)

local player = Players.LocalPlayer

local AnimationController = {}

local started = false
local resolvedIds: { [string]: string } = {}
local currentCharacter: Model? = nil
local tracks: { [string]: AnimationTrack } = {}
local wasVaulting = false
local vaultStartedAt = 0

type RigJoint = Motor6D | AnimationConstraint | Bone
type JointMap = { [string]: RigJoint }
type BoneCalib = {
	Q: CFrame, -- Bone rest rotation in character-forward space (-Z forward, +X right, +Y up)
	QInv: CFrame,
	Neutral: CFrame, -- Own A-pose -> relaxed I-pose rotation in char-forward space
	ParentNeutral: CFrame, -- Inherited arm neutralization for Elbow / Wrist children
	ParentNeutralInv: CFrame,
	RestTransform: CFrame, -- Neutralized Bone.Transform when char-space pose is identity
}
type JointEntry = {
	Stamp: number,
	HasBones: boolean,
	Joints: JointMap,
	Bones: { Bone },
}
local jointCache: { [Model]: JointEntry } = {}
local boneCalib: { [Bone]: BoneCalib } = {}
local hookedCharacters: { [Model]: boolean } = {}
local SKIN_FLIP = CFrame.Angles(0, math.pi, 0)

local SKINNED_BONE_ALIAS: { [string]: string } = {
	LowerTorso = "Root",
	UpperTorso = "Waist",
	Head = "Neck",
	LeftUpperArm = "LeftShoulder",
	LeftLowerArm = "LeftElbow",
	LeftHand = "LeftWrist",
	RightUpperArm = "RightShoulder",
	RightLowerArm = "RightElbow",
	RightHand = "RightWrist",
	LeftUpperLeg = "LeftHip",
	LeftLowerLeg = "LeftKnee",
	LeftFoot = "LeftAnkle",
	RightUpperLeg = "RightHip",
	RightLowerLeg = "RightKnee",
	RightFoot = "RightAnkle",
	-- Secondary live bones
	Jaw = "Jaw",
	Tail = "Tail",
	TailL = "TailL",
	TailR = "TailR",
	Antenna = "Antenna",
	EarL = "EarL",
	EarR = "EarR",
	LeftEar = "EarL",
	RightEar = "EarR",
	-- OriginalX HQ 57-bone facial, quill & finger bones
	LeftEye = "LeftEye",
	RightEye = "RightEye",
	LeftPupil = "LeftPupil",
	RightPupil = "RightPupil",
	TopQuill = "TopQuill",
	MidQuill = "MidQuill",
	LowQuill = "LowQuill",
	LeftThumb1 = "LeftThumb1", LeftThumb2 = "LeftThumb2", LeftThumb3 = "LeftThumb3",
	LeftIndex1 = "LeftIndex1", LeftIndex2 = "LeftIndex2", LeftIndex3 = "LeftIndex3",
	LeftMiddle1 = "LeftMiddle1", LeftMiddle2 = "LeftMiddle2", LeftMiddle3 = "LeftMiddle3",
	LeftRing1 = "LeftRing1", LeftRing2 = "LeftRing2", LeftRing3 = "LeftRing3",
	LeftPinky1 = "LeftPinky1", LeftPinky2 = "LeftPinky2", LeftPinky3 = "LeftPinky3",
	RightThumb1 = "RightThumb1", RightThumb2 = "RightThumb2", RightThumb3 = "RightThumb3",
	RightIndex1 = "RightIndex1", RightIndex2 = "RightIndex2", RightIndex3 = "RightIndex3",
	RightMiddle1 = "RightMiddle1", RightMiddle2 = "RightMiddle2", RightMiddle3 = "RightMiddle3",
	RightRing1 = "RightRing1", RightRing2 = "RightRing2", RightRing3 = "RightRing3",
	RightPinky1 = "RightPinky1", RightPinky2 = "RightPinky2", RightPinky3 = "RightPinky3",
}

-- Local one-shot procedural action timers
local swingUntil = 0
local swingStartedAt = 0
local SWING_DURATION = 0.44

local kickUntil = 0
local kickStartedAt = 0
local KICK_DURATION = 0.48

local dashUntil = 0
local dashStartedAt = 0
local DASH_DURATION = 0.42

local fallUntil = 0
local fallStartedAt = 0
local fallDuration = 0.45
local fallIsKnockdown = false

-- Local swing prediction: the swing starts on the click frame (InteractionController's
-- last attack time) instead of on the server echo, which arrives after the hit.
local seenAttackAt = 0
local SWING_PREDICT_WINDOW = 0.25 -- a click older than this is not predicted
local SWING_ECHO_DEDUPE = 0.6 -- an echo this soon after a predicted swing is the same swing
local REMOTE_SWING_SKIP = 0.2 -- remote swings skip this share of the windup (the hit already landed)

-- Per-player procedural skill cast, remote KillerSwing/AltarKick, & Super spin state (visible on ALL players!)
type TimedAnim = {
	Style: string,
	StartedAt: number,
	Duration: number,
}
local playerSkillCasts: { [Player]: TimedAnim } = {}
local playerMeleeSwings: { [Player]: TimedAnim } = {}
local superCurlStart: { [Player]: number } = {}
local superCurlAngle: { [Player]: number } = {}
local remoteRunPhase: { [Player]: number } = {}
local remotePrevPos: { [Player]: Vector3 } = {}
local remoteSmoothSpeed: { [Player]: number } = {}
-- Remote Downed blend: crawl weight, last seen HealthState and knockdown start time.
local remoteCrawlW: { [Player]: number } = {}
local remoteOrigXFlightW: { [Player]: number } = {}
local remoteOrigXRunFlight: { [Player]: number } = {}
local origXJawAngle: { [Player]: number } = {}
local remotePrevState: { [Player]: string? } = {}
local remoteFallAt: { [Player]: number } = {}
local REMOTE_FALL_SECONDS = 0.55

-- Smooth local procedural blend weights
local superFlightWeight = 0
local origXFlightWeight = 0
local origXRunFlightBlend = 0
local ORIGINALX_FLIGHT_START_SPEED = 36.0
local ORIGINALX_FLIGHT_FULL_SPEED = 40.5

-- OriginalX dynamic jaw proximity & live tracking eyes
local ORIGINALX_JAW_PROX_FAR = 52
local ORIGINALX_JAW_PROX_CLOSE = 6
local ORIGINALX_EYE_TRACK_RANGE = 65
local ORIGINALX_LEFT_EYE_BASE = Vector3.new(-0.327, 0.613, 0.789)
local ORIGINALX_RIGHT_EYE_BASE = Vector3.new(0.301, 0.613, 0.789)

type OriginalXEyeRig = {
	Owner: Player,
	Morph: Model,
	HeadBone: Bone,
	Model: Model,
	LeftSclera: Part,
	RightSclera: Part,
	LeftPupil: Part,
	RightPupil: Part,
	CurDX: number,
	CurDY: number,
}
local origXEyeRigs: { [Model]: OriginalXEyeRig } = {}
local origXEyesFolder: Folder? = nil
local sprintWeight = 0
local jumpAirWeight = 0
local idleStanceWeight = 0
local crawlWeight = 0
local channelWeight = 0
local runPhase = 0
local prevHealthState: string? = nil

local function expAlpha(rate: number, dt: number): number
	return 1 - math.exp(-rate * math.clamp(dt, 0, 0.1))
end

-- Snappy comic-book ease-out-back / cubic snap for punchy action poses
local function easeOutCubic(u: number): number
	local x = math.clamp(u, 0, 1)
	return 1 - (1 - x) ^ 3
end

local function easeInOutCubic(u: number): number
	local x = math.clamp(u, 0, 1)
	if x < 0.5 then
		return 4 * x * x * x
	end
	return 1 - ((-2 * x + 2) ^ 3) * 0.5
end

local function clearCharacterCache(character: Model)
	local existing = jointCache[character]
	if existing ~= nil then
		for _, b in existing.Bones do
			boneCalib[b] = nil
		end
		jointCache[character] = nil
	end
end

local function computeBoneRestInRootPart(bone: Bone, rootPart: BasePart?): CFrame
	local chain: { CFrame } = {}
	local cur: Instance? = bone
	while cur ~= nil and cur:IsA("Bone") do
		table.insert(chain, cur.CFrame)
		cur = cur.Parent
	end
	local acc = CFrame.identity
	if rootPart ~= nil and cur ~= nil and cur:IsA("BasePart") and cur ~= rootPart then
		local m6d: Motor6D? = nil
		for _, ch in cur:GetChildren() do
			if ch:IsA("Motor6D") and ((ch.Part0 == rootPart and ch.Part1 == cur) or (ch.Part0 == cur and ch.Part1 == rootPart)) then
				m6d = ch
				break
			end
		end
		if m6d == nil then
			for _, ch in rootPart:GetChildren() do
				if ch:IsA("Motor6D") and ((ch.Part0 == rootPart and ch.Part1 == cur) or (ch.Part0 == cur and ch.Part1 == rootPart)) then
					m6d = ch
					break
				end
			end
		end
		if m6d ~= nil then
			if m6d.Part0 == rootPart then
				acc = m6d.C0 * m6d.C1:Inverse()
			else
				acc = m6d.C1 * m6d.C0:Inverse()
			end
		else
			acc = rootPart.CFrame:ToObjectSpace(cur.CFrame)
		end
	end
	for i = #chain, 1, -1 do
		acc = acc * chain[i]
	end
	return acc
end

local function calibrateSkinnedBones(character: Model, skinnedMorph: Instance?, map: JointMap, bones: { Bone })
	local charRoot = character:FindFirstChild("HumanoidRootPart")
	local rootPart: BasePart? = nil
	if skinnedMorph ~= nil then
		if skinnedMorph:IsA("Model") and skinnedMorph.PrimaryPart ~= nil then
			rootPart = skinnedMorph.PrimaryPart
		else
			local rp = skinnedMorph:FindFirstChild("RootPart")
			if rp ~= nil and rp:IsA("BasePart") then
				rootPart = rp
			end
		end
	end
	-- Determine the constant rotation from RootPart space into character-forward space (-Z forward, +X right, +Y up).
	-- Read directly from SkinnedMorphWeld.C0 (not physics-stepped world CFrame!) so calibration is instant & exact.
	local rootToCharRot = SKIN_FLIP
	if rootPart ~= nil then
		local weld = rootPart:FindFirstChild("SkinnedMorphWeld")
		if weld ~= nil and weld:IsA("Weld") then
			rootToCharRot = weld.C0.Rotation
		end
	end

	-- Pass 1: compute rest rotation Q in character-forward space for every bone
	local qByBone: { [Bone]: CFrame } = {}
	for _, b in bones do
		local restInRoot = computeBoneRestInRootPart(b, rootPart)
		qByBone[b] = (rootToCharRot * restInRoot).Rotation
	end

	-- Pass 2: measure each arm's A-pose abduction angle and compute clean A-pose -> relaxed I-pose neutralization
	local targetClearance = math.rad(11)
	local leftArmNeutral = CFrame.identity
	local rightArmNeutral = CFrame.identity

	local lArm = map.LeftShoulder
	if lArm ~= nil and lArm:IsA("Bone") then
		local qL = qByBone[lArm]
		if qL ~= nil then
			local u = qL.UpVector
			-- In char-forward space, LeftUpperArm points down (-Y) and left (-X)
			local outAngle = math.atan2(-u.X, -u.Y)
			local drop = math.clamp(outAngle - targetClearance, 0, math.rad(58))
			if drop > 0.02 then
				leftArmNeutral = CFrame.Angles(0, 0, drop)
			end
		end
	end
	local rArm = map.RightShoulder
	if rArm ~= nil and rArm:IsA("Bone") then
		local qR = qByBone[rArm]
		if qR ~= nil then
			local u = qR.UpVector
			-- In char-forward space, RightUpperArm points down (-Y) and right (+X)
			local outAngle = math.atan2(u.X, -u.Y)
			local drop = math.clamp(outAngle - targetClearance, 0, math.rad(58))
			if drop > 0.02 then
				rightArmNeutral = CFrame.Angles(0, 0, -drop)
			end
		end
	end

	-- Pass 3: store exact change-of-basis calibration per Bone so ANY R15 pose maps 1:1 into Blender Bone space!
	for _, b in bones do
		local q = qByBone[b] or CFrame.identity
		local qInv = q:Inverse()
		local alias = SKINNED_BONE_ALIAS[b.Name]
		local neutral = CFrame.identity
		local parentNeutral = CFrame.identity
		if alias == "LeftShoulder" then
			neutral = leftArmNeutral
		elseif alias == "RightShoulder" then
			neutral = rightArmNeutral
		elseif
			alias == "LeftElbow"
			or alias == "LeftWrist"
			or (alias ~= nil and (string.sub(alias, 1, 9) == "LeftThumb" or string.sub(alias, 1, 9) == "LeftIndex" or string.sub(alias, 1, 10) == "LeftMiddle" or string.sub(alias, 1, 8) == "LeftRing" or string.sub(alias, 1, 9) == "LeftPinky"))
		then
			parentNeutral = leftArmNeutral
		elseif
			alias == "RightElbow"
			or alias == "RightWrist"
			or (alias ~= nil and (string.sub(alias, 1, 10) == "RightThumb" or string.sub(alias, 1, 10) == "RightIndex" or string.sub(alias, 1, 11) == "RightMiddle" or string.sub(alias, 1, 9) == "RightRing" or string.sub(alias, 1, 10) == "RightPinky"))
		then
			parentNeutral = rightArmNeutral
		end
		local parentNeutralInv = parentNeutral:Inverse()
		local restTransform = if neutral ~= CFrame.identity then qInv * neutral * q else CFrame.identity
		boneCalib[b] = {
			Q = q,
			QInv = qInv,
			Neutral = neutral,
			ParentNeutral = parentNeutral,
			ParentNeutralInv = parentNeutralInv,
			RestTransform = restTransform,
		}
	end
end

local function hookCharacterRigSignals(character: Model)
	if hookedCharacters[character] then
		return
	end
	hookedCharacters[character] = true
	character.ChildAdded:Connect(function(child: Instance)
		if child.Name == "SkinnedMorph" then
			clearCharacterCache(character)
			child.DescendantAdded:Connect(function(desc: Instance)
				if desc:IsA("Bone") then
					clearCharacterCache(character)
				end
			end)
		end
	end)
	character.AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			clearCharacterCache(character)
			hookedCharacters[character] = nil
		end
	end)
end

local function getJointEntry(character: Model): JointEntry
	hookCharacterRigSignals(character)
	local stampVal = character:GetAttribute("RigStamp")
	local stamp = if type(stampVal) == "number" then stampVal else 0
	local skinnedMorph = character:FindFirstChild("SkinnedMorph")
	local expectsSkinned = skinnedMorph ~= nil or character:GetAttribute("SkinnedR15Morph") ~= nil

	local cached = jointCache[character]
	if cached ~= nil and cached.Stamp == stamp then
		local rootM = cached.Joints.Root or cached.Joints.RootJoint or cached.Joints.Waist
		-- Never stay locked onto hidden R15 Motor6Ds if SkinnedMorph bones are still replicating!
		local bonesReady = (not expectsSkinned) or (cached.HasBones and #cached.Bones >= 10)
		if bonesReady and rootM ~= nil and rootM.Parent ~= nil then
			return cached
		end
	end

	clearCharacterCache(character)

	local map: JointMap = {}
	local bones: { Bone } = {}

	if skinnedMorph ~= nil then
		for _, desc in skinnedMorph:GetDescendants() do
			if desc:IsA("Bone") then
				table.insert(bones, desc)
				local alias = SKINNED_BONE_ALIAS[desc.Name]
				if alias ~= nil then
					map[alias] = desc
				end
			end
		end
	end
	-- Bones come only from SkinnedMorph: plain avatars can carry face bones (dynamic heads),
	-- which must not turn the whole body into a "skinned" rig.
	if #bones > 0 then
		calibrateSkinnedBones(character, skinnedMorph, map, bones)
	else
		for _, desc in character:GetDescendants() do
			if desc:IsA("Motor6D") or desc:IsA("AnimationConstraint") then
				map[desc.Name] = desc
			end
		end
	end

	local entry: JointEntry = {
		Stamp = stamp,
		HasBones = #bones > 0,
		Joints = map,
		Bones = bones,
	}
	jointCache[character] = entry
	return entry
end

local function getJoints(character: Model): JointMap
	return getJointEntry(character).Joints
end

local function resetSkinnedBones(entry: JointEntry)
	if not entry.HasBones then
		return
	end
	for _, b in entry.Bones do
		if b.Parent ~= nil then
			local cal = boneCalib[b]
			b.Transform = if cal ~= nil then cal.RestTransform else CFrame.identity
		end
	end
end

local function blendJoint(joints: JointMap, name: string, targetCF: CFrame, weight: number)
	if weight <= 0.005 then
		return
	end
	local m = joints[name]
	if m == nil or m.Parent == nil then
		return
	end
	local finalCF = targetCF
	if m:IsA("Bone") then
		local cal = boneCalib[m]
		if cal ~= nil then
			local pos = targetCF.Position
			local rot = targetCF.Rotation
			local localRot = cal.QInv * cal.ParentNeutralInv * rot * cal.ParentNeutral * cal.Neutral * cal.Q
			local localPos = if pos ~= Vector3.zero then cal.Q:VectorToObjectSpace(pos) else Vector3.zero
			finalCF = CFrame.new(localPos) * localRot
		end
	end
	local w = math.clamp(weight, 0, 1)
	if w >= 0.995 then
		m.Transform = finalCF
	else
		m.Transform = m.Transform:Lerp(finalCF, w)
	end
end

local function resolveAnimationIds()
	local folder = ReplicatedStorage:FindFirstChild("Animations")
	for name, configuredId in GameConfigs.Animations do
		if type(configuredId) == "string" and configuredId ~= "" then
			resolvedIds[name] = configuredId
		elseif folder ~= nil then
			local clip = folder:FindFirstChild(name)
			if clip ~= nil and clip:IsA("KeyframeSequence") then
				local ok, hashId = pcall(function()
					return KeyframeSequenceProvider:RegisterKeyframeSequence(clip)
				end)
				if ok and type(hashId) == "string" and hashId ~= "" then
					resolvedIds[name] = hashId
				end
			end
		end
	end
end

-- Locomotion loops sit at Movement so one-shots (vault, kick, fall) override them.
local TRACK_PRIORITY: { [string]: Enum.AnimationPriority } = {
	InjuredRun = Enum.AnimationPriority.Movement,
	DownedCrawl = Enum.AnimationPriority.Movement,
	SuperHover = Enum.AnimationPriority.Movement,
	AltarCharge = Enum.AnimationPriority.Action,
	Vault = Enum.AnimationPriority.Action,
	AltarKick = Enum.AnimationPriority.Action,
}

local function loadTracksForCharacter(character: Model)
	table.clear(tracks)
	currentCharacter = character

	local humanoid = character:WaitForChild("Humanoid", 5)
	if currentCharacter ~= character or humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	-- Use the server-made Animator (a client-made one would not replicate its tracks).
	local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator", 5)
	if currentCharacter ~= character or animator == nil or not animator:IsA("Animator") then
		return
	end

	local legacySet = {
		AltarKick = true,
		AltarCharge = true,
		InjuredRun = true,
		DownedCrawl = true,
		Vault = true,
		SuperHover = true,
	}
	for name, animId in resolvedIds do
		if legacySet[name] then
			local anim = Instance.new("Animation")
			anim.Name = `Anim_{name}`
			anim.AnimationId = animId
			local ok, track = pcall(function()
				return (animator :: Animator):LoadAnimation(anim)
			end)
			if ok and track ~= nil then
				local priority = TRACK_PRIORITY[name]
				if priority ~= nil then
					track.Priority = priority
				end
				tracks[name] = track
			end
			anim:Destroy()
		end
	end
end

local function setLoopingTrack(name: string, shouldPlay: boolean, speed: number?)
	local track = tracks[name]
	if track == nil then
		return
	end
	if shouldPlay then
		if not track.IsPlaying then
			track:Play(0.14)
		end
		if speed ~= nil then
			track:AdjustSpeed(speed)
		end
	elseif track.IsPlaying then
		track:Stop(0.18)
	end
end

function AnimationController.PlayAction(name: string, speed: number?)
	local now = os.clock()
	if name == "KillerSwing" then
		swingStartedAt = now
		swingUntil = now + SWING_DURATION
		return
	elseif name == "AltarKick" then
		kickStartedAt = now
		kickUntil = now + KICK_DURATION
		return
	elseif name == "DashBurst" then
		dashStartedAt = now
		dashUntil = now + DASH_DURATION
		return
	elseif name == "SurvivorFall" then
		fallStartedAt = now
		fallDuration = 0.55
		fallUntil = now + fallDuration
		fallIsKnockdown = true
		return
	elseif name == "Vault" then
		vaultStartedAt = now
	end
	local track = tracks[name]
	if track == nil then
		return
	end
	track:Play(0.08, 1, speed or 1)
end

--------------------------------------------------------------------------------
-- Procedural R15 Pose Compositors (works identically on Bone & Motor6D!)
--------------------------------------------------------------------------------

-- Super Transformation: SuperCurl (accelerating 360° spinball) & SuperReveal (heroic wide burst)
local function applySuperTransformPose(target: Player, character: Model, phase: string, t: number, dt: number)
	-- Every write below uses weight 1, so Animate's tracks need no stopping (stopping them
	-- left the Chosen frozen when the transform aborted).
	local joints = getJoints(character)
	if phase == "Curl" then
		local startedAt = superCurlStart[target]
		if startedAt == nil then
			startedAt = os.clock()
			superCurlStart[target] = startedAt
			superCurlAngle[target] = 0
		end
		local elapsed = math.clamp(os.clock() - startedAt, 0, 2.5)
		local spinRate = 9.0 + elapsed * 12.0
		local angle = (superCurlAngle[target] or 0) + spinRate * dt
		superCurlAngle[target] = angle

		local bob = math.sin(t * 10) * 0.16
		blendJoint(joints, "Root", CFrame.new(0, 0.45 + bob, 0) * CFrame.Angles(-angle, 0, 0), 1)
		blendJoint(joints, "Waist", CFrame.Angles(-0.78, 0, 0), 1)
		blendJoint(joints, "Neck", CFrame.Angles(-0.62, 0, 0), 1)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(1.32, 0.28, 0.62), 1)
		blendJoint(joints, "LeftElbow", CFrame.Angles(1.88, 0, 0), 1)
		blendJoint(joints, "RightShoulder", CFrame.Angles(1.32, -0.28, -0.62), 1)
		blendJoint(joints, "RightElbow", CFrame.Angles(1.88, 0, 0), 1)
		blendJoint(joints, "LeftHip", CFrame.Angles(1.76, 0, -0.14), 1)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-2.32, 0, 0), 1)
		blendJoint(joints, "RightHip", CFrame.Angles(1.76, 0, 0.14), 1)
		blendJoint(joints, "RightKnee", CFrame.Angles(-2.32, 0, 0), 1)
	elseif phase == "Reveal" then
		superCurlStart[target] = nil
		superCurlAngle[target] = nil
		local pulse = math.sin(t * 28) * 0.036
		blendJoint(joints, "Root", CFrame.new(0, 0.34, 0) * CFrame.Angles(0.14, 0, 0), 1)
		blendJoint(joints, "Waist", CFrame.Angles(0.32 + pulse, 0, 0), 1)
		blendJoint(joints, "Neck", CFrame.Angles(0.38, 0, 0), 1)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.26, -0.24, -1.36 - pulse), 1)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.38, 0, 0.14), 1)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.26, 0.24, 1.36 + pulse), 1)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.38, 0, -0.14), 1)
		blendJoint(joints, "LeftHip", CFrame.Angles(-0.14, 0, -0.24), 1)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.22, 0, 0), 1)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.14, 0, 0.24), 1)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.22, 0, 0), 1)
	end
end

-- Heroic Super Flight posture (customized slightly for Silver palms-forward vs Sonic jet-arms!)
local function applySuperFlightPose(joints: JointMap, archetype: string, t: number, vY: number, hSpeed: number, weight: number)
	if archetype == "Overdrive" then
		-- Rocket flight on the back thrusters: climbing stands the robot upright like a
		-- launch, cruising tips it flat into the thrust; arms pinned back as fins, legs
		-- straight together as the nozzle line, constant engine shudder.
		local climb = math.clamp(vY / 30, -1, 1)
		local speedNorm = math.clamp(hSpeed / 60, 0, 1)
		local shudder = math.sin(t * 43) * 0.016 + math.sin(t * 29) * 0.01
		local pitch = -0.35 - speedNorm * 0.75 + math.max(climb, 0) * 0.40 - math.max(-climb, 0) * 0.15
		local bank = math.sin(t * 1.7) * 0.06
		blendJoint(joints, "Root", CFrame.new(0, 0.30 + shudder, 0) * CFrame.Angles(pitch + shudder, 0, bank), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.04, 0, -bank * 0.5), weight)
		blendJoint(joints, "Neck", CFrame.Angles(-pitch * 0.75, 0, 0), weight)
		local fin = -0.55 - speedNorm * 0.55 - math.max(climb, 0) * 0.25
		blendJoint(joints, "LeftShoulder", CFrame.Angles(fin, 0, -0.16), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.06, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(fin, 0, 0.16), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.06, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(-0.10 - speedNorm * 0.25 + shudder, 0, 0.03), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.05, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.14 - speedNorm * 0.25 - shudder, 0, -0.03), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.04, 0, 0), weight)
		return
	end
	local climbTilt = math.clamp(vY / 38, -0.28, 0.35)
	local fwdTilt = -0.32 - math.clamp(hSpeed / 70, 0, 0.42) + climbTilt
	local sway = math.sin(t * 4.2) * 0.06
	blendJoint(joints, "Root", CFrame.new(0, 0.28 + math.sin(t * 5) * 0.12, 0) * CFrame.Angles(fwdTilt, 0, sway), weight)
	blendJoint(joints, "Waist", CFrame.Angles(0.14 + climbTilt * 0.3, 0, -sway * 0.5), weight)
	blendJoint(joints, "Neck", CFrame.Angles(-fwdTilt * 0.65 + 0.12, 0, 0), weight)
	if archetype == "Psychic" then
		-- Silver telekinetic levitation flight: palms open slightly forward channeling aura
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.52, -0.18, -0.48), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.45, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.52, 0.18, 0.48), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.45, 0, 0), weight)
	elseif archetype == "Guardian" then
		-- Knuckles superman fist-forward flight!
		blendJoint(joints, "LeftShoulder", CFrame.Angles(1.85, 0, -0.20), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.20, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(1.85, 0, 0.20), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.20, 0, 0), weight)
	else
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.90, -0.18, -0.44), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.32, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.90, 0.18, 0.44), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.32, 0, 0), weight)
	end
	blendJoint(joints, "LeftHip", CFrame.Angles(0.54, 0, -0.12), weight)
	blendJoint(joints, "LeftKnee", CFrame.Angles(-0.92, 0, 0), weight)
	blendJoint(joints, "RightHip", CFrame.Angles(-0.18, 0, 0.12), weight)
	blendJoint(joints, "RightKnee", CFrame.Angles(-0.24, 0, 0), weight)
end

-- One dedicated cast pose per skill (survivor kits, killer kits, Super moves and
-- Overdrive's copies). `a` runs 0..1 over the cast; `env` is the shared fade in/out.
-- Rig conventions: Root/Waist -X leans forward, Shoulder +X raises the arm forward/up,
-- Shoulder Z -/+ spreads the Left/Right arm out, Hip +X lifts the thigh, Knee -X bends.
local function windup(a: number, split: number): number
	if a < split then
		return easeOutCubic(a / split)
	end
	return math.max(0, 1 - (a - split) / math.max(0.05, (1 - split) * 0.45))
end
local function release(a: number, split: number): number
	if a < split then
		return 0
	end
	return math.sin(((a - split) / (1 - split)) * math.pi)
end
local function noise(seed: number): number
	return (math.sin(seed * 12.9898) * 43758.5453) % 2 - 1
end

local function applyExtraCastPose(joints: JointMap, style: string, a: number, env: number)
	local B = blendJoint
	local A = CFrame.Angles
	if style == "AdrenalineRush" then
		-- Double-biceps flex, then a hard sprint lean with pumping arms.
		local flex = windup(a, 0.42)
		local go = release(a, 0.42)
		local pump = math.sin(a * math.pi * 6) * go
		B(joints, "Root", CFrame.new(0, 0.10 * flex, 0) * A(-0.38 * go, 0, 0), 0.94 * env)
		B(joints, "Waist", A(0.30 * flex - 0.20 * go, 0, 0), 0.94 * env)
		B(joints, "Neck", A(0.36 * flex + 0.25 * go, 0, 0), 0.90 * env)
		B(joints, "LeftShoulder", A(0.25 * flex + 0.9 * pump, 0, -1.25 * flex), 0.96 * env)
		B(joints, "LeftElbow", A(1.9 * flex + 1.2 * go, 0, 0), 0.94 * env)
		B(joints, "RightShoulder", A(0.25 * flex - 0.9 * pump, 0, 1.25 * flex), 0.96 * env)
		B(joints, "RightElbow", A(1.9 * flex + 1.2 * go, 0, 0), 0.94 * env)
	elseif style == "QuickStep" then
		-- Sharp side hop: the body tilts into the step, one leg kicks out.
		B(joints, "Root", CFrame.new(0.45 * env, 0.25 * env, 0) * A(-0.12 * env, 0, -0.38 * env), 0.94 * env)
		B(joints, "Waist", A(0, 0.22 * env, 0.18 * env), 0.90 * env)
		B(joints, "LeftHip", A(0.20 * env, 0, -0.62 * env), 0.92 * env)
		B(joints, "LeftKnee", A(-0.20 * env, 0, 0), 0.90 * env)
		B(joints, "RightHip", A(0.45 * env, 0, 0.10 * env), 0.92 * env)
		B(joints, "RightKnee", A(-0.95 * env, 0, 0), 0.90 * env)
		B(joints, "LeftShoulder", A(0.40 * env, 0, -0.95 * env), 0.92 * env)
		B(joints, "RightShoulder", A(-0.55 * env, 0, 0.55 * env), 0.92 * env)
	elseif style == "RingMagnet" then
		-- Palms out, then a pulling clench toward the chest.
		local reach = windup(a, 0.35)
		local pull = release(a, 0.35)
		B(joints, "Waist", A(-0.10 * reach + 0.24 * pull, 0, 0), 0.92 * env)
		B(joints, "Neck", A(0.10 * pull, 0, 0), 0.86 * env)
		B(joints, "LeftShoulder", A(1.55 * reach + 0.95 * pull, 0, -0.25 * reach + 0.15 * pull), 0.96 * env)
		B(joints, "LeftElbow", A(0.15 * reach + 1.65 * pull, 0, 0), 0.94 * env)
		B(joints, "RightShoulder", A(1.55 * reach + 0.95 * pull, 0, 0.25 * reach - 0.15 * pull), 0.96 * env)
		B(joints, "RightElbow", A(0.15 * reach + 1.65 * pull, 0, 0), 0.94 * env)
	elseif style == "Overclock" then
		-- Thruster ignition: crouch and brace while the back engines spool up (shaking
		-- harder and harder), then the burst throws the body forward, arms flung back.
		local spool = windup(a, 0.38)
		local burst = release(a, 0.38)
		local shake = math.sin(a * math.pi * 46) * (0.02 + spool * 0.05)
		B(joints, "Root", CFrame.new(shake, -0.34 * spool + 0.20 * burst, 0) * A((-0.18 * spool - 0.62 * burst) * env, 0, shake), 0.95 * env)
		B(joints, "Waist", A((-0.22 * spool + 0.08 * burst) * env, 0, 0), 0.92 * env)
		B(joints, "Neck", A((0.30 * spool + 0.55 * burst) * env, 0, 0), 0.90 * env)
		local arms = -0.45 * spool - 1.15 * burst
		B(joints, "LeftShoulder", A(arms, 0, -0.30 - 0.10 * burst), 0.96 * env)
		B(joints, "LeftElbow", A(0.55 * spool + 0.10 * burst, 0, 0), 0.94 * env)
		B(joints, "RightShoulder", A(arms, 0, 0.30 + 0.10 * burst), 0.96 * env)
		B(joints, "RightElbow", A(0.55 * spool + 0.10 * burst, 0, 0), 0.94 * env)
		B(joints, "LeftHip", A((0.70 * spool - 0.30 * burst) * env, 0, 0), 0.90 * env)
		B(joints, "LeftKnee", A((-1.00 * spool - 0.15 * burst) * env, 0, 0), 0.90 * env)
		B(joints, "RightHip", A((0.55 * spool - 0.45 * burst) * env, 0, 0), 0.90 * env)
		B(joints, "RightKnee", A((-0.90 * spool - 0.10 * burst) * env, 0, 0), 0.90 * env)
	elseif style == "GuardUp" then
		-- Boxer's guard: fists up by the face, chin tucked, knees soft.
		B(joints, "Root", CFrame.new(0, -0.18 * env, 0) * A(-0.12 * env, 0.25 * env, 0), 0.94 * env)
		B(joints, "Waist", A(-0.18 * env, -0.20 * env, 0), 0.92 * env)
		B(joints, "Neck", A(-0.14 * env, 0, 0), 0.88 * env)
		B(joints, "LeftShoulder", A(1.25 * env, 0, 0.30 * env), 0.96 * env)
		B(joints, "LeftElbow", A(2.05 * env, 0, 0), 0.95 * env)
		B(joints, "RightShoulder", A(1.05 * env, 0, -0.30 * env), 0.96 * env)
		B(joints, "RightElbow", A(2.20 * env, 0, 0), 0.95 * env)
		B(joints, "LeftHip", A(0.35 * env, 0, -0.10), 0.88 * env)
		B(joints, "LeftKnee", A(-0.55 * env, 0, 0), 0.88 * env)
		B(joints, "RightHip", A(0.20 * env, 0, 0.10), 0.88 * env)
		B(joints, "RightKnee", A(-0.45 * env, 0, 0), 0.88 * env)
	elseif style == "GroundPound" then
		-- Jump with knees tucked and fists overhead, then a two-fist pound into the ground.
		local up = windup(a, 0.34)
		local down = release(a, 0.34)
		B(joints, "Root", CFrame.new(0, 0.65 * up - 0.62 * down, 0) * A(0.12 * up - 0.55 * down, 0, 0), 0.96 * env)
		B(joints, "Waist", A(0.20 * up - 0.55 * down, 0, 0), 0.96 * env)
		B(joints, "LeftShoulder", A(2.85 * up + 1.05 * down, 0, -0.20), 0.98 * env)
		B(joints, "LeftElbow", A(0.35 * up + 0.10 * down, 0, 0), 0.94 * env)
		B(joints, "RightShoulder", A(2.85 * up + 1.05 * down, 0, 0.20), 0.98 * env)
		B(joints, "RightElbow", A(0.35 * up + 0.10 * down, 0, 0), 0.94 * env)
		B(joints, "LeftHip", A(1.20 * up + 1.10 * down, 0, -0.25 * down), 0.92 * env)
		B(joints, "LeftKnee", A(-1.70 * up - 1.50 * down, 0, 0), 0.92 * env)
		B(joints, "RightHip", A(1.20 * up + 1.10 * down, 0, 0.25 * down), 0.92 * env)
		B(joints, "RightKnee", A(-1.70 * up - 1.50 * down, 0, 0), 0.92 * env)
	elseif style == "HammerVault" then
		-- Plant the hammer low in front and swing the body up and over it.
		local plant = windup(a, 0.3)
		local over = release(a, 0.3)
		B(joints, "Root", CFrame.new(0, 0.85 * over, 0) * A(-0.30 * plant + 0.45 * over, 0, 0), 0.96 * env)
		B(joints, "Waist", A(-0.35 * plant - 0.25 * over, 0, 0), 0.94 * env)
		B(joints, "LeftShoulder", A(0.55 * plant - 0.45 * over, 0, -0.10), 0.96 * env)
		B(joints, "LeftElbow", A(0.30, 0, 0), 0.92 * env)
		B(joints, "RightShoulder", A(0.55 * plant - 0.45 * over, 0, 0.10), 0.96 * env)
		B(joints, "RightElbow", A(0.30, 0, 0), 0.92 * env)
		B(joints, "LeftHip", A(-0.50 * over + 0.30 * plant, 0, 0), 0.92 * env)
		B(joints, "LeftKnee", A(-1.45 * over, 0, 0), 0.92 * env)
		B(joints, "RightHip", A(-0.40 * over, 0, 0), 0.92 * env)
		B(joints, "RightKnee", A(-1.30 * over, 0, 0), 0.92 * env)
	elseif style == "TurtleGuard" then
		-- Duck low under crossed forearms, tail curled in.
		B(joints, "Root", CFrame.new(0, -0.42 * env, 0) * A(-0.30 * env, 0, 0), 0.94 * env)
		B(joints, "Waist", A(-0.48 * env, 0, 0), 0.94 * env)
		B(joints, "Neck", A(-0.25 * env, 0, 0), 0.90 * env)
		B(joints, "LeftShoulder", A(2.35 * env, 0, 0.35 * env), 0.96 * env)
		B(joints, "LeftElbow", A(1.75 * env, 0, 0), 0.95 * env)
		B(joints, "RightShoulder", A(2.35 * env, 0, -0.35 * env), 0.96 * env)
		B(joints, "RightElbow", A(1.75 * env, 0, 0), 0.95 * env)
		B(joints, "LeftHip", A(0.85 * env, 0, -0.20), 0.90 * env)
		B(joints, "LeftKnee", A(-1.35 * env, 0, 0), 0.90 * env)
		B(joints, "RightHip", A(0.85 * env, 0, 0.20), 0.90 * env)
		B(joints, "RightKnee", A(-1.35 * env, 0, 0), 0.90 * env)
		B(joints, "Tail", A(0.35 * env, 0, 0), 1.0)
	elseif style == "PropellerLift" then
		-- Arms up in a V, legs dangling and kicking.
		local kick = math.sin(a * math.pi * 6) * 0.25
		B(joints, "Root", CFrame.new(0, 0.55 * env, 0) * A(0.10 * env, 0, 0), 0.94 * env)
		B(joints, "LeftShoulder", A(2.75 * env, 0, -0.45 * env), 0.96 * env)
		B(joints, "LeftElbow", A(0.20, 0, 0), 0.92 * env)
		B(joints, "RightShoulder", A(2.75 * env, 0, 0.45 * env), 0.96 * env)
		B(joints, "RightElbow", A(0.20, 0, 0), 0.92 * env)
		B(joints, "LeftHip", A(0.20 + kick, 0, -0.08), 0.88 * env)
		B(joints, "LeftKnee", A(-0.45 - kick, 0, 0), 0.88 * env)
		B(joints, "RightHip", A(0.20 - kick, 0, 0.08), 0.88 * env)
		B(joints, "RightKnee", A(-0.45 + kick, 0, 0), 0.88 * env)
	elseif style == "RingToss" then
		-- Underhand toss: the right arm swings from behind to forward-up.
		local back = windup(a, 0.3)
		local toss = release(a, 0.3)
		B(joints, "Waist", A(-0.10 * back + 0.10 * toss, 0.35 * back - 0.30 * toss, 0), 0.92 * env)
		B(joints, "RightShoulder", A(-0.85 * back + 1.75 * toss, 0, 0.20), 0.98 * env)
		B(joints, "RightElbow", A(0.20, 0, 0), 0.92 * env)
		B(joints, "LeftShoulder", A(0.45 * back, 0, -0.55), 0.90 * env)
		B(joints, "LeftHip", A(0.35 * toss, 0, 0), 0.86 * env)
		B(joints, "LeftKnee", A(-0.45 * toss, 0, 0), 0.86 * env)
	elseif style == "Glide" then
		-- Body flat out, arms spread like wings, ears swept back.
		B(joints, "Root", CFrame.new(0, 0.30 * env, 0) * A(-0.85 * env, 0, math.sin(a * math.pi * 2) * 0.12), 0.94 * env)
		B(joints, "Neck", A(0.70 * env, 0, 0), 0.90 * env)
		B(joints, "LeftShoulder", A(0.10, 0, -1.50 * env), 0.96 * env)
		B(joints, "RightShoulder", A(0.10, 0, 1.50 * env), 0.96 * env)
		B(joints, "LeftHip", A(-0.25 * env, 0, -0.08), 0.90 * env)
		B(joints, "RightHip", A(-0.25 * env, 0, 0.08), 0.90 * env)
		B(joints, "EarL", A(-0.80 * env, 0, 0), 1)
		B(joints, "EarR", A(-0.80 * env, 0, 0), 1)
	elseif style == "FlameKick" then
		-- Lunging flying kick with the arms thrown back.
		B(joints, "Root", CFrame.new(0, 0.20 * env, 0) * A(0.25 * env, 0, 0), 0.94 * env)
		B(joints, "Waist", A(0.20 * env, 0, 0), 0.92 * env)
		B(joints, "RightHip", A(1.45 * env, 0, 0.05), 0.96 * env)
		B(joints, "RightKnee", A(-0.12 * env, 0, 0), 0.94 * env)
		B(joints, "LeftHip", A(-0.30 * env, 0, -0.05), 0.92 * env)
		B(joints, "LeftKnee", A(-1.30 * env, 0, 0), 0.92 * env)
		B(joints, "LeftShoulder", A(-0.95 * env, 0, -0.35 * env), 0.94 * env)
		B(joints, "RightShoulder", A(-0.95 * env, 0, 0.35 * env), 0.94 * env)
	elseif style == "Levitate" then
		-- Cross-legged float, palms down at the sides.
		local bob = math.sin(a * math.pi * 3) * 0.08
		B(joints, "Root", CFrame.new(0, (0.55 + bob) * env, 0), 0.94 * env)
		B(joints, "Neck", A(-0.12 * env, 0, 0), 0.86 * env)
		B(joints, "LeftHip", A(1.30 * env, 0, -0.65 * env), 0.94 * env)
		B(joints, "LeftKnee", A(-2.00 * env, 0, 0), 0.94 * env)
		B(joints, "RightHip", A(1.30 * env, 0, 0.65 * env), 0.94 * env)
		B(joints, "RightKnee", A(-2.00 * env, 0, 0), 0.94 * env)
		B(joints, "LeftShoulder", A(0.30 * env, 0, -0.85 * env), 0.94 * env)
		B(joints, "LeftElbow", A(0.35 * env, 0, 0), 0.90 * env)
		B(joints, "RightShoulder", A(0.30 * env, 0, 0.85 * env), 0.94 * env)
		B(joints, "RightElbow", A(0.35 * env, 0, 0), 0.90 * env)
	elseif style == "Breakaway" then
		-- Wrench free: shoulders twist hard, arms flung out and back.
		local twist = math.sin(a * math.pi * 2) * env
		B(joints, "Root", CFrame.new(0, 0.25 * env, 0) * A(0.15 * env, 0.45 * twist, 0), 0.94 * env)
		B(joints, "Waist", A(0.20 * env, 0.65 * twist, 0), 0.94 * env)
		B(joints, "LeftShoulder", A(-0.60 * env, 0, -1.30 * env), 0.96 * env)
		B(joints, "RightShoulder", A(-0.60 * env, 0, 1.30 * env), 0.96 * env)
		B(joints, "LeftHip", A(0.55 * env, 0, -0.20), 0.88 * env)
		B(joints, "LeftKnee", A(-0.80 * env, 0, 0), 0.88 * env)
	elseif style == "ShoulderCharge" then
		-- Lead with the left shoulder, right fist cocked back.
		B(joints, "Root", CFrame.new(0, -0.10 * env, 0) * A(-0.38 * env, 0.55 * env, 0), 0.96 * env)
		B(joints, "Waist", A(-0.25 * env, 0.25 * env, 0), 0.94 * env)
		B(joints, "Neck", A(0.30 * env, -0.55 * env, 0), 0.90 * env)
		B(joints, "LeftShoulder", A(0.35 * env, 0, 0.30 * env), 0.96 * env)
		B(joints, "LeftElbow", A(1.80 * env, 0, 0), 0.95 * env)
		B(joints, "RightShoulder", A(-0.55 * env, 0, 0.25 * env), 0.94 * env)
		B(joints, "RightElbow", A(1.60 * env, 0, 0), 0.92 * env)
		B(joints, "LeftHip", A(0.70 * env, 0, 0), 0.88 * env)
		B(joints, "LeftKnee", A(-0.85 * env, 0, 0), 0.88 * env)
	elseif style == "EmeraldLink" then
		-- Hands meet at the chest, then rise to the sky.
		local join = windup(a, 0.4)
		local rise = release(a, 0.4)
		B(joints, "Root", CFrame.new(0, 0.18 * rise, 0), 0.90 * env)
		B(joints, "Waist", A(0.20 * rise, 0, 0), 0.90 * env)
		B(joints, "Neck", A(-0.15 * join + 0.45 * rise, 0, 0), 0.88 * env)
		B(joints, "LeftShoulder", A(1.05 * join + 2.80 * rise, 0, 0.55 * join), 0.96 * env)
		B(joints, "LeftElbow", A(1.55 * join + 0.15 * rise, 0, 0), 0.94 * env)
		B(joints, "RightShoulder", A(1.05 * join + 2.80 * rise, 0, -0.55 * join), 0.96 * env)
		B(joints, "RightElbow", A(1.55 * join + 0.15 * rise, 0, 0), 0.94 * env)
	elseif style == "GodsTrickeryAscend" then
		-- Sinister levitation liftoff: rises smoothly off the floor, chest arched, clawed arms flung wide!
		local lift = easeOutCubic(a)
		local flare = math.sin(a * math.pi)
		B(joints, "Root", CFrame.new(0, 1.15 * lift, 0) * A(0.18 * flare - 0.10 * lift, 0, 0), 0.96 * env)
		B(joints, "Waist", A(0.24 * flare, 0, 0), 0.92 * env)
		B(joints, "Neck", A(0.28 * flare, 0, 0.16 * lift), 0.92 * env)
		B(joints, "Jaw", A(0.48 * flare, 0, 0), 0.95 * env)
		B(joints, "LeftShoulder", A(0.35 * flare, 0, -0.95 * flare - 0.35 * lift), 0.96 * env)
		B(joints, "LeftElbow", A(0.42 * flare + 0.35 * lift, 0, 0), 0.92 * env)
		B(joints, "RightShoulder", A(0.35 * flare, 0, 0.95 * flare + 0.35 * lift), 0.96 * env)
		B(joints, "RightElbow", A(0.42 * flare + 0.35 * lift, 0, 0), 0.92 * env)
	elseif style == "MockBow" then
		-- Theatrical mocking bow: one arm sweeps across the body, the other flares behind.
		B(joints, "Root", CFrame.new(0, -0.12 * env, 0), 0.90 * env)
		B(joints, "Waist", A(-0.75 * env, 0, 0), 0.96 * env)
		B(joints, "Neck", A(0.35 * env, 0.20 * env, 0), 0.90 * env)
		B(joints, "RightShoulder", A(0.95 * env, 0, -0.65 * env), 0.96 * env)
		B(joints, "RightElbow", A(1.25 * env, 0, 0), 0.94 * env)
		B(joints, "LeftShoulder", A(-0.55 * env, 0, -0.95 * env), 0.94 * env)
		B(joints, "LeftElbow", A(0.25 * env, 0, 0), 0.90 * env)
		B(joints, "RightHip", A(-0.35 * env, 0, 0), 0.88 * env)
		B(joints, "RightKnee", A(-0.25 * env, 0, 0), 0.88 * env)
	elseif style == "GlitchTwitch" then
		-- Stepped, jerky offsets like a corrupted video frame.
		local step = math.floor(a * 16)
		local n1, n2, n3 = noise(step + 1), noise(step + 7), noise(step + 13)
		B(joints, "Root", CFrame.new(0.35 * n1, 0.10 * n2, 0.25 * n3) * A(0.15 * n2, 0.55 * n3, 0.25 * n1), 0.96 * env)
		B(joints, "Neck", A(0.70 * n2, 0.80 * n3, 0.40 * n1), 0.94 * env)
		B(joints, "LeftShoulder", A(1.4 * n1, 0, -0.9 + 0.6 * n3), 0.94 * env)
		B(joints, "RightShoulder", A(1.4 * n3, 0, 0.9 + 0.6 * n2), 0.94 * env)
		B(joints, "LeftElbow", A(1.0 + n2, 0, 0), 0.90 * env)
		B(joints, "RightElbow", A(1.0 + n1, 0, 0), 0.90 * env)
	elseif style == "VoidStomp" then
		-- Knee raised with the arms high, then a stomp that throws the arms wide.
		local lift = windup(a, 0.38)
		local stomp = release(a, 0.38)
		B(joints, "Root", CFrame.new(0, 0.20 * lift - 0.45 * stomp, 0) * A(0.10 * lift - 0.30 * stomp, 0, 0), 0.96 * env)
		B(joints, "Waist", A(0.20 * lift - 0.35 * stomp, 0, 0), 0.94 * env)
		B(joints, "RightHip", A(1.55 * lift + 0.40 * stomp, 0, 0.10), 0.96 * env)
		B(joints, "RightKnee", A(-1.65 * lift - 0.50 * stomp, 0, 0), 0.94 * env)
		B(joints, "LeftHip", A(0.60 * stomp, 0, -0.25 * stomp), 0.90 * env)
		B(joints, "LeftKnee", A(-0.25 * lift - 0.80 * stomp, 0, 0), 0.90 * env)
		B(joints, "LeftShoulder", A(2.30 * lift + 0.30 * stomp, 0, -0.55 * lift - 1.40 * stomp), 0.96 * env)
		B(joints, "RightShoulder", A(2.30 * lift + 0.30 * stomp, 0, 0.55 * lift + 1.40 * stomp), 0.96 * env)
	elseif style == "ShellBrace" then
		-- Hunched juggernaut: forearms crossed in front, wide braced stance.
		B(joints, "Root", CFrame.new(0, -0.20 * env, 0) * A(-0.25 * env, 0, 0), 0.94 * env)
		B(joints, "Waist", A(-0.50 * env, 0, 0), 0.96 * env)
		B(joints, "Neck", A(0.35 * env, 0, 0), 0.90 * env)
		B(joints, "LeftShoulder", A(1.30 * env, 0, 0.70 * env), 0.96 * env)
		B(joints, "LeftElbow", A(1.40 * env, 0, 0), 0.95 * env)
		B(joints, "RightShoulder", A(1.30 * env, 0, -0.70 * env), 0.96 * env)
		B(joints, "RightElbow", A(1.40 * env, 0, 0), 0.95 * env)
		B(joints, "LeftHip", A(0.45 * env, 0, -0.35 * env), 0.90 * env)
		B(joints, "LeftKnee", A(-0.70 * env, 0, 0), 0.90 * env)
		B(joints, "RightHip", A(0.45 * env, 0, 0.35 * env), 0.90 * env)
		B(joints, "RightKnee", A(-0.70 * env, 0, 0), 0.90 * env)
	elseif style == "PredatorCrouch" then
		-- Drop almost to all fours, claws ready, eyes up.
		B(joints, "Root", CFrame.new(0, -0.75 * env, 0) * A(-0.55 * env, 0, 0), 0.96 * env)
		B(joints, "Waist", A(-0.35 * env, 0, 0), 0.94 * env)
		B(joints, "Neck", A(0.65 * env, 0, 0), 0.92 * env)
		B(joints, "LeftShoulder", A(0.75 * env, 0, -0.50 * env), 0.96 * env)
		B(joints, "LeftElbow", A(0.95 * env, 0, 0), 0.94 * env)
		B(joints, "RightShoulder", A(0.75 * env, 0, 0.50 * env), 0.96 * env)
		B(joints, "RightElbow", A(0.95 * env, 0, 0), 0.94 * env)
		B(joints, "LeftHip", A(1.35 * env, 0, -0.25), 0.92 * env)
		B(joints, "LeftKnee", A(-1.90 * env, 0, 0), 0.92 * env)
		B(joints, "RightHip", A(1.35 * env, 0, 0.25), 0.92 * env)
		B(joints, "RightKnee", A(-1.90 * env, 0, 0), 0.92 * env)
	elseif style == "SnareKneel" then
		-- Kneel on one knee and press the trap into the ground with both hands.
		local press = windup(a, 0.55)
		B(joints, "Root", CFrame.new(0, -0.95 * env, 0) * A(-0.20 * env, 0, 0), 0.96 * env)
		B(joints, "Waist", A(-0.55 * env - 0.15 * press, 0, 0), 0.94 * env)
		B(joints, "Neck", A(-0.20 * env, 0, 0), 0.88 * env)
		B(joints, "RightHip", A(1.50 * env, 0, 0), 0.94 * env)
		B(joints, "RightKnee", A(-1.50 * env, 0, 0), 0.94 * env)
		B(joints, "LeftHip", A(0.15 * env, 0, 0), 0.94 * env)
		B(joints, "LeftKnee", A(-1.85 * env, 0, 0), 0.94 * env)
		B(joints, "LeftShoulder", A(0.55 * env + 0.35 * press, 0, -0.15), 0.96 * env)
		B(joints, "LeftElbow", A(0.30 * env, 0, 0), 0.92 * env)
		B(joints, "RightShoulder", A(0.55 * env + 0.35 * press, 0, 0.15), 0.96 * env)
		B(joints, "RightElbow", A(0.30 * env, 0, 0), 0.92 * env)
	elseif style == "FeintLunge" then
		-- A fast fake lunge forward, then a taunting snap back upright.
		local lunge = windup(a, 0.3)
		local back = release(a, 0.3)
		B(joints, "Root", CFrame.new(0, -0.25 * lunge, 0) * A(-0.55 * lunge + 0.22 * back, 0, 0), 0.96 * env)
		B(joints, "Waist", A(-0.30 * lunge + 0.25 * back, 0, 0), 0.94 * env)
		B(joints, "Neck", A(0.35 * lunge + 0.15 * back, 0, 0.25 * back), 0.90 * env)
		B(joints, "RightShoulder", A(1.70 * lunge - 0.20 * back, 0, 0.15), 0.96 * env)
		B(joints, "RightElbow", A(0.20 * lunge + 0.80 * back, 0, 0), 0.92 * env)
		B(joints, "LeftShoulder", A(-0.40 * lunge, 0, -0.40 * back), 0.92 * env)
		B(joints, "LeftHip", A(0.85 * lunge, 0, 0), 0.90 * env)
		B(joints, "LeftKnee", A(-1.05 * lunge, 0, 0), 0.90 * env)
		B(joints, "RightHip", A(-0.45 * lunge, 0, 0), 0.90 * env)
	elseif style == "PounceLeap" then
		-- Crouch, then a stretched-out leap with the claws reaching forward.
		local crouch = windup(a, 0.25)
		local leap = release(a, 0.25)
		B(joints, "Root", CFrame.new(0, -0.55 * crouch + 0.20 * leap, 0) * A(-0.35 * crouch - 0.45 * leap, 0, 0), 0.96 * env)
		B(joints, "Waist", A(-0.30 * crouch + 0.10 * leap, 0, 0), 0.94 * env)
		B(joints, "Neck", A(0.40 * crouch + 0.45 * leap, 0, 0), 0.90 * env)
		B(joints, "LeftShoulder", A(-0.80 * crouch + 2.55 * leap, 0, -0.30), 0.96 * env)
		B(joints, "LeftElbow", A(0.35 * leap, 0, 0), 0.92 * env)
		B(joints, "RightShoulder", A(-0.80 * crouch + 2.55 * leap, 0, 0.30), 0.96 * env)
		B(joints, "RightElbow", A(0.35 * leap, 0, 0), 0.92 * env)
		B(joints, "LeftHip", A(1.25 * crouch - 0.70 * leap, 0, -0.10), 0.92 * env)
		B(joints, "LeftKnee", A(-1.75 * crouch - 0.40 * leap, 0, 0), 0.92 * env)
		B(joints, "RightHip", A(1.25 * crouch - 0.70 * leap, 0, 0.10), 0.92 * env)
		B(joints, "RightKnee", A(-1.75 * crouch - 0.40 * leap, 0, 0), 0.92 * env)
	elseif style == "PounceLand" then
		-- Heavy landing: deep crouch, claws slammed into the ground.
		local hit = 1 - easeOutCubic(math.min(1, a * 1.4))
		B(joints, "Root", CFrame.new(0, -0.85 * env, 0) * A(-0.50 * env, 0, 0), 0.96 * env)
		B(joints, "Waist", A(-0.45 * env - 0.10 * hit, 0, 0), 0.96 * env)
		B(joints, "Neck", A(0.55 * env, 0, 0), 0.90 * env)
		B(joints, "LeftShoulder", A(0.95 * env, 0, -0.55 * env), 0.96 * env)
		B(joints, "LeftElbow", A(0.25, 0, 0), 0.92 * env)
		B(joints, "RightShoulder", A(0.95 * env, 0, 0.55 * env), 0.96 * env)
		B(joints, "RightElbow", A(0.25, 0, 0), 0.92 * env)
		B(joints, "LeftHip", A(1.40 * env, 0, -0.35), 0.94 * env)
		B(joints, "LeftKnee", A(-2.00 * env, 0, 0), 0.94 * env)
		B(joints, "RightHip", A(1.40 * env, 0, 0.35), 0.94 * env)
		B(joints, "RightKnee", A(-2.00 * env, 0, 0), 0.94 * env)
	elseif style == "ClawSlash" then
		-- Wide cross-body claw swipe.
		local cock = windup(a, 0.28)
		local slash = release(a, 0.28)
		B(joints, "Root", CFrame.new(0, -0.10 * env, 0) * A(-0.20 * env, -0.35 * cock + 0.45 * slash, 0), 0.96 * env)
		B(joints, "Waist", A(-0.15 * env, -0.45 * cock + 0.65 * slash, 0), 0.96 * env)
		B(joints, "RightShoulder", A(1.10 * cock + 1.20 * slash, 0, 1.10 * cock - 0.60 * slash), 0.98 * env)
		B(joints, "RightElbow", A(0.90 * cock + 0.15 * slash, 0, 0), 0.94 * env)
		B(joints, "LeftShoulder", A(0.50 * env, 0, -0.60 * env), 0.90 * env)
		B(joints, "LeftElbow", A(0.80 * env, 0, 0), 0.90 * env)
	elseif style == "EclipseRise" then
		-- Arms spread up to a dark sun, head thrown back, lifting off the ground.
		local rise = easeOutCubic(math.min(1, a * 1.8))
		B(joints, "Root", CFrame.new(0, 0.50 * rise * env, 0) * A(0.18 * rise, 0, 0), 0.96 * env)
		B(joints, "Waist", A(0.35 * rise, 0, 0), 0.94 * env)
		B(joints, "Neck", A(0.60 * rise, 0, 0), 0.92 * env)
		B(joints, "LeftShoulder", A(2.40 * rise, 0, -0.80 * rise), 0.96 * env)
		B(joints, "RightShoulder", A(2.40 * rise, 0, 0.80 * rise), 0.96 * env)
		B(joints, "LeftHip", A(0.15 * rise, 0, -0.15 * rise), 0.86 * env)
		B(joints, "RightHip", A(0.15 * rise, 0, 0.15 * rise), 0.86 * env)
	elseif style == "ChaosBurst" then
		-- Curl in tight, then explode into a star.
		local curl = windup(a, 0.35)
		local burst = release(a, 0.35)
		B(joints, "Root", CFrame.new(0, -0.25 * curl + 0.35 * burst, 0) * A(-0.45 * curl + 0.12 * burst, 0, 0), 0.96 * env)
		B(joints, "Waist", A(-0.40 * curl + 0.35 * burst, 0, 0), 0.94 * env)
		B(joints, "Neck", A(0.20 * curl + 0.40 * burst, 0, 0), 0.90 * env)
		B(joints, "LeftShoulder", A(1.30 * curl + 0.60 * burst, 0, 0.40 * curl - 1.70 * burst), 0.98 * env)
		B(joints, "LeftElbow", A(1.70 * curl, 0, 0), 0.94 * env)
		B(joints, "RightShoulder", A(1.30 * curl + 0.60 * burst, 0, -0.40 * curl + 1.70 * burst), 0.98 * env)
		B(joints, "RightElbow", A(1.70 * curl, 0, 0), 0.94 * env)
		B(joints, "LeftHip", A(1.10 * curl, 0, -0.55 * burst), 0.92 * env)
		B(joints, "LeftKnee", A(-1.50 * curl, 0, 0), 0.92 * env)
		B(joints, "RightHip", A(1.10 * curl, 0, 0.55 * burst), 0.92 * env)
		B(joints, "RightKnee", A(-1.50 * curl, 0, 0), 0.92 * env)
	elseif style == "OverdriveScream" then
		-- Power-up: fists clenched low, chest out, head back, then one fist thrown up.
		local power = windup(a, 0.55)
		local fist = release(a, 0.55)
		local shake = math.sin(a * math.pi * 30) * 0.03 * power
		B(joints, "Root", CFrame.new(shake, 0.20 * env, 0) * A(0.10 * power, 0, 0), 0.96 * env)
		B(joints, "Waist", A(0.40 * power + 0.15 * fist, 0, 0), 0.96 * env)
		B(joints, "Neck", A(0.55 * power + 0.20 * fist, 0, 0), 0.92 * env)
		B(joints, "LeftShoulder", A(-0.25 * power, 0, -0.60 * power), 0.96 * env)
		B(joints, "LeftElbow", A(0.65 * power, 0, 0), 0.94 * env)
		B(joints, "RightShoulder", A(-0.25 * power + 3.00 * fist, 0, 0.60 * power - 0.30 * fist), 0.98 * env)
		B(joints, "RightElbow", A(0.65 * power, 0, 0), 0.94 * env)
		B(joints, "LeftHip", A(0.25 * env, 0, -0.30 * env), 0.88 * env)
		B(joints, "RightHip", A(0.25 * env, 0, 0.30 * env), 0.88 * env)
		B(joints, "LeftKnee", A(-0.45 * env, 0, 0), 0.88 * env)
		B(joints, "RightKnee", A(-0.45 * env, 0, 0), 0.88 * env)
	elseif style == "AuraDashCast" then
		-- Superhero dash: body stretched forward, arms swept back.
		B(joints, "Root", CFrame.new(0, 0.15 * env, 0) * A(-0.80 * env, 0, 0), 0.96 * env)
		B(joints, "Neck", A(0.60 * env, 0, 0), 0.90 * env)
		B(joints, "LeftShoulder", A(-1.05 * env, 0, -0.25 * env), 0.96 * env)
		B(joints, "RightShoulder", A(-1.05 * env, 0, 0.25 * env), 0.96 * env)
		B(joints, "LeftHip", A(-0.35 * env, 0, 0), 0.92 * env)
		B(joints, "LeftKnee", A(-0.50 * env, 0, 0), 0.90 * env)
		B(joints, "RightHip", A(-0.20 * env, 0, 0), 0.92 * env)
		B(joints, "RightKnee", A(-0.85 * env, 0, 0), 0.90 * env)
	elseif style == "HomingKick" then
		-- Flying homing kick: one leg spear-straight, the other tucked.
		B(joints, "Root", CFrame.new(0, 0.20 * env, 0) * A(-0.45 * env, 0, 0), 0.96 * env)
		B(joints, "RightHip", A(1.30 * env, 0, 0), 0.96 * env)
		B(joints, "RightKnee", A(-0.08 * env, 0, 0), 0.94 * env)
		B(joints, "LeftHip", A(0.90 * env, 0, 0), 0.92 * env)
		B(joints, "LeftKnee", A(-1.75 * env, 0, 0), 0.92 * env)
		B(joints, "LeftShoulder", A(-0.70 * env, 0, -0.55 * env), 0.94 * env)
		B(joints, "RightShoulder", A(-0.70 * env, 0, 0.55 * env), 0.94 * env)
	elseif style == "SonicLaunch" then
		-- Deep crouch, then a spring straight up into the barrage.
		local load = windup(a, 0.4)
		local go = release(a, 0.4)
		B(joints, "Root", CFrame.new(0, -0.60 * load + 0.50 * go, 0) * A(-0.30 * load, 0, 0), 0.96 * env)
		B(joints, "LeftShoulder", A(-0.90 * load + 2.80 * go, 0, -0.20), 0.96 * env)
		B(joints, "RightShoulder", A(-0.90 * load + 2.80 * go, 0, 0.20), 0.96 * env)
		B(joints, "LeftHip", A(1.35 * load - 0.15 * go, 0, 0), 0.94 * env)
		B(joints, "LeftKnee", A(-1.90 * load, 0, 0), 0.94 * env)
		B(joints, "RightHip", A(1.35 * load - 0.15 * go, 0, 0), 0.94 * env)
		B(joints, "RightKnee", A(-1.90 * load, 0, 0), 0.94 * env)
	elseif style == "HomingCurl" then
		-- Jump, curl into a ball and flip forward twice.
		local flip = easeInOutCubic(a) * math.pi * 4
		B(joints, "Root", CFrame.new(0, 0.45 * env, 0) * A(-flip * env, 0, 0), 0.98 * env)
		B(joints, "Waist", A(-0.45 * env, 0, 0), 0.94 * env)
		B(joints, "Neck", A(-0.30 * env, 0, 0), 0.90 * env)
		B(joints, "LeftShoulder", A(1.10 * env, 0, 0.30 * env), 0.96 * env)
		B(joints, "LeftElbow", A(1.60 * env, 0, 0), 0.94 * env)
		B(joints, "RightShoulder", A(1.10 * env, 0, -0.30 * env), 0.96 * env)
		B(joints, "RightElbow", A(1.60 * env, 0, 0), 0.94 * env)
		B(joints, "LeftHip", A(1.55 * env, 0, 0), 0.94 * env)
		B(joints, "LeftKnee", A(-2.10 * env, 0, 0), 0.94 * env)
		B(joints, "RightHip", A(1.55 * env, 0, 0), 0.94 * env)
		B(joints, "RightKnee", A(-2.10 * env, 0, 0), 0.94 * env)
	elseif style == "OverloadCharge" then
		-- Hunched and shaking, arms rigid and spread low while the energy builds.
		local shake = math.sin(a * math.pi * 36) * 0.05
		B(joints, "Root", CFrame.new(shake, -0.25 * env, 0) * A(-0.20 * env, 0, shake), 0.96 * env)
		B(joints, "Waist", A(-0.40 * env, 0, 0), 0.94 * env)
		B(joints, "Neck", A(-0.20 * env, 0, 0), 0.90 * env)
		B(joints, "LeftShoulder", A(-0.30 * env, 0, -0.55 * env), 0.96 * env)
		B(joints, "LeftElbow", A(0.90 * env, 0, 0), 0.94 * env)
		B(joints, "RightShoulder", A(-0.30 * env, 0, 0.55 * env), 0.96 * env)
		B(joints, "RightElbow", A(0.90 * env, 0, 0), 0.94 * env)
		B(joints, "LeftHip", A(0.60 * env, 0, -0.30), 0.90 * env)
		B(joints, "LeftKnee", A(-0.95 * env, 0, 0), 0.90 * env)
		B(joints, "RightHip", A(0.60 * env, 0, 0.30), 0.90 * env)
		B(joints, "RightKnee", A(-0.95 * env, 0, 0), 0.90 * env)
	elseif style == "OverloadRelease" then
		-- The energy bursts out: arms and chest thrown open, rising off the ground.
		local open = easeOutCubic(math.min(1, a * 2.5))
		B(joints, "Root", CFrame.new(0, 0.40 * open * env, 0) * A(0.20 * open, 0, 0), 0.96 * env)
		B(joints, "Waist", A(0.40 * open, 0, 0), 0.96 * env)
		B(joints, "Neck", A(0.50 * open, 0, 0), 0.92 * env)
		B(joints, "LeftShoulder", A(0.80 * open, 0, -1.60 * open), 0.98 * env)
		B(joints, "RightShoulder", A(0.80 * open, 0, 1.60 * open), 0.98 * env)
		B(joints, "LeftHip", A(0, 0, -0.40 * open), 0.90 * env)
		B(joints, "RightHip", A(0, 0, 0.40 * open), 0.90 * env)
	elseif style == "LiftHold" then
		-- One hand raised high lifting the target, the other palm forward to steady it.
		local lift = easeOutCubic(math.min(1, a * 2.2))
		B(joints, "Root", CFrame.new(0, 0.30 * env, 0) * A(0.10 * env, 0, 0), 0.94 * env)
		B(joints, "Waist", A(0.15 * lift, 0.15 * lift, 0), 0.92 * env)
		B(joints, "Neck", A(0.35 * lift, 0, 0), 0.90 * env)
		B(joints, "RightShoulder", A(1.40 + 1.55 * lift, 0, 0.15), 0.98 * env)
		B(joints, "RightElbow", A(0.20, 0, 0), 0.94 * env)
		B(joints, "LeftShoulder", A(1.50 * env, 0.20, -0.20), 0.96 * env)
		B(joints, "LeftElbow", A(0.25, 0, 0), 0.92 * env)
		B(joints, "LeftHip", A(0.35 * env, 0, -0.10), 0.86 * env)
		B(joints, "LeftKnee", A(-0.60 * env, 0, 0), 0.86 * env)
	end
end

-- 15 Expressive Comic-Snappy R15 Skill Cast Animations for ALL Survivor & Killer Abilities!
local function applySkillCastPose(joints: JointMap, style: string, a: number)
	local env = math.sin(math.clamp(a, 0, 1) * math.pi)
	if env <= 0.01 then
		return
	end
	if style == "SpinDash" then
		local p = math.sin(a * math.pi)
		blendJoint(joints, "Root", CFrame.new(0, -0.22 * p, 0) * CFrame.Angles(-0.50 * p, 0, 0), 0.94 * env)
		blendJoint(joints, "Waist", CFrame.Angles(-0.36 * p, 0, 0), 0.94 * env)
		blendJoint(joints, "Neck", CFrame.Angles(0.56 * p, 0, 0), 0.92 * env)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-1.28 * p, 0, -0.34 * p), 0.96 * env)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.36 * p, 0, 0), 0.92 * env)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-1.28 * p, 0, 0.34 * p), 0.96 * env)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.36 * p, 0, 0), 0.92 * env)
	elseif style == "ChaosSpearThrow" then
		-- Shadow iconic side-twist Chaos Spear hurl: wind back (0..0.28) -> snappy forward hurl (0.28..1)!
		local w = env
		local throwP = if a < 0.28 then -(a / 0.28) else easeOutCubic((a - 0.28) / 0.42)
		local yaw = -0.65 * (if a < 0.28 then (a / 0.28) else (1 - throwP * 1.85))
		blendJoint(joints, "Root", CFrame.new(0, 0.18 * w, 0) * CFrame.Angles(0.08 * throwP, yaw * 0.4, 0), 0.94 * w)
		blendJoint(joints, "Waist", CFrame.Angles(-0.10, yaw, 0), 0.96 * w)
		blendJoint(joints, "Neck", CFrame.Angles(0.06, -yaw * 0.72, 0), 0.92 * w)
		blendJoint(joints, "RightShoulder", CFrame.Angles(1.75 * math.max(0, throwP) + 0.55 * math.max(0, -throwP), yaw * 0.3, 0.32 * math.max(0, -throwP)), 0.98 * w)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.18 + 0.95 * math.max(0, -throwP), 0, 0), 0.95 * w)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.65, 0, -0.45), 0.90 * w)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.55, 0, 0), 0.88 * w)
	elseif style == "FireTornadoSpin" then
		-- Blaze graceful high-speed 720° flaming pirouette spin!
		local spinY = easeInOutCubic(a) * math.pi * 4
		blendJoint(joints, "Root", CFrame.new(0, 0.36 * env, 0) * CFrame.Angles(0.06 * env, spinY, 0), 0.98 * env)
		blendJoint(joints, "Waist", CFrame.Angles(0.16 * env, 0, 0), 0.90 * env)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.15, 0, -1.42 * env), 0.96 * env)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.24, 0, 0), 0.90 * env)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.15, 0, 1.42 * env), 0.96 * env)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.24, 0, 0), 0.90 * env)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.75 * env, 0, -0.22), 0.92 * env)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-1.25 * env, 0, 0), 0.92 * env)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.18 * env, 0, 0.10), 0.90 * env)
	elseif style == "PsychicHoldCast" then
		-- Silver levitating two-palm telekinetic crush lock!
		local lock = easeOutCubic(math.min(1, a * 1.6))
		blendJoint(joints, "Root", CFrame.new(0, 0.42 * env, 0) * CFrame.Angles(0.12 * env, 0, 0), 0.96 * env)
		blendJoint(joints, "Waist", CFrame.Angles(-0.12 * lock, 0, 0), 0.92 * env)
		blendJoint(joints, "Neck", CFrame.Angles(0.10 * lock, 0, 0), 0.88 * env)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(1.56 * lock, 0.22 * lock, -0.28), 0.98 * env)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.32 * lock, 0, 0), 0.94 * env)
		blendJoint(joints, "RightShoulder", CFrame.Angles(1.56 * lock, -0.22 * lock, 0.28), 0.98 * env)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.32 * lock, 0, 0), 0.94 * env)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.45 * env, 0, -0.14), 0.88 * env)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.82 * env, 0, 0), 0.88 * env)
	elseif style == "HealPulseCast" then
		-- Cream gentle hovering radiant heart-open heal pulse!
		blendJoint(joints, "Root", CFrame.new(0, 0.34 * env, 0) * CFrame.Angles(0.14 * env, 0, 0), 0.94 * env)
		blendJoint(joints, "Waist", CFrame.Angles(0.20 * env, 0, 0), 0.90 * env)
		blendJoint(joints, "Neck", CFrame.Angles(0.16 * env, 0, 0), 0.88 * env)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.38 * env, 0, -1.18 * env), 0.96 * env)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.42 * env, 0, 0), 0.92 * env)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.38 * env, 0, 1.18 * env), 0.96 * env)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.42 * env, 0, 0), 0.92 * env)
		blendJoint(joints, "EarL", CFrame.Angles(0.10, 0, -0.75 * env), 1)
		blendJoint(joints, "EarR", CFrame.Angles(0.10, 0, 0.75 * env), 1)
	elseif style == "CounterParryImpact" then
		-- Knuckles explosive cross-arm counter parry shockwave!
		local snap = easeOutCubic(math.min(1, a * 2.2))
		blendJoint(joints, "Root", CFrame.new(0, 0.14 * env, 0) * CFrame.Angles(0.18 * snap, 0, 0), 0.96 * env)
		blendJoint(joints, "Waist", CFrame.Angles(0.28 * snap, 0, 0), 0.96 * env)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.32 * snap, -0.25, -1.48 * snap), 0.98 * env)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.45, 0, 0), 0.94 * env)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.32 * snap, 0.25, 1.48 * snap), 0.98 * env)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.45, 0, 0), 0.94 * env)
	elseif style == "ShieldCast" then
		local cross = if a < 0.36 then (a / 0.36) else 0
		local open = if a >= 0.36 then math.sin(((a - 0.36) / 0.64) * math.pi) else 0
		local w = math.max(cross, open)
		blendJoint(joints, "Waist", CFrame.Angles(-0.18 * cross + 0.24 * open, 0, 0), 0.92 * w)
		blendJoint(joints, "Neck", CFrame.Angles(-0.12 * cross + 0.18 * open, 0, 0), 0.86 * w)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(1.18 * cross - 0.16 * open, 0.26 * cross, 0.68 * cross - 1.38 * open), 0.96 * w)
		blendJoint(joints, "LeftElbow", CFrame.Angles(1.68 * cross + 0.28 * open, 0, 0), 0.95 * w)
		blendJoint(joints, "RightShoulder", CFrame.Angles(1.18 * cross - 0.16 * open, -0.26 * cross, -0.68 * cross + 1.38 * open), 0.96 * w)
		blendJoint(joints, "RightElbow", CFrame.Angles(1.68 * cross + 0.28 * open, 0, 0), 0.95 * w)
	elseif style == "WavePush" then
		local thrust = math.sin(math.min(1, a * 1.15) * math.pi)
		blendJoint(joints, "Waist", CFrame.Angles(-0.22 * thrust, 0.18 * thrust, 0), 0.92 * env)
		blendJoint(joints, "Neck", CFrame.Angles(0.18 * thrust, -0.12 * thrust, 0), 0.85 * env)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(1.52 * thrust, 0.12, -0.18), 0.96 * env)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.22 * thrust, 0, 0), 0.92 * env)
		blendJoint(joints, "RightShoulder", CFrame.Angles(1.52 * thrust, -0.12, 0.18), 0.96 * env)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.22 * thrust, 0, 0), 0.92 * env)
	elseif style == "SlamBash" then
		local up = if a < 0.32 then easeOutCubic(a / 0.32) else math.max(0, 1 - (a - 0.32) / 0.18)
		local down = if a >= 0.32 then math.sin(((a - 0.32) / 0.68) * math.pi) else 0
		local w = math.max(up, down)
		blendJoint(joints, "Root", CFrame.new(0, 0.38 * up - 0.34 * down, 0) * CFrame.Angles(0.20 * up - 0.42 * down, 0, 0), 0.94 * w)
		blendJoint(joints, "Waist", CFrame.Angles(0.30 * up - 0.48 * down, 0, 0), 0.96 * w)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(2.60 * up + 0.95 * down, 0, -0.45 * up - 0.85 * down), 0.98 * w)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.45 * up + 0.65 * down, 0, 0), 0.94 * w)
		blendJoint(joints, "RightShoulder", CFrame.Angles(2.60 * up + 0.95 * down, 0, 0.45 * up + 0.85 * down), 0.98 * w)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.45 * up + 0.65 * down, 0, 0), 0.94 * w)
	elseif style == "WarpBlink" then
		local spinY = easeInOutCubic(a) * math.pi * 2
		blendJoint(joints, "Root", CFrame.Angles(-0.28 * env, spinY, 0), 0.94 * env)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.9 * env, 0, -0.95 * env), 0.92 * env)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.8 * env, 0, 0.95 * env), 0.92 * env)
	elseif style == "HoverLift" then
		blendJoint(joints, "Root", CFrame.new(0, 0.32 * env, 0) * CFrame.Angles(0.22 * env, 0, 0), 0.92 * env)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.35 * env, 0, -1.25 * env), 0.95 * env)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.35 * env, 0, 1.25 * env), 0.95 * env)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.95 * env, 0, -0.14), 0.88 * env)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-1.45 * env, 0, 0), 0.88 * env)
	elseif style == "ScanPing" then
		blendJoint(joints, "Waist", CFrame.Angles(0.12 * env, -0.22 * env, 0), 0.84 * env)
		blendJoint(joints, "Neck", CFrame.Angles(0.18 * env, 0.16 * env, 0), 0.86 * env)
		blendJoint(joints, "RightShoulder", CFrame.Angles(1.98 * env, -0.35 * env, 0.35 * env), 0.96 * env)
		blendJoint(joints, "RightElbow", CFrame.Angles(1.35 * env, 0, 0), 0.95 * env)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.3 * env, 0, -0.45 * env), 0.82 * env)
	elseif style == "StealthTrap" then
		blendJoint(joints, "Root", CFrame.new(0, -0.45 * env, 0) * CFrame.Angles(-0.35 * env, 0, 0), 0.92 * env)
		blendJoint(joints, "Waist", CFrame.Angles(-0.48 * env, 0, 0), 0.92 * env)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.85 * env, 0.35 * env, 0.45 * env), 0.92 * env)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.85 * env, -0.35 * env, -0.45 * env), 0.92 * env)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.75 * env, 0, -0.15), 0.88 * env)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-1.15 * env, 0, 0), 0.88 * env)
		blendJoint(joints, "RightHip", CFrame.Angles(0.75 * env, 0, 0.15), 0.88 * env)
		blendJoint(joints, "RightKnee", CFrame.Angles(-1.15 * env, 0, 0), 0.88 * env)
	elseif style == "PikoHammerSwing" then
		-- Snappy comic wind-up (0..0.28) -> crushing 2-hand Piko Hammer slam (0.28..1)!
		local up = if a < 0.28 then easeOutCubic(a / 0.28) else math.max(0, 1 - (a - 0.28) / 0.16)
		local slam = if a >= 0.28 then math.sin(((a - 0.28) / 0.72) * math.pi) else 0
		local w = math.max(up, slam)
		blendJoint(joints, "Root", CFrame.new(0, 0.30 * up - 0.28 * slam, 0) * CFrame.Angles(0.26 * up - 0.48 * slam, 0, 0), 0.96 * w)
		blendJoint(joints, "Waist", CFrame.Angles(0.36 * up - 0.56 * slam, -0.28 * up + 0.38 * slam, 0), 0.98 * w)
		blendJoint(joints, "RightShoulder", CFrame.Angles(2.90 * up + 0.52 * slam, -0.20, 0.25 * up - 0.15 * slam), 0.98 * w)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.55 * up + 0.25 * slam, 0, 0), 0.95 * w)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(2.70 * up + 0.62 * slam, 0.22, -0.25 * up + 0.15 * slam), 0.96 * w)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.60 * up + 0.30 * slam, 0, 0), 0.94 * w)
	elseif style == "CrocRoar" then
		-- Vector Crocodile Bass Drop power roar: chest out, arms wide, Jaw wide open, Tail slapping!
		blendJoint(joints, "Root", CFrame.new(0, -0.14 * env, 0) * CFrame.Angles(0.10 * env, 0, 0), 0.92 * env)
		blendJoint(joints, "Waist", CFrame.Angles(0.32 * env, 0, 0), 0.94 * env)
		blendJoint(joints, "Neck", CFrame.Angles(0.28 * env, 0, 0), 0.92 * env)
		blendJoint(joints, "Jaw", CFrame.Angles(0.64 * env, 0, 0), 1.0)
		blendJoint(joints, "Tail", CFrame.Angles(-0.22 * env, math.sin(a * math.pi * 4) * 0.45, 0), 1.0)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.35 * env, 0, -1.24 * env), 0.94 * env)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.35 * env, 0, 1.24 * env), 0.94 * env)
	else
		applyExtraCastPose(joints, style, a, env)
	end
end

-- Phase 2 Dedicated Continuous Poses
local function applyCrimsonPursuitPose(joints: JointMap, phase: string, t: number, archetype: string?)
	local jawSign = if archetype == "OriginalX" then -1 else 1
	if phase == "Telegraph" then
		local tremble = math.sin(t * 58) * 0.08
		blendJoint(joints, "Root", CFrame.new(0, -0.35, 0) * CFrame.Angles(-0.28, tremble, 0), 1)
		blendJoint(joints, "Waist", CFrame.Angles(-0.42, 0, tremble * 0.5), 1)
		blendJoint(joints, "Neck", CFrame.Angles(0.45, 0, -tremble), 1)
		blendJoint(joints, "Jaw", CFrame.Angles((0.55 + math.sin(t * 32) * 0.10) * jawSign, 0, 0), 1)
		blendJoint(joints, "RightShoulder", CFrame.Angles(1.38, -0.15, 0.28), 1)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.35, 0, 0), 1)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.85, 0, -0.45), 1)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.65, 0, 0), 1)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.68, 0, -0.14), 1)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-1.12, 0, 0), 1)
		blendJoint(joints, "RightHip", CFrame.Angles(0.42, 0, 0.14), 1)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.88, 0, 0), 1)
	else
		local wave = math.sin(t * 14) * 0.06
		blendJoint(joints, "Root", CFrame.new(0, 0.38 + wave, 0) * CFrame.Angles(-0.74, 0, wave * 0.7), 1)
		blendJoint(joints, "Waist", CFrame.Angles(-0.22, -0.26, 0), 1)
		blendJoint(joints, "Neck", CFrame.Angles(0.78, 0.20, 0), 1)
		blendJoint(joints, "Jaw", CFrame.Angles((0.65 + math.sin(t * 22) * 0.08) * jawSign, 0, 0), 1)
		blendJoint(joints, "RightShoulder", CFrame.Angles(2.18, -0.12, 0.10), 1)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.12, 0, 0), 1)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-1.20, 0.18, -0.44), 1)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.38, 0, 0), 1)
		blendJoint(joints, "LeftHip", CFrame.Angles(-0.35 + wave, 0, -0.12), 1)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.75, 0, 0), 1)
		blendJoint(joints, "RightHip", CFrame.Angles(0.28 - wave, 0, 0.12), 1)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.55, 0, 0), 1)
	end
end

local function applyOriginalXStealthFlightPose(joints: JointMap, t: number, hSpeed: number, weight: number)
	if weight <= 0.005 then
		return
	end
	local moveT = math.clamp((hSpeed - 2.5) / 36, 0, 1)
	local bob = math.sin(t * 3.1) * 0.22
	local bank = math.sin(t * 2.1) * (0.07 + moveT * 0.05)
	local pitch = -0.10 - moveT * 0.66
	local liftY = 1.15 + bob + moveT * 0.20

	local armPitch = 0.22 * (1 - moveT) - 0.96 * moveT
	local armSpread = 0.42 + moveT * 0.16
	local elbowBend = 0.56 * (1 - moveT) + 0.26 * moveT
	local headRoll = (0.16 + math.sin(t * 2.3) * 0.07) * (1 - moveT * 0.45)

	blendJoint(joints, "Root", CFrame.new(0, liftY, 0) * CFrame.Angles(pitch, 0, bank), weight)
	blendJoint(joints, "Waist", CFrame.Angles(-0.08 - moveT * 0.14, 0, -bank * 0.45), weight)
	blendJoint(joints, "Neck", CFrame.Angles(-pitch * 0.80 + 0.10, 0, headRoll), weight)
	blendJoint(joints, "LeftShoulder", CFrame.Angles(armPitch + math.sin(t * 3.1) * 0.06, -0.12 * moveT, -armSpread), weight)
	blendJoint(joints, "LeftElbow", CFrame.Angles(elbowBend, 0, 0), weight)
	blendJoint(joints, "RightShoulder", CFrame.Angles(armPitch - math.sin(t * 3.1) * 0.06, 0.12 * moveT, armSpread), weight)
	blendJoint(joints, "RightElbow", CFrame.Angles(elbowBend, 0, 0), weight)

	local legFlutter = math.sin(t * 3.6) * 0.08
	blendJoint(joints, "RightHip", CFrame.Angles(0.46 * (1 - moveT) + 0.14 * moveT + legFlutter, 0, 0.10), weight)
	blendJoint(joints, "RightKnee", CFrame.Angles(-0.88 * (1 - moveT) - 0.62 * moveT, 0, 0), weight)
	blendJoint(joints, "LeftHip", CFrame.Angles(-0.14 * (1 - moveT) - 0.52 * moveT - legFlutter, 0, -0.10), weight)
	blendJoint(joints, "LeftKnee", CFrame.Angles(-0.34 - moveT * 0.18, 0, 0), weight)
end

local function applyMimicTransformPose(joints: JointMap, t: number)
	local spasm = math.sin(t * 44) * 0.19
	local arch = 0.28 + math.sin(t * 12) * 0.18
	blendJoint(joints, "Root", CFrame.new(0, 0.18, 0) * CFrame.Angles(arch, spasm * 0.5, spasm), 1)
	blendJoint(joints, "Waist", CFrame.Angles(0.34 + spasm * 0.5, -spasm, 0), 1)
	blendJoint(joints, "Neck", CFrame.Angles(0.46, spasm * 1.2, -spasm), 1)
	blendJoint(joints, "Jaw", CFrame.Angles(0.72, 0, 0), 1)
	blendJoint(joints, "LeftShoulder", CFrame.Angles(0.42 + spasm, -0.2, -1.28), 1)
	blendJoint(joints, "LeftElbow", CFrame.Angles(0.95, 0, 0), 1)
	blendJoint(joints, "RightShoulder", CFrame.Angles(0.42 - spasm, 0.2, 1.28), 1)
	blendJoint(joints, "RightElbow", CFrame.Angles(0.95, 0, 0), 1)
end

local function applySpinBallPose(joints: JointMap, t: number)
	local angle = t * 29.0
	blendJoint(joints, "Root", CFrame.new(0, 0.25, 0) * CFrame.Angles(-angle, 0, 0), 1)
	blendJoint(joints, "Waist", CFrame.Angles(-0.82, 0, 0), 1)
	blendJoint(joints, "Neck", CFrame.Angles(-0.65, 0, 0), 1)
	blendJoint(joints, "LeftShoulder", CFrame.Angles(1.36, 0.28, 0.62), 1)
	blendJoint(joints, "LeftElbow", CFrame.Angles(1.92, 0, 0), 1)
	blendJoint(joints, "RightShoulder", CFrame.Angles(1.36, -0.28, -0.62), 1)
	blendJoint(joints, "RightElbow", CFrame.Angles(1.92, 0, 0), 1)
	blendJoint(joints, "LeftHip", CFrame.Angles(1.78, 0, -0.14), 1)
	blendJoint(joints, "LeftKnee", CFrame.Angles(-2.36, 0, 0), 1)
	blendJoint(joints, "RightHip", CFrame.Angles(1.78, 0, 0.14), 1)
	blendJoint(joints, "RightKnee", CFrame.Angles(-2.36, 0, 0), 1)
end

local function applyCounterGuardPose(joints: JointMap, t: number)
	local pulse = math.sin(t * 12) * 0.04
	blendJoint(joints, "Waist", CFrame.Angles(-0.18, 0, 0), 0.94)
	blendJoint(joints, "LeftShoulder", CFrame.Angles(1.22 + pulse, 0.36, 0.58), 0.96)
	blendJoint(joints, "LeftElbow", CFrame.Angles(1.58, 0, 0), 0.96)
	blendJoint(joints, "RightShoulder", CFrame.Angles(1.22 - pulse, -0.36, -0.58), 0.96)
	blendJoint(joints, "RightElbow", CFrame.Angles(1.58, 0, 0), 0.96)
end

--------------------------------------------------------------------------------
-- Procedural Gameplay States for Skinned R15 (Fixes ALL Frozen A-Poses!)
--------------------------------------------------------------------------------

local function applyVaultPose(joints: JointMap, alpha: number)
	local a = math.clamp(alpha, 0, 1)
	local env = math.sin(a * math.pi)
	if env <= 0.01 then
		return
	end
	blendJoint(joints, "Root", CFrame.new(0, 0.45 * env, 0) * CFrame.Angles(-0.55 * env, 0.24 * env, -0.22 * env), 0.96 * env)
	blendJoint(joints, "Waist", CFrame.Angles(-0.28 * env, -0.22 * env, 0), 0.92 * env)
	blendJoint(joints, "RightShoulder", CFrame.Angles(1.35 * env, 0, 0.35 * env), 0.96 * env)
	blendJoint(joints, "RightElbow", CFrame.Angles(0.28, 0, 0), 0.92 * env)
	blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.78 * env, 0, -0.68 * env), 0.94 * env)
	blendJoint(joints, "LeftHip", CFrame.Angles(1.42 * env, 0, -0.20), 0.96 * env)
	blendJoint(joints, "LeftKnee", CFrame.Angles(-1.65 * env, 0, 0), 0.96 * env)
	blendJoint(joints, "RightHip", CFrame.Angles(0.45 * env, 0, 0.28 * env), 0.92 * env)
	blendJoint(joints, "RightKnee", CFrame.Angles(-1.20 * env, 0, 0), 0.92 * env)
end

local function applyChannelPose(joints: JointMap, t: number, weight: number)
	if weight <= 0.01 then
		return
	end
	local pulse = math.sin(t * 6.5) * 0.08
	blendJoint(joints, "Root", CFrame.new(0, -0.14, 0) * CFrame.Angles(-0.12, 0, 0), weight)
	blendJoint(joints, "Waist", CFrame.Angles(-0.22 + pulse * 0.4, math.sin(t * 3.2) * 0.08, 0), weight)
	blendJoint(joints, "Neck", CFrame.Angles(0.18, 0, 0), weight)
	blendJoint(joints, "LeftShoulder", CFrame.Angles(1.18 + pulse, 0.24, -0.18), weight)
	blendJoint(joints, "LeftElbow", CFrame.Angles(0.62 - pulse, 0, 0), weight)
	blendJoint(joints, "RightShoulder", CFrame.Angles(1.18 - pulse, -0.24, 0.18), weight)
	blendJoint(joints, "RightElbow", CFrame.Angles(0.62 + pulse, 0, 0), weight)
	blendJoint(joints, "LeftHip", CFrame.Angles(0.28, 0, -0.10), weight * 0.85)
	blendJoint(joints, "LeftKnee", CFrame.Angles(-0.48, 0, 0), weight * 0.85)
	blendJoint(joints, "RightHip", CFrame.Angles(0.22, 0, 0.10), weight * 0.85)
	blendJoint(joints, "RightKnee", CFrame.Angles(-0.42, 0, 0), weight * 0.85)
end

local function applyDownedCrawlPose(joints: JointMap, t: number, hSpeed: number, weight: number)
	if weight <= 0.01 then
		return
	end
	local moveT = math.clamp(hSpeed / 6, 0, 1)
	local s = math.sin(t * 7.5) * moveT
	local shiver = math.sin(t * 14) * 0.04 * (1 - moveT)
	blendJoint(joints, "Root", CFrame.new(0, -1.22, 0) * CFrame.Angles(-1.26, s * 0.12, shiver), weight)
	blendJoint(joints, "Waist", CFrame.Angles(-0.14, -s * 0.18, 0), weight)
	blendJoint(joints, "Neck", CFrame.Angles(0.95, 0, shiver * 1.5), weight)
	blendJoint(joints, "LeftShoulder", CFrame.Angles(1.65 + s * 0.65, 0.15, -0.35), weight)
	blendJoint(joints, "LeftElbow", CFrame.Angles(0.75 - math.max(0, s) * 0.35, 0, 0), weight)
	blendJoint(joints, "RightShoulder", CFrame.Angles(1.65 - s * 0.65, -0.15, 0.35), weight)
	blendJoint(joints, "RightElbow", CFrame.Angles(0.75 - math.max(0, -s) * 0.35, 0, 0), weight)
	blendJoint(joints, "LeftHip", CFrame.Angles(0.25 - s * 0.35, 0, -0.16), weight)
	blendJoint(joints, "LeftKnee", CFrame.Angles(-0.45 - math.max(0, -s) * 0.45, 0, 0), weight)
	blendJoint(joints, "RightHip", CFrame.Angles(0.25 + s * 0.35, 0, 0.16), weight)
	blendJoint(joints, "RightKnee", CFrame.Angles(-0.45 - math.max(0, s) * 0.45, 0, 0), weight)
end

local function applyStunnedPose(joints: JointMap, t: number)
	local sway = math.sin(t * 9.5) * 0.20
	local wobble = math.cos(t * 14.0) * 0.16
	blendJoint(joints, "Root", CFrame.new(0, -0.20, 0) * CFrame.Angles(0.18, sway * 0.4, sway), 0.96)
	blendJoint(joints, "Waist", CFrame.Angles(0.16, -sway * 0.6, wobble * 0.5), 0.96)
	blendJoint(joints, "Neck", CFrame.Angles(0.26, wobble, sway * 0.8), 0.98)
	blendJoint(joints, "Jaw", CFrame.Angles(0.32, 0, 0), 0.9)
	blendJoint(joints, "LeftShoulder", CFrame.Angles(1.85, 0.42, 0.48), 0.95)
	blendJoint(joints, "LeftElbow", CFrame.Angles(1.65, 0, 0), 0.95)
	blendJoint(joints, "RightShoulder", CFrame.Angles(1.85, -0.42, -0.48), 0.95)
	blendJoint(joints, "RightElbow", CFrame.Angles(1.65, 0, 0), 0.95)
	blendJoint(joints, "LeftHip", CFrame.Angles(0.28, 0, -0.16), 0.9)
	blendJoint(joints, "LeftKnee", CFrame.Angles(-0.52, 0, 0), 0.9)
	blendJoint(joints, "RightHip", CFrame.Angles(-0.12, 0, 0.16), 0.9)
	blendJoint(joints, "RightKnee", CFrame.Angles(-0.34, 0, 0), 0.9)
end

local function applyCocoonedPose(joints: JointMap, t: number)
	local struggle = math.sin(t * 5.2) * 0.08
	blendJoint(joints, "Root", CFrame.new(0, 0.30 + math.sin(t * 2.2) * 0.08, 0) * CFrame.Angles(0.10, 0, struggle * 0.4), 1)
	blendJoint(joints, "Waist", CFrame.Angles(-0.18, 0, -struggle * 0.5), 1)
	blendJoint(joints, "Neck", CFrame.Angles(-0.32, math.sin(t * 1.9) * 0.18, 0), 1)
	blendJoint(joints, "LeftShoulder", CFrame.Angles(0.65, 0.25, 0.48), 1)
	blendJoint(joints, "LeftElbow", CFrame.Angles(1.45, 0, 0), 1)
	blendJoint(joints, "RightShoulder", CFrame.Angles(0.65, -0.25, -0.48), 1)
	blendJoint(joints, "RightElbow", CFrame.Angles(1.45, 0, 0), 1)
	blendJoint(joints, "LeftHip", CFrame.Angles(0.18, 0, -0.08), 1)
	blendJoint(joints, "LeftKnee", CFrame.Angles(-0.48, 0, 0), 1)
	blendJoint(joints, "RightHip", CFrame.Angles(0.10, 0, 0.08), 1)
	blendJoint(joints, "RightKnee", CFrame.Angles(-0.36, 0, 0), 1)
end

local function applyInjuredLimpOverlay(joints: JointMap, t: number, hSpeed: number)
	local limp = math.clamp(hSpeed / 14, 0.25, 1.0)
	local dip = math.max(0, math.sin(t * 9.0)) * 0.16 * limp
	blendJoint(joints, "Waist", CFrame.Angles(-0.22 - dip * 0.5, 0.14, 0.14 + dip * 0.4), 0.55)
	-- Hold injured ribcage with left forearm while moving
	blendJoint(joints, "LeftShoulder", CFrame.Angles(0.88, 0.42, 0.58), 0.72)
	blendJoint(joints, "LeftElbow", CFrame.Angles(1.52, 0, 0), 0.76)
end

local function applyAltarKickPose(joints: JointMap, alpha: number)
	local a = math.clamp(alpha, 0, 1)
	local env = math.sin(a * math.pi)
	if env <= 0.01 then
		return
	end
	local kickP = if a < 0.35 then -(a / 0.35) else easeOutCubic((a - 0.35) / 0.35)
	blendJoint(joints, "Root", CFrame.new(0, 0.08 * env, 0) * CFrame.Angles(0.24 * kickP, -0.22 * env, 0), 0.94 * env)
	blendJoint(joints, "Waist", CFrame.Angles(0.28 * kickP, 0.28 * env, 0), 0.92 * env)
	blendJoint(joints, "RightHip", CFrame.Angles(1.65 * math.max(0, kickP) - 0.55 * math.max(0, -kickP), 0, 0.12), 0.98 * env)
	blendJoint(joints, "RightKnee", CFrame.Angles(-0.20 * math.max(0, kickP) - 1.35 * math.max(0, -kickP), 0, 0), 0.96 * env)
	blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.55 * env, 0, -0.75 * env), 0.85 * env)
	blendJoint(joints, "RightShoulder", CFrame.Angles(-0.75 * env, 0, 0.75 * env), 0.85 * env)
end

--------------------------------------------------------------------------------
-- Live Secondary Bones (Jaw, Tail, Twin Tails Rotor, Rabbit Ears Glide, Antenna!)
--------------------------------------------------------------------------------

-- Finds the closest active Survivor (or live StudioTestDummy bot) for OriginalX jaw widening & eye tracking.
local function findOriginalXNearestPrey(killerOwner: Player, origin: Vector3, maxRange: number): (Vector3?, number)
	local bestPos: Vector3? = nil
	local bestDist = maxRange

	for _, other in Players:GetPlayers() do
		if other ~= killerOwner and other:GetAttribute("MatchRole") == "Survivor" then
			local hs = other:GetAttribute("HealthState")
			if hs ~= "Eliminated" and hs ~= "Escaped" then
				local ch = other.Character
				if ch ~= nil then
					local head = ch:FindFirstChild("Head")
					local hrp = ch:FindFirstChild("HumanoidRootPart")
					local pos: Vector3? = nil
					if head ~= nil and head:IsA("BasePart") then
						pos = head.Position
					elseif hrp ~= nil and hrp:IsA("BasePart") then
						pos = hrp.Position + Vector3.new(0, 1.5, 0)
					end
					if pos ~= nil then
						local d = (pos - origin).Magnitude
						if d < bestDist then
							bestDist = d
							bestPos = pos
						end
					end
				end
			end
		end
	end

	-- Studio / admin solo bot support
	local dummy = workspace:FindFirstChild("StudioTestDummy")
	if dummy ~= nil and dummy:IsA("Model") then
		local dHum = dummy:FindFirstChildOfClass("Humanoid")
		if dHum ~= nil and dHum.Health > 0 then
			local dHead = dummy:FindFirstChild("Head")
			local dRoot = dummy:FindFirstChild("HumanoidRootPart")
			local pos: Vector3? = nil
			if dHead ~= nil and dHead:IsA("BasePart") then
				pos = dHead.Position
			elseif dRoot ~= nil and dRoot:IsA("BasePart") then
				pos = dRoot.Position + Vector3.new(0, 1.5, 0)
			end
			if pos ~= nil then
				local d = (pos - origin).Magnitude
				if d < bestDist then
					bestDist = d
					bestPos = pos
				end
			end
		end
	end

	return bestPos, bestDist
end

local function getOriginalXEyesFolder(): Folder
	if origXEyesFolder ~= nil and origXEyesFolder.Parent ~= nil then
		return origXEyesFolder
	end
	local existing = workspace:FindFirstChild("OriginalXDynamicEyes")
	if existing ~= nil and existing:IsA("Folder") then
		origXEyesFolder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "OriginalXDynamicEyes"
	folder.Parent = workspace
	origXEyesFolder = folder
	return folder
end

local function makeEyeBall(name: string, color: Color3, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Ball
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Transparency = 0
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function getOrCreateOriginalXEyeRig(owner: Player, morph: Model): OriginalXEyeRig?
	local existing = origXEyeRigs[morph]
	if existing ~= nil and existing.Model.Parent ~= nil and existing.HeadBone.Parent ~= nil then
		return existing
	end
	if existing ~= nil then
		existing.Model:Destroy()
		origXEyeRigs[morph] = nil
	end

	local headBone = morph:FindFirstChild("Head", true)
	if headBone == nil or not headBone:IsA("Bone") then
		return nil
	end

	local eyeModel = Instance.new("Model")
	eyeModel.Name = `OriginalXEyes_{owner.UserId}`
	eyeModel.Parent = getOriginalXEyesFolder()

	local scleraColor = Color3.new(0, 0, 0)
	local pupilColor = Color3.fromRGB(255, 22, 34)

	local rig: OriginalXEyeRig = {
		Owner = owner,
		Morph = morph,
		HeadBone = headBone,
		Model = eyeModel,
		LeftSclera = makeEyeBall("LeftSclera", scleraColor, eyeModel),
		RightSclera = makeEyeBall("RightSclera", scleraColor, eyeModel),
		LeftPupil = makeEyeBall("LeftPupil", pupilColor, eyeModel),
		RightPupil = makeEyeBall("RightPupil", pupilColor, eyeModel),
		CurDX = 0,
		CurDY = 0,
	}
	origXEyeRigs[morph] = rig
	return rig
end

local origXNativeEyeState: { [Model]: { CurYaw: number, CurPitch: number } } = {}

local function updateOriginalXDynamicEyes(dt: number)
	local activeMorphs: { [Model]: boolean } = {}
	local alpha = expAlpha(14, dt)

	for _, plr in Players:GetPlayers() do
		local ch = plr.Character
		if ch == nil or ch:GetAttribute("MorphArchetype") ~= "OriginalX" then
			continue
		end
		local morph = ch:FindFirstChild("SkinnedMorph")
		local charRoot = ch:FindFirstChild("HumanoidRootPart")
		if morph == nil or not morph:IsA("Model") or charRoot == nil or not charRoot:IsA("BasePart") then
			continue
		end

		-- If the upgraded 57-bone HQ rig has native 3D LeftEye/RightEye bones, animate them directly
		-- instead of spawning external floating sclera/pupil overlay Parts!
		local entry = jointCache[ch]
		if entry ~= nil and entry.Joints.LeftEye ~= nil and entry.Joints.RightEye ~= nil then
			activeMorphs[morph] = true
			local headBone = entry.Joints.Head or entry.Joints.Neck
			if headBone ~= nil and headBone:IsA("Bone") then
				local headWorldCF = headBone.TransformedWorldCFrame
				local preyPos = findOriginalXNearestPrey(plr, headWorldCF.Position, ORIGINALX_EYE_TRACK_RANGE)
				local desiredWorldDir: Vector3
				if preyPos ~= nil then
					local diff = preyPos - headWorldCF.Position
					desiredWorldDir = if diff.Magnitude > 0.05 then diff.Unit else charRoot.CFrame.LookVector
				else
					local look = charRoot.CFrame.LookVector
					local flatLook = Vector3.new(look.X, 0, look.Z)
					desiredWorldDir = if flatLook.Magnitude > 0.05 then flatLook.Unit else Vector3.new(0, 0, -1)
				end
				-- Express desired look direction in character-forward space relative to head
				local relDir = charRoot.CFrame:VectorToObjectSpace(desiredWorldDir)
				local targetYaw = math.clamp(math.atan2(-relDir.X, -relDir.Z), -0.42, 0.42)
				local targetPitch = math.clamp(math.asin(math.clamp(relDir.Y, -1, 1)), -0.32, 0.35)
				if preyPos == nil then
					local t = os.clock() + (plr.UserId % 7) * 0.6
					targetYaw += math.sin(t * 1.1) * 0.14
				end
				local st = origXNativeEyeState[morph]
				if st == nil then
					st = { CurYaw = targetYaw, CurPitch = targetPitch }
					origXNativeEyeState[morph] = st
				else
					st.CurYaw += (targetYaw - st.CurYaw) * alpha
					st.CurPitch += (targetPitch - st.CurPitch) * alpha
				end
				local eyeRot = CFrame.Angles(st.CurPitch, st.CurYaw, 0)
				local pupilRot = CFrame.Angles(st.CurPitch * 0.35, st.CurYaw * 0.35, 0)
				blendJoint(entry.Joints, "LeftEye", eyeRot, 1)
				blendJoint(entry.Joints, "RightEye", eyeRot, 1)
				blendJoint(entry.Joints, "LeftPupil", pupilRot, 1)
				blendJoint(entry.Joints, "RightPupil", pupilRot, 1)
			end
			continue
		end

		activeMorphs[morph] = true

		local rig = getOrCreateOriginalXEyeRig(plr, morph)
		if rig == nil then
			continue
		end

		local scale = morph:GetScale()
		local headWorldCF = rig.HeadBone.TransformedWorldCFrame
		local eyeMidWorld = headWorldCF:PointToWorldSpace(Vector3.new(0, ORIGINALX_LEFT_EYE_BASE.Y, ORIGINALX_LEFT_EYE_BASE.Z) * scale)

		-- In chase: track nearest survivor (or StudioTestDummy). In idle: stare horizontally forward (never down at the ground!).
		local preyPos = findOriginalXNearestPrey(plr, eyeMidWorld, ORIGINALX_EYE_TRACK_RANGE)
		local desiredWorldDir: Vector3
		if preyPos ~= nil then
			local diff = preyPos - eyeMidWorld
			desiredWorldDir = if diff.Magnitude > 0.05 then diff.Unit else charRoot.CFrame.LookVector
		else
			local look = charRoot.CFrame.LookVector
			local flatLook = Vector3.new(look.X, 0, look.Z)
			desiredWorldDir = if flatLook.Magnitude > 0.05 then flatLook.Unit else Vector3.new(0, 0, -1)
		end

		local localDir = headWorldCF:VectorToObjectSpace(desiredWorldDir)
		-- When prey passes behind OriginalX, glance cleanly to the corresponding edge of the socket
		local rawX = if localDir.Z >= -0.20 then localDir.X else (if localDir.X >= 0 then 0.85 else -0.85)
		local targetDX = math.clamp(rawX * 0.16, -0.095, 0.095)
		local idleLift = if preyPos == nil then 0.04 else 0
		local targetDY = math.clamp(localDir.Y * 0.34 + idleLift, -0.14, 0.21)

		rig.CurDX += (targetDX - rig.CurDX) * alpha
		rig.CurDY += (targetDY - rig.CurDY) * alpha

		local dx = rig.CurDX
		local dy = rig.CurDY
		local zHug = 0.044 - (dx * dx + dy * dy) * 0.25

		local leftScleraPos = (ORIGINALX_LEFT_EYE_BASE + Vector3.new(0, 0.02, 0.006)) * scale
		local rightScleraPos = (ORIGINALX_RIGHT_EYE_BASE + Vector3.new(0, 0.02, 0.006)) * scale
		local leftPupilPos = (ORIGINALX_LEFT_EYE_BASE + Vector3.new(dx, dy, zHug)) * scale
		local rightPupilPos = (ORIGINALX_RIGHT_EYE_BASE + Vector3.new(dx, dy, zHug)) * scale

		local scleraSize = Vector3.new(0.28, 0.48, 0.08) * scale
		local pupilSize = Vector3.new(0.115, 0.145, 0.080) * scale

		rig.LeftSclera.Size = scleraSize
		rig.RightSclera.Size = scleraSize
		rig.LeftPupil.Size = pupilSize
		rig.RightPupil.Size = pupilSize

		rig.LeftSclera.CFrame = headWorldCF * CFrame.new(leftScleraPos)
		rig.RightSclera.CFrame = headWorldCF * CFrame.new(rightScleraPos)
		rig.LeftPupil.CFrame = headWorldCF * CFrame.new(leftPupilPos)
		rig.RightPupil.CFrame = headWorldCF * CFrame.new(rightPupilPos)

		local stealthed = plr:GetAttribute("KillerStealth") == true
		local scleraTrans = if stealthed then 0.72 else 0
		local pupilTrans = if stealthed then 0.32 else 0
		rig.LeftSclera.Transparency = scleraTrans
		rig.RightSclera.Transparency = scleraTrans
		rig.LeftPupil.Transparency = pupilTrans
		rig.RightPupil.Transparency = pupilTrans
	end

	for morph, rig in origXEyeRigs do
		if not activeMorphs[morph] or morph.Parent == nil then
			if rig.Model.Parent ~= nil then
				rig.Model:Destroy()
			end
			origXEyeRigs[morph] = nil
		end
	end
	for morph in origXNativeEyeState do
		if not activeMorphs[morph] or morph.Parent == nil then
			origXNativeEyeState[morph] = nil
		end
	end
end

local ORIGINALX_FINGER_GROUPS = { "Index", "Middle", "Ring", "Pinky" }

local function applyOriginalXFingerAndQuillRig(joints: JointMap, owner: Player, t: number, hSpeed: number)
	local speedNorm = math.clamp(hSpeed / 36, 0, 1.4)
	local runFlight = if owner == player then origXRunFlightBlend else (remoteOrigXRunFlight[owner] or 0)
	local now = os.clock()
	local isSwinging = (owner == player and now < swingUntil)
		or (playerMeleeSwings[owner] ~= nil and (now - playerMeleeSwings[owner].StartedAt) < playerMeleeSwings[owner].Duration)

	-- 1. 30-bone articulated predatory claws (fingers)
	if joints.LeftIndex1 ~= nil or joints.RightIndex1 ~= nil then
		-- Idle: eerie flexing claw curve; Run/Flight/Swing: razor-wide predator claw splay!
		local baseCurlDeg: number
		local spreadDeg: number
		if isSwinging then
			baseCurlDeg = -32
			spreadDeg = 18
		elseif runFlight > 0.25 or speedNorm > 0.65 then
			baseCurlDeg = -4 - runFlight * 22
			spreadDeg = 12 + runFlight * 7
		else
			baseCurlDeg = 8 + math.sin(t * 2.4) * 6
			spreadDeg = 7 + math.sin(t * 1.7) * 3
		end

		for sideIdx = 1, 2 do
			local side = if sideIdx == 1 then "Left" else "Right"
			-- In char-forward space (-Z forward, +X right, +Y up): Left hand is -X, curls inward toward +X via +Z rotation!
			local curlSign = if sideIdx == 1 then 1 else -1
			local phaseOff = if sideIdx == 1 then 0 else 1.35

			local thumbCurl = math.rad(baseCurlDeg * 0.7) * curlSign
			blendJoint(joints, `{side}Thumb1`, CFrame.Angles(math.rad(-8), 0, thumbCurl * 0.7), 0.92)
			blendJoint(joints, `{side}Thumb2`, CFrame.Angles(0, 0, thumbCurl * 0.8), 0.92)
			blendJoint(joints, `{side}Thumb3`, CFrame.Angles(0, 0, thumbCurl * 0.7), 0.92)

			for fi, fname in ORIGINALX_FINGER_GROUPS do
				local wave = if isSwinging then 0 else math.sin(t * 3.2 + fi * 0.75 + phaseOff) * 9
				local c = math.rad(baseCurlDeg + wave) * curlSign
				local sp = math.rad(spreadDeg * ((fi - 2.5) * 0.65))
				blendJoint(joints, `{side}{fname}1`, CFrame.Angles(sp, 0, c * 0.65), 0.92)
				blendJoint(joints, `{side}{fname}2`, CFrame.Angles(0, 0, c * 0.85), 0.92)
				blendJoint(joints, `{side}{fname}3`, CFrame.Angles(0, 0, c * 0.75), 0.92)
			end
		end
	end

	-- 2. Swept-back reactive predator quills (TopQuill / MidQuill / LowQuill)
	-- In char-forward space (-Z forward, +Z backward): +X rotation sweeps backward-pointing quills smoothly down/back!
	if joints.TopQuill ~= nil or joints.MidQuill ~= nil or joints.LowQuill ~= nil then
		local lateralLag = 0
		local vertLag = 0
		local ownerChar = owner.Character
		local ownerRoot = if ownerChar then ownerChar:FindFirstChild("HumanoidRootPart") else nil
		if ownerRoot ~= nil and ownerRoot:IsA("BasePart") then
			local vel = ownerRoot.AssemblyLinearVelocity
			local rightVel = vel:Dot(ownerRoot.CFrame.RightVector)
			lateralLag = math.clamp(-rightVel / 42, -0.22, 0.22)
			vertLag = math.clamp(vel.Y / 65, -0.24, 0.24)
		end
		local quillSweep = (0.08 + speedNorm * 0.22 + runFlight * 0.18) + vertLag
		local quillWave = math.sin(t * (3.0 + speedNorm * 6.0)) * (0.035 + speedNorm * 0.045)
		blendJoint(joints, "TopQuill", CFrame.Angles(quillSweep + quillWave, lateralLag, 0), 0.90)
		blendJoint(joints, "MidQuill", CFrame.Angles(quillSweep * 0.85 + quillWave * 0.8, lateralLag * 0.85, 0), 0.90)
		blendJoint(joints, "LowQuill", CFrame.Angles(quillSweep * 0.70 + quillWave * 0.6, lateralLag * 0.70, 0), 0.90)
	end
end

local function applySecondaryBones(joints: JointMap, owner: Player, archetype: string, t: number, hSpeed: number)
	local sNow = workspace:GetServerTimeNow()
	local levUntil = owner:GetAttribute("LevitateUntil")
	local isLevitating = type(levUntil) == "number" and sNow < levUntil
	local speedNorm = math.clamp(hSpeed / 36, 0, 1.4)

	if joints.Tail ~= nil then
		local wagFreq = if archetype == "Crocodile" then (3.0 + speedNorm * 6.5) else (4.4 + speedNorm * 8.5)
		local wagAmp = if archetype == "Crocodile" then (0.22 + speedNorm * 0.22) elseif archetype == "Sol" then (0.26 + speedNorm * 0.16) else (0.16 + speedNorm * 0.18)
		blendJoint(joints, "Tail", CFrame.Angles(-0.15 * speedNorm, math.sin(t * wagFreq) * wagAmp, 0), 0.95)
	end

	if joints.TailL ~= nil or joints.TailR ~= nil then
		if archetype == "TwinTail" and isLevitating then
			local rotAngle = t * 36.0
			blendJoint(joints, "TailL", CFrame.Angles(0.58, rotAngle, 0.36), 1)
			blendJoint(joints, "TailR", CFrame.Angles(0.58, rotAngle + math.pi, -0.36), 1)
		elseif archetype == "TwinTail" and hSpeed < 4 then
			-- Gentle playful twin-tail idle spin!
			local sway = math.sin(t * 5.2) * 0.28
			blendJoint(joints, "TailL", CFrame.Angles(0.08, sway, 0.12), 0.92)
			blendJoint(joints, "TailR", CFrame.Angles(0.08, -sway, -0.12), 0.92)
		else
			local sway = math.sin(t * (3.6 + speedNorm * 5.5)) * (0.18 + speedNorm * 0.16)
			blendJoint(joints, "TailL", CFrame.Angles(-0.14 * speedNorm, sway, 0.08), 0.9)
			blendJoint(joints, "TailR", CFrame.Angles(-0.14 * speedNorm, -sway, -0.08), 0.9)
		end
	end

	if joints.EarL ~= nil or joints.EarR ~= nil then
		if isLevitating then
			local flap = math.sin(t * 21.0) * 0.68
			blendJoint(joints, "EarL", CFrame.Angles(0.15, 0, -0.95 + flap), 1)
			blendJoint(joints, "EarR", CFrame.Angles(0.15, 0, 0.95 - flap), 1)
		elseif archetype == "OriginalX" then
			local runFlight = if owner == player then origXRunFlightBlend else (remoteOrigXRunFlight[owner] or 0)
			local earPin = -(0.06 + speedNorm * 0.22 + runFlight * 0.34)
			local earTwitch = math.sin(t * 2.9) * 0.05
			blendJoint(joints, "EarL", CFrame.Angles(earPin + earTwitch, 0, -0.05), 0.92)
			blendJoint(joints, "EarR", CFrame.Angles(earPin - earTwitch * 0.6, 0, 0.05), 0.92)
		else
			local bob = math.sin(t * (4.2 + speedNorm * 7.5)) * (0.14 + speedNorm * 0.18)
			blendJoint(joints, "EarL", CFrame.Angles(-0.16 * speedNorm, 0, -0.10 + bob), 0.92)
			blendJoint(joints, "EarR", CFrame.Angles(-0.16 * speedNorm, 0, 0.10 - bob), 0.92)
		end
	end

	if archetype == "OriginalX" then
		applyOriginalXFingerAndQuillRig(joints, owner, t, hSpeed)
	end

	if joints.Antenna ~= nil then
		blendJoint(joints, "Antenna", CFrame.Angles(math.sin(t * 3.4) * 0.16 - 0.20 * speedNorm, 0, math.cos(t * 2.5) * 0.16), 0.95)
	end

	if joints.Jaw ~= nil then
		local pursuitState = owner:GetAttribute("CrimsonPursuitState")
		if pursuitState == nil then
			if archetype == "OriginalX" then
				local runFlight = if owner == player then origXRunFlightBlend else (remoteOrigXRunFlight[owner] or 0)
				-- 1) Periodic slow eerie idle mouth open & close every ~4.5s
				local cycle = (t + (owner.UserId % 7) * 0.37) % 4.5
				local idleJaw = 0.02 + math.abs(math.sin(t * 2.2)) * 0.04
				if cycle < 1.35 then
					local pulse = math.sin((cycle / 1.35) * math.pi) ^ 1.4
					idleJaw = math.max(idleJaw, 0.03 + pulse * 0.44)
				end
				-- 2) Proximity mouth widening: opens progressively wider as OriginalX closes in on a survivor (or bot)
				local proxJaw = 0
				local ownerChar = owner.Character
				local ownerRoot = if ownerChar then ownerChar:FindFirstChild("HumanoidRootPart") else nil
				if ownerRoot ~= nil and ownerRoot:IsA("BasePart") then
					local preyPos, dist = findOriginalXNearestPrey(owner, ownerRoot.Position, ORIGINALX_JAW_PROX_FAR)
					if preyPos ~= nil then
						local prox = math.clamp(
							(ORIGINALX_JAW_PROX_FAR - dist) / math.max(1, ORIGINALX_JAW_PROX_FAR - ORIGINALX_JAW_PROX_CLOSE),
							0,
							1
						)
						local shapedProx = prox ^ 1.1
						proxJaw = shapedProx * 0.88 + shapedProx * math.sin(t * 19) * 0.05
					end
				end
				-- 3) High-speed Q-style flight snarl
				local flightJaw = runFlight * (0.48 + math.sin(t * 18) * 0.06)

				local targetJaw = math.max(idleJaw, proxJaw, flightJaw)
				local prevJaw = origXJawAngle[owner] or targetJaw
				local smoothJaw = prevJaw + (targetJaw - prevJaw) * 0.16
				origXJawAngle[owner] = smoothJaw
				blendJoint(joints, "Jaw", CFrame.Angles(-smoothJaw, 0, 0), 0.94)
			else
				local breath = if archetype == "Mimic_TrueForm"
					then 0.20 + math.abs(math.sin(t * 4.5)) * 0.24
					else 0.05 + math.abs(math.sin(t * 2.4)) * 0.07
				blendJoint(joints, "Jaw", CFrame.Angles(breath, 0, 0), 0.72)
			end
		end
	end
end

-- Cast pose per skill: { style, seconds }. Every survivor, killer and Super skill has its
-- own entry; Overdrive's copies ("Copy_<id>") reuse the Killer skill's pose.
local SKILL_CAST_POSES: { [string]: { any } } = {
	-- Survivor kits
	SpinCharge = { "SpinDash", 0.46 },
	AdrenalineRush = { "AdrenalineRush", 0.70 },
	QuickStep = { "QuickStep", 0.36 },
	RingMagnet = { "RingMagnet", 0.60 },
	PhaseWarp = { "WarpBlink", 0.38 },
	ChaosSpear = { "ChaosSpearThrow", 0.44 },
	Overclock = { "Overclock", 0.70 },
	KineticBarrier = { "ShieldCast", 0.52 },
	CounterGuard = { "GuardUp", 0.60 },
	EarthquakeSlam = { "GroundPound", 0.62 },
	PikoHammerSmash = { "PikoHammerSwing", 0.56 },
	HammerVault = { "HammerVault", 0.60 },
	BassDrop = { "CrocRoar", 0.56 },
	ScaleGuard = { "TurtleGuard", 0.60 },
	PropellerLift = { "PropellerLift", 0.80 },
	RingDrop = { "RingToss", 0.50 },
	HealPulse = { "HealPulseCast", 0.62 },
	EarGlide = { "Glide", 0.80 },
	FireTornado = { "FireTornadoSpin", 0.64 },
	FlameDash = { "FlameKick", 0.50 },
	Levitate = { "Levitate", 0.90 },
	PsychicHold = { "PsychicHoldCast", 0.58 },
	BreakawayBurst = { "Breakaway", 0.50 },
	GuardBash = { "ShoulderCharge", 0.50 },
	EmeraldLink = { "EmeraldLink", 0.70 },
	TelekineticPush = { "WavePush", 0.48 },
	-- Killer kits (Crimson Pursuit and Black Sun Awakening have their own continuous poses)
	GodsTrickery = { "GodsTrickeryAscend", 0.50 },
	CrimsonSpin = { "SpinDash", 0.46 },
	StaticMirage = { "GlitchTwitch", 0.60 },
	VoidShockwave = { "VoidStomp", 0.60 },
	UnstoppableShell = { "ShellBrace", 0.60 },
	CrimsonLunge = { "PredatorCrouch", 0.60 },
	StitchSnare = { "SnareKneel", 0.70 },
	FalseLunge = { "FeintLunge", 0.50 },
	BlackSunPounce = { "PounceLeap", 0.50 },
	-- Super form
	ChaosOverdrive = { "OverdriveScream", 0.80 },
	SonicBarrage = { "SonicLaunch", 0.32 },
	HomingChain = { "HomingCurl", 0.50 },
	Overload = { "OverloadRelease", 0.60 },
	TelekineticHold = { "LiftHold", 1.30 },
	-- Overdrive copies without a Killer-side pose of their own
	Copy_CrimsonPursuit = { "ClawSlash", 0.42 },
	Copy_BlackSunAwakening = { "EclipseRise", 0.90 },
}

-- Effects that always mean a specific moment, whatever ability sent them.
local EFFECT_CAST_POSES: { [string]: { any } } = {
	CounterParry = { "CounterParryImpact", 0.46 },
	ChaosBurst = { "ChaosBurst", 0.52 },
	AuraDash = { "AuraDashCast", 0.42 },
	BlackSunSlam = { "PounceLand", 0.50 },
	BlackSunPounce = { "PounceLeap", 0.50 },
	SuperOverload = { "OverloadCharge", 0.80 },
	SuperHomingStrike = { "HomingKick", 0.40 },
	StunnerBash = { "SlamBash", 0.54 },
	TelekineticWave = { "WavePush", 0.48 },
}
local EFFECT_FIRST: { [string]: boolean } = { BlackSunSlam = true, SuperOverload = true, CounterParry = true }

local function classifySkillAnim(effectType: string, abilityId: string): (string?, number)
	local entry = if EFFECT_FIRST[effectType] then EFFECT_CAST_POSES[effectType] else nil
	if entry == nil and abilityId ~= "" then
		entry = SKILL_CAST_POSES[abilityId]
		if entry == nil and string.sub(abilityId, 1, 5) == "Copy_" then
			entry = SKILL_CAST_POSES[string.sub(abilityId, 6)]
		end
	end
	if entry == nil then
		entry = EFFECT_CAST_POSES[effectType]
	end
	if entry == nil then
		return nil, 0
	end
	return entry[1] :: string, entry[2] :: number
end

--------------------------------------------------------------------------------
-- Per-Character Iconic Idle Stances (ALL 16 Playable Archetypes Covered!)
--------------------------------------------------------------------------------

local function applyMorphStance(joints: JointMap, archetype: string, t: number, hSpeed: number, weight: number)
	if weight <= 0.005 then
		return
	end
	if archetype == "CursedPlush" then
		local moveT = math.clamp((hSpeed - 3) / 18, 0, 1)
		local bob = math.sin(t * 2.6) * 0.24
		local sway = math.sin(t * 1.45) * 0.08
		local tilt = math.sin(t * 1.15) * 0.19 * (1 - moveT * 0.45)
		local pitch = -0.06 - moveT * 0.26
		local legTrail = 0.22 * (1 - moveT) - 0.36 * moveT
		local armFwd = 0.16 + moveT * 0.46

		blendJoint(joints, "Root", CFrame.new(0, bob, 0) * CFrame.Angles(pitch, 0, sway), weight)
		blendJoint(joints, "Waist", CFrame.Angles(-0.08 - moveT * 0.14, 0, -sway * 0.5), weight)
		blendJoint(joints, "Neck", CFrame.Angles(0.06 + moveT * 0.28, 0, tilt), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(armFwd + sway * 1.2, 0, -0.24 - moveT * 0.14), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.36 + moveT * 0.18, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(armFwd - sway * 1.2, 0, 0.24 + moveT * 0.14), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.36 + moveT * 0.18, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(legTrail + math.sin(t * 2.2) * 0.12, 0, -0.08), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.34 - moveT * 0.22, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(legTrail - 0.08 - math.sin(t * 2.2) * 0.12, 0, 0.08), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.42 - moveT * 0.16, 0, 0), weight)
	elseif archetype == "OriginalX" then
		-- OriginalX idle stance: arms lowered straight down at sides, head bowed forward/down
		-- (dynamic eyes look straight forward out from under the bowed brow!)
		local breathe = math.sin(t * 2.3) * 0.036
		local headRoll = 0.07 + math.sin(t * 1.45) * 0.04
		blendJoint(joints, "Root", CFrame.new(0, -0.06 + breathe * 0.45, 0), weight)
		blendJoint(joints, "Waist", CFrame.Angles(-0.14 - breathe * 0.75, 0, 0), weight)
		blendJoint(joints, "Neck", CFrame.Angles(-0.34 - breathe * 0.55, 0, headRoll), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.06 + breathe * 0.55, 0, -0.24), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.10 + breathe * 0.30, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.06 - breathe * 0.55, 0, 0.24), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.10 - breathe * 0.30, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.06, 0, -0.10), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.12, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.04, 0, 0.10), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.10, 0, 0), weight)
	elseif archetype == "ClassicX" or archetype == "Mimic_TrueForm" or archetype == "AncientX" then
		local breathe = math.sin(t * 2.5) * 0.042
		local isBeast = archetype == "Mimic_TrueForm" or archetype == "AncientX"
		local hunch = if isBeast then -0.26 else -0.12
		local armSpread = if isBeast then 0.34 else 0.20
		-- Uncanny horror head twitch (ClassicX 16-bit snap!)
		local headRoll = math.sin(t * 1.1) * 0.07
		if archetype == "ClassicX" and (t % 3.1) < 0.08 then
			headRoll = math.sin(t * 90) * 0.28
		end
		blendJoint(joints, "Root", CFrame.new(0, -0.08 + breathe * 0.6, 0), weight)
		blendJoint(joints, "Waist", CFrame.Angles(hunch - breathe, 0, 0), weight)
		blendJoint(joints, "Neck", CFrame.Angles(-hunch + 0.06, 0, headRoll), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.36 + breathe, 0, -armSpread), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.68 + breathe, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.40 - breathe, 0, armSpread), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.72 - breathe, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.10, 0, -0.08), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.18, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.04, 0, 0.08), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.14, 0, 0), weight)
	elseif archetype == "Mimic" or archetype == "Mimic_Disguise" then
		-- Deceptively normal heroic idle... with a disturbing 1-frame neck snap every 3.6s!
		local bob = math.sin(t * 2.8) * 0.05
		local snap = if (t % 3.6) < 0.07 then 0.34 else 0
		blendJoint(joints, "Root", CFrame.new(0, bob, 0), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.03, math.sin(t * 1.2) * 0.04, 0), weight)
		blendJoint(joints, "Neck", CFrame.Angles(0, 0, snap), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.06, 0, -0.18), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.38, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.06, 0, 0.18), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.38, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.04, 0, -0.06), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.04, 0, 0.06), weight)
	elseif archetype == "Project50" then
		-- Super Shadow: cool poised levitation hover, slight shoulder angle, hands clenched low-ready!
		local bob = 0.24 + math.sin(t * 2.8) * 0.14
		blendJoint(joints, "Root", CFrame.new(0, bob, 0) * CFrame.Angles(0.06, -0.18, 0), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.08, 0.14, 0), weight)
		blendJoint(joints, "Neck", CFrame.Angles(-0.04, 0.06, 0), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.28, 0.18, -0.18), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.82, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.12, -0.10, 0.22), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.48, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.18, 0, -0.08), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.34, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.08, 0, 0.08), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.14, 0, 0), weight)
	elseif archetype == "Psychic" then
		-- Super Silver: serene telekinetic levitation, glowing palms held gently forward!
		local bob = 0.30 + math.sin(t * 2.6) * 0.18
		local sway = math.sin(t * 1.4) * 0.05
		blendJoint(joints, "Root", CFrame.new(0, bob, 0) * CFrame.Angles(0.08, 0, sway), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.06, 0, -sway * 0.5), weight)
		blendJoint(joints, "Neck", CFrame.Angles(-0.06, 0, 0), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.46, 0.12, -0.34), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.68, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.46, -0.12, 0.34), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.68, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.32, 0, -0.10), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.56, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(0.06, 0, 0.10), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.26, 0, 0), weight)
	elseif archetype == "Overdrive" then
		-- Robot on back thrusters: held up by the jets, body rigid, engines humming
		-- (a fast small shudder instead of a soft bob), arms angled back and down like
		-- stabilisers, legs hanging straight and together, head scanning.
		local hum = math.sin(t * 41) * 0.012 + math.sin(t * 27) * 0.008
		local drift = math.sin(t * 1.6) * 0.06
		local scan = math.sin(t * 0.9) * 0.22
		blendJoint(joints, "Root", CFrame.new(0, 0.34 + drift + hum, 0) * CFrame.Angles(-0.10, 0, hum * 2), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.04, 0, 0), weight)
		blendJoint(joints, "Neck", CFrame.Angles(0.06, scan, 0), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.42, 0, -0.30), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.12, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.42, 0, 0.30), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.12, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(-0.06, 0, 0.03), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.10, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.10, 0, -0.03), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.06, 0, 0), weight)
	elseif archetype == "Guardian" then
		-- Super Knuckles: bouncing boxing brawler guard! Fists raised ready to counter-punch!
		local bounce = math.abs(math.sin(t * 5.2)) * 0.10
		local bob = math.sin(t * 5.2) * 0.06
		blendJoint(joints, "Root", CFrame.new(0, -0.06 + bounce, 0) * CFrame.Angles(-0.04, -0.22, 0), weight)
		blendJoint(joints, "Waist", CFrame.Angles(-0.10, 0.18 + bob, 0), weight)
		blendJoint(joints, "Neck", CFrame.Angles(0.10, 0.06, 0), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.95 + bob, 0.24, -0.26), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(1.52, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.82 - bob, -0.24, 0.22), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(1.62, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.18, 0, -0.12), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.32, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.12, 0, 0.12), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.24, 0, 0), weight)
	elseif archetype == "Crocodile" then
		-- Super Vector: iconic rhythmic DJ headphone head-bob & confident heavy bruiser groove!
		local beat = math.sin(t * 6.4)
		local nod = math.max(0, beat) * 0.16
		local sway = math.sin(t * 3.2) * 0.06
		blendJoint(joints, "Root", CFrame.new(0, -0.05 + math.abs(beat) * 0.05, 0) * CFrame.Angles(0, sway, 0), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.04 - nod * 0.3, -sway * 1.4, 0), weight)
		blendJoint(joints, "Neck", CFrame.Angles(-nod, sway * 0.8, sway * 0.7), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.24 + nod * 0.4, 0, -0.28), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.76, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.24 - nod * 0.4, 0, 0.28), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.76, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.08, 0, -0.12), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.16, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(0.08, 0, 0.12), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.16, 0, 0), weight)
	elseif archetype == "Hammer" then
		-- Super Amy: cheerful energetic bounce with hands ready for Piko Hammer!
		local bounce = math.sin(t * 4.4) * 0.07
		local sway = math.sin(t * 2.2) * 0.08
		blendJoint(joints, "Root", CFrame.new(0, math.abs(bounce), 0) * CFrame.Angles(0, sway, sway * 0.4), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.04, -sway, 0), weight)
		blendJoint(joints, "Neck", CFrame.Angles(0.04, 0, -sway * 0.8), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.26 + bounce, 0, -0.26), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.78, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.34 - bounce, 0, 0.28), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.86, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.06, 0, -0.07), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.06, 0, 0.07), weight)
	elseif archetype == "TwinTail" or archetype == "Rabbit" then
		-- Super Tails / Super Cream: buoyant cheerful light hover/tip-toe bounce!
		local bob = 0.12 + math.sin(t * 3.6) * 0.10
		local sway = math.sin(t * 1.8) * 0.06
		blendJoint(joints, "Root", CFrame.new(0, bob, 0) * CFrame.Angles(0.04, 0, sway), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.04, 0, -sway * 0.5), weight)
		blendJoint(joints, "Neck", CFrame.Angles(0.02, 0, sway * 0.9), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.18, 0, -0.28), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.64, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.18, 0, 0.28), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.64, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.14, 0, -0.08), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.28, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.04, 0, 0.08), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.14, 0, 0), weight)
	elseif archetype == "Sol" then
		-- Burning Blaze: poised regal feline martial-arts stance!
		local breathe = math.sin(t * 2.4) * 0.04
		blendJoint(joints, "Root", CFrame.new(0, 0.08 + breathe, 0) * CFrame.Angles(0, -0.24, 0), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.06, 0.20, 0), weight)
		blendJoint(joints, "Neck", CFrame.Angles(-0.04, 0.06, 0), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.72 + breathe, 0.16, -0.22), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.55, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.18 - breathe, -0.14, 0.26), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.88, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.14, 0, -0.08), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.22, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.10, 0, 0.08), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.14, 0, 0), weight)
	else
		-- Speedster / RetroSuper / ModernSpeedster / Speedster_Hyper / Speedster_Dark: heroic Super hover idle!
		local bob = 0.22 + math.sin(t * 3.0) * 0.18
		local darkTwitch = 0
		if archetype == "Speedster_Dark" or archetype == "RetroSuperGlitch" then
			local cyc = t % 2.6
			if cyc < 0.09 then
				darkTwitch = math.sin(cyc * 95) * 0.24
			end
		end
		blendJoint(joints, "Root", CFrame.new(0, bob, 0) * CFrame.Angles(0.05, 0, 0), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.08, 0, 0), weight)
		blendJoint(joints, "Neck", CFrame.Angles(-0.06, 0, darkTwitch), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.14, 0, -0.26), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.46, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.14, 0, 0.26), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.46, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.20, 0, -0.10), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.36, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.08, 0, 0.10), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.16, 0, 0), weight)
	end
end

--------------------------------------------------------------------------------
-- Character-Distinct Locomotion (Air-Shoe Skate / Telekinetic Glide / Jet Sprint / Heavy Charge!)
--------------------------------------------------------------------------------

-- Bigger bodies take longer, slower strides: a killer drawn twice as tall
-- (MorphScale 2) steps about 1.5x slower than a survivor at the same speed.
local function strideScale(character: Model): number
	local scale = character:GetAttribute("MorphScale")
	if type(scale) ~= "number" or scale <= 1 then
		return 1
	end
	return scale ^ 0.6
end

-- OriginalX 2-stage locomotion:
--   1) Stalking walk (< 37.5 st/s): wide-spread arms & slightly wide-stanced heavy steps
--   2) High-speed flight (37.5 -> 41.8+ st/s): smooth transition into Q-style predatory dive-flight!
local function updateOriginalXRunFlight(cur: number, hSpeed: number, active: boolean, dt: number): number
	local target = if active
		then math.clamp(
			(hSpeed - ORIGINALX_FLIGHT_START_SPEED)
				/ math.max(0.5, ORIGINALX_FLIGHT_FULL_SPEED - ORIGINALX_FLIGHT_START_SPEED),
			0,
			1
		)
		else 0
	-- Smoothstep for silky takeoff/landing; clean liftoff (5.2) into full Q-flight, crisp touchdown (8.5)
	local shaped = target * target * (3 - 2 * target)
	local rate = if shaped > cur then 5.2 else 8.5
	return cur + (shaped - cur) * expAlpha(rate, dt)
end

local function applyOriginalXLocomotion(joints: JointMap, phase: number, t: number, weight: number, flightBlend: number)
	if weight <= 0.005 then
		return
	end
	local s = math.sin(phase)
	local c = math.cos(phase)

	-- Stage 1: Unsettling wide-armed, slightly wide-stanced stalking horror walk
	local lift = math.abs(c) ^ 1.6
	local walkRootY = -0.16 + lift * 0.24
	local sway = s * 0.10
	local headRoll = 0.17 + math.sin(t * 1.9) * 0.05

	blendJoint(joints, "Root", CFrame.new(0, walkRootY, 0) * CFrame.Angles(-0.14, -s * 0.09, sway), weight)
	blendJoint(joints, "Waist", CFrame.Angles(-0.16, s * 0.20, -sway * 0.55), weight)
	blendJoint(joints, "Neck", CFrame.Angles(0.24, -s * 0.10, headRoll), weight)

	-- Arms held spread wide outward with menacing curved claws swaying gently with each step
	blendJoint(joints, "LeftShoulder", CFrame.Angles(0.24 - s * 0.26, -0.10, -0.82 - math.abs(c) * 0.06), weight)
	blendJoint(joints, "LeftElbow", CFrame.Angles(0.50 + math.max(0, s) * 0.16, 0, 0), weight)
	blendJoint(joints, "RightShoulder", CFrame.Angles(0.24 + s * 0.26, 0.10, 0.82 + math.abs(c) * 0.06), weight)
	blendJoint(joints, "RightElbow", CFrame.Angles(0.50 + math.max(0, -s) * 0.16, 0, 0), weight)

	-- Slightly spread legs taking deliberate predatory strides
	local stride = 0.64
	local kneeL = -math.max(0, s) * 0.78 - 0.14
	local kneeR = -math.max(0, -s) * 0.78 - 0.14
	blendJoint(joints, "LeftHip", CFrame.Angles(s * stride + 0.06, 0, -0.24), weight)
	blendJoint(joints, "LeftKnee", CFrame.Angles(kneeL, 0, 0), weight)
	blendJoint(joints, "RightHip", CFrame.Angles(-s * stride + 0.06, 0, 0.24), weight)
	blendJoint(joints, "RightKnee", CFrame.Angles(kneeR, 0, 0), weight)

	-- Stage 2: Smooth blend into Q-skill Crimson Pursuit predatory dive-flight above threshold speed
	local fw = weight * math.clamp(flightBlend, 0, 1)
	if fw > 0.005 then
		local wave = math.sin(t * 14) * 0.06
		blendJoint(joints, "Root", CFrame.new(0, 0.85 + wave, 0) * CFrame.Angles(-0.88, 0, wave * 0.8), fw)
		blendJoint(joints, "Waist", CFrame.Angles(-0.22, -0.26, 0), fw)
		blendJoint(joints, "Neck", CFrame.Angles(0.86, 0.20, 0), fw)
		blendJoint(joints, "RightShoulder", CFrame.Angles(2.22, -0.12, 0.10), fw)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.12, 0, 0), fw)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-1.28, 0.18, -0.44), fw)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.36, 0, 0), fw)
		blendJoint(joints, "LeftHip", CFrame.Angles(-0.48 + wave, 0, -0.12), fw)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.72, 0, 0), fw)
		blendJoint(joints, "RightHip", CFrame.Angles(0.18 - wave, 0, 0.12), fw)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.58, 0, 0), fw)
	end
end

local function applyLocomotion(joints: JointMap, archetype: string, phase: number, weight: number, isSuper: boolean, ringBoostOn: boolean, hSpeed: number)
	if weight <= 0.005 then
		return
	end
	local s = math.sin(phase)
	local c = math.cos(phase)

	if archetype == "Project50" then
		-- Iconic Shadow Air-Shoe Hover Skate! Rhythmic left-right glide pushes & sweeping counter-arms!
		local sk = math.sin(phase * 0.55)
		local skC = math.cos(phase * 0.55)
		local leanFwd = -0.30 - math.clamp(hSpeed / 65, 0, 0.22)
		blendJoint(joints, "Root", CFrame.new(0, 0.14 + math.abs(skC) * 0.10, 0) * CFrame.Angles(leanFwd, -sk * 0.22, -sk * 0.16), weight)
		blendJoint(joints, "Waist", CFrame.Angles(-0.18, sk * 0.34, sk * 0.08), weight)
		blendJoint(joints, "Neck", CFrame.Angles(0.38, -sk * 0.14, 0), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-1.12 - sk * 0.42, 0, -0.28), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.38, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-1.12 + sk * 0.42, 0, 0.28), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.38, 0, 0), weight)
		-- Alternate gliding Air Shoe leg extensions!
		blendJoint(joints, "LeftHip", CFrame.Angles(0.35 + sk * 0.72, 0, -0.14 - math.max(0, -sk) * 0.24), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.52 - math.max(0, sk) * 0.42, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(0.35 - sk * 0.72, 0, 0.14 + math.max(0, sk) * 0.24), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.52 - math.max(0, -sk) * 0.42, 0, 0), weight)
		return
	elseif archetype == "Overdrive" then
		-- Back-thruster run: no steps at all. The jets push the robot forward, so it leans
		-- into the thrust harder the faster it goes, arms swept back along the body,
		-- legs together and trailing, and the whole frame shudders with the engines.
		local speedNorm = math.clamp(hSpeed / 60, 0, 1)
		local shudder = math.sin(phase * 5.3) * 0.018 + math.sin(phase * 8.9) * 0.012
		local bank = math.sin(phase * 0.21) * 0.05
		local pitch = -0.50 - speedNorm * 0.45
		blendJoint(joints, "Root", CFrame.new(0, 0.42 + shudder, 0) * CFrame.Angles(pitch + shudder, 0, bank), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.06, 0, -bank * 0.4), weight)
		blendJoint(joints, "Neck", CFrame.Angles(-pitch * 0.8, 0, 0), weight)
		local sweep = -0.75 - speedNorm * 0.45
		blendJoint(joints, "LeftShoulder", CFrame.Angles(sweep, 0, -0.24 + shudder), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.10, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(sweep, 0, 0.24 - shudder), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.10, 0, 0), weight)
		local trail = -0.20 - speedNorm * 0.30
		blendJoint(joints, "LeftHip", CFrame.Angles(trail + shudder, 0, 0.04), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.16, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(trail - 0.06 - shudder, 0, -0.04), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.10, 0, 0), weight)
		return
	elseif archetype == "Psychic" then
		-- Smooth Telekinetic (Silver) Hover-Glide!
		local bob = 0.26 + math.sin(phase * 0.4) * 0.10
		local pitch = -0.34 - math.clamp(hSpeed / 70, 0, 0.24)
		local roll = math.sin(phase * 0.35) * 0.08
		blendJoint(joints, "Root", CFrame.new(0, bob, 0) * CFrame.Angles(pitch, 0, roll), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.10, 0, -roll * 0.5), weight)
		blendJoint(joints, "Neck", CFrame.Angles(-pitch * 0.75, 0, 0), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.45, 0.12, -0.38), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.52, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.45, -0.12, 0.38), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.52, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.36, 0, -0.10), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.68, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.22, 0, 0.10), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.30, 0, 0), weight)
		return
	end

	local isHeavy = archetype == "Crocodile" or archetype == "AncientX" or archetype == "Mimic_TrueForm" or archetype == "Guardian"
	local isPredator = archetype == "OriginalX" or archetype == "ClassicX" or archetype == "Mimic_TrueForm"
	local useJetArms = ringBoostOn
		or (isSuper and (archetype == "RetroSuper" or archetype == "ModernSpeedster" or archetype == "Speedster_Hyper" or archetype == "Speedster_Dark"))
		or archetype == "ModernSpeedster"
		or archetype == "RetroSuper"
		or archetype == "Speedster_Hyper"
		or archetype == "Speedster_Dark"
		or archetype == "Mimic_Disguise"

	-- Killers carry weight: the body drops hard onto each planted foot, the hips sway onto
	-- the stance leg and the big ones (Ancient X, Black Sun) let their arms hang and swing
	-- a beat behind the stride.
	local killerWeight = archetype == "OriginalX" or archetype == "ClassicX" or archetype == "AncientX" or archetype == "Mimic_TrueForm"
	local dangleArms = archetype == "Mimic_TrueForm" or archetype == "AncientX"

	local bounce = math.abs(c) * (if isHeavy then 0.18 else 0.24)
	local rootY = bounce - 0.10
	local sway = 0
	if killerWeight then
		-- Sharp landing: low at foot plant (c ~ 0), slow rise mid-stride.
		local lift = math.abs(c) ^ 1.7
		rootY = if dangleArms then -0.30 + lift * 0.36 else -0.20 + lift * 0.30
		sway = s * (if dangleArms then 0.11 else 0.07)
	end
	local fwdLean = if ringBoostOn then -0.44
		elseif useJetArms then -0.28
		elseif archetype == "Mimic_TrueForm" then -0.46
		elseif isPredator then -0.30
		elseif isHeavy then -0.26
		else -0.22
	local waistLean = if ringBoostOn then -0.34 elseif archetype == "Mimic_TrueForm" then -0.40 elseif isPredator then -0.30 else -0.22

	blendJoint(joints, "Root", CFrame.new(0, rootY, 0) * CFrame.Angles(fwdLean, -s * (if isHeavy then 0.16 else 0.10), sway), weight)
	blendJoint(joints, "Waist", CFrame.Angles(waistLean, s * (if isHeavy then 0.32 else 0.24), -sway * 0.6), weight)
	blendJoint(joints, "Neck", CFrame.Angles(-(fwdLean + waistLean) * 0.78, -s * 0.14, 0), weight)

	if dangleArms and not useJetArms then
		-- Hanging arms: nearly straight down, a pendulum that lags the stride and lands
		-- with a small extra swing on each step.
		local lag = phase - 0.85
		local ls = math.sin(lag)
		local amp = if archetype == "Mimic_TrueForm" then 0.42 else 0.34
		local settle = math.abs(math.cos(lag)) * 0.08
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.16 - ls * amp + settle, 0.06, -0.16 - math.max(0, ls) * 0.10), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.20 + math.max(0, -ls) * 0.26, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.16 + ls * amp + settle, -0.06, 0.16 + math.max(0, -ls) * 0.10), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.20 + math.max(0, ls) * 0.26, 0, 0), weight)
	elseif useJetArms then
		local sweep = if ringBoostOn then -1.42 else -1.26
		blendJoint(joints, "LeftShoulder", CFrame.Angles(sweep + s * 0.16, 0, -0.32), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.26, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(sweep - s * 0.16, 0, 0.32), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.26, 0, 0), weight)
	elseif archetype == "Sol" then
		-- Sleek poised martial feline dash!
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.34 - s * 0.82, 0, -0.24), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.76, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.34 + s * 0.82, 0, 0.24), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.76, 0, 0), weight)
	else
		local armSwing = if isHeavy then 1.06 else 0.96
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.20 - s * armSwing, 0, -0.22), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.96 + math.max(0, -s) * 0.42, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.20 + s * armSwing, 0, 0.22), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.96 + math.max(0, s) * 0.42, 0, 0), weight)
	end

	local strideAmp = if ringBoostOn then 1.32 elseif isHeavy then 0.98 else 1.16
	local lHip = s * strideAmp
	local rHip = -s * strideAmp
	-- Killers keep their knees bent under the load.
	local kneeBase = if killerWeight then (if dangleArms then -0.38 else -0.30) else -0.20
	local lKnee = kneeBase - math.max(0, c) * 1.24
	local rKnee = kneeBase - math.max(0, -c) * 1.24
	blendJoint(joints, "LeftHip", CFrame.Angles(lHip, 0, 0), weight)
	blendJoint(joints, "LeftKnee", CFrame.Angles(lKnee, 0, 0), weight)
	blendJoint(joints, "RightHip", CFrame.Angles(rHip, 0, 0), weight)
	blendJoint(joints, "RightKnee", CFrame.Angles(rKnee, 0, 0), weight)
end

local function applyDashBurst(joints: JointMap, alpha: number)
	local env = math.sin(math.clamp(alpha, 0, 1) * math.pi)
	local w = math.clamp(env * 1.45, 0, 1)
	blendJoint(joints, "Root", CFrame.new(0, 0.08, 0) * CFrame.Angles(-0.40, 0, 0), w)
	blendJoint(joints, "Waist", CFrame.Angles(-0.34, 0, 0), w)
	blendJoint(joints, "Neck", CFrame.Angles(0.54, 0, 0), w)
	blendJoint(joints, "LeftShoulder", CFrame.Angles(-1.40, 0, -0.26), w)
	blendJoint(joints, "LeftElbow", CFrame.Angles(0.40, 0, 0), w)
	blendJoint(joints, "RightShoulder", CFrame.Angles(-1.40, 0, 0.26), w)
	blendJoint(joints, "RightElbow", CFrame.Angles(0.40, 0, 0), w)
	blendJoint(joints, "LeftHip", CFrame.Angles(0.75, 0, 0), w)
	blendJoint(joints, "LeftKnee", CFrame.Angles(-1.15, 0, 0), w)
	blendJoint(joints, "RightHip", CFrame.Angles(-0.85, 0, 0), w)
	blendJoint(joints, "RightKnee", CFrame.Angles(-0.45, 0, 0), w)
end

local function applyJumpAir(joints: JointMap, velY: number, weight: number)
	local riseT = math.clamp((velY + 28) / 56, 0, 1)
	local hipAngle = 0.28 + riseT * 0.78
	local kneeAngle = -0.45 - riseT * 1.05
	local armRaise = 0.38 + (1 - riseT) * 0.72
	local armSpread = 0.34 + (1 - riseT) * 0.42

	blendJoint(joints, "Waist", CFrame.Angles(-0.18 * riseT + 0.10 * (1 - riseT), 0, 0), weight)
	blendJoint(joints, "Neck", CFrame.Angles(0.14 - 0.24 * (1 - riseT), 0, 0), weight)
	blendJoint(joints, "LeftShoulder", CFrame.Angles(armRaise, 0, -armSpread), weight)
	blendJoint(joints, "LeftElbow", CFrame.Angles(0.75 * riseT + 0.3 * (1 - riseT), 0, 0), weight)
	blendJoint(joints, "RightShoulder", CFrame.Angles(armRaise, 0, armSpread), weight)
	blendJoint(joints, "RightElbow", CFrame.Angles(0.75 * riseT + 0.3 * (1 - riseT), 0, 0), weight)
	blendJoint(joints, "LeftHip", CFrame.Angles(hipAngle, 0, -0.10), weight)
	blendJoint(joints, "LeftKnee", CFrame.Angles(kneeAngle, 0, 0), weight)
	blendJoint(joints, "RightHip", CFrame.Angles(hipAngle * 0.72, 0, 0.10), weight)
	blendJoint(joints, "RightKnee", CFrame.Angles(kneeAngle * 0.82, 0, 0), weight)
end

-- Per-Killer KillerSwing (Beast Overhead Smash for AncientX/Mimic_TrueForm, Cross Claw Slash for OriginalX/ClassicX, Lunge for CursedPlush!)
local function applyKillerSwing(joints: JointMap, alpha: number, archetype: string)
	local a = math.clamp(alpha, 0, 1)
	local w = if a < 0.14 then a / 0.14 elseif a > 0.76 then (1 - a) / 0.24 else 1

	if archetype == "AncientX" or archetype == "Mimic_TrueForm" then
		-- Brutal overhead heavy beast crush + gaping Jaw snap!
		local up = if a < 0.28 then easeOutCubic(a / 0.28) else math.max(0, 1 - (a - 0.28) / 0.14)
		local slam = if a >= 0.28 then math.sin(((a - 0.28) / 0.72) * math.pi) else 0
		blendJoint(joints, "Waist", CFrame.Angles(0.32 * up - 0.48 * slam, -0.18 * up + 0.26 * slam, 0), w)
		blendJoint(joints, "Neck", CFrame.Angles(0.24 * up - 0.18 * slam, 0, 0), w)
		blendJoint(joints, "Jaw", CFrame.Angles(0.68 * math.max(up, slam), 0, 0), w)
		blendJoint(joints, "RightShoulder", CFrame.Angles(2.75 * up - 0.42 * slam, -0.20, 0.55 * up - 0.35 * slam), w)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.45 + 0.25 * slam, 0, 0), w)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(2.45 * up - 0.28 * slam, 0.20, -0.55 * up + 0.35 * slam), w)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.48 + 0.25 * slam, 0, 0), w)
		return
	end

	local twist: number
	local rPitch: number
	local rRoll: number
	local lPitch: number
	if a < 0.22 then
		local p = easeOutCubic(a / 0.22)
		twist = -0.56 * p
		rPitch = 2.18 * p
		rRoll = 0.66 * p
		lPitch = -0.48 * p
	elseif a < 0.60 then
		local ease = easeOutCubic((a - 0.22) / 0.38)
		twist = -0.56 + ease * 1.32
		rPitch = 2.18 - ease * 2.94
		rRoll = 0.66 - ease * 1.48
		lPitch = -0.48 + ease * 1.04
	else
		local p = (a - 0.60) / 0.40
		twist = 0.76 * (1 - p)
		rPitch = -0.76 * (1 - p)
		rRoll = -0.82 * (1 - p)
		lPitch = 0.56 * (1 - p)
	end

	local jawSign = if archetype == "OriginalX" then -1 else 1
	blendJoint(joints, "Waist", CFrame.Angles(-0.24 * w, twist, 0), w)
	blendJoint(joints, "Neck", CFrame.Angles(0.14 * w, -twist * 0.65, 0), w)
	blendJoint(joints, "Jaw", CFrame.Angles(0.46 * w * jawSign, 0, 0), w)
	blendJoint(joints, "RightShoulder", CFrame.Angles(rPitch, twist * 0.4, rRoll), w)
	blendJoint(joints, "RightElbow", CFrame.Angles(0.56, 0, 0), w)
	blendJoint(joints, "LeftShoulder", CFrame.Angles(lPitch, 0, -0.34), w)
	blendJoint(joints, "LeftElbow", CFrame.Angles(0.72, 0, 0), w)
end

local function applySurvivorFall(joints: JointMap, alpha: number, isKnockdown: boolean)
	local env = math.sin(math.clamp(alpha, 0, 1) * math.pi)
	local w = math.clamp(env * 1.5, 0, 1)
	if isKnockdown then
		blendJoint(joints, "Root", CFrame.new(0, -0.85 * env, 0) * CFrame.Angles(-1.05 * env, 0, 0.25 * env), w)
		blendJoint(joints, "Waist", CFrame.Angles(-0.42, 0.2, 0), w)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(1.35, 0, -0.65), w)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.55, 0, 0), w)
		blendJoint(joints, "RightShoulder", CFrame.Angles(1.25, 0, 0.65), w)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.55, 0, 0), w)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.65, 0, -0.15), w)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-1.15, 0, 0), w)
		blendJoint(joints, "RightHip", CFrame.Angles(0.35, 0, 0.15), w)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.85, 0, 0), w)
	else
		blendJoint(joints, "Root", CFrame.new(0, -0.65 * env, 0) * CFrame.Angles(-0.18 * env, 0, 0), w)
		blendJoint(joints, "Waist", CFrame.Angles(-0.42 * env, 0, 0), w)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.42, 0, -0.78), w)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.42, 0, 0.78), w)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.95, 0, -0.12), w)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-1.55, 0, 0), w)
		blendJoint(joints, "RightHip", CFrame.Angles(0.95, 0, 0.12), w)
		blendJoint(joints, "RightKnee", CFrame.Angles(-1.55, 0, 0), w)
	end
end

local function findNearestPlayer(pos: Vector3, maxDist: number, roleFilter: string?): Player?
	local best: Player? = nil
	local bestD = maxDist
	for _, plr in Players:GetPlayers() do
		if roleFilter ~= nil and plr:GetAttribute("MatchRole") ~= roleFilter then
			continue
		end
		local r = if plr.Character then plr.Character:FindFirstChild("HumanoidRootPart") else nil
		if r ~= nil and r:IsA("BasePart") then
			local d = (r.Position - pos).Magnitude
			if d < bestD then
				bestD = d
				best = plr
			end
		end
	end
	return best
end

function AnimationController.Start()
	if started then
		return
	end
	started = true

	resolveAnimationIds()

	-- Per-player animation state is dropped when a player leaves.
	Players.PlayerRemoving:Connect(function(leaving: Player)
		playerSkillCasts[leaving] = nil
		playerMeleeSwings[leaving] = nil
		superCurlStart[leaving] = nil
		superCurlAngle[leaving] = nil
		remoteRunPhase[leaving] = nil
		remotePrevPos[leaving] = nil
		remoteSmoothSpeed[leaving] = nil
		remoteCrawlW[leaving] = nil
		remotePrevState[leaving] = nil
		remoteFallAt[leaving] = nil
	end)

	if player.Character ~= nil then
		task.spawn(loadTracksForCharacter, player.Character)
	end
	player.CharacterAdded:Connect(function(character: Model)
		sprintWeight = 0
		jumpAirWeight = 0
		idleStanceWeight = 0
		crawlWeight = 0
		channelWeight = 0
		origXFlightWeight = 0
		origXRunFlightBlend = 0
		task.spawn(loadTracksForCharacter, character)
	end)

	MovementController.OnMovementEvent(function(eventName)
		local now = os.clock()
		if eventName == "BoostPad" or eventName == "AuraDash" or eventName == "HomingStrike" then
			dashStartedAt = now
			dashUntil = now + DASH_DURATION
		elseif eventName == "HardLand" then
			fallStartedAt = now
			fallDuration = 0.34
			fallUntil = now + fallDuration
			fallIsKnockdown = false
		elseif eventName == "Vault" then
			vaultStartedAt = now
		end
	end)

	Remotes.Events.GameVFX.OnClientEvent:Connect(function(effectType: unknown, position: unknown, extra: unknown)
		if type(effectType) ~= "string" or typeof(position) ~= "Vector3" then
			return
		end
		local data = if type(extra) == "table" then extra :: { [string]: any } else nil
		local casterUid = if data and type(data.UserId) == "number" then data.UserId else 0
		local abilityId = if data and type(data.AbilityId) == "string" then data.AbilityId else ""

		-- Replicate KillerSwing & AltarKick onto BOTH local AND remote Killers!
		if effectType == "KillerSwing" or effectType == "AltarKick" then
			local killerPlr = if casterUid ~= 0 then Players:GetPlayerByUserId(casterUid) else findNearestPlayer(position, 18, "Killer")
			if killerPlr ~= nil then
				if killerPlr == player then
					if effectType == "AltarKick" or os.clock() - swingStartedAt > SWING_ECHO_DEDUPE then
						AnimationController.PlayAction(effectType, 1.05)
					end
				else
					playerMeleeSwings[killerPlr] = {
						Style = effectType,
						StartedAt = os.clock() - (if effectType == "KillerSwing" then SWING_DURATION * REMOTE_SWING_SKIP else 0),
						Duration = if effectType == "KillerSwing" then SWING_DURATION else KICK_DURATION,
					}
				end
			end
		end

		local style, dur = classifySkillAnim(effectType, abilityId)
		if style ~= nil then
			local caster: Player? = if casterUid ~= 0 then Players:GetPlayerByUserId(casterUid) else findNearestPlayer(position, 16, nil)
			if caster ~= nil then
				playerSkillCasts[caster] = { Style = style, StartedAt = os.clock(), Duration = dur }
			end
		end

		local char = player.Character
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if root ~= nil and root:IsA("BasePart") and player:GetAttribute("MatchRole") == "Killer" and (root.Position - position).Magnitude <= 16 then
			if effectType == "KillerSurge" then
				AnimationController.PlayAction("DashBurst", 1.0)
			end
		end
	end)

	RunService.Heartbeat:Connect(function()
		local char = player.Character
		if char == nil or char ~= currentCharacter then
			return
		end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if humanoid == nil or humanoid.Health <= 0 then
			return
		end

		local inMatch = player:GetAttribute("InMatch") == true
		local state = player:GetAttribute("HealthState")
		local stateStr = if type(state) == "string" then state else nil
		if stateStr == "Downed" and prevHealthState ~= "Downed" then
			AnimationController.PlayAction("SurvivorFall", 1.0)
		end
		prevHealthState = stateStr

		local attackAt = InteractionController.GetLastAttackAt()
		if attackAt ~= seenAttackAt then
			seenAttackAt = attackAt
			if os.clock() - attackAt < SWING_PREDICT_WINDOW and player:GetAttribute("MatchRole") == "Killer" then
				AnimationController.PlayAction("KillerSwing")
			end
		end

		local isSuper = player:GetAttribute("IsSuper") == true
		local moving = humanoid.MoveDirection.Magnitude > 0.1

		local vaulting = MovementController.IsVaulting()
		if vaulting and not wasVaulting then
			AnimationController.PlayAction("Vault", 1.15)
		end
		wasVaulting = vaulting

		local holdKind = InteractionController.GetActiveHoldKind()
		local charging = inMatch and (holdKind == "Altar" or holdKind == "Cocoon")
		local downed = inMatch and stateStr == "Downed"
		local injured = inMatch and stateStr == "Injured" and not charging and not isSuper
		local hovering = inMatch and MovementController.IsHovering()

		setLoopingTrack("AltarCharge", charging, 1)
		setLoopingTrack("DownedCrawl", downed, if moving then 1.05 else 0.15)
		local strideRate = math.clamp(MovementController.GetHorizontalSpeed() / 17.5, 0.8, 2.8)
		local grounded = humanoid.FloorMaterial ~= Enum.Material.Air
		setLoopingTrack("InjuredRun", injured and moving and not vaulting and grounded, strideRate)
		setLoopingTrack("SuperHover", hovering, 1)
	end)

	-- PreSimulation drives ALL Bone & Motor6D poses strictly AFTER Roblox Animator!
	RunService.PreSimulation:Connect(function(dt: number)
		local safeDt = math.clamp(dt, 0.001, 0.05)
		local now = os.clock()
		local elapsedTime = now
		local sNow = workspace:GetServerTimeNow()

		-- 1. Remote players & Super Transform overrides (Full parity with local animations!)
		for _, other in Players:GetPlayers() do
			local otherChar = other.Character
			if otherChar == nil then
				superCurlStart[other] = nil
				superCurlAngle[other] = nil
				remoteRunPhase[other] = nil
				remotePrevPos[other] = nil
				remoteSmoothSpeed[other] = nil
				remoteCrawlW[other] = nil
				remoteOrigXFlightW[other] = nil
				remoteOrigXRunFlight[other] = nil
				origXJawAngle[other] = nil
				remotePrevState[other] = nil
				remoteFallAt[other] = nil
				continue
			end
			local oEntry = getJointEntry(otherChar)
			if oEntry.HasBones then
				resetSkinnedBones(oEntry)
			end
			local oJoints = oEntry.Joints
			local phase = other:GetAttribute("SuperTransformPhase")
			if phase == "Curl" or phase == "Reveal" then
				applySuperTransformPose(other, otherChar, phase, elapsedTime, safeDt)
				continue
			else
				superCurlStart[other] = nil
				superCurlAngle[other] = nil
			end

			if other == player then
				continue
			end

			local archAttr = otherChar:GetAttribute("MorphArchetype")
			local arch = if type(archAttr) == "string" then archAttr else ""
			local oRoot = otherChar:FindFirstChild("HumanoidRootPart")
			local oHum = otherChar:FindFirstChildOfClass("Humanoid")
			local oVel = if oRoot ~= nil and oRoot:IsA("BasePart") then oRoot.AssemblyLinearVelocity else Vector3.zero
			local velSpeed = Vector3.new(oVel.X, 0, oVel.Z).Magnitude
			local posSpeed = 0
			if oRoot ~= nil and oRoot:IsA("BasePart") then
				local curPos = oRoot.Position
				local prevPos = remotePrevPos[other]
				if prevPos ~= nil then
					local dHoriz = Vector3.new(curPos.X - prevPos.X, 0, curPos.Z - prevPos.Z).Magnitude
					local raw = dHoriz / safeDt
					if raw < 140 then
						posSpeed = raw
					end
				end
				remotePrevPos[other] = curPos
			end
			local targetRemoteSpeed = math.max(velSpeed, posSpeed)
			local oSpeed = (remoteSmoothSpeed[other] or targetRemoteSpeed)
				+ (targetRemoteSpeed - (remoteSmoothSpeed[other] or targetRemoteSpeed)) * expAlpha(16, safeDt)
			remoteSmoothSpeed[other] = oSpeed
			local oGrounded = oHum == nil or oHum.FloorMaterial ~= Enum.Material.Air
			local oState = other:GetAttribute("HealthState")
			local oSuper = other:GetAttribute("IsSuper") == true
			-- Knockdown one-shot and a crawl weight that blends in and out (no snap on rescue).
			local oStateStr = if type(oState) == "string" then oState else nil
			if oStateStr == "Downed" and remotePrevState[other] ~= "Downed" then
				remoteFallAt[other] = now
			end
			remotePrevState[other] = oStateStr
			local crawlW = remoteCrawlW[other] or 0
			crawlW += ((if oStateStr == "Downed" then 1 else 0) - crawlW) * expAlpha(10, safeDt)
			remoteCrawlW[other] = crawlW
			local fallAt = remoteFallAt[other]
			local fallAlpha = if fallAt ~= nil then (now - fallAt) / REMOTE_FALL_SECONDS else 1
			local oRingBoost = other:GetAttribute("RingBoostActive") == true

			local pursuitState = other:GetAttribute("CrimsonPursuitState")
			local mimicTrans = other:GetAttribute("MimicTransformingUntil")
			local spinJump = other:GetAttribute("SpinJumpUntil")
			local spinDash = other:GetAttribute("SpinDashUntil")
			local counterGuard = other:GetAttribute("CounterGuardUntil")
			local stunnedUntil = other:GetAttribute("StunnedUntil")

			if pursuitState == "Telegraph" or pursuitState == "Flying" then
				applyCrimsonPursuitPose(oJoints, pursuitState :: string, elapsedTime, arch)
			elseif type(mimicTrans) == "number" and sNow < mimicTrans then
				applyMimicTransformPose(oJoints, elapsedTime)
			elseif (type(spinJump) == "number" and sNow < spinJump) or (type(spinDash) == "number" and sNow < spinDash) then
				applySpinBallPose(oJoints, elapsedTime)
			elseif oState == "Cocooned" then
				applyCocoonedPose(oJoints, elapsedTime)
			elseif type(stunnedUntil) == "number" and sNow < stunnedUntil then
				applyStunnedPose(oJoints, elapsedTime)
			elseif oState == "Downed" then
				applyDownedCrawlPose(oJoints, elapsedTime, oSpeed, math.max(crawlW, 0.02))
				if fallAlpha < 1 then
					applySurvivorFall(oJoints, fallAlpha, true)
				end
			else
				local wantRemoteOrigXFlight = arch == "OriginalX" and other:GetAttribute("KillerStealth") == true
				local rOrigXW = remoteOrigXFlightW[other] or 0
				rOrigXW += ((if wantRemoteOrigXFlight then 1 else 0) - rOrigXW) * expAlpha(8, safeDt)
				remoteOrigXFlightW[other] = rOrigXW

				if not oGrounded and arch ~= "CursedPlush" and rOrigXW < 0.5 then
					if oSuper and (oVel.Y > 2 or arch == "Overdrive") then
						applySuperFlightPose(oJoints, arch, elapsedTime, oVel.Y, oSpeed, 0.98)
					else
						applyJumpAir(oJoints, oVel.Y, 0.96)
					end
				else
					-- Always lay down full Idle Stance first on Skinned R15 so characters NEVER bleed into A-pose!
					if arch ~= "" or oEntry.HasBones then
						local baseW = if oEntry.HasBones then 1.0 elseif arch == "CursedPlush" then 0.94 else math.clamp(1 - (oSpeed - 2) / 10, 0, 0.94)
						if baseW > 0.02 then
							applyMorphStance(oJoints, arch, elapsedTime, oSpeed, baseW)
						end
					end
					if oEntry.HasBones and oSpeed > 2.2 and arch ~= "CursedPlush" and rOrigXW < 0.85 then
						local cadence = math.clamp(oSpeed * (if oRingBoost then 0.56 else 0.44), 8.5, 28.0) / strideScale(otherChar)
						local rp = (remoteRunPhase[other] or 0) + cadence * safeDt
						remoteRunPhase[other] = rp
						local moveW = math.clamp((oSpeed - 1.4) / 10, 0, 1) * (1 - rOrigXW)
						if arch == "OriginalX" then
							local rf = updateOriginalXRunFlight(remoteOrigXRunFlight[other] or 0, oSpeed, true, safeDt)
							remoteOrigXRunFlight[other] = rf
							applyOriginalXLocomotion(oJoints, rp, elapsedTime, moveW, rf)
						else
							remoteOrigXRunFlight[other] = nil
							applyLocomotion(oJoints, arch, rp, moveW, oSuper, oRingBoost, oSpeed)
						end
						if oState == "Injured" and not oSuper then
							applyInjuredLimpOverlay(oJoints, elapsedTime, oSpeed)
						end
					else
						if arch == "OriginalX" then
							remoteOrigXRunFlight[other] = updateOriginalXRunFlight(remoteOrigXRunFlight[other] or 0, 0, false, safeDt)
						end
						if oState == "Injured" and not oSuper and oSpeed > 2.2 then
							-- Plain avatars: limp on top of Animate's run (the InjuredRun track is local only).
							applyInjuredLimpOverlay(oJoints, elapsedTime, oSpeed)
						end
					end
				end
				if rOrigXW > 0.01 then
					applyOriginalXStealthFlightPose(oJoints, elapsedTime, oSpeed, rOrigXW)
				end
				-- Getting up after a rescue: the crawl fades out over the normal pose.
				if crawlW > 0.01 then
					applyDownedCrawlPose(oJoints, elapsedTime, oSpeed, crawlW)
				end

				if type(counterGuard) == "number" and sNow < counterGuard then
					applyCounterGuardPose(oJoints, elapsedTime)
				end

				local mSwing = playerMeleeSwings[other]
				if mSwing ~= nil then
					local ma = (now - mSwing.StartedAt) / math.max(0.05, mSwing.Duration)
					if ma >= 1 then
						playerMeleeSwings[other] = nil
					elseif mSwing.Style == "AltarKick" then
						applyAltarKickPose(oJoints, ma)
					else
						applyKillerSwing(oJoints, ma, arch)
					end
				end

				local cast = playerSkillCasts[other]
				if cast ~= nil then
					local ca = (now - cast.StartedAt) / math.max(0.05, cast.Duration)
					if ca >= 1 then
						playerSkillCasts[other] = nil
					else
						applySkillCastPose(oJoints, cast.Style, ca)
					end
				end
			end
			applySecondaryBones(oJoints, other, arch, elapsedTime, oSpeed)
		end

		-- 2. Local character full Skinned R15 + Motor6D compositor
		local char = player.Character
		if char == nil then
			return
		end
		local myPhase = player:GetAttribute("SuperTransformPhase")
		if myPhase == "Curl" or myPhase == "Reveal" then
			return
		end

		local humanoid = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if humanoid == nil or root == nil or not root:IsA("BasePart") or humanoid.Health <= 0 then
			return
		end

		local state = player:GetAttribute("HealthState")
		local isSuper = player:GetAttribute("IsSuper") == true
		local isKiller = player:GetAttribute("InMatch") == true and player:GetAttribute("MatchRole") == "Killer"
		local archAttr = char:GetAttribute("MorphArchetype")
		local archetype = if type(archAttr) == "string" then archAttr else ""
		local isLooping = MovementController.IsLooping()
		local isHovering = MovementController.IsHovering()
		local isVaulting = MovementController.IsVaulting()
		local hSpeed = MovementController.GetHorizontalSpeed()
		local grounded = humanoid.FloorMaterial ~= Enum.Material.Air and not isLooping
		local holdKind = InteractionController.GetActiveHoldKind()
		local isChanneling = player:GetAttribute("InMatch") == true and (holdKind == "Altar" or holdKind == "Cocoon")

		local myEntry = getJointEntry(char)
		local joints = myEntry.Joints

		-- Full-body priority overrides
		local myPursuit = player:GetAttribute("CrimsonPursuitState")
		if myPursuit == "Telegraph" or myPursuit == "Flying" then
			applyCrimsonPursuitPose(joints, myPursuit :: string, elapsedTime, archetype)
			return
		end
		local myMimicTrans = player:GetAttribute("MimicTransformingUntil")
		if type(myMimicTrans) == "number" and sNow < myMimicTrans then
			applyMimicTransformPose(joints, elapsedTime)
			return
		end
		local mySpinJump = player:GetAttribute("SpinJumpUntil")
		local mySpinDash = player:GetAttribute("SpinDashUntil")
		if
			MovementController.IsHomingDashing()
			or (type(mySpinJump) == "number" and sNow < mySpinJump)
			or (type(mySpinDash) == "number" and sNow < mySpinDash)
		then
			applySpinBallPose(joints, elapsedTime)
			return
		end
		if state == "Cocooned" then
			applyCocoonedPose(joints, elapsedTime)
			applySecondaryBones(joints, player, archetype, elapsedTime, 0)
			return
		end
		local myStunned = player:GetAttribute("StunnedUntil")
		if type(myStunned) == "number" and sNow < myStunned then
			applyStunnedPose(joints, elapsedTime)
			applySecondaryBones(joints, player, archetype, elapsedTime, 0)
			return
		end

		-- Procedural Vault for Skinned R15
		if isVaulting then
			local va = math.clamp((now - vaultStartedAt) / math.max(0.05, MovementController.GetVaultDuration()), 0, 1)
			applyVaultPose(joints, va)
			applySecondaryBones(joints, player, archetype, elapsedTime, hSpeed)
			return
		end

		-- Downed Crawl (procedural on Skinned R15 Bones so Downed never freezes in A-pose!)
		-- Same procedural crawl as observers see (the DownedCrawl track does not replicate).
		local wantCrawl = state == "Downed"
		crawlWeight += ((if wantCrawl then 1 else 0) - crawlWeight) * expAlpha(12, safeDt)
		if crawlWeight > 0.01 then
			applyDownedCrawlPose(joints, elapsedTime, hSpeed, crawlWeight)
			if now < fallUntil then
				applySurvivorFall(joints, math.clamp((now - fallStartedAt) / math.max(0.05, fallDuration), 0, 1), fallIsKnockdown)
			end
			applySecondaryBones(joints, player, archetype, elapsedTime, hSpeed)
			return
		end

		-- Altar Charge / Cocoon Rescue channeling (procedural on Skinned R15!)
		local wantChannel = isChanneling and state ~= "Downed"
		channelWeight += ((if wantChannel then 1 else 0) - channelWeight) * expAlpha(12, safeDt)
		if channelWeight > 0.01 then
			applyChannelPose(joints, elapsedTime, channelWeight)
		end

		local locked = state == "Eliminated" or isVaulting or wantChannel

		-- Character-Aware Idle Stance (ALL 16 playable archetypes! Always full weight base on Skinned R15 so ZERO A-pose bleed!)
		local isPlush = archetype == "CursedPlush"
		local wantIdleStance = not locked
			and state ~= "Downed"
			and (archetype ~= "" or myEntry.HasBones)
			and not isHovering
			and (isPlush or myEntry.HasBones or (grounded and hSpeed < 10))
			and not isLooping
		idleStanceWeight += ((if wantIdleStance then 1 else 0) - idleStanceWeight) * expAlpha(14, safeDt)
		if myEntry.HasBones and wantIdleStance then
			applyMorphStance(joints, archetype, elapsedTime, hSpeed, 1.0)
		elseif idleStanceWeight > 0.01 then
			applyMorphStance(joints, archetype, elapsedTime, hSpeed, idleStanceWeight * (if isPlush then 0.96 else 0.94))
		end

		-- OriginalX [E] God's Trickery: continuous hovering/gliding flight pose during 6s stealth
		local wantOrigXFlight = not locked
			and archetype == "OriginalX"
			and player:GetAttribute("KillerStealth") == true
			and not isLooping
		origXFlightWeight += ((if wantOrigXFlight then 1 else 0) - origXFlightWeight) * expAlpha(8, safeDt)

		-- Character-Distinct Locomotion (Air-Shoe Skate / Hover Glide / Jet Sprint / Heavy Charge!)
		local ringBoostOn = player:GetAttribute("RingBoostActive") == true
		local wantMove = not locked
			and state ~= "Downed"
			and not isPlush
			and not isHovering
			and not wantOrigXFlight
			and (grounded or isLooping)
			and (
				MovementController.IsSprinting()
				or ringBoostOn
				or isLooping
				or (myEntry.HasBones and hSpeed > 2.2)
				or (isSuper and hSpeed > 14)
				or (isKiller and hSpeed > 18)
				or hSpeed > GameConfigs.Movement.SurvivorWalkSpeed * (if sprintWeight > 0.5 then 1.04 else 1.12)
			)
		sprintWeight += ((if wantMove then 1 else 0) - sprintWeight) * expAlpha(14, safeDt)
		if archetype == "OriginalX" then
			origXRunFlightBlend = updateOriginalXRunFlight(origXRunFlightBlend, hSpeed, wantMove, safeDt)
		else
			origXRunFlightBlend = 0
		end
		if sprintWeight > 0.01 then
			local cadence = math.clamp(hSpeed * (if ringBoostOn then 0.56 else 0.44), 8.5, 28.0) / strideScale(char)
			runPhase += cadence * safeDt
			if archetype == "OriginalX" then
				applyOriginalXLocomotion(joints, runPhase, elapsedTime, sprintWeight, origXRunFlightBlend)
			else
				applyLocomotion(joints, archetype, runPhase, sprintWeight, isSuper, ringBoostOn, hSpeed)
			end
		end
		if state == "Injured" and not isSuper and hSpeed > 2 and grounded and not locked then
			applyInjuredLimpOverlay(joints, elapsedTime, hSpeed)
		end

		-- Super Flight
		local wantFlight = not locked
			and isSuper
			and not grounded
			and not isLooping
			and (isHovering or root.AssemblyLinearVelocity.Y > 6 or archetype == "Overdrive")
		superFlightWeight += ((if wantFlight then 1 else 0) - superFlightWeight) * expAlpha(12, safeDt)
		if superFlightWeight > 0.01 then
			applySuperFlightPose(joints, archetype, elapsedTime, root.AssemblyLinearVelocity.Y, hSpeed, superFlightWeight)
		end

		-- JumpAir
		local wantJumpAir = not locked
			and state ~= "Downed"
			and not isPlush
			and not wantOrigXFlight
			and not grounded
			and not isLooping
			and not wantFlight
		jumpAirWeight += ((if wantJumpAir then 1 else 0) - jumpAirWeight) * expAlpha(13, safeDt)
		if jumpAirWeight > 0.01 then
			applyJumpAir(joints, root.AssemblyLinearVelocity.Y, jumpAirWeight)
		end

		if origXFlightWeight > 0.01 then
			applyOriginalXStealthFlightPose(joints, elapsedTime, hSpeed, origXFlightWeight)
		end

		-- Guardian Counter Guard active parry stance
		local myCG = player:GetAttribute("CounterGuardUntil")
		if type(myCG) == "number" and sNow < myCG then
			applyCounterGuardPose(joints, elapsedTime)
		end

		-- One-shots layered cleanly on top
		if now < dashUntil then
			local a = math.clamp((now - dashStartedAt) / DASH_DURATION, 0, 1)
			applyDashBurst(joints, a)
		end
		if now < fallUntil then
			local a = math.clamp((now - fallStartedAt) / math.max(0.05, fallDuration), 0, 1)
			applySurvivorFall(joints, a, fallIsKnockdown)
		end
		if now < kickUntil then
			local a = math.clamp((now - kickStartedAt) / KICK_DURATION, 0, 1)
			applyAltarKickPose(joints, a)
		end
		if now < swingUntil then
			local a = math.clamp((now - swingStartedAt) / SWING_DURATION, 0, 1)
			applyKillerSwing(joints, a, archetype)
		end

		local myCast = playerSkillCasts[player]
		if myCast ~= nil then
			local ca = (now - myCast.StartedAt) / math.max(0.05, myCast.Duration)
			if ca >= 1 then
				playerSkillCasts[player] = nil
			else
				applySkillCastPose(joints, myCast.Style, ca)
			end
		end

		-- Secondary Live Bones (Tail, Twin Tails rotor, Rabbit Ears glide, Antenna bob, Jaw!)
		applySecondaryBones(joints, player, archetype, elapsedTime, hSpeed)
	end)

	-- Live post-skinning eye tracking for OriginalX (stares horizontally forward in bowed idle; tracks nearest prey in chase)
	RunService.RenderStepped:Connect(function(dt: number)
		updateOriginalXDynamicEyes(math.clamp(dt, 0.001, 0.05))
	end)
end

return AnimationController
