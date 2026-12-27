-- THE LIGHT SWITCH.
-- Switches the headlights and tail lights. What glows at the back when braking and in reverse: Lamps.
local Types = require("../Types")
local Input = require("../Input")
local Lamps = require("../Lamps")

local OFTEN = 0.1 -- s between two messages to the server, at least

local function lights(root: BasePart)
	local car = root.Parent :: any
	local on, braking, reversing = car:GetAttribute("LightsOn") == true, false, false
	local toldOn, toldBraking, toldReversing, toldAt = on, false, false, 0
	local ignore = Input.on("lights", function()
		on = not on
		Lamps.show(car, on, braking, reversing)
	end)

	return {
		update = function(state: Types.State)
			local now, back = state.inputs.brake > 0, state.gear == -1
			if now ~= braking or back ~= reversing then
				braking, reversing = now, back
				Lamps.show(car, on, braking, reversing)
			end
			if (on ~= toldOn or braking ~= toldBraking or reversing ~= toldReversing) and os.clock() - toldAt > OFTEN then
				toldOn, toldBraking, toldReversing, toldAt = on, braking, reversing, os.clock()
				root:FindFirstChild("Lights"):FireServer(on, braking, reversing)
			end
		end,
		stop = ignore,
	}
end

return lights :: Types.Plugin
