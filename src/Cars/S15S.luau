-- THE NUMBERS OF THE SILVIA S15 FOR STREET RACES: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Our S15 with more boost. Gearbox: the real Spec-R.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1230, frontWeight = 0.55, length = 4.49, width = 1.72,
	tyreRadius = 0.2970,
	power = 111376, -- 318 PS with the boost
	peakTorque = 181, -- 381 Nm with the boost
	fullTorqueRpm = 4000, idle = 900, redline = 7500,
	aspiration = "Turbo", boostBar = 1.1, spoolRpm = 3300,
	gears = { 3.626, 2.2, 1.541, 1.213, 1, 0.767 }, finalDrive = 3.692, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car in Initial D, as the S15
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.95, -- so that it tops out near 250 km/h
	-- FEEL: the usual "Tarmac drift" with the numbers of our S15, which it has more power than: turns in fast and holds a long slide. Two numbers
	-- keep its turbo from spinning it: full gas takes less side grip from the rear (powerLoss 0.88 for 1, the S15 0.92), and far sideways it
	-- grips a little more (deep 1.7 for 1.5, the S15 1.6). It still slides further on the gas than the S15.
	-- Worked out 29 Dec 2026, compared with the owner's own tuned cars with tests/bench. Not driven by the owner yet
	own = {
		tyreNumbers = {
			rear = { deep = 1.7, powerLoss = 0.88 },
		},
	},
})
