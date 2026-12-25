-- Draws the interface. It only reads state that the server has replicated.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local CREAM = Color3.fromRGB(255, 240, 214)
local NAVY = Color3.fromRGB(30, 34, 58)
local BRASS = Color3.fromRGB(214, 164, 72)
local TEAL = Color3.fromRGB(38, 148, 146)
local AMBER = Color3.fromRGB(246, 176, 56)
local RED = Color3.fromRGB(222, 58, 62)

local Hud = {}
local player = Players.LocalPlayer
local toastSerial = 0
local objective: TextLabel, carry: TextLabel, score: TextLabel
local meterLabel: TextLabel, meterFill: Frame, toast: TextLabel
local calmButton: TextButton

local function round(parent: GuiObject, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function panel(parent: Instance, name: string, anchor: Vector2, position: UDim2, size: UDim2): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = anchor
	frame.Position = position
	frame.Size = size
	frame.BackgroundColor3 = NAVY
	frame.BackgroundTransparency = 0.12
	round(frame, 12)
	local stroke = Instance.new("UIStroke")
	stroke.Color = BRASS
	stroke.Thickness = 2
	stroke.Parent = frame
	frame.Parent = parent
	return frame
end

local function text(parent: Instance, name: string, position: UDim2, size: UDim2, value: string): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = position
	label.Size = size
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = CREAM
	label.TextScaled = true
	label.Text = value
	label.Parent = parent
	return label
end

function Hud.build(): TextButton
	local gui = Instance.new("ScreenGui")
	gui.Name = "PetsHud"
	gui.ResetOnSpawn = false

	local top = panel(gui, "Objective", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 8), UDim2.fromOffset(430, 74))
	objective = text(top, "Goal", UDim2.fromOffset(14, 6), UDim2.new(1, -28, 0, 30), "")
	carry = text(top, "Carry", UDim2.fromOffset(14, 41), UDim2.new(1, -28, 0, 24), "")

	local scorePanel = panel(gui, "Score", Vector2.new(0, 1), UDim2.new(0, 14, 1, -14), UDim2.fromOffset(190, 48))
	score = text(scorePanel, "Value", UDim2.fromOffset(12, 9), UDim2.new(1, -24, 1, -18), "")

	local meter = panel(gui, "Suspicion", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -14), UDim2.fromOffset(330, 62))
	meterLabel = text(meter, "State", UDim2.fromOffset(12, 6), UDim2.new(1, -24, 0, 24), "")
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.Position = UDim2.fromOffset(14, 37)
	track.Size = UDim2.new(1, -28, 0, 14)
	track.BackgroundColor3 = Color3.fromRGB(70, 74, 100)
	track.BorderSizePixel = 0
	round(track, 7)
	track.Parent = meter
	meterFill = Instance.new("Frame")
	meterFill.Name = "Fill"
	meterFill.Size = UDim2.fromScale(0, 1)
	meterFill.BorderSizePixel = 0
	round(meterFill, 7)
	meterFill.Parent = track

	toast = text(gui, "Toast", UDim2.new(0.5, -260, 0, 94), UDim2.fromOffset(520, 34), "")
	toast.TextStrokeColor3 = NAVY
	toast.TextStrokeTransparency = 0
	toast.TextTransparency = 1

	calmButton = Instance.new("TextButton")
	calmButton.Name = "CalmButton"
	calmButton.AnchorPoint = Vector2.new(0.5, 1)
	calmButton.Position = UDim2.new(0.5, 0, 1, -90)
	calmButton.Size = UDim2.fromOffset(300, 54)
	calmButton.BackgroundColor3 = AMBER
	calmButton.TextColor3 = NAVY
	calmButton.Font = Enum.Font.FredokaOne
	calmButton.TextScaled = true
	calmButton.Visible = false
	round(calmButton, 14)
	calmButton.Parent = gui

	gui.Parent = player:WaitForChild("PlayerGui")
	return calmButton
end

function Hud.refresh()
	local carrying = player:GetAttribute("Carrying") == true
	if carrying then
		objective.Text = "Sneak the duck to Room 207"
		carry.Text = "DUCK IN BAG - keep out of sight"
		carry.TextColor3 = AMBER
	else
		local duck = workspace:FindFirstChild("Duck")
		local dropped = duck and duck:GetAttribute("Dropped")
		objective.Text = if dropped then "Pick up the dropped duck" else "Find the duck near the entrance"
		carry.Text = "Bag is empty"
		carry.TextColor3 = CREAM
	end
	score.Text = `Delivered: {player:GetAttribute("Score") or 0}`
end

-- alert comes from the guard: "Patrol", "Investigate", "Chase" or "Return".
function Hud.setSuspicion(value: number, alert: string)
	local label, color = "Guard: unaware", TEAL
	if alert == "Chase" and player:GetAttribute("Carrying") then
		label, color = "!! GUARD IS CHASING - HIDE !!", RED
		value = 1
	elseif value > 0.05 then
		label, color = "Guard: getting suspicious...", AMBER
	elseif alert == "Chase" then
		label, color = "Guard: chasing somebody else", AMBER
	elseif alert == "Investigate" then
		label, color = "Guard: checking a noise", AMBER
	end
	meterLabel.Text = label
	meterFill.BackgroundColor3 = color
	meterFill.Size = UDim2.fromScale(math.clamp(value, 0, 1), 1)
end

function Hud.showCalm(secondsLeft: number?, keyName: string)
	calmButton.Visible = secondsLeft ~= nil
	if secondsLeft then
		local hint = if keyName ~= "" then `[{keyName}] ` else ""
		calmButton.Text = `{hint}Calm the duck! {math.ceil(secondsLeft)}`
	end
end

function Hud.toast(message: string)
	toastSerial += 1
	local serial = toastSerial
	toast.Text = message
	toast.TextTransparency = 0
	toast.TextStrokeTransparency = 0
	task.delay(2.5, function()
		if serial == toastSerial then
			TweenService:Create(toast, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
	end)
end

return Hud
