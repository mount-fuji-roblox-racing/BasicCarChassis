-- HOW MUCH GRIP THERE IS ON TARMAC. Change this for how the car slides.
-- The solver asks: this tyre, pressed this hard, sliding this much, how hard can it push? It answers forwards and sideways.
--
-- Shape, from ACBW's tarmac tyre: grip builds up to a peak and then stays, it does not drop. So a slide can always be saved.
-- Ours on top of that: power takes side grip from the rear tyres (that is what starts a power slide), and a rear tyre that
-- is far sideways grips a little more again (that is what stops the slide from becoming a spin). Every number is FEEL.
local Types = require("../Types")

export type Axle = {
	grip: number, -- N per N of load, forwards. Raise both for more grip everywhere
	side: number, -- sideways grip, of the forward grip. Rear lower than front: the tail goes first
	sideFast: number, -- the same at 110 km/h and more. Rear higher than front: the tail stays put
	peak: number, -- deg of slip where it is all there. Lower: reacts sooner
	deep: number, -- what a 45 deg slide makes of it. Higher: harder to spin
	powerLoss: number, -- share of side grip that full power takes. Higher: easier power slides
	brakeLoss: number, -- the same for full braking. Lower: the car still turns while braking
}
local FRONT: Axle = { grip = 0.86, side = 1.0, sideFast = 1.0, peak = 7, deep = 0.95, powerLoss = 0, brakeLoss = 0.38 }
local REAR: Axle = { grip = 0.86, side = 0.97, sideFast = 1.22, peak = 6, deep = 1.5, powerLoss = 0.88, brakeLoss = 0 }

-- The same for all four
local SHARED = {
	locked = 0.6, -- of the grip that is left when the wheel locks
	spinning = 0.8, -- when it spins
	lockedSide = 0.55, -- of the side grip that a locked wheel keeps: the handbrake swings the car and does not spin it
	loadLoss = 0.12, -- twice the load gives 2 ^ -0.12 = 0.92 of the grip per newton
	-- m/s: loose when slow, planted when fast. In between, the rear tyres go from `side` to `sideFast`
	fastFrom = 12,
	fastTo = 30,
}
local SURFACES = { Grass = 0.6, LeafyGrass = 0.6, Ground = 0.65, Sand = 0.5, Rock = 0.8, Slate = 0.8, Blocks = 0.85 } -- everything else is 1

-- 0 below `from`, 1 above `to`, smooth between
local function ease(from: number, to: number, x: number): number
	local t = math.clamp((x - from) / math.max(to - from, 0.001), 0, 1)
	return t * t * (3 - 2 * t)
end

local TarmacTyre = {}
TarmacTyre.__index = TarmacTyre

function TarmacTyre.limits(
	self: any,
	load: number,
	restLoad: number,
	slipAngle: number,
	slipRatio: number,
	_camber: number,
	speed: number,
	material: string,
	_dt: number,
	pulling: number
): (number, number)
	local axle: Axle, shared, angle = self.axle, self.shared, math.deg(slipAngle)
	local rolling = ease(1.5, 4.5, speed) -- m/s. Slip means nothing at walking pace: there the tyre just holds
	local locked = 1 - ease(-0.95, -0.7, slipRatio) -- 0 rolling, 1 locked
	local spinning = ease(0.15, 0.6, slipRatio)

	local grip = axle.grip * (SURFACES[material] or 1)
	grip *= math.clamp((load / restLoad) ^ -shared.loadLoss, 0.6, 1.4)
	local forward = grip * math.min(1 - (1 - shared.locked) * locked, 1 - (1 - shared.spinning) * spinning)

	local x = angle / axle.peak
	local curve = if x < 1 then x + 0.5 * x * (1 - x) else 1 + (axle.deep - 1) * ease(axle.peak, 45, angle)
	local side = axle.side + (axle.sideFast - axle.side) * ease(shared.fastFrom, shared.fastTo, speed)
	side *= 1 + (curve - 1) * rolling
	-- What it uses forwards it cannot use sideways. In step with the throttle, so that the right foot sets the angle of the slide
	local used = math.min(pulling / math.max(grip, 0.01), 1)
	side *= 1 - (if slipRatio < 0 then axle.brakeLoss else axle.powerLoss) * used * rolling
	side *= 1 - (1 - shared.lockedSide) * locked * rolling
	return forward * load, grip * side * load
end

return function(isFront: boolean): Types.Tyre
	return setmetatable({ axle = table.clone(if isFront then FRONT else REAR), shared = table.clone(SHARED) }, TarmacTyre) :: any
end
