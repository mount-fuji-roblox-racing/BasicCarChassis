-- THE COUPE'S NUMBERS. This is the file to change when the car should drive differently.
-- "FEEL" means: picked by feel, change it freely. Kilograms, metres, newtons, seconds.
-- A light, rear wheel drive coupe with modest power: carrying speed matters more than the throttle.

-- The car is one solid box. It stands 0.17 m above the road, so its middle, the centre of mass, is 0.7 m up
local MASS, WIDTH, HEIGHT, LENGTH = 1080, 1.72, 1.06, 4.0

return {
	mass = MASS,
	inertia = Vector3.new(HEIGHT ^ 2 + LENGTH ^ 2, WIDTH ^ 2 + LENGTH ^ 2, WIDTH ^ 2 + HEIGHT ^ 2) * (MASS / 12),
	tyre = "TarmacTyre",
	grip = 1, -- times what the tyres give, all four
	tailGrip = 1, -- times what the rear tyres give sideways. Lower: the tail slides sooner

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
		bumpStop = 20, -- times the spring rate, on top of the spring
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
		bumpStop = 20, -- times the spring rate, on top of the spring
	},

	power = 170000, -- W: 228 hp
	peakTorque = 285, -- Nm
	boostRpm = 3000, -- FEEL: the turbo is awake from here
	noBoost = 0.4, -- FEEL: share of the torque without it
	efficiency = 0.8, -- FEEL: the easiest way to make the whole car quicker or slower
	engineBraking = 75,
	idle = 1000,
	redline = 7600,
	gears = { 14.5, 10.0, 7.5, 5.9, 4.8 }, -- they end at 61, 89, 118, 150 and 185 km/h
	finalDrive = 1, -- times all of them
	shiftUp = 0.93, -- of the redline
	shiftDown = 0.8, -- of the redline: what the lower gear would turn at
	shiftTime = 0.1, -- FEEL: s without drive
	pullAway = 0.45, -- FEEL: of the redline, held by the clutch until the car catches up
	revTime = 0.08, -- FEEL: s for the revs to follow
	reverseForce = 0.35, -- FEEL: of the forward force
	clutchBite = 1.5, -- times the engine's torque that the clutch can carry while it slips
	flywheel = 0.12, -- kg m2. Higher: a stronger kick when you let go of the clutch
	dragArea = 0.75,
	brakeSlip = 0.1, -- brakes aim for wheels this share slower than the road. Lower: like ABS. 1: they lock

	steerLock = math.rad(36), -- a lot: room to hold a slide
	-- A key is all or nothing, so at speed full steering is only what the front tyres can use: steerSlip + steerBend / speed^2.
	-- That gives 36 deg up to 40 km/h, 20 at 60 and 12 at 110. More than this throws the car, above all when countersteering
	lockLostPerSpeed = 0, -- the simpler rule, which the gravel setup uses: share of lock lost per m/s
	lockLostMax = 0,
	steerSlip = math.rad(9), -- FEEL. Higher: sharper at speed, and easier to spin
	steerBend = 55, -- FEEL. Higher: more steering in slow bends
	selfSteer = 0.03,
	driftHelp = 0.6, -- FEEL. 0: you catch every slide yourself. 1: the wheels always point where the car goes
	driftHelpMost = math.rad(30),
	driftHelpFrom = math.rad(4), -- a smaller slide is just cornering
	driftHelpSpeed = 6, -- m/s. Slower than this the help fades
	slideTime = 0.08, -- FEEL: s the help takes to see a slide. Shorter: catches sooner, but feels robotic
	-- FEEL: s the front wheels take to swing with the car. Without it they turn the car back harder than it turned, every
	-- frame, from speed x selfSteer > wheelbase (95 km/h on a hatchback), and it shakes
	swingTime = 0.1,
	steerPressRate = 5, -- FEEL: of full steering per second, for keys
	steerReleaseRate = 7,

	lowered = 0, -- m the body sits lower than it was modelled
	gravityShare = 0.5, -- of Roblox's own
	hillGravity = 9.81, -- how hard hills pull along the road
}
