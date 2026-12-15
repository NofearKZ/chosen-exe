--!strict
local ContentProvider = game:GetService("ContentProvider")
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

type SoundSlot = {
	Id: string,
	Volume: number,
	PlaybackSpeed: number,
	Looped: boolean,
}

-- Полная таблица звуковых эффектов победной сцены OriginalX.
-- Любой слот можно заменить своим ID; "" или "rbxassetid://0" безопасно пропускаются без варнингов.
local SOUNDS = {
	PortalHum = { Id = "rbxassetid://111382351859636", Volume = 0.65, PlaybackSpeed = 1.0, Looped = true } :: SoundSlot,
	HandGrabLeft = { Id = "rbxassetid://139507396426119", Volume = 0.95, PlaybackSpeed = 0.94, Looped = false } :: SoundSlot,
	HandGrabRight = { Id = "rbxassetid://139507396426119", Volume = 0.95, PlaybackSpeed = 1.06, Looped = false } :: SoundSlot,
	PullUpRiser = { Id = "rbxassetid://70879797205555", Volume = 0.85, PlaybackSpeed = 1.0, Looped = false } :: SoundSlot,
	TypeTick = { Id = "rbxassetid://81761049018763", Volume = 0.45, PlaybackSpeed = 1.0, Looped = false } :: SoundSlot,
	GodStinger = { Id = "rbxassetid://71632687742700", Volume = 1.15, PlaybackSpeed = 1.0, Looped = false } :: SoundSlot,
	LungeScream = { Id = "rbxassetid://126146550593450", Volume = 1.3, PlaybackSpeed = 1.0, Looped = false } :: SoundSlot,
	FreezeImpact = { Id = "rbxassetid://135519338085235", Volume = 1.35, PlaybackSpeed = 1.0, Looped = false } :: SoundSlot,
}

local TUNING = {
	-- Кольцо RingModel (3D MeshPart) и хват руками (2-bone IK + анимация кистей/когтей)
	TargetRingDiameter = 3.92,      -- Целевой внешний диаметр 3D-кольца RingModel (уменьшен под пропорции рук)
	RingInnerRatio = 0.378,         -- Точный замеренный внутренний радиус 3D-кольца RingModel (1.48 / 3.92)
	RingGripYOffset = 0.10,         -- Высота запястья чуть выше середины, чтобы пальцы диагонально обхватывали дугу вниз-наружу
	RingGripZOffset = 0.10,         -- Вынос запястья чуть впереди передней грани тора, чтобы когти ложились на выпуклую дугу
	RingGripRimOverlap = -0.06,     -- Запястье внутри отверстия (R = 1.26), ладонь и когти уходят НАРУЖУ поверх 3D-кольца
	ElbowOutwardOffset = 1.15,      -- Разведение локтей наружу (внутри портала)
	ShoulderProtractZ = 1.32,       -- Выдвижение плеча к плоскости портала (остаётся за PortalBackdrop: -0.60 < -0.59)
	ShoulderProtractX = 0.28,       -- Лёгкий боковой вынос плеча (остаётся за стеной)

	-- Изоляция тела за PortalBackdrop в фазах 1–3
	PortalBackdropOffset = 0.14,    -- Зазор между задней гранью RedRing и передней гранью PortalBackdrop
	HiddenYOffset = -2.25,          -- Высота скрытого рига (плечи на уровне кольца, глаза в центре)
	HiddenBehindPortal = 1.18,      -- Глубина RootPart за PortalBackdrop (тело/голова/ноги 100% скрыты)
	HiddenTorsoLeanBack = -14,      -- Лёгкий отклон корпуса назад, чтобы голова не пробивала PortalBackdrop
	HiddenLegBackDegrees = 65,      -- Отведение бёдер назад за PortalBackdrop
	EyesPortalPopOffset = 0.16,     -- Вынос одних только GlowingEyes чуть перед PortalBackdrop в фазе 3
	EyesPortalYOffset = -0.12,      -- Выравнивание глаз по вертикальному центру кольца в фазе 3

	-- Тайминги фаз (растянутый саспенс ~6.98с до MK11 Freeze-Frame + 1.5с стоп-кадр)
	Phase1VoidLead = 0.35,          -- Фаза 1: пауза в темноте перед появлением левой руки (0.00–0.35с)
	HandEmergeDuration = 1.30,      -- Медленное плавное вытягивание руки из глубины кольца (Sine)
	HandSnapDuration = 0.15,        -- Резкий захват пальцами за обод (Back)
	GrabImpactDuration = 0.24,      -- Одиночное затухающее остаточное движение предплечья/кисти (без дрожи)
	Phase2GapDuration = 0.25,       -- Пауза перед вытягиванием правой руки (1.80–2.05с)
	Phase3EyesDelay = 0.35,         -- Пауза на разгорание GlowingEyes до старта зловещего HeadTilt
	Phase3TextDelay = 0.20,         -- Задержка после начала HeadTilt до печати "I AM "
	TypeLetterInterval = 0.23,      -- Интервал печати букв "I AM " (5 * 0.23 = 1.15с -> финиш в 5.20с)
	GodStareDuration = 1.25,        -- Фаза 4a: удержание вспышки "GOD" перед оттяжкой (5.20–6.45с)
	AnticipationDuration = 0.25,    -- Фаза 4b: оттяжка/сжатие назад перед прыжком (6.45–6.70с)
	LungeDuration = 0.28,           -- Фаза 4c: молниеносный вылет RootPart прямо в объектив (6.70–6.98с)

	-- Финальный кадр LungeScream (сохранён без изменений)
	LungeDistanceFromCamera = 2.55, -- Дистанция RootPart перед финальной камерой
	LungeHeadScreenYOffset = -0.31, -- Высота в фазе 4 (видны и глаза, и пасть выше "I AM GOD")
	CameraZoomDist = 2.5,           -- Полный наезд камеры к финальной позиции
	LungeDutchAngle = -6,           -- Завал камеры (Dutch angle, градусы) на выпаде
	ShadowHeadTiltDegrees = 22,     -- Зловещий наклон головы набок в темноте в фазе 3
	JawOpenDegrees = 65,            -- Максимальное раскрытие пасти на крике (градусы)
	JawAxisSign = 1,                -- Знак оси челюсти (поставь -1, если пасть открывается вверх)

	-- Вторичная инерция суставов, дыхание и оттяжка (anticipation)
	TorsoTiltFollowDeg = 6.5,       -- Ведущий наклон UpperTorso перед наклоном головы (follow-through)
	ChestBreathAmpDeg = 1.8,        -- Глубокое низкочастотное дыхание грудной клетки в фазе 3 (градусы)
	ChestBreathFreqHz = 0.36,       -- Частота дыхания (~1 цикл за 2.8с)
	AnticipationPullBack = 0.55,    -- Оттяжка RootPart глубже в портал перед броском (студы)
	AnticipationDipY = 0.20,        -- Приседание/сжатие корпуса вниз на фазе оттяжки (студы)
	RingImpulseDuration = 0.28,     -- Длительность одиночного физического импульса кольца от веса хвата

	-- Живая операторская камера (дуга orbit, низкочастотное дыхание, динамический FOV 55 -> 47 -> 80)
	HandsFOV = 55,                  -- Узкий кинематографичный FOV при появлении рук (фазы 1–2)
	EyesStareFOV = 47,              -- Сужение FOV (46–48) при взгляде светящихся глаз из темноты (фаза 3)
	GodStareFOV = 46,               -- Сжатие FOV на вспышке "GOD"
	AnticipationFOV = 45,           -- Максимальное напряжение кадра на оттяжке перед броском
	LungeFOV = 80,                  -- Резкое раскрытие FOV до ~80 в момент броска в объектив
	OrbitArcDeg = 5.2,              -- Плавный дуговой дрейф камеры вокруг кольца на фазах 1–3 (градусы)
	OrbitDriftAmpDeg = 1.5,         -- Медленное органичное покачивание дуги
	HandheldPosAmp = 0.055,         -- Низкочастотное «дыхание» ручной камеры по X/Y (без джиттера)
	HandheldRollDeg = 0.75,         -- Мягкий микро-наклон roll от дыхания оператора
	GrabLookBlend = 0.45,           -- Смещение взгляда к схватившей кольцо кисти (45% от центра)
	HeadLookBlend = 0.60,           -- Смещение взгляда к вылезающей голове/глазам
	GrabNodImpulseVel = 26.0,       -- Импульс одиночного инерционного кивка камеры (даёт ~1.5–1.8°)
	GrabRollKickDeg = 2.0,          -- Короткий крен камеры в момент захвата кольца
	PullUpStepBackDist = 0.38,      -- Лёгкий шаг назад от шока в начале фазы 3
	PortalHumFadeIn = 0.75,         -- Плавный fade-in гула портала
	PortalHumFadeOut = 0.12,        -- Резкое приглушение гула портала на FreezeImpact
	TypeTickPitchJitter = 0.05,     -- Рандомизация питча TypeTick (±0.05)
}

type EyeEntry = {
	Part: BasePart,
	Offset: CFrame,
}

type EyeLightEntry = {
	Light: Light,
	BaseBrightness: number,
}

type EyeBillboardEntry = {
	Gui: BillboardGui,
	Images: { { Label: ImageLabel, BaseTransparency: number } },
	Frames: { { Frame: Frame, BaseTransparency: number } },
}

type EyeVisualCache = {
	Parts: { BasePart },
	Lights: { EyeLightEntry },
	Billboards: { EyeBillboardEntry },
}

type ArmRig = {
	Upper: Bone,
	Lower: Bone,
	Hand: Bone,
	UpperLen: number,
	LowerLen: number,
	UpperLocalDir: Vector3,
	LowerLocalDir: Vector3,
	HandBindRotInRoot: CFrame,
	SideSign: number,
}

type HandStage = "Hidden" | "Emerging" | "Snapping" | "Locked" | "Anticipation" | "Lunge"
type CamFocusMode = "Center" | "LeftHand" | "RightHand" | "Head"

type SpringState = {
	Value: number,
	Velocity: number,
	Target: number,
	Frequency: number,
	Damping: number,
}

type HandAnimState = {
	Stage: HandStage,
	StageStart: number,
	StageDuration: number,
	ImpactStart: number,
	ImpactDuration: number,
	StartPos: Vector3,
	StartPole: Vector3,
	CurrentPos: Vector3,
	CurrentPole: Vector3,
	Protract: number,
	GripWeight: number,
}

local BONE_ORDER = {
	"HumanoidRootPart",
	"LowerTorso",
	"UpperTorso",
	"Head",
	"Jaw",
	"LeftEye",
	"LeftPupil",
	"RightEye",
	"RightPupil",
	"LeftEar",
	"RightEar",
	"TopQuill",
	"MidQuill",
	"LowQuill",
	"Tail",
	"LeftUpperArm",
	"LeftLowerArm",
	"LeftHand",
	"LeftThumb1", "LeftThumb2", "LeftThumb3",
	"LeftIndex1", "LeftIndex2", "LeftIndex3",
	"LeftMiddle1", "LeftMiddle2", "LeftMiddle3",
	"LeftRing1", "LeftRing2", "LeftRing3",
	"LeftPinky1", "LeftPinky2", "LeftPinky3",
	"RightUpperArm",
	"RightLowerArm",
	"RightHand",
	"RightThumb1", "RightThumb2", "RightThumb3",
	"RightIndex1", "RightIndex2", "RightIndex3",
	"RightMiddle1", "RightMiddle2", "RightMiddle3",
	"RightRing1", "RightRing2", "RightRing3",
	"RightPinky1", "RightPinky2", "RightPinky3",
	"LeftUpperLeg",
	"LeftLowerLeg",
	"LeftFoot",
	"RightUpperLeg",
	"RightLowerLeg",
	"RightFoot",
}

local FINGER_NAMES = { "Index", "Middle", "Ring", "Pinky" }

local OriginalXScene = {}

local function isValidSoundId(id: string): boolean
	return id ~= "" and id ~= "rbxassetid://0"
end

local function createSpring(initial: number, frequency: number, damping: number): SpringState
	return {
		Value = initial,
		Velocity = 0,
		Target = initial,
		Frequency = frequency,
		Damping = damping,
	}
end

local function stepSpring(s: SpringState, dt: number): number
	local clampedDt = math.min(dt, 0.05)
	local f = s.Frequency
	local z = s.Damping
	local subDt = clampedDt * 0.5
	for _ = 1, 2 do
		local accel = (s.Target - s.Value) * (f * f) - 2 * z * f * s.Velocity
		s.Velocity += accel * subDt
		s.Value += s.Velocity * subDt
	end
	return s.Value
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

local function getLiveWorldCF(inst: Instance): CFrame
	if inst:IsA("Bone") then
		local parent = inst.Parent
		local parentCF = if parent then getLiveWorldCF(parent) else CFrame.identity
		return parentCF * inst.CFrame * inst.Transform
	elseif inst:IsA("BasePart") then
		return inst.CFrame
	end
	return CFrame.identity
end

local function getParentLiveCF(bone: Bone): CFrame
	local parent = bone.Parent
	if parent then
		return getLiveWorldCF(parent)
	end
	return CFrame.identity
end

local function getHalfExtentAlong(part: BasePart, unitDir: Vector3): number
	local cf = part.CFrame
	local size = part.Size
	return 0.5
		* (
			math.abs(cf.RightVector:Dot(unitDir)) * size.X
			+ math.abs(cf.UpVector:Dot(unitDir)) * size.Y
			+ math.abs(cf.LookVector:Dot(unitDir)) * size.Z
		)
end

local function fromToRotation(fromUnit: Vector3, toUnit: Vector3): CFrame
	local dot = math.clamp(fromUnit:Dot(toUnit), -1, 1)
	if dot > 0.99999 then
		return CFrame.identity
	end
	if dot < -0.99999 then
		local perp = fromUnit:Cross(Vector3.yAxis)
		if perp.Magnitude < 1e-4 then
			perp = fromUnit:Cross(Vector3.xAxis)
		end
		return CFrame.fromAxisAngle(perp.Unit, math.pi)
	end
	local axis = fromUnit:Cross(toUnit).Unit
	return CFrame.fromAxisAngle(axis, math.acos(dot))
end

local function applyWorldRotation(bone: Bone, worldDeltaRotation: CFrame, worldPosOffset: Vector3?)
	local parentWorldCF = getParentLiveCF(bone)
	local neutralWorldCF = parentWorldCF * bone.CFrame
	local neutralRot = neutralWorldCF.Rotation
	local localRot = neutralRot:Inverse() * worldDeltaRotation.Rotation * neutralRot
	if worldPosOffset and worldPosOffset.Magnitude > 1e-5 then
		local localPos = neutralRot:VectorToObjectSpace(worldPosOffset)
		bone.Transform = CFrame.new(localPos) * localRot
	else
		bone.Transform = localRot
	end
end

local function applyAbsoluteWorldDelta(
	bone: Bone,
	rootPart: BasePart,
	bindRotInRoot: CFrame,
	worldDeltaRotation: CFrame
)
	local parentWorldCF = getParentLiveCF(bone)
	local neutralRot = (parentWorldCF * bone.CFrame).Rotation
	local targetWorldRot = worldDeltaRotation.Rotation * rootPart.CFrame.Rotation * bindRotInRoot
	bone.Transform = neutralRot:Inverse() * targetWorldRot
end

-- Аналитический 2-костный IK с опциональным мировым выравниванием кисти (исключает выворот ладоней)
local function solveArmIK(
	arm: ArmRig,
	rootPart: BasePart,
	targetWorldPos: Vector3,
	poleWorldPos: Vector3,
	shoulderWorldOffset: Vector3?,
	handTargetWorldDelta: CFrame?,
	handOrientWeight: number
)
	arm.Upper.Transform = CFrame.identity
	arm.Lower.Transform = CFrame.identity
	arm.Hand.Transform = CFrame.identity

	local upperNeutralCF = getParentLiveCF(arm.Upper) * arm.Upper.CFrame
	local shoulderPos = upperNeutralCF.Position
	if shoulderWorldOffset then
		shoulderPos += shoulderWorldOffset
	end

	local toTarget = targetWorldPos - shoulderPos
	local rawDist = toTarget.Magnitude
	local dir = if rawDist > 1e-4 then toTarget / rawDist else Vector3.new(0, -1, 0)

	local l1 = arm.UpperLen
	local l2 = arm.LowerLen
	local minDist = math.abs(l1 - l2) + 0.01
	local maxDist = math.max(minDist + 0.01, (l1 + l2) - 0.005)
	local d = math.clamp(rawDist, minDist, maxDist)

	local toPole = poleWorldPos - shoulderPos
	local bendDir = toPole - dir * toPole:Dot(dir)
	if bendDir.Magnitude < 1e-4 then
		bendDir = dir:Cross(Vector3.yAxis)
		if bendDir.Magnitude < 1e-4 then
			bendDir = dir:Cross(Vector3.xAxis)
		end
	end
	bendDir = bendDir.Unit

	local along = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
	local heightSq = math.max(0, l1 * l1 - along * along)
	local elbowPos = shoulderPos + dir * along + bendDir * math.sqrt(heightSq)
	local clampedTargetPos = shoulderPos + dir * d

	local desiredUpperDir = (elbowPos - shoulderPos).Unit
	local desiredLowerDir = (clampedTargetPos - elbowPos).Unit

	-- 1. Плечо
	local neutralUpperDir = upperNeutralCF:VectorToWorldSpace(arm.UpperLocalDir).Unit
	local upperWorldDelta = fromToRotation(neutralUpperDir, desiredUpperDir)
	applyWorldRotation(arm.Upper, upperWorldDelta, shoulderWorldOffset)

	-- 2. Предплечье
	local lowerNeutralCF = getParentLiveCF(arm.Lower) * arm.Lower.CFrame
	local neutralLowerDir = lowerNeutralCF:VectorToWorldSpace(arm.LowerLocalDir).Unit
	local lowerWorldDelta = fromToRotation(neutralLowerDir, desiredLowerDir)
	applyWorldRotation(arm.Lower, lowerWorldDelta)

	-- 3. Анатомически точная ориентация кисти на ободе (исключает выворачивание левой/правой кисти)
	if handTargetWorldDelta and handOrientWeight > 1e-4 then
		local handParentCF = getParentLiveCF(arm.Hand)
		local handNeutralRot = (handParentCF * arm.Hand.CFrame).Rotation
		local targetWorldRot = handTargetWorldDelta.Rotation * rootPart.CFrame.Rotation * arm.HandBindRotInRoot
		local fullLocalTransform = handNeutralRot:Inverse() * targetWorldRot
		if handOrientWeight >= 0.999 then
			arm.Hand.Transform = fullLocalTransform
		else
			arm.Hand.Transform = CFrame.identity:Lerp(fullLocalTransform, handOrientWeight)
		end
	else
		arm.Hand.Transform = CFrame.identity
	end
end

local function buildArmRig(
	bones: { [string]: Bone },
	upperName: string,
	lowerName: string,
	handName: string,
	rootPart: BasePart,
	camRightDir: Vector3
): ArmRig?
	local upper = bones[upperName]
	local lower = bones[lowerName]
	local hand = bones[handName]
	if not upper or not lower or not hand then
		return nil
	end

	local upperCF = getLiveWorldCF(upper)
	local lowerCF = getLiveWorldCF(lower)
	local handCF = getLiveWorldCF(hand)

	local upperVec = lowerCF.Position - upperCF.Position
	local lowerVec = handCF.Position - lowerCF.Position
	if upperVec.Magnitude < 1e-4 or lowerVec.Magnitude < 1e-4 then
		return nil
	end

	local sideDot = (upperCF.Position - rootPart.Position):Dot(camRightDir)
	local sideSign = if sideDot >= 0 then 1 else -1

	return {
		Upper = upper,
		Lower = lower,
		Hand = hand,
		UpperLen = upperVec.Magnitude,
		LowerLen = lowerVec.Magnitude,
		UpperLocalDir = upperCF:VectorToObjectSpace(upperVec).Unit,
		LowerLocalDir = lowerCF:VectorToObjectSpace(lowerVec).Unit,
		HandBindRotInRoot = rootPart.CFrame.Rotation:Inverse() * handCF.Rotation,
		SideSign = sideSign,
	}
end

-- Строит мировой поворот кисти из A-позы по желаемому направлению тыльной стороны (desBack) и пальцев (desFingers)
local function buildHandWorldDelta(
	sideSign: number,
	camRightDir: Vector3,
	desBackRaw: Vector3,
	desFingersRaw: Vector3
): CFrame
	-- В бинд-позе (A-поза):
	-- bindBack = тыльная сторона кисти (наружу от тела = sideSign * camRightDir)
	-- bindFingers = направление пальцев (вниз = -Y)
	local bindBack = (camRightDir * sideSign).Unit
	local bindFingers = -Vector3.yAxis
	local bindThird = bindBack:Cross(bindFingers).Unit
	local bindBasis = CFrame.fromMatrix(Vector3.zero, bindBack, bindFingers, bindThird)

	-- Ортогонализируем целевой базис кисти
	local desFingers = desFingersRaw.Unit
	local desBackOrtho = desBackRaw - desFingers * desBackRaw:Dot(desFingers)
	local desBack = if desBackOrtho.Magnitude > 1e-4 then desBackOrtho.Unit else bindBack
	local desThird = desBack:Cross(desFingers).Unit
	local desBasis = CFrame.fromMatrix(Vector3.zero, desBack, desFingers, desThird)

	return desBasis * bindBasis:Inverse()
end

-- Два состояния кисти для живой анимации захвата 3D-кольца (изнутри портала -> когти наружу поверх обода):
-- 1) Emerging: кисть приподнята и раскрыта, когти тянутся вперёд/наружу к ободу
-- 2) Clamped: резкий подворот запястья вниз и наружу — ладонь прижимается к 3D-кольцу, пальцы обхватывают его спереди,
--    большой палец зацепляется изнутри кольца
local function buildHandPoseDeltas(
	sideSign: number,
	camRightDir: Vector3,
	ringForward: Vector3
): (CFrame, CFrame)
	-- Поза при выходе из портала (замах кистью с раскрытыми когтями вперёд перед хватом)
	local emergeFingers = (camRightDir * (sideSign * 0.50) - Vector3.yAxis * 0.25 + ringForward * 0.83).Unit
	local emergeBack = (Vector3.yAxis * 0.85 + ringForward * 0.52).Unit
	local emergeDelta = buildHandWorldDelta(sideSign, camRightDir, emergeBack, emergeFingers)

	-- Поза жёсткого захвата 3D-кольца: запястье внутри отверстия, тыльная сторона к камере,
	-- пальцы перегибаются НАРУЖУ, ВНИЗ и чуть НАЗАД, плотно охватывая выпуклую переднюю дугу RingModel
	local gripFingers = (camRightDir * (sideSign * 0.76) - Vector3.yAxis * 0.62 - ringForward * 0.18).Unit
	local gripBack = (Vector3.yAxis * 0.52 + ringForward * 0.85).Unit
	local gripDelta = buildHandWorldDelta(sideSign, camRightDir, gripBack, gripFingers)

	return emergeDelta, gripDelta
end

local function setupGlowingEyes(rig: Model, headBone: Bone?): ({ EyeEntry }, EyeVisualCache)
	local eyesModel = rig:FindFirstChild("GlowingEyes")
	local eyeEntries: { EyeEntry } = {}
	local cache: EyeVisualCache = {
		Parts = {},
		Lights = {},
		Billboards = {},
	}
	if not eyesModel or not headBone then
		return eyeEntries, cache
	end

	local headWorldCF = getLiveWorldCF(headBone)
	local eyePartSet: { [BasePart]: boolean } = {}

	for _, desc in eyesModel:GetDescendants() do
		if desc:IsA("BasePart") then
			eyePartSet[desc] = true
			table.insert(cache.Parts, desc)
			table.insert(eyeEntries, {
				Part = desc,
				Offset = headWorldCF:ToObjectSpace(desc.CFrame),
			})
		elseif desc:IsA("Light") then
			table.insert(cache.Lights, {
				Light = desc,
				BaseBrightness = desc.Brightness,
			})
		elseif desc:IsA("BillboardGui") then
			local images: { { Label: ImageLabel, BaseTransparency: number } } = {}
			local frames: { { Frame: Frame, BaseTransparency: number } } = {}
			for _, uiDesc in desc:GetDescendants() do
				if uiDesc:IsA("ImageLabel") then
					table.insert(images, { Label = uiDesc, BaseTransparency = uiDesc.ImageTransparency })
				elseif uiDesc:IsA("Frame") then
					table.insert(frames, { Frame = uiDesc, BaseTransparency = uiDesc.BackgroundTransparency })
				end
			end
			table.insert(cache.Billboards, {
				Gui = desc,
				Images = images,
				Frames = frames,
			})
		end
	end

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
	end

	return eyeEntries, cache
end

local function setEyesVisible(rig: Model, visible: boolean)
	local eyesModel = rig:FindFirstChild("GlowingEyes")
	if not eyesModel then
		return
	end
	local transparency = if visible then 0 else 1
	for _, desc in eyesModel:GetDescendants() do
		if desc:IsA("BasePart") then
			desc.Transparency = transparency
		elseif desc:IsA("BillboardGui") then
			desc.Enabled = visible
		elseif desc:IsA("Light") then
			desc.Enabled = visible
		end
	end
end

local function setEyesIntensity(cache: EyeVisualCache, intensity: number)
	local visible = intensity > 0.01
	local alpha = math.clamp(intensity, 0, 1)

	for _, part in cache.Parts do
		part.Transparency = 1 - alpha
	end
	for _, lightEntry in cache.Lights do
		lightEntry.Light.Enabled = visible
		lightEntry.Light.Brightness = lightEntry.BaseBrightness * intensity
	end
	for _, bbEntry in cache.Billboards do
		bbEntry.Gui.Enabled = visible
		for _, img in bbEntry.Images do
			img.Label.ImageTransparency = 1 - (1 - img.BaseTransparency) * alpha
		end
		for _, fr in bbEntry.Frames do
			fr.Frame.BackgroundTransparency = 1 - (1 - fr.BaseTransparency) * alpha
		end
	end
end

function OriginalXScene.Play(scene: Model, resultsData: any, utils: any)
	-- Фоновая предзагрузка всех заданных звуков из SOUNDS через Sound-инстансы (без ошибок Asset type mismatch)
	task.spawn(function()
		local preloadSounds: { Instance } = {}
		local seen: { [string]: boolean } = {}
		for _, slot in SOUNDS do
			if isValidSoundId(slot.Id) and not seen[slot.Id] then
				seen[slot.Id] = true
				local tmp = Instance.new("Sound")
				tmp.SoundId = slot.Id
				table.insert(preloadSounds, tmp)
			end
		end
		if #preloadSounds > 0 then
			pcall(function()
				ContentProvider:PreloadAsync(preloadSounds)
			end)
			for _, tmp in preloadSounds do
				tmp:Destroy()
			end
		end
	end)

	-- Выделенная папка SceneSounds внутри сцены для централизованной очистки
	local sceneSoundsFolder = Instance.new("Folder")
	sceneSoundsFolder.Name = "SceneSounds"
	sceneSoundsFolder.Parent = scene
	local activeAudioTweens: { Tween } = {}
	local portalHumSound: Sound? = nil

	local camera = workspace.CurrentCamera :: Camera
	local savedFOV = camera.FieldOfView
	local camPart = scene:WaitForChild("CameraPart") :: BasePart
	local ring = scene:WaitForChild("RedRing") :: BasePart
	local rig = scene:WaitForChild("KillerRig") :: Model
	local rootPart = rig:WaitForChild("RootPart") :: BasePart

	rootPart.Anchored = true

	-- Останавливаем активные треки AnimationController и сбрасываем Motor6D/Bone Transform
	local animController = rig:FindFirstChildOfClass("AnimationController")
	local animator: Animator? = if animController then animController:FindFirstChildOfClass("Animator") else nil
	if animator then
		for _, track in animator:GetPlayingAnimationTracks() do
			track:Stop(0)
		end
	end
	for _, desc in rig:GetDescendants() do
		if desc:IsA("Motor6D") then
			desc.Transform = CFrame.identity
		end
	end

	local mocapSeq = scene:FindFirstChild("OriginalX_Victory_Mocap")
	local useMocap = mocapSeq ~= nil and mocapSeq:IsA("KeyframeSequence") and animator ~= nil
	local mocapTrack: AnimationTrack? = nil
	local mocapAnimObj: Animation? = nil
	if useMocap and animator and mocapSeq and mocapSeq:IsA("KeyframeSequence") then
		local ok, assetId = pcall(function()
			return KeyframeSequenceProvider:RegisterKeyframeSequence(mocapSeq)
		end)
		if ok and typeof(assetId) == "string" and assetId ~= "" then
			local anim = Instance.new("Animation")
			anim.Name = "OriginalXMocapRuntime"
			anim.AnimationId = assetId
			local trackOk, loadedTrack = pcall(function()
				return animator:LoadAnimation(anim)
			end)
			if trackOk and loadedTrack then
				loadedTrack.Priority = Enum.AnimationPriority.Action4
				loadedTrack.Looped = false
				mocapTrack = loadedTrack
				mocapAnimObj = anim
			else
				anim:Destroy()
				useMocap = false
			end
		else
			useMocap = false
		end
	end

	local bones = collectBones(rig)
	for _, bone in bones do
		bone.Transform = CFrame.identity
	end

	local baseRootCFrame = rootPart.CFrame
	local camLookDir = camPart.CFrame.LookVector
	local toCameraDir = -camLookDir
	local camRightDir = camPart.CFrame.RightVector
	local camUpDir = camPart.CFrame.UpVector

	-- Строго горизонтальный вектор "вперёд из кольца к камере" (исключает перекос толщины PortalBackdrop из-за наклона камеры)
	local ringForwardRaw = Vector3.new(toCameraDir.X, 0, toCameraDir.Z)
	local ringForward = if ringForwardRaw.Magnitude > 1e-4 then ringForwardRaw.Unit else toCameraDir
	local ringBack = -ringForward

	local finalCamCFrame = camPart.CFrame * CFrame.new(0, 0, -TUNING.CameraZoomDist)
	local lungeCamCFrame = if useMocap
		then CFrame.lookAt(
			ring.Position + ringForward * 4.45 + Vector3.yAxis * 0.22,
			ring.Position + ringForward * 2.35 + Vector3.yAxis * 0.14
		) * CFrame.Angles(0, 0, math.rad(TUNING.LungeDutchAngle))
		else finalCamCFrame * CFrame.Angles(0, 0, math.rad(TUNING.LungeDutchAngle))

	-- Замер исходных бинд-ориентаций костей и 2-bone IK рук
	local bindRotInRoot: { [string]: CFrame } = {}
	for boneName, bone in bones do
		bindRotInRoot[boneName] = baseRootCFrame.Rotation:Inverse() * getLiveWorldCF(bone).Rotation
	end

	local headBone = bones["Head"]
	local jawBone = bones["Jaw"]
	local leftEyeBone = bones["LeftEye"]
	local rightEyeBone = bones["RightEye"]
	local leftPupilBone = bones["LeftPupil"]
	local rightPupilBone = bones["RightPupil"]
	local leftEarBone = bones["LeftEar"]
	local rightEarBone = bones["RightEar"]
	local topQuillBone = bones["TopQuill"]
	local midQuillBone = bones["MidQuill"]
	local lowQuillBone = bones["LowQuill"]
	local tailBone = bones["Tail"]
	local lowerTorsoBone = bones["LowerTorso"]
	local upperTorsoBone = bones["UpperTorso"]
	local leftUpperLeg = bones["LeftUpperLeg"]
	local leftLowerLeg = bones["LeftLowerLeg"]
	local rightUpperLeg = bones["RightUpperLeg"]
	local rightLowerLeg = bones["RightLowerLeg"]

	local headLocalRightAxis = if headBone
		then getLiveWorldCF(headBone):VectorToObjectSpace(camRightDir).Unit
		else Vector3.xAxis

	local baseHeadHeight = if headBone
		then (getLiveWorldCF(headBone).Position.Y - baseRootCFrame.Position.Y)
		else 1.5

	local leftArm = buildArmRig(bones, "LeftUpperArm", "LeftLowerArm", "LeftHand", rootPart, camRightDir)
	local rightArm = buildArmRig(bones, "RightUpperArm", "RightLowerArm", "RightHand", rootPart, camRightDir)
	if leftArm and rightArm then
		local lrDot = (getLiveWorldCF(leftArm.Upper).Position - getLiveWorldCF(rightArm.Upper).Position):Dot(camRightDir)
		leftArm.SideSign = if lrDot >= 0 then 1 else -1
		rightArm.SideSign = -leftArm.SideSign
	end

	local eyeEntries, eyeCache = setupGlowingEyes(rig, headBone)
	setEyesVisible(rig, false)
	setEyesIntensity(eyeCache, 0)

	-- Подгоняем RedRing (3D RingModel) к целевому диаметру и гарантируем красный цвет
	local origRingDiam = math.max(ring.Size.X, ring.Size.Y)
	if origRingDiam > 0.1 then
		local ringScaleFactor = TUNING.TargetRingDiameter / origRingDiam
		ring.Size = ring.Size * ringScaleFactor
	end
	local ringOuterDiameter = math.max(ring.Size.X, ring.Size.Y)
	local ringInnerRadius = ringOuterDiameter * TUNING.RingInnerRatio

	-- Ставим PortalBackdrop строго вертикально и вплотную за задней гранью 3D-кольца RedRing
	local ringBackHalf = getHalfExtentAlong(ring, ringBack)
	local ringFrontHalf = getHalfExtentAlong(ring, ringForward)
	local portalPlaneDepth = -(ringBackHalf + TUNING.PortalBackdropOffset) -- по оси ringForward

	local backdrop = scene:FindFirstChild("PortalBackdrop")
	if backdrop and backdrop:IsA("BasePart") then
		backdrop.Anchored = true
		backdrop.CanCollide = false
		backdrop.Color = Color3.new(0, 0, 0)
		backdrop.Material = Enum.Material.Neon -- чистый чёрный без бликов от красного PointLight
		backdrop.Reflectance = 0
		backdrop.CastShadow = false

		-- Используем именно тонкую толщину стены (min axis), а не проекцию 36-студовой высоты на наклонную камеру!
		local backdropHalfThickness = 0.5 * math.min(backdrop.Size.X, backdrop.Size.Y, backdrop.Size.Z)
		local backdropCenter = ring.Position
			+ ringBack * (ringBackHalf + TUNING.PortalBackdropOffset + backdropHalfThickness)
		backdrop.CFrame = CFrame.fromMatrix(backdropCenter, camRightDir, Vector3.yAxis)
	end

	-- Страховочная нижняя чёрная маска строго ниже обода RedRing (убирается на LungeScream)
	local maskHeight = 14
	local ringHalfUp = getHalfExtentAlong(ring, Vector3.yAxis)
	local lowerMask: Part? = Instance.new("Part")
	if lowerMask then
		lowerMask.Name = "PortalLowerMask"
		lowerMask.Color = Color3.new(0, 0, 0)
		lowerMask.Material = Enum.Material.Neon
		lowerMask.Reflectance = 0
		lowerMask.Anchored = true
		lowerMask.CanCollide = false
		lowerMask.CastShadow = false
		lowerMask.Size = Vector3.new(24, maskHeight, 1.2)
		local maskCenter = ring.Position
			- Vector3.yAxis * (ringHalfUp + maskHeight * 0.5 + 0.03)
			+ ringForward * 0.25
		lowerMask.CFrame = CFrame.fromMatrix(maskCenter, camRightDir, Vector3.yAxis)
		lowerMask.Parent = scene
	end

	-- Подсветка RedRing для пульсации в темноте + базовый CFrame для физического импульса хвата
	local baseRingCFrame = ring.CFrame
	local baseRingPos = baseRingCFrame.Position
	local baseRingColor = ring.Color
	local ringLights: { { Light: Light, BaseBrightness: number } } = {}
	for _, desc in ring:GetDescendants() do
		if desc:IsA("Light") then
			table.insert(ringLights, { Light = desc, BaseBrightness = desc.Brightness })
		end
	end
	if #ringLights == 0 then
		local tempLight = Instance.new("PointLight")
		tempLight.Color = Color3.fromRGB(255, 25, 35)
		tempLight.Range = 12
		tempLight.Brightness = 1.6
		tempLight.Parent = ring
		table.insert(ringLights, { Light = tempLight, BaseBrightness = tempLight.Brightness })
	end

	-- Фронтальный красный свет для объёмного 3D-кольца RingModel и выходящих из тьмы кистей
	-- (PortalBackdrop = Neon 0,0,0, поэтому стена остаётся абсолютно чёрной без бликов)
	local handRimLightHolder = Instance.new("Part")
	handRimLightHolder.Name = "PortalHandLightHolder"
	handRimLightHolder.Transparency = 1
	handRimLightHolder.Anchored = true
	handRimLightHolder.CanCollide = false
	handRimLightHolder.CastShadow = false
	handRimLightHolder.Size = Vector3.new(0.2, 0.2, 0.2)
	handRimLightHolder.CFrame = CFrame.new(ring.Position + ringForward * 2.15 + Vector3.yAxis * 0.2)
	handRimLightHolder.Parent = scene

	local handRimLight = Instance.new("PointLight")
	handRimLight.Color = Color3.fromRGB(255, 35, 45)
	handRimLight.Range = 16
	handRimLight.Brightness = 3.8
	handRimLight.Parent = handRimLightHolder
	local handRimBaseBrightness = handRimLight.Brightness
	local handRimInLunge = false

	-- Позиция RootPart в Hidden (фазы 1–3: полностью за PortalBackdrop) и финального выпада LungeScream (фаза 4)
	local hiddenDepth = portalPlaneDepth - TUNING.HiddenBehindPortal
	local hiddenRootCFrame = CFrame.new(
		Vector3.new(ring.Position.X, baseRootCFrame.Position.Y + TUNING.HiddenYOffset, ring.Position.Z)
			+ ringForward * hiddenDepth
	) * baseRootCFrame.Rotation

	local function getLungeRootCFrame(): CFrame
		local targetPoint = finalCamCFrame.Position
			+ finalCamCFrame.LookVector * TUNING.LungeDistanceFromCamera
			+ finalCamCFrame.UpVector * TUNING.LungeHeadScreenYOffset
		local rootY = targetPoint.Y - baseHeadHeight
		return CFrame.new(targetPoint.X, rootY, targetPoint.Z) * baseRootCFrame.Rotation
	end

	if useMocap then
		-- В Blender RedRing расположен в (0, 0, 3.38) относительно ног рига (Z=0).
		-- У KillerRig низ меша находится в rootPart.Y - 1.00 (M6D C0.Y = 1.46, halfSize = 2.46),
		-- поэтому совмещаем Blender Z=3.38 с ring.Position.Y через ring.Position.Y - 2.38.
		rootPart.CFrame = CFrame.new(ring.Position.X, ring.Position.Y - 2.38, ring.Position.Z) * baseRootCFrame.Rotation
	else
		rootPart.CFrame = hiddenRootCFrame
	end

	-- Точки хвата на внутренней кромке 3D-кольца RingModel: запястья внутри отверстия, когти перегибаются наружу поверх обода
	local gripRadius = ringInnerRadius + TUNING.RingGripRimOverlap
	local ringCenter = ring.Position
		+ Vector3.yAxis * TUNING.RingGripYOffset
		+ ringForward * (ringFrontHalf + TUNING.RingGripZOffset)
	local leftSideSign = if leftArm then leftArm.SideSign else 1
	local rightSideSign = if rightArm then rightArm.SideSign else -leftSideSign

	local leftEmergeHandDelta, leftGripHandDelta = buildHandPoseDeltas(leftSideSign, camRightDir, ringForward)
	local rightEmergeHandDelta, rightGripHandDelta = buildHandPoseDeltas(rightSideSign, camRightDir, ringForward)

	local function getGripTarget(sideSign: number): Vector3
		return ringCenter + camRightDir * (sideSign * gripRadius)
	end

	local function getApproachTarget(sideSign: number): Vector3
		-- Точка чуть выше и глубже обода перед резким 0.1с захватом когтями сверху/изнутри
		return getGripTarget(sideSign)
			- camRightDir * (sideSign * 0.22)
			+ Vector3.yAxis * 0.26
			- ringForward * 0.20
	end

	local function getHiddenHandTarget(arm: ArmRig): (Vector3, Vector3)
		local shoulderPos = (getParentLiveCF(arm.Upper) * arm.Upper.CFrame).Position
		local s = arm.SideSign
		-- Глубоко за PortalBackdrop (-1.35) и чуть ниже плеча, чтобы даже длинные когти перчатки не выглядывали раньше фазы
		local hiddenPos = baseRingPos
			+ camRightDir * (s * 0.90)
			+ Vector3.yAxis * (TUNING.RingGripYOffset - 0.55)
			+ ringForward * (portalPlaneDepth - 1.35)
		local hiddenPole = shoulderPos
			+ camRightDir * (s * 1.25)
			- Vector3.yAxis * 0.35
			- ringForward * 1.1
		return hiddenPos, hiddenPole
	end

	local function getGripPole(arm: ArmRig): Vector3
		local shoulderPos = (getParentLiveCF(arm.Upper) * arm.Upper.CFrame).Position
		local s = arm.SideSign
		return shoulderPos
			+ camRightDir * (s * TUNING.ElbowOutwardOffset)
			- Vector3.yAxis * 0.22
			- ringForward * 0.65
	end

	local function getLungeHandTarget(arm: ArmRig): (Vector3, Vector3)
		local shoulderPos = (getParentLiveCF(arm.Upper) * arm.Upper.CFrame).Position
		local s = arm.SideSign
		local clawPos = finalCamCFrame.Position
			+ finalCamCFrame.LookVector * 0.9
			+ camRightDir * (s * 1.05)
			- camUpDir * 0.12
		local polePos = shoulderPos
			+ camRightDir * (s * 1.75)
			- Vector3.yAxis * 0.7
			- toCameraDir * 0.35
		return clawPos, polePos
	end

	local function createHandState(arm: ArmRig?): HandAnimState
		local pos = Vector3.zero
		local pole = Vector3.zero
		if arm then
			pos, pole = getHiddenHandTarget(arm)
		end
		return {
			Stage = "Hidden",
			StageStart = 0,
			StageDuration = 1,
			ImpactStart = -10,
			ImpactDuration = 0,
			StartPos = pos,
			StartPole = pole,
			CurrentPos = pos,
			CurrentPole = pole,
			Protract = 0,
			GripWeight = 0,
		}
	end

	local leftHandState = createHandState(leftArm)
	local rightHandState = createHandState(rightArm)

	-- Пружинная вторичная инерция суставов (follow-through с естественным перелётом overshoot и возвратом)
	local lowerPitchSpring = createSpring(0, 11.0, 0.74)
	local torsoPitchSpring = createSpring(TUNING.HiddenTorsoLeanBack, 10.0, 0.68)
	local torsoTiltSpring = createSpring(0, 8.5, 0.64)
	local headTiltSpring = createSpring(0, 6.2, 0.60)
	local headPitchSpring = createSpring(0, 7.5, 0.64)
	local headYawSpring = createSpring(0, 14.0, 0.62)
	local jawSpring = createSpring(0, 15.0, 0.62)
	local legBackSpring = createSpring(TUNING.HiddenLegBackDegrees, 11.0, 0.76)
	local kneeBackSpring = createSpring(32, 11.0, 0.76)
	local shoulderLagSpring = createSpring(0, 7.5, 0.66)
	local wristFollowSpring = createSpring(0, 8.5, 0.58)
	local eyeYawSpring = createSpring(0, 12.0, 0.68)
	local eyePitchSpring = createSpring(0, 12.0, 0.72)
	local earPinSpring = createSpring(0, 10.0, 0.62)
	local fingerDrumWeight = 0

	-- Глубокое низкочастотное дыхание грудной клетки в фазе взгляда из темноты
	local targetBreathWeight = 0
	local curBreathWeight = 0
	local breathPhase = 0

	-- Одиночный физический импульс кольца RedRing от веса хвата руками
	local ringImpactStart = -10
	local ringImpactDuration = 0
	local ringImpactSide = 1
	local ringImpactStrength = 1
	local curRingOffset = Vector3.zero

	-- Плавное разгорание глаз в тени (Фаза 3)
	local eyeFadeStart = -1
	local eyeFadeDuration = 1.05
	local eyeFadeFrom = 0
	local eyeFadeTo = 0
	local curEyeIntensity = 0
	local eyesProjectToPortal = not useMocap

	-- Определяем, какая рука на левом краю экрана (-camRightDir), а какая на правом (+camRightDir)
	local screenLeftArm = if rightSideSign < 0 then rightArm else leftArm
	local screenRightArm = if rightSideSign < 0 then leftArm else rightArm
	local screenLeftState = if rightSideSign < 0 then rightHandState else leftHandState
	local screenRightState = if rightSideSign < 0 then leftHandState else rightHandState
	local screenLeftSign = -1
	local screenRightSign = 1

	-- Живая операторская камера в RenderStepped (дуговой orbit, низкочастотное дыхание, динамический FOV 55 -> 47 -> 80)
	local baseFocusDist = math.max(1.0, (baseRingPos - camPart.CFrame.Position):Dot(camLookDir))
	local baseLookTarget = camPart.CFrame.Position + camLookDir * baseFocusDist

	local camFocusMode: CamFocusMode = "Center"
	local targetCamPos = camPart.CFrame.Position
	local curCamPos = camPart.CFrame.Position
	local camPosSpeed = 1.6

	local curLookTarget = baseLookTarget
	local camLookSpeed = 6.5

	local targetOrbitDeg = -TUNING.OrbitArcDeg
	local curOrbitDeg = -TUNING.OrbitArcDeg
	local camOrbitSpeed = 1.25
	local targetOrbitDriftWeight = 1.0
	local curOrbitDriftWeight = 1.0

	local targetRollDeg = 0
	local curRollDeg = 0
	local camRollSpeed = 5.5

	local targetFOV = TUNING.HandsFOV
	local curFOV = TUNING.HandsFOV
	local camFOVSpeed = 2.2

	local handheldIntensity = 1.0
	local recoilOffset = Vector3.zero
	local recoilDecay = 6.0
	local kickRollDeg = 0
	local kickRollDecay = 5.8
	local camNodPitchSpring = createSpring(0, 14.0, 0.66) -- одиночный инерционный кивок камеры (1–2°)

	local camLungeActive = false
	local camLungeStart = 0
	local camLungeDuration = 0.26
	local camLungeFromCF = camPart.CFrame
	local camLungeFromFOV = TUNING.AnticipationFOV
	local lastComposedCamCF = camPart.CFrame
	local frozenCamCFrame = lungeCamCFrame
	local frozenFOV = TUNING.LungeFOV

	local ringPulseActive = true
	local elapsed = 0
	local isFrozen = false
	local isDestroyed = false
	local frozenTransforms: { [string]: CFrame } = {}
	local activeRootTween: Tween? = nil
	local renderConn: RBXScriptConnection? = nil

	local function playSoundSlot(slot: SoundSlot, pitchDelta: number?, volumeOverride: number?): Sound?
		if isDestroyed or not sceneSoundsFolder.Parent or not isValidSoundId(slot.Id) then
			return nil
		end
		local s = Instance.new("Sound")
		s.SoundId = slot.Id
		s.Volume = if volumeOverride ~= nil then volumeOverride else slot.Volume
		s.PlaybackSpeed = math.max(0.05, slot.PlaybackSpeed + (pitchDelta or 0))
		s.Looped = slot.Looped
		s.Parent = sceneSoundsFolder
		s:Play()
		if not slot.Looped then
			s.Ended:Connect(function()
				if s.Parent then
					s:Destroy()
				end
			end)
		end
		return s
	end

	local function triggerRingImpact(sideSign: number, duration: number, strength: number)
		ringImpactStart = elapsed
		ringImpactDuration = duration
		ringImpactSide = sideSign
		ringImpactStrength = strength
	end

	local function triggerCameraNod(nodStrength: number, worldImpulse: Vector3, rollKickDeg: number?)
		-- Одиночный инерционный кивок камеры вниз (1–2°) с плавным демпфированным возвратом без джиттера
		camNodPitchSpring.Velocity -= TUNING.GrabNodImpulseVel * nodStrength
		recoilOffset += worldImpulse
		if rollKickDeg ~= nil then
			kickRollDeg += rollKickDeg
		end
	end

	local function startCameraLungeBlend(duration: number)
		camLungeFromCF = lastComposedCamCF
		camLungeFromFOV = curFOV
		camLungeStart = elapsed
		camLungeDuration = math.max(1e-3, duration)
		camLungeActive = true
	end

	local function getBoneFocusPosition(bone: Bone?, fallbackPos: Vector3): Vector3
		if bone then
			local pos = bone.TransformedWorldCFrame.Position
			if (pos - baseRingPos).Magnitude < 50 then
				return pos
			end
			return getLiveWorldCF(bone).Position
		end
		return fallbackPos
	end

	local function computeDesiredLookTarget(): Vector3
		if camFocusMode == "LeftHand" then
			local handPos = getBoneFocusPosition(
				if screenLeftArm then screenLeftArm.Hand else nil,
				screenLeftState.CurrentPos
			)
			return baseLookTarget:Lerp(handPos, TUNING.GrabLookBlend)
		elseif camFocusMode == "RightHand" then
			local handPos = getBoneFocusPosition(
				if screenRightArm then screenRightArm.Hand else nil,
				screenRightState.CurrentPos
			)
			return baseLookTarget:Lerp(handPos, TUNING.GrabLookBlend)
		elseif camFocusMode == "Head" then
			local headPos = getBoneFocusPosition(headBone, baseLookTarget)
			-- В фазах со скрытым корпусом проецируем фокус на уровень светящихся глаз в центре кольца
			if eyesProjectToPortal then
				headPos = headPos + Vector3.yAxis * TUNING.EyesPortalYOffset
			end
			return baseLookTarget:Lerp(headPos, TUNING.HeadLookBlend)
		end
		return baseLookTarget
	end

	local function startEyeFade(toIntensity: number, duration: number)
		eyeFadeFrom = curEyeIntensity
		eyeFadeTo = toIntensity
		eyeFadeStart = elapsed
		eyeFadeDuration = duration
	end

	local function applyEyes()
		if not headBone then
			return
		end
		local headWorldCF = getLiveWorldCF(headBone)
		if eyesProjectToPortal and #eyeEntries > 0 then
			-- В фазе 3 проецируем только GlowingEyes на 0.14 студа перед PortalBackdrop,
			-- чтобы глаза светились в пустой черноте кольца, пока тело/голова полностью скрыты за стеной
			local portalEyeDepth = portalPlaneDepth + TUNING.EyesPortalPopOffset
			local avgEyeDepth = 0
			for _, entry in eyeEntries do
				local basePos = (headWorldCF * entry.Offset).Position
				avgEyeDepth += (basePos - baseRingPos):Dot(ringForward)
			end
			avgEyeDepth /= #eyeEntries
			local pushForward = math.max(0, portalEyeDepth - avgEyeDepth)
			local shiftVec = ringForward * pushForward + Vector3.yAxis * TUNING.EyesPortalYOffset
			for _, entry in eyeEntries do
				local baseCF = headWorldCF * entry.Offset
				entry.Part.CFrame = CFrame.new(baseCF.Position + shiftVec) * baseCF.Rotation
			end
		else
			for _, entry in eyeEntries do
				entry.Part.CFrame = headWorldCF * entry.Offset
			end
		end
	end

	local function evaluateHand(
		arm: ArmRig,
		state: HandAnimState,
		emergeHandDelta: CFrame,
		gripHandDelta: CFrame
	)
		local s = arm.SideSign
		local hiddenPos, hiddenPole = getHiddenHandTarget(arm)
		local approachPos = getApproachTarget(s)
		local gripPos = getGripTarget(s)
		local gripPole = getGripPole(arm)

		local targetPos = hiddenPos
		local targetPole = hiddenPole
		local protract = 0
		local gripWeight = 0
		local activeHandDelta = emergeHandDelta

		if state.Stage == "Hidden" then
			targetPos = hiddenPos
			targetPole = hiddenPole
			protract = 0
			gripWeight = 0
		elseif state.Stage == "Emerging" then
			local u = math.clamp((elapsed - state.StageStart) / math.max(1e-4, state.StageDuration), 0, 1)
			local eased = TweenService:GetValue(u, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			targetPos = hiddenPos:Lerp(approachPos, eased)
			targetPole = hiddenPole:Lerp(gripPole, eased)
			protract = eased
			gripWeight = eased
			activeHandDelta = emergeHandDelta
		elseif state.Stage == "Snapping" then
			local u = math.clamp((elapsed - state.StageStart) / math.max(1e-4, state.StageDuration), 0, 1)
			local eased = TweenService:GetValue(u, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			targetPos = approachPos:Lerp(gripPos, eased)
			targetPole = gripPole
			protract = 1
			gripWeight = 1
			-- Резкий подворот кисти и пальцев из раскрытого замаха в жёсткий хват поверх красного обода
			activeHandDelta = emergeHandDelta:Lerp(gripHandDelta, math.clamp(eased, 0, 1.15))
		elseif state.Stage == "Locked" then
			local impactOffset = Vector3.zero
			local elbowFollowOffset = Vector3.zero
			local clenchAngle = 0
			if state.ImpactDuration > 0 then
				local iu = (elapsed - state.ImpactStart) / state.ImpactDuration
				if iu >= 0 and iu < 1 then
					-- Одиночное затухающее остаточное движение предплечья и кисти после хвата (без дрожи)
					local damp = math.sin(math.pi * iu) * math.exp(-3.4 * iu)
					impactOffset = (camRightDir * (s * 0.045) - Vector3.yAxis * 0.075 - ringForward * 0.035) * damp
					elbowFollowOffset = (camRightDir * (s * 0.22) - Vector3.yAxis * 0.20) * damp
					clenchAngle = math.rad(16 * damp)
				end
			end
			targetPos = gripPos + curRingOffset + impactOffset
			targetPole = gripPole + elbowFollowOffset
			protract = 1
			gripWeight = 1
			local wristExtraAngle = clenchAngle * s + math.rad(wristFollowSpring.Value * 0.35 * s)
			if math.abs(wristExtraAngle) > 1e-4 then
				local clenchAxis = (camRightDir * (-s * 0.4) + ringForward * 0.9).Unit
				activeHandDelta = CFrame.fromAxisAngle(clenchAxis, wristExtraAngle) * gripHandDelta
			else
				activeHandDelta = gripHandDelta
			end
		elseif state.Stage == "Anticipation" then
			-- Фаза оттяжки: когти глубже вжимаются в обод, локти разводятся и напрягаются перед прыжком
			local u = math.clamp((elapsed - state.StageStart) / math.max(1e-4, state.StageDuration), 0, 1)
			local eased = TweenService:GetValue(u, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			targetPos = gripPos + curRingOffset + (-Vector3.yAxis * 0.06 - ringForward * 0.05) * eased
			targetPole = gripPole + (camRightDir * (s * 0.35) + Vector3.yAxis * 0.16 - ringForward * 0.32) * eased
			protract = 1
			gripWeight = 1
			local clenchAxis = (camRightDir * (-s * 0.4) + ringForward * 0.9).Unit
			activeHandDelta = CFrame.fromAxisAngle(clenchAxis, math.rad(12 * eased) * s) * gripHandDelta
		elseif state.Stage == "Lunge" then
			local u = math.clamp((elapsed - state.StageStart) / math.max(1e-4, state.StageDuration), 0, 1)
			local eased = TweenService:GetValue(u, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			local clawPos, lungePole = getLungeHandTarget(arm)
			targetPos = state.StartPos:Lerp(clawPos, math.clamp(eased, 0, 1.08))
			targetPole = state.StartPole:Lerp(lungePole, math.clamp(eased, 0, 1))
			protract = math.max(0, 1 - u)
			gripWeight = math.max(0, 1 - u)
			-- Хлёсткий доворот запястий с запаздыванием на броске когтями в камеру
			local whipAngle = math.rad(wristFollowSpring.Value * s)
			activeHandDelta = CFrame.fromAxisAngle(camLookDir, whipAngle) * gripHandDelta
		end

		state.CurrentPos = targetPos
		state.CurrentPole = targetPole
		state.Protract = protract
		state.GripWeight = gripWeight

		local shoulderOffset: Vector3? = nil
		if protract > 1e-4 then
			local breathLift = math.sin(breathPhase) * 0.03 * curBreathWeight
			local lagPush = shoulderLagSpring.Value * 0.015
			shoulderOffset = (ringForward * (TUNING.ShoulderProtractZ + lagPush) + camRightDir * (s * TUNING.ShoulderProtractX))
				* protract
				+ Vector3.yAxis * breathLift
		end
		solveArmIK(arm, rootPart, targetPos, targetPole, shoulderOffset, activeHandDelta, gripWeight)

		-- Анимация 15 костей пальцев (57-костный HQ риг): растопыривание -> резкий хват -> барабанная дробь -> когти на выпаде
		local sideName = if arm == leftArm then "Left" else "Right"
		if bones[`{sideName}Index1`] ~= nil then
			-- В локальных координатах кости пальца: для Left curl<0 сжимает внутрь, для Right curl>0 сжимает внутрь
			local curlSign = if sideName == "Left" then -1 else 1
			local curlDeg = 20
			local spreadDeg = 4
			if state.Stage == "Emerging" then
				local u = math.clamp((elapsed - state.StageStart) / math.max(1e-4, state.StageDuration), 0, 1)
				curlDeg = 18 - 36 * u -- плавно раскрывает когти до -18°
				spreadDeg = 4 + 12 * u
			elseif state.Stage == "Snapping" then
				local u = math.clamp((elapsed - state.StageStart) / math.max(1e-4, state.StageDuration), 0, 1)
				local eased = TweenService:GetValue(u, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				curlDeg = -18 + 72 * eased -- резкое захлопывание когтей на ободе
				spreadDeg = 16 - 11 * math.clamp(eased, 0, 1)
			elseif state.Stage == "Locked" then
				curlDeg = 50
				spreadDeg = 5
				if state.ImpactDuration > 0 then
					local iu = (elapsed - state.ImpactStart) / state.ImpactDuration
					if iu >= 0 and iu < 1 then
						curlDeg += 14 * math.sin(math.pi * iu) * math.exp(-3.4 * iu)
					end
				end
			elseif state.Stage == "Anticipation" then
				local u = math.clamp((elapsed - state.StageStart) / math.max(1e-4, state.StageDuration), 0, 1)
				curlDeg = 50 + 18 * u
				spreadDeg = 3
			elseif state.Stage == "Lunge" then
				local u = math.clamp((elapsed - state.StageStart) / math.max(1e-4, state.StageDuration), 0, 1)
				local eased = TweenService:GetValue(u, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				curlDeg = 64 - 80 * math.clamp(eased, 0, 1.05) -- взрывное раскрытие всех 10 когтей в камеру
				spreadDeg = 3 + 16 * math.clamp(eased, 0, 1)
			end

			local phaseOff = if sideName == "Left" then 0 else 1.4
			local thumbC = math.rad(curlDeg * 0.72) * curlSign
			local t1, t2, t3 = bones[`{sideName}Thumb1`], bones[`{sideName}Thumb2`], bones[`{sideName}Thumb3`]
			if t1 then t1.Transform = CFrame.Angles(math.rad(-spreadDeg * 0.35), 0, thumbC * 0.65) end
			if t2 then t2.Transform = CFrame.Angles(0, 0, thumbC * 0.80) end
			if t3 then t3.Transform = CFrame.Angles(0, 0, thumbC * 0.70) end

			for fi, fname in FINGER_NAMES do
				local drum = if state.Stage == "Locked" and fingerDrumWeight > 0.01
					then math.sin(elapsed * 4.2 + fi * 0.95 + phaseOff) * 14 * fingerDrumWeight
					else 0
				local c = math.rad(curlDeg + drum) * curlSign
				local sp = math.rad(spreadDeg * ((fi - 2.5) * 0.62))
				local b1, b2, b3 = bones[`{sideName}{fname}1`], bones[`{sideName}{fname}2`], bones[`{sideName}{fname}3`]
				if b1 then b1.Transform = CFrame.Angles(sp, 0, c * 0.65) end
				if b2 then b2.Transform = CFrame.Angles(0, 0, c * 0.85) end
				if b3 then b3.Transform = CFrame.Angles(0, 0, c * 0.75) end
			end
		end
	end

	local function solveFrame(dt: number)
		-- 0. Вторичная инерция (пружины с естественным overshoot) + глубокое дыхание грудной клетки
		local curLowerPitch = stepSpring(lowerPitchSpring, dt)
		local curTorsoPitch = stepSpring(torsoPitchSpring, dt)
		local curTorsoTilt = stepSpring(torsoTiltSpring, dt)
		local curHeadTilt = stepSpring(headTiltSpring, dt)
		local curHeadPitch = stepSpring(headPitchSpring, dt)
		local curHeadYaw = stepSpring(headYawSpring, dt)
		local curJawFraction = math.clamp(stepSpring(jawSpring, dt), 0, 1.08)
		local curLegBack = stepSpring(legBackSpring, dt)
		local curKneeBack = stepSpring(kneeBackSpring, dt)
		stepSpring(shoulderLagSpring, dt)
		stepSpring(wristFollowSpring, dt)
		local curEyeYaw = stepSpring(eyeYawSpring, dt)
		local curEyePitch = stepSpring(eyePitchSpring, dt)
		local curEarPin = stepSpring(earPinSpring, dt)

		curBreathWeight += (targetBreathWeight - curBreathWeight) * (1 - math.exp(-2.8 * dt))
		breathPhase += dt * 2 * math.pi * TUNING.ChestBreathFreqHz
		local breathPitchDeg = math.sin(breathPhase) * TUNING.ChestBreathAmpDeg * curBreathWeight

		-- Физический одиночный импульс кольца RedRing от веса хвата руками
		local ringImpulseOffset = Vector3.zero
		local ringImpulseRot = CFrame.identity
		if ringImpactDuration > 0 then
			local ru = (elapsed - ringImpactStart) / ringImpactDuration
			if ru >= 0 and ru < 1 then
				local rdamp = math.sin(math.pi * ru) * math.exp(-4.0 * ru) * ringImpactStrength
				ringImpulseOffset = (
					camRightDir * (ringImpactSide * 0.045)
					- Vector3.yAxis * 0.085
					+ ringForward * 0.035
				) * rdamp
				ringImpulseRot = CFrame.fromAxisAngle(camLookDir, math.rad(-ringImpactSide * 1.6 * rdamp))
			end
		end
		curRingOffset = ringImpulseOffset
		ring.CFrame = CFrame.new(baseRingPos + ringImpulseOffset) * ringImpulseRot * baseRingCFrame.Rotation

		if not useMocap then
			-- 1. Корпус (ведущий наклон UpperTorso + низкочастотное дыхание в фазе 3)
			if lowerTorsoBone then
				applyWorldRotation(lowerTorsoBone, CFrame.fromAxisAngle(camRightDir, math.rad(curLowerPitch)))
			end
			if upperTorsoBone then
				local torsoWorldDelta = CFrame.fromAxisAngle(camLookDir, math.rad(curTorsoTilt))
					* CFrame.fromAxisAngle(camRightDir, math.rad(curTorsoPitch + breathPitchDeg))
				applyWorldRotation(upperTorsoBone, torsoWorldDelta)
			end

			-- 2. Голова (запаздывающий наклон с overshoot + редкий нервный микро-импульс yaw)
			if headBone and bindRotInRoot["Head"] then
				local headWorldDelta = CFrame.fromAxisAngle(camLookDir, math.rad(curHeadTilt))
					* CFrame.fromAxisAngle(Vector3.yAxis, math.rad(curHeadYaw))
					* CFrame.fromAxisAngle(camRightDir, math.rad(curHeadPitch + breathPitchDeg * 0.35))
				applyAbsoluteWorldDelta(headBone, rootPart, bindRotInRoot["Head"], headWorldDelta)
			end

			-- 3. Челюсть (упругое раскрытие с лёгким перелётом)
			if jawBone and headBone then
				local liveJawAxis = getLiveWorldCF(headBone):VectorToWorldSpace(headLocalRightAxis).Unit
				local jawAngleRad = math.rad(curJawFraction * TUNING.JawOpenDegrees * TUNING.JawAxisSign)
				applyWorldRotation(jawBone, CFrame.fromAxisAngle(liveJawAxis, jawAngleRad))
			end

			-- 3b. Нативные 3D-кости глаз, зрачков, ушей, игл и хвоста (57-костный HQ риг)
			if leftEyeBone or rightEyeBone then
				local eyeWorldDelta = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(curEyeYaw))
					* CFrame.fromAxisAngle(camRightDir, math.rad(curEyePitch))
				if leftEyeBone then applyWorldRotation(leftEyeBone, eyeWorldDelta) end
				if rightEyeBone then applyWorldRotation(rightEyeBone, eyeWorldDelta) end
				local pupilWorldDelta = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(curEyeYaw * 0.35))
					* CFrame.fromAxisAngle(camRightDir, math.rad(curEyePitch * 0.35))
				if leftPupilBone then applyWorldRotation(leftPupilBone, pupilWorldDelta) end
				if rightPupilBone then applyWorldRotation(rightPupilBone, pupilWorldDelta) end
			end
			if leftEarBone then
				local earDelta = CFrame.fromAxisAngle(camRightDir, math.rad(curEarPin - curHeadTilt * 0.25))
					* CFrame.fromAxisAngle(camLookDir, math.rad(-curEarPin * 0.35))
				applyWorldRotation(leftEarBone, earDelta)
			end
			if rightEarBone then
				local earDelta = CFrame.fromAxisAngle(camRightDir, math.rad(curEarPin + curHeadTilt * 0.25))
					* CFrame.fromAxisAngle(camLookDir, math.rad(curEarPin * 0.35))
				applyWorldRotation(rightEarBone, earDelta)
			end
			if topQuillBone then
				applyWorldRotation(topQuillBone, CFrame.fromAxisAngle(camLookDir, math.rad(curHeadTilt * 0.45)) * CFrame.fromAxisAngle(camRightDir, math.rad(-curEarPin * 0.5)))
			end
			if midQuillBone then
				applyWorldRotation(midQuillBone, CFrame.fromAxisAngle(camLookDir, math.rad(curHeadTilt * 0.35)) * CFrame.fromAxisAngle(camRightDir, math.rad(-curEarPin * 0.4)))
			end
			if lowQuillBone then
				applyWorldRotation(lowQuillBone, CFrame.fromAxisAngle(camLookDir, math.rad(curHeadTilt * 0.25)) * CFrame.fromAxisAngle(camRightDir, math.rad(-curEarPin * 0.3)))
			end
			if tailBone then
				applyWorldRotation(tailBone, CFrame.fromAxisAngle(Vector3.yAxis, math.rad(math.sin(elapsed * 2.4) * 6)))
			end

			-- 4. Ноги отведены назад за PortalBackdrop в фазах 1–3
			if leftUpperLeg then
				applyWorldRotation(leftUpperLeg, CFrame.fromAxisAngle(camRightDir, math.rad(curLegBack)))
			end
			if leftLowerLeg then
				applyWorldRotation(leftLowerLeg, CFrame.fromAxisAngle(camRightDir, math.rad(curKneeBack)))
			end
			if rightUpperLeg then
				applyWorldRotation(rightUpperLeg, CFrame.fromAxisAngle(camRightDir, math.rad(curLegBack)))
			end
			if rightLowerLeg then
				applyWorldRotation(rightLowerLeg, CFrame.fromAxisAngle(camRightDir, math.rad(curKneeBack)))
			end

			-- 5. 2-костный IK рук с анатомическим хватом, остаточным движением предплечья и дожимом кисти
			if leftArm then
				evaluateHand(leftArm, leftHandState, leftEmergeHandDelta, leftGripHandDelta)
			end
			if rightArm then
				evaluateHand(rightArm, rightHandState, rightEmergeHandDelta, rightGripHandDelta)
			end
		end

		-- 6. Плавное усиление свечения GlowingEyes в фазе 3
		if eyeFadeStart >= 0 then
			local eu = math.clamp((elapsed - eyeFadeStart) / math.max(1e-4, eyeFadeDuration), 0, 1)
			local eased = TweenService:GetValue(eu, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
			curEyeIntensity = eyeFadeFrom + (eyeFadeTo - eyeFadeFrom) * eased
			setEyesIntensity(eyeCache, curEyeIntensity)
			if eu >= 1 then
				eyeFadeStart = -1
			end
		end

		-- 7. Пульсация красного свечения RedRing
		local pulse = if ringPulseActive
			then (0.7 + 0.45 * (0.5 + 0.5 * math.sin(elapsed * 5.0)))
			else (0.95 + 0.05 * math.sin(elapsed * 2.6))
		ring.Color = Color3.new(
			math.clamp(baseRingColor.R * pulse, 0, 1),
			math.clamp(baseRingColor.G * pulse, 0, 1),
			math.clamp(baseRingColor.B * pulse, 0, 1)
		)
		for _, entry in ringLights do
			entry.Light.Brightness = entry.BaseBrightness * pulse
		end
		if not handRimInLunge then
			handRimLight.Brightness = handRimBaseBrightness * pulse
		end

		-- 8. Живая операторская камера: плавный orbit, подкрадывание, низкочастотное дыхание, инерционный кивок и FOV 55 -> 47 -> 80
		local posAlpha = 1 - math.exp(-camPosSpeed * dt)
		local lookAlpha = 1 - math.exp(-camLookSpeed * dt)
		local orbitAlpha = 1 - math.exp(-camOrbitSpeed * dt)
		local rollAlpha = 1 - math.exp(-camRollSpeed * dt)
		local fovAlpha = 1 - math.exp(-camFOVSpeed * dt)

		curCamPos = curCamPos:Lerp(targetCamPos, posAlpha)
		curLookTarget = curLookTarget:Lerp(computeDesiredLookTarget(), lookAlpha)
		curOrbitDeg += (targetOrbitDeg - curOrbitDeg) * orbitAlpha
		curOrbitDriftWeight += (targetOrbitDriftWeight - curOrbitDriftWeight) * (1 - math.exp(-3.0 * dt))
		curRollDeg += (targetRollDeg - curRollDeg) * rollAlpha
		curFOV += (targetFOV - curFOV) * fovAlpha

		recoilOffset *= math.exp(-recoilDecay * dt)
		kickRollDeg *= math.exp(-kickRollDecay * dt)
		local nodPitchDeg = stepSpring(camNodPitchSpring, dt)

		-- Плавный дуговой дрейф (orbit) вокруг центра кольца
		local orbitDrift = math.sin(elapsed * 0.55) * TUNING.OrbitDriftAmpDeg * curOrbitDriftWeight
		local totalOrbitDeg = curOrbitDeg + orbitDrift
		local radialFromTarget = curCamPos - baseLookTarget
		local orbitedPos = baseLookTarget
			+ CFrame.fromAxisAngle(Vector3.yAxis, math.rad(totalOrbitDeg)):VectorToWorldSpace(radialFromTarget)

		-- Исключительно низкочастотное «дыхание» ручной камеры без высокочастотного джиттера
		local breathX = math.noise(elapsed * 0.55, 1.37, 0)
		local breathY = math.noise(elapsed * 0.48, 4.91, 0)
		local breathRoll = math.noise(elapsed * 0.60, 9.23, 0) * 1.5

		local handheldPosOffset = (camRightDir * breathX + camUpDir * breathY)
			* (TUNING.HandheldPosAmp * handheldIntensity)
		local totalRollDeg = curRollDeg
			+ kickRollDeg
			+ math.clamp(breathRoll, -1, 1) * TUNING.HandheldRollDeg * handheldIntensity

		local povPos = orbitedPos + recoilOffset + handheldPosOffset
		local povTarget = curLookTarget
		if (povTarget - povPos).Magnitude < 0.05 then
			povTarget = povPos + camLookDir
		end
		local composedCF = CFrame.lookAt(povPos, povTarget, camUpDir)
			* CFrame.Angles(math.rad(nodPitchDeg), 0, math.rad(totalRollDeg))
		local composedFOV = curFOV

		if camLungeActive then
			local lu = math.clamp((elapsed - camLungeStart) / camLungeDuration, 0, 1)
			local eased = TweenService:GetValue(lu, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			-- В момент броска стремительно выходим в финальный ракурс lungeCamCFrame и раскрываем FOV до ~80
			composedCF = camLungeFromCF:Lerp(lungeCamCFrame, eased)
			composedFOV = camLungeFromFOV + (TUNING.LungeFOV - camLungeFromFOV) * eased
			curFOV = composedFOV
		end

		lastComposedCamCF = composedCF
		camera.CFrame = composedCF
		camera.FieldOfView = composedFOV

		-- 9. Светящиеся глаза
		applyEyes()
	end

	-- Первичный расчёт позы на 0-м кадре (тело, голова, ноги и руки скрыты за PortalBackdrop)
	solveFrame(1)

	renderConn = RunService.RenderStepped:Connect(function(dt: number)
		if isFrozen then
			for boneName, bone in bones do
				bone.Transform = frozenTransforms[boneName] or CFrame.identity
			end
			-- При Freeze-Frame полностью отключаем покачивание и фиксируем финальный кадр (FOV ~80, Dutch -6°)
			camera.CFrame = frozenCamCFrame
			camera.FieldOfView = frozenFOV
			applyEyes()
			return
		end

		elapsed += dt
		solveFrame(dt)
	end)

	Lighting.Ambient = Color3.new(0, 0, 0)
	Lighting.OutdoorAmbient = Color3.new(0, 0, 0)
	camera.CFrame = lastComposedCamCF
	camera.FieldOfView = TUNING.HandsFOV

	-- Скрытие игрового HUD на время сцены
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui
	local hiddenGuis: { ScreenGui } = {}
	for _, child in playerGui:GetChildren() do
		if child:IsA("ScreenGui") and child.Name ~= "OriginalXVictoryUI" and child.Enabled then
			child.Enabled = false
			table.insert(hiddenGuis, child)
		end
	end

	-- Киношные полосы (letterbox) и текст "I AM GOD"
	local gui = Instance.new("ScreenGui")
	gui.Name = "OriginalXVictoryUI"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 100
	gui.Parent = playerGui

	local topBar = Instance.new("Frame")
	topBar.Name = "TopLetterbox"
	topBar.Size = UDim2.fromScale(1, 0.11)
	topBar.Position = UDim2.fromScale(0, 0)
	topBar.BackgroundColor3 = Color3.new(0, 0, 0)
	topBar.BorderSizePixel = 0
	topBar.ZIndex = 1
	topBar.Parent = gui

	local bottomBar = Instance.new("Frame")
	bottomBar.Name = "BottomLetterbox"
	bottomBar.Size = UDim2.fromScale(1, 0.11)
	bottomBar.Position = UDim2.fromScale(0, 0.89)
	bottomBar.BackgroundColor3 = Color3.new(0, 0, 0)
	bottomBar.BorderSizePixel = 0
	bottomBar.ZIndex = 1
	bottomBar.Parent = gui

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.8, 0.14)
	label.Position = UDim2.fromScale(0.1, 0.74)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Arcade
	label.TextScaled = false
	label.TextSize = 42
	label.TextColor3 = Color3.fromRGB(220, 15, 25)
	label.TextStrokeTransparency = 0
	label.RichText = true
	label.ZIndex = 5
	label.Text = ""
	label.Parent = gui

	scene.Destroying:Connect(function()
		isDestroyed = true
		if mocapTrack then
			mocapTrack:Stop(0)
			mocapTrack = nil
		end
		if mocapAnimObj and mocapAnimObj.Parent then
			mocapAnimObj:Destroy()
			mocapAnimObj = nil
		end
		if activeRootTween then
			activeRootTween:Cancel()
			activeRootTween = nil
		end
		for _, audioTween in activeAudioTweens do
			audioTween:Cancel()
		end
		table.clear(activeAudioTweens)
		if sceneSoundsFolder.Parent then
			for _, desc in sceneSoundsFolder:GetDescendants() do
				if desc:IsA("Sound") then
					desc:Stop()
				end
			end
			sceneSoundsFolder:Destroy()
		end
		if renderConn then
			renderConn:Disconnect()
			renderConn = nil
		end
		if camera.Parent ~= nil then
			camera.FieldOfView = savedFOV
		end
		if lowerMask and lowerMask.Parent then
			lowerMask:Destroy()
			lowerMask = nil
		end
		for _, savedGui in hiddenGuis do
			if savedGui.Parent then
				savedGui.Enabled = true
			end
		end
		table.clear(hiddenGuis)
		if gui.Parent then
			gui:Destroy()
		end
	end)

	if useMocap and mocapTrack then
		-- =========================================================================
		-- MOCAP-РЕЖИМ (Blender OriginalX_Victory_Mocap, 210 кадров @ 30fps)
		-- Animator ведёт все 57 костей, а POV-камера, кольца, глаза и SFX работают поверх
		-- =========================================================================
		mocapTrack:Play(0, 1, 1)

		portalHumSound = playSoundSlot(SOUNDS.PortalHum, 0, 0)
		if portalHumSound then
			local humFadeIn = TweenService:Create(
				portalHumSound,
				TweenInfo.new(TUNING.PortalHumFadeIn, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ Volume = SOUNDS.PortalHum.Volume }
			)
			table.insert(activeAudioTweens, humFadeIn)
			humFadeIn:Play()
		end

		-- Фаза 1 (0.00–1.80с): левая рука вытягивается и резко хватает обод (~1.33с)
		camFocusMode = "Center"
		targetFOV = TUNING.HandsFOV
		camFOVSpeed = 3.0
		targetOrbitDeg = -TUNING.OrbitArcDeg
		camOrbitSpeed = 0.85
		targetCamPos = camPart.CFrame.Position + camLookDir * 0.45
		camPosSpeed = 0.45
		handheldIntensity = 1.0

		task.wait(1.33)
		if isDestroyed then return end

		playSoundSlot(SOUNDS.HandGrabLeft)
		triggerRingImpact(screenLeftSign, TUNING.RingImpulseDuration, 1.0)
		camFocusMode = "LeftHand"
		camLookSpeed = 14.0
		triggerCameraNod(1.0, -camLookDir * 0.24 - camUpDir * 0.04, -screenLeftSign * TUNING.GrabRollKickDeg)

		task.wait(0.47)
		if isDestroyed then return end

		-- Фаза 2 (1.80–3.50с): правая рука вытягивается и хватает обод (~3.17с)
		targetOrbitDeg = TUNING.OrbitArcDeg
		camOrbitSpeed = 0.95
		targetCamPos = camPart.CFrame.Position + camLookDir * 0.95
		camPosSpeed = 0.55

		task.wait(1.37)
		if isDestroyed then return end

		playSoundSlot(SOUNDS.HandGrabRight)
		triggerRingImpact(screenRightSign, TUNING.RingImpulseDuration, 1.05)
		camFocusMode = "RightHand"
		camLookSpeed = 15.0
		triggerCameraNod(1.08, -camLookDir * 0.26 - camUpDir * 0.05, -screenRightSign * TUNING.GrabRollKickDeg)

		task.wait(0.33)
		if isDestroyed then return end

		-- Фаза 3 (3.50–5.20с): GlowingEyes, HeadTilt в мокапе, FOV 55 -> 47 и "I AM "
		ringPulseActive = false
		startEyeFade(1.0, 1.10)
		playSoundSlot(SOUNDS.PullUpRiser)

		camFocusMode = "Head"
		camLookSpeed = 9.5
		targetOrbitDeg = 0
		camOrbitSpeed = 1.35
		targetCamPos = camPart.CFrame.Position + camLookDir * 1.15 - camLookDir * TUNING.PullUpStepBackDist
		camPosSpeed = 4.2
		targetFOV = TUNING.EyesStareFOV
		camFOVSpeed = 1.65
		handheldIntensity = 1.25

		task.wait(0.30)
		if isDestroyed then return end

		targetCamPos = finalCamCFrame.Position * 0.85 + camPart.CFrame.Position * 0.15
		camPosSpeed = 1.15

		task.wait(0.20)
		if isDestroyed then return end

		local function playTypeTick()
			local jitter = (math.random() * 2 - 1) * TUNING.TypeTickPitchJitter
			playSoundSlot(SOUNDS.TypeTick, jitter)
		end
		for i, ch in { "I", " ", "A", "M", " " } do
			label.Text ..= ch
			if ch ~= " " then
				playTypeTick()
			end
			if i == 2 then
				targetCamPos = finalCamCFrame.Position
				camPosSpeed = 1.25
			end
			task.wait(TUNING.TypeLetterInterval)
			if isDestroyed then return end
		end

		task.wait(0.05)
		if isDestroyed then return end

		-- Фаза 4 (5.20–6.20с): Вспышка "GOD" -> вылет в камеру с раскрытием FOV до ~80 -> Freeze-Frame
		label.Text = 'I AM <font size="64" color="#ff1122"><b>GOD</b></font>'
		startEyeFade(1.35, 0.16)
		playSoundSlot(SOUNDS.GodStinger)

		targetCamPos = finalCamCFrame.Position
		camPosSpeed = 4.0
		targetFOV = TUNING.GodStareFOV
		camFOVSpeed = 8.0
		triggerCameraNod(1.35, -camLookDir * 0.22 - camUpDir * 0.05, -1.8)

		task.wait(0.30)
		if isDestroyed then return end

		targetOrbitDriftWeight = 0
		handRimInLunge = true
		handRimLight.Brightness = 1.6
		if lowerMask and lowerMask.Parent then
			lowerMask:Destroy()
			lowerMask = nil
		end
		eyesProjectToPortal = false
		setEyesVisible(rig, true)
		setEyesIntensity(eyeCache, 1.35)

		playSoundSlot(SOUNDS.LungeScream)
		handheldIntensity = 0
		startCameraLungeBlend(0.65)

		task.wait(0.70)
		if isDestroyed then return end

		mocapTrack:AdjustSpeed(0)
	else
		-- =========================================================================
		-- ПРОЦЕДУРНЫЙ РЕЖИМ (резерв, если OriginalX_Victory_Mocap не найден в сцене)
		-- ФАЗА 1 (0.00–1.80с): Темнота за кольцом + медленное вытягивание и резкий хват ЛЕВОЙ руки
		-- =========================================================================
		portalHumSound = playSoundSlot(SOUNDS.PortalHum, 0, 0)
	if portalHumSound then
		local humFadeIn = TweenService:Create(
			portalHumSound,
			TweenInfo.new(TUNING.PortalHumFadeIn, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ Volume = SOUNDS.PortalHum.Volume }
		)
		table.insert(activeAudioTweens, humFadeIn)
		humFadeIn:Play()
	end
	camFocusMode = "Center"
	targetFOV = TUNING.HandsFOV
	camFOVSpeed = 3.0
	targetOrbitDeg = -TUNING.OrbitArcDeg
	camOrbitSpeed = 0.85
	targetCamPos = camPart.CFrame.Position + camLookDir * 0.45
	camPosSpeed = 0.45
	handheldIntensity = 1.0
	task.wait(TUNING.Phase1VoidLead)
	if isDestroyed then return end

	screenLeftState.Stage = "Emerging"
	screenLeftState.StageStart = elapsed
	screenLeftState.StageDuration = TUNING.HandEmergeDuration
	task.wait(TUNING.HandEmergeDuration)
	if isDestroyed then return end

	screenLeftState.Stage = "Snapping"
	screenLeftState.StageStart = elapsed
	screenLeftState.StageDuration = TUNING.HandSnapDuration
	task.wait(TUNING.HandSnapDuration)
	if isDestroyed then return end

	-- Хват ЛЕВОЙ руки (1.80с): затухающее остаточное движение предплечья + импульс кольца + инерционный кивок камеры
	screenLeftState.Stage = "Locked"
	screenLeftState.ImpactStart = elapsed
	screenLeftState.ImpactDuration = TUNING.GrabImpactDuration
	playSoundSlot(SOUNDS.HandGrabLeft)
	triggerRingImpact(screenLeftSign, TUNING.RingImpulseDuration, 1.0)
	wristFollowSpring.Velocity += 95
	shoulderLagSpring.Velocity += 28
	camFocusMode = "LeftHand"
	camLookSpeed = 14.0
	triggerCameraNod(1.0, -camLookDir * 0.24 - camUpDir * 0.04, -screenLeftSign * TUNING.GrabRollKickDeg)

	-- =========================================================================
	-- ФАЗА 2 (1.80–3.50с): Медленное появление и резкий хват ПРАВОЙ руки с противоположной стороны
	-- =========================================================================
	targetOrbitDeg = TUNING.OrbitArcDeg
	camOrbitSpeed = 0.95
	targetCamPos = camPart.CFrame.Position + camLookDir * 0.95
	camPosSpeed = 0.55
	task.wait(TUNING.Phase2GapDuration)
	if isDestroyed then return end

	screenRightState.Stage = "Emerging"
	screenRightState.StageStart = elapsed
	screenRightState.StageDuration = TUNING.HandEmergeDuration
	task.wait(TUNING.HandEmergeDuration)
	if isDestroyed then return end

	screenRightState.Stage = "Snapping"
	screenRightState.StageStart = elapsed
	screenRightState.StageDuration = TUNING.HandSnapDuration
	task.wait(TUNING.HandSnapDuration)
	if isDestroyed then return end

	-- Хват ПРАВОЙ руки (3.50с): второй импульс кольца + переброс взгляда + обратный инерционный кивок
	screenRightState.Stage = "Locked"
	screenRightState.ImpactStart = elapsed
	screenRightState.ImpactDuration = TUNING.GrabImpactDuration
	playSoundSlot(SOUNDS.HandGrabRight)
	triggerRingImpact(screenRightSign, TUNING.RingImpulseDuration, 1.05)
	wristFollowSpring.Velocity -= 95
	shoulderLagSpring.Velocity += 28
	camFocusMode = "RightHand"
	camLookSpeed = 15.0
	triggerCameraNod(1.08, -camLookDir * 0.26 - camUpDir * 0.05, -screenRightSign * TUNING.GrabRollKickDeg)

	-- =========================================================================
	-- ФАЗА 3 (3.50–5.20с): Разгораются GlowingEyes, глубокое дыхание груди,
	-- запаздывающий HeadTilt с overshoot, редкий нервный микро-импульс головы, FOV 55 -> 47 и "I AM "
	-- =========================================================================
	ringPulseActive = false
	targetBreathWeight = 1.0
	fingerDrumWeight = 1.0
	eyeYawSpring.Target = 14
	eyePitchSpring.Target = 2
	startEyeFade(1.0, 1.10)
	playSoundSlot(SOUNDS.PullUpRiser)

	-- Возврат взгляда на глаза/голову, плавное выравнивание дуги orbit, подкрадывание и сужение FOV до ~47
	camFocusMode = "Head"
	camLookSpeed = 9.5
	targetOrbitDeg = 0
	camOrbitSpeed = 1.35
	targetCamPos = camPart.CFrame.Position + camLookDir * 1.15 - camLookDir * TUNING.PullUpStepBackDist
	camPosSpeed = 4.2
	targetFOV = TUNING.EyesStareFOV
	camFOVSpeed = 1.65
	handheldIntensity = 1.25

	task.wait(TUNING.Phase3EyesDelay)
	if isDestroyed then return end

	-- Запаздывание суставов (follow-through): сначала реагирует UpperTorso/Waist, затем через 0.09с Neck/Head и плечи/запястья
	torsoTiltSpring.Frequency = 7.5
	torsoTiltSpring.Damping = 0.62
	torsoTiltSpring.Target = TUNING.TorsoTiltFollowDeg
	targetCamPos = finalCamCFrame.Position * 0.85 + camPart.CFrame.Position * 0.15
	camPosSpeed = 1.15

	task.delay(0.09, function()
		if isDestroyed or isFrozen then
			return
		end
		headTiltSpring.Frequency = 5.8
		headTiltSpring.Damping = 0.56 -- лёгкий естественный перелёт (overshoot) и мягкий возврат
		headTiltSpring.Target = TUNING.ShadowHeadTiltDegrees
		headPitchSpring.Target = 2.5
	end)
	task.delay(0.16, function()
		if isDestroyed or isFrozen then
			return
		end
		shoulderLagSpring.Target = 3.5
		wristFollowSpring.Target = 6.0
	end)

	task.wait(TUNING.Phase3TextDelay)
	if isDestroyed then return end

	local function playTypeTick()
		local jitter = (math.random() * 2 - 1) * TUNING.TypeTickPitchJitter
		playSoundSlot(SOUNDS.TypeTick, jitter)
	end

	for i, ch in { "I", " ", "A", "M", " " } do
		label.Text ..= ch
		if ch ~= " " then
			playTypeTick()
		end
		if i == 2 then
			targetCamPos = finalCamCFrame.Position
			camPosSpeed = 1.25
			eyeYawSpring.Target = 0
			eyePitchSpring.Target = 0
		elseif i == 4 then
			-- Редкий нервный микро-импульс поворота головы и взгляда во время взгляда из темноты (~4.74с)
			headYawSpring.Velocity += 52
			headTiltSpring.Velocity -= 28
			eyeYawSpring.Velocity -= 95
			earPinSpring.Velocity += 80
		end
		task.wait(TUNING.TypeLetterInterval)
		if isDestroyed then return end
	end

	-- =========================================================================
	-- ФАЗА 4 (5.20–6.98с): Вспышка "GOD" -> оттяжка назад (Anticipation, 0.25с) ->
	-- молниеносный вылет в объектив с раскрытием FOV до ~80 -> MK11 Freeze-Frame (1.5с)
	-- =========================================================================
	label.Text = 'I AM <font size="64" color="#ff1122"><b>GOD</b></font>'
	startEyeFade(1.35, 0.16)
	playSoundSlot(SOUNDS.GodStinger)

	-- Выравнивание корпуса и головы с follow-through и пружинным overshoot
	torsoTiltSpring.Frequency = 14.0
	torsoTiltSpring.Damping = 0.64
	torsoTiltSpring.Target = 0
	task.delay(0.05, function()
		if isDestroyed or isFrozen then
			return
		end
		headTiltSpring.Frequency = 16.0
		headTiltSpring.Damping = 0.60
		headTiltSpring.Target = 0
		headPitchSpring.Frequency = 15.0
		headPitchSpring.Target = -4
		jawSpring.Target = 0.45
	end)

	targetCamPos = finalCamCFrame.Position
	camPosSpeed = 4.0
	targetFOV = TUNING.GodStareFOV
	camFOVSpeed = 8.0
	triggerCameraNod(1.35, -camLookDir * 0.22 - camUpDir * 0.05, -1.8)

	task.wait(TUNING.GodStareDuration)
	if isDestroyed then return end

	-- Фаза 4b (6.45–6.70с): Оттяжка назад (Anticipation, 0.25с) — сущность сжимается перед прыжком
	targetBreathWeight = 0
	fingerDrumWeight = 0
	targetOrbitDriftWeight = 0
	targetFOV = TUNING.AnticipationFOV
	camFOVSpeed = 10.0
	earPinSpring.Target = 24
	eyeYawSpring.Target = 0
	eyePitchSpring.Target = 4

	lowerPitchSpring.Frequency = 15.0
	lowerPitchSpring.Target = -10
	torsoPitchSpring.Frequency = 14.0
	torsoPitchSpring.Target = TUNING.HiddenTorsoLeanBack - 12
	headPitchSpring.Target = 8
	jawSpring.Target = 0.18
	shoulderLagSpring.Target = -6.0
	wristFollowSpring.Target = -10.0

	leftHandState.Stage = "Anticipation"
	leftHandState.StageStart = elapsed
	leftHandState.StageDuration = TUNING.AnticipationDuration
	rightHandState.Stage = "Anticipation"
	rightHandState.StageStart = elapsed
	rightHandState.StageDuration = TUNING.AnticipationDuration

	local anticipationRootCF = CFrame.new(
		hiddenRootCFrame.Position
			- ringForward * TUNING.AnticipationPullBack
			- Vector3.yAxis * TUNING.AnticipationDipY
	) * hiddenRootCFrame.Rotation
	activeRootTween = TweenService:Create(
		rootPart,
		TweenInfo.new(TUNING.AnticipationDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ CFrame = anticipationRootCF }
	)
	activeRootTween:Play()
	task.wait(TUNING.AnticipationDuration)
	if isDestroyed then return end

	-- Фаза 4c (6.70–6.98с): Молниеносный вылет RootPart из кольца прямо в камеру + раскрытие FOV до ~80
	if activeRootTween then
		activeRootTween:Cancel()
		activeRootTween = nil
	end

	handRimInLunge = true
	handRimLight.Brightness = 1.6 -- мягкая подсветка, чтобы 3D-кольцо сзади оставалось ярко-красным
	if lowerMask and lowerMask.Parent then
		lowerMask:Destroy()
		lowerMask = nil
	end

	eyesProjectToPortal = false
	setEyesVisible(rig, true)
	setEyesIntensity(eyeCache, 1.35)

	-- Последовательный follow-through на броске: Waist/UpperTorso -> Neck/Head -> Shoulders/Wrists
	earPinSpring.Frequency = 22.0
	earPinSpring.Target = 34
	eyePitchSpring.Target = -2
	lowerPitchSpring.Frequency = 22.0
	lowerPitchSpring.Damping = 0.66
	lowerPitchSpring.Target = 10
	torsoPitchSpring.Frequency = 22.0
	torsoPitchSpring.Damping = 0.64
	torsoPitchSpring.Target = 18
	legBackSpring.Frequency = 20.0
	legBackSpring.Target = -10
	kneeBackSpring.Frequency = 20.0
	kneeBackSpring.Target = 14

	task.delay(0.035, function()
		if isDestroyed or isFrozen then
			return
		end
		headPitchSpring.Frequency = 24.0
		headPitchSpring.Damping = 0.62
		headPitchSpring.Target = -6
		headTiltSpring.Target = 0
		jawSpring.Frequency = 24.0
		jawSpring.Damping = 0.58
		jawSpring.Target = 1.0
	end)

	task.delay(0.055, function()
		if isDestroyed or isFrozen then
			return
		end
		shoulderLagSpring.Frequency = 20.0
		shoulderLagSpring.Target = 8.0
		wristFollowSpring.Frequency = 18.0
		wristFollowSpring.Damping = 0.55
		wristFollowSpring.Target = 14.0
	end)

	leftHandState.StartPos = leftHandState.CurrentPos
	leftHandState.StartPole = leftHandState.CurrentPole
	leftHandState.Stage = "Lunge"
	leftHandState.StageStart = elapsed
	leftHandState.StageDuration = TUNING.LungeDuration - 0.03

	rightHandState.StartPos = rightHandState.CurrentPos
	rightHandState.StartPole = rightHandState.CurrentPole
	rightHandState.Stage = "Lunge"
	rightHandState.StageStart = elapsed
	rightHandState.StageDuration = TUNING.LungeDuration - 0.03

	playSoundSlot(SOUNDS.LungeScream)
	activeRootTween = TweenService:Create(
		rootPart,
		TweenInfo.new(TUNING.LungeDuration - 0.01, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ CFrame = getLungeRootCFrame() }
	)
	activeRootTween:Play()

		handheldIntensity = 0
		startCameraLungeBlend(TUNING.LungeDuration - 0.02)
		task.wait(TUNING.LungeDuration)
		if isDestroyed then return end
	end

	-- MK11 Freeze-Frame (1.5с): фиксируем финальные кости и камеру (FOV ~80, Dutch -6°), глушим PortalHum и бьём FreezeImpact
	if activeRootTween then
		activeRootTween:Cancel()
		activeRootTween = nil
	end
	for boneName, bone in bones do
		frozenTransforms[boneName] = bone.Transform
	end

	if portalHumSound and portalHumSound.Parent then
		local humToStop = portalHumSound
		portalHumSound = nil
		local humFadeOut = TweenService:Create(
			humToStop,
			TweenInfo.new(TUNING.PortalHumFadeOut, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Volume = 0 }
		)
		table.insert(activeAudioTweens, humFadeOut)
		humFadeOut.Completed:Connect(function()
			if humToStop.Parent then
				humToStop:Stop()
			end
		end)
		humFadeOut:Play()
	end

	handheldIntensity = 0
	recoilOffset = Vector3.zero
	kickRollDeg = 0
	camNodPitchSpring.Value = 0
	camNodPitchSpring.Velocity = 0
	ring.CFrame = baseRingCFrame
	frozenCamCFrame = lungeCamCFrame
	frozenFOV = TUNING.LungeFOV
	camera.CFrame = frozenCamCFrame
	camera.FieldOfView = frozenFOV
	isFrozen = true

	playSoundSlot(SOUNDS.FreezeImpact)
	utils.EnterMK11FreezeFrame(nil, {}, function()
		-- Панель статистики показывается поверх стоп-кадра; OriginalXVictoryUI очищается в scene.Destroying
	end)
end

return OriginalXScene
