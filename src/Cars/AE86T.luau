-- THE NUMBERS OF THE TOUGE AE86, with a racing engine that revs to 11,000. Not a standard car: its weight, power, torque and revs
-- are those of the reference car, the gearbox is the AE86's with a short final drive. The rest is the coupe's, scaled to this weight
-- by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 925, frontWeight = 0.53, length = 4.205, width = 1.625,
	tyreRadius = 0.2790,
	power = 158868, -- 216 PS
	peakTorque = 171, -- 171 Nm
	fullTorqueRpm = 7000, idle = 1000, redline = 11000,
	gears = { 3.587, 2.022, 1.384, 1, 0.861 }, finalDrive = 5.1, shiftTime = 0.08,
	gutter = "MASTER", -- Takumi's car, with the racing engine
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.85, -- so that it tops out near 230 km/h
})
