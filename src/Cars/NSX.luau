-- THE NUMBERS OF THE NSX (NC1): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Petrol engine and three electric motors together. Two of them drive the front wheels: a fixed 20 : 80 here.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1776, frontWeight = 0.42, length = 4.49, width = 1.94,
	tyreRadius = 0.3439,
	power = 208451, -- 581 PS with the boost
	peakTorque = 315, -- 646 Nm with the boost
	fullTorqueRpm = 2500, idle = 800, redline = 7500,
	aspiration = "Turbo", boostBar = 1.05, spoolRpm = 2300,
	gears = { 3.838, 2.433, 1.778, 1.428, 1.211, 1.038, 0.881, 0.747, 0.634 }, finalDrive = 3.584, shiftTime = 0.05,
	gutter = "LITTLE", -- a machine of the MFG kind
	frontDrive = 0.2, -- share of the power that goes to the front wheels
	dragArea = 0.95, -- so that it tops out near 308 km/h
	-- FEEL: 75 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR), as the R35. With the engine in the middle the tail
	-- still comes round more when it brakes in a bend.
	-- Worked out 26 Dec 2026, compared with
	-- the owner's own tuned cars with tests/bench. Not driven by the owner yet
	own = {
		tyreNumbers = {
			front = { grip = 0.785, side = 0.925, sideFast = 0.955, peak = 7.75, deep = 0.875, brakeLoss = 0.432 },
			rear = { side = 0.97, peak = 4.5, deep = 1.8 },
			shared = { lockedSide = 0.362 },
		},
	},
})
