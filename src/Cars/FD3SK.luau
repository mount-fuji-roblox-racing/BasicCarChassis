-- THE NUMBERS OF THE TOUGE RX-7, with fixed headlights and a wide body. Not a standard car: its weight, power, torque and revs are
-- those of the reference car, the gearbox is the RX-7's. The rest is the coupe's, scaled to this weight by CarSpecs. Kilograms,
-- metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1254, frontWeight = 0.5, length = 4.29, width = 1.78,
	tyreRadius = 0.3200,
	power = 168062, -- 457 PS with the boost
	peakTorque = 218, -- 435 Nm with the boost
	fullTorqueRpm = 4500, idle = 900, redline = 8500,
	aspiration = "Turbo", boostBar = 1, spoolRpm = 3600,
	gears = { 3.483, 2.015, 1.391, 1, 0.719 }, finalDrive = 4.3, shiftTime = 0.1,
	gutter = "SOME", -- Keisuke's car, the late one
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.99, -- so that it tops out near 280 km/h
})
