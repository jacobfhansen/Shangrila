class_name Spells
extends RefCounted
## Magic (IDEAS.md, "Spells"). Each casting class has its own list, opened as Magic rises: Mage,
## Enchanter and Cleric at Magic 1, 3, 5, 7 and 9, the Paladin (a half-caster) at 2, 5 and 8. A
## few more are *found* while exploring (a carving, a teacher, old books): some for certain
## classes, some only for one race, whatever the class. A spell is known when the character's
## class (or race) may learn it and their Magic reaches its level. A found one must also have been
## found (a quest value: the company's knowledge) and then *studied*: the character is left at an
## inn for some days (study_days) to learn it, like resting (Game.start_study), and keeps it. A
## night the party rests at an inn also counts as a night of study (Game.study_night).
##
## Each spell: name, cls (Game class indices) and/or races (Game race indices), lvl (Magic needed),
## cost (mana), target, when, desc, col (its colour on the fight stage), and for found ones
## `found`: [quest key, value ("" for any value)] and `where`: how it is found (shown once found).
## target: "foe" (the first of one group), "group" (a whole group), "foes" (every group),
##         "ally" (one companion), "party" (everyone), "self".
## when:   "fight", "field" (outside a fight: from the spell book) or "both".

# Game's class and race numbers (its enums), for the constant below.
const CLERIC := 0
const ENCHANTER := 1
const MAGE := 2
const PALADIN := 4
const THUUG := 1
const AELDROE := 2

const LIST := {
	# The Mage: fire and force.
	"fire_dart": {"name": "Fire Dart", "cls": [MAGE], "lvl": 1, "cost": 2, "target": "foe", "when": "fight",
		"col": "#ff8a30", "desc": "A bolt of flame that never misses: 2-7, and more as Magic grows."},
	"flame_fan": {"name": "Flame Fan", "cls": [MAGE], "lvl": 3, "cost": 4, "target": "group", "when": "fight",
		"col": "#ff6a20", "desc": "A spray of fire across one group: up to three of them burn for 2-5 each."},
	"arcane_ward": {"name": "Arcane Ward", "cls": [MAGE], "lvl": 5, "cost": 5, "target": "party", "when": "fight",
		"col": "#b0a0ff", "desc": "A shimmer round the whole company: every blow at them is harder to land (+2 defence) for the rest of the fight."},
	"thunderbolt": {"name": "Thunderbolt", "cls": [MAGE], "lvl": 7, "cost": 6, "target": "foe", "when": "fight",
		"col": "#f0f0a0", "desc": "A crack of lightning at one foe: 4-14, and more as Magic grows."},
	"firestorm": {"name": "Firestorm", "cls": [MAGE], "lvl": 9, "cost": 10, "target": "foes", "when": "fight",
		"col": "#ff4010", "desc": "Fire falls on every foe in sight: 3-8 each."},
	# The Enchanter: the mind.
	"slumber": {"name": "Slumber", "cls": [ENCHANTER], "lvl": 1, "cost": 3, "target": "group", "when": "fight",
		"col": "#a8b8ff", "desc": "Puts a whole group of foes to sleep, if they fail to resist. The dead never sleep."},
	"glamour": {"name": "Glamour", "cls": [ENCHANTER], "lvl": 3, "cost": 3, "target": "ally", "when": "field",
		"col": "#f0a0e0", "desc": "A charm laid on a companion's voice: +2 on their next Talk check."},
	"courage": {"name": "Courage", "cls": [ENCHANTER], "lvl": 5, "cost": 4, "target": "party", "when": "fight",
		"col": "#ffd080", "desc": "Steadies every heart: the wavering stand firm, and everyone keeps their nerve better for the rest of the fight."},
	"deep_slumber": {"name": "Deep Slumber", "cls": [ENCHANTER], "lvl": 7, "cost": 7, "target": "foes", "when": "fight",
		"col": "#8898ff", "desc": "Slumber on every group at once, and harder to resist."},
	"mind_blast": {"name": "Mind Blast", "cls": [ENCHANTER], "lvl": 9, "cost": 9, "target": "group", "when": "fight",
		"col": "#e070ff", "desc": "A scream inside the head: every one of a group takes 3-8, and the living who are left reel for a round."},
	# The Cleric: healing and the dead.
	"mend": {"name": "Mend", "cls": [CLERIC], "lvl": 1, "cost": 2, "target": "ally", "when": "both",
		"col": "#80e090", "desc": "Heals one companion's wounds (2-6, and more as Magic grows), and can raise the fallen in a fight."},
	"prayer": {"name": "Prayer", "cls": [CLERIC], "lvl": 3, "cost": 4, "target": "party", "when": "both",
		"col": "#a0f0b0", "desc": "A prayer for everyone: each companion heals 1-4."},
	"knit_wound": {"name": "Knit the Wound", "cls": [CLERIC], "lvl": 5, "cost": 10, "target": "ally", "when": "field",
		"col": "#60ffa0", "desc": "Tries to heal a bad wound in the field, so the badly wounded need not rest at the inn. A Magic check (it can fail, and the mana is spent either way). Not in a fight."},
	"holy_light": {"name": "Holy Light", "cls": [CLERIC], "lvl": 7, "cost": 6, "target": "foes", "when": "fight",
		"col": "#fff6c0", "desc": "A blaze of light that burns the dead: every undead foe takes 4-10. The living are only dazzled."},
	"restoration": {"name": "Restoration", "cls": [CLERIC], "lvl": 9, "cost": 12, "target": "party", "when": "both",
		"col": "#c0ffd0", "desc": "Heals every companion fully and raises the fallen. (Not a bad wound: that is Knit the Wound's work.)"},
	# The Paladin: a little of the Cleric's craft, for the front line.
	"lay_hands": {"name": "Lay on Hands", "cls": [PALADIN], "lvl": 2, "cost": 2, "target": "ally", "when": "both",
		"col": "#90e8a0", "desc": "Heals one companion by touch: 1-4 + Magic."},
	"smite": {"name": "Smite", "cls": [PALADIN], "lvl": 5, "cost": 3, "target": "foe", "when": "fight",
		"col": "#ffe070", "desc": "A blessed blow that cannot miss: the weapon's damage + Magic, twice that against the dead."},
	"valour": {"name": "Valour", "cls": [PALADIN], "lvl": 8, "cost": 6, "target": "party", "when": "fight",
		"col": "#ffc860", "desc": "The paladin's example: +2 defence and steady nerves for everyone, for the rest of the fight."},
	# Found while exploring.
	"old_ward": {"name": "Old Ward", "cls": [CLERIC, PALADIN, MAGE], "lvl": 3, "cost": 4, "target": "party",
		"when": "fight", "col": "#9ad0ff", "found": ["s_order", "known"],
		"where": "Read from the carving at the Drowned Shrine: the way the old wards were sung.",
		"desc": "The old binding the spirit's jailers used, turned against the dead: undead foes find it hard to land a blow (-3) for the rest of the fight."},
	"tide_song": {"name": "Tide Song", "cls": [ENCHANTER, MAGE], "lvl": 5, "cost": 6, "target": "foes",
		"when": "fight", "col": "#70c0e0", "found": ["d_elder", "truth"],
		"where": "Heard from the Tidefolk elder in the deep drains, when it told the truth.",
		"desc": "The sea's slow song: every foe, the dead too, may lose its next turn (a Magic check against each)."},
	"stone_shell": {"name": "Stone Shell", "races": [THUUG], "lvl": 1, "cost": 2, "target": "self", "when": "fight",
		"col": "#a0a070", "found": ["marsh_ubba", ""],
		"where": "Taught by Ubba in Oggal: an old Thuug charm, for Thuug only.",
		"desc": "The caster's shell hardens like stone: +4 defence for the rest of the fight. Thuug only."},
	"fade": {"name": "Fade", "races": [AELDROE], "lvl": 1, "cost": 2, "target": "ally", "when": "fight",
		"col": "#d0e0ff", "found": ["aub_token", ""],
		"where": "Found in the Aeldroe annals at Aubermont's great library: for Aeldroe only.",
		"desc": "The Aeldroe's half-light lent to a companion: they fade from sight for two rounds. Aeldroe only."},
}

const ORDER := ["fire_dart", "flame_fan", "arcane_ward", "thunderbolt", "firestorm",
	"slumber", "glamour", "courage", "deep_slumber", "mind_blast",
	"mend", "prayer", "knit_wound", "holy_light", "restoration",
	"lay_hands", "smite", "valour",
	"old_ward", "tide_song", "stone_shell", "fade"]


static func get_spell(id: String) -> Dictionary:
	var sp: Dictionary = LIST.get(id, {})
	if sp.is_empty():
		return {}
	var out := sp.duplicate()
	out["id"] = id
	return out


## Whether a found spell has been found yet (true for the others).
static func is_found(id: String) -> bool:
	var f: Array = LIST[id].get("found", [])
	if f.is_empty():
		return true
	var v := LehanQuests.get_q(f[0])
	return v != "" and (f[1] == "" or v == f[1])


## Whether this character's class or race lets them learn it at all (found or not, any Magic).
static func may_learn(c: Dictionary, id: String) -> bool:
	var sp: Dictionary = LIST[id]
	return c.cls in sp.get("cls", []) or c.race in sp.get("races", [])


## Every spell a character could ever learn, in the book's order: [{spell..., known, why}].
static func book(c: Dictionary) -> Array:
	var out := []
	for id in ORDER:
		if not may_learn(c, id):
			continue
		var sp := get_spell(id)
		if sp.has("found") and not is_found(id):
			continue   # not even hinted at until found
		var ok := Game.ability(c, "magic") >= int(sp.lvl)
		sp["why"] = "" if ok else "at Magic %d" % sp.lvl
		if sp.has("found") and not id in c.get("spells_learned", []):
			ok = false
			if c.get("study", "") == id:
				sp["why"] = "studying it at the inn"
			elif sp.why == "":
				var done := int(c.get("study_nights", {}).get(id, 0))
				sp["why"] = ("study it at an inn (%d of %d nights)" % [done, study_days(id)]) if done > 0 \
					else "study it at an inn (%d nights)" % study_days(id)
			sp["study"] = true
		sp["known"] = ok
		out.append(sp)
	return out


## Days at an inn to learn a found spell.
static func study_days(id: String) -> int:
	return 2 + int(LIST[id].lvl)


## Nights of study still needed for a found spell (nights already spent at inns count).
static func study_left(c: Dictionary, id: String) -> int:
	return maxi(1, study_days(id) - int(c.get("study_nights", {}).get(id, 0)))


## Found spells this character could start studying now (found, theirs to learn, Magic enough).
static func studyable(c: Dictionary) -> Array:
	return book(c).filter(func(sp): return sp.get("study", false) and sp.why.begins_with("study"))


## The spells a character can cast now (class or race, Magic, found).
static func known(c: Dictionary, when := "") -> Array:
	var out := []
	for sp in book(c):
		if sp.known and (when == "" or sp.when == "both" or sp.when == when):
			out.append(sp)
	return out


## Whether the character has a mana pool: they know at least one spell.
static func caster(c: Dictionary) -> bool:
	return not known(c).is_empty()


## Found spells, by id, that are found now (for noticing new ones).
static func found_now() -> Array:
	var out := []
	for id in ORDER:
		if LIST[id].has("found") and is_found(id):
			out.append(id)
	return out


## A spell newly found since the last call: the lines saying so (who can cast it now, or who
## could learn it). Remembered in the story, so each is told once.
static func news() -> Array:
	var told: Array = Game.story.get("spells_told", [])
	var lines := []
	for id in found_now():
		if id in told:
			continue
		told.append(id)
		var sp := get_spell(id)
		var can := Game.party.filter(func(c): return may_learn(c, id) and Game.ability(c, "magic") >= int(sp.lvl))
		var may := Game.party.filter(func(c): return may_learn(c, id) and Game.ability(c, "magic") < int(sp.lvl))
		var t := "(A spell found: %s. " % sp.name
		if not can.is_empty():
			t += "%s could learn it: %d nights' rest at an inn, or leave them there to study it." % [
				" or ".join(can.map(func(c): return c.name.split(" ")[0])), study_days(id)]
		elif not may.is_empty():
			t += "%s could study it at Magic %d." % [" or ".join(may.map(func(c): return c.name.split(" ")[0])), sp.lvl]
		else:
			t += "Nobody in the company could learn it."
		lines.append(t + ")")
	Game.story["spells_told"] = told
	return lines


## Whom a spell cast outside a fight may be aimed at, among `party`: [indices], or [] for a spell
## on everyone (or none fit). Knit the Wound only on the badly wounded; Glamour on anyone.
static func field_targets(id: String, party: Array) -> Array:
	var out := []
	for j in party.size():
		var c: Dictionary = party[j]
		match id:
			"knit_wound":
				if c.get("wounded", false):
					out.append(j)
			"glamour":
				if not c.get("glamour", false):
					out.append(j)
			_:
				if c.hits < c.max_hits:
					out.append(j)
	return out


## Casts a spell outside a fight (from the spell book): `t` is the target's index in Game.party
## (-1 for everyone). Spends the mana and returns what happened, for a message.
static func cast_field(c: Dictionary, id: String, t: int) -> String:
	var sp := get_spell(id)
	if c.magic < int(sp.cost):
		return "%s hasn't the mana for %s (%d needed, %d left)." % [c.name, sp.name, sp.cost, c.magic]
	c.magic -= int(sp.cost)
	var mg := Game.ability(c, "magic")
	var first: String = c.name.split(" ")[0]
	match id:
		"mend", "lay_hands":
			var tc: Dictionary = Game.party[t]
			var heal: int = mini(Game.my_random(2, 6) + mg / 2 if id == "mend" else Game.my_random(1, 4) + mg, tc.max_hits - tc.hits)
			tc.hits += heal
			return "%s casts %s on %s: %d hits healed." % [first, sp.name, "themselves" if is_same(tc, c) else tc.name.split(" ")[0], heal]
		"prayer", "restoration":
			var parts := []
			for tc in Game.party:
				var heal: int = tc.max_hits - tc.hits if id == "restoration" else mini(Game.my_random(1, 4) + mg / 4, tc.max_hits - tc.hits)
				if heal > 0:
					tc.hits += heal
					parts.append("%s %d" % [tc.name.split(" ")[0], heal])
			return "%s casts %s: %s." % [first, sp.name, ", ".join(parts) if not parts.is_empty() else "nobody needed it"]
		"knit_wound":
			var tc: Dictionary = Game.party[t]
			var who: String = "their own wound" if is_same(tc, c) else "%s's wound" % tc.name.split(" ")[0]
			if not Game.check(c, "magic", Game.NORMAL):
				return "%s lays hands on %s and prays a long while, but the flesh won't take it. The wound stays open. (Magic check failed; the mana is spent. Try again after a rest, or leave them at an inn.)" % [first, who]
			tc.erase("wounded")
			var before: int = tc.max_hits
			Game.update_derived(tc)
			tc.hits += tc.max_hits - before
			return "%s lays hands on %s and prays. Slowly, the wound closes: %s is no longer badly wounded." % [first, who, tc.name.split(" ")[0]]
		"glamour":
			var tc: Dictionary = Game.party[t]
			tc["glamour"] = true
			if is_same(tc, c):
				return "%s lays a Glamour on their own voice: +2 on their next Talk check." % first
			return "%s lays a Glamour on %s's voice: +2 on their next Talk check." % [first, tc.name.split(" ")[0]]
	return ""
