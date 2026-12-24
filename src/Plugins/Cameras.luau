-- SWITCHES BETWEEN THE CAMERAS. Change VIEWS to add, remove or reorder them.
-- The driver's cameras. V steps through the views, Z and C (held) or the right stick look around. In Free, drag with the right
-- mouse button, a finger or the right stick to look around, and scroll to zoom. Free is not Roblox's own camera:
-- on a live server that one stayed behind when the car drove off.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Types = require("../Types")
local CameraViews = require("../CameraViews")
local Units = require("../Sim/Units")
local Input = require("../Input")

local VIEWS = { "Chase", "Close", "B cam", "Bonnet", "Bumper", "Inside", "Free" }
local WIDER, FAST = 10, 45 -- deg more when fast, and how fast that is, m/s. FEEL: more is a wilder rush (it was 20 until 24 Dec 2026)
local FOV_TIME = 0.35 -- s to follow
local SHAKE_FROM, SHAKE = 28, 0.035 -- m/s; studs at FAST. FEEL
local STICK_SPEED = 400 -- Free: as if a mouse moved this many px a second
local NAME = "RIJ camera"
local CLOSE = 0.7 -- of the chase camera's distance
local SHOWN = 1.2 -- s that the view's name is on screen

local feel = CameraViews.feel -- what the player set. The view is in there too, and so kept for the next car

-- From inside, the driver's own arms would be in front of the gauges
local function setBodyHidden(hidden: boolean)
	local character = Players.LocalPlayer.Character
	for _, part in if character then character:GetDescendants() else {} do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = if hidden then 1 else 0
		end
	end
end

-- The view's name, shown for a moment after V
local function nameTag(): (Instance, (name: string) -> ())
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn = "RIJ view", false
	local label = Instance.new("TextLabel")
	label.AnchorPoint, label.Position, label.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.16), UDim2.fromOffset(200, 30)
	label.BackgroundTransparency, label.TextStrokeTransparency = 1, 0.5
	label.Font, label.TextSize, label.TextColor3 = Enum.Font.GothamBold, 22, Color3.new(1, 1, 1)
	label.Visible = false
	label.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui, function(name: string)
		label.Text, label.Visible = string.upper(name), true
		task.delay(SHOWN, function()
			label.Visible = label.Visible and label.Text ~= string.upper(name)
		end)
	end
end

local function cameras(root: BasePart)
	local camera = workspace.CurrentCamera
	local chase, free = CameraViews.chase(root), CameraViews.free(root)
	local tag, showName = nameTag()
	local look, wider = 0, 0
	local view = feel.view

	local function use(new: string)
		view, feel.view = new, new
		setBodyHidden(view == "Inside")
		showName(view)
		free = CameraViews.free(root) -- from behind the car again
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
	local ignore = Input.on("camera", function()
		use(VIEWS[(table.find(VIEWS, view) or 0) % #VIEWS + 1])
		if CameraViews.changed then
			CameraViews.changed(view)
		end
	end)
	local changed = UserInputService.InputChanged:Connect(function(input: InputObject, taken: boolean)
		if view ~= "Free" or taken then
			return
		elseif input.UserInputType == Enum.UserInputType.MouseWheel then
			free.zoom(input.Position.Z)
		elseif input.UserInputType == Enum.UserInputType.Touch then
			free.turn(Vector2.new(input.Delta.X, input.Delta.Y))
		end
	end)

	local function place(dt: number): CFrame
		if view == "Free" then
			local dragging = not Input.mouse and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
			UserInputService.MouseBehavior = if dragging then Enum.MouseBehavior.LockCurrentPosition else Enum.MouseBehavior.Default
			if dragging then
				free.turn(UserInputService:GetMouseDelta())
			end
			free.turn(Input.lookStick() * STICK_SPEED * dt)
			return free.place()
		end
		look += (Input.look() - look) * CameraViews.follow(dt, 0.05)
		if view == "Chase" or view == "Close" then
			return chase(dt, if view == "Close" then CLOSE else 1, look)
		elseif view == "B cam" then
			return CameraViews.classic(root, look)
		end
		return CameraViews.mounted(root, view, look)
	end

	setBodyHidden(view == "Inside")
	-- Camera + 2: after the stage's own cameras
	RunService:BindToRenderStep(NAME, Enum.RenderPriority.Camera.Value + 2, function(dt: number)
		local speed = Units.toMetres(root.AssemblyLinearVelocity.Magnitude)
		if view ~= feel.view then -- the game chose another one
			use(feel.view)
		end
		wider += (WIDER * feel.rush * math.min(speed / FAST, 1) ^ 1.5 - wider) * CameraViews.follow(dt, FOV_TIME)
		camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, math.clamp(feel.angle + (if view == "Free" then 0 else wider), 20, 119)
		local now, shake = os.clock() * 14, SHAKE * feel.shake * math.clamp((speed - SHAKE_FROM) / (FAST - SHAKE_FROM), 0, 1)
		camera.CFrame = place(dt) * CFrame.new(math.noise(now, 1) * shake, math.noise(now, 9) * shake, 0)
	end)

	return {
		update = function(_state: Types.State) end,
		stop = function()
			RunService:UnbindFromRenderStep(NAME)
			ignore()
			changed:Disconnect()
			tag:Destroy()
			setBodyHidden(false)
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			camera.CameraType = Enum.CameraType.Custom
			local character = Players.LocalPlayer.Character
			camera.CameraSubject = character and character:FindFirstChildOfClass("Humanoid") :: any
		end,
	}
end

return cameras :: Types.Plugin
