--!strict
--[[
	UI helpers for the client controllers (Broken Cartridge // Cyber-Horror design system).
	Layout-safe primitives with glossy gradients, cyber borders, animated hover feedback,
	and safe-area aware banners.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

export type Props = { [string]: any }

export type CooldownSlotHandle = {
	Root: Frame,
	TitleLabel: TextLabel,
	KeyLabel: TextLabel,
	Sweep: Frame,
	TimerLabel: TextLabel,
	Stroke: UIStroke,
	SetCooldown: (remaining: number, duration: number, title: string?, readyColor: Color3?) -> (),
}

local UI = {}

UI.Colors = {
	Background = Color3.fromRGB(9, 10, 17),
	Panel = Color3.fromRGB(15, 17, 27),
	PanelLight = Color3.fromRGB(24, 28, 44),
	BorderDim = Color3.fromRGB(56, 65, 92),
	AccentCyan = Color3.fromRGB(0, 232, 218),
	AccentCrimson = Color3.fromRGB(238, 36, 68),
	Text = Color3.fromRGB(244, 247, 255),
	TextDim = Color3.fromRGB(148, 158, 182),
	Killer = Color3.fromRGB(235, 38, 62),
	Survivor = Color3.fromRGB(52, 168, 255),
	Chosen = Color3.fromRGB(255, 214, 58),
	Emerald = Color3.fromRGB(42, 238, 138),
	Gold = Color3.fromRGB(255, 206, 48),
	Good = Color3.fromRGB(76, 232, 128),
	Bad = Color3.fromRGB(242, 62, 74),
	Stamina = Color3.fromRGB(252, 218, 68),
}

UI.RarityColors = {
	Common = Color3.fromRGB(172, 182, 198),
	Rare = Color3.fromRGB(60, 188, 255),
	Epic = Color3.fromRGB(186, 78, 255),
	Legendary = Color3.fromRGB(255, 202, 52),
	Mythic = Color3.fromRGB(255, 52, 118),
	Hyper = Color3.fromRGB(80, 255, 236),
}

-- One readable family for all body text (Roboto Mono), the pixel font only for big titles.
UI.Font = Enum.Font.RobotoMono
UI.FontBlack = Enum.Font.RobotoMono
UI.FontRegular = Enum.Font.RobotoMono
UI.FontMono = Enum.Font.RobotoMono
UI.FontArcade = Enum.Font.Arcade -- pixel OSD font: titles and big numbers only
UI.FaceRegular = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Regular)
UI.FaceBold = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)
UI.ArcadeMinSize = 22 -- smaller text stays in Roboto Mono, the pixel font is unreadable below this

-- Sets properties (Parent last) and returns the same instance, keeping its type.
function UI.apply<T>(instance: T, props: Props): T
	local target = instance :: any
	local parent = props.Parent
	for key, value in props do
		if key ~= "Parent" then
			target[key] = value
		end
	end
	if parent ~= nil then
		target.Parent = parent
	end
	return instance
end

function UI.getPlayerGui(): PlayerGui
	local player = Players.LocalPlayer
	return player:WaitForChild("PlayerGui") :: PlayerGui
end

function UI.screen(name: string, displayOrder: number): ScreenGui
	local existing = UI.getPlayerGui():FindFirstChild(name)
	if existing ~= nil then
		existing:Destroy()
	end
	return UI.apply(Instance.new("ScreenGui"), {
		Name = name,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = displayOrder,
		Parent = UI.getPlayerGui(),
	})
end

function UI.corner(parent: Instance, radius: number?): UICorner
	return UI.apply(Instance.new("UICorner"), { CornerRadius = UDim.new(0, radius or 5), Parent = parent })
end

function UI.stroke(parent: Instance, color: Color3?, thickness: number?, transparency: number?): UIStroke
	return UI.apply(Instance.new("UIStroke"), {
		Color = color or UI.Colors.BorderDim,
		Thickness = thickness or 1.5,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

function UI.tween(
	instance: Instance,
	duration: number,
	props: { [string]: any },
	style: Enum.EasingStyle?,
	direction: Enum.EasingDirection?
): Tween
	local info = TweenInfo.new(
		duration,
		style or Enum.EasingStyle.Quad,
		direction or Enum.EasingDirection.Out
	)
	local t = TweenService:Create(instance, info, props)
	t:Play()
	return t
end

-- Adds a glowing top laser trim inside non-UIListLayout frames for signature cyber-horror framing.
function UI.accentBar(parent: Instance, color: Color3, height: number?, zIndex: number?): Frame
	local bar = UI.apply(Instance.new("Frame"), {
		Name = "AccentLaser",
		Size = UDim2.new(1, 0, 0, height or 2),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = zIndex or 4,
		Parent = parent,
	})
	UI.apply(Instance.new("UIGradient"), {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(205, 210, 220)),
			ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 210, 220)),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.25),
			NumberSequenceKeypoint.new(0.15, 0),
			NumberSequenceKeypoint.new(0.85, 0),
			NumberSequenceKeypoint.new(1, 0.25),
		}),
		Parent = bar,
	})
	return bar
end

function UI.panel(props: Props): Frame
	local frame = UI.apply(Instance.new("Frame"), {
		BackgroundColor3 = UI.Colors.Panel,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
	})
	UI.corner(frame, 6)
	return UI.apply(frame, props)
end

-- Broken Cartridge cyber-glass panel with dual-tone neon stroke & 3-stop obsidian depth (100% UIListLayout-safe).
function UI.glitchPanel(props: Props, accentColor: Color3?): Frame
	local accent = accentColor or UI.Colors.AccentCyan
	local frame = UI.apply(Instance.new("Frame"), {
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
	})
	UI.corner(frame, 6)
	UI.apply(frame, props)
	local stroke = UI.stroke(frame, accent, 1.8, 0.1)
	UI.apply(Instance.new("UIGradient"), {
		Rotation = 125,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(225, 230, 240)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(115, 120, 140)),
		}),
		Parent = stroke,
	})
	UI.apply(Instance.new("UIGradient"), {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 37, 56)),
			ColorSequenceKeypoint.new(0.28, Color3.fromRGB(17, 20, 32)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 11, 18)),
		}),
		Parent = frame,
	})
	return frame
end

function UI.label(props: Props): TextLabel
	local label = UI.apply(Instance.new("TextLabel"), {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = UI.FaceBold,
		TextColor3 = UI.Colors.Text,
		TextSize = 18,
		TextStrokeColor3 = Color3.fromRGB(4, 5, 10),
		TextStrokeTransparency = 0.55,
		Text = "",
	})
	return UI.apply(label, props)
end

-- Interactive cyber button with subtle glossy gradient + smooth hover/press UIScale feedback (UIListLayout-safe).
function UI.button(props: Props): TextButton
	local button = UI.apply(Instance.new("TextButton"), {
		BackgroundColor3 = UI.Colors.PanelLight,
		BorderSizePixel = 0,
		AutoButtonColor = true,
		FontFace = UI.FaceBold,
		TextColor3 = UI.Colors.Text,
		TextSize = 15,
		TextStrokeColor3 = Color3.fromRGB(4, 5, 10),
		TextStrokeTransparency = 0.72,
		Text = "",
	})
	UI.corner(button, 5)
	UI.apply(Instance.new("UIGradient"), {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(224, 228, 238)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(182, 188, 205)),
		}),
		Parent = button,
	})
	local scale = UI.apply(Instance.new("UIScale"), {
		Scale = 1,
		Parent = button,
	})
	button.MouseEnter:Connect(function()
		if button.AutoButtonColor then
			UI.tween(scale, 0.10, { Scale = 1.022 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	end)
	button.MouseLeave:Connect(function()
		UI.tween(scale, 0.12, { Scale = 1.0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	end)
	button.MouseButton1Down:Connect(function()
		if button.AutoButtonColor then
			UI.tween(scale, 0.06, { Scale = 0.975 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	end)
	button.MouseButton1Up:Connect(function()
		if button.AutoButtonColor then
			UI.tween(scale, 0.10, { Scale = 1.015 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	end)
	return UI.apply(button, props)
end

function UI.badge(props: Props, bgColor: Color3?): TextLabel
	local badge = UI.label({
		BackgroundColor3 = bgColor or UI.Colors.PanelLight,
		BackgroundTransparency = 0.06,
		Font = UI.FontMono,
		TextSize = 12,
		TextStrokeTransparency = 0.85,
	})
	UI.corner(badge, 4)
	return UI.apply(badge, props)
end

-- Glossy energy progress bar with recessed border, 3-stop vertical sheen & bright leading edge tip.
function UI.bar(props: Props, fillColor: Color3): (Frame, Frame)
	local background = UI.apply(Instance.new("Frame"), {
		BackgroundColor3 = Color3.fromRGB(8, 9, 15),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	})
	UI.corner(background, 4)
	UI.stroke(background, Color3.fromRGB(48, 56, 82), 1, 0.35)

	local fill = UI.apply(Instance.new("Frame"), {
		Name = "Fill",
		BackgroundColor3 = fillColor,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ClipsDescendants = true,
		Parent = background,
	})
	UI.corner(fill, 4)
	UI.apply(Instance.new("UIGradient"), {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.38, Color3.fromRGB(235, 238, 245)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 170, 185)),
		}),
		Parent = fill,
	})
	-- Subtle glowing spark at the right tip of the bar
	UI.apply(Instance.new("Frame"), {
		Name = "SparkTip",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 3, 1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = fill,
	})
	return UI.apply(background, props), fill
end

-- Cyber-tactical ability slot with top laser strip, keycap pill, and vertical cooldown curtain.
function UI.cooldownSlot(parent: Instance, keyHint: string, title: string, accentColor: Color3): CooldownSlotHandle
	local root = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromOffset(116, 72),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = parent,
	})
	UI.corner(root, 6)
	UI.apply(Instance.new("UIGradient"), {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 33, 52)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 13, 22)),
		}),
		Parent = root,
	})
	local stroke = UI.stroke(root, accentColor, 1.6, 0.12)
	local topRail = UI.apply(Instance.new("Frame"), {
		Name = "TopRail",
		Size = UDim2.new(1, 0, 0, 3),
		BackgroundColor3 = accentColor,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = root,
	})

	local keyLabel = UI.badge({
		Position = UDim2.fromOffset(7, 9),
		Size = UDim2.fromOffset(40, 20),
		Text = keyHint,
		TextSize = 12,
		TextColor3 = UI.Colors.Background,
		ZIndex = 4,
		Parent = root,
	}, accentColor)

	local readyDot = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 14),
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = accentColor,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = root,
	})
	UI.corner(readyDot, 4)

	local titleLabel = UI.label({
		Position = UDim2.fromOffset(7, 34),
		Size = UDim2.new(1, -14, 0, 32),
		Text = title,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 3,
		Parent = root,
	})

	local sweep = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = Color3.fromRGB(4, 5, 10),
		BackgroundTransparency = 0.22,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = root,
	})

	local timerLabel = UI.label({
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 22,
		Font = UI.FontMono,
		TextColor3 = UI.Colors.Text,
		TextStrokeTransparency = 0.25,
		ZIndex = 6,
		Visible = false,
		Parent = root,
	})

	local handle: CooldownSlotHandle = {
		Root = root,
		TitleLabel = titleLabel,
		KeyLabel = keyLabel,
		Sweep = sweep,
		TimerLabel = timerLabel,
		Stroke = stroke,
		SetCooldown = function(remaining: number, duration: number, newTitle: string?, readyColor: Color3?)
			if newTitle ~= nil then
				titleLabel.Text = newTitle
			end
			local activeAccent = readyColor or accentColor
			if remaining > 0.05 then
				local ratio = if duration > 0 then math.clamp(remaining / duration, 0, 1) else 1
				sweep.Size = UDim2.fromScale(1, ratio)
				timerLabel.Visible = true
				timerLabel.Text = string.format("%.1f", remaining)
				stroke.Color = UI.Colors.BorderDim
				topRail.BackgroundColor3 = UI.Colors.BorderDim
				keyLabel.BackgroundColor3 = UI.Colors.BorderDim
				readyDot.Visible = false
			else
				sweep.Size = UDim2.fromScale(1, 0)
				timerLabel.Visible = false
				stroke.Color = activeAccent
				topRail.BackgroundColor3 = activeAccent
				keyLabel.BackgroundColor3 = activeAccent
				readyDot.BackgroundColor3 = activeAccent
				readyDot.Visible = true
			end
		end,
	}
	return handle
end

function UI.list(parent: Instance, padding: number, direction: Enum.FillDirection?): UIListLayout
	return UI.apply(Instance.new("UIListLayout"), {
		Padding = UDim.new(0, padding),
		FillDirection = direction or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Parent = parent,
	})
end

function UI.padding(parent: Instance, pixels: number): UIPadding
	local amount = UDim.new(0, pixels)
	return UI.apply(Instance.new("UIPadding"), {
		PaddingTop = amount,
		PaddingBottom = amount,
		PaddingLeft = amount,
		PaddingRight = amount,
		Parent = parent,
	})
end

-- 1799.4 -> "29:59"
function UI.formatTime(seconds: number): string
	local total = math.max(0, math.ceil(seconds))
	return string.format("%02d:%02d", total // 60, total % 60)
end

-- Cinematic cyber-banner announcement with dark fading ribbon + glowing top/bottom hairlines.
function UI.flash(gui: ScreenGui, text: string, color: Color3, seconds: number, yScale: number?)
	local holder = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, yScale or 0.26),
		Size = UDim2.new(0.68, 0, 0, 52),
		BackgroundColor3 = Color3.fromRGB(8, 9, 16),
		BackgroundTransparency = 0.24,
		BorderSizePixel = 0,
		ZIndex = 20,
		Parent = gui,
	})
	UI.apply(Instance.new("UISizeConstraint"), {
		MinSize = Vector2.new(280, 44),
		MaxSize = Vector2.new(680, 56),
		Parent = holder,
	})
	UI.apply(Instance.new("UIGradient"), {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.14, 0.18),
			NumberSequenceKeypoint.new(0.86, 0.18),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = holder,
	})
	local topLine = UI.accentBar(holder, color, 2, 21)
	local botLine = UI.accentBar(holder, color, 2, 21)
	botLine.AnchorPoint = Vector2.new(0, 1)
	botLine.Position = UDim2.fromScale(0, 1)

	local label = UI.label({
		Size = UDim2.fromScale(1, 1),
		Text = text,
		TextColor3 = color,
		TextSize = 26,
		FontFace = UI.FaceBold,
		TextStrokeColor3 = Color3.fromRGB(4, 5, 10),
		TextStrokeTransparency = 0.15,
		ZIndex = 22,
		Parent = holder,
	})
	local sc = UI.apply(Instance.new("UIScale"), { Scale = 0.88, Parent = holder })
	UI.tween(sc, 0.16, { Scale = 1.0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	local fadeStart = math.max(0.15, seconds - 0.28)
	task.delay(fadeStart, function()
		if holder.Parent == nil then
			return
		end
		UI.tween(holder, 0.26, { BackgroundTransparency = 1 })
		UI.tween(label, 0.26, { TextTransparency = 1, TextStrokeTransparency = 1 })
		UI.tween(topLine, 0.26, { BackgroundTransparency = 1 })
		UI.tween(botLine, 0.26, { BackgroundTransparency = 1 })
		task.delay(0.28, function()
			if holder.Parent ~= nil then
				holder:Destroy()
			end
		end)
	end)
end

--[[
	UI.osdify(root): turns a finished panel into the lobby "screen inside a screen"
	look: black glass, thin outlines, Arcade text, square corners. A coloured button
	keeps its meaning as outline + text colour. Re-applies when code later changes a
	button's colours (toggles, selected slots), so state colours keep working.
]]
local OSD_INK = Color3.fromRGB(240, 240, 245)
local BLACK = Color3.new(0, 0, 0)

local function luminance(c: Color3): number
	return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
end

local function osdStroke(g: GuiObject): UIStroke
	local s = g:FindFirstChild("OsdStroke")
	if s ~= nil and s:IsA("UIStroke") then
		return s
	end
	for _, c in g:GetChildren() do
		if c:IsA("UIStroke") then
			c.Enabled = false
		end
	end
	local stroke = Instance.new("UIStroke")
	stroke.Name = "OsdStroke"
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = 1.5
	stroke.Parent = g
	return stroke
end

local function paintButton(b: TextButton)
	local c = b.BackgroundColor3
	if c == BLACK and b:GetAttribute("OsdPainted") == true then
		return
	end
	if b.BackgroundTransparency >= 0.95 then
		return
	end
	local bright = luminance(c) > 0.2
	local stroke = osdStroke(b)
	stroke.Color = if bright then c else OSD_INK
	stroke.Transparency = if bright then 0.05 else 0.55
	b:SetAttribute("OsdAccent", if bright then c:Lerp(Color3.new(1, 1, 1), 0.3) else OSD_INK)
	b:SetAttribute("OsdPainted", true)
	b.TextColor3 = b:GetAttribute("OsdAccent") :: Color3
	b.BackgroundTransparency = if bright then 0.2 else 0.45
	b.BackgroundColor3 = BLACK
end

local function osdifyOne(d: Instance)
	if d:IsA("TextLabel") or d:IsA("TextButton") then
		-- Pixel font for headlines only; everything smaller stays readable.
		if d.TextSize >= UI.ArcadeMinSize and not d.TextScaled then
			d.Font = Enum.Font.Arcade
		elseif d.Font ~= Enum.Font.Arcade then
			d.FontFace = UI.FaceBold
			if d.TextSize < 14 then
				d.TextSize = 14
			end
		end
	end
	if d:IsA("TextButton") then
		paintButton(d)
		d:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
			paintButton(d)
		end)
		d:GetPropertyChangedSignal("TextColor3"):Connect(function()
			-- Dark text was meant for a bright fill that is now black glass.
			local accent = d:GetAttribute("OsdAccent")
			if luminance(d.TextColor3) < 0.25 and typeof(accent) == "Color3" then
				d.TextColor3 = accent
			end
		end)
	elseif d:IsA("ScrollingFrame") then
		d.ScrollBarImageColor3 = OSD_INK
		if d.BackgroundTransparency < 0.95 then
			d.BackgroundColor3 = BLACK
			d.BackgroundTransparency = math.max(d.BackgroundTransparency, 0.6)
		end
	elseif d:IsA("Frame") then
		if d.BackgroundTransparency < 0.95 and luminance(d.BackgroundColor3) < 0.3 then
			d.BackgroundColor3 = BLACK
			d.BackgroundTransparency = math.max(d.BackgroundTransparency, 0.4)
			local stroke = d:FindFirstChildOfClass("UIStroke")
			if stroke ~= nil then
				stroke.Color = OSD_INK
				stroke.Transparency = math.max(stroke.Transparency, 0.7)
			end
		end
	elseif d:IsA("UICorner") then
		d.CornerRadius = UDim.new(0, 0)
	elseif d:IsA("UIGradient") then
		d.Enabled = false
	end
end

function UI.osdify(root: Instance)
	for _, d in root:GetDescendants() do
		osdifyOne(d)
	end
	root.DescendantAdded:Connect(function(d: Instance)
		task.defer(osdifyOne, d)
	end)
end

return UI
