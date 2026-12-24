-- YOUR OWN CAR'S INTERIOR: turns its steering wheel, needles and gear knob, see Interior.
local Types = require("../Types")
local Interior = require("../Interior")

local FASTEST = 260 / 3.6 -- m/s at the end of the speedometer
local PAST = 1.1 -- the rev counter goes on this far past the redline

local function inside(root: BasePart)
	local interior = Interior.new(root.Parent :: Instance, root)
	local last = os.clock()
	return {
		update = function(state: Types.State)
			local now = os.clock()
			local dt = math.min(now - last, 0.1)
			last = now
			local steer = (state.wheels.FL.steer + state.wheels.FR.steer) / 2
			interior.update(steer, state.rpm / (state.redline * PAST), math.abs(state.speed) / FASTEST, state.gear, dt)
		end,
		stop = interior.stop,
	}
end

return inside :: Types.Plugin
