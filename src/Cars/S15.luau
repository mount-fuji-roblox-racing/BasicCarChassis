-- THE NUMBERS OF THE SILVIA S15 (SPEC-R): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1240, frontWeight = 0.55, length = 4.445, width = 1.695,
	tyreRadius = 0.2835,
	power = 105071, -- 250 PS with the boost
	peakTorque = 157, -- 275 Nm with the boost
	fullTorqueRpm = 4000, idle = 850, redline = 7200,
	aspiration = "Turbo", boostBar = 0.75, spoolRpm = 3200,
	gears = { 3.626, 2.2, 1.541, 1.213, 1, 0.767 }, finalDrive = 3.692, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car in Initial D
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.81, -- so that it tops out near 245 km/h
	-- FEEL: the usual "Tarmac drift", like the 86s: turns in fast and holds a long slide. Two numbers keep its turbo from spinning it: full gas
	-- takes a little less side grip from the rear (powerLoss 0.92 for 1), and far sideways it grips a little more (deep 1.6 for 1.5).
	-- Worked out 26 Dec 2026, compared with
	-- the owner's own tuned cars with tests/bench. Not driven by the owner yet
	own = {
		tyreNumbers = { rear = { deep = 1.6, powerLoss = 0.92 } },
	},
})
