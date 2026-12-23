-- THE DASH. Bottom centre: gear, speed, revs, pedals, handbrake and gearbox. To move it, change the two pairs of numbers in
-- Gui.panel below: where on the screen (0 to 1), then px from there.
-- The keys of whatever you hold are bottom right, small. A phone shows its own buttons, so no keys there.
local Types = require("../Types")
local Gui = require("../Gui")
local Input = require("../Input")

local SHIFT_LIGHT = 0.9 -- of the redline
local KEYS = {
	[Enum.PreferredInput.KeyboardAndMouse] = "W A S D drive | Space handbrake | V camera | N mouse steering\nM auto/manual | E Q gears | H lights | F6 numbers | G debug menu | B next setup | Backspace get out",
	[Enum.PreferredInput.Gamepad] = "R2 go | L2 brake | L1 handbrake | Y X gears | B get out\nD-pad: up auto/manual, left camera, right back on road, down restart",
	[Enum.PreferredInput.Touch] = "",
}

local function dash(_root: BasePart)
	local screen, panel = Gui.panel("RIJ dash", Vector2.new(0.5, 1), Vector2.new(0, -12), 280, 114)
	local revs = Gui.bar(panel, 14, 14, 252, 10, Gui.WHITE)
	local boost = Gui.bar(panel, 14, 26, 252, 4, Gui.BLUE) -- under the revs, for a car with a turbo or a supercharger
	local gear = Gui.text(panel, 14, 32, 60, 56, 52)
	local speed = Gui.text(panel, 84, 32, 110, 56, 44)
	local handbrake = Gui.text(panel, 204, 32, 62, 18, 13, "BRAKE")
	Gui.text(panel, 204, 50, 62, 18, 13, "km/h")
	local gearbox = Gui.text(panel, 204, 68, 62, 18, 13)
	local clutch = Gui.bar(panel, 14, 98, 80, 6, Gui.BLUE)
	local brake = Gui.bar(panel, 100, 98, 80, 6, Gui.RED)
	local throttle = Gui.bar(panel, 186, 98, 80, 6, Gui.GREEN)
	local keys = Gui.text(screen, 0, 0, 340, 28, 9)
	keys.AnchorPoint, keys.Position, keys.TextXAlignment = Vector2.new(1, 1), UDim2.new(1, -12, 1, -12), Enum.TextXAlignment.Right
	keys.TextTransparency, keys.TextStrokeTransparency = 0.2, 0.7
	local scale = Instance.new("UIScale", panel)
	local device = Gui.onDevice(function(device: Enum.PreferredInput)
		keys.Text = if Input.blocked["debug menu"] then "" else KEYS[device] or "" -- words are for testers
		scale.Scale = if device == Enum.PreferredInput.Touch then 0.6 else 1 -- room for the thumbs
	end)

	return {
		update = function(state: Types.State)
			local inputs, share = state.inputs, math.clamp(state.rpm / state.redline, 0, 1)
			revs.Size = UDim2.fromScale(share, 1)
			revs.BackgroundColor3 = if share > SHIFT_LIGHT then Gui.RED else Gui.WHITE
			local settings = state.settings
			local behind = boost.Parent :: Frame
			behind.Visible = settings.aspiration ~= "None"
			boost.Size = UDim2.fromScale(math.clamp(state.engine.boost / math.max(settings.boostBar, 0.01), 0, 1), 1)
			gear.Text = if state.gear == -1 then "R" elseif state.gear == 0 then "N" else tostring(state.gear)
			speed.Text = tostring(math.round(math.abs(state.speed) * 3.6))
			handbrake.TextColor3 = if inputs.handbrake then Gui.RED else Gui.GREY
			gearbox.Text = if inputs.manual then "SEQ" else "AUTO"
			clutch.Size = UDim2.fromScale(if inputs.clutch or inputs.handbrake then 1 else 0, 1)
			brake.Size = UDim2.fromScale(inputs.brake, 1)
			throttle.Size = UDim2.fromScale(inputs.throttle, 1)
		end,
		stop = function()
			device:Disconnect()
			screen:Destroy()
		end,
	}
end

return dash :: Types.Plugin
