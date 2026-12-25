-- Every number that changes how the game feels lives here.
local Config = {}

Config.Duck = {
	SpawnPosition = Vector3.new(11, 0.4, 46),
	PickupDistance = 12,
	DropTimeout = 25, -- seconds before a dropped duck walks home
	RespawnDelay = 2,
}

Config.Delivery = {
	Distance = 14,
}

Config.Sneeze = {
	FirstDelay = NumberRange.new(5, 7),
	NextDelay = NumberRange.new(9, 13),
	Countdown = 3,
}

Config.Guard = {
	EyeHeight = 2.6, -- above the centre of the guard
	Range = 42,
	HalfAngle = 38, -- degrees to each side of the facing direction
	NearDetectionTime = 0.7, -- seconds to full suspicion at close range
	FarDetectionTime = 1.6, -- seconds to full suspicion at maximum range
	SuspicionDecay = 0.5, -- per second when the carrier is hidden
	CaptureDistance = 5,
	LoseSightTime = 3,
	RetryGrace = 5, -- seconds a caught player is ignored
	PatrolSpeed = 8,
	InvestigateSpeed = 12,
	ChaseSpeed = 17.5,
	SearchTime = 3,
	PatrolPause = 1.2,
}

Config.PatrolPoints = {
	Vector3.new(-14, 1, 28),
	Vector3.new(14, 1, 28),
	Vector3.new(14, 1, -40),
	Vector3.new(-14, 1, -40),
}

Config.Bell = {
	Cooldown = 8,
}

return Config
