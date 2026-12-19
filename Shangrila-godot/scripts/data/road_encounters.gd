class_name RoadEncounters
extends RefCounted
## Chance meetings on the world map's roads (see "Encounters on the road" in IDEAS.md). On each
## day of travel that has no scene of its own (MarshRoad, NorthRoad), `roll` may pick one: mostly
## a little scene of choices and checks, like the salt cart and the toll bridge, each met only
## once (Game.story.road_seen); sometimes a fight with what lives along that road (wolves,
## goblins, brigands; leeches and reed stalkers in the marsh). The roads: "hills" (Lehan, the
## mines, the old shrine), "marsh" (to Oggal) and "north" (to Aubermont).
## Effects: as MarshRoad.apply, and fight:KEY:N (after the scene, a fight: `take_fight`),
## eat:N (N rations shared out).
## Quest values: road_lion_token (the deserter's token: Voss lets you up the hill),
## road_sheaf_token (the pilgrims' token: the Hollins' almoner talks), road_players.

const CHANCE := 0.3        # each day of a longer trip
const CHANCE_SHORT := 0.2  # a one-day hop (Lehan to the mines)
const STORY_SHARE := 0.7   # of the encounters, how many are scenes rather than fights
const MAX_PER_TRIP := 2

## The scenes: which roads they happen on, and when they can (else always).
const SCENES := {
	"tinker": {"roads": ["hills", "marsh", "north"]},
	"lost_child": {"roads": ["hills", "north"]},
	"storm": {"roads": ["hills", "marsh", "north"]},
	"fortune": {"roads": ["hills", "marsh", "north"]},
	"old_stone": {"roads": ["hills", "marsh"]},
	"goblin_camp": {"roads": ["hills"]},
	"false_toll": {"roads": ["marsh"]},
	"eel_net": {"roads": ["marsh"]},
	"players": {"roads": ["north"]},
	"pilgrims": {"roads": ["north"]},
	"deserter": {"roads": ["north"]},
	"courier": {"roads": ["north"]},
	"grey_diggers": {"roads": ["north"]},
}
## The fights: what lives along each road.
const FIGHTS := {
	"hills": [["wolf", 3], ["goblin", 3], ["brigand", 2]],
	"marsh": [["bog_leech", 4], ["reed_stalker", 2], ["marsh_light", 3], ["mire_toad", 1]],
	"north": [["wolf", 5], ["brigand", 3], ["orc", 2]],
}

const PIM := {"name": "Old Pim", "race": "Human",
	"look": {"skin": "#c89a74", "hair": "#d8d0c0", "cloth": "#6a4a2a", "legs": "#3a2a1a", "hat": true, "beard": true}}
const MOTHER := {"name": "A farmer's wife", "race": "Human",
	"look": {"skin": "#e0b494", "hair": "#8a5a2a", "cloth": "#7a5a3a", "legs": "#3a2a20", "apron": true}}
const SALLOW := {"name": "Mother Sallow", "race": "Human",
	"look": {"skin": "#c8a88a", "hair": "#e8e4dc", "cloth": "#3a4a2a", "legs": "#2a3020", "hood": true}}
const TOLLMAN := {"name": "A toll man", "race": "Human",
	"look": {"skin": "#c09070", "hair": "#3a2a1a", "cloth": "#4a4030", "legs": "#2a2418", "beard": true}}
const FISHER := {"name": "A Thuug fisher", "race": "Thuug",
	"look": {"skin": "#6a8a5a", "cloth": "#4a5a3a", "legs": "#3a4a2a"}}
const FENNICK := {"name": "Master Fennick", "race": "Human",
	"look": {"skin": "#e8c0a0", "hair": "#a03a2a", "cloth": "#7a2a4a", "legs": "#3a1a2a", "hat": true}}
const PILGRIM := {"name": "A pilgrim in grey", "race": "Human",
	"look": {"skin": "#e0c0a0", "hair": "#6a5a4a", "cloth": "#6a6c70", "legs": "#3a3c40", "hood": true}}
const DESERTER := {"name": "A deserter", "race": "Human",
	"look": {"skin": "#d8a880", "hair": "#5a3a1a", "cloth": "#8a2a22", "legs": "#3a2a20"}}
const COURIER := {"name": "A courier", "race": "Human",
	"look": {"skin": "#e0b898", "hair": "#2a2420", "cloth": "#4a3a2a", "legs": "#2a221c", "hat": true}}

static var _fight: Array = []   # the fight a scene asked for (fight:KEY:N), taken after it
static var forced := ""   # the tour: the next roll gives this
static var enabled := true   # off under the tour (but for its "roads" part), so its dice stay fixed


static func cast() -> Dictionary:
	var c := MarshRoad.cast()
	c["pim"] = PIM
	c["mother"] = MOTHER
	c["sallow"] = SALLOW
	c["tollman"] = TOLLMAN
	c["fisher"] = FISHER
	c["fennick"] = FENNICK
	c["pilgrim"] = PILGRIM
	c["deserter"] = DESERTER
	c["courier"] = COURIER
	return c


static func _host() -> String:
	return Game.story.get("host", "")


static func _first(c: Dictionary) -> String:
	return c.name.split(" ")[0]


static func _fx(fx: String) -> Dictionary:
	return {"fx": fx, "wait": 0.1}


static func q(key: String) -> String:
	return LehanQuests.get_q(key)


static func _of_race(race: int) -> Dictionary:
	for c in Game.party:
		if c.race == race and LehanQuests.key_of(c) != _host():
			return c
	return {}


static func _speaker(c: Dictionary) -> String:
	return LehanQuests.key_of(c)


## Which road a trip is on.
static func road(from: String, to: String) -> String:
	if "aubermont" in [from, to]:
		return "north"
	if "marsh_shrine" in [from, to]:
		return "marsh"
	return "hills"


## What happens on this day of the trip, if anything: a scene's key, "fight:KEY:N", or "".
static func roll(road_key: String, days: int) -> String:
	if forced != "":
		var f := forced
		forced = ""
		return f
	if not enabled or _host() == "" or not Game.story.get("road_done", false):
		return ""
	if Game.rng.randf() >= (CHANCE_SHORT if days == 1 else CHANCE):
		return ""
	return pick(road_key)


## An encounter for this road, chance aside: an unseen scene most of the time, else a fight.
static func pick(road_key: String) -> String:
	var seen: Array = Game.story.get("road_seen", [])
	var scenes: Array = SCENES.keys().filter(func(k): return road_key in SCENES[k].roads and not k in seen)
	var fights: Array = FIGHTS.get(road_key, []) if Game.party.size() >= 2 else []
	if not scenes.is_empty() and (fights.is_empty() or Game.rng.randf() < STORY_SHARE):
		return scenes[Game.rng.randi() % scenes.size()]
	if fights.is_empty():
		return ""
	var f: Array = fights[Game.rng.randi() % fights.size()]
	return "fight:%s:%d" % [f[0], f[1]]


## The fight a scene asked for ([] if none), for a BattleWindow.
static func take_fight() -> Array:
	var f := _fight
	_fight = []
	return f


static func fight_title(key: String) -> String:
	if key == "false_toll":
		return "The toll men!"
	if key == "grey_diggers":
		return "The grey men!"
	if key == "goblin_camp":
		return "Goblins!"
	return "Attacked on the road!"


## The effects (see the top of the file). Returns a line for the log, or "".
static func apply(fx: String) -> String:
	if fx.begins_with("fight:"):
		var p := fx.split(":")
		_fight = [{"key": p[1], "n": int(p[2])}]
		return ""
	if fx.begins_with("hurthost:"):
		for c in Game.party:
			if LehanQuests.key_of(c) == _host():
				c.hits = maxi(1, c.hits - int(fx.substr(9)))
		return ""
	if fx.begins_with("eat:"):
		var l := MarshRoad.apply("steal:" + fx.substr(4))
		return l.replace("gone", "shared")
	return MarshRoad.apply(fx)


## The scene for a key (marked as met), or the lead-in to a fight.
static func scene(key: String) -> Array:
	if key.begins_with("fight:"):
		return _beasts(key)
	if not Game.story.has("road_seen"):
		Game.story["road_seen"] = []
	if not key in Game.story.road_seen:
		Game.story.road_seen.append(key)
	match key:
		"tinker": return _tinker()
		"lost_child": return _lost_child()
		"storm": return _storm()
		"fortune": return _fortune()
		"old_stone": return _old_stone()
		"goblin_camp": return _goblin_camp()
		"false_toll": return _false_toll()
		"eel_net": return _eel_net()
		"players": return _players()
		"pilgrims": return _pilgrims()
		"deserter": return _deserter()
		"courier": return _courier()
		"grey_diggers": return _grey_diggers()
	return []


## After a fight a scene led into.
static func after_fight(key: String, result: String) -> Array:
	var won := result == "won"
	match key:
		"false_toll":
			return [{"n": "The toll men run off into the reeds, one of them without his boots. The rope stays where it fell." if won
				else "The toll men take their toll after all, and then some, and leave you in the mud."}]
		"grey_diggers":
			if won:
				return [{"n": "The grey men break and run for the hedge, leaving the cart. The stone stays where it stood, a little more crooked than before."},
					_fx("q:road_stone_saved=1"), _fx("xp:%s" % LehanQuests.CHECK_XP)] \
					+ ([{"sp": "It stays. One piece of me, at least, stays where it was put."}] if _host() != "" else [])
			return [{"n": "When you can stand again, the cart is gone, and so is the stone. There's a pale, square scar in the grass where it stood."}]
		"goblin_camp":
			return [{"n": "The goblins scatter into the scrub, squealing. Their fire goes on burning without them." if won
				else "The goblins strip you of whatever shines and are gone before you're on your feet."}]
	return [{"n": "The road is quiet again." if won else "It takes the rest of the day to limp on."}]


# ---------------------------------------------------------------- fights

static func _beasts(key: String) -> Array:
	var p := key.split(":")
	var kind := p[1]
	var lead: String = {
		"wolf": "A howl, close, then another answering it. Grey shapes slip out of the trees on both sides of the road, heads low.",
		"goblin": "Arrows that are mostly sticks whistle out of a thicket, and goblins come tumbling after them, shrieking.",
		"brigand": "A tree comes down across the road behind you with a crash, and men with cudgels and old swords step out of the hedges.",
		"orc": "Two orcs stand up out of the long grass where they've been lying, as if they'd been waiting for you in particular.",
		"bog_leech": "Something fat and black slides up out of the ditch onto the causeway. Then another, and another.",
		"reed_stalker": "The reeds part without a sound, and something tall and thin and patient steps out of them.",
		"marsh_light": "Lights come drifting over the black water toward the causeway, pale and pretty and much too fast.",
		"mire_toad": "What you took for a mossy hummock opens a mouth as wide as a cart.",
	}.get(kind, "Something comes at you out of the wild.")
	return [{"n": lead}, _fx(key)]


# ---------------------------------------------------------------- the scenes

## Each speaker haggles with Pim their own way.
const TINKER_HAGGLE_LINES := {
	"joss": "Two silver for the lot, and the news on top. Take it, old man. It's a fair offer from a fair face.",
	"maera": "Two silver for all of them. And the news. That's my offer.",
	"ommuk": "Two silver for all your herbs, friend, and the news as a gift. A thing shared grows.",
	"ithrae": "Two silver for all of the herbs, and the news. It's less than they're worth, I know. It's what we can spare.",
	"tikkat": "Two silver for the whole lot! And the news. News is free, you said so. I heard you.",
	"lisbet": "Two silver for the lot, sweet, and you tell us the news for the pleasure of our company.",
	"skee": "Two silver. All the herbs. And the news. Skee likes to know what is coming down the road.",
	"boddo": "Two silver. All the herbs. And the news. Boddo pays fair.",
}


## A tinker with a donkey: herbs to buy (or haggle for), and the news.
static func _tinker() -> Array:
	var news := [
		"They say the Lehan council's got debts up north it can't pay. The Ferrants, in Aubermont, it's owed to. Bankers. They never forget a copper.",
		"There's something moving in the marshes past Oggal, they say. The Thuug won't fish the far pools any more.",
		"Founders' Night in Aubermont, every year, and every year somebody important falls down drunk in a fountain. I'd go, if I were you.",
		"Grey cloaks on the roads this year. Polite. Ask about old stones. I sell them nothing; they buy nothing. Cold sort of customers.",
		"Wolves are bad on the north road this winter. Don't sleep without a fire.",
	]
	return [
		{"n": "A donkey stands in the road with more pots on it than donkey, and beside it a tinker sits on a milestone mending a kettle."},
		{"s": "pim", "t": "Pots mended, knives ground, herbs for a silver and news for free. Old Pim, at your service, which is more than the road usually is."},
		{"choice": "tinker", "options": [
			{"t": "Buy herbs: an Alnon Leaf and an Alman Root (2 silver).", "silent": true, "tip": "Needs 2 silver in the party purse",
				"after": [_fx("pay:2"), _fx("item:28"), _fx("item:29"), {"s": "pim", "t": "Chew the leaf, put the root on the cut. Not the other way round. People do."},
					{"n": "(You get an Alnon Leaf and an Alman Root.)"}]},
			{"t": "Two silver for all of those herbs, and you throw in the news.", "lines": TINKER_HAGGLE_LINES, "try": LehanQuests.attempt("road_tinker_haggle", "talk", Game.NORMAL),
				"tip": "Haggle for the lot: two silver, if it works, for more than that",
				"pass": [{"s": "pim", "a": "clutching his chest", "t": "Robbery, on the open road! ...Oh, take them. You've a face I'd hate to argue with."},
					_fx("pay:2"), _fx("item:28"), _fx("item:28"), _fx("item:29"), _fx("item:29"),
					{"s": "pim", "t": news[Game.rng.randi() % news.size()]},
					{"n": "(You get two Alnon Leaves and two Alman Roots.)"}],
				"fail": [{"s": "pim", "t": "Two silver for two herbs, and I'm being generous already. Good day to you."}]},
			{"t": "Ask for the news.", "silent": true, "after": [{"s": "pim", "t": news[Game.rng.randi() % news.size()]}]},
			{"t": "Go on.", "silent": true, "after": [{"s": "pim", "t": "Mind the potholes. And the wolves."}]},
		]},
	]


## A farmer's boy gone after a strayed goat: tracking him down.
static func _lost_child() -> Array:
	var found := [{"s": "mother", "t": "Tobin! You- I'll- oh, come here."},
		{"n": "She makes you take a cheese and half a loaf, and won't hear a word against it."},
		_fx("item:30"), _fx("item:50"), _fx("xp:%s" % LehanQuests.CHECK_XP), {"n": "(You get a Cheese and a Bread.)"}]
	var lost := [{"n": "You search the copses and ditches until the light goes. When you trudge back, the boy is sitting on the farmhouse step eating supper, and the goat with him."},
		_fx("tired:10"), {"s": "mother", "t": "He walked home by himself. But thank you. Truly."}, {"n": "(A long day: −10 Endurance each.)"}]
	return [
		{"n": "A woman runs out of a field toward you, skirts muddy to the knee, calling a name: Tobin."},
		{"s": "mother", "t": "My boy. He went after the goat at first light, and it's past noon. Have you seen him? Seven, with a red cap. Please."},
		{"choice": "lost_child", "options": [
			{"t": "Follow his tracks from the field gate.", "silent": true,
				"try": LehanQuests.attempt("road_lost_child_track", "survival", Game.NORMAL, 0, "", true),
				"pass": [{"n": "{who} finds small boot prints in the mud by the gate, and goat prints, and follows both through two hedges and up a brook to a hollow where a boy in a red cap lies fast asleep against a goat."}] + found,
				"fail": lost},
			{"t": "Climb the hill and look for the red cap.", "silent": true, "try": LehanQuests.attempt("road_lost_child_look", "perception", Game.HARD),
				"pass": [{"n": "From the hilltop {who} spots a speck of red far down by the brook, not moving. It turns out to be asleep."}] + found,
				"fail": lost},
			{"t": "We can't stop. Wish her luck.", "silent": true,
				"after": [{"n": "She doesn't hear you. She's already running on, calling."}]},
		]},
	]


## A storm on the road: shelter, or soaked through.
static func _storm() -> Array:
	return [
		{"n": "By afternoon the sky has gone the colour of a bruise. The first drops are as big as coins, and then the wind gets up and the world goes grey and loud."},
		{"choice": "storm", "options": [
			{"t": "Find shelter before it breaks.", "silent": true,
				"try": LehanQuests.attempt("road_storm_shelter", "survival", Game.NORMAL, 0, "", true), "tip": "Whoever tries leads the way.",
				"pass": [{"n": "{who} leads you off the road at a run to a hollow under an overhang, dry as a cupboard. You sit out the storm with your backs to the rock, listening to it miss you."},
					_fx("xp:%s" % LehanQuests.CHECK_XP)],
				"fail": [{"n": "The barn {who} was sure of turns out to have no roof. You're soaked to the skin, and the wind is cold."},
					_fx("tired:15"), {"n": "(Soaked and chilled: −15 Endurance each.)"}]},
			{"t": "Heads down, and push on through it.", "silent": true,
				"after": [{"n": "You walk into it, heads down, for three hours. Nobody says anything; there's nothing to say that the rain wouldn't drown."},
					_fx("tired:10"), {"n": "(−10 Endurance each.)"}]},
		]},
	]


## A hedge witch who reads hands, and reads more than hands in the host's.
static func _fortune() -> Array:
	var host := _host()
	var out: Array = [
		{"n": "A cottage leans against the road's edge with herbs drying in every window. An old woman sits in the doorway shelling peas into her apron."},
		{"s": "sallow", "t": "Mother Sallow reads hands, a silver a palm. Good news, mostly. Bad news costs the same, but I don't like to give it."},
	]
	var hand: Array = [_fx("pay:1"), {"n": "She takes %s's hand, turns it to the light, and stops smiling." % LehanQuests.host_first()}]
	if host != "":
		hand.append({"s": "sallow", "t": "Two lines of life in one hand. That's not a thing I've seen. One's yours, and short and plain like anybody's. The other's old. Very old. It goes back and back off the edge of the palm."})
		hand.append({"s": "sallow", "a": "letting go, quickly", "t": "It wants something back that was never its own. Keep your money. I don't want a silver from that hand."})
		hand.append(_fx("silver:1"))
		hand.append({"sp": "She saw me. An old woman with peas in her apron, and she saw me."})
		hand.append({"sp": "Never my own? Everything was mine. Everything."})
	else:
		hand.append({"s": "sallow", "t": "A long road, and a short rest at the end of it. That's all the hand says. Hands are close."})
	out.append({"choice": "fortune", "options": [
		{"t": "Let her read the hand of %s (1 silver)." % LehanQuests.host_first(), "silent": true, "tip": "Needs 1 silver in the party purse", "after": hand},
		{"t": "Thank her, and go on.", "silent": true, "after": [{"s": "sallow", "t": "As you like. The peas won't shell themselves."}]},
	]})
	return out


## An old ring-carved stone in a field: a little shrine of the spirit's own time.
static func _old_stone() -> Array:
	var host := _host()
	var out: Array = [
		{"n": "In a field off the road a stone stands at a slant, half swallowed by brambles: grey, carved in rings of lines, older than any farm. Like the roadside shrine where the spirit woke, only small, no higher than a child."},
	]
	if host != "":
		out.append({"sp": "I know these. They put one up wherever I stopped on a journey. There were hundreds. I thought they'd all be gone."})
	var opts: Array = [
		{"t": "Read the carving.", "silent": true, "try": LehanQuests.attempt("road_old_stone_read", "lore", Game.NORMAL, 0, "", true),
			"pass": [{"n": "{who} clears the brambles and traces the rings: an old way of writing, letters set in circles. \"Here the king drank, and the water was sweet ever after.\""},
				_fx("xp:%s" % LehanQuests.CHECK_XP)] + ([{"sp": "A well. There was a well. I was thirsty, and someone brought me water in a wooden cup, and knelt."}] if host != "" else []),
			"fail": [{"n": "{who} clears the brambles, but the rings are worn past reading."}]},
	]
	if host != "":
		opts.append({"t": "Let %s lay a hand on it." % LehanQuests.host_first(), "silent": true,
			"after": [{"n": "The stone is warm, though the day isn't. For a moment the field is full of people, a road crowded with them, all looking one way, toward someone on a white horse."},
				{"n": "Then it's an empty field again, and %s is sitting in the brambles with a nosebleed." % LehanQuests.host_first()},
				_fx("hurthost:2"), _fx("xp:%s" % LehanQuests.CHECK_XP),
				{"sp": "They came out to see me. All of them. Whole villages, to watch me ride past."}]})
	opts.append({"t": "Leave it be.", "silent": true, "after": []})
	out.append({"choice": "old_stone", "options": opts})
	return out


## A goblin camp, just left: a look round it, or an ambush for when they come back.
static func _goblin_camp() -> Array:
	return [
		{"n": "In a hollow just off the road a campfire is still smoking, ringed with gnawed bones and a smell that is all goblin. Whoever made it can't be far."},
		{"choice": "goblin_camp", "options": [
			{"t": "Search the camp, quickly.", "silent": true, "try": LehanQuests.attempt("road_goblin_camp_search", "perception", Game.NORMAL),
				"pass": [{"n": "Under a flat stone by the fire {who} finds what goblins hide under flat stones: a greasy pouch of somebody else's coins."},
					_fx("silver:5"), _fx("xp:%s" % LehanQuests.CHECK_XP), {"n": "(You get 5 silver.)"}],
				"fail": [{"n": "Bones, rags, a broken knife. And then a shriek from the scrub: they're back."}, _fx("fight:goblin:3")]},
			{"t": "Wait for them in the bushes.", "silent": true,
				"after": [{"n": "You don't wait long. Three goblins come back over the rise arguing about a chicken, and walk straight into you."}, _fx("fight:goblin:3")]},
			{"t": "Leave quietly.", "silent": true, "after": [{"n": "You leave the fire smoking and walk faster for a mile."}]},
		]},
	]


## Each speaker calls the bluff their own way.
const TOLL_BLUFF_LINES := {
	"joss": "Oggal toll, is it? Fine. We'll pay it to Orrun himself, and tell him who sent us. Names, lads?",
	"maera": "Fine. We'll pay it at Oggal. To Orrun. With your names. So what are they?",
	"ommuk": "A toll for Oggal. Then we will pay it at Oggal, to Orrun. He is an old friend. He will want to know who keeps his road. Your names?",
	"ithrae": "Then we'll pay it in Oggal, to Orrun, and tell him whom we owed it to. What are your names?",
	"tikkat": "Oh, a toll! Lovely. We'll pay it at Oggal, to Orrun, and tell him all about you. What are your names? Spell them.",
	"lisbet": "Course, love. We'll pay it at Oggal, to Orrun, and give him your names. Go on. What are they?",
	"skee": "Toll for Oggal. Skee will pay at Oggal. To Orrun. Skee will say your names. What are your names?",
	"boddo": "Oggal toll. Boddo pays it at Oggal. To Orrun. Boddo tells him your names. Names?",
}


## A rope across the causeway and two men with clubs: "Oggal toll".
static func _false_toll() -> Array:
	var thuug := _of_race(Game.THUUG)
	var diff := Game.EASY if not thuug.is_empty() else Game.NORMAL
	var fee := 3 * Game.party.size()
	var out: Array = [
		{"n": "Halfway along the causeway a rope is stretched across the road at knee height, and two men sit on a log beside it with clubs across their knees."},
		{"s": "tollman", "t": "Oggal toll. Three a head. Keeps the causeway up, see."},
	]
	if not thuug.is_empty():
		out.append({"s": _speaker(thuug), "t": "There is no toll on the causeway. There never has been. Orrun would put these two in the river."})
	out.append({"choice": "false_toll", "options": [
		{"t": "Pay them (%d silver)." % fee, "silent": true, "tip": "Needs %d silver in the party purse" % fee,
			"after": [_fx("pay:%d" % fee), {"s": "tollman", "a": "dropping the rope", "t": "Pleasure doing business."}]},
		{"t": "Toll for Oggal. Fine. We'll pay it at Oggal, to Orrun, and mention your names. What are your names?",
			"lines": TOLL_BLUFF_LINES, "try": LehanQuests.attempt("road_false_toll_bluff", "talk", diff), "tip": "Call their bluff. Easier with a Thuug along, who knows there's no toll.",
			"pass": [{"n": "The two look at each other, and at your weapons, and remember somewhere else they ought to be."},
				_fx("xp:%s" % LehanQuests.CHECK_XP)],
			"fail": [{"s": "tollman", "a": "getting up", "t": "Names? Here's one: Trouble."}, _fx("fight:brigand:2")]},
		{"t": "Step over the rope.", "silent": true, "after": [{"s": "tollman", "t": "Wrong answer."}, _fx("fight:brigand:2")]},
	]})
	return out


## Two Thuug fishers whose net has caught on something sunk.
static func _eel_net() -> Array:
	var thuug := _of_race(Game.THUUG)
	var out: Array = [
		{"n": "Out on the black water beside the causeway, two Thuug in a punt are fighting a net that has caught on something sunk. The punt tips further with every heave."},
	]
	if not thuug.is_empty():
		out.append({"s": _speaker(thuug), "t": "They're saying the old pile has the net. There's a drowned post down there from a house nobody remembers."})
	out.append({"choice": "eel_net", "options": [
		{"t": "Wade in and free the net.", "silent": true, "try": LehanQuests.attempt("road_eel_net", "toughness", Game.NORMAL),
			"pass": [{"n": "{who} wades in to the chest, finds the snag by feel, and heaves. The net comes free, heavy and writhing with eels."},
				{"s": "fisher", "t": "Hoo. Good arms. Take some. No, take more. We've had a better morning than we deserve."},
				_fx("item:51"), _fx("item:51"), _fx("item:51"), _fx("xp:%s" % LehanQuests.CHECK_XP), {"n": "(You get 3 Dried Fish.)"}],
			"fail": [{"n": "{who} wades in, slips on something soft, and goes under. The net comes free in the end, mostly because the Thuug cut it."},
				_fx("hurtone:3"), {"s": "fisher", "t": "Kind. Wet, but kind. Here."}, _fx("item:51"), {"n": "(You get a Dried Fish.)"}]},
		{"t": "Wave, and go on.", "silent": true, "after": [{"s": "fisher", "t": "Hoo! Hoo! ...No, never mind."}]},
	]})
	return out


## Each speaker objects their own way; the pass goes on with how it really went.
const PLAYERS_TELL_LINES := {
	"joss": "That's not how it went. Not even close.",
	"maera": "No. That's not how it happened.",
	"ommuk": "A good story. But the tree did not grow that way.",
	"ithrae": "It didn't happen like that. I'm sorry. It was sadder.",
	"tikkat": "Wait, wait. That's all wrong. Lovely chicken, though.",
	"lisbet": "Lovely, sweet. Only it didn't happen like that.",
	"skee": "No. Skee's grandmother told it different. That is not how it was.",
	"boddo": "No. Not like that. Boddo knows the old story.",
}


## A troupe of players rehearsing "The Tyrant's Fall" for Founders' Night.
static func _players() -> Array:
	var host := _host()
	var out: Array = [
		{"n": "In a meadow by the road a painted cart has let one side down into a stage. A banner across it: THE TYRANT'S FALL, OR, THE FIVE GOOD LORDS. Four players in tin crowns and rope beards are rehearsing to nobody."},
		{"s": "fennick", "t": "An audience! Sit, sit, it's free, we need the practice. Fennick's Players, bound for Founders' Night in Aubermont, where the money is."},
		{"n": "The tyrant is a fat man in a gold paper crown who roars, eats a whole roast chicken, and kicks a dog made of a mop. The five good lords trick him into a box, which is a laundry basket, and sit on the lid and sing."},
	]
	if host != "":
		out.append({"sp": "That's not- I never- I wasn't fat. I didn't have a dog. The crown was iron. Iron!"})
	out.append({"choice": "players", "options": [
		{"t": "Laugh and clap.", "silent": true,
			"after": [{"s": "fennick", "a": "bowing to the grass", "t": "Thank you, thank you! The chicken's real, you know. We eat it after."}, _fx("q:road_players=clapped")]
				+ ([{"sp": "You clapped."}] if host != "" else [])},
		{"t": "It didn't happen like that.", "lines": PLAYERS_TELL_LINES, "try": LehanQuests.attempt("road_players_tell", "lore", Game.NORMAL),
			"tip": "Tell him how it really went, if you know the old stories.",
			"pass": [{"n": "\"The crown was plain iron, not gold,\" {who} goes on. \"He had no dog. And the lords didn't use a box. They used his own keys.\""},
				{"s": "fennick", "a": "staring", "t": "His own keys. Oh, that's good. That's horribly good. Where did you read that?"},
				{"n": "He writes it down on the back of a playbill."},
				_fx("q:road_players=told"), _fx("xp:%s" % LehanQuests.CHECK_XP)]
				+ ([{"sp": "Somebody, somewhere, will see it right. Once."}] if host != "" else []),
			"fail": [{"s": "fennick", "t": "Nothing in a play happened like that, friend. That's why people pay."}]},
		{"t": "Leave a silver in the hat.", "silent": true, "tip": "Needs 1 silver in the party purse",
			"after": [_fx("pay:1"), {"s": "fennick", "t": "A patron! Come and find us on Founders' Night. Front row."}, _fx("q:road_players=paid")]},
	]})
	return out


## Pilgrims of House Hollin in grey, going to Aubermont for their mourning.
static func _pilgrims() -> Array:
	var host := _host()
	var pious: Dictionary = {}
	for c in Game.party:
		if "Pious" in c.get("traits", []):
			pious = c
			break
	var out: Array = [
		{"n": "A slow line of people in grey comes up the road toward Aubermont, on foot, though some have the boots of people who usually ride. They sing as they go: a slow hymn with no name in it."},
	]
	if q("aub_sheaf") == "mourners":
		out.append({"n": "(The Hollins' mourning grey.)"})
	if host != "":
		out.append({"sp": "I know that hymn. They sang it at my crowning. Not this slow."})
	out.append({"s": "pilgrim", "t": "Walk with us a little, if you're going north. We go to keep a mourning."})
	var opts: Array = [
		{"t": "Walk with them, and ask whom they mourn.", "silent": true,
			"after": [{"s": "pilgrim", "t": "A king the songs got wrong. That's all I'll say on the open road. In the city we don't say even that."},
				{"n": "At the crossroads they share their bread with you before they turn off."},
				_fx("item:50"), _fx("item:50"), {"n": "(You get 2 Bread.)"}]},
	]
	if not pious.is_empty():
		opts.append({"t": "Let %s pray with them." % _first(pious), "silent": true,
			"after": [{"n": "%s falls in with them and sings, slowly, the words coming from somewhere. When the hymn ends the oldest of them takes %s's hand." % [_first(pious), _first(pious)]},
				{"s": "pilgrim", "t": "You know it. Hardly anyone knows it. Here: show this at the Hollins' gate in Aubermont, if you're ever there. They'll talk to you."},
				{"n": "(A worn copper token: a crown in a ring. The Hollins' almoner will talk to you.)"},
				_fx("q:road_sheaf_token=1"), _fx("xp:%s" % LehanQuests.CHECK_XP)]})
	opts.append({"t": "Let them pass.", "silent": true, "after": [{"n": "The hymn goes on up the road after them for a long time."}]})
	out.append({"choice": "pilgrims", "options": opts})
	return out


## A deserter from the Aldanes' hired swords, sitting in a ditch.
static func _deserter() -> Array:
	var host := _host()
	var food := Game.food_days() > 0.0
	var out: Array = [
		{"n": "A man in a torn red tabard with a lion stitched on the chest sits in the ditch eating a raw turnip. He sees your steel and doesn't run; he only sighs."},
		{"s": "deserter", "t": "Going to hand me in? The Aldanes pay a silver a head for deserters. I signed on to stand at a feast door in Aubermont looking grand. Then they started drilling us to go through doors. Somebody's door, on Founders' Night."},
		{"s": "deserter", "t": "I don't storm noble houses for a silver a day. Nobody told me which, and I didn't want to know."},
	]
	if host != "":
		out.append({"sp": "Forty swords for a feast. Somebody on that hill means to settle something."})
	var opts: Array = []
	if food:
		opts.append({"t": "Share your food with him.", "silent": true,
			"after": [_fx("eat:1"), {"s": "deserter", "t": "That's- thank you. Here. I won't need it now."},
				{"n": "He presses a brass token into your hand: a lion's head."},
				{"s": "deserter", "t": "Gets you past the hill gate, if anyone asks. Show it to Voss and say the Aldanes hired you. He won't look twice."},
				_fx("q:road_lion_token=1"), {"n": "(An Aldane token, a lion stamped in brass: the hill gate in Aubermont will let you through.)"}]})
	opts.append({"t": "Take him back for the bounty (a silver).", "silent": true,
		"after": [{"s": "deserter", "t": "...Fair enough. It's a hard road."},
			{"n": "At the next farm you leave him with the bailiff, who pays a silver and doesn't look either of you in the eye."},
			_fx("silver:1")] + ([{"sp": "A silver. For a man who didn't want to break down a door."}] if host != "" else [])})
	opts.append({"t": "Leave him to his turnip.", "silent": true, "after": [{"s": "deserter", "t": "Bless you. Mind the wolves."}]})
	out.append({"choice": "deserter", "options": opts})
	return out


## A courier with a lame horse, carrying letters for the Ferrants.
static func _courier() -> Array:
	return [
		{"n": "A courier in a mud-spattered coat stands in the road holding the bridle of a horse that won't put its off forefoot down."},
		{"s": "courier", "t": "Stone in the hoof, and I've letters for Aubermont that should have been there yesterday. Anyone know horses?"},
		{"choice": "courier", "options": [
			{"t": "Look at the hoof.", "silent": true, "try": LehanQuests.attempt("road_courier_hoof", "survival", Game.NORMAL, 0, "", true),
				"pass": [{"n": "{who} lifts the hoof, finds the stone wedged against the frog, and levers it out with a knife point. The horse puts its foot down and sighs."},
					{"s": "courier", "t": "You've saved my hide. Here: three silver, and the news free. These are dunning letters for the Ferrants, if you want to know. Half the hill owes the Ferrants, and the Ferrants owe the other half. Somebody's going to fall."},
					_fx("silver:3"), _fx("xp:%s" % LehanQuests.CHECK_XP), {"n": "(You get 3 silver.)"}],
				"fail": [{"n": "{who} pokes at the hoof until the horse objects, firmly."},
					{"s": "courier", "t": "Thanks for trying. I'll walk her. It'll be a long walk."}]},
			{"t": "Wish him luck.", "silent": true, "after": [{"s": "courier", "t": "Luck. I'll need a cartload."}]},
		]},
	]


## Grey men digging up an old ring-carved stone, a cart waiting to take it north.
static func _grey_diggers() -> Array:
	var host := _host()
	var out: Array = [
		{"n": "In a field off the road three men in grey cloaks are digging round the foot of an old standing stone, carved in rings. A cart waits by the hedge with straw in the back."},
	]
	if host != "":
		out.append({"sp": "Another of mine. They're pulling them up, one by one, like teeth."})
	out.append({"choice": "grey_diggers", "options": [
		{"t": "Creep close and listen.", "silent": true, "try": LehanQuests.attempt("road_grey_diggers_listen", "stealth", Game.NORMAL),
			"tip": "Whoever tries goes alone.",
			"pass": [{"n": "{who} crawls along the ditch to within a few yards of them."},
				{"n": "\"...on the hill by Founders' Night, he says, every one we can find. All of them under the one roof, and the door shut on the lot.\" \"Whose roof?\" \"You don't ask that. Dig.\""},
				_fx("q:road_diggers=heard"), _fx("xp:%s" % LehanQuests.CHECK_XP),
				{"n": "(The grey men are gathering the old stones on the hill in Aubermont, under one roof, by Founders' Night.)"}],
			"fail": [{"n": "A twig breaks under {who}. Three grey hoods come up at once."}, _fx("fight:brigand:3")]},
		{"t": "Drive them off.", "silent": true, "after": [{"n": "They see you coming and don't run. They put down their spades and pick up something else."}, _fx("fight:brigand:3")]},
		{"t": "Let them be.", "silent": true, "after": [{"n": "By the time you look back from the next rise, the stone is on the cart."}]},
	]})
	return out
