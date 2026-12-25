-- Server half of the two-player test. It observes the real game and changes no game code.
local Players = game:GetService("Players")
local StudioTestService = game:GetService("StudioTestService")
local ROUNDS = 5
local passed, failed = 0, 0
local lines: { string } = {}

local function say(line: string)
	table.insert(lines, line)
	print("[Test] " .. line)
end

-- Clients report when they can see the pickup prompt and when they press it.
local ready: { [Player]: boolean } = {}
local presses: { [Player]: string } = {}
local report = Instance.new("RemoteEvent")
report.Name = "TestReport"
report.Parent = game:GetService("ReplicatedStorage")
report.OnServerEvent:Connect(function(player, kind, delay)
	if kind == "ready" or kind == "hidden" then
		ready[player] = kind == "ready"
	elseif kind == "pressed" then
		presses[player] = string.format("%.0f ms", delay * 1000)
	else
		presses[player] = kind
	end
end)

local function check(name: string, ok: boolean, detail: string)
	if ok then passed += 1 else failed += 1 end
	say(`{if ok then "PASS" else "FAIL"} {name}: {detail}`)
end

local function waitFor(condition: () -> any, seconds: number): boolean
	local start = os.clock()
	while not condition() and os.clock() - start < seconds do
		task.wait()
	end
	return condition() and true or false
end

local function alive(player: Player): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0 and character:FindFirstChild("HumanoidRootPart") ~= nil
end

local function carriers(): { Player }
	local list = {}
	for _, player in Players:GetPlayers() do
		if player:GetAttribute("Carrying") then
			table.insert(list, player)
		end
	end
	return list
end

waitFor(function() return #Players:GetPlayers() >= 2 end, 180) -- two Studio clients can start slowly
if #Players:GetPlayers() < 2 then
	print("[Test] This test needs two clients. Start a local server with 2 players.")
	return
end
task.wait(4)
local duck = workspace:WaitForChild("Duck") :: Model
local prompt = duck:FindFirstChild("PickupPrompt", true) :: ProximityPrompt
local wins: { [string]: number } = {}

for round = 1, ROUNDS do
	waitFor(function() return prompt.Enabled end, 10)
	for index, player in Players:GetPlayers() do
		waitFor(function() return alive(player) end, 10)
		local side = if index == 1 then -4 else 4
		player.Character:PivotTo(CFrame.new(duck:GetPivot().Position + Vector3.new(side, 2.5, 0)))
	end
	local both = waitFor(function()
		local count = 0
		for _, player in Players:GetPlayers() do
			if ready[player] then count += 1 end
		end
		return count == 2
	end, 90) -- the first round has to wait for slow clients
	table.clear(presses)
	workspace:SetAttribute("RaceAt", workspace:GetServerTimeNow() + 1)
	waitFor(function() return #carriers() > 0 end, 6)
	task.wait(1) -- leave time for a wrong second pickup
	local list = carriers()
	local winner = list[1]
	local slot = if winner then `client {table.find(Players:GetPlayers(), winner)}` else "nobody"
	wins[slot] = (wins[slot] or 0) + 1
	local times = {}
	for index, player in Players:GetPlayers() do
		table.insert(times, `client {index} pressed at +{presses[player] or "?"}`)
	end
	check(`round {round} has one owner`, #list == 1 and both, `{#list} carrier(s), {slot} won, both prompts visible={both}, {table.concat(times, ", ")}`)
	workspace:SetAttribute("RaceAt", nil)

	if winner and round < ROUNDS then
		winner.Character:FindFirstChildOfClass("Humanoid").Health = 0
		task.wait(0.3)
		-- The other player may already have picked it up again, which is allowed.
		check(`round {round} death drops the duck`, winner:GetAttribute("Carrying") == false, `{slot} carrying={winner:GetAttribute("Carrying")}`)
	elseif winner then
		winner:SetAttribute("TestLeave", true)
		local left = waitFor(function() return winner.Parent == nil end, 10)
		task.wait(0.3)
		check("leaving drops the duck", left and #carriers() == 0 and prompt.Enabled, `left={left}, {#carriers()} carrier(s), prompt enabled={prompt.Enabled}`)
	end
end

local ducks = 0
for _, item in workspace:GetChildren() do
	if item.Name == "Duck" then ducks += 1 end
end
check("only one duck exists", ducks == 1, `{ducks} duck(s)`)
for slot, count in wins do
	say(`{slot} won {count} round(s)`)
end
say(`summary: {passed} passed, {failed} failed`)
task.wait(1)
StudioTestService:EndTest(table.concat(lines, "\n"))
