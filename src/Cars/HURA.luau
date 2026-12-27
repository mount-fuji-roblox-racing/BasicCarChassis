-- THE NUMBERS OF THE HURACAN LP 610-4: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- The two final drives of the real gearbox are worked into the ratios.
-- The real one starts at 30 : 70 and changes it. Here it is fixed.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1540, frontWeight = 0.42, length = 4.459, width = 1.924,
	tyreRadius = 0.3440,
	power = 448654, -- 610 PS
	peakTorque = 560, -- 560 Nm
	fullTorqueRpm = 6500, idle = 950, redline = 8500,
	gears = { 3.133, 2.083, 1.575, 1.244, 0.979, 0.788, 0.677 }, finalDrive = 4.89, shiftTime = 0.05,
	gutter = "LITTLE", -- a machine of the MFG kind
	frontDrive = 0.3, -- share of the power that goes to the front wheels
	dragArea = 0.85, -- so that it tops out near 325 km/h
	-- FEEL: 80 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). Four driven wheels, a little sharper than the R8 (75 %)
	own = {
		tyreNumbers = {
			front = { grip = 0.78, side = 0.92, sideFast = 0.952, peak = 7.8, deep = 0.87, brakeLoss = 0.436 },
			rear = { side = 0.976, peak = 4.4, deep = 1.82 },
			shared = { lockedSide = 0.35 },
		},
	},
})
