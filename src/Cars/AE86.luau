-- THE NUMBERS OF THE AE86 TRUENO: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 940, frontWeight = 0.53, length = 4.205, width = 1.625,
	tyreRadius = 0.2922,
	power = 95615, -- 130 PS
	peakTorque = 149, -- 149 Nm
	fullTorqueRpm = 4000, idle = 900, redline = 7600,
	gears = { 3.587, 2.022, 1.384, 1, 0.861 }, finalDrive = 4.3, shiftTime = 0.1,
	gutter = "MASTER", -- Takumi's car: he is the one with the gutter
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.83, -- so that it tops out near the real 195 km/h
})
