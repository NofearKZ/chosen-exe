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
do local kf = Instance.new("Keyframe"); kf.Time = 2.1333
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.15747,0.98752,0.00004,-0.98752,0.15747)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99995,0.00262,-0.01003,-0.00369,0.99411,-0.10829,0.00969,0.10832,0.99407)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99996,-0.00517,-0.00775,-0.00005,0.82904,-0.55919,0.00931,0.55917,0.82900)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99995,0.00230,-0.00924,-0.00789,0.74315,-0.66908,0.00533,0.66912,0.74313)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99939,0.03490,-0.00000,-0.03490,0.99939)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,0.00467,-0.00040,-0.00469,0.99618,-0.08715,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,0.00118,-0.00003,-0.00118,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,0.00467,-0.00040,-0.00469,0.99618,-0.08715,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,0.00118,-0.00003,-0.00118,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.10822,0.22142,-0.96908,-0.22144,-0.94503,-0.24061,-0.96921,0.24064,-0.05323)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94474,-0.33070,-0.02308,0.33178,0.93228,0.13479,-0.02313,-0.13454,0.99075)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.58364,-0.60524,0.54133,0.77650,0.22113,-0.59005,0.23741,0.76468,0.59909)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98365,0.16235,-0.07792,-0.12407,0.92460,0.36017,0.13052,-0.34461,0.92963)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90418,0.22145,-0.36527,0.03782,0.81026,0.58485,0.42548,-0.54262,0.72424)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77615,0.12565,-0.61790,0.25135,0.83706,0.48595,0.57828,-0.53248,0.61811)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97568,0.21156,-0.05726,-0.18312,0.93044,0.31742,0.12043,-0.29921,0.94655)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93193,0.25958,-0.25325,-0.04395,0.77402,0.63164,0.35997,-0.57750,0.73273)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.79553,0.15237,-0.58645,0.23030,0.81920,0.52523,0.56045,-0.55290,0.61660)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95706,0.28981,0.00616,-0.28211,0.92634,0.24962,0.06664,-0.24064,0.96832)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95661,0.24926,-0.15088,-0.09030,0.74596,0.65984,0.27702,-0.61758,0.73611)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85949,0.19204,-0.47369,0.17811,0.75614,0.62971,0.47911,-0.62560,0.61569)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92313,0.36525,0.12010,-0.37546,0.92364,0.07699,-0.08280,-0.11616,0.98977)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95652,0.29068,0.02400,-0.23588,0.72251,0.64988,0.17157,-0.62729,0.75965)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94121,0.25815,-0.21790,-0.00875,0.66343,0.74819,0.33771,-0.70229,0.62668)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.01735,-0.56910,0.82211,0.56924,-0.67030,-0.47607,0.82195,0.47624,0.31234)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91842,0.39291,0.03101,-0.39224,0.90807,0.15081,0.03104,-0.15093,0.98805)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.81676,-0.08689,-0.57043,-0.31753,-0.89311,-0.31859,-0.48180,0.44132,-0.75703)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99934,-0.03507,0.00897,0.03466,0.99848,0.04279,-0.01045,-0.04245,0.99904)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99897,-0.04535,0.00062,0.04527,0.99792,0.04592,-0.00270,-0.04584,0.99895)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99861,-0.05150,-0.01095,0.05169,0.99849,0.01856,0.00998,-0.01910,0.99977)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99624,-0.08381,0.02193,0.08368,0.99647,0.00702,-0.02244,-0.00516,0.99973)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99743,-0.02258,0.06803,0.01541,0.99444,0.10422,-0.07000,-0.10290,0.99223)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99312,0.00950,0.11671,-0.02019,0.99566,0.09081,-0.11535,-0.09255,0.98900)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99861,-0.05163,0.01104,0.05115,0.99790,0.03977,-0.01307,-0.03915,0.99915)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99784,-0.02517,0.06060,0.01850,0.99396,0.10817,-0.06296,-0.10682,0.99228)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99467,-0.00015,0.10309,-0.01093,0.99421,0.10692,-0.10251,-0.10748,0.98891)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99966,-0.02235,0.01311,0.02149,0.99782,0.06242,-0.01448,-0.06212,0.99796)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99834,-0.02828,0.05026,0.02247,0.99338,0.11261,-0.05311,-0.11129,0.99237)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99601,-0.00493,0.08913,-0.00572,0.99289,0.11893,-0.08909,-0.11896,0.98889)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99984,-0.01743,0.00516,0.01692,0.99609,0.08667,-0.00665,-0.08657,0.99622)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99881,-0.04748,0.01088,0.04589,0.99214,0.11644,-0.01632,-0.11580,0.99314)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99823,-0.02598,0.05342,0.01845,0.99041,0.13691,-0.05647,-0.13568,0.98914)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10165,0.02430,0.10451,0.96727,-0.23121,-0.00000,0.23249,0.97260)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.90301,0.42962,-0.00001,-0.42961,0.90301)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12508,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10276,-0.01916,-0.10454,0.97769,-0.18220,0.00000,0.18321,0.98308)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.92350,0.38360,-0.00000,-0.38360,0.92350)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99990,-0.01396,0.00324,0.01396,0.99990,0.00002,-0.00324,0.00003,0.99999)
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
do local kf = Instance.new("Keyframe"); kf.Time = 2.4667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.14497,0.98944,0.00004,-0.98944,0.14497)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99981,0.00199,0.01930,0.00022,0.99348,-0.11402,-0.01940,0.11400,0.99329)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99924,0.01807,0.03448,0.00429,0.82912,-0.55905,-0.03869,0.55877,0.82842)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00300,-0.00405,-0.00048,0.74315,-0.66913,0.00502,0.66912,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99908,0.04284,-0.00000,-0.04284,0.99908)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00013,0.00002,0.00013,0.99619,-0.08716,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00003,0.00000,0.00003,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00013,0.00002,0.00013,0.99619,-0.08716,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00003,0.00000,0.00003,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.21425,0.22539,-0.95035,-0.22540,-0.95817,-0.17640,-0.95048,0.17642,0.25605)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95846,-0.28932,-0.01551,0.29026,0.94975,0.10447,-0.01554,-0.10428,0.99455)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.58264,-0.56916,0.58016,0.79464,0.24934,-0.55351,0.17037,0.78348,0.59762)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98365,0.16235,-0.07792,-0.12407,0.92460,0.36017,0.13052,-0.34461,0.92963)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90418,0.22145,-0.36527,0.03782,0.81026,0.58485,0.42548,-0.54262,0.72424)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77615,0.12565,-0.61790,0.25135,0.83706,0.48595,0.57828,-0.53248,0.61811)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97568,0.21156,-0.05726,-0.18312,0.93044,0.31742,0.12043,-0.29921,0.94655)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93193,0.25958,-0.25325,-0.04395,0.77402,0.63164,0.35997,-0.57750,0.73273)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.79553,0.15237,-0.58645,0.23030,0.81920,0.52523,0.56045,-0.55290,0.61660)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95706,0.28981,0.00616,-0.28211,0.92634,0.24962,0.06664,-0.24064,0.96832)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95661,0.24926,-0.15088,-0.09030,0.74596,0.65984,0.27702,-0.61758,0.73611)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85949,0.19204,-0.47369,0.17811,0.75614,0.62971,0.47911,-0.62560,0.61569)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92313,0.36525,0.12010,-0.37546,0.92364,0.07699,-0.08280,-0.11616,0.98977)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95652,0.29068,0.02400,-0.23588,0.72251,0.64988,0.17157,-0.62729,0.75965)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94121,0.25815,-0.21790,-0.00875,0.66343,0.74819,0.33771,-0.70229,0.62668)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.01192,-0.39973,0.91659,0.39990,-0.83820,-0.37078,0.91645,0.37096,0.14987)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93203,0.35971,0.02594,-0.35909,0.92360,0.13891,0.02597,-0.13902,0.98994)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.46263,-0.12597,-0.87756,-0.63954,-0.73295,-0.23192,-0.61403,0.66849,-0.41963)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00012,0.00003,0.00012,1.00000,0.00015,-0.00003,-0.00015,1.00000)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00015,0.00001,0.00015,1.00000,0.00016,-0.00001,-0.00016,1.00000)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00018,-0.00004,0.00018,1.00000,0.00006,0.00004,-0.00006,1.00000)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99473,-0.10246,0.00270,0.10231,0.99100,-0.08633,0.00617,0.08615,0.99626)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00006,0.00024,0.00006,1.00000,0.00035,-0.00024,-0.00035,1.00000)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00005,0.00040,-0.00005,1.00000,0.00031,-0.00040,-0.00031,1.00000)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99931,-0.03558,-0.01035,0.03535,0.99913,-0.02193,0.01112,0.02155,0.99971)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00007,0.00021,0.00007,1.00000,0.00037,-0.00021,-0.00037,1.00000)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00002,0.00035,-0.00002,1.00000,0.00037,-0.00035,-0.00037,1.00000)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99900,0.03882,0.02199,-0.03946,0.99879,0.02944,-0.02082,-0.03028,0.99932)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00009,0.00018,0.00009,1.00000,0.00038,-0.00018,-0.00038,1.00000)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00030,-0.00000,1.00000,0.00041,-0.00030,-0.00041,1.00000)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99639,0.06662,0.05264,-0.07204,0.99146,0.10870,-0.04495,-0.11210,0.99268)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00016,0.00005,0.00016,1.00000,0.00040,-0.00005,-0.00040,1.00000)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00008,0.00019,0.00008,1.00000,0.00047,-0.00019,-0.00047,1.00000)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10278,0.01897,0.10452,0.97802,-0.18044,-0.00000,0.18143,0.98340)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.92419,0.38193,-0.00001,-0.38192,0.92419)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10163,-0.02449,-0.10454,0.96685,-0.23296,0.00000,0.23424,0.97218)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.90223,0.43125,-0.00000,-0.43125,0.90223)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,0.00593,-0.00138,-0.00593,0.99998,0.00001,0.00138,0.00000,1.00000)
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
do local kf = Instance.new("Keyframe"); kf.Time = 2.8000
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.12892,0.99166,0.00004,-0.99166,0.12892)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99915,0.00215,0.04119,0.00228,0.99423,-0.10721,-0.04118,0.10721,0.99338)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99727,0.03382,0.06560,0.00862,0.82936,-0.55865,-0.07330,0.55769,0.82681)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,0.00369,-0.00167,-0.00386,0.74314,-0.66913,-0.00123,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99856,0.05363,-0.00000,-0.05363,0.99856)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00207,0.00019,0.00207,0.99619,-0.08716,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00052,0.00002,0.00052,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00207,0.00019,0.00207,0.99619,-0.08716,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00052,0.00002,0.00052,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.57241,0.23226,-0.78634,-0.23227,-0.96570,-0.11615,-0.78646,0.11616,0.60663)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97646,-0.22190,-0.00975,0.22263,0.96949,0.08647,-0.00977,-0.08631,0.99635)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.58628,-0.54221,0.60191,0.79956,0.26794,-0.53752,0.13017,0.79635,0.59067)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98365,0.16235,-0.07792,-0.12407,0.92460,0.36017,0.13052,-0.34461,0.92963)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90418,0.22145,-0.36527,0.03782,0.81026,0.58485,0.42548,-0.54262,0.72424)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77615,0.12565,-0.61790,0.25135,0.83706,0.48595,0.57828,-0.53248,0.61811)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97568,0.21156,-0.05726,-0.18312,0.93044,0.31742,0.12043,-0.29921,0.94656)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93193,0.25958,-0.25325,-0.04395,0.77402,0.63164,0.35997,-0.57750,0.73273)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.79553,0.15237,-0.58645,0.23030,0.81920,0.52523,0.56045,-0.55290,0.61660)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95706,0.28981,0.00616,-0.28211,0.92634,0.24962,0.06664,-0.24064,0.96832)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95661,0.24926,-0.15088,-0.09030,0.74596,0.65984,0.27702,-0.61758,0.73611)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85949,0.19204,-0.47369,0.17811,0.75614,0.62971,0.47911,-0.62560,0.61569)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92313,0.36525,0.12010,-0.37546,0.92364,0.07699,-0.08280,-0.11616,0.98977)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95652,0.29068,0.02400,-0.23588,0.72251,0.64988,0.17157,-0.62729,0.75965)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94121,0.25815,-0.21790,-0.00875,0.66343,0.74819,0.33771,-0.70229,0.62668)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.11088,-0.28331,0.95263,0.28350,-0.90965,-0.30356,0.95251,0.30373,-0.02055)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94176,0.33354,0.02283,-0.33296,0.93429,0.13262,0.02286,-0.13273,0.99088)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.75828,0.22984,-0.61009,-0.48211,-0.43229,-0.76204,-0.43891,0.87192,-0.21697)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99912,0.04018,-0.01227,-0.04074,0.99796,-0.04923,0.01027,0.04968,0.99871)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99861,0.05252,-0.00332,-0.05263,0.99720,-0.05319,0.00052,0.05329,0.99858)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99813,0.06001,0.01149,-0.05974,0.99797,-0.02222,-0.01280,0.02149,0.99969)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99148,-0.12825,-0.02279,0.12150,0.97359,-0.19328,0.04698,0.18886,0.98088)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99654,0.01719,-0.08136,-0.02686,0.99251,-0.11920,0.07870,0.12097,0.98953)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99074,-0.02441,-0.13357,0.01001,0.99416,-0.10744,0.13542,0.10511,0.98520)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99910,-0.01848,-0.03828,0.01487,0.99558,-0.09272,0.03982,0.09207,0.99496)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99710,0.02083,-0.07322,-0.02981,0.99187,-0.12373,0.07005,0.12556,0.98961)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99283,-0.01370,-0.11877,-0.00121,0.99220,-0.12464,0.11955,0.12389,0.98507)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99345,0.10974,0.03191,-0.10945,0.99394,-0.01050,-0.03287,0.00694,0.99944)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99776,0.02551,-0.06186,-0.03333,0.99109,-0.12893,0.05802,0.13070,0.98972)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99462,-0.00763,-0.10326,-0.00672,0.99042,-0.13790,0.10332,0.13785,0.98505)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98046,0.15940,0.11526,-0.17378,0.97646,0.12781,-0.09217,-0.14534,0.98508)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99840,0.05307,-0.01944,-0.05520,0.98941,-0.13422,0.01211,0.13508,0.99076)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99762,0.02068,-0.06574,-0.03081,0.98709,-0.15716,0.06164,0.15881,0.98538)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10334,0.01569,0.10452,0.98325,-0.14930,-0.00000,0.15012,0.98867)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.93585,0.35239,-0.00001,-0.35239,0.93585)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10080,-0.02770,-0.10454,0.95897,-0.26353,0.00000,0.26499,0.96425)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.88809,0.45968,-0.00000,-0.45968,0.88808)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99961,0.02733,-0.00635,-0.02733,0.99963,0.00010,0.00635,0.00007,0.99998)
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
do local kf = Instance.new("Keyframe"); kf.Time = 3.0333
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.12089,0.99267,0.00004,-0.99267,0.12089)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99870,0.00122,0.05090,0.00401,0.99473,-0.10246,-0.05076,0.10253,0.99343)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99613,0.04623,0.07482,0.00350,0.82920,-0.55894,-0.08788,0.55703,0.82583)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,0.00547,0.00006,-0.00403,0.74313,-0.66914,-0.00370,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99894,0.04605,-0.00000,-0.04605,0.99894)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,-0.00568,0.00050,0.00570,0.99618,-0.08715,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00144,0.00004,0.00144,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,-0.00568,0.00050,0.00570,0.99618,-0.08715,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00144,0.00004,0.00144,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.72567,0.23182,-0.64781,-0.23183,-0.96886,-0.08703,-0.64790,0.08703,0.75671)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98439,-0.18393,-0.00820,0.18452,0.97726,0.08816,-0.00822,-0.08800,0.99622)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.59027,-0.53094,0.60802,0.79906,0.27777,-0.53325,0.11423,0.80056,0.58827)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98365,0.16235,-0.07792,-0.12407,0.92460,0.36017,0.13052,-0.34461,0.92963)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90418,0.22145,-0.36527,0.03782,0.81026,0.58485,0.42548,-0.54262,0.72424)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77615,0.12565,-0.61790,0.25135,0.83706,0.48595,0.57828,-0.53248,0.61811)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97568,0.21156,-0.05726,-0.18312,0.93044,0.31742,0.12043,-0.29921,0.94656)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93193,0.25958,-0.25325,-0.04395,0.77402,0.63164,0.35997,-0.57750,0.73273)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.79553,0.15237,-0.58645,0.23030,0.81920,0.52523,0.56045,-0.55290,0.61660)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95706,0.28981,0.00616,-0.28211,0.92634,0.24962,0.06664,-0.24064,0.96832)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95661,0.24926,-0.15088,-0.09030,0.74596,0.65984,0.27702,-0.61758,0.73611)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85949,0.19204,-0.47369,0.17811,0.75614,0.62971,0.47911,-0.62560,0.61569)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92313,0.36525,0.12010,-0.37546,0.92364,0.07699,-0.08280,-0.11616,0.98977)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95652,0.29068,0.02400,-0.23588,0.72251,0.64988,0.17157,-0.62729,0.75965)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94121,0.25815,-0.21790,-0.00875,0.66343,0.74819,0.33771,-0.70229,0.62668)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.25416,-0.24273,0.93624,0.24294,-0.92092,-0.30475,0.93612,0.30490,-0.17510)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94051,0.33692,0.02481,-0.33634,0.93162,0.14243,0.02483,-0.14254,0.98947)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77466,0.30904,-0.55174,-0.46930,-0.30392,-0.82910,-0.42395,0.90115,-0.09039)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99824,0.05655,-0.01791,-0.05767,0.99592,-0.06935,0.01391,0.07026,0.99743)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99724,0.07409,-0.00551,-0.07430,0.99441,-0.07503,-0.00008,0.07523,0.99717)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99627,0.08478,0.01583,-0.08425,0.99594,-0.03157,-0.01844,0.03012,0.99938)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98953,-0.14021,-0.03408,0.12834,0.96317,-0.23630,0.06596,0.22945,0.97108)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99310,0.02138,-0.11529,-0.04062,0.98508,-0.16726,0.10999,0.17079,0.97915)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98156,-0.03852,-0.18721,0.00986,0.98838,-0.15169,0.19087,0.14705,0.97054)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99864,-0.01202,-0.05064,0.00579,0.99260,-0.12133,0.05173,0.12087,0.99132)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99422,0.02670,-0.10399,-0.04458,0.98380,-0.17363,0.09767,0.17726,0.97930)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98572,-0.02362,-0.16671,-0.00607,0.98448,-0.17540,0.16826,0.17391,0.97028)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98969,0.13865,0.03582,-0.13771,0.99009,-0.02738,-0.03926,0.02216,0.99898)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99554,0.03362,-0.08819,-0.04920,0.98226,-0.18095,0.08054,0.18449,0.97953)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98930,-0.01492,-0.14512,-0.01364,0.98094,-0.19384,0.14525,0.19374,0.97024)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97023,0.19550,0.14296,-0.21462,0.96755,0.13341,-0.11223,-0.16012,0.98070)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99682,0.07407,-0.02950,-0.07833,0.97891,-0.18867,0.01490,0.19038,0.98160)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99527,0.02610,-0.09359,-0.04628,0.97431,-0.22041,0.08544,0.22370,0.97091)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10327,0.01612,0.10452,0.98263,-0.15334,-0.00000,0.15419,0.98804)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.93439,0.35624,-0.00001,-0.35624,0.93440)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12508,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10091,-0.02729,-0.10454,0.96004,-0.25958,0.00000,0.26102,0.96534)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.88997,0.45602,-0.00000,-0.45602,0.88997)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99838,0.05540,-0.01287,-0.05540,0.99846,0.00038,0.01287,0.00033,0.99992)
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
do local kf = Instance.new("Keyframe"); kf.Time = 3.1333
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.11907,0.99289,0.00004,-0.99289,0.11907)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99863,0.00135,0.05237,0.00398,0.99482,-0.10159,-0.05224,0.10166,0.99345)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99602,0.04943,0.07421,0.00052,0.82906,-0.55916,-0.08917,0.55697,0.82573)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,0.00505,0.00241,-0.00214,0.74314,-0.66914,-0.00517,0.66912,0.74313)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99920,0.03997,-0.00000,-0.03997,0.99920)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,-0.00599,0.00053,0.00601,0.99618,-0.08715,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00151,0.00005,0.00152,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,-0.00599,0.00053,0.00601,0.99618,-0.08715,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00151,0.00005,0.00152,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,0.00000,-0.00000,0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.74593,0.23064,-0.62482,-0.23065,-0.96954,-0.08254,-0.62491,0.08255,0.77629)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98547,-0.17809,-0.00802,0.17867,0.97826,0.08908,-0.00804,-0.08892,0.99614)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.59177,-0.52994,0.60743,0.79813,0.27965,-0.53366,0.11294,0.80056,0.58851)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98365,0.16235,-0.07792,-0.12407,0.92460,0.36017,0.13052,-0.34461,0.92963)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90418,0.22145,-0.36527,0.03782,0.81026,0.58485,0.42548,-0.54262,0.72424)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77615,0.12565,-0.61790,0.25135,0.83706,0.48595,0.57828,-0.53248,0.61811)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97568,0.21156,-0.05726,-0.18312,0.93044,0.31742,0.12043,-0.29921,0.94655)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93193,0.25958,-0.25325,-0.04395,0.77402,0.63164,0.35997,-0.57750,0.73273)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.79553,0.15237,-0.58645,0.23030,0.81920,0.52523,0.56045,-0.55290,0.61660)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95706,0.28981,0.00616,-0.28211,0.92634,0.24962,0.06664,-0.24064,0.96832)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95661,0.24926,-0.15088,-0.09030,0.74596,0.65984,0.27702,-0.61758,0.73611)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85949,0.19204,-0.47369,0.17811,0.75614,0.62971,0.47911,-0.62560,0.61569)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92313,0.36525,0.12010,-0.37546,0.92364,0.07699,-0.08280,-0.11616,0.98977)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95652,0.29068,0.02400,-0.23588,0.72251,0.64988,0.17157,-0.62729,0.75965)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94121,0.25815,-0.21790,-0.00875,0.66343,0.74819,0.33771,-0.70229,0.62668)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.27687,-0.23936,0.93065,0.23957,-0.92069,-0.30810,0.93053,0.30826,-0.19758)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94008,0.33811,0.02525,-0.33752,0.93089,0.14439,0.02527,-0.14451,0.98918)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.79766,0.33521,-0.50139,-0.44986,-0.22308,-0.86479,-0.40177,0.91532,-0.02713)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99810,0.05869,-0.01867,-0.05989,0.99561,-0.07198,0.01436,0.07296,0.99723)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99702,0.07691,-0.00583,-0.07713,0.99397,-0.07788,-0.00020,0.07810,0.99695)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99598,0.08802,0.01638,-0.08745,0.99563,-0.03280,-0.01920,0.03124,0.99933)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98925,-0.14184,-0.03559,0.12919,0.96167,-0.24188,0.06853,0.23469,0.96965)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99257,0.02180,-0.11974,-0.04254,0.98392,-0.17349,0.11403,0.17729,0.97753)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98013,-0.04054,-0.19414,0.00965,0.98748,-0.15746,0.19809,0.15246,0.96826)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99857,-0.01119,-0.05230,0.00457,0.99214,-0.12504,0.05329,0.12463,0.99077)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99377,0.02735,-0.10804,-0.04662,0.98254,-0.18009,0.10122,0.18401,0.97770)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98462,-0.02510,-0.17291,-0.00689,0.98328,-0.18199,0.17459,0.18039,0.96798)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98914,0.14242,0.03632,-0.14138,0.98951,-0.02960,-0.04015,0.02415,0.99890)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99519,0.03457,-0.09166,-0.05137,0.98088,-0.18770,0.08342,0.19150,0.97794)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98847,-0.01605,-0.15055,-0.01472,0.97946,-0.20109,0.15068,0.20099,0.96793)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96873,0.20013,0.14666,-0.21991,0.96627,0.13404,-0.11488,-0.16210,0.98006)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99657,0.07678,-0.03090,-0.08136,0.97727,-0.19574,0.01517,0.19758,0.98017)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99490,0.02667,-0.09726,-0.04841,0.97232,-0.22860,0.08847,0.23214,0.96865)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10313,0.01701,0.10452,0.98128,-0.16178,-0.00000,0.16268,0.98668)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.93130,0.36426,-0.00001,-0.36425,0.93130)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99176)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10114,-0.02642,-0.10454,0.96224,-0.25132,0.00000,0.25271,0.96754)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.89386,0.44836,-0.00000,-0.44835,0.89386)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99810,0.06003,-0.01394,-0.06003,0.99820,0.00044,0.01395,0.00039,0.99990)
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
do local kf = Instance.new("Keyframe"); kf.Time = 3.2333
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.11841,0.99297,0.00004,-0.99297,0.11841)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99862,0.00199,0.05240,0.00332,0.99487,-0.10112,-0.05234,0.10115,0.99349)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99610,0.05104,0.07201,-0.00204,0.82893,-0.55934,-0.08824,0.55701,0.82580)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,0.00454,0.00549,0.00030,0.74315,-0.66913,-0.00712,0.66911,0.74313)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99939,0.03490,-0.00000,-0.03490,0.99939)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00529,0.00047,0.00531,0.99618,-0.08715,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00134,0.00004,0.00134,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00529,0.00047,0.00531,0.99618,-0.08715,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00134,0.00004,0.00134,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000,-0.00000,-0.00000,0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.74599,0.22920,-0.62527,-0.22921,-0.96992,-0.08208,-0.62536,0.08209,0.77597)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98552,-0.17784,-0.00801,0.17842,0.97830,0.08906,-0.00803,-0.08890,0.99614)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.59296,-0.53072,0.60559,0.79707,0.28023,-0.53494,0.11419,0.79985,0.58925)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98365,0.16235,-0.07792,-0.12407,0.92460,0.36017,0.13052,-0.34461,0.92963)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90418,0.22145,-0.36527,0.03782,0.81026,0.58485,0.42548,-0.54262,0.72424)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77615,0.12565,-0.61790,0.25135,0.83706,0.48595,0.57828,-0.53248,0.61811)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97568,0.21156,-0.05726,-0.18312,0.93044,0.31742,0.12043,-0.29921,0.94655)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93193,0.25958,-0.25325,-0.04395,0.77402,0.63164,0.35997,-0.57750,0.73273)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.79553,0.15237,-0.58645,0.23030,0.81920,0.52523,0.56045,-0.55290,0.61660)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95706,0.28981,0.00616,-0.28211,0.92634,0.24962,0.06664,-0.24064,0.96832)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95661,0.24926,-0.15088,-0.09030,0.74596,0.65984,0.27702,-0.61758,0.73611)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85949,0.19204,-0.47369,0.17811,0.75614,0.62971,0.47911,-0.62560,0.61569)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92313,0.36525,0.12010,-0.37546,0.92364,0.07699,-0.08280,-0.11616,0.98977)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95652,0.29068,0.02400,-0.23588,0.72251,0.64988,0.17157,-0.62729,0.75965)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94121,0.25815,-0.21790,-0.00875,0.66343,0.74819,0.33771,-0.70229,0.62668)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.26267,-0.24300,0.93381,0.24321,-0.91983,-0.30781,0.93370,0.30797,-0.18253)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94066,0.33651,0.02482,-0.33593,0.93173,0.14266,0.02484,-0.14277,0.98944)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.59200,0.66111,-0.46093,-0.71582,0.16845,-0.67769,-0.37041,0.73109,0.57296)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98383,-0.17814,0.01851,0.17513,0.97849,0.10901,-0.03753,-0.10401,0.99387)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98185,-0.18932,-0.01145,0.18797,0.96329,0.19169,-0.02526,-0.19036,0.98139)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97550,-0.21371,-0.05228,0.21719,0.97333,0.07386,0.03510,-0.08340,0.99590)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95513,-0.28067,0.09457,0.27213,0.95767,0.09382,-0.11690,-0.06387,0.99109)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95537,-0.13875,0.26082,0.01423,0.90343,0.42850,-0.29508,-0.40566,0.86508)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.88167,-0.03327,0.47070,-0.15072,0.92540,0.34772,-0.44716,-0.37752,0.81088)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97956,-0.19623,0.04417,0.18514,0.96546,0.18332,-0.07862,-0.17139,0.98206)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96260,-0.14580,0.22836,0.03009,0.89519,0.44467,-0.26926,-0.42117,0.86609)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90836,-0.07399,0.41159,-0.11661,0.90037,0.41922,-0.40160,-0.42880,0.80923)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99240,-0.12065,0.02401,0.11125,0.96354,0.24333,-0.05250,-0.23881,0.96965)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97112,-0.15259,0.18343,0.05177,0.88521,0.46229,-0.23291,-0.43944,0.86755)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93133,-0.09010,0.35287,-0.09323,0.87765,0.47015,-0.35205,-0.47076,0.80898)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99339,-0.10867,-0.03707,0.11474,0.95111,0.28674,0.00410,-0.28910,0.95729)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97940,-0.20178,0.00755,0.17427,0.86355,0.47319,-0.10200,-0.46213,0.88093)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96963,-0.15261,0.19114,0.02309,0.83508,0.54964,-0.24350,-0.52854,0.81324)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10292,0.01824,0.10452,0.97928,-0.17348,-0.00000,0.17444,0.98467)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.92689,0.37534,-0.00001,-0.37534,0.92689)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99176)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10145,-0.02521,-0.10454,0.96517,-0.23983,0.00000,0.24115,0.97049)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.89914,0.43766,-0.00000,-0.43766,0.89914)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99838,0.05545,-0.01288,-0.05545,0.99846,0.00038,0.01288,0.00033,0.99992)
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
do local kf = Instance.new("Keyframe"); kf.Time = 3.3667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.11937,0.99285,0.00004,-0.99285,0.11937)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99863,0.00346,0.05225,0.00182,0.99493,-0.10054,-0.05234,0.10050,0.99356)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99611,0.05283,0.07049,-0.00436,0.82881,-0.55951,-0.08798,0.55703,0.82582)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99995,0.00419,0.00953,0.00326,0.74316,-0.66910,-0.00989,0.66910,0.74311)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99939,0.03490,-0.00000,-0.03490,0.99939)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00365,0.00032,0.00366,0.99619,-0.08716,-0.00000,0.08716,0.99619)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00092,0.00003,0.00092,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00365,0.00032,0.00366,0.99619,-0.08716,-0.00000,0.08716,0.99619)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72000,-0.00092,0.00003,0.00092,0.71966,-0.02199,-0.00000,0.02199,0.71966)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000,0.00000,0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.74130,0.22966,-0.63066,-0.22967,-0.96972,-0.08318,-0.63076,0.08318,0.77148)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98516,-0.17979,-0.00804,0.18037,0.97800,0.08848,-0.00806,-0.08831,0.99619)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.59341,-0.53182,0.60418,0.79672,0.28155,-0.53477,0.11429,0.79865,0.59084)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98365,0.16235,-0.07792,-0.12407,0.92460,0.36017,0.13052,-0.34461,0.92963)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90418,0.22145,-0.36527,0.03782,0.81026,0.58485,0.42548,-0.54262,0.72424)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77615,0.12565,-0.61790,0.25135,0.83706,0.48595,0.57828,-0.53248,0.61811)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97568,0.21156,-0.05726,-0.18312,0.93044,0.31742,0.12043,-0.29921,0.94655)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93193,0.25958,-0.25325,-0.04395,0.77402,0.63164,0.35997,-0.57750,0.73273)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.79553,0.15237,-0.58645,0.23030,0.81920,0.52523,0.56045,-0.55290,0.61660)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95706,0.28981,0.00616,-0.28211,0.92634,0.24962,0.06664,-0.24064,0.96832)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95661,0.24926,-0.15088,-0.09030,0.74596,0.65984,0.27702,-0.61758,0.73611)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85949,0.19204,-0.47369,0.17811,0.75614,0.62971,0.47911,-0.62560,0.61569)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92313,0.36525,0.12010,-0.37546,0.92364,0.07699,-0.08280,-0.11616,0.98977)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95652,0.29068,0.02400,-0.23588,0.72251,0.64988,0.17157,-0.62729,0.75965)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94121,0.25815,-0.21790,-0.00875,0.66343,0.74819,0.33771,-0.70229,0.62668)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.24784,-0.24903,0.93627,0.24924,-0.91746,-0.31004,0.93616,0.31020,-0.16533)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94102,0.33550,0.02454,-0.33493,0.93227,0.14152,0.02456,-0.14163,0.98961)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.58681,0.66302,-0.46481,-0.71922,0.16297,-0.67543,-0.37209,0.73061,0.57248)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96299,-0.26813,0.02744,0.25866,0.94797,0.18559,-0.07577,-0.17163,0.98224)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95680,-0.28886,-0.03318,0.28566,0.91261,0.29246,-0.05420,-0.28930,0.95570)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94156,-0.32535,-0.08730,0.33366,0.93639,0.10887,0.04633,-0.13164,0.99021)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92868,-0.35005,0.12255,0.31745,0.92109,0.22542,-0.19179,-0.17043,0.96652)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.89635,-0.25530,0.36248,-0.03388,0.77574,0.63015,-0.44206,-0.57711,0.68667)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72884,-0.12820,0.67258,-0.29342,0.82906,0.47599,-0.61864,-0.54426,0.56663)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95949,-0.27489,0.06183,0.24423,0.92084,0.30396,-0.14049,-0.27654,0.95068)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91314,-0.26163,0.31261,-0.00707,0.75659,0.65385,-0.40759,-0.59926,0.68903)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.79000,-0.18841,0.58344,-0.24837,0.77169,0.58550,-0.56055,-0.60746,0.56284)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97565,-0.21930,0.00418,0.20440,0.91595,0.34534,-0.07956,-0.33608,0.93847)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93293,-0.26495,0.24383,0.03082,0.73343,0.67907,-0.35875,-0.62600,0.69240)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.84263,-0.20785,0.49676,-0.21225,0.71962,0.66113,-0.49490,-0.66252,0.56227)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96880,-0.22192,-0.11035,0.24643,0.90993,0.33361,0.02638,-0.35040,0.93623)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95216,-0.30408,-0.03040,0.24018,0.68312,0.68969,-0.18895,-0.66399,0.72347)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93040,-0.27199,0.24572,-0.02482,0.62209,0.78255,-0.36571,-0.73419,0.57204)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10254,0.02025,0.10452,0.97569,-0.19261,-0.00000,0.19368,0.98107)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.91936,0.39341,-0.00001,-0.39341,0.91936)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10192,-0.02322,-0.10454,0.96968,-0.22089,0.00000,0.22211,0.97502)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.90754,0.41998,-0.00000,-0.41998,0.90753)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99936,0.03484,-0.00809,-0.03484,0.99939,0.00016,0.00809,0.00013,0.99997)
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
do local kf = Instance.new("Keyframe"); kf.Time = 3.6333
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.12703,0.99190,0.00004,-0.99190,0.12703)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99949,0.00165,0.03174,0.00150,0.99508,-0.09903,-0.03175,0.09903,0.99458)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99855,0.03282,0.04270,-0.00333,0.82893,-0.55934,-0.05375,0.55839,0.82784)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99993,0.00251,0.01131,0.00570,0.74317,-0.66908,-0.01008,0.66910,0.74311)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99939,0.03490,-0.00000,-0.03490,0.99939)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94978,-0.31263,0.01364,0.31293,0.94887,-0.04143,0.00001,0.04362,0.99905)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.75068,-0.08396,0.00128,0.08397,0.75059,-0.01146,0.00000,0.01153,0.75527)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94978,-0.31263,0.01364,0.31293,0.94887,-0.04143,0.00001,0.04362,0.99905)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.75068,-0.08396,0.00128,0.08397,0.75059,-0.01146,0.00000,0.01153,0.75527)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000,-0.00000,0.00000,0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.32367,0.22614,-0.91868,-0.22615,-0.96137,-0.15695,-0.91881,0.15697,0.36225)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96457,-0.26853,-0.01307,0.26941,0.95680,0.09518,-0.01310,-0.09500,0.99552)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.58196,-0.57597,0.57409,0.79845,0.27093,-0.53766,0.15413,0.77123,0.61762)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98365,0.16235,-0.07792,-0.12407,0.92460,0.36017,0.13052,-0.34461,0.92963)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90418,0.22145,-0.36527,0.03782,0.81026,0.58485,0.42548,-0.54262,0.72424)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77615,0.12565,-0.61790,0.25135,0.83706,0.48595,0.57828,-0.53248,0.61811)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97568,0.21156,-0.05726,-0.18312,0.93044,0.31742,0.12043,-0.29921,0.94656)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93193,0.25958,-0.25325,-0.04395,0.77402,0.63164,0.35997,-0.57750,0.73273)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.79553,0.15237,-0.58645,0.23030,0.81920,0.52523,0.56045,-0.55290,0.61660)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95706,0.28981,0.00616,-0.28211,0.92634,0.24962,0.06664,-0.24064,0.96832)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95661,0.24926,-0.15088,-0.09030,0.74596,0.65984,0.27702,-0.61758,0.73611)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85949,0.19204,-0.47369,0.17811,0.75614,0.62971,0.47911,-0.62560,0.61569)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92313,0.36525,0.12010,-0.37546,0.92364,0.07699,-0.08280,-0.11616,0.98977)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95652,0.29068,0.02400,-0.23588,0.72251,0.64988,0.17157,-0.62729,0.75965)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94121,0.25815,-0.21790,-0.00875,0.66343,0.74819,0.33771,-0.70229,0.62668)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.23930,-0.23672,0.94168,0.23693,-0.92626,-0.29308,0.94156,0.29325,-0.16558)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93971,0.33913,0.02530,-0.33855,0.93054,0.14422,0.02533,-0.14434,0.98920)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.57972,0.65209,-0.48856,-0.75260,0.19865,-0.62783,-0.31237,0.73162,0.60592)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96676,-0.25434,0.02610,0.24653,0.95436,0.16859,-0.06779,-0.15656,0.98534)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96182,-0.27218,-0.02871,0.26936,0.92277,0.27558,-0.04852,-0.27279,0.96085)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94837,-0.30664,-0.08102,0.31399,0.94380,0.10320,0.04482,-0.12331,0.99136)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93501,-0.33453,0.11769,0.30652,0.92926,0.20622,-0.17835,-0.15674,0.97140)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90793,-0.23387,0.34780,-0.02298,0.80081,0.59848,-0.41849,-0.55137,0.72170)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.75850,-0.10860,0.64257,-0.26690,0.84776,0.45834,-0.59452,-0.51914,0.61403)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96373,-0.26008,0.05982,0.23330,0.92988,0.28440,-0.12959,-0.26013,0.95684)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92285,-0.24056,0.30080,0.00190,0.78380,0.62101,-0.38516,-0.57252,0.72379)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.81297,-0.16578,0.55821,-0.22322,0.79666,0.56170,-0.53782,-0.58125,0.61065)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97890,-0.20419,0.00761,0.19053,0.92561,0.32701,-0.07381,-0.31867,0.94499)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94043,-0.24483,0.23593,0.03688,0.76323,0.64507,-0.33800,-0.59794,0.72679)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85984,-0.18497,0.47587,-0.18918,0.75029,0.63346,-0.47421,-0.63470,0.61015)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97355,-0.20607,-0.09872,0.22719,0.91914,0.32182,0.02443,-0.33574,0.94164)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95751,-0.28757,-0.02191,0.23081,0.71855,0.65607,-0.17292,-0.63324,0.75439)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93801,-0.25058,0.23947,-0.01377,0.66342,0.74811,-0.34633,-0.70504,0.61885)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10160,0.02453,0.10451,0.96675,-0.23340,-0.00000,0.23469,0.97207)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.90204,0.43166,-0.00001,-0.43166,0.90204)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10281,-0.01892,-0.10454,0.97810,-0.17999,0.00000,0.18098,0.98349)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.92437,0.38151,-0.00000,-0.38151,0.92437)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99969,-0.02443,0.00568,0.02443,0.99970,0.00006,-0.00568,0.00008,0.99998)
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
do local kf = Instance.new("Keyframe"); kf.Time = 3.9667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.14279,0.98975,0.00004,-0.98975,0.14279)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99942,-0.03397,0.00348,0.03414,0.99421,-0.10192,-0.00000,0.10198,0.99479)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99675,-0.07946,0.01289,0.07304,0.82544,-0.55974,0.03383,0.55887,0.82857)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98933,-0.12604,0.07303,0.14247,0.73266,-0.66551,0.03038,0.66882,0.74281)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99939,0.03490,-0.00000,-0.03490,0.99939)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97250,0.23290,0.00001,-0.23290,0.97250,-0.00000,-0.00001,-0.00000,1.00000)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98322,0.08107,0.00000,-0.08107,0.98322,-0.00000,-0.00000,-0.00000,0.98656)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97250,0.23290,0.00001,-0.23290,0.97250,-0.00000,-0.00001,-0.00000,1.00000)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98322,0.08107,0.00000,-0.08107,0.98322,-0.00000,-0.00000,-0.00000,0.98656)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99988,-0.00768,-0.01348,0.00732,0.99963,-0.02607,0.01368,0.02597,0.99957)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99978,0.02010,-0.00609,-0.02008,0.99979,0.00300,0.00615,-0.00288,0.99998)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99948,0.00686,0.03139,-0.00646,0.99990,-0.01295,-0.03147,0.01274,0.99942)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99967,0.00993,0.02371,-0.00973,0.99991,-0.00868,-0.02379,0.00845,0.99968)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99985,0.01183,0.01240,-0.01177,0.99992,-0.00543,-0.01246,0.00528,0.99991)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.47454,0.26062,-0.84071,-0.26065,-0.87074,-0.41697,-0.84083,0.41702,-0.34521)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93097,-0.36634,-0.03656,0.36753,0.90900,0.19040,-0.03663,-0.19005,0.98117)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.48984,-0.72078,0.49043,0.85638,0.29254,-0.42547,0.16319,0.62837,0.76064)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98890,0.12919,-0.07336,-0.09862,0.94012,0.32626,0.11111,-0.31540,0.94243)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92572,0.18280,-0.33110,0.01818,0.85291,0.52173,0.37778,-0.48900,0.78624)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.82567,0.08990,-0.55695,0.20371,0.87310,0.44293,0.52610,-0.47917,0.70258)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97962,0.19282,-0.05632,-0.16813,0.94047,0.29540,0.10993,-0.27990,0.95371)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94148,0.23499,-0.24164,-0.04964,0.80575,0.59019,0.33338,-0.54365,0.77025)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.82372,0.12818,-0.55232,0.20172,0.84413,0.49674,0.52991,-0.52060,0.66946)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95609,0.29301,0.00650,-0.28504,0.92446,0.25322,0.06819,-0.24396,0.96739)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95552,0.25301,-0.15152,-0.09007,0.73959,0.66699,0.28082,-0.62368,0.72950)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85605,0.19664,-0.47802,0.18258,0.75016,0.63555,0.48357,-0.63134,0.60627)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91102,0.39110,0.13068,-0.40404,0.90996,0.09344,-0.08237,-0.13793,0.98701)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94834,0.31508,0.03700,-0.24997,0.67033,0.69870,0.19535,-0.67185,0.71446)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93043,0.28953,-0.22465,0.00559,0.60174,0.79868,0.36642,-0.74436,0.55826)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.89273,-0.08107,0.44319,0.08129,-0.93853,-0.33549,0.44311,0.33553,-0.83133)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92329,0.37795,0.05910,-0.37729,0.87879,0.29408,0.05911,-0.29432,0.95393)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.54353,0.70416,-0.45684,-0.82490,0.34724,-0.44611,-0.15551,0.61929,0.76959)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96719,-0.25271,0.02592,0.24509,0.95508,0.16658,-0.06686,-0.15477,0.98569)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96239,-0.27020,-0.02820,0.26742,0.92393,0.27357,-0.04787,-0.27082,0.96144)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94915,-0.30442,-0.08029,0.31165,0.94465,0.10252,0.04463,-0.12233,0.99149)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93569,-0.33281,0.11713,0.30529,0.93013,0.20409,-0.17687,-0.15521,0.97192)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90918,-0.23153,0.34610,-0.02184,0.80351,0.59489,-0.41583,-0.54842,0.72548)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.76170,-0.10651,0.63911,-0.26400,0.84978,0.45626,-0.59171,-0.51626,0.61915)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95856,-0.27802,0.06221,0.24651,0.91886,0.30808,-0.14282,-0.27998,0.94932)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91103,-0.26614,0.31496,-0.00910,0.75067,0.66062,-0.41225,-0.60470,0.68146)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.78502,-0.19334,0.58853,-0.25380,0.76627,0.59027,-0.56509,-0.61274,0.55246)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97281,-0.23161,0.00114,0.21565,0.90759,0.36023,-0.08447,-0.35020,0.93286)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92651,-0.28164,0.24952,0.02511,0.70792,0.70584,-0.37543,-0.64770,0.66297)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.82798,-0.22734,0.51261,-0.23187,0.69352,0.68210,-0.51057,-0.68362,0.52152)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96685,-0.22801,-0.11493,0.25389,0.90621,0.33812,0.02706,-0.35609,0.93406)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95001,-0.31036,-0.03392,0.24359,0.66889,0.70233,-0.19529,-0.67547,0.71105)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92735,-0.28039,0.24779,-0.02941,0.60554,0.79526,-0.37303,-0.74479,0.55330)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10077,0.02771,0.10451,0.95894,-0.26364,-0.00000,0.26510,0.96422)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00003,0.88804,0.45977,-0.00001,-0.45977,0.88804)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10335,-0.01569,-0.10453,0.98327,-0.14919,0.00001,0.15001,0.98869)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00000,0.00002,0.93589,0.35230,-0.00000,-0.35229,0.93589)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99892,-0.04520,0.01050,0.04520,0.99898,0.00022,-0.01050,0.00026,0.99994)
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
do local kf = Instance.new("Keyframe"); kf.Time = 4.3000
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.15632,0.98771,0.00004,-0.98771,0.15632)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99903,-0.04368,0.00466,0.04392,0.99339,-0.10602,-0.00000,0.10612,0.99435)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99213,-0.12334,0.02179,0.11429,0.82032,-0.56038,0.05124,0.55845,0.82795)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92235,-0.33148,0.19845,0.37791,0.66730,-0.64179,0.08032,0.66696,0.74076)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99939,0.03490,-0.00000,-0.03490,0.99939)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00292,0.00000,-0.00292,1.00000,0.00000,-0.00000,-0.00000,1.00000)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.06000,0.00108,0.00000,-0.00108,1.06000,0.00000,-0.00000,-0.00000,1.06000)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00292,0.00000,-0.00292,1.00000,0.00000,-0.00000,-0.00000,1.00000)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.06000,0.00108,0.00000,-0.00108,1.06000,0.00000,-0.00000,-0.00000,1.06000)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99530,-0.05621,-0.07888,0.04121,0.98274,-0.18033,0.08765,0.17623,0.98044)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99004,0.13610,-0.03590,-0.13528,0.99051,0.02440,0.03888,-0.01930,0.99906)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97663,0.06125,0.20600,-0.04320,0.99491,-0.09102,-0.21053,0.08000,0.97431)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98502,0.07435,0.15556,-0.06525,0.99589,-0.06283,-0.15959,0.05174,0.98583)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99334,0.08212,0.08089,-0.07914,0.99609,-0.03930,-0.08380,0.03263,0.99595)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.50451,0.28383,-0.81537,-0.28386,-0.83742,-0.46705,-0.81548,0.46710,-0.34187)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93020,-0.36813,-0.03819,0.36933,0.90673,0.19766,-0.03826,-0.19729,0.97967)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.46412,-0.74039,0.48620,0.87506,0.29829,-0.38114,0.13716,0.60232,0.78642)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98316,0.16516,-0.07825,-0.12619,0.92319,0.36303,0.13219,-0.34704,0.92849)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90225,0.22483,-0.36797,0.03966,0.80643,0.58999,0.42940,-0.54691,0.71869)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77174,0.12890,-0.62274,0.25554,0.83385,0.48928,0.58234,-0.53673,0.61058)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96943,0.23844,-0.05784,-0.20416,0.91467,0.34885,0.13609,-0.32638,0.93539)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91713,0.29570,-0.26728,-0.03320,0.72489,0.68807,0.39721,-0.62216,0.67463)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.75223,0.19005,-0.63090,0.27365,0.78091,0.56150,0.59940,-0.59503,0.53541)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94525,0.32617,0.01082,-0.31509,0.90350,0.29052,0.08498,-0.27803,0.95681)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94353,0.29230,-0.15591,-0.08542,0.66937,0.73799,0.32008,-0.68300,0.65656)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.81832,0.24695,-0.51901,0.23167,0.68467,0.69106,0.52601,-0.68575,0.50306)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90912,0.39495,0.13232,-0.40832,0.90779,0.09589,-0.08224,-0.14121,0.98656)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94706,0.31867,0.03910,-0.25194,0.66214,0.70576,0.19901,-0.67825,0.70737)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92875,0.29429,-0.22542,0.00796,0.59211,0.80583,0.37062,-0.75019,0.54758)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99490,-0.01775,0.09897,0.01796,-0.93703,-0.34878,0.09892,0.34878,-0.93201)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93365,0.35007,0.06698,-0.34946,0.86671,0.35750,0.06698,-0.35780,0.93149)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.54159,0.71567,-0.44099,-0.83052,0.37420,-0.41262,-0.13029,0.58970,0.79703)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96719,-0.25271,0.02592,0.24509,0.95508,0.16658,-0.06686,-0.15477,0.98569)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96239,-0.27020,-0.02820,0.26742,0.92393,0.27357,-0.04787,-0.27082,0.96144)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94915,-0.30442,-0.08029,0.31165,0.94465,0.10252,0.04463,-0.12233,0.99149)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92090,-0.36824,0.12783,0.32983,0.91090,0.24791,-0.20773,-0.18614,0.96031)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.88206,-0.28105,0.37814,-0.04799,0.74482,0.66554,-0.46870,-0.60518,0.64348)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.69250,-0.15275,0.70506,-0.32536,0.80616,0.49422,-0.64389,-0.57164,0.50856)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95631,-0.28547,0.06307,0.25189,0.91405,0.31789,-0.14840,-0.28812,0.94603)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90591,-0.27695,0.32036,-0.01412,0.73633,0.67648,-0.42324,-0.61735,0.66314)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77298,-0.20528,0.60030,-0.26690,0.75319,0.60123,-0.57555,-0.62496,0.52741)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97803,-0.20834,0.00670,0.19435,0.92302,0.33205,-0.07536,-0.32346,0.94324)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93841,-0.25032,0.23820,0.03532,0.75521,0.65453,-0.34372,-0.60580,0.71753)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85520,-0.19114,0.48177,-0.19540,0.74202,0.64126,-0.48005,-0.64255,0.59723)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97945,-0.18382,-0.08303,0.20058,0.93097,0.30507,0.02122,-0.31546,0.94870)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96444,-0.26405,-0.01153,0.21655,0.76444,0.60724,-0.15154,-0.58813,0.79444)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94794,-0.22159,0.22870,-0.00041,0.71733,0.69673,-0.31845,-0.66056,0.67990)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10113,0.02638,0.10451,0.96232,-0.25102,-0.00000,0.25241,0.96762)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.89400,0.44807,-0.00001,-0.44806,0.89400)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10314,-0.01704,-0.10454,0.98122,-0.16209,0.00000,0.16299,0.98663)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00000,0.00002,0.93118,0.36456,-0.00000,-0.36456,0.93118)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99940,-0.03364,0.00781,0.03364,0.99943,0.00012,-0.00781,0.00015,0.99997)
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
do local kf = Instance.new("Keyframe"); kf.Time = 4.6333
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.15945,0.98721,0.00004,-0.98721,0.15945)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99926,-0.03826,0.00398,0.03847,0.99390,-0.10332,-0.00000,0.10340,0.99464)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99145,-0.12774,0.02678,0.12073,0.81961,-0.56006,0.04959,0.55850,0.82802)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93339,-0.29650,0.20217,0.35515,0.68232,-0.63899,0.05151,0.66823,0.74217)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00000,0.00000,0.99882,0.04849,-0.00000,-0.04849,0.99882)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99980,-0.02017,-0.00023,0.02017,0.99973,0.01143,0.00000,-0.01144,0.99993)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99445,-0.00702,-0.00003,0.00702,0.99444,0.00398,0.00000,-0.00398,0.99447)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99980,-0.02017,-0.00023,0.02017,0.99973,0.01143,0.00000,-0.01144,0.99993)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99445,-0.00702,-0.00003,0.00702,0.99444,0.00398,0.00000,-0.00398,0.99447)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99259,-0.05755,-0.10705,0.02977,0.96908,-0.24492,0.11784,0.23992,0.96362)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98713,0.15639,-0.03348,-0.15602,0.98766,0.01355,0.03519,-0.00815,0.99935)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96449,0.08039,0.25158,-0.05309,0.99212,-0.11349,-0.25872,0.09611,0.96116)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97723,0.09409,0.19020,-0.08031,0.99364,-0.07893,-0.19642,0.06186,0.97857)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98986,0.10205,0.09884,-0.09755,0.99401,-0.04937,-0.10329,0.03923,0.99388)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.50185,0.28495,-0.81662,-0.28498,-0.83701,-0.46711,-0.81673,0.46716,-0.33879)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93023,-0.36806,-0.03811,0.36925,0.90684,0.19731,-0.03818,-0.19695,0.97975)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.46324,-0.74042,0.48701,0.87572,0.29817,-0.37973,0.13594,0.60235,0.78660)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97593,0.20217,-0.08178,-0.15357,0.90333,0.40050,0.15485,-0.37830,0.91264)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.87531,0.27083,-0.40062,0.06656,0.75309,0.65454,0.47897,-0.59959,0.64116)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.71059,0.17479,-0.68155,0.31265,0.78934,0.52839,0.63034,-0.58855,0.50625)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96922,0.23928,-0.05784,-0.20481,0.91415,0.34983,0.13659,-0.32721,0.93503)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91665,0.29684,-0.26766,-0.03282,0.72330,0.68976,0.39834,-0.62347,0.67275)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.75083,0.19127,-0.63219,0.27503,0.77968,0.56254,0.60051,-0.59626,0.53279)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95590,0.29363,0.00657,-0.28561,0.92410,0.25392,0.06849,-0.24460,0.96720)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95531,0.25374,-0.15164,-0.09002,0.73836,0.66837,0.28155,-0.62485,0.72822)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85538,0.19753,-0.47885,0.18345,0.74900,0.63667,0.48443,-0.63244,0.60444)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93381,0.34028,0.11052,-0.34811,0.93546,0.06110,-0.08259,-0.09553,0.99199)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96370,0.26664,0.01331,-0.22089,0.76836,0.60069,0.14994,-0.58183,0.79937)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95076,0.22893,-0.20894,-0.02002,0.71808,0.69568,0.30930,-0.65723,0.68730)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99498,-0.01768,0.09818,0.01788,-0.93657,-0.35000,0.09813,0.35000,-0.93163)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93372,0.34988,0.06699,-0.34927,0.86668,0.35773,0.06699,-0.35804,0.93139)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.54115,0.71637,-0.44040,-0.83064,0.37351,-0.41300,-0.13138,0.58928,0.79716)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96719,-0.25271,0.02592,0.24509,0.95508,0.16658,-0.06686,-0.15477,0.98569)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96239,-0.27020,-0.02820,0.26742,0.92393,0.27357,-0.04787,-0.27082,0.96144)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94915,-0.30442,-0.08029,0.31165,0.94465,0.10252,0.04463,-0.12233,0.99149)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93283,-0.33996,0.11942,0.31038,0.92646,0.21293,-0.18303,-0.16156,0.96974)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90395,-0.24130,0.35307,-0.02667,0.79219,0.60970,-0.42681,-0.56055,0.70966)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.74828,-0.11531,0.65329,-0.27608,0.84132,0.46472,-0.60321,-0.52810,0.59770)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96896,-0.24062,0.05670,0.21853,0.94094,0.25859,-0.11557,-0.23818,0.96432)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93486,-0.21358,0.28359,0.01207,0.81746,0.57586,-0.35481,-0.53493,0.76678)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.84156,-0.13785,0.52227,-0.19169,0.82775,0.52735,-0.50500,-0.54391,0.67018)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98560,-0.16850,0.01443,0.15756,0.94592,0.28357,-0.06144,-0.27721,0.95884)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95644,-0.19913,0.21348,0.04707,0.82687,0.56041,-0.28811,-0.52595,0.80023)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.89694,-0.13570,0.42082,-0.13942,0.81638,0.56042,-0.41959,-0.56134,0.71333)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98249,-0.17088,-0.07424,0.18533,0.93728,0.29524,0.01913,-0.30383,0.95253)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96816,-0.25024,-0.00629,0.20772,0.78911,0.57808,-0.13970,-0.56097,0.81596)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95331,-0.20535,0.22144,0.00623,0.74647,0.66539,-0.30194,-0.63295,0.71289)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10228,0.02153,0.10452,0.97320,-0.20481,-0.00000,0.20595,0.97856)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.91436,0.40490,-0.00001,-0.40489,0.91437)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10221,-0.02194,-0.10454,0.97237,-0.20873,0.00000,0.20988,0.97773)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.91272,0.40858,-0.00000,-0.40858,0.91272)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99991,-0.01278,0.00297,0.01278,0.99992,0.00001,-0.00297,0.00002,1.00000)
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
do local kf = Instance.new("Keyframe"); kf.Time = 4.9000
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.15293,0.98824,0.00004,-0.98824,0.15293)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99924,-0.03875,0.00410,0.03897,0.99369,-0.10515,-0.00000,0.10523,0.99445)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99191,-0.12421,0.02604,0.11740,0.82013,-0.56001,0.04821,0.55854,0.82808)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93098,-0.31060,0.19185,0.35832,0.67675,-0.64313,0.06992,0.66748,0.74134)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00001,0.00000,0.97295,0.23103,-0.00001,-0.23103,0.97295)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00215,0.00001,-0.00215,0.99999,0.00286,0.00000,-0.00286,1.00000)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.04359,0.00078,0.00000,-0.00078,1.04359,0.00105,0.00000,-0.00105,1.04359)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00215,0.00001,-0.00215,0.99999,0.00286,0.00000,-0.00286,1.00000)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.04359,0.00078,0.00000,-0.00078,1.04359,0.00105,0.00000,-0.00105,1.04359)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99314,-0.06667,-0.09602,0.04334,0.97289,-0.22717,0.10857,0.22145,0.96911)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98569,0.16379,-0.03997,-0.16281,0.98630,0.02663,0.04378,-0.01974,0.99885)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96503,0.07959,0.24978,-0.05270,0.99224,-0.11259,-0.25681,0.09549,0.96173)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97757,0.09328,0.18883,-0.07971,0.99374,-0.07828,-0.19495,0.06147,0.97888)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99001,0.10125,0.09813,-0.09681,0.99410,-0.04896,-0.10251,0.03897,0.99397)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.49562,0.28529,-0.82030,-0.28532,-0.83864,-0.46396,-0.82041,0.46401,-0.33419)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93044,-0.36756,-0.03775,0.36876,0.90737,0.19577,-0.03782,-0.19540,0.98007)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.46358,-0.74076,0.48616,0.87523,0.29744,-0.38144,0.13795,0.60229,0.78630)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98061,0.17902,-0.07975,-0.13656,0.91605,0.37710,0.14056,-0.35890,0.92273)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.89248,0.24175,-0.38084,0.04917,0.78710,0.61486,0.44840,-0.56748,0.69058)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.74948,0.14543,-0.64586,0.27651,0.81764,0.50497,0.60153,-0.55705,0.57259)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97815,0.20000,-0.05673,-0.17391,0.93672,0.30385,0.11391,-0.28734,0.95103)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93790,0.24435,-0.24626,-0.04764,0.79384,0.60627,0.34363,-0.55688,0.75617)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.81311,0.13724,-0.56570,0.21251,0.83475,0.50796,0.54194,-0.53326,0.64957)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96629,0.25744,0.00341,-0.25222,0.94388,0.21326,0.05169,-0.20694,0.97699)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96687,0.21188,-0.14237,-0.09051,0.80603,0.58491,0.23868,-0.55265,0.79851)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.89219,0.14827,-0.42662,0.13574,0.81289,0.56638,0.43078,-0.56323,0.70512)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93996,0.32478,0.10487,-0.33125,0.94215,0.05124,-0.08216,-0.08290,0.99317)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96782,0.25154,0.00757,-0.21098,0.79461,0.56928,0.13719,-0.55256,0.82211)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95625,0.21137,-0.20225,-0.02578,0.74955,0.66146,0.29141,-0.62730,0.72220)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99160,-0.02292,0.12706,0.02312,-0.93663,-0.34953,0.12701,0.34953,-0.92831)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93246,0.35330,0.06667,-0.35268,0.86736,0.35272,0.06668,-0.35302,0.93333)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.54060,0.71758,-0.43910,-0.83036,0.37111,-0.41573,-0.13537,0.58933,0.79646)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96719,-0.25271,0.02592,0.24509,0.95508,0.16658,-0.06686,-0.15477,0.98569)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96239,-0.27020,-0.02820,0.26742,0.92393,0.27357,-0.04787,-0.27082,0.96144)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94915,-0.30442,-0.08029,0.31165,0.94465,0.10252,0.04463,-0.12233,0.99149)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94691,-0.30324,0.10687,0.28348,0.94423,0.16751,-0.15171,-0.12831,0.98006)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92951,-0.19237,0.31466,-0.00429,0.84749,0.53080,-0.36878,-0.49473,0.78692)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.81418,-0.07313,0.57600,-0.21580,0.88286,0.41712,-0.53903,-0.46391,0.70302)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97298,-0.22456,0.05372,0.20601,0.94936,0.23722,-0.10427,-0.21974,0.96997)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94410,-0.19199,0.26799,0.01906,0.84334,0.53704,-0.32912,-0.50191,0.79986)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.86369,-0.11644,0.49038,-0.16706,0.85181,0.49650,-0.47552,-0.51076,0.71624)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98350,-0.18050,0.01233,0.16868,0.93948,0.29820,-0.06541,-0.29121,0.95442)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95132,-0.21420,0.22160,0.04428,0.80653,0.58953,-0.30500,-0.55101,0.77676)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.88504,-0.15150,0.44018,-0.15540,0.79517,0.58613,-0.43882,-0.58715,0.68022)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97327,-0.20702,-0.09941,0.22834,0.91861,0.32253,0.02455,-0.33661,0.94132)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95720,-0.28856,-0.02239,0.23139,0.71649,0.65811,-0.17387,-0.63512,0.75259)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93757,-0.25184,0.23988,-0.01439,0.66101,0.75023,-0.34751,-0.70686,0.61612)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10304,0.01752,0.10452,0.98046,-0.16667,-0.00000,0.16760,0.98586)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.92947,0.36890,-0.00001,-0.36889,0.92947)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12509,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10127,-0.02591,-0.10454,0.96348,-0.24652,0.00000,0.24788,0.96879)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.89608,0.44389,-0.00000,-0.44389,0.89608)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99973,0.02248,-0.00522,-0.02248,0.99975,0.00007,0.00522,0.00005,0.99999)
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
do local kf = Instance.new("Keyframe"); kf.Time = 5.1667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00009,0.75009,1.84996,1.00000,0.00005,0.00004,-0.00005,0.14096,0.99002,0.00004,-0.99002,0.14096)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99950,-0.03152,0.00349,0.03172,0.99342,-0.11008,-0.00000,0.11014,0.99392)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99489,-0.09913,0.01905,0.09277,0.82339,-0.55984,0.03981,0.55875,0.82838)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92710,-0.31904,0.19670,0.36775,0.67293,-0.64181,0.07240,0.66736,0.74121)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,0.00002,0.00000,0.93969,0.34202,-0.00002,-0.34202,0.93969)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,0.00593,0.00000,-0.00592,0.99998,-0.00000,-0.00000,-0.00000,1.00000)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.06000,0.00220,0.00000,-0.00220,1.06000,0.00000,-0.00000,-0.00000,1.06000)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,0.00593,0.00000,-0.00592,0.99998,-0.00000,-0.00000,-0.00000,1.00000)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.06000,0.00220,0.00000,-0.00220,1.06000,0.00000,-0.00000,-0.00000,1.06000)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99340,-0.06896,-0.09163,0.04747,0.97461,-0.21883,0.10440,0.21303,0.97145)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98549,0.16453,-0.04178,-0.16334,0.98610,0.03062,0.04623,-0.02335,0.99866)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96592,0.07824,0.24672,-0.05203,0.99245,-0.11104,-0.25354,0.09442,0.96270)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97815,0.09192,0.18650,-0.07868,0.99391,-0.07716,-0.19245,0.06080,0.97942)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99027,0.09988,0.09692,-0.09556,0.99425,-0.04827,-0.10118,0.03853,0.99412)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.52975,0.26325,-0.80622,-0.26328,-0.85264,-0.45131,-0.80633,0.45136,-0.38231)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92940,-0.37004,-0.03915,0.37124,0.90513,0.20143,-0.03922,-0.20106,0.97887)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.47195,-0.73973,0.47962,0.86982,0.30208,-0.39006,0.14365,0.60124,0.78608)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98365,0.16235,-0.07792,-0.12407,0.92460,0.36017,0.13052,-0.34461,0.92963)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90418,0.22145,-0.36527,0.03782,0.81026,0.58485,0.42548,-0.54262,0.72424)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77615,0.12565,-0.61790,0.25135,0.83706,0.48595,0.57828,-0.53248,0.61811)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97568,0.21156,-0.05726,-0.18312,0.93044,0.31742,0.12043,-0.29921,0.94656)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93193,0.25958,-0.25325,-0.04395,0.77402,0.63164,0.35997,-0.57750,0.73273)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.79553,0.15237,-0.58645,0.23030,0.81920,0.52523,0.56045,-0.55290,0.61660)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95706,0.28981,0.00616,-0.28211,0.92634,0.24962,0.06664,-0.24064,0.96832)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95661,0.24926,-0.15088,-0.09030,0.74596,0.65984,0.27702,-0.61758,0.73611)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85949,0.19204,-0.47369,0.17811,0.75614,0.62971,0.47911,-0.62560,0.61569)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92313,0.36525,0.12010,-0.37546,0.92364,0.07699,-0.08280,-0.11616,0.98977)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95652,0.29068,0.02400,-0.23588,0.72251,0.64988,0.17157,-0.62729,0.75965)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94121,0.25815,-0.21790,-0.00875,0.66343,0.74819,0.33771,-0.70229,0.62668)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95490,-0.05522,0.29166,0.05544,-0.93204,-0.35807,0.29160,0.35809,-0.88701)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92696,0.36806,0.06369,-0.36742,0.87233,0.32427,0.06369,-0.32455,0.94379)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.53498,0.72014,-0.44179,-0.83325,0.36315,-0.41697,-0.13985,0.59116,0.79432)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96719,-0.25271,0.02592,0.24509,0.95508,0.16658,-0.06686,-0.15477,0.98569)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96239,-0.27020,-0.02820,0.26742,0.92393,0.27357,-0.04787,-0.27082,0.96144)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94915,-0.30442,-0.08029,0.31165,0.94465,0.10252,0.04464,-0.12233,0.99149)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93574,-0.33270,0.11709,0.30521,0.93019,0.20395,-0.17677,-0.15511,0.97195)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90927,-0.23137,0.34599,-0.02176,0.80369,0.59465,-0.41565,-0.54822,0.72573)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.76192,-0.10637,0.63888,-0.26381,0.84991,0.45612,-0.59152,-0.51607,0.61949)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96422,-0.25833,0.05956,0.23199,0.93092,0.28208,-0.12832,-0.25817,0.95754)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92397,-0.23810,0.29933,0.00289,0.78693,0.61704,-0.38246,-0.56925,0.72778)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.81562,-0.16318,0.55510,-0.22031,0.79954,0.55875,-0.53500,-0.57803,0.61617)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97927,-0.20240,0.00799,0.18888,0.92672,0.32483,-0.07315,-0.31659,0.94574)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94129,-0.24247,0.23492,0.03752,0.76665,0.64096,-0.33552,-0.59451,0.73074)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.86183,-0.18233,0.47330,-0.18652,0.75383,0.63004,-0.47166,-0.63126,0.61567)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97408,-0.20418,-0.09736,0.22491,0.92019,0.32040,0.02417,-0.33400,0.94226)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95812,-0.28558,-0.02096,0.22965,0.72262,0.65199,-0.17106,-0.62950,0.75794)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93889,-0.24807,0.23864,-0.01253,0.66819,0.74388,-0.34399,-0.70142,0.62424)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10335,0.01559,0.10452,0.98340,-0.14835,-0.00000,0.14917,0.98881)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.93619,0.35149,-0.00001,-0.35149,0.93619)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,0.05308,0.02746,-0.05612,0.99056,0.12508,-0.02056,-0.12640,0.99177)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10077,-0.02780,-0.10454,0.95871,-0.26446,0.00000,0.26592,0.96400)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.88764,0.46053,-0.00000,-0.46053,0.88764)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99821,-0.05309,-0.02745,0.05613,0.99056,0.12508,0.02055,-0.12640,0.99177)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99965,0.02589,-0.00601,-0.02589,0.99966,0.00009,0.00601,0.00007,0.99998)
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
do local kf = Instance.new("Keyframe"); kf.Time = 5.3000
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00010,0.71674,2.01677,1.00000,0.00005,0.00004,-0.00005,0.10305,0.99468,0.00004,-0.99468,0.10305)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00019,0.00003,0.00019,0.98236,-0.18698,0.00000,0.18698,0.98236)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99996,-0.00819,0.00367,0.00885,0.82900,-0.55918,0.00153,0.55919,0.82904)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98890,-0.12666,0.07767,0.14605,0.73250,-0.66491,0.02732,0.66888,0.74287)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00001,0.00000,0.97875,0.20505,-0.00001,-0.20505,0.97875)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00292,0.00000,-0.00292,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.03337,0.00106,0.00000,-0.00106,1.03337,-0.00000,-0.00000,0.00000,1.03337)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00292,0.00000,-0.00292,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.03337,0.00106,0.00000,-0.00106,1.03337,-0.00000,-0.00000,0.00000,1.03337)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99523,-0.07571,-0.06144,0.06545,0.98581,-0.15459,0.07227,0.14983,0.98607)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98574,0.15974,-0.05293,-0.15675,0.98601,0.05663,0.06124,-0.04752,0.99699)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97570,0.06825,0.20821,-0.04404,0.99195,-0.11876,-0.21463,0.10671,0.97085)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98443,0.07893,0.15709,-0.06653,0.99435,-0.08267,-0.16272,0.07094,0.98412)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99307,0.08486,0.08133,-0.08071,0.99532,-0.05310,-0.08545,0.04616,0.99527)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.01718,0.17679,-0.98402,-0.17681,-0.96820,-0.17701,-0.98416,0.17703,0.01462)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95203,-0.30948,-0.01933,0.31049,0.94138,0.12122,-0.01937,-0.12099,0.99258)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.59911,-0.57179,0.56046,0.77367,0.23331,-0.58908,0.20606,0.78649,0.58222)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98393,0.16988,-0.05504,-0.13970,0.92426,0.35529,0.11123,-0.34189,0.93313)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96202,0.27105,0.03252,-0.26950,0.92390,0.27165,0.04358,-0.27009,0.96185)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94858,0.30546,0.08298,-0.31275,0.94488,0.09695,-0.04879,-0.11792,0.99182)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98365,0.16235,-0.07792,-0.12407,0.92460,0.36017,0.13052,-0.34461,0.92963)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90418,0.22145,-0.36527,0.03782,0.81026,0.58485,0.42548,-0.54262,0.72424)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77615,0.12565,-0.61790,0.25135,0.83706,0.48595,0.57828,-0.53248,0.61811)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97568,0.21156,-0.05726,-0.18312,0.93044,0.31742,0.12043,-0.29921,0.94655)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93193,0.25958,-0.25325,-0.04395,0.77402,0.63164,0.35997,-0.57750,0.73273)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.79553,0.15237,-0.58645,0.23030,0.81920,0.52523,0.56045,-0.55290,0.61660)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95706,0.28981,0.00616,-0.28211,0.92634,0.24962,0.06664,-0.24064,0.96832)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95661,0.24926,-0.15088,-0.09030,0.74596,0.65984,0.27702,-0.61758,0.73611)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85949,0.19204,-0.47369,0.17811,0.75614,0.62971,0.47911,-0.62560,0.61569)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92313,0.36525,0.12010,-0.37546,0.92364,0.07699,-0.08280,-0.11616,0.98977)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95652,0.29068,0.02400,-0.23588,0.72251,0.64988,0.17157,-0.62729,0.75965)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94121,0.25815,-0.21790,-0.00875,0.66343,0.74819,0.33771,-0.70229,0.62668)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.06032,-0.16299,0.98482,0.16319,-0.97168,-0.17083,0.98472,0.17102,-0.03201)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94785,0.31594,0.02035,-0.31540,0.94139,0.12524,0.02038,-0.12534,0.99190)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.60676,0.57050,-0.55350,-0.76792,0.24070,-0.59364,-0.20546,0.78520,0.58414)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96719,-0.25271,0.02592,0.24509,0.95508,0.16658,-0.06686,-0.15477,0.98569)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96239,-0.27020,-0.02820,0.26742,0.92393,0.27357,-0.04787,-0.27082,0.96144)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94915,-0.30442,-0.08029,0.31165,0.94465,0.10252,0.04463,-0.12233,0.99149)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93574,-0.33270,0.11709,0.30521,0.93019,0.20395,-0.17677,-0.15511,0.97195)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90927,-0.23137,0.34599,-0.02176,0.80369,0.59465,-0.41565,-0.54822,0.72573)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.76192,-0.10637,0.63888,-0.26381,0.84991,0.45612,-0.59152,-0.51607,0.61949)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96422,-0.25833,0.05956,0.23199,0.93092,0.28208,-0.12832,-0.25817,0.95754)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92397,-0.23810,0.29933,0.00289,0.78693,0.61704,-0.38246,-0.56925,0.72778)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.81562,-0.16318,0.55510,-0.22031,0.79954,0.55875,-0.53500,-0.57803,0.61617)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97927,-0.20240,0.00799,0.18888,0.92672,0.32483,-0.07315,-0.31659,0.94574)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94129,-0.24247,0.23492,0.03752,0.76665,0.64096,-0.33552,-0.59451,0.73074)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.86183,-0.18233,0.47330,-0.18652,0.75383,0.63004,-0.47166,-0.63126,0.61567)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97408,-0.20418,-0.09736,0.22491,0.92019,0.32040,0.02417,-0.33400,0.94226)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95812,-0.28558,-0.02096,0.22965,0.72262,0.65199,-0.17106,-0.62950,0.75794)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93889,-0.24807,0.23864,-0.01253,0.66819,0.74388,-0.34399,-0.70142,0.62424)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10332,0.01578,0.10452,0.98313,-0.15010,-0.00000,0.15093,0.98854)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.93556,0.35316,-0.00001,-0.35315,0.93557)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99993,-0.01068,-0.00454,0.01056,0.99964,-0.02448,0.00480,0.02443,0.99969)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10082,-0.02762,-0.10454,0.95918,-0.26275,0.00000,0.26420,0.96447)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.88846,0.45896,-0.00000,-0.45895,0.88846)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99993,0.01068,0.00454,-0.01056,0.99964,-0.02448,-0.00480,0.02443,0.99969)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99990,0.01391,-0.00323,-0.01391,0.99990,0.00003,0.00323,0.00002,0.99999)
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
do local kf = Instance.new("Keyframe"); kf.Time = 5.4667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00011,0.67011,2.24997,1.00000,0.00005,0.00005,-0.00005,0.05234,0.99863,0.00005,-0.99863,0.05234)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00032,0.00008,0.00033,0.96996,-0.24327,0.00000,0.24327,0.96996)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00191,0.00291,0.00321,0.82904,-0.55919,-0.00135,0.55919,0.82904)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,0.00477,0.00185,-0.00231,0.74314,-0.66914,-0.00457,0.66912,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00001,0.00000,0.98876,0.14954,-0.00001,-0.14954,0.98876)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00304,-0.00000,0.00304,1.00000,0.00000,0.00000,-0.00000,1.00000)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.81000,-0.00086,-0.00000,0.00086,0.81000,0.00000,0.00000,0.00000,0.81000)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00304,-0.00000,0.00304,1.00000,0.00000,0.00000,-0.00000,1.00000)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.81000,-0.00086,-0.00000,0.00086,0.81000,0.00000,0.00000,0.00000,0.81000)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96374,-0.21436,0.15889,0.16565,0.94749,0.27354,-0.20919,-0.23730,0.94864)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96195,0.21582,-0.16757,-0.16229,0.94468,0.28503,0.21982,-0.24699,0.94376)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99994,0.00491,0.01014,-0.00226,0.96919,-0.24630,-0.01103,0.24626,0.96914)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99996,0.00483,0.00761,-0.00341,0.98427,-0.17661,-0.00834,0.17658,0.98425)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,0.00463,0.00382,-0.00412,0.99231,-0.12374,-0.00437,0.12372,0.99231)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95976,0.01805,-0.28042,-0.01808,-0.99191,-0.12574,-0.28046,0.12575,-0.95152)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93004,-0.36606,-0.05729,0.36725,0.88113,0.29419,-0.05739,-0.29364,0.95418)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.50690,-0.65500,0.56037,0.83755,0.22061,-0.49984,0.20377,0.72267,0.66049)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98056,0.18868,-0.05393,-0.15482,0.91267,0.37825,0.12059,-0.36254,0.92413)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95503,0.29392,0.03906,-0.29209,0.90990,0.29457,0.05105,-0.29273,0.95483)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93909,0.33119,0.09176,-0.33983,0.93470,0.10419,-0.05126,-0.12903,0.99032)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97923,0.18611,-0.08044,-0.14181,0.91226,0.38428,0.14490,-0.36489,0.91970)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.88733,0.25055,-0.38713,0.05430,0.77690,0.62727,0.45793,-0.57762,0.67577)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.73778,0.15419,-0.65719,0.28744,0.80913,0.51252,0.61079,-0.56703,0.55264)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97064,0.23347,-0.05780,-0.20031,0.91771,0.34306,0.13314,-0.32140,0.93754)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91996,0.28895,-0.26492,-0.03542,0.73429,0.67792,0.39041,-0.61426,0.68575)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.76047,0.18283,-0.62310,0.26543,0.78821,0.55522,0.59265,-0.58763,0.55088)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95019,0.31156,0.00874,-0.30191,0.91309,0.27408,0.07741,-0.26307,0.96167)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94898,0.27489,-0.15448,-0.08799,0.70130,0.70742,0.30280,-0.65773,0.68972)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.83541,0.22418,-0.50183,0.20941,0.71434,0.66773,0.50817,-0.66293,0.54981)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91181,0.38949,0.13000,-0.40225,0.91085,0.09242,-0.08241,-0.13656,0.98720)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94887,0.31358,0.03613,-0.24914,0.67372,0.69572,0.19383,-0.66915,0.71740)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93113,0.28754,-0.22431,0.00461,0.60574,0.79566,0.36465,-0.74189,0.56269)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97609,-0.01385,0.21680,0.01406,-0.99183,-0.12674,0.21677,0.12676,-0.96799)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92888,0.36396,0.05887,-0.36333,0.88111,0.30458,0.05888,-0.30484,0.95064)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.51344,0.65542,-0.55387,-0.83278,0.22470,-0.50601,-0.20720,0.72102,0.66119)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96200,-0.27162,0.02774,0.26171,0.94628,0.18990,-0.07783,-0.17543,0.98141)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95547,-0.29307,-0.03437,0.28977,0.90994,0.29672,-0.05569,-0.29347,0.95435)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93976,-0.33007,-0.08891,0.33864,0.93443,0.11029,0.04668,-0.13376,0.98991)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92703,-0.35399,0.12373,0.32017,0.91894,0.23029,-0.19522,-0.17387,0.96522)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.89331,-0.26082,0.36602,-0.03682,0.76918,0.63798,-0.44793,-0.58338,0.67751)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72110,-0.13338,0.67987,-0.30027,0.82419,0.48016,-0.62439,-0.55039,0.55427)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95837,-0.27865,0.06229,0.24697,0.91846,0.30891,-0.14328,-0.28067,0.94905)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91060,-0.26705,0.31543,-0.00951,0.74947,0.66197,-0.41318,-0.60579,0.67993)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.78401,-0.19434,0.58954,-0.25490,0.76518,0.59121,-0.56600,-0.61379,0.55037)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97479,-0.22312,0.00326,0.20790,0.91340,0.34996,-0.08106,-0.34047,0.93676)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93097,-0.27010,0.24567,0.02912,0.72563,0.68747,-0.36395,-0.63285,0.68340)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.83814,-0.21382,0.50180,-0.21826,0.71163,0.66779,-0.49988,-0.66922,0.54979)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96754,-0.22590,-0.11334,0.25131,0.90751,0.33656,0.02683,-0.35412,0.93481)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95076,-0.30819,-0.03268,0.24242,0.67385,0.69797,-0.19309,-0.67152,0.71538)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92841,-0.27747,0.24710,-0.02780,0.61131,0.79090,-0.37051,-0.74116,0.55983)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10312,0.01707,0.10452,0.98117,-0.16242,-0.00000,0.16332,0.98657)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.93106,0.36487,-0.00001,-0.36486,0.93106)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99781,-0.06220,-0.02232,0.05849,0.98845,-0.13978,0.03075,0.13817,0.98993)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10116,-0.02635,-0.10454,0.96240,-0.25069,0.00000,0.25208,0.96771)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.89415,0.44777,-0.00000,-0.44777,0.89415)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99781,0.06221,0.02230,-0.05850,0.98845,-0.13977,-0.03074,0.13816,0.98993)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00274,-0.00064,-0.00274,1.00000,0.00000,0.00064,-0.00000,1.00000)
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
do local kf = Instance.new("Keyframe"); kf.Time = 5.5667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00010,0.68225,2.03127,1.00000,0.00005,0.00005,-0.00005,0.06398,0.99795,0.00005,-0.99795,0.06398)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00249,-0.00006,0.00249,0.99969,0.02469,-0.00000,-0.02469,0.99970)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00168,0.00259,0.00284,0.82904,-0.55919,-0.00120,0.55919,0.82904)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,0.00338,0.00215,-0.00107,0.74314,-0.66913,-0.00386,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,0.00001,0.00000,0.96310,0.26915,-0.00001,-0.26915,0.96310)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,-0.00742,0.00005,0.00742,0.99995,-0.00730,0.00000,0.00730,0.99997)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.10602,-0.00287,0.00001,0.00287,1.10601,-0.00283,0.00000,0.00283,1.10602)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,-0.00742,0.00005,0.00742,0.99995,-0.00730,0.00000,0.00730,0.99997)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.10602,-0.00287,0.00001,0.00287,1.10601,-0.00283,0.00000,0.00283,1.10602)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000,-0.00000,-0.00000,-0.00000,1.00000)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000,-0.00000,0.00000,-0.00000,1.00000)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,-0.00000,-0.00000,1.00000,0.00000,0.00000,-0.00000,1.00000)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.08839,0.18646,-0.97840,-0.18647,-0.96806,-0.16761,-0.97854,0.16764,0.12032)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96287,-0.27448,-0.01373,0.27537,0.95486,0.09772,-0.01376,-0.09754,0.99526)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.62824,-0.56106,0.53900,0.72138,0.16067,-0.67367,0.29136,0.81200,0.50573)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97983,0.19249,-0.05365,-0.15785,0.91022,0.38287,0.12253,-0.36668,0.92224)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95355,0.29852,0.04045,-0.29662,0.90692,0.29918,0.05263,-0.29728,0.95334)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93707,0.33637,0.09357,-0.34529,0.93253,0.10563,-0.05172,-0.13129,0.98999)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97827,0.19092,-0.08087,-0.14536,0.90963,0.38915,0.14786,-0.36894,0.91762)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.88378,0.25658,-0.39128,0.05788,0.76987,0.63557,0.46431,-0.58435,0.66555)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72973,0.16026,-0.66469,0.29493,0.80327,0.51746,0.61686,-0.57364,0.53891)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96956,0.23791,-0.05784,-0.20375,0.91500,0.34823,0.13577,-0.32584,0.93562)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91744,0.29497,-0.26703,-0.03345,0.72592,0.68698,0.39647,-0.62132,0.67584)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.75312,0.18926,-0.63007,0.27275,0.78171,0.56083,0.59868,-0.59424,0.53709)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94873,0.31594,0.00934,-0.30588,0.91027,0.27901,0.07965,-0.26756,0.96024)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94738,0.28010,-0.15500,-0.08731,0.69188,0.71671,0.30799,-0.66546,0.67994)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.83036,0.23092,-0.50713,0.21599,0.70557,0.67492,0.51367,-0.66997,0.53599)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90942,0.39435,0.13206,-0.40765,0.90813,0.09551,-0.08226,-0.14069,0.98663)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94726,0.31810,0.03877,-0.25163,0.66344,0.70465,0.19843,-0.67724,0.70849)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92902,0.29354,-0.22530,0.00758,0.59363,0.80471,0.36996,-0.74928,0.54927)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.05025,-0.17902,0.98259,0.17920,-0.96944,-0.16748,0.98250,0.16768,0.08080)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95887,0.28095,0.01434,-0.28047,0.95541,0.09999,0.01437,-0.10008,0.99486)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.63510,0.56478,-0.52693,-0.71222,0.16401,-0.68256,-0.29910,0.80874,0.50641)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96091,-0.27545,0.02805,0.26504,0.94439,0.19462,-0.08010,-0.17958,0.98048)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95400,-0.29766,-0.03569,0.29426,0.90696,0.30137,-0.05734,-0.29801,0.95284)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93776,-0.33523,-0.09069,0.34408,0.93226,0.11184,0.04705,-0.13608,0.98958)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92520,-0.35831,0.12500,0.32313,0.91655,0.23563,-0.19900,-0.17761,0.96377)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.88995,-0.26691,0.36980,-0.04011,0.76190,0.64645,-0.45429,-0.59014,0.66734)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.71254,-0.13914,0.68770,-0.30781,0.81879,0.48460,-0.63051,-0.55698,0.54059)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95714,-0.28276,0.06277,0.24994,0.91582,0.31433,-0.14636,-0.28517,0.94724)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90778,-0.27301,0.31843,-0.01226,0.74157,0.67076,-0.41927,-0.61281,0.66984)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.77738,-0.20091,0.59608,-0.26211,0.75797,0.59731,-0.57181,-0.62059,0.53657)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97382,-0.22730,0.00223,0.21172,0.91057,0.35502,-0.08272,-0.34526,0.93486)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92879,-0.27576,0.24760,0.02719,0.71698,0.69656,-0.36961,-0.64022,0.67342)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.83318,-0.22043,0.50718,-0.22491,0.70278,0.67492,-0.50520,-0.67640,0.53597)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96612,-0.23024,-0.11663,0.25665,0.90481,0.33977,0.02730,-0.35819,0.93325)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94921,-0.31266,-0.03524,0.24482,0.66357,0.70693,-0.19765,-0.67964,0.70641)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92622,-0.28349,0.24851,-0.03115,0.59938,0.79986,-0.37570,-0.74859,0.54632)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10290,0.01832,0.10452,0.97913,-0.17429,-0.00000,0.17526,0.98452)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.92657,0.37612,-0.00001,-0.37611,0.92657)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99399,0.09440,0.05534,-0.10460,0.96828,0.22694,-0.03216,-0.23136,0.97233)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10147,-0.02513,-0.10454,0.96537,-0.23902,0.00000,0.24034,0.97069)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.89951,0.43691,-0.00000,-0.43691,0.89951)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99399,-0.09442,-0.05533,0.10461,0.96828,0.22693,0.03214,-0.23136,0.97234)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,0.00373,-0.00087,-0.00373,0.99999,0.00000,0.00087,-0.00000,1.00000)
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
do local kf = Instance.new("Keyframe"); kf.Time = 5.6667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00007,0.71327,1.47236,1.00000,0.00005,0.00005,-0.00005,0.09369,0.99560,0.00005,-0.99560,0.09369)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00471,-0.00049,0.00473,0.99452,0.10442,0.00000,-0.10442,0.99453)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00130,0.00143,0.00188,0.82904,-0.55919,-0.00046,0.55919,0.82904)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00120,0.00221,0.00059,0.74315,-0.66913,-0.00244,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,0.00002,-0.00000,0.84824,0.52961,-0.00003,-0.52961,0.84824)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99993,-0.01142,0.00027,0.01142,0.99966,-0.02343,-0.00000,0.02343,0.99973)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.20767,-0.00483,0.00004,0.00483,1.20763,-0.00990,-0.00000,0.00990,1.20764)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99993,-0.01142,0.00027,0.01142,0.99966,-0.02343,-0.00000,0.02343,0.99973)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.20767,-0.00483,0.00004,0.00483,1.20763,-0.00990,-0.00000,0.00990,1.20764)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98135,-0.06774,0.17987,0.01724,0.96309,0.26864,-0.19143,-0.26053,0.94629)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98199,0.06298,-0.17815,-0.01267,0.96265,0.27046,0.18853,-0.26333,0.94610)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00001,0.00000,0.98030,0.19749,0.00001,-0.19749,0.98030)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00001,0.00000,0.98822,0.15302,0.00001,-0.15302,0.98822)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00000,0.00000,0.99413,0.10822,0.00000,-0.10822,0.99413)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.64194,0.13548,-0.75466,-0.13550,-0.94874,-0.28553,-0.75476,0.28556,-0.59059)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92826,-0.37317,-0.03615,0.37439,0.90740,0.18467,-0.03622,-0.18433,0.98228)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91955,0.02879,0.39189,0.39032,-0.18139,-0.90268,0.04510,0.98296,-0.17804)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99605,0.08409,-0.02863,-0.07957,0.98787,0.13335,0.03950,-0.13055,0.99065)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99252,0.12195,0.00500,-0.12164,0.98502,0.12222,0.00998,-0.12191,0.99249)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98991,0.13785,0.03289,-0.13928,0.98918,0.04610,-0.02618,-0.05022,0.99839)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99657,-0.06358,-0.05305,0.07580,0.95835,0.27535,0.03333,-0.27842,0.95988)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98058,0.07022,-0.18313,-0.01767,0.96154,0.27409,0.19534,-0.26553,0.94411)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95390,0.00772,-0.30003,0.06992,0.96644,0.24718,0.29187,-0.25676,0.92135)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99776,0.04747,-0.04711,-0.03862,0.98407,0.17353,0.05459,-0.17132,0.98370)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98620,0.09449,-0.13593,-0.05079,0.95420,0.29485,0.15757,-0.28387,0.94582)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95789,0.02012,-0.28643,0.05868,0.96276,0.26389,0.28108,-0.26960,0.92104)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98332,0.18143,0.01319,-0.18190,0.98116,0.06511,-0.00112,-0.06643,0.99779)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99121,0.09737,-0.08962,-0.06515,0.94851,0.30998,0.11518,-0.30142,0.94651)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97106,0.04156,-0.23518,0.03467,0.94978,0.31100,0.23629,-0.31016,0.92085)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96137,0.26301,0.08115,-0.25216,0.95979,-0.12334,-0.11033,0.09811,0.98904)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99119,0.13156,-0.01549,-0.12046,0.94375,0.30793,0.05513,-0.30335,0.95128)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98789,0.09172,-0.12513,-0.04036,0.93068,0.36360,0.14980,-0.35414,0.92311)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.67906,-0.12548,0.72328,0.12571,-0.95083,-0.28303,0.72319,0.28312,-0.62995)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92465,0.37732,0.03805,-0.37666,0.90679,0.19250,0.03807,-0.19266,0.98054)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92835,-0.01530,-0.37147,-0.36782,-0.18358,-0.91160,-0.05425,0.98286,-0.17603)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99468,-0.10148,0.01753,0.09927,0.99012,0.09904,-0.02741,-0.09678,0.99493)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99260,-0.12141,-0.00305,0.12086,0.98503,0.12293,-0.01192,-0.12239,0.99241)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99002,-0.13738,-0.03150,0.13880,0.98913,0.04845,0.02450,-0.05234,0.99833)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95814,-0.27576,0.07699,0.27855,0.96002,-0.02790,-0.06622,0.04817,0.99664)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98161,-0.07582,0.17521,0.02451,0.96021,0.27821,-0.18933,-0.26880,0.94441)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95097,0.00083,0.30929,-0.07707,0.96909,0.23436,-0.29954,-0.24671,0.92163)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98694,-0.15939,0.02321,0.15660,0.98323,0.09342,-0.03771,-0.08856,0.99536)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98459,-0.08151,0.15473,0.03383,0.95681,0.28873,-0.17159,-0.27905,0.94482)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96203,-0.02536,0.27177,-0.05362,0.95872,0.27927,-0.26764,-0.28324,0.92095)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99845,-0.03824,0.04048,0.03007,0.98210,0.18597,-0.04687,-0.18446,0.98172)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98810,-0.08778,0.12632,0.04624,0.95270,0.30037,-0.14671,-0.29095,0.94542)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97154,-0.03695,0.23396,-0.03902,0.94930,0.31194,-0.23362,-0.31219,0.92085)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99955,-0.00342,0.02988,-0.00554,0.95556,0.29476,-0.02956,-0.29480,0.95510)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99151,-0.12897,0.01646,0.11763,0.94378,0.30895,-0.05538,-0.30439,0.95094)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98741,-0.08511,0.13330,0.03144,0.93166,0.36196,-0.15500,-0.35322,0.92261)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10262,0.01981,0.10452,0.97650,-0.18849,-0.00000,0.18954,0.98187)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.92101,0.38953,-0.00001,-0.38953,0.92101)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99037,0.11721,0.07372,-0.13356,0.94912,0.28521,-0.03654,-0.29231,0.95562)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10183,-0.02365,-0.10454,0.96874,-0.22498,0.00000,0.22622,0.97408)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.90576,0.42380,-0.00000,-0.42380,0.90576)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99036,-0.11723,-0.07370,0.13358,0.94911,0.28521,0.03652,-0.29230,0.95563)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99994,0.01022,-0.00484,-0.01087,0.98675,-0.16190,0.00312,0.16195,0.98679)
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
do local kf = Instance.new("Keyframe"); kf.Time = 5.7667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(-0.00004,0.75509,0.71906,1.00000,0.00005,0.00004,-0.00005,0.13360,0.99104,0.00004,-0.99104,0.13360)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,-0.00647,-0.00096,0.00654,0.98918,0.14657,0.00000,-0.14658,0.98920)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00114,-0.00057,0.00063,0.82904,-0.55919,0.00111,0.55919,0.82904)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00134,0.00263,0.00275,0.74314,-0.66913,-0.00105,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00003,0.00004,-0.00001,0.63362,0.77364,-0.00004,-0.77364,0.63362)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99990,-0.01402,0.00046,0.01403,0.99938,-0.03238,-0.00000,0.03239,0.99948)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.26413,-0.00621,0.00007,0.00621,1.26405,-0.01433,-0.00000,0.01433,1.26407)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99990,-0.01402,0.00046,0.01403,0.99938,-0.03238,-0.00000,0.03239,0.99948)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.26413,-0.00621,0.00007,0.00621,1.26405,-0.01433,-0.00000,0.01433,1.26407)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95195,-0.12407,0.27999,0.00186,0.91658,0.39984,-0.30625,-0.38011,0.87277)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95349,0.11636,-0.27805,0.00557,0.91552,0.40224,0.30137,-0.38508,0.87229)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.95290,0.30327,0.00001,-0.30327,0.95290)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00001,0.00001,0.97179,0.23585,0.00001,-0.23585,0.97179)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00001,0.00001,0.98591,0.16728,0.00001,-0.16728,0.98591)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85951,0.10420,-0.50044,-0.10423,-0.92273,-0.37108,-0.50050,0.37112,-0.78211)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91844,-0.39488,-0.05156,0.39616,0.88346,0.24576,-0.05165,-0.24530,0.96811)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.38037,0.92465,-0.01732,-0.09837,0.02183,-0.99496,-0.91957,0.38013,0.09928)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99962,0.02429,0.01287,-0.02383,0.99914,-0.03406,-0.01368,0.03374,0.99934)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,0.00637,-0.00011,-0.00637,0.99996,0.00639,0.00015,-0.00639,0.99998)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,0.00724,0.00155,-0.00724,0.99997,0.00251,-0.00153,-0.00252,1.00000)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97230,-0.23093,-0.03619,0.23330,0.94914,0.21143,-0.01448,-0.21401,0.97672)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99995,0.00240,-0.01003,-0.00226,0.99989,0.01433,0.01006,-0.01431,0.99985)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99987,-0.00156,-0.01584,0.00177,0.99991,0.01346,0.01582,-0.01349,0.99978)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99682,-0.07450,-0.02823,0.07618,0.99504,0.06391,0.02333,-0.06586,0.99756)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99996,0.00392,-0.00776,-0.00380,0.99987,0.01537,0.00782,-0.01534,0.99985)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99988,-0.00092,-0.01518,0.00114,0.99990,0.01426,0.01517,-0.01427,0.99978)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99425,0.10020,0.03788,-0.09728,0.99262,-0.07240,-0.04485,0.06830,0.99666)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,0.00436,-0.00540,-0.00427,0.99986,0.01624,0.00547,-0.01621,0.99985)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99992,0.00029,-0.01261,-0.00008,0.99986,0.01661,0.01261,-0.01661,0.99978)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98052,0.17827,0.08246,-0.14997,0.95060,-0.27179,-0.12684,0.25412,0.95882)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,0.00670,-0.00182,-0.00667,0.99985,0.01623,0.00193,-0.01622,0.99987)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,0.00360,-0.00732,-0.00346,0.99981,0.01921,0.00739,-0.01918,0.99979)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.88236,-0.09324,0.46121,0.09346,-0.92589,-0.36604,0.46113,0.36608,-0.80832)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91599,0.39616,0.05353,-0.39547,0.88307,0.25472,0.05355,-0.25493,0.96551)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.41379,-0.90939,0.04188,0.12970,0.01334,-0.99146,0.90112,0.41566,0.12348)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99982,0.01302,0.01370,-0.01366,0.99879,0.04731,-0.01307,-0.04749,0.99879)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,-0.00634,0.00021,0.00634,0.99996,0.00642,-0.00025,-0.00642,0.99998)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,-0.00722,-0.00147,0.00722,0.99997,0.00263,0.00145,-0.00264,1.00000)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96908,-0.24551,0.02479,0.24549,0.94908,-0.19743,0.02494,0.19741,0.98000)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99995,-0.00273,0.00965,0.00259,0.99989,0.01453,-0.00969,-0.01450,0.99985)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99987,0.00198,0.01629,-0.00219,0.99992,0.01285,-0.01627,-0.01288,0.99978)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99575,-0.08972,-0.02098,0.08867,0.99498,-0.04648,0.02504,0.04442,0.99870)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99996,-0.00313,0.00864,0.00300,0.99988,0.01508,-0.00868,-0.01505,0.99985)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99990,0.00065,0.01443,-0.00086,0.99989,0.01504,-0.01442,-0.01505,0.99978)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99479,0.08613,0.05454,-0.09012,0.99307,0.07540,-0.04767,-0.07992,0.99566)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,-0.00361,0.00722,0.00350,0.99987,0.01571,-0.00727,-0.01568,0.99985)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99992,-0.00005,0.01250,-0.00016,0.99986,0.01669,-0.01250,-0.01669,0.99978)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98090,0.14200,0.13292,-0.17232,0.95137,0.25536,-0.09019,-0.27339,0.95767)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,-0.00656,0.00185,0.00653,0.99985,0.01628,-0.00196,-0.01627,0.99987)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,-0.00319,0.00768,0.00304,0.99981,0.01914,-0.00774,-0.01911,0.99979)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10229,0.02144,0.10452,0.97338,-0.20398,-0.00000,0.20511,0.97874)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.91471,0.40411,-0.00001,-0.40410,0.91471)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98812,0.12871,0.08396,-0.14888,0.93725,0.31527,-0.03811,-0.32402,0.94528)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10219,-0.02203,-0.10454,0.97219,-0.20957,0.00000,0.21072,0.97755)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.91237,0.40936,-0.00000,-0.40936,0.91237)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98812,-0.12874,-0.08393,0.14890,0.93725,0.31526,0.03808,-0.32401,0.94528)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99975,0.01935,-0.01109,-0.02151,0.96819,-0.24930,0.00591,0.24948,0.96836)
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
do local kf = Instance.new("Keyframe"); kf.Time = 5.8667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(0.00000,0.79960,-0.08284,1.00000,0.00005,0.00004,-0.00005,0.17585,0.98442,0.00004,-0.98442,0.17585)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,-0.00733,-0.00123,0.00743,0.98616,0.16565,0.00000,-0.16565,0.98618)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00152,-0.00306,-0.00045,0.82904,-0.55919,0.00339,0.55919,0.82903)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00352,0.00375,0.00512,0.74314,-0.66912,-0.00043,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00004,0.00004,-0.00002,0.42721,0.90415,-0.00005,-0.90415,0.42721)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99990,-0.01448,0.00052,0.01449,0.99924,-0.03609,-0.00000,0.03609,0.99935)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.27998,-0.00649,0.00008,0.00649,1.27988,-0.01617,-0.00000,0.01617,1.27990)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99990,-0.01448,0.00052,0.01449,0.99924,-0.03609,-0.00000,0.03609,0.99935)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.27998,-0.00649,0.00008,0.00649,1.27988,-0.01617,-0.00000,0.01617,1.27990)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93243,-0.15532,0.32626,-0.01142,0.88979,0.45624,-0.36117,-0.42914,0.82788)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93454,0.14621,-0.32442,0.02027,0.88834,0.45875,0.35528,-0.43530,0.82722)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.93591,0.35225,0.00002,-0.35225,0.93591)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00001,0.00001,0.96156,0.27459,0.00001,-0.27459,0.96156)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00001,0.00001,0.98079,0.19509,0.00001,-0.19509,0.98079)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.88985,0.11330,-0.44204,-0.11333,-0.88349,-0.45451,-0.44209,0.45456,-0.77321)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91233,-0.40773,-0.05875,0.40905,0.87068,0.26935,-0.05885,-0.26885,0.96140)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.25369,0.94474,-0.20752,-0.16697,0.16853,0.97150,0.95274,0.28110,0.11500)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99909,-0.00494,0.04239,0.01008,0.99248,-0.12202,-0.04147,0.12233,0.99162)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99842,-0.05605,0.00273,0.05612,0.99684,-0.05617,0.00043,0.05624,0.99842)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99787,-0.06390,-0.01288,0.06359,0.99772,-0.02259,0.01429,0.02172,0.99966)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94759,-0.31828,-0.02770,0.31804,0.93153,0.17635,-0.03033,-0.17592,0.98394)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99588,-0.01489,0.08942,0.02603,0.99185,-0.12474,-0.08683,0.12655,0.98815)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99020,0.02282,0.13779,-0.00632,0.99287,-0.11907,-0.13952,0.11703,0.98328)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99023,-0.13872,-0.01416,0.13881,0.99031,0.00499,0.01333,-0.00691,0.99989)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99708,-0.02919,0.07063,0.03846,0.99029,-0.13359,-0.06604,0.13591,0.98852)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99105,0.01741,0.13237,-0.00066,0.99208,-0.12558,-0.13351,0.12437,0.98321)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99667,0.05755,0.05780,-0.04870,0.98832,-0.14439,-0.06543,0.14109,0.98783)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99814,-0.03443,0.05040,0.04126,0.98909,-0.14145,-0.04498,0.14327,0.98866)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99385,0.00649,0.11056,0.00972,0.98932,-0.14542,-0.11033,0.14560,0.98317)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98677,0.13196,0.09414,-0.09156,0.93299,-0.34805,-0.13376,0.33482,0.93274)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99813,-0.05750,0.02065,0.05986,0.98808,-0.14184,-0.01224,0.14282,0.98967)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99743,-0.02548,0.06703,0.03640,0.98526,-0.16713,-0.06178,0.16914,0.98365)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90447,-0.10317,0.41383,0.10339,-0.88828,-0.44751,0.41374,0.44754,-0.79282)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.91023,0.40830,0.06040,-0.40759,0.87073,0.27702,0.06041,-0.27725,0.95894)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,-0.32083,-0.93068,0.17566,0.20399,0.11321,0.97240,-0.92495,0.34780,0.15352)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99715,0.07440,0.01241,-0.07463,0.99704,0.01870,-0.01098,-0.01958,0.99975)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99844,0.05572,-0.00362,-0.05584,0.99684,-0.05643,0.00046,0.05654,0.99840)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99790,0.06367,0.01214,-0.06338,0.99771,-0.02359,-0.01362,0.02277,0.99965)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97199,-0.23479,-0.01006,0.22230,0.93249,-0.28467,0.07622,0.27446,0.95857)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99610,0.01792,-0.08638,-0.02880,0.99157,-0.12637,0.08338,0.12836,0.98822)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98957,-0.02635,-0.14159,0.01014,0.99343,-0.11401,0.14366,0.11138,0.98334)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99724,-0.05467,-0.05030,0.04833,0.99164,-0.11962,0.05642,0.11686,0.99154)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99673,0.02180,-0.07777,-0.03191,0.99085,-0.13118,0.07419,0.13323,0.98830)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99193,-0.01502,-0.12592,-0.00177,0.99122,-0.13219,0.12680,0.13135,0.98319)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98659,0.15250,0.05826,-0.15356,0.98804,0.01424,-0.05539,-0.02300,0.99820)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99748,0.02680,-0.06573,-0.03561,0.98997,-0.13669,0.06141,0.13868,0.98843)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99395,-0.00856,-0.10950,-0.00759,0.98922,-0.14623,0.10957,0.14618,0.98317)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.95767,0.21657,0.18964,-0.25727,0.93944,0.22640,-0.12913,-0.26561,0.95539)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99820,0.05622,-0.02085,-0.05862,0.98808,-0.14233,0.01260,0.14329,0.98960)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99732,0.02160,-0.06984,-0.03301,0.98547,-0.16660,0.06523,0.16846,0.98355)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10194,0.02308,0.10452,0.96997,-0.21961,-0.00000,0.22083,0.97531)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.90809,0.41877,-0.00001,-0.41877,0.90809)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98705,0.13370,0.08861,-0.15568,0.93161,0.32844,-0.03863,-0.33798,0.94036)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10253,-0.02038,-0.10454,0.97543,-0.19390,0.00000,0.19497,0.98081)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.91884,0.39463,-0.00000,-0.39463,0.91884)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98705,-0.13373,-0.08859,0.15570,0.93161,0.32844,0.03860,-0.33797,0.94036)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99947,0.02763,-0.01711,-0.03141,0.95652,-0.28999,0.00836,0.29037,0.95688)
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
do local kf = Instance.new("Keyframe"); kf.Time = 5.9667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(0.00004,0.83871,-0.78754,1.00000,0.00005,0.00004,-0.00005,0.21271,0.97712,0.00004,-0.97712,0.21271)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,-0.00707,-0.00124,0.00718,0.98495,0.17269,0.00000,-0.17269,0.98498)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99998,-0.00244,-0.00548,-0.00105,0.82904,-0.55919,0.00591,0.55918,0.82902)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99997,-0.00457,0.00549,0.00707,0.74313,-0.66911,-0.00102,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00004,0.00004,-0.00002,0.37461,0.92718,-0.00005,-0.92718,0.37461)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99992,-0.01264,0.00046,0.01264,0.99925,-0.03647,-0.00000,0.03647,0.99933)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.27999,-0.00566,0.00007,0.00566,1.27988,-0.01634,-0.00000,0.01634,1.27990)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99992,-0.01264,0.00046,0.01264,0.99925,-0.03647,-0.00000,0.03647,0.99933)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.27999,-0.00566,0.00007,0.00566,1.27988,-0.01634,-0.00000,0.01634,1.27990)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92421,-0.16763,0.34312,-0.01729,0.87921,0.47612,-0.38149,-0.44597,0.80968)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92656,0.15801,-0.34135,0.02667,0.87761,0.47864,0.37521,-0.45259,0.80894)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.92895,0.37021,0.00002,-0.37021,0.92895)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.95737,0.28887,0.00001,-0.28887,0.95737)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00001,0.00001,0.97868,0.20538,0.00001,-0.20538,0.97868)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.85304,0.15860,-0.49721,-0.15863,-0.82888,-0.53644,-0.49728,0.53649,-0.68180)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90321,-0.42693,-0.06232,0.42832,0.86079,0.27141,-0.06242,-0.27090,0.96060)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.28128,-0.66192,-0.69481,0.83686,-0.18507,0.51518,-0.46959,-0.72633,0.50192)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99819,-0.01746,0.05751,0.02656,0.98651,-0.16150,-0.05391,0.16274,0.98520)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99640,-0.08458,0.00534,0.08473,0.99279,-0.08476,0.00187,0.08491,0.99639)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99514,-0.09659,-0.01890,0.09591,0.99479,-0.03444,0.02213,0.03246,0.99923)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93363,-0.35743,-0.02391,0.35650,0.92049,0.16003,-0.03519,-0.15793,0.98682)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99062,-0.01808,0.13545,0.04346,0.98143,-0.18686,-0.12956,0.19099,0.97300)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97769,0.04065,0.20608,-0.00308,0.98376,-0.17946,-0.21003,0.17482,0.96194)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98581,-0.16771,-0.00681,0.16753,0.98562,-0.02192,0.01039,0.02047,0.99974)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99334,-0.04031,0.10798,0.06142,0.97788,-0.19996,-0.09753,0.20526,0.97384)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97962,0.03263,0.19819,0.00551,0.98198,-0.18890,-0.20078,0.18615,0.96179)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99692,0.03839,0.06843,-0.02576,0.98393,-0.17669,-0.07412,0.17439,0.98188)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99575,-0.04912,0.07788,0.06468,0.97513,-0.21198,-0.06553,0.21612,0.97416)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98600,0.01602,0.16599,0.02087,0.97569,-0.21813,-0.16546,0.21855,0.96170)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98858,0.11086,0.10203,-0.06400,0.92205,-0.38175,-0.13639,0.37086,0.91862)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99574,-0.08555,0.03430,0.09092,0.97283,-0.21290,-0.01515,0.21512,0.97647)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99414,-0.03400,0.10261,0.05885,0.96646,-0.25000,-0.09067,0.25457,0.96279)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.86119,-0.15103,0.48528,0.15125,-0.83537,-0.52847,0.48518,0.52852,-0.69663)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.90093,0.42804,0.06356,-0.42730,0.86132,0.27667,0.06357,-0.27690,0.95884)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.24290,0.71003,0.66093,-0.81772,-0.21669,0.53332,0.52193,-0.66996,0.52795)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99467,0.10241,0.01197,-0.10248,0.99472,0.00535,-0.01136,-0.00655,0.99991)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99644,0.08406,-0.00668,-0.08433,0.99280,-0.08512,-0.00052,0.08538,0.99635)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99520,0.09626,0.01777,-0.09558,0.99477,-0.03594,-0.02113,0.03407,0.99920)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97249,-0.23131,-0.02745,0.21031,0.92259,-0.32341,0.10013,0.30874,0.94586)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99112,0.02273,-0.13103,-0.04751,0.98078,-0.18924,0.12421,0.19378,0.97315)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97627,-0.04583,-0.21165,0.00894,0.98504,-0.17208,0.21637,0.16611,0.96208)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99711,-0.03928,-0.06497,0.02898,0.98789,-0.15245,0.07017,0.15013,0.98617)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99256,0.02887,-0.11831,-0.05189,0.97914,-0.19644,0.11018,0.20112,0.97335)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98162,-0.02905,-0.18860,-0.00917,0.98002,-0.19868,0.19061,0.19676,0.96175)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98140,0.18266,0.05904,-0.18214,0.98317,-0.01410,-0.06062,0.00309,0.99816)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99425,0.03688,-0.10051,-0.05695,0.97716,-0.20475,0.09066,0.20930,0.97364)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98623,-0.01911,-0.16428,-0.01765,0.97547,-0.21944,0.16444,0.21932,0.96169)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.94399,0.24966,0.21573,-0.29475,0.93193,0.21126,-0.14830,-0.26302,0.95332)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99590,0.08360,-0.03455,-0.08907,0.97284,-0.21363,0.01575,0.21583,0.97630)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99391,0.02798,-0.10659,-0.05395,0.96693,-0.24927,0.09609,0.25350,0.96255)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10157,0.02462,0.10451,0.96654,-0.23426,-0.00000,0.23556,0.97186)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.90165,0.43247,-0.00001,-0.43246,0.90165)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98669,0.13532,0.09015,-0.15791,0.92970,0.33276,-0.03879,-0.34256,0.93869)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10282,-0.01883,-0.10454,0.97826,-0.17911,0.00000,0.18010,0.98365)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.92471,0.38068,-0.00000,-0.38068,0.92471)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98669,-0.13535,-0.09013,0.15794,0.92970,0.33275,0.03876,-0.34255,0.93870)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99928,0.03195,-0.02035,-0.03664,0.95167,-0.30492,0.00963,0.30544,0.95216)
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
do local kf = Instance.new("Keyframe"); kf.Time = 6.0667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(0.00006,0.86434,-1.24924,1.00000,0.00005,0.00004,-0.00005,0.23670,0.97158,0.00004,-0.97158,0.23670)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00288,-0.00051,0.00293,0.98467,0.17443,0.00000,-0.17443,0.98467)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00179,-0.00363,-0.00054,0.82904,-0.55919,0.00401,0.55919,0.82903)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00206,0.00370,0.00400,0.74314,-0.66912,-0.00137,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00004,0.00004,-0.00002,0.37461,0.92718,-0.00005,-0.92718,0.37461)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00453,0.00016,0.00453,0.99936,-0.03545,-0.00000,0.03545,0.99937)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,-0.00203,0.00003,0.00203,1.27990,-0.01588,-0.00000,0.01588,1.27990)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99999,-0.00453,0.00016,0.00453,0.99936,-0.03545,-0.00000,0.03545,0.99937)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,-0.00203,0.00003,0.00203,1.27990,-0.01588,-0.00000,0.01588,1.27990)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92224,-0.17052,0.34698,-0.01872,0.87673,0.48062,-0.38616,-0.44974,0.80536)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92464,0.16078,-0.34523,0.02822,0.87509,0.48314,0.37979,-0.45648,0.80460)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.92729,0.37433,0.00002,-0.37433,0.92729)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.95637,0.29215,0.00001,-0.29215,0.95637)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00001,0.00001,0.97818,0.20775,0.00001,-0.20775,0.97818)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.32154,0.31292,-0.89363,-0.31295,-0.85568,-0.41215,-0.89375,0.41220,-0.17718)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72667,-0.68636,0.03025,0.68860,0.72097,-0.07575,0.03028,0.07561,0.99681)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.15650,-0.84645,-0.50895,0.78184,-0.20865,0.58754,-0.60349,-0.48983,0.62919)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99777,-0.02171,0.06304,0.03248,0.98400,-0.17519,-0.05823,0.17685,0.98251)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99550,-0.09455,0.00644,0.09474,0.99098,-0.09476,0.00257,0.09494,0.99548)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99392,-0.10806,-0.02092,0.10720,0.99349,-0.03865,0.02496,0.03617,0.99903)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92835,-0.37100,-0.02259,0.36989,0.91618,0.15426,-0.03653,-0.15156,0.98777)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98827,-0.01848,0.15157,0.05021,0.97678,-0.20828,-0.14421,0.21345,0.96625)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97212,0.04785,0.22953,-0.00091,0.97971,-0.20042,-0.23447,0.19463,0.95244)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98406,-0.17779,-0.00410,0.17758,0.98361,-0.03133,0.00960,0.03010,0.99950)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99167,-0.04357,0.12122,0.06996,0.97234,-0.22283,-0.10816,0.22945,0.96729)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97453,0.03894,0.22082,0.00871,0.97748,-0.21083,-0.22406,0.20739,0.95226)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99687,0.03174,0.07238,-0.01762,0.98203,-0.18789,-0.07705,0.18603,0.97952)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99469,-0.05378,0.08775,0.07323,0.96891,-0.23632,-0.07231,0.24149,0.96770)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98250,0.02035,0.18513,0.02575,0.96963,-0.24321,-0.18446,0.24373,0.95214)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98905,0.10350,0.10516,-0.05422,0.91779,-0.39335,-0.13723,0.38334,0.91336)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99468,-0.09512,0.03956,0.10183,0.96604,-0.23748,-0.01563,0.24024,0.97059)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99268,-0.03624,0.11522,0.06730,0.95809,-0.27847,-0.10030,0.28418,0.95351)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.32666,-0.30926,0.89314,0.30946,-0.85784,-0.41027,0.89301,0.41042,-0.18453)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72687,0.68620,-0.02659,-0.68503,0.72554,-0.06678,-0.02649,0.06687,0.99739)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.13290,0.86449,0.48472,-0.77023,-0.21771,0.59949,0.62383,-0.45299,0.63690)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99361,0.11220,0.01184,-0.11222,0.99368,0.00063,-0.01169,-0.00196,0.99993)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99554,0.09397,-0.00795,-0.09430,0.99099,-0.09516,-0.00106,0.09548,0.99543)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99399,0.10768,0.01964,-0.10683,0.99346,-0.04031,-0.02385,0.03797,0.99899)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97253,-0.23031,-0.03374,0.20590,0.91880,-0.33678,0.10856,0.32058,0.94098)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98889,0.02371,-0.14671,-0.05469,0.97598,-0.21091,0.13818,0.21659,0.96644)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97035,-0.05359,-0.23569,0.00748,0.98131,-0.19229,0.24159,0.18483,0.95262)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99695,-0.03399,-0.07029,0.02207,0.98624,-0.16383,0.07489,0.16178,0.98398)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99069,0.03068,-0.13260,-0.05946,0.97392,-0.21894,0.12242,0.22479,0.96669)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97704,-0.03496,-0.21018,-0.01280,0.97504,-0.22168,0.21268,0.21928,0.95220)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97938,0.19318,0.05917,-0.19206,0.98109,-0.02408,-0.06270,0.01222,0.99796)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99281,0.03982,-0.11284,-0.06491,0.97144,-0.22822,0.10053,0.23391,0.96705)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98279,-0.02378,-0.18317,-0.02215,0.96934,-0.24471,0.18338,0.24456,0.95214)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93876,0.26109,0.22487,-0.30764,0.92901,0.20568,-0.15520,-0.26226,0.95243)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99488,0.09294,-0.03982,-0.09978,0.96605,-0.23829,0.01632,0.24104,0.97038)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99239,0.02945,-0.11956,-0.06191,0.95868,-0.27767,0.10644,0.28296,0.95321)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10124,0.02595,0.10451,0.96339,-0.24688,-0.00000,0.24825,0.96870)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.89592,0.44422,-0.00001,-0.44422,0.89592)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98663,0.13561,0.09043,-0.15831,0.92936,0.33351,-0.03881,-0.34337,0.93840)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10306,-0.01748,-0.10454,0.98052,-0.16631,0.00000,0.16722,0.98592)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.92961,0.36856,-0.00000,-0.36855,0.92961)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98662,-0.13564,-0.09040,0.15833,0.92936,0.33351,0.03878,-0.34336,0.93840)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99983,0.01506,-0.01035,-0.01753,0.95101,-0.30868,0.00520,0.30881,0.95111)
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
do local kf = Instance.new("Keyframe"); kf.Time = 6.1333
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(0.00007,0.86993,-1.35004,1.00000,0.00005,0.00004,-0.00005,0.24192,0.97030,0.00004,-0.97030,0.24192)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00033,-0.00006,0.00033,0.98477,0.17386,0.00000,-0.17386,0.98477)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00033,-0.00058,-0.00005,0.82904,-0.55919,0.00067,0.55919,0.82904)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00025,0.00064,0.00061,0.74314,-0.66913,-0.00031,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00004,0.00004,-0.00002,0.37461,0.92718,-0.00005,-0.92718,0.37461)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00046,0.00002,0.00046,0.99939,-0.03493,-0.00000,0.03493,0.99939)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,-0.00021,0.00000,0.00021,1.27990,-0.01565,-0.00000,0.01565,1.27990)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00046,0.00002,0.00046,0.99939,-0.03493,-0.00000,0.03493,0.99939)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,-0.00021,0.00000,0.00021,1.27990,-0.01565,-0.00000,0.01565,1.27990)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92211,-0.17071,0.34723,-0.01881,0.87657,0.48092,-0.38647,-0.44999,0.80507)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92451,0.16097,-0.34549,0.02833,0.87492,0.48344,0.38010,-0.45673,0.80431)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.92719,0.37460,0.00002,-0.37460,0.92718)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.95631,0.29237,0.00001,-0.29237,0.95631)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00001,0.00001,0.97815,0.20791,0.00001,-0.20791,0.97815)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.03343,0.35753,-0.93323,-0.35756,-0.86775,-0.34520,-0.93336,0.34524,0.09881)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.73774,-0.66467,0.11901,0.66684,0.68169,-0.30076,0.11916,0.30021,0.94640)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.12023,-0.87747,-0.46430,0.76402,-0.21681,0.60769,-0.63387,-0.42776,0.64440)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99769,-0.02245,0.06403,0.03353,0.98353,-0.17762,-0.05899,0.17936,0.98201)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99533,-0.09632,0.00665,0.09651,0.99064,-0.09654,0.00271,0.09673,0.99531)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99369,-0.11009,-0.02127,0.10920,0.99324,-0.03940,0.02547,0.03682,0.99900)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92740,-0.37341,-0.02236,0.37227,0.91539,0.15323,-0.03675,-0.15043,0.98794)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98783,-0.01851,0.15444,0.05144,0.97590,-0.21206,-0.14679,0.21743,0.96498)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97107,0.04918,0.23367,-0.00046,0.97894,-0.20413,-0.23879,0.19812,0.95065)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98374,-0.17957,-0.00361,0.17936,0.98323,-0.03300,0.00947,0.03181,0.99945)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99135,-0.04412,0.12358,0.07151,0.97130,-0.22687,-0.11002,0.23374,0.96606)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97357,0.04012,0.22482,0.00934,0.97663,-0.21470,-0.22818,0.21113,0.95045)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99686,0.03056,0.07310,-0.01617,0.98167,-0.18988,-0.07756,0.18810,0.97908)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99449,-0.05458,0.08951,0.07477,0.96774,-0.24062,-0.07349,0.24599,0.96648)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98184,0.02117,0.18852,0.02667,0.96848,-0.24764,-0.18782,0.24817,0.95034)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98913,0.10220,0.10574,-0.05248,0.91701,-0.39539,-0.13738,0.38554,0.91241)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99448,-0.09681,0.04053,0.10377,0.96475,-0.24182,-0.01569,0.24469,0.96947)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99240,-0.03659,0.11747,0.06883,0.95650,-0.28349,-0.10198,0.28941,0.95176)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.08390,-0.35231,0.93214,0.35249,-0.86442,-0.35848,0.93201,0.35866,0.05166)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72858,0.67718,-0.10245,-0.67603,0.69107,-0.25589,-0.10231,0.25614,0.96124)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.11821,0.88058,0.45886,-0.76314,-0.21510,0.60941,0.63539,-0.42219,0.64656)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99342,0.11394,0.01182,-0.11395,0.99349,-0.00021,-0.01176,-0.00114,0.99993)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99537,0.09572,-0.00819,-0.09607,0.99064,-0.09694,-0.00117,0.09727,0.99526)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99376,0.10971,0.01997,-0.10882,0.99321,-0.04109,-0.02434,0.03866,0.99896)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97253,-0.23015,-0.03487,0.20511,0.91810,-0.33914,0.11006,0.32267,0.94009)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98847,0.02385,-0.14949,-0.05600,0.97507,-0.21473,0.14064,0.22063,0.96517)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96923,-0.05501,-0.23993,0.00717,0.98060,-0.19587,0.24605,0.18812,0.95083)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99691,-0.03306,-0.07125,0.02084,0.98593,-0.16585,0.07573,0.16385,0.98357)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99034,0.03096,-0.13514,-0.06084,0.97294,-0.22291,0.12458,0.22898,0.96543)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97617,-0.03606,-0.21398,-0.01350,0.97409,-0.22574,0.21658,0.22325,0.95040)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97901,0.19505,0.05918,-0.19382,0.98070,-0.02585,-0.06309,0.01384,0.99791)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99254,0.04031,-0.11504,-0.06635,0.97036,-0.23237,0.10226,0.23827,0.96580)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98214,-0.02466,-0.18651,-0.02301,0.96819,-0.24917,0.18672,0.24901,0.95033)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93780,0.26311,0.22649,-0.30992,0.92848,0.20467,-0.15644,-0.26214,0.95227)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99468,0.09458,-0.04078,-0.10169,0.96477,-0.24265,0.01640,0.24551,0.96926)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99210,0.02967,-0.12187,-0.06335,0.95712,-0.28268,0.10826,0.28817,0.95144)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10105,0.02667,0.10451,0.96161,-0.25372,-0.00000,0.25512,0.96691)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.89274,0.45057,-0.00001,-0.45057,0.89274)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98662,0.13561,0.09043,-0.15832,0.92935,0.33353,-0.03881,-0.34339,0.93839)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10318,-0.01675,-0.10454,0.98167,-0.15934,0.00000,0.16022,0.98708)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00000,0.00002,0.93220,0.36195,-0.00000,-0.36194,0.93220)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98662,-0.13565,-0.09041,0.15834,0.92935,0.33353,0.03878,-0.34338,0.93840)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00166,-0.00228,-0.00228,0.95106,-0.30901,0.00166,0.30901,0.95106)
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
do local kf = Instance.new("Keyframe"); kf.Time = 6.2333
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(0.00007,0.86993,-1.35004,1.00000,0.00005,0.00004,-0.00005,0.24192,0.97030,0.00004,-0.97030,0.24192)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00001,0.00000,-0.00001,0.98481,0.17365,0.00000,-0.17365,0.98481)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00003,0.00001,0.00003,0.82904,-0.55919,0.00001,0.55919,0.82904)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00003,0.00001,0.00003,0.74314,-0.66913,0.00001,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00004,0.00004,-0.00002,0.37461,0.92718,-0.00005,-0.92718,0.37461)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,0.99939,-0.03490,-0.00000,0.03490,0.99939)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,0.00000,0.00000,0.00000,1.27990,-0.01564,-0.00000,0.01564,1.27990)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,0.99939,-0.03490,-0.00000,0.03490,0.99939)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,0.00000,0.00000,0.00000,1.27990,-0.01564,-0.00000,0.01564,1.27990)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92211,-0.17072,0.34723,-0.01881,0.87657,0.48092,-0.38648,-0.44999,0.80507)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92451,0.16097,-0.34549,0.02833,0.87492,0.48344,0.38010,-0.45673,0.80431)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.92718,0.37461,0.00002,-0.37461,0.92718)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.95630,0.29237,0.00001,-0.29237,0.95630)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00001,0.00001,0.97815,0.20791,0.00001,-0.20791,0.97815)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.03109,0.35746,-0.93333,-0.35749,-0.86813,-0.34434,-0.93346,0.34437,0.10078)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.73797,-0.66429,0.11967,0.66646,0.68127,-0.30255,0.11982,0.30200,0.94574)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.11816,-0.87883,-0.46226,0.76308,-0.21748,0.60862,-0.63538,-0.42463,0.64498)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99768,-0.02256,0.06418,0.03369,0.98346,-0.17797,-0.05910,0.17972,0.98194)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99530,-0.09658,0.00668,0.09677,0.99059,-0.09679,0.00273,0.09698,0.99528)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99366,-0.11039,-0.02132,0.10949,0.99320,-0.03950,0.02554,0.03692,0.99899)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92726,-0.37376,-0.02233,0.37261,0.91528,0.15308,-0.03678,-0.15027,0.98796)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98776,-0.01852,0.15485,0.05162,0.97577,-0.21261,-0.14716,0.21800,0.96479)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97092,0.04938,0.23427,-0.00040,0.97883,-0.20467,-0.23942,0.19863,0.95038)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98369,-0.17983,-0.00354,0.17962,0.98317,-0.03324,0.00946,0.03206,0.99944)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99131,-0.04420,0.12392,0.07173,0.97114,-0.22745,-0.11029,0.23436,0.96587)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97343,0.04029,0.22540,0.00943,0.97651,-0.21526,-0.22878,0.21168,0.95019)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99685,0.03039,0.07320,-0.01596,0.98162,-0.19016,-0.07763,0.18840,0.97902)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99446,-0.05470,0.08977,0.07499,0.96756,-0.24125,-0.07366,0.24664,0.96630)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98175,0.02129,0.18901,0.02680,0.96832,-0.24828,-0.18830,0.24882,0.95007)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98914,0.10201,0.10583,-0.05223,0.91690,-0.39569,-0.13740,0.38586,0.91227)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99445,-0.09706,0.04067,0.10405,0.96457,-0.24245,-0.01569,0.24534,0.96931)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99236,-0.03665,0.11779,0.06905,0.95627,-0.28422,-0.10223,0.29017,0.95150)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.08877,-0.35199,0.93181,0.35217,-0.86394,-0.35994,0.93168,0.36011,0.04728)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72763,0.67838,-0.10120,-0.67723,0.69120,-0.25233,-0.10105,0.25258,0.96231)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.11974,0.87973,0.46011,-0.76402,-0.21430,0.60859,0.63404,-0.42438,0.64645)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99339,0.11419,0.01181,-0.11420,0.99346,-0.00033,-0.01177,-0.00102,0.99993)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99535,0.09598,-0.00822,-0.09632,0.99059,-0.09719,-0.00119,0.09753,0.99523)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99373,0.11001,0.02002,-0.10911,0.99317,-0.04121,-0.02441,0.03876,0.99895)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97253,-0.23012,-0.03503,0.20499,0.91800,-0.33948,0.11028,0.32298,0.93996)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98841,0.02387,-0.14990,-0.05619,0.97493,-0.21529,0.14100,0.22121,0.96498)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96907,-0.05522,-0.24054,0.00712,0.98050,-0.19639,0.24670,0.18860,0.95057)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99691,-0.03292,-0.07138,0.02066,0.98589,-0.16614,0.07585,0.16415,0.98351)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99029,0.03100,-0.13551,-0.06104,0.97279,-0.22349,0.12489,0.22959,0.96524)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97604,-0.03622,-0.21453,-0.01360,0.97395,-0.22633,0.21715,0.22383,0.95013)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97895,0.19532,0.05919,-0.19408,0.98064,-0.02611,-0.06314,0.01407,0.99791)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99250,0.04038,-0.11536,-0.06656,0.97020,-0.23297,0.10251,0.23890,0.96562)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98205,-0.02479,-0.18699,-0.02313,0.96802,-0.24982,0.18720,0.24966,0.95006)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93766,0.26340,0.22673,-0.31025,0.92840,0.20452,-0.15662,-0.26212,0.95224)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99465,0.09482,-0.04092,-0.10196,0.96458,-0.24329,0.01641,0.24615,0.96909)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99206,0.02971,-0.12220,-0.06356,0.95689,-0.28341,0.10852,0.28893,0.95118)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10085,0.02744,0.10451,0.95964,-0.26107,-0.00000,0.26252,0.96493)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00003,0.88926,0.45739,-0.00001,-0.45739,0.88927)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98662,0.13561,0.09043,-0.15832,0.92935,0.33353,-0.03881,-0.34339,0.93839)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10331,-0.01596,-0.10453,0.98286,-0.15182,0.00001,0.15266,0.98828)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00000,0.00002,0.93494,0.35480,-0.00000,-0.35480,0.93494)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98662,-0.13565,-0.09041,0.15834,0.92935,0.33353,0.03878,-0.34338,0.93840)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00030,-0.00110,-0.00005,0.95106,-0.30902,0.00114,0.30901,0.95106)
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
do local kf = Instance.new("Keyframe"); kf.Time = 6.3667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(0.00007,0.86993,-1.35004,1.00000,0.00005,0.00004,-0.00005,0.24192,0.97030,0.00004,-0.97030,0.24192)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00001,0.00000,-0.00001,0.98481,0.17365,0.00000,-0.17365,0.98481)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00003,0.00001,0.00003,0.82904,-0.55919,0.00001,0.55919,0.82904)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00003,0.00001,0.00003,0.74314,-0.66913,0.00001,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00004,0.00004,-0.00002,0.37461,0.92718,-0.00005,-0.92718,0.37461)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,0.99939,-0.03490,-0.00000,0.03490,0.99939)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,0.00000,0.00000,0.00000,1.27990,-0.01564,-0.00000,0.01564,1.27990)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,0.99939,-0.03490,-0.00000,0.03490,0.99939)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,0.00000,0.00000,0.00000,1.27990,-0.01564,-0.00000,0.01564,1.27990)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92211,-0.17072,0.34723,-0.01881,0.87657,0.48092,-0.38648,-0.44999,0.80507)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92451,0.16097,-0.34549,0.02833,0.87492,0.48344,0.38010,-0.45673,0.80431)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.92718,0.37461,0.00002,-0.37461,0.92718)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.95630,0.29237,0.00001,-0.29237,0.95630)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00001,0.00001,0.97815,0.20791,0.00001,-0.20791,0.97815)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.03166,0.35740,-0.93334,-0.35742,-0.86809,-0.34448,-0.93347,0.34452,0.10024)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.73784,-0.66446,0.11953,0.66663,0.68130,-0.30211,0.11968,0.30156,0.94590)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.11816,-0.87883,-0.46226,0.76308,-0.21748,0.60862,-0.63538,-0.42463,0.64498)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99768,-0.02256,0.06418,0.03369,0.98346,-0.17797,-0.05910,0.17972,0.98194)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99530,-0.09658,0.00668,0.09677,0.99059,-0.09679,0.00273,0.09698,0.99528)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99366,-0.11039,-0.02132,0.10949,0.99320,-0.03950,0.02554,0.03692,0.99899)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92726,-0.37376,-0.02233,0.37261,0.91528,0.15308,-0.03678,-0.15027,0.98796)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98776,-0.01852,0.15485,0.05162,0.97577,-0.21261,-0.14716,0.21800,0.96479)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97092,0.04938,0.23427,-0.00040,0.97883,-0.20467,-0.23942,0.19863,0.95038)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98369,-0.17983,-0.00354,0.17962,0.98317,-0.03324,0.00946,0.03206,0.99944)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99131,-0.04420,0.12392,0.07173,0.97114,-0.22745,-0.11029,0.23436,0.96587)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97343,0.04029,0.22540,0.00943,0.97651,-0.21526,-0.22878,0.21168,0.95019)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99685,0.03039,0.07320,-0.01596,0.98162,-0.19016,-0.07763,0.18840,0.97902)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99446,-0.05470,0.08977,0.07499,0.96756,-0.24125,-0.07366,0.24664,0.96630)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98175,0.02129,0.18901,0.02680,0.96832,-0.24828,-0.18830,0.24882,0.95007)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98914,0.10201,0.10583,-0.05223,0.91690,-0.39569,-0.13740,0.38586,0.91227)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99445,-0.09706,0.04067,0.10405,0.96457,-0.24245,-0.01569,0.24534,0.96931)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99236,-0.03665,0.11779,0.06905,0.95627,-0.28422,-0.10223,0.29017,0.95150)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.08844,-0.35203,0.93183,0.35221,-0.86397,-0.35985,0.93170,0.36003,0.04758)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72769,0.67831,-0.10129,-0.67716,0.69118,-0.25258,-0.10115,0.25283,0.96224)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.11974,0.87973,0.46011,-0.76402,-0.21430,0.60859,0.63404,-0.42438,0.64645)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99339,0.11419,0.01181,-0.11420,0.99346,-0.00033,-0.01177,-0.00102,0.99993)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99535,0.09598,-0.00822,-0.09632,0.99059,-0.09719,-0.00119,0.09753,0.99523)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99373,0.11001,0.02002,-0.10911,0.99317,-0.04121,-0.02441,0.03876,0.99895)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97253,-0.23012,-0.03503,0.20499,0.91800,-0.33948,0.11028,0.32298,0.93996)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98841,0.02387,-0.14990,-0.05619,0.97493,-0.21529,0.14100,0.22121,0.96498)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96907,-0.05522,-0.24054,0.00712,0.98050,-0.19639,0.24670,0.18860,0.95057)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99691,-0.03292,-0.07138,0.02066,0.98589,-0.16614,0.07585,0.16415,0.98351)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99029,0.03100,-0.13551,-0.06104,0.97279,-0.22349,0.12489,0.22959,0.96524)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97604,-0.03622,-0.21453,-0.01360,0.97395,-0.22633,0.21715,0.22383,0.95013)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97895,0.19532,0.05919,-0.19408,0.98064,-0.02611,-0.06314,0.01407,0.99791)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99250,0.04038,-0.11536,-0.06656,0.97020,-0.23297,0.10251,0.23890,0.96562)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98205,-0.02479,-0.18699,-0.02313,0.96802,-0.24982,0.18720,0.24966,0.95006)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93766,0.26340,0.22673,-0.31025,0.92840,0.20452,-0.15662,-0.26212,0.95224)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99465,0.09482,-0.04092,-0.10196,0.96458,-0.24329,0.01641,0.24615,0.96909)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99206,0.02971,-0.12220,-0.06356,0.95689,-0.28341,0.10852,0.28893,0.95118)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10074,0.02783,0.10451,0.95864,-0.26474,-0.00000,0.26620,0.96392)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00003,0.88751,0.46079,-0.00001,-0.46078,0.88751)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98662,0.13561,0.09043,-0.15832,0.92935,0.33353,-0.03881,-0.34339,0.93839)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10337,-0.01557,-0.10453,0.98344,-0.14806,0.00001,0.14888,0.98886)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00000,0.00002,0.93629,0.35123,-0.00000,-0.35122,0.93629)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98662,-0.13565,-0.09041,0.15834,0.92935,0.33353,0.03878,-0.34338,0.93840)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00030,-0.00110,-0.00005,0.95106,-0.30902,0.00114,0.30901,0.95106)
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
do local kf = Instance.new("Keyframe"); kf.Time = 6.5667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(0.00007,0.86993,-1.35004,1.00000,0.00005,0.00004,-0.00005,0.24192,0.97030,0.00004,-0.97030,0.24192)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00001,0.00000,-0.00001,0.98481,0.17365,0.00000,-0.17365,0.98481)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00003,0.00001,0.00003,0.82904,-0.55919,0.00001,0.55919,0.82904)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00003,0.00001,0.00003,0.74314,-0.66913,0.00001,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00004,0.00004,-0.00002,0.37461,0.92718,-0.00005,-0.92718,0.37461)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,0.99939,-0.03490,-0.00000,0.03490,0.99939)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,0.00000,0.00000,0.00000,1.27990,-0.01564,-0.00000,0.01564,1.27990)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,0.99939,-0.03490,-0.00000,0.03490,0.99939)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,0.00000,0.00000,0.00000,1.27990,-0.01564,-0.00000,0.01564,1.27990)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92211,-0.17072,0.34723,-0.01881,0.87657,0.48092,-0.38648,-0.44999,0.80507)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92451,0.16097,-0.34549,0.02833,0.87492,0.48344,0.38010,-0.45673,0.80431)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.92718,0.37461,0.00002,-0.37461,0.92718)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.95630,0.29237,0.00001,-0.29237,0.95630)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00001,0.00001,0.97815,0.20791,0.00001,-0.20791,0.97815)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.03256,0.35730,-0.93335,-0.35733,-0.86804,-0.34471,-0.93348,0.34475,0.09940)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.73764,-0.66473,0.11931,0.66690,0.68134,-0.30143,0.11945,0.30088,0.94615)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.11815,-0.87882,-0.46226,0.76309,-0.21748,0.60862,-0.63538,-0.42463,0.64498)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99768,-0.02256,0.06418,0.03369,0.98346,-0.17797,-0.05910,0.17972,0.98194)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99530,-0.09658,0.00668,0.09677,0.99059,-0.09679,0.00273,0.09698,0.99528)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99366,-0.11039,-0.02132,0.10949,0.99320,-0.03950,0.02554,0.03692,0.99899)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92726,-0.37376,-0.02233,0.37261,0.91528,0.15308,-0.03678,-0.15027,0.98796)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98776,-0.01852,0.15485,0.05162,0.97577,-0.21261,-0.14716,0.21800,0.96479)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97092,0.04938,0.23427,-0.00040,0.97883,-0.20467,-0.23942,0.19863,0.95038)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98369,-0.17983,-0.00354,0.17962,0.98317,-0.03324,0.00946,0.03206,0.99944)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99131,-0.04420,0.12392,0.07173,0.97114,-0.22745,-0.11029,0.23436,0.96587)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97343,0.04029,0.22540,0.00943,0.97651,-0.21526,-0.22878,0.21168,0.95019)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99685,0.03039,0.07320,-0.01596,0.98162,-0.19016,-0.07763,0.18840,0.97902)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99446,-0.05470,0.08977,0.07499,0.96756,-0.24125,-0.07366,0.24664,0.96630)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98175,0.02129,0.18901,0.02680,0.96832,-0.24828,-0.18830,0.24882,0.95007)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98914,0.10201,0.10583,-0.05223,0.91690,-0.39569,-0.13740,0.38586,0.91227)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99445,-0.09706,0.04067,0.10405,0.96457,-0.24245,-0.01569,0.24534,0.96931)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99236,-0.03665,0.11779,0.06905,0.95627,-0.28422,-0.10223,0.29017,0.95150)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.08794,-0.35208,0.93186,0.35227,-0.86400,-0.35973,0.93173,0.35990,0.04805)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72777,0.67819,-0.10143,-0.67704,0.69115,-0.25297,-0.10128,0.25322,0.96212)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.11974,0.87973,0.46011,-0.76402,-0.21429,0.60859,0.63404,-0.42438,0.64645)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99339,0.11419,0.01181,-0.11420,0.99346,-0.00033,-0.01177,-0.00102,0.99993)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99535,0.09598,-0.00822,-0.09632,0.99059,-0.09719,-0.00119,0.09753,0.99523)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99373,0.11001,0.02002,-0.10911,0.99317,-0.04121,-0.02441,0.03876,0.99895)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97253,-0.23012,-0.03503,0.20499,0.91800,-0.33948,0.11028,0.32298,0.93996)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98841,0.02387,-0.14990,-0.05619,0.97493,-0.21529,0.14100,0.22121,0.96498)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96907,-0.05522,-0.24054,0.00712,0.98050,-0.19639,0.24670,0.18860,0.95057)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99691,-0.03292,-0.07138,0.02066,0.98589,-0.16614,0.07585,0.16415,0.98352)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99029,0.03100,-0.13551,-0.06104,0.97279,-0.22349,0.12489,0.22959,0.96524)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97604,-0.03622,-0.21453,-0.01360,0.97396,-0.22633,0.21715,0.22383,0.95013)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97895,0.19532,0.05919,-0.19408,0.98064,-0.02611,-0.06314,0.01407,0.99791)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99250,0.04038,-0.11536,-0.06656,0.97020,-0.23297,0.10251,0.23890,0.96562)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98205,-0.02479,-0.18699,-0.02313,0.96802,-0.24982,0.18720,0.24966,0.95006)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93766,0.26340,0.22673,-0.31025,0.92840,0.20452,-0.15662,-0.26212,0.95224)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99465,0.09482,-0.04092,-0.10196,0.96458,-0.24329,0.01641,0.24615,0.96909)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99206,0.02971,-0.12220,-0.06356,0.95689,-0.28341,0.10852,0.28893,0.95118)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10098,0.02696,0.10451,0.96087,-0.25651,-0.00000,0.25792,0.96617)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.89143,0.45316,-0.00001,-0.45315,0.89143)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98662,0.13561,0.09043,-0.15832,0.92935,0.33353,-0.03881,-0.34339,0.93839)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10323,-0.01645,-0.10454,0.98213,-0.15649,0.00001,0.15736,0.98754)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00000,0.00002,0.93325,0.35924,-0.00000,-0.35924,0.93324)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98662,-0.13565,-0.09041,0.15834,0.92935,0.33353,0.03878,-0.34338,0.93840)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00030,-0.00110,-0.00005,0.95106,-0.30902,0.00114,0.30901,0.95106)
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
do local kf = Instance.new("Keyframe"); kf.Time = 6.7667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(0.00007,0.86993,-1.35004,1.00000,0.00005,0.00004,-0.00005,0.24192,0.97030,0.00004,-0.97030,0.24192)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00001,0.00000,-0.00001,0.98481,0.17365,0.00000,-0.17365,0.98481)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00003,0.00001,0.00003,0.82904,-0.55919,0.00001,0.55919,0.82904)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00003,0.00001,0.00003,0.74314,-0.66913,0.00001,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00004,0.00004,-0.00002,0.37461,0.92718,-0.00005,-0.92718,0.37461)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,0.99939,-0.03490,-0.00000,0.03490,0.99939)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,0.00000,0.00000,0.00000,1.27990,-0.01564,-0.00000,0.01564,1.27990)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,0.99939,-0.03490,-0.00000,0.03490,0.99939)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,0.00000,0.00000,0.00000,1.27990,-0.01564,-0.00000,0.01564,1.27990)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92211,-0.17072,0.34723,-0.01881,0.87657,0.48092,-0.38648,-0.44999,0.80507)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92451,0.16097,-0.34549,0.02833,0.87492,0.48344,0.38010,-0.45673,0.80431)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.92718,0.37461,0.00002,-0.37461,0.92718)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.95630,0.29237,0.00001,-0.29237,0.95630)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00001,0.00001,0.97815,0.20791,0.00001,-0.20791,0.97815)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.03347,0.35721,-0.93335,-0.35723,-0.86799,-0.34494,-0.93348,0.34498,0.09854)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.73744,-0.66499,0.11908,0.66716,0.68138,-0.30074,0.11922,0.30019,0.94639)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.11815,-0.87882,-0.46227,0.76309,-0.21749,0.60861,-0.63537,-0.42463,0.64498)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99768,-0.02256,0.06418,0.03369,0.98346,-0.17797,-0.05910,0.17972,0.98194)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99530,-0.09658,0.00668,0.09677,0.99059,-0.09679,0.00273,0.09698,0.99528)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99366,-0.11039,-0.02132,0.10949,0.99320,-0.03950,0.02554,0.03692,0.99899)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92726,-0.37376,-0.02233,0.37261,0.91528,0.15308,-0.03678,-0.15027,0.98796)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98776,-0.01852,0.15485,0.05162,0.97577,-0.21261,-0.14716,0.21800,0.96479)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97092,0.04938,0.23427,-0.00040,0.97883,-0.20467,-0.23942,0.19863,0.95038)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98369,-0.17983,-0.00354,0.17962,0.98317,-0.03324,0.00946,0.03206,0.99944)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99131,-0.04420,0.12392,0.07173,0.97114,-0.22745,-0.11029,0.23436,0.96587)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97343,0.04029,0.22540,0.00943,0.97651,-0.21526,-0.22878,0.21168,0.95019)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99685,0.03039,0.07320,-0.01596,0.98162,-0.19016,-0.07763,0.18840,0.97902)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99446,-0.05470,0.08977,0.07499,0.96756,-0.24125,-0.07366,0.24664,0.96630)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98175,0.02129,0.18901,0.02680,0.96832,-0.24828,-0.18830,0.24882,0.95007)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98914,0.10201,0.10583,-0.05223,0.91690,-0.39569,-0.13740,0.38586,0.91227)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99445,-0.09706,0.04067,0.10405,0.96457,-0.24245,-0.01569,0.24534,0.96931)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99236,-0.03665,0.11779,0.06905,0.95627,-0.28422,-0.10223,0.29017,0.95150)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.08745,-0.35214,0.93188,0.35232,-0.86403,-0.35960,0.93175,0.35977,0.04851)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72786,0.67808,-0.10157,-0.67693,0.69112,-0.25335,-0.10142,0.25360,0.96201)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.11974,0.87973,0.46011,-0.76402,-0.21429,0.60859,0.63404,-0.42438,0.64645)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99339,0.11419,0.01181,-0.11420,0.99346,-0.00033,-0.01177,-0.00102,0.99993)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99535,0.09598,-0.00822,-0.09632,0.99059,-0.09719,-0.00119,0.09753,0.99523)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99373,0.11001,0.02002,-0.10911,0.99317,-0.04121,-0.02441,0.03876,0.99895)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97253,-0.23012,-0.03503,0.20499,0.91800,-0.33948,0.11028,0.32298,0.93996)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98841,0.02387,-0.14990,-0.05619,0.97493,-0.21529,0.14100,0.22121,0.96498)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96907,-0.05522,-0.24054,0.00712,0.98050,-0.19639,0.24670,0.18860,0.95057)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99691,-0.03292,-0.07138,0.02066,0.98589,-0.16614,0.07585,0.16415,0.98352)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99029,0.03100,-0.13551,-0.06104,0.97279,-0.22349,0.12489,0.22959,0.96524)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97604,-0.03622,-0.21453,-0.01360,0.97395,-0.22633,0.21715,0.22383,0.95013)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97895,0.19532,0.05919,-0.19408,0.98064,-0.02611,-0.06314,0.01407,0.99791)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99250,0.04038,-0.11536,-0.06656,0.97020,-0.23297,0.10251,0.23890,0.96562)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98205,-0.02479,-0.18699,-0.02313,0.96802,-0.24982,0.18720,0.24966,0.95006)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93766,0.26340,0.22673,-0.31025,0.92840,0.20452,-0.15662,-0.26212,0.95224)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99465,0.09482,-0.04092,-0.10196,0.96458,-0.24329,0.01641,0.24615,0.96909)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99206,0.02971,-0.12220,-0.06356,0.95689,-0.28341,0.10852,0.28893,0.95118)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10158,0.02461,0.10451,0.96657,-0.23414,-0.00000,0.23543,0.97189)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.90171,0.43235,-0.00001,-0.43234,0.90171)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98662,0.13561,0.09043,-0.15832,0.92935,0.33353,-0.03881,-0.34339,0.93839)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10282,-0.01884,-0.10454,0.97823,-0.17924,0.00000,0.18023,0.98363)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.92466,0.38080,-0.00000,-0.38080,0.92466)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98662,-0.13565,-0.09041,0.15834,0.92935,0.33353,0.03878,-0.34338,0.93840)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00030,-0.00110,-0.00005,0.95106,-0.30902,0.00114,0.30901,0.95106)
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
do local kf = Instance.new("Keyframe"); kf.Time = 6.9667
local poses = {}
poses["HumanoidRootPart"] = Instance.new("Pose"); poses["HumanoidRootPart"].Name = "HumanoidRootPart"; poses["HumanoidRootPart"].Weight = 1; poses["HumanoidRootPart"].CFrame = CFrame.new(0.00007,0.86993,-1.35004,1.00000,0.00005,0.00004,-0.00005,0.24192,0.97030,0.00004,-0.97030,0.24192)
poses["LowerTorso"] = Instance.new("Pose"); poses["LowerTorso"].Name = "LowerTorso"; poses["LowerTorso"].Weight = 1; poses["LowerTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00001,0.00000,-0.00001,0.98481,0.17365,0.00000,-0.17365,0.98481)
poses["UpperTorso"] = Instance.new("Pose"); poses["UpperTorso"].Name = "UpperTorso"; poses["UpperTorso"].Weight = 1; poses["UpperTorso"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00003,0.00001,0.00003,0.82904,-0.55919,0.00001,0.55919,0.82904)
poses["Head"] = Instance.new("Pose"); poses["Head"].Name = "Head"; poses["Head"].Weight = 1; poses["Head"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00003,0.00001,0.00003,0.74314,-0.66913,0.00001,0.66913,0.74314)
poses["Jaw"] = Instance.new("Pose"); poses["Jaw"].Name = "Jaw"; poses["Jaw"].Weight = 1; poses["Jaw"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00004,0.00004,-0.00002,0.37461,0.92718,-0.00005,-0.92718,0.37461)
poses["LeftEye"] = Instance.new("Pose"); poses["LeftEye"].Name = "LeftEye"; poses["LeftEye"].Weight = 1; poses["LeftEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,0.99939,-0.03490,-0.00000,0.03490,0.99939)
poses["LeftPupil"] = Instance.new("Pose"); poses["LeftPupil"].Name = "LeftPupil"; poses["LeftPupil"].Weight = 1; poses["LeftPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,0.00000,0.00000,0.00000,1.27990,-0.01564,-0.00000,0.01564,1.27990)
poses["RightEye"] = Instance.new("Pose"); poses["RightEye"].Name = "RightEye"; poses["RightEye"].Weight = 1; poses["RightEye"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,0.99939,-0.03490,-0.00000,0.03490,0.99939)
poses["RightPupil"] = Instance.new("Pose"); poses["RightPupil"].Name = "RightPupil"; poses["RightPupil"].Weight = 1; poses["RightPupil"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.28000,0.00000,0.00000,0.00000,1.27990,-0.01564,-0.00000,0.01564,1.27990)
poses["LeftEar"] = Instance.new("Pose"); poses["LeftEar"].Name = "LeftEar"; poses["LeftEar"].Weight = 1; poses["LeftEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92211,-0.17072,0.34723,-0.01881,0.87657,0.48092,-0.38648,-0.44999,0.80507)
poses["RightEar"] = Instance.new("Pose"); poses["RightEar"].Name = "RightEar"; poses["RightEar"].Weight = 1; poses["RightEar"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92451,0.16097,-0.34549,0.02833,0.87492,0.48344,0.38010,-0.45673,0.80431)
poses["TopQuill"] = Instance.new("Pose"); poses["TopQuill"].Name = "TopQuill"; poses["TopQuill"].Weight = 1; poses["TopQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.92718,0.37461,0.00002,-0.37461,0.92718)
poses["MidQuill"] = Instance.new("Pose"); poses["MidQuill"].Name = "MidQuill"; poses["MidQuill"].Weight = 1; poses["MidQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00000,-0.00002,0.00001,0.95630,0.29237,0.00001,-0.29237,0.95630)
poses["LowQuill"] = Instance.new("Pose"); poses["LowQuill"].Name = "LowQuill"; poses["LowQuill"].Weight = 1; poses["LowQuill"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00001,-0.00001,0.00001,0.97815,0.20791,0.00001,-0.20791,0.97815)
poses["LeftUpperArm"] = Instance.new("Pose"); poses["LeftUpperArm"].Name = "LeftUpperArm"; poses["LeftUpperArm"].Weight = 1; poses["LeftUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.03442,0.35710,-0.93336,-0.35713,-0.86794,-0.34518,-0.93349,0.34522,0.09764)
poses["LeftLowerArm"] = Instance.new("Pose"); poses["LeftLowerArm"].Name = "LeftLowerArm"; poses["LeftLowerArm"].Weight = 1; poses["LeftLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.73722,-0.66527,0.11884,0.66745,0.68143,-0.30001,0.11898,0.29946,0.94666)
poses["LeftHand"] = Instance.new("Pose"); poses["LeftHand"].Name = "LeftHand"; poses["LeftHand"].Weight = 1; poses["LeftHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.11815,-0.87882,-0.46227,0.76309,-0.21749,0.60861,-0.63537,-0.42464,0.64499)
poses["LeftThumb1"] = Instance.new("Pose"); poses["LeftThumb1"].Name = "LeftThumb1"; poses["LeftThumb1"].Weight = 1; poses["LeftThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99768,-0.02256,0.06418,0.03369,0.98346,-0.17797,-0.05910,0.17972,0.98194)
poses["LeftThumb2"] = Instance.new("Pose"); poses["LeftThumb2"].Name = "LeftThumb2"; poses["LeftThumb2"].Weight = 1; poses["LeftThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99530,-0.09658,0.00668,0.09677,0.99059,-0.09679,0.00273,0.09698,0.99528)
poses["LeftThumb3"] = Instance.new("Pose"); poses["LeftThumb3"].Name = "LeftThumb3"; poses["LeftThumb3"].Weight = 1; poses["LeftThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99366,-0.11039,-0.02132,0.10949,0.99320,-0.03950,0.02554,0.03692,0.99899)
poses["LeftIndex1"] = Instance.new("Pose"); poses["LeftIndex1"].Name = "LeftIndex1"; poses["LeftIndex1"].Weight = 1; poses["LeftIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.92726,-0.37376,-0.02233,0.37261,0.91528,0.15308,-0.03678,-0.15027,0.98796)
poses["LeftIndex2"] = Instance.new("Pose"); poses["LeftIndex2"].Name = "LeftIndex2"; poses["LeftIndex2"].Weight = 1; poses["LeftIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98776,-0.01852,0.15485,0.05162,0.97577,-0.21261,-0.14716,0.21800,0.96479)
poses["LeftIndex3"] = Instance.new("Pose"); poses["LeftIndex3"].Name = "LeftIndex3"; poses["LeftIndex3"].Weight = 1; poses["LeftIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97092,0.04938,0.23427,-0.00040,0.97883,-0.20467,-0.23942,0.19863,0.95038)
poses["LeftMiddle1"] = Instance.new("Pose"); poses["LeftMiddle1"].Name = "LeftMiddle1"; poses["LeftMiddle1"].Weight = 1; poses["LeftMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98369,-0.17983,-0.00354,0.17962,0.98317,-0.03324,0.00946,0.03206,0.99944)
poses["LeftMiddle2"] = Instance.new("Pose"); poses["LeftMiddle2"].Name = "LeftMiddle2"; poses["LeftMiddle2"].Weight = 1; poses["LeftMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99131,-0.04420,0.12392,0.07173,0.97114,-0.22745,-0.11029,0.23436,0.96587)
poses["LeftMiddle3"] = Instance.new("Pose"); poses["LeftMiddle3"].Name = "LeftMiddle3"; poses["LeftMiddle3"].Weight = 1; poses["LeftMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97343,0.04029,0.22540,0.00943,0.97651,-0.21526,-0.22878,0.21168,0.95019)
poses["LeftRing1"] = Instance.new("Pose"); poses["LeftRing1"].Name = "LeftRing1"; poses["LeftRing1"].Weight = 1; poses["LeftRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99685,0.03039,0.07320,-0.01596,0.98162,-0.19016,-0.07763,0.18840,0.97902)
poses["LeftRing2"] = Instance.new("Pose"); poses["LeftRing2"].Name = "LeftRing2"; poses["LeftRing2"].Weight = 1; poses["LeftRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99446,-0.05470,0.08977,0.07499,0.96756,-0.24125,-0.07366,0.24664,0.96630)
poses["LeftRing3"] = Instance.new("Pose"); poses["LeftRing3"].Name = "LeftRing3"; poses["LeftRing3"].Weight = 1; poses["LeftRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98175,0.02129,0.18901,0.02680,0.96832,-0.24828,-0.18830,0.24882,0.95007)
poses["LeftPinky1"] = Instance.new("Pose"); poses["LeftPinky1"].Name = "LeftPinky1"; poses["LeftPinky1"].Weight = 1; poses["LeftPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98914,0.10201,0.10583,-0.05223,0.91690,-0.39569,-0.13740,0.38586,0.91227)
poses["LeftPinky2"] = Instance.new("Pose"); poses["LeftPinky2"].Name = "LeftPinky2"; poses["LeftPinky2"].Weight = 1; poses["LeftPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99445,-0.09705,0.04067,0.10405,0.96457,-0.24245,-0.01569,0.24534,0.96931)
poses["LeftPinky3"] = Instance.new("Pose"); poses["LeftPinky3"].Name = "LeftPinky3"; poses["LeftPinky3"].Weight = 1; poses["LeftPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99236,-0.03665,0.11779,0.06905,0.95627,-0.28422,-0.10223,0.29017,0.95150)
poses["RightUpperArm"] = Instance.new("Pose"); poses["RightUpperArm"].Name = "RightUpperArm"; poses["RightUpperArm"].Weight = 1; poses["RightUpperArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.08694,-0.35219,0.93191,0.35238,-0.86406,-0.35947,0.93178,0.35964,0.04899)
poses["RightLowerArm"] = Instance.new("Pose"); poses["RightLowerArm"].Name = "RightLowerArm"; poses["RightLowerArm"].Weight = 1; poses["RightLowerArm"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.72795,0.67797,-0.10171,-0.67682,0.69109,-0.25374,-0.10156,0.25399,0.96189)
poses["RightHand"] = Instance.new("Pose"); poses["RightHand"].Name = "RightHand"; poses["RightHand"].Weight = 1; poses["RightHand"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.11974,0.87973,0.46010,-0.76402,-0.21429,0.60859,0.63404,-0.42438,0.64645)
poses["RightThumb1"] = Instance.new("Pose"); poses["RightThumb1"].Name = "RightThumb1"; poses["RightThumb1"].Weight = 1; poses["RightThumb1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99339,0.11419,0.01181,-0.11420,0.99346,-0.00033,-0.01177,-0.00102,0.99993)
poses["RightThumb2"] = Instance.new("Pose"); poses["RightThumb2"].Name = "RightThumb2"; poses["RightThumb2"].Weight = 1; poses["RightThumb2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99535,0.09598,-0.00822,-0.09632,0.99059,-0.09719,-0.00119,0.09753,0.99523)
poses["RightThumb3"] = Instance.new("Pose"); poses["RightThumb3"].Name = "RightThumb3"; poses["RightThumb3"].Weight = 1; poses["RightThumb3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99373,0.11001,0.02002,-0.10911,0.99317,-0.04121,-0.02441,0.03876,0.99895)
poses["RightIndex1"] = Instance.new("Pose"); poses["RightIndex1"].Name = "RightIndex1"; poses["RightIndex1"].Weight = 1; poses["RightIndex1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97253,-0.23012,-0.03503,0.20499,0.91800,-0.33948,0.11028,0.32298,0.93996)
poses["RightIndex2"] = Instance.new("Pose"); poses["RightIndex2"].Name = "RightIndex2"; poses["RightIndex2"].Weight = 1; poses["RightIndex2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98841,0.02387,-0.14990,-0.05619,0.97493,-0.21529,0.14100,0.22121,0.96498)
poses["RightIndex3"] = Instance.new("Pose"); poses["RightIndex3"].Name = "RightIndex3"; poses["RightIndex3"].Weight = 1; poses["RightIndex3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.96907,-0.05522,-0.24054,0.00712,0.98050,-0.19639,0.24670,0.18860,0.95057)
poses["RightMiddle1"] = Instance.new("Pose"); poses["RightMiddle1"].Name = "RightMiddle1"; poses["RightMiddle1"].Weight = 1; poses["RightMiddle1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99691,-0.03292,-0.07138,0.02066,0.98589,-0.16614,0.07585,0.16415,0.98352)
poses["RightMiddle2"] = Instance.new("Pose"); poses["RightMiddle2"].Name = "RightMiddle2"; poses["RightMiddle2"].Weight = 1; poses["RightMiddle2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99029,0.03100,-0.13551,-0.06104,0.97279,-0.22349,0.12489,0.22959,0.96524)
poses["RightMiddle3"] = Instance.new("Pose"); poses["RightMiddle3"].Name = "RightMiddle3"; poses["RightMiddle3"].Weight = 1; poses["RightMiddle3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97604,-0.03622,-0.21453,-0.01360,0.97395,-0.22633,0.21715,0.22383,0.95013)
poses["RightRing1"] = Instance.new("Pose"); poses["RightRing1"].Name = "RightRing1"; poses["RightRing1"].Weight = 1; poses["RightRing1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.97895,0.19532,0.05919,-0.19408,0.98064,-0.02611,-0.06314,0.01407,0.99791)
poses["RightRing2"] = Instance.new("Pose"); poses["RightRing2"].Name = "RightRing2"; poses["RightRing2"].Weight = 1; poses["RightRing2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99250,0.04038,-0.11536,-0.06656,0.97020,-0.23297,0.10251,0.23890,0.96562)
poses["RightRing3"] = Instance.new("Pose"); poses["RightRing3"].Name = "RightRing3"; poses["RightRing3"].Weight = 1; poses["RightRing3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98205,-0.02479,-0.18699,-0.02313,0.96802,-0.24982,0.18720,0.24966,0.95006)
poses["RightPinky1"] = Instance.new("Pose"); poses["RightPinky1"].Name = "RightPinky1"; poses["RightPinky1"].Weight = 1; poses["RightPinky1"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.93766,0.26340,0.22673,-0.31025,0.92840,0.20452,-0.15662,-0.26212,0.95224)
poses["RightPinky2"] = Instance.new("Pose"); poses["RightPinky2"].Name = "RightPinky2"; poses["RightPinky2"].Weight = 1; poses["RightPinky2"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99465,0.09482,-0.04092,-0.10196,0.96458,-0.24329,0.01641,0.24615,0.96909)
poses["RightPinky3"] = Instance.new("Pose"); poses["RightPinky3"].Name = "RightPinky3"; poses["RightPinky3"].Weight = 1; poses["RightPinky3"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99206,0.02971,-0.12220,-0.06356,0.95689,-0.28341,0.10852,0.28893,0.95118)
poses["LeftUpperLeg"] = Instance.new("Pose"); poses["LeftUpperLeg"].Name = "LeftUpperLeg"; poses["LeftUpperLeg"].Weight = 1; poses["LeftUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,-0.10230,0.02143,0.10452,0.97341,-0.20383,-0.00000,0.20496,0.97877)
poses["LeftLowerLeg"] = Instance.new("Pose"); poses["LeftLowerLeg"].Name = "LeftLowerLeg"; poses["LeftLowerLeg"].Weight = 1; poses["LeftLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00001,0.00002,0.91477,0.40397,-0.00001,-0.40397,0.91477)
poses["LeftFoot"] = Instance.new("Pose"); poses["LeftFoot"].Name = "LeftFoot"; poses["LeftFoot"].Weight = 1; poses["LeftFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98662,0.13561,0.09043,-0.15832,0.92935,0.33353,-0.03881,-0.34339,0.93839)
poses["RightUpperLeg"] = Instance.new("Pose"); poses["RightUpperLeg"].Name = "RightUpperLeg"; poses["RightUpperLeg"].Weight = 1; poses["RightUpperLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.99452,0.10218,-0.02205,-0.10454,0.97216,-0.20971,0.00000,0.21087,0.97752)
poses["RightLowerLeg"] = Instance.new("Pose"); poses["RightLowerLeg"].Name = "RightLowerLeg"; poses["RightLowerLeg"].Weight = 1; poses["RightLowerLeg"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00002,-0.00000,0.00002,0.91231,0.40950,-0.00000,-0.40950,0.91231)
poses["RightFoot"] = Instance.new("Pose"); poses["RightFoot"].Name = "RightFoot"; poses["RightFoot"].Weight = 1; poses["RightFoot"].CFrame = CFrame.new(0.00000,0.00000,0.00000,0.98662,-0.13565,-0.09041,0.15834,0.92935,0.33353,0.03878,-0.34338,0.93840)
poses["Tail"] = Instance.new("Pose"); poses["Tail"].Name = "Tail"; poses["Tail"].Weight = 1; poses["Tail"].CFrame = CFrame.new(0.00000,0.00000,0.00000,1.00000,-0.00030,-0.00110,-0.00005,0.95106,-0.30902,0.00114,0.30901,0.95106)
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
return "OK kfs=" .. #ks:GetKeyframes()