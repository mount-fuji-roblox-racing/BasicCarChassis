-- TURNS A REAL CAR'S FIGURES INTO A FULL SETTINGS TABLE. Every file in Cars, except Coupe, calls this.
-- The coupe is the car that was tuned by driving. Another car gets the coupe's springs, dampers, bars and brakes made as much
-- stronger as its axles are heavier, so it leans, stops and lets go in the same way. What makes it feel different is its own
-- weight, balance, size, power, gears and driven wheels. Change the coupe, and all cars follow.
local Coupe = require("./Cars/Coupe")

local CarSpecs = {}

local COUPE_RADIUS = 0.3128 -- m, its tyres
local HEIGHT = 1.06 -- m, of the solid box that stands for the car. The same for all: it keeps the centre of mass 0.7 m up
local FLYWHEEL_LIKE = 205 -- Nm, the torque that the coupe's flywheel belongs to

-- How hard a gutter's wall holds this car, times a wheel's parked weight. Three steps and nothing between (owner's rule), after who drives
-- the car in Initial D and MF Ghost. MASTER: the 86s, and the blue Impreza that is kept for a boss (GC8B), not the one that people drive (GC8). SOME: the other mountain racers of
-- Initial D. LITTLE: the modern machines, which live on grip and power
CarSpecs.GUTTER = { MASTER = 6, SOME = 1, LITTLE = 0.5 }

export type Specs = {
	mass: number, frontWeight: number, length: number, width: number, tyreRadius: number,
	power: number, peakTorque: number, fullTorqueRpm: number, idle: number, redline: number,
	aspiration: string?, boostBar: number?, spoolRpm: number?,
	gears: { number }, finalDrive: number, shiftTime: number, frontDrive: number, dragArea: number,
	gutter: string, -- a key of GUTTER
	own: any?, -- what this car has different from "Tarmac drift", written like `changes` in Setups
}

-- load: how much heavier this axle is than the coupe's
local function axle(from: any, load: number, radius: number, share: number): any
	local new = table.clone(from)
	for _, key in { "springRate", "bumpDamping", "reboundDamping", "antiRollBar" } do
		new[key] = from[key] * load
	end
	new.brakeTorque, new.handbrakeTorque = from.brakeTorque * load * radius, from.handbrakeTorque * load * radius
	new.driveShare = share
	return new
end

function CarSpecs.make(specs: Specs): any
	local new: any = table.clone(Coupe)
	local mass, width, length = specs.mass, specs.width, specs.length
	local heavier, radius = mass / Coupe.mass, specs.tyreRadius / COUPE_RADIUS
	new.mass, new.frontWeight = mass, specs.frontWeight
	new.inertia = Vector3.new(HEIGHT ^ 2 + length ^ 2, width ^ 2 + length ^ 2, width ^ 2 + HEIGHT ^ 2) * (mass / 12)
	new.front = axle(Coupe.front, heavier * specs.frontWeight / Coupe.frontWeight, radius, specs.frontDrive)
	new.rear = axle(Coupe.rear, heavier * (1 - specs.frontWeight) / (1 - Coupe.frontWeight), radius, 1 - specs.frontDrive)
	for _, key in { "power", "peakTorque", "fullTorqueRpm", "idle", "redline", "gears", "finalDrive", "shiftTime", "dragArea" } do
		new[key] = (specs :: any)[key]
	end
	new.gutterHold = assert(CarSpecs.GUTTER[specs.gutter], "how well does it take a gutter? MASTER, SOME or LITTLE")
	new.own = specs.own
	new.aspiration = specs.aspiration or "None"
	new.boostBar, new.spoolRpm = specs.boostBar or Coupe.boostBar, specs.spoolRpm or Coupe.spoolRpm
	local bigger = specs.peakTorque / FLYWHEEL_LIKE
	new.engineBraking, new.flywheel = Coupe.engineBraking * bigger, Coupe.flywheel * bigger
	return new
end

return CarSpecs
