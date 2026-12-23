-- WHAT IS UNDER EACH WHEEL? One ray per wheel, from its top, down the car. In a gutter two more, to its walls. On the road a few more
-- beside each wheel: is there a gutter that it could drop into?
--
-- A gutter is any part with the attribute Gutter: how deep it is, in metres. Its walls are any parts beside it.
local Types = require("./Types")
local Units = require("./Sim/Units")

local FindRoad = {}

local RAY = 1.7 -- m, from the top of the wheel. Longer than it can hang, so a landing is seen a frame early
local STEEPEST = math.cos(math.rad(60)) -- a steeper hit is the side of a kerb
local ASIDE = 0.5 -- m to each side, to look for a gutter's walls
local BESIDE = { 0.3, 0.65, 1, 1.35, 1.7, 2.05 } -- m out from the wheel, where it looks for a gutter
local UPRIGHT = 0.4 -- a wall's normal leans up less than this

-- cframe: the car's middle, studs. Points come back in metres from the car's middle: far from the middle of the map,
-- positions get coarse
function FindRoad.all(cframe: CFrame, model: Types.ModelData, rays: RaycastParams): Types.Contacts
	local contacts: Types.Contacts = {}
	for name, wheel in model.wheels do
		local top = cframe * Units.toStuds(wheel.centre + Vector3.new(0, wheel.radius, 0))
		local hit = workspace:Raycast(top, -cframe.UpVector * Units.toStuds(RAY), rays)
		if not hit then
			continue
		end
		local contact: Types.Contact = {
			point = Units.toMetres(hit.Position - cframe.Position),
			normal = if hit.Normal.Y < STEEPEST then Vector3.yAxis else hit.Normal,
			material = hit.Material.Name,
		}
		local depth = hit.Instance and hit.Instance:GetAttribute("Gutter")
		if depth then
			local from = hit.Position + hit.Normal * Units.toStuds(math.min(0.04, depth / 2))
			local across = (cframe.RightVector - hit.Normal * cframe.RightVector:Dot(hit.Normal)).Unit
			local walls = {}
			for index, way in { left = -1, right = 1 } do
				local wall = workspace:Raycast(from, across * way * Units.toStuds(ASIDE), rays)
				if wall and math.abs(wall.Normal:Dot(hit.Normal)) < UPRIGHT then
					walls[index] = { point = Units.toMetres(wall.Position - cframe.Position), away = wall.Normal, height = depth }
				end
			end
			contact.walls = walls
		else
			local out = cframe.RightVector * math.sign(wheel.centre.X)
			for _, away in BESIDE do
				local floor = workspace:Raycast(top + out * Units.toStuds(away), -cframe.UpVector * Units.toStuds(RAY), rays)
				local deep = floor and floor.Instance and floor.Instance:GetAttribute("Gutter")
				if floor and deep then
					local from = floor.Position + floor.Normal * Units.toStuds(math.min(0.04, deep / 2))
					local wall = workspace:Raycast(from, -out * Units.toStuds(ASIDE), rays)
					if wall and math.abs(wall.Normal:Dot(floor.Normal)) < UPRIGHT then
						contact.beside = { point = Units.toMetres(wall.Position - cframe.Position), away = wall.Normal, height = deep }
					end
					break
				end
			end
		end
		contacts[name] = contact
	end
	return contacts
end

return FindRoad
