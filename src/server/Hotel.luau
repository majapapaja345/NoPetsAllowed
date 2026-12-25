-- Builds the lobby of the hotel. South (+Z) is the entrance, north (-Z) is Room 207.
local Build = require(script.Parent.Build)
local part, sign = Build.part, Build.sign

local CREAM = Color3.fromRGB(240, 222, 196)
local TEAL = Color3.fromRGB(12, 100, 128)
local BRASS = Color3.fromRGB(214, 164, 72)
local RED = Color3.fromRGB(150, 24, 38)
local BLUSH = Color3.fromRGB(236, 158, 164)
local WALNUT = Color3.fromRGB(92, 56, 40)
local LEAF = Color3.fromRGB(62, 122, 78)
local GLOW = Color3.fromRGB(255, 206, 138)
local NAVY = Color3.fromRGB(30, 34, 58)

local WALL_HEIGHT = 16
local Hotel = {}

local function wall(parent: Instance, x: number, z: number, sizeX: number, sizeZ: number, height: number)
	part(parent, Vector3.new(sizeX, height, sizeZ), CFrame.new(x, height / 2, z), {
		name = "Wall", color = CREAM, material = Enum.Material.Plaster,
	})
	part(parent, Vector3.new(sizeX + 0.3, 4, sizeZ + 0.3), CFrame.new(x, 2, z), {
		name = "Wainscot", color = TEAL, material = Enum.Material.Wood,
	})
	for _, y in { 4.1, height } do
		part(parent, Vector3.new(sizeX + 0.5, 0.3, sizeZ + 0.5), CFrame.new(x, y, z), {
			name = "BrassTrim", color = BRASS, material = Enum.Material.Metal,
		})
	end
end

-- facing points out of the wall, into the room.
local function door(parent: Instance, position: Vector3, facing: Vector3, number: string): Part
	local frame = CFrame.lookAt(position, position + facing)
	part(parent, Vector3.new(7, 11, 0.6), frame * CFrame.new(0, 5.5, 0), {
		name = "DoorFrame", color = BRASS, material = Enum.Material.Metal,
	})
	local leaf = part(parent, Vector3.new(6, 10, 0.6), frame * CFrame.new(0, 5, -0.25), {
		name = "Door" .. number, color = TEAL, material = Enum.Material.Wood,
	})
	for _, y in { 2.8, 7 } do
		part(parent, Vector3.new(4.4, 3, 0.2), frame * CFrame.new(0, y, -0.6), {
			name = "DoorPanel", color = TEAL:Lerp(Color3.new(1, 1, 1), 0.12), material = Enum.Material.Wood, collide = false,
		})
	end
	part(parent, Vector3.new(0.6, 0.6, 0.6), frame * CFrame.new(2.4, 4.9, -0.8), {
		name = "Knob", color = BRASS, material = Enum.Material.Metal, shape = Enum.PartType.Ball, collide = false,
	})
	local plate = part(parent, Vector3.new(3, 1.6, 0.2), frame * CFrame.new(0, 12, -0.4), {
		name = "NumberPlate", color = NAVY, collide = false,
	})
	sign(plate, Enum.NormalId.Front, number, GLOW)
	return leaf
end

local function sconce(parent: Instance, position: Vector3)
	part(parent, Vector3.new(0.8, 1.6, 0.8), CFrame.new(position), {
		name = "SconceArm", color = BRASS, material = Enum.Material.Metal, collide = false,
	})
	local bulb = part(parent, Vector3.new(1.5, 1.5, 1.5), CFrame.new(position + Vector3.new(0, 1.3, 0)), {
		name = "SconceGlow", color = GLOW, material = Enum.Material.Neon, shape = Enum.PartType.Ball, collide = false, shadow = false,
	})
	Build.light(bulb, 20, 0.45, GLOW)
end

local function planter(parent: Instance, x: number, z: number, scale: number)
	part(parent, Vector3.new(3, 2.4, 3) * scale, CFrame.new(x, 1.2 * scale, z), {
		name = "Planter", color = WALNUT, material = Enum.Material.Wood,
	})
	for i = 0, 4 do
		local angle = i * math.pi * 2 / 5
		Build.blob(parent, Vector3.new(1.6, 4.4, 1.6) * scale,
			CFrame.new(x, 3.8 * scale, z) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -0.8 * scale) * CFrame.Angles(-0.45, 0, 0),
			{ name = "Leaf", color = LEAF:Lerp(TEAL, i * 0.08), material = Enum.Material.Grass, collide = false })
	end
end

local function suitcase(parent: Instance, frame: CFrame, size: Vector3, color: Color3)
	part(parent, size, frame, { name = "Suitcase", color = color, material = Enum.Material.Leather })
	for _, side in { -0.28, 0.28 } do
		part(parent, Vector3.new(0.35, size.Y + 0.08, size.Z + 0.08), frame * CFrame.new(size.X * side, 0, 0), {
			name = "Strap", color = WALNUT, material = Enum.Material.Leather, collide = false,
		})
	end
	part(parent, Vector3.new(size.X * 0.3, 0.35, 0.4), frame * CFrame.new(0, size.Y / 2 + 0.15, 0), {
		name = "Handle", color = BRASS, material = Enum.Material.Metal, collide = false,
	})
end

local function luggageCart(parent: Instance, x: number, z: number, turn: number)
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(turn), 0)
	part(parent, Vector3.new(7, 0.5, 4), base * CFrame.new(0, 1, 0), {
		name = "CartBase", color = RED, material = Enum.Material.Fabric,
	})
	for _, sx in { -3.2, 3.2 } do
		for _, sz in { -1.7, 1.7 } do
			part(parent, Vector3.new(0.35, 7, 0.35), base * CFrame.new(sx, 4.5, sz), {
				name = "CartPost", color = BRASS, material = Enum.Material.Metal,
			})
			part(parent, Vector3.new(0.5, 0.9, 0.9), base * CFrame.new(sx, 0.45, sz), {
				name = "Wheel", color = NAVY, shape = Enum.PartType.Cylinder, collide = false,
			})
		end
		part(parent, Vector3.new(0.35, 0.35, 3.7), base * CFrame.new(sx, 8, 0), {
			name = "CartRail", color = BRASS, material = Enum.Material.Metal, collide = false,
		})
	end
	part(parent, Vector3.new(6.7, 0.35, 0.35), base * CFrame.new(0, 8, 0), {
		name = "CartRail", color = BRASS, material = Enum.Material.Metal, collide = false,
	})
	suitcase(parent, base * CFrame.new(-0.3, 2.45, 0), Vector3.new(5, 2.4, 3), BLUSH)
	suitcase(parent, base * CFrame.new(0.4, 4.6, 0), Vector3.new(4, 1.9, 2.6), CREAM)
	suitcase(parent, base * CFrame.new(-0.2, 6.2, 0), Vector3.new(3, 1.3, 2.2), BLUSH:Lerp(RED, 0.3))
end

local function pillar(parent: Instance, x: number, z: number)
	part(parent, Vector3.new(5, 1.4, 5), CFrame.new(x, 0.7, z), { name = "PillarBase", color = TEAL, material = Enum.Material.Marble })
	part(parent, Vector3.new(3.8, WALL_HEIGHT, 3.8), CFrame.new(x, WALL_HEIGHT / 2, z), { name = "Pillar", color = CREAM, material = Enum.Material.Marble })
	part(parent, Vector3.new(4.6, 0.8, 4.6), CFrame.new(x, WALL_HEIGHT, z), { name = "PillarCap", color = BRASS, material = Enum.Material.Metal })
	sconce(parent, Vector3.new(x, 8, z + 2.2))
	sconce(parent, Vector3.new(x, 8, z - 2.2))
end

local function reception(parent: Instance): Part
	part(parent, Vector3.new(4, 4, 22), CFrame.new(-25, 2, 5), { name = "Desk", color = WALNUT, material = Enum.Material.Wood })
	part(parent, Vector3.new(4.8, 0.4, 22.8), CFrame.new(-25, 4.2, 5), { name = "DeskTop", color = CREAM, material = Enum.Material.Marble })
	part(parent, Vector3.new(0.2, 0.4, 22), CFrame.new(-22.9, 2, 5), { name = "DeskTrim", color = BRASS, material = Enum.Material.Metal, collide = false })
	local rack = part(parent, Vector3.new(0.6, 6, 14), CFrame.new(-38.9, 8, 5), { name = "KeyRack", color = WALNUT, material = Enum.Material.Wood })
	for row = 0, 2 do
		for column = 0, 5 do
			part(parent, Vector3.new(0.2, 0.9, 0.5), rack.CFrame * CFrame.new(0.45, 1.8 - row * 1.8, -5.5 + column * 2.2), {
				name = "Key", color = BRASS, material = Enum.Material.Metal, collide = false,
			})
		end
	end
	part(parent, Vector3.new(0.3, 1.5, 1.5), CFrame.new(-24.2, 4.5, 8) * CFrame.Angles(0, 0, math.pi / 2), {
		name = "BellBase", color = WALNUT, shape = Enum.PartType.Cylinder,
	})
	local bell = Build.blob(parent, Vector3.new(1.3, 1.1, 1.3), CFrame.new(-24.2, 5, 8), {
		name = "CheckInBell", color = BRASS, material = Enum.Material.Metal,
	})
	return bell
end

function Hotel.build()
	local model = Instance.new("Model")
	model.Name = "Hotel"

	-- Floors and carpet
	part(model, Vector3.new(82, 0.2, 122), CFrame.new(0, 0.1, 0), { name = "Floor", color = Color3.fromRGB(196, 160, 124), material = Enum.Material.WoodPlanks })
	part(model, Vector3.new(19, 0.1, 118), CFrame.new(30.4, 0.25, 0), { name = "CorridorRug", color = TEAL:Lerp(NAVY, 0.4), material = Enum.Material.Fabric })
	part(model, Vector3.new(11, 0.1, 133), CFrame.new(0, 0.25, 8.5), { name = "CarpetBorder", color = BRASS, material = Enum.Material.Fabric })
	part(model, Vector3.new(10, 0.12, 133), CFrame.new(0, 0.27, 8.5), { name = "RedCarpet", color = RED, material = Enum.Material.Fabric })

	-- Outer walls. The entrance is a gap in the south wall.
	wall(model, -40, 0, 1.5, 121.5, WALL_HEIGHT)
	wall(model, 40, 0, 1.5, 121.5, WALL_HEIGHT)
	wall(model, 0, -60, 80, 1.5, WALL_HEIGHT)
	wall(model, -23.5, 60, 33, 1.5, WALL_HEIGHT)
	wall(model, 23.5, 60, 33, 1.5, WALL_HEIGHT)

	-- The long route: a service corridor behind solid walls with one risky gap.
	wall(model, 20, 19, 1.5, 30, 10)
	wall(model, 20, -20, 1.5, 32, 10)

	-- Entrance facade
	for _, x in { -8.5, 8.5 } do
		part(model, Vector3.new(3.4, 15.8, 3.4), CFrame.new(x, 7.9, 61), { name = "EntrancePillar", color = TEAL, material = Enum.Material.Marble })
		sconce(model, Vector3.new(x, 9, 63.2))
		planter(model, x * 1.75, 64, 1.1)
	end
	part(model, Vector3.new(30, 6, 2.4), CFrame.new(0, 19, 61), { name = "Marquee", color = NAVY })
	part(model, Vector3.new(31, 0.5, 3), CFrame.new(0, 16, 61), { name = "MarqueeTrim", color = BRASS, material = Enum.Material.Metal })
	part(model, Vector3.new(31, 0.5, 3), CFrame.new(0, 22, 61), { name = "MarqueeTrim", color = BRASS, material = Enum.Material.Metal })
	local nameSign = part(model, Vector3.new(28, 5, 0.2), CFrame.new(0, 19, 62.4), { name = "HotelName", color = NAVY, collide = false })
	sign(nameSign, Enum.NormalId.Back, "HOTEL PERCHMORE", GLOW)

	for _, x in { -24, 24 } do
		part(model, Vector3.new(19, 7, 0.4), CFrame.new(x, 9.5, 61), { name = "RuleFrame", color = BRASS, material = Enum.Material.Metal, collide = false })
		local notice = part(model, Vector3.new(18, 6, 0.4), CFrame.new(x, 9.5, 61.2), { name = "NoPetsSign", color = RED, collide = false })
		sign(notice, Enum.NormalId.Back, "NO PETS ALLOWED", Color3.fromRGB(255, 240, 214))
	end

	-- A quiet street and a skyline give the building a silhouette.
	for i = 0, 11 do
		local height = 26 + (i * 17) % 34
		local block = part(model, Vector3.new(26, height, 14), CFrame.new(-165 + i * 30, height / 2, -120 - (i * 23) % 40), {
			name = "Skyline", color = NAVY:Lerp(TEAL, 0.12), shadow = false,
		})
		for row = 1, math.floor(height / 9) do
			part(model, Vector3.new(3, 2.4, 0.2), block.CFrame * CFrame.new(((i + row * 5) % 5 - 2) * 4.6, row * 8 - height / 2, 7.1), {
				name = "LitWindow", color = GLOW, material = Enum.Material.Neon, collide = false, shadow = false,
			})
		end
	end

	-- The rule everybody is about to break
	part(model, Vector3.new(37, 10, 0.6), CFrame.new(0, 21.4, -59.4), { name = "RuleFrame", color = BRASS, material = Enum.Material.Metal })
	local rule = part(model, Vector3.new(36, 9, 0.6), CFrame.new(0, 21.4, -59), { name = "NoPetsSign", color = RED })
	sign(rule, Enum.NormalId.Back, "NO PETS ALLOWED", Color3.fromRGB(255, 240, 214))

	-- Doors
	local south = Vector3.new(0, 0, 1)
	for number, x in { ["205"] = -28, ["206"] = -14, ["208"] = 14 } do
		door(model, Vector3.new(x, 0.2, -59.2), south, number)
	end
	for index, z in { 40, 14, -14, -40 } do
		door(model, Vector3.new(39.2, 0.2, z), Vector3.new(-1, 0, 0), tostring(200 + index))
	end
	local goalDoor = door(model, Vector3.new(0, 0.2, -59.2), south, "207")
	goalDoor.Name = "Room207"
	Build.light(goalDoor, 16, 0.5, GLOW)
	part(model, Vector3.new(7, 0.12, 4), CFrame.new(0, 0.33, -56), { name = "DoorMat", color = GLOW, material = Enum.Material.Fabric })

	-- Solid cover and decoration
	for _, z in { 12, -18 } do
		pillar(model, -9, z)
		pillar(model, 9, z)
	end
	luggageCart(model, -6.5, 38, 20)
	luggageCart(model, 0, -3, 90)
	luggageCart(model, -30, -30, -15)
	luggageCart(model, 31, -48, 80)
	planter(model, -36, 54, 1.2)
	planter(model, 36, 54, 1.2)
	planter(model, -36, -54, 1.2)
	planter(model, 24, 0, 0.9)
	planter(model, -7, -54, 0.9)
	planter(model, 7, -54, 0.9)
	suitcase(model, CFrame.new(16, 1.7, 52), Vector3.new(5, 2.8, 2.6), BLUSH)
	suitcase(model, CFrame.new(16.4, 4, 52), Vector3.new(3.8, 1.8, 2.2), TEAL)
	suitcase(model, CFrame.new(27, 1.5, 18) * CFrame.Angles(0, 0.4, 0), Vector3.new(4, 2.4, 2.4), BLUSH)

	-- Beams with pendant lamps
	for _, z in { 45, 14 } do
		part(model, Vector3.new(80, 1, 1), CFrame.new(0, WALL_HEIGHT + 0.6, z), { name = "Beam", color = WALNUT, material = Enum.Material.Wood, collide = false })
		for _, x in { -20, 30 } do
			part(model, Vector3.new(0.15, 3, 0.15), CFrame.new(x, WALL_HEIGHT - 1.3, z), { name = "Cord", color = BRASS, collide = false })
			local lamp = part(model, Vector3.new(2.2, 2.2, 2.2), CFrame.new(x, WALL_HEIGHT - 3.6, z), {
				name = "PendantLamp", color = GLOW, material = Enum.Material.Neon, shape = Enum.PartType.Ball, collide = false, shadow = false,
			})
			Build.light(lamp, 34, 0.55, GLOW)
		end
	end
	for _, z in { 30, 5, -25, -50 } do
		sconce(model, Vector3.new(-38.8, 8, z))
		sconce(model, Vector3.new(38.8, 8, z))
	end

	for _, x in { -21, -7, 7, 21 } do
		sconce(model, Vector3.new(x, 8, -58.8))
	end

	local bell = reception(model)
	model.Parent = workspace
	return { model = model, goalDoor = goalDoor, bell = bell }
end

return Hotel
