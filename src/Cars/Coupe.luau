-- THE COUPE'S NUMBERS. This is the file to change when the car should drive differently.
-- "FEEL" means: picked by feel, change it freely. Kilograms, metres, newtons, seconds.
-- Based on the Toyota GT86 with the 6-speed manual: its size, weight, engine, gearbox and tyre size are the real ones.
-- Not real, for the feel: the grip, springs, brakes and drift help, and the centre of mass, which is higher.

-- The car is one solid box. It stands 0.17 m above the road, so its middle, the centre of mass, is 0.7 m up
local MASS, WIDTH, HEIGHT, LENGTH = 1245, 1.775, 1.06, 4.24

return {
	mass = MASS,
	inertia = Vector3.new(HEIGHT ^ 2 + LENGTH ^ 2, WIDTH ^ 2 + LENGTH ^ 2, WIDTH ^ 2 + HEIGHT ^ 2) * (MASS / 12),
	frontWeight = 0.53, -- 53 : 47
	tyre = "TarmacTyre",
	grip = 1, -- times what the tyres give, all four
	tailGrip = 1, -- times what the rear tyres give sideways. Lower: the tail slides sooner
	rollGuard = 0.6, -- FEEL: keeps a car that slides fully sideways on its wheels. Only works when one side gets light. 0: it can roll over

	front = {
		springRate = 69000, -- higher: leans and dives less, jumps about more on bumps
		bumpDamping = 7150,
		reboundDamping = 10600,
		antiRollBar = 17300, -- higher: this end lets go sooner
		bumpTravel = 0.11,
		droopTravel = 0.10,
		brakeTorque = 1960,
		handbrakeTorque = 0,
		driveShare = 0,
		wheelInertia = 1.1,
		bumpStop = 20, -- times the spring rate, on top of the spring
	},
	rear = {
		springRate = 62000,
		bumpDamping = 6450,
		reboundDamping = 9450,
		antiRollBar = 12700,
		bumpTravel = 0.11,
		droopTravel = 0.10,
		brakeTorque = 500, -- much less than the front, or the tail comes round under braking
		handbrakeTorque = 4150, -- locks the wheels at once
		driveShare = 1,
		wheelInertia = 1.1,
		bumpStop = 20, -- times the spring rate, on top of the spring
	},

	power = 147000, -- W: 200 PS, 197 hp
	peakTorque = 205, -- Nm
	fullTorqueRpm = 2800, -- FEEL: all of the torque from here
	lowRevTorque = 0.65, -- FEEL: share of the torque at the lowest revs
	-- Power and torque above are the bare engine's. A turbo or a supercharger comes on top: 1 bar doubles them
	aspiration = "None", -- "None", "Turbo" or "Super"
	boostBar = 0.6, -- bar above the air outside
	spoolRpm = 4000, -- FEEL: a turbo gives all its boost from here. Higher: a bigger turbo
	lagTime = 0.35, -- FEEL: s a turbo takes to spin up
	antiLag = 0, -- share of its speed that it keeps with the throttle closed
	efficiency = 0.85, -- FEEL: the easiest way to make the whole car quicker or slower
	engineBraking = 60,
	idle = 750,
	redline = 7400,
	gears = { 3.626, 2.188, 1.541, 1.213, 1.0, 0.767 }, -- on 215/45 R17 they end at 59, 97, 138, 175, 213 and 277 km/h
	finalDrive = 4.1, -- times all of them
	shiftUp = 0.93, -- of the redline
	shiftDown = 0.8, -- of the redline: what the lower gear would turn at
	shiftTime = 0.1, -- FEEL: s without drive
	pullAway = 0.45, -- FEEL: of the redline, held by the clutch until the car catches up
	revTime = 0.08, -- FEEL: s for the revs to follow
	reverseForce = 0.35, -- FEEL: of the forward force
	clutchBite = 1.5, -- times the engine's torque that the clutch can carry while it slips
	flywheel = 0.12, -- kg m2. Higher: a stronger kick when you let go of the clutch
	dragArea = 0.72, -- m2. More than the real car's air drag, because nothing else here slows a rolling car: it tops out at the real 226 km/h
	gutterHold = 5, -- each real car has its own instead: `gutter` in its file, see CarSpecs. FEEL: of a wheel's parked weight, how hard a gutter's wall can hold it. More: faster in gutters
	gutterCatch = 0, -- FEEL: how hard a gutter pulls the inside wheels in when they are near. 0: you hit it yourself
	gutterLeave = 0.2, -- FEEL: steer this far away from a gutter (of full steering) and it lets go, or does not take you. 1: never
	gutterFastest = 85 / 3.6, -- FEEL: m/s. Above it a gutter does not take the car, and lets go of one that rides in it (the owner's rule: 85 km/h)
	gutterReach = 0, -- m between tyre and gutter where the pull starts. 0: the tyre has to touch it. More could be a power-up
	gutterScrub = 0, -- FEEL: share of that which rubs off as drag
	-- Leaning on a barrier. The game uses these (WallRide), the car itself does not. All FEEL
	wallGrace = 0.3, -- s on the wall that cost nothing
	wallDrag = 11, -- m/s of speed lost per s after that: 40 km/h
	wallSlowest = 12.5, -- m/s, 45 km/h: the wall takes no more than down to this
	wallPower = 0.3, -- share of the throttle that is left on the wall
	wallWeakTime = 0.5, -- s that it stays like that after leaving the wall
	wallHit = 1, -- m/s lost for each m/s straight into the wall, on top of what the hit itself takes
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
