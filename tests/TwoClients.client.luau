-- Client half of the two-player test. Both clients press the real prompt at the same server time.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")

local player = Players.LocalPlayer
local report = ReplicatedStorage:WaitForChild("TestReport", 120) :: RemoteEvent

local shown: ProximityPrompt? = nil
ProximityPromptService.PromptShown:Connect(function(prompt)
	if prompt.Name == "PickupPrompt" then
		shown = prompt
		report:FireServer("ready")
	end
end)
ProximityPromptService.PromptHidden:Connect(function(prompt)
	if prompt == shown then
		shown = nil
		report:FireServer("hidden")
	end
end)

workspace:GetAttributeChangedSignal("RaceAt"):Connect(function()
	local raceAt = workspace:GetAttribute("RaceAt")
	if not raceAt then
		return
	end
	while workspace:GetServerTimeNow() < raceAt do
		task.wait()
	end
	local prompt = shown
	if prompt then
		report:FireServer("pressed", workspace:GetServerTimeNow() - raceAt)
		prompt:InputHoldBegin()
		task.wait(0.1)
		prompt:InputHoldEnd()
	else
		report:FireServer("no prompt")
	end
end)

player:GetAttributeChangedSignal("TestLeave"):Connect(function()
	StudioTestService:LeaveTest()
end)
