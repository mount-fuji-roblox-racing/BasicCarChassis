-- THE NUMBERS OF THE R8 V10 PLUS (4S): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- The two final drives of the real gearbox are worked into the ratios.
-- The real one sends as much forwards as it needs. Here it is a fixed 20 : 80.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1555, frontWeight = 0.43, length = 4.426, width = 1.94,
	tyreRadius = 0.3435,
	power = 448654, -- 610 PS
	peakTorque = 560, -- 560 Nm
	fullTorqueRpm = 6500, idle = 950, redline = 8700,
	gears = { 3.133, 2.083, 1.513, 1.14, 0.898, 0.711, 0.526 }, finalDrive = 4.458, shiftTime = 0.05,
	gutter = "LITTLE", -- a machine of the MFG kind
	frontDrive = 0.2, -- share of the power that goes to the front wheels
	dragArea = 0.65, -- so that it tops out near 330 km/h
	-- FEEL: 75 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). Four driven wheels, as the R35 and the NSX (75 %), and a touch less side grip lost on full gas
	own = {
		tyreNumbers = {
			front = { grip = 0.785, side = 0.925, sideFast = 0.955, peak = 7.75, deep = 0.875, brakeLoss = 0.432 },
			rear = { side = 0.97, peak = 4.5, deep = 1.8, powerLoss = 0.95 },
			shared = { lockedSide = 0.362 },
		},
	},
})
