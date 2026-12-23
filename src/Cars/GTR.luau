-- THE NUMBERS OF THE AMG GT R: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1630, frontWeight = 0.47, length = 4.551, width = 2.007,
	tyreRadius = 0.3439,
	power = 183093, -- 585 PS with the boost
	peakTorque = 298, -- 700 Nm with the boost
	fullTorqueRpm = 2100, idle = 700, redline = 7000,
	aspiration = "Turbo", boostBar = 1.35, spoolRpm = 2100,
	gears = { 3.08, 2.19, 1.63, 1.29, 1.03, 0.84, 0.69 }, finalDrive = 3.88, shiftTime = 0.05,
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.87, -- so that it tops out near the real 318 km/h
})
