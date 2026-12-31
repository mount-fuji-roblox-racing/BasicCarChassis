-- THE NUMBERS OF THE CIVIC TYPE R MUGEN, 2010 (FN2): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Front driven, like the EK9. Not weakened as DE5 and FK8 were by the owner: it has no turbo.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1233, frontWeight = 0.63, length = 4.28, width = 1.8,
	tyreRadius = 0.3322,
	power = 176520, -- 240 PS
	peakTorque = 220, -- 220 Nm
	fullTorqueRpm = 6000, idle = 850, redline = 8400,
	gears = { 3.267, 2.13, 1.517, 1.147, 0.921, 0.738 }, finalDrive = 4.764, shiftTime = 0.1,
	gutter = "SOME", -- as the EK9
	frontDrive = 1, -- share of the power that goes to the front wheels
	dragArea = 0.8, -- so that it tops out near 245 km/h
})
