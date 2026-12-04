--!strict
--[[
	UI helpers for the client controllers (code-built UI, no assets required).

		local frame = UI.apply(Instance.new("Frame"), { Size = UDim2.fromOffset(200, 40), Parent = gui })
		local label = UI.label({ Text = "Hi", Parent = frame })
]]

local Players = game:GetService("Players")

export type Props = { [string]: any }

local UI = {}

UI.Colors = {
	Background = Color3.fromRGB(14, 14, 20),
	Panel = Color3.fromRGB(24, 24, 34),
	PanelLight = Color3.fromRGB(40, 40, 56),
	Text = Color3.fromRGB(240, 240, 245),
	TextDim = Color3.fromRGB(160, 160, 175),
	Killer = Color3.fromRGB(220, 40, 50),
	Survivor = Color3.fromRGB(60, 150, 255),
	Chosen = Color3.fromRGB(255, 210, 60),
	Emerald = Color3.fromRGB(40, 230, 120),
	Gold = Color3.fromRGB(255, 200, 40),
	Good = Color3.fromRGB(90, 220, 110),
	Bad = Color3.fromRGB(235, 70, 70),
	Stamina = Color3.fromRGB(250, 220, 80),
}

UI.Font = Enum.Font.GothamBold
UI.FontRegular = Enum.Font.Gotham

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
	return UI.apply(Instance.new("UICorner"), { CornerRadius = UDim.new(0, radius or 8), Parent = parent })
end

function UI.stroke(parent: Instance, color: Color3?, thickness: number?): UIStroke
	return UI.apply(Instance.new("UIStroke"), {
		Color = color or Color3.new(0, 0, 0),
		Thickness = thickness or 1.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

function UI.panel(props: Props): Frame
	local frame = UI.apply(Instance.new("Frame"), {
		BackgroundColor3 = UI.Colors.Panel,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
	})
	UI.corner(frame, 8)
	return UI.apply(frame, props)
end

function UI.label(props: Props): TextLabel
	local label = UI.apply(Instance.new("TextLabel"), {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = UI.Font,
		TextColor3 = UI.Colors.Text,
		TextSize = 18,
		TextStrokeTransparency = 0.6,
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
		TextSize = 16,
		Text = "",
	})
	UI.corner(button, 6)
	return UI.apply(button, props)
end

-- Horizontal fill bar; returns (background, fill). Set fill.Size.X.Scale to 0..1.
function UI.bar(props: Props, fillColor: Color3): (Frame, Frame)
	local background = UI.apply(Instance.new("Frame"), {
		BackgroundColor3 = Color3.fromRGB(10, 10, 14),
		BackgroundTransparency = 0.25,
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
		Position = UDim2.fromScale(0.5, yScale or 0.3),
		Size = UDim2.new(0.8, 0, 0, 48),
		Text = text,
		TextColor3 = color,
		TextSize = 34,
		TextStrokeTransparency = 0.2,
		ZIndex = 20,
		Parent = gui,
	})
	task.delay(seconds, function()
		label:Destroy()
	end)
end

return UI
