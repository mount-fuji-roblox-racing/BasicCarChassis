-- THE NUMBERS OF THE SHIOKAZE, OUR OWN STREET BUILD ON THE GT86: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- A build of our own (31 December 2026): light, a small turbo. Only in the debug menu.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1190, frontWeight = 0.53, length = 4.24, width = 1.775,
	tyreRadius = 0.3128,
	power = 147000, -- 200 PS, the GT86's engine. 300 PS with the boost
	peakTorque = 205, -- 308 Nm with the boost
	fullTorqueRpm = 2800, idle = 750, redline = 7400,
	aspiration = "Turbo", boostBar = 0.5, -- spoolRpm: the coupe's
	gears = { 3.626, 2.188, 1.541, 1.213, 1, 0.767 }, finalDrive = 3.8, shiftTime = 0.1,
	gutter = "MASTER", -- an 86, as the GT86
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.7,
	-- FEEL: the owner's setup for the Arashi, but its tyres halfway between the Arashi's and the GT86's (31 December 2026)
	own = {
		efficiency = 1, -- all of the engine reaches the road. The others: 0.85
		grip = 0.844, -- the menu shows 114 % with the owner's upgrades and crew (1.35 times as much). "Tarmac drift": 0.8, shown as 108 %
		tyreNumbers = {
			front = { grip = 0.88 },
			rear = { grip = 0.88, side = 0.89 },
		},
	},
})
