-- THE NUMBERS OF THE ROADSTER NA8C: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- A standard car: the 1.8 of the second series (BP-ZE, August 1995), with its final drive of 4.3.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 990, frontWeight = 0.52, length = 3.95, width = 1.675,
	tyreRadius = 0.2800,
	power = 95615, -- 130 PS
	peakTorque = 157, -- 157 Nm
	fullTorqueRpm = 4500, idle = 850, redline = 7200,
	gears = { 3.136, 1.888, 1.33, 1, 0.814 }, finalDrive = 4.3, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer's car in Initial D
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.93, -- so that it tops out near 188 km/h
	-- FEEL: nothing of its own: the usual "Tarmac drift", like the 86s, light and slidey
})
