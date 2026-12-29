-- THE NUMBERS OF THE ROADSTER NA8C: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Tuned like the shop cars of Best Motoring (owner, 29 December 2026).
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 990, frontWeight = 0.52, length = 3.95, width = 1.675,
	tyreRadius = 0.2800,
	power = 125035, -- 170 PS
	peakTorque = 175, -- 175 Nm
	fullTorqueRpm = 5000, idle = 850, redline = 7800,
	gears = { 3.136, 1.888, 1.33, 1, 0.814 }, finalDrive = 4.3, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car in Initial D
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.92, -- so that it tops out near 205 km/h
	-- FEEL: 0 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). By its pull (1.05): tier 1. Compared with tests/bench, 29 Dec 2026. Not driven by the owner yet
	own = {
		tyreNumbers = {
			rear = { deep = 1.6, powerLoss = 0.92 },
		},
	},
})
