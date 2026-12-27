-- THE NUMBERS OF THE SILVIA S15 (SPEC-R): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1240, frontWeight = 0.55, length = 4.445, width = 1.695,
	tyreRadius = 0.2835,
	power = 105071, -- 250 PS with the boost
	peakTorque = 157, -- 275 Nm with the boost
	fullTorqueRpm = 4000, idle = 850, redline = 7200,
	aspiration = "Turbo", boostBar = 0.75, spoolRpm = 3200,
	gears = { 3.626, 2.2, 1.541, 1.213, 1, 0.767 }, finalDrive = 3.692, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car in Initial D
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.81, -- so that it tops out near 245 km/h
	-- FEEL: 12 % of the way from "Tarmac drift" to the setup of the AMG (Cars/GTR), and full gas takes less side grip from the rear (powerLoss, usually 1). Worked out
	-- with a robot, 26 Dec 2026, not tuned by driving yet
	own = {
		tyreNumbers = {
			front = { grip = 0.848, side = 0.988, sideFast = 0.993, peak = 7.12, deep = 0.938, brakeLoss = 0.388 },
			rear = { side = 0.894, peak = 5.76, deep = 1.548, powerLoss = 0.85 },
			shared = { lockedSide = 0.52 },
		},
	},
})
