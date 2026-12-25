-- The debug menu's numbers and the setups, without the menu.
local W = require("./world")
local Tuning = require("../src/Tuning")
local Setups = require("../src/Setups")
local near = W.near

local function session(index: number?, changed: any?, over: any?): any
	local w = W.new({ kmh = 40 })
	return Tuning.new(w.car, index or 1, changed or {}, over), w
end
-- Setups that a developer saved: a name, then its values
local function saved(all: { [number]: any })
	Tuning.saved = {}
	for i = 1, #all, 2 do table.insert(Tuning.saved, { name = all[i], hint = "saved", changes = {}, values = all[i + 1] }) end
end
local function row(s: any, id: string): any
	for _, each in s.rows do
		if each.id == id then return each end
	end
	error(`no row {id}`)
end

return {
	["every number of the car and of its tyres is in the menu, with every tyre"] = function()
		for _, tyre in { "TarmacTyre", "GravelTyre", "GravelTyreRwd" } do
			local s = session(1, nil, function(settings) settings.tyre = tyre; if tyre ~= "TarmacTyre" then settings.tyreNumbers = nil end end)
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
		local s = session()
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
		local s, w = session()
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
		saved({ "wet", { grip = 60 }, "dry", { grip = 90 } })
		local changed = {}
		local s = session(2, changed)
		Tuning.set(s, row(s, "power"), 400)
		Tuning.set(s, row(s, "tyre.rear.side"), 1)
		Tuning.use(s, 3)
		near(row(s, "power").read(s.car), 147000 / 745.7, 0.01, "hp in the other")
		near(row(s, "tyre.rear.side").read(s.car), 0.88, 1e-9)
		Tuning.use(s, 2)
		near(row(s, "power").read(s.car), 400, 1e-6, "hp back")
		local text = Tuning.text(s)
		assert(string.find(text, 'from "wet"', 1, true), text)
		assert(string.find(text, "power = 400 hp %(was 197.1%)") and string.find(text, "tyre.rear.side = 1.00 %(was 0.88%)"), text)
		local after = session(2, changed)
		near(row(after, "power").read(after.car), 400, 1e-6, "hp in the next car")
		Tuning.use(s, 4) -- after the last comes the first
		assert(s.index == 1 and s.setup.name == "Tarmac drift")
		near(row(s, "grip").read(s.car), 80, 1e-9, "% grip: nothing of a saved one stays behind")
		Tuning.use(s, 0) -- and before the first the last
		assert(s.setup.name == "dry")
		saved({})
	end,
	["the list: the written setups, then the saved ones"] = function()
		assert(#Setups == 1, "the presets are gone")
		saved({ "wet", {} })
		assert(#Tuning.list() == 2 and Tuning.list()[2].name == "wet" and #Setups == 1)
		assert(Tuning.find("Tarmac drift") == 1 and Tuning.find("wet") == 2 and Tuning.find("no such") == nil)
		saved({})
	end,
	["a saved setup is Tarmac drift with its own values over it, and yellow is what changed since it was saved"] = function()
		saved({ "mine", { power = 300, mass = 2490, lowered = 50, aspiration = 2 } })
		local s, w = session(2)
		for id, value in { power = 300, mass = 2490, lowered = 50, aspiration = 2, grip = 80, ["tyre.rear.side"] = 0.88 } do
			near(row(s, id).read(s.car), value, 1e-6, id)
			assert(not Tuning.isChanged(s, row(s, id)), `{id} is not a change`)
		end
		near(w.settings.inertia.Y, W.new({}).settings.inertia.Y * 2, 0.01, "kg m2: it follows the weight")
		Tuning.set(s, row(s, "power"), 320)
		assert(Tuning.isChanged(s, row(s, "power")))
		Tuning.undo(s)
		near(row(s, "power").read(s.car), 300, 1e-6, "hp after undo")
		saved({})
	end,
	["saved values win over upgrades, and the driver's over both"] = function()
		saved({ "mine", { power = 300 } })
		local s = session(2, { mine = { grip = 90 } }, function(settings) settings.power *= 2; settings.grip *= 2; settings.mass *= 2 end)
		near(row(s, "power").read(s.car), 300, 1e-6, "hp: as saved")
		near(row(s, "mass").read(s.car), 2490, 1e-6, "kg: not saved, so with the upgrade")
		near(row(s, "grip").read(s.car), 90, 1e-6, "%: the driver's")
		saved({})
	end,
	["a saved setup with nonsense in it does no harm"] = function()
		saved({ "bad", { power = 1e9, mass = -5, grip = 0 / 0, tailGrip = "much", noSuchThing = 3, ["tyre.front.gone"] = 1, aspiration = 99, redline = math.huge } })
		local s = session(2)
		for id, value in { power = 2000, mass = 300, grip = 80, tailGrip = 100, aspiration = 3, redline = 15000 } do
			near(row(s, id).read(s.car), value, 1e-6, id)
		end
		local values = Tuning.values(s)
		assert(values.noSuchThing == nil and values["tyre.front.gone"] == nil and values.grip == nil and values.tailGrip == nil, "not saved again")
		near(values.power, 2000, 0, "hp to save")
		saved({})
	end,
	["what to save: the values of the setup with the driver's over them, and the same car comes out"] = function()
		saved({ "mine", { power = 300, grip = 90 } })
		local s = session(2)
		Tuning.set(s, row(s, "power"), 350)
		Tuning.set(s, row(s, "tyre.rear.side"), 0.7)
		local values = Tuning.values(s)
		near(values.power, 350, 0); near(values.grip, 90, 0); near(values["tyre.rear.side"], 0.7, 0)
		assert(values.mass == nil, "only what is not as in Tarmac drift")
		assert(Tuning.saved[1].values.power == 300, "the setup itself stays as it was")
		saved({ "mine", { power = 300, grip = 90 }, "new", values })
		local new = session(3)
		for _, each in s.rows do near(row(new, each.id).read(new.car), each.read(s.car), 1e-6, each.id) end
		assert(not next(Tuning.values(session(1))), "nothing changed: nothing to save")
		saved({})
	end,
	["Tarmac drift is what the owner copied from the menu, and the start"] = function()
		local s, w = session(1)
		assert(s.setup.name == "Tarmac drift")
		for id, value in { grip = 80, ["tyre.rear.side"] = 0.88, ["tyre.rear.sideFast"] = 1, ["tyre.rear.powerLoss"] = 1, ["tyre.front.side"] = 1 } do
			near(row(s, id).read(s.car), value, 1e-9, id)
		end
		-- And a car that is made with it has it at once
		local made = W.new({ kmh = 40, setup = Setups[1].changes })
		near((made.car.wheels[3].tyre :: any).axle.side, 0.88, 1e-9, "in a new car")
		assert(w)
	end,
	["a car's own setup is what the owner copied from the menu in it, in every setup, and no other car gets it"] = function()
		local place: any = { Name = "CarSpecs" }
		function place.GetService() return place end
		function place.WaitForChild() return place end
		local own = require("./load")("src/Cars/GTR", { game = place, modules = { CarSpecs = require("../src/CarSpecs") } }).own
		saved({ "mine", { ["tyre.rear.peak"] = 5 } })
		local s = session(1, nil, function() end)
		local w = W.new({ kmh = 40, change = function(settings) settings.own = own end })
		local amg = Tuning.new(w.car, 1, {})
		local wanted = {
			gutterHold = 50, grip = 80, ["tyre.front.grip"] = 0.76, ["tyre.rear.grip"] = 0.86, ["tyre.front.side"] = 0.9, ["tyre.rear.side"] = 1,
			["tyre.front.sideFast"] = 0.94, ["tyre.rear.sideFast"] = 1, ["tyre.front.peak"] = 8, ["tyre.rear.peak"] = 4, ["tyre.front.deep"] = 0.85,
			["tyre.rear.deep"] = 1.9, ["tyre.rear.powerLoss"] = 1, ["tyre.front.brakeLoss"] = 0.45, ["tyre.shared.lockedSide"] = 0.3,
		}
		for id, value in wanted do near(row(amg, id).read(amg.car), value, 1e-9, id) end
		for _, each in amg.rows do assert(not Tuning.isChanged(amg, each), `{each.id}: its own setup is not a change of the driver's`) end
		Tuning.use(amg, 2)
		near(row(amg, "tyre.rear.peak").read(amg.car), 5, 1e-9, "a saved setup goes over it")
		near(row(amg, "tyre.rear.deep").read(amg.car), 1.9, 1e-9, "and the rest stays")
		for i = 1, 2 do
			Tuning.use(s, i)
			near(row(s, "tyre.rear.side").read(s.car), 0.88, 1e-9, "another car")
			near(row(s, "tyre.front.grip").read(s.car), 0.86, 1e-9, "another car")
			near(row(s, "gutterHold").read(s.car), 500, 1e-9, "another car")
		end
		saved({})
	end,
	["Gravel tyres are BCC's: the grip of its box car's rear tyre, and rear wheel drive rears grip as the fronts"] = function()
		local GravelTyre, Rwd = require("../src/Tyre/GravelTyre") :: any, require("../src/Tyre/GravelTyreRwd") :: any
		local function grip(tyre: any, isFront: boolean): number
			return (tyre(isFront):limits(5000, 5000, 0, 0, 0, 12, "Ground", 1 / 240, 0))
		end
		near(grip(GravelTyre, false), 2555, 5, "N")
		near(grip(Rwd, false), grip(GravelTyre, true), 1e-6, "N")
	end,
	["what the game puts on top (upgrades) stays on in every setup, and changes at once"] = function()
		saved({ "one", {}, "two", { mass = 1500 } })
		local w = W.new({ kmh = 40 })
		local more = 1.5
		local s = Tuning.new(w.car, 1, {}, function(settings) settings.grip *= more; settings.power *= more end)
		near(w.car.settings.grip, 0.8 * 1.5, 1e-6, "grip of Tarmac drift, with the upgrade")
		for i = 2, #Tuning.list() + 1 do Tuning.use(s, i) end
		near(w.car.settings.grip, 0.8 * 1.5, 1e-6, "grip after all setups: not added twice")
		assert(not Tuning.isChanged(s, row(s, "power")), "an upgrade is not a change of the driver's")
		more = 2
		Tuning.use(s, s.index)
		near(w.car.settings.power, 147000 * 2, 1, "power after one more upgrade")
		saved({})
	end,
}
