-- THE WORD LIST. Every word that the code uses for the car, with its unit. It does nothing, so look things up here.
-- Shared types. Metres, kilograms, seconds, newtons and radians everywhere.
-- Directions are Roblox's: X right, Y up, Z back. Travel is positive when the wheel moves up.
-- Steer is positive to the right.

export type WheelName = "FL" | "FR" | "RL" | "RR"

-- The car's shape
export type Points = { [string]: Vector3 } -- suspension points by name, from the car's centre of mass
export type WheelModel = { centre: Vector3, radius: number, points: Points }
export type ModelData = { wheels: { [WheelName]: WheelModel } }

-- The car's numbers
export type Axle = {
	springRate: number, -- N/m, of one spring
	bumpDamping: number, -- N s/m, compressing
	reboundDamping: number, -- N s/m, extending
	antiRollBar: number, -- N/m of travel difference, left to right
	bumpTravel: number, -- m, up from level to the bump stop
	droopTravel: number, -- m, down from level to hanging
	brakeTorque: number, -- Nm per wheel
	handbrakeTorque: number, -- Nm per wheel
	driveShare: number, -- 0 to 1, this axle's part of the drive
	wheelInertia: number, -- kg m2 per wheel
	bumpStop: number, -- times the spring rate, past bumpTravel
}
export type Settings = {
	mass: number, -- kg
	tyre: string?, -- which file in Tyre. Without it: TarmacTyre
	own: any?, -- this car's own numbers, over the setup that all cars have
	tyreNumbers: { [string]: { [string]: number } }?, -- put over that tyre's own: front, rear and shared
	inertia: Vector3, -- kg m2, around the car's own X, Y and Z
	frontWeight: number, -- share of the weight on the front wheels. Read once, when the car is made
	front: Axle,
	rear: Axle,
	efficiency: number, -- share of the engine's torque that reaches the road
	power: number, -- W
	peakTorque: number, -- Nm, of the engine
	engineBraking: number, -- Nm at the redline, throttle closed
	idle: number, -- rpm
	redline: number, -- rpm
	gears: { number }, -- first to last
	finalDrive: number, -- times all of them
	fullTorqueRpm: number, -- all of the torque from here
	lowRevTorque: number, -- share of the torque at the lowest revs
	aspiration: string, -- "None", "Turbo" or "Super"
	boostBar: number, -- bar above the air outside, the most
	spoolRpm: number, -- a turbo gives all its boost from here
	lagTime: number, -- s a turbo takes to spin up
	antiLag: number, -- 0 to 1: how much of its speed it keeps with the throttle closed
	shiftUp: number, -- of the redline: where the automatic takes the next gear
	shiftDown: number, -- of the redline: it goes down when the lower gear would turn slower than this
	shiftTime: number, -- s without drive
	pullAway: number, -- of the redline, held by the clutch until the car catches up
	revTime: number, -- s for the revs to follow
	reverseForce: number, -- of the forward force
	clutchBite: number, -- times the engine's torque that the clutch can carry while it slips
	flywheel: number, -- kg m2
	dragArea: number, -- m2
	gutterHold: number, -- times a wheel's parked weight: how hard a gutter's wall can hold it
	gutterCatch: number, -- the same, for how hard a gutter pulls in a wheel beside it
	gutterLeave: number, -- 0 to 1, of full steering: this far away from a gutter, and it lets go
	gutterFastest: number, -- m/s: faster than this and no gutter holds or takes it
	gutterReach: number, -- m from the gutter where that starts
	gutterScrub: number, -- share of that which rubs off as drag
	wallGrace: number, -- s. These six are for the game: what leaning on a barrier costs
	wallDrag: number, -- m/s2
	wallSlowest: number, -- m/s
	wallPower: number, -- 0 to 1
	wallWeakTime: number, -- s
	wallHit: number, -- m/s per m/s
	steerLock: number, -- rad
	lockLostPerSpeed: number, -- share of lock lost per m/s
	lockLostMax: number, -- 0 to 1
	steerSlip: number, -- rad past the bend itself that full steering may turn the front wheels
	steerBend: number, -- m2/s2: how tight a bend full steering asks for
	selfSteer: number, -- s, rad of steer per rad/s of yaw
	driftHelp: number, -- 0 to 1: how much of a slide the front wheels steer into by themselves
	driftHelpMost: number, -- rad, the most that the help may steer
	driftHelpFrom: number, -- rad. A smaller slide is just cornering
	driftHelpSpeed: number, -- m/s. Slower than this the help fades
	slideTime: number, -- s the drift help takes to see a slide
	swingTime: number, -- s the front wheels take to swing with the car (selfSteer)
	steerPressRate: number, -- per second
	steerReleaseRate: number, -- per second
	lowered: number, -- m that the body sits lower than it was modelled
	gravityShare: number, -- of workspace.Gravity
	hillGravity: number, -- m/s2, along the road
	grip: number, -- times what the tyres give, all four
	tailGrip: number, -- times what the rear tyres give sideways
	rollGuard: number, -- 0 to 1: how far up the tyres push sideways when the car is about to fall over
	brakeSlip: number, -- the brakes aim for a wheel this share slower than the road
}

-- What goes into Car.step, and what comes out
export type BodyState = {
	cframe: CFrame, -- of the centre of mass
	velocity: Vector3, -- m/s, world
	spin: Vector3, -- rad/s, world
	gravity: number, -- m/s2, after gravityShare
}
export type Inputs = { throttle: number, brake: number, steer: number, handbrake: boolean, reverse: boolean } & {
	clutch: boolean?, -- pressed: no drive
	manual: boolean?, -- sequential gearbox
	shift: number?, -- sequential: gears up (or down, below 0), for one frame
}
-- A wall beside a wheel, low down: the side of a gutter
export type Wall = {
	point: Vector3, -- m, world, anywhere on it
	away: Vector3, -- out of the wall, towards the wheel
	height: number, -- m, from the gutter's floor to its edge
}
export type Contact = {
	point: Vector3, -- m, world, where the road is under the wheel
	normal: Vector3,
	material: string,
	walls: { [string]: Wall }?, -- only in a gutter: left and right
	beside: Wall?, -- the near wall of a gutter just outside this wheel, which could drop in
}
export type Contacts = { [WheelName]: Contact? }
export type WheelResult = {
	travel: number, -- m
	steer: number, -- rad
	camber: number, -- rad
	spin: number, -- rad/s
	slide: number, -- m/s, the tread over the road: sideways, spinning and locked together
	across: number, -- m/s, the sideways part of it
	rolling: number, -- m/s, how fast the road goes by along the wheel
	load: number, -- weight on it, 1 when parked, 0 in the air
	grip: number, -- share in use, 0 to 1
	weight: number, -- N on it
	forward: number, -- N its tyre pushes the car forwards
	side: number, -- N to the right
	hook: number?, -- N a gutter's wall holds it with
}
export type Result = {
	force: Vector3, -- N, world, from the road (and later the air). Gravity is not in it
	torque: Vector3, -- Nm, world, around the centre of mass
	wheels: { [WheelName]: WheelResult },
}

-- What a plugin may know about the car. Read only
export type State = {
	speed: number, -- m/s at the front tyres' tread, like a real speedometer
	gear: number, -- 0 is neutral, -1 reverse
	rpm: number,
	redline: number,
	gearSpeeds: { number }, -- m/s at the redline, first to last
	engine: { boost: number, torque: number, toWheels: number, turning: number, open: boolean, limiting: boolean, shifting: number, kicking: boolean }, -- Sim/Engine
	settings: Settings,
	wall: { touching: boolean, riding: boolean, corner: Vector3? }?, -- the barrier it leans on, if the game looks for one
	tyres: { left: number, worn: boolean, boosted: boolean }?, -- how much tyre is left, 0 to 1, if the game wears them
	inputs: Inputs,
	wheels: { [WheelName]: WheelResult },
}
-- Every module in Plugins is one of these. It starts when someone gets in, and stops when they get out
export type Plugin = (root: BasePart) -> { update: (state: State) -> (), stop: () -> () }

-- How much grip there is, in newtons: forwards, then sideways
export type Tyre = {
	limits: (
		self: Tyre,
		load: number,
		restLoad: number,
		slipAngle: number,
		slipRatio: number,
		camber: number,
		speed: number,
		material: string,
		dt: number,
		pulling: number -- share of the forward grip that the engine or the brakes use now, 0 to 1
	) -> (number, number),
}
export type TyreFactory = (isFront: boolean) -> Tyre

return {}
