-- THE DEBUG MENU. It has no key: the game has a button that calls Input.press("debug menu"). Change any number of the car while you drive it. What is in it: Tuning.
-- The setups on top: the one in Setups, then the ones that developers saved.
-- Press + and -, or click a number and type one. Yellow: you changed it.
-- The game can add pages of buttons (DebugMenu.pages), such as money and cars to test with. SOUNDS is one of our own.
-- SAVE SETUP keeps your numbers under a name. Only for who may: the game sets DebugMenu.saver, does the saving, and hands the
-- list back with DebugMenu.setSaved. What you do not save lasts until you leave. COPY SETTINGS shows what you changed as text, and prints it to the Output window.
local Engine = require("./Sim/Engine")
local Gui = require("./Gui")
local Input = require("./Input")
local Setups = require("./Setups")
local SoundTest = require("./SoundTest")
local Tuning = require("./Tuning")

local DebugMenu = {}

local WIDE, ROW, LIST_TOP = 384, 34, 138 -- px
local TABS, TAB_TALL = 5, 22 -- in a row; px
local PRESS_TALL = 28 -- px, a button on a page
local TALLEST, BOTTOM = 560, 40
local SETUP_LEAST = 86 -- px, a setup's button. More than fit: the row scrolls
local NAME_MOST = 24 -- letters in the name of a setup
local SURE = 4 -- s to press DELETE again
local MARGIN = 10 -- px, from the top and the bottom of the screen
local TOAST = 2.5 -- s that the name of a new setup stays on the screen
local DARK, BUTTON = Color3.fromRGB(18, 19, 22), Color3.fromRGB(52, 54, 60)

-- A page of buttons: some lines, each with a title, a hint and buttons under it. `on` lights a button up. across: buttons in a row
export type Press = { name: string, run: () -> (), on: (() -> boolean)? }
export type PageLine = { title: string, hint: (string | () -> string)?, across: number?, buttons: { Press } }
export type Page = { name: string, lines: { PageLine } }

local listen: { Press } = {}
for i, each in SoundTest.ALL do
	listen[i] = { name = each.name, run = function() SoundTest.pick(each.id) end, on = function() return SoundTest.now == each.id end }
end
table.insert(listen, { name = "REAL ENGINE", run = function() SoundTest.pick(nil) end, on = function() return SoundTest.now == nil end })
DebugMenu.pages = { { name = "SOUNDS", lines = {
	{ title = "Listen without driving", hint = "Stays on when you change cars. Not every car has a limiter.", across = 3, buttons = listen },
} } } :: { Page }
DebugMenu.refresh = nil :: (() -> ())? -- after something that a page shows has changed. nil: no menu now

-- Kept for the next car
local open, group = false, "MAIN"
local index, changed = 1, {} :: Tuning.Changed

-- ===== SAVED SETUPS =====
type Values = { [string]: number } -- row id -> value as shown, see Tuning.values
-- How this person saves and deletes. nil: they may not. The game can set it at any time
DebugMenu.saver = nil :: { save: (name: string, values: Values) -> (), remove: (name: string) -> () }?
-- What this person saved and is not in the list yet. before: what had that name until now
local asked = nil :: { name: string, from: string, values: Values, before: Values? }?
-- The menu of the car that is driven. show: the list is new, and maybe the setup in use too
local live = nil :: { session: Tuning.Session, show: (another: boolean) -> () }?

local function same(a: Values?, b: Values?): boolean
	if not a or not b then
		return a == b
	end
	for id, value in a do
		if not b[id] or math.abs(b[id] - value) > 1e-6 * math.max(1, math.abs(value)) then
			return false
		end
	end
	for id in b do
		if not a[id] then
			return false
		end
	end
	return true
end

-- The game has the list of saved setups, or a new one. The setup in use stays, by its name. If it is gone: the first.
-- Is the one that this person just saved in it? Then that is the one in use now
function DebugMenu.setSaved(list: { { name: string, hint: string, values: Values } })
	local used = if live then live.session.setup else Tuning.list()[index]
	local saved = {}
	for i, each in list do
		saved[i] = { name = each.name, hint = each.hint, changes = {}, values = each.values }
	end
	Tuning.saved = saved
	local all, goal = Tuning.list(), used.name

	local at = asked and Tuning.find(asked.name)
	if asked and at then
		local values = all[at].values
		-- Still as it was before: this list is about something else, and ours is on its way
		if same(values, asked.values) or not same(values, asked.before) then
			local late = {} -- changed after pressing SAVE
			for id, value in changed[asked.from] or {} do
				if value ~= asked.values[id] then
					late[id] = value
				end
			end
			changed[asked.from] = nil
			changed[asked.name] = late
			goal, asked = asked.name, nil
		end
	end
	for name in changed do
		if not Tuning.find(name) then -- deleted
			changed[name] = nil
		end
	end

	index = Tuning.find(goal) or 1
	if live then
		local session, now = live.session, all[index]
		local another = now.name ~= used.name or not same(now.values, used.values)
		if another then
			Tuning.use(session, index)
		else -- leave the car alone: someone is driving it
			session.index, session.setup = index, now
		end
		live.show(another)
	end
end

local function button(parent: Instance, x: number, y: number, width: number, height: number, words: string, size: number, run: () -> ()): TextButton
	local new = Gui.make("TextButton", parent, x, y, width, height, BUTTON)
	new.Text, new.TextColor3, new.Font, new.TextSize = words, Gui.WHITE, Enum.Font.GothamBold, size
	Instance.new("UICorner", new).CornerRadius = UDim.new(0, 5)
	new.Activated:Connect(run)
	return new
end

local function light(which: TextButton, on: boolean)
	which.BackgroundColor3 = if on then Gui.BLUE else BUTTON
	which.TextColor3 = if on then DARK else Gui.WHITE
end

-- When someone gets in. car.settings must be this car's own copy. over: see Tuning.new.
-- Returns how to stop, and how to put `over` on again after it has changed
function DebugMenu.start(car: any, over: ((settings: any) -> ())?): (() -> (), () -> ())
	local session = Tuning.new(car, index, changed, over)
	local mine = { session = session, show = function(_another: boolean) end }
	live = mine
	local function gone()
		if live == mine then
			live = nil
		end
	end
	if Input.blocked["debug menu"] then -- players do not see it, but the car has its setup
		return gone, function()
			Tuning.use(session, session.index)
		end
	end

	local camera = workspace.CurrentCamera
	local function tall(): number
		return math.clamp(camera.ViewportSize.Y - 60 - 2 * MARGIN, 260, TALLEST) -- 60: Roblox's own bar
	end
	local height = tall()
	local screen, panel = Gui.panel("RIJ debug menu", Vector2.new(1, 0), Vector2.new(-150, MARGIN), WIDE, height)
	panel.BackgroundTransparency, panel.Active = 0.1, true
	screen.Enabled, screen.DisplayOrder = open, 5

	-- The name of the setup, for a moment, also with the menu closed
	local toast, toastPanel = Gui.panel("RIJ setup", Vector2.new(0.5, 0), Vector2.new(0, 80), 320, 40)
	local toastName, toastHint = Gui.text(toastPanel, 0, 4, 320, 18, 14), Gui.text(toastPanel, 0, 22, 320, 13, 10)
	local toasts = 0
	local function announce()
		toastName.Text, toastHint.Text = `Setup: {session.setup.name}`, session.setup.hint
		toast.Enabled = true
		toasts += 1
		local this = toasts
		task.delay(TOAST, function()
			if this == toasts then
				toast.Enabled = false
			end
		end)
	end

	-- ===== THE LIST: one line for each number =====
	local hint = Gui.text(panel, 10, 54, WIDE - 20, 12, 10)
	hint.TextTransparency = 0.3
	local list = Gui.make("ScrollingFrame", panel, 6, LIST_TOP, WIDE - 12, height - LIST_TOP - BOTTOM)
	list.BackgroundTransparency, list.ScrollBarThickness = 1, 6
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	local boxes: { { row: Tuning.Row, box: TextBox } } = {}
	local presses: { { button: TextButton, on: () -> boolean } } = {} -- of the page that is open
	local hints: { { label: TextLabel, text: () -> string } } = {}
	local setups: { TextButton }, tabs: { [string]: TextButton } = {}, {}
	local note = nil :: string? -- what is wrong with the name of a setup, in place of the hint

	-- ===== THE BUTTONS AT THE BOTTOM, or the bar to save a setup in their place =====
	local undo: TextButton, copyButton: TextButton, saveSetup: TextButton
	local nameBox: TextBox, save: TextButton, delete: TextButton, cancel: TextButton
	local naming = false -- the bar is open
	local function bottom()
		local maySave = DebugMenu.saver ~= nil
		naming = naming and maySave
		local y = height - 34
		local three = if maySave then { undo, copyButton, saveSetup } else { undo, copyButton }
		saveSetup.Visible = false
		local part = (WIDE - 12) / #three
		for i, each in three do
			each.Position, each.Size = UDim2.fromOffset(10 + (i - 1) * part, y), UDim2.fromOffset(part - 8, 26)
			each.TextSize, each.Visible = if maySave then 10 else 11, not naming
		end
		local bar = if session.setup.values then { save, delete, cancel } else { save, cancel }
		delete.Visible = false
		nameBox.Visible = naming
		nameBox.Position, nameBox.Size = UDim2.fromOffset(10, y), UDim2.fromOffset(WIDE - 20 - #bar * 66, 26)
		for i, each in bar do
			each.Position, each.Visible = UDim2.fromOffset(WIDE - 6 - (#bar - i + 1) * 66, y), naming
		end
	end

	local function refresh()
		bottom()
		hint.Text = session.setup.hint
		if group == "ENGINE" then
			local power, at, torque = Engine.most(car.settings)
			hint.Text = string.format("Now, with all its boost: %d hp from %d rpm, %d Nm", power / 745.7 + 0.5, at, torque + 0.5)
		end
		hint.Text = note or hint.Text
		for _, each in boxes do
			each.box.Text = Tuning.show(each.row, each.row.read(car))
			each.box.TextColor3 = if Tuning.isChanged(session, each.row) then Gui.YELLOW else Gui.WHITE
		end
		for _, each in presses do
			light(each.button, each.on())
		end
		for _, each in hints do
			each.label.Text = each.text()
		end
	end

	-- A page of buttons. Returns how tall it is, px
	local function buttons(page: Page): number
		local y = 4
		for _, line in page.lines do
			local title = Gui.text(list, 6, y, 350, 15, 13, line.title)
			title.TextXAlignment = Enum.TextXAlignment.Left
			y += 17
			local about = line.hint
			if about then
				local label = Gui.text(list, 6, y, 350, 13, 10, if type(about) == "string" then about else about())
				label.TextXAlignment, label.TextTransparency = Enum.TextXAlignment.Left, 0.35
				if type(about) == "function" then
					table.insert(hints, { label = label, text = about })
				end
				y += 16
			end
			local across = line.across or 4
			local wide = 354 / across
			for i, press in line.buttons do
				local new = button(list, 6 + (i - 1) % across * wide, y + (i - 1) // across * (PRESS_TALL + 4), wide - 4, PRESS_TALL, press.name, 10, function()
					press.run()
					if list.Parent then -- another car, and with it another menu
						refresh()
					end
				end)
				new.TextTruncate = Enum.TextTruncate.AtEnd
				if press.on then
					table.insert(presses, { button = new, on = press.on })
				end
			end
			y += math.ceil(#line.buttons / across) * (PRESS_TALL + 4) + 8
		end
		return y
	end

	local function line(row: Tuning.Row, y: number)
		local name = Gui.text(list, 6, y + 3, 214, 15, 12, row.name)
		local about = Gui.text(list, 6, y + 18, 214, 11, 9, row.hint)
		name.TextXAlignment, about.TextXAlignment, about.TextTransparency = Enum.TextXAlignment.Left, Enum.TextXAlignment.Left, 0.35
		button(list, 224, y + 4, 26, 26, "-", 16, function()
			Tuning.step(session, row, -1)
			refresh()
		end)
		local box = Gui.make("TextBox", list, 253, y + 4, 52, 26, Color3.fromRGB(35, 37, 42))
		box.Font, box.TextSize, box.ClearTextOnFocus = Enum.Font.GothamBold, 12, true
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
		box.FocusLost:Connect(function()
			local typed = Tuning.read(row, box.Text)
			if typed then
				Tuning.set(session, row, typed)
			end
			refresh()
		end)
		button(list, 308, y + 4, 26, 26, "+", 16, function()
			Tuning.step(session, row, 1)
			refresh()
		end)
		local unit = Gui.text(list, 335, y + 4, 32, 26, 9, row.unit)
		unit.TextTransparency = 0.35
		table.insert(boxes, { row = row, box = box })
	end

	-- After another page or another setup
	local function rebuild()
		for _, child in list:GetChildren() do
			child:Destroy()
		end
		boxes, presses, hints = {}, {}, {}
		local pageTall = nil :: number?
		for _, page in DebugMenu.pages do
			if page.name == group then
				pageTall = buttons(page)
			end
		end
		local shown: { Tuning.Row } = {}
		if group == "MAIN" then
			for _, id in Tuning.MAIN do
				for _, row in session.rows do
					if row.id == id then
						table.insert(shown, row)
					end
				end
			end
		else
			for _, row in session.rows do
				if row.group == group then
					table.insert(shown, row)
				end
			end
		end
		for i, row in shown do
			line(row, (i - 1) * ROW)
		end
		list.CanvasSize, list.CanvasPosition = UDim2.fromOffset(0, pageTall or #shown * ROW), Vector2.zero
		for i, each in setups do
			light(each, i == session.index)
		end
		for name, each in tabs do
			light(each, name == group)
		end
		refresh()
	end

	local function closeBar()
		naming, note = false, nil
		delete.Text = "DELETE"
	end

	-- The row of setups on top
	local setupRow = Gui.make("ScrollingFrame", panel, 10, 24, WIDE - 20, 30)
	setupRow.BackgroundTransparency, setupRow.ScrollBarThickness = 1, 3
	setupRow.ScrollingDirection = Enum.ScrollingDirection.X
	local wide = 0
	local function toSetup() -- so that you see the one in use
		setupRow.CanvasPosition = Vector2.new(math.max(0, session.index * wide - (WIDE - 20)), 0)
	end
	local function use(which: number)
		Tuning.use(session, which)
		index = session.index
		closeBar()
		rebuild()
		toSetup()
		announce()
	end
	local function buildSetups()
		for _, each in setups do
			each:Destroy()
		end
		table.clear(setups)
		local all = Tuning.list()
		wide = math.max(SETUP_LEAST + 4, (WIDE - 20) // #all)
		for i, setup in all do
			setups[i] = button(setupRow, (i - 1) * wide, 0, wide - 4, 26, setup.name, 11, function()
				use(i)
			end)
			setups[i].TextTruncate = Enum.TextTruncate.AtEnd
			light(setups[i], i == session.index)
		end
		setupRow.CanvasSize = UDim2.fromOffset(#all * wide, 0)
		toSetup()
	end

	-- ===== THE BUTTONS AROUND IT =====
	Gui.text(panel, 10, 6, WIDE - 20, 14, 11, "DEBUG MENU: click a number to type").TextXAlignment = Enum.TextXAlignment.Left
	local names = table.clone(Tuning.GROUPS)
	for _, page in DebugMenu.pages do
		table.insert(names, page.name)
	end
	for i, name in names do
		local across, down = (i - 1) % TABS, (i - 1) // TABS
		tabs[name] = button(panel, 10 + across * 73, 69 + down * (TAB_TALL + 1), 70, TAB_TALL, name, 10, function()
			group = name
			rebuild()
		end)
	end
	-- The text of COPY SETTINGS, over the list
	local copy = Gui.make("TextBox", panel, 6, LIST_TOP, WIDE - 12, height - LIST_TOP - BOTTOM, DARK)
	copy.MultiLine, copy.ClearTextOnFocus, copy.TextEditable, copy.TextWrapped = true, false, false, true
	copy.TextColor3, copy.Font, copy.TextSize, copy.ZIndex, copy.Visible = Gui.WHITE, Enum.Font.Code, 12, 5, false
	copy.TextXAlignment, copy.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	undo = button(panel, 10, height - 34, 178, 26, "UNDO MY CHANGES", 11, function()
		Tuning.undo(session)
		rebuild()
	end)
	copyButton = button(panel, 196, height - 34, 178, 26, "COPY SETTINGS", 11, function()
		copy.Visible = not copy.Visible
		list.Visible = not copy.Visible
		copyButton.Text = if copy.Visible then "BACK TO THE LIST" else "COPY SETTINGS"
		if copy.Visible then
			copy.Text = Tuning.text(session)
			print(copy.Text)
			copy:CaptureFocus()
			copy.SelectionStart, copy.CursorPosition = 1, #copy.Text + 1
		end
	end)

	-- ===== SAVING A SETUP =====
	saveSetup = button(panel, 10, height - 34, 116, 26, "SAVE SETUP", 10, function()
		naming = true
		nameBox.Text = if session.setup.values then session.setup.name else ""
		refresh()
	end)
	nameBox = Gui.make("TextBox", panel, 10, height - 34, 166, 26, Color3.fromRGB(35, 37, 42))
	nameBox.Font, nameBox.TextSize, nameBox.TextColor3, nameBox.ClearTextOnFocus = Enum.Font.GothamBold, 12, Gui.WHITE, false
	nameBox.PlaceholderText, nameBox.Text, nameBox.ClipsDescendants = "Name of this setup", "", true
	Instance.new("UICorner", nameBox).CornerRadius = UDim.new(0, 5)
	save = button(panel, 0, height - 34, 62, 26, "SAVE", 10, function()
		local saver = DebugMenu.saver
		local name = string.match(string.gsub(nameBox.Text, "%s+", " "), "^ ?(.-) ?$") :: string
		local letters = utf8.len(name) or 0
		note = nil
		if letters < 1 or letters > NAME_MOST then
			note = `The name must have 1 to {NAME_MOST} letters.`
		end
		for _, setup in Setups do
			if string.lower(name) == string.lower(setup.name) then
				note = `"{setup.name}" cannot be changed. Take another name.`
			end
		end
		if saver and not note then
			local at, values = Tuning.find(name), Tuning.values(session)
			asked = { name = name, from = session.setup.name, values = values, before = if at then Tuning.list()[at].values else nil }
			closeBar()
			saver.save(name, table.clone(values))
		end
		refresh()
	end)
	local deletes = 0
	delete = button(panel, 0, height - 34, 62, 26, "DELETE", 10, function()
		deletes += 1
		if delete.Text == "DELETE" then
			delete.Text = "SURE?"
			local this = deletes
			task.delay(SURE, function()
				if this == deletes then
					delete.Text = "DELETE"
				end
			end)
			return
		end
		local saver, name = DebugMenu.saver, session.setup.name
		closeBar()
		if saver then
			if asked and asked.name == name then
				asked = nil
			end
			saver.remove(name)
		end
		refresh()
	end)
	cancel = button(panel, 0, height - 34, 62, 26, "CANCEL", 10, function()
		closeBar()
		refresh()
	end)

	-- The window can change its size, and right after joining it does not have one yet
	local resized = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		height = tall()
		panel.Size = UDim2.fromOffset(WIDE, height)
		list.Size = UDim2.fromOffset(WIDE - 12, height - LIST_TOP - BOTTOM)
		copy.Size = list.Size
		bottom()
	end)
	buildSetups()
	rebuild()
	announce()
	mine.show = function(another)
		buildSetups()
		if another then
			closeBar()
			rebuild()
			announce()
		else -- maybe someone is typing
			bottom()
		end
	end
	DebugMenu.refresh = function()
		if #boxes == 0 then -- not while someone types a number
			refresh()
		else
			bottom()
		end
	end

	local ignoreOpen = Input.on("debug menu", function()
		open = not open
		bottom() -- the game may have found out since then who may save
		screen.Enabled = open
	end)
	local ignoreNext = Input.on("next setup", function()
		use(session.index + 1)
	end)
	return function()
		ignoreOpen()
		ignoreNext()
		gone()
		DebugMenu.refresh = nil
		resized:Disconnect()
		screen:Destroy()
		toast:Destroy()
	end, function()
		Tuning.use(session, session.index)
		rebuild()
	end
end

return DebugMenu
