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
	boost: number, -- bar
	spool: number, -- how fast the turbo spins, 0 to 1
}

-- ===== NUMBERS =====
-- What you may want to tune is in the car's settings. These only keep it from breaking
local RPM = 60 / (2 * math.pi) -- per rad/s
local OVER_REV = 2 -- FEEL: too low a gear brakes with up to this many times the engine braking at the redline
local LIMITER = 1.01 -- of the redline: from here the engine is cut. Just above it, or the wheels would flutter at the redline
local KICK_ENDS = 150 -- rpm above the wheels
local SPOOL_FROM = 0.35 -- of spoolRpm: below this the exhaust does not turn the turbo
local COASTS = 2 -- a turbo slows down this many times slower than it spins up, so a short lift costs little boost
local SUPER_FULL, SUPER_LEAST = 0.3, 0.5 -- a supercharger: full boost from this share of the redline; share of it at 0 rpm
local SUPER_COST = 0.15 -- of what it adds, because the engine has to turn it

-- Engine turns for one of the wheel, final drive included
function Engine.ratio(settings: Types.Settings, gear: number): number
	return settings.gears[math.max(gear, 1)] * settings.finalDrive
end

-- ===== THE ENGINE =====
function Engine.new(settings: Types.Settings): Engine
	return {
		gear = 1, rpm = settings.idle, shifting = 0, kicking = false,
		torque = 0, toWheels = 0, turning = 0, open = false, limiting = false, boost = 0, spool = 0,
	}
end

-- ===== TURBO AND SUPERCHARGER =====
-- How fast the exhaust would turn the turbo at these revs, 0 to 1
local function exhaust(settings: Types.Settings, rpm: number): number
	local from = SPOOL_FROM * settings.spoolRpm
	return math.clamp((rpm - from) / math.max(settings.spoolRpm - from, 1), 0, 1)
end

-- The most boost at these revs, bar: full throttle, and time enough to spin up
function Engine.fullBoost(settings: Types.Settings, rpm: number): number
	if settings.aspiration == "Turbo" then
		return settings.boostBar * exhaust(settings, rpm)
	elseif settings.aspiration == "Super" then
		return settings.boostBar * math.min(SUPER_LEAST + (1 - SUPER_LEAST) * rpm / (SUPER_FULL * settings.redline), 1)
	end
	return 0
end

-- The boost now. A supercharger is tied to the engine and follows at once. A turbo has to spin up first
local function breathe(engine: Engine, settings: Types.Settings, throttle: number, dt: number)
	if settings.aspiration == "Turbo" then
		local target = exhaust(settings, engine.rpm) * math.max(throttle, settings.antiLag)
		local time = settings.lagTime * (if target > engine.spool then 1 else COASTS)
		engine.spool += (target - engine.spool) * (1 - math.exp(-dt / math.max(time, 0.001)))
		engine.boost = settings.boostBar * engine.spool * throttle -- a closed throttle blows it off
	else
		engine.spool, engine.boost = 0, Engine.fullBoost(settings, engine.rpm) * throttle
	end
end

-- Times the bare engine's torque. boost: bar
local function gain(settings: Types.Settings, boost: number): number
	return 1 + boost * (if settings.aspiration == "Super" then 1 - SUPER_COST else 1)
end

-- At full throttle, Nm: flat, then falling so that the power stays the same. boost: bar
function Engine.torque(settings: Types.Settings, rpm: number, boost: number): number
	if rpm > settings.redline * LIMITER then
		return 0
	end
	local share = settings.lowRevTorque + (1 - settings.lowRevTorque) * math.min(rpm / math.max(settings.fullTorqueRpm, 1), 1)
	return math.min(settings.peakTorque * share, settings.power / math.max(rpm / RPM, 1)) * gain(settings, boost)
end

-- The most it can do with all its boost: W, the rpm where that starts, and Nm
function Engine.most(settings: Types.Settings): (number, number, number)
	local power, at, torque = 0, 0, 0
	for i = 0, 200 do
		local rpm = settings.redline * i / 200
		local here = Engine.torque(settings, rpm, Engine.fullBoost(settings, rpm))
		torque = math.max(torque, here)
		if here * rpm / RPM > power + 1 then
			power, at = here * rpm / RPM, rpm
		end
	end
	return power, at, torque
end

-- ===== THE AUTOMATIC GEARBOX: which gear does it want? =====
-- Goes by road speed, so wheelspin does not change gear. rolling: rad/s of a wheel that does not slip
local function automatic(engine: Engine, settings: Types.Settings, reverse: boolean, rolling: number): number
	local gears, redline = settings.gears, settings.redline
	if reverse then
		return -1
	end
	local gear = math.max(engine.gear, 1)
	while gear < #gears and rolling * Engine.ratio(settings, gear) * RPM > settings.shiftUp * redline do
		gear += 1
	end
	while gear > 1 and rolling * Engine.ratio(settings, gear - 1) * RPM < settings.shiftDown * redline do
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
		engine.gear, engine.shifting = gear, settings.shiftTime
	end
	-- 2. How fast does the engine turn, and how hard does it pull there?
	local ratio, throttle = Engine.ratio(settings, engine.gear), inputs.throttle
	local turning = math.abs(spin) * ratio * RPM -- what the wheels make the engine turn at

	-- The handbrake opens the clutch too (owner's rule). Then the revs run free
	local open = inputs.handbrake or inputs.clutch or engine.gear == 0
	local free = settings.idle + throttle * ((if open then 1 else settings.pullAway) * settings.redline - settings.idle)
	local wanted = if open then free else math.clamp(turning, free, settings.redline)
	breathe(engine, settings, throttle, dt)
	local torque = throttle * Engine.torque(settings, math.max(turning, free), engine.boost)

	-- 3. The clutch: let go of it at high revs and the car gets a kick
	engine.kicking = open or (engine.kicking and engine.rpm > wanted + KICK_ENDS)
	if engine.kicking and not open then
		-- The clutch slips: the flywheel gives what it has too much to the wheels
		local carried = settings.clutchBite * settings.peakTorque * gain(settings, engine.boost)
		engine.rpm = math.max(engine.rpm - (carried - torque) / settings.flywheel * RPM * dt, wanted) -- not below it after a long frame
		torque = carried
	else
		engine.rpm += (wanted - engine.rpm) * (1 - math.exp(-dt / math.max(settings.revTime, 0.001)))
	end
	engine.turning, engine.open, engine.limiting = turning, open, turning > settings.redline * LIMITER
	-- 4. Nothing reaches the wheels with the clutch open or in the middle of a shift
	if open or engine.shifting > 0 then
		engine.torque, engine.toWheels = 0, 0
		return 0
	end

	-- 5. Pull, minus engine braking
	local direction = if engine.gear == -1 then -settings.reverseForce else 1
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
	return settings.redline / RPM / Engine.ratio(settings, engine.gear)
end

return Engine
