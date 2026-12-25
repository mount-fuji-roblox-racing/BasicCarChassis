-- THE NUMBERS OF THE WRX: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1515, frontWeight = 0.6, length = 4.67, width = 1.825,
	tyreRadius = 0.3287,
	power = 96315, -- 275 PS with the boost
	peakTorque = 167, -- 350 Nm with the boost
	fullTorqueRpm = 2000, idle = 750, redline = 6500,
	aspiration = "Turbo", boostBar = 1.1, spoolRpm = 2300,
	gears = { 3.454, 1.947, 1.296, 0.972, 0.78, 0.666 }, finalDrive = 4.111, shiftTime = 0.1,
	gutter = "LITTLE", -- a new car: grip
	frontDrive = 0.45, -- share of the power that goes to the front wheels
	dragArea = 0.95, -- so that it tops out near the real 240 km/h
})
