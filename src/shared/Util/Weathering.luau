--!strict
--[[
	Weathering: grounds props in the world so they look like they belong there.

	A grime band (a Texture with a ragged dark gradient) is laid on the four side faces of
	each upright block that stands on the ground, from the ground line up: dirt and moss on
	stone, rot on wood, a faint rust on metal. It reads as the soft shading where an object
	meets the ground, on every device (the engine's own ambient occlusion only renders on
	capable hardware).

	Used by the lobby island builder at runtime and by tools/arena_grounding.luau, which bakes
	it into the arena place. Calling it again on the same part replaces the old band.
]]

local Weathering = {}

-- tools/images/make_grounding.py: white, only the bottom 1/8 of the tile is filled.
Weathering.GrimeImage = "rbxassetid://90021650421126"
Weathering.TextureName = "Grime"
local BAND_SHARE = 1 / 8

type Tint = { Color: Color3, Transparency: number }

local STONE: Tint = { Color = Color3.fromRGB(30, 36, 26), Transparency = 0.12 }
local WOOD: Tint = { Color = Color3.fromRGB(34, 24, 18), Transparency = 0.15 }
local METAL: Tint = { Color = Color3.fromRGB(44, 32, 24), Transparency = 0.4 }
local PLAIN: Tint = { Color = Color3.fromRGB(20, 18, 22), Transparency = 0.3 }

local TINTS: { [Enum.Material]: Tint } = {
	[Enum.Material.Rock] = STONE,
	[Enum.Material.Slate] = STONE,
	[Enum.Material.Basalt] = STONE,
	[Enum.Material.Cobblestone] = STONE,
	[Enum.Material.Concrete] = STONE,
	[Enum.Material.Brick] = STONE,
	[Enum.Material.Granite] = STONE,
	[Enum.Material.Limestone] = STONE,
	[Enum.Material.Sandstone] = STONE,
	[Enum.Material.Marble] = STONE,
	[Enum.Material.Pebble] = STONE,
	[Enum.Material.Wood] = WOOD,
	[Enum.Material.WoodPlanks] = WOOD,
	[Enum.Material.Metal] = METAL,
	[Enum.Material.DiamondPlate] = METAL,
	[Enum.Material.CorrodedMetal] = METAL,
	[Enum.Material.SmoothPlastic] = PLAIN,
	[Enum.Material.Plastic] = PLAIN,
}

local SIDE_FACES = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }

local MIN_HEIGHT = 1.6 -- shorter blocks get no band
local MAX_GAP = 1.5 -- a block this far over the ground is floating, not standing

export type Options = {
	Ignore: { Instance }?, -- extra instances the ground ray should pass through
	MaxGap: number?,
}

-- The ground under a part, or nil if it isn't standing on anything.
local function groundUnder(part: BasePart, options: Options?): number?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { part }
	if options ~= nil and options.Ignore ~= nil then
		for _, item in options.Ignore do
			table.insert(ignore, item)
		end
	end
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	local half = part.Size.Y * 0.5
	local hit = workspace:Raycast(part.Position, Vector3.new(0, -(half + MAX_GAP + 0.5), 0), params)
	if hit == nil then
		return nil
	end
	local bottom = part.Position.Y - half
	local gap = bottom - hit.Position.Y
	local maxGap = if options ~= nil and options.MaxGap ~= nil then options.MaxGap else MAX_GAP
	if gap > maxGap then
		return nil
	end
	return math.max(hit.Position.Y, bottom)
end

function Weathering.CanWeather(part: BasePart): boolean
	if part.ClassName ~= "Part" then
		return false -- wedges, meshes, unions: faces don't map to a vertical V axis
	end
	local shape = (part :: Part).Shape
	if shape ~= Enum.PartType.Block then
		return false
	end
	if part.Transparency > 0.5 or TINTS[part.Material] == nil then
		return false
	end
	local size = part.Size
	if size.Y < MIN_HEIGHT then
		return false
	end
	local thin = math.min(size.X, size.Z)
	if thin < 0.5 then
		return false -- screens, mirrors, panels
	end
	if thin >= 8 and size.Y <= thin * 0.5 then
		return false -- floor tiles, slabs and stages: their sides are the floor's edge
	end
	return part.CFrame.UpVector.Y > 0.97 -- upright only
end

function Weathering.Clear(part: BasePart)
	for _, child in part:GetChildren() do
		if child:IsA("Texture") and child.Name == Weathering.TextureName then
			child:Destroy()
		end
	end
end

-- Adds the grime band to one part. Returns true if it was applied.
function Weathering.Apply(part: BasePart, options: Options?): boolean
	Weathering.Clear(part)
	if not Weathering.CanWeather(part) then
		return false
	end
	local groundY = groundUnder(part, options)
	if groundY == nil then
		return false
	end

	local height = part.Size.Y
	local sunk = math.clamp(groundY - (part.Position.Y - height * 0.5), 0, height)
	local visible = height - sunk
	if visible < MIN_HEIGHT * 0.75 then
		return false
	end
	local band = math.clamp(visible * 0.4, 1.2, 4.5)
	-- One tile is 8 bands tall and must be taller than the visible face, or the next tile's
	-- band would show further up.
	local tile = math.max(band / BAND_SHARE, visible + 0.5)
	local tint = TINTS[part.Material]
	for _, face in SIDE_FACES do
		local texture = Instance.new("Texture")
		texture.Name = Weathering.TextureName
		texture.Texture = Weathering.GrimeImage
		texture.Face = face
		texture.Color3 = tint.Color
		texture.Transparency = tint.Transparency
		texture.StudsPerTileU = 8
		texture.StudsPerTileV = tile
		-- Puts the bottom of the image on the ground line (tiles run down from the top edge).
		texture.OffsetStudsV = tile - height + sunk
		texture.OffsetStudsU = (part.Position.X + part.Position.Z) % 8
		texture.Parent = part
	end
	return true
end

-- Weathers every eligible part under a container. Returns how many got a band.
function Weathering.ApplyAll(container: Instance, options: Options?): number
	local count = 0
	for _, item in container:GetDescendants() do
		if item:IsA("BasePart") and Weathering.Apply(item, options) then
			count += 1
		end
	end
	return count
end

return Weathering
