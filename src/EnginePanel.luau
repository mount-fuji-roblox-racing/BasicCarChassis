-- THE ENGINE HALF OF THE DEBUG PANEL. Shown beside it when that is on "full".
-- Top: the engine map. Orange: torque at full throttle. Blue: power. White line: the revs now. White dot: what the engine
-- really gives now, so under the orange line with half a pedal, and below the bottom line when it brakes the car.
-- Middle: gear, clutch and pedals. Bottom: the last 6 seconds. Orange: revs. White: speed. Blue: slide.
local Types = require("./Types")
local Gui = require("./Gui")
local Engine = require("./Sim/Engine")

local ORANGE = Color3.fromRGB(255, 140, 40)
local WIDTH, HEIGHT = 262, 340 -- px
local LEFT, WIDE = 10, 242 -- px, of both charts
local MAP_TOP, MAP_TALL, MAP_POINTS = 22, 90, 60
local PAST_TOP, PAST_TALL, PAST_POINTS, PAST_STEP = 280, 50, 60, 0.1 -- s between two points
local HP = 745.7 -- W
local MOST_SLIDE = 90 -- deg, top of the chart

local EnginePanel = {}

-- Dots in a row, left to right. Give each a height from 0 to 1
local function line(parent: Instance, top: number, tall: number, points: number, colour: Color3): (i: number, share: number) -> ()
	local dots = {}
	for i = 1, points do
		dots[i] = Gui.make("Frame", parent, LEFT + (i - 1) / (points - 1) * WIDE - 1, top + tall, 3, 2, colour)
	end
	return function(i: number, share: number)
		dots[i].Position = UDim2.fromOffset(dots[i].Position.X.Offset, top + (1 - math.clamp(share, 0, 1)) * tall)
	end
end

-- ===== TOP: the engine map =====
local function map(panel: Frame, settings: Types.Settings): (state: Types.State) -> ()
	Gui.make("Frame", panel, LEFT, MAP_TOP + MAP_TALL, WIDE, 1, Gui.GREY)
	local torque, power = line(panel, MAP_TOP, MAP_TALL, MAP_POINTS, ORANGE), line(panel, MAP_TOP, MAP_TALL, MAP_POINTS, Gui.BLUE)
	local title = Gui.text(panel, LEFT, 4, WIDE, 14, 11)
	title.TextXAlignment = Enum.TextXAlignment.Left
	local mostTorque = 1 -- Nm, top of the chart
	local drawn = "" -- the numbers behind the lines now. The debug menu can change them
	local function drawLines()
		local now = `{settings.redline} {settings.peakTorque} {settings.power} {settings.fullTorqueRpm} {settings.lowRevTorque} {settings.aspiration} {settings.boostBar} {settings.spoolRpm}`
		if now == drawn then
			return
		end
		drawn = now
		local mostPower, mostAt, most = Engine.most(settings)
		mostTorque = most
		for i = 1, MAP_POINTS do
			local rpm = settings.redline * (i - 1) / (MAP_POINTS - 1)
			local here = Engine.torque(settings, rpm, Engine.fullBoost(settings, rpm))
			torque(i, here / mostTorque * 0.95)
			power(i, here * rpm * math.pi / 30 / mostPower * 0.95)
		end
		title.Text = string.format("most: %d Nm, %d hp from %d rpm", mostTorque, mostPower / HP, mostAt)
	end
	local revs = Gui.make("Frame", panel, LEFT, MAP_TOP, 1, MAP_TALL, Gui.WHITE)
	local now = Gui.make("Frame", panel, LEFT, MAP_TOP, 8, 8, Gui.WHITE)
	now.AnchorPoint = Vector2.new(0.5, 0.5)
	Instance.new("UICorner", now).CornerRadius = UDim.new(1, 0)
	return function(state: Types.State)
		drawLines()
		local x = LEFT + math.clamp(state.rpm / settings.redline, 0, 1) * WIDE
		local share = math.clamp(state.engine.torque / mostTorque * 0.95, -0.2, 1.05)
		revs.Position = UDim2.fromOffset(x, MAP_TOP)
		now.Position = UDim2.fromOffset(x, MAP_TOP + (1 - share) * MAP_TALL)
	end
end

-- ===== MIDDLE: what the engine, clutch and gearbox do =====
local function words(panel: Frame): (state: Types.State) -> ()
	local label = Gui.text(panel, LEFT, 130, WIDE, 84, 11)
	label.Font, label.TextXAlignment, label.TextYAlignment = Enum.Font.Code, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	return function(state: Types.State)
		local engine, settings = state.engine, state.settings
		local ratio = Engine.ratio(settings, state.gear)
		local doing = {}
		for word, on in { ["CLUTCH OPEN"] = engine.open, SHIFTING = engine.shifting > 0, LIMITER = engine.limiting, ["CLUTCH KICK"] = engine.kicking and not engine.open } do
			if on then
				table.insert(doing, word)
			end
		end
		table.sort(doing)
		label.Text = table.concat({
			string.format("gear %s of %d, x%.2f, %s", if state.gear == -1 then "R" else tostring(state.gear), #settings.gears, ratio, if state.inputs.manual then "sequential" else "automatic"),
			string.format("revs   %5d of %d%s", state.rpm, settings.redline, if settings.aspiration == "None" then "" else string.format("  boost %.2f", engine.boost)),
			string.format("wheels want %5d rpm", engine.turning),
			string.format("engine %5d Nm %4d hp", engine.torque, engine.torque * state.rpm * math.pi / 30 / HP),
			string.format("wheels %5d Nm", engine.toWheels),
			if #doing > 0 then table.concat(doing, ", ") else "clutch closed",
		}, "\n")
	end
end

-- ===== MIDDLE: the pedals =====
local function pedals(panel: Frame): (inputs: Types.Inputs) -> ()
	local bars = {}
	for i, each in { { "gas", Gui.GREEN }, { "brake", Gui.RED }, { "clutch", Gui.YELLOW }, { "hand", ORANGE } } :: { { any } } do
		bars[each[1]] = Gui.bar(panel, LEFT + (i - 1) * 62, 218, 56, 6, each[2])
		Gui.text(panel, LEFT + (i - 1) * 62, 225, 56, 12, 9, each[1])
	end
	Gui.make("Frame", panel, LEFT, 244, WIDE, 6, Gui.GREY)
	local steer = Gui.make("Frame", panel, LEFT + WIDE / 2, 247, 6, 12, Gui.WHITE)
	steer.AnchorPoint = Vector2.new(0.5, 0.5)
	Gui.text(panel, LEFT, 253, WIDE, 12, 9, "steering asked")
	return function(inputs: Types.Inputs)
		bars.gas.Size, bars.brake.Size = UDim2.fromScale(inputs.throttle, 1), UDim2.fromScale(inputs.brake, 1)
		bars.clutch.Size, bars.hand.Size = UDim2.fromScale(if inputs.clutch then 1 else 0, 1), UDim2.fromScale(if inputs.handbrake then 1 else 0, 1)
		steer.Position = UDim2.fromOffset(LEFT + (1 + inputs.steer) / 2 * WIDE, 247)
	end
end

-- ===== BOTTOM: the last 6 seconds =====
local function past(panel: Frame): (state: Types.State, speed: number, slip: number) -> ()
	Gui.text(panel, LEFT, 266, WIDE, 12, 9, "last 6 s: revs orange, speed white, slide blue")
	Gui.make("Frame", panel, LEFT, PAST_TOP + PAST_TALL, WIDE, 1, Gui.GREY)
	local lines = {}
	for i, colour in { ORANGE, Gui.WHITE, Gui.BLUE } do
		lines[i] = { draw = line(panel, PAST_TOP, PAST_TALL, PAST_POINTS, colour), values = table.create(PAST_POINTS, 0) }
	end
	local last = 0
	return function(state: Types.State, speed: number, slip: number)
		if os.clock() - last < PAST_STEP then
			return
		end
		last = os.clock()
		local top = state.gearSpeeds[#state.gearSpeeds]
		for i, share in { state.rpm / state.redline, speed / top, math.abs(slip) / MOST_SLIDE } do
			local values = lines[i].values
			table.remove(values, 1)
			table.insert(values, share)
			for at, value in values do
				lines[i].draw(at, value)
			end
		end
	end
end

-- ===== THE PANEL ITSELF =====
export type EnginePanel = { screen: ScreenGui, update: (state: Types.State, speed: number, slip: number) -> () }

-- x: px from the left of the screen. speed: m/s. slip: deg
function EnginePanel.new(x: number, settings: Types.Settings): EnginePanel
	local screen, panel = Gui.panel("RIJ engine", Vector2.new(0, 0.5), Vector2.new(x, 0), WIDTH, HEIGHT)
	local drawMap, drawWords, drawPedals, drawPast = map(panel, settings), words(panel), pedals(panel), past(panel)
	return {
		screen = screen,
		update = function(state: Types.State, speed: number, slip: number)
			drawMap(state)
			drawWords(state)
			drawPedals(state.inputs)
			drawPast(state, speed, slip)
		end,
	}
end

return EnginePanel
