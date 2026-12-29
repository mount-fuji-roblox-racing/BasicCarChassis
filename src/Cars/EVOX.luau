-- THE NUMBERS OF THE LANCER EVOLUTION X, TUNED: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Tuned like the shop cars of Best Motoring (owner, 29 December 2026).
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1535, frontWeight = 0.57, length = 4.55, width = 1.81,
	tyreRadius = 0.3340,
	power = 153495, -- 480 PS with the boost
	peakTorque = 243, -- 560 Nm with the boost
	fullTorqueRpm = 4200, idle = 900, redline = 7600,
	aspiration = "Turbo", boostBar = 1.3, spoolRpm = 3500,
	gears = { 2.857, 1.95, 1.444, 1.096, 0.761 }, finalDrive = 4.687, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car, as the older Evos
	frontDrive = 0.5, -- share of the power that goes to the front wheels
	dragArea = 0.95, -- so that it tops out near 268 km/h
	-- FEEL: 50 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). By its pull (2.02): tier 5. Compared with tests/bench, 29 Dec 2026. Not driven by the owner yet
	own = {
		tyreNumbers = {
			front = { grip = 0.81, side = 0.95, sideFast = 0.97, peak = 7.5, deep = 0.9, brakeLoss = 0.415 },
			rear = { side = 0.94, peak = 5, deep = 1.7, powerLoss = 0.96 },
			shared = { lockedSide = 0.425 },
		},
	},
})
