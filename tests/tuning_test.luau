-- The debug menu's numbers and the setups, without the menu.
local W = require("./world")
local Tuning = require("../src/Tuning")
local Setups = require("../src/Setups")
local near = W.near

local function session(index: number?, changed: any?): any
	local w = W.new({ kmh = 40 })
	return Tuning.new(w.car, index or 1, changed or {}), w
end
local function row(s: any, id: string): any
	for _, each in s.rows do
		if each.id == id then return each end
	end
	error(`no row {id}`)
end

return {
	["every number of the car and of its tyres is in the menu, in every setup"] = function()
		for index in Setups do
			local s = session(index)
			local listed, groups = {}, {}
			for _, each in s.rows do
				assert(not listed[each.id], `{each.id} is there twice`)
				listed[each.id], groups[each.group] = true, true
			end
			for _, name in Tuning.GROUPS do assert(name == "MAIN" or groups[name], `nothing in {name}`) end
			for _, id in Tuning.MAIN do assert(listed[id], `{id} on the first page does not exist`) end
			local function look(from: any, path: string)
				for key, value in from do
					local id = path .. key
					if Tuning.WITHOUT_ROW[id] then continue end
					if type(value) == "table" then look(value, id .. ".") else assert(listed[id], `{id} is not in the menu`) end
				end
			end
			look(s.car.settings, "")
			look({ front = s.car.wheels[1].tyre.axle, rear = s.car.wheels[3].tyre.axle, shared = s.car.wheels[1].tyre.shared }, "tyre.")
		end
	end,
	["each row reads back what it wrote, and its normal value is inside its limits"] = function()
		for index in Setups do
			local s = session(index)
			for _, each in s.rows do
				local normal = s.normal[each.id]
				assert(normal >= each.least - 1e-6 and normal <= each.most + 1e-6, `{each.id} is {normal}`)
				for _, way in { 1, -1 } do
					local from = each.read(s.car)
					Tuning.step(s, each, way)
					local to = each.read(s.car)
					assert(way * (to - from) > 0 or to == each.most or to == each.least, `{each.id} went from {from} to {to}`)
				end
				Tuning.set(s, each, each.most)
				near(each.read(s.car), each.most, 1e-6 * math.abs(each.most) + 1e-9, each.id)
			end
			Tuning.undo(s)
			for _, each in s.rows do
				near(each.read(s.car), s.normal[each.id], 1e-9 + 1e-9 * math.abs(s.normal[each.id]), `{each.id} after undo`)
				assert(not Tuning.isChanged(s, each))
			end
		end
	end,
	["no number, at its least or its most, breaks the car"] = function()
		for index in Setups do
			local s0 = session(index)
			for i, each in s0.rows do
				for turn, value in { each.least, each.most, each.least, each.most } do
					local s, w = session(index)
					if turn > 2 then -- again with a turbo, for what only a turbo uses
						if each.group ~= "ENGINE" and each.group ~= "GEARS" then break end
						Tuning.set(s, row(s, "aspiration"), 2)
					end
					Tuning.set(s, s.rows[i], value)
					for _, press in { { throttle = 1, steer = 1 }, { throttle = 0, steer = -0.5, brake = 1 }, { throttle = 1, steer = 0, handbrake = true }, { throttle = 1, steer = 0 } } do
						local ok, message = pcall(function() w:run(0.4, press) end)
						assert(ok, `{each.id} = {value}: {message}`)
					end
					local at = w.body.cframe.Position
					assert(at == at and at.Magnitude < 1000, `{each.id} = {value} puts the car at {at}`)
				end
			end
		end
	end,
	["+ and - go to the next whole step, also from a number in between"] = function()
		local s = session(4)
		local torque = row(s, "peakTorque") -- in steps of 10
		Tuning.set(s, torque, 285)
		Tuning.step(s, torque, 1)
		near(torque.read(s.car), 290, 1e-6, "Nm after +")
		Tuning.step(s, torque, 1)
		near(torque.read(s.car), 300, 1e-6, "Nm after + again")
		Tuning.set(s, torque, 285)
		Tuning.step(s, torque, -1)
		near(torque.read(s.car), 280, 1e-6, "Nm after -")
	end,
	["what follows: weight takes the inertia along, front power leaves the rest to the rear, lowering moves the wheels"] = function()
		local s, w = session(4)
		local before = w.settings.inertia.Y
		Tuning.set(s, row(s, "mass"), 2490)
		near(w.settings.inertia.Y, before * 2, 0.01, "kg m2")
		Tuning.set(s, row(s, "front.driveShare"), 50)
		near(w.settings.rear.driveShare, 0.5, 1e-9)
		Tuning.set(s, row(s, "lowered"), 50)
		w:run(2, { throttle = 0, steer = 0, brake = 1 })
		near(w.body.cframe.Position.Y, W.MIDDLE - 0.05, 0.005, "m up")
	end,
	["each setup keeps your changes, also for the next car, and they do not leak into another"] = function()
		local changed = {}
		local s = session(2, changed)
		Tuning.set(s, row(s, "power"), 400)
		Tuning.set(s, row(s, "tyre.rear.side"), 1)
		Tuning.use(s, 3)
		near(row(s, "power").read(s.car), 147000 / 745.7, 0.01, "hp in the other")
		near(row(s, "tyre.rear.side").read(s.car), 0.82, 1e-9)
		Tuning.use(s, 2)
		near(row(s, "power").read(s.car), 400, 1e-6, "hp back")
		local text = Tuning.text(s)
		assert(string.find(text, "power = 400 hp %(was 197.1%)") and string.find(text, "tyre.rear.side = 1.00 %(was 0.82%)"), text)
		near(row(session(2, changed), "power").read(session(2, changed).car), 400, 1e-6, "hp in the next car")
		Tuning.use(s, #Setups + 1) -- after the last comes the first
		assert(s.index == 1)
	end,
	["Tarmac drift is what the owner copied from the menu, and the start"] = function()
		local s, w = session(1)
		assert(s.setup.name == "Tarmac drift")
		for id, value in { grip = 80, ["tyre.rear.side"] = 0.88, ["tyre.rear.sideFast"] = 1, ["tyre.rear.powerLoss"] = 1, ["tyre.front.side"] = 1 } do
			near(row(s, id).read(s.car), value, 1e-9, id)
		end
		-- Nothing of it stays behind in the next setups
		Tuning.use(s, 4)
		near(row(s, "tyre.rear.side").read(s.car), 0.97, 1e-9, "in Tarmac tyres")
		near(row(s, "grip").read(s.car), 100, 1e-9, "% in Tarmac tyres")
		-- And a car that is made with it has it at once
		local made = W.new({ kmh = 40, setup = Setups[1].changes })
		near((made.car.wheels[3].tyre :: any).axle.side, 0.88, 1e-9, "in a new car")
		assert(w)
	end,
	["the setup Tarmac tyres drives as the car without any setup"] = function()
		local plain, s, w = W.new({ kmh = 40 }), session(4)
		for _, world in { plain, w } do world:run(2, { throttle = 1, steer = 0.4 }) end
		near((plain.body.cframe.Position - w.body.cframe.Position).Magnitude, 0, 1e-9, "m apart")
		assert(s.setup.name == "Tarmac tyres")
	end,
	["Gravel tyres are BCC's: the grip of its box car's rear tyre, and rear wheel drive rears grip as the fronts"] = function()
		local GravelTyre, Rwd = require("../src/Tyre/GravelTyre") :: any, require("../src/Tyre/GravelTyreRwd") :: any
		local function grip(tyre: any, isFront: boolean): number
			return (tyre(isFront):limits(5000, 5000, 0, 0, 0, 12, "Ground", 1 / 240, 0))
		end
		near(grip(GravelTyre, false), 2555, 5, "N")
		near(grip(Rwd, false), grip(GravelTyre, true), 1e-6, "N")
	end,
	["Gravel + help: slides far, and comes back by itself"] = function()
		local s, w = session(3)
		assert(s.setup.name == "Gravel + help")
		w:run(0.3, { throttle = 0.3, steer = 0 })
		w:run(1.5, { throttle = 1, steer = 1 })
		w:run(2, { throttle = 0.3, steer = 0 })
		near(w:slip(), 0, 3, "deg left")
	end,
	["what the game puts on top (upgrades) stays on in every setup, and changes at once"] = function()
		local w = W.new({ kmh = 40 })
		local more = 1.5
		local s = Tuning.new(w.car, 1, {}, function(settings) settings.grip *= more; settings.power *= more end)
		near(w.car.settings.grip, 0.8 * 1.5, 1e-6, "grip of Tarmac drift, with the upgrade")
		for i = 2, #Setups + 1 do Tuning.use(s, i) end
		near(w.car.settings.grip, 0.8 * 1.5, 1e-6, "grip after all setups: not added twice")
		assert(not Tuning.isChanged(s, row(s, "power")), "an upgrade is not a change of the driver's")
		more = 2
		Tuning.use(s, s.index)
		near(w.car.settings.power, 147000 * 2, 1, "power after one more upgrade")
	end,
}
