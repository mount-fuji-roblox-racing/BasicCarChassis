-- Shared by the tests: the coupe on flat ground, on a slope, or on a road that the caller brings, with nothing of Roblox.
-- The game's tests use this file too.
local Types = require("../src/Types")
local Car = require("../src/Sim/Car")
local Coupe = require("../src/Cars/Coupe") :: any

local world = {}
world.WHEELBASE, world.TRACK, world.REAR_TRACK, world.RADIUS, world.MIDDLE = 2.57, 1.52, 1.54, 0.3127, 0.7
world.GRAVITY = 196.2 * 0.266 * 0.5
local PHYSICS = 240

local STANDARD = {
	LowerInnerFront = Vector3.new(-1.7712, -0.4167, -0.4167), LowerInnerRear = Vector3.new(-1.7712, -0.4167, 0.4167),
	LowerOuter = Vector3.new(-0.4177, -0.4167, 0), UpperInnerFront = Vector3.new(-1.3543, 0.6249, -0.4167),
	UpperInnerRear = Vector3.new(-1.3543, 0.6249, 0.4167), UpperOuter = Vector3.new(-0.4166, 0.625, 0),
}

local function copy(from: any): any
	local new = {}
	for key, value in from do
		new[key] = if type(value) == "table" then copy(value) else value
	end
	return new
end

local World = {}
World.__index = World

function world.near(got: number, want: number, within: number, what: string?)
	if not (math.abs(got - want) <= within) then
		error(`{what or "value"}: got {got}, want {want} within {within}`, 2)
	end
end

-- kmh: rolling forwards. slope: deg. across: pointing along the slope. height: m above the road.
-- line, along, roads: on that road. roads is the module that knows it (RoadLine in GameBrain). The car itself never needs it
function world.new(o: any): any
	local settings = copy(o.settings or Coupe)
	for key, value in o.setup or {} do
		if type(value) == "table" and type(settings[key]) == "table" then
			for name, number in value do settings[key][name] = number end
		else
			settings[key] = value
		end
	end
	if o.change then
		o.change(settings)
	end
	local wheels: any = {}
	for name, at in { FL = { -1, -1 }, FR = { 1, -1 }, RL = { -1, 1 }, RR = { 1, 1 } } do
		local centre = Vector3.new(at[1] * (if at[2] < 0 then world.TRACK else world.REAR_TRACK) / 2, world.RADIUS - world.MIDDLE, (at[2] / 2 + settings.frontWeight - 0.5) * world.WHEELBASE)
		local points = {}
		for point, from in STANDARD do
			points[point] = centre + from * Vector3.new(at[1], 1, 1) * world.RADIUS
		end
		wheels[name] = { centre = centre, radius = world.RADIUS, points = points }
	end
	local model = { wheels = wheels }
	local tilt = CFrame.Angles(-math.rad(o.slope or 0), 0, 0)
	local cframe = tilt * CFrame.Angles(0, if o.across then math.pi / 2 else 0, 0) * CFrame.new(0, world.MIDDLE + (o.height or 0), 0)
	if o.line then
		local place = o.roads.at(o.line, o.along or 0)
		local up = place.right:Cross(place.forward)
		cframe = CFrame.fromMatrix(place.position + up * world.MIDDLE, place.right, up)
	end
	return setmetatable({
		settings = settings, model = model, car = Car.new(settings, model, o.tyre or require("../src/Tyre/" .. settings.tyre)), line = o.line, roads = o.roads, gutter = o.gutter,
		normal = tilt.UpVector, start = cframe, near = {}, result = nil :: any,
		body = { cframe = cframe, velocity = cframe.LookVector * ((o.kmh or 0) / 3.6), spin = Vector3.zero, gravity = world.GRAVITY },
	}, World)
end

function World:contacts(): Types.Contacts
	local cframe, contacts = self.body.cframe, {}
	for name, wheel in self.model.wheels do
		local from = cframe * (wheel.centre + Vector3.new(0, wheel.radius, 0))
		local normal, through = self.normal, Vector3.zero
		if self.line then
			local along, _, index = self.roads.find(self.line, from, self.near[name])
			self.near[name] = index
			local place = self.roads.at(self.line, along)
			normal, through = place.right:Cross(place.forward), place.position
		end
		local walls, beside
		if self.gutter then -- (line, along, side) -> how deep the ground is there, and its walls
			local along, side = self.roads.find(self.line, from, self.near[name])
			local depth
			depth, walls, beside = self.gutter(self.line, along, side, wheel.centre.X)
			through -= normal * depth
		end
		local facing = cframe.UpVector:Dot(normal)
		local length = (from - through):Dot(normal) / facing
		if facing > 0.01 and length >= 0 and length < 1.7 then
			contacts[name] = { point = from - cframe.UpVector * length, normal = normal, material = "Asphalt", walls = walls, beside = beside }
		end
	end
	return contacts
end

function World:move(result: any, dt: number)
	local body, settings = self.body, self.settings
	local steps = math.max(1, math.round(dt * PHYSICS))
	local step = dt / steps
	for _ = 1, steps do
		body.velocity += (result.force / settings.mass - Vector3.new(0, body.gravity, 0)) * step
		body.spin += body.cframe:VectorToWorldSpace(body.cframe:VectorToObjectSpace(result.torque) / settings.inertia) * step
		local turn, rotation = body.spin.Magnitude * step, body.cframe.Rotation
		if turn > 0 then
			rotation = CFrame.fromAxisAngle(body.spin.Unit, turn) * rotation
		end
		body.cframe = CFrame.new(body.cframe.Position + body.velocity * step) * rotation
	end
	body.cframe = body.cframe:Orthonormalize()
end

function World:step(inputs: any, fps: number)
	inputs.reverse = inputs.reverse or false
	inputs.handbrake, inputs.brake = inputs.handbrake or false, inputs.brake or 0
	self.result = Car.step(self.car, self.body, inputs, self:contacts(), 1 / fps)
	self:move(self.result, 1 / fps)
end

-- Returns the most it slid, deg
function World:run(seconds: number, inputs: any, fps: number?): number
	local rate, most = fps or 60, 0
	for _ = 1, math.round(seconds * rate) do
		self:step(inputs, rate)
		most = math.max(most, math.abs(self:slip()))
	end
	return most
end

function World:kmh(): number
	return self.body.velocity.Magnitude * 3.6
end

-- Degrees turned to the right since the start
function World:heading(): number
	local look = self.start:VectorToObjectSpace(self.body.cframe.LookVector)
	return math.deg(math.atan2(look.X, -look.Z))
end

-- Degrees between where the car points and where it goes. Going to the right of the nose is +
function World:slip(): number
	local going = self.body.cframe:VectorToObjectSpace(self.body.velocity)
	return if going.Magnitude < 1 then 0 else math.deg(math.atan2(going.X, -going.Z))
end

return world
