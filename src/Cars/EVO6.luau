-- THE NUMBERS OF THE LANCER EVOLUTION VI GSR: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1360, frontWeight = 0.6, length = 4.35, width = 1.77,
	tyreRadius = 0.3095,
	power = 93609, -- 280 PS with the boost
	peakTorque = 170, -- 373 Nm with the boost
	fullTorqueRpm = 3000, idle = 850, redline = 7500,
	aspiration = "Turbo", boostBar = 1.2, spoolRpm = 2800,
	gears = { 2.785, 1.95, 1.407, 1.031, 0.761 }, finalDrive = 4.529, shiftTime = 0.1,
	gutter = "SOME", -- a mountain racer, as the older Evos
	frontDrive = 0.5, -- share of the power that goes to the front wheels
	dragArea = 0.9, -- so that it tops out near 245 km/h
	-- FEEL: 20 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). a little more than the Evolution IV (17 %)
	own = {
		tyreNumbers = {
			front = { grip = 0.84, side = 0.98, sideFast = 0.988, peak = 7.2, deep = 0.93, brakeLoss = 0.394 },
			rear = { side = 0.904, peak = 5.6, deep = 1.58, powerLoss = 0.85 },
			shared = { lockedSide = 0.5 },
		},
	},
})
