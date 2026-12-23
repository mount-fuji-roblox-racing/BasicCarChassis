-- THE NUMBERS OF THE A110 S: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- 6th and 7th have their own, longer final drive (3.789). They are given here as if they had the same one.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1110, frontWeight = 0.44, length = 4.23, width = 1.8,
	tyreRadius = 0.3156,
	power = 95935, -- 300 PS with the boost
	peakTorque = 148, -- 340 Nm with the boost
	fullTorqueRpm = 2400, idle = 750, redline = 6800,
	aspiration = "Turbo", boostBar = 1.3, spoolRpm = 2400,
	gears = { 3.615, 2.368, 1.515, 1.156, 0.926, 0.754, 0.633 }, finalDrive = 4.235, shiftTime = 0.05,
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.81, -- so that it tops out near the real 260 km/h
})
