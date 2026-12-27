-- THE NUMBERS OF THE SKYLINE GT-R R34 WITH A WIDE BODY: the car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
-- Not a standard car: a tuned engine between the standard one (280 PS) and the Z-Tune. The reference car has 605 PS: with that
-- a street car would pull harder than the AMG. Gearbox: the real R34. A fixed 25 : 75.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1500, frontWeight = 0.56, length = 4.6, width = 1.84,
	tyreRadius = 0.3281,
	power = 157607, -- 450 PS with the boost
	peakTorque = 233, -- 490 Nm with the boost
	fullTorqueRpm = 4200, idle = 950, redline = 8200,
	aspiration = "Turbo", boostBar = 1.1, spoolRpm = 3600,
	gears = { 3.827, 2.36, 1.685, 1.312, 1, 0.793 }, finalDrive = 3.545, shiftTime = 0.1,
	gutter = "SOME", -- the God Foot's kind of car in Initial D
	frontDrive = 0.25, -- share of the power that goes to the front wheels
	dragArea = 0.93, -- so that it tops out near 285 km/h
	-- FEEL: 60 % of the way from "Tarmac drift" to the AMG's setup (Cars/GTR), looser than the Z-Tune and the R35 (75 %). Full gas takes a little
	-- less side grip from the rear (powerLoss 0.92 for 1): four driven wheels pull it straight.
	-- Worked out 26 Dec 2026, compared with
	-- the owner's own tuned cars with tests/bench. Not driven by the owner yet
	own = {
		tyreNumbers = {
			front = { grip = 0.8, side = 0.94, sideFast = 0.964, peak = 7.6, deep = 0.89, brakeLoss = 0.422 },
			rear = { side = 0.952, peak = 4.8, deep = 1.74, powerLoss = 0.92 },
			shared = { lockedSide = 0.4 },
		},
	},
})
