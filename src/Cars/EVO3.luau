-- THE NUMBERS OF THE LANCER EVOLUTION III: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Its usual 50 : 50, with a viscous coupling in the real one.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1260, frontWeight = 0.6, length = 4.31, width = 1.695,
	tyreRadius = 0.3100,
	power = 99292, -- 270 PS with the boost
	peakTorque = 154, -- 309 Nm with the boost
	fullTorqueRpm = 3000, idle = 850, redline = 7000,
	aspiration = "Turbo", boostBar = 1, spoolRpm = 2800,
	gears = { 2.785, 1.95, 1.407, 1.031, 0.761 }, finalDrive = 5.358, shiftTime = 0.1,
	gutter = "SOME", -- Kyoichi's car: a mountain racer, no gutter
	frontDrive = 0.5, -- share of the power that goes to the front wheels
	dragArea = 0.93, -- so that it tops out near the real 240 km/h
	-- FEEL: 14 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR), and full gas takes less side grip from the rear
	-- (powerLoss, usually 1). Without this it spun or slid too far on the gas. Worked out with a robot, 25 Dec 2026
	own = {
		tyreNumbers = {
			front = { grip = 0.846, side = 0.986, sideFast = 0.992, peak = 7.14, deep = 0.936, brakeLoss = 0.39 },
			rear = { side = 0.897, peak = 5.72, deep = 1.556, powerLoss = 0.85 },
			shared = { lockedSide = 0.515 },
		},
	},
})
