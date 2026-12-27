-- How the controls feel (Input.feel), with a stand-in for the keyboard and one controller.
local fixtures = require("./fixtures")
local near = fixtures.near

local function anything(): any
	return setmetatable({}, { __index = function(self, key) self[key] = anything(); return self[key] end })
end
local function signal(): any
	local all = {}
	return {
		Connect = function(_, run) all[run] = true; return { Disconnect = function() all[run] = nil end } end,
		Fire = function(_, ...) for run in table.clone(all) do run(...) end end,
	}
end

-- keys: what is held down. pad: where its sticks and triggers are, by name
local function hands(): any
	local Enum, h = anything(), { keys = {}, pad = {}, buttons = {} } :: any
	local service: any = {
		TouchEnabled = false, MouseEnabled = true, InputBegan = signal(), WindowFocusReleased = signal(), WindowFocused = signal(),
		GetFocusedTextBox = function() return nil end,
		IsKeyDown = function(_, key) for name in h.keys do if Enum.KeyCode[name] == key then return true end end return false end,
		GetConnectedGamepads = function() return { "pad" } end,
		IsGamepadButtonDown = function(_, _, key) for name in h.buttons do if Enum.KeyCode[name] == key then return true end end return false end,
		GetGamepadState = function()
			local all = {}
			for name, at in h.pad do table.insert(all, { KeyCode = Enum.KeyCode[name], Position = at }) end
			return all
		end,
	}
	h.Input = load("src/Input", {
		game = { GetService = function() return service end }, Enum = Enum, Font = { new = function() return {} end },
		Color3 = roblox.Color3, Vector2 = roblox.Vector2, UDim = roblox.UDim, UDim2 = roblox.UDim2,
	})
	h.Input.start()
	function h.press(name) service.InputBegan:Fire({ KeyCode = Enum.KeyCode[name] }, false) end
	function h.read(speed, dt) return h.Input.read({ steerPressRate = 5, steerReleaseRate = 7 }, speed or 20, speed or 20, dt or 0.1) end
	return h
end

return {
	["nothing set: the keys turn as fast as the car says, sticks and triggers as they are"] = function()
		local h = hands()
		h.keys.D = true
		near(h.read().steer, 0.5, 1e-9, "a key for 0.1 s")
		near(h.read(20, 1).steer, 1, 1e-9, "and all the way")
		h.keys.D = nil
		near(h.read().steer, 0.3, 1e-9, "let go")
		h = hands()
		h.pad = { Thumbstick1 = Vector3.new(-0.525, 0, 0), ButtonR2 = Vector3.new(0, 0, 0.4) }
		near(h.read().steer, -0.5, 1e-6, "stick"); near(h.read().throttle, 0.4, 1e-6, "trigger")
	end,
	["no key and no button does a test action, not even one that asks for it"] = function()
		local h = hands()
		local pressed = {}
		local TESTS = { "debug", "debug menu", "next setup", "practice pad" }
		for _, action in TESTS do
			h.Input.on(action, function() table.insert(pressed, action) end)
		end
		local function all()
			for _, code in require("@lune/roblox").Enum.KeyCode:GetEnumItems() do h.press(code.Name) end
		end
		all()
		h.Input.bind({ debug = "F6", ["debug menu"] = "G", throttle = "W" }, { ["next setup"] = "ButtonL3", ["practice pad"] = "ButtonA" }, true)
		all()
		assert(#pressed == 0, table.concat(pressed, ", "))
		for _, action in TESTS do h.Input.press(action) end
		assert(#pressed == 4, "a button on the screen can")
	end,
	["buttons of the player's own: clutch and handbrake swapped, gas on a button, nothing while the menu waits"] = function()
		local h = hands()
		h.pad = { ButtonR2 = Vector3.new(0, 0, 1) }
		h.read() -- no longer parked, which holds the handbrake by itself
		h.buttons.ButtonR1 = true
		assert(h.read().handbrake and not h.read().clutch, "as we made it")
		local keys = { throttle = "I", hand = "Space" }
		h.Input.bind(keys, { hand = "ButtonL1", clutch = "ButtonR1", throttle = "ButtonA", brake = "ButtonL2", ["gear up"] = "ButtonR2" }, true)
		assert(h.read().clutch and not h.read().handbrake, "swapped")
		h.buttons = { ButtonL1 = true, ButtonA = true }
		near(h.read().throttle, 1, 0, "the gas is a button")
		assert(h.read().handbrake)
		h.pad = { ButtonR2 = Vector3.new(0, 0, 1) }
		h.buttons = {}
		near(h.read().throttle, 0, 0, "the old trigger is no gas")
		local up = 0
		h.Input.on("gear up", function() up += 1 end)
		h.press("ButtonR2"); h.press("ButtonY"); h.press("E")
		assert(up == 1, "only the new one")
		h.keys.I = true
		near(h.read().throttle, 1, 0, "a key")
		h.Input.catching = true
		near(h.read().throttle, 0, 0, "that one is for the menu")
	end,
	["keys: faster, slower, not all the way"] = function()
		local h = hands()
		h.Input.feel.keyTurn, h.Input.feel.keyBack, h.Input.feel.keyMost = 0.5, 2, 0.8
		h.keys.A = true
		near(h.read().steer, -0.25, 1e-9, "half as fast")
		near(h.read(20, 2).steer, -0.8, 1e-9, "the most")
		h.keys.A = nil
		near(h.read(20, 0.05).steer, -0.1, 1e-9, "back twice as fast")
	end,
	["sticks: dead zone, full early, the look stick the other way round"] = function()
		local h = hands()
		local feel = h.Input.feel
		feel.stickZone, feel.pedalFull, feel.lookX, feel.lookY, feel.lookSpeed = 0.3, 0.5, -1, -1, 2
		h.pad = { Thumbstick1 = Vector3.new(0.25, 0, 0), ButtonL2 = Vector3.new(0, 0, 0.5), Thumbstick2 = Vector3.new(1, 0, 0) }
		near(h.read().steer, 0, 0, "in the dead zone"); near(h.read().brake, 1, 1e-6, "full")
		near(math.deg(h.Input.look()), 90, 1e-6, "it looks left")
		near(h.Input.lookStick().X, -2, 1e-6, "free camera")
	end,
	["the handbrake key: hold it, or on and off"] = function()
		for _, stays in { false, true } do
			local h = hands()
			h.Input.feel.handStays = stays
			h.keys.W, h.keys.Space = true, true
			assert(h.read().handbrake)
			h.keys.Space = nil
			assert(h.read().handbrake == stays, "let go")
			h.keys.Space = true
			assert(h.read().handbrake ~= stays, "pressed again")
		end
	end,
	["back on the road: once or twice. Shifting: takes over, or does nothing"] = function()
		local h = hands()
		local times = 0
		h.Input.on("back on road", function() times += 1 end)
		h.press("R")
		assert(times == 1)
		h.Input.feel.twice = true
		h.press("R")
		assert(times == 1, "at the first press")
		h.press("R")
		assert(times == 2, "not at the second")
		h.Input.feel.takeOver = false
		h.press("E")
		assert(not h.Input.gearbox() and h.read().shift == 0)
		h.Input.feel.takeOver = true
		h.press("E")
		assert(h.Input.gearbox() and h.read().shift == 1)
	end,
}
