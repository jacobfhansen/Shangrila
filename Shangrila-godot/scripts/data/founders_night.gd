class_name FoundersNight
extends RefCounted
## Founders' Night (step 6, up to the iron door; see "Founders' Night: the ways in" in IDEAS.md).
## This year House Morvane hosts the Founders' table. The party splits across the ways in, each
## with its own limits, and meets at the iron door under the old tower:
##   choir    two hooded voices (Humans or Aeldroe), Sister Amsel's; an audition (Talk or Lore,
##            one try each), then two evenings of practice at dusk, a day of the countdown each;
##            everyone in training practises together, so two singers cost no more than one
##   guests   two chairs at the Aldanes' end of the table, once Ysolde hears something true
##   porters  up to four (no Nisk), carrying the black ship's crates in the night before
##   swords   any number, signed on with the Aldanes' captain once they arm (the Lion token helps)
##   below    Sasska's drains to the grating under the tower cellar: not open yet
## Bett's midnight (the guards at their cider) helps whichever way they came.
## Story: Game.story.feast = {"places": {name: route}, "practice": {name: evenings}};
## quest values aub_night ("door": played up to the iron door), aub_choir_used (for Amsel, later).

const ROUTES := ["choir", "guests", "porters", "swords", "below"]
const NAMES := {"choir": "The temple choir", "guests": "Ysolde's guests", "porters": "Porters for the Vigil",
	"swords": "The Aldanes' hired swords", "below": "Below, by Sasska's drains"}
const LIMIT := {"choir": 2, "guests": 2, "porters": 4, "swords": 6, "below": 6}
const PRACTICE := 2   # evenings of practice before a voice is taken on


static func q(k: String) -> String:
	return LehanQuests.get_q(k)


static func _fx(fx: String) -> Dictionary:
	return {"fx": fx, "wait": 0.1}


static func _first(c: Dictionary) -> String:
	return c.name.split(" ")[0]


static func _and(names: Array) -> String:
	if names.size() < 2:
		return "".join(names)
	return ", ".join(names.slice(0, -1)) + " and " + str(names[-1])


## "two evenings to go", "one evening to go".
static func _to_go(n: int) -> String:
	return "one evening to go" if n == 1 else "%s evenings to go" % (["no", "one", "two", "three"][n] if n < 4 else str(n))


static func _cap(t: String) -> String:
	return t.left(1).to_upper() + t.substr(1)


static func feast() -> Dictionary:
	if not Game.story.has("feast"):
		Game.story["feast"] = {"places": {}, "practice": {}}
	return Game.story.feast


## The way in a character has a place by ("" for none). Only those in the party count.
static func route_of(c: Dictionary) -> String:
	return feast().places.get(c.name, "")


## Who in the party has a place by a way in.
static func members(route: String) -> Array:
	return Game.party.filter(func(c): return route_of(c) == route)


static func placed() -> Array:
	return Game.party.filter(func(c): return route_of(c) != "")


## Whether the party has heard of a way in.
static func found(route: String) -> bool:
	match route:
		"choir": return q("aub_singers") != ""
		"guests": return q("aub_invite") != ""
		"porters": return q("aub_crates") != ""
		"swords": return q("aub_lions") != "" or q("road_lion_token") != ""
		"below": return q("aub_drain") != "" or q("aub_henne") != ""
	return false


## Scene effects: feast:ROUTE:NAME (a place), trial:NAME (taken on to practise), practice (an
## evening at the temple for everyone in training: a day goes by, and after PRACTICE evenings
## each voice is taken on).
static func apply(fx: String) -> String:
	if fx.begins_with("feast:"):
		var p := fx.split(":")
		feast().places[p[2]] = p[1]
		return ""
	if fx.begins_with("trial:"):
		feast().practice[fx.substr(6)] = 0
		return ""
	if fx == "practice":
		var lines := Game.pass_days(1)
		for nm in feast().practice.keys():
			var n: int = int(feast().practice[nm]) + 1
			feast().practice[nm] = n
			if n >= PRACTICE:
				feast().places[nm] = "choir"
				feast().practice.erase(nm)
				lines.append("(%s has a place in the choir: a hooded voice at the Morvanes' table on Founders' Night.)" % str(nm).split(" ")[0])
		return "\n".join(lines)
	return ""


# ---------------------------------------------------------------- the quest log

## Lines for the quest log's Aubermont page: the ways in found so far, and who has a place.
static func summary() -> Array:
	var out: Array = []
	if AubermontData.missed():
		out.append("[b][color=#e8c46a]Founders' Night has passed[/color][/b]")
		out.append("[color=#a89878]The feast went by without you. House Morvane is shut and its guard doubled, and the hill watches strangers. The iron door under the old tower is still there, but the easy ways in are gone:[/color]")
		out.append("[color=#e8c46a]Below, by Sasska's drains[/color]: [color=#a89878]to the old grating under the tower cellar. Not open yet: Below is still to come.[/color]")
		out.append("[color=#e8c46a]A break-in by night[/color]: [color=#a89878]still to come.[/color]")
		out.append("[color=#e8c46a]A friend on the hill[/color]: [color=#a89878]a house that would let you in (Ysolde, or the Hollins). Still to come.[/color]")
		out.append("")
		return out
	var any := false
	for r in ROUTES:
		if not found(r):
			continue
		if not any:
			out.append("[b][color=#e8c46a]Founders' Night: places at the feast[/color][/b]")
			out.append("[color=#a89878]This year House Morvane hosts the Founders' table. Whoever has a place goes in by that way; the rest wait at the Lamplighter.[/color]")
			any = true
		var who: Array = members(r).map(func(c): return _first(c))
		var line := "[color=#e8c46a]%s[/color] (%s): " % [NAMES[r], _limit_words(r)]
		if not who.is_empty():
			line += "[color=#9fd08a]%s[/color]" % _and(who)
			if r == "choir":
				line += "."
		else:
			line += "[color=#a89878]nobody yet.[/color]"
		var how := _how(r)
		if how != "":
			line += " [color=#a89878]%s[/color]" % how
		out.append(line)
	if q("aub_servants") != "":
		out.append("[color=#e8c46a]Bett's midnight[/color]: [color=#a89878]the guards drink their cider in the kitchen at midnight. The servants' gate is unwatched for a while, whichever way you came.[/color]")
	if any:
		out.append("")
	return out


## For the quest log's pinned list: each in the party as [first name, short way in ("" for
## none), practising]. Empty when there's nothing to show (no way in found, or the night is over).
const SHORT := {"choir": "choir", "guests": "guest", "porters": "porter", "swords": "sword", "below": "Below"}


static func roster() -> Array:
	if q("aub_night") != "" or AubermontData.passed() or not ROUTES.any(func(r): return found(r)):
		return []
	return Game.party.map(func(c):
		var r := route_of(c)
		return [_first(c), SHORT.get(r, ""), feast().practice.has(c.name)])


static func _limit_words(r: String) -> String:
	match r:
		"choir": return "two hooded voices, Humans or Aeldroe"
		"guests": return "two chairs"
		"porters": return "up to four, the night before; no Nisk"
		"swords": return "anyone"
		"below": return "anyone"
	return ""


## What to do next for a way in ("" if nothing is left to do).
static func _how(r: String) -> String:
	match r:
		"choir":
			var trial: Array = []
			for nm in feast().practice:
				trial.append("%s, %s" % [str(nm).split(" ")[0], _to_go(PRACTICE - int(feast().practice[nm]))])
			if not trial.is_empty():
				return "Practising: %s. Sister Amsel's choir practises at dusk, everyone together." % _and(trial)
			if members(r).size() < LIMIT.choir:
				return "Offer a voice to Sister Amsel at the Temple of the Hours: an audition, then %d evenings' practice at dusk (both voices together)." % PRACTICE
		"guests":
			if members(r).is_empty():
				return "Bring Ysolde something true about the Morvanes." if q("aub_ysolde") != "" else ""
		"porters":
			if q("aub_porters") == "":
				return "Ask the Vigil's mate on the docks, before the last two days." if q("aub_crates") != "" else ""
		"swords":
			if members(r).is_empty():
				return "The Aldanes' captain takes on swords at their gate once they arm." if not AubermontData.lions_armed() \
					else "Sign on with the Aldanes' captain at their gate."
		"below":
			return "Not open yet: Below is still to come."
	return ""


# ---------------------------------------------------------------- choosing who

## Who may still be given a place by a way in: in the party, not placed by another way.
static func _free(r: String) -> Array:
	return Game.party.filter(func(c):
		if route_of(c) != "" or feast().practice.has(c.name):
			return false
		if r == "choir":
			return c.race == Game.HUMAN or c.race == Game.AELDROE
		if r == "porters":
			return c.race != Game.NISK
		return true)


## A choice of who goes by a way in, one at a time, up to its limit, then `done` (steps).
static func pick(r: String, prompt: String, done: Array) -> Dictionary:
	var left: int = LIMIT[r] - members(r).size()
	var opts: Array = []
	if left > 0:
		for c in _free(r):
			var k := LehanQuests.key_of(c)
			var o := {"t": c.name, "bb": c.name, "silent": true, "after": [_fx("feast:%s:%s" % [r, c.name]), {"dyn": pick.bind(r, prompt, done)}]}
			if k != "":
				o["portrait"] = k
			opts.append(o)
	if opts.is_empty():
		return {"choice": "feast_pick", "options": [{"t": "That's everyone.", "silent": true, "after": done}],
			"prompt": "%s: %s" % [NAMES[r], _and(members(r).map(func(c): return _first(c)))]}
	opts.append({"t": "That's everyone." if not members(r).is_empty() else "Nobody, after all.", "silent": true, "after": done})
	return {"choice": "feast_pick", "options": opts, "prompt": "%s (%d more at most)" % [prompt, left]}


# ---------------------------------------------------------------- the choir

## Sister Amsel's offer, in the temple: a voice for the choir. Built afresh each time it comes round.
static func choir() -> Dictionary:
	var opts: Array = []
	var days := AubermontData.days_left()
	var taken: int = members("choir").size() + feast().practice.size()
	var training: Array = []
	for nm in feast().practice:
		if not _char(nm).is_empty():
			training.append("%s, %s" % [str(nm).split(" ")[0], _to_go(PRACTICE - int(feast().practice[nm]))])
	if not training.is_empty() and days >= 1:
		var who: Array = feast().practice.keys().filter(func(nm): return not _char(nm).is_empty()).map(func(nm): return str(nm).split(" ")[0])
		opts.append({"t": "Stay for practice at dusk (%s). A day goes by." % "; ".join(training), "silent": true, "after": [
			{"n": "The choir practises in the cold of the nave as the light goes: twelve hooded shapes, and %s among them, learning the old Founders' hymns by heart." % _and(who)},
			_fx("practice"), {"dyn": choir}]})
	if taken < LIMIT.choir and days >= PRACTICE and not _singers().is_empty():
		opts.append({"t": "Offer a voice for the choir.", "silent": true, "after": [{"dyn": _choir_who}]})
	if taken < LIMIT.choir and days >= PRACTICE and _singers().is_empty() and not _free("choir").is_empty():
		opts.append({"t": "Would you hear us sing again?", "silent": true, "after": [
			{"s": "amsel", "a": "gently", "t": "I've heard you all. Not this year, unless something changes in you. Come back if it does."},
			{"n": "(Everyone who could sing has had their audition. Whoever grows in Talk or Lore may try again.)"}]})
	if taken < LIMIT.choir and days < PRACTICE and days >= 1:
		opts.append({"t": "Is there still room in the choir?", "silent": true, "after": [
			{"s": "amsel", "t": "Not with so little time. Nobody learns the Founders' hymns in an evening."}, {"dyn": choir}]})
	opts.append({"t": "That's all, Sister.", "silent": true, "after": []})
	return {"choice": "choir", "options": opts}


## Who may still sing for Sister Amsel: free for the choir, with a try left at Talk or at Lore.
static func _singers() -> Array:
	return _free("choir").filter(func(c):
		return LehanQuests.can_try(LehanQuests.attempt("aub_choir_talk", "talk", Game.NORMAL), c) \
			or LehanQuests.can_try(LehanQuests.attempt("aub_choir_lore", "lore", Game.NORMAL), c))


static func _choir_who() -> Dictionary:
	var opts: Array = []
	for c in _singers():
		var k := LehanQuests.key_of(c)
		var o := {"t": c.name, "bb": c.name, "silent": true, "after": [{"dyn": _audition.bind(c.name)}]}
		if k != "":
			o["portrait"] = k
		opts.append(o)
	opts.append({"t": "Nobody, after all.", "silent": true, "after": [{"dyn": choir}]})
	return {"choice": "choir_who", "options": opts, "prompt": "Who sings? (A hood hides a Human or an Aeldroe)"}


## The audition: Sister Amsel hears the voice. Talk for presence, or Lore for the old hymns.
static func _audition(nm: String) -> Dictionary:
	var c := _char(nm)
	var k := LehanQuests.key_of(c)
	var only: Array = [k] if k != "" else []
	var passed: Array = [{"s": "amsel", "a": "after a long moment", "t": "Yes. Yes, that will do. Come at dusk, and keep coming. Two evenings, and you'll know the hymns well enough not to shame me."},
		_fx("trial:" + nm), {"n": "(%s is taken on to practise: two evenings at dusk, with whoever else is in training, and the place in the choir is kept.)" % _first(c)},
		{"dyn": choir}]
	var failed: Array = [{"s": "amsel", "a": "kindly", "t": "Not this year, I think. The Founders' hymns are hard, and the Morvanes have good ears."},
		{"dyn": choir}]
	return {"choice": "audition", "options": [
		{"t": "Sing out, and hold the room (Talk).", "silent": true, "tip": "Presence carries a voice: Talk, Normal. One try each.",
			"try": LehanQuests.attempt("aub_choir_talk", "talk", Game.NORMAL, 0, "", false, only),
			"pass": [{"n": "{who} stands in the nave and sings, and the candle flames lean toward the voice."}] + passed,
			"fail": [{"n": "{who} sings. The voice goes thin in all that height, and cracks on the high note."}] + failed},
		{"t": "Sing the old Founders' hymn, every verse (Lore).", "silent": true, "tip": "Knowing the old hymns: Lore, Normal. One try each.",
			"try": LehanQuests.attempt("aub_choir_lore", "lore", Game.NORMAL, 0, "", false, only),
			"pass": [{"n": "{who} sings the old hymn, the long one, every verse, even the one nobody sings any more."}] + passed,
			"fail": [{"n": "{who} starts well, loses the third verse, and makes up the fourth."}] + failed},
		{"t": "Not after all.", "silent": true, "after": [{"dyn": choir}]},
	], "prompt": "%s sings for Sister Amsel" % _first(c)}


static func _char(nm: String) -> Dictionary:
	for c in Game.party:
		if c.name == nm:
			return c
	return {}


# ---------------------------------------------------------------- Ysolde's guests, the swords

## Something true about the Morvanes the party can tell Ysolde (an empty list: nothing yet).
static func truths() -> Array:
	var t: Array = []
	if q("aub_chain") != "":
		t.append("the steward wears a ward-stone cut from the old king's own wards, on a chain, for a key")
	if q("aub_ship") != "":
		t.append("the black ship's crates hold old shrine stones, pulled down and brought home")
	if q("aub_vault") != "":
		t.append("under an old tower there's an iron door with no keyhole, and something behind it whispers")
	return t


## At the Aldanes' gate: telling Ysolde something true (her two chairs), and, once the Aldanes
## arm, signing on with their captain. Steps to add to her scene ([] if nothing to offer).
static func aldane_options() -> Array:
	var host: String = Game.story.get("host", "")
	var opts: Array = []
	if members("guests").is_empty() and q("aub_ysolde") != "" and not truths().is_empty():
		var said := truths()
		opts.append({"t": "Tell her something true about the Morvanes.", "silent": true, "say": host, "after": [
			{"s": host, "t": "Here's something true. %s." % said[0].capitalize()},
			{"s": "ysolde", "a": "very still", "t": "That isn't a rumour. That's a thing you've seen."},
			{"s": "ysolde", "t": "Then come and see the rest with your own eyes. Two chairs at the Aldanes' end of the table, in borrowed silk. Sit, eat, keep your ears open, and leave when you must. Nobody searches a guest of mine."},
			{"n": "(Ysolde seats two at the Founders' table. Who?)"},
			{"dyn": pick.bind("guests", "Who sits at the table as Ysolde's guests?", [{"s": "ysolde", "t": "Wear something that isn't covered in road. I'll send silk to the Lamplighter."}])}]})
	if AubermontData.lions_armed() and members("swords").is_empty():
		var token := q("road_lion_token") != ""
		var signed: Array = [{"s": "captain", "a": "chalking names on a board", "t": "Second bell. Through the Morvane gate behind the lords, and stand in the hall looking grim until you're told otherwise. Don't draw unless I say. Half a silver a head, after."},
			{"dyn": pick.bind("swords", "Who signs on as the Aldanes' hired swords?", [{"n": "(Hired swords for the Aldanes: they go in with the raid at the second bell, in the middle of the trouble.)"}])}]
		if token:
			opts.append({"t": "Show the Lion token to their captain, and sign on.", "silent": true, "say": host, "after": [
				{"n": "A big man with a broken nose turns the brass token over, and grunts."},
				{"s": "captain", "t": "From Varl's lot, that deserted? Then you owe us a man. Good. You'll do."}] + signed})
		else:
			opts.append({"t": "Ask their captain for work as hired swords.", "silent": true,
				"tip": "Look the part: Talk, Normal. One try each.",
				"try": LehanQuests.attempt("aub_swords_sign", "talk", Game.NORMAL),
				"pass": [{"s": "captain", "a": "looking {who} up and down", "t": "Can you stand in a doorway looking like trouble? Then you'll do."}] + signed,
				"fail": [{"s": "captain", "t": "I've forty already, and I picked them. Off with you."}, {"n": "(Someone else might look the part better.)"}]})
	return opts


const CAPTAIN := {"name": "The Aldanes' captain", "race": "Human",
	"look": {"skin": "#c49a7a", "hair": "#3a2a1e", "cloth": "#7a2a22", "hood": false}}
const LORD := {"name": "Old Lord Morvane", "race": "Human",
	"look": {"skin": "#e0c8b0", "hair": "#e8e4dc", "cloth": "#1c1a20", "hood": false}}
const ALDANE := {"name": "Lord Aldane", "race": "Human",
	"look": {"skin": "#d8b090", "hair": "#6a4a2a", "cloth": "#8a2a22", "hood": false}}


# ---------------------------------------------------------------- the night

## The night's three scenes, as [title, place picture, steps]: up the hill, the feast (passive:
## the houses at table, the Aldanes' accusation at the second bell, the uproar), and the iron door.
static func night() -> Array:
	var host: String = Game.story.get("host", "")
	var p := func(r: String) -> String: return _and(members(r).map(func(c): return _first(c)))
	var rest: Array = Game.party.filter(func(c): return route_of(c) == "").map(func(c): return _first(c))
	var up: Array = [
		{"n": "Founders' Night. Every window on the hill is lit, and the avenue to the top is hung with lanterns. Carriages queue at the black gate of House Morvane, open tonight for the first time anyone can remember."},
	]
	if not members("porters").is_empty():
		up.append({"n": "%s went in the night before, bent under the Vigil's cold crates, up the cart road and in at the back. The crates went down into the cellar under the old tower. The porters were fed, and locked in the coal store till morning. Nobody came to let them out. They're inside." % p.call("porters")})
	if not members("guests").is_empty():
		up.append({"n": "%s come up the avenue on foot in borrowed silk, Ysolde's invitation in hand, and the steward himself bows them in." % p.call("guests")})
	if not members("choir").is_empty():
		up.append({"n": "At the servants' gate in the side lane, twelve hooded singers file in behind Sister Amsel. Two of the voices are %s." % p.call("choir")})
	if not members("swords").is_empty():
		up.append({"n": "In the Aldanes' yard, forty hired swords in borrowed red wait for the second bell, and %s among them." % p.call("swords")})
	if not rest.is_empty():
		up.append({"n": "%s %s at the Lamplighter, where nobody looks twice at anyone tonight." % [_and(rest), "waits" if rest.size() == 1 else "wait"]})
	if host != "":
		up.append({"sp": "I can feel it from here. Under the tower. Like a tooth in a jaw. It knows I'm coming."})

	var hall: Array = [
		{"n": "The hall of House Morvane is old and black and beautiful: a hammer-beam roof lost in the dark, a fire you could stand up in, and down the middle one long table for the five houses, set with the Founders' gold."},
		{"n": "At its head, Old Lord Morvane, back from the south: white-haired, gentle, pouring wine for his neighbours with his own hand. Steward Hallam stands behind his chair, the black disc on its chain at his breast."},
		{"s": "lord", "t": "Three hundred years, and the five of us still at one table. Whatever else we are, we are that. Drink, friends."},
		{"n": "The Calders are loud and well fed and talk of cargoes; Master Quayle laughs at everything a little too soon. The Ferrants sit stiffly in hired plate, their heir beside a pale Aldane daughter, and toast the match three times before the soup."},
		{"n": "The Hollins have come in grey, every one of them. They raise their cups when the others drink to the broken crown, and do not drink. Almoner Wenna serves at their end, and her eyes go once, only once, to the floor, as if she could see through it."},
		{"n": "At the Aldanes' end, Ysolde Marrin sits straight-backed beside Lord Aldane, who has hardly touched his food and watches the doors."},
	]
	if not members("guests").is_empty():
		hall.append({"n": "And beside her, %s in borrowed silk, eating little, listening to everything. A Calder cousin asks them which house they're from, and is told a lie he enjoys." % p.call("guests")})
	hall.append({"n": "The second bell."})
	if not members("choir").is_empty():
		hall.append({"n": "The choir comes in from the kitchens, hooded, and sings the old Founders' hymn under the roof. %s sing%s with them, and nobody looks at a singer's face." % [p.call("choir"), "s" if members("choir").size() == 1 else ""]})
	else:
		hall.append({"n": "The temple choir comes in from the kitchens, hooded, and sings the old Founders' hymn under the roof."})
	hall.append({"n": "Before the last verse, Lord Aldane stands up."})
	hall.append({"s": "aldane", "t": "I'll not drink with jailers. Three hundred years this house has kept the king's keys, and kept them still. Ask them what's under their tower. Ask them what the black ship carried."})
	hall.append({"n": "The doors at the end of the hall bang open, and the Aldanes' hired swords come in, forty of them, and stand along the walls with their hands on their hilts."})
	if not members("swords").is_empty():
		hall.append({"n": "%s among them, looking grim, as ordered." % p.call("swords")})
	hall.append({"n": "Uproar. The Calders are on their feet shouting about guest-right, the Ferrant heir has knocked over the gold, the Hollins sit very still in their grey. Old Lord Morvane does not stand. He only looks at Lord Aldane, sadly, as if at a child."})
	hall.append({"n": "And Steward Hallam is no longer behind his chair."})
	if q("aub_servants") != "":
		hall.append({"n": "Midnight, and the house guards, as Bett said, have gone to the kitchen for their cider, uproar or no uproar. The servants' gate stands unwatched."})
	if host != "":
		hall.append({"sp": "Now. While they shout. Down."})

	var door: Array = []
	var arrive: Array = []
	if not members("porters").is_empty():
		arrive.append("%s from the coal store, by the back stair" % p.call("porters"))
	if not members("choir").is_empty():
		arrive.append("%s from among the hooded singers, slipping away through the kitchens in the din" % p.call("choir"))
	if not members("guests").is_empty():
		arrive.append("%s from the table, as if looking for air" % p.call("guests"))
	if not members("swords").is_empty():
		arrive.append("%s from along the hall's wall, while their captain shouts at the Calders" % p.call("swords"))
	door.append({"n": "Under the old tower the stair goes down and round, cut in rock older than the house. At the bottom, a cellar of stacked crates, still smelling of the sea: the Vigil's shrine stones, all of them, laid in rows like the dead."})
	for a in arrive:
		door.append({"n": "Here come %s." % a})
	door.append({"n": "At the far end of the cellar, a door of iron, plain and black, without a keyhole, without a handle. Set in its middle, a round hollow the size of a palm, carved in rings of lines and circles, with a tiny crown at its heart."})
	if q("aub_chain") != "":
		door.append({"n": "(The hollow is the size and shape of the disc on Steward Hallam's chain.)"})
	door.append({"n": "From behind the iron, faint, a whisper. Not words. A voice like the old king's face on the coins."})
	if host != "":
		door.append({"sp": "That's me. That's me, in there, behind my own door."})
	door.append({"n": "Footsteps on the stair behind you."})
	door.append({"n": "(To be continued: the vault, the third remnant, and getting out are still to come.)"})
	door.append(_fx("q:aub_night=door"))
	if not members("choir").is_empty():
		door.append(_fx("q:aub_choir_used=1"))
	return [["Founders' Night", "morvane", up], ["The Founders' table", "feast", hall], ["Under the tower", "cellar", door]]


## What's said when Founders' Night comes: go up now, or nobody has a place yet.
static func tonight() -> Array:
	var who: Array = placed().map(func(c): return _first(c))
	if who.is_empty():
		var out: Array = [{"n": "Founders' Night. The hill is lit from end to end, and carriages roll up to House Morvane's black gate, open tonight for the first time anyone remembers."},
			{"n": "(Nobody in the party has a place at the feast. The quest log lists the ways in you've found: someone can still sign on with the Aldanes' swords or sit as Ysolde's guest tonight.)"}]
		return out
	return [{"n": "Founders' Night. The hill is lit from end to end, and the bells of the Hours ring the first bell for the feast."},
		{"n": "(With a place at the feast: %s.)" % _and(who)},
		{"choice": "night", "options": [
			{"t": "Go: it's time.", "silent": true, "after": [_fx("night:go")]},
			{"t": "Not yet.", "silent": true, "after": []}]}]


# ---------------------------------------------------------------- the warnings, and a missed night

## Lines for the end of each day (Game.pass_days: travel, the inn): the days to Founders' Night,
## who has a place, and the spirit's unease, louder away from the city. Once the night is missed,
## one line, the first day after.
static func day_lines() -> Array:
	if not Game.story.get("aubermont_entered", false) or q("aub_night") != "":
		return []
	var away := Game.location != "aubermont"
	var host: String = Game.story.get("host", "")
	if AubermontData.passed():
		if Game.story.get("aub_missed_told", false):
			return []
		Game.story["aub_missed_told"] = true
		var l: Array = ["(Founders' Night has come and gone in Aubermont, without you.)"]
		if host != "":
			l.append("The spirit, very quietly: “They'll have moved it deeper, or doubled the guard on it. We'll have to go back for it the hard way.”")
		return l
	var d := AubermontData.days_left()
	if d > 4 and not away:
		return []
	var who: Array = placed().map(func(c): return _first(c))
	var out: Array = []
	if d == 0:
		out.append("(Founders' Night is tonight in Aubermont. %s)" % ("With a place at the feast: %s. Go to House Morvane's gate on the hill." % _and(who) if not who.is_empty()
			else "Nobody has a place at the feast yet: see the quest log."))
	else:
		out.append("(%s to Founders' Night in Aubermont. %s)" % [_cap(AubermontData.days_words(d)),
			"With a place at the feast: %s." % _and(who) if not who.is_empty() else "Nobody has a place at the feast yet: see the quest log."])
	if host != "":
		if away:
			out.append("The spirit pulls at you like a hook in the chest: “We're going the wrong way. It's in that house, and they're opening the doors in %s. We won't get another night like it.”" % AubermontData.days_words(d))
		elif d <= 1:
			out.append("The spirit: “%s. It's so close I can taste the iron.”" % ("Tonight" if d == 0 else "Tomorrow"))
		elif d <= 4:
			out.append("The spirit: “%s. Every day they're closer to whatever they mean to do with it.”" % _cap(AubermontData.days_words(d)))
	return out


## Before leaving by the river gate: how long is left, and that the night won't wait.
static func leave_warning() -> String:
	if q("aub_night") != "" or AubermontData.passed():
		return ""
	var d := AubermontData.days_left()
	var who := placed().size()
	return "Founders' Night is %s%s. Roads take days, and the feast won't wait: it's the one night House Morvane opens its doors.%s\n\n" % [
		"in " if d > 1 else "", AubermontData.days_words(d),
		"" if who > 0 else " Nobody in the party has a place at it yet."]


## The Morvane gate after a missed Founders' Night: shut, and the guard doubled.
static func shut_gate() -> Array:
	var out: Array = [
		{"n": "The black gate is shut, and barred from inside; you can hear the bar settle when you stop in front of it. Four guards now, not one old servant, and the bread line is gone."},
		{"n": "A guard looks at you a long moment, and writes something down."},
		_fx("heat:1")]
	if Game.story.get("host", "") != "":
		out.append({"sp": "Still there. Under the tower. Further off now, as if they'd wrapped it in more iron."})
	return out


## Back in the city after the night went by: what happened, and the heat it left.
static func missed_scene() -> Array:
	var out: Array = [
		{"n": "The lanterns are coming down along the streets, and the stands on the square are being taken apart. Founders' Night has come and gone."},
		{"n": "The talk at every corner is of the feast: the Aldanes stood up at the table and accused House Morvane, and their swords came into the hall, and in the end nothing came of it. The Morvanes have shut their gate since, and doubled their guard."},
		{"n": "And the watch has been asking after a band of strangers who were in the city before the feast, asking about shrines, and left."},
		_fx("q:aub_night=missed"), _fx("heat:3"),
		{"n": "(The feast went by without you. The iron door is still there, but the easy ways in are gone: see the quest log.)"}]
	if Game.story.get("host", "") != "":
		out.append({"sp": "We missed it. One night in three hundred years when that door stood open, and we were somewhere else."})
	return out
