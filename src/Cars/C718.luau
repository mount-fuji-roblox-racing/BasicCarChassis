-- THE NUMBERS OF THE 718 CAYMAN GTS: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1375, frontWeight = 0.45, length = 4.393, width = 1.801,
	tyreRadius = 0.3364,
	power = 116721, -- 365 PS with the boost
	peakTorque = 183, -- 420 Nm with the boost
	fullTorqueRpm = 1900, idle = 800, redline = 7500,
	aspiration = "Turbo", boostBar = 1.3, spoolRpm = 2100,
	gears = { 3.31, 1.95, 1.41, 1.13, 0.95, 0.81 }, finalDrive = 3.89, shiftTime = 0.1,
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.71, -- so that it tops out near the real 290 km/h
})
