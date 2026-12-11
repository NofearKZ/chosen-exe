--!strict
--[[
	WaterController (client)
	Brings the arena ponds to life (they are built in the place by tools/arena_dressing.luau):

	  * Surfaces tagged "AnimatedWater": the caustics and swell textures drift in different
	    directions, so the water moves. Only ponds within DRAW_RANGE update, ~30 times a second.
	  * Ponds tagged "ArenaPond" (attributes Level, Radius): when your character wades through
	    one, rings spread from your feet and you hear the splash of each step. Others see their
	    own splashes only (no network traffic).

	Pure decoration: ponds have no collision and change no movement.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer

local DRAW_RANGE = 260
local TICK = 1 / 30
local STEP_INTERVAL = 0.32 -- seconds between splashes at running speed
local SPLASH_SOUNDS = {
	"rbxassetid://9125703162", -- Mud Puddle Splash Shallow Water Impacts Hits 19 (ProSoundEffects)
	"rbxassetid://9125702803", -- ... Hits 13
	"rbxassetid://9125703168", -- ... Hits 18
}
local RING_TEXTURE = "rbxassetid://97289311756847"

local WaterController = {}
local started = false

local surfaces: { BasePart } = {}
local ponds: { Model } = {}
local lastTick = 0
local nextStepAt = 0
local splashEmitter: ParticleEmitter? = nil
local splashAnchor: Attachment? = nil

local function track(list: { any }, tag: string)
	for _, inst in CollectionService:GetTagged(tag) do
		table.insert(list, inst)
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(function(inst)
		table.insert(list, inst)
	end)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(inst)
		local i = table.find(list, inst)
		if i then
			table.remove(list, i)
		end
	end)
end

local function ensureSplashEmitter(): (ParticleEmitter, Attachment)
	if splashEmitter ~= nil and splashAnchor ~= nil and splashAnchor.Parent ~= nil then
		return splashEmitter, splashAnchor
	end
	local attachment = Instance.new("Attachment")
	attachment.Name = "PondSplash"
	attachment.Parent = workspace.Terrain
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = RING_TEXTURE
	emitter.Enabled = false
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	emitter.Speed = NumberRange.new(0.01)
	emitter.SpreadAngle = Vector2.new(0, 0)
	emitter.Lifetime = NumberRange.new(0.9, 1.3)
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 4.2) })
	emitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) })
	emitter.Color = ColorSequence.new(Color3.fromRGB(185, 230, 240))
	emitter.LightEmission = 0.3
	emitter.LightInfluence = 0.5
	emitter.Parent = attachment
	splashEmitter = emitter
	splashAnchor = attachment
	return emitter, attachment
end

local function playSplash(position: Vector3, loud: boolean)
	local sound = Instance.new("Sound")
	sound.SoundId = SPLASH_SOUNDS[math.random(1, #SPLASH_SOUNDS)]
	sound.Volume = if loud then 0.55 else 0.32
	sound.PlaybackSpeed = 0.9 + math.random() * 0.25
	sound.Parent = SoundService
	sound:Play()
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	local emitter, attachment = ensureSplashEmitter()
	attachment.WorldPosition = position
	emitter:Emit(if loud then 3 else 1)
end

-- The pond the point is standing in (water above the ground under it), if any.
local function pondAt(position: Vector3): Model?
	for _, pond in ponds do
		local level = pond:GetAttribute("Level")
		local radius = pond:GetAttribute("Radius")
		local center = pond:GetPivot().Position
		if type(level) == "number" and type(radius) == "number" then
			local dx, dz = position.X - center.X, position.Z - center.Z
			if dx * dx + dz * dz < radius * radius and position.Y < level + 3.6 and position.Y > level - 4 then
				return pond
			end
		end
	end
	return nil
end

local function update(now: number)
	local camera = workspace.CurrentCamera
	local camPos = if camera then camera.CFrame.Position else Vector3.zero
	for _, surface in surfaces do
		if surface.Parent ~= nil and (surface.Position - camPos).Magnitude < DRAW_RANGE then
			local caustics = surface:FindFirstChild("Caustics")
			local swell = surface:FindFirstChild("Swell")
			if caustics and caustics:IsA("Texture") then
				caustics.OffsetStudsU = (now * 0.9) % caustics.StudsPerTileU
				caustics.OffsetStudsV = (math.sin(now * 0.21) * 3 + now * 0.35) % caustics.StudsPerTileV
			end
			if swell and swell:IsA("Texture") then
				swell.OffsetStudsU = (-now * 0.45) % swell.StudsPerTileU
				swell.OffsetStudsV = (now * 0.6) % swell.StudsPerTileV
			end
		end
	end

	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if root == nil or not root:IsA("BasePart") or humanoid == nil then
		return
	end
	local pond = pondAt(root.Position)
	if pond == nil then
		return
	end
	local level = pond:GetAttribute("Level") :: number
	local velocity = root.AssemblyLinearVelocity
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	local grounded = humanoid.FloorMaterial ~= Enum.Material.Air
	if grounded and speed > 3 and now >= nextStepAt then
		nextStepAt = now + math.clamp(STEP_INTERVAL * 16 / speed, 0.16, 0.5)
		playSplash(Vector3.new(root.Position.X, level + 0.1, root.Position.Z), speed > 30)
	elseif not grounded and velocity.Y < -18 and root.Position.Y < level + 4 and now >= nextStepAt then
		-- Landing in the water.
		nextStepAt = now + 0.4
		playSplash(Vector3.new(root.Position.X, level + 0.1, root.Position.Z), true)
	end
end

function WaterController.Start()
	if started then
		return
	end
	started = true
	track(surfaces, "AnimatedWater")
	track(ponds, "ArenaPond")
	RunService.Heartbeat:Connect(function()
		if #surfaces == 0 and #ponds == 0 then
			return
		end
		local now = os.clock()
		if now - lastTick < TICK then
			return
		end
		lastTick = now
		update(now)
	end)
end

return WaterController
