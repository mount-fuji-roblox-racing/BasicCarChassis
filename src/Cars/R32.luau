-- THE NUMBERS OF THE SKYLINE GT-R R32: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- The real one sends power forwards only when the rear slips. Here it is a fixed 20 : 80.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1430, frontWeight = 0.59, length = 4.545, width = 1.755,
	tyreRadius = 0.3222,
	power = 121141, -- 280 PS with the boost
	peakTorque = 208, -- 353 Nm with the boost
	fullTorqueRpm = 3600, idle = 900, redline = 8000,
	aspiration = "Turbo", boostBar = 0.7, spoolRpm = 3400,
	gears = { 3.214, 1.925, 1.302, 1, 0.752 }, finalDrive = 4.111, shiftTime = 0.1,
	gutter = "SOME", -- Nakazato's car: he knew the gutter when he saw it
	frontDrive = 0.2, -- share of the power that goes to the front wheels
	dragArea = 0.85, -- so that it tops out near the real 250 km/h
})
