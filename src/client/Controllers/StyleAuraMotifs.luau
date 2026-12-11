--!strict
--[[
	StyleAuraMotifs (client)
	A signature layer on top of the rarity aura, so every non-Common style and every Killer
	has an aura of its own. Common styles keep the shared rarity template (only the colours
	differ, from GameConfigs.CharacterAuras).

	Build(id, root, primary, secondary, lowVFX, parent) returns a Motif, or nil when the id
	has no signature. AudioVFXController keeps its instances with the aura rig (so clearing
	the aura destroys them) and calls Motif.Update(t) every frame.

	Motifs are a few anchored, non-colliding parts moved with workspace:BulkMoveTo, plus at
	most one ParticleEmitter. Low VFX builds fewer parts and no emitters.
]]

local StyleAuraMotifs = {}

export type Motif = {
	Instances: { Instance },
	Update: (t: number) -> (),
}

type Builder = (root: BasePart, primary: Color3, secondary: Color3, lowVFX: boolean, parent: Instance) -> Motif

local function makePart(name: string, size: Vector3, color: Color3, material: Enum.Material, transparency: number, parent: Instance, shape: Enum.PartType?): BasePart
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material
	p.Transparency = transparency
	if shape ~= nil then
		p.Shape = shape
	end
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function makeWedge(name: string, size: Vector3, color: Color3, parent: Instance): BasePart
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Size = size
	w.Color = color
	w.Material = Enum.Material.Neon
	w.Anchored = true
	w.CanCollide = false
	w.CanQuery = false
	w.CanTouch = false
	w.CastShadow = false
	w.Parent = parent
	return w
end

-- Moves every part in one call (cheaper than setting CFrame one by one).
local function move(parts: { BasePart }, cframes: { CFrame })
	workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

local function emitter(root: BasePart, name: string, props: { [string]: any }): (Attachment, ParticleEmitter)
	local att = Instance.new("Attachment")
	att.Name = `{name}Attachment`
	att.Parent = root
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	for key, value in props do
		(e :: any)[key] = value
	end
	e.Parent = att
	return att, e
end

-- Deterministic jitter from an integer step (no shared Random state between players).
local function hash(n: number): number
	local x = math.sin(n * 12.9898) * 43758.5453
	return x - math.floor(x)
end

--------------------------------------------------------------------------------
-- Survivor signatures
--------------------------------------------------------------------------------

-- Guardian: three shield plates orbit slowly at chest height, facing outward.
local function bulwark(root: BasePart, primary: Color3, secondary: Color3, lowVFX: boolean, parent: Instance): Motif
	local parts: { BasePart } = {}
	local count = if lowVFX then 2 else 3
	for i = 1, count do
		table.insert(parts, makePart(`Bulwark_{i}`, Vector3.new(1.9, 2.4, 0.12), if i % 2 == 1 then primary else secondary, Enum.Material.ForceField, 0.15, parent))
	end
	local cfs: { CFrame } = table.create(count)
	return {
		Instances = parts,
		Update = function(t: number)
			local base = root.Position
			for i = 1, count do
				local a = t * 0.9 + (i / count) * math.pi * 2
				local pos = base + Vector3.new(math.cos(a) * 3.1, 0.3 + math.sin(t * 2 + i) * 0.15, math.sin(a) * 3.1)
				cfs[i] = CFrame.lookAt(pos, base + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, math.pi, 0)
			end
			move(parts, cfs)
		end,
	}
end

-- Crocodile: a ring of fangs at the feet that snaps up and down like a bite.
local function jaws(root: BasePart, primary: Color3, secondary: Color3, lowVFX: boolean, parent: Instance): Motif
	local parts: { BasePart } = {}
	local count = if lowVFX then 6 else 10
	for i = 1, count do
		table.insert(parts, makeWedge(`Fang_{i}`, Vector3.new(0.3, 0.9, 0.5), if i % 2 == 1 then primary else secondary, parent))
	end
	local cfs: { CFrame } = table.create(count)
	return {
		Instances = parts,
		Update = function(t: number)
			local base = root.Position - Vector3.new(0, 2.6, 0)
			local bite = math.max(0, math.sin(t * 3.2)) ^ 4
			for i = 1, count do
				local a = (i / count) * math.pi * 2 + t * 0.4
				local up = if i % 2 == 1 then bite * 0.6 else -bite * 0.2
				local pos = base + Vector3.new(math.cos(a) * 2.6, 0.45 + up, math.sin(a) * 2.6)
				cfs[i] = CFrame.lookAt(pos, base + Vector3.new(0, 0.45 + up, 0))
			end
			move(parts, cfs)
		end,
	}
end

-- Overdrive (and OriginalX in red): data cubes that snap to new spots around the body.
local function glitch(root: BasePart, primary: Color3, secondary: Color3, lowVFX: boolean, parent: Instance): Motif
	local parts: { BasePart } = {}
	local count = if lowVFX then 4 else 7
	for i = 1, count do
		table.insert(parts, makePart(`Glitch_{i}`, Vector3.one * (0.28 + (i % 3) * 0.12), if i % 2 == 1 then primary else secondary, Enum.Material.Neon, 0.05, parent))
	end
	local cfs: { CFrame } = table.create(count)
	return {
		Instances = parts,
		Update = function(t: number)
			local base = root.Position
			local step = math.floor(t * 9)
			for i = 1, count do
				local seed = step * 31 + i * 7
				local a = hash(seed) * math.pi * 2
				local r = 1.8 + hash(seed + 1) * 1.6
				local y = -2 + hash(seed + 2) * 4.5
				cfs[i] = CFrame.new(base + Vector3.new(math.cos(a) * r, y, math.sin(a) * r))
			end
			move(parts, cfs)
		end,
	}
end

-- Sol: a slowly turning sun disc behind the back, with rising embers.
local function corona(root: BasePart, primary: Color3, secondary: Color3, lowVFX: boolean, parent: Instance): Motif
	local instances: { Instance } = {}
	local disc = makePart("CoronaDisc", Vector3.new(0.12, 4.6, 4.6), primary, Enum.Material.Neon, 0.55, parent, Enum.PartType.Cylinder)
	local inner = makePart("CoronaCore", Vector3.new(0.14, 2.6, 2.6), secondary, Enum.Material.Neon, 0.35, parent, Enum.PartType.Cylinder)
	table.insert(instances, disc)
	table.insert(instances, inner)
	if not lowVFX then
		local att, e = emitter(root, "CoronaEmbers", {
			Color = ColorSequence.new(primary, secondary),
			LightEmission = 1,
			Size = NumberSequence.new(0.18, 0),
			Lifetime = NumberRange.new(0.8, 1.4),
			Speed = NumberRange.new(1.5, 3),
			SpreadAngle = Vector2.new(30, 30),
			Acceleration = Vector3.new(0, 4, 0),
			Rate = 12,
		})
		table.insert(instances, att)
		table.insert(instances, e)
	end
	local parts = { disc, inner }
	local cfs: { CFrame } = { CFrame.identity, CFrame.identity }
	return {
		Instances = instances,
		Update = function(t: number)
			local back = root.CFrame * CFrame.new(0, 0.9, 1.3)
			local pulse = 1 + math.sin(t * 2.4) * 0.06
			cfs[1] = back * CFrame.Angles(0, math.rad(90), t * 0.6)
			cfs[2] = back * CFrame.new(0, 0, 0.05) * CFrame.Angles(0, math.rad(90), -t * 1.1)
			disc.Size = Vector3.new(0.12, 4.6 * pulse, 4.6 * pulse)
			move(parts, cfs)
		end,
	}
end

-- Modern Speedster: three tilted speed rings spinning at different heights.
local function slipstream(root: BasePart, primary: Color3, secondary: Color3, lowVFX: boolean, parent: Instance): Motif
	local parts: { BasePart } = {}
	local count = if lowVFX then 2 else 3
	for i = 1, count do
		local d = 3.4 - i * 0.5
		table.insert(parts, makePart(`Slipstream_{i}`, Vector3.new(0.1, d * 2, d * 2), if i == 2 then secondary else primary, Enum.Material.Neon, 0.6, parent, Enum.PartType.Cylinder))
	end
	local cfs: { CFrame } = table.create(count)
	return {
		Instances = parts,
		Update = function(t: number)
			local base = root.Position
			for i = 1, count do
				local y = -1.8 + i * 1.1 + math.sin(t * 3 + i) * 0.2
				cfs[i] = CFrame.new(base + Vector3.new(0, y, 0)) * CFrame.Angles(0.35 * (if i % 2 == 0 then -1 else 1), t * (4 + i), math.rad(90))
			end
			move(parts, cfs)
		end,
	}
end

-- Psychic: stone chunks float in a slow orbit, bobbing like they are held by the mind.
local function telekinesis(root: BasePart, primary: Color3, secondary: Color3, lowVFX: boolean, parent: Instance): Motif
	local parts: { BasePart } = {}
	local count = if lowVFX then 3 else 5
	for i = 1, count do
		local s = 0.5 + (i % 3) * 0.18
		local rock = makePart(`Mind_{i}`, Vector3.new(s, s * 0.8, s * 1.1), Color3.fromRGB(70, 76, 86), Enum.Material.Slate, 0, parent)
		local glow = Instance.new("SelectionBox")
		glow.Adornee = rock
		glow.Color3 = if i % 2 == 1 then primary else secondary
		glow.LineThickness = 0.03
		glow.SurfaceTransparency = 1
		glow.Parent = rock
		table.insert(parts, rock)
	end
	local cfs: { CFrame } = table.create(count)
	return {
		Instances = parts,
		Update = function(t: number)
			local base = root.Position
			for i = 1, count do
				local a = t * 0.7 + (i / count) * math.pi * 2
				local pos = base + Vector3.new(math.cos(a) * 3, 1.6 + math.sin(t * 1.6 + i * 1.3) * 0.5, math.sin(a) * 3)
				cfs[i] = CFrame.new(pos) * CFrame.Angles(t * 0.5 + i, t * 0.3, i)
			end
			move(parts, cfs)
		end,
	}
end

-- Classic Speedster: short static bolts that flash at random spots around the body.
local function staticBolts(root: BasePart, primary: Color3, secondary: Color3, lowVFX: boolean, parent: Instance): Motif
	local parts: { BasePart } = {}
	local count = if lowVFX then 2 else 4
	for i = 1, count do
		table.insert(parts, makePart(`Bolt_{i}`, Vector3.new(0.12, 1.4, 0.12), if i % 2 == 1 then primary else secondary, Enum.Material.Neon, 0, parent))
	end
	local cfs: { CFrame } = table.create(count)
	local hidden = CFrame.new(0, -500, 0)
	return {
		Instances = parts,
		Update = function(t: number)
			local base = root.Position
			local step = math.floor(t * 12)
			for i = 1, count do
				local seed = step * 17 + i * 5
				if hash(seed + 9) < 0.55 then
					local a = hash(seed) * math.pi * 2
					local pos = base + Vector3.new(math.cos(a) * 1.9, -2 + hash(seed + 1) * 4, math.sin(a) * 1.9)
					cfs[i] = CFrame.new(pos) * CFrame.Angles(hash(seed + 2) * 3, hash(seed + 3) * 3, hash(seed + 4) * 3)
				else
					cfs[i] = hidden
				end
			end
			move(parts, cfs)
		end,
	}
end

-- Project 50: a crown of spikes over the head, turning slowly.
local function crown(root: BasePart, primary: Color3, secondary: Color3, lowVFX: boolean, parent: Instance): Motif
	local parts: { BasePart } = {}
	local count = if lowVFX then 5 else 8
	for i = 1, count do
		table.insert(parts, makeWedge(`Crown_{i}`, Vector3.new(0.22, 0.85, 0.4), if i % 2 == 1 then primary else secondary, parent))
	end
	local cfs: { CFrame } = table.create(count)
	return {
		Instances = parts,
		Update = function(t: number)
			local top = root.Position + Vector3.new(0, 3.4 + math.sin(t * 2) * 0.12, 0)
			for i = 1, count do
				local a = (i / count) * math.pi * 2 + t * 0.8
				local pos = top + Vector3.new(math.cos(a) * 0.95, 0, math.sin(a) * 0.95)
				cfs[i] = CFrame.lookAt(pos, top)
			end
			move(parts, cfs)
		end,
	}
end

-- Hyper: prism shards that cycle through every colour.
local function prism(root: BasePart, _primary: Color3, _secondary: Color3, lowVFX: boolean, parent: Instance): Motif
	local parts: { BasePart } = {}
	local count = if lowVFX then 3 else 6
	for i = 1, count do
		table.insert(parts, makePart(`Prism_{i}`, Vector3.new(0.4, 1.1, 0.4), Color3.new(1, 1, 1), Enum.Material.Neon, 0.1, parent))
	end
	local cfs: { CFrame } = table.create(count)
	return {
		Instances = parts,
		Update = function(t: number)
			local base = root.Position
			for i = 1, count do
				local a = t * 1.8 + (i / count) * math.pi * 2
				local pos = base + Vector3.new(math.cos(a) * 2.8, math.sin(t * 2.5 + i) * 1.2, math.sin(a) * 2.8)
				cfs[i] = CFrame.new(pos) * CFrame.Angles(t, a, 0.4)
				parts[i].Color = Color3.fromHSV((t * 0.25 + i / count) % 1, 0.45, 1)
			end
			move(parts, cfs)
		end,
	}
end

-- Dark: black smoke rising from the feet with a few void shards sinking around it.
local function eclipse(root: BasePart, primary: Color3, secondary: Color3, lowVFX: boolean, parent: Instance): Motif
	local instances: { Instance } = {}
	local parts: { BasePart } = {}
	local count = if lowVFX then 2 else 4
	for i = 1, count do
		local p = makePart(`Void_{i}`, Vector3.new(0.35, 0.9, 0.35), if i % 2 == 1 then primary else secondary, Enum.Material.Neon, 0.1, parent)
		table.insert(parts, p)
		table.insert(instances, p)
	end
	if not lowVFX then
		local att, e = emitter(root, "EclipseSmoke", {
			Color = ColorSequence.new(Color3.fromRGB(10, 4, 16), secondary),
			LightEmission = 0,
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1.6) }),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) }),
			Lifetime = NumberRange.new(1, 1.6),
			Speed = NumberRange.new(0.5, 1.2),
			SpreadAngle = Vector2.new(25, 25),
			Acceleration = Vector3.new(0, 2.5, 0),
			Rate = 10,
		})
		att.Position = Vector3.new(0, -2.6, 0)
		table.insert(instances, att)
		table.insert(instances, e)
	end
	local cfs: { CFrame } = table.create(count)
	return {
		Instances = instances,
		Update = function(t: number)
			local base = root.Position
			for i = 1, count do
				local phase = (t * 0.45 + i / count) % 1
				local a = (i / count) * math.pi * 2 - t * 0.6
				local pos = base + Vector3.new(math.cos(a) * 2.4, 2.5 - phase * 5, math.sin(a) * 2.4)
				cfs[i] = CFrame.new(pos) * CFrame.Angles(0, a, 0)
			end
			move(parts, cfs)
		end,
	}
end

--------------------------------------------------------------------------------
-- Killer signatures
--------------------------------------------------------------------------------

-- ClassicX: a scanner band that sweeps up and down the body.
local function scanner(root: BasePart, primary: Color3, secondary: Color3, _lowVFX: boolean, parent: Instance): Motif
	local band = makePart("ScanBand", Vector3.new(0.08, 5.4, 5.4), primary, Enum.Material.Neon, 0.55, parent, Enum.PartType.Cylinder)
	local echo = makePart("ScanEcho", Vector3.new(0.06, 4.6, 4.6), secondary, Enum.Material.Neon, 0.75, parent, Enum.PartType.Cylinder)
	local parts = { band, echo }
	local cfs: { CFrame } = { CFrame.identity, CFrame.identity }
	return {
		Instances = parts,
		Update = function(t: number)
			local base = root.Position
			local y = math.sin(t * 1.8) * 2.6
			cfs[1] = CFrame.new(base + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.rad(90))
			cfs[2] = CFrame.new(base + Vector3.new(0, math.sin(t * 1.8 - 0.5) * 2.6, 0)) * CFrame.Angles(0, 0, math.rad(90))
			move(parts, cfs)
		end,
	}
end

-- AncientX: rune tiles circling the feet.
local function runes(root: BasePart, primary: Color3, secondary: Color3, lowVFX: boolean, parent: Instance): Motif
	local parts: { BasePart } = {}
	local count = if lowVFX then 5 else 8
	for i = 1, count do
		table.insert(parts, makePart(`Rune_{i}`, Vector3.new(0.7, 0.06, 0.45 + (i % 3) * 0.15), if i % 3 == 0 then secondary else primary, Enum.Material.Neon, 0.2, parent))
	end
	local cfs: { CFrame } = table.create(count)
	return {
		Instances = parts,
		Update = function(t: number)
			local base = root.Position - Vector3.new(0, 2.85, 0)
			for i = 1, count do
				local a = (i / count) * math.pi * 2 - t * 0.5
				local pos = base + Vector3.new(math.cos(a) * 3.6, 0.05 + math.max(0, math.sin(t * 3 + i)) * 0.15, math.sin(a) * 3.6)
				cfs[i] = CFrame.new(pos) * CFrame.Angles(0, -a, 0)
			end
			move(parts, cfs)
		end,
	}
end

-- CursedPlush: stitch crosses that drift around the body.
local function stitches(root: BasePart, primary: Color3, secondary: Color3, lowVFX: boolean, parent: Instance): Motif
	local parts: { BasePart } = {}
	local count = if lowVFX then 2 else 4
	for i = 1, count do
		local color = if i % 2 == 1 then primary else secondary
		table.insert(parts, makePart(`StitchA_{i}`, Vector3.new(0.1, 0.8, 0.1), color, Enum.Material.Neon, 0.05, parent))
		table.insert(parts, makePart(`StitchB_{i}`, Vector3.new(0.1, 0.8, 0.1), color, Enum.Material.Neon, 0.05, parent))
	end
	local cfs: { CFrame } = table.create(count * 2)
	return {
		Instances = parts,
		Update = function(t: number)
			local base = root.Position
			for i = 1, count do
				local a = t * 0.6 + (i / count) * math.pi * 2
				local pos = base + Vector3.new(math.cos(a) * 2.7, math.sin(t * 1.3 + i) * 1.5, math.sin(a) * 2.7)
				local cf = CFrame.lookAt(pos, base) * CFrame.Angles(0, 0, t * 0.8)
				cfs[i * 2 - 1] = cf * CFrame.Angles(0, 0, math.rad(45))
				cfs[i * 2] = cf * CFrame.Angles(0, 0, math.rad(-45))
			end
			move(parts, cfs)
		end,
	}
end

-- Mimic: mirror panes orbiting and turning, catching the light.
local function mirrors(root: BasePart, primary: Color3, _secondary: Color3, lowVFX: boolean, parent: Instance): Motif
	local parts: { BasePart } = {}
	local count = if lowVFX then 2 else 4
	for i = 1, count do
		local pane = makePart(`Mirror_{i}`, Vector3.new(1.2, 1.7, 0.06), primary:Lerp(Color3.new(1, 1, 1), 0.6), Enum.Material.Glass, 0.25, parent)
		pane.Reflectance = 0.6
		table.insert(parts, pane)
	end
	local cfs: { CFrame } = table.create(count)
	return {
		Instances = parts,
		Update = function(t: number)
			local base = root.Position
			for i = 1, count do
				local a = -t * 0.8 + (i / count) * math.pi * 2
				local pos = base + Vector3.new(math.cos(a) * 3.2, 0.6 + math.sin(t * 1.1 + i) * 0.4, math.sin(a) * 3.2)
				cfs[i] = CFrame.lookAt(pos, base) * CFrame.Angles(0, t * 1.5, 0)
			end
			move(parts, cfs)
		end,
	}
end

--------------------------------------------------------------------------------

-- Keyed by style id first, then hero or Killer id. Common heroes have no entry on purpose.
local BUILDERS: { [string]: Builder } = {
	Guardian = bulwark,
	Crocodile = jaws,
	Overdrive = glitch,
	Sol = corona,
	ModernSpeedster = slipstream,
	Psychic = telekinesis,
	Speedster = staticBolts,
	Project50 = crown,
	OriginalX = glitch,
	ClassicX = scanner,
	AncientX = runes,
	CursedPlush = stitches,
	Mimic = mirrors,
	Mimic_TrueForm = mirrors,
}

-- Builds the signature for a style id ("Guardian_Default" falls back to "Guardian"), hero id
-- or Killer id. Returns nil for ids without one (Common styles).
function StyleAuraMotifs.Build(
	id: string,
	heroId: string?,
	root: BasePart,
	primary: Color3,
	secondary: Color3,
	lowVFX: boolean,
	parent: Instance
): Motif?
	local builder = BUILDERS[id] or (if heroId ~= nil then BUILDERS[heroId] else nil) or BUILDERS[(string.match(id, "^([^_]+)") or id)]
	if builder == nil then
		return nil
	end
	return builder(root, primary, secondary, lowVFX, parent)
end

return StyleAuraMotifs
