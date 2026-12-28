-- THE NUMBERS OF THE IMPREZA GC8 (TYPE R, VERSION V): the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- 35 : 65, as the real one with its centre differential open.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1270, frontWeight = 0.59, length = 4.35, width = 1.69,
	tyreRadius = 0.3052,
	power = 98067, -- 280 PS with the boost
	peakTorque = 168, -- 353 Nm with the boost
	fullTorqueRpm = 4000, idle = 850, redline = 8000,
	aspiration = "Turbo", boostBar = 1.1, spoolRpm = 3300,
	gears = { 3.166, 1.882, 1.296, 0.972, 0.738 }, finalDrive = 4.444, shiftTime = 0.1,
	gutter = "SOME", -- as the other two of tier 4 with four driven wheels (EVO4, R32). Only a boss's Impreza is a MASTER: GC8B
	frontDrive = 0.35, -- share of the power that goes to the front wheels
	dragArea = 0.96, -- so that it tops out near the real 240 km/h
	-- FEEL: 20 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR), and full gas takes less side grip from the rear
	-- (powerLoss, usually 1). Without this it spun or slid too far on the gas. Worked out with a robot, 25 Dec 2026
	own = {
		tyreNumbers = {
			front = { grip = 0.84, side = 0.98, sideFast = 0.988, peak = 7.2, deep = 0.93, brakeLoss = 0.394 },
			rear = { side = 0.904, peak = 5.6, deep = 1.58, powerLoss = 0.85 },
			shared = { lockedSide = 0.5 },
		},
	},
})
