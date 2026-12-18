class_name BattleStage
extends Control
## A fight shown on a little paper stage instead of in panels: the party stands on the left,
## the monsters on the right, every one a cut-out on a coloured paper ring (blue for the party,
## red for the monsters, gold for the spirit's host) with small bars over their heads. Each
## action is played out from Combat.events: the fighter steps in and strikes, or looses an
## arrow or a spell, the one struck jolts, and the damage floats up off them. Those who fall
## tip over and lie there; those who run or are lured away fade.
##
## Call setup() once, then show_orders() before a round and play() after each Combat.act().
## In the mines the player gives the orders: `current` marks whose turn it is, and with
## `targeting` set the monsters ("enemy") or the companions ("ally") can be clicked.

signal picked_group(gi: int)
signal picked_ally(i: int)
signal clicked             # anywhere, when not choosing a target (hurry the round along)

const PARTY_RING := Color("#3a78c8")
const FOE_RING := Color("#c04428")
const HOST_RING := Color("#e0b040")
const STEP := 0.62   # seconds one action takes to play (before slowing, see _slow)
const SETTINGS := "user://settings.cfg"
## False under the dev tour: the speed is the default and the player's settings are left alone.
static var keep_settings := true

## The fight speed the player picked with the slip on the stage: ×1 (slow enough to follow who
## does what) or ×2. Kept between games in SETTINGS.
static var fast_speed := false
static var _speed_loaded := false

## How a fighter stands on the stage, mirrored from MonsterArt.STANCE but less extreme: a rat is
## small, but must still be seen.
const STAGE_STANCE := {"rat": {"scale": 0.62, "foot": 19}, "wolf": {"scale": 0.8, "foot": 28}, "bat": {"scale": 0.6, "foot": 0, "lift": 26}}

var combat: Combat
var host_index := -1
var ground := "road"    # "road", "tunnel", "temple" or "drains": what the stage is cut from
var pace := 1.0         # 1 plays each action out; less hurries it (0: as fast as it goes)
var current := -1       # the party member being given orders (-1: nobody)
var targeting := ""     # "", "enemy" or "ally"
var filter := Callable()   # gi -> bool or i -> bool: who may be picked
var _hover: Fighter = null
var _look: Fighter = null   # the figure under the mouse: its info card is drawn beside it

var fighters: Array = []         # [Fighter]
var _by_party := {}              # party index -> Fighter
var _by_monster := {}            # "g:k" -> Fighter
var floaters: Array = []         # [{at, text, col, t, size}]
var shots: Array = []            # [{from, to, t, len, col, kind}]
var mourn := {}                  # a companion has died: {f, text, t, len}, the stage dims round them
var orders := {}                 # party index -> order (for the icons over their heads)
## The party as it stood when the fight began (party index -> character). The dead are buried
## (Game.bury) as the fight ends, while the stage still shows; this keeps them on it till then.
var party: Array = []
var _rocks: Array = []           # [[centre, radius, seed]] round the edges


class Fighter extends RefCounted:
	var side := "p"
	var i := -1           # party index
	var g := -1           # group, member
	var k := -1
	var tex: Texture2D
	var home := Vector2.ZERO   # where the feet stand
	var box := 56.0            # drawn height
	var foot := 30.0           # monster drawing: units below its centre that touch the floor
	var lift := 0.0
	var off := Vector2.ZERO    # stepping in, jolting
	var flash := 0.0           # red after a blow, green after a heal
	var flash_col := Color.WHITE
	var tilt := 0.0            # 0 standing, 1 lying
	var fade := 1.0
	var acting := false
	var phase := 0.0           # for the idle sway


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	tooltip_text = " "   # so Godot asks _get_tooltip (the speed slip's)
	mouse_exited.connect(func() -> void:
		_look = null
		queue_redraw())
	clip_contents = true


func setup(c: Combat, host := -1) -> void:
	combat = c
	host_index = host
	party = Game.party.duplicate()
	for ch in get_children():   # the last fight's figures
		if ch is SubViewport:
			ch.queue_free()
	floaters.clear()
	shots.clear()
	mourn = {}
	orders = {}
	current = -1
	targeting = ""
	_hover = null
	_look = null
	fighters.clear()
	_by_party.clear()
	_by_monster.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	# The party, in two staggered files on the left; the first three are the front rank.
	var n := party.size()
	for i in n:
		var c0: Dictionary = party[i]
		var f := Fighter.new()
		f.side = "p"
		f.i = i
		f.tex = _figure_tex(c0)
		var front := i < 3
		var row := i % 3
		var rows := mini(3, n - (0 if front else 3))
		var zig := 0.07 if row == 1 else 0.0   # the middle one a step aside, so no head hides another
		f.home = _spot((0.34 if front else 0.14) + zig, _row_depth(row, rows) + (0.0 if front else 0.06))
		f.box = 62.0 * _depth_scale(f.home.y)
		f.phase = rng.randf() * TAU
		fighters.append(f)
		_by_party[i] = f
	# The monsters: each group a file of its own, the first group nearest the party.
	var gs := combat.groups.size()
	for gi in gs:
		var g: Dictionary = combat.groups[gi]
		var def: Dictionary = g.def
		var tex := MonsterArt.texture_for(self, _cutout_def(def))
		var st: Dictionary = STAGE_STANCE.get(def.shape, {})
		var ms: Array = g.members
		var x := 0.6 + (0.27 * gi / (gs - 1.0) if gs > 1 else 0.08)
		for k in ms.size():
			var f := Fighter.new()
			f.side = "m"
			f.g = gi
			f.k = k
			f.tex = tex
			var d := _row_depth(k, ms.size())
			var jitter := Vector2(rng.randf_range(-0.02, 0.02) + (0.06 if k % 2 else 0.0), 0)
			f.home = _spot(x + jitter.x, d)
			var sc := _depth_scale(f.home.y)
			f.box = 62.0 * float(def.get("size", 1.0)) * float(st.get("scale", 1.0)) * sc
			f.foot = float(st.get("foot", 30))
			f.lift = float(st.get("lift", 0)) * sc
			f.phase = rng.randf() * TAU
			fighters.append(f)
			_by_monster["%d:%d" % [gi, k]] = f
	_rocks.clear()
	for k in 9:
		var left := k % 2 == 0
		_rocks.append([Vector2(rng.randf_range(0.0, 0.08) if left else rng.randf_range(0.92, 1.0),
			rng.randf_range(0.42, 1.0)), rng.randf_range(10, 22), rng.randi()])
	sync(true)


## The drawing a monster stands on the stage as. The Renegade's drawing is a square painting,
## so on the stage it is a hooded figure like the brigands, in its red.
static func _cutout_def(def: Dictionary) -> Dictionary:
	if def.shape == "enemy":
		var d := def.duplicate()
		d.shape = "brigand"
		return d
	return def


## A party member's paper figure: the pre-made cast and recruits by their look, anyone else by
## their race and portrait colours.
func _figure_tex(c: Dictionary) -> Texture2D:
	var icon: int = c.get("icon", 0)
	var who: Dictionary = LehanQuests.look_for_icon(icon)
	var k := icon - Game.PORTRAIT_CAST
	if who.is_empty() and k >= 0 and k < PrologueData.ORDER.size():
		who = PrologueData.CAST[PrologueData.ORDER[k]]
	if not who.is_empty():
		return FigureArt.texture_for(self, who.race, who.look)
	var look := {"skin": Portrait.SKIN[icon % Portrait.SKIN.size()].to_html(false),
		"hair": Portrait.HAIR[(icon / 2) % Portrait.HAIR.size()].to_html(false),
		"cloth": Portrait.CLOTH[(icon / 3) % Portrait.CLOTH.size()].to_html(false)}
	return FigureArt.texture_for(self, Game.RACES[clampi(int(c.get("race", 0)), 0, 3)], look)


# ---------------------------------------------------------------- the stage's shape

func _floor_top() -> float:
	return size.y * 0.3


## Depth 0 is the back of the floor, 1 the front edge.
func _spot(x: float, depth: float) -> Vector2:
	var y := lerpf(_floor_top() + 34, size.y - 30, clampf(depth, 0.0, 1.0))
	return Vector2(size.x * x, y)


func _row_depth(row: int, rows: int) -> float:
	if rows <= 1:
		return 0.55
	return lerpf(0.12, 0.92, float(row) / (rows - 1))


func _depth_scale(y: float) -> float:
	return lerpf(0.82, 1.08, inverse_lerp(_floor_top(), size.y, y))


# ---------------------------------------------------------------- following the fight

## The icons over the party's heads: what each means to do this round.
func show_orders(o: Dictionary) -> void:
	orders = o


## Brings standing / lying / gone in line with the fight (after each action and each round).
func sync(now := false) -> void:
	if combat == null:
		return
	for f: Fighter in fighters:
		var down := false
		var away := false
		if f.side == "p":
			var c: Dictionary = party[f.i]
			down = c.hits <= 0 or combat.dead.has(f.i)
			away = combat.gone.has(f.i)
		else:
			down = combat.groups[f.g].members[f.k].hp <= 0
		var tilt := 1.0 if down else 0.0
		var fade := 0.18 if away else (0.55 if down else 1.0)
		if f.side == "p" and combat.hidden.has(f.i) and not down:
			fade = 0.4
		if now:
			f.tilt = tilt
			f.fade = fade
		else:
			if f.tilt != tilt:
				create_tween().tween_property(f, "tilt", tilt, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if f.fade != fade:
				create_tween().tween_property(f, "fade", fade, 0.4)


func _ref(r: Dictionary) -> Fighter:
	if r.is_empty():
		return null
	if r.side == "p":
		return _by_party.get(r.i)
	if r.get("k", -1) < 0:
		# A whole group: the first of it still standing (or its first).
		var first: Fighter = null
		for f: Fighter in fighters:
			if f.side == "m" and f.g == r.g:
				if first == null:
					first = f
				if combat.groups[f.g].members[f.k].hp > 0:
					return f
		return first
	return _by_monster.get("%d:%d" % [r.g, r.k])


## Plays the last action (Combat.events). Awaitable: returns when it has been shown.
func play(events: Array) -> void:
	if events.is_empty():
		sync()
		await _wait(STEP * 0.5)
		return
	var by: Fighter = _ref(events[0].by)
	if by:
		by.acting = true
	for e in events:
		var on: Fighter = _ref(e.get("on", {}))
		match e.type:
			"hit", "miss":
				var ranged: bool = e.get("ranged", false)
				if by and on and by != on:
					if ranged:
						_hop(by)
						_shoot(by, on, Color("#e8dcc0"), "arrow")
						await _wait(0.22)
					else:
						await _lunge(by, on)
				_impact(on, e)
			"spell":
				if by:
					_hop(by)
				var col := _spell_col(e.spell)
				if by and on and on != by:
					_shoot(by, on, col, "spark")
					await _wait(0.24 if not e.has("buff") else 0.12)
				if e.has("n"):   # a sleep or a song over a whole group
					for f: Fighter in _group_of(on):
						if combat.groups[f.g].members[f.k].sleep > 0:
							_float(f, "zzz" if e.spell.contains("Slumber") else "~", col.lightened(0.3))
					if e.get("fail", false) and on:
						_float(on, "resisted", Color("#d8d0c0"))
				elif e.has("buff"):
					if on:
						on.flash = 1.0
						on.flash_col = col
						_float(on, e.buff, col.lightened(0.25), 11)
				elif e.get("fail", false):
					if by:
						_float(by, "nothing here", Color("#d8d0c0"), 11)
				elif e.has("heal"):
					if on:
						on.flash = 1.0
						on.flash_col = Color("#60e080")
						_float(on, "+%d" % e.heal, Color("#80f090"), 15)
				else:
					_impact(on, {"type": "hit", "dmg": e.get("dmg", 0), "kill": e.get("kill", false)})
			"turn":
				if by:
					_hop(by)
				_float(by, "turns the dead" if e.n > 0 else "calls on the gods", Color("#fff0b0"), 11)
				await _wait(0.2)
				if e.n == 0 and on:
					_float(on, "unmoved", Color("#d8d0c0"))
			"lure":
				if on:
					_float(on, "follows the light", Color("#c8f0d0"), 11)
			"self":
				var words := {"parry": "guard", "hide": "hides", "use": "eats", "equip": "readies",
					"flee": "runs!", "rally": "rallies", "wait": "", "wake": "wakes", "fail": "no mana"}
				var w: String = words.get(e.what, "")
				if by:
					_hop(by)
					if w != "":
						_float(by, w, Color("#f0e2bc"), 11)
		sync()   # whoever fell to it goes down at once
	for e in events:
		if e.type == "death":
			await _death(_ref(e.on))
	await _wait(STEP * 0.9)   # a moment to see what it did before the next one moves
	sync()
	if by:
		by.acting = false


## How much slower than cut everything is acted out: ×1 twice as slow as ×2.
static func _slow() -> float:
	_load_speed()
	return 1.7 if fast_speed else 3.4


static func _load_speed() -> void:
	if _speed_loaded:
		return
	_speed_loaded = true
	if not keep_settings:
		return
	var cf := ConfigFile.new()
	if cf.load(SETTINGS) == OK:
		fast_speed = cf.get_value("combat", "fast", false)


static func set_fast(on: bool) -> void:
	_load_speed()
	fast_speed = on
	if not keep_settings:
		return
	var cf := ConfigFile.new()
	cf.load(SETTINGS)   # keep whatever else is in it
	cf.set_value("combat", "fast", on)
	cf.save(SETTINGS)


## A spell's colour (Spells), by its name as the event carries it.
static func _spell_col(spell_name: String) -> Color:
	for id in Spells.LIST:
		if Spells.LIST[id].name == spell_name:
			return Color(Spells.LIST[id].col)
	return Color.WHITE


## The speed slip in the stage's top left corner.
func _speed_rect() -> Rect2:
	return Rect2(6, 4, 74, 18)


func _speed_text() -> String:
	_load_speed()
	return "Speed ×2" if fast_speed else "Speed ×1"


func _wait(t: float) -> void:
	if pace * t >= 0.02:
		await get_tree().create_timer(t * pace * _slow()).timeout
	else:
		await get_tree().process_frame


func _group_of(f: Fighter) -> Array:
	if f == null:
		return []
	return fighters.filter(func(o: Fighter): return o.side == "m" and o.g == f.g)


func _impact(on: Fighter, e: Dictionary) -> void:
	if on == null:
		return
	if e.type == "miss":
		var w := {"parry": "parried", "ward": "turned aside", "nothing": "no effect"}.get(e.get("why", ""), "miss") as String
		_float(on, w, Color("#e8e0c8") if e.get("why", "") != "ward" else Color("#b8e8ff"), 12)
		var dodge := Vector2(-8 if on.side == "p" else 8, 0)
		var tw := _tw()
		tw.tween_property(on, "off", dodge, 0.08)
		tw.tween_property(on, "off", Vector2.ZERO, 0.16)
		return
	on.flash = 1.0
	on.flash_col = Color("#ff4020")
	var shove := Vector2(-6 if on.side == "p" else 6, 0)
	var tw := _tw()
	tw.tween_property(on, "off", shove, 0.05)
	tw.tween_property(on, "off", -shove * 0.5, 0.06)
	tw.tween_property(on, "off", Vector2.ZERO, 0.08)
	var dmg: int = e.get("dmg", 0)
	var col := Color("#ff6a48") if on.side == "p" else Color("#fff4d0")
	if e.get("how", "") != "":
		col = Color("#ffd860")
	_float(on, "-%d" % dmg if dmg > 0 else "no effect", col, 16 if dmg > 0 else 12)
	if e.get("kill", false) and on.side == "p":
		floaters.append({"at": _chest(on) + Vector2(0, 10), "text": "falls!", "col": Color("#ff9070"), "t": 0.0, "size": 14})


## A tween for the fighters' movements, at the stage's pace.
func _tw() -> Tween:
	var tw := create_tween()
	tw.set_speed_scale(3.0 if pace < 0.5 else 1.0 / _slow())
	return tw


func _lunge(by: Fighter, on: Fighter) -> void:
	var to := (on.home - by.home)
	var reach := to - to.normalized() * 26.0
	var tw := _tw()
	tw.tween_property(by, "off", reach * 0.75, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_interval(0.12)
	tw.tween_property(by, "off", Vector2.ZERO, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await _wait(0.16)


func _hop(f: Fighter) -> void:
	var tw := _tw()
	tw.tween_property(f, "off", Vector2(0, -7), 0.09).set_ease(Tween.EASE_OUT)
	tw.tween_property(f, "off", Vector2.ZERO, 0.12).set_ease(Tween.EASE_IN)


func _shoot(by: Fighter, on: Fighter, col: Color, kind: String) -> void:
	shots.append({"from": _chest(by), "to": _chest(on), "t": 0.0, "len": maxf(0.05, 0.22 * _slow() * pace), "col": col, "kind": kind})


func _float(f: Fighter, text: String, col: Color, fsize := 13) -> void:
	if f == null:
		return
	floaters.append({"at": _head(f) + Vector2(randf_range(-6, 6), 0), "text": text, "col": col, "t": 0.0, "size": fsize})


# ---------------------------------------------------------------- drawing

func _feet(f: Fighter) -> Vector2:
	return f.home + f.off


func _height(f: Fighter) -> float:
	if f.side == "p":
		return f.box
	return f.box * (f.foot + 32.0) / 64.0


func _head(f: Fighter) -> Vector2:
	return _feet(f) - Vector2(0, _height(f) * (1.0 - f.tilt * 0.7) + f.lift + 12)


func _chest(f: Fighter) -> Vector2:
	return _feet(f) - Vector2(0, _height(f) * 0.55 + f.lift)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	for f: Fighter in fighters:
		f.flash = maxf(0.0, f.flash - delta * 3.0)
	for fl in floaters:
		fl.t += delta
	if not mourn.is_empty():
		mourn.t += delta
	floaters = floaters.filter(func(fl): return fl.t < 1.1 * _slow())
	for s in shots:
		s.t += delta
	shots = shots.filter(func(s): return s.t < s.len)
	queue_redraw()


func _draw() -> void:
	if combat == null:
		return
	_draw_ground()
	var order := fighters.duplicate()
	order.sort_custom(func(a: Fighter, b: Fighter): return a.home.y < b.home.y)
	for f: Fighter in order:
		_draw_ring(f)
	for f: Fighter in order:
		_draw_fighter(f)
	for f: Fighter in order:
		_draw_over(f)
	for s in shots:
		var p: Vector2 = s.from.lerp(s.to, s.t / s.len)
		p.y -= sin(PI * s.t / s.len) * 14.0
		if s.kind == "arrow":
			var d: Vector2 = (s.to - s.from).normalized()
			draw_line(p - d * 9, p + d * 4, s.col, 2.0, true)
		else:
			draw_circle(p, 6.0, Color(s.col, 0.35))
			draw_circle(p, 3.2, s.col)
	var font := get_theme_default_font()
	for fl in floaters:
		var u: float = fl.t / _slow()
		var a := clampf(1.6 - u * 1.6, 0.0, 1.0)
		var p: Vector2 = fl.at - Vector2(0, 26.0 * u)
		var w := font.get_string_size(fl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fl.size).x
		draw_string_outline(font, p - Vector2(w / 2, 0), fl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fl.size, 4,
			Color(0.1, 0.05, 0.02, a))
		draw_string(font, p - Vector2(w / 2, 0), fl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fl.size, Color(fl.col, a))
	if combat.round_no > 0:
		PaperDraw.slip(self, font, "Round %d" % combat.round_no, Vector2(size.x - PaperDraw.slip_w(font, "Round %d" % combat.round_no) - 6, 18), 12)
	PaperDraw.slip(self, font, _speed_text(), _speed_rect().position + Vector2(4, 14), 12)
	if _by_party.has(current):
		# Whose orders are being given: a gold paper arrow bobbing over their head.
		var f: Fighter = _by_party[current]
		var at := _head(f) - Vector2(0, 14 + 3 * sin(Time.get_ticks_msec() / 180.0))
		PaperDraw.piece(self, PackedVector2Array([at + Vector2(-7, -8), at + Vector2(7, -8), at]), HOST_RING.lightened(0.2), 0.8)
	if not mourn.is_empty():
		_draw_mourn()
	if _look != null and fighters.has(_look):
		_draw_card(_look)
	draw_rect(Rect2(Vector2.ZERO, size), Color("#a07a40"), false, 2.0)


## A companion has died: the fight stops, the stage goes dark round them, and a black-edged slip
## names them. Held long enough to be seen even when the round is hurried or on Auto.
func _death(f: Fighter) -> void:
	if f == null:
		return
	sync()
	var c: Dictionary = party[f.i]
	var len := 1.6 if pace < 0.5 else 1.4 * _slow()
	mourn = {"f": f, "text": "%s is dead" % c.name, "sub": "the spirit's host" if f.i == host_index else "%s %s" % [Game.RACES[c.race], Game.CLASSES[c.cls]], "t": 0.0, "len": len}
	f.flash = 1.0
	f.flash_col = Color("#202020")
	await get_tree().create_timer(len + 0.45).timeout
	mourn = {}


func _draw_mourn() -> void:
	var t: float = mourn.t
	var a := clampf(t / 0.3, 0.0, 1.0) * clampf((mourn.len + 0.45 - t) / 0.45, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.01, 0.0, 0.55 * a))
	var f: Fighter = mourn.f
	if fighters.has(f):   # the fallen one stays lit, as if the torchlight found them
		draw_circle(_feet(f), 30.0, Color(1.0, 0.85, 0.6, 0.10 * a))
		_draw_fighter(f)
	var font := get_theme_default_font()
	var txt: String = mourn.text
	var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var sw := font.get_string_size(mourn.sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	var w := maxf(tw, sw) + 40
	var drop := (1.0 - clampf(t / 0.3, 0.0, 1.0)) * -14.0
	var r := Rect2(Vector2((size.x - w) / 2, size.y * 0.36 - 30 + drop), Vector2(w, 52))
	var edge := Color(0.08, 0.05, 0.04, a)
	PaperDraw.piece(self, PaperDraw.box_pts(r.grow(3)), edge, 1.6 * a)
	draw_rect(r, Color(0.96, 0.93, 0.84, a))
	draw_rect(Rect2(r.position + Vector2(0, 4), Vector2(r.size.x, 2)), Color(0.55, 0.1, 0.06, a))
	draw_rect(Rect2(Vector2(r.position.x, r.end.y - 6), Vector2(r.size.x, 2)), Color(0.55, 0.1, 0.06, a))
	draw_string(font, Vector2((size.x - tw) / 2, r.position.y + 30), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.45, 0.06, 0.04, a))
	draw_string(font, Vector2((size.x - sw) / 2, r.position.y + 44), mourn.sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.3, 0.2, 0.12, a))


## The info card of the figure under the mouse: a paper card beside its head, kept on the stage.
func _draw_card(f: Fighter) -> void:
	var lines := _info(f)
	if lines.is_empty():
		return
	var font := get_theme_default_font()
	var w := 0.0
	for k in lines.size():
		w = maxf(w, font.get_string_size(lines[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 13 if k == 0 else 11).x)
	var h := 18.0 + 14.0 * (lines.size() - 1) + 6.0
	var r := Rect2(_head(f) + Vector2(18 if f.side == "p" else -w - 30, -h - 4), Vector2(w + 12, h))
	r.position.x = clampf(r.position.x, 4, size.x - r.size.x - 4)
	r.position.y = clampf(r.position.y, 26, size.y - r.size.y - 4)
	PaperDraw.piece(self, PaperDraw.box_pts(r), Color("#f6eed6"), 1.2)
	draw_rect(Rect2(r.position, Vector2(3, r.size.y)), HOST_RING if f.side == "p" and f.i == host_index
		else Color("#4a7ae8") if f.side == "p" else Color("#c02818"))
	var y := r.position.y + 15
	for k in lines.size():
		draw_string(font, Vector2(r.position.x + 7, y), lines[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 13 if k == 0 else 11,
			PaperDraw.INK if k == 0 else Color("#5a4228"))
		y += 16 if k == 0 else 14


## What the card says about a figure: who or what it is, and how it is doing.
func _info(f: Fighter) -> Array:
	if f.side == "p":
		var c: Dictionary = party[f.i]
		var out: Array = [c.name + ("  (the spirit's host)" if f.i == host_index else ""),
			"%s %s" % [Game.RACES[c.race], Game.CLASSES[c.cls]],
			"Hits %d/%d   Health %d/%d%s" % [c.hits, Game.full_hits(c), c.health, c.max_health,
				("   Mana %d/%d" % [c.magic, c.max_magic]) if c.max_magic > 0 else ""]]
		if combat.dead.has(f.i):
			out.append("Dead")
		elif combat.gone.has(f.i):
			out.append("Gone from the fight")
		elif c.hits <= 0:
			out.append("Down")
		elif orders.has(f.i):
			out.append("Order: " + Combat.order_text(orders[f.i], combat).replace("\n", " → "))
		var note := _note(f.i)
		if note != "":
			out.append(note.capitalize())
		return out
	var g: Dictionary = combat.groups[f.g]
	var m: Dictionary = g.members[f.k]
	var standing := combat.living(f.g).size()
	var state := "dead" if m.hp <= 0 else "asleep" if m.sleep > 0 else "badly hurt" if m.hp * 3 <= m.max_hp \
		else "wounded" if m.hp < m.max_hp else "unhurt"
	var out2: Array = [str(g.def.name), state.capitalize() + (", undead" if g.def.get("undead", false) else "")]
	if g.members.size() > 1:
		out2.append("%d of %d %s still standing" % [standing, g.members.size(), str(g.def.get("plural", g.def.name))])
	return out2


## The paper floor: a backdrop cut along the top, the ground laid over it, stones round the edge.
func _draw_ground() -> void:
	var top := _floor_top()
	var w := size.x
	var h := size.y
	var tunnel := ground != "road"
	# [far, wall, floor, the way through, stones]
	var pal: Array = {
		"road": ["#5a6a78", "#6a7a58", "#9a8458", "#b8a070", "#7a6e5a"],
		"tunnel": ["#2a2420", "#3e352c", "#6a5e50", "#5e5346", "#4e443a"],
		"temple": ["#1e2624", "#34403a", "#56625a", "#4a5650", "#3e4a44"],
		"drains": ["#1c2228", "#323c44", "#4e5a62", "#3e5866", "#3a444c"],
	}.get(ground, ["#2a2420", "#3e352c", "#6a5e50", "#5e5346", "#4e443a"])
	var sky := Color(pal[0])
	var back := Color(pal[1])
	var floor_col := Color(pal[2])
	var path := Color(pal[3])
	draw_rect(Rect2(0, 0, w, h), sky)
	# The far side: a rock wall with a ragged top, or hills along the road.
	var rng := RandomNumberGenerator.new()
	rng.seed = 31 if tunnel else 11
	var pts := PackedVector2Array([Vector2(0, top + 10)])
	var x := 0.0
	while x < w:
		x += rng.randf_range(18, 46)
		pts.append(Vector2(minf(x, w), top - rng.randf_range(10, 44 if tunnel else 30)))
	pts.append(Vector2(w, top + 10))
	PaperDraw.piece(self, pts, back, 1.4)
	if not tunnel:
		# A few paper trees on the hills.
		for k in 6:
			var tx := rng.randf_range(20, w - 20)
			var ty := top - rng.randf_range(4, 16)
			PaperDraw.piece(self, PackedVector2Array([Vector2(tx, ty - 26), Vector2(tx + 10, ty), Vector2(tx - 10, ty)]),
				Color("#4a5a3a"), 0.8)
	PaperDraw.piece(self, PackedVector2Array([Vector2(0, top), Vector2(w, top), Vector2(w, h), Vector2(0, h)]), floor_col, 1.6)
	# The way through: the road, or the beaten floor of the passage, narrowing into the distance.
	PaperDraw.piece(self, PackedVector2Array([Vector2(w * 0.3, top), Vector2(w * 0.7, top), Vector2(w * 0.92, h),
		Vector2(w * 0.08, h)]), path, 0.6)
	for r in _rocks:
		var c := Vector2(r[0].x * w, lerpf(top, h, r[0].y))
		_stone(c, r[1], r[2], Color(pal[4]))


func _stone(c: Vector2, rad: float, seed_: int, col: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var pts := PackedVector2Array()
	var n := 7
	for k in n:
		var a := PI + PI * k / (n - 1)
		pts.append(c + Vector2(cos(a) * rad * rng.randf_range(0.8, 1.15), sin(a) * rad * rng.randf_range(0.6, 1.0)))
	PaperDraw.piece(self, pts, col, 1.2)


func _ring_col(f: Fighter) -> Color:
	if f.side == "m":
		return FOE_RING
	return HOST_RING if f.i == host_index else PARTY_RING


func _draw_ring(f: Fighter) -> void:
	var c := f.home + Vector2(f.off.x, f.off.y * 0.3)
	var rx := maxf(16.0, f.box * 0.36)
	if f.side == "m":
		rx = maxf(14.0, f.box * 0.42)
	var col := _ring_col(f)
	col.a = f.fade
	if f.acting or (f.side == "p" and f.i == current):
		col = col.lightened(0.35)
		rx *= 1.12
	if _pickable(f) and _hover != null and (_hover == f or (f.side == "m" and _hover.side == "m" and _hover.g == f.g)):
		col = Color("#ffe080")
		rx *= 1.1
	draw_set_transform(c, 0.0, Vector2(1.0, 0.36))
	draw_circle(Vector2(2, 3), rx + 1, Color(0, 0, 0, 0.3 * f.fade))
	draw_circle(Vector2.ZERO, rx, col.darkened(0.25))
	draw_circle(Vector2.ZERO, rx - 3.5, col)
	draw_circle(Vector2.ZERO, rx - 7.0, col.darkened(0.45))
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_fighter(f: Fighter) -> void:
	if f.tex == null:
		return
	var feet := _feet(f)
	var sway := sin(Time.get_ticks_msec() / 500.0 + f.phase) * (1.0 - f.tilt)
	var tint := Color.WHITE.lerp(Color(0.45, 0.4, 0.38), f.tilt)
	if f.flash > 0.0:
		tint = tint.lerp(f.flash_col, f.flash * 0.7)
	tint.a = f.fade
	var flip := -1.0 if f.side == "m" else 1.0
	# Lying: turned on its side about the feet, the head toward the back of its own side.
	var ang := f.tilt * PI * 0.5 * (-flip)
	var lift := f.lift * (1.0 - f.tilt) + (sway * 2.0 if f.lift > 0 else 0.0)
	if lift > 4.0:
		# A flyer rides on a toy-theatre rod: a thin dark stick from its ring up to its body,
		# so it reads as standing on that spot (and hit there), not loose in the air.
		var top := feet - Vector2(0, lift)
		var rod := Color(0.16, 0.11, 0.07, 0.85 * tint.a)
		draw_line(feet + Vector2(1, 1), top + Vector2(1, 1), Color(0, 0, 0, 0.25 * tint.a), 2.0)
		draw_line(feet, top, rod, 1.6)
		draw_circle(feet, 2.0, rod)
	draw_set_transform(feet - Vector2(0, lift), ang + sway * 0.02, Vector2(flip, 1.0))
	if f.side == "p":
		var hgt := f.box
		var wid := hgt * 0.5
		draw_texture_rect(f.tex, Rect2(-wid / 2, -hgt * 124.0 / 128.0, wid, hgt), false, tint)
	else:
		var b := f.box
		draw_texture_rect(f.tex, Rect2(-b / 2, -b / 2 - b * f.foot / 64.0, b, b), false, tint)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if f.side == "m" and combat.groups[f.g].members[f.k].sleep > 0 and f.tilt < 0.5:
		var p := _head(f) + Vector2(10, 4)
		var font := get_theme_default_font()
		draw_string(font, p + Vector2(0, -3 * sin(Time.get_ticks_msec() / 300.0)), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
			Color("#c8d4ff"))


## Over each head: the bars, and for the party the icon of what they mean to do.
func _draw_over(f: Fighter) -> void:
	if f.tilt > 0.5 or f.fade < 0.3:
		if f.side == "p":
			var font := get_theme_default_font()
			var c: Dictionary = party[f.i]
			var word := "dead" if combat.dead.has(f.i) else "lured away" if combat.lured.has(f.i) \
				else "coming back" if combat.returning.has(f.i) else "fled" if combat.gone.has(f.i) else "down" if c.hits <= 0 else ""
			var txt: String = c.name.split(" ")[0] + (" (%s)" % word if word != "" else "")
			var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			draw_string_outline(font, f.home + Vector2(-tw / 2, 16), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 3, Color(0.1, 0.06, 0.03, 0.9))
			draw_string(font, f.home + Vector2(-tw / 2, 16), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10,
				Color("#e05a48") if combat.dead.has(f.i) else Ui.DIM)
		return
	var head := _head(f)
	var bw := 30.0
	var x := head.x - bw / 2
	var y := head.y
	var cur := 0.0
	var mx := 1.0
	if f.side == "p":
		var c: Dictionary = party[f.i]
		cur = c.hits
		mx = Game.full_hits(c)
	else:
		var m: Dictionary = combat.groups[f.g].members[f.k]
		cur = m.hp
		mx = m.max_hp
	draw_rect(Rect2(x - 1, y - 1, bw + 2, 6), Color(0.08, 0.05, 0.03, 0.85 * f.fade))
	draw_rect(Rect2(x, y, bw * clampf(cur / maxf(1.0, mx), 0.0, 1.0), 4), Color("#d03424") if f.side == "m" else Color("#e04a34"))
	if f.side == "p":
		var c: Dictionary = party[f.i]
		draw_rect(Rect2(x - 1, y + 5, bw + 2, 5), Color(0.08, 0.05, 0.03, 0.85))
		draw_rect(Rect2(x, y + 5, bw * clampf(float(c.health) / maxf(1, c.max_health), 0, 1), 2), Color("#40c040"))
		if c.max_magic > 0:
			draw_rect(Rect2(x, y + 7, bw * clampf(float(c.magic) / maxf(1, c.max_magic), 0, 1), 2), Color("#4a7ae8"))
		if orders.has(f.i) and c.hits > 0:
			_icon(head + Vector2(bw / 2 + 10, 2), str(orders[f.i].get("act", "")))
	if f.side == "p":
		var font := get_theme_default_font()
		var nm: String = party[f.i].name.split(" ")[0]
		var tw := font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		var at := f.home + Vector2(-tw / 2, 16)
		draw_string_outline(font, at, nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 3, Color(0.1, 0.06, 0.03, 0.9))
		draw_string(font, at, nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, HOST_RING if f.i == host_index else Ui.TEXT)
		var note := _note(f.i)
		if note != "":
			var nw := font.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
			draw_string_outline(font, f.home + Vector2(-nw / 2, 27), note, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, 3, Color(0.1, 0.06, 0.03, 0.9))
			draw_string(font, f.home + Vector2(-nw / 2, 27), note, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#e0a070"))


## A word under a companion's name for how they are doing: shaken, hidden and so on.
func _note(i: int) -> String:
	if combat.waver.has(i):
		return "shaken"
	if combat.hidden.has(i):
		return "hidden"
	return ""


## A small paper tile with what a fighter is about to do.
func _icon(c: Vector2, act: String) -> void:
	var r := Rect2(c - Vector2(8, 8), Vector2(16, 16))
	PaperDraw.piece(self, PaperDraw.box_pts(r), Color("#f2e8cc"), 0.6)
	draw_rect(r, Color("#7a5a30"), false, 1.0)
	var ink := Color("#3a2410")
	match act:
		"attack", "equip":
			draw_line(c + Vector2(-5, 5), c + Vector2(5, -5), Color("#606870"), 2.0)
			draw_line(c + Vector2(-5, 1), c + Vector2(-1, 5), ink, 2.0)
		"parry":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-5, -5), c + Vector2(5, -5), c + Vector2(5, 0),
				c + Vector2(0, 6), c + Vector2(-5, 0)]), Color("#3a6ab0"))
		"spells":
			var pts := PackedVector2Array()
			for k in 10:
				var a := -PI / 2 + TAU * k / 10.0
				pts.append(c + Vector2(cos(a), sin(a)) * (6.0 if k % 2 == 0 else 2.6))
			draw_colored_polygon(pts, Color("#e09020"))
		"use":
			draw_circle(c + Vector2(0, 1), 4.5, Color("#b02a20"))
			draw_line(c + Vector2(0, -3), c + Vector2(1, -6), Color("#4a7a2a"), 1.5)
		"turn":
			draw_line(c + Vector2(0, -6), c + Vector2(0, 6), Color("#c09020"), 2.0)
			draw_line(c + Vector2(-4, -2), c + Vector2(4, -2), Color("#c09020"), 2.0)
		"hide":
			draw_circle(c, 5.5, Color("#2a2a3a"))
			draw_circle(c + Vector2(2.5, -1.5), 4.5, Color("#f2e8cc"))
		"rally":
			draw_line(c + Vector2(0, -6), c + Vector2(0, 2), Color("#b02a20"), 2.2)
			draw_circle(c + Vector2(0, 5), 1.3, Color("#b02a20"))
		"flee":
			PaperDraw.arrow(self, c, Vector2(-1, 0), 12)
		_:
			draw_line(c + Vector2(-4, 0), c + Vector2(4, 0), ink, 2.0)


## The fighter under a point: the one nearest the front, as they are drawn over the others.
func _at(at: Vector2) -> Fighter:
	var best: Fighter = null
	for f: Fighter in fighters:
		var w := maxf(f.box * 0.8, 30.0)
		var r := Rect2(_feet(f) - Vector2(w / 2, _height(f) + f.lift), Vector2(w, _height(f) + f.lift + 12))
		if f.tilt > 0.5:
			r = Rect2(_feet(f) - Vector2(_height(f) * 0.6, 20), Vector2(_height(f) * 1.2, 30))
		if r.has_point(at) and (best == null or f.home.y > best.home.y):
			best = f
	return best


## Whether a fighter can be clicked now, as the target being chosen.
func _pickable(f: Fighter) -> bool:
	if f == null or targeting == "":
		return false
	if targeting == "enemy":
		return f.side == "m" and not combat.living(f.g).is_empty() and (not filter.is_valid() or filter.call(f.g))
	return f.side == "p" and (not filter.is_valid() or filter.call(f.i))


func _gui_input(e: InputEvent) -> void:
	if combat == null:
		return
	if e is InputEventMouseMotion:
		var f := _at(e.position)
		if f != _look:
			_look = f
			queue_redraw()
		_hover = f if _pickable(f) else null
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _hover else Control.CURSOR_ARROW
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if _speed_rect().has_point(e.position):
			set_fast(not fast_speed)
			return
		var f := _at(e.position)
		if _pickable(f):
			_hover = null
			mouse_default_cursor_shape = Control.CURSOR_ARROW
			if f.side == "m":
				picked_group.emit(f.g)
			else:
				picked_ally.emit(f.i)
		elif targeting == "":
			clicked.emit()


func _get_tooltip(at: Vector2) -> String:
	if _speed_rect().has_point(at):
		return "Fight speed: ×1 to follow every blow, ×2 twice as fast (click to switch)"
	return ""   # the figures have their own info card (_draw_card)
