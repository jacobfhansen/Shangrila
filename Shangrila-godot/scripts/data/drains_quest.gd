class_name DrainsQuest
extends RefCounted
## What happens in the Tidefolk's drains under the docks (DrainsArea), Grell's quest "The Thing in
## the Warehouse", part 2. The dungeon screen calls this like MinesQuest when Game.site == "drains".
## See "Step 5, part 2: the Tidefolk's drains" in IDEAS.md.
##
## The story (Jacob's): long ago the Tidefolk, the fishmen of the mudflats, rowed the king's beloved
## and her lover out of the city by night. The king's wrath drowned their houses. The few who lived
## hid in the drains and died there; some came back. They held the sea gate shut against his sea,
## and so their dead could never go home to the sea. Now the old wall has crumbled.
##
## Three ways to end it, each one paid by Grell (aub_end): "fight" (the dead in the old drains
## beaten), "seal" (the breach walled up again) or "rest" (the sea gate opened in the flooded deep:
## the tide takes the dead out to sea). Only "rest" brings the lore and the elder's gifts.
## The flooded deep is only for those who can breathe under water: Thuug, and whoever wears a breath
## charm (the shell charm in the old drains, the elder's pearl).
##
## Quest values: d_reached_<lv>, d_trail, d_tally, d_drawing, d_bricked, d_boat, d_record, d_remains
## (seen), d_charm (taken), d_breach ("seen" / "sealed"), d_grp_<key>, d_chest_<key>, d_elder
## ("truth" / "plea" / "lie" / "fought"), d_gate ("open"); aub_thing ("trail", then "cleared",
## then "done" once Grell has paid), aub_end.

const DARK := true
const CHARM := 57
const PEARLS := 58
const COMB := 59
const ELDER_PEARL := 60
const BREACH_CELL := Vector2i(9, 9)
const GROUPS := {
	"1T": {"m": [{"key": "tall_one", "n": 1}, {"key": "tide_dead", "n": 1}],
		"intro": "The tall shape from the warehouse straightens up in front of you, water running off it. Its mouth opens too wide, full of needle teeth, and the sound that comes out of it is almost a word."},
	"1A": {"m": [{"key": "tide_dead", "n": 3}],
		"intro": "What you took for heaps of rags on the floor get up, slowly, one after another: scale and bone and staring white eyes. The Tidefolk dead."},
	"1C": {"m": [{"key": "tide_dead", "n": 2}],
		"intro": "Two of them stand in the dark between the stones, swaying, as if a tide only they can feel moves them. Then they come."},
	"2A": {"m": [{"key": "tide_dead", "n": 2}],
		"intro": "Out of the weed two of the dead come gliding, slow and sure, at home in the water as they never were in life."},
	"2B": {"m": [{"key": "tide_dead", "n": 3}],
		"intro": "Silt boils up from the floor. Three of the dead rise out of it, and their mouths open on silence."},
	"elder": {"m": [{"key": "drowned_elder", "n": 1}, {"key": "tide_dead", "n": 2}],
		"intro": "The elder lets go of the wheel and rises off her seat, huge in the green water. The dead come to her side."},
}
const WANDERING := [
	[{"key": "rat", "n": 4}],
	[{"key": "tide_dead", "n": 1}, {"key": "rat", "n": 2}],
	[{"key": "tide_dead", "n": 2}],
]
const WANDERING_DEEP := [
	[{"key": "tide_dead", "n": 1}],
	[{"key": "tide_dead", "n": 2}],
]


static func q(k: String) -> String:
	return LehanQuests.get_q(k)


static func _fx(fx: String) -> Dictionary:
	return {"fx": fx, "wait": 0.1}


static func _host() -> String:
	return Game.story.get("host", "")


static func _first(c: Dictionary) -> String:
	return c.name.split(" ")[0]


## "Maera", "Maera and Odo", "Maera, Ithrae and Odo".
static func _and(names: Array) -> String:
	if names.size() < 2:
		return "".join(names)
	return ", ".join(names.slice(0, -1)) + " and " + str(names[-1])


const ELDER := {"name": "The drowned elder", "race": "Tidefolk", "look": {"skin": "#c4d0c8", "cloth": "#2e3e3a"}}


static func cast() -> Dictionary:
	var c := AubermontData.cast()
	c["elder"] = ELDER
	return c


static func wandering(lv: int) -> Array:
	return (WANDERING if lv == 1 else WANDERING_DEEP).pick_random()


static func is_dark(_lv: int) -> bool:
	return true


## Whether someone can go under water: a Thuug holds their breath like a turtle; anyone else needs a
## breath charm worn (at the neck, or the elder's pearl on a finger).
static func can_breathe(c: Dictionary) -> bool:
	if c.race == Game.THUUG:
		return true
	for s in [Game.SLOT_NECK, Game.SLOT_RFINGER, Game.SLOT_LFINGER]:
		if Game.item(c.items[s]).get("breath", false):
			return true
	return false


static func arrive_line(lv: int, arrived: bool) -> String:
	if lv == 1:
		return "Back up out of the water, into the old drains." if arrived else "You climb down the iron rungs into the old drains."
	return "You go down into the flooded deep." if arrived else "Down in the flooded deep."


static func first_visit(lv: int) -> bool:
	if q("d_reached_%d" % lv) != "":
		return false
	LehanQuests.apply("q:d_reached_%d=1" % lv)
	return true


static func arrival(lv: int) -> Array:
	if lv == 2:
		var out2: Array = [
			{"n": "A last breath of air, and under. The cold closes over your heads, and then, strangely, it isn't so bad: the Thuug let their long breath out slowly, and the shell charm fills its wearer's chest with something that isn't air but does as well."},
			{"n": "The drains go on under the sea, flooded to the roof. Green light from nowhere. Weed sways from the walls. Things settled into the silt that once were pots, and nets, and people."},
		]
		if _host() != "":
			out2.append({"sp": "So quiet. So many of them, all down here, waiting. Waiting for what?"})
		return out2
	var out: Array = [
		{"n": "Twenty rungs down, into the dark and the stink. The old drain runs east to west, a channel of black water down the middle, brick walkways on either side, slick with slime."},
		{"n": "On the walkway, wet tracks: long, splayed, webbed, going west. Something has come this way often."},
	]
	if _host() != "":
		out.append({"sp": "Salt and rot, and under it something older. I don't like this place. I think it knows me."})
	return out


# ---------------------------------------------------------------- the scenes

static func scene(lv: int, t: Dictionary) -> Array:
	match t.kind:
		"note": return _trail()
		"breach": return _breach(t.done)
		"tally": return _tally()
		"drawing": return _drawing()
		"bricked": return _bricked()
		"boat": return _boat()
		"body": return _body(t.done)
		"chest": return _chest(t.key, t.done) if lv == 1 else _pearls(t.key, t.done)
		"sump": return _sump()
		"up": return _shaft()
		"record": return _record()
		"remains": return _remains()
		"elder": return _elder(t.done)
		"sea_gate": return _gate(t.done)
	return []


static func _trail() -> Array:
	var out: Array = [
		{"n": "Barrel staves, splintered, and a litter of fish bones picked clean: Grell's salt fish, dragged down here and eaten. Bones and all, Grell said. Not quite all."},
		{"n": "Whatever ate them sat right here to do it, in the dark, with the city's feet going over its head."},
		_fx("q:d_trail=seen"),
	]
	if _host() != "":
		out.append({"sp": "The dead shouldn't be hungry. Should they?"})
	return out


## The breach in the inner wall: climbed through (either way), or sealed again from the outside.
static func _breach(sealed: bool) -> Array:
	if sealed:
		return [{"n": "The breach is walled up again: the fallen bricks heaped back and wedged tight. Nothing comes through here now."}]
	var outside := Game.pos.y > BREACH_CELL.y
	var out: Array = []
	if q("d_breach") == "":
		out.append({"n": "Here the drain's north wall is a different wall: rougher bricks, laid crooked, with no mortar worth the name. A whole stretch of it has given way, and the bricks lie out here on the walkway, as if pushed. From the other side."})
		out.append({"n": "Through the gap, darkness, and a smell of old fish and older death. Somewhere in there, water drips into water."})
		out.append(_fx("q:d_breach=seen"))
		if _host() != "":
			out.append({"sp": "Someone built that wall in a hurry, to keep something in. Or out."})
	else:
		out.append({"n": "The breach in the crooked inner wall, its bricks spilled out on the walkway." if outside
			else "The breach, and beyond it the city's drain and the way back to the ladder."})
	var opts: Array = [{"t": "Climb through." if outside else "Climb back through.", "silent": true, "after": [_fx("through")]}]
	if outside and q("aub_thing") != "done":
		var sealed_after: Array = [_fx("q:d_breach=sealed"), _fx("end:seal"), _fx("xp:%s" % LehanQuests.CHECK_XP),
			{"n": "(The breach is sealed. Whatever is in there stays in there. Grell will want to hear, and pay.)"}]
		if _host() != "":
			sealed_after.append({"sp": "There. Out of sight. I'm good at that, aren't I? I think I always was."})
		opts.append({"t": "Heave the fallen bricks back and wedge them tight.", "silent": true,
			"try": LehanQuests.attempt("d_breach_heave", "toughness", Game.NORMAL),
			"tip": "It would end Grell's trouble. Whatever lies beyond would stay unknown.",
			"pass": [{"n": "{who} heaves the old bricks back into the gap one by one, the others passing them up, and jams the last ones in with a barrel stave hammered flat. It's ugly. It will hold."}] + sealed_after,
			"fail": [{"n": "The heap shifts, the top of it slides, and a brick comes down on someone's foot. The gap is as wide as ever."}, _fx("hurtone:3")]})
		opts.append({"t": "Find the weak course over the gap and bring the rest down on it.", "silent": true,
			"try": LehanQuests.attempt("d_breach_arch", "perception", Game.NORMAL),
			"tip": "It would end Grell's trouble. Whatever lies beyond would stay unknown.",
			"pass": [{"n": "{who} finds it: one cracked brick over the gap carrying everything above it. A spear butt, a shove, and the wall comes down into the hole with a roar and a cloud of dust. When it settles, the gap is gone."}] + sealed_after,
			"fail": [{"n": "{who} prods at the bricks over the gap. A shower of grit, and nothing else."}]})
	opts.append({"t": "Leave it.", "silent": true, "after": []})
	out.append({"choice": "breach", "options": opts})
	return out


static func _tally() -> Array:
	var out: Array = [
		{"n": "The wall here is covered in scratches, row under row: tallies, five to a group, cut with a shell or a claw. After each row a line of little marks like fish, one for each of them still alive, maybe."},
		{"n": "The first row has a long line of fish. Each row has fewer, most of them struck through. The last row has one, and nobody struck that one out. There was nobody left to do it."},
		_fx("q:d_tally=seen"),
	]
	if _host() != "":
		out.append({"sp": "They counted the days. And they counted each other."})
	return out


static func _drawing() -> Array:
	var out: Array = [
		{"n": "Drawn on the bricks in soot and fish oil, by someone with time and a steady hand: the harbour at night under a moon. A boat, three of the Tidefolk at the oars. In it, two tall figures, a woman with long hair and a man with his arm round her, both looking back."},
		{"n": "Back at the city wall, where they're looking, a figure with a crown, one arm raised."},
		_fx("q:d_drawing=seen"),
	]
	if _host() != "":
		out.append({"sp": "That's me. On the wall. And her, in the boat, going. Going away from me."})
		out.append({"sp": "What is my hand doing? Why is it raised like that?"})
	return out


static func _bricked() -> Array:
	var out: Array = [
		{"n": "The inner wall, seen from this side. Crooked bricks, laid in a hurry, the mortar squeezed out between them and never smoothed. In the mortar, pressed in while it was still wet: hands. Long fingers, webbed."},
		{"n": "They built this. Nobody walled them in; they walled themselves in, and the world out."},
		_fx("q:d_bricked=seen"),
	]
	if _host() != "":
		out.append({"sp": "Hiding. They were hiding down here. From what, to come to this?"})
	return out


static func _boat() -> Array:
	var out: Array = [
		{"n": "On the floor, a little boat cut from a big shell, with a splinter of wood for a mast. A child's toy. Beside it, a heap of bones, small ones, very small."},
		_fx("q:d_boat=seen"),
	]
	if _host() != "":
		out.append({"sp": "No. I don't want to look at that."})
	return out


## The dead Tidefolk with the shell charm (a breath charm: worn at the neck, its wearer breathes
## under water).
static func _body(taken: bool) -> Array:
	if taken:
		return [{"n": "The dead Tidefolk sits against the wall where it has always sat, its head on one side, as if listening for the sea."}]
	var out: Array = [
		{"n": "One of them sits against the wall, long dead, gone to bone and grey scale. It didn't get up. It isn't going to. Its long hands are folded over something at its neck."},
		{"n": "A charm of white shell on a cord of plaited weed: a fish carved swallowing its own tail. It is cold and wet in your hand, and it stays wet."},
		_fx("item:%d" % CHARM), _fx("q:d_charm=taken"),
	]
	if _host() != "":
		out.append({"sp": "A breath charm. They made them for the children, I think, the ones who couldn't hold their breath yet. Whoever wears it can breathe under water."})
	out.append({"n": "(You take the Shell Charm. Worn at the neck, it lets its wearer breathe under water.)"})
	return out


static func _chest(k: String, done: bool) -> Array:
	if done:
		return [{"n": "The Tidefolk's little store, empty now."}]
	var out: Array = [
		{"n": "A niche of stacked stones, the Tidefolk's store. What they saved, when they ran: a handful of old coins in a rotted purse, and a bone fish-hook as long as your hand."},
		{"n": "On every coin the same crowned face, worn almost smooth."},
		_fx("silver:20"), _fx("q:d_chest_%s=1" % k),
		{"n": "(You take 20 silver.)"},
	]
	if _host() != "":
		out.append({"sp": "My face. They carried my face down here with them. It was all the money there was."})
	return out


## The sump: the way down into the flooded deep. Only those who can breathe there go down; the
## others can wait by the sump until the divers come back up (story "sump_wait"). The host always
## goes: the spirit can't send the others where its own body can't follow.
static func _sump() -> Array:
	var out: Array = [{"n": "The channel ends in a round pool, black and very still. Far down in it, a faint green light: the drains go on under the water, flooded to the roof, out toward the sea."}]
	var cant := Game.party.filter(func(c): return not can_breathe(c))
	if cant.is_empty():
		out.append({"choice": "sump", "options": [
			{"t": "Go down.", "silent": true, "after": [_fx("travel:2:down")]},
			{"t": "Not yet.", "silent": true, "after": []},
		]})
		return out
	var names: Array = cant.map(func(c): return _first(c))
	var can := Game.party.filter(func(c): return can_breathe(c))
	var host_c := LehanQuests.host_char() if _host() != "" else {}
	if not can.is_empty() and (host_c.is_empty() or can_breathe(host_c)):
		var divers: Array = can.map(func(c): return _first(c))
		out.append({"n": "%s can go down there. %s cannot, but could wait here by the sump until the others come back up." % [_and(divers), _and(names)]})
		out.append({"choice": "sump", "options": [
			{"t": "Go down: %s. %s wait%s here." % [_and(divers), _and(names), "s" if names.size() == 1 else ""],
				"silent": true, "after": [_fx("sump_split"), _fx("travel:2:down")]},
			{"t": "Not yet.", "silent": true, "after": []},
		]})
		return out
	var line := "Nobody could go down there and come back: only Thuug, who hold their breath like turtles, or someone wearing a breath charm."
	if not can.is_empty():
		line = "%s could go down there, but %s could not, and where %s's body can't go, the spirit can't send the others." % [
			_and(can.map(func(c): return _first(c))), _first(host_c), _first(host_c)]
	out.append({"n": line})
	var holder := Game.holder_of(CHARM)
	if not holder.is_empty() and holder.items[Game.SLOT_NECK] != CHARM:
		out.append({"n": "(The shell charm only works worn at the neck.)"})
	out.append({"n": "(Whoever can breathe under water can go down, Thuug and whoever wears a breath charm, as long as the host is among them. The others wait by the sump.)"})
	return out


## The shaft up to the old drains, in the deep: swum through, or up.
static func _shaft() -> Array:
	return [{"n": "Grey light falls down the shaft from the sump above. Up there is air, and the old drains."},
		{"choice": "shaft", "options": [
			{"t": "Swim up.", "silent": true, "after": [_fx("travel:1:up")]},
			{"t": "Stay down here.", "silent": true, "after": []},
		]}]


## Those who can't breathe under water stay by the sump (story "sump_wait", in party order).
static func _split_at_sump() -> void:
	var waiting: Array = []
	Game.story["sump_order"] = Game.party.map(func(c): return c.name)
	for c in Game.party.duplicate():
		if not can_breathe(c):
			waiting.append(c)
			Game.party.erase(c)
	Game.story["sump_wait"] = waiting


## The divers are back up (or the party woke after a wipe): those waiting by the sump join again,
## in the order they had. Returns a line, or "".
static func rejoin() -> String:
	var waiting: Array = Game.story.get("sump_wait", [])
	if waiting.is_empty():
		Game.story.erase("sump_wait")
		Game.story.erase("sump_order")
		return ""
	var order: Array = Game.story.get("sump_order", [])
	for c in waiting:
		Game.update_derived(c)
	Game.party.append_array(waiting)
	Game.party.sort_custom(func(a, b): return order.find(a.name) < order.find(b.name))
	Game.story.erase("sump_wait")
	Game.story.erase("sump_order")
	var names: Array = waiting.map(func(c): return _first(c))
	return "%s %s waiting by the sump, and join%s you again." % [_and(names), "was" if names.size() == 1 else "were", "s" if names.size() == 1 else ""]


static func _remains() -> Array:
	var out: Array = [
		{"n": "In a corner, under the weed, small bones curled round a clutch of pale eggs, as if to keep them warm. The eggs never hatched. The bones never let go."},
		_fx("q:d_remains=seen"),
	]
	if _host() != "":
		out.append({"sp": "The last of them. Holding on to the next ones, to the end."})
	return out


static func _pearls(k: String, done: bool) -> Array:
	if done:
		return [{"n": "The great clam shell lies open and empty."}]
	return [
		{"n": "A clam shell as wide as a cart wheel, half buried in silt. Inside, on its mother-of-pearl, the Tidefolk's treasure: pearls, grey and pink and black, a double handful, and old silver gone green."},
		_fx("item:%d" % PEARLS), _fx("silver:25"), _fx("q:d_chest_%s=1" % k),
		{"n": "(You take the Tidefolk Pearls and 25 silver.)"},
	]


## The elder's record: shells strung on knotted cords. Read by the lore-wise, by a Thuug (their own
## elders keep tallies on cords), or by the spirit, which knew the old tongue of the coast.
static func _record() -> Array:
	var out: Array = [{"n": "In a niche in the wall, cords strung across from side to side, row under row, and on them flat shells, scratched with marks, and knots between them, big ones and small ones. A record, kept the way the coast folk kept them."}]
	if q("d_record") != "":
		out.append({"n": "(Read already: the night of the boat, the morning of the sea, and the count of the living in the drains.)"})
		return out
	var thuug := {}
	for c in Game.party:
		if c.race == Game.THUUG:
			thuug = c
	var story: Array = [
		{"n": "\"The knot of the night. Two came down to the mudflats, running: a tall lady of the pale people, and a man with a cut across his face. Horns on the hill behind them. She wept and asked for a boat. We did not ask their names. We gave them Hollow-Reed, our fastest, and old Eskel rowed them out past the harbour chain.\""},
		{"n": "\"She asked the way to the islands. He said west, and she did not argue. Eskel came back at dawn with a silver comb she gave him for the rowing. That was the last good knot.\""},
		{"n": "\"The knot of the morning. The king came to the sea wall. He raised his hand, and the sea stood up and came over the mudflats, over our houses, over the children in them. Those who lived came down here, under his city, where his sea could not find us.\""},
		{"n": "\"The count of the living: two hundred and twelve. A hundred and forty. Sixty-one. Thirty. Nine. Two.\""},
		{"n": "\"The last knot, tied by the elder. We hold the gate. If the sea comes in, it is his sea. Let the dead wait until it is only the sea again.\""},
		_fx("q:d_record=read"), _fx("xp:%s" % LehanQuests.CHECK_XP),
		{"n": "(The dead can't go home to the sea while the gate is held. The elder sits at the sea gate.)"},
	]
	var opts: Array = []
	if not thuug.is_empty():
		opts.append({"t": "Let %s read the knots." % _first(thuug), "silent": true,
			"after": [{"n": "%s runs the cords through a thick-fingered hand, lips moving. \"Our elders tie the same knots, near enough. Big knot, a happening. Small knots, days. Listen.\"" % _first(thuug)}] + story})
	if _host() != "":
		opts.append({"t": "Let the spirit read them.", "silent": true,
			"tip": "The spirit knew the old tongue of the coast once. Remembering will hurt its host.",
			"after": [{"sp": "I know these. I used to... they brought me knots like these, once, with the fish tax. Let me."},
				_fx("hurthost:3")] + story})
	if Game.ability(LehanQuests.best("lore"), "lore") > 0:
		opts.append({"t": "Work out the knots.", "silent": true,
			"try": LehanQuests.attempt("d_record_read", "lore", Game.NORMAL, 0, "", true),
			"pass": [{"n": "{who} works along the cords slowly, shell by shell."}] + story,
			"fail": [{"n": "{who} turns the shells over in the green light. Marks, knots. Whatever they say, they keep it."}]})
	opts.append({"t": "Leave it.", "silent": true, "after": []})
	out.append({"choice": "record", "options": opts})
	return out


## The drowned elder at the sea gate. She knows the king in the host. What the spirit says to her
## decides whether she lets go of the wheel, or has to be fought.
static func _elder(done: bool) -> Array:
	if done:
		return [{"n": "The elder's seat stands empty before the sea gate."}]
	var host := _host()
	var out: Array = [
		{"n": "Before a great gate of green bronze, on a seat of stone, sits a Tidefolk bigger than any of the others, old even in death, scales gone white. One long arm is raised to the gate's wheel, the hand locked round a spoke."},
		{"n": "As you come near, the head turns. The white eyes find the host, and stay there."},
	]
	if host == "":
		out.append({"n": "She doesn't let go of the wheel."})
		out.append({"choice": "elder", "options": [
			{"t": "Take the wheel from her.", "silent": true, "after": [_fx("fight:elder")]},
			{"t": "Back away.", "silent": true, "after": []},
		]})
		return out
	out.append({"n": "There's no voice; there's no air for one. But the words come all the same, into the host's head, the way the spirit's words come."})
	out.append({"s": "elder", "t": "You. Under that face. I know you."})
	out.append({"sp": "She means me."})
	out.append({"s": "elder", "t": "We gave them a boat. She was weeping, and he was bleeding, and we did not ask who they were. That was all we did. And in the morning you stood on your wall and raised your hand."})
	out.append({"s": "elder", "t": "So I hold the gate. If the sea comes in here, it is your sea. And my dead wait, because they cannot go home to the sea while it is yours."})
	if q("d_record") == "":
		out.append({"n": "(Something is written on the shells in the record niche, if anyone can read it.)"})
	var opened := _open_gate()
	out.append({"choice": "elder", "options": [
		{"t": "The truth: \"I don't remember it. But I believe you. It was me.\"", "silent": true, "say": host,
			"after": [{"sp": "I don't remember. I wish I could say it wasn't me. It was. It was me."},
				{"s": "elder", "t": "...Yes. You never said that before. You never said anything, to anyone."},
				{"s": "elder", "t": "It is only the sea out there now. I think I can let go."},
				_fx("q:d_elder=truth")] + opened},
		{"t": "A plea: \"Let them go home. Let us open the gate.\"", "silent": true,
			"try": LehanQuests.attempt("d_elder_plea", "talk", Game.NORMAL, 0, "", false, [host]),
			"pass": [{"sp": "Your people have waited long enough. Whatever the sea was, it's only the sea now. Let them go home."},
				{"s": "elder", "t": "Only the sea. ...They are so tired. Very well."},
				_fx("q:d_elder=plea")] + opened,
			"fail": [{"sp": "Your people have waited long enough. Let them go home."},
					{"s": "elder", "t": "You would say anything. You always could. No."},
					_fx("fight:elder")]},
		{"t": "A lie: \"I'm not him. He has been dead for a thousand years.\"", "silent": true, "say": host,
			"after": [{"sp": "You're wrong. I'm not him. He's dead, a thousand years dead."},
				{"s": "elder", "t": "Liar. You were always a liar, at the end."},
				{"s": "elder", "t": "But if you say he is dead, let him be dead. My people are tired."},
				_fx("q:d_elder=lie")] + opened},
		{"t": "Take the wheel from her.", "silent": true, "after": [_fx("fight:elder")]},
		{"t": "Back away.", "silent": true, "after": []},
	]})
	return out


## The sea gate. Held by the elder; once she is gone (fought), the party can open it themselves.
static func _gate(open: bool) -> Array:
	if open:
		return [{"n": "The sea gate stands open. Beyond it, the sea, grey-green and endless, and the light of day coming down through it."}]
	if q("d_elder") != "fought":
		return [{"n": "A gate of green bronze, ribbed and studded, crusted with barnacles. Its great wheel is held by the elder's hand."}]
	return [
		{"n": "A gate of green bronze, ribbed and studded, crusted with barnacles. The great wheel is free now."},
		{"choice": "gate", "options": [
			{"t": "Turn the wheel.", "silent": true, "after": [{"n": "Everyone puts their weight to it. For a long moment nothing; then the wheel gives with a groan you feel in your teeth."}] + _open_gate()},
			{"t": "Leave it.", "silent": true, "after": []},
		]},
	]


## The gate opens: the tide comes in, and the dead go home to the sea. Then the memory, and the
## gifts left behind.
static func _open_gate() -> Array:
	var out: Array = [
		{"n": "The sea gate swings open, slowly, the way a door opens in a dream. Beyond it, grey-green water, endless, and light coming down through it from the day above."},
		{"n": "The tide comes in. Not a flood: a long cold breath of clean water through the drains, stirring the silt, lifting the weed. All through the dark the dead stop where they stand. One by one they let the water take them, and it carries them out through the gate, turning slowly, small and pale, into the open sea."},
	]
	if q("d_elder") != "fought":
		out.append({"n": "Last of all the elder lets go of the wheel. She rises off her seat, light as weed, and goes with them. She does not look back."})
	out.append({"fx": "cutout:tide", "wait": 0.3})
	if _host() != "":
		out.append({"sp": "I raised my hand. The sea stood up. I remember it now. I remember how it felt, and it felt like nothing. Like brushing a fly away."})
		out.append({"sp": "They gave her a boat. That's all they did."})
	out.append({"n": "On the elder's empty seat, where she kept it under her, two things: a comb of pale silver, fine as frost, and a black pearl on a ring of bone."})
	out.append(_fx("item:%d" % COMB))
	out.append(_fx("item:%d" % ELDER_PEARL))
	out.append(_fx("q:d_gate=open"))
	out.append(_fx("end:rest"))
	out.append(_fx("xp:%s" % LehanQuests.DONE_XP))
	out.append({"n": "(The dead have gone out with the tide. You take the Lady's Comb and the Elder's Pearl: a breath charm, worn on a finger. Grell will want to hear his warehouse is quiet.)"})
	return out


# ---------------------------------------------------------------- effects

static func apply(fx: String) -> void:
	if fx == "sump_split":
		_split_at_sump()
	elif fx == "through":
		# Over the rubble of the breach, to its other side.
		var outside := Game.pos.y > BREACH_CELL.y
		Game.pos = BREACH_CELL + Vector2i(0, -1 if outside else 1)
		Game.facing = 0 if outside else 2
		Game.visited[Vector3i(Game.pos.x, Game.pos.y, Game.vz())] = true
	elif fx.begins_with("end:"):
		if q("aub_thing") != "done":
			LehanQuests.apply("q:aub_thing=cleared")
		if q("aub_end") != "rest":
			LehanQuests.apply("q:aub_end=" + fx.substr(4))
	elif fx.begins_with("hurthost:"):
		var host := _host()
		for c in Game.party:
			if LehanQuests.key_of(c) == host:
				c.hits = maxi(1, c.hits - int(fx.substr(9)))
	else:
		MarshRoad.apply(fx)


## After a placed group is beaten. All three of the old drains' groups beaten ends the quest by
## fighting. Returns a line for the log, or "".
static func won(tag: String) -> String:
	if tag == "elder":
		LehanQuests.apply("q:d_elder=fought")
		return "(The elder is gone. The sea gate's wheel is free.)"
	if tag == "":
		return ""
	LehanQuests.apply("q:d_grp_%s=1" % tag)
	if ["1A", "1C", "1T"].all(func(k): return q("d_grp_" + k) != "") and q("aub_thing") == "trail":
		apply("end:fight")
		return "(The old drains are quiet. Nothing will come up into Grell's warehouse now. He'll want to hear, and pay.)"
	return ""
