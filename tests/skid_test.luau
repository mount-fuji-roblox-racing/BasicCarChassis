-- When tyres leave black lines, and how dark. The car slides a little all the time: only a big slide may show.
local Skid = require("../src/Skid")
local setup = require("../src/Setups")[1].changes -- "Tarmac drift", the one the game uses
local W = require("./world")

-- A wheel at kmh that slides angle deg sideways. spinning: how much faster the tread goes than the road, as a share
local function wheel(kmh: number, angle: number, spinning: number?): any
	local speed = kmh / 3.6
	local across, rolling = speed * math.sin(math.rad(angle)), speed * math.cos(math.rad(angle))
	local along = rolling * (spinning or 0)
	return { load = 1, across = across, rolling = rolling, slide = math.sqrt(across * across + along * along) }
end

-- Keeps that up for a second. Returns how dark the line is then
local function dark(of: any): number
	local skid = Skid.new()
	for _ = 1, 60 do
		skid:step(of, 1 / 60)
	end
	return skid.dark
end

local tests = {}

tests["an ordinary drift leaves nothing"] = function()
	for _, kmh in { 40, 80, 120 } do
		assert(dark(wheel(kmh, 25, 0.2)) == 0, `line at {kmh} km/h`)
	end
end

tests["a big slide leaves a line and a bigger one a darker line"] = function()
	local some, more = dark(wheel(80, 45)), dark(wheel(80, 60))
	assert(some > 0 and some < 0.4, `45 deg: {some}`)
	assert(more > some, `60 deg: {more}`)
	assert(dark(wheel(80, 85)) == 1, "sideways is not the darkest")
end

tests["a burnout and locked wheels leave a line"] = function()
	assert(dark({ load = 1, across = 0, rolling = 0, slide = 12 }) > 0, "burnout")
	assert(dark({ load = 1, across = 0, rolling = 20, slide = 20 }) > 0, "locked")
end

tests["nothing at walking pace or in the air"] = function()
	assert(dark(wheel(15, 80)) == 0, "slow")
	local flying = wheel(80, 80)
	flying.load = 0
	assert(dark(flying) == 0, "in the air")
end

tests["a short flick leaves nothing"] = function()
	local skid = Skid.new()
	for _ = 1, 3 do -- 0.05 s
		skid:step(wheel(80, 50), 1 / 60)
	end
	assert(skid.dark == 0)
end

tests["the line does not flicker at the edge"] = function()
	local skid, changes, was = Skid.new(), 0, false
	for frame = 1, 240 do
		skid:step(wheel(80, 39 + 3 * math.sin(frame / 3)), 1 / 60)
		if skid.on ~= was then
			changes, was = changes + 1, skid.on
		end
	end
	assert(changes == 1, `{changes} changes`)
end

-- The real car in a fast bend, right at what its tyres can do
tests["cornering hard leaves nothing"] = function()
	local world = W.new({ kmh = 90, setup = setup })
	local skids = { FL = Skid.new(), FR = Skid.new(), RL = Skid.new(), RR = Skid.new() }
	for _ = 1, 120 do
		world:step({ throttle = 0.4, steer = 0.6 }, 60)
		for name, skid in skids do
			skid:step(world.result.wheels[name], 1 / 60)
			assert(not skid.on, `{name} at {world:slip()} deg`)
		end
	end
end

return tests
