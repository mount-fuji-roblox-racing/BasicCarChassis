-- THE NUMBERS OF THE EXIGE S: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- 5th and 6th have their own, longer final drive (3.238). They are given here as if they had the same one.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1176, frontWeight = 0.38, length = 4.084, width = 1.802,
	tyreRadius = 0.3067,
	power = 180649, -- 350 PS with the boost
	peakTorque = 281, -- 400 Nm with the boost
	fullTorqueRpm = 3500, idle = 800, redline = 7200,
	aspiration = "Super", boostBar = 0.5, spoolRpm = 4000,
	gears = { 3.538, 1.913, 1.407, 1.091, 0.831, 0.738 }, finalDrive = 3.777, shiftTime = 0.1,
	gutter = "LITTLE", -- Kakeru Yashio's car: grip
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.81, -- so that it tops out near the real 274 km/h
	-- FEEL: 35 % of the way from "Tarmac drift" to the AMG's own setup (Cars/GTR). That is half of how much harder than the GT86 it
	-- pulls, against the AMG (GameBrain's Config.PULL): the owner wanted it far weaker here. Change the AMG's, and these need it too
	own = {
		tyreNumbers = {
			front = { grip = 0.825, side = 0.965, sideFast = 0.979, peak = 7.35, deep = 0.915, brakeLoss = 0.405 },
			rear = { side = 0.922, peak = 5.3, deep = 1.64 },
			shared = { lockedSide = 0.463 },
		},
	},
})
