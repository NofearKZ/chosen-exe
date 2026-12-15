local vs = game.ReplicatedStorage.VictoryScenes.OriginalX
local old = vs:FindFirstChild("OriginalX_Victory_Mocap")
if old then old:Destroy() end
local ks = Instance.new("KeyframeSequence")
ks.Name = "OriginalX_Victory_Mocap"
ks.Priority = Enum.AnimationPriority.Action4
ks.Loop = false

do local kf = Instance.new("Keyframe"); kf.Time = 0.0000
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.13752,0.99050,0.00004,-0.99050,0.13752)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00209,-0.00022,-0.00210,0.99449,-0.10484,0.00000,0.10484,0.99449)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99995,-0.00925,0.00219,0.00889,0.82899,-0.55920,0.00336,0.55919,0.82903)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99993,0.01132,-0.00313,-0.01050,0.74307,-0.66914,-0.00525,0.66912,0.74313)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99893,0.04630,-0.00000,-0.04630,0.99893)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,0.00709,-0.00062,-0.00712,0.99617,-0.08715,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,0.00179,-0.00005,-0.00179,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,0.00709,-0.00062,-0.00712,0.99617,-0.08715,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,0.00179,-0.00005,-0.00179,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.10134,0.65407,-0.74956,-0.65411,-0.52395,-0.54554,-0.74966,0.54560,0.37468)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91456,-0.40553,-0.03447,0.40684,0.89792,0.16123,-0.03454,-0.16093,0.98646)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.73387,-0.01381,-0.67917,-0.08811,0.98939,-0.11534,0.67353,0.14447,0.72493)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99908,0.04099,-0.01232,-0.04028,0.99777,0.05315,0.01447,-0.05260,0.99851)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99846,0.05544,0.00041,-0.05538,0.99692,0.05557,0.00267,-0.05550,0.99845)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99792,0.06283,0.01411,-0.06313,0.99777,0.02147,-0.01273,-0.02231,0.99967)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99956,0.01647,-0.02447,-0.01438,0.99642,0.08333,0.02575,-0.08294,0.99622)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99598,0.02566,-0.08581,-0.01478,0.99204,0.12504,0.08834,-0.12327,0.98843)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99043,-0.00634,-0.13786,0.02246,0.99303,0.11566,0.13617,-0.11765,0.98368)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99914,0.03669,-0.01936,-0.03533,0.99717,0.06641,0.02175,-0.06567,0.99760)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99714,0.03795,-0.06529,-0.02890,0.99052,0.13428,0.06976,-0.13201,0.98879)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99126,-0.00075,-0.13192,0.01710,0.99227,0.12290,0.13081,-0.12408,0.98361)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99798,0.06356,-0.00109,-0.06344,0.99690,0.04645,0.00404,-0.04629,0.99892)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99818,0.04072,-0.04447,-0.03406,0.98934,0.14155,0.04976,-0.13978,0.98893)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99399,0.00951,-0.10902,0.00631,0.98958,0.14387,0.10925,-0.14370,0.98357)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99604,0.08365,0.03016,-0.08381,0.99647,0.00407,-0.02971,-0.00658,0.99954)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99818,0.05913,-0.01215,-0.05683,0.98836,0.14111,0.02035,-0.14016,0.98992)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99749,0.03590,-0.06108,-0.02524,0.98561,0.16712,0.06620,-0.16516,0.98404)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.09940,-0.64803,0.75512,0.64815,-0.53358,-0.54329,0.75495,0.54344,0.36701)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91244,0.40635,0.03469,-0.40565,0.90012,0.16240,0.03471,-0.16253,0.98609)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.75520,0.03687,0.65448,0.03407,0.99484,-0.09535,-0.65466,0.09431,0.75003)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99903,-0.04272,0.01071,0.04211,0.99775,0.05209,-0.01291,-0.05159,0.99858)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99848,-0.05517,0.00048,0.05506,0.99692,0.05586,-0.00356,-0.05575,0.99844)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99795,-0.06262,-0.01345,0.06291,0.99777,0.02251,0.01201,-0.02331,0.99966)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99645,-0.08014,0.02575,0.07943,0.99646,0.02745,-0.02786,-0.02531,0.99929)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99619,-0.02839,0.08241,0.01777,0.99177,0.12682,-0.08533,-0.12487,0.98850)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98982,0.01012,0.14194,-0.02594,0.99358,0.11008,-0.13992,-0.11264,0.98373)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99835,-0.05527,0.01537,0.05438,0.99710,0.05329,-0.01827,-0.05237,0.99846)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99681,-0.03147,0.07333,0.02160,0.99106,0.13163,-0.07682,-0.12963,0.98858)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99212,-0.00165,0.12529,-0.01474,0.99143,0.12979,-0.12443,-0.13062,0.98359)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99930,-0.03569,0.01114,0.03483,0.99698,0.06945,-0.01359,-0.06901,0.99752)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99754,-0.03513,0.06071,0.02653,0.99021,0.13702,-0.06492,-0.13507,0.98871)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99409,-0.00740,0.10827,-0.00836,0.98948,0.14445,-0.10820,-0.14450,0.98357)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99934,-0.03616,-0.00434,0.03639,0.99603,0.08125,0.00139,-0.08136,0.99668)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99824,-0.05791,0.01250,0.05556,0.98837,0.14158,-0.02056,-0.14064,0.98985)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99739,-0.03255,0.06448,0.02141,0.98582,0.16645,-0.06899,-0.16464,0.98394)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10235,0.02118,0.10452,0.97389,-0.20153,-0.00000,0.20264,0.97925)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.91572,0.40181,-0.00001,-0.40180,0.91573)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10213,-0.02229,-0.10454,0.97166,-0.21201,0.00000,0.21318,0.97701)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.91134,0.41166,-0.00000,-0.41166,0.91134)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99907,0.04190,-0.00973,-0.04190,0.99912,0.00022,0.00973,0.00019,0.99995)
poses["HumanoidRootPart"].Parent = kf
poses["LowerTorso"].Parent = poses["HumanoidRootPart"]
poses["UpperTorso"].Parent = poses["LowerTorso"]
poses["Head"].Parent = poses["UpperTorso"]
poses["Jaw"].Parent = poses["Head"]
poses["LeftEye"].Parent = poses["Head"]
poses["LeftPupil"].Parent = poses["LeftEye"]
poses["RightEye"].Parent = poses["Head"]
poses["RightPupil"].Parent = poses["RightEye"]
poses["LeftEar"].Parent = poses["Head"]
poses["RightEar"].Parent = poses["Head"]
poses["TopQuill"].Parent = poses["Head"]
poses["MidQuill"].Parent = poses["Head"]
poses["LowQuill"].Parent = poses["Head"]
poses["LeftUpperArm"].Parent = poses["UpperTorso"]
poses["LeftLowerArm"].Parent = poses["LeftUpperArm"]
poses["LeftHand"].Parent = poses["LeftLowerArm"]
poses["LeftThumb1"].Parent = poses["LeftHand"]
poses["LeftThumb2"].Parent = poses["LeftThumb1"]
poses["LeftThumb3"].Parent = poses["LeftThumb2"]
poses["LeftIndex1"].Parent = poses["LeftHand"]
poses["LeftIndex2"].Parent = poses["LeftIndex1"]
poses["LeftIndex3"].Parent = poses["LeftIndex2"]
poses["LeftMiddle1"].Parent = poses["LeftHand"]
poses["LeftMiddle2"].Parent = poses["LeftMiddle1"]
poses["LeftMiddle3"].Parent = poses["LeftMiddle2"]
poses["LeftRing1"].Parent = poses["LeftHand"]
poses["LeftRing2"].Parent = poses["LeftRing1"]
poses["LeftRing3"].Parent = poses["LeftRing2"]
poses["LeftPinky1"].Parent = poses["LeftHand"]
poses["LeftPinky2"].Parent = poses["LeftPinky1"]
poses["LeftPinky3"].Parent = poses["LeftPinky2"]
poses["RightUpperArm"].Parent = poses["UpperTorso"]
poses["RightLowerArm"].Parent = poses["RightUpperArm"]
poses["RightHand"].Parent = poses["RightLowerArm"]
poses["RightThumb1"].Parent = poses["RightHand"]
poses["RightThumb2"].Parent = poses["RightThumb1"]
poses["RightThumb3"].Parent = poses["RightThumb2"]
poses["RightIndex1"].Parent = poses["RightHand"]
poses["RightIndex2"].Parent = poses["RightIndex1"]
poses["RightIndex3"].Parent = poses["RightIndex2"]
poses["RightMiddle1"].Parent = poses["RightHand"]
poses["RightMiddle2"].Parent = poses["RightMiddle1"]
poses["RightMiddle3"].Parent = poses["RightMiddle2"]
poses["RightRing1"].Parent = poses["RightHand"]
poses["RightRing2"].Parent = poses["RightRing1"]
poses["RightRing3"].Parent = poses["RightRing2"]
poses["RightPinky1"].Parent = poses["RightHand"]
poses["RightPinky2"].Parent = poses["RightPinky1"]
poses["RightPinky3"].Parent = poses["RightPinky2"]
poses["LeftUpperLeg"].Parent = poses["LowerTorso"]
poses["LeftLowerLeg"].Parent = poses["LeftUpperLeg"]
poses["LeftFoot"].Parent = poses["LeftLowerLeg"]
poses["RightUpperLeg"].Parent = poses["LowerTorso"]
poses["RightLowerLeg"].Parent = poses["RightUpperLeg"]
poses["RightFoot"].Parent = poses["RightLowerLeg"]
poses["Tail"].Parent = poses["LowerTorso"]
kf.Parent = ks; end

do local kf = Instance.new("Keyframe"); kf.Time = 0.3000
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.12428,0.99225,0.00004,-0.99225,0.12428)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00167,-0.00023,0.00164,0.99470,-0.10283,0.00040,0.10283,0.99470)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00060,-0.00335,-0.00137,0.82904,-0.55919,0.00311,0.55919,0.82903)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99995,0.00978,0.00190,-0.00600,0.74310,-0.66915,-0.00795,0.66911,0.74312)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99928,0.03803,-0.00000,-0.03803,0.99928)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00517,0.00046,0.00519,0.99618,-0.08715,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00131,0.00004,0.00131,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00517,0.00046,0.00519,0.99618,-0.08715,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00131,0.00004,0.00131,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.06727,0.68866,-0.72190,-0.68870,-0.55564,-0.46581,-0.72200,0.46586,0.51158)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92179,-0.38947,-0.02778,0.39073,0.90911,0.13607,-0.02783,-0.13582,0.99045)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.63333,-0.35868,0.68576,0.11086,-0.83488,-0.53916,0.76588,0.41747,-0.48903)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99928,0.03621,-0.01100,-0.03565,0.99826,0.04697,0.01268,-0.04654,0.99884)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99880,0.04903,0.00020,-0.04898,0.99759,0.04914,0.00221,-0.04909,0.99879)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99838,0.05558,0.01241,-0.05581,0.99826,0.01903,-0.01133,-0.01969,0.99974)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99975,0.00289,-0.02224,-0.00101,0.99648,0.08382,0.02241,-0.08377,0.99623)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99686,0.02215,-0.07607,-0.01364,0.99378,0.11055,0.07804,-0.10917,0.99096)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99252,-0.00644,-0.12195,0.01905,0.99455,0.10248,0.12062,-0.10404,0.98723)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99942,0.02850,-0.01839,-0.02731,0.99773,0.06153,0.02010,-0.06099,0.99794)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99777,0.03311,-0.05800,-0.02604,0.99259,0.11871,0.06150,-0.11693,0.99123)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99316,-0.00150,-0.11672,0.01430,0.99396,0.10885,0.11585,-0.10978,0.98718)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99815,0.06071,0.00081,-0.06070,0.99746,0.03723,0.00145,-0.03721,0.99931)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99858,0.03569,-0.03963,-0.03048,0.99167,0.12517,0.04376,-0.12378,0.99134)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99530,0.00760,-0.09652,0.00477,0.99185,0.12735,0.09670,-0.12721,0.98715)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99615,0.08205,0.03092,-0.08178,0.99660,-0.00988,-0.03162,0.00731,0.99947)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99857,0.05221,-0.01117,-0.05041,0.99090,0.12482,0.01759,-0.12408,0.99212)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99803,0.03123,-0.05433,-0.02289,0.98875,0.14784,0.05834,-0.14630,0.98752)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.08854,-0.65439,0.75097,0.65452,-0.53005,-0.53911,0.75080,0.53926,0.38141)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91352,0.40403,0.03335,-0.40333,0.90209,0.15721,0.03338,-0.15733,0.98698)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.74861,0.03769,0.66196,0.03000,0.99541,-0.09060,-0.66239,0.08767,0.74403)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99903,-0.04272,0.01071,0.04211,0.99775,0.05209,-0.01291,-0.05159,0.99858)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99848,-0.05517,0.00048,0.05506,0.99692,0.05586,-0.00356,-0.05575,0.99844)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99795,-0.06262,-0.01345,0.06291,0.99777,0.02251,0.01201,-0.02331,0.99966)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99645,-0.08014,0.02575,0.07943,0.99646,0.02745,-0.02786,-0.02531,0.99929)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99619,-0.02839,0.08241,0.01777,0.99177,0.12682,-0.08533,-0.12487,0.98850)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98982,0.01012,0.14194,-0.02594,0.99358,0.11008,-0.13992,-0.11264,0.98373)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99835,-0.05527,0.01537,0.05438,0.99710,0.05329,-0.01827,-0.05237,0.99846)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99681,-0.03147,0.07333,0.02160,0.99106,0.13163,-0.07682,-0.12963,0.98858)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99212,-0.00165,0.12529,-0.01474,0.99143,0.12979,-0.12443,-0.13062,0.98359)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99930,-0.03569,0.01114,0.03483,0.99698,0.06945,-0.01359,-0.06901,0.99752)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99754,-0.03513,0.06071,0.02653,0.99021,0.13702,-0.06492,-0.13507,0.98871)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99409,-0.00740,0.10827,-0.00836,0.98948,0.14445,-0.10820,-0.14450,0.98357)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99934,-0.03616,-0.00434,0.03639,0.99603,0.08125,0.00139,-0.08136,0.99668)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99824,-0.05791,0.01250,0.05556,0.98837,0.14158,-0.02056,-0.14064,0.98985)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99739,-0.03255,0.06448,0.02141,0.98582,0.16645,-0.06899,-0.16464,0.98394)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10314,0.01691,0.10452,0.98143,-0.16084,-0.00000,0.16173,0.98683)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.93165,0.36337,-0.00001,-0.36336,0.93165)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10112,-0.02652,-0.10454,0.96200,-0.25224,0.00000,0.25364,0.96730)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.89343,0.44921,-0.00000,-0.44921,0.89343)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99893,0.04505,-0.01046,-0.04505,0.99898,0.00026,0.01046,0.00022,0.99995)
poses["HumanoidRootPart"].Parent = kf
poses["LowerTorso"].Parent = poses["HumanoidRootPart"]
poses["UpperTorso"].Parent = poses["LowerTorso"]
poses["Head"].Parent = poses["UpperTorso"]
poses["Jaw"].Parent = poses["Head"]
poses["LeftEye"].Parent = poses["Head"]
poses["LeftPupil"].Parent = poses["LeftEye"]
poses["RightEye"].Parent = poses["Head"]
poses["RightPupil"].Parent = poses["RightEye"]
poses["LeftEar"].Parent = poses["Head"]
poses["RightEar"].Parent = poses["Head"]
poses["TopQuill"].Parent = poses["Head"]
poses["MidQuill"].Parent = poses["Head"]
poses["LowQuill"].Parent = poses["Head"]
poses["LeftUpperArm"].Parent = poses["UpperTorso"]
poses["LeftLowerArm"].Parent = poses["LeftUpperArm"]
poses["LeftHand"].Parent = poses["LeftLowerArm"]
poses["LeftThumb1"].Parent = poses["LeftHand"]
poses["LeftThumb2"].Parent = poses["LeftThumb1"]
poses["LeftThumb3"].Parent = poses["LeftThumb2"]
poses["LeftIndex1"].Parent = poses["LeftHand"]
poses["LeftIndex2"].Parent = poses["LeftIndex1"]
poses["LeftIndex3"].Parent = poses["LeftIndex2"]
poses["LeftMiddle1"].Parent = poses["LeftHand"]
poses["LeftMiddle2"].Parent = poses["LeftMiddle1"]
poses["LeftMiddle3"].Parent = poses["LeftMiddle2"]
poses["LeftRing1"].Parent = poses["LeftHand"]
poses["LeftRing2"].Parent = poses["LeftRing1"]
poses["LeftRing3"].Parent = poses["LeftRing2"]
poses["LeftPinky1"].Parent = poses["LeftHand"]
poses["LeftPinky2"].Parent = poses["LeftPinky1"]
poses["LeftPinky3"].Parent = poses["LeftPinky2"]
poses["RightUpperArm"].Parent = poses["UpperTorso"]
poses["RightLowerArm"].Parent = poses["RightUpperArm"]
poses["RightHand"].Parent = poses["RightLowerArm"]
poses["RightThumb1"].Parent = poses["RightHand"]
poses["RightThumb2"].Parent = poses["RightThumb1"]
poses["RightThumb3"].Parent = poses["RightThumb2"]
poses["RightIndex1"].Parent = poses["RightHand"]
poses["RightIndex2"].Parent = poses["RightIndex1"]
poses["RightIndex3"].Parent = poses["RightIndex2"]
poses["RightMiddle1"].Parent = poses["RightHand"]
poses["RightMiddle2"].Parent = poses["RightMiddle1"]
poses["RightMiddle3"].Parent = poses["RightMiddle2"]
poses["RightRing1"].Parent = poses["RightHand"]
poses["RightRing2"].Parent = poses["RightRing1"]
poses["RightRing3"].Parent = poses["RightRing2"]
poses["RightPinky1"].Parent = poses["RightHand"]
poses["RightPinky2"].Parent = poses["RightPinky1"]
poses["RightPinky3"].Parent = poses["RightPinky2"]
poses["LeftUpperLeg"].Parent = poses["LowerTorso"]
poses["LeftLowerLeg"].Parent = poses["LeftUpperLeg"]
poses["LeftFoot"].Parent = poses["LeftLowerLeg"]
poses["RightUpperLeg"].Parent = poses["LowerTorso"]
poses["RightLowerLeg"].Parent = poses["RightUpperLeg"]
poses["RightFoot"].Parent = poses["RightLowerLeg"]
poses["Tail"].Parent = poses["LowerTorso"]
kf.Parent = ks; end

do local kf = Instance.new("Keyframe"); kf.Time = 0.6333
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.11841,0.99296,0.00004,-0.99296,0.11841)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99991,-0.00530,-0.01260,0.00394,0.99445,-0.10516,0.01309,0.10510,0.99438)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99959,-0.00985,-0.02677,-0.00680,0.82912,-0.55902,0.02770,0.55898,0.82872)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99993,-0.00169,0.01166,0.00906,0.74316,-0.66905,-0.00753,0.66911,0.74312)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99939,0.03490,-0.00000,-0.03490,0.99939)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99994,-0.01120,0.00098,0.01124,0.99613,-0.08715,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.71999,-0.00283,0.00009,0.00283,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99994,-0.01120,0.00098,0.01124,0.99613,-0.08715,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.71999,-0.00283,0.00009,0.00283,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.29182,0.57215,-0.76643,-0.57218,-0.74660,-0.33945,-0.76654,0.33949,0.54515)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94041,-0.34299,-0.01880,0.34410,0.93157,0.10581,-0.01884,-0.10561,0.99435)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.38879,0.21943,0.89486,0.63060,-0.77143,-0.08483,0.67167,0.59725,-0.43834)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,0.00733,-0.00238,-0.00731,0.99993,0.00953,0.00245,-0.00952,0.99995)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99995,0.00999,-0.00015,-0.00998,0.99990,0.01001,0.00025,-0.01001,0.99995)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99993,0.01134,0.00244,-0.01135,0.99993,0.00393,-0.00240,-0.00396,0.99999)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99674,-0.07992,-0.01079,0.08055,0.99296,0.08688,0.00377,-0.08746,0.99616)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99987,0.00383,-0.01569,-0.00348,0.99974,0.02246,0.01577,-0.02240,0.99962)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99969,-0.00234,-0.02482,0.00287,0.99977,0.02108,0.02477,-0.02114,0.99947)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99970,-0.02117,-0.01222,0.02155,0.99926,0.03186,0.01154,-0.03211,0.99942)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99991,0.00619,-0.01213,-0.00589,0.99969,0.02409,0.01227,-0.02402,0.99964)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99972,-0.00135,-0.02379,0.00188,0.99975,0.02233,0.02375,-0.02237,0.99947)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99895,0.04364,0.01372,-0.04339,0.99889,-0.01850,-0.01451,0.01788,0.99973)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99994,0.00686,-0.00843,-0.00665,0.99965,0.02545,0.00860,-0.02539,0.99964)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99980,0.00055,-0.01975,-0.00003,0.99966,0.02602,0.01975,-0.02602,0.99947)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99668,0.07200,0.03804,-0.06816,0.99322,-0.09419,-0.04456,0.09129,0.99483)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99994,0.01051,-0.00280,-0.01044,0.99962,0.02543,0.00307,-0.02540,0.99967)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99992,0.00571,-0.01143,-0.00536,0.99953,0.03010,0.01160,-0.03003,0.99948)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.04666,-0.66344,0.74679,0.66356,-0.53818,-0.51964,0.74662,0.51979,0.41515)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91530,0.40016,0.03084,-0.39947,0.90552,0.14705,0.03087,-0.14717,0.98863)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.75089,0.07689,0.65596,0.01274,0.99131,-0.13078,-0.66035,0.10655,0.74337)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99903,-0.04272,0.01071,0.04211,0.99775,0.05209,-0.01291,-0.05159,0.99858)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99848,-0.05517,0.00048,0.05506,0.99692,0.05586,-0.00356,-0.05575,0.99844)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99795,-0.06262,-0.01345,0.06291,0.99777,0.02251,0.01201,-0.02331,0.99966)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99645,-0.08014,0.02575,0.07943,0.99646,0.02745,-0.02786,-0.02531,0.99929)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99619,-0.02839,0.08241,0.01777,0.99177,0.12682,-0.08533,-0.12487,0.98850)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98982,0.01012,0.14194,-0.02594,0.99358,0.11008,-0.13992,-0.11264,0.98373)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99835,-0.05527,0.01537,0.05438,0.99710,0.05329,-0.01827,-0.05237,0.99846)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99681,-0.03147,0.07333,0.02160,0.99106,0.13163,-0.07682,-0.12963,0.98858)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99212,-0.00165,0.12529,-0.01474,0.99143,0.12979,-0.12443,-0.13062,0.98359)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99930,-0.03569,0.01114,0.03483,0.99698,0.06945,-0.01359,-0.06901,0.99752)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99754,-0.03513,0.06071,0.02653,0.99021,0.13702,-0.06492,-0.13507,0.98871)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99409,-0.00740,0.10827,-0.00836,0.98948,0.14445,-0.10820,-0.14450,0.98357)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99934,-0.03616,-0.00434,0.03639,0.99603,0.08125,0.00139,-0.08136,0.99668)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99824,-0.05791,0.01250,0.05556,0.98837,0.14158,-0.02056,-0.14064,0.98985)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99739,-0.03255,0.06448,0.02141,0.98582,0.16645,-0.06899,-0.16464,0.98394)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10333,0.01573,0.10452,0.98320,-0.14962,-0.00000,0.15044,0.98862)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.93574,0.35270,-0.00001,-0.35269,0.93574)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10081,-0.02767,-0.10454,0.95905,-0.26322,0.00000,0.26468,0.96434)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.88823,0.45939,-0.00000,-0.45939,0.88823)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,0.00379,-0.00088,-0.00379,0.99999,0.00000,0.00088,0.00000,1.00000)
poses["HumanoidRootPart"].Parent = kf
poses["LowerTorso"].Parent = poses["HumanoidRootPart"]
poses["UpperTorso"].Parent = poses["LowerTorso"]
poses["Head"].Parent = poses["UpperTorso"]
poses["Jaw"].Parent = poses["Head"]
poses["LeftEye"].Parent = poses["Head"]
poses["LeftPupil"].Parent = poses["LeftEye"]
poses["RightEye"].Parent = poses["Head"]
poses["RightPupil"].Parent = poses["RightEye"]
poses["LeftEar"].Parent = poses["Head"]
poses["RightEar"].Parent = poses["Head"]
poses["TopQuill"].Parent = poses["Head"]
poses["MidQuill"].Parent = poses["Head"]
poses["LowQuill"].Parent = poses["Head"]
poses["LeftUpperArm"].Parent = poses["UpperTorso"]
poses["LeftLowerArm"].Parent = poses["LeftUpperArm"]
poses["LeftHand"].Parent = poses["LeftLowerArm"]
poses["LeftThumb1"].Parent = poses["LeftHand"]
poses["LeftThumb2"].Parent = poses["LeftThumb1"]
poses["LeftThumb3"].Parent = poses["LeftThumb2"]
poses["LeftIndex1"].Parent = poses["LeftHand"]
poses["LeftIndex2"].Parent = poses["LeftIndex1"]
poses["LeftIndex3"].Parent = poses["LeftIndex2"]
poses["LeftMiddle1"].Parent = poses["LeftHand"]
poses["LeftMiddle2"].Parent = poses["LeftMiddle1"]
poses["LeftMiddle3"].Parent = poses["LeftMiddle2"]
poses["LeftRing1"].Parent = poses["LeftHand"]
poses["LeftRing2"].Parent = poses["LeftRing1"]
poses["LeftRing3"].Parent = poses["LeftRing2"]
poses["LeftPinky1"].Parent = poses["LeftHand"]
poses["LeftPinky2"].Parent = poses["LeftPinky1"]
poses["LeftPinky3"].Parent = poses["LeftPinky2"]
poses["RightUpperArm"].Parent = poses["UpperTorso"]
poses["RightLowerArm"].Parent = poses["RightUpperArm"]
poses["RightHand"].Parent = poses["RightLowerArm"]
poses["RightThumb1"].Parent = poses["RightHand"]
poses["RightThumb2"].Parent = poses["RightThumb1"]
poses["RightThumb3"].Parent = poses["RightThumb2"]
poses["RightIndex1"].Parent = poses["RightHand"]
poses["RightIndex2"].Parent = poses["RightIndex1"]
poses["RightIndex3"].Parent = poses["RightIndex2"]
poses["RightMiddle1"].Parent = poses["RightHand"]
poses["RightMiddle2"].Parent = poses["RightMiddle1"]
poses["RightMiddle3"].Parent = poses["RightMiddle2"]
poses["RightRing1"].Parent = poses["RightHand"]
poses["RightRing2"].Parent = poses["RightRing1"]
poses["RightRing3"].Parent = poses["RightRing2"]
poses["RightPinky1"].Parent = poses["RightHand"]
poses["RightPinky2"].Parent = poses["RightPinky1"]
poses["RightPinky3"].Parent = poses["RightPinky2"]
poses["LeftUpperLeg"].Parent = poses["LowerTorso"]
poses["LeftLowerLeg"].Parent = poses["LeftUpperLeg"]
poses["LeftFoot"].Parent = poses["LeftLowerLeg"]
poses["RightUpperLeg"].Parent = poses["LowerTorso"]
poses["RightLowerLeg"].Parent = poses["RightUpperLeg"]
poses["RightFoot"].Parent = poses["RightLowerLeg"]
poses["Tail"].Parent = poses["LowerTorso"]
kf.Parent = ks; end

do local kf = Instance.new("Keyframe"); kf.Time = 0.9667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.12515,0.99214,0.00004,-0.99214,0.12515)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99937,-0.00776,-0.03452,0.00422,0.99485,-0.10124,0.03513,0.10103,0.99426)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99783,-0.03360,-0.05668,-0.00383,0.82917,-0.55898,0.06578,0.55798,0.82724)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99994,-0.00619,0.00878,0.01048,0.74312,-0.66908,-0.00238,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99930,0.03729,-0.00000,-0.03729,0.99930)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99995,-0.01033,0.00091,0.01037,0.99614,-0.08715,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00261,0.00008,0.00261,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99995,-0.01033,0.00091,0.01037,0.99614,-0.08715,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00261,0.00008,0.00261,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.09938,0.34837,-0.93200,-0.34839,-0.88961,-0.29533,-0.93213,0.29537,0.20974)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94988,-0.31602,-0.01841,0.31705,0.94023,0.11296,-0.01845,-0.11275,0.99357)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.74726,-0.17740,0.64043,0.48845,-0.50673,-0.71041,0.45054,0.84363,-0.29203)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99947,-0.03059,0.01077,0.03100,0.99872,-0.03992,-0.00953,0.04023,0.99914)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99912,-0.04198,0.00174,0.04202,0.99823,-0.04208,0.00003,0.04211,0.99911)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99881,-0.04782,-0.00978,0.04765,0.99872,-0.01683,0.01057,0.01635,0.99981)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98180,-0.18990,-0.00107,0.18921,0.97774,0.09071,-0.01618,-0.08926,0.99588)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99769,-0.01222,0.06681,0.01847,0.99543,-0.09372,-0.06536,0.09473,0.99335)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99450,0.01557,0.10357,-0.00630,0.99600,-0.08916,-0.10454,0.08802,0.99062)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99622,-0.08679,-0.00335,0.08676,0.99620,-0.00777,0.00401,0.00745,0.99996)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99836,-0.02277,0.05253,0.02796,0.99455,-0.10040,-0.04996,0.10170,0.99356)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99498,0.01148,0.09945,-0.00208,0.99556,-0.09412,-0.10009,0.09345,0.99058)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99917,0.02177,0.03436,-0.01854,0.99563,-0.09157,-0.03620,0.09085,0.99521)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99895,-0.02646,0.03728,0.03029,0.99388,-0.10625,-0.03424,0.10726,0.99364)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99655,0.00333,0.08295,0.00576,0.99401,-0.10915,-0.08282,0.10925,0.99056)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99682,0.05841,0.05418,-0.04620,0.97783,-0.20425,-0.06491,0.20110,0.97742)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99895,-0.04334,0.01469,0.04467,0.99331,-0.10646,-0.00998,0.10701,0.99421)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99856,-0.02015,0.04980,0.02628,0.99173,-0.12561,-0.04686,0.12674,0.99083)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.01504,-0.67208,0.74035,0.67219,-0.55490,-0.49012,0.74018,0.49028,0.46015)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91770,0.39484,0.02765,-0.39416,0.90988,0.13395,0.02768,-0.13405,0.99058)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.78496,0.09117,0.61283,0.05031,0.97645,-0.20970,-0.61756,0.19543,0.76187)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99903,-0.04272,0.01071,0.04211,0.99775,0.05209,-0.01291,-0.05159,0.99858)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99848,-0.05517,0.00048,0.05506,0.99692,0.05586,-0.00356,-0.05575,0.99844)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99795,-0.06262,-0.01345,0.06291,0.99777,0.02251,0.01201,-0.02331,0.99966)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99645,-0.08014,0.02575,0.07943,0.99646,0.02745,-0.02786,-0.02531,0.99929)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99620,-0.02839,0.08241,0.01777,0.99177,0.12682,-0.08533,-0.12487,0.98850)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98982,0.01012,0.14194,-0.02594,0.99358,0.11008,-0.13992,-0.11264,0.98373)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99835,-0.05527,0.01537,0.05438,0.99710,0.05329,-0.01827,-0.05237,0.99846)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99681,-0.03147,0.07333,0.02160,0.99106,0.13163,-0.07682,-0.12963,0.98858)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99212,-0.00165,0.12529,-0.01474,0.99143,0.12979,-0.12443,-0.13062,0.98359)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99930,-0.03569,0.01114,0.03483,0.99698,0.06945,-0.01359,-0.06901,0.99752)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99754,-0.03513,0.06071,0.02653,0.99021,0.13702,-0.06492,-0.13507,0.98871)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99409,-0.00740,0.10827,-0.00836,0.98948,0.14445,-0.10820,-0.14450,0.98357)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99934,-0.03616,-0.00434,0.03639,0.99603,0.08125,0.00139,-0.08136,0.99668)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99824,-0.05791,0.01250,0.05556,0.98837,0.14158,-0.02056,-0.14064,0.98985)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99739,-0.03255,0.06448,0.02141,0.98582,0.16645,-0.06899,-0.16464,0.98394)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10276,0.01911,0.10452,0.97777,-0.18177,-0.00000,0.18277,0.98316)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.92367,0.38318,-0.00001,-0.38318,0.92367)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10166,-0.02435,-0.10454,0.96717,-0.23164,0.00000,0.23292,0.97250)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.90282,0.43003,-0.00000,-0.43002,0.90282)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99933,-0.03556,0.00826,0.03557,0.99937,0.00013,-0.00826,0.00016,0.99997)
poses["HumanoidRootPart"].Parent = kf
poses["LowerTorso"].Parent = poses["HumanoidRootPart"]
poses["UpperTorso"].Parent = poses["LowerTorso"]
poses["Head"].Parent = poses["UpperTorso"]
poses["Jaw"].Parent = poses["Head"]
poses["LeftEye"].Parent = poses["Head"]
poses["LeftPupil"].Parent = poses["LeftEye"]
poses["RightEye"].Parent = poses["Head"]
poses["RightPupil"].Parent = poses["RightEye"]
poses["LeftEar"].Parent = poses["Head"]
poses["RightEar"].Parent = poses["Head"]
poses["TopQuill"].Parent = poses["Head"]
poses["MidQuill"].Parent = poses["Head"]
poses["LowQuill"].Parent = poses["Head"]
poses["LeftUpperArm"].Parent = poses["UpperTorso"]
poses["LeftLowerArm"].Parent = poses["LeftUpperArm"]
poses["LeftHand"].Parent = poses["LeftLowerArm"]
poses["LeftThumb1"].Parent = poses["LeftHand"]
poses["LeftThumb2"].Parent = poses["LeftThumb1"]
poses["LeftThumb3"].Parent = poses["LeftThumb2"]
poses["LeftIndex1"].Parent = poses["LeftHand"]
poses["LeftIndex2"].Parent = poses["LeftIndex1"]
poses["LeftIndex3"].Parent = poses["LeftIndex2"]
poses["LeftMiddle1"].Parent = poses["LeftHand"]
poses["LeftMiddle2"].Parent = poses["LeftMiddle1"]
poses["LeftMiddle3"].Parent = poses["LeftMiddle2"]
poses["LeftRing1"].Parent = poses["LeftHand"]
poses["LeftRing2"].Parent = poses["LeftRing1"]
poses["LeftRing3"].Parent = poses["LeftRing2"]
poses["LeftPinky1"].Parent = poses["LeftHand"]
poses["LeftPinky2"].Parent = poses["LeftPinky1"]
poses["LeftPinky3"].Parent = poses["LeftPinky2"]
poses["RightUpperArm"].Parent = poses["UpperTorso"]
poses["RightLowerArm"].Parent = poses["RightUpperArm"]
poses["RightHand"].Parent = poses["RightLowerArm"]
poses["RightThumb1"].Parent = poses["RightHand"]
poses["RightThumb2"].Parent = poses["RightThumb1"]
poses["RightThumb3"].Parent = poses["RightThumb2"]
poses["RightIndex1"].Parent = poses["RightHand"]
poses["RightIndex2"].Parent = poses["RightIndex1"]
poses["RightIndex3"].Parent = poses["RightIndex2"]
poses["RightMiddle1"].Parent = poses["RightHand"]
poses["RightMiddle2"].Parent = poses["RightMiddle1"]
poses["RightMiddle3"].Parent = poses["RightMiddle2"]
poses["RightRing1"].Parent = poses["RightHand"]
poses["RightRing2"].Parent = poses["RightRing1"]
poses["RightRing3"].Parent = poses["RightRing2"]
poses["RightPinky1"].Parent = poses["RightHand"]
poses["RightPinky2"].Parent = poses["RightPinky1"]
poses["RightPinky3"].Parent = poses["RightPinky2"]
poses["LeftUpperLeg"].Parent = poses["LowerTorso"]
poses["LeftLowerLeg"].Parent = poses["LeftUpperLeg"]
poses["LeftFoot"].Parent = poses["LeftLowerLeg"]
poses["RightUpperLeg"].Parent = poses["LowerTorso"]
poses["RightLowerLeg"].Parent = poses["RightUpperLeg"]
poses["RightFoot"].Parent = poses["RightLowerLeg"]
poses["Tail"].Parent = poses["LowerTorso"]
kf.Parent = ks; end

do local kf = Instance.new("Keyframe"); kf.Time = 1.2333
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.13707,0.99056,0.00004,-0.99056,0.13707)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99880,-0.00838,-0.04824,0.00353,0.99500,-0.09977,0.04883,0.09948,0.99384)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99591,-0.04743,-0.07691,-0.00367,0.82922,-0.55891,0.09029,0.55691,0.82565)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99996,-0.00868,0.00120,0.00726,0.74310,-0.66914,0.00491,0.66912,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99939,0.03490,-0.00000,-0.03490,0.99939)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,-0.00587,0.00052,0.00590,0.99618,-0.08715,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00149,0.00005,0.00149,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,-0.00587,0.00052,0.00590,0.99618,-0.08715,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00149,0.00005,0.00149,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.27989,0.24344,-0.92858,-0.24346,-0.91771,-0.31391,-0.92871,0.31395,-0.19756)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94087,-0.34124,-0.02621,0.34235,0.92649,0.14788,-0.02626,-0.14761,0.98880)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.76795,-0.29158,0.57030,0.48174,-0.32375,-0.81435,0.42206,0.90007,-0.10816)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99849,-0.05157,0.01896,0.05273,0.99633,-0.06742,-0.01542,0.06831,0.99754)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99746,-0.07106,0.00399,0.07116,0.99492,-0.07121,0.00109,0.07132,0.99745)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99658,-0.08108,-0.01609,0.08060,0.99633,-0.02879,0.01837,0.02740,0.99946)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96801,-0.25091,0.00165,0.24969,0.96391,0.09242,-0.02478,-0.08905,0.99572)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99338,-0.01695,0.11361,0.03486,0.98689,-0.15756,-0.10945,0.16048,0.98095)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98425,0.03169,0.17392,-0.00516,0.98854,-0.15090,-0.17671,0.14763,0.97313)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99237,-0.12326,0.00197,0.12327,0.99192,-0.03006,0.00175,0.03007,0.99955)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99530,-0.03536,0.09018,0.05026,0.98439,-0.16867,-0.08280,0.17241,0.98154)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98561,0.02489,0.16718,0.00204,0.98728,-0.15899,-0.16901,0.15704,0.97302)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99881,0.01003,0.04764,-0.00367,0.99127,-0.13180,-0.04854,0.13147,0.99013)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99700,-0.04240,0.06471,0.05338,0.98245,-0.17871,-0.05600,0.18163,0.98177)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99011,0.01098,0.13983,0.01506,0.98284,-0.18384,-0.13946,0.18413,0.97296)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99647,0.05111,0.06656,-0.03179,0.96393,-0.26427,-0.07767,0.26122,0.96215)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99700,-0.07237,0.02757,0.07616,0.98083,-0.17936,-0.01406,0.18092,0.98340)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99586,-0.03034,0.08565,0.04789,0.97632,-0.21097,-0.07722,0.21420,0.97373)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.05166,-0.67679,0.73438,0.67690,-0.56435,-0.47253,0.73422,0.47269,0.48732)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91899,0.39193,0.02602,-0.39125,0.91212,0.12712,0.02605,-0.12723,0.99152)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.82526,0.08360,0.55856,0.06347,0.96897,-0.23880,-0.56123,0.23252,0.79434)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99903,-0.04272,0.01071,0.04211,0.99775,0.05209,-0.01291,-0.05159,0.99858)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99848,-0.05517,0.00048,0.05506,0.99692,0.05586,-0.00356,-0.05575,0.99844)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99795,-0.06262,-0.01345,0.06291,0.99777,0.02251,0.01201,-0.02331,0.99966)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99645,-0.08014,0.02575,0.07943,0.99646,0.02745,-0.02786,-0.02531,0.99929)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99619,-0.02839,0.08241,0.01777,0.99177,0.12682,-0.08533,-0.12487,0.98850)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98982,0.01012,0.14194,-0.02594,0.99358,0.11008,-0.13992,-0.11264,0.98373)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99835,-0.05527,0.01537,0.05438,0.99710,0.05329,-0.01827,-0.05237,0.99846)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99681,-0.03147,0.07333,0.02160,0.99106,0.13163,-0.07682,-0.12963,0.98858)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99212,-0.00165,0.12529,-0.01474,0.99143,0.12979,-0.12443,-0.13062,0.98359)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99930,-0.03569,0.01114,0.03483,0.99698,0.06945,-0.01359,-0.06901,0.99752)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99754,-0.03513,0.06071,0.02653,0.99021,0.13702,-0.06492,-0.13507,0.98871)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99409,-0.00740,0.10827,-0.00836,0.98948,0.14445,-0.10820,-0.14450,0.98357)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99934,-0.03616,-0.00434,0.03639,0.99603,0.08125,0.00139,-0.08136,0.99668)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99824,-0.05791,0.01250,0.05556,0.98837,0.14158,-0.02056,-0.14064,0.98985)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99739,-0.03255,0.06448,0.02141,0.98582,0.16645,-0.06899,-0.16464,0.98394)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10186,0.02342,0.10452,0.96925,-0.22279,-0.00000,0.22402,0.97458)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.90671,0.42175,-0.00001,-0.42174,0.90672)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10259,-0.02005,-0.10454,0.97606,-0.19070,0.00000,0.19175,0.98144)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.92013,0.39162,-0.00000,-0.39162,0.92013)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99986,-0.01604,0.00373,0.01604,0.99987,0.00002,-0.00373,0.00004,0.99999)
poses["HumanoidRootPart"].Parent = kf
poses["LowerTorso"].Parent = poses["HumanoidRootPart"]
poses["UpperTorso"].Parent = poses["LowerTorso"]
poses["Head"].Parent = poses["UpperTorso"]
poses["Jaw"].Parent = poses["Head"]
poses["LeftEye"].Parent = poses["Head"]
poses["LeftPupil"].Parent = poses["LeftEye"]
poses["RightEye"].Parent = poses["Head"]
poses["RightPupil"].Parent = poses["RightEye"]
poses["LeftEar"].Parent = poses["Head"]
poses["RightEar"].Parent = poses["Head"]
poses["TopQuill"].Parent = poses["Head"]
poses["MidQuill"].Parent = poses["Head"]
poses["LowQuill"].Parent = poses["Head"]
poses["LeftUpperArm"].Parent = poses["UpperTorso"]
poses["LeftLowerArm"].Parent = poses["LeftUpperArm"]
poses["LeftHand"].Parent = poses["LeftLowerArm"]
poses["LeftThumb1"].Parent = poses["LeftHand"]
poses["LeftThumb2"].Parent = poses["LeftThumb1"]
poses["LeftThumb3"].Parent = poses["LeftThumb2"]
poses["LeftIndex1"].Parent = poses["LeftHand"]
poses["LeftIndex2"].Parent = poses["LeftIndex1"]
poses["LeftIndex3"].Parent = poses["LeftIndex2"]
poses["LeftMiddle1"].Parent = poses["LeftHand"]
poses["LeftMiddle2"].Parent = poses["LeftMiddle1"]
poses["LeftMiddle3"].Parent = poses["LeftMiddle2"]
poses["LeftRing1"].Parent = poses["LeftHand"]
poses["LeftRing2"].Parent = poses["LeftRing1"]
poses["LeftRing3"].Parent = poses["LeftRing2"]
poses["LeftPinky1"].Parent = poses["LeftHand"]
poses["LeftPinky2"].Parent = poses["LeftPinky1"]
poses["LeftPinky3"].Parent = poses["LeftPinky2"]
poses["RightUpperArm"].Parent = poses["UpperTorso"]
poses["RightLowerArm"].Parent = poses["RightUpperArm"]
poses["RightHand"].Parent = poses["RightLowerArm"]
poses["RightThumb1"].Parent = poses["RightHand"]
poses["RightThumb2"].Parent = poses["RightThumb1"]
poses["RightThumb3"].Parent = poses["RightThumb2"]
poses["RightIndex1"].Parent = poses["RightHand"]
poses["RightIndex2"].Parent = poses["RightIndex1"]
poses["RightIndex3"].Parent = poses["RightIndex2"]
poses["RightMiddle1"].Parent = poses["RightHand"]
poses["RightMiddle2"].Parent = poses["RightMiddle1"]
poses["RightMiddle3"].Parent = poses["RightMiddle2"]
poses["RightRing1"].Parent = poses["RightHand"]
poses["RightRing2"].Parent = poses["RightRing1"]
poses["RightRing3"].Parent = poses["RightRing2"]
poses["RightPinky1"].Parent = poses["RightHand"]
poses["RightPinky2"].Parent = poses["RightPinky1"]
poses["RightPinky3"].Parent = poses["RightPinky2"]
poses["LeftUpperLeg"].Parent = poses["LowerTorso"]
poses["LeftLowerLeg"].Parent = poses["LeftUpperLeg"]
poses["LeftFoot"].Parent = poses["LeftLowerLeg"]
poses["RightUpperLeg"].Parent = poses["LowerTorso"]
poses["RightLowerLeg"].Parent = poses["RightUpperLeg"]
poses["RightFoot"].Parent = poses["RightLowerLeg"]
poses["Tail"].Parent = poses["LowerTorso"]
kf.Parent = ks; end

do local kf = Instance.new("Keyframe"); kf.Time = 1.3333
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.14203,0.98986,0.00004,-0.98986,0.14203)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99867,-0.00714,-0.05099,0.00199,0.99496,-0.10024,0.05145,0.10001,0.99366)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99541,-0.05077,-0.08119,-0.00330,0.82921,-0.55892,0.09570,0.55662,0.82523)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99996,-0.00849,-0.00029,0.00611,0.74311,-0.66914,0.00589,0.66912,0.74313)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99939,0.03490,-0.00000,-0.03490,0.99939)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00162,0.00015,0.00162,0.99619,-0.08716,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00041,0.00001,0.00041,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00162,0.00015,0.00162,0.99619,-0.08716,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00041,0.00001,0.00041,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.35797,0.22998,-0.90490,-0.23001,-0.91762,-0.32414,-0.90503,0.32418,-0.27554)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93822,-0.34824,-0.02866,0.34937,0.92219,0.15810,-0.02872,-0.15780,0.98715)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.76815,-0.31059,0.55990,0.48222,-0.29453,-0.82509,0.42116,0.90373,-0.07647)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99827,-0.05519,0.02045,0.05653,0.99579,-0.07218,-0.01638,0.07321,0.99718)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99709,-0.07610,0.00447,0.07622,0.99417,-0.07627,0.00136,0.07639,0.99708)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99607,-0.08686,-0.01715,0.08631,0.99579,-0.03090,0.01976,0.02929,0.99938)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96522,-0.26145,0.00193,0.26015,0.96111,0.09266,-0.02608,-0.08894,0.99570)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99241,-0.01745,0.12176,0.03799,0.98496,-0.16853,-0.11699,0.17188,0.97815)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98193,0.03492,0.18597,-0.00450,0.98685,-0.16157,-0.18917,0.15782,0.96918)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99157,-0.12957,0.00292,0.12960,0.99099,-0.03394,0.00150,0.03403,0.99942)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99461,-0.03728,0.09680,0.05437,0.98209,-0.18039,-0.08834,0.18468,0.97882)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98350,0.02766,0.17879,0.00322,0.98541,-0.17017,-0.18089,0.16794,0.96906)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99871,0.00803,0.05007,-0.00101,0.99033,-0.13873,-0.05070,0.13851,0.98906)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99656,-0.04496,0.06959,0.05756,0.97987,-0.19117,-0.05960,0.19451,0.97909)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98866,0.01275,0.14962,0.01712,0.98032,-0.19667,-0.14919,0.19701,0.96899)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99637,0.04989,0.06896,-0.02912,0.96113,-0.27454,-0.07998,0.27154,0.95910)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99655,-0.07732,0.03003,0.08166,0.97801,-0.19191,-0.01453,0.19370,0.98095)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99525,-0.03179,0.09196,0.05192,0.97284,-0.22560,-0.08229,0.22930,0.96987)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.05828,-0.67754,0.73319,0.67765,-0.56611,-0.46933,0.73303,0.46950,0.49217)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91913,0.39161,0.02583,-0.39094,0.91237,0.12630,0.02586,-0.12640,0.99163)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.83322,0.08624,0.54621,0.05648,0.96931,-0.23918,-0.55011,0.23013,0.80276)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99903,-0.04272,0.01071,0.04211,0.99775,0.05209,-0.01291,-0.05159,0.99858)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99848,-0.05517,0.00048,0.05506,0.99692,0.05586,-0.00356,-0.05575,0.99844)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99795,-0.06262,-0.01345,0.06291,0.99777,0.02251,0.01201,-0.02331,0.99966)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99645,-0.08014,0.02575,0.07943,0.99646,0.02745,-0.02786,-0.02531,0.99929)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99619,-0.02839,0.08241,0.01777,0.99177,0.12682,-0.08533,-0.12487,0.98850)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98982,0.01012,0.14194,-0.02594,0.99358,0.11008,-0.13992,-0.11264,0.98373)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99835,-0.05527,0.01537,0.05438,0.99710,0.05329,-0.01827,-0.05237,0.99846)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99681,-0.03147,0.07333,0.02160,0.99106,0.13163,-0.07682,-0.12963,0.98858)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99212,-0.00165,0.12529,-0.01474,0.99143,0.12979,-0.12443,-0.13062,0.98359)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99930,-0.03569,0.01114,0.03483,0.99698,0.06945,-0.01359,-0.06901,0.99752)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99754,-0.03513,0.06071,0.02653,0.99021,0.13702,-0.06492,-0.13507,0.98871)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99409,-0.00740,0.10827,-0.00836,0.98948,0.14445,-0.10820,-0.14450,0.98357)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99934,-0.03616,-0.00434,0.03639,0.99603,0.08125,0.00139,-0.08136,0.99668)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99824,-0.05791,0.01250,0.05556,0.98837,0.14158,-0.02056,-0.14064,0.98985)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99739,-0.03255,0.06448,0.02141,0.98582,0.16645,-0.06899,-0.16464,0.98394)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10150,0.02492,0.10451,0.96585,-0.23710,-0.00000,0.23841,0.97117)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.90038,0.43511,-0.00001,-0.43511,0.90038)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10288,-0.01853,-0.10454,0.97878,-0.17624,0.00000,0.17722,0.98417)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.92582,0.37797,-0.00000,-0.37797,0.92582)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,-0.00814,0.00189,0.00814,0.99997,0.00000,-0.00189,0.00001,1.00000)
poses["HumanoidRootPart"].Parent = kf
poses["LowerTorso"].Parent = poses["HumanoidRootPart"]
poses["UpperTorso"].Parent = poses["LowerTorso"]
poses["Head"].Parent = poses["UpperTorso"]
poses["Jaw"].Parent = poses["Head"]
poses["LeftEye"].Parent = poses["Head"]
poses["LeftPupil"].Parent = poses["LeftEye"]
poses["RightEye"].Parent = poses["Head"]
poses["RightPupil"].Parent = poses["RightEye"]
poses["LeftEar"].Parent = poses["Head"]
poses["RightEar"].Parent = poses["Head"]
poses["TopQuill"].Parent = poses["Head"]
poses["MidQuill"].Parent = poses["Head"]
poses["LowQuill"].Parent = poses["Head"]
poses["LeftUpperArm"].Parent = poses["UpperTorso"]
poses["LeftLowerArm"].Parent = poses["LeftUpperArm"]
poses["LeftHand"].Parent = poses["LeftLowerArm"]
poses["LeftThumb1"].Parent = poses["LeftHand"]
poses["LeftThumb2"].Parent = poses["LeftThumb1"]
poses["LeftThumb3"].Parent = poses["LeftThumb2"]
poses["LeftIndex1"].Parent = poses["LeftHand"]
poses["LeftIndex2"].Parent = poses["LeftIndex1"]
poses["LeftIndex3"].Parent = poses["LeftIndex2"]
poses["LeftMiddle1"].Parent = poses["LeftHand"]
poses["LeftMiddle2"].Parent = poses["LeftMiddle1"]
poses["LeftMiddle3"].Parent = poses["LeftMiddle2"]
poses["LeftRing1"].Parent = poses["LeftHand"]
poses["LeftRing2"].Parent = poses["LeftRing1"]
poses["LeftRing3"].Parent = poses["LeftRing2"]
poses["LeftPinky1"].Parent = poses["LeftHand"]
poses["LeftPinky2"].Parent = poses["LeftPinky1"]
poses["LeftPinky3"].Parent = poses["LeftPinky2"]
poses["RightUpperArm"].Parent = poses["UpperTorso"]
poses["RightLowerArm"].Parent = poses["RightUpperArm"]
poses["RightHand"].Parent = poses["RightLowerArm"]
poses["RightThumb1"].Parent = poses["RightHand"]
poses["RightThumb2"].Parent = poses["RightThumb1"]
poses["RightThumb3"].Parent = poses["RightThumb2"]
poses["RightIndex1"].Parent = poses["RightHand"]
poses["RightIndex2"].Parent = poses["RightIndex1"]
poses["RightIndex3"].Parent = poses["RightIndex2"]
poses["RightMiddle1"].Parent = poses["RightHand"]
poses["RightMiddle2"].Parent = poses["RightMiddle1"]
poses["RightMiddle3"].Parent = poses["RightMiddle2"]
poses["RightRing1"].Parent = poses["RightHand"]
poses["RightRing2"].Parent = poses["RightRing1"]
poses["RightRing3"].Parent = poses["RightRing2"]
poses["RightPinky1"].Parent = poses["RightHand"]
poses["RightPinky2"].Parent = poses["RightPinky1"]
poses["RightPinky3"].Parent = poses["RightPinky2"]
poses["LeftUpperLeg"].Parent = poses["LowerTorso"]
poses["LeftLowerLeg"].Parent = poses["LeftUpperLeg"]
poses["LeftFoot"].Parent = poses["LeftLowerLeg"]
poses["RightUpperLeg"].Parent = poses["LowerTorso"]
poses["RightLowerLeg"].Parent = poses["RightUpperLeg"]
poses["RightFoot"].Parent = poses["RightLowerLeg"]
poses["Tail"].Parent = poses["LowerTorso"]
kf.Parent = ks; end

do local kf = Instance.new("Keyframe"); kf.Time = 1.4333
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.14683,0.98916,0.00004,-0.98916,0.14683)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99863,-0.00501,-0.05210,-0.00027,0.99490,-0.10084,0.05234,0.10071,0.99354)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99520,-0.05277,-0.08245,-0.00234,0.82917,-0.55900,0.09786,0.55651,0.82506)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,-0.00698,-0.00102,0.00450,0.74312,-0.66914,0.00543,0.66912,0.74313)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99939,0.03490,-0.00000,-0.03490,0.99939)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,0.00370,-0.00032,-0.00372,0.99619,-0.08716,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,0.00094,-0.00003,-0.00094,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,0.00370,-0.00032,-0.00372,0.99619,-0.08716,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,0.00094,-0.00003,-0.00094,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.38227,0.22736,-0.89558,-0.22738,-0.91633,-0.32961,-0.89571,0.32965,-0.29854)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93705,-0.35125,-0.02973,0.35240,0.92029,0.16244,-0.02979,-0.16214,0.98642)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.67993,-0.52532,0.51158,0.61391,0.02639,-0.78897,0.40094,0.85046,0.34049)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99820,-0.05615,0.02084,0.05754,0.99564,-0.07344,-0.01663,0.07450,0.99708)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99699,-0.07744,0.00460,0.07756,0.99396,-0.07761,0.00143,0.07773,0.99697)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99593,-0.08840,-0.01743,0.08782,0.99564,-0.03145,0.02013,0.02979,0.99935)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96446,-0.26423,0.00199,0.26291,0.96035,0.09273,-0.02642,-0.08891,0.99569)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99214,-0.01757,0.12391,0.03884,0.98443,-0.17142,-0.11897,0.17489,0.97737)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98129,0.03580,0.18915,-0.00430,0.98639,-0.16439,-0.19246,0.16051,0.96809)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99135,-0.13124,0.00318,0.13127,0.99073,-0.03497,0.00144,0.03508,0.99938)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99441,-0.03777,0.09856,0.05546,0.98146,-0.18348,-0.08980,0.18792,0.97807)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98291,0.02842,0.18186,0.00356,0.98489,-0.17313,-0.18403,0.17082,0.96796)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99868,0.00750,0.05072,-0.00030,0.99007,-0.14057,-0.05127,0.14037,0.98877)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99644,-0.04563,0.07089,0.05867,0.97916,-0.19445,-0.06054,0.19792,0.97835)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98826,0.01324,0.15221,0.01769,0.97962,-0.20006,-0.15176,0.20041,0.96789)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99634,0.04957,0.06961,-0.02841,0.96038,-0.27726,-0.08059,0.27426,0.95827)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99643,-0.07862,0.03069,0.08312,0.97723,-0.19522,-0.01464,0.19707,0.98028)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99509,-0.03215,0.09363,0.05300,0.97188,-0.22945,-0.08362,0.23328,0.96881)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.05963,-0.67750,0.73312,0.67761,-0.56672,-0.46866,0.73296,0.46883,0.49292)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91903,0.39185,0.02592,-0.39117,0.91222,0.12667,0.02595,-0.12677,0.99158)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.83676,0.08946,0.54024,0.04826,0.97066,-0.23547,-0.54549,0.22309,0.80788)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99903,-0.04272,0.01071,0.04211,0.99775,0.05209,-0.01291,-0.05159,0.99858)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99848,-0.05517,0.00048,0.05506,0.99692,0.05586,-0.00356,-0.05575,0.99844)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99795,-0.06262,-0.01345,0.06291,0.99777,0.02251,0.01201,-0.02331,0.99966)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99645,-0.08014,0.02575,0.07943,0.99646,0.02745,-0.02786,-0.02531,0.99929)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99620,-0.02839,0.08241,0.01777,0.99177,0.12682,-0.08533,-0.12487,0.98850)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98982,0.01012,0.14194,-0.02594,0.99358,0.11008,-0.13992,-0.11264,0.98373)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99835,-0.05527,0.01537,0.05438,0.99710,0.05329,-0.01827,-0.05237,0.99846)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99681,-0.03147,0.07333,0.02160,0.99106,0.13163,-0.07682,-0.12963,0.98858)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99212,-0.00165,0.12529,-0.01474,0.99143,0.12979,-0.12443,-0.13062,0.98359)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99930,-0.03569,0.01114,0.03483,0.99698,0.06945,-0.01359,-0.06901,0.99752)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99754,-0.03513,0.06071,0.02653,0.99021,0.13702,-0.06492,-0.13507,0.98871)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99409,-0.00740,0.10827,-0.00836,0.98948,0.14445,-0.10820,-0.14450,0.98357)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99934,-0.03616,-0.00434,0.03639,0.99603,0.08125,0.00139,-0.08136,0.99668)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99824,-0.05791,0.01250,0.05556,0.98837,0.14158,-0.02056,-0.14064,0.98985)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99739,-0.03255,0.06448,0.02141,0.98582,0.16645,-0.06899,-0.16464,0.98394)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10118,0.02619,0.10451,0.96280,-0.24918,-0.00000,0.25055,0.96810)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.89486,0.44635,-0.00001,-0.44635,0.89486)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10310,-0.01724,-0.10454,0.98091,-0.16397,0.00000,0.16488,0.98632)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00000,0.00002,0.93048,0.36634,-0.00000,-0.36634,0.93048)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,-0.00544,0.00126,0.00544,0.99999,0.00000,-0.00126,0.00001,1.00000)
poses["HumanoidRootPart"].Parent = kf
poses["LowerTorso"].Parent = poses["HumanoidRootPart"]
poses["UpperTorso"].Parent = poses["LowerTorso"]
poses["Head"].Parent = poses["UpperTorso"]
poses["Jaw"].Parent = poses["Head"]
poses["LeftEye"].Parent = poses["Head"]
poses["LeftPupil"].Parent = poses["LeftEye"]
poses["RightEye"].Parent = poses["Head"]
poses["RightPupil"].Parent = poses["RightEye"]
poses["LeftEar"].Parent = poses["Head"]
poses["RightEar"].Parent = poses["Head"]
poses["TopQuill"].Parent = poses["Head"]
poses["MidQuill"].Parent = poses["Head"]
poses["LowQuill"].Parent = poses["Head"]
poses["LeftUpperArm"].Parent = poses["UpperTorso"]
poses["LeftLowerArm"].Parent = poses["LeftUpperArm"]
poses["LeftHand"].Parent = poses["LeftLowerArm"]
poses["LeftThumb1"].Parent = poses["LeftHand"]
poses["LeftThumb2"].Parent = poses["LeftThumb1"]
poses["LeftThumb3"].Parent = poses["LeftThumb2"]
poses["LeftIndex1"].Parent = poses["LeftHand"]
poses["LeftIndex2"].Parent = poses["LeftIndex1"]
poses["LeftIndex3"].Parent = poses["LeftIndex2"]
poses["LeftMiddle1"].Parent = poses["LeftHand"]
poses["LeftMiddle2"].Parent = poses["LeftMiddle1"]
poses["LeftMiddle3"].Parent = poses["LeftMiddle2"]
poses["LeftRing1"].Parent = poses["LeftHand"]
poses["LeftRing2"].Parent = poses["LeftRing1"]
poses["LeftRing3"].Parent = poses["LeftRing2"]
poses["LeftPinky1"].Parent = poses["LeftHand"]
poses["LeftPinky2"].Parent = poses["LeftPinky1"]
poses["LeftPinky3"].Parent = poses["LeftPinky2"]
poses["RightUpperArm"].Parent = poses["UpperTorso"]
poses["RightLowerArm"].Parent = poses["RightUpperArm"]
poses["RightHand"].Parent = poses["RightLowerArm"]
poses["RightThumb1"].Parent = poses["RightHand"]
poses["RightThumb2"].Parent = poses["RightThumb1"]
poses["RightThumb3"].Parent = poses["RightThumb2"]
poses["RightIndex1"].Parent = poses["RightHand"]
poses["RightIndex2"].Parent = poses["RightIndex1"]
poses["RightIndex3"].Parent = poses["RightIndex2"]
poses["RightMiddle1"].Parent = poses["RightHand"]
poses["RightMiddle2"].Parent = poses["RightMiddle1"]
poses["RightMiddle3"].Parent = poses["RightMiddle2"]
poses["RightRing1"].Parent = poses["RightHand"]
poses["RightRing2"].Parent = poses["RightRing1"]
poses["RightRing3"].Parent = poses["RightRing2"]
poses["RightPinky1"].Parent = poses["RightHand"]
poses["RightPinky2"].Parent = poses["RightPinky1"]
poses["RightPinky3"].Parent = poses["RightPinky2"]
poses["LeftUpperLeg"].Parent = poses["LowerTorso"]
poses["LeftLowerLeg"].Parent = poses["LeftUpperLeg"]
poses["LeftFoot"].Parent = poses["LeftLowerLeg"]
poses["RightUpperLeg"].Parent = poses["LowerTorso"]
poses["RightLowerLeg"].Parent = poses["RightUpperLeg"]
poses["RightFoot"].Parent = poses["RightLowerLeg"]
poses["Tail"].Parent = poses["LowerTorso"]
kf.Parent = ks; end

do local kf = Instance.new("Keyframe"); kf.Time = 1.5667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.15250,0.98830,0.00004,-0.98830,0.15250)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99862,-0.00158,-0.05245,-0.00375,0.99484,-0.10137,0.05234,0.10143,0.99347)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99523,-0.05419,-0.08111,-0.00042,0.82906,-0.55916,0.09754,0.55652,0.82509)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00302,-0.00170,0.00111,0.74314,-0.66913,0.00329,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99939,0.03490,-0.00000,-0.03490,0.99939)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99994,0.01068,-0.00093,-0.01072,0.99614,-0.08715,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.71999,0.00270,-0.00008,-0.00270,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99994,0.01068,-0.00093,-0.01072,0.99614,-0.08715,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.71999,0.00270,-0.00008,-0.00270,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.39383,0.22781,-0.89044,-0.22784,-0.91439,-0.33464,-0.89056,0.33468,-0.30816)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93608,-0.35374,-0.03061,0.35489,0.91872,0.16596,-0.03067,-0.16565,0.98580)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.58189,-0.66502,0.46811,0.72840,0.17026,-0.66367,0.36164,0.72712,0.58354)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97867,0.19845,-0.05317,-0.16258,0.90630,0.39012,0.12561,-0.37315,0.91923)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95117,0.30572,0.04269,-0.30372,0.90216,0.30639,0.05516,-0.30439,0.95095)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93383,0.34447,0.09642,-0.35385,0.92906,0.10787,-0.05242,-0.13484,0.98948)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97671,0.19848,-0.08150,-0.15089,0.90543,0.39678,0.15255,-0.37524,0.91429)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.87811,0.26613,-0.39761,0.06367,0.75865,0.64838,0.47420,-0.59466,0.64924)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.71692,0.16997,-0.67612,0.30680,0.79395,0.52490,0.62602,-0.58374,0.51705)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96783,0.24486,-0.05784,-0.20910,0.91066,0.35633,0.13993,-0.33277,0.93257)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91341,0.30446,-0.27016,-0.03019,0.71256,0.70097,0.40592,-0.63211,0.66004)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.74142,0.19954,-0.64069,0.28438,0.77136,0.56932,0.60781,-0.60432,0.51514)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94641,0.32281,0.01032,-0.31206,0.90576,0.28673,0.08321,-0.27459,0.95795)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94481,0.28828,-0.15566,-0.08609,0.67686,0.73106,0.31611,-0.67730,0.66433)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.82231,0.24163,-0.51518,0.22646,0.69161,0.68585,0.52203,-0.68066,0.51400)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90562,0.40193,0.13533,-0.41609,0.90377,0.10033,-0.08197,-0.14717,0.98571)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94469,0.32512,0.04304,-0.25541,0.64703,0.71841,0.20573,-0.68967,0.69428)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92565,0.30297,-0.22666,0.01242,0.57437,0.81851,0.37817,-0.76046,0.52790)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.05712,-0.67679,0.73397,0.67690,-0.56660,-0.46983,0.73381,0.46999,0.49053)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91872,0.39254,0.02625,-0.39187,0.91173,0.12802,0.02628,-0.12812,0.99140)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85005,0.07139,0.52188,0.04925,0.97564,-0.21368,-0.52446,0.20733,0.82581)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99903,-0.04272,0.01071,0.04211,0.99775,0.05209,-0.01291,-0.05159,0.99858)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99848,-0.05517,0.00048,0.05506,0.99692,0.05586,-0.00356,-0.05575,0.99844)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99795,-0.06262,-0.01345,0.06291,0.99777,0.02251,0.01201,-0.02331,0.99966)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99645,-0.08014,0.02575,0.07943,0.99646,0.02745,-0.02786,-0.02531,0.99929)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99619,-0.02839,0.08241,0.01777,0.99177,0.12682,-0.08533,-0.12487,0.98850)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98982,0.01012,0.14194,-0.02594,0.99358,0.11008,-0.13992,-0.11264,0.98373)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99835,-0.05527,0.01537,0.05438,0.99710,0.05329,-0.01827,-0.05237,0.99846)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99681,-0.03147,0.07333,0.02160,0.99106,0.13163,-0.07682,-0.12963,0.98858)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99212,-0.00165,0.12529,-0.01474,0.99143,0.12979,-0.12443,-0.13062,0.98359)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99930,-0.03569,0.01114,0.03483,0.99698,0.06945,-0.01359,-0.06901,0.99752)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99754,-0.03513,0.06071,0.02653,0.99021,0.13702,-0.06492,-0.13507,0.98871)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99409,-0.00740,0.10827,-0.00836,0.98948,0.14445,-0.10820,-0.14450,0.98357)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99934,-0.03616,-0.00434,0.03639,0.99603,0.08125,0.00139,-0.08136,0.99668)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99824,-0.05791,0.01250,0.05556,0.98837,0.14158,-0.02056,-0.14064,0.98985)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99739,-0.03255,0.06448,0.02141,0.98582,0.16645,-0.06899,-0.16464,0.98394)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10087,0.02737,0.10451,0.95984,-0.26036,-0.00000,0.26180,0.96512)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00003,0.88960,0.45674,-0.00001,-0.45673,0.88961)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99176)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10330,-0.01604,-0.10454,0.98275,-0.15255,0.00001,0.15339,0.98817)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00000,0.00002,0.93468,0.35549,-0.00000,-0.35549,0.93468)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99994,-0.01067,0.00248,0.01067,0.99994,0.00001,-0.00248,0.00002,1.00000)
poses["HumanoidRootPart"].Parent = kf
poses["LowerTorso"].Parent = poses["HumanoidRootPart"]
poses["UpperTorso"].Parent = poses["LowerTorso"]
poses["Head"].Parent = poses["UpperTorso"]
poses["Jaw"].Parent = poses["Head"]
poses["LeftEye"].Parent = poses["Head"]
poses["LeftPupil"].Parent = poses["LeftEye"]
poses["RightEye"].Parent = poses["Head"]
poses["RightPupil"].Parent = poses["RightEye"]
poses["LeftEar"].Parent = poses["Head"]
poses["RightEar"].Parent = poses["Head"]
poses["TopQuill"].Parent = poses["Head"]
poses["MidQuill"].Parent = poses["Head"]
poses["LowQuill"].Parent = poses["Head"]
poses["LeftUpperArm"].Parent = poses["UpperTorso"]
poses["LeftLowerArm"].Parent = poses["LeftUpperArm"]
poses["LeftHand"].Parent = poses["LeftLowerArm"]
poses["LeftThumb1"].Parent = poses["LeftHand"]
poses["LeftThumb2"].Parent = poses["LeftThumb1"]
poses["LeftThumb3"].Parent = poses["LeftThumb2"]
poses["LeftIndex1"].Parent = poses["LeftHand"]
poses["LeftIndex2"].Parent = poses["LeftIndex1"]
poses["LeftIndex3"].Parent = poses["LeftIndex2"]
poses["LeftMiddle1"].Parent = poses["LeftHand"]
poses["LeftMiddle2"].Parent = poses["LeftMiddle1"]
poses["LeftMiddle3"].Parent = poses["LeftMiddle2"]
poses["LeftRing1"].Parent = poses["LeftHand"]
poses["LeftRing2"].Parent = poses["LeftRing1"]
poses["LeftRing3"].Parent = poses["LeftRing2"]
poses["LeftPinky1"].Parent = poses["LeftHand"]
poses["LeftPinky2"].Parent = poses["LeftPinky1"]
poses["LeftPinky3"].Parent = poses["LeftPinky2"]
poses["RightUpperArm"].Parent = poses["UpperTorso"]
poses["RightLowerArm"].Parent = poses["RightUpperArm"]
poses["RightHand"].Parent = poses["RightLowerArm"]
poses["RightThumb1"].Parent = poses["RightHand"]
poses["RightThumb2"].Parent = poses["RightThumb1"]
poses["RightThumb3"].Parent = poses["RightThumb2"]
poses["RightIndex1"].Parent = poses["RightHand"]
poses["RightIndex2"].Parent = poses["RightIndex1"]
poses["RightIndex3"].Parent = poses["RightIndex2"]
poses["RightMiddle1"].Parent = poses["RightHand"]
poses["RightMiddle2"].Parent = poses["RightMiddle1"]
poses["RightMiddle3"].Parent = poses["RightMiddle2"]
poses["RightRing1"].Parent = poses["RightHand"]
poses["RightRing2"].Parent = poses["RightRing1"]
poses["RightRing3"].Parent = poses["RightRing2"]
poses["RightPinky1"].Parent = poses["RightHand"]
poses["RightPinky2"].Parent = poses["RightPinky1"]
poses["RightPinky3"].Parent = poses["RightPinky2"]
poses["LeftUpperLeg"].Parent = poses["LowerTorso"]
poses["LeftLowerLeg"].Parent = poses["LeftUpperLeg"]
poses["LeftFoot"].Parent = poses["LeftLowerLeg"]
poses["RightUpperLeg"].Parent = poses["LowerTorso"]
poses["RightLowerLeg"].Parent = poses["RightUpperLeg"]
poses["RightFoot"].Parent = poses["RightLowerLeg"]
poses["Tail"].Parent = poses["LowerTorso"]
kf.Parent = ks; end

do local kf = Instance.new("Keyframe"); kf.Time = 1.8000
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.15888,0.98730,0.00004,-0.98730,0.15888)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99863,0.00214,-0.05224,-0.00747,0.99475,-0.10202,0.05175,0.10227,0.99341)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99576,-0.05300,-0.07521,0.00187,0.82894,-0.55933,0.09198,0.55682,0.82552)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,0.00467,-0.00485,-0.00672,0.74313,-0.66911,0.00048,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99939,0.03490,-0.00000,-0.03490,0.99939)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99988,0.01538,-0.00134,-0.01544,0.99608,-0.08715,-0.00001,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.71999,0.00389,-0.00012,-0.00389,0.71965,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99988,0.01538,-0.00134,-0.01544,0.99608,-0.08715,-0.00001,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.71999,0.00389,-0.00012,-0.00389,0.71965,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000,0.00000,0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.41037,0.22197,-0.88443,-0.22200,-0.91644,-0.33295,-0.88455,0.33299,-0.32675)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93520,-0.35597,-0.03149,0.35713,0.91721,0.16951,-0.03155,-0.16919,0.98517)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.58024,-0.66207,0.47430,0.73307,0.17090,-0.65835,0.35480,0.72966,0.58457)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98290,0.17580,-0.05474,-0.14448,0.92071,0.36253,0.11413,-0.34842,0.93036)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95988,0.27827,0.03451,-0.27663,0.91962,0.27888,0.04587,-0.27724,0.95970)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94568,0.31358,0.08572,-0.32128,0.94177,0.09925,-0.04960,-0.12140,0.99136)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98232,0.16982,-0.07878,-0.12969,0.92083,0.36776,0.13499,-0.35104,0.92658)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.89901,0.23048,-0.37238,0.04278,0.80002,0.59844,0.43585,-0.55394,0.70936)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.76434,0.13437,-0.63066,0.26253,0.82846,0.49469,0.58895,-0.54368,0.59795)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97415,0.21846,-0.05750,-0.18857,0.92655,0.32550,0.12438,-0.30624,0.94379)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92825,0.26875,-0.25714,-0.04149,0.76183,0.64646,0.36963,-0.58940,0.71831)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.78474,0.16170,-0.59837,0.24116,0.80966,0.53506,0.57100,-0.56419,0.59637)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95496,0.29667,0.00691,-0.28838,0.92229,0.25733,0.06997,-0.24773,0.96630)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95427,0.25730,-0.15220,-0.08976,0.73225,0.67509,0.28515,-0.63055,0.72187)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85208,0.20194,-0.48288,0.18774,0.74327,0.64211,0.48858,-0.63779,0.59541)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91965,0.37292,0.12317,-0.38391,0.91973,0.08187,-0.08275,-0.12258,0.98900)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95417,0.29798,0.02765,-0.24022,0.70753,0.66460,0.17848,-0.64079,0.74668)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93811,0.26735,-0.22018,-0.00479,0.64567,0.76361,0.34631,-0.71528,0.60698)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.04767,-0.67478,0.73650,0.67489,-0.56529,-0.47429,0.73633,0.47445,0.48239)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91804,0.39409,0.02700,-0.39341,0.91062,0.13108,0.02703,-0.13119,0.99098)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85016,0.06516,0.52251,0.07015,0.96944,-0.23501,-0.52189,0.23644,0.81959)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99903,-0.04272,0.01071,0.04211,0.99775,0.05209,-0.01291,-0.05159,0.99858)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99848,-0.05517,0.00048,0.05506,0.99692,0.05586,-0.00356,-0.05575,0.99844)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99795,-0.06262,-0.01345,0.06291,0.99777,0.02251,0.01201,-0.02331,0.99966)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99645,-0.08014,0.02575,0.07943,0.99646,0.02745,-0.02786,-0.02531,0.99929)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99619,-0.02839,0.08241,0.01777,0.99177,0.12682,-0.08533,-0.12487,0.98850)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98982,0.01012,0.14194,-0.02594,0.99358,0.11008,-0.13992,-0.11264,0.98373)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99835,-0.05527,0.01537,0.05438,0.99710,0.05329,-0.01827,-0.05237,0.99846)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99681,-0.03147,0.07333,0.02160,0.99106,0.13163,-0.07682,-0.12963,0.98858)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99212,-0.00165,0.12529,-0.01474,0.99143,0.12979,-0.12443,-0.13062,0.98359)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99930,-0.03569,0.01114,0.03483,0.99698,0.06945,-0.01359,-0.06901,0.99752)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99754,-0.03513,0.06071,0.02653,0.99021,0.13702,-0.06492,-0.13507,0.98871)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99409,-0.00740,0.10827,-0.00836,0.98948,0.14445,-0.10820,-0.14450,0.98357)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99934,-0.03616,-0.00434,0.03639,0.99603,0.08125,0.00139,-0.08136,0.99668)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99824,-0.05791,0.01250,0.05556,0.98837,0.14158,-0.02056,-0.14064,0.98985)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99739,-0.03255,0.06448,0.02141,0.98582,0.16645,-0.06899,-0.16464,0.98394)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10079,0.02766,0.10451,0.95908,-0.26312,-0.00000,0.26457,0.96437)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00003,0.88829,0.45929,-0.00001,-0.45928,0.88829)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10334,-0.01574,-0.10453,0.98319,-0.14972,0.00001,0.15055,0.98860)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00000,0.00002,0.93570,0.35280,-0.00000,-0.35280,0.93570)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99962,-0.02693,0.00626,0.02693,0.99964,0.00007,-0.00626,0.00010,0.99998)
poses["HumanoidRootPart"].Parent = kf
poses["LowerTorso"].Parent = poses["HumanoidRootPart"]
poses["UpperTorso"].Parent = poses["LowerTorso"]
poses["Head"].Parent = poses["UpperTorso"]
poses["Jaw"].Parent = poses["Head"]
poses["LeftEye"].Parent = poses["Head"]
poses["LeftPupil"].Parent = poses["LeftEye"]
poses["RightEye"].Parent = poses["Head"]
poses["RightPupil"].Parent = poses["RightEye"]
poses["LeftEar"].Parent = poses["Head"]
poses["RightEar"].Parent = poses["Head"]
poses["TopQuill"].Parent = poses["Head"]
poses["MidQuill"].Parent = poses["Head"]
poses["LowQuill"].Parent = poses["Head"]
poses["LeftUpperArm"].Parent = poses["UpperTorso"]
poses["LeftLowerArm"].Parent = poses["LeftUpperArm"]
poses["LeftHand"].Parent = poses["LeftLowerArm"]
poses["LeftThumb1"].Parent = poses["LeftHand"]
poses["LeftThumb2"].Parent = poses["LeftThumb1"]
poses["LeftThumb3"].Parent = poses["LeftThumb2"]
poses["LeftIndex1"].Parent = poses["LeftHand"]
poses["LeftIndex2"].Parent = poses["LeftIndex1"]
poses["LeftIndex3"].Parent = poses["LeftIndex2"]
poses["LeftMiddle1"].Parent = poses["LeftHand"]
poses["LeftMiddle2"].Parent = poses["LeftMiddle1"]
poses["LeftMiddle3"].Parent = poses["LeftMiddle2"]
poses["LeftRing1"].Parent = poses["LeftHand"]
poses["LeftRing2"].Parent = poses["LeftRing1"]
poses["LeftRing3"].Parent = poses["LeftRing2"]
poses["LeftPinky1"].Parent = poses["LeftHand"]
poses["LeftPinky2"].Parent = poses["LeftPinky1"]
poses["LeftPinky3"].Parent = poses["LeftPinky2"]
poses["RightUpperArm"].Parent = poses["UpperTorso"]
poses["RightLowerArm"].Parent = poses["RightUpperArm"]
poses["RightHand"].Parent = poses["RightLowerArm"]
poses["RightThumb1"].Parent = poses["RightHand"]
poses["RightThumb2"].Parent = poses["RightThumb1"]
poses["RightThumb3"].Parent = poses["RightThumb2"]
poses["RightIndex1"].Parent = poses["RightHand"]
poses["RightIndex2"].Parent = poses["RightIndex1"]
poses["RightIndex3"].Parent = poses["RightIndex2"]
poses["RightMiddle1"].Parent = poses["RightHand"]
poses["RightMiddle2"].Parent = poses["RightMiddle1"]
poses["RightMiddle3"].Parent = poses["RightMiddle2"]
poses["RightRing1"].Parent = poses["RightHand"]
poses["RightRing2"].Parent = poses["RightRing1"]
poses["RightRing3"].Parent = poses["RightRing2"]
poses["RightPinky1"].Parent = poses["RightHand"]
poses["RightPinky2"].Parent = poses["RightPinky1"]
poses["RightPinky3"].Parent = poses["RightPinky2"]
poses["LeftUpperLeg"].Parent = poses["LowerTorso"]
poses["LeftLowerLeg"].Parent = poses["LeftUpperLeg"]
poses["LeftFoot"].Parent = poses["LeftLowerLeg"]
poses["RightUpperLeg"].Parent = poses["LowerTorso"]
poses["RightLowerLeg"].Parent = poses["RightUpperLeg"]
poses["RightFoot"].Parent = poses["RightLowerLeg"]
poses["Tail"].Parent = poses["LowerTorso"]
kf.Parent = ks; end

ks.Parent = vs