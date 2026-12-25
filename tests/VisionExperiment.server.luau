-- Controlled comparison of two visibility checks. It uses the game's own Vision module.
-- Condition A: distance and view angle. Condition B: the same plus a raycast.
-- This script exists only in experiment.project.json and never in the game build.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local Config = require(ReplicatedStorage.Shared.Config)
local Vision = require(ReplicatedStorage.Shared.Vision)
local Build = require(script.Parent.Build)
local GuardModel = require(script.Parent.GuardModel)

local REPEATS = 5
local RANGE, HALF_ANGLE = Config.Guard.Range, Config.Guard.HalfAngle

-- The guard is anchored and faces -Z. No patrol, hearing or detection timer runs.
local guard, root = GuardModel.create(Vector3.new(0, 3, 0))
root.Anchored = true
root.CFrame = CFrame.new(0, 3, 0)
local eye = root.CFrame * CFrame.new(0, Config.Guard.EyeHeight, 0)

local dummy = Instance.new("Model")
dummy.Name = "TestDummy"
local blue = Color3.fromRGB(70, 130, 200)
local target = Build.part(dummy, Vector3.new(2, 2, 1), CFrame.new(0, 3, 0), { name = "Target", color = blue })
Build.part(dummy, Vector3.new(1.8, 2, 0.9), CFrame.new(0, 1, 0), { name = "Legs", color = Color3.fromRGB(50, 60, 90) })
Build.part(dummy, Vector3.new(1.2, 1.2, 1.2), CFrame.new(0, 4.6, 0), { name = "Head", color = Color3.fromRGB(240, 200, 160), shape = Enum.PartType.Ball })
dummy.PrimaryPart = target
dummy.Parent = workspace

local wall = Build.part(nil :: any, Vector3.new(1, 10, 12), CFrame.new(0, 5, -10) * CFrame.Angles(0, math.pi / 2, 0), {
	name = "SolidWall", color = Color3.fromRGB(170, 70, 60), material = Enum.Material.Brick,
})

local ray = Build.part(workspace, Vector3.one, CFrame.new(), { name = "RayDisplay", collide = false, material = Enum.Material.Neon, shadow = false })
ray.CanQuery = false
local board = Build.part(workspace, Vector3.new(0.4, 7, 22), CFrame.new(-14, 15, -10), { name = "ResultBoard", color = Color3.fromRGB(30, 34, 58) })
Build.sign(board, Enum.NormalId.Right, "", Color3.new(1, 1, 1))
local boardLabel = board:FindFirstChildWhichIsA("TextLabel", true) :: TextLabel

local function measure(name: string, targetPosition: Vector3, useWall: boolean)
	wall.Parent = if useWall then workspace else nil
	dummy:PivotTo(CFrame.new(targetPosition))
	RunService.Heartbeat:Wait() -- let the physics world pick up the move

	local ignore: { Instance } = { guard, dummy }
	local countA, countB = 0, 0
	local hit: RaycastResult?
	for _ = 1, REPEATS do
		if Vision.inRangeAndAngle(eye, targetPosition, RANGE, HALF_ANGLE) then
			countA += 1
		end
		if Vision.canSee(eye, targetPosition, RANGE, HALF_ANGLE, ignore) then
			countB += 1
		end
		hit = Vision.findObstruction(eye.Position, targetPosition, ignore)
	end

	local offset = targetPosition - eye.Position
	local angle = math.deg(math.acos(math.clamp(eye.LookVector:Dot(offset.Unit), -1, 1)))
	local finish = if hit then hit.Position else targetPosition
	local length = (finish - eye.Position).Magnitude
	ray.Size = Vector3.new(0.15, 0.15, length)
	ray.CFrame = CFrame.lookAt(eye.Position, finish) * CFrame.new(0, 0, -length / 2)
	ray.Color = if hit then Color3.fromRGB(255, 70, 60) else Color3.fromRGB(80, 230, 120)
	boardLabel.Text = `{name}\nA: {countA}/{REPEATS} seen   B: {countB}/{REPEATS} seen`

	print(string.format(
		"[Experiment] case=%s target=(%g, %g, %g) distance=%.2f angle=%.1f wall=%s rayHit=%s A_true=%d/%d B_true=%d/%d",
		name, targetPosition.X, targetPosition.Y, targetPosition.Z, offset.Magnitude, angle, tostring(useWall),
		if hit then `{hit.Instance.Name} at ({string.format("%.2f, %.2f, %.2f", hit.Position.X, hit.Position.Y, hit.Position.Z)})` else "none",
		countA, REPEATS, countB, REPEATS
	))
end

local CASES = {
	{ name = "clear path", position = Vector3.new(0, 3, -20), wall = false },
	{ name = "solid wall", position = Vector3.new(0, 3, -20), wall = true },
	{ name = "behind guard", position = Vector3.new(0, 3, 20), wall = false },
	{ name = "out of range", position = Vector3.new(0, 3, -50), wall = false },
}

print(string.format("[Experiment] eye=(%g, %g, %g) facing=-Z range=%g halfAngle=%g repeats=%d target=test dummy, not a player",
	eye.X, eye.Y, eye.Z, RANGE, HALF_ANGLE, REPEATS))
for _, case in CASES do
	measure(case.name, case.position, case.wall)
end
print("[Experiment] finished")

-- For screenshots: set the Workspace attribute "Case" to 1-4 to show and measure one case again.
workspace:GetAttributeChangedSignal("Case"):Connect(function()
	local case = CASES[workspace:GetAttribute("Case")]
	if case then
		measure(case.name, case.position, case.wall)
	end
end)
