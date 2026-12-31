-- THE NUMBERS OF THE SHIOKAZE, OUR OWN STREET BUILD ON THE GT86: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- A build of our own (31 December 2026): light, no turbo, a little more power than the standard car. Only in the debug menu.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1190, frontWeight = 0.53, length = 4.24, width = 1.775,
	tyreRadius = 0.3128,
	power = 165487, -- 225 PS
	peakTorque = 222, -- 222 Nm
	fullTorqueRpm = 3200, idle = 750, redline = 7600,
	gears = { 3.626, 2.188, 1.541, 1.213, 1, 0.767 }, finalDrive = 4.1, shiftTime = 0.1,
	gutter = "MASTER", -- an 86, as the GT86
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.7, -- so that it tops out near 235 km/h
	-- FEEL: 0 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). The tyres of the 86s. Full gas takes a little less side grip from the rear, or it spins after a pull on the handbrake
	own = {
		tyreNumbers = {
			rear = { powerLoss = 0.92 },
		},
	},
})
