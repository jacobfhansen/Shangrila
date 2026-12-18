class_name SkeeQuest
extends RefCounted
## Skee's lights, a Lehan quest (see LehanQuests and IDEAS.md). Skee, a Nisk rat-catcher, saw blue
## lights in the old tunnels under the town, dropped his bag and ran. Someone should look.
##
## The way down is under the tannery on Tanners' Row (pick the grate, talk the tanner round, find
## the loose drain, or pay her). Below (LehanTunnels, walked in 3D): a rat nest, a collapse, Skee's
## bag, and the chamber of the lights: the shattered remains of an old figure, maybe crowned like
## the shrine's stone head, a few shards still glowing. Then Skee has to be persuaded that it isn't
## ghosts; what was found down there helps.
##
## Quest values: skee = going / seen / done; skee_way (the way down is open); skee_tried_spirit;
## skee_rats, skee_collapse, skee_bag; skee_lore, skee_ward, skee_touched; skee_ask_<way>.

const TANNER_FEE := 5


static func _host() -> String:
	return LehanQuests.host_key()


static func _say(t: String) -> Dictionary:
	return {"s": _host(), "t": t}


static func _fx(f: String) -> Dictionary:
	return {"fx": f, "wait": 0.1}


static func _q(k: String) -> String:
	return LehanQuests.get_q(k)


## Where a check's bonus comes from, for its tooltip.
static func _why(parts: Array) -> String:
	return ", ".join(parts.filter(func(p): return p != ""))


static func _learned_why(bonus: int) -> String:
	return "learned from failed tries +%d" % bonus if bonus > 0 else ""


static func _helped_why(helpers: int, bonus: int) -> String:
	return _why(["helped by the rest of the party +%d" % helpers if helpers > 0 else "", _learned_why(bonus)])


static func _first(c: Dictionary) -> String:
	return c.name.split(" ")[0]


static func collapse_passed() -> bool:
	return _q("skee_collapse") != ""


static func bag_taken() -> bool:
	return _q("skee_bag") != ""


static func rats_done() -> bool:
	return _q("skee_rats") != ""


static func way_open() -> bool:
	return _q("skee_way") != ""


# ---------------------------------------------------------------- Skee in the square

static func talk() -> Array:
	match _q("skee"):
		"":
			return _offer()
		"going":
			return [{"s": "skee", "t": "The tannery, on Tanners' Row. The old cellar steps. Mind the rats. Skee did not."}]
		"seen":
			return _persuade()
	return []


static func _offer() -> Array:
	var out: Array = [
		{"s": "skee", "t": "Rats, rats, rats. One silver for a dozen tails, and the council pays late."},
		{"s": "skee", "t": "Not the rats that worry Skee. Lights, down in the old tunnels under the town. Blue ones. Where no lamp should be."},
		{"i": "Old tunnels under the town. The spirit remembers the streets that felt laid over older ones."},
		{"s": "skee", "t": "Skee went down by the tannery on Tanners' Row. Saw the lights. Dropped Skee's bag and ran. Skee is not proud of it."},
		{"s": "skee", "t": "Someone should look. Someone who is not Skee."},
	]
	out.append_array(LehanQuests.errand_comment())
	var go: Array = [_fx("q:skee=going"), _fx("place:tannery"),
		{"s": "skee", "t": "The tanner keeps a grate over the old cellar steps. She does not like visitors. Skee does not like her."},
		{"n": "(Find a way down under the tannery on Tanners' Row, now on the town map.)"}]
	var opts: Array = [{"t": "I'll go and look.", "say": _host(), "after": go}]
	var curious := LehanQuests.host_trait(["Curious"])
	if curious != "":
		opts.append({"t": "Blue lights where no lamp should be? Now I have to see.", "say": _host(), "tags": [curious], "after": go})
	opts.append({"t": "Not my business.", "say": _host(),
		"after": [{"s": "skee", "t": "No. Nobody's business. That is how things stay, down there."}]})
	out.append({"choice": "skee", "options": opts})
	return out


# ---------------------------------------------------------------- the tannery

## Each speaker asks the tanner their own way (Skee isn't with you yet).
const TANNER_LINES := {
	"joss": "A rat-catcher saw something down your cellar. Let us look, and we'll kill every rat on the way, free. That's a bargain.",
	"maera": "Someone saw something in your cellar. We want a look. You've got rats; we'll clear them while we're down there.",
	"ommuk": "A rat-catcher saw something beneath your floor. Let us look. Your rats we will take away with us, every one.",
	"ithrae": "A rat-catcher saw something in your cellar that frightened him. We'd like to see it. We'll clear your rats while we're there.",
	"tikkat": "A rat-catcher saw something in your cellar! Not me, a different one. Let us look, and we'll chase out your rats. For free!",
	"lisbet": "Word is a rat-catcher saw something in your cellar, love. Let us have a look, and we'll take your rats off your hands for nothing.",
	"boddo": "A rat-catcher saw something in your cellar. Boddo will look. Boddo will clear your rats too. No charge.",
}


## Going in at the tannery door: find a way down (one try each, or pay), or straight down if found.
static func tannery() -> Array:
	if _q("skee") == "":
		return [{"n": "The tannery stinks of lime and worse. The tanner, arms stained brown to the elbow, looks at you until you leave."}]
	if way_open():
		return [{"n": "The tanner jerks her head at the cellar steps without a word. Cold air breathes up from below."}]
	var out: Array = [{"n": "The tannery stinks of lime and worse. In the yard an iron grate covers old cellar steps. The tanner, arms stained brown to the elbow, watches you."}]
	var opts: Array = []
	var down: Array = [_fx("q:skee_way=1"), {"n": "Stone steps, worn hollow, lead down into the dark."}]
	opts.append({"t": "Pick the grate's lock while she's busy with the vats.", "silent": true, "try": LehanQuests.attempt("skee_pick", "thievery", Game.NORMAL),
		"pass": [{"n": "A twist, a click. {who} eases the grate up without a sound."}, _fx("xp:%s" % LehanQuests.CHECK_XP)] + down,
		"fail": [{"n": "The lock is rusted solid. The tanner turns round and folds her arms."}, _try_again()]})
	opts.append({"t": "A rat-catcher saw something in your cellar. Let us look, and we'll clear your rats on the way.",
		"lines": TANNER_LINES, "try": LehanQuests.attempt("skee_talk", "talk", Game.NORMAL),
		"pass": [{"n": "\"Rats,\" says the tanner, and spits. \"Take all you like.\" She unlocks the grate."}, _fx("xp:%s" % LehanQuests.CHECK_XP)] + down,
		"fail": [{"n": "\"Rat-catchers see things after a jug of ale,\" says the tanner. \"Out.\""}, _try_again()]})
	opts.append({"t": "Look around the yard for another way down.", "silent": true, "try": LehanQuests.attempt("skee_look", "perception", Game.NORMAL),
		"pass": [{"n": "Behind the lime pit, {who} finds a drain cover that rocks under a boot. Below it, a crawl, and then the old steps."}, _fx("xp:%s" % LehanQuests.CHECK_XP)] + down,
		"fail": [{"n": "Vats, hides, a dog asleep on a pile of scraps. No other way down that you can see."}, _try_again()]})
	if LehanQuests.can_nudge("skee") and _q("skee_tried_spirit") == "":
		var ok := Game.check(LehanQuests.host_char(), "perception", Game.NORMAL, 4)
		opts.append({"t": "Let the spirit feel for where the cold air comes up.", "tags": ["Spirit"], "silent": true,
			"ok": ok, "checks": [LehanQuests.chk(LehanQuests.host_char(), "perception", Game.NORMAL, 4, "the spirit's help")],
			"tip": "The spirit can help once on this quest.",
			"after": [_fx("q:skee_tried_spirit=1"), _fx("q:skee_nudge=used"), LehanQuests.nudge_line()]
				+ ([{"n": "A thread of cold, from under a drain cover behind the lime pit. It lifts away. Below: a crawl, and then the old steps."}] + down if ok
					else [{"n": "Cold everywhere, and nowhere in particular. Whatever the spirit feels, it can't point to it."}, _try_again()])})
	var can_pay := Game.party_silver() >= TANNER_FEE
	opts.append({"t": "Here's %d silver for your trouble. Open the grate." % TANNER_FEE, "say": _host(),
		"tip": "Always works, if you have the silver",
		"after": [_fx("pay:%d" % TANNER_FEE), {"n": "The coins vanish into a brown fist. The grate opens."}] + down if can_pay
			else [{"n": "Your purse doesn't run to it."}]})
	opts.append({"t": "Leave for now.", "silent": true, "after": []})
	out.append({"choice": "tannery", "options": opts, "prompt": "Choose (1-%d)" % opts.size()})
	return out


## Each failed try at the rats or the collapse teaches you something: +1 on the next try.
static func _learned(obstacle: String) -> int:
	return int(_q("skee_%s_fails" % obstacle) if _q("skee_%s_fails" % obstacle) != "" else "0")


static func _failed(obstacle: String) -> Dictionary:
	return _fx("q:skee_%s_fails=%d" % [obstacle, _learned(obstacle) + 1])


static func _try_again() -> Dictionary:
	return {"n": "(That didn't work. Someone else may try, or another way.)"}


# ---------------------------------------------------------------- below the town

## The rats. If they are not dealt with, the screen steps the party back the way it came.
static func rats() -> Array:
	var out: Array = [{"n": "The floor ahead is moving. Rats: dozens of them, a heaving carpet around something long dead. Eyes catch the torchlight."}]
	var opts: Array = []
	var bonus := _learned("rats")
	if bonus > 0:
		out.append({"n": "(You've seen how this nest moves now: +%d on your next try.)" % bonus})
	opts.append({"t": "Edge along the wall, slow and quiet.", "silent": true, "try": LehanQuests.attempt("skee_rats_sneak", "stealth", Game.NORMAL, bonus, _learned_why(bonus)), "tip": "Whoever tries leads the way.",
		"pass": [{"n": "Step by careful step along the wall, {who} first. The rats squeal and shift, and let you by."}, _fx("q:skee_rats=1"), _fx("xp:%s" % LehanQuests.CHECK_XP)],
		"fail": [{"n": "A boot scrapes. The carpet of rats boils up your legs, biting. You stumble back the way you came."}, _fx("hurt:2"), _failed("rats")]})
	opts.append({"t": "Smoke them out with the torch and a handful of damp straw, the way rat-catchers do.", "silent": true, "try": LehanQuests.attempt("skee_rats_smoke", "survival", Game.NORMAL, bonus, _learned_why(bonus)),
		"pass": [{"n": "Thick, stinking smoke rolls along the passage. The rats pour away into cracks in the walls."}, _fx("q:skee_rats=1"), _fx("xp:%s" % LehanQuests.CHECK_XP)],
		"fail": [{"n": "The straw won't catch, the smoke goes the wrong way, and you retreat coughing."}, _fx("hurt:1"), _failed("rats")]})
	var helpers := mini(Game.party.size() - 1, 2)
	opts.append({"t": "Wade in, stamping and swinging.", "silent": true,
		"try": LehanQuests.attempt("skee_rats_fight", "combat", Game.NORMAL, helpers + bonus, _helped_why(helpers, bonus)), "tip": "Even if it works, the bites hurt.",
		"pass": [{"n": "A short, disgusting fight. When it's over the rats have fled, and the passage is yours."}, _fx("q:skee_rats=1"), _fx("hurt:1"), _fx("xp:%s" % LehanQuests.CHECK_XP)],
		"fail": [{"n": "There are too many. You back off, kicking, bleeding from a dozen small bites."}, _fx("hurt:3"), _failed("rats")]})
	if LehanQuests.can_nudge("skee"):
		var sneak := LehanQuests.best("stealth")
		var ok := Game.check(sneak, "stealth", Game.NORMAL, 4 + bonus)
		opts.append({"t": "Let the spirit guide your feet.", "tags": ["Spirit"], "silent": true,
			"ok": ok, "checks": [LehanQuests.chk(sneak, "stealth", Game.NORMAL, 4 + bonus, _why(["the spirit's help +4", _learned_why(bonus)]))],
			"tip": "The spirit can help once on this quest.",
			"after": [_fx("q:skee_nudge=used"), LehanQuests.nudge_line()] + ([{"n": "Your feet find the quiet places. The rats never even turn their heads."}, _fx("q:skee_rats=1")] if ok
				else [{"n": "Even so, a rat squeals underfoot, and the whole nest wakes. You retreat."}, _fx("hurt:2")])})
	opts.append({"t": "Back away.", "silent": true, "after": [{"n": "You back away from the rats."}]})
	out.append({"choice": "rats", "options": opts, "prompt": "Choose (1-%d)" % opts.size()})
	return out


## The collapse: a way through, for some hits if it goes wrong. It can be tried again.
static func collapse() -> Array:
	var out: Array = [{"n": "The passage ends in a slope of fallen stone and rotten timbers. But cold air seeps through from somewhere beyond."}]
	var opts: Array = []
	var bonus := _learned("collapse")
	if bonus > 0:
		out.append({"n": "(You know this pile better each time: +%d on your next try.)" % bonus})
	var good := {"t": "{who} finds it: a gap behind a tilted beam, just wide enough to squeeze through."}
	var bad := [{"n": "A stone shifts under a hand, and rubble rattles down on your heads."}, _fx("hurt:2"), _failed("collapse")]
	opts.append({"t": "Follow the cold air, and find where the stones are only leaning.", "silent": true,
		"try": LehanQuests.attempt("skee_collapse_look", "perception", Game.NORMAL, bonus, _learned_why(bonus)),
		"pass": [{"n": good.t}, _fx("q:skee_collapse=1"), _fx("xp:%s" % LehanQuests.CHECK_XP)], "fail": bad})
	opts.append({"t": "Read the timbers and the lie of the stones, the way a woodsman reads a fallen tree.", "silent": true,
		"try": LehanQuests.attempt("skee_collapse_read", "survival", Game.NORMAL, bonus, _learned_why(bonus)),
		"pass": [{"n": good.t}, _fx("q:skee_collapse=1"), _fx("xp:%s" % LehanQuests.CHECK_XP)], "fail": bad})
	var diggers := mini(Game.party.size() - 1, 2)
	opts.append({"t": "Dig through, stone by stone.", "silent": true,
		"try": LehanQuests.attempt("skee_collapse_dig", "toughness", Game.NORMAL, diggers + bonus, _helped_why(diggers, bonus)), "tip": "Whoever tries digs hardest; the others help.",
		"pass": [{"n": "An hour of sweat and scraped knuckles, and there's a way through."}, _fx("q:skee_collapse=1"), _fx("xp:%s" % LehanQuests.CHECK_XP)],
		"fail": [{"n": "The pile slides and settles again, worse than before. Bruised and filthy, you give up for now."}, _fx("hurt:3"), _failed("collapse")]})
	if LehanQuests.can_nudge("skee"):
		var ok := Game.check(LehanQuests.host_char(), "perception", Game.NORMAL, 4 + bonus)
		opts.append({"t": "Let the spirit feel for the way through.", "tags": ["Spirit"], "silent": true,
			"ok": ok, "checks": [LehanQuests.chk(LehanQuests.host_char(), "perception", Game.NORMAL, 4 + bonus, _why(["the spirit's help +4", _learned_why(bonus)]))],
			"tip": "The spirit can help once on this quest.",
			"after": [_fx("q:skee_nudge=used"), LehanQuests.nudge_line()] + ([{"n": "There. Behind the tilted beam. A gap, just wide enough."}, _fx("q:skee_collapse=1")] if ok
				else [{"n": "Nothing. Stone and more stone."}])})
	opts.append({"t": "Leave it.", "silent": true, "after": []})
	out.append({"choice": "collapse", "options": opts, "prompt": "Choose (1-%d)" % opts.size()})
	return out


static func bag() -> Array:
	return [{"n": "A leather bag, dropped and half chewed. Inside: rat traps, a sling, a little carved charm against ghosts. A rat's head is burned into the flap."},
		{"i": "Skee's. He really did run."},
		_fx("q:skee_bag=1"), {"n": "(You take Skee's bag.)"}]


## The chamber of the lights: the shattered remains of a figure that once stood there, smashed on
## purpose and walled in (the player may guess by whom), a few of its shards still glowing. One way of looking per visit; the first time also takes a glowing
## shard for Skee.
static func lights() -> Array:
	var first := _q("skee") == "going"
	var out: Array = []
	if first:
		out.append({"n": "The passage ends in an old doorway that was once bricked up. Most of the bricks have fallen in."})
		out.append({"n": "Beyond it is a round chamber. In the middle lies a heap of broken stone, all that is left of something that once stood here. A figure, perhaps. Most of the pieces are grey and dead, but here and there a shard gives off a weak blue light, cold and steady."})
		out.append({"n": "The breaks are sharp and clean. This didn't fall with age. Someone broke it, on purpose and thoroughly."})
		out.append({"n": "On one of the larger pieces runs part of a carved band. A circlet, maybe. Or a crown."})
		out.append({"i": "A crown, like the one on the stone head from the shrine? Hard to say. It's broken off just where it would matter."})
		out.append({"sp": "Something here is familiar. I can't hold on to it."})
		out.append(_fx("q:skee=seen"))
		Game.story["crown_ward_seen"] = true
	else:
		out.append({"n": "A few shards still glow faintly among the rubble."})
	var opts: Array = []
	var done: Array = [] if not first else [{"n": "You pick a small glowing shard out of the rubble for Skee. It stays faintly blue in your palm."},
		{"n": "(Go back to Skee in the market square.)"}]
	if _q("skee_lore") == "":
		opts.append({"t": "Read what is left of the carvings.", "silent": true, "try": LehanQuests.attempt("skee_lore", "lore", Game.NORMAL),
			"pass": [{"n": "{who} fits a few pieces together. Warding script, older than Lehan, most of it lost. What is left says something like \"...kept below... let it sleep.\""},
				_fx("q:skee_lore=1"), _fx("xp:%s" % LehanQuests.CHECK_XP)] + done,
			"fail": [{"n": "Old letters on broken stone, too few to make sense of."}] + done})
	if _q("skee_ward") == "":
		opts.append({"t": "Hold a glowing shard and feel what it does.", "silent": true, "try": LehanQuests.attempt("skee_ward", "magic", Game.NORMAL, 0, "", true),
			"pass": [{"n": "{who}'s hand tingles. There is still a pull in the shards, faint but steady: a ward, broken but not quite gone. It seems to hold something down. What, it's hard to tell."},
				_fx("q:skee_ward=1"), _fx("xp:%s" % LehanQuests.CHECK_XP)] + done,
			"fail": [{"n": "Cold stone. A hum, maybe, too low to be sure of."}] + done})
	if _host() != "" and _q("skee_touched") == "":
		opts.append({"t": "Let the spirit reach for the shards.", "tags": ["Spirit"], "silent": true,
			"tip": "No check. The spirit wants to.",
			"after": [_fx("q:skee_touched=1"), {"sp": "I have been near this before. I don't know when."},
				{"i": "For a moment the host sees pale stone and a door closing. Then only the tunnel again, and the cold."},
				{"n": "One of the shards flickers, then steadies."}] + done})
	opts.append({"t": "Just take a glowing shard for Skee, and go." if first else "Leave the rubble be.", "silent": true, "after": done})
	out.append({"choice": "lights", "options": opts, "prompt": "Choose (1-%d)" % opts.size()})
	return out


# ---------------------------------------------------------------- persuading Skee

## Each speaker makes the same argument their own way (the reply's text for anyone not listed).
const STONE_LINES := {
	"joss": "I've seen ghosts' work and I've seen masons' work. This is masons'. Broken stone, that's all. Hold it, it won't bite.",
	"maera": "I went right up to it. Touched it. Look, here's a piece: it glows, it's cold, and that's all it does. Hold it.",
	"ommuk": "Stone that remembers being something. That is all. Ghosts do not fit in a palm. Hold it, little one. Feel how still it is.",
	"ithrae": "It's a broken ward-stone, Skee. Old work, and sad, but not a ghost. The light is only what's left in it. Here.",
	"tikkat": "Nisk to Nisk: I'd have run too. But look, it's just a pretty stone. If it was a ghost I'd have dropped it, wouldn't I?",
	"lisbet": "Ghosts don't fit in a pocket, love, and this did. Glowing rock. Worth something, too, if you ask me.",
	"boddo": "Boddo held it all the way up. Boddo is not haunted. It is a stone. Skee hold it.",
}
const BAG_LINES := {
	"joss": "You left your kit behind. A man doesn't leave his kit. Here: traps, sling, all of it.",
	"maera": "Found this half chewed in the dark. Your traps are still in it. Your charm, too. Take it.",
	"ommuk": "This waited for you in the dark. Nothing took it. Perhaps nothing down there wants anything of yours.",
	"ithrae": "Your bag was lying where you dropped it. Nothing had touched it but the rats. I thought you'd want it back.",
	"tikkat": "I did NOT take anything out of it. Well. I looked. But it's all there. Traps, sling, the charm.",
	"lisbet": "Your bag, sweet. I only counted the traps, I didn't keep any. Mostly.",
	"boddo": "Skee dropped this. Boddo carried it. Skee take it back now.",
}
const COME_LINES := {
	"joss": "Come with us. Nobody bothers a company with a sword at the front, and I'm the sword.",
	"maera": "Come with us. I'll watch your back, you watch mine. That's how it's done.",
	"ommuk": "Walk with us. Fear is lighter when many carry it. We have room.",
	"ithrae": "Come with us. I know what it is to be alone with something you can't name. It's better in company.",
	"tikkat": "Come with us! Two Nisk, double the eyes. And when it gets bad, we run together. That's the best part.",
	"lisbet": "Come along, Skee. Better a cellar of friends than a cellar of rats. And we pay.",
	"boddo": "Boddo was alone too. Then not. Better. Skee come.",
}


## Each argument is one try for each speaker; once nobody has an argument left to try, Skee comes
## anyway.
static func _persuade() -> Array:
	var out: Array = [{"s": "skee", "t": "You went down. You came back. Skee is glad. Skee is also... What was it? Ghosts? Tell Skee it was not ghosts."}]
	var opts: Array = []
	var join: Array = _join()
	var asks: Array = []
	asks.append({"t": "No ghost. Old broken stone with a glow in it. Here, hold it. It's only stone.",
		"lines": STONE_LINES, "try": LehanQuests.attempt("skee_ask_stone", "talk", Game.NORMAL, 2, "the glowing shard helps"),
		"pass": [{"n": "Skee turns the shard over and over in his small hands."}] + join,
		"fail": [{"n": "Skee turns the shard over and over in his small hands."}] + _not_sure()})
	if bag_taken():
		asks.append({"t": "You dropped this when you ran. Your traps are all still in it.",
			"lines": BAG_LINES, "try": LehanQuests.attempt("skee_ask_bag", "talk", Game.EASY), "tip": "He wants his bag back.",
			"pass": [{"n": "Skee hugs the bag to his chest."}] + join,
			"fail": [{"n": "Skee hugs the bag to his chest."}] + _not_sure()})
	var calm := LehanQuests.host_trait(["Pious", "Calm", "Brave"])
	if calm != "":
		asks.append({"t": "Whatever it is, it has been down there longer than anyone's grandmother, and it hasn't hurt anyone yet.",
			"tags": [calm], "try": LehanQuests.attempt("skee_ask_trait", "talk", Game.EASY, 0, "", false, [_host()]),
			"pass": join, "fail": _not_sure()})
	asks.append({"t": "Come with us. Not down there. Just with us. You'll be safer in company than alone in your cellars.",
		"lines": COME_LINES, "try": LehanQuests.attempt("skee_ask_come", "talk", Game.NORMAL), "pass": join, "fail": _not_sure()})
	var left := asks.filter(func(o): return not LehanQuests.triers(o.try).is_empty())
	var lore_left := _q("skee_lore") != "" and _q("skee_ask_lore") == ""
	if left.is_empty() and not lore_left:
		return [{"s": "skee", "t": "Skee has thought and thought. Skee is still afraid. But Skee is more afraid of not knowing."}] + join
	opts.append_array(left)
	if lore_left:
		opts.append({"t": "The carvings are wards. They keep something down there. Not up here with us.", "say": _host(), "tags": ["Lore"],
			"tip": "What the carvings said: no check needed",
			"after": [_fx("q:skee_ask_lore=1"), {"s": "skee", "t": "Wards. Wards are good. Skee has a charm. Skee understands wards."}] + join})
	opts.append({"t": "Later.", "say": _host(), "after": [{"s": "skee", "t": "Later. Yes. Skee will be here. Above ground."}]})
	out.append({"choice": "skee_persuade", "options": opts, "prompt": "Choose (1-%d)" % opts.size()})
	return out


static func _not_sure() -> Array:
	return [{"s": "skee", "t": "Skee... is not sure. Skee will think about it. Ask Skee again."},
		{"n": "(Skee isn't convinced yet. Talk to him again: someone else may try, or another argument.)"}]


static func _join() -> Array:
	return [
		{"s": "skee", "t": "Not ghosts. Good. Then Skee is not a coward. Skee was only careful."},
		{"s": "skee", "t": "Skee will come with you. Skee has good eyes, and a good sling, and Skee knows every crack in this town. At the inn, when you want Skee."},
		_fx("q:skee=done"), _fx("recruit:skee"),
		{"n": "(Skee is now on the inn's list. He asks no fee.)"},
	] + LehanQuests.finish_xp_steps("skee") + LehanQuests.quest_finished_steps()

