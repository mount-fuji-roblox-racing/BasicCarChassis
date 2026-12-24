-- FOUR SMALL RULES: how fast a key turns the wheel, how far the front wheels turn, when the handbrake is on, and how much
-- the air slows the car.
local Types = require("../Types")

local Controls = {}

local AIR_DENSITY = 1.225 -- kg/m3
local PARKING = 1.33 -- m/s (5 km/h), as in today's cars. Slower than this, the handbrake stays on by itself

-- A key is on or off, but hands take a moment. Moves the steering from where it is towards what the keys ask, both -1 to 1.
-- Crossing over is letting go first, and then pressing with the time that is left. dt: s
function Controls.smooth(settings: Types.Settings, current: number, target: number, dt: number): number
	-- Going back: the keys ask for less than there is, or for the other side
	if current * target < 0 or math.abs(target) < math.abs(current) then
		local stop = if current * target < 0 then 0 else target
		local needed = math.abs(current - stop) / settings.steerReleaseRate -- s
		if dt <= needed then
			return current - math.sign(current) * settings.steerReleaseRate * dt
		end
		current, dt = stop, dt - needed
	end
	local step = settings.steerPressRate * dt
	return current + math.clamp(target - current, -step, step)
end

-- How far the front wheels steer into a slide by themselves, rad. sliding: rad from where the car points to where it goes,
-- right is positive. It is an assist: driftHelp 0 turns it off
function Controls.driftHelp(settings: Types.Settings, sliding: number, speed: number): number
	local past = math.max(math.abs(sliding) - settings.driftHelpFrom, 0) * math.min(speed / math.max(settings.driftHelpSpeed, 0.1), 1)
	return math.sign(sliding) * math.min(past * settings.driftHelp, settings.driftHelpMost)
end

-- Angle of both front wheels, rad, right is positive. steer: -1 to 1. speed: m/s. swing: rad/s the car turns left.
-- help: rad, from driftHelp
function Controls.steer(settings: Types.Settings, steer: number, speed: number, swing: number, help: number?): number
	-- Less lock when fast, so that a full key press does not throw the car. Two rules, and the smaller one counts:
	-- a share of the lock is lost with speed, and never more than what the front tyres can use
	local left = settings.steerLock * (1 - math.min(settings.lockLostPerSpeed * speed, settings.lockLostMax))
	local usable = settings.steerSlip + settings.steerBend / math.max(speed * speed, 1)
	local asked = steer * math.min(left, usable)
	-- Caster: real front wheels swing into a slide by themselves. It saves the car when the keys are let go
	return math.clamp(asked + settings.selfSteer * swing + (help or 0), -settings.steerLock, settings.steerLock)
end

-- Is the handbrake on? Each press switches it. Letting go takes it off too, unless the car is about to park.
-- on: it was on. was, held: the key, last frame and now. stays: only the next press takes it off
function Controls.handbrake(on: boolean, was: boolean, held: boolean, speed: number, stays: boolean?): boolean
	if held and not was then
		return not on
	elseif was and not held and not stays and math.abs(speed) > PARKING then
		return false
	end
	return on
end

-- Air drag, N. 1/2 x density x drag area x speed^2. Formulas, 11
function Controls.drag(settings: Types.Settings, speed: number): number
	return 0.5 * AIR_DENSITY * settings.dragArea * speed * speed
end

return Controls
