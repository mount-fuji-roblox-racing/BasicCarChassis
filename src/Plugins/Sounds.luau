-- THE ENGINE'S SOUND. Two loops, idle and engine: more revs, higher pitch.
-- Engine and handbrake lever. Only the driver hears them.
local Types = require("../Types")

local SoundIds = require("../SoundIds")

local function sounds(root: BasePart)
	local made: { Sound } = {}
	local function sound(id: number, looped: boolean): Sound
		local new = Instance.new("Sound")
		new.SoundId = `rbxassetid://{id}`
		new.Looped = looped
		new.Volume = if looped then 0 else 0.5
		new.RollOffMinDistance = 30
		new.Parent = root
		if looped then
			new:Play()
		end
		table.insert(made, new)
		return new
	end
	local engine, idle, lever = sound(SoundIds.engine, true), sound(SoundIds.idle, true), sound(SoundIds.lever, false)
	local pulled = false

	return {
		update = function(state: Types.State)
			local revs = state.rpm / state.redline
			local low = math.clamp(1 - (revs - 0.15) * 4, 0, 1) -- all idle sound at a standstill, none from 40% revs
			engine.PlaybackSpeed = 0.55 + 1.2 * revs -- FEEL: these two depend on the recording
			engine.Volume = (1 - low) * (0.35 + 0.35 * state.inputs.throttle)
			idle.PlaybackSpeed = 0.85 + revs
			idle.Volume = low * 0.5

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
