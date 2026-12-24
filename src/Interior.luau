-- THE PARTS OF THE INTERIOR THAT MOVE: the steering wheel, the needles behind it, and the gear knob. Only for looks.
-- Works out from the car's own parts where each one turns, so it fits every car. It writes the welds (C0) between those parts and
-- the part that the car hangs on. On a player's computer that is not sent to anybody.
-- There are no pedals: they are not parts of their own in the models.
local Interior = {}

local LOCK, RATIO = math.rad(200), 12 -- the most that the steering wheel turns, and how far for a turn of the front wheels
local STEER_TIME, NEEDLE_TIME, KNOB_TIME = 0.05, 0.05, 0.05 -- s to follow
local TILT = math.rad(22) -- all our steering wheels lean this far: the top away from the driver
local SWEEP = math.rad(130) -- the needles, to each side of straight up. 0 is at the lower left
-- The three gauges, from the middle of the part IntNeedle: x to the driver's right, y up, and how long the needle is. Studs.
-- In the models the three needles are one mesh and cannot turn apart, so it is hidden and each gets a part of its own
local GAUGES = {
	revs = { -0.333, 0.0315, 0.118 },
	speed = { 0.2315, 0.0315, 0.118 },
	fuel = { -0.051, 0.0315, 0.062 },
}
local FUEL = math.rad(75) -- always nearly full
local SIDE, THROW = 0.05, 0.06 -- studs that the knob goes sideways and forwards

export type Interior = {
	-- steer: rad at the front wheels, right is positive. The rest may be nil: that part stays. revs and speed: share of their gauge.
	-- gear: 0 is neutral, -1 reverse
	update: (steer: number, revs: number?, speed: number?, gear: number?, dt: number) -> (),
	stop: () -> (), -- everything as it was
}

-- Where the knob is for a gear: 1 3 5 at the front, 2 4 6 at the back, reverse left of them. x to the right, y forwards
function Interior.gate(gear: number): Vector2
	if gear == 0 then
		return Vector2.zero
	elseif gear < 0 then
		return Vector2.new(-1.6, 1)
	end
	return Vector2.new(math.min((gear - 1) // 2 - 1, 1.6), if gear % 2 == 1 then 1 else -1)
end

-- How far the steering wheel turns, rad: nearly all of it early, and softly up to its end
function Interior.wheel(steer: number): number
	return LOCK * math.tanh(steer * RATIO / LOCK)
end

-- The middle of the steering wheel and the way it faces, in the space of `base`. From its rim: some have a flat bottom, so the top counts
local function axle(base: BasePart, rim: BasePart): (Vector3, Vector3)
	local at, radius = base.CFrame:PointToObjectSpace(rim.CFrame.Position), rim.Size.X / 2
	local middle = at + Vector3.new(0, rim.Size.Y / 2 - radius * 0.927, radius * 0.421 - rim.Size.Z / 2)
	return middle, Vector3.new(0, math.sin(TILT), math.cos(TILT))
end

-- body: the model with the parts. base: the part that they are welded to (Part0, and the welds are in it), with the car's own axes.
-- needles: false for a car that is only seen from outside
function Interior.new(body: Instance, base: BasePart, needles: boolean?): Interior
	local welds: { [Instance]: Weld } = {}
	for _, weld in base:GetChildren() do
		if weld:IsA("Weld") and weld.Part1 then
			welds[weld.Part1] = weld
		end
	end

	local rims, knob, mesh = {}, nil :: any, nil :: BasePart?
	local middle, facing = Vector3.zero, Vector3.zAxis
	for _, part in body:GetDescendants() do
		local weld = welds[part]
		if not (weld and part:IsA("BasePart")) then
			continue
		end
		if string.find(part.Name, "^SteeringWheel") then
			table.insert(rims, { weld = weld, rest = weld.C0 })
			if part.Name == "SteeringWheel_Grip" then
				middle, facing = axle(base, part)
			end
		elseif part.Name == "IntKnob" then
			knob = { weld = weld, rest = weld.C0, at = Vector2.zero }
		elseif part.Name == "IntNeedle" then
			mesh = part
		end
	end

	local hands: { [string]: any } = {}
	local clear = 0
	if mesh and needles ~= false then
		local at = base.CFrame:PointToObjectSpace(mesh.CFrame.Position)
		clear = mesh.Transparency
		mesh.Transparency = 1
		for name, gauge in GAUGES do
			local hand = Instance.new("Part")
			hand.Name, hand.Size = `Needle {name}`, Vector3.new(0.014, gauge[3], 0.004)
			hand.Color, hand.Material = mesh.Color, mesh.Material
			hand.CanCollide, hand.CanQuery, hand.CanTouch, hand.CastShadow, hand.Massless = false, false, false, false, true
			local weld = Instance.new("Weld")
			weld.Part0, weld.Part1 = base, hand
			weld.Parent = hand
			hands[name] = { part = hand, weld = weld, at = CFrame.new(at + Vector3.new(gauge[1], gauge[2], 0.004)), out = CFrame.new(0, gauge[3] * 0.4, 0), now = 0 }
			hand.CFrame = base.CFrame * hands[name].at
			hand.Parent = body
		end
	end
	local function point(hand: any, turn: number)
		hand.weld.C0 = hand.at * CFrame.Angles(0, 0, -turn) * hand.out
	end
	if hands.fuel then
		point(hands.fuel, FUEL)
	end

	local turned = 0
	local function show()
		local turn = CFrame.new(middle) * CFrame.fromAxisAngle(facing, -turned) * CFrame.new(-middle)
		for _, rim in rims do
			rim.weld.C0 = turn * rim.rest
		end
	end

	local interior = {} :: any
	function interior.update(steer: number, revs: number?, speed: number?, gear: number?, dt: number)
		local wanted = Interior.wheel(steer)
		if math.abs(wanted - turned) > 0.001 then
			turned += (wanted - turned) * (1 - math.exp(-dt / STEER_TIME))
			show()
		end
		for name, share in { revs = revs, speed = speed } :: { [string]: number? } do
			local hand = hands[name]
			if hand then
				hand.now += (math.clamp(share :: number, 0, 1.05) - hand.now) * (1 - math.exp(-dt / NEEDLE_TIME))
				point(hand, (hand.now * 2 - 1) * SWEEP)
			end
		end
		if knob and gear then
			-- Out of one gear, across, and into the next
			local to = Interior.gate(gear)
			if math.abs(to.X - knob.at.X) > 0.15 then
				to = Vector2.new(if math.abs(knob.at.Y) > 0.3 then knob.at.X else to.X, 0)
			end
			knob.at += (to - knob.at) * (1 - math.exp(-dt / KNOB_TIME))
			knob.weld.C0 = CFrame.new(knob.at.X * SIDE, 0, -knob.at.Y * THROW) * knob.rest
		end
	end
	function interior.stop()
		turned = 0
		show()
		if knob then
			knob.weld.C0 = knob.rest
		end
		for _, hand in hands do
			hand.part:Destroy()
		end
		table.clear(hands)
		if mesh and needles ~= false then
			mesh.Transparency = clear
		end
	end
	return interior
end

return Interior
