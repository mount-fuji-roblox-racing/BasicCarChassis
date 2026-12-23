-- THE COLOURS OF THE LAMPS: off, on, and braking.
-- How a car's front and rear lamps look. The server shows them to everyone; the driver's client shows them at once.
-- Lamps are the parts in Lights.Headlights and Lights.Tail. A SpotLight in one shines when the lamp is lit.
local Lamps = {}

local FRONT_OFF, FRONT_ON = Color3.fromRGB(190, 195, 200), Color3.fromRGB(255, 250, 235)
local REAR_OFF, REAR_ON, BRAKING = Color3.fromRGB(90, 15, 15), Color3.fromRGB(170, 20, 20), Color3.fromRGB(255, 45, 35)

local function light(group: Instance, lit: boolean, colour: Color3, shines: boolean)
	for _, part in group:GetDescendants() do
		if part:IsA("BasePart") then
			local own = part:GetAttribute("OffColour") :: Color3? -- what it looks like when it is off, if the car says so
			part.Color = if own and not lit then own else colour
			-- Soft: the red floor of a lamp gets brighter, and only the bulbs in it glow
			part.Material = if lit and not part:GetAttribute("Soft") then Enum.Material.Neon else Enum.Material.SmoothPlastic
		elseif part:IsA("SpotLight") then
			part.Enabled = shines
		end
	end
end

function Lamps.show(car: any, on: boolean, braking: boolean)
	car:SetAttribute("Lit", on) -- pop-up headlights go up and down with this: the client's PopUps script
	light(car.Lights.Headlights, on, if on then FRONT_ON else FRONT_OFF, on)
	light(car.Lights.Tail, on or braking, if braking then BRAKING elseif on then REAR_ON else REAR_OFF, braking)
end

return Lamps
