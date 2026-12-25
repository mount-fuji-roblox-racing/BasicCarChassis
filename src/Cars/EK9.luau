-- THE NUMBERS OF THE CIVIC TYPE R EK9: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1070, frontWeight = 0.62, length = 4.18, width = 1.695,
	tyreRadius = 0.2859,
	power = 136068, -- 185 PS
	peakTorque = 160, -- 160 Nm
	fullTorqueRpm = 4500, idle = 900, redline = 8400,
	gears = { 3.23, 2.105, 1.458, 1.107, 0.848 }, finalDrive = 4.4, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car in Initial D
	frontDrive = 1, -- share of the power that goes to the front wheels
	dragArea = 0.77, -- so that it tops out near the real 225 km/h
})
