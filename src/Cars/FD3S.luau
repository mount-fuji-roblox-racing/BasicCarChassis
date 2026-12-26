-- THE NUMBERS OF THE RX-7 FD3S: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1260, frontWeight = 0.5, length = 4.285, width = 1.76,
	tyreRadius = 0.3166,
	power = 117680, -- 280 PS with the boost
	peakTorque = 179, -- 314 Nm with the boost
	fullTorqueRpm = 3500, idle = 850, redline = 8000,
	aspiration = "Turbo", boostBar = 0.75, spoolRpm = 3200,
	gears = { 3.483, 2.015, 1.391, 1, 0.719 }, finalDrive = 4.3, shiftTime = 0.1,
	gutter = "SOME", -- Keisuke's car: he saw the gutter in his first race, and never used it
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.80, -- so that it tops out near the real 255 km/h
	-- FEEL: 25 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR), and full gas takes less side grip from the rear
	-- (powerLoss, usually 1). Without this it spun or slid too far on the gas. Worked out with a robot, 25 Dec 2026
	own = {
		tyreNumbers = {
			front = { grip = 0.835, side = 0.975, sideFast = 0.985, peak = 7.25, deep = 0.925, brakeLoss = 0.398 },
			rear = { side = 0.91, peak = 5.5, deep = 1.6, powerLoss = 0.9 },
			shared = { lockedSide = 0.488 },
		},
	},
})
