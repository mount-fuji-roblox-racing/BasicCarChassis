-- Every car in src/Cars has the numbers that the physics needs, and they are a road car's.
local fs = require("@lune/fs")
local W = require("./world")
local Coupe = require("../src/Cars/Coupe") :: any
local near = W.near

-- The cars ask Roblox for CarSpecs, because the game puts a copy of their file inside the car
local place: any = { Name = "CarSpecs" }
function place.GetService() return place end
function place.WaitForChild() return place end
local extra = { game = place, modules = { CarSpecs = require("../src/CarSpecs") } }

local cars: { [string]: any } = {}
for _, file in fs.readDir("src/Cars") do
	local name = string.gsub(file, "%.luau$", "")
	cars[name] = load(`src/Cars/{name}`, extra)
end

return {
	["every car has every number that the coupe has, of the same kind"] = function()
		for name, car in cars do
			local function look(from: any, to: any, path: string)
				for key, value in from do
					assert(type(to[key]) == type(value), `{name}: {path}{key} is {to[key]}`)
					if type(value) == "table" and key ~= "gears" then look(value, to[key], `{path}{key}.`) end
				end
			end
			look(Coupe, car, "")
		end
	end,
	["the numbers are those of a road car, and the gears get longer"] = function()
		local function between(value: number, least: number, most: number, what: string)
			assert(value >= least and value <= most, `{what} is {value}`)
		end
		for name, car in cars do
			between(car.mass, 800, 2000, `{name}: mass`)
			between(car.frontWeight, 0.35, 0.66, `{name}: weight on the front`)
			between(car.power / 745.7, 100, 650, `{name}: horsepower`)
			between(car.redline, car.fullTorqueRpm + 500, 11000, `{name}: redline`)
			near(car.front.driveShare + car.rear.driveShare, 1, 1e-9, `{name}: of the power`)
			for i = 2, #car.gears do
				assert(car.gears[i] < car.gears[i - 1], `{name}: gear {i} is shorter than gear {i - 1}`)
			end
		end
	end,
	["a car as heavy as the coupe gets the coupe's springs and brakes, a heavier one stronger ones"] = function()
		local CarSpecs = require("../src/CarSpecs") :: any
		local function make(mass: number): any
			return CarSpecs.make({
				gutter = "SOME",
				mass = mass, frontWeight = Coupe.frontWeight, length = 4.24, width = 1.775, tyreRadius = 0.3128, power = 147000, peakTorque = 205,
				fullTorqueRpm = 6000, idle = 800, redline = 7400, gears = { 3, 2, 1 }, finalDrive = 4, shiftTime = 0.1, frontDrive = 0, dragArea = 0.6,
			})
		end
		near(make(Coupe.mass).front.springRate, Coupe.front.springRate, 1e-6, "N/m")
		near(make(Coupe.mass * 1.5).rear.springRate, Coupe.rear.springRate * 1.5, 1e-6, "N/m")
		near(make(Coupe.mass * 1.5).front.brakeTorque, Coupe.front.brakeTorque * 1.5, 1e-6, "Nm")
	end,
	["the other European cars have the AMG's setup, each number the same share of the way from the usual one, and at most 40 %"] = function()
		local usual = {
			front = { grip = 0.86, side = 1, sideFast = 1, peak = 7, deep = 0.95, brakeLoss = 0.38 },
			rear = { side = 0.88, peak = 6, deep = 1.5 }, shared = { lockedSide = 0.55 },
		}
		local amg = cars.GTR.own
		for _, name in { "C718", "EXS", "A4C", "A110" } do
			local own = cars[name].own
			local share = (own.tyreNumbers.rear.deep - 1.5) / (amg.tyreNumbers.rear.deep - 1.5)
			assert(share > 0.1 and share < 0.4, `{name}: {share}`)
			for part, numbers in usual do
				for key, from in numbers do
					local to = amg.tyreNumbers[part][key]
					near(own.tyreNumbers[part][key], from + (to - from) * share, 0.006, `{name}: {part}.{key}`)
				end
			end
		end
	end,
	["the seven of 26 December: S15 and S2K have the tyres of the 86s, the others go most of the way to the AMG's"] = function()
		for _, name in { "S15", "S2K" } do
			local numbers = cars[name].own.tyreNumbers
			assert(numbers.front == nil and numbers.shared == nil and numbers.rear.powerLoss > 0.9, name)
		end
		local amg = cars.GTR.own.tyreNumbers
		for name, share in { R34C = 0.6, R34Z = 0.7, R35 = 0.75, NSX = 0.75, AMV = 0.95, F488 = 1 } do
			local numbers = cars[name].own.tyreNumbers
			near(numbers.front.grip, 0.86 + (amg.front.grip - 0.86) * share, 0.006, `{name}: front grip`)
			near(numbers.rear.deep, 1.5 + (amg.rear.deep - 1.5) * share, 0.006, `{name}: rear deep`)
			near(numbers.shared.lockedSide, 0.55 + (amg.shared.lockedSide - 0.55) * share, 0.006, `{name}: locked`)
		end
	end,
	["the eight of the evening of 26 December: the FC3S has the tyres of the 86s, the others go their share of the way to the AMG's"] = function()
		local fc = cars.FC3S.own.tyreNumbers
		assert(fc.front == nil and fc.shared == nil and fc.rear.powerLoss > 0.9)
		local amg = cars.GTR.own.tyreNumbers
		for name, share in { Z33 = 0.15, FD3SR = 0.25, RZ34 = 0.4, LC5 = 0.7, R8 = 0.75, M4 = 0.8, HURA = 0.8 } do
			local numbers = cars[name].own.tyreNumbers
			near(numbers.front.grip, 0.86 + (amg.front.grip - 0.86) * share, 0.006, `{name}: front grip`)
			near(numbers.rear.deep, 1.5 + (amg.rear.deep - 1.5) * share, 0.006, `{name}: rear deep`)
			near(numbers.shared.lockedSide, 0.55 + (amg.shared.lockedSide - 0.55) * share, 0.006, `{name}: locked`)
		end
	end,
	["the five of 29 December: the stronger, the closer to the AMG's tyres, and nobody loses all grip on the gas"] = function()
		local amg = cars.GTR.own.tyreNumbers
		for name, share in { EVOX = 0.5, S15S = 0.51, MRS = 0.18, GT86S = 0.18 } do
			local numbers = cars[name].own.tyreNumbers
			near(numbers.front.grip, 0.86 + (amg.front.grip - 0.86) * share, 0.006, `{name}: front grip`)
			near(numbers.shared.lockedSide, 0.55 + (amg.shared.lockedSide - 0.55) * share, 0.006, `{name}: locked`)
		end
		for _, name in { "EVOX", "S15S", "MRS", "GT86S", "NA8" } do assert(cars[name].own.tyreNumbers.rear.powerLoss >= 0.85 and cars[name].own.grip == nil, name) end
		assert(cars.NA8.own.tyreNumbers.front == nil)
	end,
	["the ten of 31 December, for the heads and drivers of the companies: their share of the way to the AMG's tyres"] = function()
		local amg = cars.GTR.own.tyreNumbers
		for name, share in { ST185 = 0.14, EVO6 = 0.2, SW20 = 0.26, NSXR = 0.33, A80 = 0.6, R34S = 0.75, DBS = 0.88, C992 = 0.92 } do
			local numbers = cars[name].own.tyreNumbers
			near(numbers.front.grip, 0.86 + (amg.front.grip - 0.86) * share, 0.006, `{name}: front grip`)
			near(numbers.rear.deep, 1.5 + (amg.rear.deep - 1.5) * share, 0.006, `{name}: rear deep`)
			near(numbers.shared.lockedSide, 0.55 + (amg.shared.lockedSide - 0.55) * share, 0.006, `{name}: locked`)
			assert(numbers.rear.powerLoss >= 0.85, name)
		end
		assert(cars.S14R.own.tyreNumbers.front == nil and cars.S14R.own.tyreNumbers.rear.powerLoss > 0.9)
	end,
	["our own two on the GT86: the owner's setup, and the Shiokaze's tyres halfway to the GT86's"] = function()
		local setup = require("../src/Setups")[1].changes
		local a, s = cars.ARASHI, cars.SHIO
		for _, car in { a, s } do
			assert(car.aspiration == "Turbo" and car.boostBar == 0.5 and car.finalDrive == 3.8 and car.own.efficiency == 1)
			assert(car.power == cars.GT86.power and car.peakTorque == cars.GT86.peakTorque)
		end
		near(a.own.grip / setup.grip, 120 / 108, 0.002, "Arashi: grip")
		near(s.own.grip, (a.own.grip + setup.grip) / 2, 0.001, "Shiokaze: grip")
		near(a.own.tyreNumbers.rear.side, 0.9, 0, "Arashi: side")
		near(s.own.tyreNumbers.rear.side, (0.9 + setup.tyreNumbers.rear.side) / 2, 0.001, "Shiokaze: side")
		for _, axle in { "front", "rear" } do
			near(a.own.tyreNumbers[axle].grip, 0.9, 0, axle)
			near(s.own.tyreNumbers[axle].grip, (0.9 + 0.86) / 2, 0.001, axle)
		end
	end,
	["a gutter holds a car 600, 100 or 50 %, and the 86s best"] = function()
		for name, car in cars do
			if name ~= "Coupe" then
				assert(car.gutterHold == 6 or car.gutterHold == 1 or car.gutterHold == 0.5, `{name}: {car.gutterHold}`)
				assert(not car.own or car.own.gutterHold == nil, `{name}: own would hide it`)
			end
		end
		for _, name in { "AE86", "AE86T", "AE86K", "GT86", "GT86S", "SHIO", "ARASHI", "GR86", "GC8B" } do near(cars[name].gutterHold, 6, 0, name) end
		near(cars.GC8.gutterHold, 1, 0, "the Impreza that is not a boss's")
		near(cars.GTR.gutterHold, 0.5, 0, "GTR")
	end,
	["the Integra and the FK8 with 12 upgrades and 6.3 % grip from a co-driver are the cars that the owner tuned"] = function()
		local Tuning = require("../src/Tuning") :: any
		local tuned: { [string]: { [string]: number } } = {
			DE5 = {
				power = 180, peakTorque = 190, efficiency = 80, boostBar = 1.2, grip = 90, tailGrip = 90, gutterHold = 50, mass = 1340,
				["tyre.front.grip"] = 0.8, ["tyre.rear.grip"] = 0.8, ["tyre.front.side"] = 0.8, ["tyre.rear.side"] = 0.8,
				["tyre.front.sideFast"] = 0.9, ["tyre.rear.sideFast"] = 0.9, ["tyre.front.peak"] = 6,
			},
			FK8 = {
				power = 170, peakTorque = 190, efficiency = 85, boostBar = 1.2, grip = 90, tailGrip = 88, gutterHold = 50,
				["tyre.front.grip"] = 0.8, ["tyre.rear.grip"] = 0.8, ["tyre.front.side"] = 1, ["tyre.rear.side"] = 0.88,
			},
		}
		for id, want in tuned do
			local w = W.new({ settings = cars[id] })
			local session = Tuning.new(w.car, 1, {}, function(s) -- as Upgrades and Training in GameBrain
				s.power *= 1.36; s.peakTorque *= 1.36; s.grip *= 1.27 * 1.063; s.mass *= 0.91
			end)
			local rows: { [string]: any } = {}
			for _, row in session.rows do rows[row.id] = row end
			for key, value in want do
				near(rows[key].read(w.car), value, value * 0.0005, `{id}: {key}`)
			end
		end
	end,
}
