--!strict
--[[
	SnareController (client)
	How Cursed Doll's Stitch Snares (workspace.MatchSnares, built by AbilityManager) look
	on this screen. They are meant to be found, not seen from across the map:

	  Killer     always sees its snares, faintly, with a slow pulse on the stitches.
	  Survivors  nothing beyond FADE_FAR studs from the centre; fades in closer, fully
	             readable only within FADE_NEAR studs (the trap radius is ~6.5).
	  Spectators like survivors.

	Visibility goes through LocalTransparencyModifier, so the server copy is untouched.
	Runs every TICK seconds, not every frame.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer

local TICK = 0.12
local FADE_FAR = 20 -- studs from the trap's centre: invisible beyond this
local FADE_NEAR = 10 -- fully readable within this (the trap radius is ~6.5)
local KILLER_MODIFIER = 0.15 -- the Killer sees its snares a bit fainter than placed

local SnareController = {}

local started = false

local function localPosition(): Vector3?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root ~= nil and root:IsA("BasePart") then
		return root.Position
	end
	local camera = Workspace.CurrentCamera
	return if camera then camera.CFrame.Position else nil
end

local function applyTo(model: Instance, modifier: number, pulse: number)
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			local stitch = part.Name ~= "Patch"
			part.LocalTransparencyModifier = if stitch then math.clamp(modifier - pulse, 0, 1) else modifier
		end
	end
end

local function update(folder: Instance)
	local snares = folder:GetChildren()
	if #snares == 0 then
		return
	end
	local isKiller = player:GetAttribute("MatchRole") == "Killer" and player:GetAttribute("InMatch") == true
	local position = localPosition()
	local pulse = (math.sin(os.clock() * 2.4) + 1) * 0.08
	for _, model in snares do
		if not model:IsA("Model") then
			continue
		end
		if isKiller then
			applyTo(model, KILLER_MODIFIER, pulse)
			continue
		end
		local primary = model.PrimaryPart
		if position == nil or primary == nil then
			applyTo(model, 1, 0)
			continue
		end
		local flat = Vector3.new(primary.Position.X - position.X, 0, primary.Position.Z - position.Z).Magnitude
		-- 1 = invisible (far), 0 = as placed (close).
		local alpha = math.clamp((flat - FADE_NEAR) / (FADE_FAR - FADE_NEAR), 0, 1)
		applyTo(model, alpha, 0)
	end
end

function SnareController.Start()
	if started then
		return
	end
	started = true
	task.spawn(function()
		while true do
			local folder = Workspace:FindFirstChild("MatchSnares")
			if folder ~= nil then
				update(folder)
			end
			task.wait(TICK)
		end
	end)
end

return SnareController
