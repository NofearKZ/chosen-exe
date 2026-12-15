--!strict
--[[
	MatchSummaryClient
	Minimalist cinematic Match Summary UI rendered directly over the frozen victory scene:
	- No dark backdrop, no rounded cards, no bold fonts, no UIStroke boxes.
	- Strictly English typography (GothamSSm / RobotoMono, FontWeight.Regular) with subtle black text shadow.
	- Sequential stage queue in the lower third of the screen with an expanding/collapsing glowing gold beam
	  (GoldDivider), rising golden sparks, top-down masked text reveal, in-place fade-out, and a minimalist
	  RETURN TO LOBBY button.
	- Leak-free teardown cancels all active threads/tweens and destroys all spawned sparks.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Remotes = require(ReplicatedStorage.Shared.Remotes)

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui

local function getSummaryBridge(): BindableEvent
	local existing = LocalPlayer:FindFirstChild("MatchSummaryBridge")
	if existing and existing:IsA("BindableEvent") then
		return existing
	end
	local bridge = Instance.new("BindableEvent")
	bridge.Name = "MatchSummaryBridge"
	bridge.Parent = LocalPlayer
	return bridge
end

local summaryBridge = getSummaryBridge()

type MatchSummaryData = {
	matchMode: string,
	isWinner: boolean,
	outcome: string?,
	role: string?,
	reason: string?,
	earnedCoins: number,
	characterId: string,
	characterName: string?,
	prevMasteryLevel: number,
	prevMasteryXP: number,
	newMasteryLevel: number,
	newMasteryXP: number,
	maxMasteryXP: number,
	prevMMR: number,
	newMMR: number,
	mmrDelta: number,
	superLmsBonus: boolean?,
	lobbyTimer: number?,
	localPreview: boolean?,
}

type NotificationStage = {
	TopText: string,
	TopSize: number,
	TopColor: Color3,
	TopFont: Font,
	TopRichText: boolean,
	BottomText: string,
	BottomSize: number,
	BottomColor: Color3,
	BottomFont: Font,
	BottomRichText: boolean,
}

--------------------------------------------------------------------------------
-- Palette, Fonts & Timings
--------------------------------------------------------------------------------

local FONT_TITLE = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local FONT_MONO = Font.fromEnum(Enum.Font.RobotoMono) -- Enum.FontWeight.Regular by default

local COLORS = {
	GoldBeam = Color3.fromRGB(245, 215, 110),      -- #f5d76e
	GoldSpark = Color3.fromRGB(255, 232, 158),     -- #ffe89e
	VictoryText = Color3.fromRGB(247, 233, 186),
	DefeatText = Color3.fromRGB(224, 134, 142),
	DrawText = Color3.fromRGB(214, 218, 228),
	PrimaryText = Color3.fromRGB(242, 239, 234),
	SubText = Color3.fromRGB(204, 198, 188),
	MutedLabel = Color3.fromRGB(200, 184, 136),
	ButtonLine = Color3.fromRGB(196, 178, 128),
	ButtonHoverLine = Color3.fromRGB(245, 215, 110),
	ButtonBg = Color3.fromRGB(10, 9, 14),
}

local TEXT_SHADOW_TRANSPARENCY = 0.70

-- Stage cycle timings: 1.5s text hold, 0.5–0.8s smooth reveal & fade; lobby timer starts only after all texts finish
local TIMING = {
	InitialDelay = 0.30,
	LineOpen = 0.65,         -- Cubic Out (0 -> 360px)
	LineLead = 0.18,         -- Delay after line starts opening before text drops
	TextDrop = 0.65,         -- Cubic Out (smooth masked top-down glide, 0.5–0.8s)
	SubStagger = 0.12,       -- Gentle cascade between top and bottom lines
	Hold = 1.50,             -- Exact 1.5s display time per notification
	FadeAndClose = 0.65,     -- Sine InOut in-place dissolve + line collapse (0.5–0.8s)
	StageGap = 0.35,         -- Calm pause before next stage
	SparkMinLife = 0.80,     -- Slow floating golden embers
	SparkMaxLife = 1.30,
	ButtonRevealDelay = 0.15,-- Brief breath after final text finishes dissolving
	ButtonReveal = 0.65,     -- Sine Out button fade-in
	ButtonLineOpen = 0.70,   -- Cubic Out underline reveal
}

local LINE_TARGET_WIDTH = 360
local LINE_HEIGHT = 2
local ZONE_POS = UDim2.new(0.5, 0, 0.78, 0)

--------------------------------------------------------------------------------
-- Lifecycle & Leak-Free Cleanup State
--------------------------------------------------------------------------------

local activeGui: ScreenGui? = nil
local activeTweens: { Tween } = {}
local activeConns: { RBXScriptConnection } = {}
local activeThreads: { thread } = {}
local activeSparks: { [Frame]: boolean } = {}
local summarySessionId = 0
local savedMouseIconEnabled: boolean? = nil
local savedMouseBehavior: Enum.MouseBehavior? = nil

local function trackTween(instance: Instance, tweenInfo: TweenInfo, props: { [string]: any }): Tween
	local tween = TweenService:Create(instance, tweenInfo, props)
	table.insert(activeTweens, tween)
	tween:Play()
	return tween
end

local function trackConn(conn: RBXScriptConnection): RBXScriptConnection
	table.insert(activeConns, conn)
	return conn
end

local function waitSafe(sessionId: number, seconds: number): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if sessionId ~= summarySessionId then
			return false
		end
		task.wait(0.025)
	end
	return sessionId == summarySessionId
end

local function fadeRemainingVictoryTexts()
	local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for _, guiObj in PlayerGui:GetChildren() do
		if guiObj:IsA("ScreenGui") and string.sub(guiObj.Name, -9) == "VictoryUI" then
			for _, desc in guiObj:GetDescendants() do
				if desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox") then
					if desc.TextTransparency < 1 then
						TweenService:Create(desc, tweenInfo, {
							TextTransparency = 1,
							TextStrokeTransparency = 1,
						}):Play()
					end
				end
			end
		end
	end
end

local function teardownSummary()
	summarySessionId += 1

	local currentThread = coroutine.running()
	for _, th in activeThreads do
		if th ~= currentThread then
			pcall(task.cancel, th)
		end
	end
	table.clear(activeThreads)

	for _, tween in activeTweens do
		pcall(function()
			tween:Cancel()
		end)
	end
	table.clear(activeTweens)

	for _, conn in activeConns do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(activeConns)

	for spark in activeSparks do
		if spark.Parent then
			spark:Destroy()
		end
	end
	table.clear(activeSparks)

	if activeGui then
		activeGui:Destroy()
		activeGui = nil
	end

	if savedMouseIconEnabled ~= nil then
		UserInputService.MouseIconEnabled = savedMouseIconEnabled
		savedMouseIconEnabled = nil
	end
	if savedMouseBehavior ~= nil then
		UserInputService.MouseBehavior = savedMouseBehavior
		savedMouseBehavior = nil
	end
end

--------------------------------------------------------------------------------
-- Stage Queue Builder (English Only)
--------------------------------------------------------------------------------

local function buildStages(data: MatchSummaryData): { NotificationStage }
	local stages: { NotificationStage } = {}

	-- Stage 1: Outcome + Character // Role
	local outcome = tostring(data.outcome or (if data.isWinner then "Win" else "Loss"))
	local outcomeTitle = if outcome == "Win" then "VICTORY" elseif outcome == "Draw" then "DRAW" else "DEFEAT"
	local outcomeColor = if outcome == "Win"
		then COLORS.VictoryText
		elseif outcome == "Draw" then COLORS.DrawText
		else COLORS.DefeatText

	local charName = string.upper(tostring(data.characterName or data.characterId or "UNKNOWN"))
	local roleText = if data.role == "Killer" then "KILLER" else "SURVIVOR"

	table.insert(stages, {
		TopText = outcomeTitle,
		TopSize = 28,
		TopColor = outcomeColor,
		TopFont = FONT_TITLE,
		TopRichText = false,
		BottomText = `{charName}  //  {roleText}`,
		BottomSize = 14,
		BottomColor = COLORS.SubText,
		BottomFont = FONT_MONO,
		BottomRichText = false,
	})

	-- Stage 2: Rewards (+Coins · LVL X)
	local earnedCoins = math.max(0, math.floor(tonumber(data.earnedCoins) or 0))
	local prevLvl = math.max(1, math.floor(tonumber(data.prevMasteryLevel) or 1))
	local newLvl = math.max(prevLvl, math.floor(tonumber(data.newMasteryLevel) or prevLvl))
	local newXP = math.max(0, math.floor(tonumber(data.newMasteryXP) or 0))
	local maxXP = math.max(1, math.floor(tonumber(data.maxMasteryXP) or 100))
	local rewardSub = if newLvl > prevLvl
		then `LEVEL UP  ·  {newXP} / {maxXP} XP`
		else `MASTERY  ·  {newXP} / {maxXP} XP`

	table.insert(stages, {
		TopText = `+{earnedCoins} COINS  ·  LVL {newLvl}`,
		TopSize = 16,
		TopColor = COLORS.PrimaryText,
		TopFont = FONT_MONO,
		TopRichText = false,
		BottomText = rewardSub,
		BottomSize = 12,
		BottomColor = if newLvl > prevLvl then COLORS.GoldBeam else COLORS.SubText,
		BottomFont = FONT_MONO,
		BottomRichText = false,
	})

	-- Stage 3 (Ranked only): RANKED MMR + newMMR (delta)
	if data.matchMode == "Ranked" then
		local prevMMR = math.max(0, math.floor(tonumber(data.prevMMR) or 1000))
		local newMMR = math.max(0, math.floor(tonumber(data.newMMR) or prevMMR))
		local delta = math.floor(tonumber(data.mmrDelta) or (newMMR - prevMMR))

		local deltaHex: string
		local deltaStr: string
		if delta > 0 then
			deltaHex = "#8ed4a6" -- muted sage green
			deltaStr = `+{delta}`
		elseif delta < 0 then
			deltaHex = "#d6828a" -- muted dusty red
			deltaStr = tostring(delta)
		else
			deltaHex = "#b8bcc8" -- muted neutral gray
			deltaStr = "±0"
		end

		local mmrLabel = if data.superLmsBonus == true
			then "RANKED MMR  ·  SUPER LMS BONUS"
			else "RANKED MMR"

		table.insert(stages, {
			TopText = mmrLabel,
			TopSize = 12,
			TopColor = COLORS.MutedLabel,
			TopFont = FONT_MONO,
			TopRichText = false,
			BottomText = `{newMMR} <font color="{deltaHex}">({deltaStr})</font>`,
			BottomSize = 26,
			BottomColor = COLORS.PrimaryText,
			BottomFont = FONT_TITLE,
			BottomRichText = true,
		})
	end

	return stages
end

--------------------------------------------------------------------------------
-- Sparks Along GoldDivider
--------------------------------------------------------------------------------

local function spawnGoldenSparks(sessionId: number, parent: Instance)
	local count = math.random(7, 10)
	for i = 1, count do
		if sessionId ~= summarySessionId then
			return
		end
		local px = math.random(2, 3)
		local spark = Instance.new("Frame")
		spark.Name = "GoldSpark"
		spark.AnchorPoint = Vector2.new(0.5, 0.5)
		spark.Size = UDim2.fromOffset(px, px)
		spark.BackgroundColor3 = COLORS.GoldSpark
		spark.BackgroundTransparency = 0.08
		spark.BorderSizePixel = 0
		spark.ZIndex = 16

		-- Spread along the expanding line width
		local frac = ((i - 0.5) / count - 0.5) * 2 -- -1..+1
		local jitterX = (math.random() - 0.5) * 32
		local startOffsetX = math.round(frac * (LINE_TARGET_WIDTH * 0.44) + jitterX)
		local startOffsetY = math.random(-2, 2)

		spark.Position = UDim2.new(
			ZONE_POS.X.Scale,
			ZONE_POS.X.Offset + startOffsetX,
			ZONE_POS.Y.Scale,
			ZONE_POS.Y.Offset + startOffsetY
		)
		spark.Parent = parent
		activeSparks[spark] = true

		local driftX = math.round(frac * math.random(8, 22) + (math.random() - 0.5) * 10)
		local driftY = -math.random(10, 25)
		local life = TIMING.SparkMinLife + math.random() * (TIMING.SparkMaxLife - TIMING.SparkMinLife)

		local tween = trackTween(
			spark,
			TweenInfo.new(life, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{
				Position = UDim2.new(
					ZONE_POS.X.Scale,
					ZONE_POS.X.Offset + startOffsetX + driftX,
					ZONE_POS.Y.Scale,
					ZONE_POS.Y.Offset + startOffsetY + driftY
				),
				BackgroundTransparency = 1,
			}
		)

		trackConn(tween.Completed:Connect(function()
			activeSparks[spark] = nil
			if spark.Parent then
				spark:Destroy()
			end
		end))
	end
end

--------------------------------------------------------------------------------
-- Minimalist Match Summary Builder & Stage Sequencer
--------------------------------------------------------------------------------

local function showMatchSummary(data: MatchSummaryData)
	teardownSummary()
	fadeRemainingVictoryTexts()

	local mySession = summarySessionId

	savedMouseIconEnabled = UserInputService.MouseIconEnabled
	savedMouseBehavior = UserInputService.MouseBehavior
	UserInputService.MouseIconEnabled = true
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default

	local gui = Instance.new("ScreenGui")
	gui.Name = "MatchSummaryUI"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 150
	gui.Parent = PlayerGui
	activeGui = gui

	-- Root transparent container (no dark backdrop, no cards, no UIStroke)
	local root = Instance.new("Frame")
	root.Name = "MinimalistRoot"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.Parent = gui

	-- Glowing golden beam (GoldDivider) in lower third center
	local goldDivider = Instance.new("Frame")
	goldDivider.Name = "GoldDivider"
	goldDivider.AnchorPoint = Vector2.new(0.5, 0.5)
	goldDivider.Position = ZONE_POS
	goldDivider.Size = UDim2.fromOffset(0, LINE_HEIGHT)
	goldDivider.BackgroundColor3 = COLORS.GoldBeam
	goldDivider.BackgroundTransparency = 0
	goldDivider.BorderSizePixel = 0
	goldDivider.ZIndex = 15
	goldDivider.Parent = root

	local lineGradient = Instance.new("UIGradient")
	lineGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 1.0),
		NumberSequenceKeypoint.new(0.18, 0.35),
		NumberSequenceKeypoint.new(0.5, 0.0),
		NumberSequenceKeypoint.new(0.82, 0.35),
		NumberSequenceKeypoint.new(1.0, 1.0),
	})
	lineGradient.Parent = goldDivider

	-- Top clip mask (above GoldDivider)
	local topMask = Instance.new("Frame")
	topMask.Name = "TopTextMask"
	topMask.AnchorPoint = Vector2.new(0.5, 1)
	topMask.Position = UDim2.new(ZONE_POS.X.Scale, ZONE_POS.X.Offset, ZONE_POS.Y.Scale, ZONE_POS.Y.Offset - 10)
	topMask.Size = UDim2.fromOffset(520, 38)
	topMask.BackgroundTransparency = 1
	topMask.BorderSizePixel = 0
	topMask.ClipsDescendants = true
	topMask.ZIndex = 14
	topMask.Parent = root

	local topLabel = Instance.new("TextLabel")
	topLabel.Name = "TopLabel"
	topLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	topLabel.Position = UDim2.new(0.5, 0, 0.5, -34)
	topLabel.Size = UDim2.new(1, 0, 1, 0)
	topLabel.BackgroundTransparency = 1
	topLabel.BorderSizePixel = 0
	topLabel.FontFace = FONT_TITLE
	topLabel.TextSize = 28
	topLabel.TextColor3 = COLORS.PrimaryText
	topLabel.TextTransparency = 1
	topLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	topLabel.TextStrokeTransparency = 1
	topLabel.Text = ""
	topLabel.ZIndex = 15
	topLabel.Parent = topMask

	-- Bottom clip mask (below GoldDivider)
	local bottomMask = Instance.new("Frame")
	bottomMask.Name = "BottomTextMask"
	bottomMask.AnchorPoint = Vector2.new(0.5, 0)
	bottomMask.Position = UDim2.new(ZONE_POS.X.Scale, ZONE_POS.X.Offset, ZONE_POS.Y.Scale, ZONE_POS.Y.Offset + 10)
	bottomMask.Size = UDim2.fromOffset(520, 34)
	bottomMask.BackgroundTransparency = 1
	bottomMask.BorderSizePixel = 0
	bottomMask.ClipsDescendants = true
	bottomMask.ZIndex = 14
	bottomMask.Parent = root

	local bottomLabel = Instance.new("TextLabel")
	bottomLabel.Name = "BottomLabel"
	bottomLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	bottomLabel.Position = UDim2.new(0.5, 0, 0.5, -28)
	bottomLabel.Size = UDim2.new(1, 0, 1, 0)
	bottomLabel.BackgroundTransparency = 1
	bottomLabel.BorderSizePixel = 0
	bottomLabel.FontFace = FONT_MONO
	bottomLabel.TextSize = 14
	bottomLabel.TextColor3 = COLORS.SubText
	bottomLabel.TextTransparency = 1
	bottomLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	bottomLabel.TextStrokeTransparency = 1
	bottomLabel.Text = ""
	bottomLabel.ZIndex = 15
	bottomLabel.Parent = bottomMask

	-- Minimalist RETURN TO LOBBY button (sharp corners, thin 1px golden-gray underline, hidden until finale)
	local lobbySeconds = math.max(1, math.floor(tonumber(data.lobbyTimer) or 10))
	local remainingSeconds = lobbySeconds

	local returnButton = Instance.new("TextButton")
	returnButton.Name = "ReturnToLobbyButton"
	returnButton.AnchorPoint = Vector2.new(0.5, 0.5)
	returnButton.Position = UDim2.new(0.5, 0, 0.92, 0)
	returnButton.Size = UDim2.fromOffset(196, 30)
	returnButton.BackgroundColor3 = COLORS.ButtonBg
	returnButton.BackgroundTransparency = 1
	returnButton.BorderSizePixel = 0
	returnButton.AutoButtonColor = false
	returnButton.Modal = true
	returnButton.Active = false
	returnButton.Visible = false
	returnButton.FontFace = FONT_MONO
	returnButton.TextSize = 12
	returnButton.TextColor3 = COLORS.PrimaryText
	returnButton.TextTransparency = 1
	returnButton.TextStrokeColor3 = Color3.new(0, 0, 0)
	returnButton.TextStrokeTransparency = 1
	returnButton.Text = `RETURN TO LOBBY  ({remainingSeconds})`
	returnButton.ZIndex = 20
	returnButton.Parent = root

	local btnLine = Instance.new("Frame")
	btnLine.Name = "Underline"
	btnLine.AnchorPoint = Vector2.new(0.5, 1)
	btnLine.Position = UDim2.new(0.5, 0, 1, 0)
	btnLine.Size = UDim2.new(0, 0, 0, 1)
	btnLine.BackgroundColor3 = COLORS.ButtonLine
	btnLine.BackgroundTransparency = 0.25
	btnLine.BorderSizePixel = 0
	btnLine.ZIndex = 21
	btnLine.Parent = returnButton

	local btnLineGrad = Instance.new("UIGradient")
	btnLineGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 0.85),
		NumberSequenceKeypoint.new(0.5, 0.0),
		NumberSequenceKeypoint.new(1.0, 0.85),
	})
	btnLineGrad.Parent = btnLine

	local buttonRevealed = false
	local clickedReturn = false

	local function revealReturnButton()
		if buttonRevealed or mySession ~= summarySessionId then
			return
		end
		buttonRevealed = true
		returnButton.Visible = true
		returnButton.Active = true
		returnButton.Text = `RETURN TO LOBBY  ({remainingSeconds})`

		trackTween(returnButton, TweenInfo.new(TIMING.ButtonReveal, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.88,
			TextTransparency = 0.08,
			TextStrokeTransparency = TEXT_SHADOW_TRANSPARENCY,
		})
		trackTween(btnLine, TweenInfo.new(TIMING.ButtonLineOpen, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Size = UDim2.new(1, 0, 0, 1),
		})
	end

	trackConn(returnButton.MouseEnter:Connect(function()
		if not buttonRevealed or clickedReturn then
			return
		end
		trackTween(returnButton, TweenInfo.new(0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.78,
			TextTransparency = 0,
		})
		trackTween(btnLine, TweenInfo.new(0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			BackgroundColor3 = COLORS.ButtonHoverLine,
			BackgroundTransparency = 0,
		})
	end))

	trackConn(returnButton.MouseLeave:Connect(function()
		if not buttonRevealed or clickedReturn then
			return
		end
		trackTween(returnButton, TweenInfo.new(0.32, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.88,
			TextTransparency = 0.08,
		})
		trackTween(btnLine, TweenInfo.new(0.32, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			BackgroundColor3 = COLORS.ButtonLine,
			BackgroundTransparency = 0.25,
		})
	end))

	trackConn(returnButton.Activated:Connect(function()
		if not buttonRevealed or clickedReturn or mySession ~= summarySessionId then
			return
		end
		clickedReturn = true
		teardownSummary()
		if data.localPreview == true then
			summaryBridge:Fire("ResetVictory")
		else
			Remotes.Events.RequestReturnToLobby:FireServer()
		end
	end))

	-- Sequential notification cycle coroutine; 10s lobby countdown starts ONLY after all texts finish
	local stages = buildStages(data)
	local queueThread = task.spawn(function()
		if not waitSafe(mySession, TIMING.InitialDelay) then
			return
		end

		for index, stage in stages do
			if mySession ~= summarySessionId then
				return
			end

			-- Prepare stage text hidden above clip masks
			topLabel.FontFace = stage.TopFont
			topLabel.TextSize = stage.TopSize
			topLabel.TextColor3 = stage.TopColor
			topLabel.RichText = stage.TopRichText
			topLabel.Text = stage.TopText
			topLabel.Position = UDim2.new(0.5, 0, 0.5, -34)
			topLabel.TextTransparency = 1
			topLabel.TextStrokeTransparency = 1

			bottomLabel.FontFace = stage.BottomFont
			bottomLabel.TextSize = stage.BottomSize
			bottomLabel.TextColor3 = stage.BottomColor
			bottomLabel.RichText = stage.BottomRichText
			bottomLabel.Text = stage.BottomText
			bottomLabel.Position = UDim2.new(0.5, 0, 0.5, -28)
			bottomLabel.TextTransparency = 1
			bottomLabel.TextStrokeTransparency = 1

			-- 1. Smoothly expand GoldDivider outward from center (0 -> 360px, 0.65s, Cubic Out)
			goldDivider.Size = UDim2.fromOffset(0, LINE_HEIGHT)
			trackTween(
				goldDivider,
				TweenInfo.new(TIMING.LineOpen, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
				{ Size = UDim2.fromOffset(LINE_TARGET_WIDTH, LINE_HEIGHT) }
			)

			-- 2. Spawn 7–10 slow drifting golden sparks along the beam
			spawnGoldenSparks(mySession, root)

			if not waitSafe(mySession, TIMING.LineLead) then
				return
			end

			-- 3. Smoothly glide text top-down from void mask (0.65s, Cubic Out, TextTransparency -> 0)
			trackTween(
				topLabel,
				TweenInfo.new(TIMING.TextDrop, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
				{
					Position = UDim2.new(0.5, 0, 0.5, 0),
					TextTransparency = 0,
					TextStrokeTransparency = TEXT_SHADOW_TRANSPARENCY,
				}
			)

			if not waitSafe(mySession, TIMING.SubStagger) then
				return
			end

			trackTween(
				bottomLabel,
				TweenInfo.new(TIMING.TextDrop, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
				{
					Position = UDim2.new(0.5, 0, 0.5, 0),
					TextTransparency = 0,
					TextStrokeTransparency = TEXT_SHADOW_TRANSPARENCY,
				}
			)

			if not waitSafe(mySession, TIMING.TextDrop) then
				return
			end

			-- 4. Hold notification calmly on screen (1.50s)
			if not waitSafe(mySession, TIMING.Hold) then
				return
			end

			-- 5. Smoothly dissolve text IN PLACE + collapse GoldDivider back to center (0.65s, Sine InOut)
			trackTween(
				topLabel,
				TweenInfo.new(TIMING.FadeAndClose, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{
					TextTransparency = 1,
					TextStrokeTransparency = 1,
				}
			)
			trackTween(
				bottomLabel,
				TweenInfo.new(TIMING.FadeAndClose, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{
					TextTransparency = 1,
					TextStrokeTransparency = 1,
				}
			)
			trackTween(
				goldDivider,
				TweenInfo.new(TIMING.FadeAndClose, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{ Size = UDim2.fromOffset(0, LINE_HEIGHT) }
			)

			if not waitSafe(mySession, TIMING.FadeAndClose) then
				return
			end

			-- 6. Calm pause before next stage (0.35s)
			if index < #stages then
				if not waitSafe(mySession, TIMING.StageGap) then
					return
				end
			end
		end

		-- All texts have completed: reveal RETURN TO LOBBY and start the 10-second countdown now
		if not waitSafe(mySession, TIMING.ButtonRevealDelay) then
			return
		end
		revealReturnButton()

		while remainingSeconds >= 0 and mySession == summarySessionId do
			if returnButton.Parent then
				returnButton.Text = `RETURN TO LOBBY  ({remainingSeconds})`
			end
			if remainingSeconds == 0 then
				if data.localPreview == true then
					if waitSafe(mySession, 0.25) then
						teardownSummary()
						summaryBridge:Fire("ResetVictory")
					end
				end
				break
			end
			if not waitSafe(mySession, 1) then
				return
			end
			remainingSeconds -= 1
		end
	end)
	table.insert(activeThreads, queueThread)
end

--------------------------------------------------------------------------------
-- Remote & Local Bridge Listeners
--------------------------------------------------------------------------------

Remotes.Events.ShowMatchSummary.OnClientEvent:Connect(function(payload: unknown)
	if type(payload) == "table" then
		showMatchSummary(payload :: MatchSummaryData)
	end
end)

Remotes.Events.CloseMatchSummary.OnClientEvent:Connect(function()
	teardownSummary()
end)

summaryBridge.Event:Connect(function(action: unknown, payload: unknown)
	if action == "Show" and type(payload) == "table" then
		showMatchSummary(payload :: MatchSummaryData)
	elseif action == "Close" then
		teardownSummary()
	end
end)
