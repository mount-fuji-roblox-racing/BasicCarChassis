-- THE NUMBERS OF THE GT86, STREET SPEC: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Tuned like the shop cars of Best Motoring (owner, 29 December 2026).
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1240, frontWeight = 0.53, length = 4.31, width = 1.8,
	tyreRadius = 0.3120,
	power = 146126, -- 300 PS with the boost
	peakTorque = 209, -- 315 Nm with the boost
	fullTorqueRpm = 4000, idle = 750, redline = 7400,
	aspiration = "Super", boostBar = 0.6, spoolRpm = 2500,
	gears = { 3.626, 2.188, 1.541, 1.213, 1, 0.767 }, finalDrive = 4.1, shiftTime = 0.1,
	gutter = "MASTER", -- an 86, as the GT86
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.9, -- so that it tops out near 250 km/h
	-- FEEL: 18 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). By its pull (1.5): tier 4. Compared with tests/bench, 29 Dec 2026. Not driven by the owner yet
	own = {
		tyreNumbers = {
			front = { grip = 0.842, side = 0.982, sideFast = 0.989, peak = 7.18, deep = 0.932, brakeLoss = 0.393 },
			rear = { side = 0.902, peak = 5.64, deep = 1.75, powerLoss = 0.85 },
			shared = { lockedSide = 0.505 },
		},
	},
})
