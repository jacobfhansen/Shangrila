class_name AubermontData
extends RefCounted
## Who is about in Aubermont's river gate district (AubermontStreets), what they say, Corvin's
## shop and the Lamplighter inn. The first pieces of who the sect is: a crest on the Founders'
## statue whose name was chiselled off, a runaway servant, grey cloaks, and Founders' Night.
## Quest values: aub_crest ("seen" / "read"), aub_nan ("told"), aub_feast ("heard"),
## aub_edrin ("met"), aub_wick ("paid"). The old town: aub_house ("known": House Morvane named, by
## "token", "aldric" or "stacks"), aub_token (a reader's token bought), aub_aldric ("joined" /
## "refused"; aub_aldric_told: he knows what the party is after), aub_temple ("told"), aub_singers
## (the temple's singers go up for the feast), aub_odo, aub_hesk ("told"), aub_vault ("heard": the
## iron door in the Morvane cellars), aub_grey ("seen"). The docks: aub_crates ("heard": the black
## ship's crates go up the hill), aub_porters ("signed": porters for that night), aub_ship ("seen":
## the crates hold shrine stones), aub_thing ("taken" / "trail" / "cleared" / "done": Grell's warehouse,
## see DrainsQuest), aub_end ("fight" / "seal" / "rest": how it ended), aub_henne
## ("told": the Tidefolk, and Sasska under the wharves). See "The story onward" in IDEAS.md.
##
## Doubt (see "Doubt in Aubermont" in IDEAS.md): four houses look guilty of something, and the
## Morvanes look least of all. The Calders smuggle (aub_shiphouse "met" / "smuggles"), the Ferrants are
## nearly ruined (aub_wheel "met" / "ruined"), the Aldanes mean to break the Morvanes on Founders'
## Night (aub_lions "plot"), the Hollins mourn the old king in grey (aub_sheaf "met" / "mourners").
## Heat (aub_heat, raised on day aub_heat_day, cooling a point a day): how much the city has noticed
## the party; Watched shuts the hill gate, Wanted brings the watch (a night in the cells;
## aub_stopped: the day it last did). The countdown: Founders' Night on day aub_founders, and the
## city moves as it nears (Hesk gone, the Aldanes armed, the Hollins' gate shut, no more porters).

const PEOPLE := {
	"1": {"key": "nan", "name": "Nan Grebe", "race": "Human", "height": 1.6,
		"look": {"skin": "#d8b090", "hair": "#7a6a5a", "cloth": "#3a3a44", "legs": "#2a2a30", "apron": true}},
	"2": {"key": "hillguard", "name": "Sergeant Voss", "race": "Human", "height": 1.85,
		"look": {"skin": "#c8a080", "hair": "#2a2420", "cloth": "#4a5464", "legs": "#2a2e36", "beard": true}},
	"3": {"key": "crier", "name": "The Crier", "race": "Human", "height": 1.7,
		"look": {"skin": "#e0b898", "hair": "#4a3020", "cloth": "#5a2a26", "legs": "#2a2020", "hat": true}},
	"4": {"key": "edrin", "name": "Edrin Calloway", "race": "Human", "height": 1.78,
		"look": {"skin": "#e8c8a8", "hair": "#b8803a", "cloth": "#3a4a6a", "legs": "#2a2a3a"}},
	"5": {"key": "wick", "name": "Wick", "race": "Human", "height": 1.25,
		"look": {"skin": "#d8a878", "hair": "#3a2a1a", "cloth": "#4a4036", "legs": "#2a2620", "hood": true}},
	# The old town.
	"6": {"key": "hesk", "name": "Mother Hesk", "race": "Human", "height": 1.5,
		"look": {"skin": "#d0a888", "hair": "#c8c4bc", "cloth": "#3e3a3a", "legs": "#2a2626", "hood": true}},
	"8": {"key": "odo", "name": "Odo Brakk", "race": "Human", "height": 1.9,
		"look": {"skin": "#c89a74", "hair": "#9a9890", "cloth": "#4a4440", "legs": "#3a3430", "beard": true}},
	"9": {"key": "grey", "name": "A man in grey", "race": "Human", "height": 1.8,
		"look": {"skin": "#d8c0a8", "hair": "#2a2a2a", "cloth": "#5a5c60", "legs": "#3a3c40", "hood": true}},
	# The hill.
	"7": {"key": "watchman", "name": "A hill watchman", "race": "Human", "height": 1.85,
		"look": {"skin": "#d8b494", "hair": "#4a3a2a", "cloth": "#3a4458", "legs": "#22262e"}},
	"n": {"key": "joiner", "name": "Master Tobbs", "race": "Human", "height": 1.7,
		"look": {"skin": "#d8a880", "hair": "#a89a88", "cloth": "#6a5a3a", "legs": "#3a3022", "apron": true, "beard": true}},
	"r": {"key": "fennick", "name": "Master Fennick", "race": "Human", "height": 1.72,
		"look": {"skin": "#e8c0a0", "hair": "#a03a2a", "cloth": "#7a2a4a", "legs": "#3a1a2a", "hat": true}},
	# The docks.
	"d": {"key": "wat", "name": "Wat Finney", "race": "Human", "height": 1.85,
		"look": {"skin": "#d8a880", "hair": "#6a4a2a", "cloth": "#4a4a3a", "legs": "#2e2c26"}},
	"f": {"key": "grell", "name": "Grell Hobbe", "race": "Human", "height": 1.8,
		"look": {"skin": "#e0b494", "hair": "#e0b494", "cloth": "#5a4632", "legs": "#2e2620", "apron": true, "beard": true}},
	"k": {"key": "henne", "name": "Old Henne", "race": "Human", "height": 1.5,
		"look": {"skin": "#c89a7a", "hair": "#d0ccc4", "cloth": "#3a4048", "legs": "#2a2c30", "hood": true}},
}
const STEWARD := {"name": "Steward Hallam", "race": "Human",
	"look": {"skin": "#d8c4b0", "hair": "#8a8a8a", "cloth": "#141418", "legs": "#0e0e10"}}
const GATEKEEPER := {"name": "The Morvane gatekeeper", "race": "Human",
	"look": {"skin": "#c8a888", "hair": "#2a2420", "cloth": "#2a2a30", "legs": "#1a1a1e", "beard": true}}
const GARDENER := {"name": "A gardener", "race": "Human",
	"look": {"skin": "#c89a74", "hair": "#6a5a4a", "cloth": "#4a5a3a", "legs": "#3a3022", "hat": true}}
const BETT := {"name": "Bett", "race": "Human",
	"look": {"skin": "#e8c0a0", "hair": "#a0602a", "cloth": "#5a4a3a", "legs": "#3a3028", "apron": true}}
const YSOLDE := {"name": "Ysolde Marrin", "race": "Human",
	"look": {"skin": "#d0a080", "hair": "#c8c0b0", "cloth": "#5a3a2a", "legs": "#3a2a20"}}
const ALDRIC := {"name": "Aldric Thorne", "race": "Human",
	"look": {"skin": "#e0c4a8", "hair": "#3a3434", "cloth": "#1e1e24", "legs": "#16161a", "beard": true}}
const AMSEL := {"name": "Sister Amsel", "race": "Human",
	"look": {"skin": "#e8c8b0", "hair": "#2a2020", "cloth": "#5a4a2a", "legs": "#3a3020", "hood": true}}
const ARCHIVIST := {"name": "The Archivist", "race": "Human",
	"look": {"skin": "#e0c8b0", "hair": "#e0e0e0", "cloth": "#2a2a30", "legs": "#1a1a20", "beard": true}}
const TOKEN := 5   # silver for a reader's token at the library
const CORVIN := {"name": "Corvin", "race": "Human",
	"look": {"skin": "#d0a888", "hair": "#8a8a8a", "cloth": "#2e2a2a", "apron": true, "beard": true}}

## Corvin's shop (the shop screen with {"shop": "aubermont"}): city steel and city prices.
const SHOP := {"name": "Corvin's Arms", "price_mod": 1.2, "buys": "anything", "keeper": "Corvin",
	"stock": [44, 45, 3, 32, 11, 12, 13, 10, 47, 15, 24, 23, 27, 50], "back": ["city", {"district": "gate", "at": "shop"}]}
const SHOP_TALK := [
	"\"City steel, city prices. You'll find cheaper in Lehan, and it'll break cheaper too.\"",
	"\"Founders' Night is coming. Every house on the hill wants new swords for its guards, to stand about looking grand. Good for trade.\"",
	"\"Grey cloaks? Don't ask about grey cloaks in my shop. Buy something or go.\"",
	"\"Lockpicks? For the locksmiths' guild, naturally. I don't ask, and neither do they.\"",
]
const INN_NIGHT := 2   # silver a head: city prices
const TAVERN_NIGHT := 1   # at the Gull and Anchor: sailors' prices
const SAILOR := {"name": "A sailor of the Patient Gull", "race": "Human",
	"look": {"skin": "#a87a56", "hair": "#1a1a1a", "cloth": "#6a5a40", "legs": "#3a3226"}}
const MATE := {"name": "The Vigil's mate", "race": "Human",
	"look": {"skin": "#c8a080", "hair": "#2a2420", "cloth": "#1e1e22", "legs": "#16161a", "beard": true}}


static func q(key: String) -> String:
	return LehanQuests.get_q(key)


static func cast() -> Dictionary:
	var c := NorthRoad.cast()
	for k in PEOPLE:
		var p: Dictionary = PEOPLE[k]
		c[p.key] = {"name": p.name, "race": p.race, "look": p.look}
	c["corvin"] = CORVIN
	c["aldric"] = ALDRIC
	c["amsel"] = AMSEL
	c["archivist"] = ARCHIVIST
	c["steward"] = STEWARD
	c["gatekeeper"] = GATEKEEPER
	c["bett"] = BETT
	c["ysolde"] = YSOLDE
	c["sailor"] = SAILOR
	c["mate"] = MATE
	c["factor"] = SHIP_FACTOR
	c["clerk"] = WHEEL_CLERK
	c["almoner"] = ALMONER
	c["sergeant"] = SERGEANT
	c["fennick"] = RoadEncounters.FENNICK
	c["gardener"] = GARDENER
	c["captain"] = FoundersNight.CAPTAIN
	c["lord"] = FoundersNight.LORD
	c["aldane"] = FoundersNight.ALDANE
	return c


## Whether someone from the streets has joined the party (or waits at an inn).
static func gone(key: String) -> bool:
	if key == "hesk":
		return hesk_gone()
	for c in Game.party + Game.roster:
		if c.get("recruit", "") == key:
			return true
	return false


## Someone joins on the spot: into the party if there is room, otherwise to wait at the Lamplighter.
static func join(key: String) -> String:
	if gone(key):
		return ""
	var r: Dictionary = LehanQuests.RECRUITS[key]
	var c := Game.make_character(r.name, Game.CLASSES.find(r.cls), Game.RACES.find(r.race),
		Game.PORTRAIT_CAST + LehanQuests.ICON_BASE + r.icon, r.abilities)
	c["traits"] = r.traits.duplicate()
	c["recruit"] = key
	if Game.party.size() < Game.MAX_PARTY:
		Game.party.append(c)
		return "(%s joins the party.)" % r.name
	c["inn"] = "aubermont"
	Game.roster.append(c)
	return "(The party is full: %s will wait at the Lamplighter.)" % r.name


## The scene effects: join:KEY, otherwise as MarshRoad.apply. Returns a line for the log, or "".
static func apply(fx: String) -> String:
	if fx.begins_with("join:"):
		return join(fx.substr(5))
	if fx.begins_with("heat:"):
		return add_heat(int(fx.substr(5)))
	if fx.begins_with("feast:") or fx.begins_with("trial:") or fx == "practice":
		return FoundersNight.apply(fx)
	if fx == "cells":   # a night in the watch-house: a day gone, the heat down to Noticed
		Game.pass_days(1)
		LehanQuests.state()["aub_heat"] = str(HEAT_STEP)
		LehanQuests.state()["aub_heat_day"] = str(Game.day)
		return ""
	return MarshRoad.apply(fx)


static func _fx(fx: String) -> Dictionary:
	return {"fx": fx, "wait": 0.1}


static func _host() -> String:
	return Game.story.get("host", "")


static func _first(c: Dictionary) -> String:
	return c.name.split(" ")[0]


static func _of_race(race: int) -> Dictionary:
	for c in Game.party:
		if c.race == race:
			return c
	return {}


# ---------------------------------------------------------------- heat and the countdown

## How much the city has noticed the party: 0 to HEAT_MAX, a level every HEAT_STEP points.
const HEAT_LEVELS := ["Calm", "Noticed", "Watched", "Wanted"]
const HEAT_STEP := 3
const HEAT_MAX := 12
const FOUNDERS_DAYS := 9   # from the first day in the city to Founders' Night


## The heat now: what was raised, less a point for every day since (lying low cools it).
static func heat() -> int:
	var raw := int("0" + q("aub_heat"))
	if raw == 0:
		return 0
	return maxi(0, raw - maxi(0, Game.day - int("0" + q("aub_heat_day"))))


static func heat_level() -> int:
	return mini(HEAT_LEVELS.size() - 1, heat() / HEAT_STEP)


## Raises (or lowers) the heat. Returns a line for the log when it reaches another level.
static func add_heat(n: int) -> String:
	var before := heat_level()
	var h := clampi(heat() + n, 0, HEAT_MAX)
	LehanQuests.state()["aub_heat"] = str(h)
	LehanQuests.state()["aub_heat_day"] = str(Game.day)
	var now := heat_level()
	if now > before:
		return ["", "(Heat: Noticed. People in the city have begun to talk about you.)",
			"(Heat: Watched. Your faces are known, and the hill gate will be shut to you. Lie low for a few days.)",
			"(Heat: Wanted. The watch is looking for you.)"][now]
	if now < before:
		return "(Heat: %s.)" % HEAT_LEVELS[now]
	return ""


## The day of Founders' Night: nine days after the party first came into the city.
static func founders_day() -> int:
	if q("aub_founders") == "":
		LehanQuests.state()["aub_founders"] = str(Game.day + FOUNDERS_DAYS)
	return int(q("aub_founders"))


## Days until Founders' Night (0 on the day itself, and after it: the heist is still to come).
static func days_left() -> int:
	return maxi(0, founders_day() - Game.day)


## Founders' Night is today.
static func is_tonight() -> bool:
	return Game.day == founders_day()


## Founders' Night has come and gone.
static func passed() -> bool:
	return Game.day > founders_day()


## The party wasn't there: it went by without them (the house shut, the hard ways left).
static func missed() -> bool:
	return passed() and q("aub_night") != "door"


## "nine days", "two days", "tomorrow", "tonight".
static func days_words(d := -1) -> String:
	if d < 0:
		d = days_left()
	if d == 0:
		return "tonight"
	if d == 1:
		return "tomorrow"
	var words := ["", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten"]
	return "%s days" % (words[d] if d < words.size() else str(d))


## The countdown's doors closing.
static func hesk_gone() -> bool:   # Pell's mother, if nobody has told her yet
	return q("aub_hesk") == "" and days_left() <= 5


static func lions_armed() -> bool:
	return days_left() <= 6


static func sheaf_shut() -> bool:   # the Hollins' week of mourning
	return days_left() <= 4


static func porters_full() -> bool:
	return q("aub_porters") == "" and days_left() <= 2


## The first time Insight sees an honest person here: honesty is not a side.
static func _honest(who: String) -> Array:
	if not Game.has_insight() or _host() == "":
		return []
	if q("aub_insight") == "":
		return [{"sp": "%s is honest. I can see it, plain as I see my host. But honest to whom? Being true doesn't tell me whose side you're true to." % who},
			{"n": "(Insight shows what someone is, not whose side they are on.)"}, _fx("q:aub_insight=1")]
	return [{"sp": "Honest, that one. For whatever that's worth in this city."}]


## Stopped by the watch, when the heat is Wanted (once a day, coming into a district).
static func patrol() -> Array:
	var host := _host()
	var talker := LehanQuests.best("talk")
	var sneak := LehanQuests.best("stealth")
	var ok_talk := Game.check(talker, "talk", Game.HARD)
	var ok_run := Game.check(sneak, "stealth", Game.NORMAL)
	var cells: Array = [{"n": "They take your weapons at the watch-house door and give them back in the morning, after a night on wet straw and an hour of questions from a man in grey who never gives his name."},
		_fx("cells"),
		{"n": "(A night in the cells. A day is lost, and the city has had a good look at you.)"}]
	return [
		{"n": "Four of the watch step out of a doorway, and a sergeant with a slate looks from it to your faces and back."},
		{"s": "sergeant", "t": "Strangers from the south, asking after shrines and the hill. That's you, near enough. You'll come to the watch-house and explain yourselves."},
		_fx("q:aub_stopped=%d" % Game.day),
		{"choice": "patrol", "options": [
			{"t": "Talk your way out of it.", "silent": true, "say": host, "ok": ok_talk,
				"checks": [LehanQuests.chk(talker, "talk", Game.HARD)],
				"after": ([{"s": host, "t": "Pilgrims, sergeant, for the Founders' feast, and lost twice a day in your alleys. Ask at the Temple of the Hours."},
					{"s": "sergeant", "t": "...Go on, then. But I've your faces now."}, _fx("heat:-3")]) if ok_talk
					else [{"s": host, "t": "Pilgrims, sergeant, for the Founders' feast."},
						{"s": "sergeant", "t": "Pilgrims. Then you'll pray just as well in a cell."}] + cells},
			{"t": "Pay the fine he hasn't named yet (10 silver).", "silent": true, "tip": "Needs 10 silver in the party purse",
				"after": [_fx("pay:10"), {"s": "sergeant", "a": "weighing the purse", "t": "Fine paid. Keep out of trouble, and out of my street."}, _fx("heat:-4")]},
			{"t": "Run for it.", "silent": true, "ok": ok_run, "checks": [LehanQuests.chk(sneak, "stealth", Game.NORMAL)],
				"after": ([{"n": "Down an alley, through a yard, over a wall: by the time the whistles start you're three streets away."}, _fx("heat:1")]) if ok_run
					else [{"n": "Down an alley, into a yard with no way out. They're not even out of breath."}] + cells},
			{"t": "Go quietly.", "silent": true, "after": cells},
		]},
	]


static func talk(id: String) -> Array:
	match PEOPLE[id].key:
		"nan": return _nan()
		"hillguard": return _hillguard()
		"crier": return _crier()
		"edrin": return _edrin()
		"wick": return _wick()
		"hesk": return _hesk()
		"odo": return _odo()
		"grey": return _grey()
		"watchman": return _watchman()
		"joiner": return _joiner()
		"fennick": return _fennick()
		"wat": return _wat()
		"grell": return _grell()
		"henne": return _henne()
	return []


## Arriving through the river gate the first time.
static func arrival() -> Array:
	var out: Array = [
		{"n": "Through the river gate the street climbs at once, narrow and steep, between houses so tall the sky is a grey ribbon overhead. Each storey juts out further than the one below, until the eaves almost touch across the street, and the cobbles stay wet where the light never reaches."},
		{"n": "Lanterns burn at midday. People pass with their heads down. Somewhere above, a shutter closes."},
	]
	founders_day()
	if q("north_odo") == "cold":   # a dead man robbed on the road: already talked of at the gate
		out.append(_fx("heat:3"))
	if _host() != "":
		out.append({"sp": "These walls weren't here. There was a road, and fields, and a river with nothing on it. They built all this on top of where I was."})
	return out


# ---------------------------------------------------------------- the townsfolk

static func _nan() -> Array:
	var host := _host()
	var out: Array = []
	if q("aub_nan") == "":
		out.append({"n": "A broad woman with a basket of eels on her hip and hands red from the cold."})
		out.append({"s": "nan", "t": "Eels, fresh this morning. No? Then you're from away. Everyone's from away this month, with Founders' Night coming."})
		out.append({"s": host, "t": "We passed a dead man on the north road. A servant, from the city, by the look of him."})
		out.append({"s": "nan", "a": "lowering her voice", "t": "Then he got further than most. A lad ran from the hill three weeks back. A Hollin boy, green and gold; I sold him eels every quarter-day for their kitchen. Took nothing, they say. Just ran."})
		out.append({"s": "nan", "t": "Folk say the Morvanes, the black house, the old jailers, because folk always say the Morvanes when something's wrong. But I knew his face, and he wore the Hollins' coat."})
		out.append({"s": "nan", "t": "And since then the Quiet have been about. Grey cloaks, soft boots. They ask questions down in the old town and nobody answers them, and nobody asks who sent them."})
		if q("north_odo") == "cold":
			out.append({"n": "(A tower and a key, the Morvanes' crest, on the scrap of paper in the dead man's pack. But Nan says he wore the Hollins' coat.)"})
		if host != "":
			out.append({"sp": "A Hollin boy, with a Morvane crest in his pack. Somebody up there has me behind iron. Which of them?"})
		out.append(_fx("q:aub_nan=told"))
	else:
		out.append({"s": "nan", "t": "Keep your voice down about the hill, if you've any sense. And buy an eel."})
	return out


## Each speaker makes the same argument their own way (the reply's text for anyone not listed).
const HILL_LION_LINES := {
	"joss": "Hired by the Aldanes for Founders' Night. Extra blades at the door, and mine's the best of them. Their captain wants us to walk the ground first.",
	"maera": "The Aldanes hired us for the feast. Extra guards on the door. Their captain wants us to know the ground before the night, and so do I.",
	"ommuk": "House Aldane wants more hands at its door on Founders' Night. Their captain asks us to walk the ground first. A wise man looks at the field before the storm.",
	"ithrae": "House Aldane will want extra blades at its door on Founders' Night. Better to know the ground before then, don't you think? That's why we've come.",
	"tikkat": "The Aldanes hired us! For the feast. Guards. I'm the... small guard. For the small doors. Their captain wants us to look around first. Truly.",
	"lisbet": "House Aldane took us on for Founders' Night, love. Extra blades at the door. Their captain wants us to walk the ground first, and I'd hate to tell him you said no.",
	"boddo": "The Aldanes hired Boddo. For the feast. Boddo stands at the door. The captain says: walk the ground first.",
	"skee": "Aldanes hired us. For the feast. Skee watches doors. Their captain says look at the ground first. Skee always looks first.",
	"hal": "House Aldane took us on for Founders' Night. Extra blades at the door. Their captain wants us to walk the ground first, and he's right to.",
	"aldric": "House Aldane has engaged us for Founders' Night. Extra blades at the door. Their captain would like us to see the ground first; a sensible man, for an Aldane.",
	"odo": "The Aldanes hired us on for Founders' Night. Extra blades at the door. Their captain wants us to walk the ground first. Better than burying anyone after.",
}


static func _hillguard() -> Array:
	var host := _host()
	var out: Array = []
	var nisk := _of_race(Game.NISK)
	out.append({"s": "hillguard", "t": "The hill gate. Residents, their servants, and those with business. Which are you?"})
	if q("aub_feast") == "":
		out.append({"s": host, "t": "Visitors. We'd hoped to see the great houses."})
		out.append({"s": "hillguard", "t": "Everyone hopes that. Come Founders' Night, %s from now, the houses open their doors and their cellars, and anyone on a guest list walks up this street in silk. Anyone not on a list stays down here and watches the fireworks." % days_words()})
		out.append({"s": "hillguard", "t": "Till then, nobody goes up without a pass from a house. Not my rule. I just stand here."})
		out.append(_fx("q:aub_feast=heard"))
		out.append({"n": "(Founders' Night: the hill houses hold a feast, with guest lists. A way up the hill, for anyone who can get on one.)"})
	elif q("aub_hill") == "":
		out.append({"s": "hillguard", "t": "Still no pass? Then still no hill."})
	if not nisk.is_empty():
		out.append({"s": "hillguard", "a": "eyeing %s" % _first(nisk), "t": "And keep that one where I can see it. Nisk in the city carry a token from the watch-house, or they spend the night in it."})
	if q("aub_hill") != "" and heat_level() >= 2 and q("aub_pass_day") != str(Game.day):
		out.append({"s": "hillguard", "a": "not moving", "t": "Not today. Word's come down from the hill: strangers from the south, asking questions. Your faces are on a list, and the list says no."})
		out.append({"choice": "hillgate", "options": [
			{"t": "Make it worth his while (20 silver).", "silent": true, "tip": "Needs 20 silver in the party purse. The gate is open to you for today.",
				"after": [_fx("pay:20"), {"s": "hillguard", "a": "looking the other way", "t": "I didn't see you. Today. Don't make a habit of it."},
					_fx("q:aub_pass_day=%d" % Game.day), _fx("heat:1")]},
			{"t": "Come back when things are quieter.", "silent": true, "tip": "The heat cools a point every day you lie low.", "after": []},
		]})
		return out
	if q("aub_hill") != "":
		out.append({"s": "hillguard", "t": "You again. Go on up. Mind your manners on the hill; they notice."})
		return out
	# The ways up: a bribe, a story (hired swords for the Aldanes' feast), or Aldric's scholar's seal.
	var token := q("road_lion_token") != ""   # the deserter's lion token, from the north road
	var up := [{"n": "Voss steps aside, and the iron gate swings open on a street that climbs, wide and clean and quiet, between high walls."},
		{"n": "(The way up the hill is open to you now.)"}]
	var opts: Array = []
	opts.append({"t": "Slip him something for his trouble (15 silver).", "silent": true, "tip": "Needs 15 silver in the party purse",
		"after": [_fx("pay:15"), {"s": "hillguard", "a": "pocketing it without looking", "t": "Deliveries. Of course. I'll remember your faces, so don't make me sorry."}, _fx("q:aub_hill=bribed")] + up})
	var lion_ok: Array = [{"s": "hillguard", "t": "The Aldanes would. They trust nobody, and they're right. Go on, then."}, _fx("q:aub_hill=talked")] + up
	if token:
		opts.append({"t": "Show the Aldane token, and say you're hired swords for their feast.", "silent": true, "say": host,
			"after": [{"s": host, "t": "House Aldane hired us for Founders' Night. Extra blades at the door. Their captain wants us to walk the ground first."}] + lion_ok})
	else:
		opts.append({"t": "House Aldane hired us for Founders' Night. Extra blades at the door. Their captain wants us to walk the ground first.",
			"lines": HILL_LION_LINES, "try": LehanQuests.attempt("aub_hill_lion", "talk", Game.HARD), "tip": "Say you're hired swords for House Aldane's feast, come to see the ground.",
			"pass": lion_ok,
			"fail": [{"s": "hillguard", "t": "Did they. Then they'll have given you a token with a lion on it. No? Then no."}, _fx("heat:1")]})
	if gone("aldric") and Game.party.any(func(c): return c.get("recruit", "") == "aldric"):
		opts.append({"t": "Let Aldric show his scholar's seal.", "silent": true,
			"after": [{"s": "aldric", "t": "Aldric Thorne, reader to House Ferrant's library. These are my assistants."},
				{"s": "hillguard", "t": "Master Thorne. Of course."},
				{"n": "Voss doesn't even look at the seal. He looks at Aldric as if he knows him well."},
				_fx("q:aub_hill=aldric"), _fx("q:aub_aldric_told=1"), _fx("heat:2")] + up})
	opts.append({"t": "Leave it.", "silent": true, "after": []})
	out.append({"choice": "hillgate", "options": opts})
	return out


static func _crier() -> Array:
	if passed():
		return [{"s": "crier", "t": "Hear ye! The watch reminds all: curfew at the second bell, and the hill closed to all but its own after dark, by order of the five houses. Strangers will state their business at the gate!"}]
	var d := days_left()
	var when := "Founders' Night is tonight" if d == 0 else ("Founders' Night is tomorrow" if d == 1 else "%s to Founders' Night" % days_words(d).capitalize())
	var out: Array = [
		{"s": "crier", "t": "Hear ye! %s, when the five houses that broke the tyrant's crown open their doors to the city! The watch reminds all: curfew at the second bell, lanterns lit at dusk, and no gathering in the old town after dark!" % when},
		{"s": "crier", "a": "more quietly, for you", "t": "And anyone who knows the whereabouts of a runaway servant of the hill, in a blue coat, will find the reward generous and the questions few. That one's not on the list, mind. I'm paid to say it to strangers."},
	]
	if heat_level() >= 1:
		out.append({"s": "crier", "t": "And the watch asks all good folk to report strangers from the south, %d of them, armed, asking after shrines and the business of the hill!" % Game.party.size()})
		out.append({"n": "He looks straight at you while he says it, and then very carefully away."})
	if d <= 3 and q("aub_wheel") == "ruined":
		out.append({"s": "crier", "t": "And House Ferrant is glad to announce the betrothal of its heir to a daughter of House Aldane, to be sealed at the Founders' table!"})
	if _host() != "":
		out.append({"sp": "The tyrant's crown. They made a feast of it. Every year, for all these years, they've drunk to my fall."})
	return out


static func _edrin() -> Array:
	var host := _host()
	var out: Array = []
	if q("aub_edrin") == "":
		out.append({"n": "A young man with copper hair sits on the fountain's rim with a battered lute, playing for nobody. The tune is slow and strange, older than the lute, older than the city: it climbs and falls back like someone almost saying a name."})
		if host != "":
			out.append({"sp": "That tune. I know that tune. Why do I know it? Make him stop. No: don't. Let him play it again."})
			out.append({"n": "The host's hands are shaking, and doesn't know why."})
		out.append({"s": "edrin", "t": "You stopped to listen. Nobody stops. Edrin Calloway, minstrel, at your service, for whatever coin you think a song is worth."})
		out.append({"s": host, "t": "What is that tune?"})
		out.append({"s": "edrin", "t": "My grandmother's, and her grandmother's before that, back and back. It has no name and no words. My family says it was made for someone, a long time ago, by someone who lost her. That's all anyone remembers."})
		out.append({"s": "edrin", "t": "I play here most days. Come back if you want to hear it again. Or if you need a minstrel, though I can't think why anyone would."})
		out.append(_fx("q:aub_edrin=met"))
	else:
		out.append({"n": "Edrin is playing the old tune again. It goes on climbing and falling back, never quite arriving."})
		out.append({"s": "edrin", "t": "Back for more? It doesn't get any happier, I'm afraid."})
		if host != "":
			out.append({"sp": "Someone who lost her. Somebody lost her, and I- no."})
	return out


static func _wick() -> Array:
	var host := _host()
	var out: Array = []
	var guide: Array = [
		{"s": "wick", "t": "Right. You're at the river gate, where everything comes in. West through the arch is the old town: temples, the great library, and the poor, and the graves behind the Temple of the Hours."},
		{"s": "wick", "t": "North is the hill, the five houses and their friends, behind the wall. You'll not get up there. Nobody does, except on Founders' Night."},
		{"s": "wick", "t": "East, down the steps, the docks: ships, fish, and men who'd knife you for your boots. The Gull and Anchor's cheap, if you don't mind the fleas."},
		{"s": "wick", "t": "And under it all there's Below: cellars and old drains, all the way up under the hill, they say. That's Sasska's. You don't go Below without Sasska knowing, and you don't come back up without paying her."},
		_fx("q:aub_wick=paid"),
	]
	if q("aub_wick") == "":
		out.append({"n": "A boy of ten or so in a hood too big for him falls into step beside you."})
		out.append({"s": "wick", "t": "Strangers! You'll want a guide. Aubermont's four hills and a thousand alleys, and you'll be robbed in half of them. Wick knows them all. One silver, and I'll tell you how the city lies."})
		out.append({"choice": "wick", "options": [
			{"t": "Pay him a silver.", "silent": true, "tip": "Needs 1 silver in the party purse",
				"after": [_fx("pay:1"), {"s": "wick", "a": "biting the coin", "t": "Real. Good."}] + guide},
			{"t": "No, thanks.", "silent": true, "after": [{"s": "wick", "t": "Your loss. Mind your purses."}]},
		]})
	else:
		out.append({"s": "wick", "t": "Lost already? Old town west, the hill north, Below underneath. That one's free."})
	return out


## The Founders' statue: five lords round a broken crown; one name chiselled off the plinth.
static func founders() -> Array:
	var host := _host()
	var out: Array = [
		{"n": "A dry fountain, and on it five lords in stone, swords point-down, standing in a ring round a crown that lies broken at their feet. Round the plinth, five crests: a ship, a wheel, a lion, a sheaf of wheat, and a tower with a key."},
		{"n": "Under four of the crests are names. Under the tower and the key, the stone has been chiselled smooth, carefully, a long time ago."},
	]
	if host != "":
		out.append({"sp": "Five of them. My lords. I gave them their swords. I remember their faces, nearly. Not one of these is a good likeness."})
	out.append(_fx("q:aub_crest=seen"))
	if q("aub_crest") != "read":
		out.append({"choice": "founders", "options": [
			{"t": "Study the crests and what is left of the inscription.", "silent": true,
				"try": LehanQuests.attempt("aub_founders_read", "lore", Game.NORMAL, 0, "", true),
				"pass": [{"n": "{who} runs a finger over the smoothed stone and finds the ghost of a line the chisel missed: \"...who keep the key, and the oath, and the door.\""},
					{"s": host, "t": "A family that took its own name off the city's monument. Keeping an oath doesn't need a name, I suppose. Only a door."},
					_fx("q:aub_crest=read"), _fx("xp:%s" % LehanQuests.CHECK_XP),
					{"n": "(The house of the tower and the key: they keep \"the key, and the oath, and the door\". The jailers' oath. But a key is on the city's own arms too, over the river gate, and there are towers all over the hill.)"}],
				"fail": [{"n": "{who} stares at the smoothed stone, but whatever was there is gone."}]},
			{"t": "Walk on.", "silent": true, "after": []},
		]})
	return out



# ---------------------------------------------------------------- the old town

static func oldtown_arrival() -> Array:
	var out: Array = [
		{"n": "Through the arch the old town closes in: streets that bend for no reason, houses older and blacker than at the river gate, leaning so far that in places you could step from one window to the one across. Bells somewhere count the hour, one slow stroke after another."},
	]
	if _host() != "":
		out.append({"sp": "Older stone here. Some of it was here before they were. I can feel it under the soot, like a bone under skin."})
	return out


static func _house_line() -> String:
	return "House Morvane" if q("aub_house") != "" else "the house of the tower and the key"


## The Great Library: the Founders' roll, in the closed stacks. A reader's token and Lore, Aldric
## Thorne's help, or the stacks by stealth. Then Aldric offers to come along.
static func library() -> Array:
	var host := _host()
	var out: Array = []
	if q("aub_house") != "":
		out.append({"n": "The Great Library: a vaulted hall of chained books, lamps on long chains, the scratch of pens. The archivist doesn't look up."})
		if q("aub_aldric") == "" and not gone("aldric"):
			out.append_array(_aldric_offer())
		return out
	out.append({"n": "The Great Library: a hall as long as a street, vaulted like a temple, shelves to the roof and every book on a chain. Lamps hang on chains too, so the light swings slowly when the door opens."})
	out.append({"s": "archivist", "t": "The Founders' rolls? Closed stacks. Readers with a token only. Tokens are %d silver, and the stacks close at the bell." % TOKEN})
	out.append({"n": "At the next desk a scholar in black lifts his head from a book: a thin, neat man with a grey-shot beard and very steady eyes."})
	out.append({"s": "aldric", "t": "The Founders' rolls. Now there's a request you don't hear every day. Aldric Thorne; I've been reading those rolls for twenty years. If you tell me what you're looking for, I can save you the token and the afternoon."})
	if Game.has_insight() and host != "":
		out.append({"sp": "Look at him. Look properly, the way I can now. There's no warmth in that one at all: patience, and deceit, cold as a coin. He wants to know what we want. He wants it very much."})
	var roll := [
		{"n": "The roll is a long strip of vellum, brown at the edges. Five houses, each with its crest and its oath. Calder, under the ship, to carry what must be carried. Ferrant, under the wheel, to count what is owed. Aldane, under the lion, to stand at the door. Hollin, under the sheaf, to mourn what must be mourned. And Morvane, under the tower and the key:"},
		{"n": "\"House Morvane, Keepers of the Key, to whom the oath was given, to hold until the end of days.\""},
		{"n": "Under it, in a later hand and a browner ink, squeezed into the margin: \"The key given up by House Morvane in the year of the grey fever, and its keeping passed, by the oath, to another house. Which, the oath forbids to write.\""},
		_fx("q:aub_house=known"), _fx("xp:%s" % LehanQuests.CHECK_XP),
	]
	if host != "":
		roll.append({"sp": "Morvane. A Morvane carried my keys. He stood at my door every night of my reign, and then he locked it from the other side. And then gave them away? To whom?"})
	roll.append({"n": "(House Morvane kept the jailers' oath. But a later hand says they gave the key up, long ago, to another of the five houses. The door is the Aldanes' oath; the mourning is the Hollins'.)"})
	if q("aub_aldric") == "" and not gone("aldric"):
		roll.append_array(_aldric_offer())
	var opts: Array = []
	# The token is bought once and kept; each reader then gets one search of the stacks.
	var has_token := q("aub_token") != ""
	var buy: Array = [] if has_token else [_fx("pay:%d" % TOKEN), _fx("q:aub_token=1")]
	opts.append({"t": ("Show your reader's token and search the rolls yourselves." if has_token
		else "Buy a reader's token and search the rolls yourselves (%d silver)." % TOKEN), "silent": true,
		"try": LehanQuests.attempt("aub_library_read", "lore", Game.NORMAL),
		"tip": "" if has_token else "Needs %d silver in the party purse" % TOKEN,
		"pass": buy + [{"s": "aldric", "a": "shrugging, and going back to his book", "t": "As you like."},
			{"n": "In the closed stacks {who} works along the shelves for an hour before finding the right press."}] + roll
			+ [_fx("q:aub_house=token")],
		"fail": buy + [{"n": "{who} searches the closed stacks until the bell, among a thousand rolls of tithes and boundaries, and finds nothing about the Founders."},
			{"n": "(The token is kept. Someone else may search with it, or take Aldric's help.)"}]})
	opts.append({"t": "Tell Aldric what you're looking for, and let him find it.", "silent": true,
		"after": [{"s": host, "t": "The Founders' roll. Their oaths, and who keeps what."},
			{"s": "aldric", "a": "after the smallest pause", "t": "Ah. Not many ask about them. Wait here."},
			{"n": "He's back in minutes, with the right roll already open at the right place."}] + roll
			+ [_fx("q:aub_house=aldric"), _fx("q:aub_aldric_told=1"), _fx("heat:2")]})
	opts.append({"t": "Slip into the closed stacks without a token.", "silent": true,
		"try": LehanQuests.attempt("aub_library_sneak", "stealth", Game.NORMAL),
		"pass": [{"n": "While the archivist trims a lamp, {who} goes through the gate to the stacks like a shadow and comes back with the Founders' roll under one arm."}] + roll
			+ [_fx("q:aub_house=stacks")],
		"fail": [{"n": "A board creaks. The archivist's head comes up like a heron's."},
				{"s": "archivist", "t": "Out. Readers with a token only. Out, before I call the watch."}, _fx("heat:1"),
				{"n": "(Thrown out, for today. A token, or Aldric, might still do it.)"}]})
	opts.append({"t": "Leave the library.", "silent": true, "after": []})
	out.append({"choice": "library", "options": opts})
	return out


## Aldric offers himself. The spirit, with Insight, sees what he is.
static func _aldric_offer() -> Array:
	var host := _host()
	var out: Array = []
	out.append({"n": "Aldric Thorne closes his book."})
	out.append({"s": "aldric", "t": "Whatever you want with the Founders' houses, you'll want someone who knows them: the old plans, the servants' stairs, who dines with whom. I know all of it. And I confess I'm curious. Let me come with you."})
	if Game.has_insight() and host != "":
		out.append({"sp": "He's lying about why. I can see it in him, plain as I see my host: Deceitful, patient, calm all the way down. He wants to be near us. Whoever sent him wants him near us."})
	out.append({"choice": "aldric", "options": [
		{"t": "Take him along.", "silent": true, "say": host,
			"after": [{"s": host, "t": "Then come. We could use someone who knows the hill."},
				{"s": "aldric", "t": "Splendid. I'll fetch my coat."}, _fx("q:aub_aldric=joined"), _fx("join:aldric")]},
		{"t": "Take him along, and keep an eye on him.", "silent": true, "say": host,
			"tip": "He'll come. You'll know what he is, and watch him.",
			"after": [{"s": host, "t": "Come along, then."},
				{"n": "%s smiles, and decides never to turn their back on him." % LehanQuests.host_first()},
				_fx("q:aub_aldric=joined"), _fx("q:aub_aldric_watched=1"), _fx("join:aldric")]},
		{"t": "Thank him, and refuse.", "silent": true, "say": host,
			"after": [{"s": host, "t": "Thank you. We'll manage."},
				{"s": "aldric", "a": "without the least sign of disappointment", "t": "Of course. I'm here most days, if you change your mind."},
				_fx("q:aub_aldric=refused")]},
	]})
	return out


## The Temple of the Hours: Sister Amsel. The Morvanes pay for the bells; the temple's singers go
## up the hill for the Founders' Night feast.
static func temple() -> Array:
	var host := _host()
	var out: Array = [
		{"n": "Inside, the temple is all height and shadow. Above the altar a great clock turns, slow as a millstone, and every hour its bell shakes dust out of the vault. A priestess in ochre is trimming candles."},
	]
	if q("aub_temple") == "":
		out.append({"s": "amsel", "t": "Welcome to the Hours. Light a candle for someone, if you like; it costs nothing, though the box by the door is grateful."})
		out.append({"s": host, "t": "The clock and the bells: someone rich must pay for all this."})
		out.append({"s": "amsel", "t": "House Morvane. They have for three hundred years. Their steward brings the purse every quarter-day himself, and asks after every sick child by name. People talk about the Morvanes because of that old story; I've only ever known kindness from them. The old lord's been away south since the spring, on some business."})
		out.append({"s": "amsel", "t": "The Hollins give too: bread for the poor at their gate, every morning. And every year, the week before Founders' Night, the whole Hollin house goes into grey and keeps a mourning. For whom, they've never said."})
		out.append({"s": "amsel", "t": "And every Founders' Night our choir goes up the hill to sing at the Founders' table. This year it's the Morvanes' turn to host, so we sing in their hall: twelve voices, in hoods, through the servants' gate."})
		out.append({"s": "amsel", "a": "looking you over", "t": "And I'm two voices short. The fever took them this winter. If any of you can sing, I'll hear you. Two evenings' practice at dusk, and you'd be in a hood at the second bell."})
		out.append(_fx("q:aub_temple=told"))
		out.append(_fx("q:aub_singers=heard"))
		out.append({"n": "(Sister Amsel's choir sings in the Morvane hall on Founders' Night, and she needs two voices: a way in, for a Human or an Aeldroe under a hood. The quest log keeps a list of the places at the feast.)"})
		if host != "":
			out.append({"sp": "Gone south. In the spring. When the shrine by the road was found, and a company was paid to pull it down."})
	else:
		out.append({"s": "amsel", "t": "Back again? The choir practises at dusk, if you have a voice. I mean that."})
	if AubermontData.days_left() > 0:
		out.append({"dyn": FoundersNight.choir})
	return out


static func _hesk() -> Array:
	var host := _host()
	var out: Array = []
	var knows := q("north_odo") != "" or q("aub_odo") != ""
	if q("aub_hesk") == "":
		out.append({"n": "An old woman sits on the well's edge with her hands in her lap, watching the arch as if someone might come through it."})
		out.append({"s": "hesk", "t": "Have you come up the north road? My boy went that way, three weeks gone. Pell. Tall, in a blue coat. He was a footman on the hill, lent out to whichever house wanted hands: the Hollins, mostly, and the Morvanes when they feasted. He didn't say goodbye."})
		if knows:
			out.append({"s": host, "t": "There was a man in a blue coat on the north road. A gravedigger found him. He was buried properly, with words said."})
			out.append({"n": "For a long time she says nothing at all."})
			out.append({"s": "hesk", "t": "He was frightened. He came home in the night, white as milk, and said there was something in the cellars under the old tower. Behind an iron door with no keyhole. The steward goes down with something on a chain round his neck that isn't a key."})
			out.append({"s": "hesk", "t": "Pell said it whispered. Through the iron. In a voice like the old king's face on the coins, he said, as if a coin could talk. Then he ran. And they sent the grey ones after him."})
			out.append({"s": host, "t": "Which house? Which tower?"})
			out.append({"s": "hesk", "t": "He didn't say. He served two. I never thought to ask him which. I never thought."})
			if host != "":
				out.append({"sp": "It whispered. Of course it did. It was calling. I'd have called too."})
			out.append(_fx("q:aub_hesk=told"))
			out.append(_fx("q:aub_vault=heard"))
			out.append({"n": "(Under an old tower on the hill, in the house Pell served, the Hollins' or the Morvanes': an iron door with no keyhole, opened with something a steward wears on a chain.)"})
		else:
			out.append({"s": host, "t": "We haven't seen him. We'll keep an eye out."})
			out.append({"s": "hesk", "t": "Thank you. Everyone says that."})
	else:
		out.append({"s": "hesk", "t": "Words said over him. That's something. That's more than the hill ever gave him."})
	return out


## Each speaker's way of asking Odo along (Ommuk and Odo are Pious: then he comes untried).
const ODO_JOIN_LINES := {
	"joss": "Then walk with us. You dig like a soldier, and we could use another. Someone who knows the dead won't hurt either.",
	"maera": "Then walk with us. We could use a strong back. And someone who knows the dead, the way things are going.",
	"ithrae": "Walk with us, then. We carry more questions about the dead than we can answer. Someone who knows them would help. And a strong back.",
	"tikkat": "Walk with us! You've a strong back and I've a small one. And if anyone dies, you'll know what to do. Not me, though. Probably.",
	"lisbet": "Then walk with us, love. We could use a strong back, and someone the dead don't frighten. Heaven knows they frighten me.",
	"boddo": "Walk with us. Boddo carries the living. Odo knows the dead. Good company.",
	"skee": "Walk with us. Odo is big. Odo knows the dead. Skee likes someone along who knows the dead. In case.",
	"hal": "Walk with us. I left my own dead behind once. I'd like someone along who knows what's owed them. And a strong back.",
	"aldric": "Do walk with us. A strong back is always welcome, and a man who knows where this city buries things more so.",
}


static func _odo() -> Array:
	var host := _host()
	var met := q("north_odo")
	var out: Array = []
	if met == "cold":
		out.append({"n": "Odo Brakk is digging. He sees who it is and goes on digging."})
		out.append({"s": "odo", "t": "Rob anyone today? No? Then go away and keep it that way."})
		return out
	if met == "":
		out.append({"n": "A big grey-haired man is digging a grave between the leaning stones."})
		out.append({"s": "odo", "t": "Odo Brakk. I bury the ones nobody claims. There's always work in Aubermont."})
		out.append(_fx("q:north_odo=met"))
		return out
	if q("aub_odo") == "":
		out.append({"n": "Odo Brakk leans on his spade among the stones and nods as if he'd expected you."})
		out.append({"s": "odo", "t": "You found me. Good. I asked about our man from the road. Pell, his name was, a Morvane footman. His mother lives by the well. Somebody ought to tell her; I haven't had the heart."})
		out.append({"s": "odo", "t": "And the grey ones. There's two sorts, if you ask me, and nobody does. Some come at night and kneel at the oldest stones, the ones from before the city, and weep like it's a funeral. Good boots, Hollin boots. And some stand back in the dark and watch the ones who kneel. Those are the Quiet. I don't ask them anything."})
		out.append(_fx("q:aub_odo=told"))
	if hesk_gone() and q("aub_odo_hesk") == "":
		out.append({"s": "odo", "a": "not looking up from the spade", "t": "Pell's mother. They pulled her out of the river yesterday. Fell, they say, at her age, by the bridge. There were grey ones at the well the night before. Now I've two of them to bury, and nobody to tell either."})
		out.append(_fx("q:aub_odo_hesk=1"))
		out.append({"n": "(Mother Hesk is dead. Whatever Pell told her, she can't tell you now.)"})
	if not gone("odo"):
		var pious := Game.party.any(func(c): return "Pious" in c.get("traits", []))
		out.append({"s": "odo", "t": "I've buried enough strangers this year. I wouldn't mind walking with some live ones for a while."})
		var joins: Array = [{"s": "odo", "t": "The dead will keep. They're good at it."}, _fx("q:aub_odo=joined"), _fx("join:odo")]
		var ask: Dictionary = {"t": "Ask him to come with you.", "silent": true, "say": host,
			"after": [{"s": host, "t": "Then walk with us. We could use a strong back, and someone who knows the dead."}] + joins}
		if not pious:
			ask = {"t": "Then walk with us. We could use a strong back, and someone who knows the dead.",
				"lines": ODO_JOIN_LINES, "try": LehanQuests.attempt("aub_odo_join", "talk", Game.NORMAL), "tip": "Ask him to come with you.",
				"pass": joins, "fail": [{"s": "odo", "t": "Not today. Ask me again when I know what you're about."}]}
		out.append({"choice": "odo", "options": [ask, {"t": "Not now.", "silent": true, "after": [{"s": "odo", "t": "I'll be here. I usually am."}]}]})
	return out


## One of the Quiet, watching from the dead-end alley.
static func _grey() -> Array:
	var host := _host()
	var looker := LehanQuests.best("perception")
	var out: Array = [
		{"n": "A man in a grey cloak stands at the alley's end with his back to the wall, doing nothing. Soft boots. A face you would forget at once."},
		{"s": "grey", "t": "Just taking the air."},
	]
	if q("aub_aldric_told") != "":
		out.append({"n": "His eyes go over each of you, one by one, as if checking faces against a list he's been given."})
		if q("aub_grey") == "":
			out.append(_fx("heat:1"))
	if Game.has_insight() and host != "":
		out.append({"sp": "One of them. One of mine, once, or his great-great-grandfather was. He's watching us. He knew we'd come this way."})
	elif Game.check(looker, "perception", Game.NORMAL):
		out.append({"n": "%s notices the grey thread on his sleeve, the same as on the broken ward in the drowned temple." % _first(looker)})
	out.append(_fx("q:aub_grey=seen"))
	return out



# ---------------------------------------------------------------- the hill

static func hill_arrival() -> Array:
	var out: Array = [
		{"n": "Above the gate the city changes. The street is swept, and climbs in steps between high garden walls, turning back on itself as it goes up. The quiet is so complete you can hear the river far below."},
		{"n": "The merchant houses stand lowest, the Calders and the Ferrants. Halfway up, a square with a fountain, where carpenters are hammering. And at the very top, above everything, one house that is black, with an old tower behind it and one window lit near the top."},
	]
	if _host() != "":
		out.append({"sp": "There. Up there. I can feel it the way you feel heat on your face with your eyes shut. So close. A climb, a wall and a door and an iron lock, and then me."})
	return out


## The Morvane gate. The gatekeeper; watching the gate shows the steward and what he wears on a chain.
static func morvane_gate() -> Array:
	var host := _host()
	if is_tonight() and q("aub_night") == "":
		return FoundersNight.tonight()
	if missed():
		return FoundersNight.shut_gate()
	var out: Array = [
		{"n": "A double gate of black iron, studded, set deep in the black wall. Over it, the tower and the key, carved and not painted, so old the edges have gone soft. There's no bell, only a grille at head height."},
		{"n": "A little line of the poor waits by the wall, and an old servant passes bread out through the grille to each of them, with a word for each, by name."},
	]
	if host != "" and q("aub_gate") == "":
		out.append({"sp": "They feed the poor. My jailers feed the poor, and know their names. I don't know what I expected."})
	if q("aub_gate") == "":
		if q("aub_aldric_told") != "":
			out.append({"s": "gatekeeper", "a": "through the grille", "t": "Ah. You'll be the ones asking after old rolls in the library. We were told you might come by. The house isn't receiving."})
			if host != "":
				out.append({"sp": "Told. Aldric told them. Of course he did."})
		else:
			out.append({"s": "gatekeeper", "a": "through the grille", "t": "The house isn't receiving. Petitions to the steward, in writing, through the temple. Good day."})
		out.append(_fx("q:aub_gate=refused"))
		out.append(_fx("heat:1"))   # everyone on the avenue sees who stands at that gate
	else:
		out.append({"n": "The grille stays shut."})
	if q("aub_chain") == "":
		out.append({"choice": "morvane", "options": [
			{"t": "Wait across the avenue and watch the gate.", "silent": true,
				"try": LehanQuests.attempt("aub_gate_watch", "perception", Game.NORMAL),
				"pass": [{"n": "An hour passes. Then the gate opens a crack and a tall, grey man in black comes out, two guards behind him: the steward. On a chain round his neck, outside his coat where everyone can see it, hangs a disc of black stone as wide as a palm."},
					{"n": "{who} gets a good look as he passes: it's carved in rings of lines and circles, like the ward-stones in the tunnels under Lehan and in the drowned temple, and right in the middle, a tiny crown."},
					_fx("q:aub_chain=seen"), _fx("xp:%s" % LehanQuests.CHECK_XP),
					{"n": "(Steward Hallam wears the vault's key: a ward-stone disc on a chain, not a key at all. It will open the door with no keyhole.)"}]
					+ ([{"sp": "That stone. They cut it from my own wards. It's my key, and he wears it on his neck like a dog's tag."}] if host != "" else []),
				"fail": [{"n": "An hour passes. The gate opens once and shuts again behind somebody in black, too quickly to see more than a glint of something round on a chain."},
					_fx("heat:1"), {"n": "(Someone else may watch another time. The avenue has noticed you standing there.)"}]},
			{"t": "Walk on.", "silent": true, "after": []},
		]})
	return out


## The servants' gate in the side lane: Bett from the kitchens.
static func servants_gate() -> Array:
	var host := _host()
	var out: Array = [
		{"n": "A low wooden door in the black wall, for coal and carts and people who don't count. It opens as you reach it, and a girl backs out with a bucket of ashes, sees you, and nearly drops it."},
		{"s": "bett", "t": "Oh! You gave me a fright. Deliveries round the front. No, deliveries are here. What are you delivering?"},
		{"s": "bett", "t": "It's a good house, whatever they say in town. The old lord gave my mother a pension when she couldn't work, and nobody makes him."},
	]
	if q("aub_servants") != "":
		out.append({"s": "bett", "t": "You again. I can't stop, Cook'll skin me. Second bell, the choir, the guards' cider. I never told you nothing."})
		return out
	var told := [
		{"s": "bett", "a": "glancing back at the door", "t": "Founders' Night? Worst night of the year. Two hundred guests, and the temple choir in at the second bell through this very door, and every guard in the house in the kitchen at midnight for the cider, steward or no steward."},
		{"s": "bett", "t": "And the steward going up and down to the old tower's cellar all night like a man with a sore tooth. There's a door down there nobody else goes near. Pell said..."},
		{"n": "She stops, and her face closes."},
		{"s": "bett", "t": "Pell was a footman. He's gone. Cellar's got an old grating to the drains under the tower, Cook says, all rusted, nobody's opened it in a hundred years. That's all I know. I never told you nothing."},
		_fx("q:aub_servants=told"),
		{"n": "(Founders' Night at House Morvane: the choir comes in at the second bell through the servants' gate; the guards are in the kitchen at midnight; the vault is under the old tower, and an old grating leads from that cellar to the drains.)"},
	]
	out.append({"choice": "servants", "options": [
		{"t": "Chat with her about the house, friendly.", "silent": true,
			"try": LehanQuests.attempt("aub_bett_chat", "talk", Game.NORMAL),
			"pass": told, "fail": [{"s": "bett", "t": "I'm not to talk to people at the gate. Sorry."}, {"n": "(She hurries off. Another of you, or a coin, might do it.)"}]},
		{"t": "Press a few coins into her hand (3 silver).", "silent": true, "tip": "Needs 3 silver in the party purse",
			"after": [_fx("pay:3"), {"s": "bett", "t": "Oh. Well. Just for a minute, then."}] + told},
		{"t": "Move on.", "silent": true, "after": []},
	]})
	return out


## The drain grate at the end of the lane: Below reaches up under the hill, and Sasska's mark.
static func drain() -> Array:
	var out: Array = [
		{"n": "An iron grate in the cobbles, each bar as thick as a wrist, set into a frame sunk in lead. Warm air comes up through it, smelling of the river and of something worse. Far down, water runs."},
		{"n": "Scratched into the kerb beside it, small and fresh, a mark in chalk: three claws."},
		_fx("q:aub_drain=seen"),
	]
	if q("aub_wick") != "":
		out.append({"n": "(Three claws: Sasska's mark. Below, Wick said, goes all the way up under the hill.)"})
		if q("aub_shiphouse") == "smuggles" and q("aub_henne") == "":
			out.append({"n": "(The same mark as on House Calder's bales. The Calders smuggle with Sasska's people.)"})
	else:
		out.append({"n": "(Someone small uses these drains, and marks them.)"})
		if q("aub_shiphouse") == "smuggles":
			out.append({"n": "(Three claws, like the chalk on House Calder's bales. Whoever it is, the Calders deal with them.)"})
	if q("aub_servants") != "":
		out.append({"n": "(Bett said an old grating runs from the tower cellar down to the drains. From below, then.)"})
	return out


## House Aldane: Ysolde Marrin, champion, guest of the Aldanes, who despises the Morvanes.
static func lion_gate() -> Array:
	var host := _host()
	var out: Array = []
	if q("aub_ysolde") == "":
		out.append({"n": "Through the bars of the Aldane gate: a yard of raked sand, and in it a woman with white-grey hair, alone, going through the forms of a long sword, slow and exact, as if every cut were a word in a sentence she knows by heart."})
		out.append({"n": "She finishes the form before she looks round."})
		out.append({"s": "ysolde", "t": "You've been standing at the Morvane gate. Everyone on the avenue saw. Nobody stands at that gate."})
		out.append({"s": host, "t": "Nobody answers it either."})
		out.append({"s": "ysolde", "a": "with something close to a smile", "t": "No. Ysolde Marrin. I'm the Aldanes' guest, which is to say their ornament; they like a famous sword at the table. Three hundred years the Morvanes have had a seat at every table in this city, and never once drawn steel for it. Whatever they keep behind that wall, they keep it badly hidden."})
		out.append({"s": "ysolde", "t": "If you find something rotten in that house, come and tell me. The Aldanes' table has empty chairs on Founders' Night, and I choose who sits in some of them."})
		out.append(_fx("q:aub_ysolde=met"))
		out.append(_fx("q:aub_invite=offered"))
		out.append({"n": "(Ysolde Marrin can seat guests at House Aldane's feast: a way to be on the hill on Founders' Night, in silk.)"})
		if host != "":
			out.append({"sp": "That one has fought real wars. You can see it in how she stands. She'd be worth ten of Aldric."})
		out.append_array(_honest("She"))
	elif lions_armed() and q("aub_lions") == "":
		out.append({"n": "The yard of raked sand is full of men now: hired swords, forty at least, in borrowed Aldane colours, drilling by the stables. Ysolde watches them from the steps with her arms folded."})
		out.append({"s": "ysolde", "t": "The Aldanes say it's for show. Forty swords, for a feast."})
		out.append({"s": "ysolde", "a": "quietly", "t": "I sit at their table. I hear them. On Founders' Night, when the five sit down, the Aldanes mean to stand up and accuse the Morvanes before the whole hill, and have their swords in the hall when they do it. Break them, and take the first seat. I said I'd stand with them."})
		out.append({"s": "ysolde", "t": "I'd rather it were true, what they say of the Morvanes. I'd rather not have drawn my sword for a seat at a table. Find me something true."})
		out.append(_fx("q:aub_lions=plot"))
		out.append({"n": "(The Aldanes mean to break House Morvane at the feast, by force, true or not. Ysolde stands with them, and has her doubts.)"})
		if host != "":
			out.append({"sp": "They'd tear the Morvanes down for a chair, and not one of them would open the door under the tower. They don't know what's there. Or they do, and want it."})
	else:
		out.append({"n": "Ysolde Marrin is in the yard again, cutting the air in slow, exact strokes." if not lions_armed() else "Ysolde Marrin stands on the steps above the Aldanes' hired swords, not watching them."})
		out.append({"s": "ysolde", "t": "Found anything rotten yet? Come back when you have." if FoundersNight.members("guests").is_empty() \
			else "Your chairs are kept. Silk, remember."})
	var opts := FoundersNight.aldane_options()
	if not opts.is_empty():
		opts.append({"t": "Walk on.", "silent": true, "after": []})
		out.append({"choice": "aldane", "options": opts})
	return out


const SHIP_FACTOR := {"name": "Master Quayle", "race": "Human",
	"look": {"skin": "#d8b094", "hair": "#6a5a4a", "cloth": "#2a3a5a", "legs": "#1e2436", "beard": true}}
const WHEEL_CLERK := {"name": "The Ferrants' clerk", "race": "Human",
	"look": {"skin": "#e0c8b0", "hair": "#4a4038", "cloth": "#4a3a2a", "legs": "#2a221c"}}
const ALMONER := {"name": "Almoner Wenna", "race": "Human",
	"look": {"skin": "#e0b898", "hair": "#c8a878", "cloth": "#6a6c70", "legs": "#3a3c40", "hood": true}}
const SERGEANT := {"name": "A watch sergeant", "race": "Human",
	"look": {"skin": "#c8a080", "hair": "#5a4a3a", "cloth": "#3a4458", "legs": "#22262e", "beard": true}}
const HOUSES := {"ship": "House Calder", "wheel": "House Ferrant", "sheaf": "House Hollin"}


## The gate of one of the other great houses (AubermontStreets.NOBLE says which).
static func noble_gate(house: String) -> Array:
	match house:
		"wheel": return _wheel()
		"sheaf": return _sheaf()
	return _shiphouse()


## Each speaker makes the same argument their own way (the reply's text for anyone not listed).
const SHIP_PRESS_LINES := {
	"joss": "A name, Quayle. Who paid for the Vigil? Somebody's coin bought that charter, and I want to know whose.",
	"maera": "Never mind what she carries. Who paid for her? Give me a name.",
	"ommuk": "Every ship has someone who pays for it, as every tree has a root. Whose silver is under the Vigil? Only a name.",
	"ithrae": "You carry, and you don't ask. But someone paid you. Whose name is on the Vigil's charter?",
	"tikkat": "Who paid for the Vigil? Just a name. I won't rob them. Probably. I'm asking for a friend.",
	"lisbet": "Just a name, sweet. Who paid for the Vigil? I won't tell a soul where I heard it.",
	"boddo": "Someone paid for the black ship. Boddo wants the name.",
	"skee": "Who paid for the black ship? Skee only wants a name. Names don't bite. Mostly.",
	"hal": "Who chartered the Vigil? A name. That's all I'm asking.",
	"aldric": "Come, Quayle, a charter is a document, and documents carry names. Whose is on the Vigil's?",
	"odo": "Whoever paid for that ship has a name. I'd like to know it before I'm burying what she brought.",
}


## The Calders: merchants. The black ship sails under their pennant; they carry and don't ask, and
## they smuggle with Sasska's people. That is what Quayle lies about.
## Whether the party knows three claws is Sasska's mark: Old Henne said so, or Wick named Sasska
## and the party has seen the mark by the drain on the hill.
static func claws_known() -> bool:
	return q("aub_henne") != "" or (q("aub_wick") != "" and q("aub_drain") != "")


static func _shiphouse() -> Array:
	var host := _host()
	var out: Array = [
		{"n": "A gate under a carved ship in full sail, its gilt nearly gone. In the drive a cart is being unloaded, bale after bale, and a man in a fur collar counts them in, ticking a list."},
	]
	if q("aub_shiphouse") == "":
		out.append({"s": "factor", "t": "Quayle, factor to House Calder. If you're selling, we're not buying. If you're buying, see the counting-house on the quay."})
		out.append({"s": host, "t": "The black ship at the west pier. She flies your pennant."})
		out.append({"s": "factor", "a": "without looking up", "t": "Chartered under our pennant, and paid for in advance. What she carries is her charterer's business. We carry: that's our oath, from the Founders down. We carry, and we don't ask."})
		if Game.has_insight() and host != "":
			out.append({"sp": "Deceitful, through and through. He's lying to us about something. Every word of it sits on top of something else."})
		out.append(_fx("q:aub_shiphouse=met"))
	else:
		out.append({"s": "factor", "t": "You again. Still not buying."})
	var opts: Array = []
	if q("aub_shiphouse") != "smuggles":
		opts.append({"t": "Look over the bales while he counts.", "silent": true,
			"try": LehanQuests.attempt("aub_ship_bales", "perception", Game.NORMAL),
			"pass": [{"n": "{who} drifts along the cart. Half the bales carry the Calders' stamp. The other half carry a mark in chalk, small, low down, where a porter's hand would rub it off: three claws."},
				{"s": "factor", "a": "following the look, and smiling with only his mouth", "t": "Wet cargo. Off the night boats. Every house on this hill has something it doesn't put in the roll."},
				_fx("q:aub_shiphouse=smuggles"), _fx("xp:%s" % LehanQuests.CHECK_XP),
				{"n": "(House Calder smuggles with Sasska's people: three claws is her mark. That's what Quayle lies about. Is it all?)" if claws_known()
					else "(House Calder smuggles: wet cargo off the night boats, marked with three claws. That's what Quayle lies about. Whose mark is that? Someone in the streets or on the docks might know.)"}],
			"fail": [{"n": "Bales. Wool, by the smell. Quayle watches you watch them."}]})
	if q("aub_ship_pressed") == "":
		opts.append({"t": "A name. Who paid for the Vigil?", "tip": "Press him: who chartered her?",
			"lines": SHIP_PRESS_LINES, "try": LehanQuests.attempt("aub_ship_press", "talk", Game.NORMAL),
			"pass": [{"s": "factor", "t": "A name on paper, and good coin, brought by a man in grey. I don't ask, and I don't say. If you want to know where her crates go, follow them; they don't go to us."},
				_fx("q:aub_ship_pressed=1"), _fx("heat:1")],
			"fail": [{"s": "factor", "a": "raising a hand to the guard", "t": "Good day. See them off the drive, Tam."}, _fx("heat:1")]})
	opts.append({"t": "Walk on.", "silent": true, "after": []})
	out.append({"choice": "shiphouse", "options": opts})
	return out


## Each speaker makes the same argument their own way (the reply's text for anyone not listed).
const WHEEL_CHAT_LINES := {
	"joss": "Busy days for you lot, with the feast coming. All that silver in and out. Must keep you on your toes.",
	"maera": "You look run off your feet. The feast, is it?",
	"ommuk": "A busy season. Feasts are like harvests: everyone works, and few rest. Are you tired, friend?",
	"ithrae": "You look as if you haven't slept. The feast, I suppose. It must be a great deal of work.",
	"tikkat": "Busy, busy, with the feast coming! All those letters of credit. I love a letter of credit. I've never had one.",
	"lisbet": "Busy days, love, with the feast coming? You look like you could use someone to talk to.",
	"boddo": "Feast soon. Much work. Boddo knows work.",
	"skee": "Busy days. Feast coming. Skee sees ink up to your elbow.",
	"hal": "Busy days, with the feast coming. You look like a man doing three men's work.",
	"aldric": "Busy days, I imagine, with the feast so close. The house must be counting every spoon.",
	"odo": "Busy days, with the feast coming. Busy for me after, usually.",
}


## The Ferrants: bankers, nearly ruined. They own the north road's toll and note everyone from Lehan
## (Lehan's council owes them); Aldric reads in their library. The feast is to seal a match.
static func _wheel() -> Array:
	var host := _host()
	var aldric := Game.party.any(func(c): return c.get("recruit", "") == "aldric")
	var out: Array = [
		{"n": "A gate under a carved wheel, and set into the wall beside it a little barred window with a ledger open on the sill. A clerk in brown sits behind it with ink to the wrist."},
	]
	if aldric:
		out.append({"s": "clerk", "t": "Master Thorne! The library has missed you. Are these friends of yours?"})
		out.append({"s": "aldric", "t": "Acquaintances. They're seeing the hill."})
		if host != "":
			out.append({"sp": "He reads for the Ferrants. Is that who sent him? Or only where he sits while he waits?"})
	if q("aub_wheel") == "":
		out.append({"s": "clerk", "t": "House Ferrant. Loans, letters of credit, the north road's toll. Names, and where from, if you please. The house notes all its visitors."})
		out.append({"choice": "wheel_names", "options": [
			{"t": "Give your names, and say you're from Lehan.", "silent": true, "say": host,
				"after": [{"s": host, "t": "We've come up from Lehan."},
					{"s": "clerk", "a": "writing", "t": "Lehan. Lehan's council has owed this house four hundred silver for six years. The house notes everyone from Lehan, at the bridge and here. It likes to know who might be carrying its money."},
					_fx("heat:1"),
					{"n": "(The Ferrants own the toll bridge. That's why the toll men ask about Lehan: a debt, not a secret. Or not only.)"}]},
			{"t": "Give names that aren't yours.", "silent": true, "say": host,
				"after": [{"n": "%s gives names that aren't theirs. The clerk writes them down without the least interest." % LehanQuests.host_first()}]},
		]})
		out.append(_fx("q:aub_wheel=met"))
		if Game.has_insight() and host != "":
			out.append({"sp": "He's afraid. All of him. Not of us: of the ledger."})
	if q("aub_wheel") != "ruined":
		out.append({"choice": "wheel", "options": [
			{"t": "Busy days, with the feast coming.", "tip": "Chat with him about the feast.",
				"lines": WHEEL_CHAT_LINES, "try": LehanQuests.attempt("aub_wheel_chat", "talk", Game.NORMAL),
				"pass": [{"s": "clerk", "a": "glancing behind him, then leaning to the bars", "t": "Busy? We've had three bailiffs at the back door this month. Between us: the house has lent half the hill its money and the other half has stopped paying. Founders' Night is to seal a match, the heir to an Aldane daughter. If it falls through, the wheel on our gate stops turning."},
					{"s": "clerk", "t": "So we note our visitors, and we smile at everybody, and we keep every shutter closed. You'd do the same."},
					_fx("q:aub_wheel=ruined"), _fx("xp:%s" % LehanQuests.CHECK_XP),
					{"n": "(House Ferrant is nearly ruined, and hiding it. The feast is to seal a marriage with the Aldanes.)"}],
				"fail": [{"s": "clerk", "t": "The house doesn't discuss the feast at the window. Good day."}]},
			{"t": "Walk on.", "silent": true, "after": []},
		]})
	else:
		out.append({"s": "clerk", "t": "Smile at everybody. That's the whole of the work this week."})
	return out


## Each speaker's way of asking about the grey (Ommuk and Odo are Pious: then she talks untried).
const SHEAF_GREY_LINES := {
	"joss": "That grey cloak. We've seen ones like it at night in the old town. Yours, or your house's?",
	"maera": "Your cloak. Grey, soft boots. We've seen the same at night in the old town. Who are they?",
	"ithrae": "Your cloak is grey. We've seen grey cloaks in the old town at night, and I don't think they all mean the same thing. What does yours mean?",
	"tikkat": "Nice cloak. Grey. We've seen a lot of grey cloaks in the old town at night, and I ran from most of them. Is yours a friendly grey?",
	"lisbet": "Lovely cloak, sweet. Grey's all the fashion in the old town after dark, I've noticed.",
	"boddo": "Grey cloak. Boddo saw grey cloaks at night, in the old town. Same?",
	"skee": "Grey cloak. Skee saw grey cloaks at night, in the old town. Skee hid. Is it the same grey?",
	"hal": "Your cloak. We've seen grey cloaks in the old town at night. I'd like to know if you're one of them.",
	"aldric": "A grey cloak. One sees them in the old town at night, these days. I confess I'm curious what they signify.",
}


## The Hollins: gentle, pious, bread for the poor; men in grey at night. They are the king's
## mourners, who think him wronged: the opposite of the sect, and maybe one day an ally. To say so
## to the other houses would be treason, so Wenna tells no stranger: a Hard Talk try (one try
## each), easier with a Pious companion, alms in the box, or the pilgrims' token (then Normal).
## Short of that, the party can piece it together from what she lets slip (aub_sheaf_h_bread,
## _h_grey, _h_crown; aub_sheaf_lore: the carving seen with Lore).
static func _sheaf() -> Array:
	if sheaf_shut() and q("aub_sheaf") != "mourners":
		var shut: Array = [{"n": "The Hollins' gate is shut and hung with grey cloth, and the bread line is gone. A notice on the post, in a fine hand: the house keeps its mourning, and receives no one until after Founders' Night."}]
		if q("aub_grey") != "":
			shut.append({"n": "(Grey cloth. Grey cloaks. The house has gone into grey.)"})
		return shut
	var out: Array = [
		{"n": "A gate under a carved sheaf of wheat, standing open. On the drive a woman in a grey cloak, hood back, hands out loaves to a line of the poor, a word for each."},
	]
	if q("aub_grey") != "":
		out.append({"n": "(A grey cloak, and soft boots. Like the Quiet's.)"})
	if q("aub_sheaf") == "":
		out.append({"s": "almoner", "t": "Wenna, almoner to House Hollin. If you're hungry, there's bread. If you're not, there's still bread; nobody's asked to prove it."})
		out.append_array(_honest("She"))
		out.append(_fx("q:aub_sheaf=met"))
	if q("aub_sheaf") != "mourners":
		out.append({"dyn": _sheaf_talk})
	else:
		out.append({"s": "almoner", "t": "Bread, if you want it. And a prayer, for the one who wore the crown, if you've one to spare."})
	return out


## What Wenna will talk about at the gate: built afresh each time it comes round, so what was
## asked is gone and what was learned counts.
static func _sheaf_talk() -> Dictionary:
	var host := _host()
	var again := {"dyn": _sheaf_talk}
	var told: Array = ([
			{"s": "almoner", "a": "after a long moment", "t": "Every year, the week before Founders' Night, the Hollins go into grey. The others drink to the broken crown. We pray for the man who wore it."},
			{"s": "almoner", "t": "My lord says he was wronged. That the Founders' oath was a lie our grandfathers were made to swear, to put a better face on what they did. So we kneel at the old stones, the ones from his time, and we don't tell the other houses. They'd call it treason."},
			{"s": "almoner", "a": "very low", "t": "So now my life is in your hands, as well as my bread. Please don't make me sorry."},
			{"n": "Through the open door behind her, for a moment: a little chapel, and above its altar a face carved in old grey stone, crowned. Rings of lines round it, like the shrine where the spirit woke."},
			_fx("q:aub_sheaf=mourners"), _fx("xp:%s" % LehanQuests.CHECK_XP),
			{"n": "(The Hollins mourn the old king in secret: their grey is mourning grey. Not the Quiet, then. Or not only.)"}]
			+ ([{"sp": "Someone mourns me. All this time, someone has been kneeling. I don't- give me a moment."},
				{"sp": "They'd want me back. As I was. I'm not sure that's a kindness to anyone."}] if host != "" else []))
	var shut_up: Array = [{"s": "almoner", "a": "her smile gone polite", "t": "We give bread. That is all we do at the gate."},
		{"n": "(She won't be pressed on it. Not by a stranger. Perhaps what she lets slip will say more.)"}, again]
	var pious := Game.party.any(func(c): return "Pious" in c.get("traits", []))
	var token := q("road_sheaf_token") != ""
	var bonus := (1 if pious else 0) + (1 if q("aub_sheaf_alms") != "" else 0)
	var why: Array = []
	if pious:
		why.append("+1, a Pious companion")
	if q("aub_sheaf_alms") != "":
		why.append("+1, alms in the box")
	var opts: Array = []
	if token:
		opts.append({"t": "Show her the pilgrims' token, the crown in a ring.", "silent": true, "say": host,
			"tip": "The pilgrims on the road said she would talk to whoever showed it. Talk, Normal.",
			"try": LehanQuests.attempt("aub_sheaf_token", "talk", Game.NORMAL, bonus, ", ".join(why)),
			"pass": [{"n": "{who} holds out the worn copper token. She looks at it a long time, and then at {who}."}] + told,
			"fail": [{"n": "{who} holds out the worn copper token, and fumbles what to say with it."},
				{"s": "almoner", "t": "Pilgrims leave all sorts of things at the gate. Thank you."}, {"n": "(She takes it for a trinket. Someone else might say it better.)"}, again]})
	opts.append({"t": "Your cloak. We've seen grey cloaks at night in the old town.", "tip": "Ask her about the grey. She won't tell a stranger: Talk, Hard.",
		"lines": SHEAF_GREY_LINES, "try": LehanQuests.attempt("aub_sheaf_grey", "talk", Game.HARD, bonus, ", ".join(why)),
		"pass": told, "fail": shut_up})
	if q("aub_sheaf_h_bread") == "" or q("aub_sheaf_h_grey") == "" or q("aub_sheaf_h_crown") == "":
		opts.append({"t": "Make small talk while she hands out the bread.", "silent": true, "after": [{"dyn": _sheaf_chat}]})
	if q("aub_sheaf_lore") == "":
		opts.append({"t": "Look past her, at the carving over the chapel door.", "silent": true,
			"tip": "Old carving; whoever knows old things (Lore, Normal) might read it.",
			"try": LehanQuests.attempt("aub_sheaf_carving", "lore", Game.NORMAL),
			"pass": [{"n": "{who} looks past her shoulder. Over a little door: a face in old grey stone, worn, with rings of lines round it. Shrine work, from the old king's own time. Nobody carves him now. Nobody is supposed to keep him."},
				_fx("q:aub_sheaf_lore=1"), {"n": "(The Hollins keep a carving of the old king over a chapel door.)"}, again],
			"fail": [{"n": "{who} looks past her shoulder: an old carving over a door, a face worn smooth. It could be anyone's."}, again]})
	if q("aub_sheaf_alms") == "" and Game.party_silver() >= 3:
		opts.append({"t": "Put some silver in the alms box (3 silver).", "silent": true, "say": host,
			"tip": "A gift for the bread line. She'll think better of you (+1 on Talk with her).", "after": [
				_fx("pay:3"), _fx("q:aub_sheaf_alms=1"),
				{"s": "almoner", "a": "warmly, for the first time", "t": "Thank you. The line's longer every year, and the house isn't as rich as it looks."}, again]})
	opts.append({"t": "Walk on.", "silent": true, "after": []})
	return {"choice": "sheaf", "options": opts}


## Small talk with Wenna at the bread line: what she lets slip, one thing at a time.
static func _sheaf_chat() -> Dictionary:
	var host := _host()
	var token := q("road_sheaf_token") != ""
	var again := {"dyn": _sheaf_chat}
	var opts: Array = []
	if q("aub_sheaf_h_bread") == "":
		opts.append({"t": "Who is all the bread for?", "silent": true, "say": host, "after": [
			{"s": host, "t": "Who is all the bread for? Every morning, the whole line?"},
			{"s": "almoner", "t": "For whoever's hungry."},
			{"s": "almoner", "a": "glancing up the hill, at the black tower, and away again", "t": "Once, long ago, a man was kept where nobody brought him bread. The house feeds the line so it can't happen twice. That's what my lord says."},
			_fx("q:aub_sheaf_h_bread=1"), {"n": "(A man kept where nobody fed him, long ago. Whom do the Hollins feed the poor for?)"}, again]})
	if q("aub_sheaf_h_grey") == "":
		opts.append({"t": "Why grey? The Hollin coats are green and gold.", "silent": true, "say": host, "after": [
			{"s": host, "t": "Why grey? Your house's coats are green and gold."},
			{"s": "almoner", "t": "Green and gold are for feasts. This is the week before one. Every house remembers something this week. We remember it in grey."},
			_fx("q:aub_sheaf_h_grey=1"), {"n": "(Their grey is for remembering someone, the week before Founders' Night. Not a feast colour; a mourning one?)"}, again]})
	if q("aub_sheaf_h_crown") == "":
		opts.append({"t": "Will you drink to the broken crown on Founders' Night, like the others?", "silent": true, "say": host, "after": [
			{"s": host, "t": "On Founders' Night, will the Hollins drink to the broken crown like the rest?"},
			{"s": "almoner", "t": "We'll raise a cup when we're told to. A cup raised isn't a heart."},
			{"n": "Without seeming to know she does it, she draws a small sign in the air: a ring, with a point at its top."},
			_fx("q:aub_sheaf_h_crown=1"),
			{"n": "(A crown in a ring: the sign on the pilgrims' token.)" if token else "(A ring with a point at its top, drawn in the air. A crown in a ring? A sign for someone crowned.)"}, again]})
	if opts.is_empty():
		return _sheaf_talk()
	opts.append({"t": "Enough small talk.", "silent": true, "after": [{"dyn": _sheaf_talk}]})
	return {"choice": "sheaf_chat", "options": opts}


static func _watchman() -> Array:
	var nisk := _of_race(Game.NISK)
	var out: Array = [
		{"s": "watchman", "t": "Business on the hill? Then go about it, and keep to the avenue. The houses don't like people in the lanes."},
	]
	if not nisk.is_empty():
		out.append({"s": "watchman", "a": "staring at %s" % _first(nisk), "t": "And that one stays where I can see it."})
	if q("aub_drain") != "":
		out.append({"s": "watchman", "t": "Rats in the drains up here, big as dogs. Don't go poking at the grates."})
	return out


# ---------------------------------------------------------------- the hill's square, lookouts and lanes

## Founders' Square, halfway up the hill: the fountain.
static func fountain() -> Array:
	var out: Array = [
		{"n": "A round basin under a stone column, water running into it from two lions' mouths. Coins glint on the bottom: copper, mostly, and one gold crown that nobody has dared to fish out."},
		{"n": "Round the rim, in letters worn nearly smooth: FIVE HANDS, ONE CITY."},
	]
	if days_left() <= 1:
		out.append({"n": "Tomorrow night, they say, somebody important will fall in. Somebody always does."})
	if _host() != "":
		out.append({"sp": "Five hands. There were six once, at the table. Nobody carves that."})
	return out


## The stands going up on the square for the Founders' procession.
static func stands() -> Array:
	var d := days_left()
	if d <= 3:
		return [{"n": "The stands are finished: three tiers of benches under red cloth and pennants, each section chalked with a house's mark. A ship, a wheel, a lion, a sheaf. No tower and key: none for the Morvanes."}]
	return [{"n": "Scaffolding, half planked, and a smell of fresh-cut pine. Chalk marks on the uprights share out the seats: a section for the ship, the wheel, the lion, the sheaf. None for the Morvanes."}]


## Master Tobbs, the joiner building the stands: gossip about who ordered what.
static func _joiner() -> Array:
	var d := days_left()
	var out: Array = [
		{"s": "joiner", "t": "Mind the planks. Tobbs, master joiner, and the stands for Founders' Night, and four days' work to do in two, as ever."
			if d > 3 else "Done, near enough. Tomorrow they hang the lanterns and I go home and sleep for a week."},
	]
	out.append({"choice": "joiner", "options": [
		{"t": "Ask whose seats are whose.", "silent": true, "after": [
			{"s": "joiner", "t": "The Calders pay on the nail. The Ferrants haven't paid for last year's yet, and want gilt on theirs. The Hollins asked for theirs plain, grey cloth. The Aldanes ordered seats for forty. Forty! For a family of six."},
			{"s": "joiner", "t": "And the Morvanes order nothing. They never come out on the night. They shut their gate and keep their own feast behind it, same as always."}]},
		{"t": "Ask about the hill.", "silent": true, "after": [
			{"s": "joiner", "t": "Swept every morning, watched every night. Keep to the steps. The lanes behind the houses are the gardeners', and the gardeners have dogs, and the dogs have opinions."}]},
		{"t": "Leave him to it.", "silent": true, "after": []},
	]})
	return out


## Fennick's Players, rehearsing on the square (met on the north road, or not).
static func _fennick() -> Array:
	var met := q("road_players")
	var out: Array = []
	match met:
		"told":
			out.append({"s": "fennick", "a": "flinging his arms wide", "t": "The historian! Come and see: we play it your way now, with his own keys. At rehearsal the whole square went quiet. One gentleman in grey got up and walked out. That's a notice, in my trade."})
		"paid", "clapped":
			out.append({"s": "fennick", "t": "Our audience from the north road! Front row on the night, I promised, and Fennick keeps his promises, mostly."})
		_:
			out.append({"n": "On a cart by the fountain four players in tin crowns are rehearsing a fat tyrant's downfall. The tyrant has a chicken."})
			out.append({"s": "fennick", "t": "Fennick's Players. The Tyrant's Fall, on Founders' Night, by leave of the five houses. Well. Four."})
	out.append({"choice": "fennick", "options": [
		{"t": "Ask who's paying for the play.", "silent": true, "after": [
			{"s": "fennick", "t": "That's the strange part. The Hollins sent a man in grey to pay us not to play it. Politely. Then the Aldanes heard, and paid us double to play it after all. Louder."},
			{"s": "fennick", "t": "I took both. I'm an artist, not a fool."}]},
		{"t": "Ask what the tyrant was really like.", "silent": true, "after": [
			{"s": "fennick", "t": "Who knows? Fat sells. Kind doesn't. Nobody ever paid a copper to watch a good king die."}]
			+ ([{"sp": "No. They paid in other coin."}] if _host() != "" else [])},
		{"t": "Leave them to their rehearsal.", "silent": true, "after": []},
	]})
	return out


## A lookout over the city: at the first turn of the road (`top` false), or at the very top.
static func lookout(top: bool) -> Array:
	var d := days_left()
	var out: Array = []
	if not top:
		out.append({"n": "A stone balustrade at the turn of the road, and below it the whole lower city: roofs stacked on roofs, smoke, spires, the river gate, the wet slate going down and down to the harbour."})
		out.append({"n": "From here the black ship is a splinter at the end of the long pier. Nobody seems to go near her."
			if d > 2 else "At the end of the long pier the black ship is low in the water now. Carts stand on the quay beside her, and a line of men carries crates along the pier."})
	else:
		out.append({"n": "The end of the avenue, and a balustrade over nothing: the whole city at your feet, four hills of roofs going down to the sea, the river a grey ribbon through them. The wind up here is clean."})
		out.append({"n": "Behind you, the Morvane tower. From here you can see what you can't from the street: there's a second, lower door at its foot, on the garden side, with no path leading to it."})
		if _host() != "":
			out.append({"sp": "They built the city on my bones and called it a view. Still. It is beautiful. I never saw it from up here. I never came up here at all."})
	return out


## Listening at a kitchen door in the garden lanes: what the servants say about their house.
static func listen(house: String) -> Array:
	var key := "aub_ear_" + house
	if q(key) != "":
		return [{"n": "The kitchen door is shut, and behind it only pots and a kettle."}]
	var heard: Dictionary = {
		"ship": [{"n": "Two porters, on a bench in the kitchen yard, with their boots off."},
			{"n": "\"Chalk comes off with spit. Master says if anyone asks, it's wool. It is wool.\" \"Mostly.\" \"Mostly.\""},
			{"n": "\"And the black one at the pier?\" \"Ours on paper. The charter's ours. The cargo's not, and we don't ask. Master says what we don't know can't hang us.\""},
			{"n": "(The Calders hold the black ship's charter, but not her cargo. Somebody else loads her.)"}],
		"wheel": [{"n": "A maid and the cook, peeling something."},
			{"n": "\"They've sold the plate and hired it back for the feast. Hired! Our own plate.\" \"If the Aldane match goes through we'll eat meat again. If it doesn't, we'll be eating the dog.\""},
			{"n": "\"And the Morvanes still owe us from the old lord's time, and nobody dares ask them for it.\""},
			{"n": "(The Ferrants are ruined, and everything rides on the match with the Aldanes.)"}],
		"sheaf": [{"n": "Through the door, a slow hymn, very soft, many voices: the one the pilgrims sang on the road. Then a woman's voice, low, close to the door."},
			{"n": "\"...grey cloaks at the old tower again last night. Not ours. Ours don't go near that tower. Ours never have.\""},
			{"n": "\"Then whose?\" \"Hush. Sing.\""},
			{"n": "(The Hollins' people wear grey. But other men in grey go to the old tower at night, and they're not the Hollins'.)"}],
		"lion": [{"n": "Through the yard wall, the clash of drill and a captain's voice over it."},
			{"n": "\"On the night, at the second bell: the doors, not the people. Nobody's hurt who stands aside. Her ladyship's orders, and she'll have the hide off any man who draws on a servant.\""},
			{"n": "\"Which doors, captain?\" \"You'll know when the bell goes.\""},
			{"n": "(The Aldanes mean to break in somewhere on Founders' Night, at the second bell.)"}],
	}
	var out: Array = [{"n": "A kitchen door in the garden wall, a lit window above it. Voices."}]
	out.append({"choice": "listen_" + house, "options": [
		{"t": "Listen at the door.", "silent": true, "try": LehanQuests.attempt("aub_listen_" + house, "stealth", Game.NORMAL),
			"pass": heard[house] + [_fx("q:%s=1" % key), _fx("xp:%s" % LehanQuests.CHECK_XP)],
			"fail": [{"n": "{who} leans close, and the door opens on a girl with a slop bucket, who screams."},
					{"n": "You're three gardens away before anyone comes out, but somebody saw faces."}, _fx("heat:1")]},
		{"t": "Leave it.", "silent": true, "after": []},
	]})
	return out


## Caught in the garden lanes by a gardener with a dog (once a day at most).
static func lane_caught() -> Array:
	var sneak := LehanQuests.best("stealth")
	var talker := LehanQuests.best("talk")
	var host := _host()
	var ok_s := Game.check(sneak, "stealth", Game.NORMAL)
	var ok_t := Game.check(talker, "talk", Game.NORMAL)
	return [
		_fx("q:aub_lane_day=%d" % Game.day),
		{"n": "A dog starts barking on the other side of a wall, and a gate opens: a gardener with a rake and a lantern, and the dog, straining at its rope."},
		{"s": "gardener", "t": "Here! These are the houses' gardens. Who let you in?"},
		{"choice": "lane", "options": [
			{"t": "Slip away over the wall.", "silent": true, "ok": ok_s, "checks": [LehanQuests.chk(sneak, "stealth", Game.NORMAL)],
				"after": [{"n": "Over the wall and down the next lane before he's done shouting. The dog is not pleased."}] if ok_s
					else [{"n": "%s goes over the wall and straight into a cold frame, with a crash of glass that wakes the whole hill." % _first(sneak)},
						{"s": "gardener", "a": "with the dog at your heels all the way", "t": "Out. Out, and don't come back. This is the houses' ground, not a road."},
						{"n": "(Marched to the gate and put out into the street.)"}, _fx("heat:1"), _fx("lane:out")]},
			{"t": "Say you're delivering for the feast, and lost.", "silent": true, "say": host, "ok": ok_t, "checks": [LehanQuests.chk(talker, "talk", Game.NORMAL)],
				"after": [{"s": host, "t": "Deliveries for the feast. We were told the back way. Nobody told us about the dog."},
					{"s": "gardener", "t": "Nobody ever does. Kitchen gates are the green ones. Go on, and keep off the beds."}] if ok_t
					else [{"s": host, "t": "Deliveries. For the feast."},
						{"s": "gardener", "t": "With no cart? Out you go, the way you came. I'll tell the watch, and they can deliver you."},
						{"n": "(Marched to the gate and put out into the street.)"}, _fx("heat:1"), _fx("lane:out")]},
		]},
	]


# ---------------------------------------------------------------- the docks

static func docks_arrival() -> Array:
	var out: Array = [
		{"n": "The steps come out onto a long quay, and the city opens at last: grey water, two piers on black piles, ships moored at them with their sails furled, and beyond the piers the sea itself, flat and pale, going on into the mist until you can't tell where it stops."},
		{"n": "Gulls scream over the fish crates. A lighthouse stands far out on a rock, its lamp burning in daylight. Everything smells of salt, tar and rot."},
	]
	if _host() != "":
		out.append({"sp": "The sea. That at least is where I left it. It doesn't build walls on you."})
	return out


## Wat Finney, a dockhand: the black ship's crates, and porters wanted for the night before Founders' Night.
static func _wat() -> Array:
	var host := _host()
	var out: Array = []
	if q("aub_crates") == "":
		out.append({"n": "A broad young man is coiling a hawser as thick as his arm, the way other men knit."})
		out.append({"s": "wat", "t": "Mind the rope. Wat Finney. If you're looking for work, there's none, unless you count her."})
		out.append({"n": "He nods at the black ship on the west pier."})
		out.append({"s": "wat", "t": "The Vigil. Flies the Calders' pennant, but no Calder captain ever set foot on her. Came in five nights ago, and they unloaded her in the dark, her own crew and men in grey, and nobody from the quay let near."})
		out.append({"s": "wat", "t": "Long crates. Heavy as coffins, and cold, cold right through, like they'd been packed in snow. I put my hand on one and it ached for an hour."})
		out.append({"s": "wat", "t": "They're still in her hold. The night before Founders' Night they go up the hill by the cart road, into one of the great houses' back yards. Which one, the mate won't say till the night. And for that they want porters off the quay: strong backs, short memories. The mate's taking names on board."})
		if host != "":
			out.append({"sp": "Cold, right through. Like the stone at the shrine where I woke."})
		out.append(_fx("q:aub_crates=heard"))
		out.append({"n": "(The black ship's crates go up the hill the night before Founders' Night, carried by porters hired off the quay. Into which house, only the night will tell. A way in, as a porter.)"})
	elif days_left() == 0 and q("aub_porters") == "":
		out.append({"s": "wat", "a": "low", "t": "They went up last night. I watched the carts from the top of the steps. Up the cart road, past the Calders' yard without stopping, past the Hollins', and in at the back of the black house. The Morvanes'. Make of it what you like."})
		out.append(_fx("q:aub_crates=morvane"))
	elif porters_full():
		out.append({"s": "wat", "t": "The mate's done hiring. Full up, he says, and all of them men he knows."})
	else:
		out.append({"s": "wat", "t": "The mate's on the Vigil if you want your name down. Rather you than me."})
	return out


## Grell Hobbe, the warehouse foreman: something wet in his warehouse at night.
static func _grell() -> Array:
	var host := _host()
	var out: Array = []
	var st := q("aub_thing")
	if st == "":
		out.append({"n": "A bald man with forearms like hams stands in front of the chained warehouse with his arms folded, as if daring it to open."})
		out.append({"s": "grell", "t": "Grell Hobbe. That's my warehouse, and I can't use it. Ten nights now."})
		out.append({"s": "grell", "t": "Something's in there. It comes at night. First it was the salt fish, barrels torn open and eaten, bones and all. Then the watchman's dog. Davey went in after it with a lamp and a gaff, and came out with a bite in his leg like a pike's, if a pike were the size of a man. He's had the fever since."})
		out.append({"s": "grell", "t": "The lads call it the sea monster. I call it bad for business. It smells of the deep, and of something else, like an opened grave."})
		out.append({"s": "grell", "t": "There's an old sewer grating at the back, in the floor. Nobody's lifted it since my grandfather's time. We found it pushed up. From below."})
		if host != "":
			out.append({"sp": "Old water, and an opened grave. I know that smell from somewhere. I don't want to know where."})
		out.append({"s": "grell", "t": "Thirty silver to whoever kills it, or drives it back where it came from. I'll throw in the key."})
		out.append({"choice": "grell", "options": [
			{"t": "Take the job.", "silent": true, "say": host,
				"after": [{"s": host, "t": "We'll deal with it."},
					{"s": "grell", "a": "handing over a key on a loop of tarred string", "t": "Go in after dark; that's when it stirs. And if it's bigger than you, run. I'd rather lose the fish."},
					_fx("q:aub_thing=taken"),
					{"n": "(Grell's warehouse: kill or drive off whatever comes up from the old sewer at night. Thirty silver.)"}]},
			{"t": "Not now.", "silent": true, "after": [{"s": "grell", "t": "Nobody wants it. Can't think why."}]},
		]})
	elif st == "taken":
		out.append({"s": "grell", "t": "Well? Is it dead? No? Then the key's still in your pocket and my fish are still in its belly."})
	elif st == "cleared":
		var end := q("aub_end")
		match end:
			"seal":
				out.append({"s": host, "t": "There was a breach in an old wall down there. It's walled up again. Nothing will come up into your warehouse."})
				out.append({"s": "grell", "a": "sniffing at you", "t": "Walled up. And what was behind it? ...No. Don't tell me. I don't want to know what my fish have been feeding."})
			"fight":
				out.append({"s": host, "t": "It's dead. It and the rest of them. There were more, down in the old drains."})
				out.append({"s": "grell", "t": "More. Of course there were more. Well, dead's dead, if dead stays dead."})
			_:
				out.append({"s": host, "t": "They've gone out with the tide. They won't come back."})
				out.append({"s": "grell", "t": "Out with the tide? That's a sailor's way of saying it. ...Funny thing. Last night the old drains breathed. Every grating on the quay, a long cold breath of clean sea air, and a sound under it like a lot of people sighing. The lads swore it was singing."})
		out.append({"s": "grell", "a": "counting coins into a hand", "t": "Thirty silver, as promised. I'll have the grating bolted all the same."})
		out.append(_fx("silver:30"))
		out.append(_fx("q:aub_thing=done"))
		out.append(_fx("xp:%s" % LehanQuests.DONE_XP))
		out.append({"n": "(Grell's warehouse is safe again. You get 30 silver.)"})
		if end == "rest" and host != "":
			out.append({"sp": "Thirty silver. For them. It's a good thing he doesn't know."})
	elif st == "done":
		out.append({"s": "grell", "t": "Back in business, thanks to you. If you ever need a warehouse, mine's quiet now."})
	else:
		out.append({"s": "grell", "t": "Down the grating, was it? Then I'll have the grating bolted when you're done. If you're done."})
	return out


## Old Henne at the end of the east pier: the old folk of the mudflats, and Sasska's people.
static func _henne() -> Array:
	var host := _host()
	var out: Array = []
	if q("aub_henne") == "":
		out.append({"n": "At the very end of the pier an old woman sits on an upturned bucket with a hand-line in the water, her back to the city."})
		out.append({"s": "henne", "t": "Sixty years I've fished off this pier, and I've never once caught anything worth eating. Sit, if you like. Henne. Old Henne, they say, as if there were a young one."})
		out.append({"s": "henne", "t": "You want a story? Everyone who walks out this far wants a story. All right. Before the city, before the Founders and their houses, there were folk out on the mudflats where the harbour is now. Fisherfolk, in houses on stilts. The Tidefolk, my gran called them. Webbed hands, she said, but she said a lot of things."})
		out.append({"s": "henne", "t": "And one night, when the old king was angry, the sea stood up and came in over the flats, and in the morning there was nothing. Not a stilt."})
		out.append({"s": "henne", "a": "jerking the line", "t": "Some say they went under, into the old drains, where the city is now, and hid. Some say worse. And now Grell's got something in his warehouse that eats salt fish. Make of it what you like."})
		if host != "":
			out.append({"sp": "When the old king was angry. I don't- I don't remember being angry. I don't want to remember."})
		out.append({"s": "henne", "t": "And if you're looking for Sasska, you're not, because nobody is. But her lot come and go under the wharves at low tide, where the drains open on the water. You'll see her claw marks on the piles, if you look."})
		out.append(_fx("q:aub_henne=told"))
		out.append({"n": "(The Tidefolk of the mudflats, drowned in one night \"when the old king was angry\". And Sasska's smugglers use the drains that open under the wharves.)"})
		if q("aub_shiphouse") == "smuggles":
			out.append({"n": "(Claw marks: three claws, like the chalk on House Calder's bales. The Calders smuggle with Sasska's people.)"})
	else:
		out.append({"s": "henne", "t": "Still nothing biting. There never is. Mind the planks on your way back."})
	return out


## The Patient Gull, a merchant ship from the south: what her crew saw of the black ship.
static func ship() -> Array:
	var out: Array = [
		{"n": "A broad, shabby merchantman from the south, the Patient Gull, her decks heaped with bales. A sailor sits on the rail mending a sail, a needle as long as a finger going in and out."},
		{"s": "sailor", "t": "The Vigil? Aye, we watched her come in. Funny thing: she didn't come from any port. She came up out of the south, off the marsh coast, where there's nothing but reeds and frogs and the old drowned temples."},
		{"s": "sailor", "t": "Lay off that coast two days with her boats going in and out. Digging, the cook said. Who digs in a marsh?"},
		{"s": "sailor", "t": "And she flies the Calders' pennant, but I've sailed with Calder crews, and that's no Calder crew. Grey men don't haul rope."},
	]
	if _host() != "":
		out.append({"sp": "The marsh. Oggal, the temple, the broken ward. They were there before us, and they went on looking after we'd gone."})
	return out


## Each speaker makes the same argument their own way (the reply's text for anyone not listed).
const PORTERS_ASK_LINES := {
	"joss": "Heard you need strong backs for a night's carrying. You're looking at the strongest on the quay. Name the pay.",
	"maera": "Word is you want porters for a night's work. We can carry. We don't drop things.",
	"ommuk": "We hear you need backs for a night's carrying. A Thuug's back is made for carrying. Slow, but it does not drop things.",
	"ithrae": "We heard you're looking for porters for a night. We can carry, and we don't need lights.",
	"tikkat": "Heard you want strong backs! Mine's small, but it's very cheap. And I don't steal. Not on piers.",
	"lisbet": "Heard you need strong backs for a night, love. Mine's not much, but the rest of this lot are proper mules.",
	"boddo": "Boddo carries. Boxes, barrels, anything. One night. Any crates.",
	"skee": "Skee hears you want backs for carrying. Skee's back is small, but Skee carries quiet.",
	"hal": "We hear you want strong backs for a night's carrying. I've hauled ore out of the mines. Crates are nothing.",
	"aldric": "I'm told you want strong backs for a night's carrying. These are strong. I can keep a tally, if you like.",
	"odo": "Heard you need strong backs for a night. I carry the dead all week. Crates don't complain.",
}


## The black ship: the mate takes porters' names; watching her shows what the crates hold.
static func black_ship() -> Array:
	var host := _host()
	var known := q("aub_aldric_told") != ""
	var diff := Game.HARD if known else Game.NORMAL
	var nisk := _of_race(Game.NISK)
	var out: Array = [
		{"n": "A black ship, black from waterline to rail, with no figurehead and her name painted out. A man in grey stands on her deck doing nothing, the way they do. At the foot of the gangplank the mate, a squat man with a slate, watches the quay."},
	]
	var opts: Array = []
	if q("aub_porters") == "" and q("aub_crates") != "" and porters_full():
		out.append({"s": "mate", "t": "Porters? Full up. Off my pier."})
	elif q("aub_porters") == "" and q("aub_crates") != "":
		opts.append({"t": "We hear you want strong backs for a night's carrying.", "tip": "Ask the mate for porters' work the night before the feast.",
			"lines": PORTERS_ASK_LINES, "try": LehanQuests.attempt("aub_porters_ask", "talk", diff, 0, ""),
			"pass": [{"s": "mate", "a": "looking each of you up and down", "t": "Could be. No questions, no lights, no dropping anything. Half a silver each, and a meal after. Names?"},
				{"n": "%s gives names that aren't theirs. The mate chalks them on his slate." % LehanQuests.host_first()},
				_fx("q:aub_porters=signed"), _fx("xp:%s" % LehanQuests.CHECK_XP),
				{"n": "(Porters for the night before Founders' Night, carrying the black ship's crates up the hill, to whichever house they're for. Up to four names. Who?)"},
				{"dyn": FoundersNight.pick.bind("porters", "Who carries the crates up the hill?", [{"s": "mate", "t": "Night before the feast, here, at dark. Don't be late."}])}],
			"fail": [{"s": "mate", "a": "glancing up at the man in grey", "t": "Not yours. We've had your faces described to us. Off the pier."}, _fx("heat:1")] if known
				else [{"s": "mate", "t": "Full up. Try the fish market."},
					{"n": "(Another tongue might do better.)"}]})
	if q("aub_porters") != "" and FoundersNight.members("porters").size() < FoundersNight.LIMIT.porters \
			and days_left() >= 1 and not FoundersNight._free("porters").is_empty():
		opts.append({"t": "Put more names on the mate's slate.", "silent": true, "after": [
			{"dyn": FoundersNight.pick.bind("porters", "Who carries the crates up the hill?", [])}]})
	if not nisk.is_empty() and q("aub_porters") == "":
		out.append({"s": "mate", "a": "pointing at %s with his chalk" % _first(nisk), "t": "And no Nisk on my pier. They steal anything not nailed down, and some things that are."})
	if q("aub_ship") == "":
		opts.append({"t": "Wait on the pier and watch them work.", "silent": true,
			"try": LehanQuests.attempt("aub_ship_watch", "perception", Game.NORMAL),
			"pass": [{"n": "Toward evening they swing a crate up out of the hold to check its lashings. It knocks against the rail, and a slat splits."},
				{"n": "{who} sees what's inside before the grey man throws a sail over it: a block of old grey stone, carved and weathered, the same kind of stone as the roadside shrine where the spirit woke. Rings of lines, and a socket where something used to sit."},
				_fx("q:aub_ship=seen"), _fx("xp:%s" % LehanQuests.CHECK_XP),
				{"n": "(The black ship's crates hold shrine stones, carved like the roadside shrine. Someone on the hill is pulling down the old shrines and bringing them home.)"}]
				+ ([{"sp": "Shrines. Mine. Somebody finds them and pulls them down and carries them home, and locks them behind iron. Every piece of me they find."}] if host != "" else []),
			"fail": [{"n": "You watch for an hour. Crates go nowhere, the grey man goes nowhere, and the mate starts watching you back."},
				_fx("heat:1"), {"n": "(Someone else may watch another time.)"}]})
	opts.append({"t": "Walk on.", "silent": true, "after": []})
	out.append({"choice": "black_ship", "options": opts})
	return out


## Grell's warehouse door: chained; with his key, whatever is inside goes back down into the sewer.
static func warehouse() -> Array:
	var host := _host()
	var out: Array = [
		{"n": "A pair of great doors, black with tar, a chain through the handles and a padlock as big as a fist. Under the doors the planks are wet, and a smear of something grey-green runs in under them, as if something had been dragged. Or had dragged itself."},
	]
	var st := q("aub_thing")
	if st == "":
		out.append({"n": "(Grell Hobbe, the foreman on the quay, has the key.)"})
		return out
	if st != "taken":
		if st == "done":
			out.append({"n": "Inside, Grell's men are stacking barrels again. At the back, the old grating, back in its place." if q("aub_end") == "seal"
				else "Inside, Grell's men are stacking barrels again. At the back the old grating; the air that comes up through it smells only of the sea now."})
		else:
			out.append({"n": "Inside, the broken grating at the back, and the dark below it. Whatever it was went down there."})
		out.append({"choice": "warehouse", "options": [
			{"t": "Climb down the grating.", "silent": true, "after": [_fx("enter:drains")]},
			{"t": "Not now.", "silent": true, "after": []},
		]})
		return out
	out.append({"choice": "warehouse", "options": [
		{"t": "Unlock the chain and go in.", "silent": true,
			"after": [{"n": "The chain rattles free. Inside it's dark and cold, rows of barrels going back into shadow, and a smell of brine and rot strong enough to taste."},
				{"fx": "cutout:fishman", "wait": 0.3},
				{"n": "Far at the back something moves among the barrels: tall, stooped, wet, with a gleam of scales where the lantern touches it. It's gone before the light reaches it, and a moment later comes a splash, far below."},
				{"n": "At the back of the warehouse the old sewer grating lies pushed aside. Cold air breathes up out of the hole, and the dark down there drips and echoes."},
				_fx("q:aub_thing=trail")]
				+ ([{"sp": "Scales. Did you see? It wasn't an animal. It stood like a man."}] if host != "" else [])
				+ [{"n": "(Whatever it is lives down in the old sewers under the docks. To finish Grell's job you'll have to go down after it.)"},
					{"choice": "down", "options": [
						{"t": "Climb down after it.", "silent": true, "after": [_fx("enter:drains")]},
						{"t": "Not yet.", "silent": true, "after": []},
					]}]},
		{"t": "Not yet.", "silent": true, "after": []},
	]})
	return out
