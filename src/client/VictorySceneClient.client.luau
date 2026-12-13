--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local PlayVictoryEvent = Remotes:WaitForChild("PlayVictoryScene") :: RemoteEvent
local ResetVictoryEvent = Remotes:WaitForChild("ResetVictoryScene") :: RemoteEvent

local activeScene: Model? = nil
local activeConn: RBXScriptConnection? = nil
local savedAmbient = Lighting.Ambient
local savedOutdoor = Lighting.OutdoorAmbient

local Utils = {}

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
		Camera.CFrame = Camera.CFrame * CFrame.new(offset)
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
	activeConn = RunService.RenderStepped:Connect(function(dt)
		Camera.CFrame = Camera.CFrame * CFrame.new(0, 0, -0.04 * dt)
	end)

	onShowUI()
end

PlayVictoryEvent.OnClientEvent:Connect(function(killerId: string, skinId: string, resultsData: any)
	savedAmbient = Lighting.Ambient
	savedOutdoor = Lighting.OutdoorAmbient

	local scenePrefab = ReplicatedStorage.VictoryScenes:FindFirstChild(killerId)
	local moduleScript = ReplicatedStorage.VictoryScenesModules:FindFirstChild(killerId) :: ModuleScript?
	if not scenePrefab or not moduleScript then return end

	local scene = scenePrefab:Clone()
	scene:PivotTo(CFrame.new(0, 5000, 0))
	scene.Parent = workspace
	activeScene = scene

	Camera.CameraType = Enum.CameraType.Scriptable
	local sceneModule = require(moduleScript) :: any
	sceneModule.Play(scene, resultsData, Utils)
end)

ResetVictoryEvent.OnClientEvent:Connect(function()
	if activeConn then activeConn:Disconnect(); activeConn = nil end
	if activeScene then activeScene:Destroy(); activeScene = nil end
	Lighting.Ambient = savedAmbient
	Lighting.OutdoorAmbient = savedOutdoor
	Camera.CameraType = Enum.CameraType.Custom
end)
