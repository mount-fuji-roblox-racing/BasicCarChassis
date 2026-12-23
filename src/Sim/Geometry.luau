-- HOW THE SUSPENSION ARMS MOVE A WHEEL. Going up and down, a wheel also leans and moves in or out a little. This works that
-- out once per car, and then only looks it up. Real maths: skip it unless you change the arms.
--
-- Suspension points -> how a wheel moves. Worked out once per car, as a table over the wheel's travel.
--
-- The wheel, its hub and both ball joints are one stiff piece: the upright. At any moment each joint can move in one
-- direction only: a ball joint swings around its arm's hinge, a strut slides along itself. Those two directions decide how
-- the upright moves and turns. We follow it up and down from level in 5 mm steps.
-- Here X is outward, Y up and Z back, from the wheel's modelled centre.
local Types = require("../Types")

local Geometry = {}

local STEP = 0.005 -- m
local ROWS = 30 -- each side of level: 150 mm
local STEEPEST = 1.5 -- an arm further round than this (56 deg) counts as out of reach

export type Row = {
	camber: number, -- rad, negative: top leans in
	sideShift: number, -- m the wheel has moved outward
	motionRatio: number, -- m of spring per m of wheel
	sideSlope: number, -- m the tyre's contact moves outward per m up
	brakeSlope: number, -- m forward per m up, at the road. Brakes grip the upright
	driveSlope: number, -- the same at the wheel's centre. Drive comes through the shafts
}
export type Table = { [number]: Row } -- -ROWS to ROWS

local function perMetreUp(move: Vector3): Vector3
	return move / move.Y
end

-- Turning by a small angle around `pivot`, seen from the front, moves `point` this way per rad
local function around(pivot: Vector3, point: Vector3): Vector3
	return Vector3.new(pivot.Y - point.Y, point.X - pivot.X, 0)
end

local function cross(a: Vector3, b: Vector3): number
	return a.X * b.Y - a.Y * b.X
end

-- outward: -1 for left wheels, 1 for right
function Geometry.build(wheel: Types.WheelModel, outward: number): Table
	local at = {}
	for name, point in wheel.points do
		local from = point - wheel.centre
		at[name] = Vector3.new(from.X * outward, from.Y, from.Z)
	end
	local lowerHinge = at.LowerInnerRear - at.LowerInnerFront
	local upperHinge = if at.StrutTop then nil else at.UpperInnerRear - at.UpperInnerFront
	local springTop = at.StrutTop or at.SpringTop

	-- Everything that moves. `lean` is how far the upright has turned, rad
	local level: { [string]: any } = {
		lean = 0,
		lower = at.LowerOuter,
		upper = at.StrutTop or at.UpperOuter,
		centre = Vector3.zero,
		contact = Vector3.new(0, -wheel.radius, 0),
		spring = at.StrutBottom or at.SpringBottom or at.LowerOuter,
	}

	-- How all of that moves per metre the wheel goes up, and the table row for this place. nil: out of reach
	local function look(now): (any, Row?)
		local lower = perMetreUp(lowerHinge:Cross(now.lower - at.LowerInnerFront))
		local upper = perMetreUp(if upperHinge then upperHinge:Cross(now.upper - at.UpperInnerFront) else springTop - now.spring)
		if math.max(math.abs(lower.X), math.abs(upper.X)) > STEEPEST then
			return nil, nil
		end
		-- The upright turns just enough for its top to go the way the upper arm (or strut) lets it
		local turn = cross(upper, lower) / cross(around(now.lower, now.upper), upper)
		local function moves(point: Vector3): Vector3
			return Vector3.new(lower.X, 1, 0) + around(now.lower, point) * turn
		end
		local wheelUp = moves(now.centre).Y
		local springMove = moves(now.spring)
		if upperHinge then -- a wishbone's spring stands on the lower arm
			local reach = now.lower - at.LowerInnerFront
			springMove = lowerHinge:Cross(now.spring - at.LowerInnerFront) / lowerHinge:Cross(reach).Y
		end
		local function forwardAt(height: number): number
			return -lower.Z - (upper.Z - lower.Z) * (height - now.lower.Y) / (now.upper.Y - now.lower.Y)
		end
		local motion = {
			lean = turn / wheelUp,
			lower = moves(now.lower) / wheelUp,
			upper = if upperHinge then moves(now.upper) / wheelUp else Vector3.zero, -- StrutTop is part of the body
			centre = moves(now.centre) / wheelUp,
			contact = moves(now.contact) / wheelUp,
			spring = springMove / wheelUp,
		}
		return motion,
			{
				camber = -now.lean,
				sideShift = now.centre.X,
				motionRatio = if springTop then motion.spring:Dot((springTop - now.spring).Unit) else 1,
				sideSlope = motion.contact.X,
				brakeSlope = forwardAt(now.contact.Y),
				driveSlope = forwardAt(now.centre.Y),
			}
	end

	local function moved(now, motion, travel: number)
		local new = {}
		for name, value in now do
			new[name] = value + motion[name] * travel
		end
		return new
	end

	local rows: Table = {}
	for _, side in { -1, 1 } do
		local now, step = level, side * STEP
		for index = 0, ROWS do
			local motion, row = look(now)
			rows[side * index] = row or rows[side * (index - 1)] -- out of reach: stay at the last place
			local halfway = motion and look(moved(now, motion, step / 2))
			if halfway then
				now = moved(now, halfway, step)
			end
		end
	end
	return rows
end

-- Straight lines between rows. Past the ends it stays at the last one
function Geometry.at(rows: Table, travel: number): Row
	local place = math.clamp(travel / STEP, -ROWS, ROWS)
	local index = math.min(math.floor(place), ROWS - 1)
	local below, above = rows[index], rows[index + 1]
	local row: any = {}
	for name, value in below :: any do
		row[name] = value + ((above :: any)[name] - value) * (place - index)
	end
	return row
end

return Geometry
