-- THE NUMBERS OF THE SILVIA S15 FOR STREET RACES: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Tuned like the shop cars of Best Motoring (owner, 29 December 2026).
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1230, frontWeight = 0.55, length = 4.49, width = 1.72,
	tyreRadius = 0.2970,
	power = 127913, -- 400 PS with the boost
	peakTorque = 191, -- 440 Nm with the boost
	fullTorqueRpm = 4300, idle = 900, redline = 7500,
	aspiration = "Turbo", boostBar = 1.3, spoolRpm = 3700,
	gears = { 3.626, 2.2, 1.541, 1.213, 1, 0.767 }, finalDrive = 3.692, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car in Initial D, as the S15
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 1.08, -- so that it tops out near 260 km/h
	-- FEEL: 51 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). By its pull (1.86): tier 5. Compared with tests/bench, 29 Dec 2026. Not driven by the owner yet
	own = {
		tyreNumbers = {
			front = { grip = 0.809, side = 0.949, sideFast = 0.969, peak = 7.51, deep = 0.899, brakeLoss = 0.416 },
			rear = { side = 0.941, peak = 4.98, deep = 1.85, powerLoss = 0.85 },
			shared = { lockedSide = 0.422 },
		},
	},
})
