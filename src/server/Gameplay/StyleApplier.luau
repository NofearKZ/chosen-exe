--!strict
--[[
	StyleApplier (server)
	- Gives match characters their class/style accessories from ServerStorage.StyleAccessories
	  (Accessory instances: Handle + a standard Roblox Attachment such as HatAttachment).
	- Swaps player.Character for a Super Morph model from ServerStorage.SuperMorphs
	  (R15 model with Humanoid and HumanoidRootPart as PrimaryPart).
	Missing assets only produce a warning, so the game stays testable without art.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local MATCH_ACCESSORY_ATTRIBUTE = "MatchAccessory"

local StyleApplier = {}

local warned: { [string]: boolean } = {}

local function warnOnce(key: string, message: string)
	if not warned[key] then
		warned[key] = true
		warn(message)
	end
end

local function getStorageFolder(name: string): Instance?
	local folder = ServerStorage:FindFirstChild(name)
	if folder == nil then
		warnOnce(`folder:{name}`, `[StyleApplier] ServerStorage.{name} is missing (see SETUP_STUDIO.md)`)
	end
	return folder
end

function StyleApplier.GetStyleAccessories(styleId: string): { string }
	local style = GameConfigs.Styles[styleId]
	return if style then style.Accessories else {}
end

function StyleApplier.GetKillerAccessories(killerId: string): { string }
	local killer = GameConfigs.Killers[killerId]
	return if killer then killer.Accessories else {}
end

-- The single canonical style of a hero (used in Ranked & fallbacks).
function StyleApplier.GetDefaultStyleForHero(heroId: string): string?
	local defaultId = `{heroId}_Default`
	if GameConfigs.Styles[defaultId] ~= nil then
		return defaultId
	end
	for styleId, style in GameConfigs.Styles do
		if style.Hero == heroId and style.GamePassKey == nil then
			return styleId
		end
	end
	return nil
end

-- Style accessories are intentionally removed: characters use rarity-tiered Lobby Auras
-- and Match Movement Light Trails instead of attached 3D accessory clutter.
function StyleApplier.ApplyAccessories(_character: Model, _accessoryNames: { string }): number
	return 0
end

function StyleApplier.RemoveMatchAccessories(character: Model)
	for _, child in character:GetChildren() do
		if child:IsA("Accessory") and child:GetAttribute(MATCH_ACCESSORY_ATTRIBUTE) == true then
			child:Destroy()
		end
	end
end

--[[
	Mesh-skin morphs are a HumanoidRootPart plus one "<R15 part>_Mesh" per body part
	(LeftUpperArm_Mesh, Head_Mesh, ...) with no R15 limbs of their own. Their joints
	point at limbs that are not in the model, so used as a character the meshes
	would fall out of the world and leave an invisible player. Instead the player's
	own R15 rig is re-jointed to the skin's proportions and each mesh is welded onto
	its (hidden) R15 part: the normal R15 animations and AnimationController poses
	then move the skin.

	The meshes came in through the GLB importer, which turns the whole model 180°
	about Y: the templates face +Z while characters face -Z. SKIN_FLIP turns them back.
]]
local SKIN_FLIP = CFrame.Angles(0, math.pi, 0)

local function resolveMorphArchetype(morphName: string): string
	if string.find(morphName, "CursedPlush", 1, true) ~= nil then
		return "CursedPlush"
	elseif string.find(morphName, "Mimic_TrueForm", 1, true) ~= nil then
		return "Mimic_TrueForm"
	elseif string.find(morphName, "Mimic", 1, true) ~= nil then
		return "Mimic_Disguise"
	elseif string.find(morphName, "ClassicX", 1, true) ~= nil then
		return "ClassicX"
	elseif string.find(morphName, "AncientX", 1, true) ~= nil then
		return "AncientX"
	elseif string.find(morphName, "OriginalX", 1, true) ~= nil then
		return "OriginalX"
	elseif string.find(morphName, "Speedster_Hyper", 1, true) ~= nil then
		return "Speedster_Hyper"
	elseif string.find(morphName, "Speedster_Dark", 1, true) ~= nil then
		return "Speedster_Dark"
	elseif string.find(morphName, "ModernSpeedster", 1, true) ~= nil then
		return "ModernSpeedster"
	elseif string.find(morphName, "Project50", 1, true) ~= nil then
		return "Project50"
	elseif string.find(morphName, "Overdrive", 1, true) ~= nil then
		return "Overdrive"
	elseif string.find(morphName, "Guardian", 1, true) ~= nil then
		return "Guardian"
	elseif string.find(morphName, "Hammer", 1, true) ~= nil then
		return "Hammer"
	elseif string.find(morphName, "Crocodile", 1, true) ~= nil then
		return "Crocodile"
	elseif string.find(morphName, "TwinTail", 1, true) ~= nil then
		return "TwinTail"
	elseif string.find(morphName, "Rabbit", 1, true) ~= nil then
		return "Rabbit"
	elseif string.find(morphName, "Sol", 1, true) ~= nil then
		return "Sol"
	elseif string.find(morphName, "Psychic", 1, true) ~= nil then
		return "Psychic"
	elseif string.find(morphName, "RetroSuper", 1, true) ~= nil or string.find(morphName, "Speedster", 1, true) ~= nil then
		return "RetroSuper"
	end
	return morphName
end

-- Height multiple (of KillerSizing.SurvivorHeight) for a killer morph, or nil for other morphs.
local function killerHeightScale(morphName: string): number?
	for _, killer in GameConfigs.Killers do
		if killer.Morph == morphName then
			return killer.HeightScale
		elseif killer.AlternateMorph == morphName then
			return killer.AlternateHeightScale or killer.HeightScale
		end
	end
	return nil
end

-- Detects a v5 Blender Skinned Mesh R15 model imported via Roblox Studio Import 3D
-- (contains Bone hierarchy such as LowerTorso / UpperTorso / Head).
local function isSkinnedR15(template: Model): boolean
	local hasTorsoBone = false
	local hasMesh = false
	for _, d in template:GetDescendants() do
		if d:IsA("Bone") then
			if d.Name == "UpperTorso" or d.Name == "LowerTorso" or d.Name == "Head" then
				hasTorsoBone = true
			end
		elseif d:IsA("MeshPart") then
			hasMesh = true
		end
	end
	return hasTorsoBone and hasMesh
end

-- World Y of the lowest visible point of a model (invisible helper parts such as the
-- imported RootPart are skipped). Falls back to the bounding box when nothing is visible.
local function visibleBottomY(model: Model): number
	local bottom = math.huge
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 and d.Name ~= "RootPart" and d.Name ~= "HumanoidRootPart" then
			local cf = d.CFrame
			local size = d.Size
			local half = math.abs(cf.RightVector.Y) * size.X * 0.5
				+ math.abs(cf.UpVector.Y) * size.Y * 0.5
				+ math.abs(cf.LookVector.Y) * size.Z * 0.5
			bottom = math.min(bottom, cf.Position.Y - half)
		end
	end
	if bottom == math.huge then
		local boxCF, boxSize = model:GetBoundingBox()
		return boxCF.Position.Y - boxSize.Y * 0.5
	end
	return bottom
end

-- Attaches a Skinned Mesh R15 clone directly onto the player's hidden R15 character without
-- respawning: zero camera flicker, preserves all controllers, and supports live mid-match
-- form swaps (e.g. Mimic Disguise <-> TrueForm). AnimationController drives Bone.Transform!
local function applySkinnedR15Skin(player: Player, template: Model, targetCFrame: CFrame?): Model?
	local character = player.Character
	local charRoot = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if character == nil or charRoot == nil or not charRoot:IsA("BasePart") or humanoid == nil then
		return nil
	end

	-- Remove any previous attached skin (Skinned R15 or legacy mesh-skin)
	local oldSkin = character:FindFirstChild("KillerSkin")
	if oldSkin ~= nil then
		oldSkin:Destroy()
	end
	local oldSkinned = character:FindFirstChild("SkinnedMorph")
	if oldSkinned ~= nil then
		oldSkinned:Destroy()
	end

	if targetCFrame ~= nil then
		character:PivotTo(targetCFrame)
	end

	local clone = template:Clone()
	clone.Name = "SkinnedMorph"

	-- Remove any nested Humanoid/Animate/AnimationController scripts that Studio Import 3D may have added
	for _, d in clone:GetDescendants() do
		if
			d:IsA("Humanoid")
			or d:IsA("Script")
			or d:IsA("LocalScript")
			or d:IsA("Animator")
			or d:IsA("AnimationController")
		then
			d:Destroy()
		end
	end

	-- Killers are drawn taller than survivors (only the look: the hidden collision
	-- body underneath keeps its size). MorphScale feeds the camera and run cadence.
	local heightScale = killerHeightScale(template.Name)
	if heightScale ~= nil then
		local _, rawSize = clone:GetBoundingBox()
		local targetHeight = GameConfigs.KillerSizing.SurvivorHeight * heightScale
		if rawSize.Y > 0.5 then
			clone:ScaleTo(clone:GetScale() * targetHeight / rawSize.Y)
		end
	end
	character:SetAttribute("MorphScale", heightScale)

	-- Stand on the lowest part a player sees: the templates' invisible RootPart hangs about
	-- a stud below the feet, and the bounding box (which counts it) left every model floating.
	local modelBottomY = visibleBottomY(clone)
	local pivotCF = clone:GetPivot()

	-- Compute ground-aligned pivot offset so the skinned model's feet sit cleanly on the floor
	local feetOffsetY = -(humanoid.HipHeight + charRoot.Size.Y * 0.5)
	local rootAnchorCF = charRoot.CFrame

	-- All Blender-exported FBX models face +Z in model space while Roblox characters face -Z.
	-- Apply SKIN_FLIP (180 deg around Y) so every Super & Killer model faces forward away from the camera!
	local targetPivot = CFrame.new(
		rootAnchorCF.Position.X,
		rootAnchorCF.Position.Y + feetOffsetY + (pivotCF.Position.Y - modelBottomY),
		rootAnchorCF.Position.Z
	) * rootAnchorCF.Rotation * SKIN_FLIP
	clone:PivotTo(targetPivot)

	-- Identify primary anchor part (RootPart) and parts already internally joined to it via Motor6D/Weld
	local primaryAnchor: BasePart? = clone.PrimaryPart
	if primaryAnchor == nil then
		local rp = clone:FindFirstChild("RootPart")
		if rp ~= nil and rp:IsA("BasePart") then
			primaryAnchor = rp
		end
	end
	local internallyJoined: { [BasePart]: boolean } = {}
	for _, d in clone:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
			d.Massless = true
			if primaryAnchor == nil and (d:IsA("MeshPart") or d.Name == "HumanoidRootPart") then
				primaryAnchor = d
			end
		elseif d:IsA("JointInstance") then
			if d.Part0 ~= nil and d.Part1 ~= nil and d.Part0:IsDescendantOf(clone) and d.Part1:IsDescendantOf(clone) then
				if primaryAnchor == nil or d.Part1 ~= primaryAnchor then
					internallyJoined[d.Part1] = true
				end
			end
		elseif d:IsA("WeldConstraint") then
			if d.Part0 ~= nil and d.Part1 ~= nil and d.Part0:IsDescendantOf(clone) and d.Part1:IsDescendantOf(clone) then
				if primaryAnchor == nil or d.Part1 ~= primaryAnchor then
					internallyJoined[d.Part1] = true
				end
			end
		end
	end

	-- Weld ONLY the RootPart (plus any unjointed stray parts) to charRoot so internal RootPart->MeshPart
	-- Motor6Ds stay clean with zero competing rigid-weld loops!
	for _, d in clone:GetDescendants() do
		if d:IsA("BasePart") and (d == primaryAnchor or not internallyJoined[d]) then
			local hasWeldToRoot = false
			for _, child in d:GetChildren() do
				if child:IsA("WeldConstraint") and (child.Part0 == charRoot or child.Part1 == charRoot) then
					hasWeldToRoot = true
				end
			end
			if not hasWeldToRoot then
				local rel = charRoot.CFrame:ToObjectSpace(d.CFrame)
				local weld = Instance.new("Weld")
				weld.Name = "SkinnedMorphWeld"
				weld.Part0 = charRoot
				weld.Part1 = d
				weld.C0 = rel
				weld.Parent = d
			end
		end
	end

	-- Hide the player's underlying avatar limbs, accessories, and face decals
	for _, d in character:GetDescendants() do
		if d:IsA("BasePart") and d ~= charRoot and not d:IsDescendantOf(clone) then
			d.Transparency = 1
		elseif d:IsA("Accessory") and not d:IsDescendantOf(clone) then
			d:Destroy()
		elseif d:IsA("Decal") and not d:IsDescendantOf(clone) then
			d.Transparency = 1
		end
	end

	clone.Parent = character
	character:SetAttribute("MorphArchetype", resolveMorphArchetype(template.Name))
	character:SetAttribute("SkinnedR15Morph", template.Name)
	local stamp = character:GetAttribute("RigStamp")
	character:SetAttribute("RigStamp", (if type(stamp) == "number" then stamp else 0) + 1)
	return character
end

type SkinPiece = {
	source: BasePart,
	limb: BasePart,
	rest: CFrame, -- mesh CFrame relative to the character root, facing -Z
	center: Vector3,
	half: number, -- vertical half-extent
}

local function verticalHalfExtent(cf: CFrame, size: Vector3): number
	return math.abs(cf.RightVector.Y) * size.X * 0.5
		+ math.abs(cf.UpVector.Y) * size.Y * 0.5
		+ math.abs(cf.LookVector.Y) * size.Z * 0.5
end

-- Pivot of an R15 joint in root space, placed from the skin's own proportions.
local function jointPivot(jointName: string, parent: SkinPiece?, child: SkinPiece): Vector3
	local c = child.center
	if parent == nil then
		-- Root: on the body axis, at the lower torso.
		return Vector3.new(0, c.Y, 0)
	end
	if string.find(jointName, "Shoulder") ~= nil or string.find(jointName, "Hip") ~= nil then
		return Vector3.new(c.X, c.Y + child.half * 0.7, c.Z)
	end
	local p = parent.center
	local y
	if c.Y > p.Y then
		-- Waist, Neck: the child sits on top of the parent.
		y = ((c.Y - child.half) + (p.Y + parent.half)) * 0.5
	else
		-- Elbow, Wrist, Knee, Ankle: the child hangs below the parent.
		y = ((p.Y - parent.half) + (c.Y + child.half)) * 0.5
	end
	return Vector3.new((c.X + p.X) * 0.5, y, (c.Z + p.Z) * 0.5)
end
local function isMeshSkin(template: Model): boolean
	if template:FindFirstChild("UpperTorso") ~= nil then
		return false
	end
	for _, d in template:GetDescendants() do
		if d:IsA("BasePart") and string.sub(d.Name, -5) == "_Mesh" then
			return true
		end
	end
	return false
end

local function applyMeshSkin(player: Player, template: Model, targetCFrame: CFrame?): Model?
	local character = player.Character
	local charRoot = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local morphRoot = template:FindFirstChild("HumanoidRootPart")
	if character == nil or charRoot == nil or not charRoot:IsA("BasePart") or humanoid == nil then
		return nil
	end
	if morphRoot == nil or not morphRoot:IsA("BasePart") then
		warnOnce(`meshskin:root:{template.Name}`, `[StyleApplier] Morph "{template.Name}" needs a HumanoidRootPart`)
		return nil
	end
	if character:FindFirstChild("UpperTorso") == nil then
		warnOnce("meshskin:r6", "[StyleApplier] mesh-skin killer morphs need an R15 character")
		return nil
	end

	local pieces: { [string]: SkinPiece } = {}
	local bottom = math.huge
	for _, source in template:GetDescendants() do
		if source:IsA("BasePart") and string.sub(source.Name, -5) == "_Mesh" then
			local limbName = string.sub(source.Name, 1, -6)
			local limb = character:FindFirstChild(limbName)
			if limb ~= nil and limb:IsA("BasePart") then
				local rest = SKIN_FLIP * morphRoot.CFrame:ToObjectSpace(source.CFrame)
				local half = verticalHalfExtent(rest, source.Size)
				pieces[limbName] = { source = source, limb = limb, rest = rest, center = rest.Position, half = half }
				bottom = math.min(bottom, rest.Position.Y - half)
			end
		end
	end
	if next(pieces) == nil then
		return nil
	end

	-- Scale changes would rebuild the rig from the attachments and undo the re-jointing.
	humanoid.AutomaticScalingEnabled = false
	if targetCFrame ~= nil then
		character:PivotTo(targetCFrame)
	end

	-- Re-joint the rig so every hidden R15 part rests at the centre of its mesh, with
	-- the pivots where the skin's joints are. Absolute values: applying twice is safe.
	-- Characters come either with Motor6D joints (C0/C1) or, with Roblox's avatar joint
	-- upgrade, with AnimationConstraints whose rest pose is their two RigAttachments.
	for _, joint in character:GetDescendants() do
		local part0: Instance? = nil
		local part1: Instance? = nil
		if joint:IsA("Motor6D") then
			part0 = joint.Part0
			part1 = joint.Part1
		elseif joint:IsA("AnimationConstraint") then
			part0 = if joint.Attachment0 ~= nil then joint.Attachment0.Parent else nil
			part1 = if joint.Attachment1 ~= nil then joint.Attachment1.Parent else nil
		end
		local child = if part1 ~= nil then pieces[part1.Name] else nil
		local parent = if part0 ~= nil then pieces[part0.Name] else nil
		if part0 ~= nil and part1 ~= nil and child ~= nil and (parent ~= nil or part0 == charRoot) then
			local pivot = CFrame.new(jointPivot(joint.Name, parent, child))
			local parentRest = if parent ~= nil then CFrame.new(parent.center) else CFrame.identity
			local c0 = parentRest:Inverse() * pivot
			local c1 = CFrame.new(child.center):Inverse() * pivot
			if joint:IsA("Motor6D") then
				joint.C0 = c0
				joint.C1 = c1
			elseif joint:IsA("AnimationConstraint") then
				local a0 = joint.Attachment0 :: Attachment
				local a1 = joint.Attachment1 :: Attachment
				a0.CFrame = c0
				a1.CFrame = c1
			end
			-- The rig attachments carry the rest pose of AnimationConstraints (and their
			-- BallSocketConstraints), and BuildRigFromAttachments rebuilds Motor6Ds from them.
			local attachment0 = part0:FindFirstChild(`{joint.Name}RigAttachment`)
			if attachment0 ~= nil and attachment0:IsA("Attachment") then
				attachment0.CFrame = c0
			end
			local attachment1 = part1:FindFirstChild(`{joint.Name}RigAttachment`)
			if attachment1 ~= nil and attachment1:IsA("Attachment") then
				attachment1.CFrame = c1
			end
		end
	end
	-- The root then stands as high above the feet as in the template.
	humanoid.HipHeight = math.max(0.2, -bottom - charRoot.Size.Y * 0.5)

	local old = character:FindFirstChild("KillerSkin")
	if old ~= nil then
		old:Destroy()
	end
	local skin = Instance.new("Folder")
	skin.Name = "KillerSkin"
	for _, piece in pieces do
		local mesh = piece.source:Clone()
		for _, child in mesh:GetChildren() do
			if child:IsA("JointInstance") or child:IsA("WeldConstraint") then
				child:Destroy()
			end
		end
		local offset = CFrame.new(piece.center):ToObjectSpace(piece.rest)
		mesh.Anchored = false
		mesh.CanCollide = false
		mesh.CanTouch = false
		mesh.CanQuery = false
		mesh.Massless = true
		mesh.CFrame = piece.limb.CFrame * offset
		local weld = Instance.new("Weld")
		weld.Name = "SkinWeld"
		weld.Part0 = piece.limb
		weld.Part1 = mesh
		weld.C0 = offset
		weld.Parent = mesh
		mesh.Parent = skin
		piece.limb.Transparency = 1
	end
	-- Hats, hair and the face would float on the hidden avatar.
	for _, d in character:GetDescendants() do
		if d:IsA("Accessory") then
			d:Destroy()
		elseif d:IsA("Decal") and d.Parent ~= nil and d.Parent.Name == "Head" then
			d.Transparency = 1
		end
	end
	skin.Parent = character
	-- Tells the owner's MovementController that the joint rest pose changed (it keeps
	-- its own copy of the Root/Waist C0 for leaning). Set last, after the C0 changes.
	local stamp = character:GetAttribute("RigStamp")
	character:SetAttribute("RigStamp", (if type(stamp) == "number" then stamp else 0) + 1)
	return character
end

local function swapCharacterToFolderModel(player: Player, folderName: string, morphName: string, targetCFrame: CFrame?): Model?
	local folder = getStorageFolder(folderName)
	local template = if folder then folder:FindFirstChild(morphName) else nil
	if template == nil or not template:IsA("Model") then
		warnOnce(`morph:{folderName}:{morphName}`, `[StyleApplier] Morph "{morphName}" not found in ServerStorage.{folderName}`)
		return nil
	end
	if isSkinnedR15(template :: Model) then
		return applySkinnedR15Skin(player, template :: Model, targetCFrame)
	end
	if isMeshSkin(template :: Model) then
		local res = applyMeshSkin(player, template :: Model, targetCFrame)
		if res ~= nil then
			res:SetAttribute("MorphArchetype", resolveMorphArchetype(morphName))
		end
		return res
	end

	local morph = (template :: Model):Clone()
	local humanoid = morph:FindFirstChildOfClass("Humanoid")
	local root = morph:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or root == nil or not root:IsA("BasePart") then
		warnOnce(`morphinvalid:{morphName}`, `[StyleApplier] Morph "{morphName}" needs a Humanoid and a HumanoidRootPart`)
		morph:Destroy()
		return nil
	end
	local savedHipHeight = humanoid.HipHeight
	humanoid.AutomaticScalingEnabled = false
	if morph.PrimaryPart == nil then
		morph.PrimaryPart = root
	end
	for _, descendant in morph:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = false
			if descendant.Name == "Detail" then
				descendant.CanCollide = false
				descendant.Massless = true
			end
		end
	end
	if morph:FindFirstChildWhichIsA("Motor6D", true) == nil then
		humanoid:BuildRigFromAttachments()
	end

	local oldCharacter = player.Character
	local spawnCFrame = targetCFrame
	if oldCharacter ~= nil then
		local animate = oldCharacter:FindFirstChild("Animate")
		if animate ~= nil and morph:FindFirstChild("Animate") == nil then
			animate:Clone().Parent = morph
		end
		if spawnCFrame == nil then
			local oldRoot = oldCharacter:FindFirstChild("HumanoidRootPart")
			if oldRoot ~= nil and oldRoot:IsA("BasePart") then
				spawnCFrame = oldRoot.CFrame
			end
		end
	end
	if spawnCFrame ~= nil then
		morph:PivotTo(spawnCFrame)
	end

	morph.Name = player.Name
	morph:SetAttribute("MorphArchetype", resolveMorphArchetype(morphName))
	morph.Parent = workspace
	humanoid.AutomaticScalingEnabled = false
	humanoid.HipHeight = savedHipHeight
	player.Character = morph
	pcall(function()
		root:SetNetworkOwner(player)
	end)
	if oldCharacter ~= nil and oldCharacter ~= morph then
		task.defer(function()
			if oldCharacter.Parent ~= nil then
				oldCharacter:Destroy()
			end
		end)
	end
	return morph
end

--[[
	Replaces player.Character with a clone of ServerStorage.SuperMorphs[morphName] at the
	current position. Copies the default Animate script so the morph animates.
]]
function StyleApplier.SwapToMorph(player: Player, morphName: string, targetCFrame: CFrame?): Model?
	return swapCharacterToFolderModel(player, GameConfigs.World.SuperMorphs, morphName, targetCFrame)
end

--[[
	Replaces a Killer's character with their full custom R15 model from ServerStorage.KillerMorphs.
	Falls back cleanly (returns nil) if the model is missing so accessories can be used instead.
]]
function StyleApplier.SwapToKillerMorph(player: Player, morphName: string, targetCFrame: CFrame?): Model?
	return swapCharacterToFolderModel(player, GameConfigs.World.KillerMorphs, morphName, targetCFrame)
end

--[[
	Hot-swaps a Killer's visual form mid-match (e.g. Mimic Disguise <-> TrueForm)
	preserving current position, velocity, attributes, and controllers with zero respawn flicker.
]]
function StyleApplier.SwapKillerForm(player: Player, morphName: string): Model?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local currentCF = if root ~= nil and root:IsA("BasePart") then root.CFrame else nil
	local folder = getStorageFolder(GameConfigs.World.KillerMorphs)
	local template = if folder then folder:FindFirstChild(morphName) else nil
	if template ~= nil and template:IsA("Model") then
		if isSkinnedR15(template :: Model) then
			return applySkinnedR15Skin(player, template :: Model, nil)
		elseif isMeshSkin(template :: Model) then
			local res = applyMeshSkin(player, template :: Model, nil)
			if res ~= nil then
				res:SetAttribute("MorphArchetype", resolveMorphArchetype(morphName))
			end
			return res
		end
		return swapCharacterToFolderModel(player, GameConfigs.World.KillerMorphs, morphName, currentCF)
	end
	-- Even if model isn't imported yet in Studio, update MorphArchetype so animations/VFX still switch!
	if character ~= nil then
		character:SetAttribute("MorphArchetype", resolveMorphArchetype(morphName))
	end
	return character
end

-- Respawns the player's normal avatar and moves it to `cframe`. Yields.
function StyleApplier.RespawnAt(player: Player, cframe: CFrame): Model?
	if player.Parent == nil then
		return nil
	end
	player:LoadCharacter()
	local character = player.Character
	if character ~= nil then
		character:PivotTo(cframe)
	end
	return character
end

return StyleApplier
