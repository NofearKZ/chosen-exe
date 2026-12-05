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

-- The Common style of a hero (used in Ranked, where gacha styles are disabled).
function StyleApplier.GetDefaultStyleForHero(heroId: string): string?
	local defaultId = `{heroId}_Default`
	if GameConfigs.Styles[defaultId] ~= nil then
		return defaultId
	end
	for styleId, style in GameConfigs.Styles do
		if style.Hero == heroId and style.Rarity == "Common" then
			return styleId
		end
	end
	return nil
end

-- Clones the named accessories onto the character. Returns how many were applied.
function StyleApplier.ApplyAccessories(character: Model, accessoryNames: { string }): number
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local folderName = GameConfigs.World.StyleAccessories
	local folder = getStorageFolder(folderName)
	if humanoid == nil or folder == nil then
		return 0
	end

	local applied = 0
	for _, name in accessoryNames do
		local template = folder:FindFirstChild(name)
		if template ~= nil and template:IsA("Accessory") then
			local accessory = template:Clone()
			accessory:SetAttribute(MATCH_ACCESSORY_ATTRIBUTE, true)
			humanoid:AddAccessory(accessory)
			applied += 1
		else
			warnOnce(`acc:{name}`, `[StyleApplier] Accessory "{name}" not found in ServerStorage.{folderName}`)
		end
	end
	return applied
end

function StyleApplier.RemoveMatchAccessories(character: Model)
	for _, child in character:GetChildren() do
		if child:IsA("Accessory") and child:GetAttribute(MATCH_ACCESSORY_ATTRIBUTE) == true then
			child:Destroy()
		end
	end
end

local function swapCharacterToFolderModel(player: Player, folderName: string, morphName: string, targetCFrame: CFrame?): Model?
	local folder = getStorageFolder(folderName)
	local template = if folder then folder:FindFirstChild(morphName) else nil
	if template == nil or not template:IsA("Model") then
		warnOnce(`morph:{folderName}:{morphName}`, `[StyleApplier] Morph "{morphName}" not found in ServerStorage.{folderName}`)
		return nil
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
	if morph:FindFirstChildOfClass("Motor6D", true) == nil then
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
function StyleApplier.SwapToMorph(player: Player, morphName: string): Model?
	return swapCharacterToFolderModel(player, GameConfigs.World.SuperMorphs, morphName, nil)
end

--[[
	Replaces a Killer's character with their full custom R15 model from ServerStorage.KillerMorphs.
	Falls back cleanly (returns nil) if the model is missing so accessories can be used instead.
]]
function StyleApplier.SwapToKillerMorph(player: Player, morphName: string, targetCFrame: CFrame?): Model?
	return swapCharacterToFolderModel(player, GameConfigs.World.KillerMorphs, morphName, targetCFrame)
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
