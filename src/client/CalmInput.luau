-- One action, three devices: F on a keyboard, Y on a gamepad, the button on a touch screen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CalmInput = {}

local function bind(action: InputAction, name: string, keyCode: Enum.KeyCode?, button: GuiButton?)
	local binding = Instance.new("InputBinding")
	binding.Name = name
	if keyCode then
		binding.KeyCode = keyCode
	end
	if button then
		binding.UIButton = button
	end
	binding.Parent = action
end

function CalmInput.create(button: GuiButton): InputAction
	local context = Instance.new("InputContext")
	context.Name = "DuckContext"
	local action = Instance.new("InputAction")
	action.Name = "CalmDuck"
	action.Type = Enum.InputActionType.Bool
	bind(action, "Keyboard", Enum.KeyCode.F, nil)
	bind(action, "Gamepad", Enum.KeyCode.ButtonY, nil)
	bind(action, "Touch", nil, button)
	action.Parent = context
	context.Parent = ReplicatedStorage
	return action
end

return CalmInput
