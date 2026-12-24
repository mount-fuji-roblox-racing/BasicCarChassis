-- THE DASH. One small dial in a corner, never in front of the car or the road: revs around it, the speed in the middle and
-- the gear at the bottom. The rim turns red when it is time to shift. To move it, change PLACE and PHONE.
-- The keys of whatever you hold are above it while you stand still. A phone shows its own buttons, so no keys there.
local Types = require("../Types")
local Gauge = require("../Gauge")
local Gui = require("../Gui")
local Input = require("../Input")

local SHIFT_LIGHT = 0.93 -- of the redline
local DIAL = 150 -- px
local PLACE = UDim2.new(1, -18, 1, -18) -- of its lower right corner
local PHONE, SMALLER = UDim2.new(0, 296, 1, -20), 0.55 -- on a phone: right of the steering, and how much of that size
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
	panel.Name, panel.AnchorPoint, panel.BackgroundTransparency = "Dial", Vector2.new(1, 1), 1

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
	local keys = Gui.text(screen, 0, 0, 340, 28, 9)
	keys.AnchorPoint, keys.Position, keys.TextXAlignment = Vector2.new(1, 1), UDim2.new(1, -18, 1, -26 - DIAL), Enum.TextXAlignment.Right
	keys.TextTransparency, keys.TextStrokeTransparency = 0.2, 0.7
	local scale = Instance.new("UIScale", panel)
	local device = Gui.onDevice(function(device: Enum.PreferredInput)
		local touch = device == Enum.PreferredInput.Touch
		keys.Text = if Input.blocked["debug menu"] then "" else KEYS[device] or "" -- words are for testers
		local view = workspace.CurrentCamera.ViewportSize
		local bigger = math.clamp(math.min(view.X / 1150, view.Y / 640), 1, 1.3) -- in a big window
		scale.Scale, panel.Position = if touch then SMALLER else bigger, if touch then PHONE else PLACE
		keys.Position = UDim2.new(1, -18, 1, -26 - DIAL * bigger)
	end)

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
			keys.Visible = fast < STILL
		end,
		stop = function()
			device:Disconnect()
			screen:Destroy()
		end,
	}
end

return dash :: Types.Plugin
