-- The guard's eyesight. The game and the experiment both call these functions.
local Vision = {}

-- Condition A: is the target close enough and inside the view angle?
-- eye looks along its negative Z axis. halfAngle is in degrees.
function Vision.inRangeAndAngle(eye: CFrame, target: Vector3, range: number, halfAngle: number): boolean
	local offset = target - eye.Position
	local distance = offset.Magnitude
	if distance > range then
		return false
	end
	if distance < 0.01 then
		return true
	end
	return eye.LookVector:Dot(offset.Unit) >= math.cos(math.rad(halfAngle))
end

-- Returns the first solid thing between two points, or nil if the path is clear.
-- ignore holds the guard, all characters and the duck.
function Vision.findObstruction(from: Vector3, to: Vector3, ignore: { Instance }): RaycastResult?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true -- decoration without collision does not hide anyone
	return workspace:Raycast(from, to - from, params)
end

-- Condition B: condition A plus a clear line of sight.
function Vision.canSee(
	eye: CFrame,
	target: Vector3,
	range: number,
	halfAngle: number,
	ignore: { Instance }
): (boolean, RaycastResult?)
	if not Vision.inRangeAndAngle(eye, target, range, halfAngle) then
		return false, nil
	end
	local hit = Vision.findObstruction(eye.Position, target, ignore)
	return hit == nil, hit
end

return Vision
