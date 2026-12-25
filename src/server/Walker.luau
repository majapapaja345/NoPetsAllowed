-- Walks a Humanoid along a computed path and notices when it is stuck.
local PathfindingService = game:GetService("PathfindingService")

local ARRIVE_DISTANCE = 2.5
local REPLAN_INTERVAL = 0.35

local Walker = {}
Walker.__index = Walker

local function flat(a: Vector3, b: Vector3): number
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

function Walker.new(humanoid: Humanoid, root: BasePart)
	local self = setmetatable({}, Walker)
	self.humanoid = humanoid
	self.root = root
	self.path = PathfindingService:CreatePath({ AgentRadius = 2.2, AgentHeight = 6, AgentCanJump = false })
	self.waypoints = {}
	self.index = 1
	self.target = nil :: Vector3?
	self.plannedFor = nil :: Vector3?
	self.planning = false
	self.lastPlan = 0
	self.checkTime = 0
	self.checkPosition = root.Position
	self.stuckCount = 0
	self.lastStatus = "None" -- result of the latest path request, useful in the log
	return self
end

function Walker:goTo(target: Vector3)
	if not self.target or flat(self.target, target) > 6 then
		self.stuckCount = 0
		self.checkTime = os.clock()
		self.checkPosition = self.root.Position
	end
	self.target = target
end

function Walker:stop()
	self.target = nil
	self.plannedFor = nil
	self.waypoints = {}
	self.humanoid:MoveTo(self.root.Position)
end

function Walker:plan()
	if self.planning or os.clock() - self.lastPlan < REPLAN_INTERVAL then
		return
	end
	self.planning = true
	self.lastPlan = os.clock()
	local target = self.target
	self.plannedFor = target
	task.spawn(function()
		local ok = pcall(self.path.ComputeAsync, self.path, self.root.Position, target)
		if ok and self.path.Status == Enum.PathStatus.Success and self.target then
			self.waypoints = self.path:GetWaypoints()
			self.index = 2 -- the first waypoint is the current position
		end
		self.lastStatus = if ok then self.path.Status.Name else "Error"
		-- Time spent waiting for a path does not count as being stuck.
		self.checkTime = os.clock()
		self.checkPosition = self.root.Position
		self.planning = false
	end)
end

-- Returns "Idle", "Moving", "Arrived" or "Blocked".
function Walker:update(): string
	local target = self.target
	if not target then
		return "Idle"
	end
	local position = self.root.Position
	if flat(position, target) < ARRIVE_DISTANCE then
		self:stop()
		return "Arrived"
	end
	if not self.plannedFor or flat(self.plannedFor, target) > 1.5 then
		self:plan()
	end

	local waypoint = self.waypoints[self.index]
	while waypoint and flat(position, waypoint.Position) < 1.6 do
		self.index += 1
		waypoint = self.waypoints[self.index]
	end
	if waypoint then
		self.humanoid:MoveTo(waypoint.Position)
	end

	if not self.planning and os.clock() - self.checkTime > 1 then
		if flat(position, self.checkPosition) < 0.8 then
			self.stuckCount += 1
			self.plannedFor = nil
		else
			self.stuckCount = 0
		end
		self.checkTime = os.clock()
		self.checkPosition = position
		if self.stuckCount >= 3 then
			self.stuckCount = 0
			self:stop()
			return "Blocked"
		end
	end
	return "Moving"
end

return Walker
