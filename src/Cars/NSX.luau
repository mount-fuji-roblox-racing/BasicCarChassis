-- THE NUMBERS OF THE NSX (NC1): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Petrol engine and three electric motors together. Two of them drive the front wheels: a fixed 20 : 80 here.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1776, frontWeight = 0.42, length = 4.49, width = 1.94,
	tyreRadius = 0.3439,
	power = 208451, -- 581 PS with the boost
	peakTorque = 315, -- 646 Nm with the boost
	fullTorqueRpm = 2500, idle = 800, redline = 7500,
	aspiration = "Turbo", boostBar = 1.05, spoolRpm = 2300,
	gears = { 3.838, 2.433, 1.778, 1.428, 1.211, 1.038, 0.881, 0.747, 0.634 }, finalDrive = 3.584, shiftTime = 0.05,
	gutter = "LITTLE", -- a machine of the MFG kind
	frontDrive = 0.2, -- share of the power that goes to the front wheels
	dragArea = 0.95, -- so that it tops out near 308 km/h
	-- FEEL: 70 % of the way from "Tarmac drift" to the setup of the AMG (Cars/GTR). Worked out
	-- with a robot, 26 Dec 2026, not tuned by driving yet
	own = {
		tyreNumbers = {
			front = { grip = 0.79, side = 0.93, sideFast = 0.958, peak = 7.7, deep = 0.88, brakeLoss = 0.429 },
			rear = { side = 0.964, peak = 4.6, deep = 1.78 },
			shared = { lockedSide = 0.375 },
		},
	},
})
