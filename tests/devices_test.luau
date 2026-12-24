local Devices = require("../src/Devices")
local fixtures = require("./fixtures")
local near = fixtures.near

local function asked(change: { [string]: any }): any
	local all: any = { throttle = 0, brake = 0, steer = 0, keys = 0, handbrake = false, clutch = false }
	for key, value in change do
		all[key] = value
	end
	return all
end

return {
	["the strongest of all devices counts"] = function()
		local got = Devices.combine({ asked({ throttle = 0.3, steer = -1 }), asked({ throttle = 0.8, steer = 0.4, clutch = true }) })
		near(got.throttle, 0.8, 0, "throttle")
		near(got.steer, -1, 0, "steer")
		assert(got.clutch and not got.handbrake, "clutch only")
	end,
	["keys and sticks are kept apart, because only keys are smoothed"] = function()
		local got = Devices.combine({ asked({ keys = -1 }), asked({ steer = 0.4 }), asked({ keys = 0 }) })
		near(got.keys, -1, 0, "keys")
		near(got.steer, 0.4, 0, "stick")
	end,
	["no device asks for nothing"] = function()
		local got = Devices.combine({})
		near(got.throttle + got.brake + math.abs(got.steer), 0, 0)
	end,
	["a stick near its middle is still, and full at its end"] = function()
		near(Devices.deadzone(0.04, 0.05), 0, 0, "inside")
		near(Devices.deadzone(-0.05, 0.05), 0, 1e-9, "at the edge: no jump")
		near(Devices.deadzone(1, 0.05), 1, 1e-9, "right")
		near(Devices.deadzone(-1, 0.05), -1, 1e-9, "left")
		near(Devices.deadzone(0.525, 0.05), 0.5, 1e-9, "half of what is left")
		near(Devices.deadzone(1.4, 0.05), 1, 0, "never more than full")
	end,
	["a stick as the driver likes it: as it is, full early, soft in the middle"] = function()
		for _, x in { -1, -0.3, 0, 0.04, 0.5, 1 } do
			near(Devices.stick(x, 0.05, 1, 0), Devices.deadzone(x, 0.05), 0, "as it is")
			near(Devices.stick(x, 0, 1, 0), x, 0, "a trigger, as it is")
		end
		near(Devices.stick(0.5, 0, 0.5, 0), 1, 1e-9, "full early")
		near(Devices.stick(-0.5, 0, 1, 1), -0.125, 1e-9, "soft")
		near(Devices.stick(-1, 0.1, 1, 1), -1, 1e-9, "and still full at the end")
	end,
	["what the pedals mean"] = function()
		-- throttle pedal, brake pedal, m/s forwards, already reversing, sequential -> throttle, brake, reverse
		local cases = {
			{ 1, 0, 0, false, false, 1, 0, false },
			{ 0, 1, 20, false, false, 0, 1, false },
			{ 0, 1, 0.5, false, false, 1, 0, true },
			{ 0, 1, -5, true, false, 1, 0, true },
			{ 0, 0, -5, true, false, 0, 0, true },
			{ 1, 0, -5, true, false, 1, 0, false },
			{ 1, 1, 0, false, false, 1, 1, false },
			{ 0, 0.4, 20, false, false, 0, 0.4, false }, -- half a trigger
			{ 0, 0.4, 0, false, false, 0.4, 0, true },
			{ 0.02, 1, 0, false, false, 1, 0, true }, -- a trigger that does not come back all the way
			{ 0, 1, 0, false, true, 0, 1, false }, -- sequential: reverse is a gear
		}
		for i, case in cases :: { { any } } do
			local throttle, brake, reverse = Devices.pedals(case[1], case[2], case[3], case[4], case[5])
			near(throttle, case[6], 0, `throttle {i}`)
			near(brake, case[7], 0, `brake {i}`)
			assert(reverse == case[8], `reverse {i}`)
		end
	end,
	["a stick that points somewhere looks there"] = function()
		near(Devices.look(0, 0), 0, 0, "let go")
		near(Devices.look(0.1, 0.1), 0, 0, "almost let go")
		near(math.deg(Devices.look(1, 0)), -90, 1e-6, "right")
		near(math.deg(Devices.look(-1, 0)), 90, 1e-6, "left")
		near(math.abs(math.deg(Devices.look(0, -1))), 180, 1e-6, "back")
	end,
}
