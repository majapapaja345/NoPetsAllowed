-- Server entry point. The server builds the level and owns every rule.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Build = require(script.Build)
local Config = require(ReplicatedStorage.Shared.Config)
local DuckService = require(script.DuckService)
local Guard = require(script.Guard)
local Hotel = require(script.Hotel)
local Sneeze = require(script.Sneeze)
local notify = ReplicatedStorage.Remotes.Notify

local hotel = Hotel.build()
DuckService.start()
Guard.start()
Sneeze.start(function(position)
	Guard.hear(position, "quack")
end)
ReplicatedStorage.Remotes.CalmDuck.OnServerEvent:Connect(Sneeze.calm)

local function addPrompt(parent: Instance, object: string, action: string, distance: number): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = object
	prompt.ActionText = action
	prompt.MaxActivationDistance = distance
	prompt.RequiresLineOfSight = false
	prompt.Parent = parent
	return prompt
end

local deliverPrompt = addPrompt(hotel.goalDoor, "Room 207", "Deliver duck", 11)
deliverPrompt.Name = "DeliverPrompt"
local thanks, thanksLabel = Build.bubble(hotel.goalDoor, Vector3.new(0, 3, 2), UDim2.fromScale(12, 3))
thanksLabel.Text = "Finally! My duck!"
deliverPrompt.Triggered:Connect(function(player)
	if DuckService.deliver(player, hotel.goalDoor) then
		for _, other in Players:GetPlayers() do
			notify:FireClient(other, if other == player
				then "Delivered! Room 207 is delighted."
				else `{player.DisplayName} delivered the duck!`)
		end
		thanks.Enabled = true
		task.delay(3, function()
			thanks.Enabled = false
		end)
	end
end)

-- Ringing the bell is a deliberate distraction.
local bellPrompt = addPrompt(hotel.bell, "Check-in bell", "Ring", 9)
bellPrompt.Name = "BellPrompt"
bellPrompt.Triggered:Connect(function(player)
	bellPrompt.Enabled = false
	print(`[Server] {player.Name} rang the bell`)
	notify:FireAllClients("Ding! The guard is checking the front desk.")
	Guard.hear(hotel.bell.Position + Vector3.new(6, 0, 0), "bell")
	task.wait(Config.Bell.Cooldown)
	bellPrompt.Enabled = true
end)

local function onCharacter(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	humanoid.Died:Connect(function()
		DuckService.drop(player, "death")
	end)
end

local function onPlayer(player: Player)
	player:SetAttribute("Carrying", false)
	player:SetAttribute("Suspicion", 0)
	player:SetAttribute("Score", 0)
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	player.CharacterRemoving:Connect(function()
		DuckService.drop(player, "character removed")
	end)
	if player.Character then
		onCharacter(player, player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayer)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayer, player)
end
Players.PlayerRemoving:Connect(function(player)
	DuckService.drop(player, "left the game")
end)

print("[Server] Hotel Perchmore is open")
