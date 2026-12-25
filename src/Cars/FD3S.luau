-- THE NUMBERS OF THE RX-7 FD3S: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1260, frontWeight = 0.5, length = 4.285, width = 1.76,
	tyreRadius = 0.3166,
	power = 117680, -- 280 PS with the boost
	peakTorque = 179, -- 314 Nm with the boost
	fullTorqueRpm = 3500, idle = 850, redline = 8000,
	aspiration = "Turbo", boostBar = 0.75, spoolRpm = 3200,
	gears = { 3.483, 2.015, 1.391, 1, 0.719 }, finalDrive = 4.3, shiftTime = 0.1,
	gutter = "SOME", -- Keisuke's car: he saw the gutter in his first race, and never used it
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.80, -- so that it tops out near the real 255 km/h
})
