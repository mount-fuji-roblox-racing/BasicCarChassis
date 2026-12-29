-- THE NUMBERS OF THE LANCER EVOLUTION X, TUNED: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Not a standard car (280 PS): a team leader's. The reference car has 644 PS and 660 Nm: with that it pulls harder than the AMG (2.32), so it
-- has 550 here (2.15). Gearbox: the real five speed, at its limiter in fifth it does 268 km/h. A fixed 50 : 50.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1535, frontWeight = 0.57, length = 4.55, width = 1.81,
	tyreRadius = 0.3340,
	power = 161810, -- 550 PS with the boost
	peakTorque = 240, -- 600 Nm with the boost
	fullTorqueRpm = 4500, idle = 900, redline = 7600,
	aspiration = "Turbo", boostBar = 1.5, spoolRpm = 3800,
	gears = { 2.857, 1.95, 1.444, 1.096, 0.761 }, finalDrive = 4.687, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car, as the older Evos
	frontDrive = 0.5, -- share of the power that goes to the front wheels
	dragArea = 0.9, -- the limiter in fifth gear stops it at 268 km/h, not the air
	-- FEEL: 60 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR), as the R34C. Full gas takes only a little less side grip from the
	-- rear (powerLoss 0.96 for 1): the front wheels do half of the work and pull it straight anyway.
	-- Worked out 29 Dec 2026, compared with the owner's own tuned cars with tests/bench. Not driven by the owner yet
	own = {
		tyreNumbers = {
			front = { grip = 0.8, side = 0.94, sideFast = 0.964, peak = 7.6, deep = 0.89, brakeLoss = 0.422 },
			rear = { side = 0.952, peak = 4.8, deep = 1.74, powerLoss = 0.96 },
			shared = { lockedSide = 0.4 },
		},
	},
})
