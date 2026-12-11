--!nonstrict
-- Edit-time tool for the ARENA place (run in Studio Edit mode, e.g. through execute_luau or the command bar).
-- Dresses the night arena: shallow ponds in carved hollows (textured, layered volume, ripples),
-- grass blades in patches, ferns / bushes / reeds and pebble clusters on the ground.
-- Everything it adds is decoration: no collision, no queries, no touch. Rerunning replaces
-- workspace.ArenaDressing; the terrain carving is not undone, so rerun on a fresh copy only.
-- Textures (uploaded from tools/images/water_*.png):
--   caustics 110702486164848, swell 78381216267188, ripple ring 97289311756847

local CollectionService = game:GetService("CollectionService")
local Terrain = workspace.Terrain

local TEX_CAUSTICS = "rbxassetid://110702486164848"
local TEX_SWELL = "rbxassetid://78381216267188"
local TEX_RING = "rbxassetid://97289311756847"

local PONDS = {
	{ Name = "NorthWestPool", X = -112, Z = 112, R = 17 },
	{ Name = "SouthWestMarsh", X = -192, Z = -318, R = 20 },
	{ Name = "WestHollow", X = -160, Z = -48, R = 19 },
	{ Name = "CentralPool", X = 64, Z = 16, R = 15 },
	{ Name = "EastHollow", X = 144, Z = -128, R = 15 },
	{ Name = "SouthEastMarsh", X = 240, Z = -160, R = 20 },
	{ Name = "EastPool", X = 304, Z = 128, R = 18 },
}
local DEPTH = 2.6 -- deepest point below the water line
local ARENA_RADIUS = 330

local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Include
groundParams.FilterDescendantsInstances = { Terrain, workspace:FindFirstChild("Baseplate") }

local function groundAt(x: number, z: number): (number?, Enum.Material?, Vector3?)
	local hit = workspace:Raycast(Vector3.new(x, 220, z), Vector3.new(0, -440, 0), groundParams)
	if hit == nil then
		return nil
	end
	return hit.Position.Y, hit.Material, hit.Normal
end

-- Anything solid (props, cover, gameplay objects) above the ground blocks decoration there.
local anyParams = RaycastParams.new()
anyParams.FilterType = Enum.RaycastFilterType.Exclude
local function firstHitIsTerrain(x: number, z: number): (boolean, RaycastResult?)
	local hit = workspace:Raycast(Vector3.new(x, 220, z), Vector3.new(0, -440, 0), anyParams)
	return hit ~= nil and hit.Instance == Terrain, hit
end

local function solid(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Locked = true
end

local root = workspace:FindFirstChild("ArenaDressing")
if root then
	root:Destroy()
end
root = Instance.new("Folder")
root.Name = "ArenaDressing"
local pondFolder = Instance.new("Folder")
pondFolder.Name = "Ponds"
pondFolder.Parent = root
local greenFolder = Instance.new("Folder")
greenFolder.Name = "Greenery"
greenFolder.Parent = root
local pebbleFolder = Instance.new("Folder")
pebbleFolder.Name = "Pebbles"
pebbleFolder.Parent = root
anyParams.FilterDescendantsInstances = { root }

-- Gameplay spots keep a clear radius.
local keepClear: { { P: Vector3, R: number } } = {}
for _, spec in { { "Altars", 14 }, { "SurvivorSpawns", 10 }, { "KillerSpawns", 12 }, { "Portals", 18 }, { "Springs", 8 }, { "BoostPads", 8 }, { "Loops", 22 }, { "RingSpawns", 4 } } do
	local f = workspace:FindFirstChild(spec[1])
	if f then
		for _, c in f:GetChildren() do
			local p = if c:IsA("Model") then c:GetPivot().Position elseif c:IsA("BasePart") then c.Position else nil
			if p then
				table.insert(keepClear, { P = Vector3.new(p.X, 0, p.Z), R = spec[2] })
			end
		end
	end
end
local function isClear(x: number, z: number, pad: number): boolean
	local q = Vector3.new(x, 0, z)
	for _, k in keepClear do
		if (k.P - q).Magnitude < k.R + pad then
			return false
		end
	end
	return true
end

--------------------------------------------------------------------------------
-- Ponds
--------------------------------------------------------------------------------
local pondsBuilt: { { X: number, Z: number, R: number, L: number } } = {}

local function buildPond(spec, index: number)
	local rng = Random.new(1000 + index)
	local ph1, ph2 = rng:NextNumber(0, 6.28), rng:NextNumber(0, 6.28)
	local function radiusAt(theta: number): number
		return spec.R * (1 + 0.16 * math.sin(3 * theta + ph1) + 0.09 * math.sin(5 * theta + ph2))
	end
	local cx, cz = spec.X, spec.Z
	local rmax = spec.R * 1.25

	-- Water line: just under the lowest point of the shore, never deeper than DEPTH above the floor.
	local rimMin = math.huge
	for k = 0, 47 do
		local t = k / 48 * math.pi * 2
		local r = radiusAt(t)
		local h = groundAt(cx + math.cos(t) * r, cz + math.sin(t) * r)
		if h then
			rimMin = math.min(rimMin, h)
		end
	end
	local floorMin = math.huge
	for gx = -spec.R * 0.5, spec.R * 0.5, 2 do
		for gz = -spec.R * 0.5, spec.R * 0.5, 2 do
			local h = groundAt(cx + gx, cz + gz)
			if h then
				floorMin = math.min(floorMin, h)
			end
		end
	end
	local L = math.min(rimMin - 0.45, floorMin + DEPTH)

	-- Carve a soft bowl below the water line (only ever lowers the ground) and muddy the bed and bank.
	local lo = Vector3.new(cx - rmax - 8, L - DEPTH - 8, cz - rmax - 8)
	local hi = Vector3.new(cx + rmax + 8, L + 8, cz + rmax + 8)
	local region = Region3.new(lo, hi):ExpandToGrid(4)
	local mats, occs = Terrain:ReadVoxels(region, 4)
	local size = mats.Size
	local corner = region.CFrame.Position - region.Size / 2
	for ix = 1, size.X do
		for iz = 1, size.Z do
			local wx = corner.X + (ix - 0.5) * 4
			local wz = corner.Z + (iz - 0.5) * 4
			local dx, dz = wx - cx, wz - cz
			local d = math.sqrt(dx * dx + dz * dz)
			local rt = radiusAt(math.atan2(dz, dx))
			if d < rt + 5 then
				-- Steep-ish bank so the water reaches the shoreline instead of thinning out.
				local target = if d < rt then L - 0.7 - (DEPTH - 0.7) * (1 - (d / rt) ^ 2) ^ 0.5 else L - 0.7 + 1.2 * ((d - rt) / 5)
				for iy = 1, size.Y do
					local y0 = corner.Y + (iy - 1) * 4
					local occ = occs[ix][iy][iz]
					if occ > 0 then
						local cap = math.clamp((target - y0) / 4, 0, 1)
						if cap < occ then
							occs[ix][iy][iz] = cap
							if cap <= 0 then
								mats[ix][iy][iz] = Enum.Material.Air
							end
						end
						if occs[ix][iy][iz] > 0 and y0 + 4 > target - 4 and y0 < target + 2 then
							mats[ix][iy][iz] = Enum.Material.Mud
						end
					end
				end
			end
		end
	end
	Terrain:WriteVoxels(region, 4, mats, occs)

	local model = Instance.new("Model")
	model.Name = `Pond_{spec.Name}`
	model:SetAttribute("Level", L)
	model:SetAttribute("Radius", rmax)
	CollectionService:AddTag(model, "ArenaPond")

	local up = CFrame.Angles(0, 0, math.rad(90)) -- cylinder axis (X) points up
	local discR = rmax + 1.5
	local surface = Instance.new("Part")
	surface.Name = "Surface"
	surface.Shape = Enum.PartType.Cylinder
	surface.Size = Vector3.new(0.2, discR * 2, discR * 2)
	surface.CFrame = CFrame.new(cx, L, cz) * up
	surface.Material = Enum.Material.SmoothPlastic -- Glass read too bright and saturated at night
	surface.Color = Color3.fromRGB(12, 32, 40)
	surface.Transparency = 0.18
	surface.Reflectance = 0.28
	solid(surface)
	surface.Parent = model
	local caustics = Instance.new("Texture")
	caustics.Name = "Caustics"
	caustics.Texture = TEX_CAUSTICS
	caustics.Face = Enum.NormalId.Right
	caustics.StudsPerTileU = 17
	caustics.StudsPerTileV = 17
	caustics.Color3 = Color3.fromRGB(95, 150, 165)
	caustics.Transparency = 0.72
	caustics.Parent = surface
	local swell = Instance.new("Texture")
	swell.Name = "Swell"
	swell.Texture = TEX_SWELL
	swell.Face = Enum.NormalId.Right
	swell.StudsPerTileU = 29
	swell.StudsPerTileV = 29
	swell.Color3 = Color3.fromRGB(55, 85, 95)
	swell.Transparency = 0.55
	swell.Parent = surface
	CollectionService:AddTag(surface, "AnimatedWater")

	-- Volume: stacked murk layers. Where the bed is shallow it cuts through the lower layers,
	-- so the shore reads light and the middle reads deep.
	for layer = 1, 3 do
		local depth = layer * (DEPTH / 3.2)
		local murk = Instance.new("Part")
		murk.Name = `Murk{layer}`
		murk.Shape = Enum.PartType.Cylinder
		murk.Size = Vector3.new(0.15, (discR - 0.5) * 2, (discR - 0.5) * 2)
		murk.CFrame = CFrame.new(cx, L - depth, cz) * up
		murk.Material = Enum.Material.SmoothPlastic
		murk.Color = Color3.fromRGB(10, 36 - layer * 6, 44 - layer * 6)
		murk.Transparency = 0.5 + 0.08 * (3 - layer)
		solid(murk)
		murk.Parent = model
	end

	-- Ambient ripples drifting across the surface.
	local rippleArea = Instance.new("Part")
	rippleArea.Name = "RippleArea"
	rippleArea.Size = Vector3.new(spec.R * 1.3, 0.1, spec.R * 1.3)
	rippleArea.CFrame = CFrame.new(cx, L + 0.08, cz)
	rippleArea.Transparency = 1
	solid(rippleArea)
	rippleArea.Parent = model
	local ripples = Instance.new("ParticleEmitter")
	ripples.Name = "Ripples"
	ripples.Texture = TEX_RING
	ripples.EmissionDirection = Enum.NormalId.Top
	ripples.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	ripples.Speed = NumberRange.new(0.01)
	ripples.Lifetime = NumberRange.new(2.2, 3.2)
	ripples.Rate = math.max(1, spec.R / 8)
	ripples.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 5) })
	ripples.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.55), NumberSequenceKeypoint.new(1, 1) })
	ripples.Color = ColorSequence.new(Color3.fromRGB(170, 225, 235))
	ripples.LightEmission = 0.25
	ripples.LightInfluence = 0.6
	ripples.Parent = rippleArea

	model.Parent = pondFolder
	table.insert(pondsBuilt, { X = cx, Z = cz, R = rmax + 2, L = L })

	-- Reeds on the bank.
	local plant = workspace.ArenaGeometry.GreenHillDecor:FindFirstChild("GH_SwampPlant_33")
		or workspace.ArenaGeometry.GreenHillDecor:FindFirstChildWhichIsA("MeshPart")
	local reeds = 0
	for k = 1, 14 do
		local t = rng:NextNumber(0, math.pi * 2)
		local r = radiusAt(t) + rng:NextNumber(-0.5, 2.5)
		local x, z = cx + math.cos(t) * r, cz + math.sin(t) * r
		local h = groundAt(x, z)
		if plant and h and h > L - 0.6 and h < L + 2.5 and isClear(x, z, 2) then
			local reed = plant:Clone()
			reed.Name = "Reed"
			local s = rng:NextNumber(0.32, 0.55)
			reed.Size = plant.Size * s
			reed.CFrame = CFrame.new(x, h + reed.Size.Y * 0.42, z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
			reed.Color = Color3.fromRGB(46, 70, 38):Lerp(Color3.fromRGB(70, 82, 44), rng:NextNumber())
			for _, child in reed:GetChildren() do
				child:Destroy()
			end
			solid(reed)
			reed.Parent = model
			reeds += 1
		end
	end
	return string.format("%s L=%.1f rim=%.1f floor=%.1f reeds=%d", spec.Name, L, rimMin, floorMin, reeds)
end

local report = {}
for i, spec in PONDS do
	table.insert(report, buildPond(spec, i))
	task.wait()
end

local function inPond(x: number, z: number, pad: number): boolean
	for _, p in pondsBuilt do
		if (Vector2.new(x - p.X, z - p.Z)).Magnitude < p.R + pad then
			return true
		end
	end
	return false
end

--------------------------------------------------------------------------------
-- Grass blades: patches of LeafyGrass become Grass (terrain decoration only grows on Grass).
--------------------------------------------------------------------------------
Terrain.Decoration = true
Terrain:SetMaterialColor(Enum.Material.Grass, Color3.fromRGB(46, 68, 42))
local noiseSeed = 4.37
local patches = 0
for gx = -352, 320, 32 do
	for gz = -352, 320, 32 do
		local n = math.noise(gx / 120 + noiseSeed, gz / 120 - noiseSeed)
		if n > -0.12 then
			local region = Region3.new(Vector3.new(gx, -40, gz), Vector3.new(gx + 32, 80, gz + 32)):ExpandToGrid(4)
			Terrain:ReplaceMaterial(region, 4, Enum.Material.LeafyGrass, Enum.Material.Grass)
			patches += 1
		end
	end
	task.wait()
end
table.insert(report, `grass patches {patches}`)

--------------------------------------------------------------------------------
-- Ferns, bushes, pebble clusters
--------------------------------------------------------------------------------
local decor = workspace.ArenaGeometry.GreenHillDecor
local plantTemplates = {}
for _, name in { "GH_Fern_9", "GH_Bush_17", "GH_SwampPlant_33" } do
	local t = decor:FindFirstChild(name)
	if t and t:IsA("MeshPart") then
		table.insert(plantTemplates, t)
	end
end

local function placeable(x: number, z: number, pad: number): (boolean, number?, Vector3?)
	if Vector2.new(x, z).Magnitude > ARENA_RADIUS or not isClear(x, z, pad) or inPond(x, z, pad) then
		return false
	end
	local ok, hit = firstHitIsTerrain(x, z)
	if not ok or hit == nil then
		return false
	end
	local m = hit.Material
	if m ~= Enum.Material.Grass and m ~= Enum.Material.LeafyGrass and m ~= Enum.Material.Ground and m ~= Enum.Material.Mud then
		return false
	end
	if hit.Normal.Y < 0.86 then
		return false
	end
	return true, hit.Position.Y, hit.Normal
end

local rng = Random.new(77)
local plants = 0
for i = 1, 260 do
	local x, z = rng:NextNumber(-ARENA_RADIUS, ARENA_RADIUS), rng:NextNumber(-ARENA_RADIUS, ARENA_RADIUS)
	local ok, y = placeable(x, z, 3)
	if ok and #plantTemplates > 0 then
		local template = plantTemplates[rng:NextInteger(1, #plantTemplates)]
		local p = template:Clone()
		p.Name = "Plant"
		for _, child in p:GetChildren() do
			child:Destroy()
		end
		local s = rng:NextNumber(0.3, 0.62)
		p.Size = template.Size * s
		p.CFrame = CFrame.new(x, y + p.Size.Y * 0.4, z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
		solid(p)
		p.Parent = greenFolder
		plants += 1
	end
	if i % 40 == 0 then
		task.wait()
	end
end
table.insert(report, `plants {plants}`)

local stoneColors = {
	Color3.fromRGB(92, 94, 100),
	Color3.fromRGB(78, 76, 80),
	Color3.fromRGB(108, 104, 98),
	Color3.fromRGB(66, 70, 76),
}
local pebbles = 0
for i = 1, 240 do
	local x, z = rng:NextNumber(-ARENA_RADIUS, ARENA_RADIUS), rng:NextNumber(-ARENA_RADIUS, ARENA_RADIUS)
	local ok, _, normal = placeable(x, z, 2)
	if ok then
		local count = rng:NextInteger(3, 7)
		for _ = 1, count do
			local px, pz = x + rng:NextNumber(-2.6, 2.6), z + rng:NextNumber(-2.6, 2.6)
			local ok2, py = placeable(px, pz, 1)
			if ok2 then
				local stone = Instance.new("Part")
				stone.Name = "Pebble"
				local w = rng:NextNumber(0.35, 1.5)
				stone.Size = Vector3.new(w, w * rng:NextNumber(0.35, 0.7), w * rng:NextNumber(0.6, 1.1))
				stone.Material = if rng:NextNumber() < 0.6 then Enum.Material.Slate else Enum.Material.Rock
				stone.Color = stoneColors[rng:NextInteger(1, #stoneColors)]
				local mesh = Instance.new("SpecialMesh")
				mesh.MeshType = if rng:NextNumber() < 0.75 then Enum.MeshType.Sphere else Enum.MeshType.Brick
				mesh.Parent = stone
				local tilt = CFrame.Angles(rng:NextNumber(-0.25, 0.25), rng:NextNumber(0, 6.28), rng:NextNumber(-0.25, 0.25))
				stone.CFrame = CFrame.new(px, py + stone.Size.Y * 0.25, pz) * tilt
				solid(stone)
				stone.Parent = pebbleFolder
				pebbles += 1
			end
		end
	end
	if i % 40 == 0 then
		task.wait()
	end
end
table.insert(report, `pebbles {pebbles}`)

root.Parent = workspace
return table.concat(report, "\n")
