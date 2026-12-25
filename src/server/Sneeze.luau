-- Every now and then the duck has to sneeze. A calm hand in time prevents the QUACK.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local DuckService = require(script.Parent.DuckService)

local Sneeze = {}

local random = Random.new()
local carrier: Player? = nil
local nextSneeze = 0
local endsAt: number? = nil
local bubbleSerial = 0

local function later(range: NumberRange): number
	return os.clock() + random:NextNumber(range.Min, range.Max)
end

local function finish()
	endsAt = nil
	if carrier then
		carrier:SetAttribute("SneezeEndsAt", nil)
	end
end

local function flash(text: string, color: Color3)
	bubbleSerial += 1
	local serial = bubbleSerial
	DuckService.setBubble(text, color)
	task.delay(1.4, function()
		if serial == bubbleSerial then
			DuckService.setBubble(nil)
		end
	end)
end

-- Called when a client asks to calm the duck. Only the carrier may, and only in time.
function Sneeze.calm(player: Player)
	if player ~= carrier or not endsAt then
		return
	end
	print(`[Server] {player.Name} calmed the duck in time`)
	finish()
	nextSneeze = later(Config.Sneeze.NextDelay)
	flash("phew", Color3.fromRGB(170, 236, 190))
end

function Sneeze.start(onQuack: (Vector3) -> ())
	task.spawn(function()
		while true do
			task.wait(0.1)
			local now = os.clock()
			local holder = DuckService.getHolder()
			if holder ~= carrier then
				finish()
				bubbleSerial += 1
				carrier = holder
				nextSneeze = later(Config.Sneeze.FirstDelay)
			end
			if not carrier then
				continue
			end
			if endsAt then
				if now >= endsAt then
					local position = DuckService.getModel():GetPivot().Position
					print(`[Server] QUACK at {math.round(position.X)}, {math.round(position.Z)}`)
					finish()
					nextSneeze = later(Config.Sneeze.NextDelay)
					flash("QUACK!", Color3.fromRGB(255, 140, 50))
					onQuack(position)
				else
					DuckService.setBubble(`ah... {math.ceil(endsAt - now)}`)
				end
			elseif now >= nextSneeze then
				bubbleSerial += 1
				endsAt = now + Config.Sneeze.Countdown
				carrier:SetAttribute("SneezeEndsAt", workspace:GetServerTimeNow() + Config.Sneeze.Countdown)
			end
		end
	end)
end

return Sneeze
