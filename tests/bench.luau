-- Prints how the cars handle side by side: turning in, holding a bend, sliding on the gas, the handbrake, lifting off, braking in a bend.
-- Not a test: for tuning. lune run tests/bench [GTR,R35,...] [traction control, 0 to 1, with u: every upgrade] [try, try, ...]
-- A try is how far from "Tarmac drift" to the AMG's setup, in %, and what comes on top: 60 or 60,rear.powerLoss=0.9,front.peak=6.5
local fs = require("@lune/fs")
local args = require("@lune/process").args
local load = require("./load")
local W = load("tests/world")
local Setups = load("src/Setups")
local place: any = { Name = "CarSpecs" }
function place.GetService() return place end
function place.WaitForChild() return place end
local extra = { game = place, modules = { CarSpecs = load("src/CarSpecs") } }
-- track front and rear, wheelbase, radius, height of the middle: from the models
local SIZES: any = {
	AE86 = { 1.418, 1.413, 2.4, 0.292, 0.7 }, GT86 = { 1.507, 1.507, 2.572, 0.313, 0.7 }, GR86 = { 1.507, 1.507, 2.572, 0.312, 0.7 },
	A90 = { 1.594, 1.589, 2.470, 0.335, 0.7 }, C718 = { 1.516, 1.509, 2.474, 0.336, 0.695 }, GTR = { 1.693, 1.649, 2.677, 0.344, 0.7 }, R35 = { 1.588, 1.586, 2.769, 0.356, 0.7 },
	EVO3 = { 1.481, 1.481, 2.518, 0.31, 0.7 }, FD3S = { 1.462, 1.462, 2.429, 0.317, 0.7 }, FD3SK = { 1.558, 1.53, 2.429, 0.32, 0.7 },
	S15 = { 1.441, 1.441, 2.514, 0.283, 0.7 }, S2K = { 1.493, 1.490, 2.408, 0.313, 0.7 }, R34C = { 1.506, 1.550, 2.662, 0.328, 0.7 },
	R34Z = { 1.519, 1.519, 2.659, 0.320, 0.7 }, NSX = { 1.647, 1.593, 2.630, 0.344, 0.7 }, F488 = { 1.681, 1.648, 2.650, 0.340, 0.7 }, AMV = { 1.624, 1.608, 2.697, 0.349, 0.7 },
	R8 = { 1.698, 1.670, 2.650, 0.343, 0.7 }, M4 = { 1.629, 1.649, 2.812, 0.335, 0.7 }, HURA = { 1.660, 1.630, 2.621, 0.344, 0.7 }, LC5 = { 1.550, 1.695, 2.870, 0.371, 0.7 },
	RZ34 = { 1.554, 1.566, 2.550, 0.345, 0.7 }, Z33 = { 1.555, 1.550, 2.643, 0.330, 0.7 }, FC3S = { 1.450, 1.450, 2.440, 0.300, 0.7 }, FD3SR = { 1.473, 1.473, 2.432, 0.312, 0.7 },
	EVOX = { 1.510, 1.505, 2.650, 0.334, 0.7 }, S15S = { 1.470, 1.460, 2.525, 0.297, 0.7 }, MRS = { 1.479, 1.467, 2.450, 0.308, 0.7 }, GT86S = { 1.555, 1.577, 2.576, 0.312, 0.7 }, NA8 = { 1.422, 1.423, 2.264, 0.280, 0.7 },
	A80 = { 1.508, 1.508, 2.559, 0.329, 0.7 }, EVO6 = { 1.510, 1.505, 2.510, 0.309, 0.7 }, R34S = { 1.550, 1.540, 2.675, 0.325, 0.7 }, NSXR = { 1.510, 1.530, 2.530, 0.327, 0.7 }, C992 = { 1.640, 1.631, 2.457, 0.350, 0.7 },
	S14R = { 1.524, 1.520, 2.528, 0.307, 0.7 }, FN2 = { 1.513, 1.516, 2.636, 0.332, 0.7 }, SW20 = { 1.470, 1.450, 2.390, 0.314, 0.7 }, DBS = { 1.564, 1.595, 2.743, 0.348, 0.7 }, ST185 = { 1.510, 1.521, 2.525, 0.290, 0.7 },
	SHIO = { 1.507, 1.507, 2.572, 0.313, 0.7 }, ARASHI = { 1.507, 1.507, 2.572, 0.313, 0.7 },
}
local ORDER = { "NA8", "AE86", "GT86", "SHIO", "GT86S", "ARASHI", "GR86", "S2K", "MRS", "ST185", "FN2", "S14R", "SW20", "EVO6", "NSXR", "S15", "S15S", "FC3S", "Z33", "FD3S", "FD3SR", "RZ34", "FD3SK", "A90", "C718", "R34C", "R34Z", "EVOX", "LC5", "A80", "R34S", "R35", "NSX", "C992", "R8", "M4", "HURA", "DBS", "AMV", "GTR", "F488" }
if args[1] and args[1] ~= "all" then ORDER = string.split(args[1], ",") end
local upgraded = string.find(args[2] or "", "u") ~= nil
local traction = tonumber((string.gsub(args[2] or "0", "u", ""))) or 0

local USUAL: any = { front = { grip = 0.86, side = 1, sideFast = 1, peak = 7, deep = 0.95, brakeLoss = 0.38 }, rear = { side = 0.88, peak = 6, deep = 1.5 }, shared = { lockedSide = 0.55 } }
local try: any = nil
local function trying(text: string): any
	local parts = string.split(text, ",")
	local share, new = tonumber(parts[1]) / 100, {}
	local amg = load("src/Cars/GTR", extra).own.tyreNumbers
	for part, list in USUAL do
		new[part] = {}
		for key, from in list do new[part][key] = from + (amg[part][key] - from) * share end
	end
	for i = 2, #parts do
		local part, key, value = string.match(parts[i], "(%a+)%.(%a+)=(.+)")
		new[part][key] = tonumber(value)
	end
	return new
end

local function make(id: string, kmh: number): any
	W.TRACK, W.REAR_TRACK, W.WHEELBASE, W.RADIUS, W.MIDDLE = table.unpack(SIZES[id])
	local settings = load(`src/Cars/{id}`, extra)
	local own = if try then { tyreNumbers = try } else settings.own
	local w = W.new({ kmh = kmh, settings = settings, setup = Setups[1].changes, change = function(s)
		local all: any = { front = {}, rear = {}, shared = {} } -- as Tuning puts them over each other
		for _, from in { Setups[1].changes.tyreNumbers, if own then own.tyreNumbers or {} else {} } do
			for part, list in from do for key, value in list do all[part][key] = value end end
		end
		for key, value in own or {} do if key ~= "tyreNumbers" then s[key] = value end end
		s.tyreNumbers = all
		if upgraded then -- as GameBrain's Upgrades
			s.power *= 1.36 s.peakTorque *= 1.36 s.grip *= 1.27 s.mass *= 0.91 s.inertia *= 0.91
		end
	end })
	w.car.traction = traction
	w:run(0.3, { throttle = 0.25, steer = 0 })
	return w
end
local function cell(x: any): string return if type(x) == "number" then string.format("%7.1f", x) else string.format("%7s", x) end

local function measure(id: string): { any }
	local row: any = {}
	do -- launch
		local w, t = make(id, 0), 0
		while w:kmh() < 100 and t < 20 do w:step({ throttle = 1, steer = 0 }, 60) t += 1 / 60 end
		table.insert(row, t)
	end
	for _, kmh in { 70, 110 } do -- turned in 1.5 s, half gas
		local w = make(id, kmh)
		w:run(1.5, { throttle = 0.3, steer = 1 })
		table.insert(row, w:heading())
	end
	for _, kmh in { 50, 80, 120 } do -- the most sideways, in g of the game, that it holds with full steering while the gas keeps the speed; and its slide
		local w, sum, n = make(id, kmh), 0, 0
		for i = 1, 150 do
			w:step({ throttle = math.clamp((kmh - w:kmh()) * 0.3, 0, 0.6), steer = 1 }, 60)
			if i > 60 then sum += math.abs(w.body.spin.Y) * w.body.velocity.Magnitude / W.GRAVITY n += 1 end
		end
		table.insert(row, sum / n) table.insert(row, w:slip())
	end
	for _, kmh in { 40, 60, 80, 100 } do -- gas and steering flat for 2.5 s: the most slide
		local w, most = make(id, kmh), 0
		for i = 1, 150 do w:step({ throttle = 1, steer = math.min(i / 12, 1) }, 60) most = math.max(most, math.abs(w:slip())) end
		table.insert(row, most)
	end
	for _, kmh in { 70, 100 } do -- 0.4 s of handbrake, then gas: the most slide, slide after 1.6 s, and s until it is straight after letting go
		local w, most = make(id, kmh), 0
		for i = 1, 120 do
			local pull = i < 24
			w:step({ throttle = if pull then 0 else 0.8, steer = if pull then 1 else 0.3, handbrake = pull }, 60)
			most = math.max(most, math.abs(w:slip()))
		end
		table.insert(row, most) table.insert(row, math.abs(w:slip()))
		local back = 0
		for i = 1, 240 do w:step({ throttle = 0.3, steer = 0 }, 60) if math.abs(w:slip()) > 4 then back = i / 60 end end
		table.insert(row, back)
	end
	for _, brake in { 0, 1 } do -- in a bend at 100 km/h: lift, brake
		local w = make(id, 100)
		w:run(1, { throttle = 0.5, steer = 0.5 })
		table.insert(row, w:run(1.2, { throttle = 0, brake = brake, steer = 0.5 }))
	end
	do -- braking 100 to 0
		local w = make(id, 100) local from = w.body.cframe.Position
		while w:kmh() > 2 do w:step({ throttle = 0, brake = 1, steer = 0 }, 60) end
		table.insert(row, (w.body.cframe.Position - from).Magnitude)
	end
	return row
end
print(`traction control {traction}{if upgraded then ", every upgrade" else ""}`)
local head = "car    "
for _, name in { "0-100", "turn70", "turn110", "g50", "sl50", "g80", "sl80", "g120", "sl120", "gas40", "gas60", "gas80", "gas100", "hb70", "hold", "back", "hb100", "hold", "back", "lift", "brkbend", "brk m" } do head ..= string.format("%8s", name) end
print(head)
for _, id in ORDER do
	for i = 2, math.max(#args, 2) do
		try = if i > 2 then trying(args[i]) else nil
		local line = string.format("%-7s", id)
		for k, x in measure(id) do line ..= " " .. (if k == 4 or k == 6 or k == 8 then string.format("%7.2f", x) else cell(x)) end
		print(line .. (if i > 2 then "  " .. args[i] else ""))
	end
end
