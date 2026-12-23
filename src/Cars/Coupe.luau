-- THE COUPE'S NUMBERS. This is the file to change when the car should drive differently.
-- "FEEL" means: picked by feel, change it freely. Kilograms, metres, newtons, seconds.
-- A light, rear wheel drive coupe with modest power: carrying speed matters more than the throttle.

-- The car is one solid box. It stands 0.17 m above the road, so its middle, the centre of mass, is 0.7 m up
local MASS, WIDTH, HEIGHT, LENGTH = 1080, 1.72, 1.06, 4.0

return {
	mass = MASS,
	inertia = Vector3.new(HEIGHT ^ 2 + LENGTH ^ 2, WIDTH ^ 2 + LENGTH ^ 2, WIDTH ^ 2 + HEIGHT ^ 2) * (MASS / 12),
	tyre = "TarmacTyre",

	front = {
		springRate = 60000, -- higher: leans and dives less, jumps about more on bumps
		bumpDamping = 6200,
		reboundDamping = 9200,
		antiRollBar = 15000, -- higher: this end lets go sooner
		bumpTravel = 0.11,
		droopTravel = 0.10,
		brakeTorque = 1700,
		handbrakeTorque = 0,
		driveShare = 0,
		wheelInertia = 1.1,
	},
	rear = {
		springRate = 54000,
		bumpDamping = 5600,
		reboundDamping = 8200,
		antiRollBar = 11000,
		bumpTravel = 0.11,
		droopTravel = 0.10,
		brakeTorque = 430, -- much less than the front, or the tail comes round under braking
		handbrakeTorque = 3600, -- locks the wheels at once
		driveShare = 1,
		wheelInertia = 1.1,
	},

	power = 170000, -- W: 228 hp
	peakTorque = 285, -- Nm
	efficiency = 0.8, -- FEEL: the easiest way to make the whole car quicker or slower
	engineBraking = 75,
	idle = 1000,
	redline = 7600,
	gears = { 14.5, 10.0, 7.5, 5.9, 4.8 }, -- they end at 61, 89, 118, 150 and 185 km/h
	dragArea = 0.75,

	steerLock = math.rad(36), -- a lot: room to hold a slide
	-- A key is all or nothing, so at speed full steering is only what the front tyres can use: steerSlip + steerBend / speed^2.
	-- That gives 36 deg up to 40 km/h, 20 at 60 and 12 at 110. More than this throws the car, above all when countersteering
	steerSlip = math.rad(9), -- FEEL. Higher: sharper at speed, and easier to spin
	steerBend = 55, -- FEEL. Higher: more steering in slow bends
	selfSteer = 0.03,
	driftHelp = 0.6, -- FEEL. 0: you catch every slide yourself. 1: the wheels always point where the car goes
	driftHelpMost = math.rad(30),
	steerPressRate = 5, -- FEEL: of full steering per second, for keys
	steerReleaseRate = 7,

	gravityShare = 0.5, -- of Roblox's own
	hillGravity = 9.81, -- how hard hills pull along the road
}
