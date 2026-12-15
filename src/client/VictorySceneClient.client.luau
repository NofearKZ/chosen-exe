--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local PlayVictoryEvent = Remotes:WaitForChild("PlayVictoryScene") :: RemoteEvent
local ResetVictoryEvent = Remotes:WaitForChild("ResetVictoryScene") :: RemoteEvent
local FadeVictoryTextEvent = Remotes:WaitForChild("FadeVictoryText") :: RemoteEvent

local MK11_FREEZE_HOLD_SECONDS = 1.50
local FADE_DURATION = 0.35
local FALLBACK_DARKEN_SECONDS = 1.05
local FALLBACK_DARKEN_HOLD_SECONDS = 1.25
local FALLBACK_DARKEN_ALPHA = 0.52 -- конечная прозрачность чёрного экрана (0.52 = мягкое кинематографичное затемнение)

-- Киллеры с полноценной 3D Win Animation (если киллер не в списке или префаб отсутствует — фриз + затемнение -> итоги)
local KILLERS_WITH_CUTSCENE: { [string]: boolean } = {
	OriginalX = true,
}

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

local activeScene: Model? = nil
local activeConn: RBXScriptConnection? = nil
local fallbackGui: ScreenGui? = nil
local fallbackCC: ColorCorrectionEffect? = nil
local fallbackTweens: { Tween } = {}
local hiddenFallbackGuis: { ScreenGui } = {}
local savedAmbient = Lighting.Ambient
local savedOutdoor = Lighting.OutdoorAmbient
local activeKillerId = ""
local activeResultsData: any = nil
local victoryGeneration = 0

local Utils = {}

-- Плавно скрывает "I AM GOD" и любые другие надписи победной сцены (0.35 сек, TextTransparency -> 1)
local function fadeVictoryTexts()
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return
	end
	local tweenInfo = TweenInfo.new(FADE_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for _, guiObj in playerGui:GetChildren() do
		if guiObj:IsA("ScreenGui") and string.sub(guiObj.Name, -9) == "VictoryUI" then
			for _, desc in guiObj:GetDescendants() do
				if desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox") then
					TweenService:Create(desc, tweenInfo, {
						TextTransparency = 1,
						TextStrokeTransparency = 1,
					}):Play()
				end
			end
		end
	end
end

local function cleanupVictoryScene()
	victoryGeneration += 1
	if activeConn then
		activeConn:Disconnect()
		activeConn = nil
	end
	if activeScene then
		activeScene:Destroy()
		activeScene = nil
	end
	for _, tw in fallbackTweens do
		pcall(function()
			tw:Cancel()
		end)
	end
	table.clear(fallbackTweens)
	if fallbackGui then
		fallbackGui:Destroy()
		fallbackGui = nil
	end
	if fallbackCC then
		fallbackCC:Destroy()
		fallbackCC = nil
	end
	for _, savedGui in hiddenFallbackGuis do
		if savedGui.Parent then
			savedGui.Enabled = true
		end
	end
	table.clear(hiddenFallbackGuis)
	activeKillerId = ""
	activeResultsData = nil
	LocalPlayer:SetAttribute("VictorySceneActive", nil)
	Lighting.Ambient = savedAmbient
	Lighting.OutdoorAmbient = savedOutdoor

	local cam = workspace.CurrentCamera
	if cam then
		cam.CameraType = Enum.CameraType.Custom
		local char = LocalPlayer.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		if hum then
			cam.CameraSubject = hum
		end
	end
end

local function buildLocalSummaryPayload(killerId: string, resultsData: any): { [string]: any }
	local killerCfg = GameConfigs.Killers[killerId]
	local displayName = if killerCfg ~= nil then killerCfg.DisplayName else (if killerId ~= "" then killerId else "Original X")

	if type(resultsData) == "table" and (resultsData.matchMode ~= nil or resultsData.earnedCoins ~= nil) then
		local payload = table.clone(resultsData)
		payload.characterId = payload.characterId or killerId
		payload.characterName = payload.characterName or displayName
		payload.matchMode = payload.matchMode or "Ranked"
		payload.role = payload.role or "Killer"
		if payload.isWinner == nil then
			payload.isWinner = true
		end
		payload.outcome = payload.outcome or (if payload.isWinner then "Win" else "Loss")
		payload.lobbyTimer = payload.lobbyTimer or 10
		payload.localPreview = true
		return payload
	end

	return {
		matchMode = "Ranked",
		isWinner = true,
		outcome = "Win",
		role = "Killer",
		reason = "AllResolved",
		earnedCoins = 165,
		characterId = if killerId ~= "" then killerId else "OriginalX",
		characterName = displayName,
		prevMasteryLevel = 1,
		prevMasteryXP = 90,
		newMasteryLevel = 2,
		newMasteryXP = 40,
		maxMasteryXP = 150,
		prevMMR = 1000,
		newMMR = 1032,
		mmrDelta = 32,
		superLmsBonus = false,
		lobbyTimer = 10,
		localPreview = true,
	}
end

function Utils.CameraShake(duration: number, intensity: number)
	local elapsed = 0
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		if elapsed >= duration then
			conn:Disconnect()
			return
		end
		local alpha = 1 - (elapsed / duration)
		local offset = Vector3.new(
			(math.random() - 0.5) * 2 * intensity * alpha,
			(math.random() - 0.5) * 2 * intensity * alpha,
			0
		)
		local cam = workspace.CurrentCamera
		if cam then
			cam.CFrame = cam.CFrame * CFrame.new(offset)
		end
	end)
end

function Utils.EnterMK11FreezeFrame(
	animTrack: AnimationTrack?,
	particles: {ParticleEmitter},
	onShowUI: () -> ()
)
	-- Плавный выход в Slow-Mo -> 0 за 0.4 сек
	if animTrack then
		local steps = 12
		for i = 1, steps do
			animTrack:AdjustSpeed(math.max(0, 1 - (i / steps)))
			task.wait(0.4 / steps)
		end
		animTrack:AdjustSpeed(0)
	end

	-- Заморозка частиц
	for _, p in particles do
		p.TimeScale = 0
	end

	-- Короткий импульс контраста (щелчок кадра MK11)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Contrast = 0.35
	cc.Parent = Lighting
	TweenService:Create(cc, TweenInfo.new(0.25), {Contrast = 0}):Play()
	task.delay(0.3, function() cc:Destroy() end)

	-- Микро-движение камеры, пока открыта статистика
	if activeConn then
		activeConn:Disconnect()
		activeConn = nil
	end
	activeConn = RunService.RenderStepped:Connect(function(dt)
		local cam = workspace.CurrentCamera
		if cam then
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = cam.CFrame * CFrame.new(0, 0, -0.04 * dt)
		end
	end)

	onShowUI()

	-- Если сцена запущена напрямую через PlayVictoryScene (например, тест из консоли Studio
	-- или кастомный триггер без MatchVictoryHandler.PlayKillerCutscene), сами запускаем
	-- удержание стоп-кадра -> затухание "I AM GOD" -> показ экрана итогов MatchSummaryUI.
	local managedByServer = type(activeResultsData) == "table" and activeResultsData.managedByServer == true
	if not managedByServer then
		local myGen = victoryGeneration
		local killerIdSnapshot = activeKillerId
		local resultsSnapshot = activeResultsData
		task.delay(MK11_FREEZE_HOLD_SECONDS, function()
			if myGen ~= victoryGeneration then
				return
			end
			fadeVictoryTexts()
			task.delay(FADE_DURATION, function()
				if myGen ~= victoryGeneration then
					return
				end
				summaryBridge:Fire("Show", buildLocalSummaryPayload(killerIdSnapshot, resultsSnapshot))
			end)
		end)
	end
end

FadeVictoryTextEvent.OnClientEvent:Connect(fadeVictoryTexts)

local function playFallbackDarken(killerId: string, resultsData: any)
	activeKillerId = killerId
	activeResultsData = resultsData
	LocalPlayer:SetAttribute("VictorySceneActive", true)

	-- Фиксируем камеру на текущем кадре (игроки уже заморожены на сервере и в MovementController)
	local cam = workspace.CurrentCamera
	if cam then
		cam.CameraType = Enum.CameraType.Scriptable
	end

	-- Скрываем боевой HUD на время затемнения и подсчёта итогов
	local playerGui = LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui
	for _, child in playerGui:GetChildren() do
		if
			child:IsA("ScreenGui")
			and child.Enabled
			and child.Name ~= "MatchSummaryUI"
			and child.Name ~= "FallbackVictoryUI"
		then
			child.Enabled = false
			table.insert(hiddenFallbackGuis, child)
		end
	end

	-- Плавное затемнение экрана (DisplayOrder = 95 — поверх HUD, но строго под MatchSummaryUI с DisplayOrder = 150)
	local gui = Instance.new("ScreenGui")
	gui.Name = "FallbackVictoryUI"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 95
	gui.Parent = playerGui
	fallbackGui = gui

	local dimFrame = Instance.new("Frame")
	dimFrame.Name = "DarkenOverlay"
	dimFrame.Size = UDim2.fromScale(1, 1)
	dimFrame.Position = UDim2.fromScale(0, 0)
	dimFrame.BackgroundColor3 = Color3.new(0, 0, 0)
	dimFrame.BackgroundTransparency = 1
	dimFrame.BorderSizePixel = 0
	dimFrame.Parent = gui

	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "FallbackVictoryDarkenCC"
	cc.Brightness = 0
	cc.Saturation = 0
	cc.Contrast = 0
	cc.Parent = Lighting
	fallbackCC = cc

	local fadeInfo = TweenInfo.new(FALLBACK_DARKEN_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local dimTween = TweenService:Create(dimFrame, fadeInfo, { BackgroundTransparency = FALLBACK_DARKEN_ALPHA })
	local ccTween = TweenService:Create(cc, fadeInfo, {
		Brightness = -0.22,
		Saturation = -0.45,
		Contrast = 0.08,
	})
	table.insert(fallbackTweens, dimTween)
	table.insert(fallbackTweens, ccTween)
	dimTween:Play()
	ccTween:Play()

	-- Если вызвано напрямую (без MatchVictoryHandler.PlayKillerCutscene), запускаем локальный превью-показ итогов
	local managedByServer = type(resultsData) == "table" and resultsData.managedByServer == true
	if not managedByServer then
		local myGen = victoryGeneration
		task.delay(FALLBACK_DARKEN_HOLD_SECONDS, function()
			if myGen ~= victoryGeneration then
				return
			end
			summaryBridge:Fire("Show", buildLocalSummaryPayload(killerId, resultsData))
		end)
	end
end

PlayVictoryEvent.OnClientEvent:Connect(function(killerId: string, skinId: string, resultsData: any)
	-- Очищаем предыдущую сцену и сводку, если они ещё активны
	cleanupVictoryScene()
	summaryBridge:Fire("Close")

	savedAmbient = Lighting.Ambient
	savedOutdoor = Lighting.OutdoorAmbient

	local forceFallback = type(resultsData) == "table" and resultsData.fallbackDarken == true
	local scenesFolder = ReplicatedStorage:FindFirstChild("VictoryScenes")
	local modulesFolder = ReplicatedStorage:FindFirstChild("VictoryScenesModules")
	local scenePrefab = if scenesFolder then scenesFolder:FindFirstChild(killerId) else nil
	local moduleScript = if modulesFolder then modulesFolder:FindFirstChild(killerId) else nil

	if forceFallback or KILLERS_WITH_CUTSCENE[killerId] ~= true or not scenePrefab or not moduleScript or not moduleScript:IsA("ModuleScript") then
		playFallbackDarken(killerId, resultsData)
		return
	end

	activeKillerId = killerId
	activeResultsData = resultsData
	LocalPlayer:SetAttribute("VictorySceneActive", true)

	local scene = scenePrefab:Clone()
	scene:PivotTo(CFrame.new(0, 5000, 0))
	scene.Parent = workspace
	activeScene = scene

	Camera = workspace.CurrentCamera
	Camera.CameraType = Enum.CameraType.Scriptable
	local sceneModule = require(moduleScript) :: any
	sceneModule.Play(scene, resultsData, Utils)
end)

ResetVictoryEvent.OnClientEvent:Connect(cleanupVictoryScene)

summaryBridge.Event:Connect(function(action: unknown)
	if action == "ResetVictory" then
		cleanupVictoryScene()
	end
end)
