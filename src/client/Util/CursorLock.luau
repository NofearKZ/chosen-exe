--!strict
--[[
	CursorLock (client)
	The match shift lock keeps the mouse locked to the screen centre. Screens that
	need a free cursor (settings, draft, results, ping wheel, admin panel) register
	here, and ShiftLockController frees the mouse while any of them is visible.
]]

local CursorLock = {}

local watched: { [GuiObject]: boolean } = {}
local holds: { [string]: boolean } = {}

local function isShown(gui: GuiObject): boolean
	if not gui.Visible or not gui:IsDescendantOf(game) then
		return false
	end
	local parent = gui.Parent
	while parent ~= nil do
		if parent:IsA("GuiObject") then
			if not parent.Visible then
				return false
			end
		elseif parent:IsA("ScreenGui") then
			return parent.Enabled
		end
		parent = parent.Parent
	end
	return true
end

-- Frees the cursor while `gui` is shown. Forgotten when `gui` is destroyed.
function CursorLock.Watch(gui: GuiObject)
	if watched[gui] then
		return
	end
	watched[gui] = true
	gui.Destroying:Once(function()
		watched[gui] = nil
	end)
end

-- Frees the cursor while a named hold is on (for UI that is not a single frame).
function CursorLock.SetHold(reason: string, on: boolean)
	holds[reason] = if on then true else nil
end

function CursorLock.IsCursorNeeded(): boolean
	if next(holds) ~= nil then
		return true
	end
	for gui in watched do
		if isShown(gui) then
			return true
		end
	end
	return false
end

return CursorLock
