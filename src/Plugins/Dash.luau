-- THE DASH, low on the screen: under the car, or in a corner. Two looks. DIAL: revs around it, the speed in the middle, the gear at
-- the bottom. TWO DIALS: one for the revs with the gear in it, one for the speed. BAR: revs from left to right, with the gear and
-- the speed under them. All turn red when it is time to shift.
-- Where it stands, how big it is and which look it has: Gui.layout.
-- The keys of whatever you hold are above it while you stand still. A phone shows its own buttons, so no keys there.
local Types = require("../Types")
local Gauge = require("../Gauge")
local Gui = require("../Gui")
local Input = require("../Input")

local SHIFT_LIGHT = 0.93 -- of the redline
local DIAL = 150 -- px
local WIDE, TALL, TRACK = 330, 74, 14 -- px: the bar, and its revs
local EDGE = 18 -- px from the edges
local BETWEEN = 22 -- px between two dials
local FASTEST = { [false] = { 260, 40, 2 }, [true] = { 160, 20, 2 } } -- of the speed dial, in km/h and in mph: the end, between two numbers, ticks
local SMALLER = 0.55 -- on a phone: how much of that size
local PHONE = 214 -- px on a phone from the left to a gauge in the corner: right of the steering
local STILL = 8 -- km/h: slower than this, the keys are shown
local PIECES, ROUND = 36, 18 -- the ring of tyre around the dial: how many pieces, and px that it is wider than the dial
local DIM = Color3.fromRGB(150, 157, 170)
local KEYS = {
	[Enum.PreferredInput.KeyboardAndMouse] = "W A S D drive | Space handbrake | V camera | N mouse steering\nY auto/manual | E Q gears | H lights | F6 numbers | G debug menu | B next setup | Backspace get out",
	[Enum.PreferredInput.Gamepad] = "R2 go | L2 brake | R1 handbrake | L1 clutch | Y X gears | B get out\nD-pad: up auto/manual, left camera, right back on road, down restart",
	[Enum.PreferredInput.Touch] = "",
}

local function dash(_root: BasePart)
	local screen = Instance.new("ScreenGui")
	screen.Name, screen.ResetOnSpawn = "RIJ dash", false
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = Gui.home()
	local panel = Gui.make("Frame", screen, 0, 0, DIAL, DIAL)
	panel.Name, panel.BackgroundTransparency = "Dial", 1

	local revs, most = nil :: any, 0 -- made when the car says how far it revs
	local speed = Gui.text(panel, 0, DIAL * 0.34, DIAL, 40, 42)
	local unit = Gui.text(panel, 0, DIAL * 0.61, DIAL, 14, 13)
	local gear = Gui.text(panel, 0, DIAL * 0.73, DIAL, 30, 32)
	speed.FontFace, gear.FontFace = Gui.FAST, Gui.FAST
	-- For a car with a turbo or a supercharger
	local boost = Gui.bar(panel, DIAL * 0.35, DIAL * 0.945, DIAL * 0.3, 4, Gui.BLUE)
	local behind = boost.Parent :: Frame
	behind.Visible = false
	for _, each in { speed, unit, gear, behind } :: { GuiObject } do
		each.ZIndex = 3
	end
	-- The other look
	local strip = Gui.make("Frame", screen, 0, 0, WIDE, TALL, Gui.INK)
	strip.Name, strip.BackgroundTransparency, strip.Visible = "Bar", 0.35, false
	Instance.new("UICorner", strip).CornerRadius = UDim.new(0, 4)
	local rim = Gui.edge(strip)
	local fill = Gui.bar(strip, 10, 10, WIDE - 20, TRACK, Gui.WHITE)
	local redPart = Gui.make("Frame", fill.Parent, 0, 0, 0, 3, Gui.RED) -- where the red begins
	redPart.AnchorPoint = Vector2.new(0, 1)
	local gear2, speed2, unit2 = Gui.text(strip, 14, 28, 60, 42, 40), Gui.text(strip, 120, 28, WIDE - 190, 42, 42), Gui.text(strip, WIDE - 62, 42, 50, 22, 15)
	gear2.FontFace, speed2.FontFace = Gui.FAST, Gui.FAST
	gear2.TextXAlignment, speed2.TextXAlignment, unit2.TextXAlignment = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right, Enum.TextXAlignment.Right
	local ticks: { Frame } = {} -- one for each 1000
	local boost2 = Gui.bar(strip, 62, 56, 70, 4, Gui.BLUE)
	local behind2 = boost2.Parent :: Frame

	-- The second dial: the speed with a needle of its own
	local second = Gui.make("Frame", screen, 0, 0, DIAL, DIAL)
	second.Name, second.BackgroundTransparency, second.Visible = "Speed dial", 1, false
	local speed3, unit3 = Gui.text(second, 0, DIAL * 0.4, DIAL, 40, 40), Gui.text(second, 0, DIAL * 0.68, DIAL, 14, 13)
	speed3.FontFace, speed3.ZIndex, unit3.ZIndex = Gui.FAST, 3, 3
	local needle, inMph = nil :: any, nil :: boolean?

	-- How much tyre is left, around the dial: blue is good, red is worn, green while a power is on. Only when the game wears them
	local ring = Gui.make("Frame", panel, -ROUND / 2, -ROUND / 2, DIAL + ROUND, DIAL + ROUND)
	ring.Name, ring.BackgroundTransparency, ring.Visible = "Tyre", 1, false
	local pieces: { Frame } = {}
	for i = 1, PIECES do
		local holder = Gui.make("Frame", ring, 0, 0, DIAL + ROUND, DIAL + ROUND)
		holder.BackgroundTransparency, holder.Rotation = 1, (i - 0.5) * 360 / PIECES
		local piece = Gui.make("Frame", holder, 0, 0, 11, 5, Gui.BLUE)
		piece.AnchorPoint, piece.Position = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0)
		pieces[i] = piece
	end
	local ringShows = ""
	local rest, restBack
	local function showTyres(tyres: any)
		ring.Visible, restBack.Visible = tyres ~= nil, tyres ~= nil
		if not tyres then
			return
		end
		local full = math.ceil(tyres.left * PIECES - 0.01)
		local colour = if tyres.boosted then Gui.GREEN elseif tyres.worn then Gui.RED else Gui.BLUE
		local shows = `{full} {tyres.boosted} {tyres.worn}`
		if shows ~= ringShows then
			ringShows = shows
			rest.Size, rest.BackgroundColor3 = UDim2.fromScale(tyres.left, 1), colour
			for i, piece in pieces do
				piece.BackgroundColor3 = if i <= full then colour else Gui.INK
				piece.BackgroundTransparency = if i <= full then 0 else 0.55
			end
		end
	end
	rest = Gui.bar(strip, 10, TALL - 8, WIDE - 20, 4, Gui.BLUE) -- the tyre, in the other look
	restBack = rest.Parent :: Frame
	restBack.Visible = false

	local keys = Gui.text(screen, 0, 0, 340, 28, 9)
	keys.TextTransparency, keys.TextStrokeTransparency = 0.2, 0.7
	local scale, scale2 = Instance.new("UIScale", panel), Instance.new("UIScale", strip)
	local scale3 = Instance.new("UIScale", second)
	local touch, two = false, false
	local function place()
		local layout = Gui.layout
		local view = workspace.CurrentCamera.ViewportSize
		local size = (if touch then SMALLER else math.clamp(math.min(view.X / 1150, view.Y / 640), 1, 1.3)) * layout.size -- bigger in a big window
		local bar, center = layout.look == "BAR", layout.gauge == "CENTER"
		two = layout.look == "TWO DIALS"
		panel.Visible, strip.Visible, second.Visible = not bar, bar, two
		scale.Scale, scale2.Scale, scale3.Scale = size, size, size
		speed.Visible, unit.Visible = not two, not two -- the other dial has them
		gear.Position, gear.TextSize = if two then UDim2.fromOffset(0, DIAL * 0.4) else UDim2.fromOffset(0, DIAL * 0.73), if two then 46 else 32
		local right = touch or layout.side == "LEFT" -- the corner that the map leaves free
		for _, each in { panel, strip } do
			each.AnchorPoint = Vector2.new(if center then 0.5 elseif touch then 0 elseif right then 1 else 0, 1)
			each.Position = if center then UDim2.new(0.5, 0, 1, -EDGE) elseif touch then UDim2.new(0, PHONE, 1, -EDGE) elseif right then UDim2.new(1, -EDGE, 1, -EDGE) else UDim2.new(0, EDGE, 1, -EDGE)
		end
		if two then -- side by side: the revs on the left
			local step = (DIAL + BETWEEN) * size
			second.AnchorPoint = panel.AnchorPoint
			if center then
				panel.Position, second.Position = UDim2.new(0.5, -step / 2, 1, -EDGE), UDim2.new(0.5, step / 2, 1, -EDGE)
			elseif panel.AnchorPoint.X == 1 then
				second.Position, panel.Position = panel.Position, panel.Position - UDim2.fromOffset(step, 0)
			else
				second.Position = panel.Position + UDim2.fromOffset(step, 0)
			end
		end
		local high = if center then 0 else (if bar then TALL else DIAL) * size + 8
		keys.AnchorPoint, keys.TextXAlignment = Vector2.new(if right then 1 else 0, 1), if right then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
		keys.Position = UDim2.new(if right then 1 else 0, if right then -EDGE else EDGE, 1, -EDGE - high)
	end
	local device = Gui.onDevice(function(device: Enum.PreferredInput)
		touch = device == Enum.PreferredInput.Touch
		keys.Text = if Input.blocked["debug menu"] then "" elseif Input.changed then "Your own keys: menu, SETTINGS, KEYS" else KEYS[device] or "" -- words are for testers
		place()
	end)
	local unlay = Gui.onLayout(place)

	return {
		update = function(state: Types.State)
			local inputs, share = state.inputs, math.clamp(state.rpm / state.redline, 0, 1.05)
			local settings = state.settings
			local top = math.ceil(state.redline / 1000 + 0.4)
			if top ~= most then
				most = top
				if revs then
					revs.face:Destroy()
				end
				redPart.Size, redPart.Position = UDim2.new(1 - state.redline / 1000 / top, 0, 0, 3), UDim2.new(state.redline / 1000 / top, 0, 1, 0)
				for _, tick in ticks do
					tick:Destroy()
				end
				for i = 1, top - 1 do
					ticks[i] = Gui.make("Frame", strip, 10 + (WIDE - 20) * i / top, 10 + TRACK, 1, 4, DIM)
				end
				revs = Gauge.new(panel, 0, 0, DIAL, top, 1, if top > 9 then 2 else 4, state.redline / 1000, tostring)
			end
			local fast = math.abs(state.speed) * 3.6
			revs.set(state.rpm / 1000)
			revs.alarm(share > SHIFT_LIGHT)
			behind.Visible = settings.aspiration ~= "None"
			boost.Size = UDim2.fromScale(math.clamp(state.engine.boost / math.max(settings.boostBar, 0.01), 0, 1), 1)
			speed.Text = tostring(math.round(if Gui.mph then fast / 1.609344 else fast))
			gear.Text = if state.gear == -1 then "R" elseif state.gear == 0 then "N" else tostring(state.gear)
			gear.TextColor3 = if share > SHIFT_LIGHT then Gui.RED else Gui.WHITE
			unit.Text, unit.TextColor3 = if inputs.handbrake then "BRAKE" elseif Gui.mph then "MPH" else "KM/H", if inputs.handbrake then Gui.RED else DIM
			local shift = share > SHIFT_LIGHT
			fill.Size, fill.BackgroundColor3 = UDim2.fromScale(math.clamp(state.rpm / 1000 / most, 0, 1), 1), if shift then Gui.RED else Gui.WHITE
			rim.Color, rim.Transparency, rim.Thickness = if shift then Gui.RED else Gui.WHITE, if shift then 0 else 0.82, if shift then 2 else 1
			gear2.Text, gear2.TextColor3, speed2.Text = gear.Text, gear.TextColor3, speed.Text
			unit2.Text, unit2.TextColor3 = unit.Text, unit.TextColor3
			if two then
				if inMph ~= Gui.mph then
					inMph = Gui.mph
					if needle then
						needle.face:Destroy()
					end
					local about = FASTEST[Gui.mph]
					needle = Gauge.new(second, 0, 0, DIAL, about[1], about[2], about[3], nil, tostring)
				end
				needle.set(if Gui.mph then fast / 1.609344 else fast)
				speed3.Text, unit3.Text, unit3.TextColor3 = speed.Text, unit.Text, unit.TextColor3
			end
			behind2.Visible, boost2.Size = behind.Visible, boost.Size
			keys.Visible = fast < STILL and state.tyres == nil
			showTyres(state.tyres)
		end,
		stop = function()
			device:Disconnect()
			unlay()
			screen:Destroy()
		end,
	}
end

return dash :: Types.Plugin
