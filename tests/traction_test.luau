-- Traction control: somebody who holds the gas and the steering down does not spin, in any car. A pull on the handbrake still drifts.
local fs = require("@lune/fs")
local W = require("./world")
local Setups = require("../src/Setups") :: any
local near = W.near

local place: any = { Name = "CarSpecs" }
function place.GetService() return place end
function place.WaitForChild() return place end
local extra = { game = place, modules = { CarSpecs = require("../src/CarSpecs") } }
local cars: { [string]: any } = {}
for _, file in fs.readDir("src/Cars") do
	local name = string.gsub(file, "%.luau$", "")
	cars[name] = load(`src/Cars/{name}`, extra)
end

local function make(id: string, kmh: number, traction: number): any
	local own = cars[id].own
	local w = W.new({ kmh = kmh, settings = cars[id], setup = Setups[1].changes, change = function(s)
		local all: any = { front = {}, rear = {}, shared = {} } -- as Tuning puts them over each other
		for _, from in { Setups[1].changes.tyreNumbers, if own then own.tyreNumbers else {} } do
			for part, list in from do
				for key, value in list do all[part][key] = value end
			end
		end
		s.tyreNumbers = all
	end })
	w.car.traction = traction
	return w
end
-- Gas and steering flat for 3 s. Most slide, deg
local function flat(id: string, kmh: number, traction: number): number
	local w, most = make(id, kmh, traction), 0
	w:run(0.3, { throttle = 0.3, steer = 0 })
	for i = 1, 180 do
		w:step({ throttle = 1, brake = 0, steer = math.min(i / 12, 1), handbrake = false }, 60)
		most = math.max(most, math.abs(w:slip()))
	end
	return most
end
local function launch(id: string, traction: number): number
	local w, time = make(id, 0, traction), 0
	while w.body.velocity.Magnitude < 100 / 3.6 and time < 20 do
		w:step({ throttle = 1, brake = 0, steer = 0, handbrake = false }, 60)
		time += 1 / 60
	end
	return time
end

return {
	["gas and steering held down at 40 to 100 km/h: no car spins"] = function()
		for id in cars do
			for _, kmh in { 40, 60, 80, 100 } do
				local most = flat(id, kmh, 1)
				assert(most < 30, `{id} slides {most} deg from {kmh} km/h`)
			end
		end
		assert(flat("GTR", 40, 0) > 60 and flat("FD3SK", 40, 0) > 60, "without it they do: that is what this is for")
	end,
	["the Supra A90 slides no further than the touge RX-7, whose tyres it has: gas in a bend, handbrake, brakes in a bend"] = function()
		local function handbrake(id: string): number
			local w, most = make(id, 70, 1), 0
			for i = 1, 120 do
				local pull = i < 24
				w:step({ throttle = if pull then 0 else 0.8, brake = 0, steer = if pull then 1 else 0.3, handbrake = pull }, 60)
				most = math.max(most, math.abs(w:slip()))
			end
			return most
		end
		local function brakes(id: string): number
			local w = make(id, 100, 1)
			w:run(1, { throttle = 0.5, steer = 0.5 })
			w:run(1.2, { throttle = 0, brake = 1, steer = 0.5 })
			return math.abs(w:slip())
		end
		for name, slide in { gas = function(id) return flat(id, 80, 1) end, handbrake = handbrake, brakes = brakes } :: { [string]: (string) -> number } do
			local supra, rx7 = slide("A90"), slide("FD3SK")
			assert(supra < rx7 + 5, `{name}: Supra {supra} deg, RX-7 {rx7} deg`)
		end
	end,
	["on a straight it costs nothing"] = function()
		for id in cars do
			local with, without = launch(id, 1), launch(id, 0)
			assert(with < without + 0.1, `{id}: {with} s to 100 km/h, {without} s without`)
		end
	end,
	["front wheel drive turns as before"] = function()
		near(flat("DE5", 60, 1), flat("DE5", 60, 0), 1, "deg")
	end,
	["the handbrake still starts a drift, and the gas holds it"] = function()
		for _, id in { "GT86", "AE86", "FD3S" } do
			local ends = {}
			for i, traction in { 0, 1 } do
				local w = make(id, 70, traction)
				w:run(0.25, { throttle = 0.5, steer = 1, handbrake = true }) -- a short tap
				for _ = 1, 30 do
					w:step({ throttle = 1, brake = 0, steer = 0.6, handbrake = false }, 60)
				end
				assert(math.abs(w:slip()) > 10, `{id}: {w:slip()} deg`)
				ends[i] = w:slip()
			end
			near(ends[1], ends[2], 0.5, `{id}: deg, with and without`)
		end
	end,
	["and once the car is straight, it is there again"] = function()
		local w = make("GT86", 70, 1)
		w:run(0.25, { throttle = 0.5, steer = 0.2, handbrake = true })
		assert(w.car.playing > 0)
		w:run(2, { throttle = 0.3, steer = 0 })
		near(w.car.playing, 0, 0, "s")
	end,
	-- Not SHIO and ARASHI: with the owner's own setup for them (31 December 2026) they do spin here
	-- S15 and S2K have the tyres of the 86s: the GT86 slides 66 deg here
	["without it: a pull on the handbrake and then full gas is a slide, not a spin, in the four wheel drive cars, the RX-7s and the newest cars"] = function()
		for id, limit in { EVO3 = 35, EVO4 = 35, GC8 = 35, R35 = 35, FD3S = 60, FD3SK = 60, A90 = 60,
			R34C = 35, R34Z = 35, NSX = 35, S15 = 75, S2K = 75, F488 = 60, AMV = 60,
			R8 = 35, HURA = 35, LC5 = 35, M4 = 60, RZ34 = 60, Z33 = 75, FC3S = 75, FD3SR = 60,
			EVOX = 35, S15S = 75, MRS = 75, GT86S = 75, NA8 = 75,
			A80 = 60, EVO6 = 35, R34S = 35, NSXR = 75, C992 = 60, S14R = 75, SW20 = 75, DBS = 60, ST185 = 35 } do
			local w, most = make(id, 70, 0), 0
			w:run(0.3, { throttle = 0.3, steer = 0 })
			for i = 1, 150 do
				local pull = i < 24
				w:step({ throttle = if pull then 0 else 1, brake = 0, steer = if pull then 1 elseif i < 84 then 0.4 else 0, handbrake = pull }, 60)
				most = math.max(most, math.abs(w:slip()))
			end
			assert(most > 12 and most < limit, `{id}: {most} deg`)
		end
	end,
}
