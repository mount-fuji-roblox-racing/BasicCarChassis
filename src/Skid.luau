-- WHEN A TYRE LEAVES A BLACK LINE, and how dark it is. Our cars slide a little almost all the time, so an ordinary drift
-- leaves nothing: only a big slide, locked wheels or a lot of wheelspin do. Same idea and numbers as ACBW's marks.
-- Nothing of Roblox in here, so it is tested. How the line looks: Plugins/Tyres.
local Skid = {}
Skid.__index = Skid

-- FEEL. How far a tyre is pushed: 1 is where a line starts. Fewer lines: raise ANGLE and SPIN
local ANGLE = 38 -- deg sideways that is enough by itself. A normal drift is 20 to 33
local SPIN = 0.8 -- wheelspin or locking that is enough by itself: the tread this share faster or slower than the road
local DARKEST = 1.8 -- pushed this far, the line is as dark as it gets
local STOPS = 0.85 -- a line that has started goes on until here, so that it does not flicker
local SLOWEST = 8 -- m/s that the rubber must be dragged over the road
local CALM = 5.3 -- m/s. On a slower road wheelspin counts as if it were this fast
local DELAY = 0.12 -- s. A quick flick leaves nothing

export type Skid = typeof(setmetatable({} :: { push: number, on: boolean, dark: number }, Skid))

-- One for each wheel. on: it leaves a line. dark: 0 (just started) to 1
function Skid.new(): Skid
	return setmetatable({ push = 0, on = false, dark = 0 }, Skid)
end

-- wheel: what the car says about it (Types.WheelResult)
function Skid.step(self: Skid, wheel: { load: number, slide: number, across: number, rolling: number }, dt: number)
	if wheel.load <= 0 then
		self.push, self.on, self.dark = 0, false, 0
		return
	end
	local road = math.abs(wheel.rolling)
	local angle = math.deg(math.atan2(math.abs(wheel.across), math.max(road, 0.1)))
	local spin = math.sqrt(math.max(wheel.slide ^ 2 - wheel.across ^ 2, 0)) / math.max(road, CALM)
	local push = math.sqrt((angle / ANGLE) ^ 2 + (spin / SPIN) ^ 2)
	self.push += (push - self.push) * (1 - math.exp(-dt / DELAY))
	self.on = wheel.slide > SLOWEST and self.push > (if self.on then STOPS else 1)
	self.dark = if self.on then math.clamp((self.push - 1) / (DARKEST - 1), 0, 1) else 0
end

return Skid
