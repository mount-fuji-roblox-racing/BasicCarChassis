-- THE NUMBERS OF THE RX-7 FD3S SPIRIT R (2002): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1270, frontWeight = 0.5, length = 4.285, width = 1.76,
	tyreRadius = 0.3120,
	power = 117680, -- 280 PS with the boost
	peakTorque = 179, -- 314 Nm with the boost
	fullTorqueRpm = 5000, idle = 900, redline = 8000,
	aspiration = "Turbo", boostBar = 0.75, spoolRpm = 2500,
	gears = { 3.483, 2.015, 1.391, 1, 0.719 }, finalDrive = 4.1, shiftTime = 0.12,
	gutter = "SOME", -- a mountain racer of Initial D
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.65, -- so that it tops out near 250 km/h
	-- FEEL: 25 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). As the other FD3S
	own = {
		tyreNumbers = {
			front = { grip = 0.835, side = 0.975, sideFast = 0.985, peak = 7.25, deep = 0.925, brakeLoss = 0.398 },
			rear = { side = 0.91, peak = 5.5, deep = 1.6, powerLoss = 0.9 },
			shared = { lockedSide = 0.488 },
		},
	},
})
