-- THE NUMBERS OF THE CELICA GT-FOUR RC (ST185): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- 235 PS and 304 Nm: the real RC's, as far as known. Gears from its mod.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1390, frontWeight = 0.6, length = 4.42, width = 1.745,
	tyreRadius = 0.2900,
	power = 90970, -- 235 PS with the boost
	peakTorque = 160, -- 304 Nm with the boost
	fullTorqueRpm = 3600, idle = 850, redline = 7200,
	aspiration = "Turbo", boostBar = 0.9, spoolRpm = 2900,
	gears = { 3.583, 2.045, 1.333, 0.972, 0.731 }, finalDrive = 3.933, shiftTime = 0.1,
	gutter = "SOME", -- a rally car: it knows ditches
	frontDrive = 0.5, -- share of the power that goes to the front wheels
	dragArea = 0.8, -- so that it tops out near 230 km/h
	-- FEEL: 14 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). four driven wheels and a turbo, like the Evolution III (14 %)
	own = {
		tyreNumbers = {
			front = { grip = 0.846, side = 0.986, sideFast = 0.992, peak = 7.14, deep = 0.936, brakeLoss = 0.39 },
			rear = { side = 0.897, peak = 5.72, deep = 1.556, powerLoss = 0.86 },
			shared = { lockedSide = 0.515 },
		},
	},
})
