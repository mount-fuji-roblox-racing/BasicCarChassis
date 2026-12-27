-- WHAT THE DRIVER PRESSES. To change a key or a button, change the lists below. A game can let its players change them: Input.bind.
--
-- Every key and button of the car, for keyboard, mouse, controller and phone. All work at the same time.
-- Held things (pedals, steering) go into read(). Presses (gears, lights) become a named action that anyone can listen to.
-- A wheel works if Roblox sees it as a controller.
local UserInputService = game:GetService("UserInputService")
local Types = require("./Types")
local Controls = require("./Sim/Controls")
local Devices = require("./Devices")
local Touch = require("./Touch")

local Input = {}

-- The Studio checks (tests/studio) drive the car by setting this. nil: the player drives
Input.scripted = nil :: Types.Inputs?
Input.mouse = false -- steering with the mouse. N switches it
Input.blocked = {} :: { [string]: boolean } -- actions that do nothing. The game puts the test actions in here, in the place for players
-- How it feels to the hands. A game can change these at any time, for example from its settings. Those of the phone: Touch.feel
Input.feel = {
	keyTurn = 1, keyBack = 1, -- how fast the keys turn the wheel, and let it go: times what the car has
	keyMost = 1, -- how far they turn it, of full lock
	stickZone = 0.05, stickFull = 1, stickSoft = 0, -- see Devices.stick
	pedalZone = 0, pedalFull = 1, -- the same for the triggers
	mouseFull = 0.35, mouseZone = 0.2, -- full lock this far from the middle, of the screen's width; of that way, still
	lookKeys = math.rad(50), -- Z and C
	lookX = 1, lookY = 1, -- the look stick. -1: the other way round
	lookSpeed = 1, -- the same stick in the free camera
	handStays = false, -- the handbrake stays on until the next press, also when fast
	takeOver = true, -- shifting yourself ends the automatic. false: these keys do nothing in it
	twice = false, -- the keys that put the car somewhere else only work on the second press
}

-- ===== PRESSED ONCE: which key does what =====
local KEY = Enum.KeyCode
local KEYBOARD: { [string]: string } = {
	throttle = "W", brake = "S", left = "A", right = "D", hand = "Space", clutch = "LeftShift", ["look left"] = "Z", ["look right"] = "C",
	["gear up"] = "E", ["gear down"] = "Q", gearbox = "Y", camera = "V", lights = "H", mouse = "N", restart = "T", ["back on road"] = "R", ["get out"] = "Backspace",
}
-- As in A-Chassis, but with the handbrake and the clutch the other way round (the owner's wish)
local PAD: { [string]: string } = {
	throttle = "ButtonR2", brake = "ButtonL2", hand = "ButtonR1", clutch = "ButtonL1",
	["gear up"] = "ButtonY", ["gear down"] = "ButtonX", gearbox = "DPadUp", camera = "DPadLeft", restart = "DPadDown", ["back on road"] = "DPadRight", ["get out"] = "ButtonB",
}
local HELD = { throttle = true, brake = true, left = true, right = true, hand = true, clutch = true, ["look left"] = true, ["look right"] = true } -- the others are pressed once
local actions: { [Enum.KeyCode]: string } = {}
local keys: { [string]: Enum.KeyCode }, buttons: { [string]: Enum.KeyCode } = {}, {}
Input.changed = false -- the player has keys of their own
Input.catching = false -- the menu waits for a key to give it something to do: the car hears nothing

-- keyboard, pad: the key for each thing, by name. "None", or not in it: there is none.
-- The test actions ("debug", "debug menu", "next setup", "practice pad") never have one, so that nobody presses them by accident: a button on
-- the screen calls Input.press
function Input.bind(keyboard: { [string]: string }, pad: { [string]: string }, changed: boolean?)
	actions, keys, buttons, Input.changed = {}, {}, {}, changed == true
	for _, each in { { KEYBOARD, keyboard, keys }, { PAD, pad, buttons } } :: { any } do
		for id in if each[1] == PAD then each[2] else each[1] do
			local name = each[2][id]
			if KEYBOARD[id] and name and name ~= "None" then
				local code = (KEY :: any)[name]
				each[3][id] = code
				if not HELD[id] then
					actions[code] = id
				end
			end
		end
	end
end
Input.bind(KEYBOARD, PAD)
local LOOK_ZONE = 0.1 -- of the look stick's way, in the free camera
local TWICE, TWICE_WITHIN = { ["back on road"] = true, restart = true }, 1 -- s, see Input.feel.twice
local STILL = 0.3 -- m/s. Slower than this with no pedal down, it parks
local SLOW = 1.4 -- m/s (5 km/h). Faster than this, one wrong button on a controller or phone must not throw you out

-- ===== WHAT IT REMEMBERS =====
local listeners: { [string]: { [any]: () -> () } } = {}
local connections: { RBXScriptConnection } = {}
local touch: Touch.Touch? = nil
local reversing = false
local handbrake, handbrakeHeld = false, false
local manual = false -- sequential gearbox
local shift = 0 -- presses since the last frame: up less down
local pace = 0 -- m/s
local keySteer = 0 -- how far the steering keys have turned the wheel, -1 to 1
local askedFor, askedAt = "", 0 -- the first of two presses, and when
local rates = { steerPressRate = 0, steerReleaseRate = 0 } -- the car's, times what the driver likes
local away = false -- the player clicked out of the window
local parked = true -- held by the handbrake until the driver does something, so that it does not roll away

-- ===== PRESSES: gears, lights, camera and so on =====
-- Run something when the driver presses for it. Returns how to stop that
function Input.on(action: string, run: () -> ()): () -> ()
	local all = listeners[action] or {}
	listeners[action] = all
	local id = {}
	all[id] = run
	return function()
		all[id] = nil
	end
end

function Input.press(action: string)
	if Input.blocked[action] then
		return
	end
	if action == "gear up" or action == "gear down" then
		if not manual and not Input.feel.takeOver then
			return
		end
		shift += if action == "gear up" then 1 else -1
		manual = true -- shifting yourself takes over from the automatic. "gearbox" gives it back
	elseif action == "gearbox" then
		manual = not manual
	elseif action == "mouse" then
		Input.mouse = not Input.mouse
	end
	for _, run in table.clone(listeners[action] or {}) do
		run()
	end
end

-- Is the gearbox manual? to: change it
function Input.gearbox(to: boolean?): boolean
	manual = if to == nil then manual else to
	return manual
end

-- How a phone steers: "Buttons", "Tilt" or "Sliders"
Input.steering = Touch.use

-- ===== GETTING IN AND OUT =====
-- From when the driver sits down. The E that got them in was before this, so it does not change gear
function Input.start()
	shift, reversing, handbrake, handbrakeHeld = 0, false, false, false
	keySteer, away, parked = 0, false, true
	touch = if UserInputService.TouchEnabled then Touch.start(Input.press) else nil
	local function onPress(input: InputObject, taken: boolean)
		local action = actions[input.KeyCode]
		if action and not taken and not Input.catching and not (action == "get out" and input.KeyCode == buttons["get out"] and pace > SLOW) then
			if Input.feel.twice and TWICE[action] and (askedFor ~= action or os.clock() - askedAt > TWICE_WITHIN) then
				askedFor, askedAt = action, os.clock()
				return
			end
			askedFor = ""
			Input.press(action)
		end
	end
	connections = {
		UserInputService.InputBegan:Connect(onPress),
		-- A key that comes up in another window is never heard of here, and the car would drive on by itself
		UserInputService.WindowFocusReleased:Connect(function()
			away = true
		end),
		UserInputService.WindowFocused:Connect(function()
			away = false
		end),
	}
end

-- After a restart: the wheel is straight, the car is not in reverse, and it waits for the driver
function Input.letGo()
	reversing, handbrake, keySteer, parked, shift = false, false, 0, true, 0
end

function Input.stop()
	for _, connection in connections do
		connection:Disconnect()
	end
	if touch then
		touch.stop()
	end
	connections, touch = {}, nil
end

-- ===== HELD DOWN: pedals and steering, one function per device =====
local function held(...: Enum.KeyCode): boolean
	for _, key in { ... } do
		if UserInputService:IsKeyDown(key) then
			return true
		end
	end
	return false
end

local function amount(on: boolean): number
	return if on then 1 else 0
end

-- The key that does this now. On a controller: is that button down?
local function down(id: string): boolean
	return keys[id] ~= nil and held(keys[id])
end

local function keyboard(): Devices.Asked
	return {
		throttle = amount(down("throttle") or held(KEY.Up)),
		brake = amount(down("brake") or held(KEY.Down)),
		steer = 0,
		keys = amount(down("right") or held(KEY.Right)) - amount(down("left") or held(KEY.Left)),
		handbrake = down("hand"),
		clutch = down("clutch"),
	}
end

-- Left button goes, right button brakes, the pointer steers. The left hand has the handbrake and the clutch
local function mouse(): Devices.Asked
	local width = workspace.CurrentCamera.ViewportSize.X
	local across = (UserInputService:GetMouseLocation().X - width / 2) / (width * Input.feel.mouseFull)
	return {
		throttle = amount(UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)),
		brake = amount(UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)),
		steer = Devices.deadzone(across, Input.feel.mouseZone),
		keys = 0,
		handbrake = down("clutch") or down("hand"),
		clutch = down("throttle"),
	}
end

local function sticks(pad: Enum.UserInputType): { [Enum.KeyCode]: Vector3 }
	local at = {}
	for _, input in UserInputService:GetGamepadState(pad) do
		at[input.KeyCode] = input.Position
	end
	return at
end

local function controller(pad: Enum.UserInputType): Devices.Asked
	local at, feel = sticks(pad), Input.feel
	local function pressed(id: string): boolean
		return buttons[id] ~= nil and UserInputService:IsGamepadButtonDown(pad, buttons[id])
	end
	local function pedal(id: string): number -- a trigger can be pressed halfway, a button can not
		local code = buttons[id]
		if code == KEY.ButtonR2 or code == KEY.ButtonL2 then
			return Devices.stick((at[code] or Vector3.zero).Z, feel.pedalZone, feel.pedalFull, 0)
		end
		return amount(pressed(id))
	end
	return {
		throttle = pedal("throttle"),
		brake = pedal("brake"),
		steer = Devices.stick((at[KEY.Thumbstick1] or Vector3.zero).X, feel.stickZone, feel.stickFull, feel.stickSoft),
		keys = 0,
		handbrake = pressed("hand"),
		clutch = pressed("clutch"),
	}
end

-- ===== EVERY FRAME: all devices together =====
local function devices(speed: number): { Devices.Asked }
	local all = {}
	if Input.catching then
		return all
	end
	if not UserInputService:GetFocusedTextBox() then -- not typing in the chat
		table.insert(all, if Input.mouse and UserInputService.MouseEnabled then mouse() else keyboard())
	end
	for _, pad in UserInputService:GetConnectedGamepads() do
		table.insert(all, controller(pad))
	end
	if touch then
		table.insert(all, touch.read(speed, manual))
	end
	return all
end

-- What the driver does now. forwards: m/s the car rolls forwards. speed: m/s any way, so that the handbrake does not stay
-- on in a sideways slide. dt: s since the last frame
function Input.read(settings: Types.Settings, forwards: number, speed: number, dt: number): Types.Inputs
	pace = speed
	if Input.scripted then
		return Input.scripted
	end
	local asked = Devices.combine(if away then {} else devices(speed))
	rates.steerPressRate = settings.steerPressRate * Input.feel.keyTurn
	rates.steerReleaseRate = settings.steerReleaseRate * Input.feel.keyBack
	keySteer = Controls.smooth(rates :: any, keySteer, asked.keys * Input.feel.keyMost, dt)

	handbrake = Controls.handbrake(handbrake, handbrakeHeld, asked.handbrake, speed, Input.feel.handStays)
	handbrakeHeld = asked.handbrake
	local throttle, brake
	throttle, brake, reversing = Devices.pedals(asked.throttle, asked.brake, forwards, reversing, manual)
	-- Parked: from a restart, or from standing still with no pedal down, until a pedal is touched
	local pedal = math.max(asked.throttle, asked.brake) > 0.05
	parked = not pedal and (parked or speed < STILL)
	local shifted = shift
	shift = 0
	return {
		throttle = throttle,
		brake = brake,
		steer = Devices.stronger(keySteer, asked.steer),
		handbrake = handbrake or parked,
		reverse = reversing,
		clutch = asked.clutch,
		manual = manual,
		shift = shifted,
	}
end

-- ===== LOOKING AROUND =====
-- Where the driver looks: rad to the left. Two keys (Z and C), or the right stick. Pressing that stick looks back
function Input.look(): number
	local look = 0
	if not UserInputService:GetFocusedTextBox() then
		look = Input.feel.lookKeys * (amount(down("look left")) - amount(down("look right")))
	end
	for _, pad in UserInputService:GetConnectedGamepads() do
		local stick = sticks(pad)[KEY.Thumbstick2] or Vector3.zero
		local asked = if UserInputService:IsGamepadButtonDown(pad, KEY.ButtonR3) then math.pi else Devices.look(stick.X * Input.feel.lookX, stick.Y)
		look = if asked ~= 0 then asked else look
	end
	return look
end

-- The right stick itself, for the free camera
function Input.lookStick(): Vector2
	for _, pad in UserInputService:GetConnectedGamepads() do
		local stick = sticks(pad)[KEY.Thumbstick2] or Vector3.zero
		if stick.Magnitude > LOOK_ZONE then
			return Vector2.new(stick.X * Input.feel.lookX, -stick.Y * Input.feel.lookY) * Input.feel.lookSpeed
		end
	end
	return Vector2.zero
end

return Input
