-- THE NUMBERS OF THE CIVIC TYPE R FK8: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1390, frontWeight = 0.62, length = 4.56, width = 1.875,
	tyreRadius = 0.3265,
	power = 92298, -- 320 PS with the boost
	peakTorque = 157, -- 400 Nm with the boost
	fullTorqueRpm = 2500, idle = 800, redline = 7000,
	aspiration = "Turbo", boostBar = 1.55, spoolRpm = 2500,
	gears = { 3.625, 2.115, 1.529, 1.125, 0.911, 0.734 }, finalDrive = 4.111, shiftTime = 0.1,
	gutter = "LITTLE", -- a new car: grip
	frontDrive = 1, -- share of the power that goes to the front wheels
	dragArea = 0.76, -- so that it tops out near the real 272 km/h
	-- FEEL: weaker than the real one. Tuned by the owner while driving, 26 Dec 2026, in a car with all 12 upgrades and a co-driver who gives
	-- 6.3 % grip: 170 hp, 190 Nm, 90 % grip. Here is that car without them, as in DE5. Goes over "Tarmac drift"
	own = {
		power = 93213, peakTorque = 139.7, boostBar = 1.2,
		grip = 0.6667, tailGrip = 0.88,
		tyreNumbers = { front = { grip = 0.8 }, rear = { grip = 0.8 } },
	},
})
