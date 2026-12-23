-- METRES AND STUDS. The physics thinks in metres and newtons, Roblox in studs. Only this file translates.
-- Studs and Roblox mass to SI, in this one place.
-- Source: docs/reference/physics-formulas.md, 1
local Units = {}

Units.STUD = 0.266 -- metres in one stud

-- Studs to metres. For a number or a Vector3
function Units.toMetres(studs: any): any
	return studs * Units.STUD
end

-- Metres to studs. For a number or a Vector3
function Units.toStuds(metres: any): any
	return metres / Units.STUD
end

-- Newtons on the simulated car -> the Roblox force that speeds up the root part just as much.
-- The root part's mass is in Roblox's own unit, so scale by mass, then metres to studs.
function Units.robloxForce(force: Vector3, simMass: number, robloxMass: number): Vector3
	return force * (robloxMass / simMass / Units.STUD)
end

-- Newton metres -> Roblox torque. Inertia is mass x length squared and the root part has the
-- same shape as the simulated box, so this divides by the stud size twice.
function Units.robloxTorque(torque: Vector3, simMass: number, robloxMass: number): Vector3
	return torque * (robloxMass / simMass / Units.STUD ^ 2)
end

return Units
