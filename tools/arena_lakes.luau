--!strict
-- Edit-time tool for the ARENA place (run in Studio Edit mode, e.g. through execute_luau or the command bar).
-- Floods the two deep hollows by the west wall with terrain water, up to ground level:
--   West pit under the plank bridge by Loop_SW  -> surface at y 8
--   Bowl by Spring_Cliff_1                       -> surface at y 6
-- For each one it flood-fills 4-stud columns outward from the lowest point while the ground
-- (raycast against terrain) stays below the level, then writes LiquidOccupancy into those
-- columns plus a one-column border, so the water meets the banks without a gap. Solid terrain
-- is left as it is. Levels were chosen as the highest that stays inside the hollow (0.5 higher
-- spills onto the surrounding fields). Rerunning is safe: water only ever goes up to the level.
-- WaterController handles being under water (muffled sound, murky screen, slower movement).

local Terrain = workspace.Terrain

local LAKES = {
	{ name = "WestPit", seed = Vector3.new(-262, 0, 175), level = 8.0, min = Vector2.new(-380, 100), max = Vector2.new(-180, 260) },
	{ name = "SpringBowl", seed = Vector3.new(-340, 0, -140), level = 6.0, min = Vector2.new(-392, -230), max = Vector2.new(-260, -70) },
}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = { Terrain, workspace:FindFirstChild("Baseplate") :: Instance }
rayParams.IgnoreWater = true

local report = {}
for _, lake in LAKES do
	local region = Region3.new(Vector3.new(lake.min.X, -24, lake.min.Y), Vector3.new(lake.max.X, 40, lake.max.Y)):ExpandToGrid(4)
	local base = region.CFrame.Position - region.Size / 2
	local sx, sz = math.round(region.Size.X / 4), math.round(region.Size.Z / 4)

	-- Ground height at the middle of each column.
	local ground: { { number } } = {}
	for i = 1, sx do
		ground[i] = {}
		for k = 1, sz do
			local x, z = base.X + (i - 0.5) * 4, base.Z + (k - 0.5) * 4
			local hit = workspace:Raycast(Vector3.new(x, 200, z), Vector3.new(0, -400, 0), rayParams)
			ground[i][k] = if hit then hit.Position.Y else -100
		end
	end

	-- Lowest column near the seed, then flood outward below the level.
	local si, sk = math.floor((lake.seed.X - base.X) / 4) + 1, math.floor((lake.seed.Z - base.Z) / 4) + 1
	local bi, bk, low = si, sk, math.huge
	for a = -5, 5 do
		for b = -5, 5 do
			local row = ground[si + a]
			local h = row and row[sk + b]
			if h and h < low then
				bi, bk, low = si + a, sk + b, h
			end
		end
	end
	local mask: { [number]: boolean } = { [bi * 10000 + bk] = true }
	local queue = { { bi, bk } }
	local columns = 0
	while #queue > 0 do
		local cell = table.remove(queue) :: { number }
		columns += 1
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local a, b = cell[1] + d[1], cell[2] + d[2]
			if a >= 1 and b >= 1 and a <= sx and b <= sz and not mask[a * 10000 + b] and ground[a][b] < lake.level then
				mask[a * 10000 + b] = true
				table.insert(queue, { a, b })
			end
		end
	end

	local channels = Terrain:ReadVoxelChannels(region, 4, { "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" })
	local liquid = channels.LiquidOccupancy
	local sy = #liquid[1]
	for i = 1, sx do
		for k = 1, sz do
			local near = false
			for a = -1, 1 do
				for b = -1, 1 do
					if mask[(i + a) * 10000 + (k + b)] then
						near = true
					end
				end
			end
			if near then
				for j = 1, sy do
					local fill = math.clamp((lake.level - (base.Y + (j - 1) * 4)) / 4, 0, 1)
					liquid[i][j][k] = math.max(liquid[i][j][k], fill)
				end
			end
		end
	end
	Terrain:WriteVoxelChannels(region, 4, {
		SolidMaterial = channels.SolidMaterial,
		SolidOccupancy = channels.SolidOccupancy,
		LiquidOccupancy = liquid,
	})
	table.insert(report, `{lake.name}: {columns} columns at y {lake.level}`)
end

-- Night water to match the ponds.
Terrain.WaterColor = Color3.fromRGB(16, 48, 56)
Terrain.WaterTransparency = 0.5
Terrain.WaterReflectance = 0.65
Terrain.WaterWaveSize = 0.12
Terrain.WaterWaveSpeed = 7

-- A ring spawn sat on the bowl floor; it floats above the water now.
local ring = workspace:FindFirstChild("RingSpawns") and workspace.RingSpawns:FindFirstChild("RingSpawn34")
if ring and ring:IsA("BasePart") and ring.Position.Y < 8 then
	ring.Position = Vector3.new(ring.Position.X, 8.5, ring.Position.Z)
end

return table.concat(report, "\n")
