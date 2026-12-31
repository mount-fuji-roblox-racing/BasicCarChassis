-- THE NUMBERS OF THE SKYLINE GT-R R34, SUNLINE RACING N1 BODY: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- 600 PS are ours; the mod has 735 bhp, which would pull harder than every car in the game.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1500, frontWeight = 0.55, length = 4.63, width = 1.83,
	tyreRadius = 0.3250,
	power = 176520, -- 600 PS with the boost
	peakTorque = 248, -- 620 Nm with the boost
	fullTorqueRpm = 4700, idle = 950, redline = 8500,
	aspiration = "Turbo", boostBar = 1.5, spoolRpm = 4000,
	gears = { 3.827, 2.36, 1.685, 1.312, 1, 0.793 }, finalDrive = 3.545, shiftTime = 0.1,
	gutter = "SOME", -- as the other R34s
	frontDrive = 0.25, -- share of the power that goes to the front wheels
	dragArea = 1.0, -- so that it tops out near 305 km/h
	-- FEEL: 75 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR). stronger and lighter than the Z-Tune (70 %)
	own = {
		tyreNumbers = {
			front = { grip = 0.785, side = 0.925, sideFast = 0.955, peak = 7.75, deep = 0.875, brakeLoss = 0.432 },
			rear = { side = 0.97, peak = 4.5, deep = 1.8, powerLoss = 0.92 },
			shared = { lockedSide = 0.362 },
		},
	},
})
