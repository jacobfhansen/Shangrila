extends Control
## Screen manager - the equivalent of OpenAWindow / InitAWindow and the modal picture
## dialogs (MyRealyQuit, RealyTrash, ViewItem, GetTheName).

signal _modal_done(result: Variant)

var current: Control
var current_name := ""
var modal_open := false


func _ready() -> void:
	Game.main = self
	theme = _make_theme()
	clip_contents = true
	var start := ""
	var host := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tour="):
			# Never touch the player's own saves or settings; each part has saves of its own, so
			# parts can run side by side (tools/tour.sh all).
			var part := ""
			for b in OS.get_cmdline_user_args():
				if b.begins_with("--part="):
					part = "_" + b.substr(7)
			Game.SAVE_PREFIX = "user://tour_save" + part
			BattleStage.keep_settings = false
			var tour: GDScript = load("res://scripts/dev_tour.gd")
			if tour == null or not tour.can_instantiate():
				printerr("The tour script does not load (see the errors above).")
				get_tree().quit(1)
				return
			add_child(tour.new())
		elif a.begins_with("--start="):
			start = a.substr(8)
		elif a.begins_with("--host="):
			host = a.substr(7)
	if start in Checkpoints.keys():
		Checkpoints.start(start, host)
	else:
		goto("about")


func goto(screen: String, args := {}) -> void:
	if current:
		current.queue_free()
	var s: Control = load("res://scripts/screens/%s.gd" % screen).new()
	s.set_meta("args", args)
	s.size = Vector2(640, 480)
	current = s
	current_name = screen
	add_child(s)


# ---------------------------------------------------------------- theme

func _make_theme() -> Theme:
	var t := Theme.new()
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "URW Palladio L", "P052", "TeX Gyre Pagella", "Georgia", "DejaVu Serif", "serif"])
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	t.default_font = f
	t.default_font_size = 13

	# Buttons are cut card (Ui.card): a dark sheet, lighter under the mouse, cream when pressed.
	t.set_stylebox("normal", "Button", Ui.card(Color("#6a4a2a")))
	t.set_stylebox("hover", "Button", Ui.card(Color("#8a6236")))
	t.set_stylebox("pressed", "Button", Ui.card(Color("#e8cc8c"), false))
	t.set_stylebox("disabled", "Button", Ui.card(Color(0.3, 0.26, 0.22, 0.75)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", Ui.TEXT)
	t.set_color("font_hover_color", "Button", Color("#fff4d0"))
	t.set_color("font_pressed_color", "Button", Ui.INK)
	t.set_color("font_disabled_color", "Button", Color("#6a6050"))
	t.set_font_size("font_size", "Button", 13)

	t.set_stylebox("normal", "LineEdit", Ui.card(Color("#f0e0b8")))
	t.set_stylebox("focus", "LineEdit", Ui.card(Color("#fff4d4")))
	t.set_color("font_color", "LineEdit", Ui.INK)
	t.set_color("caret_color", "LineEdit", Ui.INK)
	t.set_font_size("font_size", "LineEdit", 16)

	t.set_stylebox("panel", "TooltipPanel", Ui.card(Color("#2a1e14")))
	t.set_color("font_color", "TooltipLabel", Ui.TEXT)
	t.set_font_size("font_size", "TooltipLabel", 12)
	return t


# ---------------------------------------------------------------- modal dialogs

## What Esc answers in the open dialog (null: Esc does nothing there, as in the name dialog).
var _esc: Variant = null


func _input(e: InputEvent) -> void:
	if modal_open and _esc != null and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_modal_done.emit(_esc)


func _overlay(esc: Variant = null) -> Control:
	_esc = esc
	modal_open = true
	var ov := ColorRect.new()
	ov.color = Color(0, 0, 0, 0.45)
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	ov.position = Vector2.ZERO
	ov.size = Vector2(640, 480)
	add_child(ov)
	return ov


func _close(ov: Control) -> void:
	ov.queue_free()
	modal_open = false
	_esc = null


func _box(ov: Control, w: float, h: float) -> Control:
	return Ui.parchment(ov, Rect2((640 - w) / 2.0, (480 - h) / 2.0, w, h))


## How tall an ink label of `text` will be at width `w`: measured by a label laid out exactly as
## _ink_label lays it out (the same wrapping, blank lines and line spacing), so the box fits it.
func _text_height(text: String, w: float, fsize := 15) -> float:
	var l := _ink_label(self, text, Rect2(0, 0, w, 10), fsize)
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var lines := l.get_line_count()
	var h := lines * l.get_line_height() + maxi(lines - 1, 0) * l.get_theme_constant("line_spacing")
	l.free()
	return h


func _ink_label(p: Node, text: String, r: Rect2, fsize := 15) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", Ui.INK)
	l.add_theme_font_size_override("font_size", fsize)
	Ui.place(l, r)   # size it before it enters the tree, so autowrap never sees width 0
	p.add_child(l)
	return l


## "Do you really want to ...?"  Returns true for OK.
func confirm(text: String, ok_text := "OK") -> bool:
	var ov := _overlay(false)
	var b := _box(ov, 260, 140)
	_ink_label(b, text, Rect2(14, 12, 232, 70))
	Ui.btn(b, "Cancel", Rect2(20, 96, 90, 28), func(): _modal_done.emit(false))
	Ui.btn(b, ok_text, Rect2(150, 96, 90, 28), func(): _modal_done.emit(true))
	var r: bool = await _modal_done
	_close(ov)
	return r


func message(text: String) -> void:
	var ov := _overlay(true)
	# Wide enough that short lines (a list of news, one per line) don't wrap, up to most of the
	# screen; long running text still wraps at the old widths.
	var w := 280.0 if text.length() < 120 else 340.0
	var f: Font = theme.default_font if theme and theme.default_font else ThemeDB.fallback_font
	for line in text.split("\n"):
		var lw := f.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 56
		if lw <= 560.0:
			w = maxf(w, lw)
	var th_box := maxf(74.0, _text_height(text, w - 28) + 8)
	var b := _box(ov, w, th_box + 76)
	_ink_label(b, text, Rect2(14, 12, w - 28, th_box))
	Ui.btn(b, "OK", Rect2((w - 90) / 2, th_box + 34, 90, 28), func(): _modal_done.emit(true))
	await _modal_done
	_close(ov)


## GetTheName - the name dialog shown after Accept.
func ask_name() -> String:
	var ov := _overlay()
	var b := _box(ov, 260, 150)
	_ink_label(b, "What is the name of this character?", Rect2(14, 10, 232, 40))
	var le := LineEdit.new()
	le.max_length = 12
	le.placeholder_text = "Name"
	b.add_child(le)
	Ui.place(le, Rect2(30, 58, 200, 32))
	var ok := Ui.btn(b, "OK", Rect2(85, 106, 90, 28), func(): _modal_done.emit(le.text.strip_edges()))
	ok.disabled = true
	le.text_changed.connect(func(t: String): ok.disabled = t.strip_edges() == "")
	le.text_submitted.connect(func(t: String):
		if t.strip_edges() != "":
			_modal_done.emit(t.strip_edges()))
	le.grab_focus.call_deferred()
	var r: String = await _modal_done
	_close(ov)
	return r


## ViewItem - the item info card. A quest item with writing on it (a letter, a record) gets a
## taller card: the writing in its own scrolling panel, the weight and the quest note below it.
func show_item(id: int) -> void:
	var it := Game.item(id)
	var writing: bool = it.get("quest", false) and it.has("text")
	var ov := _overlay(true)
	var h := 380.0 if writing else 260.0
	var b := _box(ov, 320 if writing else 300, h)
	var w := 320.0 if writing else 300.0
	var ic := ItemIcon.new()
	ic.item_id = id
	b.add_child(ic)
	Ui.place(ic, Rect2(14, 14, 40, 40))
	var name_l := _ink_label(b, it.name, Rect2(62, 16, w - 80, 34), 21)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var d := _ink_label(b, it.desc, Rect2(20, 60, w - 40, 50), 14)
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if writing:
		# The writing, on a slightly darker sheet, scrolling if it is long.
		var sheet := ColorRect.new()
		sheet.color = Color(0.45, 0.32, 0.15, 0.18)
		b.add_child(sheet)
		Ui.place(sheet, Rect2(16, 114, w - 32, 168))
		var sc := ScrollContainer.new()
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		b.add_child(sc)
		Ui.place(sc, Rect2(22, 118, w - 40, 160))
		var tx := Label.new()
		tx.text = it.text
		tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tx.custom_minimum_size = Vector2(w - 56, 0)
		tx.add_theme_color_override("font_color", Ui.INK)
		tx.add_theme_font_size_override("font_size", 14)
		sc.add_child(tx)
		_plain(b, "Weight: %d" % it.weight, Rect2(24, 290, 200, 18), 13)
		_plain(b, "★ Quest item: can't be thrown away or sold", Rect2(24, 310, w - 40, 18), 13)
		Ui.btn(b, "OK", Rect2(w - 100, 338, 80, 28), func(): _modal_done.emit(true))
		await _modal_done
		_close(ov)
		return
	var dmg: String = "-" if it.dmg[1] == 0 else "%d-%d" % [it.dmg[0], it.dmg[1]]
	var lines := [["Weight", it.weight], ["Defense", it.defense], ["Attack", it.attack], ["Damage", dmg]]
	if it.get("quest", false):
		lines = [["Weight", it.weight]]
	for i in lines.size():
		var l := _ink_label(b, "%s:" % lines[i][0], Rect2(24, 124 + i * 18, 80, 18), 13)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var v := _ink_label(b, str(lines[i][1]), Rect2(100, 124 + i * 18, 60, 18), 13)
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var price := _ink_label(b, "★ Quest item: can't be thrown away or sold" if it.get("quest", false)
		else "Value: " + Game.money_string(it.price), Rect2(24, 198, 260, 18), 13)
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	Ui.btn(b, "OK", Rect2(200, 218, 80, 28), func(): _modal_done.emit(true))
	await _modal_done
	_close(ov)


## A list of choices (used for Use / Equip in combat). Returns the index, or -1 for Cancel.
func choose(text: String, options: Array) -> int:
	var ov := _overlay(-1)
	var n := options.size()
	var b := _box(ov, 260, 100 + n * 32)
	_ink_label(b, text, Rect2(14, 8, 232, 40))
	for i in n:
		Ui.btn(b, options[i], Rect2(30, 52 + i * 32, 200, 28), func(): _modal_done.emit(i))
	Ui.btn(b, "Cancel", Rect2(85, 58 + n * 32, 90, 28), func(): _modal_done.emit(-1))
	var r: int = await _modal_done
	_close(ov)
	return r


## The list of saves: the checkpoint save and the player's slots, each with its place, day and
## party (♥ fine, ✚ badly wounded, † dead). Saving (the automatic slot can't be picked) or loading
## (empty slots can't be picked). Returns the slot, or null for Cancel.
func slot_list(saving: bool) -> Variant:
	var slots: Array = Game.save_slots()
	var ov := _overlay(-1)
	var b := _box(ov, 400, 104 + slots.size() * 50)
	_plain(b, "Save the game" if saving else "Load a game", Rect2(0, 10, 400, 22), 17, HORIZONTAL_ALIGNMENT_CENTER)
	for i in slots.size():
		var slot: Variant = slots[i]
		var info := Game.save_info(slot)
		var y := 40 + i * 50
		var btn := Ui.btn(b, "", Rect2(16, y, 368, 46), func(): _modal_done.emit(i))
		btn.disabled = (saving and str(slot) == "auto") or (not saving and info.is_empty())
		var head := "Checkpoint (automatic)" if str(slot) == "auto" else "Slot %d" % slot
		if info.is_empty():
			head += ":  empty"
		else:
			head += ":  %s,  day %d" % [info.where, info.day]
		var col := Ui.INK if btn.disabled else Ui.TEXT
		_plain(btn, head, Rect2(10, 4, 350, 18), 13).add_theme_color_override("font_color", col)
		var marks := {"fine": "♥", "wounded": "✚", "dead": "†"}
		var who: Array = info.get("party", []).map(func(w): return "%s %s" % [w[0], marks.get(w[1], "")])
		_plain(btn, "   ".join(who), Rect2(10, 23, 350, 18), 12).add_theme_color_override("font_color",
			col if btn.disabled else Ui.GOLD)
		if saving and str(slot) == "auto":
			btn.tooltip_text = "Saved by itself at each camp in the mines and at the inn"
	Ui.btn(b, "Cancel", Rect2(155, 52 + slots.size() * 50, 90, 28), func(): _modal_done.emit(-1))
	var r: int = await _modal_done
	_close(ov)
	return null if r < 0 else slots[r]


## Save button: pick a slot (asking before writing over a save), then save. Returns true if saved.
func save_menu(screen: String) -> bool:
	while true:
		var slot: Variant = await slot_list(true)
		if slot == null:
			return false
		if not Game.save_info(slot).is_empty() and not await confirm("Save over the game in slot %d?" % slot, "Save"):
			continue
		if Game.save_game(screen, slot):
			await message("The game has been saved in slot %d." % slot)
			return true
		await message("The game could not be saved.")
		return false
	return false


## Load: pick a save and go to where it was made. Returns false if cancelled or unreadable.
func load_menu() -> bool:
	var slot: Variant = await slot_list(false)
	if slot == null:
		return false
	var screen := Game.load_game(slot)
	if screen == "":
		await message("The saved game could not be read.")
		return false
	goto(screen)
	return true


## Default action per character, used by the Defaults button and by auto-combat.
func tactics() -> void:
	var ov := _overlay(true)
	var n := Game.party.size()
	var b := _box(ov, 360, 108 + n * 40)
	_plain(b, "Default actions", Rect2(0, 8, 360, 22), 17, HORIZONTAL_ALIGNMENT_CENTER)
	_plain(b, "Used by the Defaults button and by auto-combat", Rect2(0, 30, 360, 18), 12, HORIZONTAL_ALIGNMENT_CENTER)
	for i in n:
		var c: Dictionary = Game.party[i]
		var y := 56 + i * 40
		var p := Portrait.new()
		b.add_child(p)
		Ui.place(p, Rect2(20, y, 34, 34))
		p.index = c.icon
		_plain(b, c.name, Rect2(62, y, 120, 18), 14)
		_plain(b, Game.CLASSES[c.cls], Rect2(62, y + 17, 120, 16), 11)
		var opts: Array = Game.tactics_for(c)
		var ob := OptionButton.new()
		ob.focus_mode = Control.FOCUS_NONE
		for k in opts:
			var label: String = Game.TACTICS[k]
			if k == "spell":
				label = "Cast spells"
			ob.add_item(label)
		ob.selected = opts.find(Game.tactic(c))
		ob.item_selected.connect(func(idx: int): c.tactic = opts[idx])
		b.add_child(ob)
		Ui.place(ob, Rect2(190, y + 3, 150, 28))
	Ui.btn(b, "OK", Rect2(135, 64 + n * 40, 90, 28), func(): _modal_done.emit(true))
	await _modal_done
	_close(ov)


## A single-line ink label (no autowrap, so it never grows out of its rect).
func _plain(p: Node, text: String, r: Rect2, fsize := 13, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.clip_text = true
	l.add_theme_color_override("font_color", Ui.INK)
	l.add_theme_font_size_override("font_size", fsize)
	p.add_child(l)
	Ui.place(l, r)
	return l
