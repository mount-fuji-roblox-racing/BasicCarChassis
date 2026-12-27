-- For a new car's numbers: how hard it pulls against the GT86 (GameBrain's Config.PULL: 30 to 110 km/h, no upgrades), 0 to 100, top speed,
-- and with a wanted top speed also the dragArea that gives it. Not a test. lune run tests/pull S15,NSX [245]
local args = require("@lune/process").args
local load = require("./load")
local W = load("tests/world")
local Setups = load("src/Setups")
local place: any = { Name = "CarSpecs" }
function place.GetService() return place end
function place.WaitForChild() return place end
local extra = { game = place, modules = { CarSpecs = load("src/CarSpecs") } }
local function make(id: string, kmh: number, drag: number?): any
	local settings = load(`src/Cars/{id}`, extra)
	local own = settings.own
	return W.new({ kmh = kmh, settings = settings, setup = Setups[1].changes, change = function(s)
		local all: any = { front = {}, rear = {}, shared = {} }
		for _, from in { Setups[1].changes.tyreNumbers, if own then own.tyreNumbers or {} else {} } do
			for part, list in from do for key, value in list do all[part][key] = value end end
		end
		for key, value in own or {} do if key ~= "tyreNumbers" then s[key] = value end end
		s.tyreNumbers = all
		s.dragArea = drag or s.dragArea
	end })
end
local radius = {}
local function build(id: string, kmh: number, drag: number?): any
	if not radius[id] then
		local text = require("@lune/fs").readFile(`src/Cars/{id}.luau`)
		radius[id] = tonumber(string.match(text, "tyreRadius = ([%d%.]+)")) or 0.3128
	end
	local before = W.RADIUS
	W.RADIUS = radius[id]
	local w = make(id, kmh, drag)
	W.RADIUS = before
	return w
end
local function time(id: string, from: number, to: number): number
	local w, t = build(id, from), 0
	while w:kmh() < to and t < 60 do w:step({ throttle = 1, steer = 0 }, 60) t += 1 / 60 end
	return t
end
local function top(id: string, drag: number?): number
	local w = build(id, 150, drag)
	for _ = 1, 60 * 60 do w:step({ throttle = 1, steer = 0 }, 60) end
	return w:kmh()
end
local usual = time("GT86", 30, 110)
for _, id in string.split(args[1] or "GT86", ",") do
	print(string.format("%-6s pull %.2f   0-100 %.1f s   top %.0f km/h", id, usual / time(id, 30, 110), time(id, 0, 100), top(id)))
	local want = tonumber(args[2])
	if want then
		local low, high = 0.3, 2
		for _ = 1, 9 do
			local middle = (low + high) / 2
			if top(id, middle) > want then low = middle else high = middle end
		end
		print(string.format("       dragArea %.2f gives %.0f km/h", (low + high) / 2, want))
	end
end
