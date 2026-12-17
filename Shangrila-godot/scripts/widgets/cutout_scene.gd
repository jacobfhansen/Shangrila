class_name CutoutScene
extends Control
## A short paper-cutout animation over the screen, like a toy theatre: flat layers of card, a
## figure that jerks along on its stick. Played from a scene by the effect "cutout:KIND" (the
## dialogue pauses until it is over); a click or a key skips it. Emits `done`.
## Kinds: "fishman" (Grell's warehouse: the thing rises from behind the barrels, runs for the
## broken grating and drops into it, with a splash); "possess:KEY" (the prologue: the spirit leaves
## the shrine stone as a wisp of light and takes hold of one of the Harrow Company, and for a
## moment the host sees the spirit's memory, drawn in gold ink: a hall of light, a crowd bowing).
## "lehan" (the first sight of Lehan at evening: a small town on a rise among fields, chimneys
## smoking, a windmill turning, windows lighting, the company walking up the road to the gate).
## "oggal" (arriving at the Thuug village: the mist thins on reed huts on stilts above the water,
## boardwalks, low smoke, nets, a fisher poling a punt, a heron lifting off, the causeway winding
## in to the charm-post gate with the company on it).
## "aubermont" (the first sight of Aubermont: cresting a rise in the rain, the black city on four
## hills at the mouth of the Aube, the great houses walled on the highest and the Morvane tower
## with one window lit, smoke, crows, masts in the harbour, the company on the road to the gate).
## "tide" (a memory, in the drains under the docks: the king on the sea wall raises his hand, and
## the sea stands up and comes over the Tidefolk's stilt houses on the mudflats, while far out a
## little boat with two figures in it rows away under the moon).
## "remnant" (the Drowned Shrine's basin: a pale light breathes under the black water and rises
## into the host, and the memory it carries draws itself: a white hall open to the sky, the banners
## of beaten armies, the king under an iron crown, the crowd cheering; and one tall pale woman who
## doesn't cheer, turns and walks out, and the memory goes with her; then the water runs clear).
## The spirit's memories have a style of their own: faded gold ink drawing itself on dark parchment.

signal done

## Every cutscene there is (the cutscenes tour plays them all: tools/cutscenes.sh).
const KINDS := ["lehan", "oggal", "remnant", "aubermont", "tide", "possess:joss", "possess:maera", "possess:ommuk", "possess:ithrae", "possess:tikkat", "fishman"]
const PANEL := Rect2(100, 40, 440, 300)
const LENGTHS := {"fishman": 4.6, "possess": 6.4, "lehan": 6.0, "oggal": 6.4, "aubermont": 6.6, "tide": 7.0, "remnant": 9.0}
## Their names in the quest log, where every cutscene seen can be watched again.
const TITLES := {"possess": "The spirit takes hold", "lehan": "Lehan at evening", "oggal": "Oggal out of the mist",
	"aubermont": "Aubermont on its four hills", "fishman": "The thing in the warehouse", "tide": "The king's sea",
	"remnant": "Everyone but her"}

var kind := "fishman"
var length := 4.6
var replay := false   # watched again from the quest log: not recorded again
var t := 0.0
var stage: _Stage
var _over := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	Ui.place(self, Rect2(0, 0, 640, 480))
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	Ui.place(dim, Rect2(0, 0, 640, 480))
	for g in [[6, Color("#a07a40")], [3, Color("#1a120a")]]:
		var fr := ColorRect.new()
		fr.color = g[1]
		fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(fr)
		Ui.place(fr, PANEL.grow(g[0]))
	var parts := kind.split(":")
	length = LENGTHS.get(parts[0], 4.6)
	stage = _Stage.new()
	stage.kind = parts[0]
	stage.who = parts[1] if parts.size() > 1 else "joss"
	stage.clip_contents = true   # the lantern's glow stays inside the theatre
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	Ui.place(stage, PANEL)
	modulate.a = 0.0
	if not replay:
		CutoutScene.record(kind)


## The quest log's name for a kind ("possess:joss" → "The spirit takes hold of Joss Harrow").
static func title_of(k: String) -> String:
	var parts := k.split(":")
	var title: String = TITLES.get(parts[0], k.capitalize())
	if parts.size() > 1 and PrologueData.CAST.has(parts[1]):   # "... of Joss Harrow"
		title += " of " + str(PrologueData.CAST[parts[1]].name)
	return title


## Every cutscene seen, in the order seen (Game.story.cutscenes), for the quest log.
static func seen() -> Array:
	if not Game.story.has("cutscenes"):   # a game saved before they were kept: what it must have seen
		var old: Array = []
		if Game.story.has("host"):
			old.append("possess:" + str(Game.story.host))
		if Game.story.get("aubermont_seen", false):
			old.append("aubermont")
		Game.story["cutscenes"] = old
	var list: Array = Game.story.cutscenes
	# Cutscenes added after a game passed the moment they play: given to it as if seen there.
	if LehanQuests.get_q("s_remnant") == "merged" and not "remnant" in list:
		var at := list.find("oggal")
		list.insert(at + 1 if at >= 0 else list.size(), "remnant")
		# and its "Watch again" in the shrine's record, where the host leaned over the basin.
		for sc in Journal.scenes("marsh"):
			var i := -1
			for k in sc.lines.size():
				if "As the host leans over the water" in str(sc.lines[k]):
					i = k
			if i >= 0:
				sc.lines.insert(i + 1, Journal.cutscene_link("remnant"))
				break
	return list


static func record(k: String) -> void:
	if not k in seen():
		seen().append(k)


func _process(delta: float) -> void:
	t += delta
	modulate.a = clampf(minf(t / 0.3, (length - t) / 0.4), 0.0, 1.0)
	stage.t = t
	stage.queue_redraw()
	if t >= length:
		_finish()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		accept_event()
		_finish()


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		get_viewport().set_input_as_handled()
		_finish()


func _finish() -> void:
	if _over:
		return
	_over = true
	done.emit()
	queue_free()


## The theatre itself: everything drawn in its own rectangle.
class _Stage:
	extends Control
	const INK := Color(0.04, 0.06, 0.06)
	const GOLD_INK := Color(0.86, 0.7, 0.36)
	var t := 0.0
	var kind := "fishman"
	var who := "joss"

	func _draw() -> void:
		if kind == "possess":
			_possess()
		elif kind == "lehan":
			_lehan()
		elif kind == "oggal":
			_oggal()
		elif kind == "aubermont":
			_aubermont()
		elif kind == "tide":
			_tide()
		elif kind == "remnant":
			_remnant()
		else:
			_fishman_scene()

	func _fishman_scene() -> void:
		var W := size.x
		var H := size.y
		var flicker := 0.9 + 0.1 * sin(t * 23.0) * sin(t * 7.0)
		# The back wall: tarred planks, and a beam.
		draw_rect(Rect2(0, 0, W, 210), Color("#241a14"))
		for x in range(0, int(W), 26):
			draw_line(Vector2(x, 0), Vector2(x, 210), Color("#18110c"), 2.0)
		draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(W, 26), Vector2(0, 34)]), Color("#120c08"))
		# The floor.
		draw_colored_polygon(PackedVector2Array([Vector2(0, 200), Vector2(W, 196), Vector2(W, H), Vector2(0, H)]), Color("#1c1610"))
		for k in 5:
			draw_line(Vector2(0, 214 + k * 18), Vector2(W, 210 + k * 19), Color("#14100c"), 1.5)
		# The lantern's light, from the door where the party stands (bottom left).
		for r in [300.0, 230.0, 160.0, 100.0]:
			draw_circle(Vector2(40, 300), r * flicker, Color(1.0, 0.7, 0.35, 0.05))
		# Barrels against the wall.
		for i in 7:
			_barrel(Vector2(30 + i * 40, 198), 34, 46, Color("#3a2c20"))
		for i in 3:
			_barrel(Vector2(50 + i * 40, 154), 34, 44, Color("#34281c"))
		# The broken grating at the back right, its bars thrown aside.
		var hole := Vector2(340, 222)
		draw_colored_polygon(_ellipse(hole, 38, 10), Color("#020202"))
		for k in 4:
			draw_line(hole + Vector2(44 + k * 6, -6), hole + Vector2(60 + k * 6, 8), Color("#3a3a3c"), 3.0)
		# The thing: rises from behind the barrels, runs for the hole, is gone into it.
		var start := Vector2(214, 214)
		var pos := start
		var sc := 1.0
		var sink := 1.0
		var lean := 0.0
		var gait := 0.0
		var head := 0.0   # how far its head turns toward the light
		if t < 1.0:   # rising, slowly, and looking at the light
			var k := smoothstep(0.1, 0.8, t)
			pos = start + Vector2(0, 70 * (1.0 - k))
			head = smoothstep(0.6, 0.95, t)
		elif t < 2.4:   # the run: jerky hops, like a puppet on a stick
			var k := (t - 1.0) / 1.4
			var hop := k * 8.0
			var stepped := (floorf(hop) + smoothstep(0.0, 0.4, hop - floorf(hop))) / 8.0
			pos = start.lerp(hole, stepped)
			pos.y -= absf(sin(hop * PI)) * 8.0
			lean = 0.3
			gait = sin(hop * PI)
			sc = lerpf(1.0, 0.85, k)
		elif t < 3.0:   # pulled down into the dark
			pos = hole
			sc = 0.85
			sink = 1.0 - smoothstep(2.4, 2.95, t)
			lean = -0.1
		else:
			sink = 0.0
		if sink > 0.0:
			_fishman(pos, sc, sink, lean, gait, head)
		# Barrels in front of where it rose, so it comes up from behind them.
		_barrel(Vector2(196, 246), 42, 54, Color("#2c2016"))
		_barrel(Vector2(238, 250), 42, 52, Color("#281c14"))
		# The splash.
		if t >= 2.7 and t < 4.4:
			var s := t - 2.7
			draw_arc(hole, 20 + s * 40, 0, TAU, 24, Color(0.75, 0.82, 0.85, maxf(0.0, 0.8 - s * 0.6)), 2.0)
			for i in 11:
				var a := -PI / 2 + (i - 5) * 0.22
				var v := Vector2(cos(a), sin(a)) * (150.0 + (i * 37) % 50)
				var p := hole + v * s + Vector2(0, 180 * s * s)
				if p.y <= hole.y + 4:
					draw_colored_polygon(_ellipse(p, 3.0, 4.5, 8), Color(0.72, 0.8, 0.84))
		# Crates in the foreground, black against the light.
		_card(PackedVector2Array([Vector2(W - 64, H), Vector2(W - 58, H - 56), Vector2(W - 20, H - 62), Vector2(W, H - 50), Vector2(W, H)]), Color("#0a0806"))
		_card(PackedVector2Array([Vector2(0, H), Vector2(0, H - 40), Vector2(70, H - 46), Vector2(84, H)]), Color("#0a0806"))
		# The card frame's edge, cut a little unevenly.
		for i in 23:
			draw_rect(Rect2(i * 20.0, 0, 20, 3 + (i * 7) % 4), Color("#1a120a"))
			draw_rect(Rect2(i * 20.0, H - 3 - (i * 5) % 4, 20, 8), Color("#1a120a"))

	## A flat piece of card: once offset in shadow, then in its colour.
	func _card(pts: PackedVector2Array, col: Color) -> void:
		var sh := PackedVector2Array()
		for p in pts:
			sh.append(p + Vector2(3, 3))
		draw_colored_polygon(sh, Color(0, 0, 0, 0.45))
		draw_colored_polygon(pts, col)

	func _ellipse(c: Vector2, rx: float, ry: float, n := 18, rot := 0.0) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in n:
			var a := i * TAU / n
			pts.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
		return pts

	func _barrel(c: Vector2, w: float, h: float, col: Color) -> void:
		_card(PackedVector2Array([c + Vector2(-w * 0.42, 0), c + Vector2(-w * 0.5, -h * 0.5), c + Vector2(-w * 0.42, -h),
			c + Vector2(w * 0.42, -h), c + Vector2(w * 0.5, -h * 0.5), c + Vector2(w * 0.42, 0)]), col)
		for k in [0.18, 0.82]:
			draw_line(c + Vector2(-w * 0.47, -h * k), c + Vector2(w * 0.47, -h * k), col.darkened(0.5), 2.0)

	## The thing in silhouette, feet at `at`: a man's height and stance, stooped, with a fish's
	## head (a wide, gaping mouth, a crest of fin), a fin down its back, arms hanging too long,
	## webbed claws, rags. `sink` (1 to 0) pulls it down into the floor; `gait` swings its limbs.
	func _fishman(at: Vector2, sc: float, sink: float, lean: float, gait: float, head: float) -> void:
		var rot := lean * 0.35 + sin(t * 31.0) * 0.025   # the stick it's on trembles
		for pass_ in 2:
			var col := Color(0, 0, 0, 0.45) if pass_ == 0 else INK
			var off := Vector2(3, 3) if pass_ == 0 else Vector2.ZERO
			draw_set_transform_matrix(Transform2D(rot, Vector2(sc, sc * sink), 0.0, at + off))
			var la := gait * 9.0
			# Legs, long, knees bent.
			draw_polyline(PackedVector2Array([Vector2(-5, -46), Vector2(-9 - la, -22), Vector2(-5 - la, 0), Vector2(-15 - la, 2)]), col, 6.0)
			draw_polyline(PackedVector2Array([Vector2(5, -46), Vector2(10 + la, -22), Vector2(7 + la, 0), Vector2(18 + la, 2)]), col, 6.0)
			# The body: a man's chest, stooped, and the fin down its back.
			draw_colored_polygon(_ellipse(Vector2(0, -72), 13, 29, 16, 0.12), col)
			draw_colored_polygon(PackedVector2Array([Vector2(-10, -96), Vector2(-24, -84), Vector2(-20, -70), Vector2(-26, -58), Vector2(-11, -52)]), col)
			# The head: big and blunt, the mouth gaping, a crest of fin. It turns toward the light.
			var hx := lerpf(6.0, -2.0, head)
			draw_colored_polygon(_ellipse(Vector2(hx, -110), 14, 12, 14), col)
			var dir := lerpf(1.0, -1.0, head)
			draw_colored_polygon(PackedVector2Array([Vector2(hx + 6 * dir, -118), Vector2(hx + 26 * dir, -114), Vector2(hx + 14 * dir, -108),
				Vector2(hx + 24 * dir, -101), Vector2(hx + 6 * dir, -100)]), col)   # the jaws, open
			draw_colored_polygon(PackedVector2Array([Vector2(hx - 8, -118), Vector2(hx - 2, -134), Vector2(hx + 3, -121),
				Vector2(hx + 8, -131), Vector2(hx + 10, -119)]), col)   # the crest
			draw_line(Vector2(0, -98), Vector2(0, -90), col, 9.0)   # the neck
			# Arms hanging to the knees, swinging as it runs; webbed claws; a rag on each.
			var aa := -gait * 10.0
			var rh := Vector2(16 + aa, -30)
			var lh := Vector2(-15 - aa, -32)
			draw_polyline(PackedVector2Array([Vector2(8, -92), Vector2(16 + aa * 0.5, -62), rh]), col, 5.0)
			draw_polyline(PackedVector2Array([Vector2(-8, -92), Vector2(-15 - aa * 0.5, -62), lh]), col, 5.0)
			for k in 3:
				draw_line(rh, rh + Vector2(-4 + k * 4, 10), col, 2.0)
				draw_line(lh, lh + Vector2(-4 + k * 4, 10), col, 2.0)
			draw_colored_polygon(PackedVector2Array([Vector2(13 + aa * 0.4, -70), Vector2(20 + aa * 0.4, -66), Vector2(17 + aa * 0.4, -50)]), col)
			draw_colored_polygon(PackedVector2Array([Vector2(-12, -72), Vector2(-19, -68), Vector2(-16, -52)]), col)
			if pass_ == 1:
				draw_circle(Vector2(hx + 7 * dir, -113), 2.4, Color(0.75, 0.9, 0.8, 0.95))   # a dead, pale eye
		draw_set_transform_matrix(Transform2D())


	# ------------------------------------------------------------ the spirit takes hold

	## The camp at dawn, in card; the wisp from the stone into the chosen one; their memory in gold
	## ink; back to the camp, the host faintly lit from inside.
	func _possess() -> void:
		var W := size.x
		var H := size.y
		var mem := smoothstep(2.9, 3.3, t) * (1.0 - smoothstep(5.2, 5.6, t))   # how far into the memory
		if mem < 1.0:
			_camp(W, H)
		if mem > 0.0:
			_memory(W, H, mem)
		for i in 23:
			draw_rect(Rect2(i * 20.0, 0, 20, 3 + (i * 7) % 4), Color("#1a120a"))
			draw_rect(Rect2(i * 20.0, H - 3 - (i * 5) % 4, 20, 8), Color("#1a120a"))

	const ORDER := ["joss", "maera", "ommuk", "ithrae", "tikkat"]
	const SPOTS := [Vector2(196, 246), Vector2(254, 240), Vector2(318, 248), Vector2(372, 238), Vector2(414, 250)]

	func _camp(W: float, H: float) -> void:
		# Dawn: strips of card from pale gold at the horizon to grey-blue above.
		var bands := [Color("#3a4456"), Color("#4e566a"), Color("#6a6a74"), Color("#9a8a74"), Color("#c8a874")]
		for i in bands.size():
			draw_rect(Rect2(0, i * 34, W, 36), bands[i])
		draw_circle(Vector2(330, 172), 26, Color("#e8c890"))   # the sun, just up
		# Hills and a line of trees, two layers of card.
		_card(PackedVector2Array([Vector2(0, 170), Vector2(90, 150), Vector2(200, 166), Vector2(320, 146), Vector2(440, 162), Vector2(440, 200), Vector2(0, 200)]), Color("#3e4a3c"))
		var trees := PackedVector2Array([Vector2(0, 200)])
		for i in 23:
			trees.append(Vector2(i * 20.0, 180 - (i * 13) % 17))
			trees.append(Vector2(i * 20.0 + 10, 160 - (i * 29) % 23))
		trees.append(Vector2(440, 200))
		_card(trees, Color("#263024"))
		# The clearing.
		_card(PackedVector2Array([Vector2(0, 196), Vector2(440, 192), Vector2(440, 300), Vector2(0, 300)]), Color("#3a3426"))
		# The shrine: a stone figure with a crown, in brambles half hacked away.
		var sh := Vector2(96, 236)
		_card(PackedVector2Array([sh + Vector2(-30, 0), sh + Vector2(-26, -14), sh + Vector2(26, -14), sh + Vector2(30, 0)]), Color("#6a6a64"))
		_card(PackedVector2Array([sh + Vector2(-16, -14), sh + Vector2(-18, -70), sh + Vector2(18, -70), sh + Vector2(16, -14)]), Color("#7a7a72"))
		draw_colored_polygon(_ellipse(sh + Vector2(0, -82), 13, 14), Color("#7a7a72"))
		draw_colored_polygon(PackedVector2Array([sh + Vector2(-12, -92), sh + Vector2(-10, -104), sh + Vector2(-5, -96), sh + Vector2(0, -106),
			sh + Vector2(5, -96), sh + Vector2(10, -104), sh + Vector2(12, -92)]), Color("#7a7a72"))   # the crown
		var stone_glow := (1.0 - smoothstep(1.0, 2.2, t)) * (0.5 + 0.5 * sin(t * 6.0))
		if t < 2.2:
			draw_circle(sh + Vector2(0, -60), 30, Color(1.0, 0.85, 0.5, 0.12 * stone_glow))
		for k in 9:   # brambles: curling canes, half hacked away
			var bx := sh.x - 60 + k * 15 + (k % 2) * 5
			var r := 9.0 + (k * 7) % 8
			draw_arc(Vector2(bx, 240 - r), r, PI * 0.5, PI * (1.6 + (k % 3) * 0.3), 10, Color("#1e2618"), 3.0)
			draw_arc(Vector2(bx + r * 0.8, 236 - r * 1.8), r * 0.6, PI * (0.2 + (k % 2) * 0.5), PI * 1.5, 8, Color("#1e2618"), 2.5)
		# The campfire, its smoke, flames of card that flicker.
		var fire := Vector2(286, 262)
		for k in 3:
			var ph := t * 9.0 + k * 2.1
			draw_colored_polygon(PackedVector2Array([fire + Vector2(-9 + k * 6, 0), fire + Vector2(-3 + k * 6 + sin(ph) * 3, -16 - 6 * absf(sin(ph * 1.3))), fire + Vector2(3 + k * 6, 0)]),
				[Color("#e07a2a"), Color("#f0b040"), Color("#d05a20")][k])
		for k in 5:
			var sm := fmod(t * 0.35 + k * 0.2, 1.0)
			draw_circle(fire + Vector2(6 + sin(sm * 6.0 + k) * 8, -24 - sm * 110), 5 + sm * 12, Color(0.75, 0.75, 0.75, 0.25 * (1.0 - sm)))
		# The company: five silhouettes. The chosen one jolts when the wisp reaches them, then glows.
		var hit := 2.0
		var chosen := ORDER.find(who)
		for i in ORDER.size():
			var at: Vector2 = SPOTS[i]
			var jolt := 0.0
			if i == chosen and t > hit and t < hit + 0.5:
				jolt = sin((t - hit) * 40.0) * 3.0 * (1.0 - (t - hit) / 0.5)
			var lit := smoothstep(hit, hit + 0.3, t) if i == chosen else 0.0
			if lit > 0.0:
				draw_circle(at + Vector2(0, -46), 40 + 4 * sin(t * 5.0), Color(1.0, 0.85, 0.5, 0.18 * lit))
			_member(ORDER[i], at + Vector2(jolt, 0), Color("#14120e").lerp(Color("#5a4422"), lit * 0.5))
		# The wisp: motes of light curling out of the stone and into the chosen one's head.
		if t > 0.6 and t < hit + 0.3:
			var from := sh + Vector2(0, -70)
			var to: Vector2 = SPOTS[chosen] + Vector2(0, _head_y(who))
			for m in 14:
				var k := clampf((t - 0.6) / (hit - 0.6) - m * 0.035, 0.0, 1.0)
				if k <= 0.0 or (t > hit and m < int((t - hit) / 0.3 * 14.0)):
					continue
				var p := from.lerp(to, k) + Vector2(sin(k * PI * 3.0 + m) * 10.0, -sin(k * PI) * 60.0)
				draw_circle(p, 4.0 - m * 0.22, Color(1.0, 0.92, 0.7, 0.9 - m * 0.05))
		if t > hit and t < hit + 0.6:   # the touch: a ring of light
			var r := (t - hit) / 0.6
			draw_arc(SPOTS[chosen] + Vector2(0, _head_y(who)), 6 + r * 50, 0, TAU, 28, Color(1.0, 0.9, 0.6, 1.0 - r), 3.0)

	func _head_y(key: String) -> float:
		return {"joss": -84.0, "maera": -82.0, "ommuk": -60.0, "ithrae": -96.0, "tikkat": -52.0}.get(key, -80.0)

	## One of the Harrow Company in silhouette, feet at `at`.
	func _member(key: String, at: Vector2, col: Color) -> void:
		var sway := sin(t * 2.0 + at.x) * 1.2
		draw_set_transform(at, 0, Vector2.ONE)
		match key:
			"joss":   # broad, a sword at his hip
				draw_polyline(PackedVector2Array([Vector2(-7, -40), Vector2(-9, 0)]), col, 7.0)
				draw_polyline(PackedVector2Array([Vector2(7, -40), Vector2(9, 0)]), col, 7.0)
				draw_colored_polygon(PackedVector2Array([Vector2(-12, -38), Vector2(-17, -70), Vector2(17, -70), Vector2(12, -38)]), col)
				draw_circle(Vector2(0, -80), 10, col)
				draw_polyline(PackedVector2Array([Vector2(-16, -68), Vector2(-22, -44)]), col, 6.0)
				draw_polyline(PackedVector2Array([Vector2(16, -68), Vector2(21, -44)]), col, 6.0)
				draw_line(Vector2(12, -40), Vector2(24, -8), col, 3.0)
			"maera":   # hooded, a bow across her back
				draw_polyline(PackedVector2Array([Vector2(-5, -38), Vector2(-7, 0)]), col, 6.0)
				draw_polyline(PackedVector2Array([Vector2(5, -38), Vector2(7, 0)]), col, 6.0)
				draw_colored_polygon(PackedVector2Array([Vector2(-10, -36), Vector2(-13, -66), Vector2(13, -66), Vector2(10, -36)]), col)
				draw_colored_polygon(PackedVector2Array([Vector2(-11, -66), Vector2(0, -94), Vector2(11, -66)]), col)
				draw_arc(Vector2(-4, -60), 26, -1.2, 1.2, 12, col, 2.5)
				draw_polyline(PackedVector2Array([Vector2(13, -64), Vector2(20, -42 + sway)]), col, 5.0)
			"ommuk":   # a Thuug: wide and low, the shell's dome on his back, his head pushed forward
				draw_polyline(PackedVector2Array([Vector2(-10, -24), Vector2(-12, 0)]), col, 9.0)
				draw_polyline(PackedVector2Array([Vector2(10, -24), Vector2(12, 0)]), col, 9.0)
				draw_colored_polygon(_ellipse(Vector2(-2, -38), 24, 20), col)
				draw_colored_polygon(_ellipse(Vector2(-8, -44), 22, 18, 16, -0.3), col)
				draw_circle(Vector2(16, -56), 9, col)
				draw_polyline(PackedVector2Array([Vector2(14, -42), Vector2(26, -30 + sway)]), col, 7.0)
			"ithrae":   # an Aeldroe: tall and slender, a long robe, long hair
				draw_colored_polygon(PackedVector2Array([Vector2(-14, 0), Vector2(-8, -78), Vector2(8, -78), Vector2(14, 0)]), col)
				draw_circle(Vector2(0, -90), 9, col)
				draw_colored_polygon(PackedVector2Array([Vector2(-8, -96), Vector2(-12, -60), Vector2(-4, -70)]), col)
				draw_polyline(PackedVector2Array([Vector2(-8, -74), Vector2(-26, -64), Vector2(-40, -62)]), col, 4.0)   # her hand toward the stone
				draw_polyline(PackedVector2Array([Vector2(8, -74), Vector2(13, -46)]), col, 4.0)
			"tikkat":   # a Nisk: small, big round ears, a tail
				draw_polyline(PackedVector2Array([Vector2(-4, -22), Vector2(-6, 0)]), col, 5.0)
				draw_polyline(PackedVector2Array([Vector2(4, -22), Vector2(6, 0)]), col, 5.0)
				draw_colored_polygon(_ellipse(Vector2(0, -32), 9, 14), col)
				draw_circle(Vector2(1, -50), 8, col)
				draw_circle(Vector2(-7, -58), 6, col)
				draw_circle(Vector2(9, -58), 6, col)
				draw_colored_polygon(PackedVector2Array([Vector2(6, -50), Vector2(16, -47), Vector2(6, -45)]), col)
				draw_polyline(PackedVector2Array([Vector2(-6, -22), Vector2(-20, -16), Vector2(-26, -26 + sway * 2.0)]), col, 3.0)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

	## The spirit's memory, in faded gold ink on dark parchment, the lines drawing themselves: a hall
	## of pillars, a figure crowned on a high seat with light around it, a crowd bowing low.
	func _memory(W: float, H: float, a: float) -> void:
		draw_rect(Rect2(0, 0, W, H), Color(0.09, 0.07, 0.05, a))
		for k in 6:   # the parchment's stains
			draw_circle(Vector2(40 + k * 73 % 400, 50 + k * 97 % 220), 30 + k * 7, Color(0.16, 0.12, 0.07, 0.35 * a))
		var mt := t - 3.0   # memory time
		var ink := Color(GOLD_INK, a * (0.85 + 0.15 * sin(t * 3.0)))
		# The floor, the pillars and their arches.
		_ink(PackedVector2Array([Vector2(20, 250), Vector2(420, 250)]), mt / 0.4, ink)
		for i in 6:
			var px := 50 + i * 68
			_ink(PackedVector2Array([Vector2(px, 250), Vector2(px, 70)]), (mt - 0.1 - i * 0.05) / 0.4, ink)
			_ink(PackedVector2Array([Vector2(px - 8, 70), Vector2(px + 8, 70)]), (mt - 0.4) / 0.2, ink)
			if i < 5:
				var arc := PackedVector2Array()
				for k in 9:
					var an := PI + k * PI / 8.0
					arc.append(Vector2(px + 34 + cos(an) * 34, 70 + sin(an) * 30))
				_ink(arc, (mt - 0.5 - i * 0.05) / 0.4, ink)
		# The high seat, and the crowned one on it, light around him.
		var c := Vector2(220, 150)
		_ink(PackedVector2Array([c + Vector2(-26, 50), c + Vector2(-26, -10), c + Vector2(26, -10), c + Vector2(26, 50)]), (mt - 0.6) / 0.4, ink)
		_ink(PackedVector2Array([c + Vector2(-14, 46), c + Vector2(-10, 4), c + Vector2(10, 4), c + Vector2(14, 46)]), (mt - 0.8) / 0.3, ink)
		var head := PackedVector2Array()
		for k in 13:
			head.append(c + Vector2(cos(k * TAU / 12.0) * 8, -6 + sin(k * TAU / 12.0) * 8))
		_ink(head, (mt - 0.9) / 0.25, ink)
		_ink(PackedVector2Array([c + Vector2(-8, -14), c + Vector2(-7, -22), c + Vector2(-3, -16), c + Vector2(0, -24), c + Vector2(3, -16),
			c + Vector2(7, -22), c + Vector2(8, -14)]), (mt - 1.0) / 0.25, ink)
		if mt > 1.1:
			for k in 12:
				var an := -PI / 2 + (k - 5.5) * 0.24
				var r0 := 18.0
				var r1 := 18.0 + minf(mt - 1.1, 0.6) / 0.6 * (30 + k % 3 * 8)
				draw_line(c + Vector2(0, -6) + Vector2(cos(an), sin(an)) * r0, c + Vector2(0, -6) + Vector2(cos(an), sin(an)) * r1, Color(ink, ink.a * 0.7), 1.5)
		# The crowd, two rows kneeling in robes, bowing low toward the seat as they are drawn.
		for row in 2:
			for i in 6:
				var f := Vector2(84 + i * 56 + row * 28, 234 + row * 14)
				if absf(f.x - c.x) < 30:
					continue
				var k := clampf((mt - 0.9 - row * 0.2 - absf(i - 2.5) * 0.08) / 0.5, 0.0, 1.0)
				if k <= 0.0:
					continue
				var dir := 1.0 if f.x < c.x else -1.0
				var bow := smoothstep(0.2, 1.0, k)
				var back := f + Vector2(-dir * 10, 0)
				var shoulder := (f + Vector2(-dir * 2, -22)).lerp(f + Vector2(dir * 4, -14), bow)
				var nod := (f + Vector2(-dir * 1, -30)).lerp(f + Vector2(dir * 13, -8), bow)
				_ink(PackedVector2Array([back, back.lerp(shoulder, 0.5) + Vector2(-dir * 4, -3), shoulder, f + Vector2(dir * 9, 0), back]), k * 1.4, ink)
				if k > 0.7:
					draw_arc(nod, 4.5, 0, TAU, 10, ink, 1.5)

	## A memory: the king's sea. The sea wall, the crowned one on it, the stilt houses out on the
	## mudflats; his arm comes up, and the sea stands up and comes in over the houses. Far out, the
	## boat with the two of them in it rows on into the dark.
	func _tide() -> void:
		var W := size.x
		var H := size.y
		draw_rect(Rect2(0, 0, W, H), Color(0.09, 0.07, 0.05))
		for k in 6:   # the parchment's stains
			draw_circle(Vector2(40 + k * 73 % 400, 50 + k * 97 % 220), 30 + k * 7, Color(0.16, 0.12, 0.07, 0.35))
		var ink := Color(GOLD_INK, 0.85 + 0.15 * sin(t * 3.0))
		var faint := Color(ink, ink.a * 0.35)
		# The moon, and the far horizon.
		var moon := PackedVector2Array()
		for k in 17:
			moon.append(Vector2(380, 46) + Vector2.from_angle(k * TAU / 16.0) * 13)
		_ink(moon, t / 0.6, ink)
		_ink(PackedVector2Array([Vector2(150, 150), Vector2(440, 150)]), (t - 0.2) / 0.5, ink)
		# The boat, far out, two figures in it, rowing west out of the picture.
		var gone := 1.0 - smoothstep(5.2, 6.4, t)
		if t > 0.7 and gone > 0.0:
			var bx := 330.0 + t * 9.0
			var bink := Color(ink, ink.a * gone)
			var bp := (t - 0.7) / 0.5
			_ink(PackedVector2Array([Vector2(bx - 13, 145), Vector2(bx + 13, 145), Vector2(bx + 9, 150), Vector2(bx - 9, 150), Vector2(bx - 13, 145)]), bp, bink)
			_ink(PackedVector2Array([Vector2(bx - 3, 145), Vector2(bx - 3, 134)]), bp - 0.4, bink)
			_ink(PackedVector2Array([Vector2(bx + 4, 145), Vector2(bx + 4, 136)]), bp - 0.5, bink)
			if bp > 0.9:
				draw_arc(Vector2(bx - 3, 131), 2.5, 0, TAU, 8, bink, 1.5)
				draw_arc(Vector2(bx + 4, 133), 2.5, 0, TAU, 8, bink, 1.5)
				draw_line(Vector2(bx - 4, 132), Vector2(bx - 8, 142), bink, 1.0)   # her long hair
		# The sea's level: low at first, then it stands up and comes in over the mudflats.
		var rise := smoothstep(2.3, 4.4, t)
		var level := lerpf(258.0, 156.0, rise)
		var amp := 4.0 + 16.0 * smoothstep(2.0, 2.8, t) * (1.0 - smoothstep(3.8, 5.2, t))
		# The stilt houses, with their little people, until the water takes them.
		for i in 7:
			var hx := 184.0 + i * 36.0
			var hp := (t - 0.5 - i * 0.08) / 0.4
			var under := smoothstep(205.0, 175.0, level + sin(hx * 0.05 + t * 3.0) * amp)
			var hc := Color(ink, ink.a * (1.0 - under * 0.75) * (1.0 - smoothstep(4.6, 5.6, t) * under))
			_ink(PackedVector2Array([Vector2(hx - 10, 240), Vector2(hx - 10, 205)]), hp, hc)
			_ink(PackedVector2Array([Vector2(hx + 10, 240), Vector2(hx + 10, 205)]), hp, hc)
			_ink(PackedVector2Array([Vector2(hx - 14, 205), Vector2(hx - 12, 190), Vector2(hx + 12, 190), Vector2(hx + 14, 205), Vector2(hx - 14, 205)]), hp - 0.3, hc)
			_ink(PackedVector2Array([Vector2(hx - 16, 191), Vector2(hx, 176 - (i % 2) * 4), Vector2(hx + 16, 191)]), hp - 0.6, hc)
			if hp > 1.0 and under < 0.4:
				for p in (i % 3) + 1:
					var px := hx - 6 + p * 6
					draw_line(Vector2(px, 205), Vector2(px, 198), hc, 1.5)
					draw_circle(Vector2(px, 196), 1.6, hc)
		# The sea wall at the left, its battlements, and the city behind it.
		var wall := PackedVector2Array([Vector2(0, 122)])
		for k in 7:
			var x := 4.0 + k * 20.0
			wall.append_array([Vector2(x, 122), Vector2(x, 114), Vector2(x + 10, 114), Vector2(x + 10, 122)])
		wall.append_array([Vector2(146, 122), Vector2(152, H)])
		_ink(wall, (t - 0.1) / 0.7, ink)
		# The king on the wall: a crowned figure in a long cloak. His arm comes up, and stays up.
		var k0 := Vector2(84, 122)
		var kp := (t - 0.6) / 0.5
		_ink(PackedVector2Array([k0 + Vector2(-8, 0), k0 + Vector2(-3, -26), k0 + Vector2(3, -26), k0 + Vector2(8, 0)]), kp, ink)
		if kp > 0.6:
			draw_arc(k0 + Vector2(0, -32), 5.5, 0, TAU, 12, ink, 1.8)
			draw_polyline(PackedVector2Array([k0 + Vector2(-5, -37), k0 + Vector2(-4, -43), k0 + Vector2(-1, -39), k0 + Vector2(1, -45),
				k0 + Vector2(3, -39), k0 + Vector2(5, -43), k0 + Vector2(5, -37)]), ink, 1.5)
			var up := smoothstep(1.6, 2.2, t) * (1.0 - smoothstep(5.6, 6.3, t))
			var hand := (k0 + Vector2(10, -6)).lerp(k0 + Vector2(22, -50), up)
			draw_polyline(PackedVector2Array([k0 + Vector2(3, -24), (k0 + Vector2(8, -16)).lerp(k0 + Vector2(12, -34), up), hand]), ink, 2.0)
			if up > 0.95 and t < 5.4:   # light gathered round the raised hand
				for r in 8:
					var an := r * TAU / 8.0 + t
					draw_line(hand + Vector2.from_angle(an) * 4, hand + Vector2.from_angle(an) * (8 + 3 * sin(t * 9 + r)), faint, 1.2)
		# The sea: a line across the flats, rising, its crest curling, shaded under it.
		if t > 2.0:
			var wave := PackedVector2Array()
			var x := 152.0
			while x <= W + 1:
				wave.append(Vector2(x, level + sin(x * 0.05 + t * 3.0) * amp + sin(x * 0.13 - t * 2.0) * amp * 0.25))
				x += 6.0
			var fill := wave.duplicate()
			fill.append(Vector2(W, H))
			fill.append(Vector2(152, H))
			draw_colored_polygon(fill, Color(GOLD_INK, 0.08 + 0.06 * rise))
			for hy in range(int(level) + 14, int(H), 14):
				draw_line(Vector2(156, hy), Vector2(W - 4, hy), Color(ink, ink.a * 0.12), 1.0)
			_ink(wave, (t - 2.0) / 0.6, ink)

	## The second remnant, in the drowned temple's basin (ShrineQuest._basin).
	func _remnant() -> void:
		var W := size.x
		var H := size.y
		var basin := Vector2(W / 2.0, 232)
		# The temple, dark and wet; the basin's rim; the black water, and the light under it.
		var back := 1.0 - smoothstep(1.5, 2.1, t) + smoothstep(7.4, 7.9, t)
		if back > 0.0:
			draw_rect(Rect2(0, 0, W, H), Color("#0a0e10"))
			for i in 5:   # the hall's columns going off into the dark
				var x := 30.0 + i * 95.0
				_card(PackedVector2Array([Vector2(x, 0), Vector2(x + 26, 0), Vector2(x + 24, 190), Vector2(x + 2, 190)]), Color("#141a1c"))
			draw_colored_polygon(PackedVector2Array([Vector2(0, 190), Vector2(W, 186), Vector2(W, H), Vector2(0, H)]), Color("#0e1214"))
			var clear := smoothstep(7.5, 8.3, t)
			_card(_ellipse(basin + Vector2(0, 8), 132, 34, 28), Color("#4a504e"))
			draw_colored_polygon(_ellipse(basin, 116, 24, 28), Color("#020406").lerp(Color("#5a7a80"), clear))
			if clear > 0.0:   # the bottom showing through: plain stone, nothing on it
				for k in 5:
					draw_colored_polygon(_ellipse(basin + Vector2(-70 + k * 34, 4 + (k % 2) * 6), 14, 4, 10), Color(0.45, 0.5, 0.5, clear * 0.6))
			# The light: breathing under the surface, then rising out of it.
			var breath := 0.5 + 0.5 * sin(t * 2.6)
			var rise := smoothstep(0.9, 1.8, t)
			var glow := (1.0 - clear) * (1.0 - smoothstep(7.4, 7.6, t) * 0.0)
			if t < 2.2:
				var c := basin + Vector2(0, -rise * 140)
				for r in [60.0, 42.0, 28.0, 16.0]:
					draw_circle(c, r * (0.8 + 0.2 * breath) * (1.0 + rise * 2.5), Color(0.85, 0.92, 1.0, (0.06 + 0.05 * breath) * glow))
				draw_circle(c, 6.0 + 3.0 * breath, Color(0.95, 0.98, 1.0, 0.8 * glow))
			for k in 3:   # ripples
				var rr := fmod(t * 30.0 + k * 38.0, 110.0)
				draw_arc(basin, rr, PI, TAU, 24, Color(0.7, 0.8, 0.85, 0.25 * (1.0 - rr / 110.0) * (1.0 - clear)), 1.2)
			draw_rect(Rect2(0, 0, W, H), Color(0.95, 0.97, 1.0, smoothstep(1.4, 1.8, t) * (1.0 - smoothstep(1.9, 2.4, t))))
		if back >= 1.0:
			return
		# The memory, in gold ink on parchment.
		var a := 1.0 - back
		draw_rect(Rect2(0, 0, W, H), Color(0.09, 0.07, 0.05, a))
		for k in 6:   # the parchment's stains
			draw_circle(Vector2(40 + k * 73 % 400, 50 + k * 97 % 220), 30 + k * 7, Color(0.16, 0.12, 0.07, 0.35 * a))
		var mt := t - 2.0
		# When she leaves, the memory goes with her: the gold fades from the left to the right.
		var going := smoothstep(4.3, 5.3, mt)
		var ink := Color(GOLD_INK, a * (0.85 + 0.15 * sin(t * 3.0)) * (1.0 - going * 0.85))
		var iron := Color(0.62, 0.64, 0.66, ink.a)
		# The sky over the hall (it has no roof): the sun, and its light coming down.
		var sun := Vector2(W / 2.0, 26)
		var sp := PackedVector2Array()
		for k in 17:
			sp.append(sun + Vector2.from_angle(k * TAU / 16.0) * 11)
		_ink(sp, mt / 0.4, ink)
		for k in 9:
			var an := PI * 0.15 + k * PI * 0.7 / 8.0
			_ink(PackedVector2Array([sun + Vector2.from_angle(an) * 16, sun + Vector2.from_angle(an) * (40 + (k % 3) * 12)]), (mt - 0.2 - k * 0.03) / 0.3, Color(ink, ink.a * 0.6))
		# The floor and the white columns, each topped with its capital, open above.
		_ink(PackedVector2Array([Vector2(10, 262), Vector2(W - 10, 262)]), (mt - 0.1) / 0.4, ink)
		for i in 7:
			var px := 24.0 + i * 65.0
			_ink(PackedVector2Array([Vector2(px, 262), Vector2(px, 64)]), (mt - 0.15 - i * 0.04) / 0.4, ink)
			_ink(PackedVector2Array([Vector2(px - 9, 64), Vector2(px + 9, 64), Vector2(px + 6, 70), Vector2(px - 6, 70)]), (mt - 0.5) / 0.2, ink)
		# Banners of beaten armies, hung between the columns, each with its own mark.
		for i in 6:
			var bx := 56.0 + i * 65.0
			if absf(bx - W / 2.0) < 50:
				continue
			var bp := (mt - 0.6 - i * 0.07) / 0.4
			var sway := sin(t * 1.3 + i) * 1.5
			_ink(PackedVector2Array([Vector2(bx - 12, 74), Vector2(bx + 12, 74), Vector2(bx + 12 + sway, 118), Vector2(bx + sway, 110),
				Vector2(bx - 12 + sway, 118), Vector2(bx - 12, 74)]), bp, ink)
			if bp > 1.0:
				match i % 3:
					0: draw_arc(Vector2(bx + sway * 0.5, 92), 5, 0, TAU, 10, ink, 1.2)
					1: draw_line(Vector2(bx - 6, 86), Vector2(bx + 6 + sway * 0.5, 100), ink, 1.2)
					2: draw_colored_polygon(PackedVector2Array([Vector2(bx, 84), Vector2(bx + 5, 93), Vector2(bx, 102), Vector2(bx - 5, 93)]), Color(ink, ink.a * 0.7))
		# The high seat, and the king on it, under a plain iron crown, light around him.
		var c := Vector2(W / 2.0, 168)
		_ink(PackedVector2Array([c + Vector2(-28, 60), c + Vector2(-28, -14), c + Vector2(28, -14), c + Vector2(28, 60)]), (mt - 0.7) / 0.4, ink)
		_ink(PackedVector2Array([c + Vector2(-15, 56), c + Vector2(-11, 2), c + Vector2(11, 2), c + Vector2(15, 56)]), (mt - 0.9) / 0.3, ink)
		var head := PackedVector2Array()
		for k in 13:
			head.append(c + Vector2(cos(k * TAU / 12.0) * 8, -8 + sin(k * TAU / 12.0) * 8))
		_ink(head, (mt - 1.0) / 0.25, ink)
		var crown := PackedVector2Array([c + Vector2(-9, -15), c + Vector2(-9, -24), c + Vector2(-4, -19), c + Vector2(0, -26),
			c + Vector2(4, -19), c + Vector2(9, -24), c + Vector2(9, -15), c + Vector2(-9, -15)])
		_ink(crown, (mt - 1.15) / 0.3, iron)
		if mt > 1.3:
			for k in 12:
				var an := -PI / 2 + (k - 5.5) * 0.24
				var r1 := 20.0 + minf(mt - 1.3, 0.6) / 0.6 * (26 + k % 3 * 8)
				draw_line(c + Vector2(0, -8) + Vector2(cos(an), sin(an)) * 20.0, c + Vector2(0, -8) + Vector2(cos(an), sin(an)) * r1, Color(ink, ink.a * 0.6), 1.4)
		# The crowd below, standing, arms up, cheering (and meaning it).
		var her := Vector2(300, 258)   # her place among them
		for row in 2:
			for i in 8:
				var f := Vector2(34 + i * 52 + row * 26, 250 + row * 10)
				if absf(f.x - c.x) < 34 or f.distance_to(her) < 26:
					continue
				var k := clampf((mt - 1.2 - row * 0.2 - absf(i - 3.5) * 0.07) / 0.5, 0.0, 1.0)
				if k <= 0.0:
					continue
				var cheer := 0.5 + 0.5 * sin(t * 7.0 + i * 1.7 + row)
				_ink(PackedVector2Array([f + Vector2(-6, 0), f + Vector2(-3, -20), f + Vector2(3, -20), f + Vector2(6, 0)]), k * 1.3, ink)
				if k > 0.7:
					draw_arc(f + Vector2(0, -25), 4, 0, TAU, 10, ink, 1.4)
					var up := smoothstep(1.6, 2.2, mt)
					for side in [-1.0, 1.0]:
						var hand := (f + Vector2(side * 7, -8)).lerp(f + Vector2(side * (6 + cheer * 3), -36 - cheer * 4), up)
						draw_line(f + Vector2(side * 3, -18), hand, ink, 1.4)
		# One of the tall, pale people among them, in silver: she doesn't cheer. She looks up at
		# him a while, then turns and walks out of the picture, and the gold fades behind her.
		var sk := clampf((mt - 2.4) / 0.6, 0.0, 1.0)
		if sk > 0.0:
			var walk := clampf((mt - 3.4) / 1.8, 0.0, 1.0)
			var at := her + Vector2(walk * 190.0, 0)
			var step := sin(mt * 9.0) * 2.0 * (1.0 if walk > 0.0 and walk < 1.0 else 0.0)
			var facing := -1.0 if mt < 3.3 else 1.0   # toward the seat, then away
			var silver := Color(0.88, 0.92, 0.98, a * (0.9 + 0.1 * sin(t * 2.0)))
			_ink(PackedVector2Array([at + Vector2(-7 + step, 0), at + Vector2(-3, -34), at + Vector2(3, -34), at + Vector2(7 - step, 0), at + Vector2(-7 + step, 0)]), sk * 1.4, silver)
			if sk >= 1.0:
				draw_arc(at + Vector2(facing * 1.0, -40), 5, 0, TAU, 12, silver, 1.6)
				draw_line(at + Vector2(-facing * 3, -42), at + Vector2(-facing * 8, -20), silver, 1.2)   # her long hair
				draw_line(at + Vector2(-3, -30), at + Vector2(-5, -10), silver, 1.4)   # arms down: no cheering
				draw_line(at + Vector2(3, -30), at + Vector2(5, -10), silver, 1.4)
				for r in 5:   # a faint light about her, nearly as bright as his
					draw_line(at + Vector2(0, -40) + Vector2.from_angle(-PI / 2 + (r - 2) * 0.4) * 9, at + Vector2(0, -40) + Vector2.from_angle(-PI / 2 + (r - 2) * 0.4) * 15, Color(silver, silver.a * 0.5), 1.0)


	## A line of ink drawn as far as `prog` (0 to 1) along it.
	func _ink(pts: PackedVector2Array, prog: float, col: Color) -> void:
		prog = clampf(prog, 0.0, 1.0)
		if prog <= 0.0 or pts.size() < 2:
			return
		var total := 0.0
		for i in pts.size() - 1:
			total += pts[i].distance_to(pts[i + 1])
		var left := total * prog
		var out := PackedVector2Array([pts[0]])
		for i in pts.size() - 1:
			var d := pts[i].distance_to(pts[i + 1])
			if left >= d:
				out.append(pts[i + 1])
				left -= d
			else:
				out.append(pts[i].lerp(pts[i + 1], left / d))
				break
		draw_polyline(out, col, 2.0, true)


	# ------------------------------------------------------------ the first sight of Lehan

	## Evening over the fields; Lehan on its rise, smoke going up from every chimney.
	func _lehan() -> void:
		var W := size.x
		var H := size.y
		var dusk := smoothstep(0.0, 6.0, t)   # the light going, the windows coming on
		var drift := t * 2.0                    # layers drift past, the near ones faster
		# The sky: card strips from rose at the top to gold at the horizon, the sun going down.
		var bands := [Color("#5a5a7a"), Color("#8a6a7a"), Color("#c08070"), Color("#e0a060"), Color("#f0c070")]
		for i in bands.size():
			draw_rect(Rect2(0, i * 30, W, 32), bands[i].darkened(0.25 * dusk))
		draw_circle(Vector2(118, 124 + t * 3.0), 20, Color("#f8d890").darkened(0.15 * dusk))   # sinking behind the hills
		# Far hills, blue-grey, where the mines are: a headframe on one.
		_card(PackedVector2Array([Vector2(0, 150), Vector2(60, 124), Vector2(130, 138), Vector2(200, 112), Vector2(290, 132),
			Vector2(360, 108), Vector2(440, 126), Vector2(440, 170), Vector2(0, 170)]), Color("#6a7088").darkened(0.2 * dusk))
		var hf := Vector2(362, 108)
		draw_polyline(PackedVector2Array([hf + Vector2(-6, 0), hf + Vector2(0, -14), hf + Vector2(6, 0)]), Color("#4a4e60"), 2.0)
		draw_circle(hf + Vector2(0, -14), 3, Color("#4a4e60"))
		# Birds, going home.
		for i in 4:
			var bp := Vector2(150 + i * 22 + t * 18.0, 70 + (i % 2) * 10 + sin(t * 2.0 + i) * 3.0)
			var wf := 4.0 + sin(t * 8.0 + i) * 2.0
			draw_polyline(PackedVector2Array([bp + Vector2(-6, -wf * 0.5), bp, bp + Vector2(6, -wf * 0.5)]), Color("#3a3040"), 1.5)
		# Rolling fields, two layers, with furrows and hedgerows.
		_card(PackedVector2Array([Vector2(0, 168), Vector2(110, 154), Vector2(240, 162), Vector2(330, 150), Vector2(440, 160),
			Vector2(440, 220), Vector2(0, 220)]), Color("#7a8a44").darkened(0.25 * dusk))
		for k in 7:
			var fx := fmod(k * 70.0 - drift * 0.4, 500.0) - 30.0
			draw_line(Vector2(fx, 164), Vector2(fx - 30, 216), Color("#6a7a3a").darkened(0.25 * dusk), 1.0)
		# The town on its rise: wall, houses, the council tower, the windmill.
		var tx := 252.0 - drift * 0.6
		_card(PackedVector2Array([Vector2(tx - 120, 176), Vector2(tx - 60, 150), Vector2(tx + 70, 148), Vector2(tx + 130, 178)]), Color("#8a9a4c").darkened(0.25 * dusk))
		_windmill(Vector2(tx - 100, 166), dusk)
		var tower := Vector2(tx + 8, 150)
		_card(PackedVector2Array([tower + Vector2(-9, 0), tower + Vector2(-9, -48), tower + Vector2(9, -48), tower + Vector2(9, 0)]), Color("#d8ccb0").darkened(0.3 * dusk))
		_card(PackedVector2Array([tower + Vector2(-12, -48), tower + Vector2(0, -76), tower + Vector2(12, -48)]), Color("#8a3a2a").darkened(0.3 * dusk))
		_lit(tower + Vector2(0, -36), Vector2(5, 7), 0.15, dusk)
		# Houses: [x offset, width, wall height, roof height, wall colour, roof colour, chimney side].
		var houses := [[-64, 26, 18, 16, "#e8dcc0", "#a04a30", 1], [-40, 22, 16, 14, "#d8b880", "#8a4028", -1],
			[-20, 28, 20, 18, "#f0e4cc", "#b05a38", 1], [24, 24, 18, 15, "#e0c890", "#904430", 1],
			[46, 30, 22, 18, "#ece0c8", "#a85030", -1], [70, 22, 16, 14, "#d8c098", "#8a4a2a", 1],
			[-52, 30, 20, 16, "#f0e0c0", "#9a4630", -1], [-6, 26, 18, 16, "#e4d0a8", "#a85434", 1], [38, 28, 20, 16, "#f2e6d0", "#b4583a", -1]]
		var smoke_from: Array = []
		for i in houses.size():
			var hd: Array = houses[i]
			var front := i >= 6
			var base := Vector2(tx + hd[0], 160.0 if front else 152.0)
			var w: float = hd[1]
			var wh: float = hd[2]
			var rh: float = hd[3]
			var wall := Color(hd[4]).darkened(0.3 * dusk)
			var roof := Color(hd[5]).darkened(0.3 * dusk)
			var cx: float = base.x + w * 0.25 * hd[6]
			var ctop := base.y - wh - rh * 0.4 - 8
			var cbot := base.y - wh - rh * 0.3
			_card(PackedVector2Array([Vector2(cx - 2, cbot), Vector2(cx - 2, ctop), Vector2(cx + 4, ctop), Vector2(cx + 4, cbot)]), roof.darkened(0.3))
			smoke_from.append(Vector2(cx + 1, base.y - wh - rh * 0.4 - 8))
			_card(PackedVector2Array([base + Vector2(-w / 2, 0), base + Vector2(-w / 2, -wh), base + Vector2(w / 2, -wh), base + Vector2(w / 2, 0)]), wall)
			_card(PackedVector2Array([base + Vector2(-w / 2 - 3, -wh), base + Vector2(0, -wh - rh), base + Vector2(w / 2 + 3, -wh)]), roof)
			_lit(base + Vector2(-w / 4, -wh * 0.55), Vector2(4, 5), 0.2 + i * 0.07, dusk)
			if w > 24:
				_lit(base + Vector2(w / 4, -wh * 0.55), Vector2(4, 5), 0.4 + i * 0.05, dusk)
		# The town wall and its gate.
		_card(PackedVector2Array([Vector2(tx - 84, 172), Vector2(tx - 84, 160), Vector2(tx - 14, 158), Vector2(tx - 14, 170)]), Color("#b0a488").darkened(0.3 * dusk))
		_card(PackedVector2Array([Vector2(tx + 14, 170), Vector2(tx + 14, 158), Vector2(tx + 92, 160), Vector2(tx + 92, 172)]), Color("#b0a488").darkened(0.3 * dusk))
		_card(PackedVector2Array([Vector2(tx - 14, 172), Vector2(tx - 14, 150), Vector2(tx + 14, 150), Vector2(tx + 14, 172)]), Color("#a09478").darkened(0.3 * dusk))
		draw_colored_polygon(PackedVector2Array([Vector2(tx - 6, 172), Vector2(tx - 6, 160), Vector2(tx, 156), Vector2(tx + 6, 160), Vector2(tx + 6, 172)]), Color("#3a2a1a"))
		# Smoke from every chimney, puffs of card rising and leaning in the breeze.
		for i in smoke_from.size():
			var sp: Vector2 = smoke_from[i]
			for k in 5:
				var a := fmod(t * 0.3 + k * 0.2 + i * 0.13, 1.0)
				draw_circle(sp + Vector2(a * 30.0 + sin(a * 5.0 + i) * 3.0, -a * 60.0), 1.5 + a * 5.0, Color(0.92, 0.9, 0.88, 0.3 * (1.0 - a)))
		# The near field, the road winding up to the gate, hedges.
		_card(PackedVector2Array([Vector2(0, 214), Vector2(150, 204), Vector2(300, 212), Vector2(440, 200), Vector2(440, 300), Vector2(0, 300)]), Color("#5a6a30").darkened(0.3 * dusk))
		var road := PackedVector2Array()
		for k in 21:
			var f := k / 20.0
			road.append(Vector2(lerpf(150.0, tx, f) + sin(f * PI * 2.0) * 40.0 * (1.0 - f), lerpf(300.0, 172.0, f)))
		for k in road.size() - 1:
			var wdt := lerpf(26.0, 4.0, float(k) / road.size())
			draw_line(road[k], road[k + 1], Color("#b89a6a").darkened(0.3 * dusk), wdt)
		for hx in [30.0, 90.0, 330.0, 400.0]:
			var hp := Vector2(hx - drift * 1.4, 236 + int(hx) % 17)
			_card(_ellipse(hp, 26, 10), Color("#3a4a22").darkened(0.3 * dusk))
		# The company walking up the road, small against it all.
		var walk := clampf(t / 6.0, 0.0, 1.0)
		for m in 5:
			var f := clampf(0.06 + walk * 0.55 - m * 0.04, 0.0, 1.0)
			var idx := int(f * 20.0)
			var p := road[idx].lerp(road[mini(idx + 1, 20)], f * 20.0 - idx)
			var sc := lerpf(1.0, 0.45, f)
			var bob := absf(sin(t * 7.0 + m)) * 1.5 * sc
			var col := Color("#1a140e")
			draw_line(p + Vector2(0, -bob), p + Vector2(0, -16 * sc - bob), col, 5.0 * sc)
			draw_circle(p + Vector2(0, -20 * sc - bob), 3.5 * sc, col)
		# Fireflies of the near field, as the light goes.
		if dusk > 0.4:
			for k in 6:
				var fp := Vector2(fmod(k * 83.0 + t * 6.0, 440.0), 250 + sin(t * 2.0 + k) * 14.0)
				draw_circle(fp, 1.5, Color(1.0, 0.9, 0.5, (dusk - 0.4) * (0.5 + 0.5 * sin(t * 5.0 + k))))
		for i in 23:
			draw_rect(Rect2(i * 20.0, 0, 20, 3 + (i * 7) % 4), Color("#1a120a"))
			draw_rect(Rect2(i * 20.0, H - 3 - (i * 5) % 4, 20, 8), Color("#1a120a"))

	## A small window that lights once the dusk passes `when`.
	func _lit(c: Vector2, sz: Vector2, when: float, dusk: float) -> void:
		var on := smoothstep(when, when + 0.08, dusk)
		draw_rect(Rect2(c - sz / 2.0, sz), Color("#3a2a20").lerp(Color("#f8c860"), on))

	## A windmill, its sails turning slowly.
	func _windmill(at: Vector2, dusk: float) -> void:
		var body := Color("#d8ccb0").darkened(0.3 * dusk)
		_card(PackedVector2Array([at + Vector2(-8, 0), at + Vector2(-5, -30), at + Vector2(5, -30), at + Vector2(8, 0)]), body)
		_card(PackedVector2Array([at + Vector2(-7, -30), at + Vector2(0, -38), at + Vector2(7, -30)]), Color("#7a3a28").darkened(0.3 * dusk))
		var hub := at + Vector2(0, -30)
		for k in 4:
			var a := t * 0.8 + k * PI / 2.0
			var d := Vector2(cos(a), sin(a))
			var n := Vector2(-d.y, d.x)
			draw_colored_polygon(PackedVector2Array([hub + d * 4, hub + d * 26, hub + d * 26 + n * 6, hub + d * 6 + n * 6]), Color("#e8dcc4").darkened(0.35 * dusk))
			draw_line(hub, hub + d * 26, Color("#4a3a2a"), 1.5)
		draw_circle(hub, 2, Color("#4a3a2a"))


	# ------------------------------------------------------------ arriving at Oggal

	## Grey-green morning over the marsh; the mist thins and Oggal stands out of the reeds.
	func _oggal() -> void:
		var W := size.x
		var H := size.y
		var water_y := 190.0
		# The sky, pale and wet.
		var bands := [Color("#7a8a84"), Color("#8e9c92"), Color("#a4ae9e"), Color("#b8bca8")]
		for i in bands.size():
			draw_rect(Rect2(0, i * 48, W, 50), bands[i])
		draw_circle(Vector2(320, 96), 18, Color(0.95, 0.95, 0.85, 0.45))   # a sun you can look at
		# Far reed beds and dead trees.
		var far := PackedVector2Array([Vector2(0, water_y)])
		for i in 45:
			far.append(Vector2(i * 10.0, water_y - 14 - (i * 37) % 11))
			far.append(Vector2(i * 10.0 + 5, water_y - 8))
		far.append(Vector2(W, water_y))
		_card(far, Color("#6a7660"))
		for tx in [60.0, 395.0]:
			draw_polyline(PackedVector2Array([Vector2(tx, water_y - 6), Vector2(tx + 2, water_y - 46), Vector2(tx - 10, water_y - 62)]), Color("#4a5244"), 3.0)
			draw_line(Vector2(tx + 2, water_y - 36), Vector2(tx + 14, water_y - 52), Color("#4a5244"), 2.0)
		# The water.
		draw_rect(Rect2(0, water_y, W, H - water_y), Color("#3e4c44"))
		for k in 10:
			var ry := water_y + 8 + k * 11
			var rx := fmod(k * 97.0 + t * (6 + k), W + 60) - 30
			draw_line(Vector2(rx, ry), Vector2(rx + 24 + k * 2, ry), Color("#566a5e"), 1.0)
		# Oggal: huts on stilts, boardwalks between them, the elder's longhouse in the middle.
		var huts := [[150, 150, 22, 18], [196, 140, 26, 22], [292, 142, 24, 20], [336, 152, 20, 16], [118, 160, 18, 15], [372, 162, 18, 14]]
		var walk := Color("#5a4a34")
		_board(Vector2(108, 166), Vector2(392, 168), walk)
		_board(Vector2(150, 156), Vector2(340, 156), walk)
		for hd in huts:
			_hut(Vector2(hd[0], hd[1]), hd[2], hd[3], water_y, false)
		var lh := Vector2(244, 146)   # the longhouse
		for sx in [-30, -14, 2, 18, 30]:
			draw_line(lh + Vector2(sx, 0), Vector2(lh.x + sx, water_y + 4), Color("#3a3024"), 3.0)
		_card(PackedVector2Array([lh + Vector2(-36, 0), lh + Vector2(-36, -20), lh + Vector2(36, -20), lh + Vector2(36, 0)]), Color("#a0905c"))
		for k in 12:
			draw_line(lh + Vector2(-34 + k * 6, -19), lh + Vector2(-34 + k * 6, -1), Color("#8a7a4a"), 1.0)
		_card(PackedVector2Array([lh + Vector2(-44, -18), lh + Vector2(-24, -46), lh + Vector2(24, -46), lh + Vector2(44, -18)]), Color("#7a6a3a"))
		draw_rect(Rect2(lh + Vector2(-5, -15), Vector2(10, 15)), Color("#2a2018"))
		# Nets drying on poles, a lantern or two of marsh light.
		for np in [Vector2(176, 168), Vector2(316, 170)]:
			draw_line(np, np + Vector2(0, -26), Color("#3a3024"), 2.0)
			draw_line(np + Vector2(18, 0), np + Vector2(18, -22), Color("#3a3024"), 2.0)
			for k in 4:
				draw_line(np + Vector2(0, -24 + k * 6), np + Vector2(18, -20 + k * 5), Color("#7a7060"), 1.0)
				draw_line(np + Vector2(k * 6, -25 + k), np + Vector2(k * 6, -2), Color("#7a7060"), 1.0)
		for lp in [Vector2(212, 136), Vector2(282, 138), Vector2(128, 154)]:
			var gl := 0.6 + 0.4 * sin(t * 3.0 + lp.x)
			draw_circle(lp, 7, Color(0.7, 1.0, 0.6, 0.18 * gl))
			draw_circle(lp, 2.5, Color(0.8, 1.0, 0.7, 0.9))
		# Smoke from the huts' roof holes, hanging low and drifting flat across the water.
		for i in 4:
			var sp := Vector2([196, 244, 292, 150][i], [112, 100, 118, 128][i])
			for k in 6:
				var a := fmod(t * 0.18 + k * 0.166 + i * 0.1, 1.0)
				draw_circle(sp + Vector2(a * 70.0, -a * 16.0 - sin(a * 3.0) * 6.0), 3 + a * 10, Color(0.85, 0.87, 0.82, 0.28 * (1.0 - a)))
		# Reflections: a faint, broken copy of the stilts in the water.
		for k in 18:
			var rx := 110 + k * 16
			draw_line(Vector2(rx, water_y + 4), Vector2(rx + sin(t + k) * 2.0, water_y + 22 + (k % 3) * 6), Color("#2e3a34"), 2.0)
		# A Thuug fisher poling a punt slowly across.
		var px := lerpf(410.0, 330.0, clampf(t / 6.4, 0.0, 1.0))
		var punt := Vector2(px, 214)
		_card(PackedVector2Array([punt + Vector2(-26, 0), punt + Vector2(-22, 6), punt + Vector2(22, 6), punt + Vector2(26, 0)]), Color("#3a2c1e"))
		draw_colored_polygon(_ellipse(punt + Vector2(0, -12), 10, 9), Color("#1e2a20"))   # the shell
		draw_circle(punt + Vector2(-9, -18), 4, Color("#1e2a20"))
		var pole := sin(t * 1.6) * 0.25
		draw_line(punt + Vector2(-6, -16), punt + Vector2(-6, -16) + Vector2(sin(pole) * 34, 40), Color("#2a2018"), 2.0)
		# Fish rising: rings spreading on the water.
		for k in 3:
			var ft := fmod(t + k * 1.7, 2.4) / 2.4
			draw_arc(Vector2(70 + k * 140, 236 + k * 12), 3 + ft * 18, 0, TAU, 16, Color(0.6, 0.72, 0.66, 0.6 * (1.0 - ft)), 1.0)
		# The causeway winding in from the bottom to the charm-post gate, the company on it.
		var cw := PackedVector2Array()
		for k in 21:
			var f := k / 20.0
			cw.append(Vector2(lerpf(90.0, 112.0, f) + sin(f * PI * 2.2) * 60.0 * (1.0 - f), lerpf(310.0, 172.0, f)))
		for k in cw.size() - 1:
			var wdt := lerpf(22.0, 6.0, float(k) / cw.size())
			draw_line(cw[k], cw[k + 1], Color("#6a5a40"), wdt)
			if k % 2 == 0:
				draw_line(cw[k] + Vector2(-wdt * 0.4, 0), cw[k] + Vector2(-wdt * 0.4, 10 * (1.0 - k / 20.0)), Color("#2a2018"), 2.0)
				draw_line(cw[k] + Vector2(wdt * 0.4, 0), cw[k] + Vector2(wdt * 0.4, 10 * (1.0 - k / 20.0)), Color("#2a2018"), 2.0)
		var gate := cw[20]
		for e in [-1.0, 1.0]:   # the frame: two tall posts with bone charms, a crossbar
			draw_line(gate + Vector2(e * 8, 2), gate + Vector2(e * 8, -34), Color("#3a2e20"), 3.0)
		draw_line(gate + Vector2(-11, -32), gate + Vector2(11, -32), Color("#3a2e20"), 3.0)
		for k in 5:
			var bx := gate.x - 8 + k * 4
			var sw := sin(t * 2.0 + k) * 1.5
			draw_line(Vector2(bx, gate.y - 31), Vector2(bx + sw, gate.y - 24), Color("#c8c0a8"), 1.0)
			draw_circle(Vector2(bx + sw, gate.y - 23), 1.4, Color("#d8d0b8"))
		var go := clampf(t / 6.4, 0.0, 1.0)
		for m in 5:
			var f := clampf(0.05 + go * 0.5 - m * 0.045, 0.0, 1.0)
			var idx := int(f * 20.0)
			var p := cw[idx].lerp(cw[mini(idx + 1, 20)], f * 20.0 - idx)
			var sc := lerpf(1.0, 0.5, f)
			var bob := absf(sin(t * 6.0 + m)) * 1.5 * sc
			var col := Color("#161a14")
			if m == 2:   # Ommuk, or any Thuug: a shell
				draw_colored_polygon(_ellipse(p + Vector2(0, -11 * sc - bob), 7 * sc, 7 * sc), col)
				draw_circle(p + Vector2(4 * sc, -18 * sc - bob), 3 * sc, col)
			else:
				draw_line(p + Vector2(0, -bob), p + Vector2(0, -16 * sc - bob), col, 5.0 * sc)
				draw_circle(p + Vector2(0, -20 * sc - bob), 3.5 * sc, col)
		# A heron lifts out of the reeds and flaps away.
		if t > 1.8:
			var ht := t - 1.8
			var hp := Vector2(40 + ht * 46, 210 - ht * 30 - ht * ht * 3)
			var fl := sin(ht * 7.0)
			draw_colored_polygon(_ellipse(hp, 8, 3, 10), Color("#4a4e4c"))
			draw_line(hp + Vector2(7, -1), hp + Vector2(15, -4), Color("#4a4e4c"), 2.0)
			draw_polyline(PackedVector2Array([hp + Vector2(-14, fl * 10 - 2), hp + Vector2(-2, -1), hp + Vector2(10, fl * 10 - 2)]), Color("#4a4e4c"), 3.0)
			draw_line(hp + Vector2(-7, 1), hp + Vector2(-18, 4), Color("#4a4e4c"), 1.0)
		# Reeds in the foreground, swaying.
		for k in 34:
			var rx := float(k) * 13.0 + (k % 3) * 4.0
			if rx > 60 and rx < 150:
				continue   # the causeway goes through here
			var hgt := 40.0 + (k * 29) % 34
			var sw := sin(t * 1.4 + k * 0.7) * 6.0
			draw_polyline(PackedVector2Array([Vector2(rx, H), Vector2(rx + sw * 0.4, H - hgt * 0.6), Vector2(rx + sw, H - hgt)]), Color("#2a3420"), 3.0)
			if k % 3 == 0:
				draw_colored_polygon(_ellipse(Vector2(rx + sw, H - hgt - 4), 2.5, 7), Color("#4a3a24"))
		# The mist: thick at first, thinning off the village; a band always lies on the water.
		var thick := 1.0 - smoothstep(0.3, 2.6, t)
		draw_rect(Rect2(0, 0, W, H), Color(0.78, 0.82, 0.78, 0.75 * thick))
		for k in 4:   # soft banks of mist: overlapping long ovals, drifting
			var my := 160.0 + k * 22
			for j in 3:
				var mx := fmod(t * (8 + k * 3) + k * 90 + j * 190, W + 240) - 120
				for e in 3:
					draw_colored_polygon(_ellipse(Vector2(mx + e * 30 - 30, my + (e % 2) * 3), 70 - e * 12, 6 + k * 1.5, 16),
						Color(0.85, 0.88, 0.84, (0.07 + 0.12 * thick)))
		for i in 23:
			draw_rect(Rect2(i * 20.0, 0, 20, 3 + (i * 7) % 4), Color("#1a120a"))
			draw_rect(Rect2(i * 20.0, H - 3 - (i * 5) % 4, 20, 8), Color("#1a120a"))

	## A boardwalk on posts from a to b.
	func _board(a: Vector2, b: Vector2, col: Color) -> void:
		draw_line(a, b, col, 4.0)
		var n := int(a.distance_to(b) / 18.0)
		for k in n + 1:
			var p := a.lerp(b, float(k) / maxf(n, 1))
			draw_line(p, p + Vector2(0, 26), Color("#3a3024"), 2.0)

	## A round reed hut on stilts with a cone of thatch.
	func _hut(at: Vector2, w: float, h: float, water_y: float, _x: bool) -> void:
		for sx in [-w * 0.35, 0.0, w * 0.35]:
			draw_line(at + Vector2(sx, 0), Vector2(at.x + sx, water_y + 4), Color("#3a3024"), 2.0)
		_card(PackedVector2Array([at + Vector2(-w / 2, 0), at + Vector2(-w / 2, -h), at + Vector2(w / 2, -h), at + Vector2(w / 2, 0)]), Color("#a8985e"))
		var k := 0.0
		while k < w:
			draw_line(at + Vector2(-w / 2 + k, -h + 1), at + Vector2(-w / 2 + k, -1), Color("#8e7e48"), 1.0)
			k += 4.0
		draw_rect(Rect2(at + Vector2(-3, -h * 0.6), Vector2(6, h * 0.6)), Color("#2a2018"))
		_card(PackedVector2Array([at + Vector2(-w / 2 - 6, -h + 2), at + Vector2(0, -h - w * 0.9), at + Vector2(w / 2 + 6, -h + 2)]), Color("#7a6c3c"))
		draw_line(at + Vector2(-w / 2 - 6, -h + 2), at + Vector2(w / 2 + 6, -h + 2), Color("#5a4e2a"), 2.0)


	# ------------------------------------------------------------ the first sight of Aubermont

	## The ground of the four hills at x (the highest, the hill of the great houses, at 278).
	func _aub_hill(x: float) -> float:
		var y := 248.0
		for h in [[96.0, 58.0, 38.0], [182.0, 84.0, 42.0], [278.0, 128.0, 34.0], [358.0, 66.0, 34.0]]:
			y -= h[1] * exp(-pow((x - h[0]) / h[2], 2.0))
		return y

	## Rain and smoke over a black city on four hills; the hill with the great houses; the sea.
	func _aubermont() -> void:
		var W := size.x
		var H := size.y
		# The sky: low, heavy, grey-brown, clouds dragging past.
		var bands := [Color("#2e3036"), Color("#3a3c42"), Color("#46474c"), Color("#545352"), Color("#625e58"), Color("#6e685e")]
		for i in bands.size():
			draw_rect(Rect2(0, i * 40, W, 42), bands[i])
		for k in 5:
			var cx := fmod(k * 110.0 + t * (5 + k), W + 160) - 80
			for e in 3:
				draw_colored_polygon(_ellipse(Vector2(cx + e * 28, 30 + k * 16 + (e % 2) * 5), 46, 9 + e * 2, 14), Color(0.16, 0.16, 0.18, 0.35))
		# The sea, beyond the city on the right, and masts in the harbour.
		_card(PackedVector2Array([Vector2(280, 214), Vector2(W, 206), Vector2(W, 250), Vector2(280, 250)]), Color("#3e464a"))
		for k in 5:
			var mx := 392 + k * 9
			draw_line(Vector2(mx, 222), Vector2(mx, 198 - (k % 2) * 7), Color("#1e1e22"), 1.5)
			draw_line(Vector2(mx - 4, 205), Vector2(mx + 4, 205), Color("#1e1e22"), 1.0)
		# The four hills, black with houses: a dark slope, windows scattered down it.
		var ground := PackedVector2Array([Vector2(0, 252)])
		for k in 45:
			var gx := k * 10.0
			ground.append(Vector2(gx, _aub_hill(gx) + 4))
		ground.append(Vector2(W, 252))
		_card(ground, Color("#1a1a1e"))
		for k in 60:
			var wx := 20.0 + float((k * 73) % 390)
			var top := _aub_hill(wx)
			var wy := top + 10 + float((k * 41) % int(maxf(252 - top - 14, 1)))
			if wx > 256 and wx < 300 and wy < top + 24:
				continue
			var on := smoothstep(float(k % 10) * 0.5, float(k % 10) * 0.5 + 0.3, t)
			draw_rect(Rect2(wx, wy, 2, 2), Color("#2a2620").lerp(Color("#d89848"), on * (0.6 + 0.4 * float(k % 3) / 2.0)))
		# The skyline along the crests: steep roofs, gables, towers, spires.
		var spires: Array = []
		var x := 6.0
		var n := 0
		while x < 434:
			var bw := 6.0 + float((n * 37) % 6)
			if x > 254 and x < 302:
				x += bw
				n += 1
				continue   # the great houses' hilltop is drawn on its own
			var top := _aub_hill(x + bw / 2.0)
			var bh := 6.0 + float((n * 53) % 9)
			var col := Color("#18181c").lerp(Color("#2a2a30"), float((n * 17) % 7) / 7.0)
			var roof := bw * (0.6 + float(n % 3) * 0.4)
			_card(PackedVector2Array([Vector2(x, top + 6), Vector2(x, top - bh), Vector2(x + bw * 0.5, top - bh - roof), Vector2(x + bw, top - bh), Vector2(x + bw, top + 6)]), col)
			if n % 4 == 1:
				var on := smoothstep(float(n % 9) * 0.6, float(n % 9) * 0.6 + 0.3, t)
				draw_rect(Rect2(x + bw * 0.35, top - bh + 3, 2, 3), Color("#3a3028").lerp(Color("#e8a850"), on))
			if n % 9 == 4:
				spires.append(Vector2(x + bw * 0.5, top - bh - roof + 2))
			x += bw
			n += 1
		for sp in spires:
			draw_colored_polygon(PackedVector2Array([sp + Vector2(-3, 6), sp + Vector2(0, -26), sp + Vector2(3, 6)]), Color("#141418"))
		# The hill of the great houses: its own wall round the top, pale fronts, the black house.
		var ring := PackedVector2Array()
		for k in 11:
			var rx := 254.0 + k * 4.8
			ring.append(Vector2(rx, _aub_hill(rx) + 8))
		for k in range(10, -1, -1):
			var rx := 254.0 + k * 4.8
			ring.append(Vector2(rx, _aub_hill(rx) + 2))
		draw_colored_polygon(ring, Color("#4a4a50"))
		for gh in [[258.0, 9.0, 10.0], [268.0, 8.0, 13.0], [291.0, 9.0, 11.0]]:
			var gy := _aub_hill(gh[0] + gh[1] / 2.0) + 3
			_card(PackedVector2Array([Vector2(gh[0], gy), Vector2(gh[0], gy - gh[2]), Vector2(gh[0] + gh[1], gy - gh[2]), Vector2(gh[0] + gh[1], gy)]), Color("#86868c"))
			draw_rect(Rect2(gh[0] + 3, gy - gh[2] + 3, 2, 3), Color("#e8a850"))
		var mh := Vector2(278, _aub_hill(278) + 2)   # House Morvane: black, and its old tower
		_card(PackedVector2Array([mh + Vector2(-4, 0), mh + Vector2(-4, -16), mh + Vector2(9, -16), mh + Vector2(9, 0)]), Color("#0e0e10"))
		_card(PackedVector2Array([mh + Vector2(0, -14), mh + Vector2(0, -52), mh + Vector2(6, -52), mh + Vector2(6, -14)]), Color("#0e0e10"))
		draw_colored_polygon(PackedVector2Array([mh + Vector2(-1, -52), mh + Vector2(3, -66), mh + Vector2(7, -52)]), Color("#0e0e10"))
		var gl := 0.8 + 0.2 * sin(t * 4.0)
		draw_circle(mh + Vector2(3, -44), 4, Color(1.0, 0.5, 0.2, 0.25 * gl))
		draw_rect(Rect2(mh + Vector2(2, -46), Vector2(2, 4)), Color(1.0, 0.55, 0.25, gl))
		# The city wall along the river, and the river gate.
		var wall := PackedVector2Array([Vector2(20, 256)])
		for k in 39:
			var wx := 20 + k * 10.0
			wall.append(Vector2(wx, 240))
			wall.append(Vector2(wx + 5, 240))
			wall.append(Vector2(wx + 5, 244))
			wall.append(Vector2(wx + 10, 244))
		wall.append(Vector2(410, 256))
		_card(wall, Color("#16161a"))
		var gate := Vector2(150, 256)
		_card(PackedVector2Array([gate + Vector2(-12, 0), gate + Vector2(-12, -28), gate + Vector2(12, -28), gate + Vector2(12, 0)]), Color("#1c1c20"))
		draw_colored_polygon(PackedVector2Array([gate + Vector2(-5, 0), gate + Vector2(-5, -12), gate + Vector2(0, -18), gate + Vector2(5, -12), gate + Vector2(5, 0)]), Color("#3a3020"))
		# The Aube, running past the walls to the sea.
		_card(PackedVector2Array([Vector2(0, 262), Vector2(150, 258), Vector2(300, 252), Vector2(W, 246), Vector2(W, 268), Vector2(300, 272), Vector2(140, 276), Vector2(0, 282)]), Color("#3a4448"))
		for k in 6:
			var rx := fmod(k * 80.0 + t * 14.0, W)
			draw_line(Vector2(rx, 266 - rx * 0.03), Vector2(rx + 20, 265 - rx * 0.03), Color("#56646a"), 1.0)
		# Smoke from ten thousand chimneys, gathering into a brown haze over the roofs.
		for k in 26:
			var sx := 34.0 + k * 15.0
			if sx > 252 and sx < 304:
				continue
			var sy := _aub_hill(sx) - 14
			for j in 3:
				var a := fmod(t * 0.22 + j * 0.33 + k * 0.071, 1.0)
				draw_circle(Vector2(sx + a * 18.0, sy - a * 44.0), 1 + a * 4, Color(0.4, 0.36, 0.32, 0.18 * (1.0 - a)))
		for k in 3:   # the haze they make, lying over the roofs
			draw_colored_polygon(_ellipse(Vector2(120 + k * 110, 118 + k * 6), 110, 14, 18), Color(0.32, 0.28, 0.24, 0.1 + 0.06 * smoothstep(0.0, 6.0, t)))
		# Crows wheeling over a spire.
		var cc: Vector2 = spires[1] if spires.size() > 1 else Vector2(180, 120)
		for k in 5:
			var a := t * (0.9 + k * 0.1) + k * 1.3
			var cp := cc + Vector2(cos(a) * (18 + k * 5), -30 + sin(a) * 8)
			var wf := sin(t * 10.0 + k) * 2.0
			draw_polyline(PackedVector2Array([cp + Vector2(-4, -wf), cp, cp + Vector2(4, -wf)]), Color("#0c0c0e"), 1.5)
		# The road across the moor to the river gate, and the company on it.
		var road := PackedVector2Array()
		for k in 21:
			var f := k / 20.0
			road.append(Vector2(lerpf(330.0, gate.x, f) + sin(f * PI * 1.6) * 50.0 * (1.0 - f), lerpf(300.0, 280.0, f)))
		# The rise the party comes over: the near ground sinks as they crest it.
		var crest := 1.0 - smoothstep(0.0, 1.8, t)
		var moor := PackedVector2Array([Vector2(0, 278 + 0), Vector2(120, 282), Vector2(260, 276), Vector2(W, 280), Vector2(W, H), Vector2(0, H)])
		_card(moor, Color("#24241e"))
		for k in road.size() - 1:
			draw_line(road[k], road[k + 1], Color("#4a4434"), lerpf(14.0, 4.0, float(k) / road.size()))
		var go := clampf(t / 6.6, 0.0, 1.0)
		for m in 5:
			var f := clampf(0.08 + go * 0.4 - m * 0.04, 0.0, 1.0)
			var idx := int(f * 20.0)
			var p := road[idx].lerp(road[mini(idx + 1, 20)], f * 20.0 - idx)
			var bob := absf(sin(t * 6.0 + m)) * 1.0
			draw_line(p + Vector2(0, -bob), p + Vector2(0, -11 - bob), Color("#0c0c0c"), 3.5)
			draw_circle(p + Vector2(0, -13 - bob), 2.5, Color("#0c0c0c"))
		# A crooked dead tree and a milestone by the road.
		draw_polyline(PackedVector2Array([Vector2(40, 300), Vector2(46, 250), Vector2(36, 226), Vector2(30, 214)]), Color("#0e0e0c"), 5.0)
		draw_polyline(PackedVector2Array([Vector2(44, 256), Vector2(62, 236), Vector2(70, 238)]), Color("#0e0e0c"), 3.0)
		draw_polyline(PackedVector2Array([Vector2(38, 230), Vector2(20, 220)]), Color("#0e0e0c"), 2.0)
		# The crest of the rise, in front of everything, sinking away.
		_card(PackedVector2Array([Vector2(0, H - 150 * crest + 10), Vector2(140, H - 170 * crest + 10), Vector2(300, H - 160 * crest + 10), Vector2(W, H - 175 * crest + 10), Vector2(W, H + 10), Vector2(0, H + 10)]), Color("#141410"))
		# Rain, slanting.
		for k in 70:
			var rx := fmod(k * 37.0 + t * 120.0, W + 40) - 20
			var ry := fmod(k * 53.0 + t * 380.0, H + 20) - 10
			draw_line(Vector2(rx, ry), Vector2(rx - 4, ry + 12), Color(0.7, 0.72, 0.78, 0.22), 1.0)
		if fmod(t, 4.3) > 4.15:   # far lightning, once
			draw_rect(Rect2(0, 0, W, H), Color(0.9, 0.9, 1.0, 0.12))
		for i in 23:
			draw_rect(Rect2(i * 20.0, 0, 20, 3 + (i * 7) % 4), Color("#1a120a"))
			draw_rect(Rect2(i * 20.0, H - 3 - (i * 5) % 4, 20, 8), Color("#1a120a"))
