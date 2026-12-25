-- The night guard: a big uniform, a small cap and a serious moustache.
local Build = require(script.Parent.Build)

local COAT = Color3.fromRGB(44, 58, 112)
local BRASS = Color3.fromRGB(224, 174, 78)
local SKIN = Color3.fromRGB(226, 172, 134)
local INK = Color3.fromRGB(36, 28, 34)

local GuardModel = {}

local function join(kind: string, root: BasePart, item: BasePart, pivot: CFrame)
	if kind == "Weld" then
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = item
		weld.Parent = item
	else
		-- Limbs use Motor6D so that every client can swing them around the pivot.
		local motor = Instance.new("Motor6D")
		motor.Name = kind
		motor.Part0 = root
		motor.Part1 = item
		motor.C0 = pivot
		motor.C1 = item.CFrame:ToObjectSpace(root.CFrame * pivot)
		motor.Parent = root
	end
end

function GuardModel.create(position: Vector3)
	local model = Instance.new("Model")
	model.Name = "Guard"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

	local root = Build.part(model, Vector3.new(2, 2, 1.4), CFrame.new(), { name = "HumanoidRootPart", transparency = 1 })
	local function add(kind: string, blob: boolean, size: Vector3, frame: CFrame, name: string, color: Color3, pivot: CFrame?)
		local make = if blob then Build.blob else Build.part
		local item = make(model, size, frame, { name = name, color = color, collide = false })
		join(kind, root, item, pivot or CFrame.new())
		return item
	end

	add("Weld", true, Vector3.new(3.5, 3.4, 2.8), CFrame.new(0, 0.2, 0), "Coat", COAT)
	add("Weld", false, Vector3.new(3.1, 0.35, 2.5), CFrame.new(0, -0.75, 0), "Belt", INK)
	add("Weld", false, Vector3.new(0.7, 0.5, 0.2), CFrame.new(0, -0.75, -1.3), "Buckle", BRASS)
	for i = 0, 2 do
		add("Weld", true, Vector3.new(0.3, 0.3, 0.3), CFrame.new(0, 1.05 - i * 0.6, -1.3 - math.sin(i + 0.4) * 0.12), "Button", BRASS)
	end
	for _, side in { -1, 1 } do
		add("Weld", true, Vector3.new(1.2, 0.45, 1.2), CFrame.new(1.35 * side, 1.5, 0), "Epaulette", BRASS)
	end
	local head = add("Weld", true, Vector3.new(1.9, 1.9, 1.8), CFrame.new(0, 2.6, 0), "Head", SKIN)
	add("Weld", true, Vector3.new(0.5, 0.45, 0.5), CFrame.new(0, 2.55, -0.95), "Nose", SKIN:Lerp(Color3.new(1, 0.3, 0.3), 0.3))
	for _, side in { -1, 1 } do
		add("Weld", true, Vector3.new(0.9, 0.35, 0.35), CFrame.new(0.42 * side, 2.25, -0.92) * CFrame.Angles(0, 0, -0.25 * side), "Moustache", INK)
		add("Weld", true, Vector3.new(0.24, 0.32, 0.15), CFrame.new(0.38 * side, 2.85, -0.88), "Eye", INK)
	end
	add("Weld", true, Vector3.new(2.3, 0.9, 2.3), CFrame.new(0, 3.55, 0), "Cap", COAT)
	add("Weld", false, Vector3.new(1.95, 0.35, 1.95), CFrame.new(0, 3.3, 0), "CapBand", INK)
	add("Weld", true, Vector3.new(1.7, 0.18, 1.1), CFrame.new(0, 3.15, -1), "CapPeak", INK)
	add("Weld", true, Vector3.new(0.4, 0.4, 0.2), CFrame.new(0, 3.55, -1.12), "CapBadge", BRASS)

	for name, side in { LeftHip = -1, RightHip = 1 } do
		add(name, false, Vector3.new(1, 1.9, 1.1), CFrame.new(0.68 * side, -2.05, 0), "Leg", COAT:Lerp(INK, 0.5), CFrame.new(0.68 * side, -1.1, 0))
	end
	for name, side in { LeftShoulder = -1, RightShoulder = 1 } do
		add(name, true, Vector3.new(0.95, 2.4, 0.95), CFrame.new(1.85 * side, 0.2, 0), "Arm", COAT:Lerp(Color3.new(1, 1, 1), 0.08), CFrame.new(1.7 * side, 1.2, 0))
	end

	-- The beam matches the view range and angle, so players can read where the guard looks.
	local torch = add("Weld", false, Vector3.new(0.5, 0.5, 1.2), CFrame.new(1.5, 0.3, -1.4), "Torch", BRASS)

	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.RequiresNeck = false
	humanoid.HipHeight = 2
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.MaxHealth = math.huge
	humanoid.Health = math.huge
	for _, state in { "FallingDown", "Ragdoll", "Climbing", "Seated", "Jumping" } do
		humanoid:SetStateEnabled((Enum.HumanoidStateType :: any)[state], false)
	end
	humanoid.Parent = model

	model.PrimaryPart = root
	for _, item in model:GetChildren() do
		if item:IsA("BasePart") then
			item.Anchored = false
			item.Massless = item ~= root
			item.CanQuery = false
		end
	end
	model:PivotTo(CFrame.new(position))
	model.Parent = workspace
	root:SetNetworkOwner(nil)
	return model, root, humanoid, head, torch
end

return GuardModel
