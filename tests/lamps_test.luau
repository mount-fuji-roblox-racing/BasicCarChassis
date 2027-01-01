-- What glows at the back of a car, and when
local roblox = require("@lune/roblox")
local Lamps = load("src/Lamps", { Enum = roblox.Enum, Color3 = roblox.Color3 })

local function glows(name: string): string
	local on, braking, dark, reversing = Lamps.rear(name, true, false, false), Lamps.rear(name, true, true, false), Lamps.rear(name, false, true, false), Lamps.rear(name, false, false, true)
	assert(Lamps.rear(name, false, false, false) == nil, `{name} glows on a parked car`)
	return `{if on then "lights " else ""}{if dark then "brake " else ""}{if braking and on and braking ~= on then "brighter " else ""}{if reversing then "reverse" else ""}`
end

return {
	["each kind of lamp glows when it should, and at no other time"] = function()
		for name, when in {
			TailHot = "lights brake brighter ", TailRun = "lights ", TailBrake = "brake ", TailRev = "reverse",
			TailSoft = "lights brake brighter ", TailSoftB = "brake ", TailRed = "", Anything = "lights brake brighter ",
		} do
			assert(glows(name) == when, `{name}: {glows(name)}`)
		end
	end,
	["braking in reverse with the lights on: white and bright red together"] = function()
		assert(Lamps.rear("TailRev", true, true, true) and Lamps.rear("TailBrake", true, true, true) and Lamps.rear("TailRun", true, true, true))
	end,
	["the light behind the lamps: dim with the lights on, brighter when braking, and the third one only then"] = function()
		assert(Lamps.shine("Tail", false, false) == 0 and Lamps.shine("Tail", true, false) > 0)
		assert(Lamps.shine("Tail", true, true) > 2 * Lamps.shine("Tail", true, false) and Lamps.shine("Tail", false, true) == Lamps.shine("Tail", true, true))
		for _, name in { "Third", "ThirdInside" } do
			assert(Lamps.shine(name, true, false) == 0 and Lamps.shine(name, true, true) > 0, name)
		end
		assert(Lamps.shine("ThirdInside", true, true) < Lamps.shine("Third", true, true), "behind the window it is dimmer")
	end,
}
