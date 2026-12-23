-- GETS A STUCK CAR BACK UP.
-- Puts a stuck car back on its wheels: lying on its side or roof, or hanging with its wheels in the air.
-- First it turns over where it is. If it is soon stuck again, it goes back to where it last stood on four wheels.
local Recover = {}

local WAIT = 1.5 -- s it must be stuck
local SLOW = 1.5 -- m/s
local LEANING = 0.5 -- car's up . world's up: 60 deg over
local AGAIN = 5 -- s after a flip in which being stuck means that the flip did not help
local TURNING = 0.6 -- s that the move takes

-- ===== WHAT IT REMEMBERS =====
export type Recover = {
	stuck: number, -- s so far
	flipped: number, -- s since the last flip
	last: CFrame?, -- where it was a frame ago. wheelsDown is that old too
	good: CFrame?, -- where it last stood on four wheels
	from: CFrame?, -- while it is being moved
	to: CFrame,
	moved: number, -- s
}

function Recover.new(): Recover
	return { stuck = 0, flipped = math.huge, last = nil, good = nil, from = nil, to = CFrame.new(), moved = 0 }
end

-- ===== IS IT STUCK, AND WHAT THEN? =====
-- What to do now: "flip", "back" or nothing. upright: car's up . world's up. speed: m/s
function Recover.decide(self: Recover, upright: number, wheelsDown: number, speed: number, place: CFrame, dt: number): string?
	self.flipped += dt
	if wheelsDown == 4 and upright > 0.9 then
		self.good = self.last
	end
	self.last = place
	if speed > SLOW or (upright > LEANING and wheelsDown > 1) then
		self.stuck = 0
		return nil
	end
	self.stuck += dt
	if self.stuck < WAIT then
		return nil
	end
	self.stuck = 0
	if self.good and self.flipped < AGAIN then
		return "back"
	end
	self.flipped = 0
	return "flip"
end

-- ===== MOVING IT =====
-- The same car at `position`, standing on a road that faces `up`, still pointing the way it was
function Recover.upright(cframe: CFrame, position: Vector3, up: Vector3): CFrame
	local forwards = cframe.LookVector
	if math.abs(forwards:Dot(up)) > 0.9 then -- on its nose or tail, the roof tells
		forwards = cframe.UpVector * -math.sign(forwards:Dot(up))
	end
	return CFrame.fromMatrix(position, forwards:Cross(up).Unit, up)
end

-- Every frame, before the forces. ride: studs from the road to the middle of the car. True while it moves the car itself
function Recover.step(self: Recover, root: BasePart, wheelsDown: number, speed: number, ride: number, rays: RaycastParams, dt: number): boolean
	if not self.from then
		local what = Recover.decide(self, root.CFrame.UpVector.Y, wheelsDown, speed, root.CFrame, dt)
		if not what then
			return false
		end
		self.from, self.moved, self.to = root.CFrame, 0, self.good or root.CFrame
		if what == "flip" then
			local road = workspace:Raycast(root.Position + Vector3.new(0, 1, 0), Vector3.new(0, -20, 0), rays)
			local up = if road and road.Normal.Y > 0.8 then road.Normal else Vector3.yAxis
			self.to = Recover.upright(root.CFrame, (if road then road.Position else root.Position) + up * (ride + 0.5), up)
		end
	end
	self.moved = math.min(self.moved + dt, TURNING)
	root.CFrame = (self.from :: CFrame):Lerp(self.to, self.moved / TURNING)
	root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
	if self.moved == TURNING then
		self.from = nil
	end
	return true
end

return Recover
