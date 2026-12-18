extends Control
## World map - the known lands. Shows discovered locations and the routes between them.
## Click the party's location to enter it, or a place connected by a route to travel there.

const MAP_RECT := Rect2(20, 52, 600, 370)

var layer: MapLayer
var info: Label
var buttons: Array = []
var busy := false


func _ready() -> void:
	Ui.stone_background(self, 0.5)
	Ui.title(self, "The Known Lands", Vector2(0, 8), 28, 640, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.frame(self, MAP_RECT.grow(4), Color("#2a1c0e"), Color("#a07a40"), 2)
	Ui.image(self, "paper_world_map", MAP_RECT)

	layer = MapLayer.new()
	add_child(layer)
	Ui.place(layer, MAP_RECT)

	# Games saved after the marsh remnant but before Aubermont was on the map.
	if LehanQuests.get_q("s_remnant") != "" and not "aubermont" in Game.known:
		Game.known.append("aubermont")
	for key in Game.known:
		var loc: Dictionary = Game.LOCATIONS[key]
		var at: Vector2 = loc.at
		MapLayer.label(layer, loc.name, at)
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.tooltip_text = Ui.tip(_tip(key))
		b.pressed.connect(_on_location.bind(key))
		layer.add_child(b)
		Ui.place(b, Rect2(at.x - 16, at.y - 16, 32, 32))

	var here: Dictionary = Game.LOCATIONS[Game.location]
	var enter: String = "Look around" if here.screen == "" else "Enter " + here.name
	buttons.append(Ui.btn(self, enter, Rect2(20, 436, 150, 32), _on_location.bind(Game.location), here.desc))
	buttons.append(Ui.btn(self, "Quests", Rect2(334, 436, 66, 32), _on_quests, "The quest log: every quest and what was said (J)"))
	buttons.append(Ui.btn(self, "Save", Rect2(406, 436, 66, 32), _on_save, "Save the game"))
	buttons.append(Ui.btn(self, "Load", Rect2(478, 436, 66, 32), Game.main.load_menu, "Load a saved game (what isn't saved is lost)"))
	buttons.append(Ui.btn(self, "Quit", Rect2(550, 436, 70, 32), _on_quit, "Back to the main menu"))
	info = Ui.label(self, "", Vector2(180, 444), 12, Ui.TEXT, 150)
	info.text = "Click a place to travel."
	if get_meta("args", {}).get("road", false) and _road_pending("lehan"):
		_road_scene.call_deferred()


## The first trip from the shrine to Lehan is a scene of its own.
func _road_pending(dest: String) -> bool:
	return Game.story.has("host") and not Game.story.get("road_done", false) \
		and Game.location == "shrine" and dest == "lehan"


func _set_busy(on: bool) -> void:
	busy = on
	for b in buttons:
		b.disabled = on


## Moves the party marker from `a` to `b` (map coordinates) between fractions f0 and f1.
func _move_marker(a: Vector2, b: Vector2, f0: float, f1: float, secs: float) -> void:
	var tw := create_tween()
	tw.tween_method(func(f: float): layer.party_at = MapLayer.road_point(a, b, f), f0, f1, secs).set_trans(Tween.TRANS_SINE)
	await tw.finished


func _road_scene() -> void:
	_set_busy(true)
	var host: String = Game.story.host
	var a: Vector2 = Game.LOCATIONS["shrine"].at
	var b: Vector2 = Game.LOCATIONS["lehan"].at
	info.text = "The company sets out for Lehan."
	var box := DialogueBox.new()
	box.cast = PrologueData.company_cast()
	box.cast["brigand"] = RoadData.BRIGAND
	box.host = host
	Ui.place(box, Rect2(20, 52, 600, 248))
	add_child(box)
	box.effect.connect(func(name: String):
		if name.begins_with("cutout:"):   # a cutscene; the scene waits for it
			box.set_paused(true)
			box.prompt.text = ""
			var cut := CutoutScene.new()
			cut.kind = name.substr(7)
			cut.done.connect(func(): box.set_paused(false))
			add_child(cut)
		elif name.begins_with("consent_"):
			Game.story["consent"] = "given" if name == "consent_given" else "forced")
	_move_marker(a, b, 0.0, 0.5, 6.0)
	box.play(RoadData.before(host))
	await box.finished
	box.visible = false
	var battle := BattleWindow.new()
	battle.title = "Ambush on the road!"
	battle.box = box
	for i in Game.party.size():
		if Game.party[i].name == PrologueData.CAST[host].name:
			battle.host_index = i
	Ui.place(battle, MAP_RECT)
	add_child(battle)
	battle.start(RoadData.AMBUSH)
	var r: Array = await battle.done
	battle.queue_free()
	box.visible = true
	_move_marker(a, b, 0.5, 1.0, 6.0)
	box.play(RoadData.after(host, r[0], r[1]))
	await box.finished
	Game.story["road_done"] = true
	Game.story["host_control"] = true
	var lines := Game.travel("lehan", 1)
	if lines.size() > 1:
		box.log_line(lines[1])
		await Game.main.message(lines[1])
	box.show_buttons([["Enter Lehan", func(): Game.main.goto("streets")]])


func _tip(key: String) -> String:
	var loc: Dictionary = Game.LOCATIONS[key]
	if key == Game.location:
		return "%s\n%s\nThe party is here. Click to enter." % [loc.name, loc.desc]
	for r in Game.routes_from(Game.location):
		if r.to == key:
			return "%s\n%s\n%d day%s away." % [loc.name, loc.desc, r.days, "" if r.days == 1 else "s"]
	return "%s\n%s\nNo known route from here." % [loc.name, loc.desc]


func _on_location(key: String) -> void:
	if Game.main.modal_open or busy:
		return
	if key == Game.location:
		var screen: String = Game.LOCATIONS[key].screen
		if screen == "":
			await Game.main.message(Game.LOCATIONS[key].desc)
		else:
			Game.main.goto(screen)
		return
	var days := -1
	for r in Game.routes_from(Game.location):
		if r.to == key:
			days = r.days
	var loc: Dictionary = Game.LOCATIONS[key]
	if days < 0:
		await Game.main.message("You know of no road from %s to %s." % [Game.LOCATIONS[Game.location].name, loc.name])
		return
	var food := Game.food_days()
	var q := "Travel to %s?\n%d day%s, %d Endurance each a day.\nFood in the packs: %s." % [
		loc.name, days, "" if days == 1 else "s", Game.TRAVEL_COST, "none" if food < 0.5
		else "about %d day%s" % [roundi(food), "" if roundi(food) == 1 else "s"]]
	if not await Game.main.confirm(q, "Travel"):
		return
	if _road_pending(key):
		_road_scene()
		return
	var scenes := {}
	if key == "marsh_shrine" and not Game.story.get("marsh_road_done", false):
		scenes = MarshRoad.SCENES
		Game.story["marsh_road_done"] = true
	if key == "aubermont" and not Game.story.get("north_road_done", false):
		scenes = NorthRoad.SCENES
		Game.story["north_road_done"] = true
	await _travel_days(key, days, scenes)


## The trip a day at a time (Game.road_day): the marker moves along the route, and a scene
## can be played after a given day (MarshRoad). Then the summary, and in through the gate.
func _travel_days(key: String, days: int, scenes: Dictionary) -> void:
	_set_busy(true)
	var loc: Dictionary = Game.LOCATIONS[key]
	var a: Vector2 = Game.LOCATIONS[Game.location].at
	var lines := ["After %d day%s on the road the party reaches %s." % [days, "" if days == 1 else "s", loc.name]]
	var road: GDScript = NorthRoad if key == "aubermont" else MarshRoad   # whose road scenes
	var road_key := RoadEncounters.road(Game.location, key)
	var met := 0   # chance encounters so far this trip
	var box: DialogueBox = null
	for d in days:
		await _move_marker(a, loc.at, float(d) / days, float(d + 1) / days, 1.4)
		var chance := "" if scenes.has(d + 1) or met >= RoadEncounters.MAX_PER_TRIP else RoadEncounters.roll(road_key, days)
		if chance != "":
			met += 1
			await encounter(chance, d + 1)
		if scenes.has(d + 1):
			if box == null:
				box = DialogueBox.new()
				box.cast = road.cast()
				box.host = Game.story.get("host", "")
				box.journal = "aubermont" if key == "aubermont" else "marsh"
				box.journal_place = "The north road" if key == "aubermont" else "The road to the marshes"
				Ui.place(box, Rect2(20, 52, 600, 248))
				add_child(box)
				box.effect.connect(func(fx: String):
					var l: String = road.apply(fx)
					if l != "":
						box.log_line(l))
			box.visible = true
			info.text = "Day %d on the road." % (d + 1)
			box.play(road.scene(scenes[d + 1]))
			await box.finished
			box.show_buttons([["Go on", func(): box.finished.emit()]])
			await box.finished
			box.visible = false
		for l in Game.road_day():
			lines.append("Day %d: %s" % [d + 1, l] if days > 1 else l)
	Game.location = key
	if box != null:
		box.queue_free()
	await Game.main.message("\n".join(lines))
	if key == "aubermont" and not Game.story.get("aubermont_seen", false):
		Game.story["aubermont_seen"] = true
		var cut := CutoutScene.new()   # the first sight of the city, a cutscene
		cut.kind = "aubermont"
		add_child(cut)
		Journal.add_cutscene("aubermont", "aubermont", "The north road")
		await cut.done
		await Game.main.message(NorthRoad.first_sight())
	Game.main.goto(loc.screen if loc.screen != "" else "world")


## A chance encounter on the road (RoadEncounters): a scene, a fight, or a scene that ends in one.
func encounter(id: String, day: int) -> void:
	info.text = "Day %d on the road." % day
	var host: String = Game.story.get("host", "")
	var box := DialogueBox.new()
	box.cast = RoadEncounters.cast()
	box.host = host
	Ui.place(box, Rect2(20, 52, 600, 248))
	add_child(box)
	box.effect.connect(func(fx: String):
		var l := RoadEncounters.apply(fx)
		if l != "":
			box.log_line(l))
	box.play(RoadEncounters.scene(id))
	await box.finished
	var fight := RoadEncounters.take_fight()
	if not fight.is_empty():
		box.visible = false
		var battle := BattleWindow.new()
		battle.title = RoadEncounters.fight_title(id)
		battle.box = box
		for i in Game.party.size():
			if LehanQuests.key_of(Game.party[i]) == host:
				battle.host_index = i
		Ui.place(battle, MAP_RECT)
		add_child(battle)
		battle.start(fight)
		var r: Array = await battle.done
		battle.queue_free()
		box.visible = true
		box.play(RoadEncounters.after_fight(id, r[0]))
		await box.finished
	box.show_buttons([["Go on", func(): box.finished.emit()]])
	await box.finished
	box.queue_free()


func _on_quests() -> void:
	if not buttons[0].disabled:   # not in the middle of a scene
		QuestLog.open()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_J and not Game.main.modal_open:
		_on_quests()
		get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_K and not Game.main.modal_open:
		SpiritSheet.open()
		get_viewport().set_input_as_handled()


func _on_save() -> void:
	if await Game.main.save_menu("world"):
		info.text = "Game saved."


func _on_quit() -> void:
	if await Game.main.confirm("Do you really want to quit to the main menu?\nUnsaved progress will be lost."):
		Game.main.goto("title")


## Draws the routes and the location markers under the labels and buttons.
class MapLayer extends Control:
	var t := 0.0
	var party_at := Vector2(-1, -1)   # set while travelling; otherwise the party's location

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	## The map in cut paper (IDEAS.md, "Papercut everywhere"): the roads are strips of pale paper
	## laid on in dashes, the places are little cut-paper tokens, each with its shadow, and the
	## party is a red paper pin stuck in the map (lifted a little while it travels).
	func _draw() -> void:
		var roads := []
		var drawn := {}
		for key in Game.known:
			for r in Game.routes_from(key):
				var id := [key, r.to]
				id.sort()
				if drawn.has(str(id)):
					continue
				drawn[str(id)] = true
				roads.append([Game.LOCATIONS[key].at, Game.LOCATIONS[r.to].at])
		for shadow in [true, false]:
			for rd in roads:
				_dashed(rd[0], rd[1], shadow)
		for key in Game.known:
			var loc: Dictionary = Game.LOCATIONS[key]
			match loc.kind:
				"city": _city(loc.at)
				"capital": _capital(loc.at)
				"ruin": _ruin(loc.at)
				_: _cave(loc.at)
		var at: Vector2 = party_at if party_at.x >= 0 else Game.LOCATIONS[Game.location].at
		var lift := 4.0 + 2.0 * sin(t * 6.0) if party_at.x >= 0 else 1.5 * sin(t * 2.5)
		_pin(at, lift)

	## A cut piece of paper and its shadow.
	func _piece(pts: PackedVector2Array, col: Color, lift := 1.0) -> void:
		var sh := PackedVector2Array()
		for q in pts:
			sh.append(q + Vector2(1.4, 1.9) * lift)
		draw_colored_polygon(sh, Color(0.08, 0.05, 0.03, 0.38))
		draw_colored_polygon(pts, col)

	func _box(r: Rect2, col: Color) -> void:
		_piece(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), col)

	## The party: a red-headed pin stuck in the map where it is; `lift` px off the paper.
	func _pin(at: Vector2, lift: float) -> void:
		var head := at + Vector2(0, -15 - lift)
		draw_colored_polygon(_circle(at + Vector2(4 + lift * 0.6, 2 + lift * 0.4), 5.5, 0.4), Color(0, 0, 0, 0.25))   # its shadow on the map
		draw_line(at + Vector2(lift * 0.3, 0), head, Color("#9aa0a8"), 2.0, true)
		draw_colored_polygon(_circle(head + Vector2(1.5, 2), 7.0), Color(0, 0, 0, 0.3))
		draw_colored_polygon(_circle(head, 7.0), Color("#b8281a"))
		draw_colored_polygon(_circle(head + Vector2(-2, -2.5), 2.4), Color(1, 0.8, 0.7, 0.8))

	func _circle(c: Vector2, r: float, squash := 1.0) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0
			pts.append(c + Vector2(cos(a) * r, sin(a) * r * squash))
		return pts

	## Where a place is named on the map: a slip of paper under it with the name, sized to fit.
	static func label(layer: Control, text: String, at: Vector2) -> Label:
		var lbl := Label.new()
		lbl.text = text
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.add_theme_color_override("font_color", Ui.INK)
		lbl.add_theme_font_size_override("font_size", 13)
		var sb := Ui.card(Color("#efe4c4"))
		sb.content_margin_left = 6
		sb.content_margin_right = 6
		sb.content_margin_top = 0
		sb.content_margin_bottom = 0
		lbl.add_theme_stylebox_override("normal", sb)
		layer.add_child(lbl)
		var sz := lbl.get_minimum_size()
		lbl.position = at + Vector2(-sz.x / 2.0, 13)
		lbl.size = sz
		return lbl

	## A point `f` (0-1) of the way along the road from `a` to `b`. Roads wind: the straight line is
	## bent sideways by two slow waves, fixed for each pair of places (the same either way round),
	## and pinned at both ends. The dashes on the map and the travelling marker both follow it.
	static func road_point(a: Vector2, b: Vector2, f: float) -> Vector2:
		var p := a
		var q := b
		if b.x < a.x or (b.x == a.x and b.y < a.y):
			p = b
			q = a
			f = 1.0 - f
		var len := p.distance_to(q)
		if len < 1.0:
			return p
		var side := (q - p).orthogonal() / len
		var seed_ := absf(p.x * 12.9898 + p.y * 78.233 + q.x * 37.719 + q.y * 4.581)
		var ph1 := fmod(seed_, TAU)
		var ph2 := fmod(seed_ * 1.7, TAU)
		var k1 := 1.3 + fmod(seed_ * 0.37, 1.0)
		var k2 := 3.1 + fmod(seed_ * 0.53, 1.5)
		var off := (0.07 * sin(TAU * k1 * f + ph1) + 0.025 * sin(TAU * k2 * f + ph2)
			- (1.0 - f) * (0.07 * sin(ph1) + 0.025 * sin(ph2)) - f * (0.07 * sin(TAU * k1 + ph1) + 0.025 * sin(TAU * k2 + ph2)))
		return p.lerp(q, f) + side * off * minf(len, 220.0)

	## The road as strips of paper along its winding line (road_point), kept clear of the marks at
	## the ends; `shadow`: their shadows (drawn first, under every road).
	func _dashed(a: Vector2, b: Vector2, shadow: bool) -> void:
		var pts := PackedVector2Array()
		var n := 80
		for i in n + 1:
			pts.append(road_point(a, b, float(i) / n))
		var total := 0.0
		for i in n:
			total += pts[i].distance_to(pts[i + 1])
		var d := 15.0
		while d < total - 15.0:
			var seg := PackedVector2Array()
			var e := minf(d + 7.0, total - 15.0)
			for k in range(4):
				seg.append(_along(pts, d + (e - d) * k / 3.0) + (Vector2(1.2, 1.6) if shadow else Vector2.ZERO))
			draw_polyline(seg, Color(0.08, 0.05, 0.03, 0.35) if shadow else Color("#f2e6c6"), 3.4, true)
			d += 12.0

	## The point at distance `d` along a polyline.
	func _along(pts: PackedVector2Array, d: float) -> Vector2:
		for i in pts.size() - 1:
			var l := pts[i].distance_to(pts[i + 1])
			if d <= l:
				return pts[i].lerp(pts[i + 1], d / maxf(l, 0.001))
			d -= l
		return pts[pts.size() - 1]

	## A town: a wall with three towers, red roofs and its gate.
	func _city(p: Vector2) -> void:
		var wall := Color("#e6d4a8")
		var roof := Color("#a8442c")
		for i in 3:
			var x := p.x - 10 + i * 8
			_box(Rect2(x, p.y - 10, 5, 12), wall)
			_piece(PackedVector2Array([Vector2(x - 1, p.y - 10), Vector2(x + 2.5, p.y - 15), Vector2(x + 6, p.y - 10)]), roof)
		_box(Rect2(p.x - 11, p.y - 4, 22, 11), wall)
		_box(Rect2(p.x - 2.5, p.y + 1, 5, 6), Color("#4a3020"))

	## A great city: a wider wall with towers, and a keep on the hill behind it.
	func _capital(p: Vector2) -> void:
		var wall := Color("#ddd0b0")
		var roof := Color("#4a5060")
		_box(Rect2(p.x - 5, p.y - 18, 10, 14), wall)
		_piece(PackedVector2Array([Vector2(p.x - 7, p.y - 18), Vector2(p.x, p.y - 27), Vector2(p.x + 7, p.y - 18)]), roof)
		for i in 4:
			var x := p.x - 16 + i * 9.5
			_box(Rect2(x, p.y - 11, 6, 12), wall)
			_piece(PackedVector2Array([Vector2(x - 1, p.y - 11), Vector2(x + 3, p.y - 17), Vector2(x + 7, p.y - 11)]), roof)
		_box(Rect2(p.x - 15, p.y - 5, 30, 12), wall)
		_box(Rect2(p.x - 3, p.y + 1, 6, 6), Color("#3a2618"))

	## A ruin: a broken pillar on a fallen base.
	func _ruin(p: Vector2) -> void:
		var stone := Color("#d4c8a8")
		_box(Rect2(p.x - 10, p.y + 2, 20, 5), stone.darkened(0.1))
		_piece(PackedVector2Array([p + Vector2(-5, 2), p + Vector2(-5, -10), p + Vector2(-1, -7),
			p + Vector2(1, -12), p + Vector2(5, -8), p + Vector2(5, 2)]), stone)
		_box(Rect2(p.x + 7, p.y - 1, 4, 3), stone.darkened(0.15))
		_box(Rect2(p.x - 11, p.y - 2, 3, 3), stone.darkened(0.15))

	## A cave, a mine, a dark place: a hill with a black mouth.
	func _cave(p: Vector2) -> void:
		_piece(PackedVector2Array([p + Vector2(-13, 7), p + Vector2(-5, -9), p + Vector2(5, -10), p + Vector2(13, 7)]), Color("#b89a70"))
		_piece(PackedVector2Array([p + Vector2(-5, -9), p + Vector2(5, -10), p + Vector2(8, -3), p + Vector2(-2, -4)]), Color("#cdb488"))
		var mouth := PackedVector2Array()
		for i in 13:
			var a := PI + PI * i / 12.0
			mouth.append(p + Vector2(cos(a) * 5, 7 + sin(a) * 7))
		draw_colored_polygon(mouth, Color("#1a1008"))
