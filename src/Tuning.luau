-- THE TUNING PANEL (G). Change how the car drives while you drive it: one thing at a time, then feel the difference.
-- It lasts until you leave. Found something good? COPY prints the numbers to the Output window, to write into Cars/Coupe and
-- Tyre/TarmacTyre.
local Gui = require("./Gui")
local Input = require("./Input")

local Tuning = {}

type Row = { name: string, hint: string, step: number, least: number, most: number, unit: string, read: (car: any) -> number, write: (car: any, value: number) -> () }

local function rear(car: any): any
	return car.wheels[3].tyre.axle
end
-- Left and right have a tyre each
local function each(car: any, from: number, change: (axle: any) -> ())
	for i = from, 4 do
		change(car.wheels[i].tyre.axle)
	end
end

Tuning.ROWS = {
	{ name = "Grip", hint = "all four tyres", step = 0.03, least = 0.5, most = 1.4, unit = "",
		read = function(car) return rear(car).grip end,
		write = function(car, value) each(car, 1, function(axle) axle.grip = value end) end },
	{ name = "Tail grip", hint = "less: tail slides sooner", step = 0.03, least = 0.7, most = 1.3, unit = "",
		read = function(car) return rear(car).side end,
		write = function(car, value) each(car, 3, function(axle) axle.sideFast += value - axle.side; axle.side = value end) end },
	{ name = "Power slides", hint = "more: throttle kicks the tail out", step = 0.05, least = 0, most = 1, unit = "",
		read = function(car) return rear(car).powerLoss end,
		write = function(car, value) each(car, 3, function(axle) axle.powerLoss = value end) end },
	{ name = "Drift help", hint = "0: you catch every slide yourself", step = 0.1, least = 0, most = 1, unit = "",
		read = function(car) return car.settings.driftHelp end,
		write = function(car, value) car.settings.driftHelp = value end },
	{ name = "Power", hint = "share that reaches the road", step = 0.05, least = 0.4, most = 1.6, unit = "",
		read = function(car) return car.settings.efficiency end,
		write = function(car, value) car.settings.efficiency = value end },
	{ name = "Steering at speed", hint = "more: sharper, easier to spin", step = 1, least = 4, most = 20, unit = " deg",
		read = function(car) return math.deg(car.settings.steerSlip) end,
		write = function(car, value) car.settings.steerSlip = math.rad(value) end },
	{ name = "Steering quickness", hint = "how fast a key turns the wheel", step = 0.5, least = 2, most = 12, unit = "",
		read = function(car) return car.settings.steerPressRate end,
		write = function(car, value) car.settings.steerPressRate = value end },
	{ name = "Brakes", hint = "front, Nm. The rear follows", step = 100, least = 600, most = 3000, unit = "",
		read = function(car) return car.settings.front.brakeTorque end,
		write = function(car, value)
			car.settings.rear.brakeTorque *= value / car.settings.front.brakeTorque
			car.settings.front.brakeTorque = value
		end },
} :: { Row }

function Tuning.change(row: Row, car: any, steps: number)
	row.write(car, math.clamp(math.round((row.read(car) + steps * row.step) / row.step * 100) / 100 * row.step, row.least, row.most))
end

local changed: { [string]: number } = {} -- kept for the next car
local open = false

local function show(value: number, row: Row): string
	return (if row.step >= 1 then string.format("%.0f", value) else string.format("%.2f", value)) .. row.unit
end

-- When someone gets in. Returns how to stop
function Tuning.start(car: any): () -> ()
	local normal: { [string]: number } = {}
	for _, row in Tuning.ROWS do
		normal[row.name] = row.read(car)
	end
	-- The settings are shared with the last car this player had, the tyres are new: put both where the panel says
	for _, row in Tuning.ROWS do
		if changed[row.name] then
			row.write(car, changed[row.name])
		end
	end

	local TALL = 27
	local screen, panel = Gui.panel("RIJ tuning", Vector2.new(1, 0), Vector2.new(-150, 10), 268, 34 + #Tuning.ROWS * TALL + 34)
	panel.BackgroundTransparency = 0.15
	screen.Enabled = open
	Gui.text(panel, 10, 8, 248, 18, 12, "TUNE: one thing at a time")
	local function button(x: number, y: number, width: number, words: string, run: () -> ())
		local new = Gui.make("TextButton", panel, x, y, width, 22, Gui.GREY)
		new.Text, new.TextColor3, new.Font, new.TextSize = words, Gui.WHITE, Enum.Font.GothamBold, 13
		Instance.new("UICorner", new)
		new.Activated:Connect(run)
	end
	local values = {}
	local function refresh()
		for _, row in Tuning.ROWS do
			local value = row.read(car)
			values[row.name].Text = show(value, row)
			values[row.name].TextColor3 = if math.abs(value - normal[row.name]) > row.step / 10 then Gui.YELLOW else Gui.WHITE
		end
	end
	for i, row in Tuning.ROWS do
		local y = 32 + (i - 1) * TALL
		local name = Gui.text(panel, 10, y, 140, 12, 11, row.name)
		local hint = Gui.text(panel, 10, y + 11, 160, 10, 8, row.hint)
		name.TextXAlignment, hint.TextXAlignment, hint.TextTransparency = Enum.TextXAlignment.Left, Enum.TextXAlignment.Left, 0.4
		values[row.name] = Gui.text(panel, 182, y, 46, 22, 12)
		local function step(way: number): () -> ()
			return function()
				Tuning.change(row, car, way)
				changed[row.name] = row.read(car)
				refresh()
			end
		end
		button(156, y, 26, "-", step(-1))
		button(230, y, 26, "+", step(1))
	end
	local bottom = 36 + #Tuning.ROWS * TALL
	button(10, bottom, 120, "BACK TO NORMAL", function()
		for _, row in Tuning.ROWS do
			row.write(car, normal[row.name])
		end
		table.clear(changed)
		refresh()
	end)
	button(138, bottom, 118, "COPY", function()
		local lines = { "RIJ tuning:" }
		for _, row in Tuning.ROWS do
			table.insert(lines, `  {row.name}: {show(row.read(car), row)} (was {show(normal[row.name], row)})`)
		end
		print(table.concat(lines, "\n"))
	end)
	refresh()

	local ignore = Input.on("tuning", function()
		open = not open
		screen.Enabled = open
	end)
	return function()
		ignore()
		screen:Destroy()
		-- The next car measures "normal" again, so leave the shared settings as they were
		for _, row in Tuning.ROWS do
			row.write(car, normal[row.name])
		end
	end
end

return Tuning
