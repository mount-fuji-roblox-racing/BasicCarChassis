-- COLOURS AND BUILDING BLOCKS FOR THE SCREEN.
-- Small helpers for what is on screen: the dash, the debug panel and the phone's buttons.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Gui = {
	WHITE = Color3.fromRGB(240, 240, 240),
	GREY = Color3.fromRGB(70, 72, 78),
	RED = Color3.fromRGB(235, 60, 50),
	GREEN = Color3.fromRGB(90, 200, 110),
	YELLOW = Color3.fromRGB(240, 200, 70),
	BLUE = Color3.fromRGB(90, 170, 255),
}

-- Where screens go
function Gui.home(): Instance
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- Tells what the player holds: now, and each time they switch between keyboard, controller and touch
function Gui.onDevice(run: (device: Enum.PreferredInput) -> ()): RBXScriptConnection
	task.spawn(run, UserInputService.PreferredInput)
	return UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		run(UserInputService.PreferredInput)
	end)
end

function Gui.make(class: string, parent: Instance, x: number, y: number, width: number, height: number, colour: Color3?): any
	local new = Instance.new(class) :: any
	new.Position, new.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(width, height)
	new.BorderSizePixel = 0
	if colour then
		new.BackgroundColor3 = colour
	end
	new.Parent = parent
	return new
end

function Gui.text(parent: Instance, x: number, y: number, width: number, height: number, size: number, words: string?): TextLabel
	local label = Gui.make("TextLabel", parent, x, y, width, height)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize, label.TextColor3, label.Text = size, Gui.WHITE, words or ""
	return label
end

-- A bar to fill: set its Size. From the left, or from the bottom if upwards
function Gui.bar(parent: Instance, x: number, y: number, width: number, height: number, colour: Color3, upwards: boolean?): Frame
	local back = Gui.make("Frame", parent, x, y, width, height, Gui.GREY)
	local fill = Gui.make("Frame", back, 0, 0, 0, 0, colour)
	if upwards then
		fill.AnchorPoint, fill.Position = Vector2.new(0, 1), UDim2.fromScale(0, 1)
	end
	return fill
end

-- A dark panel of its own. corner: 0 to 1, where on the screen, and which of its corners is there
function Gui.panel(name: string, corner: Vector2, margin: Vector2, width: number, height: number): (ScreenGui, Frame)
	local screen = Instance.new("ScreenGui")
	screen.Name, screen.ResetOnSpawn = name, false
	screen.Parent = Gui.home()
	local panel = Gui.make("Frame", screen, 0, 0, width, height, Color3.fromRGB(18, 19, 22))
	panel.AnchorPoint, panel.Position = corner, UDim2.new(corner.X, margin.X, corner.Y, margin.Y)
	panel.BackgroundTransparency = 0.3
	Instance.new("UICorner", panel)
	return screen, panel
end

return Gui
