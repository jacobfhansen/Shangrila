class_name EdgeGlow
extends Control
## A soft red glow along the edges of the first-person view where wandering monsters are near but
## out of sight: left, right, the bottom for behind, the top for ahead behind a wall (see
## Wanderers.cues). Brighter the nearer; it pulses faster when they are hunting the party.

var cues: Array = []
var _t := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_t += delta
	if not cues.is_empty() or visible:
		queue_redraw()


func _draw() -> void:
	var w := size.x * 0.16
	var best := {}
	for c in cues:
		var pulse := 0.75 + 0.25 * sin(_t * (7.0 if c.hunting else 3.0))
		best[c.side] = maxf(best.get(c.side, 0.0), c.strength * pulse)
	for side in best:
		var a: float = 0.55 * best[side]
		var on := Color(0.85, 0.08, 0.04, a)
		var off := Color(0.85, 0.08, 0.04, 0.0)
		var pts: PackedVector2Array
		match side:
			"left": pts = PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, size.y), Vector2(0, size.y)])
			"right": pts = PackedVector2Array([Vector2(size.x, 0), Vector2(size.x - w, 0), Vector2(size.x - w, size.y), Vector2(size.x, size.y)])
			"behind": pts = PackedVector2Array([Vector2(0, size.y), Vector2(0, size.y - w), Vector2(size.x, size.y - w), Vector2(size.x, size.y)])
			_: pts = PackedVector2Array([Vector2(0, 0), Vector2(0, w), Vector2(size.x, w), Vector2(size.x, 0)])
		draw_polygon(pts, PackedColorArray([on, off, off, on]))
