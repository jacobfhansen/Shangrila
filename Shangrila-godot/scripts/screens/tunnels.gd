extends Control
## The old tunnels under Lehan (Skee's quest), walked in first person like the streets (see
## LehanTunnels and SkeeQuest). Walk into the ladder to climb back out to Tanners' Row.
## Keys: W/Up forward, S/Down back, A/Left and D/Right turn, Q/E step sideways, Space use, C party.
## Args: {"at_cell": [x, y], "facing": dir} to stand at a cell (after the tunnels changed).
## Wandering rats and bats walk the passages (Wanderers, as in the dungeons); meeting them is a
## fight in a BattleWindow, where everyone fights on their own and the spirit can help its host.

const ENCOUNTER_CHANCE := 10   # percent per step: a wandering group turns up out of sight
const QUIET_STEPS := 4         # steps after a fight (or arriving) before the next can turn up
const WANDERING := [
	[{"key": "rat", "n": 2}], [{"key": "rat", "n": 3}], [{"key": "rat", "n": 4}],
	[{"key": "bat", "n": 3}], [{"key": "rat", "n": 2}, {"key": "bat", "n": 2}],
]

var area := LehanTunnels.new()
var view: DungeonView
var compass: Compass
var hint: Label
var talking := false
var buttons: Array = []
var came_from: Vector2i   # the cell before the last step (the rats drive you back there)
var stepped := false      # the last move was a step (not a turn, nor arriving here)
var wanderers: Wanderers  # wandering rats and bats, seen in the view
var edge_glow: EdgeGlow   # where they are when out of sight
var steps_quiet := 0
var fighting := false
var _seen_told := {}


func _ready() -> void:
	var args: Dictionary = get_meta("args", {})
	if args.has("at_cell"):
		area.pos = Vector2i(args.at_cell[0], args.at_cell[1])
		area.facing = args.get("facing", 1)
	came_from = area.pos
	Ui.stone_background(self)
	view = DungeonView.new()
	view.area = area
	add_child(view)
	view.moved.connect(_after_move)
	Ui.frame(self, Rect2(14, 14, 412, 412), Color.BLACK, Color("#a07a40"), 4)
	var vr := TextureRect.new()
	vr.texture = view.get_texture()
	vr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vr.stretch_mode = TextureRect.STRETCH_SCALE
	vr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	vr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vr)
	Ui.place(vr, Rect2(20, 20, 400, 400))
	edge_glow = EdgeGlow.new()
	add_child(edge_glow)
	Ui.place(edge_glow, Rect2(20, 20, 400, 400))
	wanderers = Wanderers.new()
	wanderers.area = area
	wanderers.root = view.root
	wanderers.max_groups = 1   # the tunnels are small
	wanderers.stealth = Wanderers.stealth_of(Game.party)
	add_child(wanderers)
	wanderers.contact.connect(_fight)
	wanderers.noticed.connect(_on_noticed)
	if args.has("at_cell"):
		wanderers.restore("tunnels")
	Wanderers.kept.erase("tunnels")

	Ui.title(self, "Below Lehan", Vector2(438, 18), 22, 190, HORIZONTAL_ALIGNMENT_CENTER)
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
	buttons.append(Ui.btn(self, "Use", Rect2(446, 252, 180, 32), _use_ahead,
		"Look at, or use, what is straight ahead (Space)"))
	buttons.append(Ui.btn(self, "Party", Rect2(446, 290, 58, 30), _on_party, "Your characters: abilities, gear and silver (C)"))
	buttons.append(Ui.btn(self, "Quests", Rect2(507, 290, 58, 30), _on_quests, "The quest log: every quest and what was said (J)"))
	buttons.append(Ui.btn(self, "Quit", Rect2(568, 290, 58, 30), _on_quit, "Back to the main menu"))
	Ui.frame(self, Rect2(436, 364, 196, 62))
	var help := Ui.label(self, "Cold, damp stone, older than the town above. The ladder leads back up.",
		Vector2(444, 368), 11, Ui.DIM, 182)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.size = Vector2(182, 54)
	Ui.frame(self, Rect2(14, 432, 618, 38))
	hint = Ui.label(self, "", Vector2(24, 442), 13, Ui.TEXT, 600)
	_after_move()


func _after_move() -> void:
	compass.queue_redraw()
	_hint()
	if talking or not stepped:
		return
	stepped = false
	steps_quiet += 1
	var met := wanderers.party_moved()
	if met:
		_fight(met)
		return
	# Stepping onto the rats or into the chamber of the lights starts a scene.
	match area.thing_at(area.pos).get("kind", ""):
		"rats":
			_scene.call_deferred("The rats", SkeeQuest.rats(), true)
			return
		"lights":
			_scene.call_deferred("The blue lights", SkeeQuest.lights(), false)
			return
	if steps_quiet > QUIET_STEPS and area.pos != LehanTunnels.START and not Game.party.is_empty() \
			and Game.my_random(1, 100) <= ENCOUNTER_CHANCE:
		if wanderers.spawn(Combat.new(0, WANDERING[Game.my_random(0, WANDERING.size() - 1)])):
			steps_quiet = 0


## What is ahead, in the line under the view; a wandering group in sight comes first.
func _hint() -> void:
	var seen := wanderers.in_view()
	if not seen.is_empty():
		var g: Dictionary = seen[0]
		hint.text = ("Coming for you: %s!" if g.state != "wander" else "Ahead, moving in the dark: %s.") % g.c.describe()
		hint.add_theme_color_override("font_color", Color("#ff9070"))
		return
	hint.add_theme_color_override("font_color", Ui.TEXT)
	var t := area.thing_at(area.ahead())
	hint.text = {"ladder": "Ahead: the ladder up to the tannery.  Walk on or press Space to climb out.",
		"collapse": "Ahead: fallen stone blocks the passage.  Space to look for a way through.",
		"bag": "Ahead: something lying in the passage.  Space to look.",
		}.get(t.get("kind", ""), "A passage of old, fitted stone. Water drips somewhere.")


func _process(_delta: float) -> void:
	wanderers.paused = talking or fighting or Game.main.modal_open
	var cues: Array = [] if wanderers.paused else wanderers.cues()
	edge_glow.cues = cues
	if cues != compass.marks:
		compass.marks = cues
		compass.queue_redraw()
	if wanderers.paused:
		return
	var seen := wanderers.in_view()
	for g in seen:
		if not _seen_told.has(g.c):
			_seen_told[g.c] = true
			hint.text = ""
	if not seen.is_empty() or hint.text.begins_with("Coming for you") or hint.text.begins_with("Ahead, moving"):
		_hint()


## A wandering group has seen the party, out of its view: say where.
func _on_noticed(c: Combat, seen: bool) -> void:
	if seen or talking or fighting:
		return
	var cue: Array = wanderers.cues()
	var side: String = cue[0].side if not cue.is_empty() else ""
	hint.text = {"behind": "Claws on stone, behind you. Something is coming.", "left": "Something scrabbles, off to your left.",
		"right": "Something scrabbles, off to your right."}.get(side, "Something in the dark has caught your scent.")
	hint.add_theme_color_override("font_color", Color("#ff9070"))


## A wandering group has reached the party (or the party walked into it): a fight in a window over
## the view. Losing it is not the end: the party comes to, bitten and robbed, and limps back up
## the ladder.
func _fight(c: Combat) -> void:
	if fighting or talking:
		return
	fighting = true
	for b in buttons:
		b.disabled = true
	var battle := BattleWindow.new()
	battle.title = "They are on you!"
	battle.ground = "tunnel"
	var host := LehanQuests.host_char() if Game.story.get("host", "") != "" else {}
	for i in Game.party.size():
		if not host.is_empty() and Game.party[i] == host:
			battle.host_index = i
	Ui.place(battle, Rect2(20, 52, 600, 370))
	add_child(battle)
	battle.start_with(c)
	var r: Array = await battle.done
	battle.queue_free()
	fighting = false
	steps_quiet = 0
	for b in buttons:
		b.disabled = false
	if r[0] != "won":
		await Game.main.message("The party goes down under teeth and claws.\nYou come to in the dark, bitten all over, purses lighter. Somehow you find the ladder, and climb out.")
		Game.main.goto("streets", {"at": "tannery"})
		return
	_hint()


func _walk(dir_rel: int) -> void:
	if _locked():
		return
	var dir: int = posmod(area.facing + dir_rel, 4)
	var target: Vector2i = area.pos + Game.DIR_VEC[dir]
	var from := area.pos
	if view.step(dir):
		came_from = from
		stepped = true
	elif dir_rel == 0:
		_use(area.thing_at(target))


func _turn(d: int) -> void:
	if _locked():
		return
	view.turn(d)


func _locked() -> bool:
	return talking or fighting or Game.main.modal_open


func _use_ahead() -> void:
	if _locked() or view.busy:
		return
	_use(area.thing_at(area.ahead()))


func _use(t: Dictionary) -> void:
	match t.get("kind", ""):
		"ladder":
			Game.main.goto("streets", {"at": "tannery"})
		"collapse":
			await _scene("The collapse", SkeeQuest.collapse(), false)
		"bag":
			await _scene("Something in the passage", SkeeQuest.bag(), false)


## A scene in the dialogue window. `retreat`: if the obstacle is still there afterwards, step back
## to where the party came from (the rats drive you off).
func _scene(title: String, lines: Array, retreat: bool) -> void:
	if talking:
		return
	talking = true
	for b in buttons:
		b.disabled = true
	var host: String = Game.story.get("host", "")
	if host == "":
		lines = lines.filter(func(st): return not st.has("i") and not st.has("sp"))
	var before := _state()
	var ov := Control.new()
	add_child(ov)
	Ui.place(ov, Rect2(0, 0, 640, 480))
	Ui.frame(ov, Rect2(10, 150, 620, 322), Color("#1a120a"), Color("#a07a40"), 2)
	Ui.label(ov, title, Vector2(22, 156), 15, Ui.GOLD)
	var box := DialogueBox.new()
	box.cast = MarketData.cast()
	box.host = host
	box.journal = "skee"
	box.journal_place = "Below Lehan: " + title.to_lower()
	Ui.place(box, Rect2(20, 180, 600, 286))   # sized before _ready builds it
	ov.add_child(box)
	box.effect.connect(LehanQuests.apply)
	box.play(lines)
	await box.finished
	box.show_buttons([["Go on", func(): box.finished.emit()]])
	await box.finished
	ov.queue_free()
	talking = false
	for b in buttons:
		b.disabled = false
	var stand := area.pos
	if retreat and area.thing_at(area.pos).get("kind", "") == "rats":
		stand = came_from
	if _state() != before or stand != area.pos:
		wanderers.keep("tunnels")
		# Something changed down here (or the rats drove you back): rebuild the view.
		Game.main.goto("tunnels", {"at_cell": [stand.x, stand.y], "facing": area.facing})
	else:
		_after_move()


func _state() -> String:
	return "%s%s%s" % [SkeeQuest.rats_done(), SkeeQuest.collapse_passed(), SkeeQuest.bag_taken()]


func _on_party() -> void:
	if _locked() or Game.party.is_empty():
		return
	wanderers.keep("tunnels")
	Game.main.goto("view", {"party": true, "index": 0, "back": "tunnels",
		"back_args": {"at_cell": [area.pos.x, area.pos.y], "facing": area.facing}})


func _on_quests() -> void:
	if not _locked():
		QuestLog.open()


func _on_quit() -> void:
	if await Game.main.confirm("Do you really want to quit to the main menu?\nUnsaved progress will be lost."):
		Game.main.goto("title")


func _unhandled_input(e: InputEvent) -> void:
	if _locked() or not (e is InputEventKey and e.pressed and not e.echo):
		return
	match e.keycode:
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
