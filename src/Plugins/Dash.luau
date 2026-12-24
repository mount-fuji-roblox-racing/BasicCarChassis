-- THE DASH, low on the screen: under the car, or in a corner. Two looks. DIAL: revs around it, the speed in the middle, the gear at
-- the bottom. BAR: revs from left to right, with the gear and the speed under them. It turns red when it is time to shift.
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
local SMALLER = 0.55 -- on a phone: how much of that size
local PHONE = 214 -- px on a phone from the left to a gauge in the corner: right of the steering
local STILL = 8 -- km/h: slower than this, the keys are shown
local DIM = Color3.fromRGB(150, 157, 170)
local KEYS = {
	[Enum.PreferredInput.KeyboardAndMouse] = "W A S D drive | Space handbrake | V camera | N mouse steering\nY auto/manual | E Q gears | H lights | F6 numbers | G debug menu | B next setup | Backspace get out",
	[Enum.PreferredInput.Gamepad] = "R2 go | L2 brake | L1 handbrake | Y X gears | B get out\nD-pad: up auto/manual, left camera, right back on road, down restart",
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
	local boost2 = Gui.bar(strip, 62, 56, 70, 4, Gui.BLUE)
	local behind2 = boost2.Parent :: Frame

	local keys = Gui.text(screen, 0, 0, 340, 28, 9)
	keys.TextTransparency, keys.TextStrokeTransparency = 0.2, 0.7
	local scale, scale2 = Instance.new("UIScale", panel), Instance.new("UIScale", strip)
	local touch = false
	local function place()
		local layout = Gui.layout
		local view = workspace.CurrentCamera.ViewportSize
		local size = (if touch then SMALLER else math.clamp(math.min(view.X / 1150, view.Y / 640), 1, 1.3)) * layout.size -- bigger in a big window
		local bar, center = layout.look == "BAR", layout.gauge == "CENTER"
		panel.Visible, strip.Visible, scale.Scale, scale2.Scale = not bar, bar, size, size
		local right = touch or layout.side == "LEFT" -- the corner that the map leaves free
		for _, each in { panel, strip } do
			each.AnchorPoint = Vector2.new(if center then 0.5 elseif touch then 0 elseif right then 1 else 0, 1)
			each.Position = if center then UDim2.new(0.5, 0, 1, -EDGE) elseif touch then UDim2.new(0, PHONE, 1, -EDGE) elseif right then UDim2.new(1, -EDGE, 1, -EDGE) else UDim2.new(0, EDGE, 1, -EDGE)
		end
		local high = if center then 0 else (if bar then TALL else DIAL) * size + 8
		keys.AnchorPoint, keys.TextXAlignment = Vector2.new(if right then 1 else 0, 1), if right then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
		keys.Position = UDim2.new(if right then 1 else 0, if right then -EDGE else EDGE, 1, -EDGE - high)
	end
	local device = Gui.onDevice(function(device: Enum.PreferredInput)
		touch = device == Enum.PreferredInput.Touch
		keys.Text = if Input.blocked["debug menu"] then "" else KEYS[device] or "" -- words are for testers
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
			behind2.Visible, boost2.Size = behind.Visible, boost.Size
			keys.Visible = fast < STILL
		end,
		stop = function()
			device:Disconnect()
			unlay()
			screen:Destroy()
		end,
	}
end

return dash :: Types.Plugin
