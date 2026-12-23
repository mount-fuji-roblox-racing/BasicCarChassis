-- EACH CAR'S ENGINE: idle, rev (foot down), release (foot off), and the limiter for the cars whose mod has one.
-- { sound, the revs at which it was recorded, volume }: played faster when the engine turns faster. The limiter is { sound, volume }.
-- The volumes make all cars equally loud, measured (LUFS) at the pitch the game plays them. A new sound needs measuring too. Uploaded to the group that owns the game.
-- From the Assetto Corsa mods in the owner's MFGHOST folder. The owner says that we have permission to use them (23 Dec 2026).
local cars: { [string]: any } = {
	AE86 = { idle = { 117883675672062, 1550, 0.47 }, rev = { 113727841717462, 6200, 0.56 }, release = { 118676341744987, 6200, 0.5 } },
	EK9 = { idle = { 117681178403564, 2500, 1.14 }, rev = { 71375154111239, 5900, 1.32 }, release = { 125017491365446, 5900, 0.86 }, limiter = { 73086560524354, 0.69 } },
	FK8 = { idle = { 70462123665355, 1318, 1.02 }, rev = { 113433973475249, 5612, 1.09 }, release = { 75378924046004, 5571, 1.01 }, limiter = { 85424909898208, 1.02 } },
	DE5 = { idle = { 110986879705696, 959, 0.98 }, rev = { 121334143040244, 4356, 0.77 }, release = { 131675695545734, 4173, 1.06 } },
	GT86 = { idle = { 100654605766367, 791, 0.56 }, rev = { 114873598893658, 5156, 1.13 }, release = { 119436092145811, 5156, 0.83 } },
	GR86 = { idle = { 93365177602910, 700, 1.41 }, rev = { 119547132961631, 5000, 1.53 }, release = { 125296594227523, 5030, 1.3 } },
	A90 = { idle = { 118396947203864, 1250, 2.12 }, rev = { 119367198620853, 4000, 1.36 }, release = { 82050300720878, 3800, 1.12 } },
	FD3S = { idle = { 92998815073767, 1020, 0.75 }, rev = { 77794151270233, 4899, 0.68 }, release = { 84802495007835, 5454, 0.96 } },
	RX8 = { idle = { 135151648652384, 750, 2.51 }, rev = { 129502228610483, 5480, 0.91 }, release = { 85870674754444, 5131, 1.28 } },
	R32 = { idle = { 82374066232258, 944, 2.2 }, rev = { 123862734108967, 5248, 1.44 }, release = { 79852722527274, 5250, 1.25 } },
	VB = { idle = { 93365177602910, 700, 1.41 }, rev = { 134776766834055, 4100, 0.77 }, release = { 125296594227523, 5030, 1.33 } }, -- its own rev. Its mod has no idle or release, so those are the GR86's, also a flat four
	GTR = { idle = { 126054063570258, 900, 1.04 }, rev = { 71803363143541, 5034, 1.45 }, release = { 113046294034018, 4780, 0.99 } },
	C718 = { idle = { 132384149590956, 1009, 0.86 }, rev = { 137779533431829, 5571, 0.86 }, release = { 94608754296751, 5571, 0.77 }, limiter = { 75087946875756, 1.64 } },
	A4C = { idle = { 79397940356840, 900, 0.38 }, rev = { 105096209615912, 7200, 0.49 }, release = { 70721405246788, 7200, 0.58 }, limiter = { 126494233389613, 1 } },
	EXS = { idle = { 71278221175732, 1025, 0.86 }, rev = { 111925344608034, 6000, 1.33 }, release = { 134042686269350, 5000, 1.38 }, limiter = { 98521847994666, 0.84 } },
}
cars.A110 = cars.A4C -- the same recordings in its mod too

return cars
