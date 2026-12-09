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
local VAULT_DURATION = 0.42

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

-- Smooth local procedural blend weights
local superFlightWeight = 0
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

local function computeBoneRestInRootPart(bone: Bone): CFrame
	local chain: { CFrame } = {}
	local cur: Instance? = bone
	while cur ~= nil and cur:IsA("Bone") do
		table.insert(chain, cur.CFrame)
		cur = cur.Parent
	end
	local acc = CFrame.identity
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
		local restInRoot = computeBoneRestInRootPart(b)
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
		elseif alias == "LeftElbow" or alias == "LeftWrist" then
			parentNeutral = leftArmNeutral
		elseif alias == "RightElbow" or alias == "RightWrist" then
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
		local rootM = cached.Joints.Root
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
	if #bones == 0 then
		for _, desc in character:GetDescendants() do
			if desc:IsA("Bone") then
				table.insert(bones, desc)
				local alias = SKINNED_BONE_ALIAS[desc.Name]
				if alias ~= nil then
					map[alias] = desc
				end
			end
		end
	end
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

local function loadTracksForCharacter(character: Model)
	table.clear(tracks)
	currentCharacter = character

	local humanoid = character:WaitForChild("Humanoid", 5)
	if humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if animator == nil then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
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

local function stopCompetingTracks(character: Model)
	local hum = character:FindFirstChildOfClass("Humanoid")
	local anim = if hum then hum:FindFirstChildOfClass("Animator") else nil
	if anim ~= nil then
		for _, tr in anim:GetPlayingAnimationTracks() do
			if tr.IsPlaying then
				tr:Stop(0)
			end
		end
	end
end

-- Super Transformation: SuperCurl (accelerating 360° spinball) & SuperReveal (heroic wide burst)
local function applySuperTransformPose(target: Player, character: Model, phase: string, t: number, dt: number)
	stopCompetingTracks(character)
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
	end
end

-- Phase 2 Dedicated Continuous Poses
local function applyCrimsonPursuitPose(joints: JointMap, phase: string, t: number)
	if phase == "Telegraph" then
		local tremble = math.sin(t * 58) * 0.08
		blendJoint(joints, "Root", CFrame.new(0, -0.35, 0) * CFrame.Angles(-0.28, tremble, 0), 1)
		blendJoint(joints, "Waist", CFrame.Angles(-0.42, 0, tremble * 0.5), 1)
		blendJoint(joints, "Neck", CFrame.Angles(0.45, 0, -tremble), 1)
		blendJoint(joints, "Jaw", CFrame.Angles(0.55 + math.sin(t * 32) * 0.10, 0, 0), 1)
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
		blendJoint(joints, "Jaw", CFrame.Angles(0.65 + math.sin(t * 22) * 0.08, 0, 0), 1)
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
		else
			local bob = math.sin(t * (4.2 + speedNorm * 7.5)) * (0.14 + speedNorm * 0.18)
			blendJoint(joints, "EarL", CFrame.Angles(-0.16 * speedNorm, 0, -0.10 + bob), 0.92)
			blendJoint(joints, "EarR", CFrame.Angles(-0.16 * speedNorm, 0, 0.10 - bob), 0.92)
		end
	end

	if joints.Antenna ~= nil then
		blendJoint(joints, "Antenna", CFrame.Angles(math.sin(t * 3.4) * 0.16 - 0.20 * speedNorm, 0, math.cos(t * 2.5) * 0.16), 0.95)
	end

	if joints.Jaw ~= nil then
		local pursuitState = owner:GetAttribute("CrimsonPursuitState")
		if pursuitState == nil then
			local breath = if archetype == "Mimic_TrueForm"
				then 0.20 + math.abs(math.sin(t * 4.5)) * 0.24
				elseif archetype == "OriginalX" then 0.09 + math.abs(math.sin(t * 3.0)) * 0.13
				else 0.05 + math.abs(math.sin(t * 2.4)) * 0.07
			blendJoint(joints, "Jaw", CFrame.Angles(breath, 0, 0), 0.72)
		end
	end
end

local function classifySkillAnim(effectType: string, abilityId: string): (string?, number)
	if abilityId == "PikoHammerSmash" then
		return "PikoHammerSwing", 0.56
	elseif abilityId == "BassDrop" or abilityId == "ScaleGuard" then
		return "CrocRoar", 0.56
	elseif abilityId == "ChaosSpear" then
		return "ChaosSpearThrow", 0.44
	elseif abilityId == "FireTornado" then
		return "FireTornadoSpin", 0.64
	elseif abilityId == "PsychicHold" then
		return "PsychicHoldCast", 0.58
	elseif abilityId == "HealPulse" then
		return "HealPulseCast", 0.62
	elseif effectType == "CounterParry" then
		return "CounterParryImpact", 0.46
	elseif effectType == "ChaosBurst" or effectType == "VoidShockwave" or effectType == "StunnerBash" or effectType == "BlackSunSlam" or abilityId == "GuardBash" or abilityId == "EarthquakeSlam" or abilityId == "ChaosOverdrive" then
		return "SlamBash", 0.54
	elseif effectType == "TelekineticWave" or abilityId == "TelekineticPush" then
		return "WavePush", 0.48
	elseif effectType == "JuggernautShell" or abilityId == "CounterGuard" or abilityId == "KineticBarrier" or abilityId == "UnstoppableShell" then
		return "ShieldCast", 0.52
	elseif abilityId == "PhaseWarp" or abilityId == "QuickStep" then
		return "WarpBlink", 0.38
	elseif abilityId == "PropellerLift" or abilityId == "Levitate" or abilityId == "EarGlide" or abilityId == "HammerVault" then
		return "HoverLift", 0.62
	elseif abilityId == "RingDrop" or abilityId == "RingMagnet" or abilityId == "EmeraldLink" then
		return "ScanPing", 0.54
	elseif effectType == "StealthSmoke" or effectType == "SnarePlaced" or abilityId == "GodsTrickery" or abilityId == "StaticMirage" or abilityId == "CrimsonLunge" or abilityId == "StitchSnare" then
		return "StealthTrap", 0.50
	elseif effectType == "KillerSurge" or effectType == "AuraDash" or effectType == "BlackSunPounce" or abilityId == "SpinCharge" or abilityId == "CrimsonSpin" or abilityId == "FalseLunge" or abilityId == "Overclock" or abilityId == "FlameDash" or abilityId == "BreakawayBurst" or abilityId == "AdrenalineRush" then
		return "SpinDash", 0.46
	end
	return nil, 0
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
	elseif archetype == "OriginalX" or archetype == "ClassicX" or archetype == "Mimic_TrueForm" or archetype == "AncientX" then
		local breathe = math.sin(t * 2.5) * 0.042
		local isBeast = archetype == "Mimic_TrueForm" or archetype == "AncientX"
		local hunch = if isBeast then -0.26 elseif archetype == "OriginalX" then -0.18 else -0.12
		local armSpread = if isBeast then 0.34 else 0.20
		-- Uncanny horror head twitch (ClassicX 16-bit snap / OriginalX creepy head cock!)
		local headRoll = math.sin(t * 1.1) * 0.07
		if archetype == "OriginalX" then
			headRoll = 0.14 + math.sin(t * 1.7) * 0.06
		elseif archetype == "ClassicX" and (t % 3.1) < 0.08 then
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
		-- Super Neo Metal: cold mechanical hover, turbine arms swept menacingly out, scanning head!
		local bob = 0.22 + math.sin(t * 3.4) * 0.09
		local scan = math.sin(t * 1.3) * 0.18
		blendJoint(joints, "Root", CFrame.new(0, bob, 0) * CFrame.Angles(0.04, 0, 0), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.10, 0, 0), weight)
		blendJoint(joints, "Neck", CFrame.Angles(-0.04, scan, 0), weight)
		blendJoint(joints, "LeftShoulder", CFrame.Angles(-0.28, -0.12, -0.36), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.34, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(-0.28, 0.12, 0.36), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.34, 0, 0), weight)
		blendJoint(joints, "LeftHip", CFrame.Angles(0.08, 0, -0.06), weight)
		blendJoint(joints, "LeftKnee", CFrame.Angles(-0.18, 0, 0), weight)
		blendJoint(joints, "RightHip", CFrame.Angles(-0.08, 0, 0.06), weight)
		blendJoint(joints, "RightKnee", CFrame.Angles(-0.14, 0, 0), weight)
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
	elseif archetype == "Psychic" or archetype == "Overdrive" then
		-- Smooth Telekinetic (Silver) / Mechanical Turbine (Overdrive) Hover-Glide!
		local bob = 0.26 + math.sin(phase * 0.4) * 0.10
		local pitch = -0.34 - math.clamp(hSpeed / 70, 0, 0.24)
		local roll = math.sin(phase * 0.35) * 0.08
		blendJoint(joints, "Root", CFrame.new(0, bob, 0) * CFrame.Angles(pitch, 0, roll), weight)
		blendJoint(joints, "Waist", CFrame.Angles(0.10, 0, -roll * 0.5), weight)
		blendJoint(joints, "Neck", CFrame.Angles(-pitch * 0.75, 0, 0), weight)
		if archetype == "Psychic" then
			blendJoint(joints, "LeftShoulder", CFrame.Angles(0.45, 0.12, -0.38), weight)
			blendJoint(joints, "LeftElbow", CFrame.Angles(0.52, 0, 0), weight)
			blendJoint(joints, "RightShoulder", CFrame.Angles(0.45, -0.12, 0.38), weight)
			blendJoint(joints, "RightElbow", CFrame.Angles(0.52, 0, 0), weight)
		else
			blendJoint(joints, "LeftShoulder", CFrame.Angles(-1.12, -0.14, -0.38), weight)
			blendJoint(joints, "LeftElbow", CFrame.Angles(0.26, 0, 0), weight)
			blendJoint(joints, "RightShoulder", CFrame.Angles(-1.12, 0.14, 0.38), weight)
			blendJoint(joints, "RightElbow", CFrame.Angles(0.26, 0, 0), weight)
		end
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

	local bounce = math.abs(c) * (if isHeavy then 0.18 else 0.24)
	local fwdLean = if ringBoostOn then -0.44 elseif useJetArms then -0.28 elseif isPredator then -0.30 elseif isHeavy then -0.20 else -0.22
	local waistLean = if ringBoostOn then -0.34 elseif isPredator then -0.30 else -0.22

	blendJoint(joints, "Root", CFrame.new(0, bounce - 0.10, 0) * CFrame.Angles(fwdLean, -s * (if isHeavy then 0.16 else 0.10), 0), weight)
	blendJoint(joints, "Waist", CFrame.Angles(waistLean, s * (if isHeavy then 0.32 else 0.24), 0), weight)
	blendJoint(joints, "Neck", CFrame.Angles(-(fwdLean + waistLean) * 0.78, -s * 0.14, 0), weight)

	if useJetArms then
		local sweep = if ringBoostOn then -1.42 else -1.26
		blendJoint(joints, "LeftShoulder", CFrame.Angles(sweep + s * 0.16, 0, -0.32), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.26, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(sweep - s * 0.16, 0, 0.32), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.26, 0, 0), weight)
	elseif archetype == "Mimic_TrueForm" then
		-- Brutal loping feral beast charge with reaching claw swings!
		blendJoint(joints, "LeftShoulder", CFrame.Angles(0.55 - s * 0.85, 0, -0.34), weight)
		blendJoint(joints, "LeftElbow", CFrame.Angles(0.75 + math.max(0, -s) * 0.4, 0, 0), weight)
		blendJoint(joints, "RightShoulder", CFrame.Angles(0.55 + s * 0.85, 0, 0.34), weight)
		blendJoint(joints, "RightElbow", CFrame.Angles(0.75 + math.max(0, s) * 0.4, 0, 0), weight)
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
	local lKnee = -0.20 - math.max(0, c) * 1.24
	local rKnee = -0.20 - math.max(0, -c) * 1.24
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

	blendJoint(joints, "Waist", CFrame.Angles(-0.24 * w, twist, 0), w)
	blendJoint(joints, "Neck", CFrame.Angles(0.14 * w, -twist * 0.65, 0), w)
	blendJoint(joints, "Jaw", CFrame.Angles(0.46 * w, 0, 0), w)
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

	if player.Character ~= nil then
		task.spawn(loadTracksForCharacter, player.Character)
	end
	player.CharacterAdded:Connect(function(character: Model)
		sprintWeight = 0
		jumpAirWeight = 0
		idleStanceWeight = 0
		crawlWeight = 0
		channelWeight = 0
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
					AnimationController.PlayAction(effectType, 1.05)
				else
					playerMeleeSwings[killerPlr] = {
						Style = effectType,
						StartedAt = os.clock(),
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
		local strideRate = math.clamp(MovementController.GetHorizontalSpeed() / 17.5, 0.8, 2)
		setLoopingTrack("InjuredRun", injured and moving, strideRate)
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
			local oRingBoost = other:GetAttribute("RingBoostActive") == true

			local pursuitState = other:GetAttribute("CrimsonPursuitState")
			local mimicTrans = other:GetAttribute("MimicTransformingUntil")
			local spinJump = other:GetAttribute("SpinJumpUntil")
			local spinDash = other:GetAttribute("SpinDashUntil")
			local counterGuard = other:GetAttribute("CounterGuardUntil")
			local stunnedUntil = other:GetAttribute("StunnedUntil")

			if pursuitState == "Telegraph" or pursuitState == "Flying" then
				applyCrimsonPursuitPose(oJoints, pursuitState :: string, elapsedTime)
			elseif type(mimicTrans) == "number" and sNow < mimicTrans then
				applyMimicTransformPose(oJoints, elapsedTime)
			elseif (type(spinJump) == "number" and sNow < spinJump) or (type(spinDash) == "number" and sNow < spinDash) then
				applySpinBallPose(oJoints, elapsedTime)
			elseif oState == "Cocooned" then
				applyCocoonedPose(oJoints, elapsedTime)
			elseif type(stunnedUntil) == "number" and sNow < stunnedUntil then
				applyStunnedPose(oJoints, elapsedTime)
			elseif oState == "Downed" then
				applyDownedCrawlPose(oJoints, elapsedTime, oSpeed, 1)
			else
				if not oGrounded and arch ~= "CursedPlush" then
					if oSuper and oVel.Y > 2 then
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
					if oEntry.HasBones and oSpeed > 2.2 and arch ~= "CursedPlush" then
						local cadence = math.clamp(oSpeed * (if oRingBoost then 0.56 else 0.44), 8.5, 28.0)
						local rp = (remoteRunPhase[other] or 0) + cadence * safeDt
						remoteRunPhase[other] = rp
						applyLocomotion(oJoints, arch, rp, math.clamp((oSpeed - 1.4) / 10, 0, 1), oSuper, oRingBoost, oSpeed)
						if oState == "Injured" and not oSuper then
							applyInjuredLimpOverlay(oJoints, elapsedTime, oSpeed)
						end
					end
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
			applyCrimsonPursuitPose(joints, myPursuit :: string, elapsedTime)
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
			local va = math.clamp((now - vaultStartedAt) / VAULT_DURATION, 0, 1)
			applyVaultPose(joints, va)
			applySecondaryBones(joints, player, archetype, elapsedTime, hSpeed)
			return
		end

		-- Downed Crawl (procedural on Skinned R15 Bones so Downed never freezes in A-pose!)
		local wantCrawl = state == "Downed" and myEntry.HasBones
		crawlWeight += ((if wantCrawl then 1 else 0) - crawlWeight) * expAlpha(12, safeDt)
		if crawlWeight > 0.01 then
			applyDownedCrawlPose(joints, elapsedTime, hSpeed, crawlWeight)
			applySecondaryBones(joints, player, archetype, elapsedTime, hSpeed)
			return
		end

		-- Altar Charge / Cocoon Rescue channeling (procedural on Skinned R15!)
		local wantChannel = isChanneling and myEntry.HasBones and state ~= "Downed"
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

		-- Character-Distinct Locomotion (Air-Shoe Skate / Hover Glide / Jet Sprint / Heavy Charge!)
		local ringBoostOn = player:GetAttribute("RingBoostActive") == true
		local wantMove = not locked
			and state ~= "Downed"
			and not isPlush
			and not isHovering
			and (grounded or isLooping)
			and (
				MovementController.IsSprinting()
				or ringBoostOn
				or isLooping
				or (myEntry.HasBones and hSpeed > 2.2)
				or (isSuper and hSpeed > 14)
				or (isKiller and hSpeed > 18)
				or hSpeed > 26
			)
		sprintWeight += ((if wantMove then 1 else 0) - sprintWeight) * expAlpha(14, safeDt)
		if sprintWeight > 0.01 then
			local cadence = math.clamp(hSpeed * (if ringBoostOn then 0.56 else 0.44), 8.5, 28.0)
			runPhase += cadence * safeDt
			applyLocomotion(joints, archetype, runPhase, sprintWeight, isSuper, ringBoostOn, hSpeed)
			if state == "Injured" and not isSuper and myEntry.HasBones then
				applyInjuredLimpOverlay(joints, elapsedTime, hSpeed)
			end
		end

		-- Super Flight
		local wantFlight = not locked and isSuper and not grounded and not isLooping and (isHovering or root.AssemblyLinearVelocity.Y > 6)
		superFlightWeight += ((if wantFlight then 1 else 0) - superFlightWeight) * expAlpha(12, safeDt)
		if superFlightWeight > 0.01 then
			applySuperFlightPose(joints, archetype, elapsedTime, root.AssemblyLinearVelocity.Y, hSpeed, superFlightWeight)
		end

		-- JumpAir
		local wantJumpAir = not locked
			and state ~= "Downed"
			and not isPlush
			and not grounded
			and not isLooping
			and not wantFlight
		jumpAirWeight += ((if wantJumpAir then 1 else 0) - jumpAirWeight) * expAlpha(13, safeDt)
		if jumpAirWeight > 0.01 then
			applyJumpAir(joints, root.AssemblyLinearVelocity.Y, jumpAirWeight)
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
end

return AnimationController
