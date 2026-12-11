--!strict
--[[
	Sfx: plays the uploaded UI / menu / lobby / ability sounds (GameConfigs.Audio.Sfx).

	Sounds go through the SoundService buses that AudioVFXController levels from Settings:
	  UI_*, MENU_*, GACHA_*, QUEUE_*, TT_*  -> Master/UI
	  AMB_*                                  -> Master/Ambience
	  ABL_*                                  -> Master/SFX
	Sfx.play       one-shot, non-positional
	Sfx.playAt     one-shot from a part or attachment (3D)
	Sfx.loop       looped sound the caller keeps (fade it with Sfx.fadeOut)
]]

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)

local Sfx = {}

local ids = GameConfigs.Audio.Sfx :: { [string]: string }
local volumes = GameConfigs.Audio.SfxVolumes :: { [string]: number }
local gains = GameConfigs.Audio.SfxGain :: { [string]: number }

local function ensureGroup(name: string, parent: Instance): SoundGroup
	local existing = parent:FindFirstChild(name)
	if existing ~= nil and existing:IsA("SoundGroup") then
		return existing
	end
	local group = Instance.new("SoundGroup")
	group.Name = name
	group.Volume = 1
	group.Parent = parent
	return group
end

local function busFor(name: string): (SoundGroup, number)
	local master = ensureGroup("Master", SoundService)
	local prefix = string.sub(name, 1, 4)
	if prefix == "AMB_" then
		return ensureGroup("Ambience", master), volumes.Ambience or 0.35
	elseif prefix == "ABL_" then
		return ensureGroup("SFX", master), volumes.Ability or 0.7
	end
	return ensureGroup("UI", master), volumes.UI or 0.5
end

local function make(name: string, parent: Instance, volume: number?, pitch: number?): Sound?
	local id = ids[name]
	if id == nil or id == "" then
		return nil
	end
	local group, base = busFor(name)
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = id
	sound.Volume = base * (volume or 1) * (gains[id] or 1)
	sound.PlaybackSpeed = pitch or 1
	sound.SoundGroup = group
	sound.Parent = parent
	return sound
end

local function playOnce(sound: Sound)
	sound:Play()
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	task.delay(20, function()
		if sound.Parent ~= nil then
			sound:Destroy()
		end
	end)
end

function Sfx.has(name: string): boolean
	local id = ids[name]
	return id ~= nil and id ~= ""
end

function Sfx.play(name: string, volume: number?, pitch: number?): Sound?
	local sound = make(name, SoundService, volume, pitch)
	if sound ~= nil then
		playOnce(sound)
	end
	return sound
end

function Sfx.playAt(name: string, emitter: Instance, volume: number?, pitch: number?, maxDistance: number?): Sound?
	local sound = make(name, emitter, volume, pitch)
	if sound ~= nil then
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = 8
		sound.RollOffMaxDistance = maxDistance or 140
		playOnce(sound)
	end
	return sound
end

-- Starts a looped sound at volume 0 and fades it in. Parent nil = non-positional.
function Sfx.loop(name: string, parent: Instance?, volume: number?, fadeSeconds: number?): Sound?
	local sound = make(name, parent or SoundService, volume, 1)
	if sound == nil then
		return nil
	end
	local target = sound.Volume
	sound.Looped = true
	sound.Volume = 0
	if parent ~= nil and parent ~= SoundService then
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = 10
		sound.RollOffMaxDistance = 160
	end
	sound:Play()
	TweenService:Create(sound, TweenInfo.new(fadeSeconds or 1), { Volume = target }):Play()
	return sound
end

function Sfx.fadeOut(sound: Sound?, seconds: number?)
	if sound == nil or sound.Parent == nil then
		return
	end
	local tween = TweenService:Create(sound, TweenInfo.new(seconds or 0.6), { Volume = 0 })
	tween.Completed:Once(function()
		sound:Destroy()
	end)
	tween:Play()
end

-- Warms the cache so the first click is not silent.
function Sfx.preload(names: { string })
	task.spawn(function()
		local list: { Instance } = {}
		for _, name in names do
			local id = ids[name]
			if id ~= nil and id ~= "" then
				local sound = Instance.new("Sound")
				sound.SoundId = id
				table.insert(list, sound)
			end
		end
		pcall(function()
			ContentProvider:PreloadAsync(list)
		end)
		for _, sound in list do
			sound:Destroy()
		end
	end)
end

return Sfx
