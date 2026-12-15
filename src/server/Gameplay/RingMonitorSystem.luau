--!strict
--[[
	RingMonitorSystem (server, one instance per match)
	Manages the 4 breakable Sonic-style Ring Monitors placed in Workspace.RingMonitors.
	  - Survivors can break any intact monitor by stomping/jumping onto it from above
	    (with classic upward Sonic bounce!) or dashing/SpinJumping through it at speed (>= 36).
	  - Breaking a monitor immediately switches it to BrokenVisual, disables its collider,
	    awards GameConfigs.Rings.RingMonitorReward (10) Rings, and plays MonitorBreak VFX/SFX.
	  - Resets all 4 monitors back to Intact on match start and match cleanup.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfigs = require(ReplicatedStorage.Shared.Configs.GameConfigs)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local CHECK_INTERVAL = 0.05
local REWARD_RINGS = GameConfigs.Rings.RingMonitorReward or 10

export type MonitorContext = {
	CanBreak: (Player) -> boolean,
	GrantRings: (Player, number, Vector3) -> (),
}

type MonitorEntry = {
	Model: Model,
	Hitbox: BasePart,
	Position: Vector3,
	IntactFolder: Folder?,
	BrokenFolder: Folder?,
	Broken: boolean,
}

local RingMonitorSystem = {}
RingMonitorSystem.__index = RingMonitorSystem

type Fields = {
	_context: MonitorContext,
	_monitors: { MonitorEntry },
	_conn: RBXScriptConnection?,
	_running: boolean,
	_destroyed: boolean,
}

export type RingMonitorSystem = typeof(setmetatable({} :: Fields, RingMonitorSystem))

local function setFolderVisible(folder: Folder?, visible: boolean, brokenMode: boolean)
	if folder == nil then
		return
	end
	for _, desc in folder:GetDescendants() do
		if desc:IsA("BasePart") then
			if visible then
				local attrName = if brokenMode then "BrokenTransparency" else "OrigTransparency"
				local restored = desc:GetAttribute(attrName)
				desc.Transparency = if type(restored) == "number" then restored else 0
			else
				desc.Transparency = 1
			end
		elseif desc:IsA("SurfaceGui") then
			desc.Enabled = visible
		elseif desc:IsA("PointLight") then
			desc.Enabled = visible
		elseif desc:IsA("ParticleEmitter") then
			desc.Enabled = visible and brokenMode
		end
	end
end

local function applyMonitorState(entry: MonitorEntry, broken: boolean)
	entry.Broken = broken
	entry.Model:SetAttribute("Broken", broken)
	entry.Hitbox.CanCollide = not broken
	setFolderVisible(entry.IntactFolder, not broken, false)
	setFolderVisible(entry.BrokenFolder, broken, true)
end

local function discoverMonitors(): { MonitorEntry }
	local out: { MonitorEntry } = {}
	local folderName = GameConfigs.World.RingMonitors or "RingMonitors"
	local folder = workspace:FindFirstChild(folderName)
	if folder == nil then
		return out
	end

	for _, child in folder:GetChildren() do
		if child:IsA("Model") then
			local hitbox = child.PrimaryPart or child:FindFirstChild("Hitbox")
			if hitbox ~= nil and hitbox:IsA("BasePart") then
				local intactF = child:FindFirstChild("IntactVisual")
				local brokenF = child:FindFirstChild("BrokenVisual")
				local entry: MonitorEntry = {
					Model = child,
					Hitbox = hitbox,
					Position = hitbox.Position,
					IntactFolder = if intactF ~= nil and intactF:IsA("Folder") then intactF else nil,
					BrokenFolder = if brokenF ~= nil and brokenF:IsA("Folder") then brokenF else nil,
					Broken = false,
				}
				applyMonitorState(entry, false)
				table.insert(out, entry)
			end
		end
	end

	return out
end

function RingMonitorSystem.new(context: MonitorContext): RingMonitorSystem
	local self = setmetatable({
		_context = context,
		_monitors = discoverMonitors(),
		_conn = nil,
		_running = false,
		_destroyed = false,
	} :: Fields, RingMonitorSystem)
	return self
end

function RingMonitorSystem._step(self: RingMonitorSystem)
	for _, entry in self._monitors do
		if entry.Broken or entry.Model.Parent == nil then
			continue
		end

		local monPos = entry.Position
		for _, plr in Players:GetPlayers() do
			if not self._context.CanBreak(plr) then
				continue
			end
			local char = plr.Character
			if char == nil then
				continue
			end
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if hrp == nil or not hrp:IsA("BasePart") then
				continue
			end
			local hum = char:FindFirstChildOfClass("Humanoid")

			local delta = hrp.Position - monPos
			local horizDist = Vector2.new(delta.X, delta.Z).Magnitude
			local dy = delta.Y
			local vel = hrp.AssemblyLinearVelocity
			local horizSpeed = Vector2.new(vel.X, vel.Z).Magnitude

			-- A: Classic Sonic jump / stomp from above onto monitor top
			local isAirborne = hum ~= nil and hum.FloorMaterial == Enum.Material.Air
			local topStomp = horizDist <= 4.3
				and dy >= 1.0
				and dy <= 6.0
				and (vel.Y <= 4.5 or isAirborne)

			-- B: High-speed dash / SpinJump / RingBoost straight into monitor
			local speedSmash = delta.Magnitude <= 5.4
				and (plr:GetAttribute("RingBoostActive") == true or horizSpeed >= 36)

			if topStomp or speedSmash then
				applyMonitorState(entry, true)
				if topStomp then
					Remotes.Events.ApplyKnockback:FireClient(
						plr,
						Vector3.new(vel.X * 0.85, 42, vel.Z * 0.85)
					)
				end
				self._context.GrantRings(plr, REWARD_RINGS, monPos)
				break
			end
		end
	end
end

function RingMonitorSystem.Start(self: RingMonitorSystem)
	if self._running or self._destroyed then
		return
	end
	self._running = true

	local accum = 0
	self._conn = RunService.Heartbeat:Connect(function(dt: number)
		if not self._running then
			return
		end
		accum += dt
		if accum < CHECK_INTERVAL then
			return
		end
		accum = 0
		self:_step()
	end)
end

function RingMonitorSystem.Destroy(self: RingMonitorSystem)
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._running = false
	if self._conn ~= nil then
		self._conn:Disconnect()
		self._conn = nil
	end
	for _, entry in self._monitors do
		if entry.Model.Parent ~= nil then
			applyMonitorState(entry, false)
		end
	end
	table.clear(self._monitors)
end

return RingMonitorSystem
