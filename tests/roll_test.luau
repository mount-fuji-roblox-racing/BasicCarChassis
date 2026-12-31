-- A car that slides fully sideways stays on its wheels, also the narrow ones and with all tyre upgrades (GameBrain's Upgrades:
-- grip x 1.27, weight x 0.91). Before the roll guard they rolled over from 60 to 90 km/h.
local W = require("./world")
local Setups = require("../src/Setups") :: any
local near = W.near

local place: any = { Name = "CarSpecs" }
function place.GetService() return place end
function place.WaitForChild() return place end
local extra = { game = place, modules = { CarSpecs = require("../src/CarSpecs") } }

-- Measured on the models in Studio, 23 Dec 2026: track front and rear, wheelbase, radius, height of the middle. The three that tip most easily, and the start car
local SIZES = { AE86 = { 1.418, 1.413, 2.4, 0.292, 0.7 }, EK9 = { 1.451, 1.448, 2.608, 0.286, 0.7 }, C718 = { 1.516, 1.509, 2.474, 0.336, 0.695 }, GT86 = { 1.507, 1.507, 2.572, 0.313, 0.7 },
	-- These have a setup of their own, with more grip far sideways, and so has the C718
	GTR = { 1.693, 1.649, 2.677, 0.344, 0.7 }, EXS = { 1.524, 1.534, 2.373, 0.307, 0.7 }, A4C = { 1.623, 1.584, 2.38, 0.321, 0.7 }, A110 = { 1.555, 1.555, 2.42, 0.316, 0.7 },
	EVO3 = { 1.481, 1.481, 2.518, 0.31, 0.7 }, EVO4 = { 1.509, 1.509, 2.515, 0.31, 0.7 }, GC8 = { 1.461, 1.456, 2.521, 0.305, 0.7 },
	R35 = { 1.588, 1.586, 2.769, 0.356, 0.7 }, FD3SK = { 1.558, 1.53, 2.429, 0.32, 0.7 }, FD3S = { 1.462, 1.462, 2.429, 0.317, 0.7 },
	-- the seven of 26 December, from their files
	S15 = { 1.441, 1.441, 2.514, 0.283, 0.7 },
	S2K = { 1.493, 1.490, 2.408, 0.313, 0.7 },
	R34C = { 1.506, 1.550, 2.662, 0.328, 0.7 },
	R34Z = { 1.519, 1.519, 2.659, 0.320, 0.7 },
	NSX = { 1.647, 1.593, 2.630, 0.344, 0.7 },
	F488 = { 1.681, 1.648, 2.650, 0.340, 0.7 },
	AMV = { 1.624, 1.608, 2.697, 0.349, 0.7 },
	-- the eight of the evening of 26 December, from their mods
	R8 = { 1.698, 1.670, 2.650, 0.343, 0.7 },
	M4 = { 1.629, 1.649, 2.812, 0.335, 0.7 },
	HURA = { 1.660, 1.630, 2.621, 0.344, 0.7 },
	LC5 = { 1.550, 1.695, 2.870, 0.371, 0.7 },
	RZ34 = { 1.554, 1.566, 2.550, 0.345, 0.7 },
	Z33 = { 1.555, 1.550, 2.643, 0.330, 0.7 },
	FC3S = { 1.450, 1.450, 2.440, 0.300, 0.7 },
	FD3SR = { 1.473, 1.473, 2.432, 0.312, 0.7 },
	-- the five of 29 December, from their models. The MRS has smaller tyres in front (0.294)
	EVOX = { 1.510, 1.505, 2.650, 0.334, 0.7 },
	S15S = { 1.470, 1.460, 2.525, 0.297, 0.7 },
	MRS = { 1.479, 1.467, 2.450, 0.308, 0.7 },
	GT86S = { 1.555, 1.577, 2.576, 0.312, 0.7 },
	NA8 = { 1.422, 1.423, 2.264, 0.280, 0.7 },
	-- the ten of the land war, 31 December
	A80 = { 1.508, 1.508, 2.559, 0.329, 0.7 },
	EVO6 = { 1.510, 1.505, 2.510, 0.309, 0.7 },
	R34S = { 1.550, 1.540, 2.675, 0.325, 0.7 },
	NSXR = { 1.510, 1.530, 2.530, 0.327, 0.7 },
	C992 = { 1.640, 1.631, 2.457, 0.350, 0.7 },
	S14R = { 1.524, 1.520, 2.528, 0.307, 0.7 },
	FN2 = { 1.513, 1.516, 2.636, 0.332, 0.7 },
	SW20 = { 1.470, 1.450, 2.390, 0.314, 0.7 },
	DBS = { 1.564, 1.595, 2.743, 0.348, 0.7 },
	ST185 = { 1.510, 1.521, 2.525, 0.290, 0.7 },
	-- our own two on the GT86, 31 December: its wheels
	SHIO = { 1.507, 1.507, 2.572, 0.313, 0.7 },
	ARASHI = { 1.507, 1.507, 2.572, 0.313, 0.7 },
}

local function sideways(id: string, kmh: number, angle: number, yaw: number, upgraded: boolean, guard: number?): (number, any)
	local before = { W.TRACK, W.REAR_TRACK, W.WHEELBASE, W.RADIUS, W.MIDDLE }
	W.TRACK, W.REAR_TRACK, W.WHEELBASE, W.RADIUS, W.MIDDLE = table.unpack(SIZES[id])
	local settings = load(`src/Cars/{id}`, extra)
	local w = W.new({ kmh = kmh, settings = settings, setup = Setups[1].changes, change = function(s)
		for key, value in settings.own or {} do s[key] = value end
		if settings.own then -- as Tuning does it: over the setup of all cars
			s.tyreNumbers = table.clone(s.tyreNumbers)
			s.tyreNumbers.rear = table.clone(s.tyreNumbers.rear)
			s.tyreNumbers.rear.sideFast, s.tyreNumbers.rear.powerLoss = 1, 1
		end
		s.rollGuard = guard or s.rollGuard
		if upgraded then
			s.grip *= 1.27
			s.mass *= 0.91
			s.inertia *= 0.91
		end
	end })
	W.TRACK, W.REAR_TRACK, W.WHEELBASE, W.RADIUS, W.MIDDLE = table.unpack(before)
	w:run(0.3, { throttle = 0.2, steer = 0 })
	w.body.cframe *= CFrame.Angles(0, math.rad(angle), 0)
	w.body.spin = Vector3.new(0, math.rad(yaw), 0)
	local lean = 0
	for _ = 1, 120 do
		w:step({ throttle = 0, steer = 0 }, 60)
		lean = math.max(lean, math.deg(math.acos(math.clamp(w.body.cframe.UpVector.Y, -1, 1))))
	end
	return lean, w
end

return {
	["sideways at 60 to 150 km/h with every upgrade, no car leans more than 12 deg"] = function()
		for id in SIZES do
			for _, kmh in { 60, 90, 120, 150 } do
				for _, at in { { 45, 120 }, { 90, 60 }, { -90, -60 } } do
					local lean = sideways(id, kmh, at[1], at[2], true)
					assert(lean < 12, `{id} leans {lean} deg from {kmh} km/h, at {at[1]} deg`)
				end
			end
		end
	end,
	["without the guard it does roll over: that is what this is for"] = function()
		assert(sideways("AE86", 120, 90, 60, true, 0) > 60)
	end,
	["in a hard bend on the start car the guard changes nothing"] = function()
		local ends = {}
		for i, guard in { 0, 0.6 } do
			local w = W.new({ kmh = 80, setup = Setups[1].changes, change = function(s) s.rollGuard = guard end })
			w:run(1.5, { throttle = 0.4, steer = 0.7 })
			ends[i] = w.body.cframe.Position
		end
		near((ends[1] - ends[2]).Magnitude, 0, 0.05, "m apart")
	end,
}
