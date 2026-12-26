-- THE NUMBERS OF THE INTEGRA TYPE S: the real car's size, weight, engine and gearbox. The rest is the coupe's, scaled to
-- this weight by CarSpecs. Kilograms, metres, watts, newton metres.
local CarSpecs = require(game:GetService("ReplicatedStorage"):WaitForChild("RIJ"):WaitForChild("CarSpecs"))

return CarSpecs.make({
	mass = 1472.5, frontWeight = 0.61, length = 4.72, width = 1.9,
	tyreRadius = 0.3307,
	power = 91655, -- 324 PS with the boost
	peakTorque = 162, -- 420 Nm with the boost
	fullTorqueRpm = 2600, idle = 800, redline = 7000,
	aspiration = "Turbo", boostBar = 1.6, spoolRpm = 2600,
	gears = { 3.625, 2.115, 1.529, 1.125, 0.911, 0.734 }, finalDrive = 3.842, shiftTime = 0.1,
	gutter = "LITTLE", -- the owner's choice, 26 Dec 2026
	frontDrive = 1, -- share of the power that goes to the front wheels
	dragArea = 0.78, -- so that it tops out near the real 270 km/h
	-- FEEL: weaker than the real one, which was too easy and too quick. Tuned by the owner while driving, 26 Dec 2026, in a car with all 12
	-- upgrades and a co-driver who gives 6.3 % grip: 180 hp, 190 Nm, 90 % grip, 1340 kg. Here is that car without them (engine / 1.36,
	-- grip / 1.27 / 1.063, weight / 0.91), because the game puts them on top. Goes over "Tarmac drift"
	own = {
		power = 98694, peakTorque = 139.7, boostBar = 1.2, efficiency = 0.8,
		grip = 0.6667, tailGrip = 0.9,
		tyreNumbers = {
			front = { grip = 0.8, side = 0.8, sideFast = 0.9, peak = 6 },
			rear = { grip = 0.8, side = 0.8, sideFast = 0.9 },
		},
	},
})
