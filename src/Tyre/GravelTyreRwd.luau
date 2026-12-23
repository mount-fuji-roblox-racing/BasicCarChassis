-- THE GRAVEL TYRE FOR REAR WHEEL DRIVE CARS. Its rear tyres have the rubber of the front ones (owner's rule, 28 Nov 2026).
-- With GravelTyre's own rear tyres all the power goes through two tyres that grip less, and the car spins at full throttle.
-- To change the grip itself, go to GravelTyre: this one follows.
local Types = require("../Types")
local GravelTyre = require("./GravelTyre")

return function(isFront: boolean): Types.Tyre
	local tyre = GravelTyre(isFront) :: any
	if not isFront then
		local front = (GravelTyre(true) :: any).axle
		-- How it builds up and slides sideways stays that of a rear tyre
		tyre.axle.rubber, tyre.axle.parts = front.rubber, front.parts
	end
	return tyre
end
