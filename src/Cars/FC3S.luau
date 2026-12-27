-- THE NUMBERS OF THE SAVANNA RX-7 FC3S (1989): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- The fifth gear is from the reference car's own data, the others from a Japanese catalogue.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1250, frontWeight = 0.51, length = 4.335, width = 1.69,
	tyreRadius = 0.3000,
	power = 94236, -- 205 PS with the boost
	peakTorque = 169, -- 270 Nm with the boost
	fullTorqueRpm = 3500, idle = 900, redline = 7500,
	aspiration = "Turbo", boostBar = 0.6, spoolRpm = 2300,
	gears = { 3.483, 2.015, 1.391, 1, 0.719 }, finalDrive = 4.1, shiftTime = 0.12,
	gutter = "SOME", -- a mountain racer of Initial D
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.68, -- so that it tops out near 238 km/h
	-- FEEL: 0 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). Light, rear driven, about 200 PS: like the S2K
	own = {
		tyreNumbers = {
			rear = { powerLoss = 0.94 },
		},
	},
})
