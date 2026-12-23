-- MEASURES THE CAR MODEL, once, when someone gets in: where are the wheels, how big are they, where are the arms?
-- So you can move a wheel in Studio and the physics follows by itself.
--
-- Car model -> numbers for Sim. Reads Wheels, Suspension, Floor and Settings, and nothing else in the car.
-- Model layout: docs/reference/car-model-tree.md. The wheels must stand where they were modelled: that is level.
local Types = require("./Types")
local Units = require("./Sim/Units")

local ReadModel = {}

local WHEELS: { Types.WheelName } = { "FL", "FR", "RL", "RR" }

-- Standard arms, for a wheel without its own. In wheel radii from the wheel's centre: outward, up, back
local STANDARD = {
	LowerInnerFront = Vector3.new(-1.7712, -0.4167, -0.4167),
	LowerInnerRear = Vector3.new(-1.7712, -0.4167, 0.4167),
	LowerOuter = Vector3.new(-0.4177, -0.4167, 0),
	UpperInnerFront = Vector3.new(-1.3543, 0.6249, -0.4167),
	UpperInnerRear = Vector3.new(-1.3543, 0.6249, 0.4167),
	UpperOuter = Vector3.new(-0.4166, 0.625, 0),
}

-- The tyre is the part called Wheel or, without one, the biggest part that spins. Its middle and its radius, studs
function ReadModel.tyre(car: Model, name: string): (Vector3, number)
	local middle, diameter = nil, 0
	local spins = (car :: any).Wheels[name].Spins
	local wheel = spins:FindFirstChild("Wheel")
	for _, part in if wheel then { wheel } else spins:GetDescendants() do
		local size = if part:IsA("BasePart") then math.max(part.Size.X, part.Size.Y, part.Size.Z) else 0
		if size > diameter then
			middle, diameter = part.CFrame.Position, size
		end
	end
	assert(middle, `{car.Name}: Wheels.{name}.Spins has no parts`)
	return middle, diameter / 2
end

-- The simulated box, in studs: where it is and how big. It has the size that gives the car's inertia, points the way
-- the wheels do, and sits on Floor, between the wheels. Its middle is the centre of mass.
function ReadModel.box(car: Model): (CFrame, Vector3)
	local settings: Types.Settings = require((car :: any).Settings)
	local fl, fr, rl, rr =
		ReadModel.tyre(car, "FL"), ReadModel.tyre(car, "FR"), ReadModel.tyre(car, "RL"), (ReadModel.tyre(car, "RR"))
	local right = (fr + rr - fl - rl).Unit
	local up = right:Cross(fl + fr - rl - rr).Unit
	-- Solid box: Ix = m/12 x (height^2 + length^2), and so on. Solved for the three sides
	local i, scale = settings.inertia, 6 / settings.mass
	local x, y, z = scale * (i.Y + i.Z - i.X), scale * (i.X + i.Z - i.Y), scale * (i.X + i.Y - i.Z)
	local size = Units.toStuds(Vector3.new(math.sqrt(x), math.sqrt(y), math.sqrt(z)))
	local middle = (fl + fr + rl + rr) / 4
	-- The centre of mass is nearer the axle that carries more
	middle += (fl + fr - rl - rr) / 2 * (settings.frontWeight - 0.5)
	local floor = ((car :: any).Floor.CFrame.Position - middle):Dot(up)
	return CFrame.fromMatrix(middle + up * (floor + size.Y / 2), right, up), size
end

-- The first arm point a wheel lacks, if any. A strut takes the place of the upper arm
local function missing(points: Types.Points): string?
	for name in STANDARD do
		if not points[name] and not (points.StrutTop and string.find(name, "Upper")) then
			return name
		end
	end
	return nil
end

-- Each driver changes only their own car's numbers
local function copy(from: any): any
	local new = {}
	for key, value in from do
		new[key] = if type(value) == "table" then copy(value) else value
	end
	return new
end

function ReadModel.read(car: Model): (Types.Settings, Types.ModelData)
	local box = ReadModel.box(car)
	local model: Types.ModelData = { wheels = {} }
	local filled = {}
	for _, name in WHEELS do
		local middle, studs = ReadModel.tyre(car, name)
		local centre, radius = Units.toMetres(box:PointToObjectSpace(middle)), Units.toMetres(studs)
		local points: Types.Points = {}
		for _, attachment in (car :: any).Suspension[name].Points:GetDescendants() do
			if attachment:IsA("Attachment") then
				points[attachment.Name] = Units.toMetres(box:PointToObjectSpace(attachment.WorldPosition))
			end
		end
		local lacks = missing(points)
		if lacks then
			table.insert(filled, `{name} has no {lacks}`)
			points = {}
			for point, from in STANDARD do
				points[point] = centre + from * Vector3.new(math.sign(centre.X), 1, 1) * radius
			end
		end
		model.wheels[name] = { centre = centre, radius = radius, points = points }
	end
	if #filled > 0 then
		warn(`{car.Name}: using the standard suspension points, because {table.concat(filled, ", ")}`)
	end
	return copy(require((car :: any).Settings)), model
end

return ReadModel
