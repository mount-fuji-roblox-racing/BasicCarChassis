-- THE DEBUG PANEL.
-- What the car is doing, as a picture. On the left, off from the start. The action "debug" (no key, a button of the game) steps through small, normal, full and off.
-- Top: the car from above. A wheel's colour is its grip: green has some left, yellow is at the limit, red slides, grey is in
-- the air. The bar beside it is its weight, half full when parked. The blue line is where the car really goes.
-- Bottom: how fast each gear goes. White line: the road. Orange line: the wheels. Apart means wheelspin or locked wheels.
-- Full adds the numbers of each wheel, and the engine beside it (EnginePanel).
local Types = require("../Types")
local EnginePanel = require("../EnginePanel")
local Gui = require("../Gui")
local Input = require("../Input")
local Units = require("../Sim/Units")

local ORANGE = Color3.fromRGB(255, 140, 40)
local SLIDES = 1.5 -- m/s
local AT_LIMIT = 0.9 -- of the grip
local STANDING = 1 -- m/s. Slower than this it goes nowhere
local G, MOST_G, G_TIME = 9.81, 1.5, 0.1 -- m/s2; at the edge of the circle; s to follow
local CHART = 150 -- px wide
local WHEELS = { FL = { 24, 30 }, FR = { 84, 30 }, RL = { 24, 86 }, RR = { 84, 86 } } -- px, middle of each

-- How tall the panel is, and so how much of it you see. px. 0: none
local LEVELS = { 122, 206, 340, 0 }
local FULL = 3
local level = 4 -- off from the start: this is about how it feels. Kept for the next car

local function gripColour(wheel: Types.WheelResult): Color3
	if wheel.load <= 0 then
		return Gui.GREY
	elseif wheel.slide > SLIDES then
		return Gui.RED
	end
	return if wheel.grip > AT_LIMIT then Gui.YELLOW else Gui.GREEN
end

-- ===== TOP LEFT: the car from above =====
local function carFromAbove(panel: Frame): (state: Types.State, slip: number?) -> ()
	Gui.make("Frame", panel, 38, 20, 32, 76, Gui.GREY).BackgroundTransparency = 0.4
	local wheels = {}
	for name, at in WHEELS do
		local tyre = Gui.make("Frame", panel, at[1], at[2], 12, 24)
		tyre.AnchorPoint = Vector2.new(0.5, 0.5)
		local outside = if at[1] < 50 then -14 else 10
		wheels[name] = { tyre = tyre, load = Gui.bar(panel, at[1] + outside, at[2] - 12, 4, 24, Gui.WHITE, true) }
	end
	-- Turns around the middle of the car, so only its front half is drawn
	local way = Gui.make("Frame", panel, 54, 58, 3, 96)
	way.AnchorPoint, way.BackgroundTransparency = Vector2.new(0.5, 0.5), 1
	Gui.make("Frame", way, 0, 0, 3, 48, Gui.BLUE)
	local degrees = Gui.text(panel, 24, 104, 60, 14, 11)
	return function(state: Types.State, slip: number?)
		for name, parts in wheels do
			local wheel = state.wheels[name]
			parts.tyre.BackgroundColor3 = gripColour(wheel)
			parts.tyre.Rotation = math.deg(wheel.steer)
			parts.load.Size = UDim2.fromScale(1, math.clamp(wheel.load / 2, 0, 1))
		end
		way.Visible, way.Rotation = slip ~= nil, slip or 0
		degrees.Text = `{math.round(math.abs(slip or 0))}° slide`
	end
end

-- ===== TOP RIGHT: the g-force circle =====
-- The push that the driver feels: outwards in a corner, back on the throttle
local function pushCircle(panel: Frame, root: BasePart): (dt: number) -> ()
	local circle = Gui.make("Frame", panel, 118, 14, 64, 64, Gui.GREY)
	circle.BackgroundTransparency = 0.4
	Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)
	local dot = Gui.make("Frame", circle, 0, 0, 8, 8, Gui.WHITE)
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
	local label = Gui.text(panel, 118, 80, 64, 14, 11)
	local last, push = root.AssemblyLinearVelocity, Vector2.zero
	return function(dt: number)
		local velocity = root.AssemblyLinearVelocity
		local change = root.CFrame:VectorToObjectSpace(Units.toMetres(velocity - last)) / math.max(dt, 0.001) / G
		last = velocity
		push += (Vector2.new(-change.X, -change.Z) - push) * (1 - math.exp(-dt / G_TIME))
		local far = math.max(push.Magnitude / MOST_G, 1)
		dot.Position = UDim2.fromScale(0.5 + push.X / MOST_G / far / 2, 0.5 + push.Y / MOST_G / far / 2)
		label.Text = string.format("%.1f g", push.Magnitude)
	end
end

-- ===== BELOW: how fast each gear goes =====
local function gearChart(panel: Frame): (state: Types.State, speed: number) -> ()
	local rows: { Frame } = {}
	local drawn = "" -- the speeds on the chart now. The debug menu can change the gears
	local road, wheels = Gui.make("Frame", panel, 0, 126, 2, 72, Gui.WHITE), Gui.make("Frame", panel, 0, 126, 2, 72, ORANGE)
	road.ZIndex, wheels.ZIndex = 3, 2
	return function(state: Types.State, speed: number)
		local speeds = state.gearSpeeds
		local perSpeed = CHART / speeds[#speeds]
		local now = table.concat(speeds, " ")
		if now ~= drawn then
			drawn = now
			for _, old in rows do
				old:Destroy()
			end
			table.clear(rows)
			local tall = math.min(74 / #speeds, 14) -- px
			for gear, top in speeds do
				local y = 127 + (gear - 1) * tall
				local from = top * 0.4 -- where the clutch lets go and the turbo wakes up
				local row = Gui.make("Frame", panel, 14 + from * perSpeed, y, (top - from) * perSpeed, tall - 3)
				table.insert(rows, row)
				Gui.text(row, (top - from) * perSpeed - 26, 0, 24, tall - 3, 9, tostring(math.round(top * 3.6))).ZIndex = 4
				Gui.text(row, 2 - 14 - from * perSpeed, 0, 12, tall - 3, 9, tostring(gear))
			end
		end
		for gear, row in rows do
			row.BackgroundColor3 = if gear == state.gear then Gui.GREEN else Gui.GREY
		end
		road.Position = UDim2.fromOffset(14 + math.clamp(speed * perSpeed, 0, CHART + 14), 126)
		wheels.Position = UDim2.fromOffset(14 + math.clamp(math.abs(state.speed) * perSpeed, 0, CHART + 14), 126)
	end
end

-- ===== FULL ONLY: the numbers of each wheel =====
local function numbers(panel: Frame): (state: Types.State, speed: number) -> ()
	local label = Gui.text(panel, 10, 206, 180, 130, 11)
	label.Font, label.TextXAlignment, label.TextYAlignment = Enum.Font.Code, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	local rows: { { any } } = {
		{ "load%", function(wheel) return wheel.load * 100 end },
		{ "grip%", function(wheel) return wheel.grip * 100 end },
		{ "slip", function(wheel) return wheel.slide * 3.6 end }, -- km/h
		{ "susp", function(wheel) return wheel.travel * 1000 end }, -- mm
		{ "push", function(wheel) return wheel.forward end }, -- N forwards
		{ "side", function(wheel) return wheel.side end }, -- N to the right
		{ "camb", function(wheel) return math.deg(wheel.camber) end }, -- deg
	}
	return function(state: Types.State, speed: number)
		local lines = { "        FL   FR   RL   RR" }
		for _, row in rows do
			local line = string.format("%-5s", row[1])
			for _, name in { "FL", "FR", "RL", "RR" } do
				line ..= string.format("%5.0f", row[2](state.wheels[name]))
			end
			table.insert(lines, line)
		end
		table.insert(lines, string.format("%d rpm   road %.0f km/h", state.rpm, speed * 3.6))
		label.Text = table.concat(lines, "\n")
	end
end

-- ===== THE PANEL ITSELF =====
local function debug(root: BasePart)
	local screen, panel = Gui.panel("RIJ debug", Vector2.new(0, 0.5), Vector2.new(12, 0), 194, 206)
	panel.ClipsDescendants = true
	local drawCar, drawPush, drawGears = carFromAbove(panel), pushCircle(panel, root), gearChart(panel)
	local drawNumbers = numbers(panel)
	local engine: EnginePanel.EnginePanel? = nil -- made when it is first needed
	local phone = false
	local function resize()
		screen.Enabled = LEVELS[level] > 0
		if engine then
			engine.screen.Enabled = level == FULL and not phone -- a phone has no room for it
		end
		panel.Size = UDim2.fromOffset(194, LEVELS[level])
	end
	resize()
	local last = os.clock()
	local ignore = Input.on("debug", function()
		level = level % #LEVELS + 1
		resize()
	end)
	local scale = Instance.new("UIScale", panel)
	local device = Gui.onDevice(function(device: Enum.PreferredInput)
		phone = device == Enum.PreferredInput.Touch -- small, between the two rows of buttons
		scale.Scale = if phone then 0.7 else 1
		panel.AnchorPoint = if phone then Vector2.zero else Vector2.new(0, 0.5)
		panel.Position = if phone then UDim2.fromOffset(20, 62) else UDim2.new(0, 12, 0.5, 0)
		resize()
	end)

	return {
		update = function(state: Types.State)
			local now = os.clock()
			local going = root.CFrame:VectorToObjectSpace(Units.toMetres(root.AssemblyLinearVelocity)) :: Vector3
			if LEVELS[level] > 0 then
				local slip = if going.Magnitude > STANDING and state.gear ~= -1 then math.deg(math.atan2(going.X, -going.Z)) else nil
				drawCar(state, slip)
				if level == FULL and not phone then
					engine = engine or EnginePanel.new(214, state.settings)
					engine.update(state, going.Magnitude, slip or 0)
				end
				drawGears(state, going.Magnitude)
				drawNumbers(state, going.Magnitude)
			end
			drawPush(now - last)
			last = now
		end,
		stop = function()
			ignore()
			device:Disconnect()
			screen:Destroy()
			if engine then
				engine.screen:Destroy()
			end
		end,
	}
end

return debug :: Types.Plugin
