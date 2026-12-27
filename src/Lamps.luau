-- WHAT LIGHTS UP ON A CAR, and in which colour: with the lights on, when braking, and in reverse.
-- The server shows it to everyone; the driver's client shows it at once.
-- Lamps are the parts in Lights.Headlights and Lights.Tail. A SpotLight in one shines when the lamp is lit.
-- At the back the name of a part says when it glows, as on the real car (each car was looked up, 26 December 2026):
-- TailHot: with the lights, and much brighter when braking. TailRun: only with the lights, braking changes nothing.
-- TailBrake: only when braking, like every third brake lamp. TailRev: white, in reverse.
-- TailSoft, TailSoftB: the red lens around a bulb of TailHot, of TailBrake. TailRed: a red lens or reflector that never glows.
-- Any other name: with the lights, brighter when braking.
local Lamps = {}

local FRONT_OFF, FRONT_ON = Color3.fromRGB(190, 195, 200), Color3.fromRGB(255, 250, 235)
local REAR_OFF, REAR_ON, BRAKING = Color3.fromRGB(90, 15, 15), Color3.fromRGB(170, 20, 20), Color3.fromRGB(255, 45, 35)
local SOFT_ON, SOFT_BRAKING = Color3.fromRGB(105, 10, 10), Color3.fromRGB(190, 22, 18)
local REVERSE = Color3.fromRGB(255, 250, 240)

type State = "off" | "on" | "braking" | "reverse"
-- What each kind looks like in each state. Nothing: as when it is off
local KINDS: { [string]: { [State]: Color3 } } = {
	TailHot = { on = REAR_ON, braking = BRAKING },
	TailRun = { on = REAR_ON },
	TailBrake = { braking = BRAKING },
	TailSoft = { on = SOFT_ON, braking = SOFT_BRAKING },
	TailSoftB = { braking = SOFT_BRAKING },
	TailRev = { reverse = REVERSE },
	TailRed = {},
}

-- glow: nothing when it is off
local function dress(part: BasePart, glow: Color3?, off: Color3)
	part.Color = glow or (part:GetAttribute("OffColour") :: Color3?) or off -- what it looks like when it is off, if the car says so
	part.Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
end

-- The colour that a lamp at the back glows in. Nothing: it is dark
function Lamps.rear(name: string, on: boolean, braking: boolean, reversing: boolean): Color3?
	local kind = KINDS[name] or KINDS.TailHot
	return (if braking then kind.braking else nil) or (if on then kind.on else nil) or if reversing then kind.reverse else nil
end

-- Only the back, for a car whose headlights somebody else switches
function Lamps.back(car: any, on: boolean, braking: boolean, reversing: boolean?)
	for _, part in car.Lights.Tail:GetDescendants() do
		if part:IsA("BasePart") then
			dress(part, Lamps.rear(part.Name, on, braking, reversing == true), REAR_OFF)
		elseif part:IsA("SpotLight") then
			part.Enabled = braking
		end
	end
end

function Lamps.show(car: any, on: boolean, braking: boolean, reversing: boolean?)
	car:SetAttribute("Lit", on) -- pop-up headlights go up and down with this: the client's PopUps script
	for _, part in car.Lights.Headlights:GetDescendants() do
		if part:IsA("BasePart") then
			dress(part, if on then FRONT_ON else nil, FRONT_OFF)
		elseif part:IsA("SpotLight") then
			part.Enabled = on
		end
	end
	Lamps.back(car, on, braking, reversing)
end

return Lamps
