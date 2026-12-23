-- The handling targets of the plan, on flat ground. Open loop: nobody corrects anything.
local W = require("./world")
local near = W.near

local function rolling(kmh: number, options: any?): any
	local o = options or {}
	o.kmh = kmh
	local w = W.new(o)
	w:run(0.3, { throttle = 0.25, steer = 0 })
	return w
end

return {
	["steering: turns within 0.1 s of the key at 80 km/h"] = function()
		local w = rolling(80)
		local steer, time = 0, 0
		while math.abs(w.body.spin.Y) < math.rad(3) do
			steer = math.min(1, steer + w.settings.steerPressRate / 60) -- as a key does it
			w:step({ throttle = 0.3, steer = steer }, 60)
			time += 1 / 60
			assert(time <= 0.1, `still straight after {time} s`)
		end
	end,
	["slide: 25 deg at 80 km/h goes away with the keys let go, and does not flick the other way"] = function()
		for _, spin in { 0, 40 } do
			local w = rolling(80)
			w.body.cframe *= CFrame.Angles(0, math.rad(25), 0)
			w.body.spin = Vector3.new(0, math.rad(spin), 0)
			local back = 0
			for _ = 1, 90 do
				w:step({ throttle = 0.2, steer = 0 }, 60)
				back = math.min(back, w:slip())
			end
			near(w:slip(), 0, 2, "deg left after 1.5 s")
			assert(back > -4, `flicked {back} deg the other way`)
		end
	end,
	["power slide: full throttle in a bend gives 16 to 45 deg at 60 and 70 km/h, and comes back"] = function()
		for side, kmh in { [-1] = 60, [1] = 70 } do
			local w = rolling(kmh)
			local most = w:run(2.5, { throttle = 1, steer = side })
			assert(most > 16 and most < 45, `{most} deg`)
			w:run(1.5, { throttle = 0.3, steer = 0 })
			near(w:slip(), 0, 3, "deg after letting go")
		end
	end,
	["without power the same corner hardly slides"] = function()
		assert(rolling(70):run(2.5, { throttle = 0.3, steer = 1 }) < 10)
	end,
	["handbrake: swings the tail out, and it comes back"] = function()
		for _, kmh in { 60, 90 } do
			local w = rolling(kmh)
			w:run(0.5, { throttle = 0, steer = 1, handbrake = true })
			local most = w:run(1, { throttle = 1, steer = 1 })
			assert(most > 18 and most < 60, `{most} deg from {kmh} km/h`)
			w:run(2, { throttle = 0.3, steer = 0 })
			near(w:slip(), 0, 3, "deg after letting go")
		end
	end,
	["countersteering never throws it the other way: a flick on full throttle stays under 35 deg"] = function()
		for _, kmh in { 60, 85, 110, 140 } do
			local w = rolling(kmh)
			w:run(0.4, { throttle = 1, steer = 1 })
			local most = w:run(0.7, { throttle = 1, steer = -1 })
			most = math.max(most, w:run(2, { throttle = 1, steer = 0 }))
			assert(most < 35, `{most} deg from {kmh} km/h`)
			near(w:slip(), 0, 3, `deg at the end, from {kmh} km/h`)
		end
	end,
	["braking or lifting off in a bend slides, but does not spin"] = function()
		for _, kmh in { 80, 120 } do
			for _, press in { { throttle = 0, steer = 0.5, brake = 1 }, { throttle = 0, steer = 0.5 } } do
				local w = rolling(kmh)
				w:run(1, { throttle = 0.6, steer = 0.5 })
				assert(w:run(1, press) < 45)
			end
		end
	end,
	["braking: 100 to 0 in a straight line, in 22 to 32 m"] = function()
		local w = W.new({ kmh = 100 })
		w:run(4, { throttle = 0, brake = 1, steer = 0 })
		near(w.body.cframe.Position.Magnitude, 27, 5, "m")
		near(w:heading(), 0, 0.5, "deg turned")
		near(w:kmh(), 0, 0.5, "km/h")
	end,
	["a 1 m drop settles in one bounce, with no spin"] = function()
		local w = W.new({ kmh = 60, height = 1 })
		local bounces, wasUp = 0, false
		for _ = 1, 120 do
			w:step({ throttle = 0.3, steer = 0 }, 60)
			local up = true
			for _, wheel in w.car.wheels do up = up and wheel.load == 0 end
			if up and not wasUp then bounces += 1 end
			wasUp = up
		end
		assert(bounces <= 2, `{bounces} times in the air`) -- the drop itself is the first
		near(w.body.cframe.Position.Y, W.MIDDLE, 0.03, "m up")
		near(w:heading(), 0, 1, "deg turned")
	end,
	["parked on a 10 deg slope for 60 s, it moves under 5 cm, along and across"] = function()
		for _, across in { false, true } do
			local w = W.new({ slope = 10, across = across })
			w:run(1, { throttle = 0, steer = 0, handbrake = true })
			local from = w.body.cframe.Position
			w:run(60, { throttle = 0, steer = 0, handbrake = true })
			near((w.body.cframe.Position - from).Magnitude, 0, 0.05, "m")
		end
	end,
	["the same drive at 30, 60 and 144 fps ends within 1%"] = function()
		local far = {}
		for _, fps in { 30, 60, 144 } do
			local w = W.new({ kmh = 40 })
			w:run(2, { throttle = 1, steer = 0 }, fps)
			w:run(1, { throttle = 0.6, steer = 0.4 }, fps)
			w:run(1, { throttle = 0, brake = 0.6, steer = 0 }, fps)
			table.insert(far, w.body.cframe.Position)
		end
		near((far[1] - far[2]).Magnitude / far[2].Magnitude, 0, 0.01, "30 against 60")
		near((far[3] - far[2]).Magnitude / far[2].Magnitude, 0, 0.01, "144 against 60")
	end,
	["speed, near the real GT86: 0 to 100 km/h in 6 to 7.6 s, and 226 at the top"] = function()
		local w, time = W.new({}), 0
		while w:kmh() < 100 do
			w:step({ throttle = 1, steer = 0 }, 60)
			time += 1 / 60
			assert(time < 7.6, "too slow")
		end
		assert(time > 6, `{time} s`)
		w:run(90, { throttle = 1, steer = 0 })
		near(w:kmh(), 226, 2, "km/h")
		near(w:heading(), 0, 0.5, "deg turned")
	end,
	["reset puts everything back to standing still"] = function()
		local w = rolling(90)
		w:run(1, { throttle = 1, steer = 1 })
		local Car = require("../src/Sim/Car")
		Car.reset(w.car)
		assert(w.car.engine.gear == 1 and w.car.swing == 0 and w.car.sliding == 0 and w.car.wheels[3].spin == 0)
	end,
}
