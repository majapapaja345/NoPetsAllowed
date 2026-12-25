-- Swings the guard's arms and legs. This is only visual, so each client does it locally.
local RunService = game:GetService("RunService")

local GuardAnimation = {}

function GuardAnimation.start(guard: Model)
	local root = guard:WaitForChild("HumanoidRootPart") :: BasePart
	local limbs = {
		LeftHip = 0.75, RightHip = -0.75, LeftShoulder = -0.55, RightShoulder = 0.3,
	}
	local motors = {}
	for name in limbs do
		motors[name] = root:WaitForChild(name)
	end
	local phase = 0
	RunService.PreSimulation:Connect(function(dt)
		local speed = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
		phase += speed * dt * 0.75
		local strength = math.clamp(speed / 8, 0, 1.2)
		for name, amount in limbs do
			motors[name].Transform = CFrame.Angles(math.sin(phase) * amount * strength, 0, 0)
		end
	end)
end

return GuardAnimation
