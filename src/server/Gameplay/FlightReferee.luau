--!strict
--[[
	FlightReferee (server)
	Characters are client-owned, so flight runs on the client (MovementController) and the
	server checks it after the fact, the same way ShowdownCombat referees the Super. This
	one covers every other flyer FlightRules allows: a flying killer (Cursed Plush passive)
	and a survivor inside a flight ability's window (Propeller Lift, Ear Glide).

	  Altitude  root more than MaxAltitude + SuperFlightAltitudeTolerance above the surface
	            below for ALTITUDE_STRIKE_TICKS ticks in a row (not while falling, not on a
	            spring launch arc) -> snapped down to the cap.
	  Airtime   a server-side meter mirrors the client's: airtime past the jump grace drains
	            it, ground time refills it (a window does not refill). Out of meter and still
	            airborne past meter + grace + slack -> snapped to the ground.
	  After a snap-down FlightLockedUntil blocks flight for SuperFlightLockSeconds.

	A flyer whose window has just ended stays tracked for WINDOW_TAIL_SECONDS, so a client
	cannot keep flying by ignoring the window's end. AbilityManager ticks it (0.1 s).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local FlightRules = require(ReplicatedStorage.Shared.Util.FlightRules)

local Movement = GameConfigs.Movement

local AIRBORNE_SLACK_STUDS = 1.5 -- root height above standing height that counts as airborne
local GROUND_PROBE_EXTRA_STUDS = 40
local GROUND_PROBE_THICKNESS = 0.2
local ALTITUDE_STRIKE_TICKS = 3 -- ticks (0.1 s) in a row over the cap before a snap-down
local LAUNCH_CLIMB_FACTOR = 1.5 -- rising faster than flight climb x this is a launch (spring)
local LAUNCH_EXEMPT_EXTRA_SECONDS = 0.6
local FALLING_SPEED = 20 -- sinking faster than this is a fall, not a hover
local WINDOW_TAIL_SECONDS = 4 -- an ended ability window is still refereed this long
local R6_LEG_HEIGHT = 2
local LOG_INTERVAL_SECONDS = 2

type Track = {
	Profile: FlightRules.Profile,
	Energy: number,
	AirborneFor: number,
	GroundedFor: number,
	OverCapTicks: number,
	ExemptUntil: number, -- os.clock()
	TailUntil: number, -- os.clock(); for an ended window
}

type Fields = {
	_tracks: { [Player]: Track },
	_logAt: number,
}

local FlightReferee = {}
FlightReferee.__index = FlightReferee

export type FlightReferee = typeof(setmetatable({} :: Fields, FlightReferee))

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

local function standingHeight(humanoid: Humanoid, root: BasePart): number
	local legs = if humanoid.RigType == Enum.HumanoidRigType.R6 then R6_LEG_HEIGHT else humanoid.HipHeight
	return legs + root.Size.Y / 2
end

local function extendDeadline(player: Player, name: string, untilTime: number)
	local existing = player:GetAttribute(name)
	if type(existing) ~= "number" or untilTime > existing then
		player:SetAttribute(name, untilTime)
	end
end

function FlightReferee.new(): FlightReferee
	return setmetatable({
		_tracks = {},
		_logAt = 0,
	} :: Fields, FlightReferee)
end

-- Root height above the highest surface (water included) under the root's footprint.
local function probeGround(root: BasePart, maxDistance: number, params: RaycastParams): (number, RaycastResult?)
	local width = math.max(root.Size.X, root.Size.Z)
	local hit = workspace:Blockcast(
		CFrame.new(root.Position),
		Vector3.new(width, GROUND_PROBE_THICKNESS, width),
		Vector3.new(0, -maxDistance, 0),
		params
	)
	if hit == nil then
		return math.huge, nil
	end
	return root.Position.Y - hit.Position.Y, hit
end

local function worldParams(): RaycastParams
	local ignore: { Instance } = {}
	for _, p in Players:GetPlayers() do
		if p.Character ~= nil then
			table.insert(ignore, p.Character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	params.IgnoreWater = false
	return params
end

function FlightReferee.Update(self: FlightReferee, players: { Player }, dt: number)
	local now = serverNow()
	local clock = os.clock()
	local params: RaycastParams? = nil
	local seen: { [Player]: boolean } = {}
	for _, player in players do
		if player.Parent == nil then
			continue
		end
		local profile = FlightRules.ForPlayer(player, now)
		local track = self._tracks[player]
		if profile ~= nil and profile.Kind == "Super" then
			-- ShowdownCombat referees the Super.
			self._tracks[player] = nil
			continue
		end
		if profile ~= nil then
			if track == nil or track.Profile.Key ~= profile.Key then
				track = {
					Profile = profile,
					Energy = profile.EnergySeconds,
					AirborneFor = 0,
					GroundedFor = 0,
					OverCapTicks = 0,
					ExemptUntil = 0,
					TailUntil = 0,
				}
				self._tracks[player] = track
			else
				track.Profile = profile
			end
			track.TailUntil = clock + WINDOW_TAIL_SECONDS
		elseif track == nil or track.Profile.Kind ~= "Ability" or clock > track.TailUntil then
			self._tracks[player] = nil
			continue
		end
		assert(track ~= nil)
		seen[player] = true
		local character = player.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		local rootInstance = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if humanoid == nil or rootInstance == nil or not rootInstance:IsA("BasePart") or rootInstance.Anchored then
			continue
		end
		local root = rootInstance :: BasePart
		if params == nil then
			params = worldParams()
		end
		assert(params ~= nil)
		self:_referee(player, track, profile ~= nil, humanoid, root, params, dt, clock)
	end
	for player in self._tracks do
		if not seen[player] then
			self._tracks[player] = nil
		end
	end
end

function FlightReferee._referee(
	self: FlightReferee,
	player: Player,
	track: Track,
	windowOpen: boolean,
	humanoid: Humanoid,
	root: BasePart,
	params: RaycastParams,
	dt: number,
	clock: number
)
	local profile = track.Profile
	local cap = profile.MaxAltitude
	local tolerance = Movement.SuperFlightAltitudeTolerance
	local standHeight = standingHeight(humanoid, root)
	local altitude, ground = probeGround(root, cap + tolerance + GROUND_PROBE_EXTRA_STUDS, params)
	local airborne = altitude > standHeight + AIRBORNE_SLACK_STUDS

	-- Meter: airtime past the jump grace drains it; a refilling profile refills on the ground.
	if airborne then
		track.GroundedFor = 0
		track.AirborneFor += dt
		local drain = math.min(dt, math.max(0, track.AirborneFor - Movement.SuperFlightServerGraceSeconds))
		track.Energy = math.max(0, track.Energy - drain)
	else
		track.AirborneFor = 0
		track.GroundedFor += dt
		if profile.Refills and track.GroundedFor >= Movement.SuperFlightRefillDelaySeconds then
			track.Energy = math.min(profile.EnergySeconds, track.Energy + Movement.SuperFlightRefillPerSecond * dt)
		end
	end
	if not windowOpen then
		track.Energy = 0
	end

	-- A spring / pad launch rises much faster than flight climbs: its arc is exempt.
	local riseSpeed = root.AssemblyLinearVelocity.Y
	if riseSpeed > profile.ClimbSpeed * LAUNCH_CLIMB_FACTOR then
		local arcSeconds = 2 * riseSpeed / math.max(workspace.Gravity, 1)
		track.ExemptUntil = math.max(track.ExemptUntil, clock + arcSeconds + LAUNCH_EXEMPT_EXTRA_SECONDS)
	end
	if ground == nil then
		track.OverCapTicks = 0
		return
	end
	local exempt = clock < track.ExemptUntil
	if not exempt and riseSpeed > -FALLING_SPEED and altitude > cap + tolerance then
		track.OverCapTicks += 1
	else
		track.OverCapTicks = 0
	end
	local airtimeLimit = profile.EnergySeconds + Movement.SuperFlightServerGraceSeconds + Movement.SuperFlightServerSlackSeconds
	local snapY: number? = nil
	if track.OverCapTicks >= ALTITUDE_STRIKE_TICKS then
		snapY = ground.Position.Y + cap
	elseif not exempt and track.Energy <= 0 and track.AirborneFor > airtimeLimit and riseSpeed > -FALLING_SPEED then
		snapY = ground.Position.Y + standHeight
	end
	if snapY == nil then
		return
	end
	local velocity = root.AssemblyLinearVelocity
	root.CFrame = CFrame.new(root.Position.X, snapY, root.Position.Z) * root.CFrame.Rotation
	root.AssemblyLinearVelocity = Vector3.new(velocity.X, math.min(velocity.Y, 0), velocity.Z)
	track.OverCapTicks = 0
	extendDeadline(player, "FlightLockedUntil", serverNow() + Movement.SuperFlightLockSeconds)
	if clock >= self._logAt then
		self._logAt = clock + LOG_INTERVAL_SECONDS
		warn(
			string.format(
				"[FlightReferee] %s (%s) snapped down (altitude %.1f, airtime %.1fs, meter %.1fs)",
				player.Name,
				profile.Kind,
				altitude,
				track.AirborneFor,
				track.Energy
			)
		)
	end
end

function FlightReferee.Clear(self: FlightReferee)
	table.clear(self._tracks)
end

return FlightReferee
