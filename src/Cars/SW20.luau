-- THE NUMBERS OF THE MR2 SW20, TRD BODY: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- 300 PS are ours, between the real TRD 2000GT (245 PS) and the mod (357).
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1230, frontWeight = 0.43, length = 4.17, width = 1.76,
	tyreRadius = 0.3135,
	power = 110325, -- 300 PS with the boost
	peakTorque = 185, -- 370 Nm with the boost
	fullTorqueRpm = 4000, idle = 850, redline = 7300,
	aspiration = "Turbo", boostBar = 1, spoolRpm = 3200,
	gears = { 3.23, 1.913, 1.258, 0.918, 0.731 }, finalDrive = 4.285, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car in Initial D
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.76, -- so that it tops out near 262 km/h
	-- FEEL: 26 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). light, engine in the middle, a turbo: between FD3S and Exige
	own = {
		tyreNumbers = {
			front = { grip = 0.834, side = 0.974, sideFast = 0.984, peak = 7.26, deep = 0.924, brakeLoss = 0.398 },
			rear = { side = 0.911, peak = 5.48, deep = 1.604, powerLoss = 0.88 },
			shared = { lockedSide = 0.485 },
		},
	},
})
