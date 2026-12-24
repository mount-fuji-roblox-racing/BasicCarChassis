-- THE PHONE'S BUTTONS.
-- The phone's controls: pedals and handbrake right, steering left, small buttons on top. Steering has three modes:
-- buttons, tilting the phone, and sliders. Hidden while a keyboard or controller is in use.
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Devices = require("./Devices")
local Gui = require("./Gui")

local Touch = {}

export type Touch = { read: (speed: number, manual: boolean) -> Devices.Asked, stop: () -> (), touching: { [any]: Vector2 } }

local BIG, SMALL, GAP = 80, 46, 10 -- px
local TOP = 48 -- px from the top to the small buttons: the game has its money above them
local SLOW = 1.4 -- m/s. Get out and the steering mode only show when slower
local FAINT, PUSHED = 0.72, 0.3 -- see-through
-- How it feels to the hands. A game can change these at any time, as Input.feel
Touch.feel = {
	tiltFull = 40, tiltZone = 0.12, -- deg for full lock; of that, still
	slideZone = 0.1, -- of the steering slider, from its middle, still
}

-- ===== THE THREE STEERING MODES =====
local mode = "Buttons" -- kept for the next car
Touch.inMenu = false -- true: the game has its own place to choose it, so no button for it here

local function nextMode(): string
	if mode == "Buttons" then
		return if UserInputService.GyroscopeEnabled then "Tilt" else "Sliders"
	end
	return if mode == "Tilt" then "Sliders" else "Buttons"
end

local set = nil :: ((new: string) -> ())? -- of the screen that is there now

-- new: "Buttons", "Tilt" or "Sliders". A phone that does not know how it is held cannot steer by tilting. Returns the mode
function Touch.use(new: string?): string
	if new and (new ~= "Tilt" or UserInputService.GyroscopeEnabled) then
		mode = new
		if set then
			set(new)
		end
	end
	return mode
end

-- ===== HELPERS: make a button, and is a finger on it? =====
-- x, y: px from the corner that it belongs to. right: that corner is the right one. top: and the upper one
local function button(screen: ScreenGui, words: string, right: boolean, top: boolean, x: number, y: number, width: number, height: number): any
	local new = Gui.make("TextButton", screen, 0, 0, width, height, Gui.INK)
	new.AnchorPoint = Vector2.new(if right then 1 else 0, if top then 0 else 1)
	new.Position = UDim2.new(new.AnchorPoint.X, if right then -x else x, new.AnchorPoint.Y, if top then y else -y)
	new.AutoButtonColor, new.BackgroundTransparency = false, FAINT
	new.Text, new.TextColor3, new.FontFace, new.TextSize = words, Gui.WHITE, Gui.FONT, if height > SMALL then 18 else 12
	Instance.new("UICorner", new).CornerRadius = UDim.new(0, 6)
	Gui.edge(new).Transparency = 0.6
	Gui.fit(new)
	return new
end

local function isIn(at: Vector2, area: GuiObject): boolean
	local from = at - area.AbsolutePosition
	return area.Visible and from.X >= 0 and from.Y >= 0 and from.X <= area.AbsoluteSize.X and from.Y <= area.AbsoluteSize.Y
end

-- ===== THE SCREEN =====
-- press: what a small button does, by the name of its action
function Touch.start(press: (action: string) -> ()): Touch
	local screen = Instance.new("ScreenGui")
	screen.Name, screen.ResetOnSpawn = "RIJ touch", false

	-- The big buttons. To move one, change the two numbers after true/false: px from its corner
	local far = BIG + GAP
	local left = button(screen, "<", false, false, 20, 20, BIG, BIG)
	local right = button(screen, ">", false, false, 20 + far, 20, BIG, BIG)
	left.TextSize, right.TextSize = 34, 34
	local slider = button(screen, "<   STEER   >", false, false, 20, 20, BIG * 2.5, BIG)
	local gas = button(screen, "GAS", true, false, 20, 20, BIG, BIG * 1.6)
	local brake = button(screen, "BRAKE", true, false, 20 + far, 20, BIG, BIG * 1.6)
	local hand = button(screen, "HAND-\nBRAKE", true, false, 20, 20 + BIG * 1.6 + GAP, BIG, 50)
	-- Only when you shift yourself. Above the brake. Left of the brake is free: the dash and the game's own button are there
	local up = button(screen, "+", true, false, 20 + far, 20 + BIG * 1.6 + GAP, SMALL, 50)
	local down = button(screen, "-", true, false, 20 + far + SMALL + 6, 20 + BIG * 1.6 + GAP, SMALL, 50)
	up.Visible, down.Visible = false, false

	-- The buttons that you tap instead of hold
	local taps: { [GuiButton]: () -> () } = {
		[up] = function() press("gear up") end,
		[down] = function() press("gear down") end,
	}
	local small = {}
	for i, each in { { "AUTO", "gearbox" }, { "CAM", "camera" }, { "STEER", "" }, { "EXIT", "get out" } } do
		local new = button(screen, each[1], false, true, 20 + (i - 1) * (SMALL + 6), TOP, SMALL, SMALL)
		small[each[1]] = new
		taps[new] = function() press(each[2]) end
	end

	local function setMode(new: string)
		mode = new
		left.Visible, right.Visible, slider.Visible = mode == "Buttons", mode == "Buttons", mode == "Sliders"
		small.STEER.Text = string.upper(mode)
		small.STEER.TextSize = 9
	end
	setMode(mode)
	set = setMode
	taps[small.STEER] = function() setMode(nextMode()) end
	for area, run in taps do
		area.Activated:Connect(run)
	end

	-- Fingers
	-- Every finger on the glass and where it is. A finger may slide from one button to the next. On a slider it stays with
	-- the slider that it started on
	local touching: { [any]: Vector2 } = {}
	local startedOn: { [any]: GuiObject } = {}
	local function onTouch(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch then
			touching[input] = Vector2.new(input.Position.X, input.Position.Y)
		end
	end
	local connections = {
		UserInputService.InputBegan:Connect(onTouch),
		UserInputService.InputChanged:Connect(onTouch),
		UserInputService.InputEnded:Connect(function(input: InputObject)
			touching[input], startedOn[input] = nil, nil
		end),
		Gui.onDevice(function(device: Enum.PreferredInput)
			screen.Enabled = device == Enum.PreferredInput.Touch
			GuiService.TouchControlsEnabled = false -- Roblox's own stick and jump button are in the way
			table.clear(touching)
			table.clear(startedOn)
		end),
	}

	local function pushed(area: GuiObject): boolean
		local on = false
		for _, at in touching do
			on = on or isIn(at, area)
		end
		area.BackgroundTransparency = if on then PUSHED else FAINT
		return on
	end
	-- 0 to 1 along a slider, or nil when no finger is on it. Pedals: from the bottom up
	local function slid(area: GuiObject, upwards: boolean): number?
		for finger, at in touching do
			if startedOn[finger] == nil and isIn(at, area) then
				startedOn[finger] = area
			end
			if startedOn[finger] == area then
				local share = (at - area.AbsolutePosition) / area.AbsoluteSize
				area.BackgroundTransparency = PUSHED
				return math.clamp(if upwards then 1.15 - share.Y * 1.15 else share.X, 0, 1) -- full just below the top
			end
		end
		area.BackgroundTransparency = FAINT
		return nil
	end

	-- Steering that can stop halfway: tilt and slider
	local function steer(): number
		if mode == "Tilt" then
			local _, turned = UserInputService:GetDeviceRotation()
			return Devices.deadzone(math.deg(math.asin(math.clamp(turned.LookVector.X, -1, 1))) / Touch.feel.tiltFull, Touch.feel.tiltZone)
		elseif mode == "Sliders" then
			return Devices.deadzone((slid(slider, false) or 0.5) * 2 - 1, Touch.feel.slideZone)
		end
		return 0
	end

	screen.Parent = Gui.home()
	return {
		touching = touching,
		read = function(speed: number, manual: boolean): Devices.Asked
			small.EXIT.Visible, small.STEER.Visible = speed < SLOW, speed < SLOW and not Touch.inMenu
			small.EXIT.Position = UDim2.fromOffset(20 + (if Touch.inMenu then 2 else 3) * (SMALL + 6), TOP)
			small.AUTO.Text = if manual then "SEQ" else "AUTO"
			up.Visible, down.Visible = manual, manual
			if not screen.Enabled then
				return Devices.combine({})
			end
			local analog = mode == "Sliders"
			return {
				steer = steer(),
				keys = (if pushed(right) then 1 else 0) - (if pushed(left) then 1 else 0), -- hidden in the other modes
				throttle = if analog then slid(gas, true) or 0 else (if pushed(gas) then 1 else 0),
				brake = if analog then slid(brake, true) or 0 else (if pushed(brake) then 1 else 0),
				handbrake = pushed(hand),
				clutch = false, -- the gearbox does it
			}
		end,
		stop = function()
			for _, each in connections do
				each:Disconnect()
			end
			set = nil
			screen:Destroy()
			GuiService.TouchControlsEnabled = true
		end,
	}
end

return Touch
