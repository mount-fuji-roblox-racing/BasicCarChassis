-- THE NUMBERS OF THE GR SUPRA A90: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1520, frontWeight = 0.5, length = 4.38, width = 1.865,
	tyreRadius = 0.3346,
	power = 149810, -- 387 PS with the boost
	peakTorque = 263, -- 500 Nm with the boost
	fullTorqueRpm = 1800, idle = 700, redline = 7000,
	aspiration = "Turbo", boostBar = 0.9, spoolRpm = 1900,
	gears = { 5.25, 3.36, 2.172, 1.72, 1.316, 1, 0.822, 0.64 }, finalDrive = 3.154, shiftTime = 0.06,
	gutter = "LITTLE", -- a machine of the MFG kind
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.84, -- so that it tops out near the real 280 km/h
	-- FEEL: the tyres of the tier 5 RX-7 (Cars/FD3SK), to the number (owner, 31 Dec 2026: it slid too much). It had none of its own
	-- before, so 387 PS ran on the 86s' drift tyres. Compared with tests/bench
	own = {
		tyreNumbers = {
			front = { grip = 0.805, side = 0.945, sideFast = 0.967, peak = 7.55, deep = 0.895, brakeLoss = 0.418 },
			rear = { side = 0.946, peak = 4.9, deep = 1.72, powerLoss = 0.85 },
			shared = { lockedSide = 0.412 },
		},
	},
})
