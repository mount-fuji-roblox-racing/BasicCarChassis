-- THE WHOLE CAR ON ONE PAGE. A good place to start reading.
-- In: where the car is, what the driver presses, where the road is. Out: how hard to push the car, and how its wheels move.
-- Client calls Car.step once every frame.
-- One car: its wheels, and what the driver asks of each. Start reading here; the solver does the rest.
local Types = require("../Types")
local Controls = require("./Controls")
local Engine = require("./Engine")
local Geometry = require("./Geometry")
local Solver = require("./Solver")

local Car = {}

-- swing: rad/s, the car's rotation as its front wheels have felt it so far
-- sliding: rad between where it points and where it goes, right is positive, eased the same way
export type Car = Solver.Car & { swing: number, sliding: number, engine: Engine.Engine }

-- FEEL: s the front wheels take to swing with the car. Without it they turn the car back harder than it turned, every
-- frame, from speed x selfSteer > wheelbase (95 km/h on a hatchback), and it shakes
local SWING_TIME = 0.1
local SLIDE_TIME = 0.08 -- FEEL: s the drift help takes to see a slide. Shorter: catches sooner, but feels robotic

local function isFront(name: Types.WheelName): boolean
	return name == "FL" or name == "FR"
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
			tyre = tyre(isFront(name)),
			restLoad = 0,
			travel = 0,
			spin = 0,
			load = 0,
			forward = 0,
			side = 0,
			braking = 0,
		}
	end
	local fl, fr, rl, rr = wheel("FL", -1), wheel("FR", 1), wheel("RL", -1), wheel("RR", 1)
	fl.other, fr.other, rl.other, rr.other = fr, fl, rr, rl
	return { settings = settings, wheels = { fl, fr, rl, rr }, swing = 0, sliding = 0, engine = Engine.new(settings) }
end

-- Standing still again, as if just made. For a restart: making a new car takes long enough to see
function Car.reset(car: Car)
	for _, wheel in car.wheels do
		wheel.travel, wheel.spin, wheel.load, wheel.forward, wheel.side, wheel.braking = 0, 0, 0, 0, 0, 0
	end
	car.swing, car.sliding, car.engine = 0, 0, Engine.new(car.settings)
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
	car.swing += (turning - car.swing) * (1 - math.exp(-dt / SWING_TIME))
	local sideways = body.velocity:Dot(body.cframe.RightVector)
	local sliding = if forwards > 1 then math.atan2(sideways, forwards) else 0
	car.sliding += (sliding - car.sliding) * (1 - math.exp(-dt / SLIDE_TIME))
	local steer = Controls.steer(settings, inputs.steer, speed, car.swing, Controls.driftHelp(settings, car.sliding, speed))

	-- 2. Engine: how hard does it turn the wheels?
	local spin = 0 -- of the fastest driven wheel. One that spins takes the engine up to the redline, where it pulls less
	for _, wheel in car.wheels do
		if wheel.axle.driveShare > 0 and math.abs(wheel.spin) > math.abs(spin) then
			spin = wheel.spin
		end
	end
	local drive = Engine.step(car.engine, settings, inputs, forwards, spin, car.wheels[1].model.radius, dt)

	-- 3. Tell each wheel what is asked of it: steer this far, drive this hard, brake this hard
	local front, rear = math.abs(car.wheels[1].model.centre.Z), math.abs(car.wheels[3].model.centre.Z)
	local demands = {}
	for _, wheel in car.wheels do
		local axle, atFront = wheel.axle, isFront(wheel.name)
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

	-- 4. The solver works out what the road does about it. Then the air slows the car down
	local result = Solver.solve(car, body, demands, contacts, dt, Car.hillRelief(car, body.gravity, contacts))
	if speed > 0 then
		result.force -= body.velocity.Unit * Controls.drag(settings, speed)
	end
	return result
end

return Car
