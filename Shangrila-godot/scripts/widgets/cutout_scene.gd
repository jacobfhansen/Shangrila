class_name CutoutScene
extends Control
## A short paper-cutout animation over the screen, like a toy theatre: flat layers of card, a
## figure that jerks along on its stick. Played from a scene by the effect "cutout:KIND" (the
## dialogue pauses until it is over); a click or a key skips it. Emits `done`.
## Kinds: "fishman" (Grell's warehouse: the thing rises from behind the barrels, runs for the
## broken grating and drops into it, with a splash).

signal done

## Every cutscene there is (the cutscenes tour plays them all: tools/cutscenes.sh).
const KINDS := ["fishman"]
const PANEL := Rect2(100, 40, 440, 300)
const LENGTH := 4.6

var kind := "fishman"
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
	stage = _Stage.new()
	stage.clip_contents = true   # the lantern's glow stays inside the theatre
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	Ui.place(stage, PANEL)
	modulate.a = 0.0


func _process(delta: float) -> void:
	t += delta
	modulate.a = clampf(minf(t / 0.3, (LENGTH - t) / 0.4), 0.0, 1.0)
	stage.t = t
	stage.queue_redraw()
	if t >= LENGTH:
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
	var t := 0.0

	func _draw() -> void:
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
