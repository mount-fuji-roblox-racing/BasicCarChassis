-- THE NUMBERS OF THE TOUGE RX-7, with fixed headlights and a wide body. Not a standard car: its weight, power, torque and revs are
-- those of the reference car, the gearbox is the RX-7's. The rest is the coupe's, scaled to this weight by CarSpecs. Kilograms,
-- metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1254, frontWeight = 0.5, length = 4.29, width = 1.78,
	tyreRadius = 0.3200,
	power = 168062, -- 457 PS with the boost
	peakTorque = 218, -- 435 Nm with the boost
	fullTorqueRpm = 4500, idle = 900, redline = 8500,
	aspiration = "Turbo", boostBar = 1, spoolRpm = 3600,
	gears = { 3.483, 2.015, 1.391, 1, 0.719 }, finalDrive = 4.3, shiftTime = 0.1,
	gutter = "SOME", -- Keisuke's car, the late one
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.99, -- so that it tops out near 280 km/h
	-- FEEL: 55 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR), and full gas takes less side grip from the rear
	-- (powerLoss, usually 1). Without this it spun or slid too far on the gas. Worked out with a robot, 25 Dec 2026
	own = {
		tyreNumbers = {
			front = { grip = 0.805, side = 0.945, sideFast = 0.967, peak = 7.55, deep = 0.895, brakeLoss = 0.418 },
			rear = { side = 0.946, peak = 4.9, deep = 1.72, powerLoss = 0.85 },
			shared = { lockedSide = 0.412 },
		},
	},
})
