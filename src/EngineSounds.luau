-- EACH CAR'S ENGINE: idle, rev (foot down), release (foot off), and the limiter for the cars whose mod has one.
-- { sound, the revs at which it was recorded, volume }: played faster when the engine turns faster. The limiter is { sound, volume }.
-- The volumes make all cars equally loud, measured (LUFS) at the pitch the game plays them. A new sound needs measuring too. Uploaded to the group that owns the game.
-- Always the exhaust, never the engine bay: in the mods' file names Exh, ExhL and ext are the exhaust; Eng, EngA, EngB, intake and int are not.
-- The revs are measured from the firing pulses where a mod's own number was wrong (EK9, DE5, GT86, FD3S, RX8, and the idles of GTR and EXS).
-- The idles of GT86, GR86, FK8, FD3S, FC3S and AE86T are their exhausts with overtones added: the recordings are so deep that a phone or laptop plays nothing.
-- From the Assetto Corsa mods in the owner's MFGHOST folder. The owner says that we have permission to use them (23 Dec 2026).
-- blend: several recordings of one car, from low to high revs; Plugins/Sounds goes from one to the next. Who plays only one (replays, the
-- crew's film) gets the one in the middle. Each is as loud as the others at its own revs. Dull ones have more treble than the mod's file.
local function blend(all: { any }): any
	local middle = all[(#all + 2) // 2]
	return { middle[1], middle[2], middle[3], all = all }
end

local cars: { [string]: any } = {
	EK9 = { idle = { 117681178403564, 1914, 1 }, rev = { 71375154111239, 6660, 1.36 }, release = { 125017491365446, 6640, 0.88 }, limiter = { 73086560524354, 0.69 } },
	FK8 = { idle = { 133039385804121, 1318, 0.88 }, rev = blend({ { 90619854064948, 3098, 1.2 }, { 92778051009068, 4381, 1.3 }, { 113433973475249, 5612, 1.09 }, { 129728825780399, 6655, 1.26 } }), release = blend({ { 71482281269697, 3920, 1.23 }, { 75378924046004, 5571, 1.01 } }), limiter = { 85424909898208, 1.02 } },
	DE5 = { idle = { 110986879705696, 882, 0.98 }, rev = blend({ { 104792495865166, 1974, 1.14 }, { 89233084671102, 2998, 1 }, { 81756406630507, 4005, 0.78 }, { 83361739852535, 6255, 0.92 } }) },
	GT86 = { idle = { 113342325430212, 870, 0.74 }, rev = blend({ { 91370614277345, 1991, 1.22 }, { 95220331896769, 2824, 1.32 }, { 134550592408294, 3814, 1.19 }, { 114873598893658, 4740, 1.13 }, { 79671476407587, 6710, 1.07 } }) },
	GR86 = { idle = { 109460610147826, 705, 0.92 }, rev = blend({ { 116873069940872, 3042, 1.17 }, { 135505959615122, 4034, 1.2 }, { 119547132961631, 5000, 1.53 }, { 75069500817473, 6531, 1.41 } }), release = blend({ { 116682470649730, 2857, 1.02 }, { 123903983544509, 3745, 1.14 }, { 125296594227523, 5030, 1.3 } }) },
	A90 = { idle = { 118396947203864, 1250, 2.12 }, rev = blend({ { 89472048540972, 2246, 1.16 }, { 122533768149398, 3010, 1.61 }, { 119367198620853, 3790, 1.36 }, { 95370310030803, 4917, 0.94 }, { 119674522728581, 6185, 0.95 } }) },
	FD3S = { idle = { 85046001152368, 940, 0.84 }, rev = blend({ { 114335559276055, 2051, 1.19 }, { 78290878082973, 3098, 1.05 }, { 77794151270233, 4502, 0.68 }, { 123839812719109, 6866, 0.96 } }) },
	RX8 = { idle = { 135151648652384, 1236, 2.77 }, rev = blend({ { 117261697144398, 3275, 0.71 }, { 122973729987297, 4745, 0.64 }, { 129502228610483, 5765, 0.91 }, { 107531737680871, 7721, 0.68 } }), release = blend({ { 125994480223654, 3741, 1.23 }, { 132931299459228, 5524, 0.86 }, { 76136949349906, 8833, 0.67 } }) },
	R32 = { idle = { 97953870246203, 942, 4.19 }, rev = blend({ { 73304019126944, 2246, 0.79 }, { 110696623409703, 3010, 0.98 }, { 140221112820198, 3998, 1.02 }, { 109153233911034, 6000, 1.17 } }), release = blend({ { 113667562799235, 2501, 0.83 }, { 91086635696950, 3502, 1.17 }, { 94022749468328, 5502, 0.99 } }) },
	GTR = { idle = { 126054063570258, 1135, 1.12 }, rev = blend({ { 71645393292817, 2003, 1 }, { 120719602580872, 3003, 1.78 }, { 120960813238043, 4000, 1.35 }, { 135015236349971, 6443, 1.47 } }), release = blend({ { 115979263649570, 3189, 1.05 }, { 74514771957342, 5389, 0.79 } }) },
	C718 = { idle = { 132384149590956, 1009, 0.86 }, rev = blend({ { 131816661513265, 2243, 1.27 }, { 88134744536791, 2639, 1.16 }, { 82271545500381, 3384, 1.07 }, { 128117073429232, 4096, 1.17 }, { 99701709586108, 5342, 0.93 }, { 87706435615606, 6063, 1 }, { 129292855728401, 7188, 1.16 } }), release = blend({ { 72523324643764, 2864, 1.44 }, { 120811242649684, 4163, 1.44 }, { 82170728781204, 5586, 1.15 } }), limiter = { 75087946875756, 1.64 } }, -- all its own (31 Dec 2026, the owner listened and chose it; before, the GC8 below 4,600 rpm). Below 5,300 rpm its mod only has recordings made near the engine: brought to the sound of its exhaust by us. The one at 4,096 is from inside the car
	A4C = { idle = { 79397940356840, 900, 0.38 }, rev = { 105096209615912, 7200, 0.49 }, release = { 70721405246788, 7200, 0.58 }, limiter = { 126494233389613, 1 } },
	EXS = { idle = { 71278221175732, 910, 0.83 }, rev = { 111925344608034, 6000, 1.33 }, release = { 134042686269350, 5000, 1.38 }, limiter = { 98521847994666, 0.84 } },
	EVO3 = { idle = { 97412048122317, 907, 0.49 }, rev = blend({ { 115894658263528, 2018, 1.22 }, { 99017304242911, 3018, 1.15 }, { 98842572500366, 4033, 1.06 }, { 78070875240094, 6553, 1.1 } }) }, -- the Evolution IV's exhaust, other recordings: this car's own mod has another car's engine. Both have the 4G63
	EVO4 = { idle = { 131060731252428, 907, 0.4 }, rev = blend({ { 120744069577057, 2217, 0.71 }, { 98357482257840, 3152, 0.57 }, { 131265528656159, 3984, 0.56 }, { 131360465992517, 5095, 0.84 }, { 106858025261118, 5981, 0.54 } }) },
	GC8 = { idle = { 127429082601383, 724, 0.42 }, rev = blend({ { 107594252948803, 2019, 1 }, { 102683610465408, 2779, 1.1 }, { 74013197190300, 3744, 0.78 }, { 131160601126853, 5336, 0.81 }, { 119987442135373, 6739, 0.49 } }) },
	R35 = { idle = { 127166371077448, 1040, 0.77 }, rev = blend({ { 76033060277324, 5139, 1.11 }, { 138887523813318, 7214, 1.14 } }), release = { 98595433809298, 4963, 1.04 }, limiter = { 97284483044626, 0.56 } },
	S2K = { idle = { 139345600429124, 1005, 1.04 }, rev = blend({ { 131247644669389, 2044, 1.42 }, { 88959557385393, 3144, 1.34 }, { 72550478750520, 3993, 1.22 }, { 85795257621435, 4834, 1.16 }, { 82340364480744, 5781, 1.1 }, { 109527038770705, 6997, 1.22 }, { 74537274726724, 8185, 1.18 } }) },
	R34C = { idle = { 122640499926609, 962, 0.52 }, rev = blend({ { 129374836635020, 1997, 1.27 }, { 137513636270255, 3000, 1.67 }, { 131045244150735, 4002, 1.58 }, { 113723278190162, 5004, 1.27 }, { 125091926154062, 6011, 1.31 }, { 114047215473371, 6519, 1.28 } }) },
	FC3S = { idle = { 140545411251453, 888, 0.76 }, rev = blend({ { 92756896863283, 2169, 1.67 }, { 104669845076227, 2816, 1.17 }, { 96413544336831, 3700, 1.27 }, { 101147738620744, 4705, 1.27 }, { 100101407793721, 5708, 1.05 }, { 109365122973639, 6664, 1.09 } }) },
	MRS = { idle = { 86032561611303, 819, 0.75 }, rev = blend({ { 85677564977374, 2197, 1.6 }, { 130681030579591, 3043, 1.44 }, { 111579852431849, 4091, 1.32 }, { 128996182965607, 5064, 0.98 }, { 103332255137809, 6013, 0.75 }, { 131292893788901, 6970, 0.67 }, { 79822184049551, 7842, 0.71 } }) }, -- its own exhaust, from its mod; none with the foot off
	A80 = { idle = { 133232597697163, 1072, 0.74 }, rev = blend({ { 110159068610639, 1766, 0.95 }, { 108643457546550, 3262, 0.89 }, { 112255644747755, 4374, 0.79 }, { 91435712433505, 5631, 0.71 }, { 138159595495400, 6560, 0.68 } }), release = { 93248058009806, 4800, 0.85 } }, -- its own exhaust, a 2JZ
	EVO6 = { idle = { 124043066161152, 841, 0.64 }, rev = blend({ { 81082369784451, 2038, 1.21 }, { 77514517947607, 3070, 1.13 }, { 131594924926413, 3903, 0.96 }, { 137860853790122, 4803, 1.32 }, { 98648952508446, 6219, 1.1 } }) }, -- its own exhaust
	NSXR = { idle = { 85177465553995, 856, 0.59 }, rev = blend({ { 126217857345577, 2485, 1.2 }, { 71920965390572, 3015, 1.36 }, { 131039560804727, 4403, 1.43 }, { 85276946450632, 5879, 1.36 }, { 88583557679044, 7234, 1.1 } }) }, -- its own exhaust
	S14R = { idle = { 127493187321413, 996, 0.5 }, rev = blend({ { 78143672374095, 1878, 0.76 }, { 102207505776443, 3030, 0.72 }, { 83953264797283, 3911, 0.78 }, { 76218719517039, 4913, 0.76 }, { 118723715248087, 6072, 0.64 } }) }, -- its own exhaust, an SR20
	ST185 = { idle = { 124043066161152, 841, 0.64 }, rev = blend({ { 82818407310713, 2214, 0.71 }, { 107865722044901, 3151, 0.57 }, { 80609837896447, 3984, 0.56 }, { 73559381797923, 5094, 0.61 }, { 105201971638028, 5980, 0.54 } }) }, -- its own exhaust; the idle is the EVO6's (the other sound file in its mod has the EVO6's recordings)
}
-- These have the same recordings for foot down and foot off, as in their mods. Plugins/Sounds makes them duller with the foot off
for _, id in { "DE5", "GT86", "FD3S", "EVO4", "EVO3", "GC8", "A90", "S2K", "R34C", "FC3S", "MRS", "EVO6", "NSXR", "S14R", "ST185" } do
	cars[id].release = cars[id].rev
end
cars.VB = cars.GC8 -- also a Subaru flat four with a turbo. The WRX's own mod has only a recording from inside
-- All three AE86s have the exhaust from the mod of Takumi's AE86. The first one's own mod has the sounds of an Alfa Romeo GTA.
local LOW = { { 122715676951083, 2627, 1.72 }, { 133357560872277, 3636, 1.75 }, { 76753306389705, 4528, 1.36 }, { 105114604176921, 5571, 0.89 }, { 110791240499083, 6560, 0.89 }, { 86962476805485, 7648, 0.82 } }
local OFF = { { 130014810297985, 2682, 1.32 }, { 119760173476980, 3981, 1.07 }, { 110246322452215, 5265, 1.25 }, { 107823594601271, 6309, 1.16 }, { 93277312344376, 7374, 0.86 } }
cars.AE86 = { idle = { 124824098861401, 940, 1.26 }, rev = blend(LOW), release = blend(OFF) }
local high = table.clone(LOW)
table.insert(high, { 115456661534696, 8408, 0.89 })
cars.AE86T = { idle = cars.AE86.idle, rev = blend(high), release = cars.AE86.release } -- it revs to 11,000
cars.A110 = cars.A4C -- the same recordings in its mod too
cars.AE86K = cars.AE86 -- boss 1
cars.FD3SK = cars.FD3S -- the same rotary engine
cars.FD3SR = cars.FD3S -- the late FD3S: the same recordings in its mod too
cars.GC8B, cars.FD3SB = cars.GC8, cars.FD3S -- kept for bosses
-- Cars whose own mod has the sounds of another car, from a maker who did not allow it: they borrow from the closest engine we have
cars.R34Z = cars.R34C -- the same straight six
cars.S15 = cars.EVO3 -- also two litres, four cylinders and a turbo
-- NSX: the exhaust of the racing version, from a sound mod by DJDialga1 that does not say where the recordings are from (the owner decided, 29 Dec 2026). Idle and limiter are the R35's, also a V6 with two turbos
cars.NSX = {
	idle = cars.R35.idle,
	rev = blend({ { 79205968023511, 4246, 1.16 }, { 119398039609965, 5004, 0.92 }, { 121156278076911, 5706, 1.01 }, { 105549197074172, 7540, 1.04 } }),
	release = { 91549423158793, 4434, 1.28 },
	limiter = cars.R35.limiter,
}
cars.AMV = cars.GTR -- really the same V8, AMG builds it for Aston Martin
cars.M4 = cars.A90 -- also a BMW straight six with a turbo. This one revs to 7,600: the top recording plays 1.23 times as fast there
cars.LC5 = cars.GTR -- also a V8. The real one has no turbos, the GTR has two: the closest we have
cars.RZ34 = cars.R35 -- also a V6 with two turbos
cars.Z33 = cars.R35 -- also a Nissan V6, but the real one has no turbos
cars.S15S = cars.S15 -- the same car, and the same file in its mod too: a KTM's sounds
cars.EVOX = cars.EVO3 -- also two litres, four cylinders and a turbo. Its mod is "Decrypted" and says "Sound Mod By: ???": nobody knows whose they are. It revs to 7,600: the top recording plays 1.16 times as fast there
cars.GT86S = cars.GT86 -- the same flat four: by their revs, the same recordings in its mod too
cars.SHIO = cars.GT86 -- our own two on the GT86 (31 Dec 2026): the same flat four. both have a turbo: there is no recording of one yet
cars.ARASHI = cars.GT86
cars.NA8 = cars.AE86 -- also a small twin cam with four cylinders in a row and no turbo, up to 7,600. Its own mod has a motorcycle's engine
-- Also a V8 with two turbos. This one revs higher and fires evenly: the same recordings, played 18 % faster
local function faster(sound: any, times: number): any
	return { sound[1], math.round(sound[2] / times), sound[3] }
end
local function allFaster(from: any, times: number): any
	local all = {}
	for i, sound in from.all do
		all[i] = faster(sound, times)
	end
	return blend(all)
end
cars.F488 = { idle = faster(cars.GTR.idle, 1.18), rev = allFaster(cars.GTR.rev, 1.18), release = allFaster(cars.GTR.release, 1.18) }
-- R8 and Huracan: their real V10, the same engine in both. Below 4,000 rpm, at idle and with the foot off they share recordings; above it each has its own exhaust.
-- From the mod of the R8 GT, which is "Decrypted" and does not say whose recordings they are. The owner decided to use them (29 Dec 2026)
local V10_LOW = { { 126037162131705, 2248, 0.71 }, { 82286299877793, 2932, 0.85 }, { 86450380629172, 3937, 1.01 } }
local function v10(high: { any }): any
	local all = table.clone(V10_LOW)
	table.move(high, 1, #high, #all + 1, all)
	return {
		idle = { 93596066220438, 803, 0.65 },
		rev = blend(all),
		release = blend({ { 81981031529114, 4078, 1.21 }, { 109577293626188, 6060, 0.81 } }),
		limiter = { 101592914792724, 1.81 },
	}
end
cars.R8 = v10({ { 137128588881911, 5252, 0.82 }, { 104739046294955, 6610, 0.96 }, { 93631015393029, 8007, 1.04 } })
cars.HURA = v10({ { 117262977848650, 4694, 1.07 }, { 121776482134150, 6677, 1.4 }, { 94485110616427, 7518, 1.11 } })

-- THE CARS OF THE LAND WAR (31 Dec 2026). A80, EVO6, NSXR, S14R and ST185 have their own, above
cars.SW20 = cars.ST185 -- the same engine, Toyota's 3S-GTE. Its own mod has names in the style of Kunos
-- FN2: the S2K's recordings, made sharper by us (more treble, more overtones). Also a Honda with four cylinders, high revs and no turbo. Its own mod has a full set, but the maker wrote into the file names that nobody should take them
cars.FN2 = { idle = cars.S2K.idle, rev = blend({ { 122591505896259, 2044, 1.73 }, { 126945041042952, 3144, 1.23 }, { 103703612246762, 3993, 1.13 }, { 124958066309549, 4834, 1.1 }, { 124782426218694, 5781, 1.08 }, { 88275993622431, 6997, 1.06 }, { 73701754216556, 8185, 1.07 } }) }
cars.FN2.release = cars.FN2.rev
cars.R34S = cars.R34C -- the same straight six
-- C992: its own exhaust, a flat six. Its mod is "Decrypted" and does not say whose recordings they are. The owner listened and decided to use them (31 Dec 2026)
cars.C992 = { idle = { 93193710071636, 1107, 0.46 }, rev = blend({ { 122811992199923, 2535, 0.9 }, { 79954118505890, 3517, 0.89 }, { 114333758669210, 4555, 1.37 }, { 97727921263073, 5509, 1.16 }, { 123288830429115, 7014, 1.06 }, { 107003084254900, 8505, 0.91 } }), release = blend({ { 88887000611649, 4369, 0.91 }, { 120900502699634, 5173, 0.75 }, { 81341311612499, 6035, 0.88 }, { 83412437312967, 7091, 0.93 }, { 119564281890603, 8524, 0.88 } }) }
-- A V12 fires 1.2 times as often as a V10: the R8's recordings, played as much faster. Its own mod only has a V8 heard from inside
cars.DBS = { idle = faster(cars.R8.idle, 1.05), rev = allFaster(cars.R8.rev, 1.2), release = allFaster(cars.R8.release, 1.2), limiter = cars.R8.limiter }

return cars
