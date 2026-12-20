class_name QuestLog
extends Control
## The quest log: a window over whatever screen is open, listing the current, not yet taken and
## finished quests, with every conversation of the chosen quest as it was played (see Journal).
## Opened with a Quests button or J; closed with Close, J or Esc.
## Cutscenes are kept where they happened, as a "Watch again" link, and all of them under
## "Cutscenes" at the end of the list.
## Aubermont's quest has a strip over its text: the Heat (how much the city has noticed the
## party, AubermontData.heat) and the days to Founders' Night.

var list_box: Control
var text: RichTextLabel
var shown := ""
var heat_strip: Control   # over Aubermont's text: the heat and the countdown
const TEXT_RECT := Rect2(216, 68, 392, 380)
const STRIP_H := 42
const CUTSCENES := "*cutscenes"   # the list entry with every cutscene seen


## Opens the log over the current screen (unless another window is open).
static func open() -> void:
	if Game.main.modal_open:
		return
	var w := QuestLog.new()
	Ui.place(w, Rect2(0, 0, 640, 480))   # sized before _ready builds it
	Game.main.add_child(w)


func _ready() -> void:
	Game.main.modal_open = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	Ui.place(dim, Rect2(0, 0, 640, 480))
	Ui.frame(self, Rect2(14, 14, 612, 452), Color("#1a120a"), Color("#a07a40"), 2)
	Ui.title(self, "Quest Log", Vector2(28, 20), 22)
	Ui.label(self, "Every conversation, as it was played.", Vector2(200, 30), 12, Ui.DIM, 300)
	Ui.btn(self, "Close", Rect2(530, 24, 82, 28), close, "Close the quest log (J / Esc)")

	Ui.frame(self, Rect2(24, 60, 176, 396))
	list_box = Control.new()
	add_child(list_box)
	Ui.place(list_box, Rect2(28, 64, 168, 388))

	Ui.frame(self, Rect2(206, 60, 410, 396))
	var italic: SystemFont = Game.main.theme.default_font.duplicate()
	italic.font_italic = true
	text = RichTextLabel.new()
	text.bbcode_enabled = true
	text.scroll_active = true
	text.selection_enabled = false
	text.add_theme_font_override("italics_font", italic)
	text.add_theme_color_override("default_color", Ui.TEXT)
	text.add_theme_font_size_override("normal_font_size", 13)
	text.add_theme_font_size_override("italics_font_size", 13)
	text.add_theme_font_size_override("bold_font_size", 14)
	text.add_theme_constant_override("paragraph_separation", 5)
	text.meta_underlined = false
	text.meta_clicked.connect(_on_meta)
	Ui.place(text, TEXT_RECT)   # sized before it enters the tree
	add_child(text)
	heat_strip = Control.new()
	heat_strip.visible = false
	add_child(heat_strip)
	Ui.place(heat_strip, Rect2(TEXT_RECT.position, Vector2(TEXT_RECT.size.x, STRIP_H)))

	var quests := Journal.listed()
	_build_list(quests)
	if not quests.is_empty():
		_show(quests[0].key)
	elif not CutoutScene.seen().is_empty():
		_show(CUTSCENES)
	else:
		text.text = "[color=#a89878]No quests yet. People in town may have work for you.[/color]"


func _build_list(quests: Array) -> void:
	var y := 0.0
	for q in quests:
		var st := Journal.status(q.key)
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.toggle_mode = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text = "%s\n%s" % [q.name, Journal.STATUS_NAMES[st]]
		b.add_theme_font_size_override("font_size", 13 if q.name.length() < 24 else 11)   # long names fit
		b.clip_text = true
		b.add_theme_color_override("font_color", Ui.DIM if st == "done" else Ui.TEXT)
		b.pressed.connect(_show.bind(q.key))
		b.set_meta("quest", q.key)
		Ui.place(b, Rect2(0, y, 168, 44))
		list_box.add_child(b)
		y += 48
	var seen := CutoutScene.seen()
	if not seen.is_empty():
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.toggle_mode = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text = "Cutscenes\n%d seen" % seen.size()
		b.add_theme_font_size_override("font_size", 13)
		b.add_theme_color_override("font_color", Ui.GOLD)
		b.pressed.connect(_show.bind(CUTSCENES))
		b.set_meta("quest", CUTSCENES)
		b.tooltip_text = "Every cutscene so far, to watch again"
		Ui.place(b, Rect2(0, y, 168, 44))
		list_box.add_child(b)


func _show(key: String) -> void:
	shown = key
	for b in list_box.get_children():
		b.button_pressed = b.get_meta("quest") == key
	_heat(key == "aubermont" and Game.story.get("aubermont_entered", false))
	if key == CUTSCENES:
		_show_cutscenes()
		return
	var name: String = ""
	for q in Journal.QUESTS:
		if q.key == key:
			name = q.name
	var st := Journal.status(key)
	var out: Array = ["[b][color=#e8c46a]%s[/color][/b]  [color=#a89878](%s)[/color]" % [name.to_upper(), Journal.STATUS_NAMES.get(st, "Not known yet")]]
	if key == "aubermont":
		var places := FoundersNight.summary()
		if not places.is_empty():
			out.append("")
			out.append_array(places)
	var scenes := Journal.scenes(key)
	if scenes.is_empty():
		out.append("")
		out.append("[color=#a89878][i]This quest began before the quest log was kept, so nothing of it was written down.[/i][/color]")
	for sc in scenes:
		out.append("")
		out.append("[center][color=#e8c46a]— %s —[/color][/center]" % sc.place)
		out.append_array(sc.lines)
	text.text = "\n".join(out)
	# Current quests open at the latest scene (where you left off); finished ones at the start.
	if st == "done":
		text.scroll_to_line(0)
	else:
		text.scroll_to_line.call_deferred(maxi(0, text.get_line_count() - 1))


## The heat strip: four cards that fill as the city notices the party (a level every
## AubermontData.HEAT_STEP points), the level's name, and the days to Founders' Night.
func _heat(on: bool) -> void:
	for ch in heat_strip.get_children():
		ch.queue_free()
	heat_strip.visible = on
	var r := TEXT_RECT
	var places := FoundersNight.roster() if on else []
	var rows := ceili(places.size() / 3.0)
	var h := STRIP_H + (22 + rows * 18 if rows > 0 else 0)
	if on:
		r = Rect2(r.position + Vector2(0, h), r.size - Vector2(0, h))
		Ui.place(heat_strip, Rect2(TEXT_RECT.position, Vector2(TEXT_RECT.size.x, h)))
	Ui.place(text, r)
	if not on:
		return
	var heat := AubermontData.heat()
	var level := AubermontData.heat_level()
	const COLS := [Color("#7a9a5a"), Color("#c8a040"), Color("#c8682a"), Color("#b0281e")]
	Ui.label(heat_strip, "Heat", Vector2(0, 2), 14, Ui.GOLD)
	for i in AubermontData.HEAT_LEVELS.size():
		var x := 40.0 + i * 46.0
		var back := ColorRect.new()
		back.color = Color(0, 0, 0, 0.35)
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		heat_strip.add_child(back)
		Ui.place(back, Rect2(x, 6, 42, 12))
		var part := clampf(float(heat - i * AubermontData.HEAT_STEP) / AubermontData.HEAT_STEP, 0.0, 1.0)
		if part > 0.0:
			var fill := ColorRect.new()
			fill.color = COLS[i]
			fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			heat_strip.add_child(fill)
			Ui.place(fill, Rect2(x, 6, 42 * part, 12))
	Ui.label(heat_strip, AubermontData.HEAT_LEVELS[level], Vector2(228, 2), 14, COLS[level] if heat > 0 else Ui.DIM)
	var d := -1 if AubermontData.passed() else AubermontData.days_left()
	var when := "Founders' Night has passed" if d < 0 else "Founders' Night: tonight" if d == 0 else ("Founders' Night: tomorrow" if d == 1 else "Founders' Night in %d days" % d)
	Ui.label(heat_strip, when, Vector2(0, 22), 12, Ui.DIM, 392)
	# Who has a place at the feast, pinned: a green tick and the way in, or a cross.
	if rows > 0:
		Ui.label(heat_strip, "Places at the feast:", Vector2(0, 40), 12, Ui.GOLD)
		for i in places.size():
			var p: Array = places[i]
			var pos := Vector2((i % 3) * 130.0, 56.0 + (i / 3) * 18.0)
			if p[1] != "":
				Ui.label(heat_strip, "✓ %s, %s" % [p[0], p[1]], pos, 13, Color("#8fd07a"), 128)
			elif p[2]:
				Ui.label(heat_strip, "… %s, practising" % p[0], pos, 13, Color("#e0c050"), 128)
			else:
				Ui.label(heat_strip, "✗ %s" % p[0], pos, 13, Color("#c07060"), 128)
	var rule := ColorRect.new()
	rule.color = Color("#a07a40", 0.6)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heat_strip.add_child(rule)
	Ui.place(rule, Rect2(0, h - 3, 384, 1))
	heat_strip.tooltip_text = Ui.tip("Heat: how much the city has noticed you. Asking loudly, being seen at the wrong gates, failed tricks and a robbed dead man raise it; it cools a point for every day you lie low.\nNoticed: people talk. Watched: the hill gate is shut to you. Wanted: the watch stops you in the street.")
	heat_strip.mouse_filter = Control.MOUSE_FILTER_STOP


func _show_cutscenes() -> void:
	var out: Array = ["[b][color=#e8c46a]CUTSCENES[/color][/b]  [color=#a89878](in the order seen)[/color]", ""]
	for k in CutoutScene.seen():
		out.append(Journal.cutscene_link(k).replace("[center]", "").replace("[/center]", "").replace("Watch again: ", ""))
	out.append("")
	out.append("[color=#a89878][i]Click one to watch it again. In a quest's record they are kept where they happened.[/i][/color]")
	text.text = "\n".join(out)
	text.scroll_to_line(0)


## A "Watch again" link: plays the cutscene over the log.
func _on_meta(meta: Variant) -> void:
	var m := str(meta)
	if not m.begins_with("cut:"):
		return
	var cut := CutoutScene.new()
	cut.kind = m.substr(4)
	cut.replay = true
	add_child(cut)


func close() -> void:
	Game.main.modal_open = false
	queue_free()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_J, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
		close()
