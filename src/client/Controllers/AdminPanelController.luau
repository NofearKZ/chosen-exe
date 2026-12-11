--!strict
--[[
	AdminPanelController (client)
	Arena admin menu on the right edge of the screen. Shown only when the server set
	the player attribute "IsAdmin" (arena place: Studio playtests, the experience owner,
	GameConfigs.Admin.UserIds). The server re-checks every action.

	- SURVIVORS tab: every style (by rarity) -> restart the arena as a survivor in that style.
	- KILLERS tab: every Killer -> restart the arena as that Killer.
	- Tools: +BOT (target dummy), SUPER (skip to the Showdown and Awaken), END MATCH.
	Admin test matches give no coins, spins, mastery or quest progress.
	Toggle: the ADMIN tab on the right edge or F2.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UI = require(script.Parent.Parent.Util.UI)
local CursorLock = require(script.Parent.Parent.Util.CursorLock)

local AdminPanelController = {}

local player = Players.LocalPlayer

local PANEL_WIDTH = 270
local TOGGLE_KEY = Enum.KeyCode.F2
local BG = Color3.fromRGB(10, 12, 20)
local ACCENT = Color3.fromRGB(255, 196, 48)

type Entry = { Id: string, Name: string, Rarity: string, Sub: string }

local function rarityRank(rarity: string): number
	return table.find(GameConfigs.Gacha.RarityOrder, rarity :: any) or 0
end

local function sortEntries(list: { Entry })
	table.sort(list, function(a: Entry, b: Entry): boolean
		local ra, rb = rarityRank(a.Rarity), rarityRank(b.Rarity)
		if ra ~= rb then
			return ra > rb
		end
		return a.Name < b.Name
	end)
end

local function survivorEntries(): { Entry }
	local list: { Entry } = {}
	for styleId, style in GameConfigs.Styles do
		local sub = `{style.Class} · {style.Rarity}`
		if style.GamePassKey ~= nil then
			sub ..= " · Pass"
		end
		table.insert(list, { Id = styleId, Name = style.DisplayName, Rarity = style.Rarity, Sub = sub })
	end
	sortEntries(list)
	return list
end

local function killerEntries(): { Entry }
	local list: { Entry } = {}
	for killerId, killer in GameConfigs.Killers do
		table.insert(list, {
			Id = killerId,
			Name = killer.DisplayName,
			Rarity = killer.Rarity,
			Sub = `{killer.PrimaryClass}/{killer.SecondaryClass} · {killer.Rarity}`,
		})
	end
	sortEntries(list)
	return list
end

local built = false

local function build()
	if built then
		return
	end
	built = true

	local gui = UI.screen("AdminPanel", 60)
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets

	local open = false
	local tab: "Survivor" | "Killer" = "Survivor"

	-- Edge tab (always visible for admins)
	local toggle = UI.button({
		Name = "Toggle",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.42, 0),
		Size = UDim2.fromOffset(30, 96),
		BackgroundColor3 = BG,
		BackgroundTransparency = 0.1,
		Text = "A\nD\nM\nI\nN",
		TextSize = 12,
		Font = UI.FontMono,
		TextColor3 = ACCENT,
		ZIndex = 20,
		Parent = gui,
	})
	UI.stroke(toggle, ACCENT, 1.4, 0.2)

	local panel = UI.apply(Instance.new("Frame"), {
		Name = "Panel",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -36, 0.5, 0),
		Size = UDim2.new(0, PANEL_WIDTH, 0.82, 0),
		BackgroundColor3 = BG,
		BackgroundTransparency = 0.08,
		Visible = false,
		ZIndex = 20,
		Parent = gui,
	})
	UI.corner(panel, 8)
	UI.stroke(panel, ACCENT, 1.6, 0.15)
	CursorLock.Watch(panel)
	local sizeLimit = Instance.new("UISizeConstraint")
	sizeLimit.MaxSize = Vector2.new(PANEL_WIDTH, 620)
	sizeLimit.Parent = panel
	UI.padding(panel, 8)

	UI.label({
		Size = UDim2.new(1, 0, 0, 20),
		Text = "ADMIN // ARENA TEST",
		Font = UI.FontMono,
		TextSize = 15,
		TextColor3 = ACCENT,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 21,
		Parent = panel,
	})
	local closeBtn = UI.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(22, 20),
		BackgroundColor3 = Color3.fromRGB(40, 44, 62),
		Text = "×",
		TextSize = 16,
		ZIndex = 22,
		Parent = panel,
	})

	local status = UI.label({
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(1, 0, 0, 30),
		Text = "",
		Font = UI.FontMono,
		TextSize = 12,
		TextWrapped = true,
		TextColor3 = UI.Colors.TextDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 21,
		Parent = panel,
	})

	-- Tabs
	local survivorTab = UI.button({
		Position = UDim2.fromOffset(0, 58),
		Size = UDim2.new(0.5, -3, 0, 26),
		Text = "SURVIVORS",
		TextSize = 13,
		Font = UI.FontMono,
		ZIndex = 21,
		Parent = panel,
	})
	local killerTab = UI.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 58),
		Size = UDim2.new(0.5, -3, 0, 26),
		Text = "KILLERS",
		TextSize = 13,
		Font = UI.FontMono,
		ZIndex = 21,
		Parent = panel,
	})

	UI.label({
		Position = UDim2.fromOffset(0, 88),
		Size = UDim2.new(1, 0, 0, 14),
		Text = "click = restart the arena with it (no rewards)",
		Font = UI.FontMono,
		TextSize = 10,
		TextColor3 = UI.Colors.TextDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 21,
		Parent = panel,
	})

	local TOOLS_HEIGHT = 64
	local list = UI.apply(Instance.new("ScrollingFrame"), {
		Position = UDim2.fromOffset(0, 106),
		Size = UDim2.new(1, 0, 1, -(106 + TOOLS_HEIGHT + 6)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = ACCENT,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ZIndex = 21,
		Parent = panel,
	})
	UI.list(list, 4)

	-- Tools
	local tools = UI.apply(Instance.new("Frame"), {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, TOOLS_HEIGHT),
		BackgroundTransparency = 1,
		ZIndex = 21,
		Parent = panel,
	})
	local function toolButton(text: string, color: Color3, position: UDim2, size: UDim2): TextButton
		return UI.button({
			Position = position,
			Size = size,
			BackgroundColor3 = color,
			Text = text,
			TextSize = 12,
			Font = UI.FontMono,
			ZIndex = 22,
			Parent = tools,
		})
	end
	local botBtn = toolButton("+ BOT", Color3.fromRGB(36, 98, 62), UDim2.fromOffset(0, 0), UDim2.new(0.5, -3, 0, 28))
	local superBtn = toolButton(
		"★ SUPER",
		Color3.fromRGB(168, 126, 24),
		UDim2.new(0.5, 3, 0, 0),
		UDim2.new(0.5, -3, 0, 28)
	)
	local endBtn =
		toolButton("END MATCH", Color3.fromRGB(150, 30, 48), UDim2.fromOffset(0, 34), UDim2.new(1, 0, 0, 28))

	local entryButtons: { [string]: { Button: TextButton, Stroke: UIStroke } } = {}

	local function currentPick(): string?
		if player:GetAttribute("InMatch") ~= true then
			return nil
		end
		local role = player:GetAttribute("MatchRole")
		local attr = if role == "Killer" then player:GetAttribute("KillerId") else player:GetAttribute("StyleId")
		return if type(attr) == "string" then attr else nil
	end

	local function refreshHighlight()
		local pick = currentPick()
		for id, entry in entryButtons do
			local active = id == pick
			entry.Stroke.Transparency = if active then 0 else 0.7
			entry.Stroke.Thickness = if active then 2 else 1
		end
	end

	local function refreshStatus()
		local role = player:GetAttribute("MatchRole")
		if player:GetAttribute("InMatch") ~= true then
			status.Text = "Not in a match yet.\nPick a style or a Killer to start."
		elseif role == "Killer" then
			local id = player:GetAttribute("KillerId")
			local cfg = if type(id) == "string" then GameConfigs.Killers[id] else nil
			status.Text = `You: KILLER\n{if cfg then cfg.DisplayName else tostring(id)}`
		else
			local id = player:GetAttribute("StyleId")
			local cfg = if type(id) == "string" then GameConfigs.Styles[id] else nil
			status.Text = `You: SURVIVOR\n{if cfg then cfg.DisplayName else tostring(id)}`
		end
		superBtn.AutoButtonColor = role ~= "Killer"
		superBtn.BackgroundTransparency = if role == "Killer" then 0.6 else 0
		refreshHighlight()
	end

	local function rebuildList()
		for _, child in list:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		table.clear(entryButtons)

		local entries = if tab == "Survivor" then survivorEntries() else killerEntries()
		for index, entry in entries do
			local color = (UI.RarityColors :: any)[entry.Rarity] or UI.Colors.TextDim
			local button = UI.button({
				LayoutOrder = index,
				Size = UDim2.new(1, -6, 0, 40),
				BackgroundColor3 = Color3.fromRGB(22, 26, 40),
				Text = "",
				ZIndex = 22,
				Parent = list,
			})
			local stroke = UI.stroke(button, color, 1, 0.7)
			UI.apply(Instance.new("Frame"), {
				Size = UDim2.new(0, 4, 1, 0),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = 23,
				Parent = button,
			})
			UI.label({
				Position = UDim2.fromOffset(12, 3),
				Size = UDim2.new(1, -16, 0, 18),
				Text = entry.Name,
				TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 23,
				Parent = button,
			})
			UI.label({
				Position = UDim2.fromOffset(12, 21),
				Size = UDim2.new(1, -16, 0, 14),
				Text = entry.Sub,
				Font = UI.FontMono,
				TextSize = 11,
				TextColor3 = color,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 23,
				Parent = button,
			})
			entryButtons[entry.Id] = { Button = button, Stroke = stroke }

			local role = tab
			button.Activated:Connect(function()
				Remotes.Events.AdminAction:FireServer("Restart", { Role = role, Id = entry.Id })
				status.Text = `Restarting as {entry.Name}...`
			end)
		end

		survivorTab.BackgroundColor3 = if tab == "Survivor" then UI.Colors.Survivor else Color3.fromRGB(40, 44, 62)
		killerTab.BackgroundColor3 = if tab == "Killer" then UI.Colors.Killer else Color3.fromRGB(40, 44, 62)
		list.CanvasPosition = Vector2.zero
		refreshHighlight()
	end

	local function setOpen(value: boolean)
		open = value
		panel.Visible = open
		toggle.Text = if open then "▶" else "A\nD\nM\nI\nN"
		if open then
			refreshStatus()
		end
	end

	toggle.Activated:Connect(function()
		setOpen(not open)
	end)
	closeBtn.Activated:Connect(function()
		setOpen(false)
	end)
	survivorTab.Activated:Connect(function()
		tab = "Survivor"
		rebuildList()
	end)
	killerTab.Activated:Connect(function()
		tab = "Killer"
		rebuildList()
	end)
	botBtn.Activated:Connect(function()
		Remotes.Events.AdminAction:FireServer("SpawnDummy")
	end)
	superBtn.Activated:Connect(function()
		if player:GetAttribute("MatchRole") ~= "Killer" then
			Remotes.Events.AdminAction:FireServer("TriggerSuper")
		end
	end)
	endBtn.Activated:Connect(function()
		Remotes.Events.AdminAction:FireServer("EndMatch")
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if not gameProcessed and input.KeyCode == TOGGLE_KEY then
			setOpen(not open)
		end
	end)

	for _, name in { "InMatch", "MatchRole", "KillerId", "StyleId" } do
		player:GetAttributeChangedSignal(name):Connect(refreshStatus)
	end

	rebuildList()
	refreshStatus()
end

function AdminPanelController.Start()
	if player:GetAttribute("IsAdmin") == true then
		build()
		return
	end
	local connection: RBXScriptConnection? = nil
	connection = player:GetAttributeChangedSignal("IsAdmin"):Connect(function()
		if player:GetAttribute("IsAdmin") == true then
			if connection ~= nil then
				connection:Disconnect()
			end
			build()
		end
	end)
end

return AdminPanelController
