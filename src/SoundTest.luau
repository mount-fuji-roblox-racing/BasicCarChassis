-- LISTENING TO THE ENGINE WITHOUT DRIVING. The page SOUNDS in the debug menu picks one of these, and Plugins/Sounds plays that in
-- place of the real engine. Only what you hear: the car does not change. Kept for the next car, so that you can compare them.
local SoundTest = {}

local UP, DOWN = 5, 4 -- s from low to high revs, and back
local HOLD = 1.2 -- s at the limiter, and at idle, in "whole"
local ABOVE_IDLE = 2.7 -- times the idle revs: from here no idle is mixed in (see Plugins/Sounds)

export type Heard = { rpm: number, throttle: number, limiting: boolean }

SoundTest.ALL = {
	{ id = "idle", name = "IDLE" }, { id = "rev", name = "REV (GAS)" }, { id = "release", name = "RELEASE" },
	{ id = "limiter", name = "LIMITER" }, { id = "whole", name = "ALL IN TURN" },
}
SoundTest.now = nil :: string? -- nil: the real engine
local since = 0

function SoundTest.pick(id: string?)
	SoundTest.now = if SoundTest.now == id then nil else id
	since = os.clock()
end

-- What the engine would do, time s after it was picked. idle, redline: rpm of this car
function SoundTest.at(id: string, time: number, idle: number, redline: number): Heard
	local low = math.min(idle * ABOVE_IDLE, redline * 0.6)
	if id == "idle" then
		return { rpm = idle, throttle = 0, limiting = false }
	elseif id == "limiter" then
		return { rpm = redline, throttle = 1, limiting = true }
	elseif id == "whole" then
		local at = time % (HOLD + UP + HOLD + DOWN)
		if at < HOLD then
			return { rpm = idle, throttle = 0, limiting = false }
		elseif at < HOLD + UP then
			return { rpm = idle + (redline - idle) * (at - HOLD) / UP, throttle = 1, limiting = false }
		elseif at < HOLD + UP + HOLD then
			return { rpm = redline, throttle = 1, limiting = true }
		end
		return { rpm = redline + (idle - redline) * (at - HOLD - UP - HOLD) / DOWN, throttle = 0, limiting = false }
	end
	-- One loop alone, slowly up and down
	local at = time % (UP + DOWN)
	local share = if at < UP then at / UP else 1 - (at - UP) / DOWN
	return { rpm = low + (redline - low) * share, throttle = if id == "rev" then 1 else 0, limiting = false }
end

-- nil: play the real engine
function SoundTest.heard(idle: number, redline: number): Heard?
	return if SoundTest.now then SoundTest.at(SoundTest.now, os.clock() - since, idle, redline) else nil
end

return SoundTest
