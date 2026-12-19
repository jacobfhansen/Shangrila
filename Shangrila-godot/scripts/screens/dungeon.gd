extends Control
## DungeonWin - exploring the mines (MinesArea, MinesQuest), and fighting in them.
## Keys: W/Up forward, S/Down back, A/Left turn left, D/Right turn right,
## Q/E step sideways, Space use or examine what is ahead, M map, J quests.
## Args: {"resume": true} after a scene changed something (the view is rebuilt), {"arrived": how}
## after moving to another level.
## In combat: A Attack, P Parry, S Spell, U Use, E Equip, T Turn, F Flee, H Hide, X Pass,
## D Defaults, Esc back/cancel, Space hurry up.

const ENCOUNTER_CHANCE := 10      # percent per step: a wandering group turns up somewhere out of sight
const QUIET_STEPS := 3            # steps after a fight before the next one can start
const ACTS := ["attack", "parry", "spells", "use", "equip", "turn", "rally", "flee", "hide", "pass"]
const ACT_LABELS := ["Attack", "Parry", "Spells", "Use", "Equip", "Turn", "Rally", "Flee", "Hide", "Pass"]
const ACT_KEYS := {KEY_A: "attack", KEY_P: "parry", KEY_S: "spells", KEY_U: "use", KEY_E: "equip",
	KEY_T: "turn", KEY_R: "rally", KEY_F: "flee", KEY_H: "hide", KEY_X: "pass"}
const ACT_TIPS := {
	"attack": "Attack a group with the weapon in hand (A)", "parry": "Defend: harder to hit this round (P)",
	"spells": "Cast this character's spell (S)", "use": "Eat or drink something from the pack (U)",
	"equip": "Ready a weapon from the pack (E)", "turn": "Turn undead - clerics and paladins (T)",
	"flee": "Try to get the party away (F)", "hide": "Slip into the shadows; next attack hits twice as hard (H)",
	"pass": "Do nothing (X)",
	"rally": "Steady a wavering friend, or call back one who has fled (R)",
}

var view: DungeonView
var view_rect: TextureRect
var automap: Automap
var compass: Compass
var log_lines: Array[String] = []
var log_view: LogView
var map_mode := false
var masked_in_map := []
var map_btn: Button

# party display
var ports: Array = []
var bars: Array = []
var order_labels: Array = []

# combat
var combat: Combat = null
var stage: BattleStage   # the fight, played out on a paper stage over the view and the party
var act_buttons := {}
var status_label: Label
var defaults_btn: Button
var tactics_btn: Button
var auto_btn: Button
var orders := {}
var cur := -1          # party index being given orders
var pending := ""      # action waiting for a target
var pending_spell := "" # the spell chosen, while its target is picked
var phase := ""        # "", "command", "target", "resolve"
var auto := false
var fast := false      # hurry the current round
var steps_quiet := 0
var last_pos := Game.pos
var A: GDScript = Game.area_script()    # MinesArea, ShrineArea or DrainsArea (Game.site)
var Q: GDScript = Game.quest_script()   # MinesQuest, ShrineQuest or DrainsQuest
var area = A.new()
var talking := false
var came_from := Game.pos   # the square before the last step (running from a placed group goes back there)
var combat_tag := ""        # what the fight is: a placed group's key, "warden", or "" for wandering monsters
var after_scene := {}       # what a scene asked for, done when it closes: {"travel": [level, how]} / {"fight": "warden"}
var wanderers: Wanderers    # wandering monsters walking the passages, seen in the view
var edge_glow: EdgeGlow     # where they are when out of sight


func _ready() -> void:
	Ui.stone_background(self)

	view = DungeonView.new()
	view.area = area
	add_child(view)
	view.moved.connect(_after_move)
	Ui.frame(self, Rect2(14, 14, 272, 272), Color.BLACK, Color("#a07a40"), 4)
	view_rect = TextureRect.new()
	view_rect.texture = view.get_texture()
	view_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view_rect.stretch_mode = TextureRect.STRETCH_SCALE
	view_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	view_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(view_rect)
	Ui.place(view_rect, Rect2(20, 20, 260, 260))
	edge_glow = EdgeGlow.new()
	add_child(edge_glow)
	Ui.place(edge_glow, Rect2(20, 20, 260, 260))
	wanderers = Wanderers.new()
	wanderers.area = area
	wanderers.root = view.root
	wanderers.stealth = Wanderers.stealth_of(Game.party)   # a party of Nisk is hard to spot
	add_child(wanderers)
	wanderers.contact.connect(_on_wanderers)
	wanderers.noticed.connect(_on_noticed)
	automap = Automap.new()
	automap.visible = false
	add_child(automap)
	Ui.place(automap, Rect2(20, 20, 260, 260))

	# Party (DungeonWin 27-32, 50-55).
	for i in Game.party.size():
		var c: Dictionary = Game.party[i]
		var x := 300 + (i % 2) * 168
		var y := 18 + (i / 2) * 84
		Ui.label(self, c.name, Vector2(x, y), 13, Ui.TEXT, 150)
		var p := Portrait.new()
		add_child(p)
		Ui.place(p, Rect2(x, y + 20, 48, 48))
		p.index = c.icon
		p.tooltip_text = "%s, %s %s (click for the character sheet)" % [c.name, Game.RACES[c.race], Game.CLASSES[c.cls]]
		p.mouse_filter = Control.MOUSE_FILTER_STOP
		p.gui_input.connect(_on_portrait_input.bind(i))
		ports.append(p)
		var sb := StatusBars.new()
		add_child(sb)
		Ui.place(sb, Rect2(x + 56, y + 20, 64, 48))
		sb.who = c
		bars.append(sb)
		var ol := Ui.label(self, "", Vector2(x + 122, y + 22), 10, Ui.GOLD, 44)
		ol.clip_text = false
		ol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		order_labels.append(ol)

	# The spirit's emblem, by the party: its own sheet (K).
	SpiritSheet.emblem(self, Rect2(596, 214, 34, 34))

	# In a fight the stage covers the view and the party: everyone stands on it, the monsters
	# are clicked there to target them, and the companions to heal or rally them.
	stage = BattleStage.new()
	stage.visible = false
	stage.ground = {"shrine": "temple", "drains": "drains"}.get(Game.site, "tunnel")
	stage.picked_group.connect(_on_group_picked)
	stage.picked_ally.connect(_on_ally_picked)
	stage.clicked.connect(_hurry)
	add_child(stage)
	Ui.place(stage, Rect2(10, 10, 620, 274))

	# Encounters / messages (DungeonWin 9).
	Ui.frame(self, Rect2(10, 292, 266, 128))
	log_view = LogView.new()
	log_view.font_size = 11
	Ui.place(log_view, Rect2(16, 296, 256, 120))   # sized before _ready builds it
	add_child(log_view)
	log_view.tooltip_text = "Mouse wheel: scroll back  ·  Click: hurry the round along"
	log_view.clicked.connect(_hurry)

	compass = Compass.new()
	compass.area = area
	add_child(compass)
	Ui.place(compass, Rect2(289, 276, 101, 101))

	# Movement arrows (DungeonWin 20-25).
	var mv := [["↶", 286, 386, _turn.bind(-1), "Turn left (A / Left)"],
		["↑", 323, 386, _walk.bind(0), "Forward (W / Up)"],
		["↷", 360, 386, _turn.bind(1), "Turn right (D / Right)"],
		["←", 286, 423, _walk.bind(3), "Step left (Q)"],
		["↓", 323, 423, _walk.bind(2), "Back (S / Down)"],
		["→", 360, 423, _walk.bind(1), "Step right (E)"]]
	for m in mv:
		var b := Ui.btn(self, m[0], Rect2(m[1], m[2], 34, 33), m[3], m[4])
		b.add_theme_font_size_override("font_size", 18)
		masked_in_map.append(b)

	# Actions box with the nine combat buttons (DungeonWin 10-18).
	Ui.frame(self, Rect2(416, 290, 216, 62))
	Ui.label(self, "Actions", Vector2(424, 293), 14, Ui.GOLD)
	defaults_btn = _small_btn("Defaults", Rect2(482, 294, 52, 20), _on_defaults,
		"Give everyone who has no order yet their default action, then fight the round (D)")
	tactics_btn = _small_btn("Tactics", Rect2(537, 294, 48, 20), _on_tactics, "Set each character's default action")
	auto_btn = _small_btn("Auto", Rect2(588, 294, 40, 20), _on_auto,
		"Auto-combat: every round uses the default actions and plays out fast")
	auto_btn.toggle_mode = true
	status_label = Ui.label(self, "No enemies in sight.", Vector2(424, 316), 11, Ui.DIM, 204)
	status_label.clip_text = false
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for i in ACTS.size():
		var b := Ui.btn(self, ACT_LABELS[i], Rect2(419 + (i % 4) * 54, 358 + (i / 4) * 39, 51, 34),
			_on_action.bind(ACTS[i]), ACT_TIPS[ACTS[i]])
		b.add_theme_font_size_override("font_size", 13)
		act_buttons[ACTS[i]] = b

	# Bottom-left buttons (DungeonWin 1-8, 39).
	var bl := [["Close", 10, 36, _on_close, "Leave the mines (from the entrance)"],
		["Save", 48, 32, _on_save, "Save the game"],
		["Load", 82, 32, _on_load, "Load a saved game (what isn't saved is lost)"],
		["Examine", 116, 48, _on_examine, "Use what is ahead, or search the walls around you (Space)"],
		["Sleep", 166, 36, _on_sleep, "Rest: turns endurance into hit points and restores mana (safe at a camp)"],
		["Quests", 204, 40, QuestLog.open, "The quest log: every quest and what was said (J)"]]
	for e in bl:
		var b := Ui.btn(self, e[0], Rect2(e[1], 430, e[2], 32), e[3], e[4])
		b.add_theme_font_size_override("font_size", 10)
		masked_in_map.append(b)
	map_btn = Ui.btn(self, "Map", Rect2(246, 430, 30, 32), _on_map, "Toggle the map (M)")
	map_btn.add_theme_font_size_override("font_size", 10)
	map_btn.toggle_mode = true

	_explore_ui()
	_refresh_party()
	var args: Dictionary = get_meta("args", {})
	Game.visited[Vector3i(Game.pos.x, Game.pos.y, Game.vz())] = true
	came_from = Game.pos
	last_pos = Game.pos
	if args.get("resume", false):
		wanderers.restore(_where_key())
		_hint()
		return
	Wanderers.kept.erase(_where_key())   # a fresh arrival: whatever was about has moved on
	var lv := Game.mine_level
	if Game.site != "mines":   # the shrine, the drains: their own arrivals
		say(Q.arrive_line(lv, args.has("arrived")))
		_hint()
		if Q.first_visit(lv):
			_scene.call_deferred(A.NAMES[lv - 1], Q.arrival(lv))
		return
	say("Level %d: %s." % [lv, MinesArea.NAMES[lv - 1].to_lower()] if args.has("arrived") else "You enter the mines. Daylight fades behind you.")
	_hint()
	var first := not Game.mines_entered() if lv == 1 else LehanQuests.get_q("m_reached_%d" % lv) == ""
	if first:
		Game.story["mines_entered"] = true
		LehanQuests.apply("q:m_reached_%d=1" % lv)
		_scene.call_deferred(MinesArea.NAMES[lv - 1], MinesQuest.arrival(lv))


func _small_btn(text: String, r: Rect2, cb: Callable, tip: String) -> Button:
	var b := Ui.btn(self, text, r, cb, tip)
	b.add_theme_font_size_override("font_size", 11)
	return b


func say(t: String) -> void:
	log_lines.append(t)
	while log_lines.size() > 12:
		log_lines.pop_front()
	log_view.add_line(t)


func _refresh_party() -> void:
	for i in Game.party.size():
		var c: Dictionary = Game.party[i]
		bars[i].who = c
		ports[i].modulate = Color(0.45, 0.3, 0.3) if c.hits <= 0 else Color.WHITE
		ports[i].star = combat == null and Game.can_raise(c)
		var t := ""
		if combat == null and c.get("wounded", false):
			t = "Wounded"
		if combat == null and Game.weakened(c):
			t = (t + "\nWeakened").strip_edges()
		if combat:
			if combat.dead.has(i):
				t = "Dead"
				ports[i].modulate = Color(0.25, 0.22, 0.22)
			elif combat.gone.has(i):
				t = "Coming back" if combat.returning.has(i) else ("Lured away" if combat.lured.has(i) else "Fled")
				ports[i].modulate = Color(1, 1, 1, 0.3)
			elif c.hits <= 0:
				t = "Down"
			elif orders.has(i):
				t = Combat.order_text(orders[i], combat)
			if combat.waver.has(i):
				t = ("Wavering\n" + t).strip_edges()
				ports[i].modulate = Color(1.0, 0.62, 0.25)
			if combat.hidden.has(i):
				t = ("Hidden\n" + t).strip_edges()
		order_labels[i].text = t
	if combat and stage.visible:
		stage.show_orders(orders)
		stage.sync()


# ---------------------------------------------------------------- exploring

func _after_move() -> void:
	compass.queue_redraw()
	if talking:
		return
	if Game.pos == last_pos:
		_hint()
		return
	came_from = last_pos
	last_pos = Game.pos
	steps_quiet += 1
	var met := wanderers.party_moved()
	if met:
		_on_wanderers(met)
		return
	var t: Dictionary = area.thing_at(Game.pos)
	match t.get("kind", ""):
		"group":
			var g: Dictionary = Q.GROUPS[t.key]
			say(g.intro)
			combat_tag = t.key
			var c := Combat.new(0, g.m)
			c.dark = _dark()
			start_combat(c)
			return
		"note", "trap", "breach", "sigil", "pens", "stone", "hall":
			_scene.call_deferred({"note": "Something written" if Game.site != "drains" else "Something on the floor", "trap": "Careful!", "breach": "The breach",
				"sigil": "Something in the mud", "pens": "The fish pens", "stone": "The flooded hall",
				"hall": "The flooded hall"}[t.kind], Q.scene(Game.mine_level, t))
			return
		"up":
			if Game.site == "drains":
				_scene.call_deferred("The shaft", Q.scene(Game.mine_level, t))
				return
		"boat", "remains":
			if not t.get("done", false):
				_scene.call_deferred(_title(t), Q.scene(Game.mine_level, t))
				return
		"camp":
			say("A camp. The party can rest here safely (Sleep).")
			if Game.reach_checkpoint("dungeon"):
				say("(Checkpoint: the game is saved, and you will wake here if the party falls.)")
	if t.get("kind", "") != "camp" and Game.pos != A.START and steps_quiet > QUIET_STEPS \
			and Game.my_random(1, 100) <= ENCOUNTER_CHANCE:
		if wanderers.spawn(_wanderers()):
			steps_quiet = 0
	_hint()


func _process(_delta: float) -> void:
	wanderers.paused = talking or combat != null or map_mode or Game.main.modal_open
	var cues: Array = [] if wanderers.paused else wanderers.cues()
	edge_glow.cues = cues
	edge_glow.visible = not map_mode
	if cues != compass.marks:
		compass.marks = cues
		compass.queue_redraw()
	if not wanderers.paused and combat == null:
		_hint_seen()


## Says when a wandering group first comes into view, and keeps the status line on it.
var _seen_told := {}
func _hint_seen() -> void:
	var seen := wanderers.in_view()
	for g in seen:
		if not _seen_told.has(g.c):
			_seen_told[g.c] = true
			say("Something moves in the dark ahead: %s." % g.c.describe())
	if not seen.is_empty() or status_label.text.begins_with("Coming for you") or status_label.text.begins_with("Ahead, moving"):
		_hint()


## A wandering group has seen the party.
func _on_noticed(c: Combat, seen: bool) -> void:
	if talking or combat:
		return
	if seen:
		say("They have seen you, and they are coming!")
	elif not _seen_told.has(c):
		var cue: Array = wanderers.cues()
		var side: String = cue[0].side if not cue.is_empty() else ""
		say({"behind": "Something is coming, behind you.", "left": "Something is moving, off to your left.",
			"right": "Something is moving, off to your right."}.get(side, "Something in the dark has caught your scent."))


## A wandering group has reached the party (or the party walked into it): the fight starts.
func _on_wanderers(c: Combat) -> void:
	if combat:
		return
	combat_tag = ""
	start_combat(c)


## Which wandering groups to keep when the screen is rebuilt: this site and level.
func _where_key() -> String:
	return "%s:%d" % [Game.site, Game.mine_level]


func _exit_tree() -> void:
	if wanderers and combat == null:
		wanderers.keep(_where_key())


## A placed group standing guard in plain sight down the passage ahead (MinesQuest.ON_GUARD),
## described ("4 Kobolds"), or "".
func _guard_ahead() -> String:
	if Game.site != "mines":
		return ""
	var step: Vector2i = area.ahead() - area.pos
	var cell: Vector2i = area.pos
	for i in 6:
		cell += step
		if not area.is_open(cell):
			return ""
		var t: Dictionary = area.thing_at(cell)
		if t.get("kind", "") == "group" and not t.get("done", false) and t.get("key", "") in MinesQuest.ON_GUARD:
			var parts: Array = MinesQuest.GROUPS[t.key].m.map(func(f): return Combat.count_name(Combat.MONSTERS[f.key], f.n))
			return parts[0] if parts.size() == 1 else ", ".join(parts.slice(0, -1)) + " and " + parts[-1]
	return ""


## What lies ahead, in the status line while exploring.
func _hint() -> void:
	if combat:
		return
	var seen := wanderers.in_view()
	if not seen.is_empty():
		var g: Dictionary = seen[0]
		status_label.text = ("Coming for you: %s!" if g.state != "wander" else "Ahead, moving in the dark: %s.") % g.c.describe()
		status_label.add_theme_color_override("font_color", Color("#ff9070"))
		return
	var guard := _guard_ahead()
	if guard != "":
		status_label.text = "Ahead, on guard: %s." % guard
		status_label.add_theme_color_override("font_color", Color("#ff9070"))
		return
	var t: Dictionary = area.thing_at(area.ahead())
	var k: String = t.get("kind", "")
	var text: String = {
		"exit": "Ahead: daylight. The way out (walk on, or Space).",
		"down": "Ahead: a shaft, with a ladder going down.",
		"up": "Ahead: a ladder going up.",
		"lift": "Ahead: the lift.",
		"chest": "Ahead: an open chest." if t.get("done", false) else "Ahead: a chest.",
		"lever": "Ahead: a lever.",
		"cart": "Ahead: an ore cart, jammed across the rails.",
		"air": "Ahead: the air smells wrong.",
		"door": "Ahead: a locked door.",
		"water": "Ahead: the passage is flooded.",
		"ward": "Ahead: a carved stone slab blocks the way.",
		"npc": "Ahead: someone is there.",
		"warden": "Ahead: the Warden, before the gate.",
		"vein": "Ahead: a seam of ore in the rock." if not t.get("done", false) else "",
		"pillar": "Ahead: a carved pillar.",
		"words": "Ahead: words carved in the wall.",
		"pool": "Ahead: a deep pool, black and still.",
		"reeds": "Ahead: reeds, taller than a man.",
		"statue": "Ahead: a fallen statue.",
		"carving": "Ahead: carved panels on the wall, half under ivy.",
		"shrine_door": "Ahead: the sunken door stands open, steps going down." if t.get("done", false)
			else "Ahead: a sunken stone door with three empty sockets.",
		"reign": "Ahead: carvings of a king's reign, cut deep in the wall.",
		"ward_broken": "Ahead: a broken slab of carved stone in the shallows.",
		"stone": "Ahead: a stepping stone carved with %s." % ShrineArea.SIGN_NAMES.get(t.get("sign", ""), "a sign"),
		"basin": "Ahead: the basin, its water clear now." if t.get("done", false)
			else "Ahead: a stone basin, a faint light under black water.",
		"hall": "Ahead: the flooded hall.",
		"breach": "Ahead: the breach in the inner wall, walled up again." if t.get("done", false)
			else "Ahead: a breach in the wall, its bricks spilled out.",
		"tally": "Ahead: scratches on the wall, row under row.",
		"drawing": "Ahead: a drawing on the bricks, in soot.",
		"bricked": "Ahead: crooked bricks, laid from this side.",
		"body": "Ahead: one of them, long dead, sitting against the wall.",
		"boat": "Ahead: something small on the floor.",
		"sump": "Ahead: a round pool, black, with a green light far down.",
		"elder": "Ahead: the elder's empty seat." if t.get("done", false) else "Ahead: a great dead shape on a stone seat.",
		"sea_gate": "Ahead: the sea gate, open on the sea." if t.get("done", false) else "Ahead: a great gate of green bronze.",
		"record": "Ahead: shells strung on knotted cords.",
		"remains": "Ahead: small bones in the weed.",
	}.get(k, "")
	if Game.site == "drains":
		match k:
			"exit": text = "Ahead: the ladder up to Grell's warehouse (walk on, or Space)."
			"up": text = "Ahead: a shaft of grey light: the way up to the drains (walk into it)."
			"pool": text = "Ahead: the deep channel, black water."
			"chest": text = ("Ahead: a great clam shell." if Game.mine_level == 2 else "Ahead: a niche of stacked stones.") \
				if not t.get("done", false) else "Ahead: an empty store."
	if k == "up" and Game.site == "shrine":
		text = "Ahead: the steps up to the grounds."
	if k == "exit" and Game.site == "shrine":
		text = "Ahead: the causeway back to Oggal (walk on, or Space)."
	if k == "chest" and Game.site == "shrine":
		text = "Ahead: an old offering box." if not t.get("done", false) else "Ahead: the empty offering box."
	status_label.text = text if text != "" else "No enemies in sight."
	status_label.add_theme_color_override("font_color", Ui.TEXT if text != "" else Ui.DIM)


func _turn(d: int) -> void:
	if map_mode or combat or Game.main.modal_open:
		return
	view.turn(d)


## rel: 0 forward, 1 right, 2 back, 3 left - relative to facing.
func _walk(rel: int) -> void:
	if map_mode or combat or talking or Game.main.modal_open or view.busy:
		return
	var dir := (Game.facing + rel) % 4
	if view.step(dir):
		return
	var t: Dictionary = area.thing_at(Game.pos + Game.DIR_VEC[dir])
	if t.get("kind", "") in ["pool", "reeds"]:
		say("Deep, black water blocks the way %s." % Game.DIR_NAMES[dir].to_lower() if t.kind == "pool"
			else "A wall of reeds blocks the way %s." % Game.DIR_NAMES[dir].to_lower())
		return
	if rel == 0 and not t.has("looks") and t.get("kind", "wall") != "wall":
		_use(t)
	else:
		say("A wall blocks the way %s." % Game.DIR_NAMES[dir].to_lower())


## Uses a thing in front of the party.
func _use(t: Dictionary) -> void:
	match t.get("kind", ""):
		"exit":
			_on_close()
		"down", "up":
			var to: int = Game.mine_level + (1 if t.kind == "down" else -1)
			_travel(to, t.kind)
		"", "wall", "secret", "tomb":
			pass
		_:
			_scene(_title(t), Q.scene(Game.mine_level, t))


## Wandering monsters: by depth in the mines, from the marsh's own list at the shrine.
func _wanderers() -> Combat:
	if Game.site != "mines":
		var c := Combat.new(0, Q.wandering(Game.mine_level))
		c.dark = _dark()
		return c
	return Combat.new(Game.depth())


## Whether fights here are in the dark (the mines, and the temple under the shrine).
func _dark() -> bool:
	return Q.DARK if Game.site == "mines" else Q.is_dark(Game.mine_level)


func _title(t: Dictionary) -> String:
	return {"chest": "A chest", "lever": "A lever", "cart": "The ore cart", "air": "Bad air", "door": "A locked door",
		"water": "The flooded passage", "ward": "The ward door", "npc": "Survivors" if t.get("ch", "") == "S" else "Saelen",
		"warden": "The Warden", "vein": "A seam of ore", "pillar": "A carved pillar", "words": "Carved words",
		"lift": "The lift", "carving": "Carvings on the wall", "statue": "A fallen statue",
		"shrine_door": "The sunken door", "reign": "The king's reign", "ward_broken": "A broken ward",
		"basin": "The basin", "up": "The steps", "breach": "The breach", "tally": "The tally", "drawing": "The drawing",
		"bricked": "The inner wall", "body": "One of the dead", "boat": "A child's boat", "sump": "The sump",
		"elder": "The elder", "sea_gate": "The sea gate", "record": "The record", "remains": "The last of them"}.get(t.kind,
			"In the mines" if Game.site == "mines" else A.NAMES[Game.mine_level - 1])


## Moves the party to another level: down or up a ladder (arriving by the matching way), or by lift.
func _travel(to: int, how: String) -> void:
	var near: String = {"down": "<", "up": ">", "lift": "L"}[how]
	var spot: Array = A.arrive_near(to, near)
	if spot.is_empty():
		say("At the top of the ladder an ore cart stands jammed across the way. You can't get past it from here." if how == "up"
			else "The way is blocked.")
		return
	if Game.site == "shrine":
		say("You go down the steps..." if how == "down" else "You climb the steps, up into the daylight...")
	elif Game.site == "drains":
		say("You take a breath and go down into the water..." if how == "down" else "You swim up the shaft and climb out, gasping...")
		if how == "up":
			var back := DrainsQuest.rejoin()
			if back != "":
				say(back)
	else:
		say({"down": "You climb down the ladder...", "up": "You climb up the ladder...", "lift": "The lift sinks and rises through the dark..."}[how])
	Game.mine_level = to
	Game.pos = spot[0]
	Game.facing = spot[1]
	Game.main.goto("dungeon", {"arrived": how})


func _unhandled_key_input(e: InputEvent) -> void:
	if not e.is_pressed() or Game.main.modal_open or talking:
		return
	if combat:
		_combat_key(e)
		return
	match e.keycode:
		KEY_W, KEY_UP: _walk(0)
		KEY_S, KEY_DOWN: _walk(2)
		KEY_A, KEY_LEFT: _turn(-1)
		KEY_D, KEY_RIGHT: _turn(1)
		KEY_Q: _walk(3)
		KEY_E: _walk(1)
		KEY_M:
			map_btn.button_pressed = not map_btn.button_pressed
			_on_map()
		KEY_J: QuestLog.open()
		KEY_K: SpiritSheet.open()
		KEY_ESCAPE:
			if not map_mode:
				return
			map_btn.button_pressed = false
			_on_map()
		_: return
	get_viewport().set_input_as_handled()


func _on_map() -> void:
	map_mode = map_btn.button_pressed
	automap.visible = map_mode
	view_rect.visible = not map_mode
	for b in masked_in_map:
		b.disabled = map_mode


func _on_close() -> void:
	if talking or combat:
		return
	if Game.mine_level != 1 or (Game.pos - A.START).length() > 1.5:
		say({"mines": "The way out is at the mouth of the mines, on the first level.",
			"drains": "The way out is the ladder up to Grell's warehouse, where you came down."}.get(Game.site,
			"The way back to Oggal is the causeway, where you came in."))
		return
	if Game.site == "drains":
		if await Game.main.confirm("Climb the ladder back up into Grell's warehouse?", "Climb"):
			Game.to_mines()
			Game.main.goto("city", {"district": "docks", "at": "warehouse"})
		return
	if Game.site == "shrine":
		if await Game.main.confirm("Go back along the causeway to Oggal?"):
			Game.to_mines()
			Game.main.goto("village", {"at": "shrine"})
		return
	if await Game.main.confirm("Do you really want to leave the mines?"):
		Game.pos = MinesArea.START   # next time, in again at the entrance
		Game.facing = MinesArea.START_FACING
		Game.main.goto("world")


func _on_save() -> void:
	if talking or combat:
		return
	if await Game.main.save_menu("dungeon"):
		say("Game saved.")


func _on_load() -> void:
	if talking or combat:
		return
	await Game.main.load_menu()


## Uses what is ahead; with nothing there, searches the walls around for anything hidden.
func _on_examine() -> void:
	if talking or combat or view.busy or Game.main.modal_open:
		return
	var t: Dictionary = area.thing_at(area.ahead())
	if t.get("kind", "") not in ["", "wall", "secret", "tomb"]:
		_use(t)
		return
	for d in 4:
		var n: Vector2i = Game.pos + Game.DIR_VEC[d]
		var h: Dictionary = area.thing_at(n)
		if h.get("kind", "") == "secret":
			var eyes := LehanQuests.best("perception")
			if Game.check(eyes, "perception", Game.NORMAL):
				LehanQuests.apply("q:m_secret=1")
				LehanQuests.apply("xp:%s" % LehanQuests.CHECK_XP)
				await Game.main.message("%s taps the wall to the %s. It sounds hollow: loose boards, painted to look like rock. Behind them is a small hidden space." % [eyes.name.split(" ")[0], Game.DIR_NAMES[d].to_lower()])
				Game.main.goto("dungeon", {"resume": true})
				return
	var open := []
	for d in 4:
		if area.can_move(Game.pos, d):
			open.append(Game.DIR_NAMES[d].to_lower())
	say("You search around and find nothing hidden. Passages lead %s." % (", ".join(open) if not open.is_empty() else "nowhere"))


func _on_sleep() -> void:
	if talking or combat:
		return
	var camp: bool = area.thing_at(Game.pos).get("kind", "") == "camp"
	if not camp and Game.my_random(1, 100) <= 30:
		say("The party settles down to rest... but something finds you first!")
		combat_tag = ""
		start_combat(_wanderers())
		return
	var hungry := []
	for c in Game.party:
		var gain := mini(c.max_hits - c.hits, c.health / 2)
		c.hits += gain
		c.health -= gain * 2
		c.magic = c.max_magic
		if c.hits < c.max_hits:
			hungry.append(c.name)
	_refresh_party()
	say("The party rests by the camp's old fire. Wounds close and mana returns." if camp else "The party rests. Wounds close and mana returns.")
	for l in Game.pass_days(1):
		say(l)
	if Game.party.any(func(c): return c.get("wounded", false)):
		say("A night's sleep doesn't mend a bad wound. That takes days of rest at the inn.")
	if not hungry.is_empty():
		say("%s too hungry to heal fully - eat something." % (" and ".join(hungry) + (" is" if hungry.size() == 1 else " are")))


# ---------------------------------------------------------------- scenes

## A scene in the dialogue window, over the screen. Afterwards the view is rebuilt if anything
## changed in the mines, and whatever the scene asked for (another level, a fight) happens.
func _scene(title: String, lines: Array) -> void:
	if talking or lines.is_empty():
		return
	talking = true
	after_scene = {}
	var host: String = Game.story.get("host", "")
	if host == "":
		lines = lines.filter(func(st): return not st.has("i") and not st.has("sp") and not (st.has("s") and st.s == ""))
	var before := _state()
	var before_at := [Game.pos, Game.facing]   # a scene can move the party too (over the drains' breach)
	var ov := Control.new()
	add_child(ov)
	Ui.place(ov, Rect2(0, 0, 640, 480))
	Ui.frame(ov, Rect2(10, 150, 620, 322), Color("#1a120a"), Color("#a07a40"), 2)
	Ui.label(ov, title, Vector2(22, 156), 15, Ui.GOLD)
	var box := DialogueBox.new()
	box.cast = Q.cast()
	box.host = host
	box.journal = {"mines": "mines", "drains": "aub_thing"}.get(Game.site, "marsh")
	box.journal_place = ("The mines, level %d: %s" % [Game.mine_level, title.to_lower()]) if Game.site == "mines" \
		else "%s: %s" % [A.NAMES[Game.mine_level - 1], title.to_lower()]
	Ui.place(box, Rect2(20, 180, 600, 286))   # sized before _ready builds it
	ov.add_child(box)
	box.effect.connect(func(fx: String):
		if fx.begins_with("cutout:"):   # a cutscene; the scene waits for it
			box.set_paused(true)
			box.prompt.text = ""
			var cut := CutoutScene.new()
			cut.kind = fx.substr(7)
			cut.done.connect(func(): box.set_paused(false))
			add_child(cut)
			return
		_on_effect(fx))
	box.play(lines)
	await box.finished
	box.show_buttons([["Go on", func(): box.finished.emit()]])
	await box.finished
	ov.queue_free()
	talking = false
	_refresh_party()
	if after_scene.has("travel"):
		_travel(after_scene.travel[0], after_scene.travel[1])
	elif after_scene.has("fight") and after_scene.fight != "warden":
		# A fight a scene starts (the shrine's fish pens): one of the site's groups.
		var g: Dictionary = Q.GROUPS[after_scene.fight]
		combat_tag = after_scene.fight
		say(g.intro)
		var c := Combat.new(0, g.m)
		c.dark = _dark()
		start_combat(c)
	elif after_scene.has("fight"):
		combat_tag = "warden"
		var c := Combat.new(0, [{"key": "warden", "n": 1}])
		c.lethal = false   # he keeps the gate; he does not hunt the fallen
		c.dark = true
		start_combat(c)
	elif _state() != before or [Game.pos, Game.facing] != before_at:
		Game.main.goto("dungeon", {"resume": true})
	else:
		_hint()


func _on_effect(fx: String) -> void:
	if fx.begins_with("travel:"):
		var p := fx.split(":")
		after_scene = {"travel": [int(p[1]), p[2]]}
	elif fx.begins_with("fight:"):
		after_scene = {"fight": fx.substr(6)}
	else:
		Q.apply(fx)


## The mines' quest values, to see whether a scene changed anything that shows in the view.
func _state() -> String:
	var parts := []
	var st := LehanQuests.state()
	for k in st:
		if str(k).begins_with("m_") or str(k).begins_with("s_") or str(k).begins_with("marsh_") or str(k).begins_with("d_"):
			parts.append("%s=%s" % [k, st[k]])
	parts.sort()
	return ",".join(parts)


# ---------------------------------------------------------------- combat UI state

## Exploring: combat buttons masked (MaskCombat), the rest usable.
func _explore_ui() -> void:
	for k in act_buttons:
		act_buttons[k].disabled = true
	defaults_btn.disabled = true
	auto_btn.disabled = true
	tactics_btn.disabled = Game.party.is_empty()
	for b in masked_in_map:
		b.disabled = map_mode
	map_btn.disabled = false
	status_label.text = "No enemies in sight."
	status_label.add_theme_color_override("font_color", Ui.DIM)


func start_combat(c: Combat) -> void:
	combat = c
	orders = {}
	auto = false
	auto_btn.set_pressed_no_signal(false)
	if map_mode:
		map_btn.button_pressed = false
		_on_map()
	for b in masked_in_map:
		b.disabled = true
	map_btn.disabled = true
	auto_btn.disabled = false
	stage.setup(c, c.host_index() if Game.story.get("host", "") != "" else -1)
	stage.pace = 1.0
	stage.visible = true
	status_label.add_theme_color_override("font_color", Ui.TEXT)
	say(("You face %s." if combat_tag != "" else "They are on you! You face %s.") % c.describe())
	var host := LehanQuests.host_char() if Game.story.get("host", "") != "" else {}
	if not host.is_empty() and (host.items[Game.SLOT_RHAND] in [46, 47] or host.items[Game.SLOT_LHAND] in [46, 47]):
		say("The jailers' steel is cold in %s's hands. Something inside them recoils from it." % host.name.split(" ")[0])
	for ch in Game.party:
		var w := c.weapon_info(ch)
		if w.name == "fists" and not c.weapon_slots(ch).is_empty():
			say("(%s has no weapon in hand - use Equip.)" % ch.name)
	_new_round()


func _new_round() -> void:
	orders = {}
	# Once the spirit holds its host, only the host takes orders; the others choose their own.
	for i in Game.party.size():
		if combat.can_act(i) and not _commanded(i):
			orders[i] = combat.own_order(i)
	_refresh_party()
	if auto:
		_fill_defaults(0)
		_resolve()
		return
	_next_character(-1)


## Whether the player gives this character's orders: everyone's before the spirit takes its
## host (Game.story.host_control), afterwards only the host's.
func _commanded(i: int) -> bool:
	return not Game.story.get("host_control", false) or i == combat.host_index()


func _next_character(after: int) -> void:
	for i in range(after + 1, Game.party.size()):
		if combat.can_act(i) and _commanded(i):
			cur = i
			_show_command()
			return
	_resolve()


func _show_command() -> void:
	phase = "command"
	pending = ""
	stage.targeting = ""
	stage.current = cur
	for i in ports.size():
		ports[i].highlight = i == cur
	var av := combat.available(cur)
	for k in act_buttons:
		act_buttons[k].disabled = not av[k]
	var known := Spells.known(Game.party[cur], "fight")
	act_buttons["spells"].tooltip_text = ("Cast a spell (S): %s" % ", ".join(known.map(func(sp): return "%s (%d)" % [sp.name, sp.cost]))) \
		if not known.is_empty() else "%s knows no spells for a fight" % Game.party[cur].name
	act_buttons["spells"].tooltip_text = Ui.tip(act_buttons["spells"].tooltip_text)
	defaults_btn.disabled = false
	tactics_btn.disabled = false
	status_label.text = "%s: choose an action." % Game.party[cur].name
	if Game.story.get("host_control", false):
		status_label.text += " The others fight as they see fit."
	_refresh_party()


func _lock_buttons() -> void:
	for k in act_buttons:
		act_buttons[k].disabled = true
	defaults_btn.disabled = true
	tactics_btn.disabled = true


func _on_action(act: String) -> void:
	if phase != "command" or Game.main.modal_open:
		return
	var c: Dictionary = Game.party[cur]
	match act:
		"use", "equip":
			var slots := combat.food_slots(c) if act == "use" else combat.weapon_slots(c)
			var names := slots.map(func(s): return Game.item(c.items[s]).name + (" (%d)" % Game.qty(c, s) if Game.qty(c, s) > 1 else ""))
			var q := "What should %s eat or drink?" % c.name if act == "use" else "Which weapon should %s ready?" % c.name
			var pick: int = await Game.main.choose(q, names)
			if pick < 0 or combat == null:
				return
			orders[cur] = {"act": act, "slot": slots[pick], "item": c.items[slots[pick]]}
			_commit()
		"rally":
			var who := combat.rally_targets(cur)
			if who.size() == 1:
				orders[cur] = {"act": "rally", "target": who[0], "ally": true}
				_commit()
				return
			_ask_target(act, "ally")
		"attack", "spells", "turn":
			var spell := ""
			if act == "spells":
				var can := combat.castable(cur)
				if can.size() == 1:
					spell = can[0].id
				else:
					var pick: int = await Game.main.choose("Which spell should %s cast? (mana %d)" % [c.name, c.magic],
						can.map(func(sp): return "%s (%d)" % [sp.name, sp.cost]))
					if pick < 0 or combat == null:
						return
					spell = can[pick].id
				pending_spell = spell
				if combat.target_kind(cur, act, spell) == "":
					orders[cur] = {"act": act, "spell": spell}
					_commit()
					return
			var kind := combat.target_kind(cur, act, spell)
			if kind == "enemy":
				var choices := combat.undead_groups() if act == "turn" else combat.alive_groups()
				if choices.size() == 1:
					orders[cur] = {"act": act, "target": choices[0]}
					if act == "spells":
						orders[cur]["spell"] = spell
					_commit()
					return
				stage.filter = combat.is_undead if act == "turn" else Callable()
			_ask_target(act, kind)
		_:
			orders[cur] = {"act": act}
			_commit()


func _ask_target(act: String, kind: String) -> void:
	phase = "target"
	pending = act
	_lock_buttons()
	if kind == "enemy":
		stage.targeting = "enemy"
		status_label.text = "%s: click the monsters to %s. (Esc to go back)" % [Game.party[cur].name, "attack" if act == "attack" else "target"]
		return
	stage.targeting = "ally"
	if act == "rally":
		var may := combat.rally_targets(cur)
		stage.filter = func(i: int) -> bool: return i in may
		status_label.text = "%s: click the one to rally. (Esc to go back)" % Game.party[cur].name
	else:
		stage.filter = func(i: int) -> bool: return not combat.dead.has(i) and not combat.gone.has(i)
		status_label.text = "%s: click the one to %s. (Esc to go back)" % [Game.party[cur].name,
			"hide" if pending_spell == "fade" else "heal"]


func _on_group_picked(gi: int) -> void:
	if phase != "target":
		return
	orders[cur] = {"act": pending, "target": gi}
	if pending == "spells":
		orders[cur]["spell"] = pending_spell
	stage.targeting = ""
	_commit()


## A companion clicked on the stage, as the one to heal or rally.
func _on_ally_picked(i: int) -> void:
	if phase != "target" or stage.targeting != "ally":
		return
	orders[cur] = {"act": pending, "target": i, "ally": true}
	if pending == "spells":
		orders[cur]["spell"] = pending_spell
	stage.targeting = ""
	_commit()


## Hurry the round along (a click on the log or the stage, Space).
func _hurry() -> void:
	if phase == "resolve":
		fast = true
		stage.pace = 0.0


## A click on a portrait: in a fight, while choosing whom to heal, it picks the target; while
## exploring it opens that character's sheet.
func _on_portrait_input(e: InputEvent, i: int) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		return
	if combat == null:
		if not talking and not view.busy and not Game.main.modal_open:
			Game.main.goto("view", {"party": true, "index": i, "back": "dungeon", "back_args": {"resume": true}})
		return
	if phase != "target" or stage.targeting == "enemy":
		return
	if pending == "rally" and not i in combat.rally_targets(cur):
		return
	if pending != "rally" and (combat.dead.has(i) or combat.gone.has(i)):
		return
	orders[cur] = {"act": pending, "target": i, "ally": true}
	if pending == "spells":
		orders[cur]["spell"] = pending_spell
	_commit()


func _commit() -> void:
	_refresh_party()
	_next_character(cur)


## Esc: cancel targeting, or take back the previous character's order.
func _back() -> void:
	if phase == "target":
		_show_command()
		return
	if phase != "command":
		return
	for i in range(cur - 1, -1, -1):
		if combat.can_act(i) and _commanded(i):
			orders.erase(i)
			cur = i
			_show_command()
			return


func _combat_key(e: InputEvent) -> void:
	var k: int = e.keycode
	if phase == "resolve":
		if k in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			_hurry()
			get_viewport().set_input_as_handled()
		return
	if k == KEY_ESCAPE:
		_back()
	elif k == KEY_D and phase == "command":
		_on_defaults()
	elif ACT_KEYS.has(k) and phase == "command" and not act_buttons[ACT_KEYS[k]].disabled:
		_on_action(ACT_KEYS[k])
	else:
		return
	get_viewport().set_input_as_handled()


func _fill_defaults(from: int) -> void:
	for i in range(from, Game.party.size()):
		if combat.can_act(i) and not orders.has(i):
			orders[i] = combat.default_order(i)


func _on_defaults() -> void:
	if phase != "command" and phase != "target":
		return
	stage.targeting = ""
	_fill_defaults(cur)
	_resolve()


func _on_tactics() -> void:
	if phase == "resolve":
		return
	await Game.main.tactics()


func _on_auto() -> void:
	auto = auto_btn.button_pressed
	if auto and (phase == "command" or phase == "target"):
		_on_defaults()
	elif auto:
		fast = true
		stage.pace = 0.12


# ---------------------------------------------------------------- combat round

func _pause(t: float) -> void:
	var d := t
	if auto:
		d = 0.07
	elif fast:
		d = 0.0
	if d > 0.0:
		await get_tree().create_timer(d).timeout
	else:
		await get_tree().process_frame


func _resolve() -> void:
	phase = "resolve"
	fast = false
	stage.pace = 0.12 if auto else 1.0
	_lock_buttons()
	stage.targeting = ""
	stage.current = -1
	for p in ports:
		p.highlight = false
	_refresh_party()
	status_label.text = "Auto-combat: untoggle Auto to take over." if auto else "Fighting... (click the log or press Space to hurry)"
	var list := combat.begin_round(orders)
	await _pause(0.3)
	for a in list:
		if not is_inside_tree() or combat == null or combat.outcome() != "":   # (or ended meanwhile)
			break
		var lines := combat.act(a, orders)
		if lines.is_empty():
			continue
		for l in lines:
			say(l)
		_refresh_party()
		await stage.play(combat.events.duplicate())
	if not is_inside_tree() or combat == null:
		return
	var after := combat.end_round()
	for l in after:
		say(l)
	if not after.is_empty():
		_refresh_party()
		await _pause(0.75)
	var result := combat.outcome()
	if result == "":
		_new_round()
	else:
		_end_combat(result)


func _end_combat(result: String) -> void:
	phase = ""
	var c := combat
	var tag := combat_tag
	combat_tag = ""
	var size_before := Game.party.size()
	if result == "lost" and c.dead.has(c.host_index()):
		combat = null
		await _game_over(Game.party[c.host_index()])
		return
	match result:
		"won":
			var extra = null
			if Game.site != "mines":
				extra = Q.won(tag)
			elif tag != "" and tag != "warden":
				LehanQuests.apply("q:m_grp_%s=1" % tag)
			var lines := c.rewards()
			if extra is String and extra != "":
				lines.append(extra)
			for l in lines:
				say(l)
			combat = null
			_refresh_party()
			await Game.main.message("\n".join(lines))
		"fled":
			say("You get away. Your hearts are still pounding.")
			var lines := c.after_fight()
			for l in lines:
				say(l)
			combat = null
			if not lines.is_empty():
				_refresh_party()
				await Game.main.message("\n".join(lines))
			if tag != "" and tag != "warden" and came_from != Game.pos:
				Game.pos = came_from   # the placed monsters still hold their ground
				last_pos = Game.pos
				view.snap()
		"lost":
			combat = null
			if tag == "warden":
				LehanQuests.apply("q:m_warden=met")
			say("The last of the party falls...")
			await _pause(0.6)
			var mourned := []
			var bodies := []
			for i in c.dead:
				bodies.append(Game.party[i])
			for b in bodies:
				Game.bury(b)
				mourned.append(b.name)
			var t := "The party has fallen.\nYou wake up %s, bruised and robbed of half your coins." % Game.checkpoint_name()
			if c.lethal:
				t += " Everyone is badly wounded."
			if not mourned.is_empty():
				t += "\n%s did not wake." % " and ".join(mourned)
			await Game.main.message(t)
			var screen := Game.party_defeated(c.lethal)
			Game.main.goto(screen, {"resume": true} if screen == "dungeon" else {})
			return
	steps_quiet = 0
	stage.visible = false
	auto = false
	auto_btn.set_pressed_no_signal(false)
	for p in ports:
		p.highlight = false
	_refresh_party()
	_explore_ui()
	_hint()
	if Game.party.size() != size_before or (result == "won" and tag != "" and tag != "warden"):
		Game.main.goto("dungeon", {"resume": true})   # someone died, or a placed group is gone: rebuild
		return
	if result == "fled" and tag == "warden" and LehanQuests.get_q("m_warden") == "":
		_scene("The Warden", MinesQuest.warden_after())


## The host has died: the spirit is torn loose, and the game is over. Load a save, or start again.
func _game_over(host: Dictionary) -> void:
	say("%s is dead." % host.name)
	await _pause(0.8)
	await Game.main.message("%s is dead.\n\nThe body you lived in grows cold, and the spirit is torn loose into the dark.\n\nThe game is over. Load a saved game, or begin again." % host.name)
	Game.main.goto("title")
