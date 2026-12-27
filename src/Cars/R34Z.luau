-- THE NUMBERS OF THE SKYLINE GT-R R34 Z-TUNE: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- The real one sends up to half forwards when the rear slips. Here it is a fixed 25 : 75.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1600, frontWeight = 0.55, length = 4.6, width = 1.83,
	tyreRadius = 0.3195,
	power = 153229, -- 500 PS with the boost
	peakTorque = 225, -- 540 Nm with the boost
	fullTorqueRpm = 4500, idle = 950, redline = 8500,
	aspiration = "Turbo", boostBar = 1.4, spoolRpm = 3800,
	gears = { 3.827, 2.36, 1.685, 1.312, 1, 0.793 }, finalDrive = 3.545, shiftTime = 0.1,
	gutter = "SOME", -- the God Foot's kind of car in Initial D
	frontDrive = 0.25, -- share of the power that goes to the front wheels
	dragArea = 0.88, -- so that it tops out near 300 km/h
	-- FEEL: 70 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR), just under the R35 (75 %), as it is lighter. Full gas takes a little
	-- less side grip from the rear (powerLoss 0.92 for 1): four driven wheels pull it straight.
	-- Worked out 26 Dec 2026, compared with
	-- the owner's own tuned cars with tests/bench. Not driven by the owner yet
	own = {
		tyreNumbers = {
			front = { grip = 0.79, side = 0.93, sideFast = 0.958, peak = 7.7, deep = 0.88, brakeLoss = 0.429 },
			rear = { side = 0.964, peak = 4.6, deep = 1.78, powerLoss = 0.92 },
			shared = { lockedSide = 0.375 },
		},
	},
})
