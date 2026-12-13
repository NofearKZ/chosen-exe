--!strict
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local CONFIG = {
	PortalHumId = "rbxassetid://0",      -- Вставь ID гула портала
	StingerLaughId = "rbxassetid://0",   -- Файл 9 (аккорд + смех)
	ScreamId = "rbxassetid://0",         -- Файл 1 (Sonic.exe scream)
}

-- Смещения RootPart относительно исходного CFrame рига в префабе
local ROOT_OFFSETS = {
	Hidden = Vector3.new(0, 0, 4),        -- Утоплен за чёрной плоскостью кольца
	GripRing = Vector3.new(0, 0, 0.8),    -- Выход корпуса из кольца
	LungeScream = Vector3.new(0, 0.3, -3.2), -- Резкий вылет в камеру
}

type BonePose = { [string]: CFrame }

type PoseConfig = {
	LerpSpeed: number,
	BreathAmount: number,
	TwitchAmount: number,
	Bones: BonePose,
}

type EyeEntry = {
	Part: BasePart,
	Offset: CFrame,
}

-- Целевые углы поворота костей (Bone.Transform) в градусах для быстрой настройки осей в Studio
local POSES: { [string]: PoseConfig } = {
	-- 0.0–1.0с: хищная сгорбленная поза позади портала
	Hidden = {
		LerpSpeed = 12,
		BreathAmount = 1.0,
		TwitchAmount = 0.0,
		Bones = {
			LowerTorso = CFrame.Angles(math.rad(10), math.rad(0), math.rad(0)),
			UpperTorso = CFrame.Angles(math.rad(28), math.rad(0), math.rad(0)),
			Head = CFrame.Angles(math.rad(-12), math.rad(0), math.rad(0)),
			Jaw = CFrame.Angles(math.rad(0), math.rad(0), math.rad(0)),

			LeftUpperArm = CFrame.Angles(math.rad(35), math.rad(15), math.rad(-20)),
			LeftLowerArm = CFrame.Angles(math.rad(75), math.rad(0), math.rad(0)),
			LeftHand = CFrame.Angles(math.rad(15), math.rad(0), math.rad(0)),

			RightUpperArm = CFrame.Angles(math.rad(35), math.rad(-15), math.rad(20)),
			RightLowerArm = CFrame.Angles(math.rad(75), math.rad(0), math.rad(0)),
			RightHand = CFrame.Angles(math.rad(15), math.rad(0), math.rad(0)),

			LeftUpperLeg = CFrame.Angles(math.rad(-18), math.rad(0), math.rad(-5)),
			LeftLowerLeg = CFrame.Angles(math.rad(28), math.rad(0), math.rad(0)),
			LeftFoot = CFrame.Angles(math.rad(-10), math.rad(0), math.rad(0)),

			RightUpperLeg = CFrame.Angles(math.rad(-18), math.rad(0), math.rad(5)),
			RightLowerLeg = CFrame.Angles(math.rad(28), math.rad(0), math.rad(0)),
			RightFoot = CFrame.Angles(math.rad(-10), math.rad(0), math.rad(0)),
		},
	},

	-- 1.0–1.85с: хват за края красного кольца, выход из темноты, взгляд исподлобья
	GripRing = {
		LerpSpeed = 7.5,
		BreathAmount = 1.0,
		TwitchAmount = 0.15,
		Bones = {
			LowerTorso = CFrame.Angles(math.rad(8), math.rad(0), math.rad(0)),
			UpperTorso = CFrame.Angles(math.rad(22), math.rad(0), math.rad(0)),
			Head = CFrame.Angles(math.rad(18), math.rad(0), math.rad(0)),
			Jaw = CFrame.Angles(math.rad(5), math.rad(0), math.rad(0)),

			LeftUpperArm = CFrame.Angles(math.rad(75), math.rad(-35), math.rad(-42)),
			LeftLowerArm = CFrame.Angles(math.rad(30), math.rad(0), math.rad(12)),
			LeftHand = CFrame.Angles(math.rad(-35), math.rad(0), math.rad(-15)),

			RightUpperArm = CFrame.Angles(math.rad(75), math.rad(35), math.rad(42)),
			RightLowerArm = CFrame.Angles(math.rad(30), math.rad(0), math.rad(-12)),
			RightHand = CFrame.Angles(math.rad(-35), math.rad(0), math.rad(15)),

			LeftUpperLeg = CFrame.Angles(math.rad(-10), math.rad(0), math.rad(-4)),
			LeftLowerLeg = CFrame.Angles(math.rad(16), math.rad(0), math.rad(0)),
			RightUpperLeg = CFrame.Angles(math.rad(-10), math.rad(0), math.rad(4)),
			RightLowerLeg = CFrame.Angles(math.rad(16), math.rad(0), math.rad(0)),
		},
	},

	-- 1.85–3.25с: печать "I AM " — неестественный наклон головы к плечу, тик, приоткрытая челюсть
	HeadTilt = {
		LerpSpeed = 3.2,
		BreathAmount = 1.15,
		TwitchAmount = 1.0,
		Bones = {
			LowerTorso = CFrame.Angles(math.rad(6), math.rad(0), math.rad(0)),
			UpperTorso = CFrame.Angles(math.rad(16), math.rad(-4), math.rad(4)),
			Head = CFrame.Angles(math.rad(10), math.rad(8), math.rad(38)),
			Jaw = CFrame.Angles(math.rad(16), math.rad(0), math.rad(0)),

			LeftUpperArm = CFrame.Angles(math.rad(78), math.rad(-32), math.rad(-40)),
			LeftLowerArm = CFrame.Angles(math.rad(28), math.rad(0), math.rad(10)),
			LeftHand = CFrame.Angles(math.rad(-30), math.rad(0), math.rad(-12)),

			RightUpperArm = CFrame.Angles(math.rad(78), math.rad(32), math.rad(40)),
			RightLowerArm = CFrame.Angles(math.rad(28), math.rad(0), math.rad(-10)),
			RightHand = CFrame.Angles(math.rad(-30), math.rad(0), math.rad(12)),

			LeftUpperLeg = CFrame.Angles(math.rad(-8), math.rad(0), math.rad(-4)),
			LeftLowerLeg = CFrame.Angles(math.rad(14), math.rad(0), math.rad(0)),
			RightUpperLeg = CFrame.Angles(math.rad(-8), math.rad(0), math.rad(4)),
			RightLowerLeg = CFrame.Angles(math.rad(14), math.rad(0), math.rad(0)),
		},
	},

	-- 3.25–3.60с: вспышка "GOD" — голова резко прямо в камеру, замах корпусом назад, челюсть шире
	GodFlash = {
		LerpSpeed = 16.0,
		BreathAmount = 0.25,
		TwitchAmount = 0.0,
		Bones = {
			LowerTorso = CFrame.Angles(math.rad(-5), math.rad(0), math.rad(0)),
			UpperTorso = CFrame.Angles(math.rad(-16), math.rad(0), math.rad(0)),
			Head = CFrame.Angles(math.rad(-4), math.rad(0), math.rad(0)),
			Jaw = CFrame.Angles(math.rad(36), math.rad(0), math.rad(0)),

			LeftUpperArm = CFrame.Angles(math.rad(65), math.rad(-45), math.rad(-55)),
			LeftLowerArm = CFrame.Angles(math.rad(55), math.rad(0), math.rad(0)),
			LeftHand = CFrame.Angles(math.rad(-20), math.rad(0), math.rad(0)),

			RightUpperArm = CFrame.Angles(math.rad(65), math.rad(45), math.rad(55)),
			RightLowerArm = CFrame.Angles(math.rad(55), math.rad(0), math.rad(0)),
			RightHand = CFrame.Angles(math.rad(-20), math.rad(0), math.rad(0)),

			LeftUpperLeg = CFrame.Angles(math.rad(-6), math.rad(0), math.rad(-4)),
			LeftLowerLeg = CFrame.Angles(math.rad(10), math.rad(0), math.rad(0)),
			RightUpperLeg = CFrame.Angles(math.rad(-6), math.rad(0), math.rad(4)),
			RightLowerLeg = CFrame.Angles(math.rad(10), math.rad(0), math.rad(0)),
		},
	},

	-- 3.60–3.80с: вылет в камеру — когти прямо в экран, пасть максимально распахнута
	LungeScream = {
		LerpSpeed = 24.0,
		BreathAmount = 0.0,
		TwitchAmount = 0.0,
		Bones = {
			LowerTorso = CFrame.Angles(math.rad(14), math.rad(0), math.rad(0)),
			UpperTorso = CFrame.Angles(math.rad(26), math.rad(0), math.rad(0)),
			Head = CFrame.Angles(math.rad(-14), math.rad(0), math.rad(0)),
			Jaw = CFrame.Angles(math.rad(68), math.rad(0), math.rad(0)),

			LeftUpperArm = CFrame.Angles(math.rad(115), math.rad(-12), math.rad(-18)),
			LeftLowerArm = CFrame.Angles(math.rad(18), math.rad(0), math.rad(0)),
			LeftHand = CFrame.Angles(math.rad(-35), math.rad(0), math.rad(-8)),

			RightUpperArm = CFrame.Angles(math.rad(115), math.rad(12), math.rad(18)),
			RightLowerArm = CFrame.Angles(math.rad(18), math.rad(0), math.rad(0)),
			RightHand = CFrame.Angles(math.rad(-35), math.rad(0), math.rad(8)),

			LeftUpperLeg = CFrame.Angles(math.rad(-15), math.rad(0), math.rad(-6)),
			LeftLowerLeg = CFrame.Angles(math.rad(22), math.rad(0), math.rad(0)),
			RightUpperLeg = CFrame.Angles(math.rad(-15), math.rad(0), math.rad(6)),
			RightLowerLeg = CFrame.Angles(math.rad(22), math.rad(0), math.rad(0)),
		},
	},
}

-- Порядок применения костей сверху вниз по иерархии
local BONE_ORDER = {
	"HumanoidRootPart",
	"LowerTorso",
	"UpperTorso",
	"Head",
	"Jaw",
	"LeftUpperArm",
	"LeftLowerArm",
	"LeftHand",
	"RightUpperArm",
	"RightLowerArm",
	"RightHand",
	"LeftUpperLeg",
	"LeftLowerLeg",
	"LeftFoot",
	"RightUpperLeg",
	"RightLowerLeg",
	"RightFoot",
}

local OriginalXScene = {}

local function playSound(parent: Instance, id: string, vol: number): Sound
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = vol
	s.Parent = parent
	s:Play()
	s.Ended:Connect(function()
		s:Destroy()
	end)
	return s
end

local function collectBones(rig: Model): { [string]: Bone }
	local bones: { [string]: Bone } = {}
	for _, desc in rig:GetDescendants() do
		if desc:IsA("Bone") then
			bones[desc.Name] = desc
		end
	end
	return bones
end

local function setupGlowingEyes(rig: Model, headBone: Bone?): (Instance?, { EyeEntry })
	local eyesModel = rig:FindFirstChild("GlowingEyes")
	local eyeEntries: { EyeEntry } = {}
	if not eyesModel or not headBone then
		return eyesModel, eyeEntries
	end

	local headWorldCFrame = headBone.TransformedWorldCFrame
	local eyePartSet: { [BasePart]: boolean } = {}

	-- Сначала сохраняем локальный офсет каждого глаза относительно Head.TransformedWorldCFrame
	for _, desc in eyesModel:GetDescendants() do
		if desc:IsA("BasePart") then
			eyePartSet[desc] = true
			table.insert(eyeEntries, {
				Part = desc,
				Offset = headWorldCFrame:ToObjectSpace(desc.CFrame),
			})
		end
	end

	-- Удаляем WeldConstraint у глаз и переводим их на Anchored для следования за костью Head
	for _, desc in eyesModel:GetDescendants() do
		if desc:IsA("WeldConstraint") then
			desc:Destroy()
		end
	end
	for _, desc in rig:GetDescendants() do
		if desc:IsA("WeldConstraint") then
			local p0 = desc.Part0
			local p1 = desc.Part1
			if (p0 and eyePartSet[p0]) or (p1 and eyePartSet[p1]) then
				desc:Destroy()
			end
		end
	end

	for _, entry in eyeEntries do
		entry.Part.Anchored = true
		entry.Part.Transparency = 1
	end

	return eyesModel, eyeEntries
end

local function setEyesTransparency(eyesModel: Instance?, transparency: number)
	if not eyesModel then
		return
	end
	for _, desc in eyesModel:GetDescendants() do
		if desc:IsA("BasePart") then
			desc.Transparency = transparency
		end
	end
end

function OriginalXScene.Play(scene: Model, resultsData: any, utils: any)
	local camera = workspace.CurrentCamera :: Camera
	local camPart = scene:WaitForChild("CameraPart") :: BasePart
	local _ring = scene:WaitForChild("RedRing") :: BasePart
	local rig = scene:WaitForChild("KillerRig") :: Model
	local rootPart = rig:WaitForChild("RootPart") :: BasePart

	rootPart.Anchored = true
	local baseRootCFrame = rootPart.CFrame

	-- Останавливаем активные треки AnimationController, если они есть
	local animController = rig:FindFirstChildOfClass("AnimationController")
	if animController then
		local animator = animController:FindFirstChildOfClass("Animator")
		if animator then
			for _, track in animator:GetPlayingAnimationTracks() do
				track:Stop(0)
			end
		end
	end

	-- Сбор костей и привязка GlowingEyes к Head.TransformedWorldCFrame до сдвига RootPart
	local bones = collectBones(rig)
	local headBone = bones["Head"]
	local eyesModel, eyeEntries = setupGlowingEyes(rig, headBone)

	-- Состояние процедурной анимации
	local activePose: PoseConfig = POSES.Hidden
	local currentTransforms: { [string]: CFrame } = {}
	local frozenTransforms: { [string]: CFrame } = {}

	for _, boneName in BONE_ORDER do
		if bones[boneName] then
			local initialCFrame = activePose.Bones[boneName] or CFrame.identity
			currentTransforms[boneName] = initialCFrame
			frozenTransforms[boneName] = initialCFrame
			bones[boneName].Transform = initialCFrame
		end
	end

	local elapsed = 0
	local nextTwitchAt = 0.25
	local twitchEndAt = 0
	local twitchOffset = CFrame.identity
	local isFrozen = false
	local isDestroyed = false
	local activeRootTween: Tween? = nil
	local renderConn: RBXScriptConnection? = nil

	local function applyEyes()
		if not headBone then
			return
		end
		local headWorld = headBone.TransformedWorldCFrame
		for _, entry in eyeEntries do
			entry.Part.CFrame = headWorld * entry.Offset
		end
	end

	local function setPose(poseName: string)
		local nextPose = POSES[poseName]
		if nextPose then
			activePose = nextPose
		end
	end

	local function tweenRootTo(offset: Vector3, tweenInfo: TweenInfo)
		if activeRootTween then
			activeRootTween:Cancel()
		end
		local tween = TweenService:Create(rootPart, tweenInfo, {
			CFrame = baseRootCFrame * CFrame.new(offset),
		})
		activeRootTween = tween
		tween:Play()
	end

	-- Цикл процедурной анимации костей + удержание финальной позы в Freeze-Frame
	renderConn = RunService.RenderStepped:Connect(function(dt: number)
		if isFrozen then
			-- Продолжаем применять замороженные трансформы, чтобы AnimationController не сбросил кости в A-позу
			for _, boneName in BONE_ORDER do
				local bone = bones[boneName]
				if bone then
					bone.Transform = frozenTransforms[boneName] or CFrame.identity
				end
			end
			applyEyes()
			return
		end

		elapsed += dt
		local alpha = 1 - math.exp(-activePose.LerpSpeed * dt)

		-- Лёгкое жуткое дыхание
		local breathPitch = math.sin(elapsed * 2.4) * math.rad(2.2) * activePose.BreathAmount
		local breathRoll = math.cos(elapsed * 1.2) * math.rad(1.0) * activePose.BreathAmount

		-- Случайные короткие тики и микро-дрожание головы
		local headAdditive = CFrame.identity
		if activePose.TwitchAmount > 0 then
			if elapsed >= nextTwitchAt then
				local strength = activePose.TwitchAmount
				twitchOffset = CFrame.Angles(
					math.rad((math.random() - 0.5) * 6 * strength),
					math.rad((math.random() - 0.5) * 8 * strength),
					math.rad((math.random() - 0.5) * 14 * strength)
				)
				twitchEndAt = elapsed + 0.04 + math.random() * 0.05
				nextTwitchAt = twitchEndAt + 0.14 + math.random() * 0.28
			elseif elapsed >= twitchEndAt then
				twitchOffset = CFrame.identity
			end

			local microTremor = CFrame.Angles(
				math.sin(elapsed * 43) * math.rad(0.9) * activePose.TwitchAmount,
				math.cos(elapsed * 37) * math.rad(1.1) * activePose.TwitchAmount,
				math.sin(elapsed * 51) * math.rad(1.4) * activePose.TwitchAmount
			)
			headAdditive = microTremor * twitchOffset
		else
			twitchOffset = CFrame.identity
		end

		for _, boneName in BONE_ORDER do
			local bone = bones[boneName]
			if bone then
				local targetCFrame = activePose.Bones[boneName] or CFrame.identity
				local prevCFrame = currentTransforms[boneName] or CFrame.identity
				local lerpedCFrame = prevCFrame:Lerp(targetCFrame, alpha)
				currentTransforms[boneName] = lerpedCFrame

				local finalCFrame = lerpedCFrame
				if boneName == "UpperTorso" and activePose.BreathAmount > 0 then
					finalCFrame = lerpedCFrame * CFrame.Angles(breathPitch, 0, breathRoll)
				elseif boneName == "Head" and activePose.TwitchAmount > 0 then
					finalCFrame = lerpedCFrame * headAdditive
				end

				bone.Transform = finalCFrame
			end
		end

		applyEyes()
	end)

	Lighting.Ambient = Color3.new(0, 0, 0)
	Lighting.OutdoorAmbient = Color3.new(0, 0, 0)
	camera.CFrame = camPart.CFrame

	-- UI для печати "I AM GOD"
	local gui = Instance.new("ScreenGui")
	gui.Name = "OriginalXVictoryUI"
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.8, 0.15)
	label.Position = UDim2.fromScale(0.1, 0.78)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Arcade
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(220, 15, 25)
	label.TextStrokeTransparency = 0
	label.RichText = true
	label.Text = ""
	label.Parent = gui

	-- Обязательная очистка RenderStepped и UI при уничтожении сцены
	scene.Destroying:Connect(function()
		isDestroyed = true
		if activeRootTween then
			activeRootTween:Cancel()
			activeRootTween = nil
		end
		if renderConn then
			renderConn:Disconnect()
			renderConn = nil
		end
		if gui.Parent then
			gui:Destroy()
		end
	end)

	-- 1. Hidden (0.0–1.0с): кольцо в темноте, хищная поза за порталом
	playSound(scene, CONFIG.PortalHumId, 0.8)
	rootPart.CFrame = baseRootCFrame * CFrame.new(ROOT_OFFSETS.Hidden)
	applyEyes()
	task.wait(1.0)
	if isDestroyed then return end

	-- 2. GripRing (1.0–1.85с): хват руками за края кольца и выход из темноты
	setPose("GripRing")
	tweenRootTo(ROOT_OFFSETS.GripRing, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
	utils.CameraShake(0.2, 0.25)
	task.wait(0.85)
	if isDestroyed then return end

	-- 3. HeadTilt (1.85–3.25с): медленный наклон головы с тиком + живая печать "I AM "
	setPose("HeadTilt")
	TweenService:Create(camera, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
		CFrame = camPart.CFrame * CFrame.new(0, 0, -2.5),
	}):Play()
	for _, ch in { "I", " ", "A", "M", " " } do
		label.Text ..= ch
		task.wait(0.22)
		if isDestroyed then return end
	end
	task.wait(0.30)
	if isDestroyed then return end

	-- 4. GodFlash (3.25–3.60с): вспышка "GOD", выравнивание головы, светящиеся глаза, замах
	setPose("GodFlash")
	label.Text ..= '<font size="72"><b>GOD</b></font>'
	setEyesTransparency(eyesModel, 0)
	playSound(scene, CONFIG.StingerLaughId, 1.2)
	utils.CameraShake(0.35, 0.5)
	task.wait(0.35)
	if isDestroyed then return end

	-- 5. LungeScream (3.60–3.80с): резкий вылет в камеру, когти и распахнутая пасть
	setPose("LungeScream")
	playSound(scene, CONFIG.ScreamId, 1.3)
	tweenRootTo(ROOT_OFFSETS.LungeScream, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	task.wait(0.20)
	if isDestroyed then return end

	-- 6. MK11 Freeze-Frame (3.80с+): замораживаем интерполяцию и тики, но продолжаем удерживать кости и глаза
	if activeRootTween then
		activeRootTween:Cancel()
		activeRootTween = nil
	end
	for _, boneName in BONE_ORDER do
		if bones[boneName] then
			frozenTransforms[boneName] = currentTransforms[boneName] or CFrame.identity
		end
	end
	isFrozen = true

	utils.EnterMK11FreezeFrame(nil, {}, function()
		-- Сюда подключается показ панели статистики матча поверх стоп-кадра
		task.delay(6.5, function()
			if gui.Parent then
				gui:Destroy()
			end
		end)
	end)
end

return OriginalXScene
