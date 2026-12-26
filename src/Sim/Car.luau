-- THE WHOLE CAR ON ONE PAGE. A good place to start reading.
-- In: where the car is, what the driver presses, where the road is. Out: how hard to push the car, and how its wheels move.
-- Client calls Car.step once every frame.
-- One car: its wheels, and what the driver asks of each. Start reading here; the solver does the rest.
local Types = require("../Types")
local Controls = require("./Controls")
local Engine = require("./Engine")
local Geometry = require("./Geometry")
local Solver = require("./Solver")
local Wheel = require("./Wheel")

local Car = {}

local FREE = 1 -- s after the handbrake before a gutter may take the car again
local GO = 0.1 -- s that a gutter takes to let go of a driver who steers away from it, so that there is no jerk
local MEANT = 0.25 -- s that he must do so once he rides in it. Shorter is a correction, not a goodbye
local RIDES = 0.3 -- s in the gutter, and he rides in it. Before that he only touched it
local SLIDES = math.rad(10) -- more sideways than this, and he is saving a slide: then it lets go at once
local STAY = 0.5 -- s that it leaves him alone after that, unless he steers towards it
local TOWARDS = 0.1 -- of full steering
local CALM = 5 / 3.6 -- m/s under the fastest speed for a gutter, before one may take the car again. Or it would come and go at that speed

-- swing: rad/s, the car's rotation as its front wheels have felt it so far
-- sliding: rad between where it points and where it goes, right is positive, eased the same way
-- leaving: s until a gutter may take it again. rushing: too fast for one
-- traction: 0 to 1, how much the traction control helps. For the game to set, the player chooses it. playing: s that it still lets the driver slide
-- tread: times the grip of all four, for the game to change while driving: worn tyres, or a boost
export type Car = Solver.Car & { swing: number, sliding: number, engine: Engine.Engine, lowered: number, leaving: number, rushing: boolean, tread: number, traction: number, playing: number }

local function isFront(name: Types.WheelName): boolean
	return name == "FL" or name == "FR"
end

-- A tyre with this car's own numbers put over it
local function makeTyre(settings: Types.Settings, name: Types.WheelName, tyre: Types.TyreFactory): Types.Tyre
	local new = tyre(isFront(name)) :: any
	local numbers: any = settings.tyreNumbers or {}
	for part, into in { [if isFront(name) then "front" else "rear"] = new.axle, shared = new.shared } do
		for key, value in numbers[part] or {} do
			assert(into[key], `the tyre has no number called {key}`)
			into[key] = value
		end
	end
	return new
end

-- ===== MAKING A CAR: once, when someone sits down =====
-- Four wheels, an engine, and the numbers from Settings
function Car.new(settings: Types.Settings, model: Types.ModelData, tyre: Types.TyreFactory): Car
	local function wheel(name: Types.WheelName, outward: number): any
		return {
			name = name,
			model = model.wheels[name],
			outward = outward,
			axle = if isFront(name) then settings.front else settings.rear,
			arms = Geometry.build(model.wheels[name], outward),
			tyre = makeTyre(settings, name, tyre),
			grip = 1,
			sideGrip = 1,
			restLoad = 0,
			travel = 0,
			spin = 0,
			load = 0,
			forward = 0,
			side = 0,
			braking = 0,
			hooks = {},
			ignores = 0,
			alone = 0,
			rode = 0,
			away = 0,
		}
	end
	local fl, fr, rl, rr = wheel("FL", -1), wheel("FR", 1), wheel("RL", -1), wheel("RR", 1)
	fl.other, fr.other, rl.other, rr.other = fr, fl, rr, rl
	local car = { settings = settings, wheels = { fl, fr, rl, rr }, swing = 0, sliding = 0, engine = Engine.new(settings), lowered = 0, leaving = 0, rushing = false, tread = 1, traction = 0, playing = 0 }
	Car.lower(car)
	return car
end

-- Ride height: the wheels move up into the body, so the body sits lower. Again after settings.lowered changes
function Car.lower(car: Car)
	local change = car.settings.lowered - car.lowered
	car.lowered = car.settings.lowered
	for _, wheel in car.wheels do
		wheel.model.centre += Vector3.new(0, change, 0)
	end
end

-- Other tyres, while it drives
function Car.fit(car: Car, tyre: Types.TyreFactory)
	for _, wheel in car.wheels do
		wheel.tyre = makeTyre(car.settings, wheel.name, tyre)
	end
end

-- Standing still again, as if just made. For a restart: making a new car takes long enough to see
function Car.reset(car: Car)
	for _, wheel in car.wheels do
		wheel.travel, wheel.spin, wheel.load, wheel.forward, wheel.side, wheel.braking = 0, 0, 0, 0, 0, 0
		table.clear(wheel.hooks)
		wheel.ignores, wheel.alone, wheel.rode, wheel.away = 0, 0, 0, 0
	end
	car.swing, car.sliding, car.engine = 0, 0, Engine.new(car.settings)
	car.leaving, car.playing = 0, 0
end

-- ===== HILLS =====
-- The car weighs about 2.4 times what a real one does, because Roblox's gravity is so strong. That is right for grip and
-- jumps, but every hill would pull 2.4 times too hard: far too fast down, slow and slippery up. So ALONG the road the car only
-- feels hillGravity, a real one. Straight into the road, and in the air, nothing changes.
-- Returns the part to take off, m/s2. gravity: m/s2
function Car.hillRelief(car: Car, gravity: number, contacts: Types.Contacts): Vector3
	local normals, onRoad = Vector3.zero, 0
	for _, wheel in car.wheels do
		local contact = contacts[wheel.name]
		if contact and wheel.load > 0 then
			normals += contact.normal
			onRoad += 1
		end
	end
	if onRoad == 0 then
		return Vector3.zero
	end
	local normal = normals.Unit
	local alongRoad = Vector3.new(0, -1, 0) + normal * normal.Y -- downhill, as long as the hill is steep
	return -alongRoad * math.max(gravity - car.settings.hillGravity, 0) * onRoad / 4
end

-- ===== TRACTION CONTROL =====
-- A driven tyre that pulls with all it has, has nothing left to hold the car sideways (TarmacTyre, powerLoss). With a strong engine
-- and a foot that is flat on the gas, that is a spin in every bend. This takes engine away until the tyres can do both: the more
-- the driver steers or the car slides, the more is kept for sideways. On a straight it only stops wheelspin, and that is quicker.
-- A pull on the handbrake says "I want to slide": then it keeps out of it until the car is straight again.
local STRAIGHT = 0.95 -- of the grip that may go forwards with the wheels straight
local BEND = 0.65 -- of that is kept back at full steering
local CAUGHT = math.rad(4) -- a slide from here takes more away
local LOST = math.rad(14) -- from here on there is almost nothing left
local LEAST = 0.12
local DONE = math.rad(5) -- a slide on purpose is over below this,
local BUILDS = 0.7 -- s after the handbrake at the earliest: a short tap needs a moment to become a slide
-- Returns the share of the engine that is let through. drive: Nm, of all driven wheels
function Car.tame(car: Car, drive: number, inputs: Types.Inputs, forwards: number, dt: number): number
	local slide = math.abs(car.sliding)
	if inputs.handbrake then
		car.playing = BUILDS
	elseif slide < DONE or car.playing == 0 then
		car.playing = math.max(car.playing - dt, 0)
	end
	if car.traction == 0 or car.playing > 0 or drive * car.engine.gear <= 0 or forwards < -1 then
		return 1
	end
	local most = { front = 0, rear = 0 }
	for _, wheel in car.wheels do
		if wheel.axle.driveShare > 0 then
			local rubber = (wheel.tyre :: any).axle.grip or 1
			local can = rubber * wheel.grip * math.max(wheel.load, wheel.restLoad * 0.3) * wheel.model.radius
			local keep = if isFront(wheel.name) then 0 else 1 -- only the rear loses the car. Pulling front wheels lose nothing sideways
			local share = STRAIGHT * (1 - BEND * math.abs(inputs.steer) * keep)
			share *= 1 - math.clamp((slide - CAUGHT) / (LOST - CAUGHT), 0, 1) * keep
			local axle = if isFront(wheel.name) then "front" else "rear"
			most[axle] += can * math.max(share, LEAST) / wheel.axle.driveShare
		end
	end
	-- With four driven wheels the axle that can take less decides, because the split between them is fixed
	local least = math.huge
	for _, torque in most do
		least = if torque > 0 then math.min(least, torque) else least
	end
	return 1 - car.traction * (1 - math.min(least / math.abs(drive), 1))
end

-- ===== GETTING OUT OF A GUTTER =====
-- Too fast, or steer away from it, and it lets go. Not in yet, as in a slide with the wheels turned against it: it does not take the wheel at all
function Car.leave(car: Car, wheel: Wheel.Wheel, steer: number, dt: number)
	local away = -steer * wheel.outward -- 1: fully away from the side this wheel is on
	local inside = next(wheel.hooks) ~= nil
	wheel.rode = if inside then wheel.rode + dt else 0
	wheel.away = if away > car.settings.gutterLeave then wheel.away + dt else 0
	local patient = wheel.rode > RIDES and wheel.ignores == 0 and math.abs(car.sliding) < SLIDES
	if car.rushing then
		wheel.ignores = if inside then math.min(wheel.ignores + dt / GO, 1) else 1
	elseif wheel.away > (if patient then MEANT else 0) then
		wheel.ignores = if inside then math.min(wheel.ignores + dt / GO, 1) else 1
		wheel.alone = STAY
	else
		wheel.alone = if away < -TOWARDS then 0 else math.max(wheel.alone - dt, 0)
		if wheel.alone == 0 or wheel.ignores < 1 then
			wheel.ignores = 0
		end
	end
end

-- ===== ONE FRAME OF DRIVING =====
function Car.step(
	car: Car,
	body: Types.BodyState,
	inputs: Types.Inputs,
	contacts: Types.Contacts,
	dt: number
): Types.Result
	local settings, speed = car.settings, body.velocity.Magnitude
	-- 1. Steering: how far do the front wheels turn?
	-- Caster swings the wheels the way the car is going, so not when it rolls backwards
	local forwards = body.velocity:Dot(body.cframe.LookVector)
	local turning = if forwards > 0 then body.spin:Dot(body.cframe.UpVector) else 0
	car.swing += (turning - car.swing) * (1 - math.exp(-dt / math.max(settings.swingTime, 0.001)))
	local sideways = body.velocity:Dot(body.cframe.RightVector)
	local sliding = if forwards > 1 then math.atan2(sideways, forwards) else 0
	car.sliding += (sliding - car.sliding) * (1 - math.exp(-dt / math.max(settings.slideTime, 0.001)))
	local steer = Controls.steer(settings, inputs.steer, speed, car.swing, Controls.driftHelp(settings, car.sliding, speed))

	-- 2. Engine: how hard does it turn the wheels?
	local spin = 0 -- of the fastest driven wheel. One that spins takes the engine up to the redline, where it pulls less
	for _, wheel in car.wheels do
		if wheel.axle.driveShare > 0 and math.abs(wheel.spin) > math.abs(spin) then
			spin = wheel.spin
		end
	end
	local drive = Engine.step(car.engine, settings, inputs, forwards, spin, car.wheels[1].model.radius, dt)

	for _, wheel in car.wheels do
		wheel.grip = settings.grip * car.tread
	end
	drive *= Car.tame(car, drive, inputs, forwards, dt)

	-- 3. Tell each wheel what is asked of it: steer this far, drive this hard, brake this hard
	local front, rear = math.abs(car.wheels[1].model.centre.Z), math.abs(car.wheels[3].model.centre.Z)
	local demands = {}
	for _, wheel in car.wheels do
		local axle, atFront = wheel.axle, isFront(wheel.name)
		wheel.sideGrip = if atFront then 1 else settings.tailGrip
		-- Weight on this wheel when parked. The axle nearer the centre of mass carries more
		wheel.restLoad = settings.mass * body.gravity / 2 * (if atFront then rear else front) / (front + rear)
		demands[wheel.name] = {
			steer = if atFront then steer else 0,
			drive = drive * axle.driveShare / 2,
			fastest = if drive * car.engine.gear > 0 then Engine.fastest(car.engine, settings) else nil,
			brake = axle.brakeTorque * inputs.brake,
			handbrake = if inputs.handbrake then axle.handbrakeTorque else 0,
		}
	end

	-- A gutter takes the wheels that come near and keeps them, until you steer away from it or go too fast. The handbrake lets go too
	car.leaving = if inputs.handbrake then FREE else math.max(car.leaving - dt, 0)
	car.rushing = forwards > settings.gutterFastest - (if car.rushing then CALM else 0)
	for _, wheel in car.wheels do
		wheel.wanted = forwards > 3 and car.leaving == 0 and not car.rushing
		Car.leave(car, wheel, inputs.steer, dt)
	end

	-- 4. The solver works out what the road does about it. Then the air slows the car down
	local result = Solver.solve(car, body, demands, contacts, dt, Car.hillRelief(car, body.gravity, contacts))
	if speed > 0 then
		result.force -= body.velocity.Unit * Controls.drag(settings, speed)
	end
	return result
end

return Car
