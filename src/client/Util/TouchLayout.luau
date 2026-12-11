--!strict
--[[
	TouchLayout (client util)
	Phone/tablet-only layout of the match buttons. PC and gamepad never use it.

	- IsTouch(): true when the player is mainly using touch (UserInputService.PreferredInput),
	  or when the LocalPlayer attribute "ForceTouchUI" is true (Studio testing on a PC).
	- Slot(name): centre (in AbsolutePosition space) and diameter of a button slot. The slots
	  sit in two arcs around Roblox's own jump button, so every button is within thumb reach
	  and nothing covers the jump button:
	    inner arc  Action (90°, above jump, biggest), Secondary (140°), Sprint (190°)
	    outer arc  Ability1..4 (188°, 160°, 132°, 104°), Extra (80°)
	  Callers convert with Offset(container, name) and use AnchorPoint (0.5, 0.5).
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

export type SlotName = "Action" | "Secondary" | "Sprint" | "Ability1" | "Ability2" | "Ability3" | "Ability4" | "Extra"

local TouchLayout = {}

local player = Players.LocalPlayer

local INNER_ANGLES: { [string]: number } = {
	Action = 90,
	Secondary = 140,
	Sprint = 190,
}
-- Spaced so no two buttons overlap on a phone, and Extra stays clear of the right edge.
local OUTER_ANGLES: { [string]: number } = {
	Ability1 = 188,
	Ability2 = 160,
	Ability3 = 132,
	Ability4 = 104,
	Extra = 80,
}

function TouchLayout.IsTouch(): boolean
	if player:GetAttribute("ForceTouchUI") == true then
		return true
	end
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

-- Phones get smaller buttons than tablets (shortest screen side under 500 px).
function TouchLayout.IsCompact(): boolean
	local camera = workspace.CurrentCamera
	if camera == nil then
		return true
	end
	local vp = camera.ViewportSize
	return math.min(vp.X, vp.Y) < 500
end

-- Centre and radius of the Roblox jump button, in AbsolutePosition space.
local function jumpCircle(): (Vector2, number)
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	local touchGui = if playerGui then playerGui:FindFirstChild("TouchGui") else nil
	local frame = if touchGui then touchGui:FindFirstChild("TouchControlFrame") else nil
	local jump = if frame then frame:FindFirstChild("JumpButton") else nil
	if jump ~= nil and jump:IsA("GuiObject") and jump.AbsoluteSize.X > 0 then
		return jump.AbsolutePosition + jump.AbsoluteSize / 2, jump.AbsoluteSize.X / 2
	end
	-- Same placement the Roblox touch controls use.
	local camera = workspace.CurrentCamera
	local vp = if camera then camera.ViewportSize else Vector2.new(844, 390)
	local inset = GuiService:GetGuiInset()
	if TouchLayout.IsCompact() then
		return Vector2.new(vp.X - 60, vp.Y - 55 - inset.Y), 35
	end
	return Vector2.new(vp.X - 110, vp.Y - 150 - inset.Y), 60
end

function TouchLayout.Size(name: SlotName): number
	local compact = TouchLayout.IsCompact()
	if name == "Action" then
		return if compact then 66 else 84
	elseif INNER_ANGLES[name] ~= nil then
		return if compact then 54 else 68
	end
	return if compact then 52 else 64
end

function TouchLayout.Slot(name: SlotName): (Vector2, number)
	local centre, jumpRadius = jumpCircle()
	local compact = TouchLayout.IsCompact()
	local gap = if compact then 8 else 12
	local innerSize = TouchLayout.Size("Secondary")
	local innerRadius = jumpRadius + gap + innerSize / 2
	local size = TouchLayout.Size(name)
	local radius: number
	local angle: number
	if INNER_ANGLES[name] ~= nil then
		angle = INNER_ANGLES[name]
		-- The big Action button sits a little further out so it doesn't touch the jump button.
		radius = innerRadius + (size - innerSize) / 2
	else
		angle = OUTER_ANGLES[name] or 90
		radius = innerRadius + innerSize / 2 + gap + TouchLayout.Size("Ability1") / 2 + (if compact then 4 else 8)
	end
	local rad = math.rad(angle)
	return centre + Vector2.new(math.cos(rad) * radius, -math.sin(rad) * radius), size
end

-- UDim2 offset for a slot's centre inside `container` (use AnchorPoint 0.5, 0.5).
function TouchLayout.Offset(container: GuiObject, name: SlotName): (UDim2, number)
	local centre, size = TouchLayout.Slot(name)
	local local_ = centre - container.AbsolutePosition
	return UDim2.fromOffset(local_.X, local_.Y), size
end

return TouchLayout
