--!strict
--[[
	WorldAnimator (client)
	Brings the Broken Cartridge Arena and 3D Lobby Hub alive purely on the client:
	  - Levitates & spins all 10 Emerald Altar crystals; spin rate & glow scale with Progress
	    (0 -> 100%) and shows a clean world-space progress bar while charging.
	  - Portal beacons (vertical Beams + swirling particles) when PortalState == "Open" / "Locked".
	  - Drifts floating sky voxels & rotates the Central Broken Cartridge monolith.
	  - Spins the Gacha crystal in LobbyHub & dresses the 3D Wardrobe DisplayMannequin with
	    the player's currently equipped style accessories from ReplicatedStorage.StylePreviews.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local UI = require(script.Parent.Parent.Util.UI)
local SettingsController = require(script.Parent.SettingsController)

local player = Players.LocalPlayer

type AltarAnim = {
	Model: Instance,
	Core: BasePart,
	BaseCFrame: CFrame,
	Phase: number,
	Light: PointLight?,
	ProgressGui: BillboardGui,
	ProgressFill: Frame,
	ProgressText: TextLabel,
}

type FloatPart = {
	Part: BasePart,
	BaseCFrame: CFrame,
	Speed: number,
	Amp: number,
	Phase: number,
}

type PortalVFX = {
	Model: Instance,
	Core: BasePart,
	Emitter: ParticleEmitter,
	Beacon: Part,
}

local WorldAnimator = {}

local started = false
local altars: { AltarAnim } = {}
local registeredAltars: { [Instance]: boolean } = {}
local floaters: { FloatPart } = {}
local registeredFloaters: { [BasePart]: boolean } = {}
local portals: { PortalVFX } = {}
local registeredPortals: { [Instance]: boolean } = {}
local mannequinAccessories: { Instance } = {}

local function registerAltar(child: Instance, idx: number)
	if registeredAltars[child] then
		return
	end
	local core: BasePart? = if child:IsA("Model")
		then (child.PrimaryPart or child:FindFirstChild("EmeraldCore") :: BasePart?)
		elseif child:IsA("BasePart") then child
		else nil
	if core == nil or not core:IsA("BasePart") then
		return
	end
	registeredAltars[child] = true

	local bb = UI.apply(Instance.new("BillboardGui"), {
		Name = "AltarProgressWorld",
		Adornee = core,
		Size = UDim2.fromOffset(110, 28),
		StudsOffset = Vector3.new(0, 3.6, 0),
		MaxDistance = 45,
		AlwaysOnTop = false,
		Enabled = false,
		Parent = core,
	})
	local _, fill = UI.bar({
		Position = UDim2.fromOffset(0, 14),
		Size = UDim2.new(1, 0, 0, 10),
		Parent = bb,
	}, UI.Colors.Emerald)
	local lbl = UI.label({
		Size = UDim2.new(1, 0, 0, 14),
		Text = "0%",
		TextSize = 12,
		Font = UI.FontMono,
		TextColor3 = UI.Colors.Emerald,
		Parent = bb,
	})

	table.insert(altars, {
		Model = child,
		Core = core,
		BaseCFrame = core.CFrame,
		Phase = idx * 0.7,
		Light = core:FindFirstChildOfClass("PointLight"),
		ProgressGui = bb,
		ProgressFill = fill,
		ProgressText = lbl,
	})
end

local function setupAltars()
	local folder = workspace:FindFirstChild(GameConfigs.World.Altars)
	if folder == nil then
		return
	end
	for idx, child in folder:GetChildren() do
		registerAltar(child, idx)
	end
end

local function registerPortal(child: Instance)
	if registeredPortals[child] then
		return
	end
	local core: BasePart? = if child:IsA("Model")
		then child.PrimaryPart
		elseif child:IsA("BasePart") then child
		else nil
	if core == nil or not core:IsA("BasePart") then
		return
	end
	registeredPortals[child] = true

	local pe = Instance.new("ParticleEmitter")
	pe.Name = "PortalVortex"
	pe.LightEmission = 1
	pe.Rate = 24
	pe.Lifetime = NumberRange.new(0.6, 1.2)
	pe.Speed = NumberRange.new(2, 6)
	pe.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.9),
		NumberSequenceKeypoint.new(1, 0),
	})
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Enabled = false
	pe.Parent = core

	local beacon = Instance.new("Part")
	beacon.Name = "PortalBeaconBeam"
	beacon.Shape = Enum.PartType.Cylinder
	beacon.Anchored = true
	beacon.CanCollide = false
	beacon.CanQuery = false
	beacon.CanTouch = false
	beacon.CastShadow = false
	beacon.Material = Enum.Material.Neon
	beacon.Color = Color3.fromRGB(60, 210, 255)
	beacon.Transparency = 1
	beacon.Size = Vector3.new(160, 2.2, 2.2)
	beacon.CFrame = CFrame.new(core.Position + Vector3.new(0, 80, 0)) * CFrame.Angles(0, 0, math.rad(90))
	beacon.Parent = workspace.CurrentCamera

	table.insert(portals, {
		Model = child,
		Core = core,
		Emitter = pe,
		Beacon = beacon,
	})
end

local function setupPortals()
	local folder = workspace:FindFirstChild(GameConfigs.World.Portals)
	if folder == nil then
		return
	end
	for _, child in folder:GetChildren() do
		registerPortal(child)
	end
end

local function registerFloater(part: BasePart, idx: number, speed: number, amp: number)
	if registeredFloaters[part] then
		return
	end
	registeredFloaters[part] = true
	table.insert(floaters, {
		Part = part,
		BaseCFrame = part.CFrame,
		Speed = speed,
		Amp = amp,
		Phase = idx * 0.9,
	})
end

local function setupFloaters()
	local arena = workspace:FindFirstChild("ArenaGeometry")
	if arena ~= nil then
		for idx, desc in arena:GetDescendants() do
			if desc:IsA("BasePart") and (string.sub(desc.Name, 1, 9) == "SkyVoxel_" or desc.Name == "BrokenCartridgeCore") then
				registerFloater(
					desc,
					idx,
					if desc.Name == "BrokenCartridgeCore" then 0.55 else 0.25 + (idx % 5) * 0.08,
					if desc.Name == "BrokenCartridgeCore" then 1.2 else 2.0
				)
			end
		end
	end

	local hub = workspace:FindFirstChild(GameConfigs.World.LobbyHub)
	if hub ~= nil then
		local gCore = hub:FindFirstChild("MythicCore", true)
		if gCore ~= nil and gCore:IsA("BasePart") then
			registerFloater(gCore, 0, 1.4, 0.55)
		end
	end
end

local function dressHubMannequin()
	for _, old in mannequinAccessories do
		if old.Parent ~= nil then
			old:Destroy()
		end
	end
	table.clear(mannequinAccessories)

	local hub = workspace:FindFirstChild(GameConfigs.World.LobbyHub)
	local mannequin = if hub then hub:FindFirstChild("DisplayMannequin", true) else nil
	if mannequin == nil or not mannequin:IsA("Model") then
		return
	end
	local styleId = tostring(player:GetAttribute("EquippedStyle") or "Speedster_Default")
	local style = GameConfigs.Styles[styleId]
	local previews = ReplicatedStorage:FindFirstChild("StylePreviews")
	if style == nil or previews == nil then
		return
	end

	for _, accName in style.Accessories do
		local tmpl = previews:FindFirstChild(accName)
		if tmpl ~= nil and tmpl:IsA("Accessory") then
			local clone = tmpl:Clone()
			local handle = clone:FindFirstChild("Handle")
			if handle ~= nil and handle:IsA("BasePart") then
				local hAtt = handle:FindFirstChildOfClass("Attachment")
				local rigAtt: Attachment? = nil
				if hAtt ~= nil then
					for _, desc in mannequin:GetDescendants() do
						if desc:IsA("Attachment") and desc.Name == hAtt.Name then
							rigAtt = desc
							break
						end
					end
				end
				if rigAtt ~= nil and hAtt ~= nil then
					local targetCF = rigAtt.WorldCFrame * hAtt.CFrame:Inverse()
					local delta = targetCF * handle.CFrame:Inverse()
					for _, desc in clone:GetDescendants() do
						if desc:IsA("BasePart") then
							desc.Anchored = true
							desc.CanCollide = false
							desc.CFrame = delta * desc.CFrame
						elseif desc:IsA("WeldConstraint") then
							desc:Destroy()
						end
					end
					clone.Parent = mannequin
					table.insert(mannequinAccessories, clone)
				else
					clone:Destroy()
				end
			else
				clone:Destroy()
			end
		end
	end
end

function WorldAnimator.Start()
	if started then
		return
	end
	started = true

	setupAltars()
	setupPortals()
	setupFloaters()
	dressHubMannequin()

	player:GetAttributeChangedSignal("EquippedStyle"):Connect(dressHubMannequin)

	local t = 0
	local nextRescanAt = 1
	RunService.RenderStepped:Connect(function(dt: number)
		t += dt
		-- Support Workspace.StreamingEnabled: register newly streamed altars/portals/floaters automatically
		if t >= nextRescanAt then
			nextRescanAt = t + 1.5
			setupAltars()
			setupPortals()
			setupFloaters()
		end
		local lowVFX = SettingsController.GetBool("LowVFX", false)

		-- 1. Levitating & accelerating Emerald Altar crystals + world progress bar
		for _, a in altars do
			if a.Core.Parent ~= nil then
				local prog = a.Model:GetAttribute("Progress")
				local pct = if type(prog) == "number" then math.clamp(prog, 0, 100) else 0
				local completed = a.Model:GetAttribute("Completed") == true
				local spinSpeed = if completed then 2.4 else (0.7 + (pct / 100) * 3.0)
				local bob = math.sin(t * 2.2 + a.Phase) * 0.4
				a.Core.CFrame = a.BaseCFrame * CFrame.new(0, bob, 0) * CFrame.Angles(0, t * spinSpeed, 0)

				if a.Light ~= nil then
					a.Light.Brightness = if completed then 2.8 else (1.0 + (pct / 100) * 1.6)
				end

				local showWorldBar = player:GetAttribute("InMatch") == true and pct > 0 and not completed
				a.ProgressGui.Enabled = showWorldBar
				if showWorldBar then
					a.ProgressFill.Size = UDim2.fromScale(pct / 100, 1)
					a.ProgressText.Text = `{math.floor(pct)}%`
				end
			end
		end

		-- 2. Giant Ring Portal vortex & vertical sky beacon
		for _, p in portals do
			local state = p.Model:GetAttribute("PortalState")
			if state == "Open" then
				p.Emitter.Enabled = not lowVFX
				p.Emitter.Color = ColorSequence.new(Color3.fromRGB(65, 215, 255), Color3.new(1, 1, 1))
				p.Beacon.Color = Color3.fromRGB(65, 215, 255)
				p.Beacon.Transparency = 0.72 + math.sin(t * 4) * 0.08
			elseif state == "Locked" then
				p.Emitter.Enabled = not lowVFX
				p.Emitter.Color = ColorSequence.new(Color3.fromRGB(230, 35, 50), Color3.fromRGB(40, 10, 20))
				p.Beacon.Color = Color3.fromRGB(230, 35, 50)
				p.Beacon.Transparency = 0.82
			else
				p.Emitter.Enabled = false
				p.Beacon.Transparency = 1
			end
		end

		-- 3. Floating sky voxels & Gacha core
		if not lowVFX then
			for _, f in floaters do
				if f.Part.Parent ~= nil then
					local yOff = math.sin(t * f.Speed + f.Phase) * f.Amp
					f.Part.CFrame = f.BaseCFrame * CFrame.new(0, yOff, 0) * CFrame.Angles(0, t * f.Speed * 0.6, 0)
				end
			end
		end
	end)
end

return WorldAnimator
