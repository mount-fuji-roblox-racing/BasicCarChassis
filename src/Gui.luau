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
	INK = Color3.fromRGB(11, 13, 17), -- what everything stands on
	FONT = Font.new("rbxasset://fonts/families/TitilliumWeb.json", Enum.FontWeight.Bold), -- all letters
	FAST = Font.new("rbxasset://fonts/families/TitilliumWeb.json", Enum.FontWeight.Bold, Enum.FontStyle.Italic), -- numbers that run
	mph = false, -- show speeds in mph instead of km/h
	-- Where things stand on the screen. gauge: "CENTER" or "CORNER", low. look: "BAR", "DIAL" or "TWO DIALS". size: of the gauge, 1 is usual.
	-- side: the corner of the game's round map, "LEFT" or "RIGHT". The gauge takes the other one. map: its size, 1 is usual. Change it with Gui.lay
	layout = { gauge = "CENTER", look = "TWO DIALS", size = 1, side = "LEFT", map = 1 },
	-- What the car shows. smoke: of the tyres, 1 is usual. marks: the black lines; lasts: s that they stay. sparks: at a barrier
	effects = { smoke = 1, marks = true, lasts = 14, sparks = true },
}

-- A hairline around something. colour, thick: only when it says something
function Gui.edge(on: GuiObject, colour: Color3?, thick: number?): UIStroke
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness, edge.ApplyStrokeMode = colour or Gui.WHITE, thick or 1, Enum.ApplyStrokeMode.Border
	edge.Transparency = if colour then 0 else 0.82
	edge.Parent = on
	return edge
end

-- A soft dark edge around letters that stand on the road without a box
function Gui.outline(on: Instance, thick: number): UIStroke
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness, edge.ApplyStrokeMode = Gui.INK, thick, Enum.ApplyStrokeMode.Contextual
	edge.Transparency = 0.45
	edge.Parent = on
	return edge
end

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

-- Runs now, and each time that things are to stand somewhere else. Returns a function that ends it
local laid: { [() -> ()]: boolean } = {}
function Gui.onLayout(run: () -> ()): () -> ()
	laid[run] = true
	run()
	return function()
		laid[run] = nil
	end
end
function Gui.lay(new: { [string]: any })
	for key, value in new do
		(Gui.layout :: any)[key] = value
	end
	for run in table.clone(laid) do
		run()
	end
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

-- ===== OTHER LANGUAGES. Roblox translates what a label says by itself; label.Text stays English. In English nothing here does anything =====
local SMALLEST = 0.6 -- so small can letters get, of their usual size

-- What really stands there
function Gui.shown(label: any): string
	return label.LocalizedText or label.Text
end

-- How long that is, in English letters: Japanese, Chinese and Korean ones are wider
function Gui.letters(label: any): number
	local shown = Gui.shown(label)
	if shown == label.Text then
		return #shown
	end
	local sum = 0
	for _, code in utf8.codes(shown) do
		sum += if code >= 0x1100 then 1.7 else 1
	end
	return math.ceil(sum)
end

-- Longer words than ours still stay in their box: the letters get smaller
local fitted: { [any]: () -> () } = setmetatable({}, { __mode = "k" }) :: any
local listens = false
local function listen() -- a player can change the language while playing
	listens = true
	Players.LocalPlayer:GetPropertyChangedSignal("LocaleId"):Connect(function()
		task.wait(1) -- the new words have to come first
		for _, again in table.clone(fitted) do
			again()
		end
	end)
end
function Gui.fit(label: any)
	if not listens then
		listen()
	end
	local usual, given = nil :: number?, nil :: number? -- the size it was made with, and the one it got here
	local function again()
		if label.TextSize ~= given then
			usual = label.TextSize
		end
		local size = usual :: number
		if Gui.shown(label) ~= label.Text and label.AutomaticSize == Enum.AutomaticSize.None and label.AbsoluteSize.X > 0 then
			local cut = label.TextTruncate
			label.TextTruncate, label.TextSize = Enum.TextTruncate.None, size
			if label.TextWrapped then
				while not label.TextFits and size > (usual :: number) * SMALLEST do
					size -= 1
					label.TextSize = size
				end
			else
				local over = label.TextBounds.X / label.AbsoluteSize.X
				size = if over > 1 then math.max(math.floor(size / over), math.ceil(size * SMALLEST)) else size
			end
			label.TextTruncate = cut
		end
		if label.TextSize ~= size then
			label.TextSize = size
		end
		given = size
	end
	fitted[label] = again
	label.Destroying:Once(function()
		fitted[label] = nil -- its value holds on to it: a weak key alone never lets go
	end)
	label:GetPropertyChangedSignal("Text"):Connect(again)
	task.defer(again)
end
function Gui.text(parent: Instance, x: number, y: number, width: number, height: number, size: number, words: string?): TextLabel
	local label = Gui.make("TextLabel", parent, x, y, width, height)
	label.BackgroundTransparency = 1
	label.FontFace = Gui.FONT
	label.TextSize, label.TextColor3, label.Text = size, Gui.WHITE, words or ""
	Gui.fit(label)
	return label
end

-- A bar to fill: set its Size. From the left, or from the bottom if upwards
function Gui.bar(parent: Instance, x: number, y: number, width: number, height: number, colour: Color3, upwards: boolean?): Frame
	local back = Gui.make("Frame", parent, x, y, width, height, Gui.GREY)
	local fill = Gui.make("Frame", back, 0, 0, 0, 0, colour)
	Instance.new("UICorner", back).CornerRadius = UDim.new(0.5, 0)
	Instance.new("UICorner", fill).CornerRadius = UDim.new(0.5, 0)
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
	local panel = Gui.make("Frame", screen, 0, 0, width, height, Gui.INK)
	panel.AnchorPoint, panel.Position = corner, UDim2.new(corner.X, margin.X, corner.Y, margin.Y)
	panel.BackgroundTransparency = 0.22
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 4)
	Gui.edge(panel)
	return screen, panel
end

return Gui
