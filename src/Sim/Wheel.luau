-- ONE WHEEL AND THE ROAD UNDER IT. Is it touching? How far is its spring pressed in? How much grip does it have?
-- One wheel, and its grip on the road.
local Types = require("../Types")
local Body = require("./Body")
local Geometry = require("./Geometry")

local Wheel = {}

local LEAST_UPRIGHT = 0.3 -- car's up . road's up. Below this (73 deg) the wheels do nothing
local SLOWEST = 1 -- m/s, so that slip ratio does not divide by zero

-- ===== THE WORDS =====
-- A wheel, and what it remembers between frames
export type Wheel = {
	name: Types.WheelName,
	model: Types.WheelModel,
	outward: number, -- -1 left, 1 right
	axle: Types.Axle,
	arms: Geometry.Table,
	tyre: Types.Tyre,
	other: Wheel, -- the wheel across the axle
	grip: number, -- times what the tyre gives
	sideGrip: number, -- and that, sideways
	restLoad: number, -- N, parked
	travel: number, -- m
	spin: number, -- rad/s, positive rolling forwards
	load: number, -- running totals: N, N, N, Nm. No load: in the air
	forward: number,
	side: number,
	braking: number,
	wanted: boolean?, -- a gutter on this side may take it
	hooks: { [string]: { force: number, room: number } }, -- the gutter walls it leans on: see Hook
	ignores: number, -- 0 to 1, how far the gutter has let go, because the driver steers away from it
	alone: number, -- s that it stays so
	rode: number, -- s in the gutter
	away: number, -- s that the driver has steered away from it
}

-- A wheel on the road, for one slice
export type Grip = {
	up: Body.Push,
	along: Body.Push,
	across: Body.Push,
	facing: number, -- car's up . road's up
	arms: Geometry.Row,
	forwardLimit: number, -- N per N of load
	sideLimit: number,
}

-- ===== GRIP: asks the tyre in the Tyre folder =====
-- How much grip the tyre has right now, in N per N of load: forwards, then sideways
local function askTyre(body: Body.Body, wheel: Wheel, along: Body.Push, across: Body.Push, camber: number, material: string)
	local forward, side = Body.speedAlong(body, along), Body.speedAlong(body, across)
	local slipAngle = math.atan2(math.abs(side), math.abs(forward))
	local slipRatio = (wheel.spin * wheel.model.radius - forward) / math.max(math.abs(forward), SLOWEST)
	local speed = math.sqrt(forward * forward + side * side)
	local load = math.max(wheel.load, 1)
	local pulling = math.min(math.abs(wheel.forward) / load, 1)
	local most, mostSide =
		wheel.tyre:limits(load, wheel.restLoad, slipAngle, slipRatio, camber, speed, material, body.slice, pulling)
	return most / load * wheel.grip, mostSide / load * wheel.grip * wheel.sideGrip
end

-- ===== TOUCHING THE ROAD =====
-- Find the road under a wheel, and the three ways it can push the car there. nil in the air
-- raised: 0 to 1, how far up from the road to the car's middle its sideways push works (Solver.tipping)
function Wheel.findRoad(body: Body.Body, wheel: Wheel, steer: number, contact: Types.Contact?, raised: number?): Grip?
	wheel.travel = -wheel.axle.droopTravel
	local normal = if contact then body.cframe:VectorToObjectSpace(contact.normal) else Vector3.zero
	if not contact or normal.Y < LEAST_UPRIGHT then
		return nil
	end
	-- The road is a flat plane for this frame. Down the car, from the wheel's centre to it
	local centre, radius = wheel.model.centre, wheel.model.radius
	local distance = (centre - body.cframe:PointToObjectSpace(contact.point)):Dot(normal) / normal.Y
	if radius - distance < wheel.travel then
		return nil
	end
	wheel.travel = radius - distance
	if wheel.load == 0 then
		wheel.load = wheel.restLoad -- just landed
	end

	local arms = Geometry.at(wheel.arms, wheel.travel)
	local position = centre + Vector3.new(wheel.outward * arms.sideShift, -distance, 0)
	local right = Vector3.new(math.sin(steer), 0, -math.cos(steer)):Cross(normal).Unit
	local pushedAt = position * Vector3.new(1, 1 - (raised or 0), 1)
	local along, across = Body.push(body, position, normal:Cross(right)), Body.push(body, pushedAt, right)
	local forwardLimit, sideLimit = askTyre(body, wheel, along, across, arms.camber, contact.material)
	return {
		up = Body.push(body, position, normal),
		along = along,
		across = across,
		facing = normal.Y,
		arms = arms,
		forwardLimit = forwardLimit,
		sideLimit = sideLimit,
	}
end

return Wheel
