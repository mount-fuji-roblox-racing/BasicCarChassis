-- WHOLE SETUPS TO COMPARE. The debug menu (G) lists them, and B switches to the next one while you drive.
-- Each one is the car's own settings (Cars/Coupe) with the numbers below put over them. The first is what you start with.
-- `tyre` is a file in Tyre, and `tyreNumbers` goes over the numbers in it. A new setup is a new entry here.

export type Setup = { name: string, hint: string, changes: { [string]: any } }

return {
	{
		name = "Tarmac drift",
		hint = "found by the owner: less grip, looser tail",
		-- Tuned while driving, 22 Dec 2026, from "Tarmac tyres"
		changes = {
			grip = 0.8,
			tyreNumbers = { rear = { side = 0.88, sideFast = 1, powerLoss = 1 } },
		},
	},
	{
		name = "Gravel tyres",
		hint = "BCC's gravel tyres and steering, tarmac suspension",
		-- ACBW's Puma on tarmac (200 N/mm, 7900 / 9500 Ns/m, bars 10 / 14 N/mm), made to lean and bounce the same here:
		-- x 1245 / 1260 for the weight and x 0.5 / 0.65 for the gravity, and the dampers x the root of the second
		changes = {
			tyre = "GravelTyreRwd",
			lowered = 0.025,
			-- The gravel handling's own steering: a share of the lock is lost with speed, and no drift help
			steerLock = math.rad(31),
			lockLostPerSpeed = 0.0061,
			lockLostMax = 0.4,
			steerSlip = math.rad(90), -- so wide that this limit never counts
			steerBend = 0,
			selfSteer = 0.015,
			driftHelp = 0,
			steerPressRate = 4,
			steerReleaseRate = 6,
			front = { springRate = 152000, bumpDamping = 6850, reboundDamping = 8230, antiRollBar = 7600, bumpTravel = 0.06, droopTravel = 0.05, brakeTorque = 1090 },
			rear = { springRate = 152000, bumpDamping = 6850, reboundDamping = 8230, antiRollBar = 10600, bumpTravel = 0.06, droopTravel = 0.064, brakeTorque = 720 },
		},
	},
	{
		name = "Gravel + help",
		hint = "the same tyres, easier to hold",
		-- Same tyres. Steering limited to what the front tyres can use, drift help, a calmer tail (softer rear end, more front
		-- bar) and less rear brake. Found with the robot drivers: they cannot hold "Gravel tyres", and they can hold this
		changes = {
			tyre = "GravelTyreRwd",
			lowered = 0.025,
			steerSlip = math.rad(8),
			front = { springRate = 152000, bumpDamping = 6850, reboundDamping = 8230, antiRollBar = 34600, bumpTravel = 0.06, droopTravel = 0.05, brakeTorque = 1090 },
			rear = { springRate = 115000, bumpDamping = 6850, reboundDamping = 8230, antiRollBar = 0, bumpTravel = 0.06, droopTravel = 0.064, brakeTorque = 230 },
		},
	},
	{ name = "Tarmac tyres", hint = "how it was before", changes = {} },
} :: { Setup }
