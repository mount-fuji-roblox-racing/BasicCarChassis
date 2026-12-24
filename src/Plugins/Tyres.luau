-- WHAT THE TYRES TELL YOU: squeal, smoke and black lines, and the wind. The squeal comes before the grip runs out, on
-- purpose: it is the warning. Only the driver sees and hears it for now.
local Types = require("../Types")
local Input = require("../Input")
local SoundIds = require("../SoundIds")
local Units = require("../Sim/Units")

local SQUEAL_FROM, SQUEAL_FULL = 1.2, 7 -- m/s a tyre slides over the road
local SMOKE_FROM, SMOKE_FULL, SMOKE_MOST = 3.5, 11, 45 -- m/s, m/s, puffs a second for each wheel
local MARK_FROM = 2.8 -- m/s
local MARK_WIDE, MARK_LASTS = 0.75, 14 -- studs, s
local WIND_FULL = 50 -- m/s

local function share(x: number, from: number, to: number): number
	return math.clamp((x - from) / (to - from), 0, 1)
end

local function tyres(root: BasePart)
	local made: { Instance } = {}
	local function keep(new: any, parent: Instance): any
		new.Parent = parent
		table.insert(made, new)
		return new
	end
	local function loop(id: number): Sound
		local sound = Instance.new("Sound")
		sound.SoundId, sound.Looped, sound.Volume = `rbxassetid://{id}`, true, 0
		sound.RollOffMinDistance = 30
		keep(sound, root)
		sound:Play()
		return sound
	end
	local squeal, wind = loop(SoundIds.squeal), loop(SoundIds.wind)

	-- For each wheel: where it touches the road, with a trail across it and a smoke maker
	local wheels: { [string]: any } = {}
	for _, name in { "FL", "FR", "RL", "RR" } do
		local middle = Instance.new("Attachment")
		local left, right = Instance.new("Attachment"), Instance.new("Attachment")
		for _, each in { middle, left, right } do
			keep(each, root)
		end
		local mark = Instance.new("Trail")
		mark.Attachment0, mark.Attachment1 = left, right
		mark.Color, mark.Transparency = ColorSequence.new(Color3.fromRGB(16, 16, 17)), NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(0.8, 0.55), NumberSequenceKeypoint.new(1, 1) })
		mark.Lifetime, mark.MinLength, mark.FaceCamera, mark.LightInfluence = MARK_LASTS, 0.6, false, 1
		mark.Enabled = false
		keep(mark, root)
		local smoke = Instance.new("ParticleEmitter")
		smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
		smoke.Rate, smoke.Lifetime, smoke.Speed = 0, NumberRange.new(0.7, 1.5), NumberRange.new(1, 4)
		smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 7) })
		smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.72), NumberSequenceKeypoint.new(1, 1) })
		smoke.Color, smoke.LightInfluence = ColorSequence.new(Color3.fromRGB(225, 226, 230)), 1
		smoke.SpreadAngle, smoke.Rotation, smoke.RotSpeed = Vector2.new(40, 40), NumberRange.new(0, 360), NumberRange.new(-60, 60)
		smoke.Acceleration, smoke.Drag = Vector3.new(0, 5, 0), 2
		keep(smoke, middle)
		wheels[name] = { middle = middle, left = left, right = right, mark = mark, smoke = smoke }
	end

	-- Moved to somewhere else in the middle of a slide: no black line all the way there
	local ignore = {}
	for _, action in { "restart", "back on road", "practice pad" } do
		table.insert(ignore, Input.on(action, function()
			for _, parts in wheels do
				parts.mark.Enabled = false
				parts.mark:Clear()
			end
		end))
	end

	return {
		update = function(state: Types.State)
			local most = 0
			for name, parts in wheels do
				local wheel = state.wheels[name]
				local sliding = if wheel.load > 0 then wheel.slide else 0
				most = math.max(most, sliding)
				parts.mark.Enabled = sliding > MARK_FROM
				parts.smoke.Rate = SMOKE_MOST * share(sliding, SMOKE_FROM, SMOKE_FULL)
				if sliding > MARK_FROM then
					-- Under the wheel, which has moved up or down by its travel
					local weld = root:FindFirstChild(`{name} Still`) :: any
					local radius = (weld.Part1.Parent.Parent.Spins:FindFirstChild("Wheel") :: BasePart).Size.Y / 2
					local at = weld.C0.Position - Vector3.new(0, radius - 0.08, 0)
					parts.middle.Position = at
					parts.left.Position, parts.right.Position = at - Vector3.new(MARK_WIDE / 2, 0, 0), at + Vector3.new(MARK_WIDE / 2, 0, 0)
				end
			end
			local worn = state.tyres ~= nil and state.tyres.worn -- worn ones squeal sooner and louder
			squeal.Volume = (if worn then 0.8 else 0.55) * share(most, SQUEAL_FROM * (if worn then 0.5 else 1), SQUEAL_FULL)
			squeal.PlaybackSpeed = 0.9 + 0.12 * share(most, SQUEAL_FROM, SQUEAL_FULL * 2)
			local speed = Units.toMetres(root.AssemblyLinearVelocity.Magnitude)
			wind.Volume = 0.6 * math.min(speed / WIND_FULL, 1) ^ 2
		end,
		stop = function()
			for _, stopListening in ignore do
				stopListening()
			end
			for _, each in made do
				each:Destroy()
			end
		end,
	}
end

return tyres :: Types.Plugin
