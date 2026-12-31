-- THE NUMBERS OF THE NSX TYPE R NA2, TUNED: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- 348 PS and 343 Nm as its mod says; the real one has 280 PS.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1270, frontWeight = 0.42, length = 4.43, width = 1.81,
	tyreRadius = 0.3265,
	power = 255954, -- 348 PS
	peakTorque = 343, -- 343 Nm
	fullTorqueRpm = 5300, idle = 850, redline = 8000,
	gears = { 3.066, 1.955, 1.428, 1.125, 0.914, 0.717 }, finalDrive = 4.235, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car in Initial D
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.74, -- so that it tops out near 275 km/h
	-- FEEL: 33 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). light, engine in the middle, like the Exige (35 %)
	own = {
		tyreNumbers = {
			front = { grip = 0.827, side = 0.967, sideFast = 0.98, peak = 7.33, deep = 0.917, brakeLoss = 0.403 },
			rear = { side = 0.92, peak = 5.34, deep = 1.632, powerLoss = 0.93 },
			shared = { lockedSide = 0.468 },
		},
	},
})
