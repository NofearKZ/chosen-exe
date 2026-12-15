--!strict
--[[
	WorldAnimator (client)
	Brings the Mist Cliff Arena and 3D Lobby Hub alive purely on the client:
	  - Levitates & spins all 7 Crimson Shrine/Altar crystals; spin rate, light glow,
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
local Locale = require(ReplicatedStorage.Shared.Util.Locale)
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
	InnerGlow: BasePart?,
	RuneParts: { BasePart },
	RuneLight: PointLight?,
	EmeraldColor: Color3,
	BaseCFrame: CFrame,
	Phase: number,
	Light: PointLight?,
	Embers: ParticleEmitter,
	Smoke: ParticleEmitter,
	Hum: Sound,
	WasCompleted: boolean,
	WasClaimed: boolean,
	ProgressGui: BillboardGui,
	ProgressFill: Frame,
	ProgressText: TextLabel,
	StatusGui: BillboardGui, -- restored / not restored marker, seen through walls
	StatusIcon: TextLabel,
	StatusText: TextLabel,
	CompletedBeamInner: Part, -- permanent sky beam once this altar is restored (matches EmeraldColor!)
	CompletedBeamOuter: Part,
	KillerAura: Highlight?, -- the Killer sees every altar's aura
}

local ALTAR_OPEN_COLOR = Color3.fromRGB(235, 45, 60)
local ALTAR_DRAINED_GRAY = Color3.fromRGB(168, 174, 188)
local ALTAR_DRAINED_LIGHT = Color3.fromRGB(190, 200, 220)
local ALTAR_RUNE_OFF = Color3.fromRGB(110, 116, 128)
local ALTAR_CLAIMED_RESIDUE = Color3.fromRGB(130, 110, 62)

local DEFAULT_EMERALD_COLORS: { [string]: Color3 } = {
	Altar01 = Color3.fromRGB(255, 42, 58),
	Altar02 = Color3.fromRGB(48, 130, 255),
	Altar03 = Color3.fromRGB(255, 225, 45),
	Altar04 = Color3.fromRGB(45, 235, 110),
	Altar05 = Color3.fromRGB(55, 240, 255),
	Altar06 = Color3.fromRGB(185, 65, 255),
	Altar07 = Color3.fromRGB(245, 250, 255),
}

type FloatPart = {
	Part: BasePart,
	BaseCFrame: CFrame,
	Speed: number,
	Amp: number,
	Phase: number,
}

type PortalSegment = {
	Part: BasePart,
	IntactCF: CFrame,
	BrokenCF: CFrame,
	IntactColor: Color3,
	IntactMaterial: Enum.Material,
	PhaseOffset: number,
}

type PortalRay = {
	Beam: Beam,
	EndAtt: Attachment,
	BaseDir: Vector3,
	Length: number,
	Phase: number,
}

type PortalVFX = {
	Model: Instance,
	Core: BasePart,
	CoreLight: PointLight,
	Emitter: ParticleEmitter,
	BrokenSparks: ParticleEmitter,
	Beacon: Part,
	Segments: { PortalSegment },
	Rays: { PortalRay },
	RestoreAlpha: number,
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

	-- Collect Angel Island altar rune parts & inner luminous emerald heart
	local emColorAttr = child:GetAttribute("EmeraldColor")
	local emeraldColor: Color3 = if typeof(emColorAttr) == "Color3"
		then emColorAttr
		else (DEFAULT_EMERALD_COLORS[child.Name] or Color3.fromRGB(45, 235, 110))
	local innerGlowInst = child:FindFirstChild("EmeraldInnerGlow")
	local innerGlow: BasePart? = if innerGlowInst ~= nil and innerGlowInst:IsA("BasePart") then innerGlowInst else nil
	local runeParts: { BasePart } = {}
	local runeLight: PointLight? = nil
	for _, d in child:GetDescendants() do
		if d:IsA("BasePart") then
			local n = d.Name
			if n == "RuneRing" or n == "RuneBand" or n == "CradleInnerPlate" or string.sub(n, 1, 12) == "BollardRune_" then
				table.insert(runeParts, d)
				if n == "RuneRing" then
					runeLight = d:FindFirstChildOfClass("PointLight")
				end
			end
		end
	end

	-- Rising glowing emerald embers (tinted dynamically to this altar's Chaos Emerald color!)
	local embers = Instance.new("ParticleEmitter")
	embers.Name = "AltarEmeraldEmbers"
	embers.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, emeraldColor:Lerp(Color3.new(1, 1, 1), 0.45)),
		ColorSequenceKeypoint.new(0.5, emeraldColor),
		ColorSequenceKeypoint.new(1, emeraldColor:Lerp(Color3.new(0, 0, 0), 0.45)),
	})
	embers.LightEmission = 0.9
	embers.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.16),
		NumberSequenceKeypoint.new(0.5, 0.28),
		NumberSequenceKeypoint.new(1, 0),
	})
	embers.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.12),
		NumberSequenceKeypoint.new(0.75, 0.42),
		NumberSequenceKeypoint.new(1, 1),
	})
	embers.Lifetime = NumberRange.new(1.2, 2.4)
	embers.Speed = NumberRange.new(1.5, 4.4)
	embers.Acceleration = Vector3.new(0, 3.0, 0)
	embers.SpreadAngle = Vector2.new(35, 35)
	embers.Rate = 0
	embers.Parent = core

	-- Subtle cool shrine mist (starts drained ash-gray, tints with EmeraldColor once charged!)
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "AltarShrineMist"
	smoke.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(115, 120, 132)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(28, 30, 38)),
	})
	smoke.LightEmission = 0.14
	smoke.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.3),
		NumberSequenceKeypoint.new(0.6, 2.8),
		NumberSequenceKeypoint.new(1, 4.0),
	})
	smoke.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.74),
		NumberSequenceKeypoint.new(0.5, 0.84),
		NumberSequenceKeypoint.new(1, 1),
	})
	smoke.Lifetime = NumberRange.new(1.8, 3.2)
	smoke.Speed = NumberRange.new(0.5, 1.6)
	smoke.Acceleration = Vector3.new(0, 1.1, 0)
	smoke.SpreadAngle = Vector2.new(55, 55)
	smoke.RotSpeed = NumberRange.new(-25, 25)
	smoke.Rate = 2
	smoke.Parent = core

	-- Spatial shrine ambient hum (routed into Ambience SoundGroup)
	local hum = Instance.new("Sound")
	hum.Name = "AltarAmbientHum"
	hum.SoundId = ALTAR_HUM_SOUND_ID
	hum.Looped = true
	hum.Volume = 0.14 * ALTAR_HUM_GAIN
	hum.PlaybackSpeed = 0.94 + (idx % 4) * 0.03
	hum.RollOffMode = Enum.RollOffMode.InverseTapered
	hum.RollOffMinDistance = 6
	hum.RollOffMaxDistance = 58
	hum.SoundGroup = getAmbienceBus()
	hum.Parent = core
	hum:Play()

	-- Permanent sky light beam shown once this altar is restored — starts right above the floating Chaos Emerald
	-- so the jewel itself stays crisp & unobstructed while projecting a vivid colored pillar into the sky!
	local beamInner = Instance.new("Part")
	beamInner.Name = "AltarCompletedBeamInner"
	beamInner.Shape = Enum.PartType.Cylinder
	beamInner.Anchored = true
	beamInner.CanCollide = false
	beamInner.CanQuery = false
	beamInner.CanTouch = false
	beamInner.CastShadow = false
	beamInner.Material = Enum.Material.Neon
	beamInner.Color = emeraldColor:Lerp(Color3.new(1, 1, 1), 0.45)
	beamInner.Transparency = 1
	beamInner.Size = Vector3.new(240, 1.35, 1.35)
	beamInner.CFrame = CFrame.new(core.Position + Vector3.new(0, 122.3, 0)) * CFrame.Angles(0, 0, math.rad(90))
	beamInner.Parent = workspace.CurrentCamera

	local beamOuter = Instance.new("Part")
	beamOuter.Name = "AltarCompletedBeamOuter"
	beamOuter.Shape = Enum.PartType.Cylinder
	beamOuter.Anchored = true
	beamOuter.CanCollide = false
	beamOuter.CanQuery = false
	beamOuter.CanTouch = false
	beamOuter.CastShadow = false
	beamOuter.Material = Enum.Material.Neon
	beamOuter.Color = emeraldColor
	beamOuter.Transparency = 1
	beamOuter.Size = Vector3.new(240, 4.2, 4.2)
	beamOuter.CFrame = CFrame.new(core.Position + Vector3.new(0, 122.3, 0)) * CFrame.Angles(0, 0, math.rad(90))
	beamOuter.Parent = workspace.CurrentCamera

	table.insert(altars, {
		Model = child,
		Core = core,
		InnerGlow = innerGlow,
		RuneParts = runeParts,
		RuneLight = runeLight,
		EmeraldColor = emeraldColor,
		BaseCFrame = core.CFrame,
		Phase = idx * 0.7,
		Light = core:FindFirstChildOfClass("PointLight"),
		Embers = embers,
		Smoke = smoke,
		Hum = hum,
		WasCompleted = child:GetAttribute("Completed") == true,
		WasClaimed = workspace:GetAttribute("EmeraldsClaimed") == true,
		ProgressGui = bb,
		ProgressFill = fill,
		ProgressText = lbl,
		StatusGui = statusGui,
		StatusIcon = statusIcon,
		StatusText = statusText,
		CompletedBeamInner = beamInner,
		CompletedBeamOuter = beamOuter,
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

	-- Bright white radiant particles when restored in Finale!
	local pe = Instance.new("ParticleEmitter")
	pe.Name = "PortalVortex"
	pe.LightEmission = 1
	pe.Rate = 32
	pe.Lifetime = NumberRange.new(0.7, 1.4)
	pe.Speed = NumberRange.new(4, 12)
	pe.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.1),
		NumberSequenceKeypoint.new(0.5, 0.75),
		NumberSequenceKeypoint.new(1, 0),
	})
	pe.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(0.7, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	pe.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(220, 240, 255))
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Enabled = false
	pe.Parent = core

	-- Faint sputtering sparks while broken during the match
	local brokenSparks = Instance.new("ParticleEmitter")
	brokenSparks.Name = "PortalBrokenSparks"
	brokenSparks.LightEmission = 1
	brokenSparks.Rate = 3.5
	brokenSparks.Lifetime = NumberRange.new(0.35, 0.85)
	brokenSparks.Speed = NumberRange.new(3, 8)
	brokenSparks.Acceleration = Vector3.new(0, -18, 0)
	brokenSparks.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(1, 0),
	})
	brokenSparks.Color = ColorSequence.new(Color3.fromRGB(255, 200, 90), Color3.fromRGB(255, 95, 30))
	brokenSparks.SpreadAngle = Vector2.new(180, 180)
	brokenSparks.Enabled = true
	brokenSparks.Parent = core

	local coreLight = core:FindFirstChild("PortalWhiteLight")
	if coreLight == nil or not coreLight:IsA("PointLight") then
		local pl = Instance.new("PointLight")
		pl.Name = "PortalWhiteLight"
		pl.Color = Color3.fromRGB(255, 255, 255)
		pl.Brightness = 0
		pl.Range = 64
		pl.Shadows = false
		pl.Parent = core
		coreLight = pl
	end

	local beacon = Instance.new("Part")
	beacon.Name = "PortalBeaconBeam"
	beacon.Shape = Enum.PartType.Cylinder
	beacon.Anchored = true
	beacon.CanCollide = false
	beacon.CanQuery = false
	beacon.CanTouch = false
	beacon.CastShadow = false
	beacon.Material = Enum.Material.Neon
	beacon.Color = Color3.fromRGB(255, 255, 255)
	beacon.Transparency = 1
	beacon.Size = Vector3.new(200, 3.2, 3.2)
	beacon.CFrame = CFrame.new(core.Position + Vector3.new(0, 100, 0)) * CFrame.Angles(0, 0, math.rad(90))
	beacon.Parent = workspace.CurrentCamera

	-- Build 12 radiant volumetric white light rays bursting outward from the portal's bright white core!
	local rays: { PortalRay } = {}
	local centerAtt = Instance.new("Attachment")
	centerAtt.Name = "PortalRayOrigin"
	centerAtt.Position = Vector3.zero
	centerAtt.Parent = core

	local rayCount = 12
	for r = 1, rayCount do
		local ang = ((r - 1) / rayCount) * math.pi * 2
		-- Alternate forward/backward cone tilt so light rays shine dramatically out BOTH faces of the ring!
		local faceSign = if r % 2 == 0 then 1 else -1
		local dir = Vector3.new(faceSign * 0.68, math.sin(ang) * 0.85, math.cos(ang) * 0.85).Unit
		local len = 26 + (r % 3) * 8

		local endAtt = Instance.new("Attachment")
		endAtt.Name = "PortalRayEnd_" .. tostring(r)
		endAtt.Position = dir * len
		endAtt.Parent = core

		local beam = Instance.new("Beam")
		beam.Name = "PortalLightRay_" .. tostring(r)
		beam.Attachment0 = centerAtt
		beam.Attachment1 = endAtt
		beam.FaceCamera = true
		beam.Segments = 1
		beam.Width0 = 3.2
		beam.Width1 = 10.5
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(235, 246, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 232, 255)),
		})
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		beam.Enabled = false
		beam.Parent = core

		table.insert(rays, {
			Beam = beam,
			EndAtt = endAtt,
			BaseDir = dir,
			Length = len,
			Phase = r * 0.65,
		})
	end

	-- Collect all 16 RingSeg_* pieces & precompute dramatic broken/shattered debris poses!
	local segments: { PortalSegment } = {}
	local rng = Random.new(math.floor(math.abs(core.Position.X * 13 + core.Position.Z * 7)))
	local coreCF = core.CFrame
	local groundLocalY = -6.2 -- right on/around the plinth ground level

	for _, desc in child:GetChildren() do
		if desc:IsA("BasePart") and string.sub(desc.Name, 1, 8) == "RingSeg_" then
			local intactCF = desc.CFrame
			local rel = coreCF:ToObjectSpace(intactCF)
			local segIdx = tonumber(string.sub(desc.Name, 9)) or 1

			local brokenCF: CFrame
			if rel.Position.Y < -5.2 then
				-- Lowest segments remain cracked & slightly misaligned on the plinth base
				brokenCF = intactCF
					* CFrame.new(rng:NextNumber(-0.35, 0.35), -0.25, rng:NextNumber(-0.4, 0.4))
					* CFrame.Angles(math.rad(rng:NextNumber(-16, 16)), math.rad(rng:NextNumber(-14, 14)), math.rad(rng:NextNumber(-18, 18)))
			else
				-- Upper & side segments shattered and fell around the broken plinth!
				local scatterAng = (segIdx / 16) * math.pi * 2 + rng:NextNumber(-0.35, 0.35)
				local scatterR = rng:NextNumber(4.5, 10.5)
				local bx = math.sin(scatterAng) * scatterR * 0.78
				local bz = math.cos(scatterAng) * scatterR
				local by = groundLocalY + rng:NextNumber(-0.15, 0.45)
				brokenCF = coreCF
					* CFrame.new(bx, by, bz)
					* CFrame.Angles(math.rad(rng:NextNumber(65, 115)), rng:NextNumber(0, math.pi * 2), math.rad(rng:NextNumber(-28, 28)))
			end

			table.insert(segments, {
				Part = desc,
				IntactCF = intactCF,
				BrokenCF = brokenCF,
				IntactColor = desc.Color,
				IntactMaterial = desc.Material,
				PhaseOffset = rng:NextNumber(0, 0.32),
			})
		end
	end

	table.insert(portals, {
		Model = child,
		Core = core,
		CoreLight = coreLight :: PointLight,
		Emitter = pe,
		BrokenSparks = brokenSparks,
		Beacon = beacon,
		Segments = segments,
		Rays = rays,
		RestoreAlpha = 0,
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

		-- 1. Angel Island Chaos Emerald Altars:
		--    Drained stone-gray (0%) -> rising & filling with Chaos Emerald color (1-99%) ->
		--    vivid glowing Chaos Emerald + matching colored sky beam (100%) ->
		--    empty pedestal once all 7 Emeralds fly to the Chosen One during Super Transform!
		local emeraldsClaimed = workspace:GetAttribute("EmeraldsClaimed") == true
		for _, a in altars do
			if a.Core.Parent ~= nil then
				local prog = a.Model:GetAttribute("Progress")
				local pct = if type(prog) == "number" then math.clamp(prog, 0, 100) else 0
				local frac = pct / 100
				local completed = a.Model:GetAttribute("Completed") == true
				local blockedAttr = a.Model:GetAttribute("BlockedUntil")
				local isBlocked = type(blockedAttr) == "number" and blockedAttr > workspace:GetServerTimeNow()
				local emCol = a.EmeraldColor

				if emeraldsClaimed then
					if not a.WasClaimed then
						-- Launch burst right as this Chaos Emerald blasts off its stand!
						a.Embers.Enabled = not lowVFX
						if not lowVFX then
							a.Embers:Emit(32)
						end
					end
					a.Core.Transparency = 1
					if a.InnerGlow ~= nil then
						a.InnerGlow.Transparency = 1
					end
					if a.Light ~= nil then
						a.Light.Color = ALTAR_CLAIMED_RESIDUE
						a.Light.Brightness = 0.28 + 0.08 * math.sin(t * 2.0 + a.Phase)
					end
					if a.RuneLight ~= nil then
						a.RuneLight.Color = ALTAR_CLAIMED_RESIDUE
						a.RuneLight.Brightness = 0.22
					end
					for _, rp in a.RuneParts do
						rp.Material = Enum.Material.SmoothPlastic
						rp.Color = ALTAR_CLAIMED_RESIDUE
					end
					a.CompletedBeamInner.Transparency = 1
					a.CompletedBeamOuter.Transparency = 1
					a.Embers.Rate = if lowVFX then 0 else 1.5
					a.Smoke.Rate = if lowVFX then 0 else 1.2
					a.Hum.Volume = 0.04 * ALTAR_HUM_GAIN
				else
					local liftOffset = if completed then 0.90 else (frac * 0.85)
					local bobAmp = if completed then 0.36 else (0.06 + frac * 0.26)
					local spinSpeed = if completed then 2.15 else (0.28 + frac * 3.1)
					local bob = math.sin(t * 2.3 + a.Phase) * bobAmp
					local targetCF = a.BaseCFrame * CFrame.new(0, liftOffset + bob, 0) * CFrame.Angles(0, t * spinSpeed, 0)
					a.Core.CFrame = targetCF
					if a.InnerGlow ~= nil then
						a.InnerGlow.CFrame = targetCF
					end

					if completed then
						a.Core.Material = Enum.Material.Glass
						a.Core.Transparency = 0.08
						a.Core.Reflectance = 0.30
						a.Core.Color = emCol
						if a.InnerGlow ~= nil then
							a.InnerGlow.Color = emCol:Lerp(Color3.new(1, 1, 1), 0.28)
							a.InnerGlow.Transparency = 0.16 + math.sin(t * 4.4 + a.Phase) * 0.06
						end
						if a.Light ~= nil then
							a.Light.Color = emCol
							a.Light.Brightness = 2.6 + math.sin(t * 3.6 + a.Phase) * 0.25
						end
						if a.RuneLight ~= nil then
							a.RuneLight.Color = emCol
							a.RuneLight.Brightness = 1.35
						end
						for _, rp in a.RuneParts do
							rp.Material = Enum.Material.Neon
							rp.Color = emCol
						end
					else
						local colorFrac = if frac > 0 then math.pow(frac, 0.78) else 0
						local liveCol = ALTAR_DRAINED_GRAY:Lerp(emCol, colorFrac)
						if isBlocked then
							local blink = 0.5 + 0.5 * math.sin(t * 18)
							liveCol = liveCol:Lerp(Color3.fromRGB(235, 38, 48), 0.45 * blink)
						end
						a.Core.Material = if frac >= 0.35 then Enum.Material.Glass else Enum.Material.SmoothPlastic
						a.Core.Transparency = if frac >= 0.35 then 0.08 else 0
						a.Core.Reflectance = 0.14 + frac * 0.16
						a.Core.Color = liveCol
						if a.InnerGlow ~= nil then
							a.InnerGlow.Color = liveCol:Lerp(Color3.new(1, 1, 1), 0.22 * frac)
							a.InnerGlow.Transparency = 0.88 - frac * 0.64
						end
						if a.Light ~= nil then
							a.Light.Color = ALTAR_DRAINED_LIGHT:Lerp(emCol, colorFrac)
							a.Light.Brightness = 0.72 + frac * 1.65
						end
						if a.RuneLight ~= nil then
							a.RuneLight.Color = ALTAR_DRAINED_LIGHT:Lerp(emCol, colorFrac)
							a.RuneLight.Brightness = 0.35 + frac * 0.95
						end
						local runeMat = if frac > 0.10 or isBlocked then Enum.Material.Neon else Enum.Material.SmoothPlastic
						local runeCol = if isBlocked
							then Color3.fromRGB(220, 42, 52)
							else ALTAR_RUNE_OFF:Lerp(emCol, colorFrac)
						for _, rp in a.RuneParts do
							rp.Material = runeMat
							rp.Color = runeCol
						end
					end

					-- Embers & mist tint smoothly with Chaos Emerald color
					a.Embers.Enabled = not lowVFX
					a.Smoke.Enabled = not lowVFX
					if not lowVFX then
						a.Embers.Rate = if completed then 16 elseif frac > 0.02 then (3 + frac * 14) else 0
						a.Smoke.Rate = if completed then 5.5 else (1.8 + frac * 5.0)
						if completed and not a.WasCompleted then
							a.Embers.Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, emCol:Lerp(Color3.new(1, 1, 1), 0.5)),
								ColorSequenceKeypoint.new(0.5, emCol),
								ColorSequenceKeypoint.new(1, emCol:Lerp(Color3.new(0, 0, 0), 0.4)),
							})
							a.Smoke.Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, emCol:Lerp(Color3.fromRGB(30, 32, 42), 0.55)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 24, 32)),
							})
							a.Embers:Emit(32)
						end
					end

					-- Spatial shrine hum routed to Ambience bus
					if ambBus ~= nil and a.Hum.SoundGroup ~= ambBus then
						a.Hum.SoundGroup = ambBus
					end
					a.Hum.Volume = (if completed then 0.28 else (0.12 + frac * 0.24)) * ALTAR_HUM_GAIN
					a.Hum.PlaybackSpeed = if completed then 1.15 else (0.92 + frac * 0.22)

					-- Permanent colored sky beam matching THIS Chaos Emerald once restored!
					if completed then
						local beamPulse = math.sin(t * 3.2 + a.Phase) * 0.06
						a.CompletedBeamInner.Transparency = 0.22 + beamPulse
						a.CompletedBeamOuter.Transparency = 0.68 + beamPulse * 0.8
					else
						a.CompletedBeamInner.Transparency = 1
						a.CompletedBeamOuter.Transparency = 1
					end
				end

				a.WasCompleted = completed
				a.WasClaimed = emeraldsClaimed

				-- Altar markers: Killer sees all altars; Survivors ONLY see already-restored altars (hidden once claimed!)
				local inMatchNow = player:GetAttribute("InMatch") == true
				local isKillerNow = inMatchNow and player:GetAttribute("MatchRole") == "Killer"
				local showStatus = inMatchNow and not emeraldsClaimed and (isKillerNow or completed)
				a.StatusGui.Enabled = showStatus
				if showStatus then
					local markColor = if completed then emCol else ALTAR_OPEN_COLOR
					a.StatusIcon.Text = if completed then "✔" else "◆"
					a.StatusIcon.TextColor3 = markColor
					a.StatusText.Text = if completed then Locale.T("HUD.Restored") else `{math.floor(pct)}%`
					a.StatusText.TextColor3 = markColor
					a.StatusIcon.TextTransparency = if completed then 0.12 else 0
				end

				-- The Killer sees every altar's aura through walls (restored ones tint to EmeraldColor & fade).
				if isKillerNow and not emeraldsClaimed then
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
					auraHighlight.FillColor = if completed then emCol else ALTAR_OPEN_COLOR
					auraHighlight.OutlineColor = auraHighlight.FillColor
					auraHighlight.FillTransparency = if completed then 0.9 else 0.62 + pulse * 0.16
					auraHighlight.OutlineTransparency = if completed then 0.7 else 0.1
				elseif a.KillerAura ~= nil then
					a.KillerAura:Destroy()
					a.KillerAura = nil
				end

				local showWorldBar = inMatchNow and not emeraldsClaimed and pct > 0 and not completed
				a.ProgressGui.Enabled = showWorldBar
				if showWorldBar then
					a.ProgressFill.Size = UDim2.fromScale(frac, 1)
					a.ProgressFill.BackgroundColor3 = ALTAR_DRAINED_GRAY:Lerp(emCol, math.max(0.25, frac))
					a.ProgressText.Text = `{math.floor(pct)}%`
				end
			end
		end

		-- 2. Giant Escape Ring Portals:
		--    Broken/shattered during the match -> reassemble into a gleaming golden ring with
		--    blinding pure-white core & radiating volumetric white light rays once all altars are restored!
		local restoredCountAttr = workspace:GetAttribute("RestoredAltars")
		local allAltarsRestored = type(restoredCountAttr) == "number" and restoredCountAttr >= GameConfigs.Match.EmeraldsRequired

		for _, p in portals do
			if p.Core.Parent == nil then
				continue
			end
			local state = p.Model:GetAttribute("PortalState")
			local isOpen = state == "Open" or (state == nil and allAltarsRestored)
			local isLocked = state == "Locked"
			local isRestored = isOpen or isLocked

			-- Smooth cinematic reassembly (0 = shattered debris on ground, 1 = pristine giant ring!)
			local targetAlpha = if isRestored then 1 else 0
			local stepRate = if targetAlpha > p.RestoreAlpha then 0.85 else 2.4
			p.RestoreAlpha = math.clamp(p.RestoreAlpha + (targetAlpha - p.RestoreAlpha) * math.min(1, dt * stepRate * 3.5), 0, 1)
			if math.abs(targetAlpha - p.RestoreAlpha) < 0.005 then
				p.RestoreAlpha = targetAlpha
			end

			local alpha = p.RestoreAlpha
			for _, seg in p.Segments do
				if seg.Part.Parent ~= nil then
					local segT = math.clamp((alpha - seg.PhaseOffset * 0.45) / (1 - seg.PhaseOffset * 0.45), 0, 1)
					local eased = 1 - (1 - segT) * (1 - segT) * (1 - segT)
					seg.Part.CFrame = seg.BrokenCF:Lerp(seg.IntactCF, eased)
					if eased > 0.72 then
						seg.Part.Material = Enum.Material.Neon
						seg.Part.Color = if isLocked then Color3.fromRGB(235, 48, 62) else Color3.fromRGB(255, 214, 56)
					else
						seg.Part.Material = Enum.Material.Metal
						seg.Part.Color = Color3.fromRGB(108, 86, 40)
					end
				end
			end

			p.BrokenSparks.Enabled = (not isRestored) and (not lowVFX)

			if isOpen and alpha > 0.55 then
				local glow = math.clamp((alpha - 0.55) / 0.45, 0, 1)
				local pulse = 0.5 + 0.5 * math.sin(t * 4.5)
				-- Blinding bright pure-white core inside the restored Escape Ring!
				p.Core.Material = Enum.Material.Neon
				p.Core.Color = Color3.fromRGB(255, 255, 255)
				p.Core.Transparency = 1 - glow * (0.94 + pulse * 0.04)
				p.CoreLight.Color = Color3.fromRGB(255, 255, 255)
				p.CoreLight.Brightness = glow * (5.6 + pulse * 1.4)
				p.Emitter.Enabled = not lowVFX
				p.Emitter.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(220, 240, 255))
				p.Beacon.Color = Color3.fromRGB(255, 255, 255)
				p.Beacon.Transparency = 1 - glow * (0.36 + pulse * 0.08)

				-- Radiating volumetric white light rays bursting outward from the portal center!
				for _, ray in p.Rays do
					ray.Beam.Enabled = true
					ray.Beam.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(0.45, Color3.fromRGB(235, 246, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 232, 255)),
					})
					local rPulse = 0.62 + 0.38 * math.sin(t * 2.6 + ray.Phase)
					local spin = t * 0.35
					local rotDir = (CFrame.Angles(spin, 0, 0)):VectorToWorldSpace(ray.BaseDir)
					ray.EndAtt.Position = rotDir * (ray.Length * (0.88 + 0.22 * rPulse))
					local peakAlpha = glow * (0.46 + 0.20 * rPulse)
					ray.Beam.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1 - peakAlpha),
						NumberSequenceKeypoint.new(0.35, 1 - peakAlpha * 0.72),
						NumberSequenceKeypoint.new(1, 1),
					})
				end
			elseif isLocked and alpha > 0.55 then
				local glow = math.clamp((alpha - 0.55) / 0.45, 0, 1)
				p.Core.Material = Enum.Material.Neon
				p.Core.Color = Color3.fromRGB(220, 32, 48)
				p.Core.Transparency = 1 - glow * 0.72
				p.CoreLight.Color = Color3.fromRGB(235, 38, 52)
				p.CoreLight.Brightness = glow * 3.0
				p.Emitter.Enabled = not lowVFX
				p.Emitter.Color = ColorSequence.new(Color3.fromRGB(235, 38, 52), Color3.fromRGB(50, 10, 18))
				p.Beacon.Color = Color3.fromRGB(230, 35, 50)
				p.Beacon.Transparency = 1 - glow * 0.22
				for _, ray in p.Rays do
					ray.Beam.Enabled = false
				end
			else
				p.Core.Transparency = 1
				p.CoreLight.Brightness = 0
				p.Emitter.Enabled = false
				p.Beacon.Transparency = 1
				for _, ray in p.Rays do
					ray.Beam.Enabled = false
				end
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

		-- 4. Spin, bob & blink 3D collectible rings in Workspace.MatchRings (respects server bounce physics!)
		local ringsFolder = workspace:FindFirstChild("MatchRings")
		if ringsFolder ~= nil then
			local srvNow = workspace:GetServerTimeNow()
			for _, child in ringsFolder:GetChildren() do
				if child:IsA("BasePart") then
					local phase = child:GetAttribute("Phase")
					local ph = if type(phase) == "number" then phase else 0
					local isBouncing = child:GetAttribute("Bouncing") == true
					local isScattered = child:GetAttribute("Scattered") == true
					local pos = child.Position
					if isBouncing then
						-- Preserve live server physics bounce Position; spin briskly in mid-air!
						child.CFrame = CFrame.new(pos) * CFrame.Angles(0, t * 9.5 + ph, 0)
					else
						local baseY = child:GetAttribute("BaseY")
						local py = if type(baseY) == "number" then baseY else pos.Y
						local bob = math.sin(t * 3.0 + ph) * 0.35
						child.CFrame = CFrame.new(pos.X, py + bob, pos.Z) * CFrame.Angles(0, t * 3.2 + ph, 0)
					end
					-- Classic Sonic rapid blink in the final 2.5 seconds before a scattered ring vanishes!
					if isScattered then
						local exp = child:GetAttribute("ExpiresAtServer")
						if type(exp) == "number" then
							local rem = exp - srvNow
							if rem > 0 and rem < 2.5 then
								child.Transparency = if (math.floor(t * 18) % 2 == 0) then 0.78 else 0
							else
								child.Transparency = 0
							end
						end
					end
				end
			end
		end
	end)
end

return WorldAnimator
