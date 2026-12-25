-- THE NUMBERS OF THE RX-8: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1350, frontWeight = 0.5, length = 4.47, width = 1.77,
	tyreRadius = 0.3103,
	power = 172842, -- 235 PS
	peakTorque = 216, -- 216 Nm
	fullTorqueRpm = 4500, idle = 850, redline = 9000,
	gears = { 3.815, 2.26, 1.64, 1.187, 1, 0.787 }, finalDrive = 4.777, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.86, -- so that it tops out near the real 235 km/h
})
