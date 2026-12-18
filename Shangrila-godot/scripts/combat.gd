class_name Combat
extends RefCounted
## Turn-based combat rules. The 1997 game had the nine action buttons (Attack, Parry, Spells,
## Use, Equip, Turn, Flee, Hide, Pass), MaskCombat/UnMaskCombat and attack/damage fields on
## the items, but no rules - everything in here is new.
##
## A round: every living character gets an order, then everybody (party and monsters) acts in
## initiative order. The UI calls begin_round() and then act() for each actor, so it can pace
## the log and the status bars one action at a time.

## `lvl` is compared with a character's power for experience. `def` is what a party member
## must reach with d10 + Combat (or Missile Weapons) to hit; `atk` is added to the monster's
## d10 against the character's defence. Coins are in silver.
const MONSTERS := {
	"rat": {"name": "Giant Rat", "plural": "Giant Rats", "lvl": 1, "hp": [2, 4], "def": 6, "atk": 1, "dmg": [1, 2],
		"speed": 3, "coins": [0, 0], "max": 5, "shape": "rat", "col": "#7a6656", "verb": "bites"},
	"bat": {"name": "Cave Bat", "plural": "Cave Bats", "lvl": 1, "hp": [1, 3], "def": 8, "atk": 1, "dmg": [1, 2],
		"speed": 6, "coins": [0, 0], "max": 6, "shape": "bat", "col": "#5a4654", "verb": "bites"},
	"kobold": {"name": "Kobold", "plural": "Kobolds", "lvl": 2, "hp": [3, 6], "def": 6, "atk": 2, "dmg": [1, 3],
		"speed": 2, "coins": [0, 1], "max": 5, "shape": "kobold", "col": "#9a6a3a", "verb": "stabs"},
	"goblin": {"name": "Goblin", "plural": "Goblins", "lvl": 3, "hp": [4, 8], "def": 7, "atk": 3, "dmg": [1, 4],
		"speed": 2, "coins": [0, 2], "max": 4, "shape": "goblin", "col": "#5a7a3a", "verb": "slashes"},
	"spider": {"name": "Giant Spider", "plural": "Giant Spiders", "lvl": 4, "hp": [5, 9], "def": 8, "atk": 3, "dmg": [1, 5],
		"speed": 4, "coins": [0, 0], "max": 3, "shape": "spider", "col": "#4a3030", "verb": "bites"},
	"skeleton": {"name": "Skeleton", "plural": "Skeletons", "lvl": 5, "hp": [6, 10], "def": 8, "atk": 3, "dmg": [1, 6],
		"speed": 1, "coins": [0, 1], "max": 4, "shape": "skeleton", "col": "#d8d0b8", "verb": "hacks",
		"undead": true},
	"orc": {"name": "Orc", "plural": "Orcs", "lvl": 6, "hp": [9, 14], "def": 8, "atk": 4, "dmg": [2, 7],
		"speed": 2, "coins": [1, 4], "max": 3, "shape": "orc", "col": "#4a6a4a", "verb": "cleaves"},
	"brigand": {"name": "Brigand", "plural": "Brigands", "lvl": 3, "hp": [4, 8], "def": 6, "atk": 2, "dmg": [1, 4],
		"speed": 2, "coins": [0, 3], "max": 4, "shape": "brigand", "col": "#4a4038", "verb": "slashes"},
	"renegade": {"name": "Renegade", "plural": "Renegades", "lvl": 7, "hp": [8, 12], "def": 9, "atk": 5, "dmg": [2, 6],
		"speed": 3, "coins": [2, 8], "max": 2, "shape": "enemy", "col": "#6a2020", "verb": "strikes"},
	# The mines' second level: cave creatures drawn by the breach.
	"gloomweaver": {"name": "Gloomweaver", "plural": "Gloomweavers", "lvl": 3, "hp": [3, 7], "def": 7, "atk": 3, "dmg": [1, 4],
		"speed": 4, "coins": [0, 0], "max": 4, "shape": "spider", "col": "#c8c0b0", "verb": "bites"},
	"gloom_mother": {"name": "Gloomweaver Mother", "plural": "Gloomweaver Mothers", "lvl": 5, "hp": [12, 16], "def": 8,
		"atk": 4, "dmg": [2, 6], "speed": 3, "coins": [0, 0], "max": 1, "shape": "spider", "size": 1.35, "col": "#e4dccc",
		"verb": "bites"},
	"delver": {"name": "Delver", "plural": "Delvers", "lvl": 4, "hp": [7, 11], "def": 7, "atk": 3, "dmg": [2, 5],
		"speed": 2, "coins": [0, 0], "max": 3, "shape": "delver", "col": "#6a5a50", "verb": "claws"},
	"lurker": {"name": "Cave Lurker", "plural": "Cave Lurkers", "lvl": 4, "hp": [6, 10], "def": 8, "atk": 4, "dmg": [1, 6],
		"speed": 5, "coins": [0, 1], "max": 2, "shape": "lurker", "col": "#3e4846", "verb": "lashes"},
	# The third level: the jailers' oath-bound dead, guarding the tomb.
	"oathbound": {"name": "Oathbound", "plural": "Oathbound", "lvl": 5, "hp": [6, 10], "def": 8, "atk": 3, "dmg": [1, 6],
		"speed": 1, "coins": [0, 2], "max": 4, "shape": "oath", "col": "#b0aca0", "verb": "hacks", "undead": true, "oath": true},
	"oath_archer": {"name": "Oath-Archer", "plural": "Oath-Archers", "lvl": 5, "hp": [5, 8], "def": 7, "atk": 4, "dmg": [1, 5],
		"speed": 2, "coins": [0, 2], "max": 3, "shape": "oath_archer", "col": "#a8a498", "verb": "shoots", "undead": true,
		"oath": true},
	"sworn_knight": {"name": "Sworn Knight", "plural": "Sworn Knights", "lvl": 7, "hp": [12, 18], "def": 9, "atk": 5,
		"dmg": [2, 7], "speed": 1, "coins": [1, 5], "max": 1, "shape": "oath_knight", "col": "#9a9890", "verb": "cleaves",
		"undead": true, "oath": true},
	# The Thuug marshes, around the Drowned Shrine.
	"wolf": {"name": "Wolf", "plural": "Wolves", "lvl": 2, "hp": [3, 6], "def": 7, "atk": 2, "dmg": [1, 4],
		"speed": 4, "coins": [0, 0], "max": 6, "shape": "wolf", "col": "#7a7268", "verb": "bites"},
	"bog_leech": {"name": "Bog Leech", "plural": "Bog Leeches", "lvl": 2, "hp": [2, 5], "def": 6, "atk": 2, "dmg": [1, 3],
		"speed": 2, "coins": [0, 0], "max": 6, "shape": "leech", "col": "#4a3434", "verb": "latches onto"},
	"reed_stalker": {"name": "Reed Stalker", "plural": "Reed Stalkers", "lvl": 4, "hp": [6, 10], "def": 8, "atk": 4,
		"dmg": [2, 5], "speed": 5, "coins": [0, 0], "max": 2, "shape": "stalker", "col": "#7a7a48", "verb": "spears"},
	# Lures one character away instead of striking, unless their nerve holds (see _monster).
	"marsh_light": {"name": "Marsh Light", "plural": "Marsh Lights", "lvl": 3, "hp": [2, 4], "def": 9, "atk": 3,
		"dmg": [1, 2], "speed": 6, "coins": [0, 0], "max": 3, "shape": "wisp", "col": "#c8f0d0", "verb": "flickers at",
		"lure": true},
	"mire_toad": {"name": "Mire Toad", "plural": "Mire Toads", "lvl": 6, "hp": [14, 20], "def": 7, "atk": 4, "dmg": [2, 7],
		"speed": 1, "coins": [0, 0], "max": 1, "shape": "toad", "col": "#5a6a38", "size": 1.3, "verb": "slams into"},
	# The drowned temple: the old priests, dead in the water and still keeping their house.
	"drowned": {"name": "Drowned", "plural": "Drowned", "lvl": 5, "hp": [8, 12], "def": 7, "atk": 3, "dmg": [2, 6],
		"speed": 1, "coins": [0, 3], "max": 4, "shape": "drowned", "col": "#9aa8a0", "verb": "grips", "undead": true},
	# The Tidefolk's drains under Aubermont's docks: the fishmen the king's sea drowned, come back.
	"tide_dead": {"name": "Tidefolk Dead", "plural": "Tidefolk Dead", "lvl": 4, "hp": [7, 11], "def": 7, "atk": 3,
		"dmg": [1, 5], "speed": 2, "coins": [0, 0], "max": 4, "shape": "fishman", "col": "#8a9e90", "verb": "claws",
		"undead": true},
	"tall_one": {"name": "The Tall One", "plural": "Tall Ones", "lvl": 6, "hp": [14, 18], "def": 8, "atk": 4,
		"dmg": [2, 6], "speed": 3, "coins": [0, 0], "max": 1, "shape": "fishman", "size": 1.3, "col": "#7a9488",
		"verb": "bites", "undead": true},
	"drowned_elder": {"name": "Drowned Elder", "plural": "Drowned Elders", "lvl": 8, "hp": [22, 28], "def": 8, "atk": 5,
		"dmg": [2, 7], "speed": 1, "coins": [0, 0], "max": 1, "shape": "fishman", "size": 1.45, "col": "#c8d4cc",
		"verb": "crushes", "undead": true},
	# It cannot be beaten (yet): blows do nothing, it can't be turned or put to sleep, and it
	# doesn't follow anyone who runs. See "The mines" in IDEAS.md.
	"warden": {"name": "Warden", "plural": "Wardens", "lvl": 12, "hp": [99, 99], "def": 6, "atk": 7, "dmg": [3, 9],
		"speed": 3, "coins": [0, 0], "max": 1, "shape": "warden", "col": "#7a7a84", "verb": "strikes", "undead": true,
		"oath": true, "invulnerable": true, "no_chase": true},
}

## The wandering monsters on each level of the mines (depth / 7, see Game.depth).
const TIERS := [
	["rat", "bat", "kobold"],
	["gloomweaver", "lurker", "delver", "bat"],
	["oathbound", "oath_archer", "gloomweaver"],
]

## Things monsters sometimes drop.
const LOOT := [30, 30, 28, 29, 13, 31, 22]

const ACTION_NAMES := {
	"attack": "Attack", "parry": "Parry", "spells": "Spell", "use": "Use", "equip": "Equip",
	"turn": "Turn", "flee": "Flee", "hide": "Hide", "pass": "Pass",
}

var groups: Array = []   # [{key, def, members: [{hp, max_hp, sleep, coins}]}]
var hidden := {}         # party index -> rounds left hidden
var parry := {}          # party index -> true, this round only
var fled := false
var round_no := 0
var blessed := {}        # party index -> true: the spirit guides their blow this round
var warded := {}         # party index -> true: the spirit turns aside the next blow this round
var seen := {}           # party index -> true: was out in the open at the end of a round
var fell := {}           # party index -> true: went down at some point
var dark := true         # the mines are dark (Aeldroes hide better); the road is not
var level := 1           # the fight's level, for experience
## Death and daring to stay (IDEAS.md, "Death, wounds and saves" and "Daring to stay"). The road
## ambush in the prologue turns both off.
var lethal := true       # hits go below 0: down (severely wounded) to -(3 + Toughness), then dead
var will := true         # companions check their nerve each round and may waver and flee
var dead := {}           # party index -> true
var waver := {}          # party index -> true: failed a nerve check, one more and they run
var gone := {}           # party index -> true: fled the fight (greyed out, back when it ends)
var returning := {}      # party index -> true: rallied back, fights again from the next round
var rallied := {}        # party index -> true: steadied by a friend, +2 Nerve for the fight
var lured := {}          # party index -> true: followed a marsh light away (comes back after the fight)
var came_back := {}      # party index -> true: fled and was rallied back (gets experience)
## Spells that last the rest of the fight (Spells).
var shield := {}         # party index -> extra defence (Arcane Ward, Valour: +2; Stone Shell: +4)
var brave := false       # Courage or Valour: +3 Nerve for everyone
var undead_ward := false # Old Ward: the dead find it hard to land a blow (-3)
## What the last act() did, as data for a view that shows the fight instead of telling it
## (BattleStage). Each event is a Dictionary with `type` and `by` (who acted) and, where there is
## one, `on` (whom it was aimed at). A party member is {side: "p", i}, a monster {side: "m", g, k}
## (k: its place in the group's members), a whole group {side: "m", g, k: -1}. Types:
##   "hit"   on, dmg, kill, ranged, how ("sneak" / "bless" / "")
##   "miss"  on, ranged, why ("" / "parry" / "ward" / "nothing": the blow did no harm)
##   "spell" spell (its name), on, dmg or heal, kill, n (how many fell asleep), fail
##   "turn"  on (the group), n (how many crumbled)
##   "self"  what: "parry", "hide", "use", "equip", "flee", "rally", "wait", "wake", "fail"
##   "lure"  on (the one who followed the light away)
var events: Array = []


## `fixed` sets the monsters instead of rolling them: [{"key": "brigand", "n": 3}, ...].
func _init(depth := 0, fixed: Array = []) -> void:
	dark = fixed.is_empty()
	if not fixed.is_empty():
		for f in fixed:
			var def: Dictionary = MONSTERS[f.key]
			var members := []
			for i in f.n:
				var hp := Game.my_random(def.hp[0], def.hp[1])
				members.append({"hp": hp, "max_hp": hp, "sleep": 0})
			groups.append({"key": f.key, "def": def, "members": members})
		_set_level()
		return
	var tier := clampi(depth / 7, 0, TIERS.size() - 1)
	var pool: Array = TIERS[tier].duplicate()
	pool.shuffle()
	var n_groups := 1
	if Game.my_random(1, 100) <= 25 + depth * 3:
		n_groups += 1
	if depth >= 12 and Game.my_random(1, 100) <= 35:
		n_groups += 1
	var cap := 1 + Game.party.size() / 2 + tier
	for g in mini(n_groups, pool.size()):
		var key: String = pool[g]
		var def: Dictionary = MONSTERS[key]
		var members := []
		for i in Game.my_random(1, mini(def.max, cap)):
			var hp := Game.my_random(def.hp[0], def.hp[1])
			members.append({"hp": hp, "max_hp": hp, "sleep": 0})
		groups.append({"key": key, "def": def, "members": members})
	_set_level()


## The fight's level: its strongest monster, +1 if they outnumber the party two to one.
func _set_level() -> void:
	var n := 0
	level = 1
	for g in groups:
		level = maxi(level, g.def.lvl)
		n += g.members.size()
	var up := Game.party.filter(func(c): return c.hits > 0).size()
	if n >= 2 * maxi(1, up):
		level += 1


# ---------------------------------------------------------------- queries

func living(gi: int) -> Array:
	if gi < 0 or gi >= groups.size():
		return []
	return groups[gi].members.filter(func(m): return m.hp > 0)


func alive_groups() -> Array:
	var a := []
	for gi in groups.size():
		if not living(gi).is_empty():
			a.append(gi)
	return a


static func count_name(def: Dictionary, n: int) -> String:
	if n == 1:
		var art := "an" if "AEIOU".contains(def.name[0]) else "a"
		return "%s %s" % [art, def.name]
	return "%d %s" % [n, def.plural]


func group_label(gi: int) -> String:
	var n := living(gi).size()
	var def: Dictionary = groups[gi].def
	return def.name if n == 1 else "%d %s" % [n, def.plural]


func describe() -> String:
	var parts := []
	for gi in alive_groups():
		parts.append(count_name(groups[gi].def, living(gi).size()))
	if parts.size() == 1:
		return parts[0]
	return ", ".join(parts.slice(0, -1)) + " and " + parts[-1]


func is_undead(gi: int) -> bool:
	return gi >= 0 and gi < groups.size() and groups[gi].def.get("undead", false) and not living(gi).is_empty()


func undead_groups() -> Array:
	return alive_groups().filter(func(gi): return is_undead(gi))


## Still in the fight and on their feet: not down, dead or fled.
func can_act(i: int) -> bool:
	return Game.party[i].hits > 0 and not dead.has(i) and not gone.has(i)


func party_alive() -> bool:
	for i in Game.party.size():
		if can_act(i):
			return true
	return false


## The spirit's host, by index (-1 before there is one).
func host_index() -> int:
	return Game.party.find(LehanQuests.host_char()) if Game.story.get("host", "") != "" else -1


## How far below 0 hits a character can go before they die: 3 + Toughness.
static func death_limit(c: Dictionary) -> int:
	return 3 + Game.ability(c, "toughness")


## "" while the fight goes on, otherwise "won", "lost" (everyone who stayed is down, or the
## host is dead) or "fled".
func outcome() -> String:
	if fled:
		return "fled"
	if dead.has(host_index()) or not party_alive():
		return "lost"
	if alive_groups().is_empty():
		return "won"
	return ""


func food_slots(c: Dictionary) -> Array:
	var a := []
	for s in range(1, 31):
		if c.items[s] != 0 and Game.item(c.items[s]).food:
			a.append(s)
	return a


## Weapons in the backpack that can be drawn into the right hand.
func weapon_slots(c: Dictionary) -> Array:
	var a := []
	for s in range(Game.PACK_FIRST, Game.PACK_LAST + 1):
		var id: int = c.items[s]
		if id != 0 and (Game.item(id).weapon or Game.item(id).gun):
			a.append(s)
	return a


func has_arrows(c: Dictionary) -> bool:
	for s in range(1, 31):
		if c.items[s] == 13:
			return true
	return false


## What the character fights with: {name, dmg, skill, ranged, verb}.
func weapon_info(c: Dictionary) -> Dictionary:
	for slot in [Game.SLOT_RHAND, Game.SLOT_LHAND]:
		var id: int = c.items[slot]
		if id == 0:
			continue
		var it := Game.item(id)
		if it.gun and has_arrows(c):
			return {"name": it.name, "dmg": it.dmg, "skill": Game.to_hit(c, slot), "ranged": true, "verb": "shoots",
				"ability": "missile"}
		if it.weapon:
			var verb := "stabs" if it.dagger else ("swings the %s" % it.name)
			return {"name": it.name, "dmg": it.dmg, "skill": Game.to_hit(c, slot), "ranged": false, "verb": verb,
				"ability": Game.weapon_ability(c, slot), "bane": it.get("bane", "")}
	var monk: bool = c.cls == Game.MONK
	return {"name": "fists", "dmg": [1, 4] if monk else [1, 2], "skill": Game.ability(c, "combat"), "ranged": false,
		"verb": "punches", "ability": "combat"}


## d10 + bonus against a target number. A 10 always succeeds and a 1 always fails.
static func roll(bonus: int, target: int) -> bool:
	var r := Game.my_random(1, 10)
	return r == 10 or (r != 1 and r + bonus >= target)


## What a monster's d10 + atk must reach to hit this character.
func defence(i: int) -> int:
	var c: Dictionary = Game.party[i]
	return 8 + Game.ability(c, "combat") + Game.armor(c) / 2 + (2 if parry.has(i) else 0) + int(shield.get(i, 0))


func available(i: int) -> Dictionary:
	var c: Dictionary = Game.party[i]
	return {
		"attack": true,
		"parry": true,
		"spells": not castable(i).is_empty(),
		"use": not food_slots(c).is_empty(),
		"equip": not weapon_slots(c).is_empty(),
		"turn": (c.cls == Game.CLERIC or c.cls == Game.PALADIN) and not undead_groups().is_empty(),
		"flee": true,
		"hide": not hidden.has(i),
		"pass": true,
		"rally": not rally_targets(i).is_empty(),
	}


## Friends `i` could rally: wavering, or fled (and not already on their way back).
func rally_targets(i: int) -> Array:
	var out := []
	for j in Game.party.size():
		if j != i and (waver.has(j) or (gone.has(j) and not returning.has(j))):
			out.append(j)
	return out


## The fight spells character `i` knows and has the mana for.
func castable(i: int) -> Array:
	var c: Dictionary = Game.party[i]
	return Spells.known(c, "fight").filter(func(sp): return c.magic >= int(sp.cost))


## What a spell has to be aimed at: "enemy" (a group), "ally" (a companion) or "" (nothing).
static func spell_aim(id: String) -> String:
	match Spells.LIST.get(id, {}).get("target", ""):
		"foe", "group":
			return "enemy"
		"ally":
			return "ally"
	return ""


## "enemy", "ally" or "" - what an action has to be aimed at (for a spell: `spell`'s target).
func target_kind(i: int, act: String, spell := "") -> String:
	match act:
		"attack", "turn":
			return "enemy"
		"spells":
			return spell_aim(spell)
		"rally":
			return "ally"
	return ""


func most_wounded() -> int:
	var best := -1
	var worst := 1.0
	for i in Game.party.size():
		var c: Dictionary = Game.party[i]
		if dead.has(i) or gone.has(i):
			continue
		var f := float(c.hits) / maxf(1.0, c.max_hits)
		if f < worst:
			worst = f
			best = i
	return best if worst < 0.65 else -1


func _biggest_group() -> int:
	var best := -1
	var n := 0
	for gi in alive_groups():
		if living(gi).size() > n:
			n = living(gi).size()
			best = gi
	return best


func _front_group() -> int:
	var a := alive_groups()
	return a[0] if not a.is_empty() else -1


## The order a character gets from their default action (tactic).
## The order a companion gives themselves, by their tactic and their nature: a coward hides,
## a cautious one often parries. Used for everyone but the host once the spirit holds them.
func own_order(i: int) -> Dictionary:
	var traits: Array = Game.party[i].get("traits", [])
	var av := available(i)
	if "Cowardly" in traits and av.hide and not hidden.has(i):
		return {"act": "hide"}
	if "Cautious" in traits and Game.my_random(1, 100) <= 40:
		return {"act": "parry"}
	return default_order(i)


func default_order(i: int) -> Dictionary:
	var c: Dictionary = Game.party[i]
	var av := available(i)
	match Game.tactic(c):
		"parry":
			return {"act": "parry"}
		"pass":
			return {"act": "pass"}
		"hide":
			if av.hide:
				return {"act": "hide"}
		"turn":
			if av.turn:
				return {"act": "turn", "target": undead_groups()[0]}
		"spell":
			if av.spells:
				var o := _ai_spell(i)
				if not o.is_empty():
					return o
	return {"act": "attack", "target": _front_group()}


static func order_text(o: Dictionary, combat: Combat) -> String:
	var t: String = ACTION_NAMES.get(o.get("act", ""), "")
	if o.get("act", "") == "spells" and Spells.LIST.has(o.get("spell", "")):
		t = Spells.LIST[o.spell].name
	if o.has("target") and combat:
		var tg: int = o.target
		if combat.target_kind_of(o) == "ally":
			t += "\n" + Game.party[tg].name
		elif tg >= 0 and tg < combat.groups.size():
			t += "\n" + (combat.groups[tg].def.name if combat.living(tg).size() == 1 else combat.groups[tg].def.plural)
	elif o.has("slot"):
		t += "\n" + Game.item(o.item).name
	return t


func target_kind_of(o: Dictionary) -> String:
	if o.get("act", "") in ["spells", "rally"]:
		return "ally" if o.has("ally") else "enemy"
	return "enemy"


# ---------------------------------------------------------------- the round

## Returns the actors in initiative order: {side: "p", i} or {side: "m", g, m}.
func begin_round(orders: Dictionary) -> Array:
	round_no += 1
	parry.clear()
	for i in orders:
		if orders[i].act == "parry":
			parry[i] = true
	var list := []
	for i in Game.party.size():
		var c: Dictionary = Game.party[i]
		if can_act(i) and orders.has(i):
			var slow := 3 if c.race == Game.THUUG else 0
			list.append({"side": "p", "i": i, "init": Game.my_random(1, 20) + Game.ability(c, "perception") * 2 - slow})
	for gi in groups.size():
		for m in living(gi):
			list.append({"side": "m", "g": gi, "m": m, "init": Game.my_random(1, 20) + groups[gi].def.speed})
	list.sort_custom(func(a, b): return a.init > b.init)
	return list


## Ends the round: who was seen, the spirit's help wears off, hiding runs out, those rallied
## back rejoin, and the companions check whether they dare to stay. Returns the log lines.
func end_round() -> Array:
	for i in Game.party.size():
		if can_act(i) and not hidden.has(i):
			seen[i] = true
	blessed.clear()
	warded.clear()
	for i in hidden.keys():
		hidden[i] -= 1
		if hidden[i] <= 0:
			hidden.erase(i)
	var lines := []
	for i in returning.keys():
		returning.erase(i)
		gone.erase(i)
		came_back[i] = true
		lines.append("%s comes back into the fight." % Game.party[i].name)
	if will and outcome() == "":
		lines.append_array(nerve_checks())
	return lines


# ---------------------------------------------------------------- daring to stay

## A companion's Nerve: class, traits, experience (+1 per 5 raises bought, at most +2), and +2
## once a friend has rallied them.
func nerve(i: int) -> int:
	var c: Dictionary = Game.party[i]
	var n := base_nerve(c)
	if "Loyal" in c.get("traits", []) and _friends_down(i) > 0:
		n += 2
	if rallied.has(i):
		n += 2
	if brave:
		n += 3
	return n


## Nerve before a fight: class, traits and experience (what R2 Insight shows on the sheet).
static func base_nerve(c: Dictionary) -> int:
	var n := 0
	if c.cls in [Game.WARRIOR, Game.PALADIN, Game.MONK]:
		n += 2
	elif c.cls in [Game.CLERIC, Game.RANGER]:
		n += 1
	var traits: Array = c.get("traits", [])
	if "Brave" in traits:
		n += 2
	if "Cowardly" in traits:
		n -= 2
	n += mini(2, Game.raises_bought(c) / 5)
	return n


func _friends_down(i: int) -> int:
	var n := 0
	for j in Game.party.size():
		if j != i and (dead.has(j) or Game.party[j].hits <= 0):
			n += 1
	return n


## How bad it looks to companion `i`, counted again each round (see "Daring to stay").
func pressure(i: int) -> int:
	var c: Dictionary = Game.party[i]
	var p := 0
	if c.hits * 4 < c.max_hits:
		p += 2
	elif c.hits * 2 < c.max_hits:
		p += 1
	var host := host_index()
	var standing := 0
	var power := 0
	for j in Game.party.size():
		if can_act(j):
			standing += 1
			power += Game.power(Game.party[j])
		if j == i:
			continue
		if dead.has(j):
			p += 2
		elif Game.party[j].hits <= 0:
			p += 2 if j == host else (1 if fell.has(j) else 0)
		elif gone.has(j):
			p += 1
	var foes := 0
	var total := 0
	for g in groups:
		total += g.members.size()
		foes += g.members.filter(func(m): return m.hp > 0).size()
	if standing > 0:
		if foes >= standing * 2:
			p += 2
		elif foes > standing:
			p += 1
		var above := level - power / standing
		if above >= 3:
			p += 2
		elif above >= 1:
			p += 1
	if foes * 2 < total:
		p -= 1
	return p


## Each companion (never the host) on their feet checks their nerve when the pressure is 2 or
## more: d10 + Nerve against 3 + pressure, no automatic failure. A first failure and they waver,
## a second in a row and they flee; a pass steadies them again.
func nerve_checks() -> Array:
	var lines := []
	var host := host_index()
	for i in Game.party.size():
		if i == host or not can_act(i):
			continue
		var c: Dictionary = Game.party[i]
		var p := pressure(i)
		if p < 2:
			if waver.has(i):
				waver.erase(i)
				lines.append("%s steadies." % c.name)
			continue
		var ok := Game.my_random(1, 10) + nerve(i) >= 3 + p
		if ok:
			if waver.has(i):
				waver.erase(i)
				lines.append("%s steadies and stays." % c.name)
		elif waver.has(i):
			waver.erase(i)
			gone[i] = true
			hidden.erase(i)
			c["fled"] = int(c.get("fled", 0)) + 1
			lines.append("%s breaks and runs!" % c.name)
		else:
			waver[i] = true
			var signs := ["%s looks back over a shoulder at the way out.", "%s's hands are shaking.",
				"%s takes a step back.", "%s is breathing hard, eyes darting."]
			lines.append(signs.pick_random() % c.name)
	return lines


## Rally (takes the rallier's turn): d10 + Talk against 3 + the friend's pressure, +2 to call
## back one who has fled.
func _rally(i: int, t: int) -> Array:
	var c: Dictionary = Game.party[i]
	_ev("self", {"what": "rally", "on": _pref(t) if t >= 0 and t < Game.party.size() else {}})
	if t < 0 or t >= Game.party.size() or t == i:
		return ["%s shouts encouragement to no one in particular." % c.name]
	var tc: Dictionary = Game.party[t]
	if not waver.has(t) and not gone.has(t):
		return ["%s claps %s on the shoulder." % [c.name, tc.name]]
	var back := gone.has(t)
	var target := 3 + pressure(t) + (2 if back else 0)
	if Game.my_random(1, 10) + Game.ability(c, "talk") < target:
		if back:
			return ["%s calls after %s, but %s doesn't turn." % [c.name, tc.name, tc.name.split(" ")[0]]]
		return ["%s tries to steady %s, but it doesn't help." % [c.name, tc.name]]
	rallied[t] = true
	if back:
		returning[t] = true
		return ["%s shouts after %s. %s stops, turns, and comes back!" % [c.name, tc.name, tc.name.split(" ")[0]]]
	waver.erase(t)
	return ["%s steadies %s: \"Stay with me!\"" % [c.name, tc.name]]


## Performs one actor's turn and returns the log lines.
func act(a: Dictionary, orders: Dictionary) -> Array:
	events.clear()
	if outcome() != "":
		return []
	if a.side == "m":
		_by = {"side": "m", "g": a.g, "k": _k(a.g, a.m)}
		return _monster(a.g, a.m)
	var c: Dictionary = Game.party[a.i]
	if not can_act(a.i):
		return []
	_by = {"side": "p", "i": a.i}
	var o: Dictionary = orders[a.i]
	match o.act:
		"attack": return _attack(a.i, o.get("target", -1))
		"parry":
			_ev("self", {"what": "parry"})
			return ["%s stands guard." % c.name]
		"spells": return _cast(a.i, o)
		"use": return _use(a.i, o)
		"equip": return _equip(a.i, o)
		"turn": return _turn(a.i, o.get("target", -1))
		"flee": return _flee(a.i)
		"hide": return _hide(a.i)
		"rally": return _rally(a.i, o.get("target", -1))
	_ev("self", {"what": "wait"})
	return ["%s waits." % c.name]


var _by := {}   # who is acting, for _ev


## Notes an event of the current act() (see `events`).
func _ev(type: String, d := {}) -> void:
	d["type"] = type
	d["by"] = _by
	events.append(d)


## A monster's place among its group's members.
func _k(gi: int, m: Dictionary) -> int:
	var ms: Array = groups[gi].members
	for k in ms.size():
		if is_same(ms[k], m):
			return k
	return -1


func _mref(gi: int, m: Dictionary) -> Dictionary:
	return {"side": "m", "g": gi, "k": _k(gi, m) if not m.is_empty() else -1}


func _pref(i: int) -> Dictionary:
	return {"side": "p", "i": i}


func _valid_group(gi: int) -> int:
	if not living(gi).is_empty():
		return gi
	return _front_group()


## Deals damage to a monster; returns the extra text for a kill.
func _hurt(gi: int, m: Dictionary, dmg: int) -> String:
	if groups[gi].def.get("invulnerable", false):
		return " It does nothing. The %s does not even slow." % groups[gi].def.name
	m.hp = maxi(0, m.hp - dmg)
	m.sleep = 0
	if m.hp == 0:
		return " The %s dies!" % groups[gi].def.name
	return ""


func _attack(i: int, gi: int) -> Array:
	var c: Dictionary = Game.party[i]
	gi = _valid_group(gi)
	if gi < 0:
		return []
	var w := weapon_info(c)
	var m: Dictionary = living(gi)[0]
	var def: Dictionary = groups[gi].def
	var bonus: int = w.skill + (3 if m.sleep > 0 else 0)
	var sneak := hidden.has(i)
	if sneak:
		bonus += 10
		hidden.erase(i)
	var guided := blessed.has(i)
	if guided:
		bonus += 3
	var verb: String = w.verb
	if not roll(bonus, def.def):
		_ev("miss", {"on": _mref(gi, m), "ranged": w.ranged, "why": ""})
		if w.ranged:
			return ["%s shoots at the %s and misses." % [c.name, def.name]]
		return ["%s %s at the %s, but misses." % [c.name, verb, def.name]]
	var dmg := Game.my_random(w.dmg[0], w.dmg[1]) + Game.ability(c, w.ability) / 3
	if w.get("bane", "") != "" and def.get(w.bane, false):
		dmg += 2   # the jailers' arms bite deeper into their own dead
	var how := ""
	if sneak:
		dmg *= 2
		how = " from the shadows"
	if guided:
		dmg += 2
		how = " with uncanny sureness"
	var line := "%s %s%s and hits the %s for %d." % [c.name, verb, how, def.name, dmg]
	if w.ranged:
		line = "%s shoots%s and hits the %s for %d." % [c.name, how, def.name, dmg]
	var tail := _hurt(gi, m, dmg)
	if def.get("invulnerable", false):
		_ev("miss", {"on": _mref(gi, m), "ranged": w.ranged, "why": "nothing"})
	else:
		_ev("hit", {"on": _mref(gi, m), "dmg": dmg, "kill": m.hp == 0, "ranged": w.ranged,
			"how": "sneak" if sneak else "bless" if guided else ""})
	return [line + tail]


## A companion's choice of spell, when their tactic is to cast (auto-combat, the road, and the
## companions the spirit doesn't hold): heal the hurt first, then the spells that last the fight
## (once, at the start), then the strongest attack that suits the foes. {} if nothing fits.
func _ai_spell(i: int) -> Dictionary:
	var can := {}
	for sp in castable(i):
		can[sp.id] = sp
	var hurt := []
	for j in Game.party.size():
		var cj: Dictionary = Game.party[j]
		if not dead.has(j) and not gone.has(j) and float(cj.hits) / maxf(1.0, cj.max_hits) < 0.5:
			hurt.append(j)
	if hurt.size() >= 2:
		for id in ["restoration", "prayer"]:
			if can.has(id):
				return {"act": "spells", "spell": id}
	var w := most_wounded()
	if w >= 0:
		for id in ["mend", "lay_hands"]:
			if can.has(id):
				return {"act": "spells", "spell": id, "target": w, "ally": true}
	var undead := not undead_groups().is_empty()
	if round_no == 0:
		if can.has("valour") and shield.is_empty():
			return {"act": "spells", "spell": "valour"}
		if can.has("arcane_ward") and shield.is_empty() and alive_groups().size() >= 2:
			return {"act": "spells", "spell": "arcane_ward"}
		if can.has("old_ward") and undead and not undead_ward:
			return {"act": "spells", "spell": "old_ward"}
		if can.has("stone_shell") and not shield.has(i):
			return {"act": "spells", "spell": "stone_shell"}
	if can.has("courage") and not brave and not waver.is_empty():
		return {"act": "spells", "spell": "courage"}
	if undead and can.has("holy_light"):
		return {"act": "spells", "spell": "holy_light"}
	var many := alive_groups().size() >= 2
	for id in ["firestorm", "deep_slumber", "tide_song"]:
		if many and can.has(id):
			return {"act": "spells", "spell": id}
	var big := _biggest_group()
	for id in ["mind_blast", "flame_fan"]:
		if can.has(id) and big >= 0:
			return {"act": "spells", "spell": id, "target": big}
	for id in ["thunderbolt", "smite", "fire_dart"]:
		if can.has(id):
			return {"act": "spells", "spell": id, "target": _front_group()}
	if can.has("slumber"):
		var asleep := alive_groups().filter(func(gi): return not groups[gi].def.get("undead", false))
		if not asleep.is_empty():
			return {"act": "spells", "spell": "slumber", "target": asleep[0]}
	return {}


func _cast(i: int, o: Dictionary) -> Array:
	var c: Dictionary = Game.party[i]
	var sp := Spells.get_spell(o.get("spell", ""))
	if sp.is_empty() or not Spells.known(c, "fight").any(func(k): return k.id == sp.id):
		_ev("self", {"what": "fail"})
		return ["%s reaches for a spell, but it won't come." % c.name]
	if c.magic < int(sp.cost):
		_ev("self", {"what": "fail"})
		return ["%s tries to cast %s, but has no mana left." % [c.name, sp.name]]
	c.magic -= int(sp.cost)
	var mg := Game.ability(c, "magic")
	match sp.id:
		"fire_dart", "thunderbolt", "smite":
			var gi := _valid_group(o.get("target", -1))
			if gi < 0:
				return []
			var m: Dictionary = living(gi)[0]
			var def: Dictionary = groups[gi].def
			var dmg := 0
			var what := ""
			match sp.id:
				"fire_dart":
					dmg = Game.my_random(2, 7) + mg / 2
					what = "%s hurls a Fire Dart at the %s for %d!"
				"thunderbolt":
					dmg = Game.my_random(4, 14) + mg / 2
					what = "%s calls down a Thunderbolt on the %s for %d!"
				"smite":
					var wd: Array = weapon_info(c).dmg
					dmg = Game.my_random(wd[0], wd[1]) + mg
					if def.get("undead", false):
						dmg *= 2
					what = "%s Smites the %s with a blessed blow for %d!"
			var line: String = what % [c.name, def.name, dmg]
			return [line + _spell_hurt(sp, gi, m, dmg)]
		"flame_fan", "mind_blast":
			var gi := _valid_group(o.get("target", -1))
			if gi < 0:
				return []
			var def: Dictionary = groups[gi].def
			var struck: Array = living(gi).slice(0, 3) if sp.id == "flame_fan" else living(gi)
			var total := 0
			var killed := 0
			for m in struck:
				var dmg: int = Game.my_random(2, 5) + mg / 3 if sp.id == "flame_fan" else Game.my_random(3, 8)
				_spell_hurt(sp, gi, m, dmg)
				total += dmg
				if m.hp == 0:
					killed += 1
				elif sp.id == "mind_blast" and not def.get("invulnerable", false):
					m.sleep = maxi(m.sleep, 1)   # reeling: loses its next turn
			var line := "%s casts %s on the %s: %d of them %s, %d in all." % [c.name, sp.name, def.plural,
				struck.size(), "burn" if sp.id == "flame_fan" else "reel", total]
			if def.get("invulnerable", false):
				line += " It does nothing. The %s does not even slow." % def.name
			elif killed > 0:
				line += " %s!" % ("The %s dies" % def.name if killed == 1 else "%d of them die" % killed)
			return [line]
		"firestorm", "holy_light":
			var lines := []
			var any := false
			for gi in alive_groups():
				var def: Dictionary = groups[gi].def
				if sp.id == "holy_light" and not def.get("undead", false):
					continue
				any = true
				var total := 0
				var killed := 0
				for m in living(gi):
					var dmg: int = Game.my_random(3, 8) if sp.id == "firestorm" else Game.my_random(4, 10)
					_spell_hurt(sp, gi, m, dmg)
					total += dmg
					killed += 1 if m.hp == 0 else 0
				var t := "the %s take %d" % [def.plural, total]
				if def.get("invulnerable", false):
					t = "the %s does not even slow" % def.name
				elif killed > 0:
					t += " (%d fall)" % killed
				lines.append(t)
			if not any:
				_ev("spell", {"spell": sp.name, "on": {}, "fail": true})
				return ["%s calls down Holy Light, but nothing here is dead: the living are only dazzled." % c.name]
			return ["%s casts %s: %s." % [c.name, sp.name, ", ".join(lines)]]
		"slumber", "deep_slumber":
			var targets: Array = [_valid_group(o.get("target", -1))] if sp.id == "slumber" else alive_groups()
			var parts := []
			for gi in targets:
				if gi < 0:
					continue
				var def: Dictionary = groups[gi].def
				if def.get("undead", false):
					_ev("spell", {"spell": sp.name, "on": _mref(gi, {}), "n": 0, "fail": true})
					parts.append("the %s never sleep" % def.plural)
					continue
				var n := 0
				for m in living(gi):
					if roll(mg + (2 if sp.id == "deep_slumber" else 0), 5 + def.lvl / 2):
						m.sleep = Game.my_random(2, 3)
						n += 1
				_ev("spell", {"spell": sp.name, "on": _mref(gi, {}), "n": n, "fail": n == 0})
				parts.append("the %s shrug it off" % def.plural if n == 0
					else "%s fall%s asleep" % [count_name(def, n), "s" if n == 1 else ""])
			return ["%s casts %s: %s." % [c.name, sp.name, ", ".join(parts)]]
		"tide_song":
			var parts := []
			for gi in alive_groups():
				var def: Dictionary = groups[gi].def
				var n := 0
				if not def.get("invulnerable", false):
					for m in living(gi):
						if roll(mg, 5 + def.lvl / 2):
							m.sleep = maxi(m.sleep, 1)
							n += 1
				_ev("spell", {"spell": sp.name, "on": _mref(gi, {}), "n": n, "fail": n == 0})
				parts.append("the %s are unmoved" % def.plural if n == 0 else "%s sway%s, lost in it" % [count_name(def, n), "s" if n == 1 else ""])
			return ["%s sings the Tide Song: %s." % [c.name, ", ".join(parts)]]
		"mend", "lay_hands":
			var t: int = o.get("target", i)
			if dead.has(t) or gone.has(t):
				t = i
			var tc: Dictionary = Game.party[t]
			var was_down: bool = tc.hits <= 0
			var heal: int = Game.my_random(2, 6) + mg / 2 if sp.id == "mend" else Game.my_random(1, 4) + mg
			heal = mini(heal, tc.max_hits - tc.hits)
			tc.hits += heal
			_ev("spell", {"spell": sp.name, "on": _pref(t), "heal": heal})
			var line := "%s casts %s, healing %d." % [c.name, sp.name, heal] if t == i \
				else "%s casts %s on %s, healing %d." % [c.name, sp.name, tc.name, heal]
			if was_down and tc.hits > 0:
				line += " %s gets back up!" % tc.name
			return [line]
		"prayer", "restoration":
			var parts := []
			for j in Game.party.size():
				if dead.has(j) or gone.has(j):
					continue
				var tc: Dictionary = Game.party[j]
				var was_down: bool = tc.hits <= 0
				var heal: int = tc.max_hits - tc.hits if sp.id == "restoration" else mini(Game.my_random(1, 4) + mg / 4, tc.max_hits - tc.hits)
				if heal <= 0:
					continue
				tc.hits += heal
				_ev("spell", {"spell": sp.name, "on": _pref(j), "heal": heal})
				parts.append("%s %d%s" % [tc.name.split(" ")[0], heal, " (back up!)" if was_down and tc.hits > 0 else ""])
			if parts.is_empty():
				return ["%s casts %s, but nobody needs it." % [c.name, sp.name]]
			return ["%s casts %s, healing %s." % [c.name, sp.name, ", ".join(parts)]]
		"arcane_ward", "valour":
			for j in Game.party.size():
				if not dead.has(j):
					shield[j] = maxi(int(shield.get(j, 0)), 2)
					_ev("spell", {"spell": sp.name, "on": _pref(j), "buff": "warded"})
			if sp.id == "valour":
				brave = true
				return ["%s raises a blade and calls on Valour: every blow at the company is harder to land, and every heart steadier." % c.name]
			return ["%s weaves an Arcane Ward round the company: every blow at them is harder to land." % c.name]
		"courage":
			brave = true
			var steadied := waver.keys().map(func(j): return Game.party[j].name.split(" ")[0])
			waver.clear()
			for j in Game.party.size():
				if can_act(j):
					_ev("spell", {"spell": sp.name, "on": _pref(j), "buff": "steady"})
			return ["%s casts Courage on the company.%s" % [c.name, " %s stand%s firm again." % [" and ".join(steadied), "s" if steadied.size() == 1 else ""] if not steadied.is_empty() else ""]]
		"old_ward":
			undead_ward = true
			for j in Game.party.size():
				if can_act(j):
					_ev("spell", {"spell": sp.name, "on": _pref(j), "buff": "warded"})
			return ["%s sings the Old Ward, the jailers' binding: the dead will find it hard to land a blow." % c.name]
		"stone_shell":
			shield[i] = int(shield.get(i, 0)) + 4
			_ev("spell", {"spell": sp.name, "on": _pref(i), "buff": "stone"})
			return ["%s's shell hardens like stone." % c.name]
		"fade":
			var t: int = o.get("target", i)
			if dead.has(t) or gone.has(t):
				t = i
			hidden[t] = 2
			_ev("spell", {"spell": sp.name, "on": _pref(t), "buff": "fades"})
			return ["%s casts Fade: %s grows faint and is gone from sight." % [c.name, "they" if t == i else Game.party[t].name]]
	return []


## A spell's damage to one monster, with its event; the extra text for a kill.
func _spell_hurt(sp: Dictionary, gi: int, m: Dictionary, dmg: int) -> String:
	var ref := _mref(gi, m)
	var tail := _hurt(gi, m, dmg)
	_ev("spell", {"spell": sp.name, "on": ref, "dmg": 0 if groups[gi].def.get("invulnerable", false) else dmg,
		"kill": m.hp == 0})
	return tail


func _use(i: int, o: Dictionary) -> Array:
	var c: Dictionary = Game.party[i]
	var slot: int = o.get("slot", 0)
	if slot == 0 or c.items[slot] != o.get("item", -1):
		return ["%s fumbles in the backpack and finds nothing." % c.name]
	Game.take_from(c, slot)
	_ev("self", {"what": "use"})
	return [Game.eat(c, o.item)]


func _equip(i: int, o: Dictionary) -> Array:
	var c: Dictionary = Game.party[i]
	var slot: int = o.get("slot", 0)
	if slot == 0 or c.items[slot] != o.get("item", -1):
		return ["%s fumbles in the backpack and finds nothing." % c.name]
	var old: int = c.items[Game.SLOT_RHAND]
	if old != 0 and Game.qty(c, slot) > 1 and Game.pack_slot_for(c, old) < 0:
		return ["%s has no room in the backpack for the %s." % [c.name, Game.item(old).name]]
	Game.take_from(c, slot)   # one from the stack: a hand holds one
	Game.set_slot(c, Game.SLOT_RHAND, o.item)
	_ev("self", {"what": "equip"})
	if old != 0:
		Game.pack_add(c, old)
	return ["%s readies the %s." % [c.name, Game.item(o.item).name]]


func _turn(i: int, gi: int) -> Array:
	var c: Dictionary = Game.party[i]
	if not is_undead(gi):
		var u := undead_groups()
		if u.is_empty():
			return ["%s raises the holy symbol, but nothing here is undead." % c.name]
		gi = u[0]
	var def: Dictionary = groups[gi].def
	var before := living(gi).size()
	if def.get("invulnerable", false):
		_ev("turn", {"on": _mref(gi, {}), "n": 0})
		return ["%s raises the holy symbol. The %s looks at it, and comes on." % [c.name, def.name]]
	var bonus := Game.ability(c, "magic") + (2 if c.cls == Game.CLERIC else 0)
	if not roll(bonus, 6 + def.lvl / 2):
		_ev("turn", {"on": _mref(gi, {}), "n": 0})
		return ["%s calls on the gods, but the %s keep coming." % [c.name, def.plural]]
	var n := 0
	for m in living(gi).slice(0, Game.my_random(1, 3)):
		m.hp = 0
		n += 1
	_ev("turn", {"on": _mref(gi, {}), "n": before - living(gi).size()})
	return ["%s turns the undead! %s crumble%s to dust." % [c.name, count_name(def, n).capitalize(), "s" if n == 1 else ""]]


func _flee(i: int) -> Array:
	var c: Dictionary = Game.party[i]
	_ev("self", {"what": "flee"})
	for gi in alive_groups():
		if groups[gi].def.get("no_chase", false):
			fled = true
			return ["%s turns and runs, and the rest follow. The %s does not chase you: it goes back to its place, and waits." % [c.name, groups[gi].def.name]]
	var foes := 0
	for gi in alive_groups():
		foes += living(gi).filter(func(m): return m.sleep == 0).size()
	if roll(Game.ability(c, "stealth"), 4 + foes / 2):
		fled = true
		return ["%s finds a way out - the party flees!" % c.name]
	return ["%s looks for a way out, but the monsters block the way." % c.name]


func _hide(i: int) -> Array:
	var c: Dictionary = Game.party[i]
	var bonus := Game.ability(c, "stealth") + (2 if dark and c.race == Game.AELDROE else 0)
	_ev("self", {"what": "hide"})
	if roll(bonus, Game.EASY):
		hidden[i] = 3
		return ["%s slips into the shadows." % c.name]
	return ["%s tries to hide, but is spotted." % c.name]


func _monster(gi: int, m: Dictionary) -> Array:
	if m.hp <= 0:
		return []
	var def: Dictionary = groups[gi].def
	if m.sleep > 0:
		m.sleep -= 1
		if m.sleep == 0:
			_ev("self", {"what": "wake"})
		return ["A %s wakes up." % def.name] if m.sleep == 0 else []
	# The first three in the fight form the front rank and take most of the blows. Someone lying
	# down in the front rank can still be struck (a third as often), and die of it.
	var line_up := []
	for i in Game.party.size():
		if not dead.has(i) and not gone.has(i) and not hidden.has(i):
			line_up.append(i)
	var cand := line_up.filter(func(i): return Game.party[i].hits > 0)
	if cand.is_empty():
		return ["The %s looks around, but finds no one." % def.name]
	var front: Array = line_up.slice(0, 3)
	var t: int = front.pick_random() if Game.my_random(1, 100) <= 75 else cand.pick_random()
	if Game.party[t].hits <= 0 and (not lethal or Game.my_random(1, 3) > 1):
		t = cand.pick_random()
	var c: Dictionary = Game.party[t]
	if def.get("lure", false) and c.hits > 0 and t != host_index() and Game.my_random(1, 10) + nerve(t) < 7:
		# A marsh light: the character follows it out into the reeds, and is out of the fight.
		gone[t] = true
		lured[t] = true
		waver.erase(t)
		_ev("lure", {"on": _pref(t)})
		return ["The %s dances just out of reach... and %s follows it, step by step, out into the reeds!" % [def.name, c.name]]
	if c.hits <= 0:
		var hit := Game.my_random(def.dmg[0], def.dmg[1])
		c.hits -= hit
		_ev("hit", {"on": _pref(t), "dmg": hit, "kill": dead.has(t) or (lethal and c.hits < -death_limit(c)), "ranged": false, "how": ""})
		var art0 := "An" if "AEIOU".contains(def.name[0]) else "A"
		var l0 := "%s %s %s %s, lying on the ground, for %d." % [art0, def.name, def.verb, c.name, hit]
		return [l0 + _check_dead(t)]
	var art := "An" if "AEIOU".contains(def.name[0]) else "A"
	var shoots: bool = def.verb == "shoots"
	var atk: int = def.atk - (3 if undead_ward and def.get("undead", false) else 0)
	if not roll(atk, defence(t)):
		_ev("miss", {"on": _pref(t), "ranged": shoots, "why": "parry" if parry.has(t) else ""})
		if parry.has(t):
			return ["%s %s %s at %s, who parries." % [art, def.name, def.verb, c.name]]
		return ["%s %s %s at %s, but misses." % [art, def.name, def.verb, c.name]]
	if warded.has(t):
		warded.erase(t)
		_ev("miss", {"on": _pref(t), "ranged": shoots, "why": "ward"})
		return ["%s %s %s %s, but the blow turns aside as if caught by an unseen hand." % [art, def.name, def.verb, c.name]]
	var dmg := Game.my_random(def.dmg[0], def.dmg[1])
	c.hits = c.hits - dmg if lethal else maxi(0, c.hits - dmg)
	_ev("hit", {"on": _pref(t), "dmg": dmg, "kill": c.hits <= 0, "ranged": shoots, "how": ""})
	var line := "%s %s %s %s for %d." % [art, def.name, def.verb, c.name, dmg]
	if c.hits <= 0:
		fell[t] = true
		waver.erase(t)
		var d := _check_dead(t)
		line += d if d != "" else " %s falls, badly wounded!" % c.name
	return [line]


## " X is dead." if `t` has gone past their limit below 0 hits (and marks them dead), else "".
func _check_dead(t: int) -> String:
	var c: Dictionary = Game.party[t]
	if lethal and c.hits < -death_limit(c) and not dead.has(t):
		dead[t] = true
		_ev("death", {"on": _pref(t)})
		return " %s is dead." % c.name
	return ""


# ---------------------------------------------------------------- after the fight

## True if the character spent the whole fight hidden.
func hid_all_fight(i: int) -> bool:
	return not seen.has(i) and hidden.has(i)


## Experience for one character: 1% of a raise for a fight at their own power, doubled for each
## level above it, halved for each level below, nothing three or more below. Hiding the whole
## fight gives nothing, falling halves it.
func xp_for(i: int) -> float:
	var c: Dictionary = Game.party[i]
	var diff := level - Game.power(c)
	if diff <= -3 or hid_all_fight(i) or gone.has(i) or dead.has(i):
		return 0.0
	var x := Game.raise_unit(c) * 0.01 * pow(2.0, diff)
	if fell.has(i) or c.hits <= 0:
		x /= 2.0
	return x


## Hands out experience, coins and the odd item. Returns the log lines.
func rewards() -> Array:
	var coins := 0
	for g in groups:
		for m in g.members:
			if m.hp <= 0:
				coins += Game.my_random(g.def.coins[0], g.def.coins[1])
	var gains := []
	for i in Game.party.size():
		if dead.has(i):
			continue
		var c: Dictionary = Game.party[i]
		var x := Game.round_random(xp_for(i))
		Game.gain_xp(c, x)
		var note := ""
		if gone.has(i):
			note = " (fled)"
		elif level - Game.power(c) <= -3:
			note = " (too easy)"
		elif hid_all_fight(i):
			note = " (hid)"
		gains.append("%s %d%s" % [c.name.split(" ")[0], x, note])
	var up := []
	for i in Game.party.size():
		if can_act(i):
			up.append(Game.party[i])
	var lines := after_fight()
	lines.push_front("Experience: " + ", ".join(gains) + ".")
	if up.is_empty():
		return lines
	var each := coins / up.size()
	for c in up:
		Game.add_silver(c, each)
	lines.push_front("Victory!" + (" Each survivor finds %s." % Game.money_string(each) if each > 0 else ""))
	if Game.my_random(1, 100) <= 30:
		var id: int = LOOT.pick_random()
		for c in up:
			if Game.pack_add(c, id):
				lines.append("%s finds %s." % [c.name, "some Arrows" if id == 13 else "a " + Game.item(id).name])
				break
	return lines


## After any fight that wasn't lost: the badly wounded come around with 1 hit, those who fled come
## back, and the dead are mourned (their gear and silver go to the others; see Game.bury).
## Returns the log lines. Call once, at the end.
func after_fight() -> Array:
	var lines := []
	for i in Game.party.size():
		var c: Dictionary = Game.party[i]
		if dead.has(i):
			continue
		if c.hits <= 0:
			if lethal:
				Game.wound(c)
				lines.append("%s comes around, badly wounded: rest at the inn to heal." % c.name)
			else:
				lines.append("%s comes around, bruised." % c.name)
			c.hits = 1
		if gone.has(i):
			lines.append("%s wades back out of the reeds, soaked and dazed." % c.name if lured.has(i)
				else "%s comes back, not meeting anyone's eyes." % c.name)
	var bodies := []
	for i in dead:
		bodies.append(Game.party[i])
	for c in bodies:
		lines.append_array(Game.bury(c))
	dead.clear()
	gone.clear()
	lured.clear()
	waver.clear()
	return lines
