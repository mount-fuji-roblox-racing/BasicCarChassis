-- THE NUMBERS OF THE GT86: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- The same numbers as the coupe.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1245, frontWeight = 0.53, length = 4.24, width = 1.775,
	tyreRadius = 0.3128,
	power = 147000, -- 200 PS
	peakTorque = 205, -- 205 Nm
	fullTorqueRpm = 2800, idle = 750, redline = 7400,
	gears = { 3.626, 2.188, 1.541, 1.213, 1, 0.767 }, finalDrive = 4.1, shiftTime = 0.1,
	gutter = "MASTER", -- Kanata's car: Takumi taught him
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.72, -- so that it tops out near the real 226 km/h
})
