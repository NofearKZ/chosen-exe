--!strict
--[[
	PropAnimator (client)
	Animates the jump springs and dash panels on the client only:
	  - Spring: when any character comes close, the cap pops up, the coil stretches with it,
	    then a damped bounce settles it back; the cap light flashes.
	  - Dash panel: the belt texture scrolls toward the dash direction, the side arrows blink,
	    and a kick (fast belt + light flash) plays when someone runs over it.

	Visuals live under each trigger part and never touch gameplay:
	  Workspace.Springs.Spring_N.SpringVisual   (SpringBase, SpringCoil, SpringCap)
	  Workspace.BoostPads.BoostPad_N.DashVisual (DashBody, DashBelt, DashArrows, DashBeltScroll)
	MovementController keeps reading the trigger parts (Spring_N / BoostPad_N) only.

	Blocky props:
	  - Any part in a SpringVisual with a number attribute SpringFrac (0..1) rides along with
	    the pop by that share of the cap's lift (coil rings, cap trim).
	  - DashArrows may be a single part (blinks) or a model of parts with an ArrowIndex
	    attribute (1 = rearmost): those light up in a chase toward the front.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local SettingsController = require(script.Parent.SettingsController)
local MovementController = require(script.Parent.MovementController)

local TRIGGER_RADIUS = 4.6 -- a little wider than MovementController's 4.2 so the pop is never missed
local SPRING_COOLDOWN = 0.55
local SPRING_POP_HEIGHT = 1.5
local SPRING_RISE_TIME = 0.07
local SPRING_SETTLE_TIME = 1.1
local PAD_COOLDOWN = 0.45
local PAD_BELT_SPEED = 4.5 -- studs per second while idle
local PAD_KICK_SPEED = 38
local CULL_DISTANCE = 420

type SpringAnim = {
	Trigger: BasePart,
	Visual: Model,
	Cap: BasePart,
	Coil: BasePart,
	Light: PointLight?,
	CapRest: CFrame,
	CoilRest: CFrame,
	CoilRestSize: Vector3,
	Movers: { Mover },
	PoppedAt: number,
	Animating: boolean,
}

type Mover = {
	Part: BasePart,
	Rest: CFrame,
	Frac: number,
}

type ChaseArrow = {
	Part: BasePart,
	Index: number,
}

type PadAnim = {
	Trigger: BasePart,
	Visual: Model,
	Belt: Texture?,
	Arrows: BasePart?,
	Chase: { ChaseArrow },
	ChaseCount: number,
	Light: PointLight?,
	Offset: number,
	KickedAt: number,
	Phase: number,
	ScrollSign: number,
}

local PropAnimator = {}

local started = false
local springs: { SpringAnim } = {}
local pads: { PadAnim } = {}
local registered: { [Instance]: boolean } = {}

local function closestPoint(part: BasePart, position: Vector3): Vector3
	local half = part.Size / 2
	local lp = part.CFrame:PointToObjectSpace(position)
	local clamped = Vector3.new(
		math.clamp(lp.X, -half.X, half.X),
		math.clamp(lp.Y, -half.Y, half.Y),
		math.clamp(lp.Z, -half.Z, half.Z)
	)
	return part.CFrame:PointToWorldSpace(clamped)
end

local function characterRoots(): { BasePart }
	local roots = {}
	for _, plr in Players:GetPlayers() do
		local character = plr.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if root ~= nil and root:IsA("BasePart") then
			table.insert(roots, root)
		end
	end
	return roots
end

local function anyRootNear(part: BasePart, roots: { BasePart }): boolean
	local center = part.Position
	local reach = part.Size.Magnitude / 2 + TRIGGER_RADIUS
	for _, root in roots do
		local pos = root.Position
		if (pos - center).Magnitude <= reach and (closestPoint(part, pos) - pos).Magnitude <= TRIGGER_RADIUS then
			return true
		end
	end
	return false
end

local function registerSpring(trigger: BasePart)
	local visual = trigger:FindFirstChild("SpringVisual")
	if visual == nil or not visual:IsA("Model") or registered[visual] then
		return
	end
	local cap = visual:FindFirstChild("SpringCap")
	local coil = visual:FindFirstChild("SpringCoil")
	if cap == nil or coil == nil or not cap:IsA("BasePart") or not coil:IsA("BasePart") then
		return
	end
	registered[visual] = true
	local light = cap:FindFirstChildOfClass("PointLight")
	local movers: { Mover } = {}
	for _, d in visual:GetDescendants() do
		local frac = d:GetAttribute("SpringFrac")
		if d:IsA("BasePart") and d ~= cap and d ~= coil and type(frac) == "number" then
			table.insert(movers, { Part = d, Rest = d.CFrame, Frac = frac })
		end
	end
	table.insert(springs, {
		Trigger = trigger,
		Visual = visual,
		Cap = cap,
		Coil = coil,
		Light = light,
		CapRest = cap.CFrame,
		CoilRest = coil.CFrame,
		CoilRestSize = coil.Size,
		Movers = movers,
		PoppedAt = -math.huge,
		Animating = false,
	})
end

local function registerPad(trigger: BasePart, index: number)
	local visual = trigger:FindFirstChild("DashVisual")
	if visual == nil or not visual:IsA("Model") or registered[visual] then
		return
	end
	registered[visual] = true
	local scroll = visual:FindFirstChild("DashBeltScroll")
	local belt = if scroll then scroll:FindFirstChildOfClass("Texture") else nil
	local arrows = visual:FindFirstChild("DashArrows")
	local body = visual:FindFirstChild("DashBody")
	local sign = visual:GetAttribute("ScrollSign")
	local chase: { ChaseArrow } = {}
	local chaseCount = 0
	if arrows ~= nil and not arrows:IsA("BasePart") then
		for _, d in arrows:GetDescendants() do
			local index = d:GetAttribute("ArrowIndex")
			if d:IsA("BasePart") and type(index) == "number" then
				table.insert(chase, { Part = d, Index = index })
				chaseCount = math.max(chaseCount, index)
			end
		end
	end
	table.insert(pads, {
		Trigger = trigger,
		Visual = visual,
		Belt = belt,
		Arrows = if arrows ~= nil and arrows:IsA("BasePart") then arrows else nil,
		Chase = chase,
		ChaseCount = chaseCount,
		Light = if body then body:FindFirstChildOfClass("PointLight") else nil,
		Offset = 0,
		KickedAt = -math.huge,
		Phase = index * 0.37,
		ScrollSign = if type(sign) == "number" then sign else 1,
	})
end

local function rescan()
	local springFolder = workspace:FindFirstChild(GameConfigs.World.Springs)
	if springFolder ~= nil then
		for _, child in springFolder:GetChildren() do
			if child:IsA("BasePart") then
				registerSpring(child)
			end
		end
	end
	local padFolder = workspace:FindFirstChild((GameConfigs.World :: any).BoostPads or "BoostPads")
	if padFolder ~= nil then
		for index, child in padFolder:GetChildren() do
			if child:IsA("BasePart") then
				registerPad(child, index)
			end
		end
	end
	-- Forget visuals that streamed out or were destroyed
	for i = #springs, 1, -1 do
		if springs[i].Visual.Parent == nil then
			registered[springs[i].Visual] = nil
			table.remove(springs, i)
		end
	end
	for i = #pads, 1, -1 do
		if pads[i].Visual.Parent == nil then
			registered[pads[i].Visual] = nil
			table.remove(pads, i)
		end
	end
end

-- Cap height over time since the pop: a fast rise, then a damped bounce back to rest.
local function springOffset(elapsed: number): number
	if elapsed < SPRING_RISE_TIME then
		local a = elapsed / SPRING_RISE_TIME
		return SPRING_POP_HEIGHT * (1 - (1 - a) * (1 - a))
	end
	local tt = elapsed - SPRING_RISE_TIME
	local off = SPRING_POP_HEIGHT * math.exp(-5 * tt) * math.cos(14 * tt)
	return math.max(off, -0.3)
end

local function applySpring(s: SpringAnim, off: number)
	s.Cap.CFrame = s.CapRest * CFrame.new(0, off, 0)
	local len = math.max(s.CoilRestSize.Y + off, 0.2)
	s.Coil.Size = Vector3.new(s.CoilRestSize.X, len, s.CoilRestSize.Z)
	s.Coil.CFrame = s.CoilRest * CFrame.new(0, (len - s.CoilRestSize.Y) / 2, 0)
	local up = s.CapRest.UpVector
	for _, mover in s.Movers do
		mover.Part.CFrame = mover.Rest + up * (off * mover.Frac)
	end
end

-- Detection runs on Heartbeat (every physics step), so a fast launch is never missed.
local function detect(now: number)
	local roots = characterRoots()
	for _, s in springs do
		if s.Visual.Parent ~= nil and now - s.PoppedAt > SPRING_COOLDOWN and anyRootNear(s.Trigger, roots) then
			s.PoppedAt = now
			s.Animating = true
		end
	end
	for _, p in pads do
		if p.Visual.Parent ~= nil and now - p.KickedAt > PAD_COOLDOWN and anyRootNear(p.Trigger, roots) then
			p.KickedAt = now
		end
	end
end

-- The local player's own launches come straight from MovementController.
local function onMovementEvent(eventName: string, data: { [string]: any }?)
	local pos = if data then data.Position else nil
	if typeof(pos) ~= "Vector3" then
		return
	end
	local now = os.clock()
	if eventName == "SpringLaunch" then
		for _, s in springs do
			if (s.Trigger.Position - pos).Magnitude < 1 and now - s.PoppedAt > 0.15 then
				s.PoppedAt = now
				s.Animating = true
			end
		end
	elseif eventName == "BoostPad" then
		for _, p in pads do
			if (p.Trigger.Position - pos).Magnitude < 1 then
				p.KickedAt = now
			end
		end
	end
end

local function updateSprings(now: number, lowVFX: boolean)
	for _, s in springs do
		if s.Visual.Parent == nil or not s.Animating then
			continue
		end
		local elapsed = now - s.PoppedAt
		if elapsed >= SPRING_SETTLE_TIME then
			s.Animating = false
			applySpring(s, 0)
			if s.Light ~= nil then
				s.Light.Brightness = 0
			end
		else
			applySpring(s, springOffset(elapsed))
			if s.Light ~= nil then
				s.Light.Brightness = if lowVFX then 0 else 4 * math.exp(-6 * elapsed)
			end
		end
	end
end

local function updatePads(now: number, dt: number, lowVFX: boolean, camPos: Vector3)
	for _, p in pads do
		if p.Visual.Parent == nil then
			continue
		end
		if (p.Trigger.Position - camPos).Magnitude > CULL_DISTANCE then
			continue
		end
		local kick = math.exp(-3 * math.max(now - p.KickedAt, 0))
		local belt = p.Belt
		if belt ~= nil then
			p.Offset = (p.Offset + (PAD_BELT_SPEED + PAD_KICK_SPEED * kick) * dt) % belt.StudsPerTileV
			belt.OffsetStudsV = p.Offset * p.ScrollSign
		end
		local arrows = p.Arrows
		if arrows ~= nil then
			if lowVFX then
				arrows.Transparency = 0
			else
				local rate = 3 + 9 * kick
				arrows.Transparency = if math.floor(now * rate + p.Phase) % 2 == 0 then 0 else 0.7
			end
		end
		if p.ChaseCount > 0 then
			-- One chevron lit at a time, running toward the front; faster after a kick
			local lit = (math.floor(now * (4 + 14 * kick) + p.Phase * 3) % p.ChaseCount) + 1
			for _, arrow in p.Chase do
				local transparency = if lowVFX or arrow.Index == lit then 0 else 0.72
				if arrow.Part.Transparency ~= transparency then
					arrow.Part.Transparency = transparency
				end
			end
		end
		local light = p.Light
		if light ~= nil then
			light.Brightness = if lowVFX then 0.4 else 0.4 + 3.2 * kick + math.sin(now * 3 + p.Phase) * 0.15
		end
	end
end

function PropAnimator.Start()
	if started then
		return
	end
	started = true
	rescan()

	MovementController.OnMovementEvent(onMovementEvent :: any)

	local nextRescanAt = os.clock() + 1.5
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now >= nextRescanAt then
			nextRescanAt = now + 1.5
			rescan()
		end
		detect(now)
	end)
	RunService.RenderStepped:Connect(function(dt: number)
		local now = os.clock()
		local lowVFX = SettingsController.GetBool("LowVFX", false)
		local cam = workspace.CurrentCamera
		local camPos = if cam then cam.CFrame.Position else Vector3.zero
		updateSprings(now, lowVFX)
		updatePads(now, dt, lowVFX, camPos)
	end)
end

return PropAnimator
