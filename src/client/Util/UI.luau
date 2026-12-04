--!strict
--[[
	UI helpers for the client controllers (Glitch-Retro / Broken Cartridge design system).

		local frame = UI.glitchPanel({ Size = UDim2.fromOffset(300, 180), Parent = gui }, UI.Colors.AccentCyan)
		local label = UI.label({ Text = "CHOSEN.EXE", Parent = frame })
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
	Background = Color3.fromRGB(11, 12, 18),
	Panel = Color3.fromRGB(18, 20, 30),
	PanelLight = Color3.fromRGB(30, 33, 48),
	BorderDim = Color3.fromRGB(58, 66, 92),
	AccentCyan = Color3.fromRGB(0, 220, 205),
	AccentCrimson = Color3.fromRGB(235, 40, 70),
	Text = Color3.fromRGB(242, 245, 252),
	TextDim = Color3.fromRGB(150, 158, 178),
	Killer = Color3.fromRGB(230, 42, 60),
	Survivor = Color3.fromRGB(55, 160, 255),
	Chosen = Color3.fromRGB(255, 212, 58),
	Emerald = Color3.fromRGB(40, 232, 130),
	Gold = Color3.fromRGB(255, 204, 48),
	Good = Color3.fromRGB(80, 228, 120),
	Bad = Color3.fromRGB(238, 65, 72),
	Stamina = Color3.fromRGB(250, 218, 72),
}

UI.RarityColors = {
	Common = Color3.fromRGB(172, 182, 198),
	Rare = Color3.fromRGB(60, 188, 255),
	Epic = Color3.fromRGB(186, 78, 255),
	Legendary = Color3.fromRGB(255, 202, 52),
	Mythic = Color3.fromRGB(255, 52, 118),
}

UI.Font = Enum.Font.GothamBold
UI.FontRegular = Enum.Font.Gotham
UI.FontMono = Enum.Font.Code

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
	return UI.apply(Instance.new("UICorner"), { CornerRadius = UDim.new(0, radius or 6), Parent = parent })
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

function UI.panel(props: Props): Frame
	local frame = UI.apply(Instance.new("Frame"), {
		BackgroundColor3 = UI.Colors.Panel,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
	})
	UI.corner(frame, 6)
	return UI.apply(frame, props)
end

-- Glitch-Retro styled frame with neon border + subtle cyber gradient (layout-safe).
function UI.glitchPanel(props: Props, accentColor: Color3?): Frame
	local accent = accentColor or UI.Colors.AccentCyan
	local frame = UI.panel(props)
	UI.stroke(frame, accent, 1.8, 0.12)
	UI.apply(Instance.new("UIGradient"), {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 32, 48)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 15, 24)),
		}),
		Parent = frame,
	})
	return frame
end

function UI.label(props: Props): TextLabel
	local label = UI.apply(Instance.new("TextLabel"), {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = UI.Font,
		TextColor3 = UI.Colors.Text,
		TextSize = 18,
		TextStrokeTransparency = 0.65,
		Text = "",
	})
	return UI.apply(label, props)
end

function UI.button(props: Props): TextButton
	local button = UI.apply(Instance.new("TextButton"), {
		BackgroundColor3 = UI.Colors.PanelLight,
		BorderSizePixel = 0,
		AutoButtonColor = true,
		Font = UI.Font,
		TextColor3 = UI.Colors.Text,
		TextSize = 15,
		Text = "",
	})
	UI.corner(button, 5)
	return UI.apply(button, props)
end

function UI.badge(props: Props, bgColor: Color3?): TextLabel
	local badge = UI.label({
		BackgroundColor3 = bgColor or UI.Colors.PanelLight,
		BackgroundTransparency = 0.1,
		Font = UI.FontMono,
		TextSize = 12,
		TextStrokeTransparency = 0.85,
	})
	UI.corner(badge, 4)
	return UI.apply(badge, props)
end

-- Horizontal fill bar; returns (background, fill). Set fill.Size.X.Scale to 0..1.
function UI.bar(props: Props, fillColor: Color3): (Frame, Frame)
	local background = UI.apply(Instance.new("Frame"), {
		BackgroundColor3 = Color3.fromRGB(10, 11, 16),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
	})
	UI.corner(background, 4)
	local fill = UI.apply(Instance.new("Frame"), {
		Name = "Fill",
		BackgroundColor3 = fillColor,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Parent = background,
	})
	UI.corner(fill, 4)
	return UI.apply(background, props), fill
end

-- Graphic ability slot with keycap badge and vertical cooldown sweep overlay.
function UI.cooldownSlot(parent: Instance, keyHint: string, title: string, accentColor: Color3): CooldownSlotHandle
	local root = UI.apply(Instance.new("Frame"), {
		Size = UDim2.fromOffset(108, 66),
		BackgroundColor3 = UI.Colors.Panel,
		BackgroundTransparency = 0.14,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = parent,
	})
	UI.corner(root, 6)
	local stroke = UI.stroke(root, accentColor, 1.5, 0.15)

	local keyLabel = UI.badge({
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.fromOffset(36, 20),
		Text = keyHint,
		TextColor3 = UI.Colors.Background,
		ZIndex = 4,
		Parent = root,
	}, accentColor)

	local titleLabel = UI.label({
		Position = UDim2.fromOffset(6, 30),
		Size = UDim2.new(1, -12, 0, 30),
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
		BackgroundColor3 = Color3.fromRGB(5, 6, 10),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = root,
	})

	local timerLabel = UI.label({
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 20,
		Font = UI.FontMono,
		TextColor3 = UI.Colors.Text,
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
				keyLabel.BackgroundColor3 = UI.Colors.BorderDim
			else
				sweep.Size = UDim2.fromScale(1, 0)
				timerLabel.Visible = false
				stroke.Color = activeAccent
				keyLabel.BackgroundColor3 = activeAccent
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

-- Short-lived floating text in the middle of the screen.
function UI.flash(gui: ScreenGui, text: string, color: Color3, seconds: number, yScale: number?)
	local label = UI.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, yScale or 0.28),
		Size = UDim2.new(0.8, 0, 0, 48),
		Text = text,
		TextColor3 = color,
		TextSize = 32,
		TextStrokeTransparency = 0.2,
		ZIndex = 20,
		Parent = gui,
	})
	task.delay(seconds, function()
		label:Destroy()
	end)
end

return UI
