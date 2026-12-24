-- HOW LOUD EACH KIND OF SOUND IS. A sound joins a group; the player sets the group. "engine", "tyres" and "wind" are the car's, a
-- game can have more of its own.
local SoundService = game:GetService("SoundService")

local Loud = {}

local groups: { [string]: SoundGroup } = {}

function Loud.group(name: string): SoundGroup
	local group = groups[name]
	if not group then
		group = Instance.new("SoundGroup")
		group.Name, group.Volume = `Loud {name}`, 1
		group.Parent = SoundService
		groups[name] = group
	end
	return group
end

-- share: 0 to 1. To the ear half as loud is much less than half the volume
function Loud.set(name: string, share: number)
	Loud.group(name).Volume = share ^ 1.6
end

return Loud
