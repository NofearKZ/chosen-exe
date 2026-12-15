--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemotesModule = require(ReplicatedStorage.Shared.Remotes)
local PlayVictoryEvent = RemotesModule.Events.PlayVictoryScene
local ResetVictoryEvent = RemotesModule.Events.ResetVictoryScene
local FadeVictoryTextEvent = RemotesModule.Events.FadeVictoryText
local ShowMatchSummaryEvent = RemotesModule.Events.ShowMatchSummary
local CloseMatchSummaryEvent = RemotesModule.Events.CloseMatchSummary

-- Киллеры, у которых есть полноценная готовая Win Animation (для всех остальных — фриз + затемнение -> итоги)
local KILLERS_WITH_CUTSCENE: { [string]: boolean } = {
	OriginalX = true,
}

-- Длительность сцены до стоп-кадра по киллеру + удержание MK11 freeze-frame (1.5с) + плавное скрытие текста (0.35с)
local CUTSCENE_TO_FREEZE_BY_KILLER: { [string]: number } = {
	OriginalX = 6.20,
}
local DEFAULT_CUTSCENE_TO_FREEZE_SECONDS = 4.10
local MK11_FREEZE_HOLD_SECONDS = 1.50
local VICTORY_TEXT_FADE_SECONDS = 0.35
local FALLBACK_DARKEN_HOLD_SECONDS = 1.25

export type MatchSummaryPayload = {
	matchMode: "Casual" | "Ranked",
	isWinner: boolean,
	outcome: "Win" | "Loss" | "Draw",
	role: "Killer" | "Survivor",
	reason: string,
	earnedCoins: number,
	characterId: string,
	characterName: string,
	prevMasteryLevel: number,
	prevMasteryXP: number,
	newMasteryLevel: number,
	newMasteryXP: number,
	maxMasteryXP: number,
	prevMMR: number,
	newMMR: number,
	mmrDelta: number,
	superLmsBonus: boolean,
	lobbyTimer: number,
}

local cutsceneGeneration = 0

local MatchVictoryHandler = {}

local function hasVictoryCutscene(killerId: string): boolean
	if KILLERS_WITH_CUTSCENE[killerId] ~= true then
		return false
	end
	local scenesFolder = ReplicatedStorage:FindFirstChild("VictoryScenes")
	local modulesFolder = ReplicatedStorage:FindFirstChild("VictoryScenesModules")
	if scenesFolder == nil or modulesFolder == nil then
		return false
	end
	return scenesFolder:FindFirstChild(killerId) ~= nil and modulesFolder:FindFirstChild(killerId) ~= nil
end

local function setCharacterFrozen(player: Player, frozen: boolean)
	if player.Parent ~= nil then
		player:SetAttribute("VictoryFrozen", if frozen then true else nil)
	end
	local char = player.Character
	if char == nil then
		return
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp ~= nil and hrp:IsA("BasePart") then
		hrp.Anchored = frozen
		if frozen then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum ~= nil then
		if frozen then
			hum.WalkSpeed = 0
			hum.JumpPower = 0
			hum.JumpHeight = 0
			hum.AutoRotate = false
		else
			hum.AutoRotate = true
		end
	end
end

function MatchVictoryHandler.PlayKillerCutscene(
	killerPlayer: Player,
	killerId: string,
	skinId: string,
	onFreezeFrameReady: () -> ()
)
	cutsceneGeneration += 1
	local myGen = cutsceneGeneration

	for _, player in Players:GetPlayers() do
		setCharacterFrozen(player, true)
	end

	-- Если у киллера нет Win Animation: фризим всех игроков, плавно затемняем экран и запускаем подсчёт результатов
	if not hasVictoryCutscene(killerId) then
		PlayVictoryEvent:FireAllClients(killerId, skinId, {
			managedByServer = true,
			fallbackDarken = true,
		})
		task.delay(FALLBACK_DARKEN_HOLD_SECONDS, function()
			if myGen ~= cutsceneGeneration then
				return
			end
			onFreezeFrameReady()
		end)
		return
	end

	PlayVictoryEvent:FireAllClients(killerId, skinId, { managedByServer = true })

	local cutsceneToFreeze = CUTSCENE_TO_FREEZE_BY_KILLER[killerId] or DEFAULT_CUTSCENE_TO_FREEZE_SECONDS

	-- Удерживаем финальный стоп-кадр MK11 ровно 1.5 сек, затем плавно скрываем "I AM GOD" (0.35с)
	-- и только после этого открываем экран подсчёта результатов (без наложений)
	task.delay(cutsceneToFreeze + MK11_FREEZE_HOLD_SECONDS, function()
		if myGen ~= cutsceneGeneration then
			return
		end
		FadeVictoryTextEvent:FireAllClients()
		task.delay(VICTORY_TEXT_FADE_SECONDS, function()
			if myGen ~= cutsceneGeneration then
				return
			end
			onFreezeFrameReady()
		end)
	end)
end

function MatchVictoryHandler.FadeVictoryOverlay()
	FadeVictoryTextEvent:FireAllClients()
end

function MatchVictoryHandler.ShowSummaryToPlayer(player: Player, summaryData: MatchSummaryPayload)
	if player.Parent ~= nil then
		ShowMatchSummaryEvent:FireClient(player, summaryData)
	end
end

function MatchVictoryHandler.CloseSummaryForPlayer(player: Player)
	if player.Parent ~= nil then
		CloseMatchSummaryEvent:FireClient(player)
	end
end

function MatchVictoryHandler.CleanupClient(player: Player)
	setCharacterFrozen(player, false)
	if player.Parent ~= nil then
		CloseMatchSummaryEvent:FireClient(player)
		ResetVictoryEvent:FireClient(player)
	end
end

function MatchVictoryHandler.CleanupClients()
	cutsceneGeneration += 1
	for _, player in Players:GetPlayers() do
		setCharacterFrozen(player, false)
	end
	CloseMatchSummaryEvent:FireAllClients()
	ResetVictoryEvent:FireAllClients()
end

return MatchVictoryHandler
