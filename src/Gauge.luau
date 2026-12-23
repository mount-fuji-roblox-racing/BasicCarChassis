-- A ROUND GAUGE: ticks, numbers, a red part and a short needle, so that the middle is free for words. Drawn from plain shapes, nothing to load.
-- 0 is at the lower left, the most at the lower right.
local Gui = require("./Gui")

local Gauge = {}

local SWEEP = 125 -- deg, to each side of straight up
local TICK, SMALL, NEEDLE = Color3.fromRGB(232, 235, 240), Color3.fromRGB(128, 136, 150), Color3.fromRGB(232, 66, 52)

-- One bar from the middle outwards. from, to: share of the radius. turn: deg, clockwise from up
local function spoke(on: Instance, size: number, turn: number, from: number, to: number, thick: number, colour: Color3): Frame
	local holder = Gui.make("Frame", on, 0, 0, size, size)
	holder.BackgroundTransparency, holder.Rotation = 1, turn
	local bar = Gui.make("Frame", holder, 0, 0, thick, size / 2 * (to - from), colour)
	bar.AnchorPoint, bar.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, size / 2 * (1 - to))
	return holder
end

-- most: at the end of the scale. step: between two numbers. small: ticks from one number to the next.
-- red: where the red part starts, or nil. show: what a number says
function Gauge.new(parent: Instance, x: number, y: number, size: number, most: number, step: number, small: number, red: number?, show: (at: number) -> string)
	local face = Gui.make("Frame", parent, x, y, size, size, Gui.INK)
	face.BackgroundTransparency = 0.35
	Instance.new("UICorner", face).CornerRadius = UDim.new(0.5, 0)
	local line = Gui.edge(face, SMALL, 1.5)

	for i = 0, math.round(most / step) * small do
		local at = i * step / small
		if at > most + 0.001 then
			break
		end
		local turn = (at / most * 2 - 1) * SWEEP
		local hot = red ~= nil and at >= red - 0.001
		local big = i % small == 0
		spoke(face, size, turn, if big then 0.84 else 0.89, 0.95, if big then 2 else 1, if hot then NEEDLE elseif big then TICK else SMALL)
		if big then
			local a = math.rad(turn)
			local label = Gui.text(face, 0, 0, 30, 16, size * 0.115, show(at))
			label.AnchorPoint = Vector2.new(0.5, 0.5)
			label.Position = UDim2.fromScale(0.5 + math.sin(a) * 0.335, 0.5 - math.cos(a) * 0.335)
			label.TextColor3 = if hot then NEEDLE else Gui.WHITE
		end
	end
	local needle = spoke(face, size, -SWEEP, 0.54, 0.97, 3, NEEDLE)

	local gauge = { face = face }
	function gauge.set(value: number)
		needle.Rotation = (math.clamp(value / most, 0, 1.02) * 2 - 1) * SWEEP
	end
	-- The rim lights up: shift now
	function gauge.alarm(on: boolean)
		line.Color, line.Thickness = if on then NEEDLE else SMALL, if on then 3 else 1.5
	end
	return gauge
end

return Gauge
