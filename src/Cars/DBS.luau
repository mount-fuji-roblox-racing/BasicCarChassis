-- THE NUMBERS OF THE ASTON MARTIN DBS V12, 2008: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1695, frontWeight = 0.51, length = 4.72, width = 1.905,
	tyreRadius = 0.3476,
	power = 380253, -- 517 PS
	peakTorque = 570, -- 570 Nm
	fullTorqueRpm = 5000, idle = 750, redline = 6900,
	gears = { 3.154, 1.947, 1.435, 1.148, 0.935, 0.757 }, finalDrive = 3.71, shiftTime = 0.1,
	gutter = "LITTLE", -- a machine of the MFG kind
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.8, -- so that it tops out near 305 km/h
	-- FEEL: 88 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). as the Vantage (95 %), but heavier and without a turbo
	own = {
		tyreNumbers = {
			front = { grip = 0.772, side = 0.912, sideFast = 0.947, peak = 7.88, deep = 0.862, brakeLoss = 0.442 },
			rear = { side = 0.986, peak = 4.24, deep = 1.852, powerLoss = 0.95 },
			shared = { lockedSide = 0.33 },
		},
	},
})
