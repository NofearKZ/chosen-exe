--!strict
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local CONFIG = {
	NormalLaughId = "rbxassetid://0",
	GlitchId = "rbxassetid://0",
	KefkaLaughId = "rbxassetid://0",
	StaticImageId = "rbxassetid://0", -- VHS/SMD помехи
}

local ClassicXScene = {}

local function playSound(parent: Instance, id: string, vol: number)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = vol
	s.Parent = parent
	s:Play()
	s.Ended:Connect(function() s:Destroy() end)
	return s
end

function ClassicXScene.Play(scene: Model, resultsData: any, utils: any)
	local camera = workspace.CurrentCamera
	local camPart = scene:WaitForChild("CameraPart") :: BasePart
	local goldRing = scene:WaitForChild("GoldRing") :: BasePart
	local rig = scene:WaitForChild("KillerRig") :: Model
	local torso = rig:WaitForChild("Torso") :: BasePart
	local shoulder = torso:WaitForChild("Right Shoulder") :: Motor6D
	local neck = torso:WaitForChild("Neck") :: Motor6D
	local leftShoulder = torso:FindFirstChild("Left Shoulder") :: Motor6D?
	local eyes = rig:FindFirstChild("GlowingEyes") :: BasePart?

	local baseShoulder = shoulder.C0
	local baseNeck = neck.C0
	local baseGoldColor = goldRing.Color
	local baseRingCFrame = goldRing.CFrame

	camera.CFrame = camPart.CFrame
	Lighting.Ambient = Color3.fromRGB(180, 180, 180)
	Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
	if eyes then eyes.Transparency = 1 end

	-- 0.0–1.8: киллер машет пальцем
	playSound(scene, CONFIG.NormalLaughId, 1)
	task.spawn(function()
		for i = 1, 6 do
			local angle = if i % 2 == 0 then -0.35 else 0.35
			TweenService:Create(shoulder, TweenInfo.new(0.15), {
				C0 = baseShoulder * CFrame.Angles(0, 0, math.rad(90) + angle)
			}):Play()
			task.wait(0.3)
		end
	end)
	task.wait(1.8)

	-- 1.8–2.1: помехи
	local gui = Instance.new("ScreenGui")
	gui.Name = "ClassicXGlitchUI"
	gui.IgnoreGuiInset = true
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local noise = Instance.new("ImageLabel")
	noise.Size = UDim2.fromScale(1, 1)
	noise.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	noise.Image = CONFIG.StaticImageId
	noise.ImageTransparency = 0.1
	noise.Parent = gui

	playSound(scene, CONFIG.GlitchId, 1.2)
	utils.CameraShake(0.25, 0.3)
	task.wait(0.25)
	gui:Destroy()
	task.wait(0.05)

	-- 2.1–3.2: багрово-чёрный переход
	Lighting.Ambient = Color3.fromRGB(40, 5, 10)
	Lighting.OutdoorAmbient = Color3.fromRGB(40, 5, 10)
	goldRing.Color = Color3.fromRGB(70, 0, 0)
	TweenService:Create(goldRing, TweenInfo.new(0.4), {
		CFrame = baseRingCFrame * CFrame.Angles(0, 0, math.rad(22))
	}):Play()

	TweenService:Create(neck, TweenInfo.new(0.2), {
		C0 = baseNeck * CFrame.Angles(0, 0, math.rad(40))
	}):Play()
	TweenService:Create(shoulder, TweenInfo.new(0.3), {
		C0 = baseShoulder * CFrame.Angles(math.rad(-50), 0, math.rad(130))
	}):Play()
	if leftShoulder then
		TweenService:Create(leftShoulder, TweenInfo.new(0.3), {
			C0 = leftShoulder.C0 * CFrame.Angles(math.rad(40), 0, math.rad(-70))
		}):Play()
	end
	if eyes then eyes.Transparency = 0 end
	playSound(scene, CONFIG.KefkaLaughId, 1.3)
	utils.CameraShake(0.4, 0.35)
	task.wait(1.1)

	-- 3.2+: фриз-кадр
	utils.EnterMK11FreezeFrame(nil, {}, function()
		-- Сюда подключается панель статистики матча
	end)
end

return ClassicXScene
