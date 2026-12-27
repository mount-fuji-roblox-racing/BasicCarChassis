-- THE NUMBERS OF THE FAIRLADY Z RZ34: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1600, frontWeight = 0.55, length = 4.38, width = 1.845,
	tyreRadius = 0.3450,
	power = 148939, -- 405 PS with the boost
	peakTorque = 238, -- 475 Nm with the boost
	fullTorqueRpm = 2500, idle = 900, redline = 7000,
	aspiration = "Turbo", boostBar = 1, spoolRpm = 1800,
	gears = { 3.794, 2.324, 1.624, 1.271, 1, 0.794 }, finalDrive = 3.538, shiftTime = 0.1,
	gutter = "LITTLE", -- a modern car
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.9, -- so that it tops out near 270 km/h
	-- FEEL: 40 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). 405 PS, rear driven: between the Exige (35 %) and the tuned RX-7 (55 %)
	own = {
		tyreNumbers = {
			front = { grip = 0.82, side = 0.96, sideFast = 0.976, peak = 7.4, deep = 0.91, brakeLoss = 0.408 },
			rear = { side = 0.928, peak = 5.2, deep = 1.66, powerLoss = 0.92 },
			shared = { lockedSide = 0.45 },
		},
	},
})
