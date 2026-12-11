--!strict
--[[
	MatchTimer (server, one instance per match)
	Counts the 30-minute hard limit (GameConfigs.Match.TimeLimitSeconds = 1800),
	publishes the remaining time as workspace.MatchTimeRemaining and fires Expired once.
	At expiry the match halts; GameManager asks ImpactTracker to arbitrate.

	Usage:
		local timer = MatchTimer.new(GameConfigs.Match.TimeLimitSeconds, getRecipients)
		timer.Tick:Connect(function(elapsed, remaining) end)
		timer.Expired:Connect(function() end)
		timer:Start()
		timer:Stop()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)

local MatchTimer = {}
MatchTimer.__index = MatchTimer

type TimerFields = {
	LimitSeconds: number,
	-- (elapsedSeconds, remainingSeconds), about once per second
	Tick: Signal.Signal<number, number>,
	Expired: Signal.Signal<()>,
	_getRecipients: () -> { Player },
	_startedAt: number,
	_stoppedElapsed: number?,
	_running: boolean,
	_expired: boolean,
}

export type MatchTimer = typeof(setmetatable({} :: TimerFields, MatchTimer))

function MatchTimer.new(limitSeconds: number, getRecipients: () -> { Player }): MatchTimer
	return setmetatable({
		LimitSeconds = limitSeconds,
		Tick = Signal.new(),
		Expired = Signal.new(),
		_getRecipients = getRecipients,
		_startedAt = 0,
		_stoppedElapsed = nil,
		_running = false,
		_expired = false,
	} :: TimerFields, MatchTimer)
end

function MatchTimer.GetElapsed(self: MatchTimer): number
	local stopped = self._stoppedElapsed
	if stopped ~= nil then
		return stopped
	end
	if not self._running then
		return 0
	end
	return os.clock() - self._startedAt
end

function MatchTimer.GetRemaining(self: MatchTimer): number
	return math.max(0, self.LimitSeconds - self:GetElapsed())
end

function MatchTimer.IsExpired(self: MatchTimer): boolean
	return self._expired
end

-- Publishes the remaining time as the workspace attribute MatchTimeRemaining (seconds).
-- (The TimerSync remote had no client listener and only filled the client's event queue.)
function MatchTimer._sync(self: MatchTimer)
	workspace:SetAttribute("MatchTimeRemaining", math.ceil(self:GetRemaining()))
end

function MatchTimer.Start(self: MatchTimer)
	if self._running then
		return
	end
	self._running = true
	self._startedAt = os.clock()
	self:_sync()

	task.spawn(function()
		local lastSync = os.clock()
		while self._running and self._stoppedElapsed == nil do
			task.wait(1)
			if not self._running or self._stoppedElapsed ~= nil then
				break
			end
			local elapsed = self:GetElapsed()
			local remaining = self:GetRemaining()
			self.Tick:Fire(elapsed, remaining)
			if os.clock() - lastSync >= GameConfigs.MatchFlow.TimerSyncSeconds then
				lastSync = os.clock()
				self:_sync()
			end
			if remaining <= 0 and not self._expired then
				self._expired = true
				self:Stop()
				self.Expired:Fire()
			end
		end
	end)
end

-- Freezes the timer (keeps the elapsed time readable).
function MatchTimer.Stop(self: MatchTimer)
	if self._stoppedElapsed == nil and self._running then
		self._stoppedElapsed = os.clock() - self._startedAt
	end
end

function MatchTimer.Destroy(self: MatchTimer)
	self:Stop()
	self._running = false
	workspace:SetAttribute("MatchTimeRemaining", nil)
	self.Tick:DisconnectAll()
	self.Expired:DisconnectAll()
end

return MatchTimer
