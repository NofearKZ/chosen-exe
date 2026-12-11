--!strict
--[[
	TransformCutscene (client)
	Hero transformation cutscene for the Chosen's own screen (heroes listed in
	GameConfigs.Super.TransformCutscenes, e.g. Overdrive). The server lengthens the
	transform for these heroes and the Chosen is invulnerable through it; the hero's
	Super track starts together with the cutscene (AudioVFXController), so the shots and
	the caption cards line up with the music.

	Shots, as a share of the whole cutscene (curl + reveal):
	  0.00-0.30  low orbit, looking up at the rising Chosen
	  0.30-0.55  slow push-in on the face
	  0.55-0.82  rising spiral overhead
	  0.82-1.00  pull back wide with a widening lens (the morph swap lands here)
	Letterbox bars frame the shots. Each caption is a hard cut to a black card where the
	line is typed out live (block cursor) between its At and Until times; a Glitch card is
	red, shakes and tears. The clock follows the theme's real playback position when it is
	playing, so the cards stay on the beat even if the track started a little late. When
	the last card ends the camera goes straight back to gameplay.
]]

local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local UI = require(script.Parent.Parent.Util.UI)
local SettingsController = require(script.Parent.SettingsController)

local player = Players.LocalPlayer

local RENDER_STEP_NAME = "ChosenTransformCutscene"
local BAR_HEIGHT = 0.12 -- letterbox bar, share of the screen height
local TYPE_SECONDS_PER_CHAR = 0.045
local TYPE_MAX_SHARE = 0.6 -- typing never takes more than this share of a card
local MUSIC_SYNC_TOLERANCE = 0.75 -- trust the track clock only this close to the wall clock
local GLITCH_GLYPHS = { "#", "%", "@", "!", "/", "\\", "<", ">", "_", "?" }

local TEXT_COLOR = Color3.fromRGB(236, 240, 246)
local GLITCH_COLOR = Color3.fromRGB(255, 34, 46)

type Caption = GameConfigs.CutsceneCaption

local TransformCutscene = {}

local playing = false

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end

local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- Camera CFrame and FOV for normalized time `u` around the focus point.
local function shotAt(u: number, focus: Vector3, forward: Vector3): (CFrame, number)
	local right = forward:Cross(Vector3.yAxis).Unit
	local function around(angle: number, radius: number, height: number): Vector3
		local dir = forward * math.cos(angle) + right * math.sin(angle)
		return focus + dir * radius + Vector3.new(0, height, 0)
	end
	if u < 0.30 then
		local t = smooth(u / 0.30)
		local pos = around(lerp(-0.9, 0.5, t), 11, lerp(-4.5, -3, t))
		return CFrame.lookAt(pos, focus + Vector3.new(0, 0.6, 0)), 56
	elseif u < 0.55 then
		local t = smooth((u - 0.30) / 0.25)
		local pos = around(0, lerp(8, 3.6, t), lerp(0.6, 0.3, t))
		return CFrame.lookAt(pos, focus + Vector3.new(0, 0.4, 0)), lerp(50, 44, t)
	elseif u < 0.82 then
		local t = smooth((u - 0.55) / 0.27)
		local pos = around(lerp(0.4, 0.4 + math.pi * 1.4, t), lerp(9, 6, t), lerp(5, 10, t))
		return CFrame.lookAt(pos, focus), lerp(52, 58, t)
	end
	local t = smooth((u - 0.82) / 0.18)
	local pos = around(math.pi + 0.35, lerp(7, 16, t), lerp(2.5, 4, t))
	return CFrame.lookAt(pos, focus + Vector3.new(0, 1, 0)), lerp(58, 82, t)
end

type Overlay = {
	Gui: ScreenGui,
	Top: Frame,
	Bottom: Frame,
	Title: TextLabel,
	Card: Frame,
	CardText: TextLabel,
	GhostA: TextLabel,
	GhostB: TextLabel,
	Tears: { Frame },
}

local function makeOverlay(heroName: string): Overlay
	local gui = UI.screen("TransformCutsceneGui", 60)
	gui.IgnoreGuiInset = true
	local function bar(anchorY: number): Frame
		return UI.apply(Instance.new("Frame"), {
			AnchorPoint = Vector2.new(0, anchorY),
			Position = UDim2.fromScale(0, anchorY),
			Size = UDim2.fromScale(1, 0),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
			ZIndex = 60,
			Parent = gui,
		}) :: Frame
	end
	local top = bar(0)
	local bottom = bar(1)
	local title = UI.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 0, 60),
		Text = `{string.upper(heroName)} // SUPER FORM`,
		TextSize = 44,
		Font = UI.FontMono,
		TextColor3 = Color3.fromRGB(255, 214, 90),
		TextStrokeTransparency = 0.2,
		TextTransparency = 1,
		ZIndex = 61,
		Parent = gui,
	})

	-- Black caption card over everything (hard cut, no fade).
	local card = UI.apply(Instance.new("Frame"), {
		Name = "CaptionCard",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 70,
		Parent = gui,
	}) :: Frame
	local function cardLabel(name: string, color: Color3, z: number): TextLabel
		local label = UI.label({
			Name = name,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0.92, 0, 0, 70),
			Text = "",
			TextSize = 40,
			Font = UI.FontMono,
			TextColor3 = color,
			TextStrokeTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = z,
			Parent = card,
		})
		label.TextScaled = false
		label.TextWrapped = true
		return label
	end
	local ghostA = cardLabel("GhostA", Color3.fromRGB(40, 230, 255), 71)
	local ghostB = cardLabel("GhostB", Color3.fromRGB(255, 40, 200), 71)
	local cardText = cardLabel("Line", TEXT_COLOR, 72)
	local tears = {}
	for i = 1, 5 do
		tears[i] = UI.apply(Instance.new("Frame"), {
			Name = "Tear",
			BorderSizePixel = 0,
			BackgroundColor3 = GLITCH_COLOR,
			Visible = false,
			ZIndex = 73,
			Parent = card,
		}) :: Frame
	end
	return {
		Gui = gui,
		Top = top,
		Bottom = bottom,
		Title = title,
		Card = card,
		CardText = cardText,
		GhostA = ghostA,
		GhostB = ghostB,
		Tears = tears,
	}
end

-- Playback position of the hero theme on a music channel, if it is playing.
local function themeClock(themeId: string): number?
	if themeId == "" then
		return nil
	end
	for _, name in { "MusicChannelA", "MusicChannelB" } do
		local channel = SoundService:FindFirstChild(name)
		if channel ~= nil and channel:IsA("Sound") and channel.SoundId == themeId and channel.IsPlaying and channel.IsLoaded then
			return channel.TimePosition
		end
	end
	return nil
end

local function captionAt(captions: { Caption }, t: number): Caption?
	for _, caption in captions do
		if t >= caption.At and t < caption.Until then
			return caption
		end
	end
	return nil
end

-- The typed-out part of a card's line at time `t`, and the blinking block cursor.
local function typedText(caption: Caption, t: number): (string, string)
	local window = math.max(0.05, caption.Until - caption.At)
	local length = #caption.Text
	local typeSeconds = math.min(window * TYPE_MAX_SHARE, length * TYPE_SECONDS_PER_CHAR)
	local shown = math.clamp(math.floor((t - caption.At) / math.max(0.01, typeSeconds) * length + 1), 0, length)
	local typing = shown < length
	local cursorOn = typing or (math.floor(t * 6) % 2 == 0)
	return string.sub(caption.Text, 1, shown), (if cursorOn then "█" else " ")
end

-- Replaces a few typed characters with noise glyphs (keeps spaces).
local function corrupt(text: string, rng: Random, chance: number): string
	local out = table.create(#text)
	for i = 1, #text do
		local ch = string.sub(text, i, i)
		if ch ~= " " and rng:NextNumber() < chance then
			ch = GLITCH_GLYPHS[rng:NextInteger(1, #GLITCH_GLYPHS)]
		end
		out[i] = ch
	end
	return table.concat(out)
end

-- Draws the black card for `caption` at track time `t` (nil hides the card).
local function drawCard(overlay: Overlay, caption: Caption?, t: number, rng: Random, calm: boolean)
	local card = overlay.Card
	if caption == nil then
		card.Visible = false
		return
	end
	card.Visible = true
	local typed, cursor = typedText(caption, t)
	local line = typed .. cursor
	local label = overlay.CardText
	if caption.Glitch ~= true then
		label.TextColor3 = TEXT_COLOR
		label.TextSize = 40
		label.Text = line
		label.Position = UDim2.fromScale(0.5, 0.5)
		overlay.GhostA.Visible = false
		overlay.GhostB.Visible = false
		for _, tear in overlay.Tears do
			tear.Visible = false
		end
		return
	end

	-- Glitch card: red, shaking, chromatic ghosts and torn scan bands.
	local intensity = if calm then 0.35 else 1
	local spike = rng:NextNumber() < 0.18 * intensity
	local shake = (if spike then 16 else 5) * intensity
	label.TextColor3 = GLITCH_COLOR
	label.TextSize = 52
	label.Text = if rng:NextNumber() < 0.35 * intensity then corrupt(typed, rng, 0.18) .. cursor else line
	label.Position = UDim2.new(0.5, rng:NextInteger(-shake, shake), 0.5, rng:NextInteger(-shake, shake))
	for index, ghost in { overlay.GhostA, overlay.GhostB } do
		ghost.Visible = rng:NextNumber() < 0.75 * intensity
		ghost.TextSize = 52
		ghost.Text = line
		ghost.TextTransparency = 0.45
		local dir = if index == 1 then -1 else 1
		local split = (if spike then 14 else 4) * intensity
		ghost.Position = label.Position + UDim2.fromOffset(dir * rng:NextInteger(2, math.max(2, math.floor(split))), rng:NextInteger(-2, 2))
	end
	for _, tear in overlay.Tears do
		local on = rng:NextNumber() < (if spike then 0.8 else 0.25) * intensity
		tear.Visible = on
		if on then
			tear.BackgroundColor3 = if rng:NextNumber() < 0.7 then GLITCH_COLOR else Color3.fromRGB(240, 240, 240)
			tear.BackgroundTransparency = rng:NextNumber(0.1, 0.6)
			tear.Position = UDim2.new(rng:NextNumber(-0.1, 0.4), 0, rng:NextNumber(0.3, 0.7), 0)
			tear.Size = UDim2.new(rng:NextNumber(0.3, 0.9), 0, 0, rng:NextInteger(2, 9))
		end
	end
end

-- Plays the cutscene for the local Chosen. `duration` = curl seconds from the server.
function TransformCutscene.Play(heroId: string, duration: number)
	if playing then
		return
	end
	local cutscene = GameConfigs.Super.TransformCutscenes[heroId]
	local camera = workspace.CurrentCamera
	if cutscene == nil or camera == nil then
		return
	end
	playing = true

	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local look = if root ~= nil and root:IsA("BasePart") then root.CFrame.LookVector else camera.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	local forward = if flat.Magnitude > 0.05 then flat.Unit else Vector3.new(0, 0, -1)
	local lastFocus = if root ~= nil and root:IsA("BasePart") then root.Position else camera.Focus.Position

	local heroDef = GameConfigs.SurvivorHeroes[heroId]
	local overlay = makeOverlay(if heroDef ~= nil then heroDef.DisplayName else heroId)
	local barInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(overlay.Top, barInfo, { Size = UDim2.fromScale(1, BAR_HEIGHT) }):Play()
	TweenService:Create(overlay.Bottom, barInfo, { Size = UDim2.fromScale(1, BAR_HEIGHT) }):Play()

	local captions = cutscene.Captions
	local hasCards = #captions > 0
	local total = math.max(0.5, duration + cutscene.RevealSeconds)
	-- With cards, the cutscene ends exactly when the last card ends on the track clock.
	local lastCardEnd = 0
	for _, caption in captions do
		lastCardEnd = math.max(lastCardEnd, caption.Until)
	end
	local endAt = if hasCards then lastCardEnd else total
	local themeId = (GameConfigs.Audio.SuperThemes :: { [string]: string })[heroId] or ""
	local calm = SettingsController.GetBool("ReduceGlitch", false)
	local rng = Random.new()
	local titleShown = false
	local startedAt = os.clock()
	camera.CameraType = Enum.CameraType.Scriptable

	local function finish()
		RunService:UnbindFromRenderStep(RENDER_STEP_NAME)
		local cam = workspace.CurrentCamera
		if cam ~= nil then
			cam.CameraType = Enum.CameraType.Custom
			local char = player.Character
			local humanoid = if char then char:FindFirstChildOfClass("Humanoid") else nil
			if humanoid ~= nil then
				cam.CameraSubject = humanoid
			end
		end
		if hasCards then
			-- Straight from the last card into gameplay.
			overlay.Gui:Destroy()
		else
			-- Keep the bars a moment over the reveal, then clear them.
			task.delay(0.7, function()
				local outInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				TweenService:Create(overlay.Top, outInfo, { Size = UDim2.fromScale(1, 0) }):Play()
				TweenService:Create(overlay.Bottom, outInfo, { Size = UDim2.fromScale(1, 0) }):Play()
				TweenService:Create(overlay.Title, outInfo, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
				task.delay(0.35, function()
					overlay.Gui:Destroy()
				end)
			end)
		end
		playing = false
	end

	RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 2, function()
		local elapsed = os.clock() - startedAt
		-- Track time: the theme's playback position when it is close to the wall clock.
		local t = elapsed
		local music = themeClock(themeId)
		if music ~= nil and math.abs(music - elapsed) <= MUSIC_SYNC_TOLERANCE then
			t = music
		end
		local u = t / math.max(total, endAt)
		-- Stop at the end, or early if the transform was cancelled or we left the match.
		-- A normal finish (the server hands control back, IsSuper set) waits for the last
		-- card when the track runs a little behind; never longer than one extra second.
		local transforming = player:GetAttribute("SuperTransforming") == true
		local cancelled = not transforming and player:GetAttribute("IsSuper") ~= true
		local overdue = elapsed > endAt + 1
		if t >= endAt or player:GetAttribute("InMatch") ~= true or cancelled or overdue or (not transforming and not hasCards) then
			if elapsed > 0.3 then
				finish()
				return
			end
		end
		local char = player.Character
		local r = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if r ~= nil and r:IsA("BasePart") then
			lastFocus = r.Position + Vector3.new(0, 1.6, 0)
		end
		local cam = workspace.CurrentCamera
		if cam ~= nil then
			if cam.CameraType ~= Enum.CameraType.Scriptable then
				cam.CameraType = Enum.CameraType.Scriptable
			end
			local cf, fov = shotAt(math.clamp(u, 0, 1), lastFocus, forward)
			cam.CFrame = cf
			cam.FieldOfView = fov
		end

		drawCard(overlay, captionAt(captions, t), t, rng, calm)
		-- Heroes without caption cards get the title card over the wide shot.
		if not hasCards and not titleShown and u >= 0.82 then
			titleShown = true
			overlay.Title.TextTransparency = 1
			TweenService:Create(overlay.Title, TweenInfo.new(0.25), { TextTransparency = 0 }):Play()
		end
	end)
end

-- Loads the cutscene heroes' themes ahead of time, so the track (and the cards timed to
-- it) starts the moment the transform does.
task.spawn(function()
	local ids = {}
	for heroId in GameConfigs.Super.TransformCutscenes do
		local theme = (GameConfigs.Audio.SuperThemes :: { [string]: string })[heroId]
		if type(theme) == "string" and theme ~= "" then
			local sound = Instance.new("Sound")
			sound.SoundId = theme
			table.insert(ids, sound)
		end
	end
	if #ids > 0 then
		pcall(function()
			ContentProvider:PreloadAsync(ids)
		end)
	end
end)

function TransformCutscene.IsPlaying(): boolean
	return playing
end

return TransformCutscene
