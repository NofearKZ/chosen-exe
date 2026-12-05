--!strict
--[[
	SettingsController (client)
	Client preferences mirrored as attributes on LocalPlayer so every controller
	can read them without tight coupling:
	  Setting_MusicVolume   (0..1, default 0.7)
	  Setting_SFXVolume     (0..1, default 0.85)
	  Setting_TerrorVolume  (0..1, default 0.85)
	  Setting_ShakeStrength (0..1, default 1.0)
	  Setting_ReduceGlitch  (boolean, default false)
	  Setting_LowVFX        (boolean, default false)
]]

local Players = game:GetService("Players")
local UI = require(script.Parent.Parent.Util.UI)

local player = Players.LocalPlayer
local Colors = UI.Colors

local SettingsController = {}

local started = false
local gui: ScreenGui
local modal: Frame
local gearBtn: TextButton

local function setDefault(attr: string, value: any)
	if player:GetAttribute(attr) == nil then
		player:SetAttribute(attr, value)
	end
end

function SettingsController.GetNumber(name: string, default: number): number
	local v = player:GetAttribute(`Setting_{name}`)
	return if type(v) == "number" then v else default
end

function SettingsController.GetBool(name: string, default: boolean): boolean
	local v = player:GetAttribute(`Setting_{name}`)
	return if type(v) == "boolean" then v else default
end

function SettingsController.Open()
	if modal ~= nil then
		modal.Visible = true
		modal.Position = UDim2.new(0.5, 0, 0.52, 0)
		UI.tween(modal, 0.16, { Position = UDim2.new(0.5, 0, 0.5, 0) })
	end
end

function SettingsController.Close()
	if modal ~= nil then
		modal.Visible = false
	end
end

local function makeStepRow(parent: Instance, order: number, title: string, attrName: string)
	local row = UI.panel({
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = Colors.PanelLight,
		Parent = parent,
	})
	local titleLabel = UI.label({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0.5, 0, 1, 0),
		Text = title,
		TextSize = 14,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local _ = titleLabel

	local valLabel = UI.label({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -50, 0.5, 0),
		Size = UDim2.fromOffset(58, 28),
		TextSize = 14,
		Font = UI.FontMono,
		TextColor3 = Colors.AccentCyan,
		Parent = row,
	})

	local function refresh()
		local cur = SettingsController.GetNumber(attrName, 0.8)
		valLabel.Text = `{math.round(cur * 100)}%`
	end

	local minus = UI.button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -112, 0.5, 0),
		Size = UDim2.fromOffset(32, 28),
		Text = "-",
		TextSize = 18,
		Parent = row,
	})
	local plus = UI.button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(32, 28),
		Text = "+",
		TextSize = 18,
		Parent = row,
	})

	minus.Activated:Connect(function()
		local cur = SettingsController.GetNumber(attrName, 0.8)
		player:SetAttribute(`Setting_{attrName}`, math.clamp(math.round((cur - 0.1) * 10) / 10, 0, 1))
		refresh()
	end)
	plus.Activated:Connect(function()
		local cur = SettingsController.GetNumber(attrName, 0.8)
		player:SetAttribute(`Setting_{attrName}`, math.clamp(math.round((cur + 0.1) * 10) / 10, 0, 1))
		refresh()
	end)
	refresh()
end

local function makeToggleRow(parent: Instance, order: number, title: string, attrName: string)
	local row = UI.panel({
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = Colors.PanelLight,
		Parent = parent,
	})
	UI.label({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0.68, 0, 1, 0),
		Text = title,
		TextSize = 14,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local btn = UI.button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(82, 28),
		TextSize = 13,
		Font = UI.FontMono,
		Parent = row,
	})
	local function refresh()
		local on = SettingsController.GetBool(attrName, false)
		btn.Text = if on then "ON" else "OFF"
		btn.BackgroundColor3 = if on then Colors.Good else Colors.Panel
		btn.TextColor3 = if on then Colors.Background else Colors.TextDim
	end
	btn.Activated:Connect(function()
		player:SetAttribute(`Setting_{attrName}`, not SettingsController.GetBool(attrName, false))
		refresh()
	end)
	refresh()
end

function SettingsController.Start()
	if started then
		return
	end
	started = true

	setDefault("Setting_MusicVolume", 0.7)
	setDefault("Setting_SFXVolume", 0.85)
	setDefault("Setting_TerrorVolume", 0.85)
	setDefault("Setting_ShakeStrength", 1.0)
	setDefault("Setting_ReduceGlitch", false)
	setDefault("Setting_LowVFX", false)

	gui = UI.screen("SettingsGui", 35)

	-- Compact gear toggle in top-left corner (clear of Roblox core buttons)
	gearBtn = UI.button({
		Position = UDim2.fromOffset(16, 56),
		Size = UDim2.fromOffset(38, 34),
		Text = "⚙",
		TextSize = 20,
		BackgroundColor3 = Colors.Panel,
		Parent = gui,
	})
	UI.stroke(gearBtn, Colors.BorderDim, 1.5)
	gearBtn.Activated:Connect(function()
		if modal.Visible then
			SettingsController.Close()
		else
			SettingsController.Open()
		end
	end)

	local function syncGearVisibility()
		gearBtn.Visible = player:GetAttribute("InMainMenu") ~= true
	end
	player:GetAttributeChangedSignal("InMainMenu"):Connect(syncGearVisibility)
	syncGearVisibility()

	modal = UI.glitchPanel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(440, 408),
		BackgroundTransparency = 0.04,
		Visible = false,
		ZIndex = 36,
		Parent = gui,
	}, Colors.AccentCyan)
	UI.padding(modal, 14)

	local header = UI.apply(Instance.new("Frame"), {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		Parent = modal,
	})
	UI.label({
		Size = UDim2.new(1, -40, 1, 0),
		Text = "CHOSEN.EXE  //  SETTINGS",
		TextSize = 19,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Colors.AccentCyan,
		Parent = header,
	})
	local closeBtn = UI.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(32, 28),
		Text = "X",
		BackgroundColor3 = Color3.fromRGB(70, 28, 38),
		Parent = header,
	})
	closeBtn.Activated:Connect(SettingsController.Close)

	local body = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 1, -42),
		BackgroundTransparency = 1,
		Parent = modal,
	})
	UI.list(body, 8)

	makeStepRow(body, 1, "Music Volume", "MusicVolume")
	makeStepRow(body, 2, "SFX Volume", "SFXVolume")
	makeStepRow(body, 3, "Terror Heartbeat", "TerrorVolume")
	makeStepRow(body, 4, "Camera Shake", "ShakeStrength")
	makeToggleRow(body, 5, "Reduce Glitch Flashes", "ReduceGlitch")
	makeToggleRow(body, 6, "Low VFX Mode", "LowVFX")
end

return SettingsController
