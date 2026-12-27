-- THE NUMBERS OF THE LC500: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1935, frontWeight = 0.52, length = 4.77, width = 1.92,
	tyreRadius = 0.3710,
	power = 350833, -- 477 PS
	peakTorque = 540, -- 540 Nm
	fullTorqueRpm = 4800, idle = 750, redline = 7300,
	gears = { 4.923, 3.153, 2.349, 1.879, 1.462, 1.193, 1, 0.792, 0.64, 0.598 }, finalDrive = 2.937, shiftTime = 0.12,
	gutter = "LITTLE", -- a heavy modern car
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.8, -- so that it tops out near 270 km/h
	-- FEEL: 70 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). Heavy, rear driven, no turbo: calmer than the Vantage
	own = {
		tyreNumbers = {
			front = { grip = 0.79, side = 0.93, sideFast = 0.958, peak = 7.7, deep = 0.88, brakeLoss = 0.429 },
			rear = { side = 0.964, peak = 4.6, deep = 1.78, powerLoss = 0.95 },
			shared = { lockedSide = 0.375 },
		},
	},
})
