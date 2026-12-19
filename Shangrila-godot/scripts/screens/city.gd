extends Control
## Aubermont's river gate district, walked in first person like Lehan's streets and Oggal (see
## AubermontStreets and AubermontData).
## Keys: W/Up forward, S/Down back, A/Left and D/Right turn, Q/E step sideways,
## Space/Enter talk to (or use) what is straight ahead, M the plan of the district (M again the world map; Esc closes it),
## C the party's character screen, J quests.
## Args: {"district": "gate" / "oldtown", "at": place key, "into": bool}, or {"at_cell": [x, y],
## "facing": dir}. The district is remembered (Game.story.aub_district) for saves and the sheet.

var area := AubermontStreets.new()
var view: DungeonView
var compass: Compass
var hint: Label
var talking := false
var buttons: Array = []
var plan: _Plan
var map_btn: Button
var glance: WorldGlance   # the world map, looked at from town (M twice)
var _enter_drains := false   # a scene asked to go down the warehouse grating
var _night := false          # Founders' Night: up the hill, once the scene at the gate is over
var _lane_out := false       # a gardener put the party out of the garden lanes
## The places on the plan, by AubermontStreets.ENTRANCES key.
const PLACE_NAMES := {"gate": "River Gate", "inn": "The Lamplighter", "shop": "Corvin's Arms",
	"oldtown": "To the Old Town", "hill": "Hill Gate", "rivergate": "To the River Gate",
	"library": "The Great Library", "temple": "Temple of the Hours", "down": "Down to the River Gate",
	"morvane": "House Morvane", "servants": "Servants' Gate", "lion": "House Aldane",
	"docks": "Down to the Docks", "up": "Up to the River Gate", "tavern": "The Gull and Anchor",
	"warehouse": "Grell's Warehouse", "ship": "The black ship",
	"shiphouse": "House Calder", "wheelhouse": "House Ferrant", "sheafhouse": "House Hollin",
	"lookout": "Lookout", "square": "Founders' Square", "top": "The top"}


const LANE_CATCH := 0.12   # each step in the hill's garden lanes: a gardener and his dog (once a day)


func _ready() -> void:
	var args: Dictionary = get_meta("args", {})
	area.set_district(args.get("district", Game.story.get("aub_district", "gate")))
	Game.story["aub_district"] = area.district
	area.place_at(args.get("at", area.entrances.keys()[0]), args.get("into", false))
	if args.has("at_cell"):
		area.pos = Vector2i(args.at_cell[0], args.at_cell[1])
		area.facing = args.get("facing", 0)
	Game.location = "aubermont"
	Ui.stone_background(self)
	view = DungeonView.new()
	view.area = area
	add_child(view)
	view.moved.connect(_after_move)
	_missed_night.call_deferred()
	Ui.frame(self, Rect2(14, 14, 412, 412), Color.BLACK, Color("#a07a40"), 4)
	var vr := TextureRect.new()
	vr.texture = view.get_texture()
	vr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vr.stretch_mode = TextureRect.STRETCH_SCALE
	vr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	vr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vr)
	Ui.place(vr, Rect2(20, 20, 400, 400))
	plan = _Plan.new()
	plan.area = area
	plan.visible = false
	plan.picked.connect(_travel)
	add_child(plan)
	Ui.place(plan, Rect2(20, 20, 400, 400))
	Ui.btn(plan, "World map", Rect2(304, 366, 90, 28), _show_world, "The known lands, and where the party is in them (M)")

	Ui.title(self, "Aubermont", Vector2(438, 18), 24, 190, HORIZONTAL_ALIGNMENT_CENTER)
	compass = Compass.new()
	compass.area = area
	add_child(compass)
	Ui.place(compass, Rect2(482, 58, 101, 101))
	var mv := [["↶", 0, 0, _turn.bind(-1), "Turn left (A / Left)"],
		["↑", 1, 0, _walk.bind(0), "Forward (W / Up)"],
		["↷", 2, 0, _turn.bind(1), "Turn right (D / Right)"],
		["←", 0, 1, _walk.bind(3), "Step left (Q)"],
		["↓", 1, 1, _walk.bind(2), "Back (S / Down)"],
		["→", 2, 1, _walk.bind(1), "Step right (E)"]]
	for m in mv:
		var b := Ui.btn(self, m[0], Rect2(476 + m[1] * 39, 168 + m[2] * 38, 35, 34), m[3], m[4])
		b.add_theme_font_size_override("font_size", 18)
		buttons.append(b)
	buttons.append(Ui.btn(self, "Talk / Enter", Rect2(446, 252, 180, 32), _use_ahead,
		"Talk to whoever is straight ahead, or go through the door (Space)"))
	map_btn = Ui.btn(self, "Map", Rect2(446, 290, 58, 30), _on_map, "The plan of the district: click a place to go to its entrance (M)")
	map_btn.toggle_mode = true
	buttons.append(Ui.btn(self, "Party", Rect2(507, 290, 58, 30), _on_party, "Your characters: abilities, gear and silver (C)"))
	buttons.append(Ui.btn(self, "Quests", Rect2(568, 290, 58, 30), _on_quests, "The quest log: every quest and what was said (J)"))
	buttons.append(Ui.btn(self, "Save", Rect2(446, 326, 58, 30), _on_save, "Save the game"))
	buttons.append(Ui.btn(self, "Load", Rect2(507, 326, 58, 30), Game.main.load_menu, "Load a saved game (what isn't saved is lost)"))
	buttons.append(Ui.btn(self, "Quit", Rect2(568, 326, 58, 30), _on_quit, "Back to the main menu"))
	Ui.frame(self, Rect2(436, 364, 196, 62))
	var help := Ui.label(self, "%s. Walk up to people to talk, and into doors to go in. Map shows the district." % AubermontStreets.DISTRICTS[area.district].name.capitalize(),
		Vector2(444, 368), 11, Ui.DIM, 182)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.size = Vector2(182, 54)
	Ui.frame(self, Rect2(14, 432, 618, 38))
	hint = Ui.label(self, "", Vector2(24, 442), 13, Ui.TEXT, 600)
	_after_move()
	if area.district == "gate" and not Game.story.get("aubermont_entered", false):
		_arrival.call_deferred()
	elif area.district == "oldtown" and not Game.story.get("oldtown_entered", false):
		Game.story["oldtown_entered"] = true
		_dialog.call_deferred("The old town", AubermontData.oldtown_arrival())
	elif area.district == "hill" and not Game.story.get("hill_entered", false):
		Game.story["hill_entered"] = true
		_dialog.call_deferred("The hill", AubermontData.hill_arrival())
	elif area.district == "docks" and not Game.story.get("docks_entered", false):
		Game.story["docks_entered"] = true
		_dialog.call_deferred("The docks", AubermontData.docks_arrival())
	elif Game.story.get("aubermont_entered", false) and AubermontData.heat_level() >= 3 \
			and LehanQuests.get_q("aub_stopped") != str(Game.day):
		_dialog.call_deferred("The watch", AubermontData.patrol())   # Wanted: stopped in the street


func _arrival() -> void:
	Game.story["aubermont_entered"] = true
	await _dialog("Aubermont", AubermontData.arrival())


func _after_move() -> void:
	compass.queue_redraw()
	if area.district == "hill" and area.in_lane(area.pos) and not talking \
			and LehanQuests.get_q("aub_lane_day") != str(Game.day) and Game.rng.randf() < LANE_CATCH:
		_dialog.call_deferred("The garden lanes", AubermontData.lane_caught())
	var t := area.thing_at(area.ahead())
	if area.district == "hill" and not area.in_lane(area.pos) and area.in_lane(area.ahead()) and t.is_empty():
		hint.text = "Ahead: a gate in the garden wall, standing open. A board on the post: PRIVATE. The houses' gardens. Keep out."
		return
	match t.get("kind", ""):
		"person":
			hint.text = "Ahead: %s.  Walk on or press Space to talk." % AubermontData.PEOPLE[t.id].name
		"exit":
			hint.text = {
				"gate": "Ahead: the river gate, out to the north road.  Space to leave.",
				"inn": "Ahead: the Lamplighter inn, a lantern over the door.  Space to go in.",
				"shop": "Ahead: Corvin's Arms, a blade and a sack on the sign.  Space to go in.",
				"oldtown": "Ahead: the arch to the old town, dark as a mouth.  Space to go through.",
				"hill": "Ahead: the iron gate to the hill.",
				"rivergate": "Ahead: the arch back to the river gate.  Space to go through.",
				"library": "Ahead: the Great Library, an open book carved over its door.  Space to go in.",
				"temple": "Ahead: the Temple of the Hours, its clock face high above.  Space to go in.",
				"down": "Ahead: the iron gate, back down to the river gate.  Space to go down.",
				"morvane": "Ahead: the black gate of House Morvane, the tower and the key above it.",
				"servants": "Ahead: the servants' gate, a low wooden door in the black wall.",
				"lion": "Ahead: House Aldane's gate, a yard of raked sand beyond the bars.",
				"noble": "Ahead: the gate of %s." % AubermontData.HOUSES[AubermontStreets.NOBLE.get(area.ahead(), "ship")].replace("The ", "the "),
				"docks": "Ahead: steps going down between the houses, and a smell of salt.  Space to go down.",
				"up": "Ahead: the steps back up to the river gate.  Space to go up.",
				"tavern": "Ahead: the Gull and Anchor, its bow window lit.  Space to go in.",
				"warehouse": "Ahead: a warehouse door, chained shut. Something has been dragged under it.  Space to look.",
			}.get(t.to, "")
		"prop":
			hint.text = {"founders": "Ahead: the Founders, five lords in stone round a broken crown.  Space to look.",
				"lamp": "An iron lamp post, its lantern lit at midday.", "stall": "A market stall under a sagging awning.",
				"barrels": "Barrels, smelling of fish and tar.", "grave": "A headstone, the name worn away.",
				"yew": "A dead yew, black and twisted.", "well": "An old well. The water is a long way down.",
				"drain": "Ahead: an iron grate over the drains.  Space to look.",
				"crates": "Crates stencilled with the marks of a dozen ports.",
				"ship": "Ahead: a merchant ship from the south, the Patient Gull.  Space to look.",
				"black_ship": "Ahead: a black ship, with a black pennant and no name you can see.  Space to look.",
				"fountain": "Ahead: the fountain of Founders' Square.  Space to look.",
				"stands": "Ahead: the stands for Founders' Night.  Space to look.",
				"lookout": "Ahead: a stone balustrade, and the city below.  Space to look.",
				"listen": "Ahead: a kitchen door in the garden wall, voices behind it.  Space to listen."}.get(t.what, "")
		"water":
			hint.text = "The harbour: black water slapping at the piles, and the sea beyond, lost in mist."
		_:
			hint.text = _where()


func _where() -> String:
	var p := area.pos
	if area.district == "docks":
		if area.map[p.y][p.x] == "=":
			return "A pier, out over the water. The planks are slick, and the whole thing creaks with the swell."
		if p.y <= 4:
			return "Steps down from the river gate, steep and wet, between the backs of houses."
		return "The quay. Ropes, nets, fish scales, gulls fighting over guts. Out past the piers, the grey sea."
	if area.district == "hill":
		if area.in_lane(p):
			return "A garden lane behind the great houses: gravel, high walls, fruit trees nailed flat against them. Nobody watching. Yet."
		if p.x == 15 and p.y <= 2:
			return "A side lane along the Morvane wall. It smells of coal smoke and the drains."
		if p.y <= 4:
			return "The top of the hill: the avenue before House Morvane. Swept, silent, watched."
		if p.x >= 9 and p.x <= 17 and p.y >= 9 and p.y <= 13:
			return "Founders' Square, halfway up the hill: the fountain, the stands going up, House Aldane and the Hollins."
		if p.y == 18 or p.x >= 22 and p.y >= 17:
			return "Merchants' Row: the houses of the Calders and the Ferrants, and a lookout at the turn."
		return "Steps climbing between high garden walls, turning back on themselves as they go up."
	if area.district == "oldtown":
		if p.x >= 16 and p.y <= 9:
			return "The graveyard behind the Temple of the Hours. Crooked stones, wet grass, a dead yew."
		if p.y <= 3:
			return "The library's forecourt. Scholars in black hurry past without looking up."
		if p.x <= 8 and p.y >= 6 and p.y <= 8:
			return "A little square round an old well. Washing hangs between the houses, grey with soot."
		if p.y >= 11:
			return "A narrow alley. It smells of damp and smoke, and goes nowhere."
		return "The old town's crooked street. The houses here are older still, and lean further."
	if p.x >= 6 and p.x <= 14 and p.y >= 4 and p.y <= 9:
		return "The market square. The houses lean in over it from every side."
	return "A narrow street. The upper storeys almost meet overhead; water drips from the eaves."


func _walk(dir_rel: int) -> void:
	if _locked():
		return
	var dir: int = posmod(area.facing + dir_rel, 4)
	var target: Vector2i = area.pos + Game.DIR_VEC[dir]
	if not view.step(dir) and dir_rel == 0:
		_use(area.thing_at(target))


func _turn(d: int) -> void:
	if _locked():
		return
	view.turn(d)


func _locked() -> bool:
	return talking or Game.main.modal_open or plan.visible or glance != null


func _on_map() -> void:
	if talking or Game.main.modal_open:
		map_btn.button_pressed = plan.visible
		return
	plan.visible = map_btn.button_pressed
	plan.queue_redraw()
	hint.text = "Click a place to go to its entrance. M again for the world map; Esc or Map closes the plan." if plan.visible else _where()



## The world map over the screen, to look at (the plan's "World map" button, or M on the plan).
func _show_world() -> void:
	if glance or talking or Game.main.modal_open:
		return
	plan.visible = false
	map_btn.button_pressed = true
	glance = WorldGlance.new()
	glance.town = "Aubermont"
	glance.closed.connect(_close_world)
	glance.to_plan.connect(func():
		_close_world()
		map_btn.button_pressed = true
		_on_map())
	add_child(glance)


func _close_world() -> void:
	if glance:
		glance.queue_free()
		glance = null
	map_btn.button_pressed = false
	hint.text = _where()


func _travel(place: String) -> void:
	area.place_at(place, true)
	view.snap()
	map_btn.button_pressed = false
	plan.visible = false
	_after_move()


func _use_ahead() -> void:
	if _locked() or view.busy:
		return
	_use(area.thing_at(area.ahead()))


func _use(t: Dictionary) -> void:
	match t.get("kind", ""):
		"person":
			var who: String = AubermontData.PEOPLE[t.id].key
			await _dialog("Talking to " + AubermontData.PEOPLE[t.id].name, AubermontData.talk(t.id), "aub_thing" if who == "grell" else "aubermont")
		"prop":
			if t.what == "founders":
				await _dialog("The Founders", AubermontData.founders())
			elif t.what == "drain":
				await _dialog("The drain", AubermontData.drain())
			elif t.what == "ship":
				await _dialog("The Patient Gull", AubermontData.ship())
			elif t.what == "black_ship":
				await _dialog("The black ship", AubermontData.black_ship())
			elif t.what == "fountain":
				await _dialog("Founders' Square", AubermontData.fountain())
			elif t.what == "stands":
				await _dialog("The stands", AubermontData.stands())
			elif t.what == "lookout":
				await _dialog("The lookout", AubermontData.lookout(area.pos.y < 10))
			elif t.what == "listen":
				var house: String = AubermontStreets.LISTEN.get(area.ahead(), "ship")
				await _dialog("A kitchen door", AubermontData.listen(house))
		"exit":
			match t.to:
				"gate":
					if await Game.main.confirm(FoundersNight.leave_warning() + "Leave Aubermont by the river gate?", "Leave"):
						Game.main.goto("world")
				"shop":
					Game.main.goto("shop", {"shop": "aubermont"})
				"inn":
					Game.main.goto("inn")
				"oldtown":
					Game.main.goto("city", {"district": "oldtown", "at": "rivergate"})
				"rivergate":
					Game.main.goto("city", {"district": "gate", "at": "oldtown"})
				"library":
					await _dialog("The Great Library", AubermontData.library(), "aubermont", "library")
				"temple":
					await _dialog("The Temple of the Hours", AubermontData.temple(), "aubermont", "temple")
				"hill":
					if not _hill_open():
						await _dialog("The hill gate", AubermontData.talk("2"))
					if _hill_open():
						Game.main.goto("city", {"district": "hill", "at": "down"})
				"down":
					Game.main.goto("city", {"district": "gate", "at": "hill"})
				"morvane":
					await _dialog("House Morvane", AubermontData.morvane_gate(), "aubermont", "morvane")
				"servants":
					await _dialog("The servants' gate", AubermontData.servants_gate(), "aubermont", "servants")
				"lion":
					await _dialog("House Aldane", AubermontData.lion_gate(), "aubermont", "lion")
				"noble":
					var house: String = AubermontStreets.NOBLE.get(area.ahead(), "ship")
					var pic := "sheaf_shut" if house == "sheaf" and AubermontData.sheaf_shut() else house
					await _dialog(AubermontData.HOUSES[house], AubermontData.noble_gate(house), "aubermont", pic)
				"docks":
					Game.main.goto("city", {"district": "docks", "at": "up"})
				"up":
					Game.main.goto("city", {"district": "gate", "at": "docks"})
				"tavern":
					Game.main.goto("inn")
				"warehouse":
					var st := LehanQuests.get_q("aub_thing")
					await _dialog("The warehouse", AubermontData.warehouse(), "aub_thing",
						"warehouse_in" if st != "" and st != "taken" else "warehouse")


## Back in the city after Founders' Night went by without the party: told once, the heat up.
func _missed_night() -> void:
	if AubermontData.missed() and LehanQuests.get_q("aub_night") == "" and not talking:
		await _dialog("Aubermont", FoundersNight.missed_scene())


## The hill gate lets the party through: they have a way up, and aren't Watched (or paid today).
func _hill_open() -> bool:
	if AubermontData.is_tonight():   # Founders' Night: the hill gate stands open for the feast
		return true
	return LehanQuests.get_q("aub_hill") != "" and (AubermontData.heat_level() < 2 or LehanQuests.get_q("aub_pass_day") == str(Game.day))


# ---------------------------------------------------------------- talking

## `place`: going into a place (the library, a house's gate): a picture of it (paper_place_*) over
## the talk, to show where the party is.
func _dialog(title: String, lines: Array, quest := "aubermont", place := "") -> void:
	if lines.is_empty():
		return
	talking = true
	map_btn.disabled = true
	for b in buttons:
		b.disabled = true
	var host: String = Game.story.get("host", "")
	if host == "":
		lines = lines.filter(func(st): return not (st.has("s") and st.s == "") and not st.has("i") and not st.has("sp"))
	var ov := Control.new()
	add_child(ov)
	Ui.place(ov, Rect2(0, 0, 640, 480))
	var top := 10 if place != "" else 150
	Ui.frame(ov, Rect2(10, top, 620, 472 - top), Color("#1a120a"), Color("#a07a40"), 2)
	Ui.label(ov, title, Vector2(22, top + 6), 15, Ui.GOLD)
	if place != "":
		Ui.image(ov, "paper_place_" + place, Rect2(20, 36, 600, 136))
		Ui.frame(ov, Rect2(19, 35, 602, 138), Color(0, 0, 0, 0), Color("#a07a40"), 1)
	var box := DialogueBox.new()
	box.cast = AubermontData.cast()
	box.host = host
	box.journal = quest
	box.journal_place = "Aubermont: " + title.to_lower()
	Ui.place(box, Rect2(20, 180, 600, 286))
	ov.add_child(box)
	box.effect.connect(func(fx: String):
		if fx.begins_with("cutout:"):   # a paper-cutout animation; the scene waits for it
			box.set_paused(true)
			box.prompt.text = ""   # no "Paused" hint behind the cutscene
			var cut := CutoutScene.new()
			cut.kind = fx.substr(7)
			cut.done.connect(func(): box.set_paused(false))
			add_child(cut)
			return
		if fx == "enter:drains":
			_enter_drains = true   # down the grating once the scene is over
			return
		if fx == "night:go":
			_night = true
			return
		if fx == "lane:out":
			_lane_out = true   # put out of the garden lanes once the scene is over
			return
		var l := AubermontData.apply(fx)
		if l != "":
			box.log_line(l))
	box.play(lines)
	await box.finished
	box.show_buttons([["Goodbye", func(): box.finished.emit()]])
	await box.finished
	ov.queue_free()
	if _enter_drains:
		_enter_drains = false
		Game.site = "drains"
		Game.mine_level = 1
		Game.pos = DrainsArea.START
		Game.facing = DrainsArea.START_FACING
		Game.main.goto("dungeon")
		return
	if _night:
		_night = false
		for sc in FoundersNight.night():
			await _dialog(sc[0], sc[2], "aubermont", sc[1])
		return
	if _lane_out:
		_lane_out = false
		var exit := area.lane_exit(area.pos)
		Game.main.goto("city", {"district": area.district, "at_cell": [exit[0].x, exit[0].y], "facing": exit[1]})
		return
	talking = false
	map_btn.disabled = false
	for b in buttons:
		b.disabled = false
	_after_move()


func _on_party() -> void:
	if _locked() or Game.party.is_empty():
		return
	Game.main.goto("view", {"party": true, "index": 0, "back": "city",
		"back_args": {"at_cell": [area.pos.x, area.pos.y], "facing": area.facing}})


func _on_save() -> void:
	await Game.main.save_menu("city")


func _on_quit() -> void:
	if await Game.main.confirm("Do you really want to quit to the main menu?\nUnsaved progress will be lost."):
		Game.main.goto("title")


func _on_quests() -> void:
	if not _locked():
		QuestLog.open()


func _unhandled_input(e: InputEvent) -> void:
	if talking or Game.main.modal_open or not (e is InputEventKey and e.pressed and not e.echo):
		return
	if glance:
		if e.keycode in [KEY_ESCAPE, KEY_M]:
			_close_world()
			get_viewport().set_input_as_handled()
		return
	if plan.visible:
		if e.keycode == KEY_M:
			_show_world()
			get_viewport().set_input_as_handled()
		elif e.keycode == KEY_ESCAPE:
			map_btn.button_pressed = false
			_on_map()
			get_viewport().set_input_as_handled()
		return
	match e.keycode:
		KEY_M:
			map_btn.button_pressed = true
			_on_map()
		KEY_W, KEY_UP: _walk(0)
		KEY_S, KEY_DOWN: _walk(2)
		KEY_A, KEY_LEFT: _turn(-1)
		KEY_D, KEY_RIGHT: _turn(1)
		KEY_Q: _walk(3)
		KEY_E: _walk(1)
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER: _use_ahead()
		KEY_C: _on_party()
		KEY_J: _on_quests()
		KEY_K: SpiritSheet.open()
		_: return
	get_viewport().set_input_as_handled()


## The plan of the district drawn from the street map: streets and the square, the houses along
## them, the Founders, the places (clickable) and the party.
class _Plan:
	extends Control
	signal picked(place: String)
	var area: AubermontStreets
	var spots := {}   # place -> Vector2 (centre of its marker)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _cell_rect(c: Vector2i, cs: float, o: Vector2) -> Rect2:
		return Rect2(o + Vector2(c) * cs, Vector2(cs, cs))

	## In cut paper: the streets are the cream sheet, the houses soot-dark card laid on it, the
	## harbour blue-grey paper with the ships cut out on it, the Founders a stone-grey ring, the
	## ways out pins with their names on slips, the party a red paper arrow.
	func _draw() -> void:
		PaperDraw.sheet(self, Rect2(Vector2.ZERO, size))
		var n := area.size()
		var cs := floorf(minf((size.x - 20) / n.x, (size.y - 60) / n.y))
		var o := Vector2((size.x - cs * n.x) / 2.0, 40)
		var ink := PaperDraw.INK
		var font := get_theme_default_font()
		draw_string(font, Vector2(0, 28), "Aubermont: " + AubermontStreets.DISTRICTS[area.district].name.capitalize(), HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, ink)
		var water := []
		var houses := []
		var roofs := []
		var grand := []
		var streets := []   # where one can walk: warm stone card, apart from the bare sheet
		var lanes := []     # the hill's garden lanes: green
		for y in n.y:
			for x in n.x:
				var c := Vector2i(x, y)
				var r := _cell_rect(c, cs, o)
				var kind: String = area.thing_at(c).get("kind", "")
				if kind == "water" or (kind == "prop" and area.map[y][x] in "pPZ"):
					water.append(r)
				elif area.map[y][x] == ",":
					lanes.append(r)
				elif kind in ["", "person", "prop"]:
					streets.append(r)
				elif not kind in ["", "person", "prop"]:
					for d in 4:
						var t: String = area.thing_at(c + Game.DIR_VEC[d]).get("kind", "")
						if t in ["", "person", "prop", "water"]:
							if AubermontStreets.FLAT.contains(area.map[y][x]):
								grand.append(r.grow(-1))
							else:
								houses.append(r.grow(-1))
								roofs.append(r.grow(-cs * 0.24))
							break
		PaperDraw.blocks(self, streets, Color("#b8a888"), 0.5)
		PaperDraw.blocks(self, lanes, Color("#8a9a6a"), 0.5)
		PaperDraw.blocks(self, water, Color("#7a9298"), 0.0)
		PaperDraw.blocks(self, houses, Color("#5e5c62"))
		PaperDraw.blocks(self, roofs, Color("#3c4048"), 0.6)
		PaperDraw.blocks(self, grand, Color("#8a868c"))
		if area.district == "gate":
			var founders := _cell_rect(Vector2i(10, 6), cs, o).get_center()
			var ring := PackedVector2Array()
			for i in 14:
				ring.append(founders + Vector2.from_angle(TAU * i / 14.0) * cs * 0.4)
			PaperDraw.piece(self, ring, Color("#a8a6a8"))
			draw_circle(founders, cs * 0.16, Color("#6a686e"))
		# The ships at their moorings: a hull three squares long, the black one black.
		for y in n.y:
			for x in n.x:
				if area.map[y][x] in "PZ":
					var hull := _cell_rect(Vector2i(x, y - 1), cs, o).grow(-cs * 0.2)
					hull.size.y = cs * 2.6
					var col := Color("#1a1a1e") if area.map[y][x] == "Z" else Color("#7a5232")
					PaperDraw.piece(self, PackedVector2Array([hull.position + Vector2(hull.size.x / 2.0, -cs * 0.5),
						hull.position + Vector2(hull.size.x, 0), hull.end, Vector2(hull.position.x, hull.end.y), hull.position]), col)
		spots.clear()
		for key in area.entrances:
			var e: Dictionary = area.entrances[key]
			spots[key] = _cell_rect(e.cell + Game.DIR_VEC[e.dir], cs, o).get_center()
		for key in spots:
			var p: Vector2 = spots[key]
			var label: String = PLACE_NAMES[key]
			var w := PaperDraw.slip_w(font, label)
			var lp := p + Vector2(10, 4)
			if lp.x + w > size.x - 4 or key == "shop":
				lp.x = p.x - 10 - w + 8
			if lp.x < 8:
				lp.x = 8
				lp.y = p.y - 12
			PaperDraw.slip(self, font, label, lp)
		for key in spots:
			PaperDraw.pin(self, spots[key] + Vector2(0, 5))
		PaperDraw.arrow(self, _cell_rect(area.pos, cs, o).get_center(), Vector2(Game.DIR_VEC[area.facing]), cs)
		draw_string(font, Vector2(0, size.y - 10), "Click a place to go there", HORIZONTAL_ALIGNMENT_CENTER, size.x, 12, Color(ink, 0.7))

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			for key in spots:
				if e.position.distance_to(spots[key]) < 14:
					picked.emit(key)
					accept_event()
					return
