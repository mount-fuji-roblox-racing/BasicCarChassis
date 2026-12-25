-- THE NUMBERS OF THE AMG GT R: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1630, frontWeight = 0.47, length = 4.551, width = 2.007,
	tyreRadius = 0.3439,
	power = 183093, -- 585 PS with the boost
	peakTorque = 298, -- 700 Nm with the boost
	fullTorqueRpm = 2100, idle = 700, redline = 7000,
	aspiration = "Turbo", boostBar = 1.35, spoolRpm = 2100,
	gears = { 3.08, 2.19, 1.63, 1.29, 1.03, 0.84, 0.69 }, finalDrive = 3.88, shiftTime = 0.05,
	gutter = "LITTLE", -- a machine of the MFG kind: grip and power
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.87, -- so that it tops out near the real 318 km/h
	-- FEEL: for a very powerful car. Tuned by the owner while driving, 24 Dec 2026. Goes over "Tarmac drift"
	own = {
		tyreNumbers = {
			front = { grip = 0.76, side = 0.9, sideFast = 0.94, peak = 8, deep = 0.85, brakeLoss = 0.45 },
			rear = { side = 1, peak = 4, deep = 1.9 },
			shared = { lockedSide = 0.3 },
		},
	},
})
