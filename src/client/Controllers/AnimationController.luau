--!strict
--[[
	AnimationController (client)
	Drives custom R15 character animations for CHOSEN.EXE:
	  - Uses published rbxassetid:// IDs from GameConfigs.Animations when set, or
	    automatically registers Studio KeyframeSequences from ReplicatedStorage.Animations
	    via KeyframeSequenceProvider so every clip plays cleanly during Playtest.
	  - Looping state clips: AltarCharge, InjuredRun, DownedCrawl, SuperHover.
	  - Action one-shots: KillerSwing, AltarKick, Vault.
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

	for name, animId in resolvedIds do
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
	local track = tracks[name]
	if track == nil then
		return
	end
	track:Play(0.08, 1, speed or 1)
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
		task.spawn(loadTracksForCharacter, character)
	end)

	-- Trigger Killer attack & altar kick swings when the local Killer performs them
	Remotes.Events.GameVFX.OnClientEvent:Connect(function(effectType: unknown, position: unknown)
		if type(effectType) ~= "string" or typeof(position) ~= "Vector3" then
			return
		end
		local char = player.Character
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if root == nil or not root:IsA("BasePart") then
			return
		end
		if player:GetAttribute("MatchRole") == "Killer" and (root.Position - position).Magnitude <= 14 then
			if effectType == "KillerSwing" then
				AnimationController.PlayAction("KillerSwing", 1.1)
			elseif effectType == "AltarKick" then
				AnimationController.PlayAction("AltarKick", 1.0)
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
		local isSuper = player:GetAttribute("IsSuper") == true
		local moving = humanoid.MoveDirection.Magnitude > 0.1

		-- One-shot Vault animation
		local vaulting = MovementController.IsVaulting()
		if vaulting and not wasVaulting then
			AnimationController.PlayAction("Vault", 1.15)
		end
		wasVaulting = vaulting

		-- Looping states
		local holdKind = InteractionController.GetActiveHoldKind()
		local charging = inMatch and (holdKind == "Altar" or holdKind == "Cocoon")
		local downed = inMatch and state == "Downed"
		local injured = inMatch and state == "Injured" and not charging and not isSuper
		local hovering = inMatch and MovementController.IsHovering()

		setLoopingTrack("AltarCharge", charging, 1)
		setLoopingTrack("DownedCrawl", downed, if moving then 1.05 else 0.15)
		-- Stride rate follows ground speed (the clip was tuned for ~17.5 studs/s)
		local strideRate = math.clamp(MovementController.GetHorizontalSpeed() / 17.5, 0.8, 2)
		setLoopingTrack("InjuredRun", injured and moving, strideRate)
		setLoopingTrack("SuperHover", hovering, 1)
	end)
end

return AnimationController
