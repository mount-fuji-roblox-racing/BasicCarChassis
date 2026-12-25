-- THE NUMBERS OF BOSS 1'S AE86: a lightly tuned one, as in the manga that he comes from. 150 PS is what they guess there; the car as sold
-- has 130. The gearbox is TRD's close one for this car, with a short final drive. It is as light and strong as a stock GT86: he does
-- not win on the straights. The rest is the coupe's, scaled to this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 925, frontWeight = 0.53, length = 4.205, width = 1.625,
	tyreRadius = 0.2790,
	power = 110325, -- 150 PS
	peakTorque = 153, -- Nm
	fullTorqueRpm = 4800, idle = 950, redline = 7800,
	gears = { 2.341, 1.607, 1.195, 1, 0.886 }, finalDrive = 4.778, shiftTime = 0.1,
	gutter = "MASTER", -- the boss drives it, and he fights like Takumi
	frontDrive = 0, -- share of the power that goes to the front wheels
	dragArea = 0.83,
})
