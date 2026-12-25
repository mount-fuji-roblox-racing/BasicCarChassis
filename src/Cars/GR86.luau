-- THE NUMBERS OF THE GR86: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1270, frontWeight = 0.53, length = 4.265, width = 1.775,
	tyreRadius = 0.3122,
	power = 172842, -- 235 PS
	peakTorque = 250, -- 250 Nm
	fullTorqueRpm = 3000, idle = 750, redline = 7500,
	gears = { 3.626, 2.188, 1.541, 1.213, 1, 0.767 }, finalDrive = 4.1, shiftTime = 0.1,
	gutter = "MASTER", -- an 86 too
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.97, -- so that it tops out near the real 226 km/h
})
