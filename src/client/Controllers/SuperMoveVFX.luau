--!strict
--[[
	SuperMoveVFX (client)
	Visuals for the Super signature moves and Overdrive's copies of the Killer kit
	(server: ShowdownCombat "Signature moves" section):
	  SuperStrike        one strike of a Sonic Barrage / Homing Chain / Pursuit copy
	  SuperOverload      Project 50 charge + damage field
	  SuperOverloadTick  the field hurting the Killer
	  SuperHold          Telekinetic Hold telegraph / hold
	  SuperStealth       stealth copy start
	  SuperSpinRush      spin / lunge copy
	  SuperShockwave     Void Shockwave copy
	  SuperSnare         snare copy (Place / Trigger / Remove)
	Also hides the Super while a strike series runs (SuperHiddenUntil: only the trails
	show) and from the Killer during a stealth copy (SuperStealthUntil).
	Honors the LowVFX setting.
]]

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local SettingsController = require(script.Parent.SettingsController)
local Sfx = require(script.Parent.Parent.Util.Sfx)

local SuperMoveVFX = {}

local player = Players.LocalPlayer
local started = false
local folder: Folder? = nil
local snareParts: { [number]: BasePart } = {}

-- Per character: hidden state and what was changed to hide it (restored on show).
type HiddenState = {
	Alpha: number,
	Saved: { [Instance]: any },
}
local hiddenChars: { [Model]: HiddenState } = {}

local function lowVFX(): boolean
	return SettingsController.GetBool("LowVFX", false)
end

local function getFolder(): Folder
	local f = folder
	if f ~= nil and f.Parent ~= nil then
		return f
	end
	local created = Instance.new("Folder")
	created.Name = "ClientSuperMoveVFX"
	created.Parent = workspace
	folder = created
	return created
end

local function colorOf(data: { [string]: any }?, fallback: Color3): Color3
	if data ~= nil and typeof(data.Color) == "Color3" then
		return data.Color
	end
	return fallback
end

local function numberOf(data: { [string]: any }?, key: string, fallback: number): number
	if data ~= nil and type(data[key]) == "number" then
		return data[key]
	end
	return fallback
end

local function rootOf(userId: unknown): BasePart?
	if type(userId) ~= "number" then
		return nil
	end
	local plr = Players:GetPlayerByUserId(userId)
	local char = if plr then plr.Character else nil
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	return if root ~= nil and root:IsA("BasePart") then root else nil
end

local function part(shape: Enum.PartType, size: Vector3, cf: CFrame, color: Color3, transparency: number, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Shape = shape
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.Neon
	p.Transparency = transparency
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Parent = getFolder()
	return p
end

local function fade(inst: Instance, seconds: number, props: { [string]: any }, style: Enum.EasingStyle?)
	local tween = TweenService:Create(inst, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	tween:Play()
	Debris:AddItem(inst, seconds + 0.2)
end

local function ring(center: Vector3, color: Color3, fromRadius: number, toRadius: number, seconds: number, thickness: number?)
	local t = thickness or 0.35
	local p = part(Enum.PartType.Cylinder, Vector3.new(t, fromRadius * 2, fromRadius * 2), CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90)), color, 0.2)
	fade(p, seconds, { Size = Vector3.new(t * 0.4, toRadius * 2, toRadius * 2), Transparency = 1 })
end

local function sphere(center: Vector3, color: Color3, fromDiam: number, toDiam: number, seconds: number, startTransparency: number?)
	local p = part(Enum.PartType.Ball, Vector3.one * fromDiam, CFrame.new(center), color, startTransparency or 0.35)
	fade(p, seconds, { Size = Vector3.one * toDiam, Transparency = 1 })
end

-- A glowing streak from `from` to `to` that fades out (the only thing seen of a hidden Super).
local function streak(from: Vector3, to: Vector3, color: Color3, width: number, seconds: number)
	local length = (to - from).Magnitude
	if length < 0.1 then
		return
	end
	local mid = (from + to) / 2
	local core = part(Enum.PartType.Block, Vector3.new(width, width, length), CFrame.lookAt(mid, to), Color3.new(1, 1, 1), 0.05)
	fade(core, seconds * 0.6, { Size = Vector3.new(0.05, 0.05, length), Transparency = 1 })
	local glow = part(Enum.PartType.Block, Vector3.new(width * 3, width * 3, length), CFrame.lookAt(mid, to), color, 0.45)
	fade(glow, seconds, { Size = Vector3.new(0.1, 0.1, length * 1.05), Transparency = 1 })
end

-- Curved trail of small orbs (Homing Chain's spin-ball arc).
local function arc(from: Vector3, to: Vector3, color: Color3, seconds: number)
	local steps = if lowVFX() then 5 else 10
	local lift = math.max(4, (to - from).Magnitude * 0.25)
	for i = 0, steps do
		local t = i / steps
		local pos = from:Lerp(to, t) + Vector3.new(0, math.sin(t * math.pi) * lift, 0)
		local ball = part(Enum.PartType.Ball, Vector3.one * (1.2 + t * 1.4), CFrame.new(pos), color, 0.25)
		task.delay(t * 0.12, function()
			if ball.Parent ~= nil then
				fade(ball, seconds, { Size = Vector3.one * 0.2, Transparency = 1 })
			end
		end)
	end
	-- the spin-ball itself at the impact point
	local ball = part(Enum.PartType.Ball, Vector3.one * 3.4, CFrame.new(to), color, 0.1, Enum.Material.ForceField)
	fade(ball, 0.35, { Size = Vector3.one * 5, Transparency = 1 })
end

local function onStrike(position: Vector3, data: { [string]: any }?)
	if data == nil or typeof(data.From) ~= "Vector3" or typeof(data.To) ~= "Vector3" then
		return
	end
	local from: Vector3 = data.From
	local to: Vector3 = data.To
	local color = colorOf(data, Color3.fromRGB(70, 200, 255))
	local visual = if type(data.Visual) == "string" then data.Visual else "Streak"
	if visual == "SpinBall" then
		arc(from, to, color, 0.45)
		Sfx.playAt("ABL_SpinJump", getFolder(), 0.9, 1.1)
	elseif visual == "Crimson" then
		streak(from, to, Color3.fromRGB(245, 22, 46), 1.1, 0.5)
		streak(from, to, color, 0.6, 0.4)
	else
		streak(from, to, color, 0.7, 0.42)
		if not lowVFX() then
			-- a second, offset afterimage line for the speed feel
			local side = (to - from).Unit:Cross(Vector3.yAxis) * 0.9
			streak(from + side, to + side, Color3.new(1, 1, 1), 0.25, 0.3)
		end
	end
	sphere(position + Vector3.new(0, 1.5, 0), color, 2, 9, 0.28, 0.2)
	if not lowVFX() then
		ring(position + Vector3.new(0, 1.5, 0), Color3.new(1, 1, 1), 1, 6, 0.22, 0.2)
	end
	-- 3D hit sound at the target
	local anchor = part(Enum.PartType.Ball, Vector3.one * 0.1, CFrame.new(position), color, 1)
	Debris:AddItem(anchor, 3)
	Sfx.playAt("ABL_CrimsonPursuitImpact", anchor, 0.55, 1.25 + numberOf(data, "Index", 1) * 0.05)
end

local function onOverload(position: Vector3, data: { [string]: any }?)
	local color = colorOf(data, Color3.fromRGB(255, 70, 70))
	local radius = math.clamp(numberOf(data, "Radius", 18), 4, 40)
	local charge = math.clamp(numberOf(data, "ChargeSeconds", 0.8), 0.1, 3)
	local field = math.clamp(numberOf(data, "FieldSeconds", 4), 0.5, 10)
	local root = if data ~= nil then rootOf(data.UserId) else nil
	-- charge: an orb that swells on the Super
	local orb = part(Enum.PartType.Ball, Vector3.one * 2, CFrame.new(position), color, 0.15)
	local chargeTween = TweenService:Create(orb, TweenInfo.new(charge, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = Vector3.one * 7,
		Transparency = 0.05,
	})
	chargeTween:Play()
	if root ~= nil then
		Sfx.playAt("ABL_Overclock", root, 1, 0.9)
	end
	task.delay(charge, function()
		local center = if root ~= nil and root.Parent ~= nil then root.Position else position
		orb:Destroy()
		-- release burst
		sphere(center, Color3.new(1, 1, 1), 4, radius * 2.2, 0.35, 0.05)
		sphere(center, color, 4, radius * 2, 0.55, 0.2)
		ring(center - Vector3.new(0, 2.4, 0), color, 2, radius, 0.5, 0.6)
		-- the field: a dome and a ground ring that follow the Super
		local dome = part(Enum.PartType.Ball, Vector3.one * radius * 2, CFrame.new(center), color, 0.86, Enum.Material.ForceField)
		local edge = part(Enum.PartType.Cylinder, Vector3.new(0.3, radius * 2, radius * 2), CFrame.new(center - Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, 0, math.rad(90)), color, 0.35)
		local endsAt = os.clock() + field
		local conn: RBXScriptConnection? = nil
		conn = RunService.RenderStepped:Connect(function()
			local now = os.clock()
			if now >= endsAt or dome.Parent == nil then
				if conn ~= nil then
					conn:Disconnect()
					conn = nil
				end
				fade(dome, 0.4, { Transparency = 1 })
				fade(edge, 0.4, { Transparency = 1 })
				return
			end
			local c = if root ~= nil and root.Parent ~= nil then root.Position else center
			local pulse = 1 + math.sin(now * 14) * 0.03
			dome.Size = Vector3.one * radius * 2 * pulse
			dome.CFrame = CFrame.new(c) * CFrame.Angles(0, now * 2, 0)
			edge.CFrame = CFrame.new(c - Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, 0, math.rad(90))
		end)
	end)
end

local function onOverloadTick(position: Vector3, data: { [string]: any }?)
	local color = colorOf(data, Color3.fromRGB(255, 70, 70))
	sphere(position + Vector3.new(0, 1, 0), color, 1.5, 6, 0.3, 0.25)
	if not lowVFX() then
		for _ = 1, 3 do
			local offset = Vector3.new(math.random(-30, 30) / 10, math.random(0, 40) / 10, math.random(-30, 30) / 10)
			streak(position + offset, position + offset * 0.2 + Vector3.new(0, 1, 0), color, 0.18, 0.2)
		end
	end
end

local function onHold(position: Vector3, data: { [string]: any }?)
	local color = colorOf(data, Color3.fromRGB(80, 255, 200))
	local duration = math.clamp(numberOf(data, "Duration", 1), 0.1, 4)
	local phase = if data ~= nil then data.Phase else nil
	if phase == "Telegraph" then
		local caster = if data ~= nil then rootOf(data.UserId) else nil
		if caster ~= nil then
			streak(caster.Position, position, color, 0.3, duration + 0.1)
			Sfx.playAt("ABL_PsychicHold", caster, 0.9, 1.05)
		end
		ring(position - Vector3.new(0, 2.6, 0), color, 7, 2, duration, 0.4)
	else
		-- levitation: two rings rising around the Killer plus a glow
		ring(position - Vector3.new(0, 2, 0), color, 2, 6, duration, 0.4)
		task.delay(duration * 0.3, function()
			ring(position + Vector3.new(0, 1, 0), color, 2, 5, duration * 0.7, 0.3)
		end)
		local shell = part(Enum.PartType.Ball, Vector3.one * 7, CFrame.new(position + Vector3.new(0, 2, 0)), color, 0.6, Enum.Material.ForceField)
		fade(shell, duration + 0.2, { Transparency = 1, Size = Vector3.one * 8.5 })
	end
end

local function onSnare(position: Vector3, data: { [string]: any }?)
	local id = numberOf(data, "Id", 0)
	local phase = if data ~= nil then data.Phase else nil
	local existing = snareParts[id]
	if phase == "Place" then
		if existing ~= nil then
			existing:Destroy()
		end
		local color = colorOf(data, Color3.fromRGB(80, 255, 236))
		local radius = math.clamp(numberOf(data, "Radius", 6.5), 2, 12)
		local lifetime = math.clamp(numberOf(data, "Lifetime", 30), 1, 120)
		local pad = part(Enum.PartType.Cylinder, Vector3.new(0.2, radius * 2, radius * 2), CFrame.new(position + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, 0, math.rad(90)), color, 0.55)
		snareParts[id] = pad
		ring(position + Vector3.new(0, 0.3, 0), color, 1, radius, 0.4, 0.3)
		Debris:AddItem(pad, lifetime + 1)
	else
		if existing ~= nil then
			snareParts[id] = nil
			if phase == "Trigger" then
				local color = existing.Color
				ring(position + Vector3.new(0, 1, 0), color, 2, 9, 0.4, 0.5)
				sphere(position + Vector3.new(0, 2, 0), color, 2, 8, 0.4, 0.2)
				Sfx.playAt("ABL_KineticBarrier", existing, 1, 1)
				task.delay(0.1, function()
					existing:Destroy()
				end)
			else
				fade(existing, 0.3, { Transparency = 1 })
			end
		end
	end
end

local function onSpinRush(position: Vector3, data: { [string]: any }?)
	local color = colorOf(data, Color3.fromRGB(80, 255, 236))
	local duration = math.clamp(numberOf(data, "Duration", 2), 0.2, 5)
	local root = if data ~= nil then rootOf(data.UserId) else nil
	ring(position, color, 1, 7, 0.3, 0.3)
	if root == nil then
		return
	end
	Sfx.playAt("ABL_SpinJump", root, 1, 0.9)
	local ball = part(Enum.PartType.Ball, Vector3.one * 5, root.CFrame, color, 0.55, Enum.Material.ForceField)
	local endsAt = os.clock() + duration
	local conn: RBXScriptConnection? = nil
	conn = RunService.RenderStepped:Connect(function()
		if os.clock() >= endsAt or root.Parent == nil then
			if conn ~= nil then
				conn:Disconnect()
				conn = nil
			end
			fade(ball, 0.2, { Transparency = 1 })
			return
		end
		ball.CFrame = CFrame.new(root.Position) * CFrame.Angles(os.clock() * 20, 0, 0)
	end)
end

local function onShockwave(position: Vector3, data: { [string]: any }?)
	local color = colorOf(data, Color3.fromRGB(80, 255, 236))
	local radius = math.clamp(numberOf(data, "Radius", 26), 4, 40)
	sphere(position, Color3.fromRGB(20, 8, 30), 3, radius * 1.6, 0.5, 0.2)
	ring(position - Vector3.new(0, 2.2, 0), color, 2, radius, 0.55, 0.6)
	if not lowVFX() then
		ring(position - Vector3.new(0, 1.6, 0), Color3.new(1, 1, 1), 1, radius * 0.7, 0.4, 0.3)
	end
	local anchor = part(Enum.PartType.Ball, Vector3.one * 0.1, CFrame.new(position), color, 1)
	Debris:AddItem(anchor, 4)
	Sfx.playAt("ABL_BassDrop", anchor, 1, 1.1)
end

local function onStealth(position: Vector3, data: { [string]: any }?)
	local color = colorOf(data, Color3.fromRGB(80, 255, 236))
	-- a fading decoy silhouette where the Super vanished
	sphere(position, color, 4, 1, 0.5, 0.3)
	ring(position - Vector3.new(0, 2.4, 0), color, 5, 1, 0.45, 0.3)
	local anchor = part(Enum.PartType.Ball, Vector3.one * 0.1, CFrame.new(position), color, 1)
	Debris:AddItem(anchor, 3)
	Sfx.playAt("ABL_PhaseWarp", anchor, 0.9, 1)
end

--------------------------------------------------------------------------------
-- Hiding the Super (strike series for everyone, stealth copy for the Killer)
--------------------------------------------------------------------------------

local function setHidden(char: Model, alpha: number)
	local state = hiddenChars[char]
	if alpha <= 0 then
		if state == nil then
			return
		end
		for inst, value in state.Saved do
			if inst.Parent ~= nil then
				if inst:IsA("BasePart") or inst:IsA("Decal") then
					(inst :: any).LocalTransparencyModifier = value
				else
					(inst :: any).Enabled = value
				end
			end
		end
		hiddenChars[char] = nil
		return
	end
	if state == nil then
		state = { Alpha = 0, Saved = {} }
		hiddenChars[char] = state
	end
	assert(state ~= nil)
	state.Alpha = alpha
	for _, inst in char:GetDescendants() do
		if inst:IsA("BasePart") or inst:IsA("Decal") then
			if state.Saved[inst] == nil then
				state.Saved[inst] = (inst :: any).LocalTransparencyModifier
			end
			(inst :: any).LocalTransparencyModifier = alpha
		elseif alpha >= 0.99 and (inst:IsA("ParticleEmitter") or inst:IsA("Beam") or inst:IsA("Trail") or inst:IsA("Light") or inst:IsA("BillboardGui") or inst:IsA("Highlight")) then
			if state.Saved[inst] == nil then
				state.Saved[inst] = (inst :: any).Enabled
			end
			(inst :: any).Enabled = false
		end
	end
end

local function hideAlphaFor(other: Player, now: number, iAmKiller: boolean): number
	local hiddenUntil = other:GetAttribute("SuperHiddenUntil")
	if type(hiddenUntil) == "number" and now < hiddenUntil then
		return 1
	end
	local stealthUntil = other:GetAttribute("SuperStealthUntil")
	if type(stealthUntil) == "number" and now < stealthUntil then
		-- The Killer loses the Super; everyone else sees a faint shimmer.
		return if iAmKiller then 1 else 0.7
	end
	return 0
end

local lastUpdate = 0
local function updateHidden()
	local clock = os.clock()
	if clock - lastUpdate < 0.1 then
		return
	end
	lastUpdate = clock
	local now = workspace:GetServerTimeNow()
	local iAmKiller = player:GetAttribute("MatchRole") == "Killer"
	local seen: { [Model]: boolean } = {}
	for _, other in Players:GetPlayers() do
		local char = other.Character
		if char ~= nil and other:GetAttribute("IsSuper") == true then
			local alpha = hideAlphaFor(other, now, iAmKiller)
			if alpha > 0 then
				seen[char] = true
				setHidden(char, alpha)
			end
		end
	end
	for char in hiddenChars do
		if not seen[char] then
			setHidden(char, 0)
		end
	end
end

function SuperMoveVFX.Start()
	if started then
		return
	end
	started = true

	Remotes.Events.GameVFX.OnClientEvent:Connect(function(effectType: unknown, position: unknown, extra: unknown)
		if type(effectType) ~= "string" or typeof(position) ~= "Vector3" then
			return
		end
		local data = if type(extra) == "table" then extra :: { [string]: any } else nil
		local pos = position :: Vector3
		if effectType == "SuperStrike" then
			onStrike(pos, data)
		elseif effectType == "SuperOverload" then
			onOverload(pos, data)
		elseif effectType == "SuperOverloadTick" then
			onOverloadTick(pos, data)
		elseif effectType == "SuperHold" then
			onHold(pos, data)
		elseif effectType == "SuperSnare" then
			onSnare(pos, data)
		elseif effectType == "SuperSpinRush" then
			onSpinRush(pos, data)
		elseif effectType == "SuperShockwave" then
			onShockwave(pos, data)
		elseif effectType == "SuperStealth" then
			onStealth(pos, data)
		end
	end)

	RunService.Heartbeat:Connect(updateHidden)

	-- Match over: drop leftover snares.
	player:GetAttributeChangedSignal("InMatch"):Connect(function()
		if player:GetAttribute("InMatch") ~= true then
			for id, pad in snareParts do
				pad:Destroy()
				snareParts[id] = nil
			end
		end
	end)
end

return SuperMoveVFX
