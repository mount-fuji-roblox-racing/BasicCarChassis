-- THE BOX THAT GETS PUSHED. Pure maths, used by Solver: push a heavy box here, in this direction, and see how it moves and
-- turns. You do not need it to tune the car.
-- The car's body while the solver works on it: one solid box that the wheels push.
-- All in the car's own directions: X right, Y up, Z back. Not modelled: gyroscopic effects.
local Types = require("../Types")

local Body = {}

export type Body = {
	settings: Types.Settings,
	cframe: CFrame,
	velocity: Vector3, -- m/s
	spin: Vector3, -- rad/s
	slice: number, -- s
}

-- One direction in which a wheel can push the body
export type Push = {
	direction: Vector3,
	lever: Vector3, -- its turning effect: position x direction, m
	turn: Vector3, -- spin gained per N s
	give: number, -- speed gained along the direction, there, per N s
}

function Body.new(settings: Types.Settings, state: Types.BodyState, slice: number): Body
	return {
		settings = settings,
		cframe = state.cframe,
		velocity = state.cframe:VectorToObjectSpace(state.velocity),
		spin = state.cframe:VectorToObjectSpace(state.spin),
		slice = slice,
	}
end

function Body.push(body: Body, position: Vector3, direction: Vector3): Push
	local lever = position:Cross(direction)
	local turn = lever / body.settings.inertia
	return { direction = direction, lever = lever, turn = turn, give = 1 / body.settings.mass + lever:Dot(turn) }
end

-- m/s the body moves along a push, at the place it pushes
function Body.speedAlong(body: Body, push: Push): number
	return body.velocity:Dot(push.direction) + body.spin:Dot(push.lever)
end

-- Push with this many newtons for one slice
function Body.apply(body: Body, push: Push, newtons: number)
	local impulse = newtons * body.slice
	body.velocity += push.direction * (impulse / body.settings.mass)
	body.spin += push.turn * impulse
end

-- Move on by one slice, and look along the car's new directions
function Body.advance(body: Body)
	local moved = body.cframe + body.cframe:VectorToWorldSpace(body.velocity * body.slice)
	local angle = body.spin.Magnitude * body.slice
	local turn = if angle > 0 then CFrame.fromAxisAngle(body.spin.Unit, angle) else CFrame.new()
	body.cframe = moved * turn
	body.velocity = turn:VectorToObjectSpace(body.velocity)
end

return Body
