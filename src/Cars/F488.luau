-- THE NUMBERS OF THE 488 GTB: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- The final drive is worked out: with it the seventh gear is long enough for the real top speed. The robot reached 300 km/h.
-- It pulls harder than the AMG (2.7 against 2.3 times the GT86), as the real one does.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1475, frontWeight = 0.415, length = 4.568, width = 1.952,
	tyreRadius = 0.3404,
	power = 223993, -- 670 PS with the boost
	peakTorque = 345, -- 760 Nm with the boost
	fullTorqueRpm = 3000, idle = 900, redline = 8000,
	aspiration = "Turbo", boostBar = 1.2, spoolRpm = 2700,
	gears = { 3.334, 2.285, 1.728, 1.369, 1.115, 0.875, 0.642 }, finalDrive = 4.9, shiftTime = 0.05,
	gutter = "LITTLE", -- a machine of the MFG kind
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.89, -- so that it tops out near 330 km/h
	-- FEEL: all of the AMG's setup (Cars/GTR). It is stronger than the AMG, so full gas takes a little less side grip from the rear
	-- (powerLoss 0.92 for 1), or it slides twice as far on the gas.
	-- Worked out 26 Dec 2026, compared with
	-- the owner's own tuned cars with tests/bench. Not driven by the owner yet
	own = {
		tyreNumbers = {
			front = { grip = 0.76, side = 0.9, sideFast = 0.94, peak = 8, deep = 0.85, brakeLoss = 0.45 },
			rear = { side = 1, peak = 4, deep = 1.9, powerLoss = 0.92 },
			shared = { lockedSide = 0.3 },
		},
	},
})
