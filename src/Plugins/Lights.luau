-- THE LIGHT SWITCH.
-- Switches the headlights and tail lights. The rear lights are brighter while braking.
local Types = require("../Types")
local Input = require("../Input")
local Lamps = require("../Lamps")

local OFTEN = 0.1 -- s between two messages to the server, at least

local function lights(root: BasePart)
	local car = root.Parent :: any
	local on, braking = car:GetAttribute("LightsOn") == true, false
	local toldOn, toldBraking, toldAt = on, false, 0
	local ignore = Input.on("lights", function()
		on = not on
		Lamps.show(car, on, braking)
	end)

	return {
		update = function(state: Types.State)
			local now = state.inputs.brake > 0
			if now ~= braking then
				braking = now
				Lamps.show(car, on, braking)
			end
			if (on ~= toldOn or braking ~= toldBraking) and os.clock() - toldAt > OFTEN then
				toldOn, toldBraking, toldAt = on, braking, os.clock()
				root:FindFirstChild("Lights"):FireServer(on, braking)
			end
		end,
		stop = ignore,
	}
end

return lights :: Types.Plugin
