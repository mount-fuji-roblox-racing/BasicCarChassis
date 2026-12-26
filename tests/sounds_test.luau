-- The engine sounds: every car has them, and the page SOUNDS plays each one alone.
local EngineSounds = require("../src/EngineSounds")
local Blend = require("../src/Blend")
local SoundTest = require("../src/SoundTest")

return {
	["every car has idle, rev and release, at believable revs and volumes"] = function()
		local count = 0
		for car, set in EngineSounds do
			count += 1
			for _, kind in { "idle", "rev", "release" } do
				local each = set[kind]
				assert(each and #each == 3 and each[1] > 1e9, `{car} {kind}`)
				assert(each[3] > 0.2 and each[3] < 5, `{car} {kind}: volume {each[3]}`)
			end
			assert(set.idle[2] >= 700 and set.idle[2] < 2000, `{car}: idle at {set.idle[2]} rpm`)
			for _, kind in { "rev", "release" } do
				local before = 0
				for _, each in set[kind].all or {} do
					assert(#each == 3 and each[1] > 1e9 and each[2] > before * 1.08, `{car} {kind}: not from low to high, or too close at {each[2]}`)
					assert(before == 0 or each[2] / before < 1.9, `{car} {kind}: a hole below {each[2]}`)
					assert(each[3] > 0.2 and each[3] < 5, `{car} {kind}: volume {each[3]}`)
					before = each[2]
				end
			end
			assert(set.rev[2] >= 3000 and set.release[2] >= 3000, `{car}: rev {set.rev[2]}, release {set.release[2]}`)
		end
		assert(count == 23, `{count} cars`)
	end,
	["several recordings: always equally loud together, never more than two at once, and near its own revs only that one"] = function()
		local set = { { rpm = 2600 }, { rpm = 3600 }, { rpm = 5000 } }
		for rpm = 600, 9000, 7 do
			local power, heard = 0, 0
			for i in set do
				local share = Blend.share(set, i, rpm, 0.06)
				power += share * share
				heard += if share > 1e-6 then 1 else 0
			end
			assert(math.abs(power - 1) < 1e-6 and heard <= 2, `{power} from {heard} at {rpm}`)
		end
		assert(Blend.share(set, 2, 3600, 0.06) == 1 and Blend.share({ { rpm = 5000 } }, 1, 900, 0.06) == 1)
	end,
	["listening: only the idle at idle, no idle in rev and release, and the limiter at the redline"] = function()
		for time = 0, 20, 0.1 do
			local idle = SoundTest.at("idle", time, 750, 7400)
			assert(idle.rpm == 750 and not idle.limiting)
			for id, throttle in { rev = 1, release = 0 } do
				local heard = SoundTest.at(id, time, 750, 7400)
				assert(heard.throttle == throttle and heard.rpm >= 750 * 2.6 and heard.rpm <= 7400, `{id} {heard.rpm}`)
			end
			local limiter = SoundTest.at("limiter", time, 750, 7400)
			assert(limiter.limiting and limiter.rpm == 7400)
		end
	end,
	["all in turn goes through everything without a jump in the revs"] = function()
		local before, seen, limited, off = SoundTest.at("whole", 0, 900, 8000).rpm, 0, false, false
		for time = 0, 30, 1 / 60 do
			local heard = SoundTest.at("whole", time, 900, 8000)
			assert(math.abs(heard.rpm - before) < 60, `a jump at {time} s`)
			before, seen, limited = heard.rpm, math.max(seen, heard.rpm), limited or heard.limiting
			off = off or (heard.throttle == 0 and heard.rpm > 4000)
		end
		assert(seen > 7900 and limited and off)
	end,
	["pressing the same one again goes back to the real engine"] = function()
		SoundTest.pick("rev")
		assert(SoundTest.now == "rev" and SoundTest.heard(750, 7400))
		SoundTest.pick("rev")
		assert(SoundTest.now == nil and SoundTest.heard(750, 7400) == nil)
	end,
}
