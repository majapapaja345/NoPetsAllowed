-- Owns the only duck in the hotel. Every ownership rule is checked here, on the server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Build = require(script.Parent.Build)
local DuckModel = require(script.Parent.DuckModel)

local CARRY_SCALE = 0.62
local notify = ReplicatedStorage.Remotes.Notify

local DuckService = {}

local duck: Model
local prompt: ProximityPrompt
local bag: Model?
local holder: Player? = nil
local available = false -- false between a delivery and the next spawn
local dropSerial = 0
local bubbleGui: BillboardGui
local bubbleLabel: TextLabel

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function setAnchored(anchored: boolean)
	for _, item in duck:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored = anchored
		end
	end
end

local function reject(player: Player, action: string, reason: string): boolean
	print(`[Server] {action} rejected for {player.Name}: {reason}`)
	notify:FireClient(player, reason)
	return false
end

local function placeInWorld(position: Vector3)
	setAnchored(true)
	duck:ScaleTo(1)
	duck:PivotTo(CFrame.new(position + Vector3.new(0, 1.15, 0)) * CFrame.Angles(0, math.rad(150), 0))
	prompt.Enabled = true
	available = true
	duck:SetAttribute("Dropped", position ~= Config.Duck.SpawnPosition)
end

local function release(player: Player)
	holder = nil
	player:SetAttribute("Carrying", false)
	local weld = duck.PrimaryPart:FindFirstChild("CarryWeld")
	if weld then
		weld:Destroy()
	end
	if bag then
		bag:Destroy()
		bag = nil
	end
end

function DuckService.getHolder(): Player?
	return holder
end

function DuckService.getModel(): Model
	return duck
end

function DuckService.setBubble(text: string?, color: Color3?)
	bubbleGui.Enabled = text ~= nil
	bubbleLabel.Text = text or ""
	bubbleLabel.TextColor3 = color or Color3.fromRGB(255, 214, 74)
end

function DuckService.pickup(player: Player): boolean
	local root = rootOf(player)
	if not root then
		return false
	end
	if holder == player then
		return reject(player, "Pickup", "You already have the duck.")
	end
	if holder or not available then
		return reject(player, "Pickup", "Somebody else was faster.")
	end
	if (root.Position - duck:GetPivot().Position).Magnitude > Config.Duck.PickupDistance then
		return reject(player, "Pickup", "The duck is too far away.")
	end

	local character = player.Character :: Model
	local torso = (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or root) :: BasePart
	holder = player
	available = false
	prompt.Enabled = false

	-- The bag hangs on the back. The duck looks out over it, back at the camera.
	local newBag = DuckModel.createBag()
	local back = torso.CFrame * CFrame.new(0, 0, torso.Size.Z / 2 + 0.6)
	newBag:PivotTo(back)
	duck:ScaleTo(CARRY_SCALE)
	duck:PivotTo(back * CFrame.new(0, 0.75, 0.05) * CFrame.Angles(0, math.rad(160), 0))
	for _, primary in { newBag.PrimaryPart, duck.PrimaryPart } do
		local weld = Instance.new("WeldConstraint")
		weld.Name = "CarryWeld"
		weld.Part0 = torso
		weld.Part1 = primary
		weld.Parent = primary
	end
	newBag.Parent = workspace
	for _, item in newBag:GetChildren() do
		if item:IsA("BasePart") then
			item.Anchored = false
		end
	end
	setAnchored(false)
	bag = newBag

	player:SetAttribute("Carrying", true)
	print(`[Server] {player.Name} picked up the duck`)
	return true
end

-- Puts the duck on the floor where the carrier stood.
function DuckService.drop(player: Player, reason: string)
	if holder ~= player then
		return
	end
	local position = duck:GetPivot().Position
	release(player)
	DuckService.setBubble(nil)

	local params = RaycastParams.new()
	params.RespectCanCollide = true
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { duck }
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(ignore, other.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local floor = workspace:Raycast(position + Vector3.new(0, 1, 0), Vector3.new(0, -30, 0), params)
	placeInWorld(if floor then floor.Position else Config.Duck.SpawnPosition)
	print(`[Server] {player.Name} dropped the duck ({reason})`)

	dropSerial += 1
	local serial = dropSerial
	task.delay(Config.Duck.DropTimeout, function()
		if serial == dropSerial and available then
			placeInWorld(Config.Duck.SpawnPosition)
			print("[Server] The lost duck walked back to the entrance")
		end
	end)
end

function DuckService.deliver(player: Player, door: BasePart): boolean
	local root = rootOf(player)
	if not root then
		return false
	end
	if holder ~= player then
		return reject(player, "Delivery", "Room 207 is expecting a duck.")
	end
	if (root.Position - door.Position).Magnitude > Config.Delivery.Distance then
		return reject(player, "Delivery", "You are too far from Room 207.")
	end

	release(player)
	DuckService.setBubble(nil)
	dropSerial += 1 -- cancels any pending walk home
	setAnchored(true)
	duck:PivotTo(CFrame.new(0, -60, 0))
	player:SetAttribute("Score", (player:GetAttribute("Score") or 0) + 1)
	print(`[Server] {player.Name} delivered the duck. Score: {player:GetAttribute("Score")}`)
	task.delay(Config.Duck.RespawnDelay, placeInWorld, Config.Duck.SpawnPosition)
	return true
end

function DuckService.start()
	duck = DuckModel.create()
	bubbleGui, bubbleLabel = Build.bubble(duck.PrimaryPart :: BasePart, Vector3.new(0, 4, 0), UDim2.fromScale(7, 2))

	prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PickupPrompt"
	prompt.ObjectText = "Lost duck"
	prompt.ActionText = "Smuggle"
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Parent = duck.PrimaryPart
	prompt.Triggered:Connect(DuckService.pickup)

	placeInWorld(Config.Duck.SpawnPosition)
	duck.Parent = workspace
end

return DuckService
