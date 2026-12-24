-- WHERE EACH CAMERA STANDS. Change this to move a camera.
-- Where each camera is: every function gives the camera's place for this frame. Plugins/Cameras picks which one to show.
-- Placed from the size of the car's box, so any car gets them all with nothing to set up. The ones on the car itself: CameraSpots.
local Players = game:GetService("Players")
local CameraSpots = require("./CameraSpots")

-- The chase camera. Level, backs away with speed, comes in on the brakes
-- High enough to see the road in front of the car: what is painted there has to be read (it was 0.46 and -7 until 23 Dec 2026)
local AWAY, ABOVE, TILT = 1.5, 0.85, math.rad(-10) -- car widths behind the tail and above the middle; rad
local SPEED_PULL, FAST = 0.27, 146 -- share further away at this speed, studs/s (140 km/h)
local BRAKE_PULL, G = 0.05, 36.9 -- share per g; studs/s2 in one g
local MOST_PULL = 0.42
local TURN_TIME, PITCH_TIME, PULL_TIME = 0.12, 0.3, 0.3 -- s to follow
local INTO_SLIDE = 0.5 -- FEEL: how much it looks where the car GOES instead of where it points. In a slide you see the side of the car
local MOST_SLIDE, SLIDE_SPEED = math.rad(50), 25 -- rad; studs/s below which it only follows the nose

local DRAG, NEAR, FAR = 0.005, 8, 60 -- Free: rad a pixel; studs

local CameraViews = {}

-- WHAT THE PLAYER SET. 1: as it is made. A game changes it at any time; the camera follows at once
CameraViews.feel = {
	view = "Chase", -- one of VIEWS in Plugins/Cameras, also when the driver presses V
	angle = 68, -- deg of view, standing still
	rush = 1, -- how much wider it gets with speed
	away = 1, above = 1, -- distance and height of the cameras behind the car
	slide = 1, -- how much it looks where the car goes
	swing = 1, -- how slowly it turns with the car
	pull = 1, -- how much it backs away with speed
	shake = 1,
}
CameraViews.changed = nil :: ((view: string) -> ())? -- hears that the driver took another view
local feel = CameraViews.feel

-- Share of the gap to close this frame, the same at any frame rate
function CameraViews.follow(dt: number, time: number): number
	return 1 - math.exp(-dt / time)
end

local follow = CameraViews.follow

-- ===== CHASE: follows behind the car, smoothly =====
function CameraViews.chase(root: BasePart): (dt: number, scale: number, look: number) -> CFrame
	local width, tail = root.Size.X, root.Size.Z / 2
	local yaw, pitch, pull, lastSpeed = nil :: number?, 0, 1, 0
	local rays = RaycastParams.new()
	rays.FilterDescendantsInstances = { root.Parent :: Instance, Players.LocalPlayer.Character :: Instance }
	return function(dt: number, scale: number, look: number): CFrame
		local forwards = root.CFrame.LookVector
		local heading, slope = yaw or 0, 0
		if not yaw or (root.CFrame.UpVector.Y > 0.2 and math.abs(forwards.Y) < 0.95) then -- rolling over: hold still
			heading, slope = math.atan2(-forwards.X, -forwards.Z), math.clamp(math.asin(forwards.Y), -0.5, 0.5)
		end
		local going = root.CFrame:VectorToObjectSpace(root.AssemblyLinearVelocity)
		if going.Z < 0 then -- not in reverse
			local sliding = math.clamp(math.atan2(going.X, -going.Z), -MOST_SLIDE, MOST_SLIDE)
			heading -= sliding * INTO_SLIDE * feel.slide * math.min(root.AssemblyLinearVelocity.Magnitude / SLIDE_SPEED, 1)
		end
		local from = yaw or heading
		local now = from + ((heading - from + math.pi) % (2 * math.pi) - math.pi) * follow(dt, math.max(TURN_TIME * feel.swing, 0.001))
		yaw = now
		pitch += (slope - pitch) * follow(dt, PITCH_TIME)

		local speed = root.AssemblyLinearVelocity.Magnitude
		local g = math.clamp((speed - lastSpeed) / math.max(dt, 0.001) / G, -1.5, 1)
		lastSpeed = speed
		local wanted = math.clamp(1 + SPEED_PULL * speed / FAST + BRAKE_PULL * g, 1, 1 + MOST_PULL)
		pull += (1 + (wanted - 1) * feel.pull - pull) * follow(dt, PULL_TIME)

		local direction = CFrame.Angles(0, now + look, 0) * CFrame.Angles(pitch, 0, 0)
		local offset = Vector3.new(0, width * ABOVE * feel.above * (0.5 + 0.5 * scale), tail + width * AWAY * feel.away * scale * pull)
		local position = root.Position + direction * offset
		-- Not under the ground behind a crest. Walls and trees do not count, or it would jump in and out
		local above = root.Position + Vector3.new(0, 4, 0)
		local ground = workspace:Raycast(above, position - above - Vector3.new(0, 1, 0), rays)
		if ground and ground.Normal.Y > 0.6 then
			position += Vector3.new(0, math.max(0, ground.Position.Y + 1.5 - position.Y), 0)
		end
		return CFrame.new(position) * direction * CFrame.Angles(TILT, 0, 0)
	end
end

-- ===== B CAM =====
-- The classic locked camera: looks at the car from 17 studs back and 8 up
function CameraViews.classic(root: BasePart, look: number): CFrame
	local back = (root.CFrame * CFrame.Angles(0, look, 0)).LookVector * -17 * feel.away
	return CFrame.lookAt(root.Position + back + Vector3.new(0, 8 * feel.above, 0), root.Position)
end

-- ===== BONNET, BUMPER, INSIDE =====
-- Fixed to the car. Each car has its own places (CameraSpots): a fixed one was under the bonnet of most of them
function CameraViews.mounted(root: BasePart, name: string, look: number): CFrame
	local car = root.Parent
	local spots = CameraSpots[(car and car:GetAttribute("CarId") :: any) or ""]
	local seat = car and car:FindFirstChild("DriveSeat") :: BasePart?
	local at
	if spots and seat then
		at = root.CFrame:PointToObjectSpace(seat.Position) + spots[name]
	else -- a car that was not measured: from the size of its box, rather too high than under the bonnet
		local size = root.Size
		at = Vector3.new(0, 1.2, -size.Z * 0.2)
		if name == "Bumper" then
			at = Vector3.new(0, -size.Y * 0.25, -size.Z / 2 - 1)
		elseif name == "Inside" then
			local head = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("Head") :: BasePart?
			at = (if head then root.CFrame:PointToObjectSpace(head.Position) else Vector3.zero) + Vector3.new(0, 0.15, -0.9)
		end
	end
	return root.CFrame * CFrame.new(at) * CFrame.Angles(0, look, 0)
end

-- ===== FREE =====
-- Free: stays by the car, and the mouse turns it. Starts behind the car
function CameraViews.free(root: BasePart): { turn: (dragged: Vector2) -> (), zoom: (notches: number) -> (), place: () -> CFrame }
	local forwards = root.CFrame.LookVector
	local yaw, pitch, away = math.atan2(-forwards.X, -forwards.Z), -0.3, 22
	return {
		turn = function(dragged: Vector2)
			yaw -= dragged.X * DRAG
			pitch = math.clamp(pitch - dragged.Y * DRAG, -1.4, 0.3)
		end,
		zoom = function(notches: number)
			away = math.clamp(away * 0.85 ^ notches, NEAR, FAR)
		end,
		place = function(): CFrame
			return CFrame.new(root.Position + Vector3.new(0, 2, 0)) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0) * CFrame.new(0, 0, away)
		end,
	}
end

return CameraViews
