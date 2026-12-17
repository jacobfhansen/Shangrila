class_name SpellBook
extends Control
## A character's spell book (Spells): every spell their class or race can learn, the ones known in
## gold ink with their cost and use, the rest faded with what they wait for (a Magic level, or
## study at an inn for a spell found). Spells for outside a fight are cast from here: a link by
## each, then whom it is for. A window over the screen, like the spirit's sheet; Close or Esc.

const GOLD_INK := "#e8c46a"
const FADED := "#a89878"
const LOCKED := "#9a9890"   # spells not open yet: greyed, but still easy to read
const WHEN := {"fight": "in a fight", "field": "outside a fight", "both": "in a fight or outside"}
const AIM := {"foe": "one foe", "group": "one group", "foes": "every foe", "ally": "one companion",
	"party": "the whole company", "self": "the caster"}

var who: Dictionary
var in_party := false
var text: RichTextLabel
var mana_label: Label


## Opens the book of `c` over the current screen. Casting is only offered to someone in the party.
static func open(c: Dictionary) -> void:
	if Game.main.modal_open:
		return
	var w := SpellBook.new()
	w.who = c
	w.in_party = Game.party.any(func(p): return is_same(p, c))
	Ui.place(w, Rect2(0, 0, 640, 480))
	Game.main.add_child(w)


func _ready() -> void:
	Game.main.modal_open = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	Ui.place(dim, Rect2(0, 0, 640, 480))
	Ui.frame(self, Rect2(40, 14, 560, 452), Color("#1a120a"), Color("#a07a40"), 2)
	Ui.title(self, "%s's spells" % who.name.split(" ")[0], Vector2(56, 20), 22)
	mana_label = Ui.label(self, "", Vector2(250, 30), 12, Ui.DIM, 260)
	Ui.btn(self, "Close", Rect2(504, 24, 82, 28), close, "Close the spell book (Esc)")
	Ui.frame(self, Rect2(50, 60, 540, 396))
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
	text.add_theme_constant_override("paragraph_separation", 4)
	text.meta_underlined = false
	text.meta_clicked.connect(_on_meta)
	Ui.place(text, Rect2(60, 68, 522, 380))
	add_child(text)
	refresh()


func refresh() -> void:
	mana_label.text = "%s %s · Magic %d · Mana %d / %d" % [Game.RACES[who.race], Game.CLASSES[who.cls],
		Game.ability(who, "magic"), who.magic, who.max_magic]
	var out: Array = []
	var book := Spells.book(who)
	if book.is_empty():
		out.append("[color=%s][i]%s knows no magic: neither the %s class nor the %s have spells of their own. Some spells are found while exploring, and a few of those are for one race only.[/i][/color]" % [
			FADED, who.name.split(" ")[0], Game.CLASSES[who.cls], Game.RACES[who.race] + ("" if Game.RACES[who.race].ends_with("s") else "s")])
	for sp in book:
		out.append("")
		var ink: String = GOLD_INK if sp.known else LOCKED
		var head := "[b][color=%s]%s[/color][/b]" % [ink, sp.name]
		var meta := "  [color=%s]Magic %d · %d mana · %s, on %s[/color]" % [FADED if sp.known else LOCKED, sp.lvl, sp.cost, WHEN[sp.when], AIM[sp.target]]
		if sp.known and sp.when != "fight" and in_party:
			meta += "   [url=cast:%s][color=#f0d890][ Cast ][/color][/url]" % sp.id
		out.append(head + meta)
		out.append(sp.desc if sp.known else "[color=%s]%s[/color]" % [LOCKED, sp.desc])
		if sp.has("where"):
			out.append("[color=%s][i]Found: %s[/i][/color]" % [FADED if sp.known else LOCKED, sp.where])
		if not sp.known:
			out.append("[color=%s][i]Not yet: %s.[/i][/color]" % [LOCKED, sp.why])
	if not book.is_empty():
		out.append("")
		out.append("[color=%s][i]New spells open as Magic rises. Others are found while exploring (carvings, teachers, old books), and must then be studied: leave the caster at an inn for some days.[/i][/color]" % FADED)
	text.text = "\n".join(out)


func _on_meta(meta: Variant) -> void:
	var m := str(meta)
	if not m.begins_with("cast:"):
		return
	var id := m.substr(5)
	var sp := Spells.get_spell(id)
	if who.magic < int(sp.cost):
		await _say("%s hasn't the mana for %s: %d needed, %d left. Sleep or rest to get it back." % [who.name.split(" ")[0], sp.name, sp.cost, who.magic])
		return
	var t := -1
	if sp.target == "ally" or sp.target == "self":
		var may := Spells.field_targets(id, Game.party)
		if sp.target == "self":
			may = [Game.party.find(who)]
		if may.is_empty():
			await _say({"knit_wound": "Nobody in the company is badly wounded.", "glamour": "Everyone already has a Glamour on them."}.get(id, "Nobody needs healing."))
			return
		if may.size() == 1:
			t = may[0]
		else:
			var pick: int = await Game.main.choose("Cast %s on whom?" % sp.name, may.map(func(j): return Game.party[j].name))
			Game.main.modal_open = true
			if pick < 0:
				return
			t = may[pick]
	elif Spells.field_targets(id, Game.party).is_empty():
		await _say("Nobody needs healing.")
		return
	await _say(Spells.cast_field(who, id, t))
	refresh()


func _say(t: String) -> void:
	await Game.main.message(t)
	Game.main.modal_open = true   # the book is still open


func close() -> void:
	Game.main.modal_open = false
	queue_free()
	if Game.main.current and Game.main.current.has_method("refresh"):
		Game.main.current.refresh()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close()
