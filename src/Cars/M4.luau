-- THE NUMBERS OF THE M4 DTM CHAMPION EDITION (F82): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1510, frontWeight = 0.52, length = 4.689, width = 1.87,
	tyreRadius = 0.3345,
	power = 147100, -- 500 PS with the boost
	peakTorque = 240, -- 600 Nm with the boost
	fullTorqueRpm = 4000, idle = 900, redline = 7600,
	aspiration = "Turbo", boostBar = 1.5, spoolRpm = 2800,
	gears = { 4.806, 2.593, 1.701, 1.277, 1, 0.844, 0.671 }, finalDrive = 3.462, shiftTime = 0.05,
	gutter = "LITTLE", -- a modern car
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.8, -- so that it tops out near 305 km/h
	-- FEEL: 80 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). Rear driven with 500 PS, close under the Vantage (95 %)
	own = {
		tyreNumbers = {
			front = { grip = 0.78, side = 0.92, sideFast = 0.952, peak = 7.8, deep = 0.87, brakeLoss = 0.436 },
			rear = { side = 0.976, peak = 4.4, deep = 1.82, powerLoss = 0.93 },
			shared = { lockedSide = 0.35 },
		},
	},
})
