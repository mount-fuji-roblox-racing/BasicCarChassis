-- THE SETUPS THAT ARE WRITTEN DOWN HERE. "Tarmac drift" is the one the game uses, and the one you start with.
-- It is the car's own settings (Cars/Coupe) with the numbers below put over them.
-- `tyre` is a file in Tyre, and `tyreNumbers` goes over the numbers in it.
-- Developers save their own in the debug menu: those are not here, but in Tuning.saved. "next setup" switches to the next one.

-- values: only a saved setup has them. The numbers as the debug menu shows them, by the id of their row (Tuning)
export type Setup = { name: string, hint: string, changes: { [string]: any }, values: { [string]: number }? }

return {
	{
		name = "Tarmac drift",
		hint = "found by the owner: less grip, looser tail",
		-- Tuned while driving, 22 Dec 2026, from the car's own settings
		changes = {
			grip = 0.8,
			tyreNumbers = { rear = { side = 0.88, sideFast = 1, powerLoss = 1 } },
		},
	},
} :: { Setup }
