-- HOW MUCH GRIP THERE IS. Change this for how slippery the car is and how it slides.
-- The solver asks: this tyre, pressed this hard, sliding this much, how hard can it push? It answers forwards and sideways.
--
-- The gravel handling from BCC: ACBW's Puma on Medium gravel tyres, fresh for ever. The same on every road, so here also on tarmac.
-- Every number is FEEL: tuned by the owner on the ACBW Puma up to 21 Dec 2026. For rear wheel drive: GravelTyreRwd.
local Types = require("../Types")

-- ===== NUMBERS TO TUNE =====
-- More grip everywhere: raise "rubber" of both. Tail slides more: lower REAR's "rubber" or "side"
type Axle = { rubber: number, parts: number, side: number, sideFast: number, peak: number, deep: number, brakeShare: number }

-- rubber: grip of the tyre alone. parts: how much of it counts against 1 part of road, as Roblox mixes them.
-- side: sideways grip, of the forward grip. peak: deg of slip where it is all there. deep: what a 40 deg slide makes of it.
-- brakeShare: of the side grip that full braking takes away
local FRONT: Axle = { rubber = 0.727, parts = 2, side = 1.1, sideFast = 1.1, peak = 12, deep = 1, brakeShare = 0.6 }
local REAR: Axle = { rubber = 0.556, parts = 2.5, side = 0.82, sideFast = 0.9, peak = 6, deep = 1.4, brakeShare = 0 }
-- The same for all four
local SHARED = {
	road = 0.4, -- grip of pebble
	locked = 0.2, -- of the rubber's grip that is left when the wheel locks
	spinning = 0.72, -- when it spins
	sliding = 0.86, -- when it slides far sideways
	loadLoss = 0.2, -- a tyre with twice its load grips 2 ^ -0.2 = 0.87 as well per newton
	fastFrom = 17.6, -- m/s: from here to fastTo, side grip goes from `side` to `sideFast`
	fastTo = 34.8,
}

-- ===== THE ANSWER =====
-- 0 below `from`, 1 above `to`, smooth between
local function ease(from: number, to: number, x: number): number
	local t = math.clamp((x - from) / math.max(to - from, 0.001), 0, 1)
	return t * t * (3 - 2 * t)
end

local GravelTyre = {}
GravelTyre.__index = GravelTyre

function GravelTyre.limits(
	self: any,
	load: number,
	restLoad: number,
	slipAngle: number,
	slipRatio: number,
	_camber: number,
	speed: number
): (number, number)
	local axle: Axle, shared, angle = self.axle, self.shared, math.deg(slipAngle)
	-- Rubber that locks, spins or slides sideways grips less
	local locked = 1 - (1 - shared.locked) * (1 - ease(-0.977, -0.893, slipRatio))
	local spinning = 1 - (1 - shared.spinning) * ease(0.09, 0.33, slipRatio)
	local rolling = ease(1.5, 4.5, speed) -- m/s. Slip means nothing at walking pace: there the tyre just holds
	local sliding = 1 - (1 - shared.sliding) * ease(9, 28, angle) * rolling
	local rubber = axle.rubber * math.min(locked, spinning) * sliding
	local grip = (rubber * axle.parts + shared.road) / (axle.parts + 1)
	grip *= math.clamp((load / restLoad) ^ -shared.loadLoss, 0.5, 1.6)

	-- Side grip builds with the slip angle, then stays (front) or gains (rear), which is why slides can be saved
	local x = angle / axle.peak
	local curve = if x < 1 then x + 0.5 * x * (1 - x) else 1 + (axle.deep - 1) * ease(axle.peak, 40, angle)
	local side = axle.side + (axle.sideFast - axle.side) * ease(shared.fastFrom, shared.fastTo, speed)
	side *= 1 + (curve - 1) * rolling
	side *= 1 - axle.brakeShare * ease(0, 0.1, -slipRatio)
	return grip * load, grip * load * side
end

return function(isFront: boolean): Types.Tyre
	return setmetatable({ axle = table.clone(if isFront then FRONT else REAR), shared = table.clone(SHARED) }, GravelTyre) :: any
end
