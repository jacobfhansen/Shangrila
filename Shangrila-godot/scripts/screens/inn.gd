extends Control
## AssmParty - the inn where the party is assembled: Lehan's inn, or the Lamplighter in Aubermont
## (by Game.location). Each inn has its own list of followers waiting there (Game.inn_roster).

const ROWS := 10

var scroll := 0
var chosen := -1      # index into list (this inn's followers)
var list: Array = []  # Game.inn_roster(): the followers waiting at this inn
var member := -1      # index into Game.party

var member_boxes := []   # [{btn, portrait, name, cls, bars}]
var roster_rows := []    # [{btn, name, cls}]
var gold_label: Label
var cmd := {}


## Each inn: its title, where it is, its picture, a night's price, and where leaving goes.
const INNS := {
	"lehan": {"title": "The Inn", "image": "paper_inn_lehan"},
	"aubermont": {"title": "The Lamplighter", "sub": "in Aubermont, by the river gate", "image": "paper_inn_lamplighter",
		"night": AubermontData.INN_NIGHT, "leave": ["city", {"district": "gate", "at": "inn"}]},
	"docks": {"title": "The Gull and Anchor", "sub": "on Aubermont's docks", "image": "paper_inn_tavern",
		"night": AubermontData.TAVERN_NIGHT, "leave": ["city", {"district": "docks", "at": "tavern"}]},
}


func _aubermont() -> bool:
	return Game.inn_here() != "lehan"


func _inn() -> Dictionary:
	return INNS[Game.inn_here()]


func _night() -> int:
	return _inn().get("night", Game.INN_NIGHT)


func _ready() -> void:
	list = Game.inn_roster()
	Ui.stone_background(self)
	Ui.btn(self, "Leave Inn", Rect2(20, 20, 206, 28), _on_leave, "Back out into the town")
	Ui.btn(self, "Save", Rect2(20, 54, 66, 28), _on_save, "Save the game")
	Ui.btn(self, "Load", Rect2(90, 54, 66, 28), Game.main.load_menu, "Load a saved game (what isn't saved is lost)")
	Ui.btn(self, "Quit", Rect2(160, 54, 66, 28), _on_quit, "Back to the main menu")
	cmd.food = Ui.btn(self, "Provisions", Rect2(126, 88, 100, 28), _on_food,
		"Bread and dried fish for the road: eaten by themselves on long trips")
	cmd.rest = Ui.btn(self, "Rest a night", Rect2(20, 88, 100, 28), _on_rest,
		"A night at the inn: hits and mana back (not past a bad wound). %d silver a head; a day passes" % _night())

	Ui.title(self, _inn().title, Vector2(250, 28 if _aubermont() else 26), 22 if Game.inn_here() == "docks" else (24 if _aubermont() else 30))
	Ui.label(self, _inn().get("sub", "of " + Game.city.name), Vector2(254, 64), 14, Ui.DIM)
	gold_label = Ui.label(self, "", Vector2(250, 92), 12, Ui.TEXT)
	Ui.frame(self, Rect2(464, 34, 148, 121), Color(0, 0, 0, 0.6), Color("#a07a40"), 2)
	# The inn's own room, with the fire going (tools/make_textures.py inn_interiors; FIRE_BOX halved).
	Ui.image(self, _inn().image, Rect2(468, 38, 140, 113))
	var fire := _Fire.new()
	add_child(fire)
	Ui.place(fire, Rect2(468, 38, 140, 113))

	# Party, two columns of three (AssmParty 35-55).
	Ui.frame(self, Rect2(14, 128, 330, 340))
	Ui.label(self, "Party", Vector2(24, 132), 15, Ui.GOLD)
	for i in Game.MAX_PARTY:
		var x := 26 + (i % 2) * 160
		var y := 158 + (i / 2) * 102
		var name_l := Ui.label(self, "", Vector2(x, y), 13, Ui.TEXT, 150)
		var cls_l := Ui.label(self, "", Vector2(x, y + 74), 11, Ui.DIM, 150)
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		add_child(b)
		Ui.place(b, Rect2(x, y + 20, 52, 52))
		b.pressed.connect(_on_member.bind(i))
		var p := Portrait.new()
		b.add_child(p)
		Ui.place(p, Rect2(2, 2, 48, 48))
		var bars := StatusBars.new()
		add_child(bars)
		Ui.place(bars, Rect2(x + 60, y + 20, 66, 52))
		member_boxes.append({"btn": b, "portrait": p, "name": name_l, "cls": cls_l, "bars": bars})

	# Command column.
	cmd.up = Ui.btn(self, "Up", Rect2(354, 160, 76, 30), _on_scroll.bind(-1), "Scroll the list up")
	cmd.down = Ui.btn(self, "Down", Rect2(354, 196, 76, 30), _on_scroll.bind(1), "Scroll the list down")
	cmd.muster = Ui.btn(self, "Muster", Rect2(354, 250, 76, 30), _on_muster, "Add the chosen character to the party")
	cmd.dismiss = Ui.btn(self, "Dismiss", Rect2(354, 286, 76, 30), _on_dismiss, "Send the chosen party member back to the inn")
	cmd.info = Ui.btn(self, "Info", Rect2(354, 340, 76, 30), _on_info, "View character and inventory")
	cmd.kill = Ui.btn(self, "Kill", Rect2(354, 394, 76, 30), _on_kill, "Delete the chosen character")

	# Roster list (AssmParty 14-33).
	Ui.frame(self, Rect2(440, 164, 190, 304))
	Ui.label(self, "Characters", Vector2(450, 168), 15, Ui.GOLD)
	for r in ROWS:
		var y := 192 + r * 27
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		add_child(b)
		Ui.place(b, Rect2(446, y, 178, 25))
		b.pressed.connect(_on_row.bind(r))
		var n := Ui.label(b, "", Vector2(4, 3), 13, Ui.TEXT, 96)
		var c := Ui.label(b, "", Vector2(104, 4), 11, Ui.DIM, 72)
		roster_rows.append({"btn": b, "name": n, "cls": c})
	refresh()
	Game.reach_checkpoint("city" if _aubermont() else "inn")
	if get_meta("args", {}).get("split", false):
		_split_notice.call_deferred()


func _split_notice() -> void:
	await Game.main.message("The company has split up. Your old companions are here at the inn.\n\nThey won't come without a job. Find work first (the market square is where news is cried), then choose one here and press Muster to talk them round.")


func refresh() -> void:
	list = Game.inn_roster()
	scroll = clampi(scroll, 0, maxi(0, list.size() - ROWS))
	if chosen >= list.size():
		chosen = -1
	if member >= Game.party.size():
		member = -1
	for i in Game.MAX_PARTY:
		var mb: Dictionary = member_boxes[i]
		var has := i < Game.party.size()
		mb.btn.visible = has
		mb.bars.visible = has
		if has:
			var c: Dictionary = Game.party[i]
			mb.name.text = c.name
			mb.cls.text = "%s %s" % [Game.RACES[c.race], Game.CLASSES[c.cls]]
			if c.get("wounded", false):
				mb.cls.text = "Badly wounded"
			mb.portrait.index = c.icon
			mb.portrait.highlight = i == member
			mb.portrait.star = Game.can_raise(c)
			mb.bars.who = c
		else:
			mb.name.text = "- empty -"
			mb.cls.text = ""
		mb.name.add_theme_color_override("font_color", Ui.RED if i == member else (Ui.TEXT if has else Ui.DIM))
	for r in ROWS:
		var row: Dictionary = roster_rows[r]
		var idx := scroll + r
		if idx < list.size():
			var c: Dictionary = list[idx]
			row.name.text = c.name
			row.cls.text = Game.CLASSES[c.cls]
			if Game.is_resting(c):
				row.cls.text = ("Studying, %d d" if c.get("study", "") != "" else "Resting, %d d") % Game.rest_left(c)
			row.btn.disabled = false
		else:
			row.name.text = "<empty>"
			row.cls.text = ""
			row.btn.disabled = true
		var col := Ui.RED if idx == chosen else Ui.TEXT
		row.name.add_theme_color_override("font_color", col if idx < list.size() else Ui.DIM)
		row.cls.add_theme_color_override("font_color", col if idx == chosen else Ui.DIM)
	cmd.up.disabled = scroll == 0
	cmd.down.disabled = scroll >= list.size() - ROWS
	cmd.muster.disabled = chosen < 0 or Game.party.size() >= Game.MAX_PARTY
	cmd.dismiss.disabled = member < 0 or Game.roster.size() >= Game.MAX_ROSTER
	cmd.info.disabled = chosen < 0 and member < 0
	cmd.kill.disabled = chosen < 0
	cmd.rest.disabled = Game.party.is_empty()
	cmd.food.disabled = Game.party.is_empty()
	gold_label.text = "Party purse: %s     Day %d" % [Game.money_string(Game.party_silver()), Game.day]


func _on_member(i: int) -> void:
	chosen = -1
	member = -1 if member == i else i
	refresh()


func _on_row(r: int) -> void:
	member = -1
	var idx := scroll + r
	chosen = -1 if chosen == idx else idx
	refresh()


func _on_scroll(d: int) -> void:
	scroll += d
	refresh()


func _on_muster() -> void:
	var c: Dictionary = list[chosen]
	if Game.is_resting(c):
		var n := Game.rest_left(c)
		var doing := "Studying %s" % Spells.LIST[c.study].name if c.get("study", "") != "" else "Resting"
		await Game.main.message("%s: \"Not yet. %s more day%s.\"\n\n(%s at the inn. Rest a night, or come back later: days pass on the road and when you sleep.)" % [
			c.name.split(" ")[0], ["", "One", "Two", "Three"][mini(n, 3)] if n <= 3 else str(n), "" if n == 1 else "s", doing])
		return
	if c.get("rejoin", "") != "":
		if not await _rejoin_talk(c):
			refresh()
			return
		for k in ["rejoin", "grudge", "owed", "fee"]:
			c.erase(k)
	c.erase("inn")
	Game.party.append(c)
	Game.roster.erase(c)
	chosen = -1
	refresh()


## A companion who left after the split must be talked round before they join again.
## Plays a short conversation over the inn; returns true if they agree.
func _rejoin_talk(c: Dictionary) -> bool:
	var key := ""
	for k in PrologueData.ORDER:
		if PrologueData.CAST[k].name == c.name:
			key = k
	var host: String = Game.story.get("host", "")
	var recruit: bool = c.has("recruit")
	if key == "" and not recruit:
		return true
	if not recruit and not LehanData.has_job():
		await Game.main.message("%s: \"%s\"\n\n%s" % [c.name.split(" ")[0], LehanData.no_job_line(key, c, host), LehanData.NO_JOB_HINT])
		return false
	var ov := ColorRect.new()
	ov.color = Color(0, 0, 0, 0.6)
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov)
	Ui.place(ov, Rect2(0, 0, 640, 480))
	Ui.frame(ov, Rect2(10, 110, 620, 280), Color("#1a120a"), Color("#a07a40"), 2)
	Ui.label(ov, "Talking to " + c.name, Vector2(20, 86), 15, Ui.GOLD)
	var box := DialogueBox.new()
	box.cast = PrologueData.company_cast()
	box.cast.merge(LehanQuests.cast())
	box.host = host
	Ui.place(box, Rect2(20, 120, 600, 260))   # sized before _ready builds it
	ov.add_child(box)
	var result := {"join": false}
	box.effect.connect(func(fx: String):
		if fx == "join":
			result.join = true
		elif fx.begins_with("pay:"):
			Game.pay(int(fx.substr(4)))
			refresh())
	box.play(LehanQuests.muster_talk(c, Game.party_silver()) if recruit
		else LehanData.rejoin_talk(key, c, host, Game.party_silver()))
	await box.finished
	var label := "%s joins the party" % c.name.split(" ")[0] if result.join else "Maybe later"
	box.show_buttons([[label, func(): box.finished.emit()]])
	await box.finished
	ov.queue_free()
	return result.join


func _on_dismiss() -> void:
	var c: Dictionary = Game.party[member]
	var first: String = c.name.split(" ")[0]
	# Leaving someone here: just leaving them, or to rest a bad wound, or to study a found spell
	# (Spells: some days at the inn, like resting; a wound heals meanwhile too).
	var plans := []   # [label, days, spell id or ""]
	if c.get("wounded", false):
		plans.append(["Rest, %d days" % Game.REST_DAYS, Game.REST_DAYS, ""])
	for sp in Spells.studyable(c):
		var d := Spells.study_left(c, sp.id)
		plans.append(["Study %s, %d days" % [sp.name, d], d, sp.id])
	var plan := []
	if not plans.is_empty():
		var opts: Array = plans.map(func(p): return p[0])
		opts.append("Just leave %s here" % first)
		var q := ("%s is badly wounded and needs rest. Leave them here to... (%d silver a day)" if c.get("wounded", false) \
			else "Leave %s here to... (%d silver a day)") % [first, Game.REST_PRICE]
		var pick: int = await Game.main.choose(q, opts)
		if pick < 0:
			return
		if pick < plans.size():
			plan = plans[pick]
			var price: int = plan[1] * Game.REST_PRICE
			if Game.party_silver() < price:
				await Game.main.message("That costs %d silver (%d a day), and the purse can't cover it." % [price, Game.REST_PRICE])
				return
	if not Game.hand_over_quest_items(c):
		await Game.main.message("%s carries a quest item (★), and nobody else in the party could take it.\n\nMuster someone first." % Game.party[member].name)
		return
	Game.party.remove_at(member)
	if not plan.is_empty():
		# Paid from their own purse first, then the others'.
		var price: int = plan[1] * Game.REST_PRICE
		var own := mini(c.silver, price)
		c.silver -= own
		Game.pay(price - own)
		if plan[2] == "":
			Game.start_rest(c)
		else:
			Game.start_study(c, plan[2])
	c["inn"] = Game.inn_here()
	Game.roster.append(c)
	member = -1
	refresh()


## Provisions for the road: bread and dried fish, one or five at a time, until Cancel.
func _on_food() -> void:
	var opts := []
	var buys := []
	for id in Game.FOOD_PRICES:
		var p: int = Game.FOOD_PRICES[id]
		var nm: String = Game.item(id).name
		opts.append("%s, %d silver" % [nm, p])
		buys.append([id, 1])
		opts.append("5 %s, %d silver" % [nm, p * 5])
		buys.append([id, 5])
	while true:
		var food := Game.food_days()
		var pick: int = await Game.main.choose("Food in the packs: %s. Purse: %d silver." % [
			"%d day%s" % [roundi(food), "" if roundi(food) == 1 else "s"] if food >= 0.5 else "none", Game.party_silver()], opts)
		if pick < 0:
			break
		var id: int = buys[pick][0]
		var n: int = buys[pick][1]
		var price: int = Game.FOOD_PRICES[id] * n
		var copies: Array = Game.party.duplicate(true)
		var fits := true
		for k in n:
			if Game.party_add(id, copies).is_empty():
				fits = false
		if not fits:
			await Game.main.message("The packs are too full for that.")
		elif not Game.pay(price):
			await Game.main.message("The purse can't cover that.")
		else:
			for k in n:
				Game.party_add(id)
		refresh()


## A night at the inn for the party: hits and mana back (up to the limit of a bad wound), a day
## passes, and anyone resting here may be fit again.
func _on_rest() -> void:
	var price := _night() * Game.party.size()
	if not Game.pay(price):
		await Game.main.message("A night costs %d silver for the party, and the purse can't cover it." % price)
		return
	for c in Game.party:
		c.hits = c.max_hits
		c.magic = c.max_magic
	var lines := ["The party sleeps under a roof for once. (%d silver)" % price]
	for c in Game.party:
		var l := Game.study_night(c)
		if l != "":
			lines.append(l)
	lines.append_array(Game.pass_days(1))
	if Game.party.any(func(c): return c.get("wounded", false)):
		lines.append("A bad wound needs days of proper rest: leave the wounded here (Dismiss).")
	refresh()
	await Game.main.message("\n".join(lines))


func _on_info() -> void:
	if member >= 0:
		Game.main.goto("view", {"party": true, "index": member})
	elif chosen >= 0:
		Game.main.goto("view", {"party": false, "index": chosen})   # view lists this inn's followers


func _on_kill() -> void:
	var c: Dictionary = list[chosen]
	if await Game.main.confirm("Do you really want to kill %s?\nThis cannot be undone." % c.name, "Kill"):
		Game.roster.erase(c)
		chosen = -1
		refresh()


func _on_leave() -> void:
	if _aubermont():
		Game.main.goto(_inn().leave[0], _inn().leave[1])
	else:
		Game.main.goto("streets", {"at": "inn"})


func _on_save() -> void:
	await Game.main.save_menu("inn")


func _on_quit() -> void:
	if await Game.main.confirm("Do you really want to quit to the main menu?\nUnsaved progress will be lost."):
		Game.main.goto("title")


## Flames in the hearth of the inn picture, and the firelight flickering over the room.
class _Fire:
	extends Control
	const BOX := Rect2(17, 60, 31, 24)   # the hearth opening, in the 140x113 picture
	var t := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var base := BOX.position.y + BOX.size.y - 4
		for i in 5:
			var x := BOX.position.x + 4 + i * (BOX.size.x - 8) / 4.0
			var ht := 9.0 + 5.0 * sin(t * (7.0 + i) + i * 1.7) + 3.0 * sin(t * 13.0 + i)
			var w := 3.4 + 0.8 * sin(t * 5.0 + i)
			var sway := 1.5 * sin(t * 6.0 + i * 2.0)
			var outer := PackedVector2Array([Vector2(x - w, base), Vector2(x + sway, base - ht), Vector2(x + w, base)])
			draw_colored_polygon(outer, Color(1.0, 0.45, 0.1, 0.9))
			var inner := PackedVector2Array([Vector2(x - w * 0.5, base), Vector2(x + sway * 0.7, base - ht * 0.6), Vector2(x + w * 0.5, base)])
			draw_colored_polygon(inner, Color(1.0, 0.85, 0.35, 0.95))
		draw_rect(Rect2(BOX.position.x + 2, base - 1, BOX.size.x - 4, 3), Color(1.0, 0.5, 0.15, 0.8))
		var flick := 0.05 + 0.035 * sin(t * 9.0) + 0.02 * sin(t * 23.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.55, 0.2, flick))
