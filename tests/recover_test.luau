local Recover = require("../src/Recover")
local fixtures = require("./fixtures")
local near = fixtures.near

local GOOD, HERE = CFrame.new(5, 0, 0), CFrame.new(9, 0, 0)

-- Run it for some seconds. Returns what it decided, and when
local function run(recover: any, seconds: number, upright: number, wheelsDown: number, speed: number, place: CFrame?): (string?, number)
	for frame = 1, math.round(seconds * 60) do
		local what = Recover.decide(recover, upright, wheelsDown, speed, place or HERE, 1 / 60)
		if what then
			return what, frame / 60
		end
	end
	return nil, seconds
end

return {
	["on its side: flips after 1.5 s"] = function()
		local what, time = run(Recover.new(), 5, 0, 0, 0)
		assert(what == "flip", tostring(what))
		near(time, 1.5, 0.02, "s")
	end,
	["hanging with one wheel on the road: flips"] = function()
		assert(run(Recover.new(), 5, 0.95, 1, 0) == "flip")
	end,
	["leaves a car alone that still moves, stands, or flies"] = function()
		assert(run(Recover.new(), 5, 0, 0, 6) == nil, "still rolling")
		assert(run(Recover.new(), 5, 0.9, 4, 0) == nil, "parked on a slope")
		assert(run(Recover.new(), 5, 1, 0, 20) == nil, "a jump")
	end,
	["a moment upside down is not stuck"] = function()
		local recover = Recover.new()
		for _ = 1, 5 do
			assert(run(recover, 1, -1, 0, 0) == nil)
			assert(run(recover, 0.1, 1, 4, 0) == nil)
		end
	end,
	["stuck again soon after: back to where it last stood"] = function()
		local recover = Recover.new()
		run(recover, 1, 1, 4, 10, GOOD)
		assert(run(recover, 5, 0, 0, 0) == "flip")
		assert(run(recover, 5, 0, 0, 0) == "back")
		assert(recover.good == GOOD, "remembers the good place, not this one")
	end,
	["the wheels are a frame behind: remembers where they were"] = function()
		local recover = Recover.new()
		run(recover, 1, 1, 4, 10, GOOD)
		Recover.decide(recover, 1, 4, 0, HERE, 1 / 60)
		assert(recover.good == GOOD, tostring(recover.good))
	end,
	["stuck again much later: flips"] = function()
		local recover = Recover.new()
		run(recover, 1, 1, 4, 10, GOOD)
		assert(run(recover, 5, 0, 0, 0) == "flip")
		run(recover, 8, 1, 4, 10, GOOD)
		assert(run(recover, 5, 0, 0, 0) == "flip")
	end,
	["it never stood anywhere: only flips"] = function()
		local recover = Recover.new()
		run(recover, 5, 0, 0, 0)
		assert(run(recover, 5, 0, 0, 0) == "flip")
	end,
	["upright keeps the way it was facing"] = function()
		local up = Vector3.new(0, 1, 0)
		for name, turn in {
			side = CFrame.Angles(0, 0, math.rad(90)),
			roof = CFrame.Angles(0, 0, math.rad(180)),
			nose = CFrame.Angles(math.rad(-90), 0, 0),
			tail = CFrame.Angles(math.rad(90), 0, 0),
		} do
			local facing = CFrame.Angles(0, math.rad(30), 0)
			local got = Recover.upright(facing * turn, Vector3.new(1, 2, 3), up)
			near(got.UpVector:Dot(up), 1, 1e-4, `{name}: up`)
			near(got.LookVector:Dot(facing.LookVector), 1, 1e-4, `{name}: forwards`)
			near((got.Position - Vector3.new(1, 2, 3)).Magnitude, 0, 1e-4, `{name}: place`)
		end
	end,
	["upright follows the slope"] = function()
		local slope = CFrame.Angles(math.rad(20), 0, 0).UpVector
		near(Recover.upright(CFrame.Angles(0, 1, 2), Vector3.zero, slope).UpVector:Dot(slope), 1, 1e-4)
	end,
}
