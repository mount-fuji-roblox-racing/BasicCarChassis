-- THE NUMBERS OF THE GT-R R35 NISMO: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- The real one sends up to half forwards when the rear slips. Here it is a fixed 25 : 75.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1720, frontWeight = 0.54, length = 4.69, width = 1.895,
	tyreRadius = 0.3560,
	power = 210143, -- 600 PS with the boost
	peakTorque = 310, -- 652 Nm with the boost
	fullTorqueRpm = 3600, idle = 750, redline = 7000,
	aspiration = "Turbo", boostBar = 1.1, spoolRpm = 3500,
	gears = { 4.056, 2.301, 1.595, 1.248, 1.001, 0.796 }, finalDrive = 3.7, shiftTime = 0.05,
	gutter = "LITTLE", -- a machine of the MFG kind
	frontDrive = 0.25, -- share of the power that goes to the front wheels
	dragArea = 0.91, -- so that it tops out near the real 315 km/h
	-- FEEL: 75 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). With all of it the owner found it slightly too heavy
	own = {
		tyreNumbers = {
			front = { grip = 0.785, side = 0.925, sideFast = 0.955, peak = 7.75, deep = 0.875, brakeLoss = 0.433 },
			rear = { side = 0.97, peak = 4.5, deep = 1.8 },
			shared = { lockedSide = 0.363 },
		},
	},
})
