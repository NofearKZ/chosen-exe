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
	  Setting_ShiftLock     (boolean, default true) match shift lock, see ShiftLockController
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Locale = require(ReplicatedStorage.Shared.Util.Locale)
local UI = require(script.Parent.Parent.Util.UI)
local Sfx = require(script.Parent.Parent.Util.Sfx)
local CursorLock = require(script.Parent.Parent.Util.CursorLock)

local player = Players.LocalPlayer
local Colors = UI.Colors

local SettingsController = {}

local startLowVFX: () -> ()

local started = false
local gui: ScreenGui
local modal: Frame
local gearBtn: TextButton
local fitScale: UIScale? = nil

local function setDefault(attr: string, value: any)
	if player:GetAttribute(attr) == nil then
		player:SetAttribute(attr, value)
	end
end

-- Sends every saved setting to the server shortly after the player changes one
-- (SettingsSync keeps them in the profile, so they follow the player to the arena).
local SAVE_DELAY = 1.2
local saveQueued = false
local function queueSave()
	if saveQueued then
		return
	end
	saveQueued = true
	task.delay(SAVE_DELAY, function()
		saveQueued = false
		local values: { [string]: number | boolean | string } = {}
		for name in GameConfigs.ClientSettings do
			local v = player:GetAttribute(`Setting_{name}`)
			if type(v) == "number" or type(v) == "boolean" or type(v) == "string" then
				values[name] = v
			end
		end
		Remotes.Events.SaveSettings:FireServer(values)
	end)
end

function SettingsController.GetLanguage(): Locale.Lang
	return Locale.GetLanguage()
end

function SettingsController.SetLanguage(lang: Locale.Lang)
	local clean = Locale.Normalize(lang)
	player:SetAttribute("Setting_Language", clean)
	queueSave()
end

function SettingsController.ToggleLanguage()
	local cur = Locale.GetLanguage()
	SettingsController.SetLanguage(if cur == "ru" then "en" else "ru")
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
		if fitScale ~= nil then
			-- Fit phone screens (the panel is 460x516 at full size).
			local vp = workspace.CurrentCamera.ViewportSize
			fitScale.Scale = math.min(1, (vp.Y - 70) / 516, vp.X * 0.92 / 460)
		end
		-- Centre in the space below Roblox's top bar (matters on phones).
		modal.Position = UDim2.new(0.5, 0, 0.52, 30)
		UI.tween(modal, 0.16, { Position = UDim2.new(0.5, 0, 0.5, 30) })
	end
end

function SettingsController.Toggle()
	if modal ~= nil and modal.Visible then
		SettingsController.Close()
	else
		SettingsController.Open()
	end
end

function SettingsController.IsOpen(): boolean
	return modal ~= nil and modal.Visible
end

function SettingsController.Close()
	if modal ~= nil then
		modal.Visible = false
	end
end

local function makeStepRow(parent: Instance, order: number, titleKey: string, attrName: string)
	local row = UI.panel({
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = Colors.PanelLight,
		Parent = parent,
	})
	local titleLabel = UI.label({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0.55, 0, 1, 0),
		Text = Locale.T(titleKey),
		TextSize = 14,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	Locale.OnChanged(function()
		titleLabel.Text = Locale.T(titleKey)
	end)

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
		queueSave()
		Sfx.play("UI_Click")
		refresh()
	end)
	plus.Activated:Connect(function()
		local cur = SettingsController.GetNumber(attrName, 0.8)
		player:SetAttribute(`Setting_{attrName}`, math.clamp(math.round((cur + 0.1) * 10) / 10, 0, 1))
		queueSave()
		Sfx.play("UI_Click")
		refresh()
	end)
	-- Saved settings arrive from the server after the menu is built.
	player:GetAttributeChangedSignal(`Setting_{attrName}`):Connect(refresh)
	refresh()
end

local function makeToggleRow(parent: Instance, order: number, titleKey: string, attrName: string)
	local row = UI.panel({
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = Colors.PanelLight,
		Parent = parent,
	})
	local titleLabel = UI.label({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0.68, 0, 1, 0),
		Text = Locale.T(titleKey),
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
		titleLabel.Text = Locale.T(titleKey)
		btn.Text = if on then Locale.T("Common.On") else Locale.T("Common.Off")
		btn.BackgroundColor3 = if on then Colors.Good else Colors.Panel
		btn.TextColor3 = if on then Colors.Background else Colors.TextDim
	end
	btn.Activated:Connect(function()
		player:SetAttribute(`Setting_{attrName}`, not SettingsController.GetBool(attrName, false))
		queueSave()
		Sfx.play("UI_Click")
		refresh()
	end)
	-- Saved settings arrive from the server after the menu is built.
	player:GetAttributeChangedSignal(`Setting_{attrName}`):Connect(refresh)
	Locale.OnChanged(refresh)
	refresh()
end

local function makeLanguageRow(parent: Instance, order: number)
	local row = UI.panel({
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = Colors.PanelLight,
		Parent = parent,
	})
	local titleLabel = UI.label({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0.5, 0, 1, 0),
		Text = Locale.T("Settings.Language"),
		TextSize = 14,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local btn = UI.button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(146, 28),
		TextSize = 13,
		Font = UI.FontMono,
		BackgroundColor3 = Color3.fromRGB(28, 56, 72),
		TextColor3 = Colors.AccentCyan,
		Parent = row,
	})
	local function refresh()
		titleLabel.Text = Locale.T("Settings.Language")
		btn.Text = `◀ {Locale.T("Lang.Name")} ▶`
	end
	btn.Activated:Connect(function()
		Sfx.play("UI_Click")
		SettingsController.ToggleLanguage()
		refresh()
	end)
	Locale.OnChanged(refresh)
	refresh()
end

--[[
	Low VFX mode: no bloom / sun rays / depth of field, no light shadows and
	40% particle rates. Every change is remembered in attributes and restored
	when the mode is switched off.
]]
local function lowVFXInstance(d: Instance, low: boolean)
	if d:IsA("Light") then
		if low and d:GetAttribute("LowVFXShadows") == nil then
			d:SetAttribute("LowVFXShadows", d.Shadows)
			d.Shadows = false
		elseif not low and d:GetAttribute("LowVFXShadows") ~= nil then
			d.Shadows = d:GetAttribute("LowVFXShadows") == true
			d:SetAttribute("LowVFXShadows", nil)
		end
	elseif d:IsA("ParticleEmitter") then
		if low and d:GetAttribute("LowVFXRate") == nil then
			d:SetAttribute("LowVFXRate", d.Rate)
			d.Rate *= 0.4
		elseif not low and d:GetAttribute("LowVFXRate") ~= nil then
			d.Rate = d:GetAttribute("LowVFXRate") :: number
			d:SetAttribute("LowVFXRate", nil)
		end
	elseif d:IsA("BloomEffect") or d:IsA("SunRaysEffect") or d:IsA("DepthOfFieldEffect") then
		if low then
			if d:GetAttribute("LowVFXEnabled") == nil then
				d:SetAttribute("LowVFXEnabled", d.Enabled)
			end
			d.Enabled = false
		elseif d:GetAttribute("LowVFXEnabled") ~= nil then
			d.Enabled = d:GetAttribute("LowVFXEnabled") == true
			d:SetAttribute("LowVFXEnabled", nil)
		end
	end
end

startLowVFX = function()
	local Lighting = game:GetService("Lighting")
	local function isLow(): boolean
		return SettingsController.GetBool("LowVFX", false)
	end
	local function sweep()
		local low = isLow()
		for _, d in Lighting:GetChildren() do
			lowVFXInstance(d, low)
		end
		for _, d in workspace:GetDescendants() do
			lowVFXInstance(d, low)
		end
	end
	player:GetAttributeChangedSignal("Setting_LowVFX"):Connect(sweep)
	workspace.DescendantAdded:Connect(function(d: Instance)
		if isLow() and (d:IsA("Light") or d:IsA("ParticleEmitter")) then
			task.defer(lowVFXInstance, d, true)
		end
	end)
	task.spawn(function()
		sweep()
		-- Mood controllers may re-enable post effects; keep them off.
		while true do
			task.wait(2)
			if isLow() then
				for _, d in Lighting:GetChildren() do
					lowVFXInstance(d, true)
				end
			end
		end
	end)
end

function SettingsController.Start()
	if started then
		return
	end
	started = true

	setDefault("Setting_Language", Locale.GetLanguage())
	setDefault("Setting_MusicVolume", 0.7)
	setDefault("Setting_SFXVolume", 0.85)
	setDefault("Setting_TerrorVolume", 0.85)
	setDefault("Setting_ShakeStrength", 1.0)
	setDefault("Setting_ReduceGlitch", false)
	-- Shift lock is on in every match; this menu is the only place to turn it off.
	setDefault("Setting_ShiftLock", true)
	-- The OSD and HUD are built for landscape; keep phones from rotating to portrait.
	local playerGui = player:WaitForChild("PlayerGui") :: PlayerGui
	playerGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor

	-- Phones and tablets start in Low VFX mode (it can be switched off in settings).
	local UIS = game:GetService("UserInputService")
	setDefault("Setting_LowVFX", UIS.TouchEnabled and not UIS.KeyboardEnabled)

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
			Sfx.play("UI_Click")
			SettingsController.Close()
		else
			Sfx.play("UI_OpenChannel")
			SettingsController.Open()
		end
	end)

	local function syncGearVisibility()
		-- In the lobby the OSD channel 06 SETTINGS replaces the gear.
		gearBtn.Visible = player:GetAttribute("InMainMenu") ~= true and player:GetAttribute("LobbyOSD") ~= true
	end
	player:GetAttributeChangedSignal("InMainMenu"):Connect(syncGearVisibility)
	player:GetAttributeChangedSignal("LobbyOSD"):Connect(syncGearVisibility)
	syncGearVisibility()

	modal = UI.glitchPanel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(460, 516),
		BackgroundTransparency = 0.04,
		Visible = false,
		ZIndex = 36,
		Parent = gui,
	}, Colors.AccentCyan)
	UI.padding(modal, 14)
	CursorLock.Watch(modal)

	local header = UI.apply(Instance.new("Frame"), {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		Parent = modal,
	})
	local headerTitle = UI.label({
		Size = UDim2.new(1, -40, 1, 0),
		Text = Locale.T("Settings.Header"),
		TextSize = 19,
		Font = UI.FontMono,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.fromRGB(240, 240, 245),
		Parent = header,
	})
	Locale.OnChanged(function()
		headerTitle.Text = Locale.T("Settings.Header")
	end)
	local closeBtn = UI.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(32, 28),
		Text = "X",
		BackgroundColor3 = Color3.fromRGB(70, 28, 38),
		Parent = header,
	})
	closeBtn.Activated:Connect(function()
		Sfx.play("UI_Click")
		SettingsController.Close()
	end)

	local body = UI.apply(Instance.new("Frame"), {
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 1, -42),
		BackgroundTransparency = 1,
		Parent = modal,
	})
	UI.list(body, 8)

	makeLanguageRow(body, 1)
	makeStepRow(body, 2, "Settings.MusicVolume", "MusicVolume")
	makeStepRow(body, 3, "Settings.SFXVolume", "SFXVolume")
	makeStepRow(body, 4, "Settings.TerrorVolume", "TerrorVolume")
	makeStepRow(body, 5, "Settings.ShakeStrength", "ShakeStrength")
	makeToggleRow(body, 6, "Settings.ReduceGlitch", "ReduceGlitch")
	makeToggleRow(body, 7, "Settings.LowVFX", "LowVFX")
	makeToggleRow(body, 8, "Settings.ShiftLock", "ShiftLock")

	-- Same "screen inside a screen" look as the lobby channels.
	modal.BackgroundColor3 = Color3.new(0, 0, 0)
	modal.BackgroundTransparency = 0.18
	for _, child in modal:GetChildren() do
		if child:IsA("UIStroke") then
			child.Color = Color3.fromRGB(240, 240, 245)
			child.Transparency = 0.45
		end
	end
	UI.osdify(modal)
	local fit = Instance.new("UIScale")
	fit.Parent = modal
	fitScale = fit

	startLowVFX()
end

return SettingsController
