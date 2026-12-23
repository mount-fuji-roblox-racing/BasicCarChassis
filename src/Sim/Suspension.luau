-- ONE WHEEL'S SPRING. The further it is pressed in, the harder it pushes back. The damper stops it from bouncing, the
-- anti-roll bar stops the car from leaning, and the bump stop catches hard landings.
-- Springs, dampers, anti-roll bars and bump stops: how hard one wheel is pushed at the road.
-- Source: docs/reference/physics-formulas.md, 2 and 3
local Types = require("../Types")

local Suspension = {}

local BUMP_STOP = 20 -- FEEL: times the spring rate, on top of the spring

-- F = rest load + k x travel + c x speed + bar x (this travel - the other side's travel)
-- restLoad N, travel m (up is positive), speed m/s (positive when compressing).
-- motionRatio is spring movement per wheel movement. A spring works through it twice, once for how far it moves
-- and once for its leverage, so rates at the wheel are the spring's x ratio squared. The bump stop and the bar are
-- given at the wheel. Returns N, and the N/m and N s/m that the solver needs
function Suspension.force(
	axle: Types.Axle,
	restLoad: number,
	travel: number,
	speed: number,
	otherTravel: number,
	motionRatio: number
): (number, number, number)
	local leverage = motionRatio * motionRatio
	local stiffness = axle.springRate * leverage
	local damping = (if speed > 0 then axle.bumpDamping else axle.reboundDamping) * leverage
	local force = restLoad + stiffness * travel + damping * speed + axle.antiRollBar * (travel - otherTravel)
	if travel > axle.bumpTravel then
		local stop = BUMP_STOP * axle.springRate
		force += stop * (travel - axle.bumpTravel)
		stiffness += stop
	end
	return force, stiffness, damping
end

return Suspension
