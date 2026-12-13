--[[
	Edit-time tool (run once in the ARENA place, Edit mode, then save the place):
	grounds the map's props so they read as part of the terrain.

	1. Grime band at the foot of every upright block that stands on the ground
	   (shared/Util/Weathering).
	2. Worn ground around gameplay objects and big props: the grass under and around their
	   footprint becomes earth (mud at the busy spots: altars, pads, springs, portals).
	3. Tones down the colours that read as foreign plastic: toy-white coils and stripes become
	   steel, the launch lips a warm amber, the ramp planks weathered wood.

	Safe to run again: bands are replaced, colours are fixed values, painting only swaps
	grass for earth.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Weathering = require(ReplicatedStorage.Shared.Util.Weathering)

local terrain = workspace.Terrain

-- 1. Grime bands ---------------------------------------------------------------------
local WEATHER_FOLDERS = {
	"ArenaGeometry",
	"ArenaVerticality",
	"Barriers",
	"ArenaSightlineBlockers",
	"Altars",
	"Portals",
	"Loops",
	"BoostPads",
	"Springs",
}
local banded = 0
for _, name in WEATHER_FOLDERS do
	local folder = workspace:FindFirstChild(name)
	if folder ~= nil then
		banded += Weathering.ApplyAll(folder)
	end
end

-- 2. Worn ground ---------------------------------------------------------------------
local GRASSES = { Enum.Material.Grass, Enum.Material.LeafyGrass }
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = { terrain }

local function paint(cf: CFrame, size: Vector3, pad: number, material: Enum.Material): boolean
	local hit = workspace:Raycast(cf.Position + Vector3.new(0, 30, 0), Vector3.new(0, -80, 0), rayParams)
	if hit == nil then
		return false
	end
	-- axis-aligned footprint of the (possibly rotated) box
	local half = size * 0.5
	local right, look = cf.RightVector, cf.LookVector
	local ex = math.abs(right.X) * half.X + math.abs(look.X) * half.Z + pad
	local ez = math.abs(right.Z) * half.X + math.abs(look.Z) * half.Z + pad
	local y = hit.Position.Y
	local region = Region3.new(
		Vector3.new(cf.Position.X - ex, y - 4, cf.Position.Z - ez),
		Vector3.new(cf.Position.X + ex, y + 3, cf.Position.Z + ez)
	):ExpandToGrid(4)
	for _, grass in GRASSES do
		terrain:ReplaceMaterial(region, 4, grass, material)
	end
	return true
end

local painted = 0
-- busy gameplay spots: mud
for _, name in { "Altars", "BoostPads", "Springs", "Portals" } do
	local folder = workspace:FindFirstChild(name)
	if folder ~= nil then
		for _, item in folder:GetChildren() do
			if item:IsA("Model") then
				local cf, size = item:GetBoundingBox()
				if paint(cf, Vector3.new(size.X, 0, size.Z), 2, Enum.Material.Mud) then
					painted += 1
				end
			elseif item:IsA("BasePart") then
				if paint(item.CFrame, item.Size, 2, Enum.Material.Mud) then
					painted += 1
				end
			end
		end
	end
end
-- props standing on the ground: earth
for _, name in { "Barriers", "ArenaVerticality", "ArenaSightlineBlockers", "Loops", "ArenaGeometry" } do
	local folder = workspace:FindFirstChild(name)
	if folder ~= nil then
		for _, item in folder:GetDescendants() do
			if item:IsA("BasePart") and item:FindFirstChild(Weathering.TextureName) ~= nil then
				if paint(item.CFrame, item.Size, 1.5, Enum.Material.Ground) then
					painted += 1
				end
			end
		end
	end
end

-- 3. Colours that read as foreign plastic -------------------------------------------
local recoloured = 0
local function each(folderName: string, fn: (BasePart) -> ())
	local folder = workspace:FindFirstChild(folderName)
	if folder == nil then
		return
	end
	for _, item in folder:GetDescendants() do
		if item:IsA("BasePart") then
			fn(item)
		end
	end
end

each("Springs", function(p)
	if p.Name:match("^CoilRing") then
		p.Material = Enum.Material.Metal
		p.Color = Color3.fromRGB(132, 136, 146)
		recoloured += 1
	elseif p.Name == "SpringCap" then
		p.Color = Color3.fromRGB(214, 166, 44)
		recoloured += 1
	elseif p.Name == "CapTop" then
		p.Color = Color3.fromRGB(232, 204, 120)
		recoloured += 1
	end
end)
each("BoostPads", function(p)
	if p.Name == "RailStripe" then
		p.Material = Enum.Material.Metal
		p.Color = Color3.fromRGB(190, 190, 186)
		recoloured += 1
	elseif p.Name == "Rail" or p.Name == "RailFront" or p.Name == "RailBack" then
		p.Color = Color3.fromRGB(176, 36, 30)
		recoloured += 1
	end
end)
each("ArenaVerticality", function(p)
	if p.Name == "LaunchLip" then
		p.Color = Color3.fromRGB(156, 86, 34) -- dim amber: a lip marker, not a lamp
		recoloured += 1
	elseif p.Material == Enum.Material.WoodPlanks then
		p.Color = Color3.fromRGB(84, 64, 50)
		recoloured += 1
	end
end)

return string.format("grime bands: %d parts, worn ground: %d spots, recoloured: %d", banded, painted, recoloured)
