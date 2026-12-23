-- EACH CAR'S ENGINE: idle, rev (foot down), release (foot off), and the limiter for the cars whose mod has one.
-- { sound, the revs at which it was recorded, volume }: played faster when the engine turns faster. The limiter is { sound, volume }.
-- The volumes make all cars equally loud, measured (LUFS) at the pitch the game plays them. A new sound needs measuring too. Uploaded to the group that owns the game.
-- Always the exhaust, never the engine bay: in the mods' file names Exh, ExhL and ext are the exhaust; Eng, EngA, EngB, intake and int are not.
-- The revs are measured from the firing pulses where a mod's own number was wrong (EK9, and the idles of RX8, GTR and EXS).
-- The idles of GT86, GR86, FK8 and FD3S are their exhausts with overtones added: the recordings are so deep that a phone or laptop plays nothing.
-- From the Assetto Corsa mods in the owner's MFGHOST folder. The owner says that we have permission to use them (23 Dec 2026).
local cars: { [string]: any } = {
	AE86 = { idle = { 117883675672062, 1550, 0.47 }, rev = { 113727841717462, 6200, 0.56 }, release = { 118676341744987, 6200, 0.5 } },
	EK9 = { idle = { 117681178403564, 1914, 1 }, rev = { 71375154111239, 6660, 1.36 }, release = { 125017491365446, 6640, 0.88 }, limiter = { 73086560524354, 0.69 } },
	FK8 = { idle = { 133039385804121, 1318, 0.88 }, rev = { 113433973475249, 5612, 1.09 }, release = { 75378924046004, 5571, 1.01 }, limiter = { 85424909898208, 1.02 } },
	DE5 = { idle = { 110986879705696, 959, 0.98 }, rev = { 121334143040244, 4356, 0.77 }, release = { 102164397279760, 3808, 0.73 } },
	GT86 = { idle = { 113342325430212, 945, 0.74 }, rev = { 114873598893658, 5156, 1.13 }, release = { 133730792788018, 4671, 0.97 } },
	GR86 = { idle = { 109460610147826, 705, 0.92 }, rev = { 119547132961631, 5000, 1.53 }, release = { 125296594227523, 5030, 1.3 } },
	A90 = { idle = { 118396947203864, 1250, 2.12 }, rev = { 119367198620853, 4000, 1.36 }, release = { 72270346387118, 3550, 1.34 } },
	FD3S = { idle = { 85046001152368, 1020, 0.84 }, rev = { 77794151270233, 4899, 0.68 }, release = { 134806704532620, 5511, 0.87 } },
	RX8 = { idle = { 135151648652384, 1236, 2.77 }, rev = { 129502228610483, 5480, 0.91 }, release = { 85870674754444, 5131, 1.28 } },
	R32 = { idle = { 97953870246203, 942, 4.19 }, rev = { 123862734108967, 5248, 1.44 }, release = { 124503017209032, 5255, 2.15 } },
	VB = { idle = { 109460610147826, 705, 0.92 }, rev = { 134776766834055, 4100, 0.77 }, release = { 125296594227523, 5030, 1.33 } }, -- its own rev. Its mod has no idle or release, so those are the GR86's, also a flat four
	GTR = { idle = { 126054063570258, 1135, 1.12 }, rev = { 71803363143541, 5034, 1.45 }, release = { 113046294034018, 4780, 0.99 } },
	C718 = { idle = { 132384149590956, 1009, 0.86 }, rev = { 137779533431829, 5571, 0.86 }, release = { 94608754296751, 5571, 0.77 }, limiter = { 75087946875756, 1.64 } },
	A4C = { idle = { 79397940356840, 900, 0.38 }, rev = { 105096209615912, 7200, 0.49 }, release = { 70721405246788, 7200, 0.58 }, limiter = { 126494233389613, 1 } },
	EXS = { idle = { 71278221175732, 910, 0.83 }, rev = { 111925344608034, 6000, 1.33 }, release = { 134042686269350, 5000, 1.38 }, limiter = { 98521847994666, 0.84 } },
}
cars.A110 = cars.A4C -- the same recordings in its mod too

return cars
