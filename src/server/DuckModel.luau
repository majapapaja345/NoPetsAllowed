-- A yellow duck with tiny feet and a bill that is far too large.
local Build = require(script.Parent.Build)

local YELLOW = Color3.fromRGB(255, 212, 48)
local ORANGE = Color3.fromRGB(255, 132, 24)
local INK = Color3.fromRGB(34, 26, 32)

local DuckModel = {}

function DuckModel.create(): Model
	local model = Instance.new("Model")
	model.Name = "Duck"
	local plain = { collide = false }
	local function options(name: string, color: Color3)
		return { name = name, color = color, collide = plain.collide }
	end

	-- The duck faces -Z. The model origin is the middle of the body.
	local body = Build.blob(model, Vector3.new(2.4, 2.1, 2.8), CFrame.new(), options("Body", YELLOW))
	Build.blob(model, Vector3.new(1.9, 1.9, 1.9), CFrame.new(0, 1.6, -0.6), options("Head", YELLOW))
	Build.blob(model, Vector3.new(1.9, 0.45, 1.7), CFrame.new(0, 1.5, -1.9), options("BillTop", ORANGE))
	Build.blob(model, Vector3.new(1.5, 0.35, 1.3), CFrame.new(0, 1.2, -1.75), options("BillBottom", ORANGE:Lerp(INK, 0.15)))
	Build.blob(model, Vector3.new(0.9, 0.8, 1.2), CFrame.new(0, 0.5, 1.4) * CFrame.Angles(0.7, 0, 0), options("Tail", YELLOW))
	for _, side in { -1, 1 } do
		Build.blob(model, Vector3.new(0.5, 1.2, 1.8), CFrame.new(1.15 * side, 0.1, 0.2) * CFrame.Angles(0.2, 0, 0.15 * side), options("Wing", YELLOW:Lerp(ORANGE, 0.25)))
		Build.blob(model, Vector3.new(0.62, 0.72, 0.3), CFrame.new(0.45 * side, 2, -1.38), options("EyeWhite", Color3.new(1, 1, 1)))
		Build.blob(model, Vector3.new(0.3, 0.4, 0.2), CFrame.new(0.4 * side, 1.98, -1.52), options("Pupil", INK))
		Build.blob(model, Vector3.new(0.6, 0.2, 0.9), CFrame.new(0.55 * side, -1.05, -0.3), options("Foot", ORANGE))
	end
	for i = -1, 1 do
		Build.blob(model, Vector3.new(0.18, 0.75, 0.18), CFrame.new(0.16 * i, 2.75, -0.5) * CFrame.Angles(0.25, 0, -0.45 * i), options("Tuft", YELLOW))
	end

	model.PrimaryPart = body
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			item.Massless = true
			item.CanQuery = false
			if item ~= body then
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = body
				weld.Part1 = item
				weld.Parent = item
			end
		end
	end
	return model
end

-- The bag the duck peeks out of. The origin matches the player's upper back.
function DuckModel.createBag(): Model
	local bag = Instance.new("Model")
	bag.Name = "DuckBag"
	local blush = Color3.fromRGB(236, 158, 164)
	local leather = { color = blush, material = Enum.Material.Leather, collide = false }
	local body = Build.part(bag, Vector3.new(1.9, 1.7, 1.2), CFrame.new(), leather)
	body.Name = "BagBody"
	Build.part(bag, Vector3.new(2.05, 0.25, 1.35), CFrame.new(0, 0.85, 0), {
		name = "BagRim", color = Color3.fromRGB(214, 164, 72), material = Enum.Material.Metal, collide = false,
	})
	Build.part(bag, Vector3.new(1.2, 0.8, 0.2), CFrame.new(0, -0.3, 0.65), {
		name = "Pocket", color = Color3.fromRGB(22, 104, 108), material = Enum.Material.Leather, collide = false,
	})
	bag.PrimaryPart = body
	for _, item in bag:GetChildren() do
		if item:IsA("BasePart") then
			item.Massless = true
			item.CanQuery = false
			if item ~= body then
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = body
				weld.Part1 = item
				weld.Parent = item
			end
		end
	end
	return bag
end

return DuckModel
