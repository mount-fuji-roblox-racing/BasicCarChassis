-- THE NUMBERS OF THE ARASHI, OUR OWN FULL AERO BUILD ON THE GT86: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- A build of our own (31 December 2026): a turbo and big aero. Only in the debug menu.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1225, frontWeight = 0.54, length = 4.28, width = 1.8,
	tyreRadius = 0.3128,
	power = 138447, -- 320 PS with the boost
	peakTorque = 203, -- 345 Nm with the boost
	fullTorqueRpm = 3900, idle = 850, redline = 7400,
	aspiration = "Turbo", boostBar = 0.7, spoolRpm = 3000,
	gears = { 3.626, 2.188, 1.541, 1.213, 1, 0.767 }, finalDrive = 4.1, shiftTime = 0.1,
	gutter = "MASTER", -- an 86, as the GT86
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.97, -- so that it tops out near 250 km/h
	-- FEEL: 22 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). A little further than the GT86S (18 %), as it is stronger
	own = {
		tyreNumbers = {
			front = { grip = 0.838, side = 0.978, sideFast = 0.987, peak = 7.22, deep = 0.928, brakeLoss = 0.395 },
			rear = { side = 0.906, peak = 5.56, deep = 1.588, powerLoss = 0.87 },
			shared = { lockedSide = 0.495 },
		},
	},
})
