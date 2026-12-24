-- The debug menu's buttons for setups: choosing, saving, deleting. With a stand-in for Roblox that knows just enough for the menu.
local W = require("./world")
local near = W.near

local function signal(): any
	local all = {}
	return {
		Connect = function(_, run) all[run] = true; return { Disconnect = function() all[run] = nil end } end,
		Fire = function(_, ...) for run in table.clone(all) do run(...) end end,
	}
end
local EVENTS = { Activated = true, FocusLost = true, InputBegan = true, InputEnded = true, InputChanged = true, WindowFocused = true, WindowFocusReleased = true }
local instance: any = {}
function instance.__index(self, key)
	if instance[key] then return instance[key] end
	if EVENTS[key] then self[key] = signal(); return self[key] end
	return nil
end
function instance.__newindex(self, key, value)
	if key ~= "Parent" then rawset(self, key, value); return end
	if self.parent then table.remove(self.parent.children, table.find(self.parent.children, self)) end
	rawset(self, "parent", value)
	if value then table.insert(value.children, self) end
end
function instance:GetChildren() return table.clone(self.children) end
function instance:Destroy() self.Parent = nil end
function instance:WaitForChild(name) return self[name] end
function instance:GetPropertyChangedSignal() return signal() end
function instance:CaptureFocus() end
local function new(class: string, parent: any?): any
	local made = setmetatable({ class = class, children = {} }, instance) :: any
	if parent then made.Parent = parent end
	return made
end
local function anything(): any
	return setmetatable({}, { __index = function(self, key) self[key] = anything(); return self[key] end })
end

-- A menu for a car, and hands to press it
local function menu(before: ((any) -> ())?): any
	local gui, camera, later, clock = new("PlayerGui"), new("Camera"), {}, 0
	camera.ViewportSize = roblox.Vector2.new(1280, 720)
	local services: any = { Players = { LocalPlayer = { WaitForChild = function() return gui end, GetPropertyChangedSignal = function() return signal() end } }, UserInputService = new("UserInputService") }
	local DebugMenu, inside
	-- The menu's own copies of Tuning and Input
	local extra: any = {
		game = { GetService = function(_, name) return services[name] or new(name) end }, workspace = { CurrentCamera = camera },
		Instance = { new = new }, Enum = anything(), Font = { new = function() return {} end }, print = function() end,
		Vector2 = roblox.Vector2, UDim = roblox.UDim, UDim2 = roblox.UDim2, Color3 = roblox.Color3,
		task = { spawn = function(run, ...) run(...) end, defer = function(run, ...) run(...) end, delay = function(time, run) table.insert(later, { at = clock + time, run = run }) end },
	}
	local kept: any = {} -- each file once
	local function get(path: string): any
		if string.find(path, "^src/Sim/") or string.find(path, "^src/Tyre/") then return load(path) end -- nothing of Roblox in these
		if kept[path] == nil then
			local own = table.clone(extra)
			own.require = function(relative) return get("src/" .. string.sub(relative, 3)) end
			kept[path] = load(path, own)
		end
		return kept[path]
	end
	DebugMenu = get("src/DebugMenu")
	inside = { DebugMenu = DebugMenu, Tuning = get("src/Tuning"), Input = get("src/Input"), gui = gui }
	if before then before(inside) end

	function inside.drive(over: any?)
		local w = W.new({ kmh = 40 })
		inside.car = w.car
		inside.stop, inside.refit = DebugMenu.start(w.car, over)
	end
	local function all(from: any, into: { any }): { any }
		for _, child in from.children do
			if child.Visible ~= false and child.Enabled ~= false then table.insert(into, child); all(child, into) end
		end
		return into
	end
	function inside.find(words: string): any
		for _, each in all(gui, {}) do if each.class == "TextButton" and each.Text == words then return each end end
		return nil
	end
	function inside.click(words: string) local found = inside.find(words); assert(found, `no button {words}`); found.Activated:Fire() end
	function inside.nameBox(): any
		for _, each in all(gui, {}) do if each.class == "TextBox" and each.PlaceholderText then return each end end
		return nil
	end
	function inside.says(words: string): boolean
		for _, each in all(gui, {}) do if each.Text and string.find(each.Text, words, 1, true) then return true end end
		return false
	end
	function inside.wait(time: number)
		clock += time
		local now = later
		later = {}
		for _, each in now do if each.at <= clock then each.run() else table.insert(later, each) end end
	end
	-- One press of + on the first page: the first row is Power, the fourth Grip
	function inside.plus(which: number)
		for _, each in all(gui, {}) do
			if each.class == "TextButton" and each.Text == "+" then
				which -= 1
				if which == 0 then each.Activated:Fire(); return end
			end
		end
		error("no such +")
	end
	inside.grip = function() return inside.car.settings.grip * 100 end
	inside.hp = function() return inside.car.settings.power / 745.7 end
	inside.drive()
	inside.Input.press("debug menu")
	return inside
end
local function setup(name: string, values: any): any return { name = name, hint = `hint of {name}`, values = values } end
-- Someone who may save. m.saves, m.removes: what the game was asked
local function saver(m: any)
	m.saves, m.removes = {}, {}
	m.DebugMenu.saver = {
		save = function(name, values) table.insert(m.saves, { name = name, values = values }) end,
		remove = function(name) table.insert(m.removes, name) end,
	}
end

return {
	["who may not save has two buttons, and the third comes and goes with the saver"] = function()
		local m = menu()
		assert(m.find("UNDO MY CHANGES") and m.find("COPY SETTINGS") and not m.find("SAVE SETUP"))
		near(m.find("COPY SETTINGS").Position.X.Offset, 196, 0, "px")
		saver(m)
		m.DebugMenu.refresh()
		assert(m.find("SAVE SETUP"), "after a refresh, also on a page with numbers")
		m.click("SAVE SETUP")
		assert(m.nameBox() and not m.find("UNDO MY CHANGES"))
		m.DebugMenu.saver = nil
		m.DebugMenu.refresh()
		assert(not m.find("SAVE SETUP") and not m.nameBox() and m.find("UNDO MY CHANGES"), "and gone, with the bar")
	end,
	["the setups on top: a new list has new buttons, never narrower than 86 px"] = function()
		local m = menu()
		local list = {}
		for i = 1, 9 do list[i] = setup(`s{i}`, { grip = 50 + i }) end
		m.DebugMenu.setSaved(list)
		assert(m.find("Tarmac drift") and m.find("s9"))
		assert(m.find("s9").Size.X.Offset >= 86 and m.find("s9").parent.CanvasSize.X.Offset > 364, "it scrolls")
		m.click("s9")
		near(m.grip(), 59, 1e-6, "%")
		assert(m.find("s9").parent.CanvasPosition.X > 500, "the one in use is in sight")
		m.DebugMenu.setSaved({})
		assert(not m.find("s9"))
		near(m.grip(), 80, 1e-6, "%: it is gone, so the first")
		m.Input.press("next setup")
		near(m.grip(), 80, 1e-6, "%: only one")
	end,
	["a new list keeps the setup in use by its name, with your changes, and takes its new values"] = function()
		local m = menu()
		m.DebugMenu.setSaved({ setup("a", { grip = 60 }), setup("b", { grip = 70 }) })
		m.click("b")
		m.plus(1)
		local hp, tyre = m.hp(), m.car.wheels[1].tyre
		m.DebugMenu.setSaved({ setup("b", { grip = 70 }) })
		near(m.grip(), 70, 1e-6, "%"); near(m.hp(), hp, 1e-6, "hp")
		assert(m.car.wheels[1].tyre == tyre, "the car is left alone")
		m.DebugMenu.setSaved({ setup("a", { grip = 60 }), setup("b", { grip = 90 }) })
		near(m.grip(), 90, 1e-6, "%: someone saved it again"); near(m.hp(), hp, 1e-6, "hp: still your change")
		m.stop()
		m.DebugMenu.setSaved({ setup("0", {}), setup("a", { grip = 60 }), setup("b", { grip = 95 }) }) -- no car now
		m.drive()
		near(m.grip(), 95, 1e-6, "% in the next car")
		m.stop()
		m.DebugMenu.setSaved({})
		m.drive()
		near(m.grip(), 80, 1e-6, "%: gone while there was no car")
	end,
	["saving: the game gets the name and the numbers, and once it is in the list you drive it, with nothing twice"] = function()
		local m = menu()
		saver(m)
		m.DebugMenu.refresh()
		m.plus(1)
		local hp = m.hp()
		m.click("SAVE SETUP")
		assert(m.nameBox().Text == "" and not m.find("DELETE"))
		m.nameBox().Text = "  my   wet one "
		m.click("SAVE")
		assert(#m.saves == 1 and m.saves[1].name == "my wet one" and not m.nameBox())
		near(m.saves[1].values.power, hp, 1e-6, "hp saved")
		m.plus(4) -- before the answer: 80 to 82
		m.DebugMenu.setSaved({ setup("someone's", {}) }) -- not ours yet
		assert(m.says('Setup: Tarmac drift'))
		m.DebugMenu.setSaved({ setup("my wet one", m.saves[1].values), setup("someone's", {}) })
		assert(m.says("Setup: my wet one"))
		near(m.hp(), hp, 1e-6, "hp"); near(m.grip(), 82, 1e-6, "%: changed after saving")
		m.click("UNDO MY CHANGES")
		near(m.hp(), hp, 1e-6, "hp is saved"); near(m.grip(), 80, 1e-6, "% was not")
		m.click("Tarmac drift")
		near(m.hp(), 197.13, 0.01, "hp: Tarmac drift is clean again")
	end,
	["saving again under the same name waits for the new values"] = function()
		local m = menu()
		saver(m)
		m.DebugMenu.setSaved({ setup("a", { grip = 60 }) })
		m.click("a")
		m.plus(4)
		m.click("SAVE SETUP")
		assert(m.nameBox().Text == "a" and m.find("DELETE"))
		m.click("SAVE")
		m.DebugMenu.setSaved({ setup("a", { grip = 60 }), setup("other", {}) })
		near(m.grip(), 62, 1e-6, "%: still your change")
		m.DebugMenu.setSaved({ setup("a", m.saves[1].values), setup("other", {}) })
		m.click("UNDO MY CHANGES")
		near(m.grip(), 62, 1e-6, "%: now it is saved")
	end,
	["names that are not good"] = function()
		local m = menu()
		saver(m)
		m.DebugMenu.refresh()
		m.click("SAVE SETUP")
		for name, words in { ["  "] = "1 to 24", [string.rep("x", 25)] = "1 to 24", ["tarmac Drift "] = "cannot be changed" } do
			m.nameBox().Text = name
			m.click("SAVE")
			assert(#m.saves == 0 and m.nameBox() and m.says(words), name)
		end
		m.click("CANCEL")
		assert(not m.says("cannot be changed") and not m.says("1 to 24") and m.find("SAVE SETUP"))
		m.click("SAVE SETUP")
		m.nameBox().Text = string.rep("é", 24)
		m.click("SAVE")
		assert(#m.saves == 1, "24 letters, not bytes")
	end,
	["deleting needs a second press within 4 s"] = function()
		local m = menu()
		saver(m)
		m.DebugMenu.setSaved({ setup("a", { grip = 60 }) })
		m.click("a")
		m.click("SAVE SETUP")
		m.click("DELETE")
		m.wait(4.1)
		m.click("DELETE")
		assert(#m.removes == 0, "too late: that was a first press")
		m.click("SURE?")
		assert(m.removes[1] == "a" and #m.removes == 1 and not m.nameBox())
		m.DebugMenu.setSaved({})
		near(m.grip(), 80, 1e-6, "%")
	end,
	["players without the menu: a list does no harm, and the car keeps its setup"] = function()
		local m = menu(function(m) m.Input.blocked["debug menu"] = true end)
		m.DebugMenu.setSaved({ setup("a", { grip = 60 }) })
		near(m.grip(), 80, 1e-6, "%")
		m.refit()
		m.stop()
		assert(#m.gui.children == 0)
	end,
}
