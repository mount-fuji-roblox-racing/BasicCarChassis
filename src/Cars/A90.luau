-- THE NUMBERS OF THE GR SUPRA A90: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1520, frontWeight = 0.5, length = 4.38, width = 1.865,
	tyreRadius = 0.3346,
	power = 149810, -- 387 PS with the boost
	peakTorque = 263, -- 500 Nm with the boost
	fullTorqueRpm = 1800, idle = 700, redline = 7000,
	aspiration = "Turbo", boostBar = 0.9, spoolRpm = 1900,
	gears = { 5.25, 3.36, 2.172, 1.72, 1.316, 1, 0.822, 0.64 }, finalDrive = 3.154, shiftTime = 0.06,
	gutter = "LITTLE", -- a machine of the MFG kind
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.84, -- so that it tops out near the real 280 km/h
})
