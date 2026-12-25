-- THE NUMBERS OF THE INTEGRA TYPE S: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1460, frontWeight = 0.61, length = 4.72, width = 1.9,
	tyreRadius = 0.3307,
	power = 91655, -- 324 PS with the boost
	peakTorque = 162, -- 420 Nm with the boost
	fullTorqueRpm = 2600, idle = 800, redline = 7000,
	aspiration = "Turbo", boostBar = 1.6, spoolRpm = 2600,
	gears = { 3.625, 2.115, 1.529, 1.125, 0.911, 0.734 }, finalDrive = 3.842, shiftTime = 0.1,
	gutter = "SOME", -- stands for Sakai's Integra in Initial D
	frontDrive = 1, -- share of the power that goes to the front wheels
	dragArea = 0.78, -- so that it tops out near the real 270 km/h
})
