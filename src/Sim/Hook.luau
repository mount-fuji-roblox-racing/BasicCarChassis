-- A WHEEL IN A GUTTER. The side of the gutter stops the tyre from sliding out, so the car can take the bend faster than its
-- tyres alone could. Nothing here speeds the car up: it is one more thing that pushes on a wheel, sideways.
--
-- The tyre's side wall is a stiff spring against the gutter's wall. It only pushes, never pulls. Asked for more than it can
-- hold (settings.gutterHold), the wheel slides over the edge and is out: that is the risk.
local Types = require("../Types")
local Body = require("./Body")
local Wheel = require("./Wheel")

local Hook = {}

local HALF = 0.1075 -- m, half of a 215 tyre
local STIFF, DAMP = 250000, 9000 -- N/m and N s/m, sideways, of a tyre against a wall
local SETTLE = 0.5 -- m/s. A tyre that drops in half over the edge is eased in this fast, not thrown
local TOUCHES = 0.04 -- m above its lowest point, where the tyre meets the wall
-- FEEL: how high the wall pushes, from the road (0) to the car's middle (1). On a real car it pushes at the road, which leans
-- the car out and lifts the inside wheels out of the gutter just when they should hold. This car is tall and grips a lot, so
-- at 0 the gutter lets go almost at once
local LEVEL = 0.95
local ENOUGH = 0.04 -- m that the tyre must be below the edge for the full hold

export type Hook = { push: Body.Push, along: Body.Push?, deep: number, most: number, room: number }

-- The walls beside this wheel, for one slice. `wheel.hooks` remembers how hard each one pushes
function Hook.find(body: Body.Body, wheel: Wheel.Wheel, grip: Wheel.Grip?, contact: Types.Contact?, hold: number): { Hook }
	local found = {}
	local walls = if contact then contact.walls else nil
	if not contact or not walls then
		table.clear(wheel.hooks)
		return found
	end
	local normal = body.cframe:VectorToObjectSpace(contact.normal)
	local centre, radius = wheel.model.centre, wheel.model.radius
	local floor = (centre - body.cframe:PointToObjectSpace(contact.point)):Dot(normal) / math.max(normal.Y, 0.3)
	-- How far it hangs below the edge. A wheel with no weight on it still catches, as long as it hangs in the gutter
	local bottom = math.min(floor, radius + wheel.axle.droopTravel)
	for index, wall in walls do
		local below = wall.height - (floor - bottom)
		if below <= 0 then
			wheel.hooks[index] = nil
			continue
		end
		local away = body.cframe:VectorToObjectSpace(wall.away)
		local at = Vector3.new(centre.X, centre.Y - bottom + math.min(TOUCHES, below), centre.Z)
		local gap = (body.cframe * at - wall.point):Dot(wall.away)
		local memory = wheel.hooks[index]
		if not memory then
			memory = { force = 0, room = math.clamp(gap, 0, HALF) }
			wheel.hooks[index] = memory
		end
		memory.room = math.min(HALF, math.max(memory.room + SETTLE * body.slice, gap))
		table.insert(found, {
			push = Body.push(body, Vector3.new(at.X, at.Y * (1 - LEVEL), at.Z), away),
			along = if grip then grip.along else nil,
			deep = memory.room - gap,
			most = hold * wheel.restLoad * math.min(below / ENOUGH, 1),
			memory = memory,
		} :: any)
	end
	return found
end

-- Start a slice from the last one's push
function Hook.carryOn(body: Body.Body, hook: any)
	Body.apply(body, hook.push, hook.memory.force)
end

-- Like the spring: the force at the END of the slice, so that a stiff wall does not shake
function Hook.solve(body: Body.Body, hook: any)
	local slice, memory = body.slice, hook.memory
	local closing = -Body.speedAlong(body, hook.push)
	local hard = STIFF * slice + DAMP
	local softness = hard * slice * hook.push.give
	local wanted = if hook.deep + closing * slice > 0 then STIFF * hook.deep + hard * closing else -math.huge
	local force = if wanted == -math.huge then 0 else math.clamp((wanted + softness * memory.force) / (1 + softness), 0, hook.most)
	Body.apply(body, hook.push, force - memory.force)
	memory.force = force
end

-- Rubbing along the concrete costs a little speed. Returns N forwards
function Hook.rub(body: Body.Body, hook: any, scrub: number): number
	if not hook.along then
		return 0
	end
	local speed = Body.speedAlong(body, hook.along)
	return -math.clamp(speed, -1, 1) * scrub * hook.memory.force
end

return Hook
