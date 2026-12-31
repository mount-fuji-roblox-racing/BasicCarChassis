-- THE NUMBERS OF THE SILVIA S14 NISMO 270R: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1240, frontWeight = 0.55, length = 4.49, width = 1.73,
	tyreRadius = 0.3066,
	power = 104518, -- 270 PS with the boost
	peakTorque = 178, -- 338 Nm with the boost
	fullTorqueRpm = 4400, idle = 850, redline = 7200,
	aspiration = "Turbo", boostBar = 0.9, spoolRpm = 3200,
	gears = { 3.321, 1.902, 1.308, 1, 0.759 }, finalDrive = 3.692, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car in Initial D
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.8, -- so that it tops out near 250 km/h
	-- FEEL: 0 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). like the S15: light, rear driven, long slides
	own = {
		tyreNumbers = {
			rear = { deep = 1.6, powerLoss = 0.92 },
		},
	},
})
