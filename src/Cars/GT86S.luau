-- THE NUMBERS OF THE GT86, STREET SPEC: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- The GT86 with a body kit, a wing and better tyres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1240, frontWeight = 0.53, length = 4.31, width = 1.8,
	tyreRadius = 0.3120,
	power = 147100, -- 200 PS
	peakTorque = 213, -- 213 Nm
	fullTorqueRpm = 2800, idle = 750, redline = 7400,
	gears = { 3.626, 2.188, 1.541, 1.213, 1, 0.767 }, finalDrive = 4.1, shiftTime = 0.1,
	gutter = "MASTER", -- an 86, as the GT86
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.73, -- so that it tops out near 225 km/h
	-- FEEL: the usual "Tarmac drift", as the GT86, with 4 % more grip on all four (0.83 for 0.8): better tyres. It slides as far.
	-- Worked out 29 Dec 2026, compared with the owner's own tuned cars with tests/bench. Not driven by the owner yet
	own = { grip = 0.83 },
})
