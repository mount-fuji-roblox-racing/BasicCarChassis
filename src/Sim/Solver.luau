-- WHAT THE ROAD DOES TO THE CAR. The heart of the physics, and the hardest file. You do not need it to tune the car.
--
-- Everything hangs together: the spring decides how hard the tyre is pressed, that decides its grip, the grip turns the car,
-- and the turning car presses on the springs. So we cannot work them out one after the other. Instead we guess, and improve
-- the guess a few times. That is quick and it does not shake.
--
-- Solves springs, brakes, tyres and body together. Formulas, 4 (and 8: weight transfer comes by itself, never add it).
--
-- The frame is cut into slices. In each slice, every push is nudged four times towards what it wants: a spring towards its
-- force, a brake towards its wheel speed, a tyre towards not sliding. The running TOTAL of a push is limited, never the
-- change. The next slice starts from the last one's totals.
local Types = require("../Types")
local Body = require("./Body")
local Geometry = require("./Geometry")
local Hook = require("./Hook")
local Suspension = require("./Suspension")
local Wheel = require("./Wheel")

local Solver = {}

local LONGEST_FRAME = 0.1 -- s. After a freeze the car carries on as if only this much time had passed
local SLICE = 1 / 240 -- s, at most
local PASSES = 4
local STOPPED = 0.5 -- m/s. Below this they aim for a wheel that stands still

-- ===== THE WORDS =====
export type Demand = { steer: number, drive: number, brake: number, handbrake: number } & { -- rad, then Nm
	fastest: number?, -- rad/s: the engine does not drive this wheel faster
}

export type Car = { settings: Types.Settings, wheels: { Wheel.Wheel } }

type Wheel = Wheel.Wheel
type Grip = Wheel.Grip

-- ===== ONE WHEEL: spring, brake, tyre =====
-- "wheel.load", ".forward", ".side" and ".braking" are the pushes. Each function below nudges one of them
-- Start a slice from the last one's totals
local function carryOn(body: Body.Body, wheel: Wheel, grip: Grip?, demand: Demand)
	if grip then
		Body.apply(body, grip.up, wheel.load)
		Body.apply(body, grip.along, wheel.forward)
		Body.apply(body, grip.across, wheel.side)
	else
		wheel.load, wheel.forward, wheel.side = 0, 0, 0
	end
	local perTorque = body.slice / wheel.axle.wheelInertia
	wheel.spin += (wheel.braking - wheel.forward * wheel.model.radius) * perTorque
	-- The engine only adds what is left up to the rev limit
	local way = math.sign(demand.drive)
	local room = math.max((demand.fastest or math.huge) - wheel.spin * way, 0)
	wheel.spin += way * math.min(math.abs(demand.drive) * perTorque, room)
end

-- The spring's force at the END of the slice, so a stiff one cannot overshoot
local function solveSpring(body: Body.Body, wheel: Wheel, grip: Grip)
	local slice, arms = body.slice, grip.arms
	local closing = -Body.speedAlong(body, grip.up) / grip.facing
	local wanted, stiffness, damping =
		Suspension.force(wheel.axle, wheel.restLoad, wheel.travel, closing, wheel.other.travel, arms.motionRatio)
	-- Part of the tyre's push goes through the arms instead of the spring
	local slowing = wheel.forward * Body.speedAlong(body, grip.along) < 0
	local throughArms = wheel.side * wheel.outward * arms.sideSlope
		+ wheel.forward * (if slowing then arms.brakeSlope else arms.driveSlope)
	wanted += stiffness * slice * closing - throughArms
	-- Pushing harder also lowers the closing speed, which lowers the force. Solve for where the two meet
	local softness = (stiffness * slice + damping) * slice * grip.up.give / grip.facing
	local load = math.max(0, (wanted + softness * wheel.load) / (1 + softness))
	Body.apply(body, grip.up, load - wheel.load)
	wheel.load = load
end

-- slip: brakes aim for a wheel this share slower than the road. Formulas, 13
local function solveBrake(body: Body.Body, wheel: Wheel, grip: Grip?, demand: Demand, slip: number)
	local road = if grip then Body.speedAlong(body, grip.along) else 0
	local rolling = demand.handbrake <= 0 and math.abs(road) > STOPPED
	local target = if rolling then road * (1 - slip) / wheel.model.radius else 0
	-- A brake can only slow a wheel down, never turn it faster
	local most = demand.brake + demand.handbrake
	local lowest, highest = if target < 0 then 0 else -most, if target > 0 then 0 else most
	local perTorque = body.slice / wheel.axle.wheelInertia
	local total = math.clamp(wheel.braking + (target - wheel.spin) / perTorque, lowest, highest)
	wheel.spin += (total - wheel.braking) * perTorque
	wheel.braking = total
end

-- The tyre pushes until it stops sliding on the road, up to its limits
local function solveTyre(body: Body.Body, wheel: Wheel, grip: Grip)
	local slice, radius, inertia = body.slice, wheel.model.radius, wheel.axle.wheelInertia
	local most = grip.forwardLimit * wheel.load
	local sliding = Body.speedAlong(body, grip.along) - wheel.spin * radius
	local give = grip.along.give + radius * radius / inertia
	local forward = math.clamp(wheel.forward - sliding / (give * slice), -most, most)
	Body.apply(body, grip.along, forward - wheel.forward)
	wheel.spin -= (forward - wheel.forward) * radius * slice / inertia
	wheel.forward = forward

	most = grip.sideLimit * wheel.load
	sliding = Body.speedAlong(body, grip.across)
	local side = math.clamp(wheel.side - sliding / (grip.across.give * slice), -most, most)
	Body.apply(body, grip.across, side - wheel.side)
	wheel.side = side
end

local function solveWheel(body: Body.Body, wheel: Wheel, grip: Grip?, demand: Demand, brakeSlip: number)
	if grip then
		solveSpring(body, wheel, grip)
	end
	solveBrake(body, wheel, grip, demand, brakeSlip)
	if grip then
		solveTyre(body, wheel, grip)
	end
end

-- ===== NOT TIPPING OVER =====
-- Tyres push at the road, and the car's middle is 0.7 m above it. So from about 1.1 g sideways a car falls over, and with
-- better tyres a full slide goes well past that. A real tyre would let go; ours grips more the further sideways it is.
-- So when the wheels on one side get light, the sideways push moves up from the road towards the car's middle: the car slides
-- on and keeps its wheels down. The grip stays the same. In normal driving both sides carry enough, and this does nothing.
-- Returns 0 to rollGuard
local LIGHT = 0.15 -- of what a side carries when parked. Below this it starts. In ordinary hard driving it stays above

function Solver.tipping(car: Car): number
	local left, right, parked = 0, 0, 0
	for _, wheel in car.wheels do
		if wheel.outward < 0 then
			left += wheel.load
		else
			right += wheel.load
		end
		parked += wheel.restLoad / 2
	end
	if left + right == 0 then
		return 0 -- in the air, or not down yet: nothing to fall over
	end
	return car.settings.rollGuard * math.clamp(1 - math.min(left, right) / math.max(parked * LIGHT, 1), 0, 1)
end

-- ===== THE WHOLE CAR, ONE FRAME =====
-- Force and torque of one wheel on the car, N and Nm, in the world's directions
local function pushOnCar(body: Body.Body, wheel: Wheel, grip: Grip?): (Vector3, Vector3)
	if not grip then
		return Vector3.zero, Vector3.zero
	end
	local up, along, across = grip.up, grip.along, grip.across
	local force = up.direction * wheel.load + along.direction * wheel.forward + across.direction * wheel.side
	local torque = up.lever * wheel.load + along.lever * wheel.forward + across.lever * wheel.side
	return body.cframe:VectorToWorldSpace(force), body.cframe:VectorToWorldSpace(torque)
end

-- relief: m/s2, taken off the pull of a hill (Car.hillRelief)
function Solver.solve(
	car: Car,
	state: Types.BodyState,
	demands: { [Types.WheelName]: Demand },
	contacts: Types.Contacts,
	dt: number,
	relief: Vector3?
): Types.Result
	dt = math.min(dt, LONGEST_FRAME)
	local slices = math.ceil(dt / SLICE - 1e-6)
	local body = Body.new(car.settings, state, dt / slices)
	local pull = Vector3.new(0, -state.gravity, 0) + (relief or Vector3.zero)
	local result: Types.Result = { force = (relief or Vector3.zero) * car.settings.mass, torque = Vector3.zero, wheels = {} }
	local grips: { [Wheel]: Grip? } = {}
	local hooks: { [Wheel]: { any } } = {}
	local held: { [Wheel]: number } = {}

	-- Each slice: gravity, find the road, then improve the guess PASSES times, then add it all up
	for _ = 1, slices do
		body.velocity += body.cframe:VectorToObjectSpace(pull * body.slice)
		local raised = Solver.tipping(car)
		for _, wheel in car.wheels do
			grips[wheel] = Wheel.findRoad(body, wheel, demands[wheel.name].steer, contacts[wheel.name], raised)
			hooks[wheel] = Hook.find(body, wheel, grips[wheel], contacts[wheel.name], car.settings)
		end
		for _, wheel in car.wheels do
			carryOn(body, wheel, grips[wheel], demands[wheel.name])
			for _, hook in hooks[wheel] do
				Hook.carryOn(body, hook)
			end
		end
		for _ = 1, PASSES do
			for _, wheel in car.wheels do
				solveWheel(body, wheel, grips[wheel], demands[wheel.name], car.settings.brakeSlip)
				for _, hook in hooks[wheel] do
					Hook.solve(body, hook)
				end
			end
		end
		for _, wheel in car.wheels do
			local force, torque = pushOnCar(body, wheel, grips[wheel])
			result.force += force / slices
			result.torque += torque / slices
			held[wheel] = 0
			for _, hook in hooks[wheel] do
				local rub = Hook.rub(body, hook, car.settings.gutterScrub)
				if rub ~= 0 then
					Body.apply(body, hook.along, rub)
				end
				local push, along = hook.push, hook.along
				local f = push.direction * hook.memory.force + (if along then along.direction * rub else Vector3.zero)
				local t = push.lever * hook.memory.force + (if along then along.lever * rub else Vector3.zero)
				result.force += body.cframe:VectorToWorldSpace(f) / slices
				result.torque += body.cframe:VectorToWorldSpace(t) / slices
				held[wheel] += hook.memory.force
			end
		end
		Body.advance(body)
	end

	-- What the wheels look like now, for the picture, the sounds and the debug panel
	for _, wheel in car.wheels do
		local grip = grips[wheel]
		local along = if grip then Body.speedAlong(body, grip.along) - wheel.spin * wheel.model.radius else 0
		local across = if grip then Body.speedAlong(body, grip.across) else 0
		result.wheels[wheel.name] = {
			travel = wheel.travel,
			steer = demands[wheel.name].steer,
			camber = Geometry.at(wheel.arms, wheel.travel).camber,
			spin = wheel.spin,
			slide = math.sqrt(along * along + across * across),
			across = across,
			rolling = if grip then Body.speedAlong(body, grip.along) else 0,
			load = wheel.load / wheel.restLoad,
			weight = wheel.load,
			forward = wheel.forward,
			side = wheel.side,
			hook = held[wheel],
			-- Of what it can push forwards. The sideways limit is no use here: it grows with the slip angle, from 0
			grip = if grip and wheel.load > 0
				then math.min(1, math.sqrt(wheel.forward ^ 2 + wheel.side ^ 2) / (grip.forwardLimit * wheel.load))
				else 0,
		}
	end
	return result
end

return Solver
