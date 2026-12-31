-- THE NUMBERS OF THE SUPRA JZA80, RIDOX BODY: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Tuned: 500 PS and 610 Nm as its mod says, about 120 PS more than the real twin turbo.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1470, frontWeight = 0.53, length = 4.58, width = 1.86,
	tyreRadius = 0.3290,
	power = 153229, -- 500 PS with the boost
	peakTorque = 254, -- 610 Nm with the boost
	fullTorqueRpm = 4200, idle = 850, redline = 7200,
	aspiration = "Turbo", boostBar = 1.4, spoolRpm = 3600,
	gears = { 3.827, 2.36, 1.685, 1.312, 1, 0.793 }, finalDrive = 3.266, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car in Initial D
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.97, -- so that it tops out near 290 km/h
	-- FEEL: 60 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). a tuned one of about 500 PS, like the wide FD3S (55 %)
	own = {
		tyreNumbers = {
			front = { grip = 0.8, side = 0.94, sideFast = 0.964, peak = 7.6, deep = 0.89, brakeLoss = 0.422 },
			rear = { side = 0.952, peak = 4.8, deep = 1.74, powerLoss = 0.88 },
			shared = { lockedSide = 0.4 },
		},
	},
})
