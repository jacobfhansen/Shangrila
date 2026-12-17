extends Control
## ViewCha - character sheet with equipment and backpack. Items are moved by drag & drop;
## drop on the eye for info, on the mouth to eat, on the trash to throw away, or on another
## character's portrait to hand it over.

## slot -> [rect, caption]
const BODY_SLOTS := {
	1: [Rect2(392, 128, 36, 36), "Head"],
	2: [Rect2(448, 164, 36, 36), "Neck"],
	3: [Rect2(392, 184, 36, 36), "Chest"],
	4: [Rect2(336, 184, 36, 36), "Arms"],
	5: [Rect2(392, 240, 36, 36), "Belt"],
	6: [Rect2(312, 262, 36, 36), "Right\nhand"],
	7: [Rect2(472, 262, 36, 36), "Left\nhand"],
	8: [Rect2(392, 304, 36, 36), "Legs"],
	9: [Rect2(392, 404, 36, 36), "Feet"],
	28: [Rect2(300, 318, 30, 30), "Ring"],
	29: [Rect2(490, 318, 30, 30), "Ring"],
	30: [Rect2(500, 120, 36, 36), "Quiver"],
}

var from_party := true
var list: Array
var index := 0
const STRIP := 6       # characters shown in the strip at the top (the whole party)
var strip_first := 0

var slots := {}
var stat_labels := {}
var ability_rows := {}   # key -> {name, pips, plus, hover}
var strip := []      # [{slot, portrait, name, bars}]
var name_label: Label
var cls_label: Label
var race_label: Label
var nature_label: Label
var log_label: Label
var spells_btn: Button
var back := "inn"         # the screen Leave returns to (args "back", "back_args")
var back_args := {}


func _ready() -> void:
	var args: Dictionary = get_meta("args", {})
	from_party = args.get("party", true)
	list = Game.party if from_party else Game.inn_roster()
	index = args.get("index", 0)
	strip_first = index if list.size() > STRIP else 0
	Ui.stone_background(self)

	back = args.get("back", "inn")
	back_args = args.get("back_args", {})
	Ui.btn(self, "Leave", Rect2(16, 20, 70, 30), _on_leave, {"inn": "Back to the inn", "dungeon": "Back to the mines", "tunnels": "Back to the tunnels", "village": "Back to Oggal", "city": "Back to Aubermont"}.get(back, "Back to the streets"))
	Ui.btn(self, "Quests", Rect2(16, 56, 70, 28), QuestLog.open, "The quest log: every quest and what was said (J)")
	# Character strip (ViewCha 110-118).
	for j in STRIP:
		var x := 96 + j * 81
		var n := Ui.label(self, "", Vector2(x, 12), 12, Ui.TEXT, 78)
		n.clip_text = true
		var s := Slot.make(self, Rect2(x, 32, 46, 46), j, "member", self)
		s.clicked.connect(_on_strip_click)
		var p := Portrait.new()
		s.add_child(p)
		Ui.place(p, Rect2(1, 1, 44, 44))
		var bars := StatusBars.new()
		add_child(bars)
		Ui.place(bars, Rect2(x + 49, 32, 28, 46))
		strip.append({"slot": s, "portrait": p, "name": n, "bars": bars})
	var prev := Ui.btn(self, "◀", Rect2(584, 18, 42, 28), _on_strip_scroll.bind(-1), "Previous character")
	var next := Ui.btn(self, "▶", Rect2(584, 50, 42, 28), _on_strip_scroll.bind(1), "Next character")
	if from_party:   # the spirit's own sheet, by its followers' (the scroll buttons are for the inn's list)
		SpiritSheet.emblem(self, Rect2(588, 26, 40, 40))
	prev.visible = list.size() > STRIP   # the whole party fits; only the inn's list scrolls
	next.visible = list.size() > STRIP

	# Abilities (0-10, shown as pips) with a button to raise each one, then the derived values.
	Ui.frame(self, Rect2(8, 92, 228, 378))
	for i in Game.ABILITIES.size():
		var k: String = Game.ABILITIES[i]
		var y := 98 + i * 20
		var hover := Control.new()
		hover.mouse_filter = Control.MOUSE_FILTER_PASS
		add_child(hover)
		Ui.place(hover, Rect2(14, y, 180, 20))
		var nl := Ui.label(self, Game.ABILITY_NAMES[k], Vector2(18, y + 1), 12, Ui.TEXT)
		var pips := _Pips.new()
		add_child(pips)
		Ui.place(pips, Rect2(122, y + 6, 70, 8))
		var plus := Ui.btn(self, "+", Rect2(200, y + 1, 26, 18), _on_raise.bind(k))
		plus.add_theme_font_size_override("font_size", 12)
		ability_rows[k] = {"name": nl, "pips": pips, "plus": plus, "hover": hover}
	var rows := [["Hits", "hits"], ["Health", "health"], ["Mana", "mana"], ["Encumbrance", "enc"],
		["Armour", "ac"], ["To Hit  R / L", "hit"], ["Damage  R / L", "dam"], ["Power", "power"],
		["Experience earned", "xp_total"], ["Unspent", "xp"], ["Silver", "silver"]]
	for i in rows.size():
		var y := 302 + i * 15.3
		Ui.label(self, rows[i][0], Vector2(18, y), 12, Ui.DIM)
		stat_labels[rows[i][1]] = Ui.label(self, "", Vector2(124, y), 13, Ui.GOLD, 104, HORIZONTAL_ALIGNMENT_RIGHT)

	name_label = Ui.title(self, "", Vector2(250, 88), 20)
	cls_label = Ui.label(self, "", Vector2(400, 94), 14, Ui.TEXT, 100)
	race_label = Ui.label(self, "", Vector2(500, 94), 14, Ui.TEXT, 80)
	nature_label = Ui.label(self, "", Vector2(250, 111), 11, Ui.DIM, 300)
	nature_label.clip_text = true
	nature_label.mouse_filter = Control.MOUSE_FILTER_PASS

	var body := _Body.new()
	add_child(body)
	Ui.place(body, Rect2(290, 120, 260, 340))
	for k in BODY_SLOTS:
		var s := Slot.make(self, BODY_SLOTS[k][0], k, "equip", self)
		s.draggable = true
		s.caption = BODY_SLOTS[k][1]
		s.hint = BODY_SLOTS[k][1].replace("\n", " ")
		slots[k] = s

	# Info / eat / trash (ViewCha 42, 43, 47).
	var eye := Slot.make(self, Rect2(246, 128, 40, 40), -1, "eye", self)
	eye.caption = "Info"
	eye.hint = "Drop an item here to examine it"
	var mouth := Slot.make(self, Rect2(246, 180, 40, 40), -2, "mouth", self)
	mouth.caption = "Eat"
	mouth.hint = "Drop food here to eat it"
	var trash := Slot.make(self, Rect2(246, 420, 40, 40), -4, "trash", self)
	trash.caption = "Trash"
	trash.hint = "Drop an item here to throw it away"
	trash.set_border(Color("#8a3020"))
	spells_btn = Ui.btn(self, "Spells", Rect2(242, 232, 50, 26), func(): SpellBook.open(viewed()),
		"The spell book: what this character can cast, and what they could learn")
	spells_btn.add_theme_font_size_override("font_size", 12)

	# Backpack (ViewCha 10-27).
	Ui.label(self, "Backpack", Vector2(556, 90), 13, Ui.GOLD)
	for i in 18:
		var k := Game.PACK_FIRST + i
		var s := Slot.make(self, Rect2(556 + (i % 2) * 38, 110 + (i / 2) * 38, 36, 36), k, "pack", self)
		s.draggable = true
		s.hint = "Backpack"
		slots[k] = s

	log_label = Ui.label(self, "Drag items to move them. + spends experience on an ability.", Vector2(244, 462), 11, Ui.DIM, 390)
	refresh()


func viewed() -> Dictionary:
	return list[index]


func refresh() -> void:
	var c := viewed()
	name_label.text = c.name
	cls_label.text = Game.CLASSES[c.cls]
	race_label.text = Game.RACES[c.race]
	var nat := Game.nature_of(c)
	nature_label.text = nat[0]
	nature_label.tooltip_text = Ui.tip(nat[0].trim_prefix("Nature: ") + "\n\n" + nat[1])
	for k in ability_rows:
		var row: Dictionary = ability_rows[k]
		var v := Game.ability(c, k)
		var fav := Game.is_favoured(c, k)
		var cost := Game.raise_cost(c, k)
		row.pips.value = v
		row.name.add_theme_color_override("font_color", Ui.GOLD if fav else Ui.TEXT)
		row.plus.disabled = cost < 0 or c.xp < cost
		var tip := "%s %d / %d%s\n%s" % [Game.ABILITY_NAMES[k], v, Game.MAX_ABILITY,
			" (favoured by the %s class)" % Game.CLASSES[c.cls] if fav else "", Game.ABILITY_INFO[k]]
		if cost >= 0:
			tip += "\nRaising it to %d costs %d experience." % [v + 1, cost]
		row.hover.tooltip_text = Ui.tip(tip)
		row.plus.tooltip_text = Ui.tip(tip)
	stat_labels["hits"].text = "%d / %d" % [c.hits, Game.full_hits(c)]
	if stat_labels.has("health"):
		stat_labels["health"].tooltip_text = "Out of Endurance: weakened, −1 on every check and to hit, until %s eats" % c.name.split(" ")[0] \
			if Game.weakened(c) else "Endurance: food. A day on the road uses %d; Sleep turns it into hits" % Game.TRAVEL_COST
		stat_labels["health"].mouse_filter = Control.MOUSE_FILTER_PASS
	stat_labels["hits"].tooltip_text = ""
	if c.get("wounded", false):
		stat_labels["hits"].text += "  wounded"
		stat_labels["hits"].tooltip_text = "Badly wounded: hits can't rise above %d (half) until %s has rested %d days at the inn" % [c.max_hits, c.name.split(" ")[0], Game.REST_DAYS]
		stat_labels["hits"].mouse_filter = Control.MOUSE_FILTER_PASS
	stat_labels["health"].text = "%d / %d" % [c.health, c.max_health]
	stat_labels["mana"].text = "%d / %d" % [c.magic, c.max_magic]
	spells_btn.visible = not Spells.book(c).is_empty()
	var enc := Game.encumbrance(c)
	stat_labels["enc"].text = "%d / %d" % [enc, c.max_encum]
	stat_labels["enc"].add_theme_color_override("font_color", Ui.RED if enc > c.max_encum else Ui.GOLD)
	stat_labels["ac"].text = str(Game.armor(c))
	stat_labels["hit"].text = "%d / %d" % [Game.to_hit(c, Game.SLOT_RHAND), Game.to_hit(c, Game.SLOT_LHAND)]
	stat_labels["dam"].text = "%s / %s" % [Game.damage_string(c, Game.SLOT_RHAND), Game.damage_string(c, Game.SLOT_LHAND)]
	var pl: Label = stat_labels["power"]
	var best := Game.best_fighting(c)
	pl.text = str(Game.power(c))
	pl.mouse_filter = Control.MOUSE_FILTER_PASS
	var other := Game.other_raises(c)
	pl.tooltip_text = ("How far %s has come: best fighting ability (%s %d) + Toughness %d + 1 for every 2 other raises bought (%d so far).\n"
		+ "Fights against monsters above this pay more experience, those below pay less, and three or more levels below pay nothing.") % [
		c.name.split(" ")[0], Game.ABILITY_NAMES[best], Game.ability(c, best), Game.ability(c, "toughness"), other]
	# Experience: earned in all, and what is left to spend on abilities (the + buttons; a gold star
	# on the portrait when it is enough for a raise).
	var tl: Label = stat_labels["xp_total"]
	tl.text = str(c.get("xp_total", c.xp))
	tl.mouse_filter = Control.MOUSE_FILTER_PASS
	tl.tooltip_text = "All the experience %s has earned, from fights and the story: %d spent on abilities, %d left to spend." % [
		c.name.split(" ")[0], int(c.get("xp_total", c.xp)) - c.xp, c.xp]
	var xl: Label = stat_labels["xp"]
	xl.text = str(c.xp)
	xl.mouse_filter = Control.MOUSE_FILTER_PASS
	xl.tooltip_text = "Experience left to spend on abilities with the + buttons.%s" % (
		" Enough for a raise: see the gold star on the portrait." if Game.can_raise(c) else "")
	stat_labels["silver"].text = str(c.silver)
	for l in [pl, tl, xl, stat_labels["hits"], stat_labels["health"]]:
		l.tooltip_text = Ui.tip(l.tooltip_text)
	for k in slots:
		slots[k].item_id = c.items[k]
		slots[k].count = Game.qty(c, k)
	# Strip of up to six characters, starting at strip_first, wrapping around.
	var n := list.size()
	for j in STRIP:
		var e: Dictionary = strip[j]
		var shown := j < n
		e.slot.visible = shown
		e.bars.visible = shown
		e.name.visible = shown
		if shown:
			var who: Dictionary = list[(strip_first + j) % n]
			e.name.text = who.name.split(" ")[0]
			e.name.tooltip_text = who.name
			e.portrait.index = who.icon
			e.portrait.highlight = (strip_first + j) % n == index
			e.portrait.star = Game.can_raise(who)
			e.bars.who = who
			e.name.add_theme_color_override("font_color", Ui.RED if (strip_first + j) % n == index else Ui.TEXT)


func _strip_char(j: int) -> int:
	return (strip_first + j) % list.size()


func _on_strip_click(s: Slot) -> void:
	index = _strip_char(s.slot_id)
	refresh()


func _on_strip_scroll(d: int) -> void:
	strip_first = posmod(strip_first + d, list.size())
	refresh()


func _on_raise(key: String) -> void:
	var c := viewed()
	var cost := Game.raise_cost(c, key)
	if Game.raise_ability(c, key):
		log_label.text = "%s spends %d experience: %s is now %d." % [c.name, cost, Game.ABILITY_NAMES[key], Game.ability(c, key)]
	refresh()


func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo) or Game.main.modal_open:
		return
	if e.keycode == KEY_J:
		QuestLog.open()
		get_viewport().set_input_as_handled()
	elif e.keycode == KEY_K:
		SpiritSheet.open()
		get_viewport().set_input_as_handled()
	elif e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_on_leave()


func _on_leave() -> void:
	Game.main.goto(back, back_args)


# ---------------------------------------------------------------- drag & drop

func can_drop(s: Slot, data: Dictionary) -> bool:
	if data.from != "equip" and data.from != "pack":
		return false
	var id: int = data.item
	match s.kind:
		"equip", "pack":
			if s.slot_id == data.src or not Game.fits(id, s.slot_id):
				return false
			# Onto an empty slot, onto a stack of the same thing in the pack (never in worn slots),
			# or onto something else, which then trades places with it (_swap_to).
			if s.item_id == 0 or (s.kind == "pack" and s.item_id == id and Game.stacks(id)):
				return true
			return s.item_id != id and _swap_to(s, data) >= 0
		"eye", "trash":
			return true
		"mouth":
			return Game.item(id).food
		"member":
			return s.slot_id < list.size() and _strip_char(s.slot_id) != index
	return false


func drop(s: Slot, data: Dictionary) -> void:
	var c := viewed()
	var id: int = data.item
	var src: int = data.src
	match s.kind:
		"equip", "pack":
			var n := Game.qty(c, src)
			if s.kind == "equip":
				n = 1   # a worn or held slot takes one off the stack
			if s.item_id == id:
				Game.take_from(c, src, n)
				c.counts[s.slot_id] = Game.qty(c, s.slot_id) + n
			elif s.item_id != 0:
				# A swap: what was there goes where this came from (or into the pack).
				var to := _swap_to(s, data)
				var old: int = s.item_id
				var m := Game.qty(c, s.slot_id)
				Game.take_from(c, src, n)
				Game.set_slot(c, s.slot_id, id, n)
				if to == src:
					Game.set_slot(c, src, old, m)
				else:
					Game.pack_add(c, old, m)
				log_label.text = "%s: %s and %s swapped." % [c.name, _named(id, n), _named(old, m)]
				refresh()
				return
			else:
				Game.take_from(c, src, n)
				Game.set_slot(c, s.slot_id, id, n)
			log_label.text = "%s: %s moved." % [c.name, _named(id, n)]
		"eye":
			await Game.main.show_item(id)
		"mouth":
			log_label.text = Game.eat(c, id)
			Game.take_from(c, src)
		"trash":
			var n := Game.qty(c, src)
			if Game.is_quest_item(id):
				log_label.text = "%s is a quest item (★): it can't be thrown away." % Game.item(id).name
			elif await Game.main.confirm("Do you really want to throw away %s?" % _named(id, n, true), "Throw away"):
				Game.take_from(c, src, n)
				log_label.text = "%s threw away %s." % [c.name, _named(id, n, true)]
		"member":
			var other: Dictionary = list[_strip_char(s.slot_id)]
			var n := Game.qty(c, src)
			var given := 0
			while given < n and Game.pack_add(other, id):
				given += 1
			Game.take_from(c, src, given)
			if given == 0:
				log_label.text = "%s has no room in the backpack." % other.name
			else:
				log_label.text = "%s gave %s to %s%s." % [c.name, _named(id, given, true), other.name,
					"" if given == n else " (no room for more)"]
	refresh()


## Where the thing in slot `s` goes when the dragged item is dropped on it: the slot the drag
## came from, if all of it is moved and the thing fits there; else a place in the pack (when only
## one is taken off a stack to be held or worn). -1: no swap.
func _swap_to(s: Slot, data: Dictionary) -> int:
	var c := viewed()
	var src: int = data.src
	var whole: bool = s.kind == "pack" or Game.qty(c, src) <= 1
	if whole:
		return src if Game.fits(s.item_id, src) else -1
	return Game.pack_slot_for(c, s.item_id)


## "the Bread" / "3 Bread", for the log.
func _named(id: int, n: int, article := false) -> String:
	var nm: String = Game.item(id).name
	if n > 1:
		return "%d %s" % [n, nm]
	return ("the " + nm) if article else nm


## Ten pips for an ability's value: filled up to the value, the rest hollow.
class _Pips:
	extends Control
	var value := 0:
		set(v):
			value = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for i in Game.MAX_ABILITY:
			var p := Vector2(3.5 + i * 7, 4)
			if i < value:
				draw_circle(p, 3, Ui.GOLD)
			else:
				draw_arc(p, 2.5, 0, TAU, 12, Color(0.66, 0.6, 0.47, 0.6), 1.0)


## Faint figure behind the equipment slots (stands in for the "Character Map" picture).
class _Body:
	extends Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var col := Color(0.85, 0.7, 0.45, 0.16)
		var o := Vector2(-290, -120)   # draw in screen coordinates
		draw_circle(Vector2(410, 146) + o, 24, col)
		var pts := PackedVector2Array([Vector2(372, 178), Vector2(448, 178), Vector2(440, 290), Vector2(380, 290)])
		for i in pts.size():
			pts[i] += o
		draw_colored_polygon(pts, col)
		draw_line(Vector2(376, 186) + o, Vector2(330, 280) + o, col, 14)
		draw_line(Vector2(444, 186) + o, Vector2(490, 280) + o, col, 14)
		draw_line(Vector2(395, 288) + o, Vector2(400, 420) + o, col, 16)
		draw_line(Vector2(425, 288) + o, Vector2(420, 420) + o, col, 16)
