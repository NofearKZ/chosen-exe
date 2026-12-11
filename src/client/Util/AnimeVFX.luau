--!strict
--[[
	AnimeVFX (client)
	Plays the anime-style particle effects kept in ReplicatedStorage.AnimeVFX.

	Each effect there is a Model with an invisible "Origin" part (the pivot). Emitters sit on
	Attachments under Origin, or on welded invisible "Box" parts when they emit from a volume.
	Every ParticleEmitter is disabled and carries an "EmitCount" attribute; the Model carries
	"Life" (longest particle lifetime). The effects come from the free Creator Store pack
	13295712552 with its scripts and gore emitters removed, so the place can be edited freely.

	  AnimeVFX.Play(name, at, opts?)    one burst at a CFrame or position
	  AnimeVFX.Attach(name, part, opts?) a looping aura welded to a part; returns a stop function

	opts: Color (re-tints every emitter, keeping white cores), Scale (uniform size),
	      Amount (particle count multiplier), Dark (flat colour, no glow: black reads as
	      black). Low VFX halves the count, and if an effect
	      is missing nothing happens, so callers keep their own simple fallback.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

export type Options = {
	Color: Color3?,
	Scale: number?,
	Amount: number?,
	Dark: boolean?, -- solid, non-glowing colour (for black smoke-like layers)
	Skip: { string }?, -- emitter names to leave out (e.g. a big glow ball)
}

local AnimeVFX = {}

local MAX_LIVE = 28 -- bursts alive at once; older ones are not cut, new ones are skipped
local WHITE = Color3.new(1, 1, 1)
local DARK_TEXTURE = "rbxasset://textures/particles/smoke_main.dds"

local player = Players.LocalPlayer
local liveCount = 0
local liveFolder: Folder? = nil

local function templates(): Instance?
	return ReplicatedStorage:FindFirstChild("AnimeVFX")
end

local function template(name: string): Model?
	local folder = templates()
	local found = if folder then folder:FindFirstChild(name) else nil
	return if found ~= nil and found:IsA("Model") then found else nil
end

local function lowVFX(): boolean
	return player:GetAttribute("Setting_LowVFX") == true
end

local function container(): Folder
	local f = liveFolder
	if f ~= nil and f.Parent ~= nil then
		return f
	end
	local made = Instance.new("Folder")
	made.Name = "AnimeVFXLive"
	made.Parent = workspace
	liveFolder = made
	return made
end

-- Keeps the brightness pattern of the original colours (white-hot cores stay pale) but moves
-- the hue to `color`.
local function tint(sequence: ColorSequence, color: Color3): ColorSequence
	local keys = {}
	for _, k in sequence.Keypoints do
		local v = k.Value
		local lum = (v.R + v.G + v.B) / 3
		local whiteness = math.clamp((math.min(v.R, v.G, v.B) - 0.55) / 0.45, 0, 1) * 0.65
		local shaded = color:Lerp(Color3.new(0, 0, 0), math.clamp(0.6 - lum, 0, 0.45))
		table.insert(keys, ColorSequenceKeypoint.new(k.Time, shaded:Lerp(WHITE, whiteness)))
	end
	return ColorSequence.new(keys)
end

local function prepare(name: string, at: CFrame, opts: Options?): (Model?, { ParticleEmitter })
	local source = template(name)
	if source == nil then
		return nil, {}
	end
	local clone = source:Clone()
	local scale = if opts and opts.Scale then math.clamp(opts.Scale, 0.1, 10) else 1
	if math.abs(scale - 1) > 0.01 then
		clone:ScaleTo(scale)
	end
	clone:PivotTo(at)
	local emitters = {}
	local skip: { [string]: boolean } = {}
	if opts and opts.Skip then
		for _, n in opts.Skip do
			skip[n] = true
		end
	end
	for _, d in clone:GetDescendants() do
		if d:IsA("ParticleEmitter") and skip[d.Name] then
			d:Destroy()
		elseif d:IsA("ParticleEmitter") then
			if opts and opts.Color then
				if opts.Dark then
					-- The pack's textures are drawn on black for additive glow, so a dark layer
					-- swaps to the engine's soft smoke texture, which has real transparency.
					d.Texture = DARK_TEXTURE
					d.Color = ColorSequence.new(opts.Color)
					d.LightEmission = 0
					d.LightInfluence = 0
					d.Brightness = 1
				else
					d.Color = tint(d.Color, opts.Color)
				end
			end
			table.insert(emitters, d)
		end
	end
	return clone, emitters
end

local function toCFrame(at: CFrame | Vector3): CFrame
	if typeof(at) == "Vector3" then
		return CFrame.new(at)
	end
	return at :: CFrame
end

function AnimeVFX.Has(name: string): boolean
	return template(name) ~= nil
end

function AnimeVFX.Play(name: string, at: CFrame | Vector3, opts: Options?): boolean
	if liveCount >= MAX_LIVE then
		return false
	end
	local clone, emitters = prepare(name, toCFrame(at), opts)
	if clone == nil then
		return false
	end
	local amount = (if opts and opts.Amount then opts.Amount else 1) * (if lowVFX() then 0.5 else 1)
	clone.Parent = container()
	for _, e in emitters do
		local base = e:GetAttribute("EmitCount")
		local count = math.max(1, math.round((if type(base) == "number" then base else 1) * amount))
		e:Emit(count)
	end
	liveCount += 1
	local life = clone:GetAttribute("Life")
	task.delay((if type(life) == "number" then life else 1) + 0.25, function()
		liveCount -= 1
		clone:Destroy()
	end)
	return true
end

-- A looping version welded to `part` (auras, charge-ups). Call the returned function to stop it;
-- the particles already alive fade out on their own.
function AnimeVFX.Attach(name: string, part: BasePart, opts: Options?): () -> ()
	local clone, emitters = prepare(name, part.CFrame, opts)
	if clone == nil then
		return function() end
	end
	local origin = clone.PrimaryPart
	for _, d in clone:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
		end
	end
	if origin ~= nil then
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = part
		weld.Part1 = origin
		weld.Parent = origin
	end
	local amount = (if opts and opts.Amount then opts.Amount else 1) * (if lowVFX() then 0.5 else 1)
	for _, e in emitters do
		e.Rate *= amount
		e.Enabled = true
	end
	clone.Parent = part
	local stopped = false
	return function()
		if stopped then
			return
		end
		stopped = true
		for _, e in emitters do
			e.Enabled = false
		end
		local life = clone:GetAttribute("Life")
		task.delay((if type(life) == "number" then life else 1) + 0.25, function()
			clone:Destroy()
		end)
	end
end

return AnimeVFX
