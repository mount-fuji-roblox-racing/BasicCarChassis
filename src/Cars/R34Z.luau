-- THE NUMBERS OF THE SKYLINE GT-R R34 Z-TUNE: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- The real one sends up to half forwards when the rear slips. Here it is a fixed 25 : 75.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1600, frontWeight = 0.55, length = 4.6, width = 1.83,
	tyreRadius = 0.3195,
	power = 153229, -- 500 PS with the boost
	peakTorque = 225, -- 540 Nm with the boost
	fullTorqueRpm = 4500, idle = 950, redline = 8500,
	aspiration = "Turbo", boostBar = 1.4, spoolRpm = 3800,
	gears = { 3.827, 2.36, 1.685, 1.312, 1, 0.793 }, finalDrive = 3.545, shiftTime = 0.1,
	gutter = "SOME", -- the God Foot's kind of car in Initial D
	frontDrive = 0.25, -- share of the power that goes to the front wheels
	dragArea = 0.88, -- so that it tops out near 300 km/h
	-- FEEL: 50 % of the way from "Tarmac drift" to the setup of the AMG (Cars/GTR), and full gas takes less side grip from the rear (powerLoss, usually 1). Worked out
	-- with a robot, 26 Dec 2026, not tuned by driving yet
	own = {
		tyreNumbers = {
			front = { grip = 0.81, side = 0.95, sideFast = 0.97, peak = 7.5, deep = 0.9, brakeLoss = 0.415 },
			rear = { side = 0.94, peak = 5, deep = 1.7, powerLoss = 0.85 },
			shared = { lockedSide = 0.425 },
		},
	},
})
