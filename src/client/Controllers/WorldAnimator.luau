--!strict
--[[
	WorldAnimator (client)
	Brings the Mist Cliff Arena and 3D Lobby Hub alive purely on the client:
	  - Levitates & spins all 10 Crimson Shrine/Altar crystals; spin rate, light glow,
	    rising crimson embers, dark shrine mist, and spatial ambient hum scale smoothly
	    with Progress (0 -> 100%) and Completed state.
	  - Portal beacons (vertical Beams + swirling particles) when PortalState == "Open" / "Locked".
	  - Drifts floating sky voxels & rotates the LobbyHub Gacha crystal.
	  - Dresses the 3D Wardrobe DisplayMannequin with the player's equipped style accessories.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local UI = require(script.Parent.Parent.Util.UI)
local SettingsController = require(script.Parent.SettingsController)

local ALTAR_HUM_SOUND_ID = "rbxassetid://9113731775" -- Cave Presence Eerie Musical Hum 1
local ALTAR_HUM_GAIN = (GameConfigs.Audio.SfxGain :: { [string]: number })[ALTAR_HUM_SOUND_ID] or 1
-- Altar lights stay local so the night ground is not flooded red (the place ships range 64, brightness 4.5).
local ALTAR_CORE_LIGHT_RANGE = 26
local ALTAR_RING_LIGHT_RANGE = 16
local ALTAR_RING_LIGHT_BRIGHTNESS = 1.2

local player = Players.LocalPlayer

type AltarAnim = {
	Model: Instance,
	Core: BasePart,
	BaseCFrame: CFrame,
	Phase: number,
	Light: PointLight?,
	Embers: ParticleEmitter,
	Smoke: ParticleEmitter,
	Hum: Sound,
	WasCompleted: boolean,
	ProgressGui: BillboardGui,
	ProgressFill: Frame,
	ProgressText: TextLabel,
	StatusGui: BillboardGui, -- restored / not restored marker, seen through walls
	StatusIcon: TextLabel,
	StatusText: TextLabel,
	KillerAura: Highlight?, -- the Killer sees every altar's aura
}

local ALTAR_OPEN_COLOR = Color3.fromRGB(235, 45, 60)
local ALTAR_RESTORED_COLOR = Color3.fromRGB(255, 214, 90)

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

local function getAmbienceBus(): SoundGroup?
	local master = SoundService:FindFirstChild("Master")
	if master ~= nil then
		local amb = master:FindFirstChild("Ambience")
		if amb ~= nil and amb:IsA("SoundGroup") then
			return amb
		end
	end
	local direct = SoundService:FindFirstChild("Ambience")
	return if direct ~= nil and direct:IsA("SoundGroup") then direct else nil
end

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

	for _, d in child:GetDescendants() do
		if d:IsA("PointLight") then
			if d.Parent == core then
				d.Range = math.min(d.Range, ALTAR_CORE_LIGHT_RANGE)
			else
				d.Range = math.min(d.Range, ALTAR_RING_LIGHT_RANGE)
				d.Brightness = math.min(d.Brightness, ALTAR_RING_LIGHT_BRIGHTNESS)
			end
		end
	end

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

	-- Status marker: a red diamond with the charge for altars still to restore, a gold
	-- check for restored ones. Always on top so the team can read the map at a glance.
	local statusGui = UI.apply(Instance.new("BillboardGui"), {
		Name = "AltarStatusMarker",
		Adornee = core,
		Size = UDim2.fromOffset(56, 40),
		StudsOffset = Vector3.new(0, 6.2, 0),
		MaxDistance = 420,
		AlwaysOnTop = true,
		LightInfluence = 0,
		Enabled = false,
		Parent = core,
	})
	local statusIcon = UI.label({
		Size = UDim2.new(1, 0, 0, 24),
		Text = "◆",
		TextSize = 22,
		Font = UI.FontMono,
		TextColor3 = ALTAR_OPEN_COLOR,
		TextStrokeTransparency = 0.35,
		Parent = statusGui,
	})
	local statusText = UI.label({
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(1, 0, 0, 14),
		Text = "",
		TextSize = 11,
		Font = UI.FontMono,
		TextColor3 = ALTAR_OPEN_COLOR,
		TextStrokeTransparency = 0.35,
		Parent = statusGui,
	})

	-- Rising glowing crimson embers
	local embers = Instance.new("ParticleEmitter")
	embers.Name = "AltarCrimsonEmbers"
	embers.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 85, 65)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(220, 28, 42)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 12, 24)),
	})
	embers.LightEmission = 0.85
	embers.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.16),
		NumberSequenceKeypoint.new(0.5, 0.26),
		NumberSequenceKeypoint.new(1, 0),
	})
	embers.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.75, 0.4),
		NumberSequenceKeypoint.new(1, 1),
	})
	embers.Lifetime = NumberRange.new(1.2, 2.4)
	embers.Speed = NumberRange.new(1.5, 4.2)
	embers.Acceleration = Vector3.new(0, 2.8, 0)
	embers.SpreadAngle = Vector2.new(35, 35)
	embers.Rate = 5
	embers.Parent = core

	-- Subtle dark crimson-charcoal shrine smoke
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "AltarShrineMist"
	smoke.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 16, 24)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 24)),
	})
	smoke.LightEmission = 0.12
	smoke.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.4),
		NumberSequenceKeypoint.new(0.6, 3.0),
		NumberSequenceKeypoint.new(1, 4.2),
	})
	smoke.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.72),
		NumberSequenceKeypoint.new(0.5, 0.82),
		NumberSequenceKeypoint.new(1, 1),
	})
	smoke.Lifetime = NumberRange.new(1.8, 3.2)
	smoke.Speed = NumberRange.new(0.6, 1.8)
	smoke.Acceleration = Vector3.new(0, 1.2, 0)
	smoke.SpreadAngle = Vector2.new(55, 55)
	smoke.RotSpeed = NumberRange.new(-25, 25)
	smoke.Rate = 3
	smoke.Parent = core

	-- Spatial crimson shrine ambient hum (routed into Ambience SoundGroup)
	local hum = Instance.new("Sound")
	hum.Name = "AltarAmbientHum"
	hum.SoundId = ALTAR_HUM_SOUND_ID
	hum.Looped = true
	hum.Volume = 0.18 * ALTAR_HUM_GAIN
	hum.PlaybackSpeed = 0.94 + (idx % 4) * 0.03
	hum.RollOffMode = Enum.RollOffMode.InverseTapered
	hum.RollOffMinDistance = 6
	hum.RollOffMaxDistance = 58
	hum.SoundGroup = getAmbienceBus()
	hum.Parent = core
	hum:Play()

	table.insert(altars, {
		Model = child,
		Core = core,
		BaseCFrame = core.CFrame,
		Phase = idx * 0.7,
		Light = core:FindFirstChildOfClass("PointLight"),
		Embers = embers,
		Smoke = smoke,
		Hum = hum,
		WasCompleted = child:GetAttribute("Completed") == true,
		ProgressGui = bb,
		ProgressFill = fill,
		ProgressText = lbl,
		StatusGui = statusGui,
		StatusIcon = statusIcon,
		StatusText = statusText,
		KillerAura = nil,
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
		local ambBus = getAmbienceBus()

		-- 1. Levitating & accelerating Shrine crystals + crimson embers + spatial hum + world progress bar
		for _, a in altars do
			if a.Core.Parent ~= nil then
				local prog = a.Model:GetAttribute("Progress")
				local pct = if type(prog) == "number" then math.clamp(prog, 0, 100) else 0
				local frac = pct / 100
				local completed = a.Model:GetAttribute("Completed") == true
				local spinSpeed = if completed then 2.4 else (0.7 + frac * 3.0)
				local bob = math.sin(t * 2.2 + a.Phase) * 0.4
				a.Core.CFrame = a.BaseCFrame * CFrame.new(0, bob, 0) * CFrame.Angles(0, t * spinSpeed, 0)

				if a.Light ~= nil then
					a.Light.Brightness = if completed then 2.4 else (0.8 + frac * 1.4)
				end

				-- Embers & mist scale smoothly with charging progress
				a.Embers.Enabled = not lowVFX
				a.Smoke.Enabled = not lowVFX
				if not lowVFX then
					a.Embers.Rate = if completed then 16 else (4 + frac * 14)
					a.Smoke.Rate = if completed then 6 else (2.5 + frac * 6.5)
					if completed and not a.WasCompleted then
						a.Embers.Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 225, 110)),
							ColorSequenceKeypoint.new(0.5, Color3.fromRGB(235, 45, 55)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 10, 20)),
						})
						a.Embers:Emit(28)
					end
				end
				a.WasCompleted = completed

				-- Spatial shrine hum routed to Ambience bus
				if ambBus ~= nil and a.Hum.SoundGroup ~= ambBus then
					a.Hum.SoundGroup = ambBus
				end
				a.Hum.Volume = (if completed then 0.28 else (0.16 + frac * 0.24)) * ALTAR_HUM_GAIN
				a.Hum.PlaybackSpeed = if completed then 1.15 else (0.94 + frac * 0.22)

				-- Restored / not restored marker for everyone in the match.
				local inMatchNow = player:GetAttribute("InMatch") == true
				a.StatusGui.Enabled = inMatchNow
				if inMatchNow then
					local markColor = if completed then ALTAR_RESTORED_COLOR else ALTAR_OPEN_COLOR
					a.StatusIcon.Text = if completed then "✔" else "◆"
					a.StatusIcon.TextColor3 = markColor
					a.StatusText.Text = if completed then "RESTORED" else `{math.floor(pct)}%`
					a.StatusText.TextColor3 = markColor
					a.StatusIcon.TextTransparency = if completed then 0.25 else 0
				end

				-- The Killer sees every altar's aura through walls (restored ones fade).
				local isKillerNow = inMatchNow and player:GetAttribute("MatchRole") == "Killer"
				if isKillerNow then
					local aura = a.KillerAura
					if aura == nil or aura.Parent == nil then
						aura = UI.apply(Instance.new("Highlight"), {
							Name = "KillerAltarAura",
							Adornee = a.Model,
							DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
							Parent = a.Core,
						}) :: Highlight
						a.KillerAura = aura
					end
					local auraHighlight = aura :: Highlight
					local pulse = 0.5 + 0.5 * math.sin(t * 2.4 + a.Phase)
					auraHighlight.FillColor = if completed then ALTAR_RESTORED_COLOR else ALTAR_OPEN_COLOR
					auraHighlight.OutlineColor = auraHighlight.FillColor
					auraHighlight.FillTransparency = if completed then 0.9 else 0.62 + pulse * 0.16
					auraHighlight.OutlineTransparency = if completed then 0.7 else 0.1
				elseif a.KillerAura ~= nil then
					a.KillerAura:Destroy()
					a.KillerAura = nil
				end

				local showWorldBar = inMatchNow and pct > 0 and not completed
				a.ProgressGui.Enabled = showWorldBar
				if showWorldBar then
					a.ProgressFill.Size = UDim2.fromScale(frac, 1)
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

		-- 4. Spin & bob 3D collectible rings in Workspace.MatchRings smoothly on client
		local ringsFolder = workspace:FindFirstChild("MatchRings")
		if ringsFolder ~= nil then
			for _, child in ringsFolder:GetChildren() do
				if child:IsA("BasePart") then
					local baseY = child:GetAttribute("BaseY")
					local phase = child:GetAttribute("Phase")
					local py = if type(baseY) == "number" then baseY else child.Position.Y
					local ph = if type(phase) == "number" then phase else 0
					local pos = child.Position
					local bob = math.sin(t * 3.0 + ph) * 0.35
					child.CFrame = CFrame.new(pos.X, py + bob, pos.Z) * CFrame.Angles(0, t * 3.2 + ph, 0)
				end
			end
		end
	end)
end

return WorldAnimator
