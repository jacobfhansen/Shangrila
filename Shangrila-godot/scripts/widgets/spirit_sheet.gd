class_name SpiritSheet
extends Control
## The spirit's own sheet, apart from its followers': its powers, the remnants of itself it has
## gathered (its level), the memories that have come back, and the lore found (see SpiritData).
## A window over whatever screen is open, like the quest log. Opened from the spirit emblem by the
## party (SpiritSheet.emblem) or with K; closed with Close, K or Esc.

const PAGES := ["powers", "remnants", "memories", "lore"]
const GOLD_INK := "#e8c46a"
const FADED := "#a89878"

var list_box: Control
var text: RichTextLabel
var shown := ""


## Opens the sheet over the current screen (unless another window is open, or there is no host yet).
static func open() -> void:
	if Game.main.modal_open or Game.story.get("host", "") == "":
		return
	var w := SpiritSheet.new()
	Ui.place(w, Rect2(0, 0, 640, 480))
	Game.main.add_child(w)


## The emblem that opens the sheet: a gold wisp in a dark ring. Hidden until the spirit has a host.
static func emblem(parent: Node, r: Rect2) -> Control:
	var e := _Emblem.new()
	e.tooltip_text = "The spirit: its powers, remnants, memories and lore (K)"
	parent.add_child(e)
	Ui.place(e, r)
	e.visible = Game.story.get("host", "") != ""
	return e


func _ready() -> void:
	Game.main.modal_open = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	Ui.place(dim, Rect2(0, 0, 640, 480))
	Ui.frame(self, Rect2(14, 14, 612, 452), Color("#1a120a"), Color("#a07a40"), 2)
	var em := _Emblem.new()
	em.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(em)
	Ui.place(em, Rect2(24, 18, 34, 34))
	Ui.title(self, "The Spirit", Vector2(64, 20), 22)
	var lv := Game.remnants()
	Ui.label(self, "Level %d: %d of %d remnants gathered. Riding in %s." % [lv, lv, SpiritData.TOTAL, SpiritData.host_name()],
		Vector2(196, 30), 12, Ui.DIM, 330)
	Ui.btn(self, "Close", Rect2(530, 24, 82, 28), close, "Close the spirit's sheet (K / Esc)")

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
	Ui.place(text, Rect2(216, 68, 392, 380))
	add_child(text)

	var y := 0.0
	for p in PAGES:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.toggle_mode = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text = _page_label(p)
		b.add_theme_font_size_override("font_size", 13)
		b.pressed.connect(_show.bind(p))
		b.set_meta("page", p)
		Ui.place(b, Rect2(0, y, 168, 44))
		list_box.add_child(b)
		y += 48
	_show("powers")


func _page_label(p: String) -> String:
	match p:
		"powers": return "Powers\n%d known" % SpiritData.powers().size()
		"remnants": return "Remnants\nlevel %d" % Game.remnants()
		"memories": return "Memories\n%d come back" % SpiritData.memories().size()
		"lore": return "Lore\n%d found" % SpiritData.lore().size()
	return p


func _show(page: String) -> void:
	shown = page
	for b in list_box.get_children():
		b.button_pressed = b.get_meta("page") == page
	var out: Array = []
	match page:
		"powers":
			out.append(_head("POWERS", "what the spirit can do"))
			for p in SpiritData.powers():
				out.append("")
				out.append("[b][color=%s]%s[/color][/b]" % [GOLD_INK, p.name])
				out.append(p.text)
			out.append("")
			out.append("[color=%s]Still asleep, in the remnants not yet found:[/color]" % FADED)
			for h in SpiritData.LOCKED.slice(0, SpiritData.TOTAL - Game.remnants()):
				out.append("[color=%s][i]?  %s[/i][/color]" % [FADED, h])
		"remnants":
			out.append(_head("REMNANTS", "level %d: %d of %d gathered" % [Game.remnants(), Game.remnants(), SpiritData.TOTAL]))
			var known := SpiritData.remnants()
			var gathered := 0
			for r in known:
				out.append("")
				if r.found:
					gathered += 1
					out.append("[b][color=%s]◆ %d. %s[/color][/b]" % [GOLD_INK, gathered, r.name])
				else:
					out.append("[b][color=%s]◇ %s[/color][/b]" % [FADED, r.name])
				out.append(r.text)
			out.append("")
			var unknown := SpiritData.TOTAL - Game.remnants() - known.filter(func(r): return not r.found).size()
			if unknown > 0:
				out.append("[color=%s]%s[/color]" % [FADED, "  ".join(range(unknown).map(func(_i): return "◇ ?"))])
				out.append("[color=%s][i]Asleep somewhere, the spirit can't tell where yet. Each one found brings back memories and a power.[/i][/color]" % FADED)
			out.append("")
			out.append("[b][color=%s]Its body[/color][/b]" % GOLD_INK)
			out.append(SpiritData.body())
		"memories":
			out.append(_head("MEMORIES", "in the order they came back"))
			var mems := SpiritData.memories()
			for m in mems:
				out.append("")
				out.append("[center][color=%s]— %s —[/color][/center]" % [GOLD_INK, m.title])
				for l in m.lines:
					out.append("[i][color=%s]%s[/color][/i]" % [GOLD_INK, l])
				if m.cut != "":
					out.append(Journal.cutscene_link(m.cut))
			if mems.size() <= 1:
				out.append("")
				out.append("[color=%s][i]More will come back: in the places it once knew, and with every remnant found.[/i][/color]" % FADED)
		"lore":
			out.append(_head("LORE", "what the company has found out"))
			var found := SpiritData.lore()
			for l in found:
				out.append("")
				out.append("[b][color=%s]%s[/color][/b]" % [GOLD_INK, l.title])
				out.append(l.text)
			if found.is_empty():
				out.append("")
				out.append("[color=%s][i]Nothing yet. Old inscriptions, carvings and the stories of old people tell of the spirit's past; someone with Lore can read them.[/i][/color]" % FADED)
	text.text = "\n".join(out)
	text.scroll_to_line(0)


func _head(title: String, sub: String) -> String:
	return "[b][color=%s]%s[/color][/b]  [color=%s](%s)[/color]" % [GOLD_INK, title, FADED, sub]


## A "Watch again" link: plays the memory's cutscene over the sheet.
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
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_K, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
		close()


## A gold wisp of light in a dark ring, rising like a flame: the spirit.
class _Emblem extends Control:
	var hover := false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_entered.connect(_hover.bind(true))
		mouse_exited.connect(_hover.bind(false))

	func _hover(on: bool) -> void:
		hover = on
		queue_redraw()

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			SpiritSheet.open()

	func _draw() -> void:
		var s := minf(size.x, size.y)
		var c := size / 2.0
		var r := s / 2.0 - 1.0
		draw_circle(c, r, Color("#a07a40") if not hover else Color("#e8c46a"))
		draw_circle(c, r - 2.0, Color("#1a120a"))
		draw_circle(c, r - 4.0, Color(0.91, 0.77, 0.42, 0.10))
		# The wisp: a teardrop flame, its tip curling to one side.
		var pts := PackedVector2Array()
		var n := 24
		for i in n + 1:
			var a := TAU * i / n
			var y := -cos(a)               # 1 at the tip, -1 at the base
			var w := sin(a) * (0.5 - 0.42 * maxf(0.0, y)) * (1.0 - 0.25 * maxf(0.0, -y))
			var bend := 0.18 * maxf(0.0, y) * maxf(0.0, y)
			pts.append(c + Vector2((w + bend) * r * 1.1, (0.15 - y * 0.62) * r))
		draw_colored_polygon(pts, Color("#e8c46a"))
		var inner := PackedVector2Array()
		for p in pts:
			inner.append(c + (p - c) * 0.5 + Vector2(0, r * 0.18))
		draw_colored_polygon(inner, Color("#fff3c8"))
