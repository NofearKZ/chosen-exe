--[[
	Edit-time tool (ARENA place, Edit mode; save the place afterwards).

	Builds four new effect templates in ReplicatedStorage.AnimeVFX from the free Creator
	Store pack 138274836177012 ("VFX Pack Effects Particles Magic Combat Anime"), which must
	first be inserted into ServerStorage._VFXQuarantine.MagicCombatPackA. Only
	ParticleEmitters are copied (the pack's weld script and everything else stay behind), and
	the quarantine folder is deleted at the end.

	  SpinVortex   looping: swirl wheels and a ring of wind around a curled spin-ball
	               (Classic Speedster Spin Jump / Spin Dash, Classic.EXE Spin Jump / Crimson Spin)
	  SpinBurst    one shot: the launch, shock rings and sparks when a spin starts
	  ChaosOrb     looping: the swelling chaos orb while Project 50 charges Overload
	  ChaosRelease one shot: the Overload blast (shock rings, lightning, fire, sparks)

	Templates follow the AnimeVFX format: Model, anchored invisible "Origin" PrimaryPart,
	one Attachment per emitter, emitters disabled with an "EmitCount" attribute and the
	model's "Life" attribute = its longest particle life.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local quarantine = ServerStorage:FindFirstChild("_VFXQuarantine")
local pack = quarantine and quarantine:FindFirstChild("MagicCombatPackA")
assert(pack ~= nil, "insert asset 138274836177012 into ServerStorage._VFXQuarantine as MagicCombatPackA first")
local big = pack:FindFirstChild("Big")
local anime = pack:FindFirstChild("Anime")
local library = ReplicatedStorage:FindFirstChild("AnimeVFX")
assert(big and anime and library, "pack layout or AnimeVFX folder missing")

local function source(group: Instance, partName: string, emitterName: string): ParticleEmitter
	local holder = group:FindFirstChild(partName)
	assert(holder ~= nil, partName)
	for _, d in holder:GetDescendants() do
		if d:IsA("ParticleEmitter") and d.Name == emitterName then
			return d
		end
	end
	error(partName .. "/" .. emitterName)
end

type Layer = {
	From: ParticleEmitter,
	Name: string,
	Emit: number,
	Axis: CFrame?, -- attachment orientation (emission direction Top = the attachment's up)
	Offset: Vector3?,
	Set: { [string]: any }?,
	Volume: Vector3?, -- emit from the surface of an invisible ball this size, inward (welded to Origin)
}

local function build(name: string, layers: { Layer }): Model
	local old = library:FindFirstChild(name)
	if old ~= nil then
		old:Destroy()
	end
	local model = Instance.new("Model")
	model.Name = name
	local origin = Instance.new("Part")
	origin.Name = "Origin"
	origin.Size = Vector3.one * 0.2
	origin.Transparency = 1
	origin.Anchored = true
	origin.CanCollide = false
	origin.CanQuery = false
	origin.CanTouch = false
	origin.CastShadow = false
	origin.Parent = model
	model.PrimaryPart = origin
	local life = 0
	for index, layer in layers do
		local attachment = Instance.new("Attachment")
		attachment.Name = `A{index - 1}`
		attachment.CFrame = CFrame.new(layer.Offset or Vector3.zero) * (layer.Axis or CFrame.identity)
		attachment.Parent = origin
		local emitter = layer.From:Clone()
		emitter.Name = layer.Name
		emitter.Enabled = false
		for key, value in layer.Set or {} do
			(emitter :: any)[key] = value
		end
		-- Velocity-oriented sprites vanish with no velocity: give them a crawl.
		local oriented = emitter.Orientation == Enum.ParticleOrientation.VelocityPerpendicular
			or emitter.Orientation == Enum.ParticleOrientation.VelocityParallel
		if oriented and emitter.Speed.Max < 0.05 then
			emitter.Speed = NumberRange.new(0.08)
		end
		emitter:SetAttribute("EmitCount", layer.Emit)
		if layer.Volume ~= nil then
			attachment:Destroy()
			local box = Instance.new("Part")
			box.Name = `Box{index - 1}`
			box.Shape = Enum.PartType.Ball
			box.Size = layer.Volume
			box.CFrame = origin.CFrame
			box.Transparency = 1
			box.Anchored = true
			box.CanCollide = false
			box.CanQuery = false
			box.CanTouch = false
			box.CastShadow = false
			box.Massless = true
			box.Parent = model
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = origin
			weld.Part1 = box
			weld.Parent = box
			emitter.Shape = Enum.ParticleEmitterShape.Sphere
			emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
			emitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
			emitter.Parent = box
		else
			emitter.Parent = attachment
		end
		life = math.max(life, emitter.Lifetime.Max)
	end
	model:SetAttribute("Life", life)
	model:SetAttribute("Source", "Creator Store 138274836177012")
	model.Parent = library
	return model
end

local SIDEWAYS = CFrame.Angles(0, 0, -math.rad(90)) -- emission along the root's right axis: a wheel
local function seq(a: number, b: number): NumberSequence
	return NumberSequence.new(a, b)
end
local function fade(peak: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.15, peak),
		NumberSequenceKeypoint.new(0.7, peak + (1 - peak) * 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
end

-- Spin ball: three swirl wheels turning fast around the curled body, a wind ring on top.
build("SpinVortex", {
	{ From = source(big, "Tornado-01", "Windspin1"), Name = "Swirl1", Emit = 4, Axis = SIDEWAYS,
		Set = { Rate = 34, Lifetime = NumberRange.new(0.28), Speed = NumberRange.new(0), Size = seq(4.6, 6.2),
			RotSpeed = NumberRange.new(-900, -700), Transparency = fade(0.1), LockedToPart = true } },
	{ From = source(big, "Tornado-01", "Windspin5"), Name = "Swirl2", Emit = 4, Axis = SIDEWAYS * CFrame.Angles(math.rad(180), 0, 0),
		Set = { Rate = 30, Lifetime = NumberRange.new(0.3), Speed = NumberRange.new(0), Size = seq(5.2, 6.6),
			RotSpeed = NumberRange.new(700, 900), Transparency = fade(0.2), LockedToPart = true } },
	{ From = source(big, "Tornado-01", "Windspin4"), Name = "Swirl3", Emit = 3, Axis = SIDEWAYS,
		Set = { Rate = 24, Lifetime = NumberRange.new(0.25), Speed = NumberRange.new(0), Size = seq(3.4, 5.2),
			RotSpeed = NumberRange.new(-1200, -1000), Transparency = fade(0.05), LockedToPart = true } },
	{ From = source(anime, "Wind-01", "Wind1"), Name = "WindRing", Emit = 2, Axis = SIDEWAYS,
		Set = { Rate = 9, Lifetime = NumberRange.new(0.35, 0.5), Size = seq(2, 8.5), LockedToPart = true } },
	{ From = source(anime, "Lighting-03", "Lighting1"), Name = "Crackle", Emit = 2,
		Set = { Rate = 7, Size = seq(3, 3.4), LockedToPart = true } },
	-- the same swirl facing the camera, so the ball reads from behind as well
	{ From = source(big, "Tornado-01", "Windspin1"), Name = "SwirlFace", Emit = 3,
		Set = { Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 26, Lifetime = NumberRange.new(0.22),
			Size = seq(4.8, 6), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-1000, -800),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.35),
				NumberSequenceKeypoint.new(0.7, 0.5), NumberSequenceKeypoint.new(1, 1) }), LockedToPart = true } },
})

-- Spin launch: shock rings facing the camera-side, a wind puff and a few crackles.
build("SpinBurst", {
	{ From = source(big, "Tornado-01", "Impact1"), Name = "Shock1", Emit = 1, Axis = SIDEWAYS,
		Set = { Size = seq(2.5, 9), Lifetime = NumberRange.new(0.28) } },
	{ From = source(big, "Tornado-01", "Impact2"), Name = "Shock2", Emit = 1,
		Set = { Size = seq(2, 8.5), Lifetime = NumberRange.new(0.3) } },
	{ From = source(anime, "Wind-02", "Smoke2"), Name = "Puff", Emit = 6, Offset = Vector3.new(0, -2, 0),
		Set = { Size = seq(2.4, 3.6), Speed = NumberRange.new(10, 16), SpreadAngle = Vector2.new(80, 80) } },
	{ From = source(anime, "Lighting-03", "Lighting2"), Name = "Spark1", Emit = 2, Set = { Size = seq(3.2, 3.2) } },
	{ From = source(anime, "Lighting-03", "Lighting3"), Name = "Spark2", Emit = 2, Set = { Size = seq(2.6, 2.6) } },
})

-- Overload charge: a churning fire-and-ash orb, energy rings sucked inward, a white core.
build("ChaosOrb", {
	{ From = source(big, "Ball-01", "Fire1"), Name = "OrbFire", Emit = 30, Volume = Vector3.one * 7,
		Set = { Rate = 90, Speed = NumberRange.new(6, 9), Size = seq(2.4, 0), LockedToPart = true } },
	{ From = source(big, "Ball-01", "Ash1"), Name = "OrbAsh", Emit = 20, Volume = Vector3.one * 6,
		Set = { Rate = 60, Speed = NumberRange.new(5, 8), Size = seq(2, 0), LockedToPart = true } },
	{ From = source(big, "Ball-01", "Circle"), Name = "OrbRing", Emit = 1,
		Set = { Rate = 3, Size = seq(9, 0.5), Speed = NumberRange.new(0), LockedToPart = true } },
	{ From = source(big, "Ball-01", "FireSpecs1"), Name = "Specks", Emit = 30, Volume = Vector3.one * 12,
		Set = { Rate = 80, Speed = NumberRange.new(14, 20) } },
	{ From = source(anime, "Charge-01", "Energy1"), Name = "Energy1", Emit = 3, Set = { Rate = 12, Size = seq(6, 1.5) } },
	{ From = source(anime, "Charge-01", "Energy2"), Name = "Energy2", Emit = 3, Set = { Rate = 12, Size = seq(6, 1.5) } },
	{ From = source(anime, "Charge-01", "Core1"), Name = "Core", Emit = 40, Set = { Rate = 120, Size = seq(1.4, 1.4) } },
})

-- Overload release: stacked shock rings, a lightning flash, a fireball and a shower of sparks.
build("ChaosRelease", {
	{ From = source(big, "Lighting-01", "Impact1"), Name = "Ring1", Emit = 1, Axis = CFrame.identity },
	{ From = source(big, "Lighting-01", "Impact2"), Name = "Ring2", Emit = 1, Axis = CFrame.Angles(math.rad(90), 0, 0) },
	{ From = source(big, "Lighting-01", "Impact3"), Name = "Ring3", Emit = 1, Axis = CFrame.identity },
	{ From = source(big, "Lighting-01", "Lighting1"), Name = "Bolts", Emit = 6 },
	{ From = source(big, "Lighting-01", "Lightning"), Name = "Flash", Emit = 2 },
	{ From = source(big, "Explosion-01", "Fire1"), Name = "Fire1", Emit = 2 },
	{ From = source(big, "Explosion-01", "Fire2"), Name = "Fire2", Emit = 2 },
	{ From = source(big, "Explosion-01", "Fire3"), Name = "Fire3", Emit = 2 },
	{ From = source(big, "Explosion-01", "SmokeDark1"), Name = "Smoke", Emit = 5,
		Set = { Lifetime = NumberRange.new(1.2, 2.2) } },
	{ From = source(big, "Explosion-01", "Specks1"), Name = "Sparks", Emit = 60 },
})

quarantine:Destroy()
return "built SpinVortex, SpinBurst, ChaosOrb, ChaosRelease"
