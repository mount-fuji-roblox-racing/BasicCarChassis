-- THE SMALL SUMS BEHIND THE CONTROLS: stick dead zones, when the brake becomes reverse, and which device wins.
-- What a driver asks for, whatever they hold: keys, mouse, controller, wheel or phone. Only sums, so that it can be tested.
local Devices = {}

-- What one device asks for. Pedals 0 to 1. Steering -1 to 1: `steer` from something that can be turned halfway, `keys` from
-- something that is only on or off
export type Asked = { throttle: number, brake: number, steer: number, keys: number, handbrake: boolean, clutch: boolean }

local CREEPING = 1 -- m/s. Below this, holding the brake turns into reverse
local PRESSED = 0.05 -- a pedal that does not come back all the way is not pressed
local POINTING = 0.3 -- of the stick's way out

-- The one that steers the most
function Devices.stronger(a: number, b: number): number
	return if math.abs(b) > math.abs(a) then b else a
end

-- All devices work at the same time: the strongest counts
function Devices.combine(all: { Asked }): Asked
	local sum: Asked = { throttle = 0, brake = 0, steer = 0, keys = 0, handbrake = false, clutch = false }
	for _, one in all do
		sum.throttle, sum.brake = math.max(sum.throttle, one.throttle), math.max(sum.brake, one.brake)
		sum.steer, sum.keys = Devices.stronger(sum.steer, one.steer), Devices.stronger(sum.keys, one.keys)
		sum.handbrake, sum.clutch = sum.handbrake or one.handbrake, sum.clutch or one.clutch
	end
	return sum
end

-- Nothing near the middle, then all the way to 1 without a jump
function Devices.deadzone(x: number, zone: number): number
	return math.sign(x) * math.clamp((math.abs(x) - zone) / (1 - zone), 0, 1)
end

-- How far a stick is out, as the driver likes it. zone: still near the middle. full: of its way, where it counts as all the way.
-- soft: 0 is even, 1 is gentle near the middle and quick at the end. All 0 to 1
function Devices.stick(x: number, zone: number, full: number, soft: number): number
	local out = math.clamp(Devices.deadzone(x, zone) / full, -1, 1)
	return out * (1 - soft) + out ^ 3 * soft
end

-- The brake pedal reverses once the car stands still. forwards: m/s. reversing: it did last frame
function Devices.pedals(go: number, stop: number, forwards: number, reversing: boolean, manual: boolean): (number, number, boolean)
	if manual or go > PRESSED then -- in sequential, reverse is a gear like the others
		reversing = false
	elseif stop > PRESSED and forwards < CREEPING then
		reversing = true
	end
	if reversing then
		return stop, 0, true
	end
	return go, stop, false
end

-- Where the right stick points: rad to the left, 0 is ahead
function Devices.look(x: number, y: number): number
	return if x * x + y * y < POINTING ^ 2 then 0 else math.atan2(-x, y)
end

return Devices
