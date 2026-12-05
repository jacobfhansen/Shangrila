extends Control
## MainDlog - New / Load / Quit.


## The travellers' places round the fire in the title scene: [foot x, facing right?], filled in
## this order. The fire is at x 530.
const SEATS := [[494, true], [568, false], [460, true], [604, false], [426, true], [392, true]]
const FIRE_X := 530.0

var latest: Variant = null   # the slot of the most recent save, or null


func _ready() -> void:
	latest = latest_slot()
	var data: Dictionary = _read(latest) if latest != null else {}
	# A paper theatre at night: on the left where the latest save has got to (the roadside shrine
	# at the start), on the right the company round its fire (tools/paper_textures.py, title_scene).
	Ui.image(self, "paper_title_" + chapter(data), Rect2(0, 0, 640, 480))
	_seat_party(data.get("party", []))
	Ui.title(self, "SHANGRILA", Vector2(0, 40), 46, 640, HORIZONTAL_ALIGNMENT_CENTER)
	var y := 172
	if latest != null:
		y = 152
		Ui.btn(self, "Continue", Rect2(260, y, 120, 34), _on_continue, "Go on from the last saved game")
		y += 44
	Ui.btn(self, "New", Rect2(260, y, 120, 34), _on_new)
	var res := Ui.btn(self, "Load", Rect2(260, y + 44 if latest != null else y + 52, 120, 34), _on_resume, "Load a saved game")
	res.disabled = not Game.has_save()
	if res.disabled:
		res.tooltip_text = "No saved game yet"
	y += 88 if latest != null else 104
	Ui.btn(self, "Quit", Rect2(260, y, 120, 34), func(): get_tree().quit())
	var cp := Ui.btn(self, "Start at...", Rect2(270, y + 40 if latest != null else y + 42, 100, 26), _on_checkpoint,
		"For testing: start at a later point in the story")
	cp.add_theme_font_size_override("font_size", 12)
	if latest != null:
		_save_note(latest)
	else:
		Ui.label(self, "Something old stirs beneath a roadside shrine.\nFive travellers have made camp beside it for the night.",
			Vector2(0, 360), 13, Ui.DIM, 640, HORIZONTAL_ALIGNMENT_CENTER)


## The slot saved last (the automatic save counts), or null when there is none.
static func latest_slot() -> Variant:
	var best: Variant = null
	var when := -1
	for sl in Game.save_slots():
		var path := Game.slot_path(sl)
		if FileAccess.file_exists(path) and FileAccess.get_modified_time(path) > when:
			when = FileAccess.get_modified_time(path)
			best = sl
	return best


static func _read(slot: Variant) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(Game.slot_path(slot)))
	return d if d is Dictionary else {}


## Which part of the story a save is in, for the title scene: "prologue" (the shrine and the road),
## "lehan", "mines", "marsh" (Oggal and the drowned shrine) or "aubermont" (the city and its drains).
static func chapter(d: Dictionary) -> String:
	if d.is_empty():
		return "prologue"
	var loc: String = d.get("location", "")
	var site: String = d.get("site", "")
	var screen: String = d.get("screen", "")
	if screen == "city" or site == "drains" or loc == "aubermont":
		return "aubermont"
	if screen == "village" or site == "shrine" or loc == "marsh_shrine":
		return "marsh"
	if loc == "mines" or screen == "dungeon":
		return "mines"
	if d.get("story", {}).get("road_done", false) or loc == "lehan" and screen != "prologue":
		return "lehan"
	return "prologue"


## The travellers round the fire: the party of the latest save, one cut-out each by race (and,
## for humans, by calling); with no save, the five of the prologue.
func _seat_party(party: Array) -> void:
	var kinds := []
	if party.is_empty():
		kinds = ["warrior", "nisk", "thuug", "aeldroe", "ranger"]
	for c in party:
		kinds.append(_kind(int(c.get("race", 0)), int(c.get("cls", 0))))
	for i in mini(kinds.size(), SEATS.size()):
		var seat: Array = SEATS[i]
		var t := TextureRect.new()
		t.texture = Ui.tex("paper_sitter_" + kinds[i])
		t.flip_h = not seat[1]
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var near := clampf(1.0 - absf(float(seat[0]) - FIRE_X) / 150.0, 0.0, 1.0)
		t.modulate = Color(0.62, 0.6, 0.66).lerp(Color(1.25, 1.05, 0.88), near)   # lit by the fire
		add_child(t)
		Ui.place(t, Rect2(float(seat[0]) - 50, 358 - 126, 100, 130))


static func _kind(race: int, cls: int) -> String:
	match Game.RACES[clampi(race, 0, 3)]:
		"Thuug": return "thuug"
		"Aeldroe": return "aeldroe"
		"Nisk": return "nisk"
	match Game.CLASSES[clampi(cls, 0, Game.CLASSES.size() - 1)]:
		"Warrior", "Paladin": return "warrior"
		"Ranger": return "ranger"
	return "robed"


## A paper note on the latest save: where, which day, and who (the fallen in grey).
func _save_note(slot: Variant) -> void:
	var info: Dictionary = Game.save_info(slot)
	Ui.parchment(self, Rect2(150, 356, 340, 54))
	Ui.label(self, "%s, day %d" % [info.get("where", "?"), info.get("day", 0)], Vector2(150, 361), 13, Ui.INK, 340,
		HORIZONTAL_ALIGNMENT_CENTER)
	var names := []
	for p in info.get("party", []):
		names.append("[color=#9a8a70]%s (fallen)[/color]" % p[0] if p[1] == "dead" else str(p[0]))
	var who := RichTextLabel.new()
	who.bbcode_enabled = true
	who.fit_content = true
	who.scroll_active = false
	who.mouse_filter = Control.MOUSE_FILTER_IGNORE
	who.add_theme_color_override("default_color", Ui.INK)
	who.add_theme_font_size_override("normal_font_size", 12)
	who.text = "[center]%s[/center]" % ", ".join(names)
	add_child(who)
	Ui.place(who, Rect2(156, 382, 328, 24))


func _on_continue() -> void:
	var screen := Game.load_game(latest)
	if screen == "":
		await Game.main.message("The saved game could not be read.")
		return
	Game.main.goto(screen)


func _on_new() -> void:
	if Game.has_save() and not await Game.main.confirm("Start a new game?\nYour saved games stay on disk until you save over them."):
		return
	Game.main.goto("prologue", {"new_game": true})


func _on_checkpoint() -> void:
	var where: int = await Game.main.choose("Start at which point in the story? (For testing.)",
		Checkpoints.LIST.map(func(e): return e[1]))
	if where < 0:
		return
	var hosts: Array = PrologueData.ORDER.map(func(k): return "%s, %s" % [PrologueData.CAST[k].name.split(" ")[0],
		PrologueData.CAST[k].cls])
	var h: int = await Game.main.choose("Which companion is the spirit's host?", hosts)
	if h < 0:
		return
	Checkpoints.start(Checkpoints.LIST[where][0], PrologueData.ORDER[h])


func _on_resume() -> void:
	await Game.main.load_menu()
