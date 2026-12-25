-- THE NUMBERS OF THE 4C: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1050, frontWeight = 0.4, length = 3.989, width = 1.864,
	tyreRadius = 0.3213,
	power = 76748, -- 240 PS with the boost
	peakTorque = 152, -- 350 Nm with the boost
	fullTorqueRpm = 2200, idle = 800, redline = 6500,
	aspiration = "Turbo", boostBar = 1.3, spoolRpm = 2200,
	gears = { 4.154, 2.269, 1.435, 0.978, 0.755, 0.622 }, finalDrive = 4.118, shiftTime = 0.05,
	gutter = "LITTLE", -- Nozomi Kitahara's car: grip
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.67, -- so that it tops out near the real 258 km/h
	-- FEEL: 24 % of the way from "Tarmac drift" to the AMG's own setup (Cars/GTR). That is half of how much harder than the GT86 it
	-- pulls, against the AMG (GameBrain's Config.PULL): the owner wanted it far weaker here. Change the AMG's, and these need it too
	own = {
		tyreNumbers = {
			front = { grip = 0.836, side = 0.976, sideFast = 0.986, peak = 7.24, deep = 0.926, brakeLoss = 0.397 },
			rear = { side = 0.909, peak = 5.52, deep = 1.596 },
			shared = { lockedSide = 0.49 },
		},
	},
})
