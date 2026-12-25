-- Client entry point. The client only shows state and sends requests.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local CalmInput = require(script.CalmInput)
local GuardAnimation = require(script.GuardAnimation)
local Hud = require(script.Hud)

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")

local calmButton = Hud.build()
local calmAction = CalmInput.create(calmButton)
Hud.refresh()
player.AttributeChanged:Connect(Hud.refresh)
remotes:WaitForChild("Notify").OnClientEvent:Connect(Hud.toast)

-- A request, not a decision. The server checks who carries the duck and the time.
calmAction.Pressed:Connect(function()
	if player:GetAttribute("SneezeEndsAt") then
		remotes.CalmDuck:FireServer()
	end
end)

workspace:WaitForChild("Duck"):GetAttributeChangedSignal("Dropped"):Connect(Hud.refresh)
local guard = workspace:WaitForChild("Guard") :: Model
GuardAnimation.start(guard)

local shownSuspicion = 0
RunService.RenderStepped:Connect(function(dt)
	local suspicion = player:GetAttribute("Suspicion") or 0
	shownSuspicion += (suspicion - shownSuspicion) * math.min(dt * 12, 1)
	Hud.setSuspicion(shownSuspicion, guard:GetAttribute("State") or "Patrol")

	local endsAt = player:GetAttribute("SneezeEndsAt")
	local left = endsAt and math.max(endsAt - workspace:GetServerTimeNow(), 0)
	local binding = calmAction.PreferredBinding
	local key = if binding and binding.KeyCode ~= Enum.KeyCode.Unknown and binding.KeyCode ~= Enum.KeyCode.None
		then UserInputService:GetStringForKeyCode(binding.KeyCode)
		else ""
	Hud.showCalm(left, key)
end)
print("[Client] Ready")
