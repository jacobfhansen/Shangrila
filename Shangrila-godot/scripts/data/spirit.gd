class_name SpiritData
extends RefCounted
## What the spirit's own sheet shows (SpiritSheet): its powers, the remnants of itself it has
## gathered, the memories that have come back, and the lore the company has found. Everything is
## worked out from the quest values already kept (LehanQuests), so older saves show it all too.

## How many remnants there are in all (IDEAS.md: 6-9; nine for now). The spirit's level is how
## many it has gathered, itself included.
const TOTAL := 9

## The powers still asleep in remnants not yet found, hinted at but not named (IDEAS.md, R1-R9).
const LOCKED := ["To be wherever its followers are, however far apart.",
	"To mend what is broken in them.",
	"To speak to them where they sleep.",
	"To reach further, and hold more.",
	"To choose which of them it lives in.",
	"To keep a safe place of its own.",
	"To be obeyed.",
	"To call back the dead."]


static func q(k: String) -> String:
	return LehanQuests.get_q(k)


static func host_name() -> String:
	var h := LehanQuests.host_char()
	return str(h.name) if not h.is_empty() else ""


## [{name, text}] the spirit can do now.
static func powers() -> Array:
	var out: Array = []
	var host := host_name()
	if host == "":
		return out
	var first: String = host.split(" ")[0]
	out.append({"name": "Its host", "text": "The spirit lives in %s. It sees and acts only where %s is, and it knows its host's nature as its own." % [host, first]})
	out.append({"name": "Guide the blow", "text": "In a fight away from the mines, the spirit lends %s's next blow a little of its sureness." % first})
	out.append({"name": "Ward", "text": "In a fight away from the mines, the spirit turns aside the next blow aimed at %s." % first})
	if Game.story.get("host_control", false):
		out.append({"name": "Hold on the host", "text": "In a fight the spirit commands %s fully. The others still choose for themselves." % first})
	out.append({"name": "Remembering", "text": "Where it once was, the spirit can dig up what it knew: the way across a drowned hall, the old knots of the coast. Remembering hurts its host."})
	if Game.has_insight():
		out.append({"name": "Insight", "text": "From the marsh remnant: the spirit sees into everyone who follows it, not only its host. Their nature and nerve show on the character sheet."})
	return out


## [{name, text, found}] in the order gathered, then the ones it can feel, then the unknown.
static func remnants() -> Array:
	var out: Array = [{"name": "The roadside shrine", "found": true,
		"text": "Where it woke, in an old stone by the road, and took hold of its host just before the stone was broken."}]
	if Game.remnants() >= 2:
		out.append({"name": "The Drowned Shrine", "found": true,
			"text": "In the Thuug marshes, drowned in the basin of the king's own temple. It brought Insight."})
		if "aubermont" in Game.known:
			out.append({"name": "Felt, not found", "found": false,
				"text": "North, behind iron, in a house that knows its name: Aubermont."})
	elif q("m_record") != "":
		out.append({"name": "Felt, not found", "found": false,
			"text": "Drowned in black water at the old shrine in the marshes, the jailer's record says."})
	return out


## Its own body: what the spirit knows of where it lies.
static func body() -> String:
	if q("m_warden") != "":
		return "Its body lies behind the bronze and iron gate deep in Lehan's mines, and the Warden stands before it. No blade can harm the Warden while the spirit is in pieces."
	if q("m_reached_3") != "":
		return "Somewhere below the sealed galleries in Lehan's mines. It can feel the cold of it."
	if Game.mines_entered():
		return "Deep under Lehan. It pulls from below the mines."
	return "Somewhere it cannot feel yet."


## [{title, lines (the spirit's own words), cut (a cutscene to watch again, or "")}] in story order.
static func memories() -> Array:
	var out: Array = []
	var host: String = Game.story.get("host", "")
	if host == "":
		return out
	out.append({"title": "Waking", "cut": "possess:" + host,
		"lines": ["Light. An old stone by the road, older than I can say. A crown cut in it. Mine?",
			"I was fading, and I held on to one of them. For a moment: a hall full of light, and a crowd bowing to me."]})
	if q("m_reached_3") != "":
		out.append({"title": "The cold below", "cut": "",
			"lines": ["Here. They brought me here. I remember the cold, and the sound of the stones going in, one by one."]})
	if q("m_warden") != "":
		out.append({"title": "The gate", "cut": "",
			"lines": ["The gate. I am behind that gate. All of me that is left.",
				"Iron and oath. They made it to hold me, and no blade of theirs can touch it. Not while I am in pieces."]})
	if q("s_reached_1") != "":
		out.append({"title": "A house in the marsh", "cut": "",
			"lines": ["I built this. No: I had it built. I remember standing where the water is now, watching them carry stone."]})
	if q("marsh_ubba") != "":
		out.append({"title": "Iron on my brow", "cut": "",
			"lines": ["Iron on my brow. Stone going down into black water, one block after another. I remember the weight of it. I remember not caring."]})
	if q("skee_touched") != "":
		out.append({"title": "The broken ward under Lehan", "cut": "",
			"lines": ["I have been near this before. I don't know when.", "Pale stone, and a door closing."]})
	if q("s_remnant") == "merged" or Game.remnants() >= 2:
		out.append({"title": "Everyone but her", "cut": "remnant",
			"lines": ["A hall of white stone, open to the sky, full of people. A crown of plain iron, heavy and cold. Banners from a dozen beaten armies, and everyone cheering.",
				"And among the faces, a woman of the tall, pale people. She didn't cheer. She looked at me the way you look at weather, and walked out.",
				"I was loved. I was. Everyone loved me. Everyone but her."]})
	if q("aub_edrin") != "":
		out.append({"title": "The tune", "cut": "",
			"lines": ["That tune. I know that tune. A song made for someone, by someone who lost her."]})
	if q("aub_crest") != "":
		out.append({"title": "My lords", "cut": "",
			"lines": ["Five of them. My lords. I gave them their swords. I remember their faces, nearly."]})
	if q("aub_house") != "":
		out.append({"title": "The keeper of the keys", "cut": "",
			"lines": ["A Morvane carried my keys. He stood at my door every night of my reign, and then he locked it from the other side."]})
	if q("d_drawing") != "":
		out.append({"title": "The boat", "cut": "",
			"lines": ["That's me. On the wall. And her, in the boat, going. Going away from me.", "What is my hand doing? Why is it raised like that?"]})
	if q("d_gate") == "open":
		out.append({"title": "The king's sea", "cut": "tide",
			"lines": ["I raised my hand. The sea stood up. I remember it now. I remember how it felt, and it felt like nothing. Like brushing a fly away.",
				"They gave her a boat. That's all they did."]})
	return out


## [{title, text}] what the company has found out, in story order.
static func lore() -> Array:
	var out: Array = []
	if q("skee_lore") != "":
		out.append({"title": "The broken ward under Lehan", "text": "A statue, broken on purpose, in a bricked-up chamber under the town, with a crown or circlet on it. Warding script older than Lehan: \"...kept below... let it sleep.\""})
	if q("m_words") != "":
		out.append({"title": "The jailers' words", "text": "Cut into the wall of the sealed galleries in the mines: \"First we bound him. Then we sealed him. Now, for ever, we keep watch.\""})
	if q("m_seal") != "":
		out.append({"title": "The Holm Seal", "text": "A signet from the jailers' armoury: a tower within a ring of chain, and the words \"WE HOLD\". The mark of one of Lehan's old families."})
	if q("m_record") != "":
		out.append({"title": "The jailer's record", "text": "\"...the body we sealed below, and set the Warden at the gate. Iron and oath will hold it: no blade of ours can harm the Warden, nor any blade while the pieces of the tyrant still sleep apart. The second piece we took to the marsh-folk's causeway and drowned it at the old shrine...\""})
	if q("marsh_ubba") != "":
		out.append({"title": "Ubba's story", "text": "A king came down from the hills, crowned in iron, and made the Thuugs carry stone into the marsh to build him a house. Then his own lords turned on him, drowned something in his house and sealed the door. The water there has never cleared since."})
	if q("s_order") == "known":
		out.append({"title": "Crown, chain, wave", "text": "The panels at the Drowned Shrine: a king crowned, a king bound by his own lords, a king drowned."})
	if q("s_reign_K") != "" or q("s_reign_J") != "":
		var parts: Array = []
		if q("s_reign_K") != "":
			parts.append("the crown, with everyone on their knees; then the rose: he loved a woman, and she would not have him")
		if q("s_reign_J") != "":
			parts.append("after the rose, fire: he burned her people, the tall ones; then his own lords put him in chains; then the water")
		out.append({"title": "The king's reign", "text": "The temple's carvings: " + "; ".join(parts) + "."})
	if q("marsh_song") != "":
		out.append({"title": "The skipping rhyme", "text": "Oggal's children skip to it, and nobody remembers what it is about:\n" + ShrineQuest.SONG})
	if q("s_tracks") != "":
		out.append({"title": "The broken ward", "text": "At the Drowned Shrine, a ward-stone like those under Lehan, broken a few weeks ago. City boots, hobnailed, and a grey thread. The oath-keepers came for the remnant before the company did."})
	if q("aub_crest") == "read":
		out.append({"title": "The fifth crest", "text": "Aubermont's Founders' statue: five lords round a broken crown. The name under the tower and the key is chiselled off, but a line is left: \"...who keep the key, and the oath, and the door.\""})
	if q("aub_house") != "":
		out.append({"title": "House Morvane", "text": "Keepers of the Key, to whom the oath was given, on the Founders' roll. But a later hand in the margin says they gave the key up in the year of the grey fever, and its keeping passed to another house, unnamed. The other oaths: the Calders to carry, the Ferrants to count, the Aldanes to stand at the door, the Hollins to mourn."})
	if q("aub_hesk") != "":
		out.append({"title": "Pell", "text": "The runaway footman served two houses, the Hollins and the Morvanes. Nan knew him in the Hollins' coat, Odo as a Morvane footman. Under an old tower, behind an iron door with no keyhole, something whispered. Which house's tower, he never said."})
	if q("aub_ship") != "":
		out.append({"title": "The black ship's crates", "text": "Old grey shrine stones, carved like the roadside shrine. Someone on the hill is pulling down the old shrines and bringing them home. The ship flies the Calders' pennant."})
	if q("aub_crates") == "morvane":
		out.append({"title": "Where the crates went", "text": "The night before Founders' Night, Wat watched the carts go up the cart road, past the Calders' yard and the Hollins', and in at the back of House Morvane."})
	if q("aub_shiphouse") == "smuggles":
		out.append({"title": "House Calder", "text": "They carry and don't ask, and smuggle with Sasska's people: three claws chalked on their bales. Their factor lies about it."
			if AubermontData.claws_known() else "They carry and don't ask, and smuggle: wet cargo off the night boats, marked with three claws in chalk. Whose mark? Their factor lies about it."})
	if q("aub_wheel") == "ruined":
		out.append({"title": "House Ferrant", "text": "Nearly ruined, and hiding it. They own the north road's toll and note everyone from Lehan, whose council owes them. The feast is to seal a match with the Aldanes. Aldric reads in their library."})
	if q("aub_lions") == "plot":
		out.append({"title": "The Aldanes", "text": "Forty hired swords. On Founders' Night they mean to accuse the Morvanes before the whole hill and break them, true or not, and take the first seat. Ysolde stands with them, and has her doubts."})
	var hints: Array = []
	if q("aub_sheaf_h_bread") != "":
		hints.append("they feed the poor for a man who, long ago, was kept where nobody fed him")
	if q("aub_sheaf_h_grey") != "":
		hints.append("their grey is for remembering someone, the week before Founders' Night")
	if q("aub_sheaf_h_crown") != "":
		hints.append("Wenna drew a crown in a ring in the air when the broken crown was named")
	if q("aub_sheaf_lore") != "":
		hints.append("an old carving of the king over their chapel door")
	if q("aub_sheaf") != "mourners" and not hints.is_empty():
		out.append({"title": "House Hollin?", "text": "What Wenna let slip: %s. She won't say more to strangers." % "; ".join(hints)})
	if q("aub_sheaf") == "mourners":
		out.append({"title": "House Hollin", "text": "Every year, the week before Founders' Night, they go into grey and mourn the old king, whom they think wronged. A chapel with his crowned face in old shrine stone. Their grey is mourning grey."})
	if q("d_tally") != "":
		out.append({"title": "The Tidefolk's tally", "text": "In the drains under Aubermont's docks, rows of tallies cut by the Tidefolk who hid there: the days, and how many of them were still alive. The last row has one."})
	if q("d_record") != "":
		out.append({"title": "The elder's knots", "text": "The night of the boat: a tall lady of the pale people and a man with a cut across his face rowed west for the islands. The morning: the king raised his hand at the sea wall, and the sea came over the mudflats. The count of the living: 212, 140, 61, 30, 9, 2."})
	return out
