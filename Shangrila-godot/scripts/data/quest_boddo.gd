class_name BoddoQuest
extends RefCounted
## Boddo's debt of honour, a Lehan quest (see LehanQuests and IDEAS.md). Tam Reed, a porter, once
## pulled Boddo out of the river. Tam died this spring, and Master Gell, the warehouse master,
## struck his last fourteen weeks' wages from the book. Boddo swore Tam's widow Hanna would be
## paid, but nobody listens to a Thuug accusing a human merchant.
##
## First the proof: the wage book in Gell's warehouse (talk your way to a look and spot the lie,
## lift the book, or come back after dark). Then Gell himself: shame him in front of his porters
## or lean on him. Or skip all that and pay Hanna yourself.
##
## Each way in, and each way with Gell, is a try (LehanQuests.attempt): one go per character, again
## after a raise. Quest values: boddo = proof / found / failed / paid / self / done; boddo_look
## (the clerk has shown the ledger); boddo_wary (Gell is on guard); boddo_tried_spirit; boddo_nudge.

const OWED := 40      # what Tam was owed, if the host pays it
const CHECK := 9       # Game.NORMAL
const TRY_AGAIN := {"n": "(That didn't work. Go into the warehouse again: someone else may try, or another way.)"}


static func _host() -> String:
	return LehanQuests.host_key()


static func _say(t: String) -> Dictionary:
	return {"s": _host(), "t": t}


static func _fx(f: String) -> Dictionary:
	return {"fx": f, "wait": 0.1}


static func _tried(way: String) -> bool:
	return LehanQuests.get_q("boddo_tried_" + way) != ""


# ---------------------------------------------------------------- Boddo in the square

static func talk() -> Array:
	match LehanQuests.get_q("boddo"):
		"":
			return _offer()
		"proof", "found", "failed":
			return _waiting()
		"paid", "self":
			return _return(LehanQuests.get_q("boddo") == "self")
	return []


static func _offer() -> Array:
	var out: Array = [
		{"s": "boddo", "t": "Hm."},
		_say("That's a heavy load, even for a Thuug."),
		{"s": "boddo", "t": "Not as heavy as a debt. A Thuug pays what he owes. Boddo cannot. Not alone."},
		{"s": "boddo", "t": "Tam Reed pulled Boddo out of the river, two winters back. The spring flood had Boddo under a drifting barge. A Thuug can hold his breath a long time, but not for ever. Tam did not let go."},
		{"s": "boddo", "t": "Tam died in the spring. Fever. Master Gell, at the warehouse, says Tam was paid to the end. He was not. Fourteen weeks. Forty silver. His widow Hanna sells her pots to eat."},
		{"s": "boddo", "t": "Boddo went to Gell. Gell laughed. Boddo went to the watch. The watch laughed. A Thuug's word against a merchant's book."},
		{"i": "He doesn't raise his voice. He doesn't need to. That is the anger of someone who has waited a long time, and will wait longer."},
	]
	out.append_array(LehanQuests.errand_comment())
	var opts: Array = []
	opts.append({"t": "Then we'll find the book that proves it.", "say": _host(),
		"after": [{"s": "boddo", "t": "The book is in Gell's warehouse. Where the smith's street meets the square. Big doors, a barrel on the sign."},
			{"s": "boddo", "t": "Boddo cannot go in. Gell's men know Boddo's shell."},
			_fx("q:boddo=proof"), _fx("place:warehouse"),
			{"n": "(Find proof in Gell's Warehouse, now on the town map: where the smith's street meets the square.)"}]})
	var kind := LehanQuests.host_trait(["Generous", "Pious", "Honest"])
	opts.append(_pay_option(kind))
	opts.append({"t": "Not my debt.", "say": _host(),
		"after": [{"s": "boddo", "t": "No. It is Boddo's. Boddo will be here. Boddo is always here."}]})
	out.append({"choice": "boddo", "options": opts})
	return out


static func _pay_option(tag: String) -> Dictionary:
	var can := Game.party_silver() >= OWED
	var after: Array
	if can:
		after = [_fx("pay:%d" % OWED), _fx("q:boddo=self"), _fx("q:boddo_way=self"),
			{"n": "You count out %d silver. Boddo looks at the coins for a long moment, then closes his big hand around them." % OWED},
			{"s": "boddo", "t": "Boddo will take it to Hanna. Today."}] + _return(true)
	else:
		after = [{"n": "You count your silver. It does not come to %d." % OWED},
			{"s": "boddo", "t": "Kind. But a purse cannot pay what it does not have."}]
	return {"t": "Forty silver? I'll pay it myself. (%d silver)" % OWED, "say": _host(),
		"tags": [tag] if tag != "" else [], "tip": "Pay Hanna from your own purse",
		"after": after}


static func _waiting() -> Array:
	var st := LehanQuests.get_q("boddo")
	var line := "Gell's book. In the warehouse, where the smith's street meets the square." if st == "proof" \
		else ("You have the book. Now make Gell pay." if st == "found"
			else "Gell has burned the page. Boddo saw the smoke. There is no proof now. Only silver.")
	var opts: Array = [{"t": "Not yet.", "say": _host(), "after": [{"s": "boddo", "t": "Hm."}]}]
	opts.push_front(_pay_option(LehanQuests.host_trait(["Generous", "Pious", "Honest"])))
	return [{"s": "boddo", "t": line}, {"choice": "boddo_wait", "options": opts}]


static func _return(self_paid: bool) -> Array:
	var out: Array = []
	if self_paid:
		out.append({"s": "boddo", "t": "Hanna wept. She thought it came from Gell, at last. Boddo did not tell her otherwise."})
		out.append({"s": "boddo", "t": "Your silver paid Boddo's debt. That makes Boddo's debt yours. Gell still sleeps soundly, but Boddo will not forget who paid."})
	else:
		out.append({"s": "boddo", "t": "Gell's own clerk came to Hanna's door with forty silver in a bag. Gell's porters were watching. The whole street knows."})
		out.append({"s": "boddo", "t": "Tam is paid. Boddo's debt is paid. And Gell will remember Boddo's shell now. Good."})
	out.append({"s": "boddo", "t": "Boddo carries. Boxes, barrels, friends who fall. Boddo will carry for you. At the inn, when you want him."})
	out.append(_fx("q:boddo=done"))
	out.append(_fx("recruit:boddo"))
	out.append({"n": "(Boddo is now on the inn's list. He asks no fee.)"})
	out.append_array(LehanQuests.finish_xp_steps("boddo"))
	out.append_array(LehanQuests.quest_finished_steps())
	return out


# ---------------------------------------------------------------- Gell's warehouse

## Going in at the warehouse door.
static func warehouse() -> Array:
	match LehanQuests.get_q("boddo"):
		"proof":
			return _look_for_proof()
		"found":
			return [{"n": "Gell's warehouse. Master Gell himself is at the desk today, a heavy man with rings on every finger."}] + _confront()
		"failed":
			return [{"n": "Gell sees you at the door and smiles. \"Lost something?\" A porter shuts the door in your face."}]
		"":
			return [{"n": "Sacks, barrels and the smell of tar. A clerk looks up from a high desk."},
				{"n": "\"Buying or selling? Neither? Then out. This is a place of business.\""}]
	return [{"n": "Gell's warehouse. The porters glance at you and go back to their work, a little more carefully than before."}]


## Each speaker asks the clerk their own way (Boddo isn't with you yet).
const STORE_LINES := {
	"joss": "We've goods to store, and money to pay for it. Show us what you keep, and what it costs.",
	"maera": "We need somewhere to store goods. What do you keep here, and what do you charge?",
	"ommuk": "We have goods that need a dry roof. Show us what you keep here, and what it costs, and we will think on it.",
	"ithrae": "We may have goods to store. May we see what you keep, and what you charge?",
	"tikkat": "We have goods! Lots of goods. Valuable ones. Where would they go, and how much? Show us the book.",
	"lisbet": "We're shopping for storage, love. Show us what you keep, and what it costs. A girl likes to compare.",
	"skee": "Skee's friends have goods. They need a dry place. No rats. What do you keep here? What does it cost?",
}


static func _look_for_proof() -> Array:
	var out: Array = [{"n": "Sacks, barrels and the smell of tar. A clerk with ink to his elbows sits at a high desk. Beside him lies a fat ledger: the wage book."}]
	out.append_array(LehanQuests.errand_comment())
	var opts: Array = []
	var eye := LehanQuests.best("perception")
	if LehanQuests.get_q("boddo_look") == "":
		opts.append({"t": "We're looking to store goods. Can we see what you keep, and what it costs?",
			"lines": STORE_LINES, "try": LehanQuests.attempt("boddo_ask", "talk", Game.EASY),
			"tip": "Talk gets a look at the ledger; then Perception or Lore may spot the lie in it.",
			"pass": [{"n": "The clerk turns the ledger round, proud of his neat columns. Names and figures, page after page."},
				_fx("q:boddo_look=1"), {"choice": "ledger", "options": _ledger_options() + [{"t": "Leave for now.", "silent": true, "after": []}],
					"prompt": "Choose (1-3)"}],
			"fail": [{"n": "The clerk looks {who} up and down, and sniffs. \"Gell deals with merchants, not with whatever you are.\""}, TRY_AGAIN]})
	else:
		out.append({"n": "The clerk remembers you, and lets you look at the wage book again while he writes."})
		opts.append_array(_ledger_options())
	opts.append({"t": "Wait for the clerk to look away, and lift the wage book.", "silent": true,
		"try": LehanQuests.attempt("boddo_lift", "thievery", CHECK), "tip": "If it fails, Gell's men are wary of you.",
		"pass": [{"n": "A cart backs into the door with a crash. While the clerk shouts at the carter, the wage book goes under {who}'s coat."},
			_fx("xp:%s" % LehanQuests.CHECK_XP)] + _found(true),
		"fail": [{"n": "{who}'s hand is on the ledger when the clerk turns round. \"Thief! Out! Out!\" Two porters see you to the street."},
			_fx("q:boddo_wary=1"), TRY_AGAIN]})
	var night_fail: Array = [{"n": "After dark, the loading door creaks. The watchman isn't asleep. He's big, and he has a cudgel."}]
	var fight := _scuffle()
	night_fail.append_array(fight.steps)
	if fight.won:
		night_fail.append({"n": "The watchman sits down hard among the sacks. Nobody stops you taking the wage book."})
		night_fail.append(_fx("q:boddo_wary=1"))
		night_fail.append_array(_found(true))
	else:
		night_fail.append(TRY_AGAIN)
	opts.append({"t": "Come back after dark, and in through the loading door.", "silent": true,
		"try": LehanQuests.attempt("boddo_night", "stealth", CHECK),
		"tip": "Whoever tries goes first. If it fails: a scuffle with the watchman (Combat, helped by the rest of the party).",
		"pass": [{"n": "After dark, the loading door gives to {who}'s shoulder. Inside, a watchman snores on a sack of grain. The wage book is where the clerk left it."},
			_fx("xp:%s" % LehanQuests.CHECK_XP)] + _found(true),
		"fail": night_fail})
	if LehanQuests.can_nudge("boddo") and not _tried("spirit"):
		var ok := Game.check(eye, "perception", CHECK, 4)
		var after: Array = [_fx("q:boddo_tried_spirit=1"), _fx("q:boddo_nudge=used"), LehanQuests.nudge_line()]
		if ok:
			after.append({"n": "Across the room, upside down, one line in the wage book seems to stand out from the rest, as if someone had underlined it."})
			after.append_array(_found(false))
		else:
			after.append({"n": "The figures swim, and settle, and say nothing. Whatever the spirit is looking for, it isn't on this page."})
			after.append(TRY_AGAIN)
		opts.append({"t": "Let the spirit look at the ledger with you.", "tags": ["Spirit"], "silent": true,
			"ok": ok, "checks": [LehanQuests.chk(eye, "perception", CHECK, 4, "the spirit's help")],
			"tip": "The spirit can help once on this quest.", "after": after})
	opts.append({"t": "Leave for now.", "silent": true, "after": []})
	out.append({"choice": "proof", "options": opts, "prompt": "Choose (1-%d)" % opts.size()})
	return out


## With the ledger in front of you: spotting the lie in it (Perception or Lore, one try each).
static func _ledger_options() -> Array:
	var hidden := [{"n": "Columns of names and figures. If there's a lie in them, it hides from {who}."}, TRY_AGAIN]
	return [
		{"t": "Read down the porters' wages, line by line.", "silent": true,
			"try": LehanQuests.attempt("boddo_ledger_eye", "perception", CHECK),
			"pass": [{"n": "{who} reads down the porters' wages..."}, _fx("xp:%s" % LehanQuests.CHECK_XP)] + _found(false),
			"fail": hidden},
		{"t": "Go through the sums, the way a scholar checks an old account.", "silent": true,
			"try": LehanQuests.attempt("boddo_ledger_sums", "lore", CHECK),
			"pass": [{"n": "{who} runs a finger down the sums, and stops where they stop adding up..."}, _fx("xp:%s" % LehanQuests.CHECK_XP)] + _found(false),
			"fail": hidden},
	]


## The proof, read out; then Gell (at once, or on another visit if the book was taken).
static func _found(taken: bool) -> Array:
	var out: Array = [
		{"n": "There it is. \"Tam Reed, porter: fourteen weeks.\" A line through it, and in another ink: \"Died. No claim.\" Below, the same sum, paid to \"O. G.\""},
		{"i": "Forty silver for a dead man's widow, into a rich man's pocket. The host's jaw tightens. So does something underneath it."},
		_fx("q:boddo=found"),
	]
	if taken:
		out.append(_fx("q:boddo_page=1"))
		out.append({"n": "(You have Tam's page from the wage book. Go back into the warehouse to face Master Gell with it.)"})
	else:
		out.append({"n": "Heavy footsteps on the stairs. Master Gell comes down to see who's reading his books: a heavy man with rings on every finger."})
		out.append_array(_confront())
	return out


## Each speaker shames Gell their own way.
const SHAME_LINES := {
	"joss": "Let's read this out loud, shall we? So every porter in here hears what you did to Tam Reed.",
	"maera": "Listen, all of you. I'm going to read out what he did to Tam. Every word.",
	"ommuk": "A thing done in the dark should be read in the light. Listen, all of you. This is what was done to Tam.",
	"ithrae": "Everyone here should hear this. It's what was done to Tam Reed, in Master Gell's own book.",
	"tikkat": "Story time! Gather round, porters. This one's about Tam, and it has a villain in it. Guess who.",
	"lisbet": "Gather round, my loves. Master Gell's been keeping a little secret about Tam. Let me read it to you.",
	"skee": "Skee will read it out. Loud. So every porter hears what Gell did to Tam.",
}
## Each speaker leans on Gell their own way.
const LEAN_LINES := {
	"joss": "Pay the widow. Or the next time you lean on a porter, I lean back. And I lean hard.",
	"maera": "Pay her. Or the next porter you lean on, someone leans back. Maybe me.",
	"ommuk": "Pay her. A tree that leans on the others will one day find them leaning back. Perhaps today.",
	"ithrae": "Pay her, Master Gell. Otherwise the next time you lean on a porter, someone will lean back. I'd rather it didn't come to that.",
	"tikkat": "Pay her! Or the next time you lean on a porter, he leans back. With friends. Big friends. Not me, them.",
	"lisbet": "Pay her, sweet. Or the next porter you lean on leans back, and you won't see which one.",
	"skee": "Pay her. Or the next porter you lean on leans back. Skee will be watching. Skee is always watching.",
}


## Facing Gell with the proof: shaming him or leaning on him, one try each. Once nobody has a try
## left at either, he can't be moved until someone is raised (the page is kept; paying the widow
## through Boddo is always open).
static func _confront() -> Array:
	var wary := LehanQuests.get_q("boddo_wary") != ""
	var bonus := -1 if wary else 0
	var tag := LehanQuests.host_trait(["Proud", "Hot-tempered", "Brave", "Vengeful", "Greedy"])
	var shame := LehanQuests.attempt("boddo_shame", "talk", CHECK, bonus + 1,   # the porters are on Tam's side
		_why(["the porters are on Tam's side +1", "Gell is wary -1" if wary else ""]))
	var lean := LehanQuests.attempt("boddo_lean", "combat", CHECK, bonus + (1 if tag != "" else 0),
		_why([tag + " +1" if tag != "" else "", "Gell is wary -1" if wary else ""]))
	var out: Array = []
	if LehanQuests.triers(shame).is_empty() and LehanQuests.triers(lean).is_empty():
		out.append({"n": "Gell doesn't even look up. \"You again. Say it all once more, if you like. Nobody's listening.\""})
		out.append({"n": "(None of you can move Gell now. Come back once someone is better at Talk or Combat, or pay the widow yourselves: talk to Boddo.)"})
	var opts: Array = []
	var paid: Array = [_fx("q:boddo=paid"), _fx("xp:%s" % LehanQuests.CHECK_XP), {"n": "(Go back to Boddo in the market square.)"}]
	var budge := {"n": "(Gell won't budge for {who}. Someone else may try, or the other way, if you come back.)"}
	opts.append({"t": "Read it out, so every porter in here can hear what you did to Tam.", "lines": SHAME_LINES, "try": shame,
		"pass": [{"n": "{who} reads Tam's line out loud. The porters stop working. One by one, they turn to look at Gell."},
			{"n": "\"A mistake,\" says Gell, too loudly. \"A clerk's mistake. The widow will be paid. Today.\""}] + paid,
		"fail": [{"n": "{who} reads Tam's line out loud. Gell laughs. \"Porters can't read, friend. And they know who pays them.\" The porters look at their feet."},
			_fx("q:boddo_wary=1"), budge]})
	var lean_fail: Array = [{"n": "Gell snaps his fingers. Two of his biggest porters step up behind you."}]
	var fight := _scuffle()
	lean_fail.append_array(fight.steps)
	if fight.won:
		lean_fail.append({"n": "Gell looks at his porters, groaning among the barrels, and goes pale. \"All right! Forty, to the widow. Just go.\""})
		lean_fail.append(_fx("q:boddo=paid"))
		lean_fail.append({"n": "(Go back to Boddo in the market square.)"})
	else:
		lean_fail.append(budge)
	opts.append({"t": "Pay her, or the next time you lean on a porter, someone leans back.",
		"tags": [tag] if tag != "" else [], "lines": LEAN_LINES, "try": lean,
		"tip": "Looking dangerous. If it fails: a scuffle with his porters.",
		"pass": [{"n": "{who} leans over the desk until Gell has to lean back. Nobody says anything for a while."},
			{"n": "\"Fine,\" Gell says at last. \"Forty. To the widow. And then I never see you again.\""}] + paid,
		"fail": lean_fail})
	opts.append({"t": "Leave, and think about it.", "silent": true, "after": []})
	return out + [{"choice": "gell", "options": opts, "prompt": "Choose (1-%d)" % opts.size()}]


## A scuffle (a last resort): the best fighter and the party's numbers against Gell's men.
## Losing costs everyone some hits, but nobody is killed. Returns {won, steps}.
static func _scuffle() -> Dictionary:
	var fighter := LehanQuests.best("combat")
	var helpers := mini(Game.party.size() - 1, 2)
	if Game.check(fighter, "combat", CHECK, helpers):
		return {"won": true, "steps": [{"result": true, "who": _first(fighter)}, {"n": "A short, ugly scuffle among the barrels. %s ends it, and Gell's men decide they are not paid enough for this." % _first(fighter)},
			_fx("xp:%s" % LehanQuests.CHECK_XP)]}
	return {"won": false, "steps": [{"result": false, "who": _first(fighter)}, {"n": "A short, ugly scuffle among the barrels, and you lose it. You end up in the gutter, bruised, with your ears ringing."},
		_fx("hurt:3"), _fx("q:boddo_wary=1")]}


## Where a bonus comes from, for the check's tooltip.
static func _why(parts: Array) -> String:
	return ", ".join(parts.filter(func(p): return p != ""))


static func _first(c: Dictionary) -> String:
	return c.name.split(" ")[0]

