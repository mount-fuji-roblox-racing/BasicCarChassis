-- THE NUMBERS OF THE MR-S ZZW30 WITH THE CELICA'S ENGINE: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Tuned like the shop cars of Best Motoring (owner, 29 December 2026).
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 960, frontWeight = 0.43, length = 3.895, width = 1.695,
	tyreRadius = 0.3080,
	power = 176520, -- 240 PS
	peakTorque = 215, -- 215 Nm
	fullTorqueRpm = 6200, idle = 850, redline = 8600,
	gears = { 3.166, 2.05, 1.481, 1.166, 0.916, 0.725 }, finalDrive = 4.55, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car in Initial D
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.74, -- so that it tops out near 235 km/h
	-- FEEL: 18 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). By its pull (1.49): tier 4. Compared with tests/bench, 29 Dec 2026. Not driven by the owner yet
	own = {
		tyreNumbers = {
			front = { grip = 0.842, side = 0.982, sideFast = 0.989, peak = 7.18, deep = 0.932, brakeLoss = 0.393 },
			rear = { side = 0.902, peak = 5.64, deep = 1.572, powerLoss = 0.94 },
			shared = { lockedSide = 0.505 },
		},
	},
})
