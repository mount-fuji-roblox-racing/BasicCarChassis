-- Runs every *_test.luau in this folder. From the repo root: lune run tests/run
-- One file only: lune run tests/run geometry
local fs = require("@lune/fs")
local process = require("@lune/process")
local load = require("./load")

local FOLDER = "tests"
local wanted = process.args[1]
local passed, failed = 0, 0

local function report(name: string, ok: boolean, message: any)
	if ok then
		passed += 1
		print(`PASS {name}`)
	else
		failed += 1
		print(`FAIL {name}: {string.sub(tostring(message), 1, 500)}`)
	end
end

local files = fs.readDir(FOLDER)
table.sort(files)
for _, file in files do
	local subject = string.match(file, "^(.*)_test%.luau$")
	if subject and (not wanted or subject == wanted) then
		local ok, tests = pcall(load, `{FOLDER}/{subject}_test`)
		if not ok then
			report(subject, false, tests)
			continue
		end
		local names = {}
		for name in tests do
			table.insert(names, name)
		end
		table.sort(names)
		for _, name in names do
			report(`{subject}: {name}`, pcall(tests[name]))
		end
	end
end

print(`{passed} passed, {failed} failed`)
-- No tests at all is a mistake, not a pass
process.exit(if failed == 0 and passed > 0 then 0 else 1)
