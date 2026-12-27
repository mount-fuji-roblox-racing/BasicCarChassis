-- THE NUMBERS OF THE VANTAGE (2018, V8): the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1530, frontWeight = 0.5, length = 4.465, width = 1.942,
	tyreRadius = 0.3489,
	power = 170502, -- 510 PS with the boost
	peakTorque = 311, -- 685 Nm with the boost
	fullTorqueRpm = 2000, idle = 700, redline = 7000,
	aspiration = "Turbo", boostBar = 1.2, spoolRpm = 2000,
	gears = { 4.714, 3.143, 2.106, 1.667, 1.285, 1, 0.839, 0.667 }, finalDrive = 2.93, shiftTime = 0.06,
	gutter = "LITTLE", -- a machine of the MFG kind
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.78, -- so that it tops out near 314 km/h
	-- FEEL: 95 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR): the same kind of car with the same engine, 100 kg lighter. Full gas takes a
	-- little less side grip from the rear (powerLoss 0.95 for 1), or it spins from 40 km/h.
	-- Worked out 26 Dec 2026, compared with
	-- the owner's own tuned cars with tests/bench. Not driven by the owner yet
	own = {
		tyreNumbers = {
			front = { grip = 0.765, side = 0.905, sideFast = 0.943, peak = 7.95, deep = 0.855, brakeLoss = 0.447 },
			rear = { side = 0.994, peak = 4.1, deep = 1.88, powerLoss = 0.95 },
			shared = { lockedSide = 0.312 },
		},
	},
})
