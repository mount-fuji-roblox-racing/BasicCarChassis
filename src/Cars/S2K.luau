-- THE NUMBERS OF THE S2000 (AP2, THE JAPANESE 2.2 LITRE): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- The final drive is 4.1 times the small gear behind the gearbox, 1.208.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1250, frontWeight = 0.5, length = 4.135, width = 1.75,
	tyreRadius = 0.3131,
	power = 177991, -- 242 PS
	peakTorque = 221, -- 221 Nm
	fullTorqueRpm = 6500, idle = 900, redline = 8200,
	gears = { 3.133, 2.045, 1.481, 1.161, 0.942, 0.763 }, finalDrive = 4.953, shiftTime = 0.1,
	gutter = "SOME", -- the God Hand's car in Initial D: a mountain racer
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.83, -- so that it tops out near 240 km/h
	-- FEEL: 10 % of the way from "Tarmac drift" to the setup of the AMG (Cars/GTR), and full gas takes less side grip from the rear (powerLoss, usually 1). Worked out
	-- with a robot, 26 Dec 2026, not tuned by driving yet
	own = {
		tyreNumbers = {
			front = { grip = 0.85, side = 0.99, sideFast = 0.994, peak = 7.1, deep = 0.94, brakeLoss = 0.387 },
			rear = { side = 0.892, peak = 5.8, deep = 1.54, powerLoss = 0.85 },
			shared = { lockedSide = 0.525 },
		},
	},
})
