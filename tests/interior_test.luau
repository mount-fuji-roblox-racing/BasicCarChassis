-- The parts of the interior that move, on a stand-in for a car: parts as big and as placed as the GT86's.
local extra = { Instance = roblox.Instance, Enum = roblox.Enum, Color3 = roblox.Color3, Vector2 = roblox.Vector2 }
local Interior = load("src/Interior", extra)

local HIP = CFrame.new(40, 7, -90) * CFrame.Angles(0.1, 2, 0.05) -- the car stands anywhere

local function make(): (any, any)
	local base, body = roblox.Instance.new("Part"), roblox.Instance.new("Model")
	base.CFrame, base.Parent = HIP, body
	for name, about in {
		SteeringWheel_Grip = { Vector3.new(1.32, 2.95, -0.66), Vector3.new(1.45, 1.342, 0.609) },
		SteeringWheel_Metal = { Vector3.new(1.32, 2.68, -0.59), Vector3.new(1.34, 0.71, 0.39) },
		IntNeedle = { Vector3.new(1.37, 3.01, -1.08), Vector3.new(0.67, 0.08, 0.004) },
		IntKnob = { Vector3.new(0, 2.17, -0.16), Vector3.new(0.2, 0.18, 0.2) },
		IntLining = { Vector3.new(0, 2.8, 1.1), Vector3.new(6, 4, 12) },
	} do
		local part, weld = roblox.Instance.new("Part"), roblox.Instance.new("Weld")
		part.Name, part.Size = name, about[2]
		part.CFrame = HIP * CFrame.new(about[1]) * CFrame.Angles(0, math.pi, 0) -- as in the models: turned half round
		part.Parent = body
		weld.Part0, weld.Part1, weld.C0 = base, part, base.CFrame:ToObjectSpace(part.CFrame)
		weld.Parent = base
	end
	return body, base
end
local function rest(base: any, name: string): any
	for _, weld in base:GetChildren() do
		if weld.Part1.Name == name then return weld end
	end
	error(name)
end
local function go(interior: any, steer, revs, speed, gear)
	for _ = 1, 60 do interior.update(steer, revs, speed, gear, 1 / 60) end
end

return {
	["the steering wheel turns the way you steer, on the spot, and all of its parts together"] = function()
		local body, base = make()
		local interior = Interior.new(body, base)
		local grip, metal, other = rest(base, "SteeringWheel_Grip"), rest(base, "SteeringWheel_Metal"), rest(base, "IntLining")
		local was, wasMetal, wasOther = grip.C0, metal.C0, other.C0
		local between = was:ToObjectSpace(wasMetal)
		go(interior, 0.1, 0, 0, 0)
		local moved = grip.C0 * was:Inverse()
		-- What was on top goes to the right, seen by the driver
		local top = moved * Vector3.new(1.32, 3.6, -0.9)
		assert(top.X > 1.32 + 0.3, `the top is at {top}`)
		assert((grip.C0.Position - was.Position).Magnitude < 0.03, "it swings round something else")
		assert(((grip.C0:ToObjectSpace(metal.C0)).Position - between.Position).Magnitude < 0.001, "its parts come apart")
		assert(other.C0 == wasOther, "the car itself moves")
		-- It stays in its own plane: the rim's points are as far along the axle as before
		local out = Vector3.new(0, math.sin(math.rad(22)), math.cos(math.rad(22)))
		assert(math.abs((top - Vector3.new(1.32, 3.6, -0.9)):Dot(out)) < 0.001)
		go(interior, 0, 0, 0, 0)
		assert((grip.C0.Position - was.Position).Magnitude < 0.001 and grip.C0.LookVector:Dot(was.LookVector) > 0.9999)
	end,
	["it turns far for a little steering, never past its end, and the same to both sides"] = function()
		assert(math.deg(Interior.wheel(math.rad(3))) > 30)
		assert(math.deg(Interior.wheel(math.rad(36))) < 200 and math.deg(Interior.wheel(math.rad(36))) > 180)
		assert(math.abs(Interior.wheel(0.2) + Interior.wheel(-0.2)) < 1e-9)
	end,
	["each needle turns alone: lower left at 0, up in the middle, lower right at the end"] = function()
		local body, base = make()
		local interior = Interior.new(body, base)
		assert(body.IntNeedle.Transparency == 1)
		local function tip(name: string): Vector3
			local hand = body[`Needle {name}`]
			local weld = hand:FindFirstChildOfClass("Weld")
			return weld.C0.UpVector
		end
		go(interior, 0, 0, 0.5, 0)
		assert(tip("revs").X < -0.7 and tip("revs").Y < -0.6, tostring(tip("revs")))
		assert(tip("speed").Y > 0.999)
		go(interior, 0, 1, 0.5, 0)
		assert(tip("revs").X > 0.7 and tip("revs").Y < -0.6)
		assert(tip("speed").Y > 0.999)
	end,
	["the knob has a place for every gear, and stays on its stick"] = function()
		local seen = {}
		for gear = -1, 7 do
			local at = Interior.gate(gear)
			local name = `{at.X} {at.Y}`
			assert(not seen[name], `gear {gear}`)
			seen[name] = true
		end
		local body, base = make()
		local interior, knob = Interior.new(body, base), rest(base, "IntKnob")
		local was = knob.C0.Position
		for gear = -1, 7 do
			go(interior, 0, 0, 0, gear)
			local off = knob.C0.Position - was
			assert(off.Magnitude < 0.12 and off.Y == 0, `gear {gear}: {off}`)
			if gear > 0 then assert((off.Z < -0.04) == (gear % 2 == 1), `gear {gear}: {off}`) end
		end
	end,
	["stop puts everything back, and a car without an interior, or without needles, is fine"] = function()
		local body, base = make()
		local before = {}
		for _, weld in base:GetChildren() do before[weld.Part1.Name] = weld.C0 end
		local interior = Interior.new(body, base)
		go(interior, 0.3, 0.7, 0.4, 3)
		interior.stop()
		for _, weld in base:GetChildren() do assert((weld.C0.Position - before[weld.Part1.Name].Position).Magnitude < 1e-4, weld.Part1.Name) end
		assert(body.IntNeedle.Transparency == 0 and not body:FindFirstChild("Needle revs"))
		local other, on = make()
		local plain = Interior.new(other, on, false)
		go(plain, 0.3, nil, nil, nil)
		assert(other.IntNeedle.Transparency == 0 and not other:FindFirstChild("Needle revs"))
		local empty = roblox.Instance.new("Part")
		go(Interior.new(roblox.Instance.new("Model"), empty), 0.3, 0.5, 0.5, 2)
	end,
}
