-- THE ENGINE'S SOUND, and the handbrake lever. Every car has its own loops (EngineSounds): idle, rev with the foot down, release with
-- the foot off, and the limiter. Each plays as fast as the engine turns. Only the driver hears them.
local Types = require("../Types")

local EngineSounds = require("../EngineSounds")
local Loud = require("../Loud")
local SoundIds = require("../SoundIds")
local SoundTest = require("../SoundTest")

local IDLE_UNTIL, IDLE_GONE = 1.3, 2.6 -- times the idle revs: all idle sound below, none above
local LOUD, QUIET = 0.7, 0.4 -- FEEL: volume at the redline, and just above idle
local LIMITER_VOLUME, LIMITER_HOLDS = 0.35, 0.12 -- s: the limiter flickers, its sound should not
local SMOOTH = 0.06 -- s, from foot down to foot off

local function sounds(root: BasePart)
	local made: { Sound } = {}
	local function sound(id: number, looped: boolean): Sound
		local new = Instance.new("Sound")
		new.SoundId = `rbxassetid://{id}`
		new.Looped = looped
		new.Volume = if looped then 0 else 0.5
		new.RollOffMinDistance = 30
		new.SoundGroup = Loud.group("engine")
		new.Parent = root
		if looped then
			new:Play()
		end
		table.insert(made, new)
		return new
	end
	-- The game writes on the car which one it is
	local own = EngineSounds[((root.Parent :: Instance):GetAttribute("CarId") :: any) or "GT86"] or EngineSounds.GT86
	local idle, rev, release = sound(own.idle[1], true), sound(own.rev[1], true), sound(own.release[1], true)
	local limiter = if own.limiter then sound(own.limiter[1], true) else nil
	local lever = sound(SoundIds.lever, false)
	local pulled, foot, before, limited = false, 0, os.clock(), -1

	return {
		update = function(state: Types.State)
			local now = os.clock()
			local test = SoundTest.heard(state.settings.idle, state.redline)
			foot += ((if test then test.throttle else state.inputs.throttle) - foot) * math.min((now - before) / SMOOTH, 1)
			before = now
			local rpm = math.max(if test then test.rpm else state.rpm, 1)
			local low = math.clamp((IDLE_GONE - rpm / state.settings.idle) / (IDLE_GONE - IDLE_UNTIL), 0, 1)
			local loud = (1 - low) * (QUIET + (LOUD - QUIET) * math.min(rpm / state.redline, 1))
			idle.PlaybackSpeed, rev.PlaybackSpeed, release.PlaybackSpeed = rpm / own.idle[2], rpm / own.rev[2], rpm / own.release[2]
			idle.Volume = low * 0.5 * own.idle[3]
			rev.Volume, release.Volume = loud * math.sqrt(foot) * own.rev[3], loud * 0.7 * math.sqrt(1 - foot) * own.release[3]
			if limiter then
				if if test then test.limiting else state.engine.limiting then
					limited = now
				end
				limiter.Volume = if now - limited < LIMITER_HOLDS and limited >= 0 then LIMITER_VOLUME * own.limiter[2] else 0
			end

			if state.inputs.handbrake ~= pulled then
				pulled = state.inputs.handbrake
				lever:Play()
			end
		end,
		stop = function()
			for _, each in made do
				each:Destroy()
			end
		end,
	}
end

return sounds :: Types.Plugin
