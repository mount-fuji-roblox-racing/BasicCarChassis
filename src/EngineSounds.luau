-- EACH CAR'S ENGINE: idle, rev (foot down), release (foot off), and the limiter for the cars whose mod has one.
-- { sound, the revs at which it was recorded }: played faster when the engine turns faster. Uploaded to the group that owns the game.
-- From the Assetto Corsa mods in the owner's MFGHOST folder. The owner says that we have permission to use them (23 Dec 2026).
local cars: { [string]: any } = {
	AE86 = { idle = { 117883675672062, 1550 }, rev = { 113727841717462, 6200 }, release = { 118676341744987, 6200 } },
	EK9 = { idle = { 117681178403564, 2500 }, rev = { 71375154111239, 5900 }, release = { 125017491365446, 5900 }, limiter = 73086560524354 },
	FK8 = { idle = { 70462123665355, 1318 }, rev = { 113433973475249, 5612 }, release = { 75378924046004, 5571 }, limiter = 85424909898208 },
	DE5 = { idle = { 110986879705696, 959 }, rev = { 121334143040244, 4356 }, release = { 131675695545734, 4173 } },
	GT86 = { idle = { 100654605766367, 791 }, rev = { 114873598893658, 5156 }, release = { 119436092145811, 5156 } },
	GR86 = { idle = { 93365177602910, 700 }, rev = { 119547132961631, 5000 }, release = { 125296594227523, 5030 } },
	A90 = { idle = { 118396947203864, 1250 }, rev = { 119367198620853, 4000 }, release = { 82050300720878, 3800 } },
	FD3S = { idle = { 92998815073767, 1020 }, rev = { 77794151270233, 4899 }, release = { 84802495007835, 5454 } },
	RX8 = { idle = { 135151648652384, 750 }, rev = { 129502228610483, 5480 }, release = { 85870674754444, 5131 } },
	R32 = { idle = { 82374066232258, 944 }, rev = { 123862734108967, 5248 }, release = { 79852722527274, 5250 } },
	VB = { idle = { 93365177602910, 700 }, rev = { 134776766834055, 4100 }, release = { 125296594227523, 5030 } }, -- its own rev. Its mod has no idle or release, so those are the GR86's, also a flat four
	GTR = { idle = { 126054063570258, 900 }, rev = { 71803363143541, 5034 }, release = { 113046294034018, 4780 } },
	C718 = { idle = { 132384149590956, 1009 }, rev = { 137779533431829, 5571 }, release = { 94608754296751, 5571 }, limiter = 75087946875756 },
	A4C = { idle = { 79397940356840, 900 }, rev = { 105096209615912, 7200 }, release = { 70721405246788, 7200 }, limiter = 126494233389613 },
	EXS = { idle = { 71278221175732, 1025 }, rev = { 111925344608034, 6000 }, release = { 134042686269350, 5000 }, limiter = 98521847994666 },
}
cars.A110 = cars.A4C -- the same recordings in its mod too

return cars
