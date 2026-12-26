-- WHICH RECORDING OF AN ENGINE PLAYS AT THESE REVS, and how loud. Only sums, no Roblox.
local Blend = {}

-- 0 to 1: number i of the set, at rpm. set: { { rpm = } }, from low to high. wide: how far they mix, a share of the revs, to each side of
-- the middle between two. Together they are always equally loud (sine and cosine).
function Blend.share(set: { any }, i: number, rpm: number, wide: number): number
	local own = 1
	local below, above = set[i - 1], set[i + 1]
	if below then
		own *= math.sin(math.clamp((rpm / math.sqrt(below.rpm * set[i].rpm) - 1) / (2 * wide) + 0.5, 0, 1) * math.pi / 2)
	end
	if above then
		own *= math.cos(math.clamp((rpm / math.sqrt(above.rpm * set[i].rpm) - 1) / (2 * wide) + 0.5, 0, 1) * math.pi / 2)
	end
	return own
end

return Blend
