-- The plainest tyre there is: the same grip at any slip, unless the wheel is locked. For testing the car, not for driving well.
local Types = require("../Types")

local FRICTION = 0.9 -- of the load, forwards and sideways
local LOCKED = -0.5 -- slip ratio. A wheel this much slower than the road slides
local LEAST_SIDE = 0.15 -- FEEL: of the side grip that a locked wheel keeps, so the handbrake swings the car and not spins it

local SimpleTyre = {}
SimpleTyre.__index = SimpleTyre

function SimpleTyre.limits(_: any, load: number, _restLoad: number, slipAngle: number, slipRatio: number): (number, number)
	-- Rubber that slides pushes straight against the slide, so a locked wheel hardly steers or holds the car
	local side = if slipRatio < LOCKED then math.max(math.sin(slipAngle), LEAST_SIDE) else 1
	return load * FRICTION, load * FRICTION * side
end

return function(_isFront: boolean): Types.Tyre
	return setmetatable({}, SimpleTyre) :: any
end
