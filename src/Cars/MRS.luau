-- THE NUMBERS OF THE MR-S ZZW30 WITH THE CELICA'S ENGINE: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- The 2ZZ-GE and its six speed gearbox out of the Celica ZZT231, in the middle of the car.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 960, frontWeight = 0.43, length = 3.895, width = 1.695,
	tyreRadius = 0.3080, -- the rear ones, which are driven. In front 0.294
	power = 143422, -- 195 PS
	peakTorque = 190, -- 190 Nm
	fullTorqueRpm = 6000, idle = 850, redline = 8200,
	gears = { 3.166, 2.05, 1.481, 1.166, 0.916, 0.725 }, finalDrive = 4.55, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car in Initial D
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.73, -- so that it tops out near 225 km/h
	-- FEEL: the usual "Tarmac drift", like the 86s and the S2K: light, turns in fast and holds a long slide. Full gas takes a little less side
	-- grip from the rear than usual (powerLoss 0.94 for 1), as it has more pull than the 86s.
	-- Worked out 29 Dec 2026, compared with the owner's own tuned cars with tests/bench. Not driven by the owner yet
	own = {
		tyreNumbers = {
			rear = { powerLoss = 0.94 },
		},
	},
})
