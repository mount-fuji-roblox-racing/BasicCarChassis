-- THE NUMBERS OF THE FAIRLADY Z Z33 (2007, VQ35HR): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1510, frontWeight = 0.53, length = 4.315, width = 1.815,
	tyreRadius = 0.3300,
	power = 230211, -- 313 PS
	peakTorque = 358, -- 358 Nm
	fullTorqueRpm = 4800, idle = 750, redline = 7500,
	gears = { 3.794, 2.324, 1.624, 1.271, 1, 0.794 }, finalDrive = 3.538, shiftTime = 0.1,
	gutter = "LITTLE", -- a modern car
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.75, -- so that it tops out near 255 km/h
	-- FEEL: 15 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). A drifter with more weight and power than the 86s
	own = {
		tyreNumbers = {
			front = { grip = 0.845, side = 0.985, sideFast = 0.991, peak = 7.15, deep = 0.935, brakeLoss = 0.391 },
			rear = { side = 0.898, peak = 5.7, deep = 1.56, powerLoss = 0.95 },
			shared = { lockedSide = 0.513 },
		},
	},
})
