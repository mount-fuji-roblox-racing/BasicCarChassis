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
	-- FEEL: 40 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR), and full gas takes less side grip from the rear
	-- (powerLoss, usually 1). Without this it spun or slid too far on the gas. Worked out with a robot, 25 Dec 2026
	own = {
		tyreNumbers = {
			front = { grip = 0.82, side = 0.96, sideFast = 0.976, peak = 7.4, deep = 0.91, brakeLoss = 0.408 },
			rear = { side = 0.928, peak = 5.2, deep = 1.66, powerLoss = 0.85 },
			shared = { lockedSide = 0.45 },
		},
	},
})
