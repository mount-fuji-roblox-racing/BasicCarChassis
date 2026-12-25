-- THE NUMBERS OF THE LANCER EVOLUTION IV: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- 50 : 50. The real one also moves power between the rear wheels.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1350, frontWeight = 0.61, length = 4.33, width = 1.69,
	tyreRadius = 0.3102,
	power = 93609, -- 280 PS with the boost
	peakTorque = 160, -- 353 Nm with the boost
	fullTorqueRpm = 3000, idle = 850, redline = 7500,
	aspiration = "Turbo", boostBar = 1.2, spoolRpm = 3000,
	gears = { 2.785, 1.95, 1.407, 1.031, 0.761 }, finalDrive = 4.529, shiftTime = 0.1,
	gutter = "SOME", -- Seiji's car: a mountain racer, no gutter
	frontDrive = 0.5, -- share of the power that goes to the front wheels
	dragArea = 0.91, -- so that it tops out near the real 245 km/h
})
