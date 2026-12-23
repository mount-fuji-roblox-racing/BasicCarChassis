-- Turbo and supercharger, on top of the bare engine.
local W = require("./world")
local Engine = require("../src/Sim/Engine")
local Coupe = require("../src/Cars/Coupe") :: any
local near = W.near
local HP = 745.7

local function with(changes: any): any
	local settings = table.clone(Coupe)
	for key, value in changes do settings[key] = value end
	return settings
end
-- An engine held at these revs by the wheels
local function held(settings: any, rpm: number): any
	local engine = Engine.new(settings)
	engine.gear, engine.rpm = 3, rpm
	local spin = rpm * math.pi / 30 / Engine.ratio(settings, 3)
	return engine, function(seconds: number, throttle: number)
		for _ = 1, math.round(seconds * 60) do
			Engine.step(engine, settings, { throttle = throttle, brake = 0, steer = 0, handbrake = false, reverse = false, manual = true }, spin * 0.31, spin, 0.31, 1 / 60)
		end
	end
end
local function to100(changes: any): number
	local w, time = W.new({ setup = changes }), 0
	while w:kmh() < 100 do
		w:step({ throttle = 1, steer = 0 }, 60)
		time += 1 / 60
		assert(time < 20)
	end
	return time
end

return {
	["none: the power and torque that are written down"] = function()
		local power, _, torque = Engine.most(Coupe)
		near(power / HP, 197, 1, "hp: 200 PS")
		near(torque, 205, 0.1, "Nm")
		local engine, run = held(Coupe, 5000)
		run(2, 1)
		near(engine.boost, 0, 0, "bar")
		near(engine.torque, 205, 0.1, "Nm")
	end,
	["1 bar from a turbo doubles both"] = function()
		local power, _, torque = Engine.most(with({ aspiration = "Turbo", boostBar = 1 }))
		near(power / HP, 394, 2, "hp")
		near(torque, 410, 1, "Nm")
	end,
	["a supercharger gives less for the same boost, but earlier"] = function()
		local turbo, super = with({ aspiration = "Turbo" }), with({ aspiration = "Super" })
		assert(Engine.most(super) < Engine.most(turbo))
		local function at(settings: any, rpm: number): number return Engine.torque(settings, rpm, Engine.fullBoost(settings, rpm)) end
		assert(at(super, 1500) > at(turbo, 1500) * 1.2, `{at(super, 1500)} against {at(turbo, 1500)} Nm`)
	end,
	["turbo lag: most of the boost after the lag time, nearly all after three times that"] = function()
		local settings = with({ aspiration = "Turbo", lagTime = 0.5 })
		local engine, run = held(settings, 5000)
		run(1, 0)
		run(0.5, 1)
		near(engine.boost / settings.boostBar, 0.63, 0.04, "of the boost after 0.5 s")
		run(1, 1)
		near(engine.boost / settings.boostBar, 0.95, 0.03, "after 1.5 s")
		-- A gear change does not lose it, a long lift does
		run(0.1, 0)
		near(engine.boost, 0, 0, "bar with the throttle closed")
		run(1 / 60, 1)
		assert(engine.boost / settings.boostBar > 0.8, "a short lift loses the boost")
		run(3, 0)
		run(1 / 60, 1)
		assert(engine.boost / settings.boostBar < 0.15, "a long lift keeps the boost")
	end,
	["anti-lag keeps it, and a supercharger has no lag"] = function()
		for _, changes in { { aspiration = "Turbo", antiLag = 1 }, { aspiration = "Super" } } do
			local settings = with(changes)
			local engine, run = held(settings, 5000)
			run(3, 0)
			run(1 / 60, 1)
			near(engine.boost / settings.boostBar, 1, 0.02, `of the boost, {changes.aspiration}`)
		end
	end,
	["a big turbo does nothing at low revs"] = function()
		local settings = with({ aspiration = "Turbo", spoolRpm = 6000 })
		near(Engine.fullBoost(settings, 2000), 0, 0, "bar")
		near(Engine.fullBoost(settings, 6000), 0.6, 1e-9, "bar")
	end,
	["GT86: each gear ends at the real car's speed, on 215/45 R17"] = function()
		for gear, kmh in { 58.7, 97.2, 138.1, 175.4, 212.8, 277.4 } do
			near(Coupe.redline * math.pi / 30 / Engine.ratio(Coupe, gear) * W.RADIUS * 3.6, kmh, 0.3, `km/h in gear {gear}`)
		end
		assert(#Coupe.gears == 6)
	end,
	["boost makes the car quicker"] = function()
		local none = to100({})
		assert(to100({ aspiration = "Turbo" }) < none and to100({ aspiration = "Super" }) < none, "not quicker")
	end,
}
