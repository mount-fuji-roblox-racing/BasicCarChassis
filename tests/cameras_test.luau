-- The cameras on the car: outside the bonnet, before the nose, and inside at the driver's eyes. The shapes were measured from the models.
local fs = require("@lune/fs")
local spots, shapes = require("../src/CameraSpots"), require("./shapes")

return {
	["every car has its places, and a shape to check them against"] = function()
		for _, file in fs.readDir("src/Cars") do
			local id = string.match(file, "^(.*)%.luau$")
			if id and id ~= "Coupe" then
				assert(spots[id] and shapes[id], `{id} was not measured`)
				for _, name in { "Bonnet", "Bumper", "Inside" } do assert(spots[id][name], `{id} {name}`) end
			end
		end
	end,
	["bonnet: above its highest point and before the windscreen, but not floating"] = function()
		for id, car in shapes do
			local at = car.seat + spots[id].Bonnet
			assert(at.Y > car.bonnet + 0.3 and at.Y < car.bonnet + 0.8, `{id}: {at.Y}, the bonnet is {car.bonnet}`)
			assert(at.Z < car.screen - 0.2 and at.Z > car.nose + 3, `{id}: {at.Z}, the windscreen begins at {car.screen}`)
			assert(math.abs(at.X) < 0.02, `{id}: not in the middle, {at.X}`)
		end
	end,
	["bumper: before the nose, over the road"] = function()
		for id, car in shapes do
			local at = car.seat + spots[id].Bumper
			assert(at.Z < car.nose - 0.2 and at.Z > car.nose - 1, `{id}: {at.Z}, the nose is at {car.nose}`)
			assert(at.Y > 1 and at.Y < 2.2 and math.abs(at.X) < 0.02, `{id}: {at}`)
		end
	end,
	["inside: under the roof, over the wheel and behind it, before the backrest"] = function()
		for id, car in shapes do
			local at = car.seat + spots[id].Inside
			assert(at.Y < car.roof - 0.3 and at.Y > car.wheel + 0.3, `{id}: {at.Y}, the roof is {car.roof}, the wheel {car.wheel}`)
			assert(at.Z > car.wheelZ + 1 and at.Z < car.wheelZ + 2, `{id}: {at.Z}, the wheel is at {car.wheelZ}`) -- the backrest is 2.2 behind it
			assert(math.abs(at.X - car.seat.X) < 0.05, `{id}: not in the driver's seat`)
		end
	end,
}
