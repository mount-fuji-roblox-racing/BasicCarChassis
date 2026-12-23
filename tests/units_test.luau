local Units = require("../src/Sim/Units")
local near = require("./fixtures").near

return {
	["studs to metres and back"] = function()
		near(Units.toMetres(2.4), 0.6384, 1e-9)
		near(Units.toStuds(Units.toMetres(7)), 7, 1e-9)
	end,
	["vectors convert too"] = function()
		near(Units.toMetres(Vector3.new(0, 10, 0)).Y, 2.66, 1e-6)
		near(Units.toStuds(Vector3.new(0, 0, 2.66)).Z, 10, 1e-5)
	end,
	["a force gives the same acceleration in both worlds"] = function()
		-- 1260 N on 1260 kg is 1 m/s2, which is 1/0.266 studs/s2 on a 500-unit Roblox body
		near(Units.robloxForce(Vector3.new(1260, 0, 0), 1260, 500).X, 500 / 0.266, 1e-3)
		near(Units.robloxTorque(Vector3.new(0, 1260, 0), 1260, 500).Y, 500 / 0.266 ^ 2, 1e-2)
	end,
}
