-- The guard: Patrol, Investigate, Chase, Return. All decisions happen on the server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Vision = require(ReplicatedStorage.Shared.Vision)
local Build = require(script.Parent.Build)
local DuckService = require(script.Parent.DuckService)
local GuardModel = require(script.Parent.GuardModel)
local Walker = require(script.Parent.Walker)

local settings = Config.Guard
local notify = ReplicatedStorage.Remotes.Notify
local EYE_OFFSET = CFrame.new(0, settings.EyeHeight, 0)
local TICK = 0.1

local YELLOW = Color3.fromRGB(255, 214, 74)
local RED = Color3.fromRGB(255, 74, 66)
local BEAM = Color3.fromRGB(255, 232, 186)

local Guard = {}

local model: Model, root: BasePart, humanoid: Humanoid
local walker
local beam: SpotLight
local bubble: BillboardGui, bubbleLabel: TextLabel

local state = "Patrol"
local patrolIndex = 1
local pauseUntil = 0
local searchUntil: number? = nil
local soundPosition: Vector3? = nil
local suspect: Player? = nil
local suspicion = 0
local lastSeenTime = 0
local lastSeenPosition = Vector3.zero
local graceUntil: { [Player]: number } = {}

local function say(text: string?, color: Color3?)
	bubble.Enabled = text ~= nil
	bubbleLabel.Text = text or ""
	bubbleLabel.TextColor3 = color or YELLOW
end

local function setState(newState: string, reason: string)
	if state ~= newState then
		print(`[Server] Guard: {state} -> {newState} ({reason})`)
	end
	state = newState
	searchUntil = nil
	model:SetAttribute("State", newState)
	beam.Color = if newState == "Chase" then RED else BEAM
	humanoid.WalkSpeed = if newState == "Chase"
		then settings.ChaseSpeed
		elseif newState == "Investigate" then settings.InvestigateSpeed
		else settings.PatrolSpeed
end

local function setSuspicion(player: Player?, value: number)
	suspicion = math.clamp(value, 0, 1)
	if player then
		player:SetAttribute("Suspicion", math.floor(suspicion * 50 + 0.5) / 50)
	end
end

local function ignoreList(): { Instance }
	local list: { Instance } = { model, DuckService.getModel() }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(list, player.Character)
		end
	end
	return list
end

local function rootOf(player: Player?): BasePart?
	local character = player and player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function turnTowards(position: Vector3)
	local offset = (position - root.Position) * Vector3.new(1, 0, 1)
	if offset.Magnitude > 0.5 then
		root.CFrame = root.CFrame:Lerp(CFrame.lookAt(root.Position, root.Position + offset), 0.3)
	end
end

local function nearestPatrolIndex(): number
	local best, bestDistance = 1, math.huge
	for index, point in Config.PatrolPoints do
		local distance = (point - root.Position).Magnitude
		if distance < bestDistance then
			best, bestDistance = index, distance
		end
	end
	return best
end

local function capture(player: Player)
	print(`[Server] Guard caught {player.Name}`)
	graceUntil[player] = os.clock() + settings.RetryGrace
	setSuspicion(player, 0)
	DuckService.drop(player, "caught")
	notify:FireClient(player, "Caught! Grab the duck and try again.")
	walker:stop()
	pauseUntil = os.clock() + 1.5
	setState("Return", "capture")
	say("NO PETS!", RED)
end

-- Noise sends the guard to look around. It never counts as seeing somebody.
function Guard.hear(position: Vector3, source: string)
	if state == "Chase" then
		return
	end
	soundPosition = position
	pauseUntil = os.clock() + 0.6 -- a short beat so players can react
	walker:stop()
	setState("Investigate", source)
	say("?")
end

local function look(now: number): (Player?, BasePart?, boolean, boolean)
	local carrier = DuckService.getHolder()
	if carrier ~= suspect then
		if suspect then
			setSuspicion(suspect, 0)
		end
		suspect = carrier
		suspicion = 0
	end
	local target = rootOf(carrier)
	if not carrier or not target or now < (graceUntil[carrier] or 0) then
		return nil, nil, false, false
	end
	local eye = root.CFrame * EYE_OFFSET
	local ignore = ignoreList()
	local seen = Vision.canSee(eye, target.Position, settings.Range, settings.HalfAngle, ignore)
	local clear = seen or Vision.findObstruction(eye.Position, target.Position, ignore) == nil
	return carrier, target, seen, clear
end

local function chase(now: number, carrier: Player?, target: BasePart?, seen: boolean, clear: boolean)
	if not carrier or not target then
		walker:stop()
		setState("Return", "nobody carries the duck")
		return
	end
	local distance = (target.Position - root.Position).Magnitude
	if clear and distance <= settings.CaptureDistance then
		capture(carrier)
		return
	end
	-- During a chase the guard also notices somebody right next to him.
	if seen or (clear and distance < 14) then
		lastSeenTime = now
		lastSeenPosition = target.Position
	elseif now - lastSeenTime > settings.LoseSightTime then
		soundPosition = lastSeenPosition
		setSuspicion(carrier, 0.4)
		setState("Investigate", "lost sight")
		say("?")
		return
	end
	walker:goTo(lastSeenPosition)
	walker:update()
end

local function step()
	local now = os.clock()
	local carrier, target, seen, clear = look(now)

	if state == "Chase" then
		setSuspicion(carrier, 1)
		chase(now, carrier, target, seen, clear)
		return
	end

	if carrier and target then
		if seen then
			local distance = (target.Position - root.Position).Magnitude
			local fraction = math.clamp(distance / settings.Range, 0, 1)
			local fullTime = settings.NearDetectionTime + (settings.FarDetectionTime - settings.NearDetectionTime) * fraction
			setSuspicion(carrier, suspicion + TICK / fullTime)
		else
			setSuspicion(carrier, suspicion - settings.SuspicionDecay * TICK)
		end
		if suspicion >= 1 then
			lastSeenTime = now
			lastSeenPosition = target.Position
			setState("Chase", "saw the duck")
			say("!", RED)
			return
		end
		if seen and suspicion > 0.2 then
			walker:stop()
			turnTowards(target.Position)
			say("?")
			return
		end
	end

	if now < pauseUntil then
		if state == "Investigate" and soundPosition then
			turnTowards(soundPosition)
		end
		return
	end

	if state == "Investigate" then
		if searchUntil then
			root.CFrame *= CFrame.Angles(0, math.sin(now * 2) * 0.16, 0)
			if now >= searchUntil then
				setState("Return", "found nothing")
				say(nil)
			end
			return
		end
		walker:goTo(soundPosition or root.Position)
		local result = walker:update()
		if result == "Arrived" or result == "Blocked" then
			searchUntil = now + settings.SearchTime
			say("...")
		end
	elseif state == "Return" then
		say(nil)
		patrolIndex = nearestPatrolIndex()
		setState("Patrol", "back on the route")
	else
		say(nil)
		walker:goTo(Config.PatrolPoints[patrolIndex])
		local result = walker:update()
		if result == "Blocked" then
			print(`[Server] Guard: route blocked at {math.round(root.Position.X)}, {math.round(root.Position.Z)} (path {walker.lastStatus}), trying the next point`)
		end
		if result == "Arrived" or result == "Blocked" then
			patrolIndex = patrolIndex % #Config.PatrolPoints + 1
			pauseUntil = now + settings.PatrolPause
		end
	end
end

function Guard.start()
	local head, torch
	model, root, humanoid, head, torch = GuardModel.create(Config.PatrolPoints[3] + Vector3.new(0, 2.5, 0))
	walker = Walker.new(humanoid, root)
	bubble, bubbleLabel = Build.bubble(head, Vector3.new(0, 3, 0), UDim2.fromScale(6, 2.4))

	beam = Instance.new("SpotLight")
	beam.Face = Enum.NormalId.Front
	beam.Range = settings.Range
	beam.Angle = settings.HalfAngle * 2
	beam.Brightness = 1.6
	beam.Shadows = true
	beam.Parent = torch

	setState("Patrol", "start")
	Players.PlayerRemoving:Connect(function(player)
		graceUntil[player] = nil
	end)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed >= TICK then
			elapsed = math.min(elapsed - TICK, TICK)
			step()
		end
	end)
end

return Guard
