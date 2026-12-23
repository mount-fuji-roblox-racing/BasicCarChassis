-- Loads a repo file outside Studio, with the few Roblox types that Sim and Tyre may use.
-- Paths run from the repo root, without ".luau". Each file runs once.
-- A test gets this too, as `load`, for files that need a stand-in for Roblox.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local builtin: { [string]: any } = { ["@lune/fs"] = fs, ["@lune/luau"] = luau, ["@lune/roblox"] = roblox }
local loaded: { [string]: any } = {}

-- "tests/../src/Units" -> "src/Units"
local function tidy(path: string): string
	local parts = {}
	for part in string.gmatch(path, "[^/]+") do
		if part == ".." then
			table.remove(parts)
		elseif part ~= "." then
			table.insert(parts, part)
		end
	end
	return table.concat(parts, "/")
end

-- extra: more globals for this file and what it requires, such as a stand-in for `game`. Then nothing is kept: a fresh copy.
-- extra.modules: what require(a ModuleScript) gives, by its name
local load: any
function load(path: string, extra: { [string]: any }?): any
	path = tidy(path)
	local kept = if extra then nil else loaded[path]
	if kept == nil then
		assert(fs.isFile(path .. ".luau"), `{path}.luau is missing`)
		local folder = string.match(path, "^(.*)/") or "."
		local bytecode = luau.compile(fs.readFile(path .. ".luau"), { optimizationLevel = 2, debugLevel = 1 })
		local environment: { [string]: any } = {
			Vector3 = roblox.Vector3,
			CFrame = roblox.CFrame,
			load = load,
			roblox = roblox,
			require = function(relative: any)
				if type(relative) == "string" and string.sub(relative, 1, 1) == "@" then
					return builtin[relative]
				end
				if type(relative) ~= "string" then -- a ModuleScript inside a model
					return (extra :: any).modules[relative.Name]
				end
				return load(folder .. "/" .. relative, extra)
			end,
		}
		for name, value in extra or {} do
			environment[name] = value
		end
		kept = luau.load(bytecode, { debugName = path, codegenEnabled = true, environment = environment })()
		if not extra then
			loaded[path] = kept
		end
	end
	return kept
end

return load
