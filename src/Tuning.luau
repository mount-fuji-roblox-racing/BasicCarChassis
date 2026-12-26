-- EVERY NUMBER THAT YOU CAN CHANGE WHILE DRIVING, and what the debug menu (DebugMenu) calls it.
-- Nothing of Roblox in here. A row reads and writes one number of the running car, in the unit that people use for it.
-- A new number in Cars/Coupe or in a tyre needs a line here: a test fails without it.
local Car = require("./Sim/Car")
local Setups = require("./Setups")

local Tuning = {}

export type Row = {
	id: string, -- where the number is: "front.springRate", "tyre.rear.side"
	group: string,
	name: string,
	hint: string,
	unit: string,
	step: number, -- all of these in the unit shown
	least: number,
	most: number,
	choices: { string }?, -- a word instead of a number: the first is 1
	read: (car: any) -> number,
	write: (car: any, value: number) -> (),
}

Tuning.GROUPS = { "MAIN", "ENGINE", "GEARS", "TYRES", "SPRINGS", "BRAKES", "STEERING", "BODY" }
-- The first page: the ones that change the most
Tuning.MAIN = {
	"power", "aspiration", "boostBar", "grip", "tailGrip", "efficiency", "driftHelp", "steerPressRate", "steerSlip", "front.springRate", "rear.springRate",
	"front.brakeTorque", "rear.brakeTorque", "mass", "lowered",
}
local TYRES: { [string]: any } = {
	TarmacTyre = require("./Tyre/TarmacTyre"),
	GravelTyre = require("./Tyre/GravelTyre"),
	GravelTyreRwd = require("./Tyre/GravelTyreRwd"),
}

local DEG, PERCENT = 180 / math.pi, 100

-- ===== THE CAR'S OWN NUMBERS =====
-- id, group, name, hint, unit, what 1 is in that unit, step, least, most
local SETTINGS: { { any } } = {
	{ "power", "ENGINE", "Power", "of the bare engine. Boost comes on top", "hp", 1 / 745.7, 10, 20, 2000 },
	{ "peakTorque", "ENGINE", "Torque", "bare engine. How hard it pulls out of bends", "Nm", 1, 10, 20, 3000 },
	{ "efficiency", "ENGINE", "All of the engine", "share that reaches the road", "%", PERCENT, 5, 5, 400 },
	{ "redline", "ENGINE", "Redline", "most revs", "rpm", 1, 100, 3000, 15000 },
	{ "idle", "ENGINE", "Idle", "revs when standing still", "rpm", 1, 50, 300, 2500 },
	{ "aspiration", "ENGINE", "Turbo or super", "none, turbo or supercharger", "", { "None", "Turbo", "Super" }, 1, 1, 3 },
	{ "boostBar", "ENGINE", "Boost", "1 bar doubles power and torque", "bar", 1, 0.1, 0, 3 },
	{ "spoolRpm", "ENGINE", "Turbo: full boost from", "higher: a bigger turbo", "rpm", 1, 250, 1000, 12000 },
	{ "lagTime", "ENGINE", "Turbo: lag", "time it takes to spin up", "s", 1, 0.05, 0, 3 },
	{ "antiLag", "ENGINE", "Turbo: anti-lag", "keeps it spinning when you lift off", "%", PERCENT, 10, 0, 100 },
	{ "fullTorqueRpm", "ENGINE", "Full torque from", "higher: you have to rev it", "rpm", 1, 100, 0, 12000 },
	{ "lowRevTorque", "ENGINE", "Torque at low revs", "share, at the lowest revs", "%", PERCENT, 5, 5, 100 },
	{ "engineBraking", "ENGINE", "Engine braking", "more: slows more when you lift off", "Nm", 1, 5, 0, 500 },
	{ "revTime", "ENGINE", "Rev delay", "less: revs follow at once", "s", 1, 0.01, 0, 1 },
	{ "flywheel", "ENGINE", "Flywheel", "more: stronger clutch kick", "kg m2", 1, 0.01, 0.01, 1 },
	{ "clutchBite", "ENGINE", "Clutch bite", "of the torque, in a clutch kick", "x", 1, 0.1, 1, 5 },
	{ "pullAway", "ENGINE", "Start revs", "of the redline, pulling away", "%", PERCENT, 5, 10, 95 },
	{ "front.driveShare", "ENGINE", "Power to the front", "0 rear drive, 50 all four, 100 front drive", "%", PERCENT, 5, 0, 100 },

	{ "finalDrive", "GEARS", "Final drive", "all gears. Higher: quicker, lower top speed", "", 1, 0.1, 0.5, 20 },
	{ "gears.1", "GEARS", "1st gear", "higher: shorter gear, more pull", "", 1, 0.05, 0.2, 20 },
	{ "gears.2", "GEARS", "2nd gear", "", "", 1, 0.05, 0.2, 20 },
	{ "gears.3", "GEARS", "3rd gear", "", "", 1, 0.05, 0.2, 20 },
	{ "gears.4", "GEARS", "4th gear", "", "", 1, 0.05, 0.2, 20 },
	{ "gears.5", "GEARS", "5th gear", "", "", 1, 0.05, 0.2, 20 },
	{ "gears.6", "GEARS", "6th gear", "", "", 1, 0.05, 0.2, 20 },
	{ "shiftTime", "GEARS", "Shift time", "without power", "s", 1, 0.02, 0, 1 },
	{ "shiftUp", "GEARS", "Automatic: up at", "of the redline", "%", PERCENT, 1, 40, 100 },
	{ "shiftDown", "GEARS", "Automatic: down at", "of the redline, in the lower gear", "%", PERCENT, 1, 10, 100 },
	{ "reverseForce", "GEARS", "Reverse", "of the force of 1st gear", "%", PERCENT, 5, 5, 100 },

	{ "grip", "TYRES", "Grip, all tyres", "times what they give", "%", PERCENT, 2, 10, 500 },
	{ "tailGrip", "TYRES", "Tail grip, sideways", "less: tail slides sooner", "%", PERCENT, 2, 20, 300 },

	{ "gutterHold", "TYRES", "Gutter hold", "more: faster in gutters, harder to fall out", "%", PERCENT, 50, 0, 3000 },
	{ "gutterCatch", "TYRES", "Gutter catch", "pulls your wheels in. 0: you do it yourself", "%", PERCENT, 50, 0, 3000 },
	{ "gutterLeave", "TYRES", "Gutter: let go at", "steering away from it. 100: never lets go", "%", PERCENT, 5, 0, 100 },
	{ "gutterFastest", "TYRES", "Gutter: up to", "faster than this it does not hold you", "km/h", 3.6, 5, 0, 400 },
	{ "gutterReach", "TYRES", "Gutter reach", "0: your tyre must touch the gutter", "m", 1, 0.1, 0, 1.9 },
	{ "gutterScrub", "TYRES", "Gutter rub", "speed lost along the gutter's wall", "%", PERCENT, 1, 0, 50 },

	{ "~springRate", "SPRINGS", "Springs", "more: leans and dives less", "N/mm", 0.001, 5, 5, 1000 },
	{ "~bumpDamping", "SPRINGS", "Bump damping", "more: wheel goes up slower", "Ns/m", 1, 200, 0, 40000 },
	{ "~reboundDamping", "SPRINGS", "Rebound damping", "more: wheel comes down slower", "Ns/m", 1, 200, 0, 40000 },
	{ "~antiRollBar", "SPRINGS", "Anti-roll bar", "more: this end lets go sooner", "N/mm", 0.001, 1, 0, 300 },
	{ "~bumpTravel", "SPRINGS", "Travel up", "to the bump stop", "mm", 1000, 5, 5, 400 },
	{ "~droopTravel", "SPRINGS", "Travel down", "until the wheel leaves the road", "mm", 1000, 5, 5, 400 },
	{ "~bumpStop", "SPRINGS", "Bump stop", "times the spring", "x", 1, 1, 0, 60 },
	{ "lowered", "SPRINGS", "Lowered by", "more: car sits lower", "mm", 1000, 5, -150, 120 },

	{ "~brakeTorque", "BRAKES", "Brakes", "too much at the rear: it spins", "Nm", 1, 50, 0, 10000 },
	{ "rear.handbrakeTorque", "BRAKES", "Handbrake", "less: slows the rear, no lock", "Nm", 1, 100, 0, 10000 },
	{ "front.handbrakeTorque", "BRAKES", "Handbrake, front", "normally none", "Nm", 1, 100, 0, 10000 },
	{ "brakeSlip", "BRAKES", "Brake slip", "low: like ABS. 100: wheels lock", "%", PERCENT, 5, 0, 100 },
	{ "~wheelInertia", "BRAKES", "Wheel weight", "more: slower to spin up and to lock", "kg m2", 1, 0.1, 0.2, 10 },

	{ "steerLock", "STEERING", "Most steering", "how far the wheels can turn", "deg", DEG, 1, 5, 70 },
	{ "steerPressRate", "STEERING", "Turn-in speed", "how fast a key turns the wheel", "/s", 1, 0.5, 0.5, 50 },
	{ "steerReleaseRate", "STEERING", "Return speed", "the same when you let go", "/s", 1, 0.5, 0.5, 50 },
	{ "steerSlip", "STEERING", "Steering at speed", "more: sharper, easier to spin. 90: no limit", "deg", DEG, 1, 1, 90 },
	{ "steerBend", "STEERING", "Steering in slow bends", "more: turns tighter when slow", "", 1, 5, 0, 1000 },
	{ "lockLostPerSpeed", "STEERING", "Steering lost at speed", "for each 100 km/h", "%", PERCENT * 100 / 3.6, 2, 0, 200 },
	{ "lockLostMax", "STEERING", "Most steering lost", "never more than this", "%", PERCENT, 5, 0, 95 },
	{ "selfSteer", "STEERING", "Self steer", "wheels follow a slide when you let go", "s", 1, 0.005, 0, 0.3 },
	{ "swingTime", "STEERING", "Self steer delay", "too little: it shakes", "s", 1, 0.01, 0.03, 1 },
	{ "driftHelp", "STEERING", "Drift help", "0: you catch every slide yourself", "%", PERCENT, 10, 0, 100 },
	{ "driftHelpMost", "STEERING", "Drift help, most", "how far it may steer", "deg", DEG, 1, 0, 60 },
	{ "driftHelpFrom", "STEERING", "Drift help from", "smaller slides get none", "deg", DEG, 1, 0, 45 },
	{ "driftHelpSpeed", "STEERING", "Drift help fades below", "", "km/h", 3.6, 2, 1, 100 },
	{ "slideTime", "STEERING", "Drift help delay", "less: catches sooner, robotic", "s", 1, 0.01, 0.01, 1 },

	{ "mass", "BODY", "Weight", "", "kg", 1, 20, 300, 5000 },
	{ "dragArea", "BODY", "Air drag", "more: lower top speed", "m2", 1, 0.05, 0, 5 },
	{ "rollGuard", "BODY", "Roll guard", "keeps it on its wheels in a big slide. 0: it can roll over", "%", PERCENT, 10, 0, 100 },
	{ "gravityShare", "BODY", "Gravity", "of Roblox's. Less: floats, and grips less", "%", PERCENT, 5, 10, 150 },
	{ "wallGrace", "BODY", "Wall: free time", "leaning on a barrier costs nothing so long", "s", 1, 0.1, 0, 5 },
	{ "wallDrag", "BODY", "Wall: slows by", "each second after that", "km/h", 3.6, 5, 0, 300 },
	{ "wallSlowest", "BODY", "Wall: down to", "it takes no more than this", "km/h", 3.6, 5, 0, 200 },
	{ "wallPower", "BODY", "Wall: engine left", "while on it and just after", "%", PERCENT, 10, 0, 100 },
	{ "wallWeakTime", "BODY", "Wall: weak for", "after leaving it", "s", 1, 0.1, 0, 5 },
	{ "wallHit", "BODY", "Wall: hard hits", "speed lost for the speed into it", "x", 1, 0.25, 0, 5 },
	{ "hillGravity", "BODY", "Hill pull", "how hard hills pull. 9.81 is real", "m/s2", 1, 0.5, 0, 30 },
}
-- Not in the menu: inertia follows the weight, frontWeight only counts when the car is made, rear.driveShare is what the front leaves, and the tyre comes with the setup
Tuning.WITHOUT_ROW = { inertia = true, frontWeight = true, tyre = true, tyreNumbers = true, own = true, ["rear.driveShare"] = true }

-- ===== THE TYRES' NUMBERS =====
-- name, hint, step, least, most. `axle`: a front and a rear one. `shared`: all four
local TYRE_WORDS: { [string]: { [string]: { any } } } = {
	axle = {
		grip = { "Grip", "forwards, of the load", 0.02, 0.05, 5 },
		rubber = { "Rubber", "grip of the tyre alone", 0.02, 0.05, 5 },
		parts = { "Rubber share", "against 1 part of road", 0.1, 0.1, 20 },
		side = { "Sideways grip", "of the forward grip, when slow", 0.02, 0.1, 5 },
		sideFast = { "Sideways grip, fast", "the same at speed", 0.02, 0.1, 5 },
		peak = { "Slip for full grip", "deg. Less: reacts sooner", 0.5, 0.5, 45 },
		deep = { "Grip in a big slide", "more: harder to spin", 0.05, 0.1, 5 },
		powerLoss = { "Lost under power", "more: easier power slides", 0.05, 0, 1 },
		brakeLoss = { "Lost under braking", "sideways. More: turns less", 0.05, 0, 1 },
		brakeShare = { "Lost under braking", "sideways. More: turns less", 0.05, 0, 1 },
	},
	shared = {
		road = { "Road grip", "of the road itself", 0.05, 0, 5 },
		locked = { "Grip when locked", "share that is left", 0.05, 0, 1.5 },
		spinning = { "Grip when spinning", "share that is left", 0.05, 0, 1.5 },
		sliding = { "Grip when sliding", "share that is left", 0.05, 0, 1.5 },
		lockedSide = { "Sideways when locked", "less: handbrake swings more", 0.05, 0, 1.5 },
		loadLoss = { "Load loss", "more: weight on a tyre helps less", 0.02, 0, 1 },
		fastFrom = { "Fast grip starts at", "m/s", 1, 0, 100 },
		fastTo = { "Fast grip complete at", "m/s", 1, 0, 100 },
	},
}
local ORDER = { "grip", "rubber", "parts", "side", "sideFast", "peak", "deep", "powerLoss", "brakeLoss", "brakeShare", "road", "locked", "spinning", "sliding", "lockedSide", "loadLoss", "fastFrom", "fastTo" }

-- ===== READING AND WRITING =====
-- What has to follow when a number changes
local FOLLOWS: { [string]: (car: any, before: number) -> () } = {
	mass = function(car, before)
		car.settings.inertia *= car.settings.mass / before
	end,
	lowered = function(car)
		Car.lower(car)
	end,
	["front.driveShare"] = function(car)
		car.settings.rear.driveShare = 1 - car.settings.front.driveShare
	end,
}

-- "front.springRate" -> the table settings.front, and "springRate"
local function find(settings: any, id: string): (any, any)
	local first, second = string.match(id, "^(%w+)%.(%w+)$")
	if first then
		return settings[first], tonumber(second) or second
	end
	return settings, id
end

local function settingRow(id: string, line: { any }, name: string): Row
	local scale, choices = line[6], if type(line[6]) == "table" then line[6] else nil
	return {
		id = id, group = line[2], name = name, hint = line[4], unit = line[5], step = line[7], least = line[8], most = line[9], choices = choices,
		read = function(car)
			local from, key = find(car.settings, id)
			return if choices then table.find(choices, from[key]) else from[key] * scale
		end,
		write = function(car, value)
			local to, key = find(car.settings, id)
			local before = to[key]
			to[key] = if choices then choices[math.round(value)] else value / scale
			if FOLLOWS[id] then
				FOLLOWS[id](car, before)
			end
		end,
	}
end

local function tyreRow(part: string, key: string, first: number, last: number, name: string): Row
	local kind = if part == "shared" then "shared" else "axle"
	local words = TYRE_WORDS[kind][key]
	assert(words, `no words in Tuning for the tyre's {key}`)
	return {
		id = `tyre.{part}.{key}`, group = "TYRES", name = words[1] .. name, hint = words[2], unit = "", step = words[3], least = words[4], most = words[5],
		read = function(car)
			return car.wheels[first].tyre[kind][key]
		end,
		write = function(car, value)
			for i = first, last do -- each wheel has a tyre of its own
				car.wheels[i].tyre[kind][key] = value
			end
		end,
	}
end

-- Every row for the car as it is now. Other tyres have other rows
function Tuning.rows(car: any): { Row }
	local rows: { Row } = {}
	for _, line in SETTINGS do
		local id = line[1]
		if string.sub(id, 1, 1) == "~" then -- one for each end of the car
			for _, axle in { "front", "rear" } do
				table.insert(rows, settingRow(`{axle}.{string.sub(id, 2)}`, line, `{line[3]}, {axle}`))
			end
		elseif not string.find(id, "^gears%.") or car.settings.gears[tonumber(string.sub(id, 7)) :: number] then
			table.insert(rows, settingRow(id, line, line[3]))
		end
	end
	for key in car.wheels[1].tyre.axle do
		assert(table.find(ORDER, key), `{key} is not in ORDER`)
	end
	for key in car.wheels[1].tyre.shared do
		assert(table.find(ORDER, key), `{key} is not in ORDER`)
	end
	for _, key in ORDER do
		if car.wheels[1].tyre.axle[key] then
			table.insert(rows, tyreRow("front", key, 1, 2, ", front"))
			table.insert(rows, tyreRow("rear", key, 3, 4, ", rear"))
		end
	end
	for _, key in ORDER do
		if car.wheels[1].tyre.shared[key] then
			table.insert(rows, tyreRow("shared", key, 1, 4, ""))
		end
	end
	return rows
end

-- ===== SETUPS =====
local function deepCopy(from: any): any
	local new = {}
	for key, value in from do
		new[key] = if type(value) == "table" then deepCopy(value) else value
	end
	return new
end

-- The tables inside stay the same ones: the wheels hold on to them
local function put(into: any, from: any)
	for key, value in from do
		if type(value) == "table" and type(into[key]) == "table" then
			put(into[key], value)
		else
			into[key] = value
		end
	end
end

-- What developers saved in the debug menu. The game fills it, with DebugMenu.setSaved
Tuning.saved = {} :: { Setups.Setup }

-- All setups: the written ones, then the saved ones
function Tuning.list(): { Setups.Setup }
	local all = table.clone(Setups)
	table.move(Tuning.saved, 1, #Tuning.saved, #all + 1, all)
	return all
end

-- Where a setup is in the list
function Tuning.find(name: string): number?
	for i, setup in Tuning.list() do
		if setup.name == name then
			return i
		end
	end
	return nil
end

-- What the driver has changed, for each setup by its name: row id -> value as shown. Kept for the next car
export type Changed = { [string]: { [string]: number } }
export type Session = { car: any, base: any, index: number, setup: Setups.Setup, rows: { Row }, normal: { [string]: number }, changed: Changed, over: ((settings: any) -> ())? }

-- car.settings must be this car's own copy. over: what the game changes on top of every setup, such as upgrades
function Tuning.new(car: any, index: number, changed: Changed, over: ((settings: any) -> ())?): Session
	local session = { car = car, base = deepCopy(car.settings), changed = changed, over = over } :: any
	Tuning.use(session, index)
	return session
end

-- What can be put into this row. nil: nothing. Saved values can be old, and come from outside
local function fitting(row: Row, value: any): number?
	return if type(value) == "number" and value == value then math.clamp(value, row.least, row.most) else nil
end

-- Switch to a setup, with what the driver changed in it. After the last comes the first
function Tuning.use(session: Session, index: number)
	local car = session.car
	local all = Tuning.list()
	session.index = (index - 1) % #all + 1
	session.setup = all[session.index]
	local values = session.setup.values
	put(car.settings, session.base)
	car.settings.tyreNumbers = nil -- of the last setup
	-- Copies, or a car's own numbers would end up in the setup of all cars
	if values then -- a saved one stands on the first
		put(car.settings, deepCopy(Setups[1].changes))
	end
	put(car.settings, deepCopy(session.setup.changes))
	if session.base.own then -- this car's own numbers (Cars/GTR has them)
		put(car.settings, deepCopy(session.base.own))
	end
	if session.over then
		session.over(car.settings)
	end
	Car.lower(car)
	Car.fit(car, assert(TYRES[car.settings.tyre], `no tyre called {car.settings.tyre}`))
	session.rows, session.normal = Tuning.rows(car), {}
	for _, row in session.rows do
		local value = values and fitting(row, values[row.id])
		if value then
			row.write(car, value)
		end
	end
	for _, row in session.rows do
		session.normal[row.id] = row.read(car)
	end
	for _, row in session.rows do
		local value = (session.changed[session.setup.name] or {})[row.id]
		if value then
			row.write(car, value)
		end
	end
end

function Tuning.set(session: Session, row: Row, value: number)
	value = math.clamp(value, row.least, row.most)
	row.write(session.car, value)
	local name = session.setup.name
	session.changed[name] = session.changed[name] or {}
	session.changed[name][row.id] = value
end

-- What to save, to get this car back: the values of its setup, with the driver's changes over them
function Tuning.values(session: Session): { [string]: number }
	local own, mine = session.setup.values or {}, session.changed[session.setup.name] or {}
	local values = {}
	for _, row in session.rows do
		values[row.id] = fitting(row, mine[row.id]) or fitting(row, own[row.id])
	end
	return values
end

-- One press of + or -: to the next whole step. way: 1 or -1
function Tuning.step(session: Session, row: Row, way: number)
	local at = row.read(session.car) / row.step * way
	Tuning.set(session, row, (math.floor(at + 0.001) + 1) * way * row.step)
end

-- Back to how the setup was written or saved
function Tuning.undo(session: Session)
	session.changed[session.setup.name] = nil
	Tuning.use(session, session.index)
end

function Tuning.isChanged(session: Session, row: Row): boolean
	return math.abs(row.read(session.car) - session.normal[row.id]) > row.step / 100
end

-- As many decimals as the step has, and one more for a number in between
function Tuning.show(row: Row, value: number): string
	if row.choices then
		return row.choices[value]
	end
	local decimals = if row.step >= 1 then 0 elseif row.step >= 0.1 then 1 elseif row.step >= 0.01 then 2 else 3
	local rough = string.format(`%.{decimals}f`, value)
	return if math.abs(tonumber(rough) :: number - value) > row.step / 100 then string.format(`%.{decimals + 1}f`, value) else rough
end

-- What someone typed. nil: that is nothing for this row. For a word its first letters are enough
function Tuning.read(row: Row, typed: string): number?
	if not row.choices then
		local value = tonumber(typed)
		return if value == value then value else nil
	end
	for i, choice in row.choices do
		if typed ~= "" and string.sub(string.lower(choice), 1, #typed) == string.lower(typed) then
			return i
		end
	end
	return nil
end

-- What was changed, to send to someone or to write into Setups
function Tuning.text(session: Session): string
	local lines = { `RIJ setup, from "{session.setup.name}":` }
	for _, row in session.rows do
		if Tuning.isChanged(session, row) then
			local unit = if row.unit == "" then "" else ` {row.unit}`
			table.insert(lines, `{row.id} = {Tuning.show(row, row.read(session.car))}{unit} (was {Tuning.show(row, session.normal[row.id])})`)
		end
	end
	if #lines == 1 then
		table.insert(lines, "nothing changed")
	end
	return table.concat(lines, "\n")
end

return Tuning
