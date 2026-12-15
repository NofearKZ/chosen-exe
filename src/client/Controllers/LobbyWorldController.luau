--!strict
--[[
	LobbyWorldController (client)
	Brings the "Red Eclipse" lobby island (built by the server's LobbyIsland) to life.
	Runs only while workspace attribute LobbyMood is "Eclipse".

	  Eclipse      a black sun with a red corona hangs where the sun is (it casts the
	               shadows); the sky's own sun and moon are hidden, stars on.
	  Portal       the giant cartridge's screen crawls with static; its status line can be
	               set by other controllers (SetPortalStatus).
	  Rim          glitch voxels bob and drift off the island's edge.
	  Stations     capsules jiggle in the gacha dome, the wardrobe hologram spins.
	  Silhouette   the EXE figure on the far island vanishes when you stare at it and comes
	               back somewhere else a little later.
	  Glitches     every minute or so the world stutters: voxels jump, a burst of static.
	  Sound        night wind everywhere, static hum near the portal.
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local UI = require(script.Parent.Parent.Util.UI)
local Sfx = require(script.Parent.Parent.Util.Sfx)
local SettingsController = require(script.Parent.SettingsController)

local player = Players.LocalPlayer

local SUN_DISTANCE = 2600
local SUN_SIZE = 1100 -- studs across at SUN_DISTANCE
local STARE_DOT = 0.992
local STARE_SECONDS = 1.6

local LobbyWorldController = {}

type Floater = { Part: BasePart, Base: CFrame, Phase: number, Speed: number, Amp: number, Spin: Vector3 }

local started = false
local running = false
local connections: { RBXScriptConnection } = {}
local floaters: { Floater } = {}
local floaterIndex: { [BasePart]: boolean } = {}
local capsules: { Floater } = {}
local sunPart: Part? = nil
local skyState: { [string]: any }? = nil
local windSound: Sound? = nil
local portalSound: Sound? = nil
local lastStaticStep = 0
local portalStatus = "PRESS PLAY"
local portalStatusColor = Color3.fromRGB(255, 70, 90)

local stareTime = 0
local figureHiddenUntil = 0
local figureVisible = true
local nextGlitchAt = 0
local glitchUntil = 0

local function hub(): Instance?
	return workspace:FindFirstChild(GameConfigs.World.LobbyHub)
end

local function track(connection: RBXScriptConnection)
	table.insert(connections, connection)
end

--------------------------------------------------------------------------------
-- Eclipse sun and sky
--------------------------------------------------------------------------------

local function makeSun(): Part
	local p = Instance.new("Part")
	p.Name = "EclipseSun"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.new(1, 1, 1)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Disc"
	billboard.Size = UDim2.fromScale(SUN_SIZE, SUN_SIZE)
	billboard.LightInfluence = 0
	billboard.Brightness = 3
	billboard.MaxDistance = math.huge
	billboard.Parent = p
	local image = Instance.new("ImageLabel")
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(1, 1)
	image.Image = GameConfigs.Images.EclipseSun
	image.Parent = billboard
	p.Parent = workspace.CurrentCamera
	return p
end

local SKY_FACES = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }

local function eclipseFace(face: string): string
	if face == "SkyboxUp" then
		return GameConfigs.Images.SkyEclipseUp
	elseif face == "SkyboxDn" then
		return GameConfigs.Images.SkyEclipseDown
	end
	return GameConfigs.Images.SkyEclipseSide
end

-- Swaps in the red-horizon skybox and hides the day sun, moon and clouds; restores them all.
local function applySky(on: boolean)
	local sky = Lighting:FindFirstChildOfClass("Sky")
	local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if on then
		if skyState == nil then
			local state: { [string]: any } = { CloudsEnabled = if clouds then clouds.Enabled else nil }
			if sky ~= nil then
				state.CelestialBodiesShown = sky.CelestialBodiesShown
				state.StarCount = sky.StarCount
				for _, face in SKY_FACES do
					state[face] = (sky :: any)[face]
				end
			end
			skyState = state
		end
		if sky ~= nil then
			sky.CelestialBodiesShown = false
			sky.StarCount = 3000
			for _, face in SKY_FACES do
				(sky :: any)[face] = eclipseFace(face)
			end
		end
		if clouds ~= nil then
			clouds.Enabled = false
		end
	elseif skyState ~= nil then
		local state = skyState
		skyState = nil
		if sky ~= nil and state.StarCount ~= nil then
			sky.CelestialBodiesShown = state.CelestialBodiesShown
			sky.StarCount = state.StarCount
			for _, face in SKY_FACES do
				(sky :: any)[face] = state[face]
			end
		end
		if clouds ~= nil and state.CloudsEnabled ~= nil then
			clouds.Enabled = state.CloudsEnabled
		end
	end
end

--------------------------------------------------------------------------------
-- World pieces
--------------------------------------------------------------------------------

local function addFloater(part: BasePart)
	if floaterIndex[part] then
		return
	end
	floaterIndex[part] = true
	table.insert(floaters, {
		Part = part,
		Base = part.CFrame,
		Phase = math.random() * math.pi * 2,
		Speed = 0.4 + math.random() * 0.6,
		Amp = 0.6 + math.random() * 1.6,
		Spin = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 0.3,
	})
end

local function scan()
	local root = hub()
	if root == nil then
		return
	end
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			if d:GetAttribute("GlitchVoxel") == true then
				addFloater(d)
			elseif d:GetAttribute("Capsule") ~= nil and not floaterIndex[d] then
				floaterIndex[d] = true
				table.insert(capsules, { Part = d, Base = d.CFrame, Phase = math.random() * 6, Speed = 1, Amp = 0, Spin = Vector3.zero })
			end
		end
	end
end

local function findFirst(name: string): Instance?
	local root = hub()
	return if root then root:FindFirstChild(name, true) else nil
end

local function setFigureVisible(visible: boolean)
	local figure = findFirst("ExeSilhouette")
	if figure == nil then
		return
	end
	figureVisible = visible
	for _, d in figure:GetDescendants() do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = if visible then 0 else 1
		elseif d:IsA("PointLight") then
			d.Enabled = visible
		end
	end
end

local figureHomePivot: CFrame? = nil

-- Puts the figure back on the far island, a few studs from where it first stood.
local function moveFigure()
	local figure = findFirst("ExeSilhouette")
	if figure == nil or not figure:IsA("Model") then
		return
	end
	if figureHomePivot == nil then
		figureHomePivot = figure:GetPivot()
	end
	local offset = Vector3.new(math.random(-10, 10), 0, math.random(-8, 8))
	figure:PivotTo((figureHomePivot :: CFrame) + offset)
end

local function glitchBurst()
	Sfx.play("AMB_GlitchEvent", 0.6)
	for _, f in floaters do
		if math.random() < 0.35 then
			f.Base = f.Base * CFrame.new(math.random(-4, 4), math.random(-3, 3), math.random(-4, 4))
		end
	end
	glitchUntil = os.clock() + 0.35
	if SettingsController.GetBool("ReduceGlitch", false) then
		return
	end
	local gui = UI.screen("LobbyGlitchGui", 60)
	local static = UI.apply(Instance.new("ImageLabel"), {
		Size = UDim2.fromScale(2, 2),
		BackgroundTransparency = 1,
		Image = GameConfigs.Images.Static,
		ImageTransparency = 0.55,
		ImageColor3 = Color3.fromRGB(255, 120, 140),
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(320, 320),
		Parent = gui,
	})
	task.spawn(function()
		for _ = 1, 6 do
			static.Position = UDim2.fromScale(-math.random(), -math.random())
			task.wait(0.04)
		end
		UI.tween(static, 0.15, { ImageTransparency = 1 })
		task.wait(0.16)
		gui:Destroy()
	end)
end

--------------------------------------------------------------------------------
-- Per frame
--------------------------------------------------------------------------------

local function inLobbyView(): boolean
	return player:GetAttribute("InMainMenu") ~= true and player:GetAttribute("InMatch") ~= true
end

local function updateSounds()
	local wanted = inLobbyView()
	if wanted and windSound == nil then
		windSound = Sfx.loop("AMB_LobbyWind", nil, 1, 2.5)
	elseif not wanted and windSound ~= nil then
		Sfx.fadeOut(windSound, 1)
		windSound = nil
	end
	local screen = findFirst("PortalScreen")
	if wanted and portalSound == nil and screen ~= nil then
		portalSound = Sfx.loop("AMB_PortalStatic", screen, 1.4, 2)
	elseif (not wanted or screen == nil) and portalSound ~= nil then
		Sfx.fadeOut(portalSound, 0.6)
		portalSound = nil
	end
end

local function onRender(dt: number)
	local camera = workspace.CurrentCamera
	if camera == nil then
		return
	end
	local now = os.clock()
	local reduceGlitch = SettingsController.GetBool("ReduceGlitch", false)

	-- Eclipse sun follows the real sun direction (so shadows line up), far from the camera.
	local sun = sunPart
	if sun ~= nil then
		local dir = Lighting:GetSunDirection()
		if dir.Y < 0.05 then
			dir = Vector3.new(dir.X, 0.05, dir.Z).Unit
		end
		sun.CFrame = CFrame.new(camera.CFrame.Position + dir * SUN_DISTANCE)
	end

	-- Glitch voxels.
	local parts: { BasePart } = {}
	local frames: { CFrame } = {}
	local jitter = now < glitchUntil and not reduceGlitch
	for _, f in floaters do
		if f.Part.Parent ~= nil then
			local t = now * f.Speed + f.Phase
			local bob = math.sin(t) * f.Amp
			local cf = f.Base * CFrame.new(0, bob, 0) * CFrame.Angles(f.Spin.X * t, f.Spin.Y * t, f.Spin.Z * t)
			if jitter and math.random() < 0.3 then
				cf = cf * CFrame.new(math.random(-2, 2), 0, math.random(-2, 2))
			end
			table.insert(parts, f.Part)
			table.insert(frames, cf)
		end
	end
	for _, c in capsules do
		if c.Part.Parent ~= nil then
			local wobble = math.sin(now * 2.3 + c.Phase) * 0.06
			table.insert(parts, c.Part)
			table.insert(frames, c.Base * CFrame.new(0, wobble, 0))
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end

	-- Portal static and status line.
	local screen = findFirst("PortalScreen")
	if screen ~= nil then
		local gui = screen:FindFirstChild("PortalGui")
		if gui ~= nil and gui:IsA("SurfaceGui") then
			if not gui.ClipsDescendants then
				gui.ClipsDescendants = true
			end
			local static = gui:FindFirstChild("Static", true)
			-- CRT noise steps at ~12 fps in small hops (per-frame jumps read as a shaking screen).
			if static ~= nil and static:IsA("ImageLabel") and now - lastStaticStep > 0.085 then
				lastStaticStep = now
				static.Position = UDim2.fromScale(-math.random() * 0.4, -math.random() * 0.4)
			end
			local status = gui:FindFirstChild("Status")
			if status ~= nil and status:IsA("TextLabel") then
				status.Text = portalStatus
				status.TextColor3 = portalStatusColor
				status.Visible = (now % 1.2) < 0.85
			end
		end
	end

	-- Wardrobe hologram.
	local holo = findFirst("WardrobeHolo")
	if holo ~= nil and holo:IsA("BasePart") then
		local base = holo:GetAttribute("BaseCFrame")
		if typeof(base) ~= "CFrame" then
			holo:SetAttribute("BaseCFrame", holo.CFrame)
			base = holo.CFrame
		end
		holo.CFrame = (base :: CFrame) * CFrame.Angles(now * 1.4, 0, 0)
		holo.Transparency = 0.62 + math.sin(now * 3) * 0.08
	end

	-- The silhouette: stare at it and it is gone.
	local figure = findFirst("ExeSilhouette")
	if figure ~= nil and figure:IsA("Model") and inLobbyView() then
		if figureHomePivot == nil then
			figureHomePivot = figure:GetPivot()
		end
		if figureVisible then
			local pivot = figure:GetPivot().Position + Vector3.new(0, 9, 0)
			local toFigure = pivot - camera.CFrame.Position
			local looking = toFigure.Magnitude < 900 and camera.CFrame.LookVector:Dot(toFigure.Unit) > STARE_DOT
			stareTime = if looking then stareTime + dt else math.max(0, stareTime - dt * 0.5)
			if stareTime >= STARE_SECONDS then
				stareTime = 0
				setFigureVisible(false)
				figureHiddenUntil = now + 8 + math.random() * 10
				Sfx.play("AMB_GlitchEvent", 0.45, 0.8)
			end
		elseif now >= figureHiddenUntil then
			moveFigure()
			setFigureVisible(true)
		end
	end

	-- Occasional world glitch.
	if now >= nextGlitchAt then
		nextGlitchAt = now + 50 + math.random() * 50
		if inLobbyView() then
			glitchBurst()
		end
	end
end

--------------------------------------------------------------------------------
-- Lifecycle
--------------------------------------------------------------------------------

function LobbyWorldController.SetPortalStatus(text: string, color: Color3?)
	portalStatus = text
	portalStatusColor = color or Color3.fromRGB(255, 70, 90)
end

-- The portal screen mirrors this player's queue state (set by the server Matchmaker).
local function syncPortalFromQueue()
	local state = player:GetAttribute("QueueState")
	if state == "Queued" then
		LobbyWorldController.SetPortalStatus("● REC  SEARCHING", Color3.fromRGB(255, 70, 90))
	elseif state == "MatchFound" or state == "Teleporting" then
		LobbyWorldController.SetPortalStatus("CH 07  LOADING", Color3.fromRGB(120, 255, 170))
	else
		LobbyWorldController.SetPortalStatus("PRESS PLAY", Color3.fromRGB(255, 70, 90))
	end
end

local function begin()
	if running then
		return
	end
	syncPortalFromQueue()
	track(player:GetAttributeChangedSignal("QueueState"):Connect(syncPortalFromQueue))
	running = true
	nextGlitchAt = os.clock() + 40 + math.random() * 30
	sunPart = makeSun()
	applySky(true)
	scan()

	local root = hub()
	if root ~= nil then
		track(root.DescendantAdded:Connect(function(d: Instance)
			if d:IsA("BasePart") and (d:GetAttribute("GlitchVoxel") == true or d:GetAttribute("Capsule") ~= nil) then
				task.defer(scan)
			end
		end))
	end
	track(RunService.RenderStepped:Connect(onRender))
	track(player:GetAttributeChangedSignal("InMainMenu"):Connect(updateSounds))
	track(player:GetAttributeChangedSignal("InMatch"):Connect(updateSounds))
	-- Pieces stream in after the island: rescan and start sounds once they arrive.
	task.spawn(function()
		for _ = 1, 10 do
			task.wait(2)
			if not running then
				return
			end
			scan()
			updateSounds()
		end
	end)
	updateSounds()
end

local function stop()
	if not running then
		return
	end
	running = false
	for _, c in connections do
		c:Disconnect()
	end
	table.clear(connections)
	if sunPart ~= nil then
		sunPart:Destroy()
		sunPart = nil
	end
	applySky(false)
	Sfx.fadeOut(windSound, 0.5)
	Sfx.fadeOut(portalSound, 0.5)
	windSound = nil
	portalSound = nil
	table.clear(floaters)
	table.clear(floaterIndex)
	table.clear(capsules)
end

local function sync()
	if workspace:GetAttribute("LobbyMood") == "Eclipse" then
		begin()
	else
		stop()
	end
end

function LobbyWorldController.Start()
	if started then
		return
	end
	started = true
	sync()
	workspace:GetAttributeChangedSignal("LobbyMood"):Connect(sync)
end

return LobbyWorldController
