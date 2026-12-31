-- THE NUMBERS OF THE PORSCHE 911 GT3 RS (992): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Gears from Porsche's data sheet of the 992 GT3; the RS's final drive is shorter, and set so that 296 km/h come near the redline.
-- The downforce of the real one is not in it.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1450, frontWeight = 0.4, length = 4.57, width = 1.9,
	tyreRadius = 0.3500,
	power = 386137, -- 525 PS
	peakTorque = 465, -- 465 Nm
	fullTorqueRpm = 6300, idle = 900, redline = 9000,
	gears = { 3.75, 2.38, 1.72, 1.34, 1.11, 0.96, 0.84 }, finalDrive = 4.54, shiftTime = 0.05,
	gutter = "LITTLE", -- a machine of the MFG kind
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.96, -- so that it tops out near 296 km/h
	-- FEEL: 92 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). a supercar with its engine behind the rear axle
	own = {
		tyreNumbers = {
			front = { grip = 0.768, side = 0.908, sideFast = 0.945, peak = 7.92, deep = 0.858, brakeLoss = 0.444 },
			rear = { side = 0.99, peak = 4.16, deep = 1.868, powerLoss = 0.94 },
			shared = { lockedSide = 0.32 },
		},
	},
})
