-- ENGINE, CLUTCH AND GEARBOX. Throttle and gear go in, and how hard the wheels are turned comes out.
-- Change this for how shifting feels. For power and gear lengths, change Settings instead.
-- Engine, clutch and gearbox: throttle -> torque on the driven wheels. Formulas, 5.
local Types = require("../Types")

local Engine = {}

export type Engine = {
	gear: number, -- 1 is first, 0 neutral, -1 reverse
	rpm: number,
	shifting: number, -- s until the next gear is in
	kicking: boolean, -- the clutch was open, and the revs are not back to the wheels yet
	-- What it did last frame. Only for the debug panel
	torque: number, -- Nm, of the engine itself. Below 0: it brakes the car
	toWheels: number, -- Nm, on all driven wheels together
	turning: number, -- rpm that the wheels make it turn at
	open: boolean, -- the clutch
	limiting: boolean, -- the rev limiter cuts the fuel
}

-- ===== NUMBERS TO TUNE =====
local RPM = 60 / (2 * math.pi) -- per rad/s
local BOOST_RPM, NO_BOOST = 3000, 0.4 -- FEEL: the turbo is awake from here; share of the torque without it
local SHIFT_UP, SHIFT_DOWN = 0.93, 0.8 -- of the redline. Down: what the lower gear would turn at
local SHIFT_TIME = 0.1 -- FEEL: s without drive
local PULL_AWAY = 0.45 -- FEEL: of the redline, held by the clutch until the car catches up
local REV_TIME = 0.08 -- FEEL: s for the revs to follow
local REVERSE = 0.35 -- FEEL: of the forward force
local OVER_REV = 2 -- FEEL: too low a gear brakes with up to this many times the engine braking at the redline
local LIMITER = 1.01 -- of the redline: from here the engine is cut. Just above it, or the wheels would flutter at the redline
local CLUTCH = 1.5 -- times the engine's torque that the clutch can carry while it slips
local FLYWHEEL = 0.12 -- kg m2
local KICK_ENDS = 150 -- rpm above the wheels

-- ===== THE ENGINE =====
function Engine.new(settings: Types.Settings): Engine
	return {
		gear = 1, rpm = settings.idle, shifting = 0, kicking = false,
		torque = 0, toWheels = 0, turning = 0, open = false, limiting = false,
	}
end

-- At full throttle, Nm: flat, then falling so that the power stays the same
function Engine.torque(settings: Types.Settings, rpm: number): number
	if rpm > settings.redline * LIMITER then
		return 0
	end
	local boost = NO_BOOST + (1 - NO_BOOST) * math.min(rpm / BOOST_RPM, 1)
	return math.min(settings.peakTorque * boost, settings.power / math.max(rpm / RPM, 1))
end

-- ===== THE AUTOMATIC GEARBOX: which gear does it want? =====
-- Goes by road speed, so wheelspin does not change gear. rolling: rad/s of a wheel that does not slip
local function automatic(engine: Engine, settings: Types.Settings, reverse: boolean, rolling: number): number
	local gears, redline = settings.gears, settings.redline
	if reverse then
		return -1
	end
	local gear = math.max(engine.gear, 1)
	while gear < #gears and rolling * gears[gear] * RPM > SHIFT_UP * redline do
		gear += 1
	end
	while gear > 1 and rolling * gears[gear - 1] * RPM < SHIFT_DOWN * redline do
		gear -= 1
	end
	return gear
end

-- ===== EVERY FRAME =====
-- Torque for all driven wheels together, Nm. speed: m/s forwards. spin: rad/s, the fastest driven wheel. radius: m
function Engine.step(
	engine: Engine,
	settings: Types.Settings,
	inputs: Types.Inputs,
	speed: number,
	spin: number,
	radius: number,
	dt: number
): number
	-- 1. Change gear, if the driver or the automatic wants to
	engine.shifting = math.max(0, engine.shifting - dt)
	local gear = engine.gear
	if inputs.manual then -- one gear for each press, at any speed and at any time (owner's rule)
		gear = math.clamp(gear + (inputs.shift or 0), -1, #settings.gears)
	elseif engine.shifting == 0 then
		gear = automatic(engine, settings, inputs.reverse, speed / radius)
	end
	if gear ~= engine.gear then
		engine.gear, engine.shifting = gear, SHIFT_TIME
	end
	-- 2. How fast does the engine turn, and how hard does it pull there?
	local ratio, throttle = settings.gears[math.max(engine.gear, 1)], inputs.throttle
	local turning = math.abs(spin) * ratio * RPM -- what the wheels make the engine turn at

	-- The handbrake opens the clutch too (owner's rule). Then the revs run free
	local open = inputs.handbrake or inputs.clutch or engine.gear == 0
	local free = settings.idle + throttle * ((if open then 1 else PULL_AWAY) * settings.redline - settings.idle)
	local wanted = if open then free else math.clamp(turning, free, settings.redline)
	local torque = throttle * Engine.torque(settings, math.max(turning, free))

	-- 3. The clutch: let go of it at high revs and the car gets a kick
	engine.kicking = open or (engine.kicking and engine.rpm > wanted + KICK_ENDS)
	if engine.kicking and not open then
		-- The clutch slips: the flywheel gives what it has too much to the wheels
		local carried = CLUTCH * settings.peakTorque
		engine.rpm -= (carried - torque) / FLYWHEEL * RPM * dt
		torque = carried
	else
		engine.rpm += (wanted - engine.rpm) * (1 - math.exp(-dt / REV_TIME))
	end
	engine.turning, engine.open, engine.limiting = turning, open, turning > settings.redline * LIMITER
	-- 4. Nothing reaches the wheels with the clutch open or in the middle of a shift
	if open or engine.shifting > 0 then
		engine.torque, engine.toWheels = 0, 0
		return 0
	end

	-- 5. Pull, minus engine braking
	local direction = if engine.gear == -1 then -REVERSE else 1
	-- Lifting off brakes the car. So does the limiter, past the redline: it cuts the fuel
	local closed = if engine.limiting then 1 else 1 - throttle
	local drag = closed * settings.engineBraking * math.min(turning / settings.redline, OVER_REV) * math.sign(spin)
	engine.torque = torque - math.abs(drag)
	engine.toWheels = (direction * torque * settings.efficiency - drag) * ratio
	return engine.toWheels
end

-- ===== THE REV LIMITER =====
-- The fastest a wheel may be driven in this gear, rad/s. The solver holds every wheel to it, also one that is in the air
function Engine.fastest(engine: Engine, settings: Types.Settings): number
	return settings.redline / RPM / settings.gears[math.max(engine.gear, 1)]
end

return Engine
