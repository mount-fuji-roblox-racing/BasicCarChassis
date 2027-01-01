-- THE NUMBERS OF THE ARASHI, OUR OWN FULL AERO BUILD ON THE GT86: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- A build of our own (31 December 2026): a turbo and big aero. Only in the debug menu.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1225, frontWeight = 0.54, length = 4.28, width = 1.8,
	tyreRadius = 0.3128,
	power = 147000, -- 200 PS, the GT86's engine. 300 PS with the boost
	peakTorque = 205, -- 308 Nm with the boost
	fullTorqueRpm = 2800, idle = 750, redline = 7400,
	aspiration = "Turbo", boostBar = 0.5, -- spoolRpm: the coupe's
	gears = { 3.626, 2.188, 1.541, 1.213, 1, 0.767 }, finalDrive = 3.8, shiftTime = 0.1,
	gutter = "MASTER", -- an 86, as the GT86
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.97,
	-- FEEL: the setup the owner found while driving, from "Tarmac drift" (31 December 2026)
	own = {
		efficiency = 1, -- all of the engine reaches the road. The others: 0.85
		grip = 0.889, -- the menu shows 120 % with the owner's upgrades and crew (1.35 times as much). "Tarmac drift": 0.8, shown as 108 %
		tyreNumbers = {
			front = { grip = 0.9 },
			rear = { grip = 0.9, side = 0.9 },
		},
	},
})
