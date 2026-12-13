--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local PlayVictoryEvent = Remotes:WaitForChild("PlayVictoryScene") :: RemoteEvent
local ResetVictoryEvent = Remotes:WaitForChild("ResetVictoryScene") :: RemoteEvent

local FREEZE_FRAME_DELAY = 4.6

local MatchVictoryHandler = {}

function MatchVictoryHandler.PlayKillerCutscene(
	killerPlayer: Player,
	killerId: string,
	skinId: string,
	onFreezeFrameReady: () -> ()
)
	for _, player in Players:GetPlayers() do
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if hrp then
			hrp.Anchored = true
		end
	end

	PlayVictoryEvent:FireAllClients(killerId, skinId, {})

	task.delay(FREEZE_FRAME_DELAY, onFreezeFrameReady)
end

function MatchVictoryHandler.CleanupClients()
	ResetVictoryEvent:FireAllClients()
end

return MatchVictoryHandler
