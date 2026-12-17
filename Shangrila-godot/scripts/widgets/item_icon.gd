class_name ItemIcon
extends Control
## Draws an item icon procedurally. The original 32x32 PICT icons (400-430) did not survive,
## so every item gets a small vector drawing instead.

var item_id := 0:
	set(v):
		item_id = v
		queue_redraw()

const WOOD := Color("#7a5228")
const STEEL := Color("#c8ccd4")
const DARK := Color("#20140a")
const GOLDC := Color("#d4a830")


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ell(c: Vector2, rx: float, ry: float, n := 20) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func _poly(pts: Array, col: Color, outline := true) -> void:
	var p := PackedVector2Array(pts)
	draw_colored_polygon(p, col)
	if outline:
		var o := p.duplicate()
		o.append(p[0])
		draw_polyline(o, col.darkened(0.55), 1.0, true)


func _draw() -> void:
	if item_id == 0:
		return
	var it := Game.item(item_id)
	if it.is_empty():
		return
	var c: Color = it.col
	draw_set_transform(Vector2.ZERO, 0.0, size / 32.0)
	if _look(it.get("look", ""), c):
		return
	match it.shape:
		"sword":
			_poly([Vector2(10, 21), Vector2(25, 5), Vector2(27, 7), Vector2(12, 23)], c)
			draw_line(Vector2(6, 18), Vector2(15, 27), GOLDC, 2.5)
			draw_line(Vector2(10, 22), Vector2(5, 27), WOOD, 3)
			draw_circle(Vector2(4.5, 27.5), 2, GOLDC)
		"knife":
			_poly([Vector2(13, 19), Vector2(25, 8), Vector2(24, 12), Vector2(15, 21)], c)
			draw_line(Vector2(14, 20), Vector2(7, 26), Color("#4a3020"), 4)
		"axe":
			draw_line(Vector2(9, 29), Vector2(20, 4), WOOD, 3)
			_poly([Vector2(17, 6), Vector2(27, 3), Vector2(29, 15), Vector2(19, 12)], c)
		"bardiche":
			draw_line(Vector2(5, 31), Vector2(23, 2), WOOD, 2.5)
			_poly([Vector2(19, 4), Vector2(27, 2), Vector2(29, 18), Vector2(22, 15), Vector2(20, 9)], c)
		"mace":
			draw_line(Vector2(7, 29), Vector2(18, 12), WOOD, 3)
			for a in 8:
				var d := Vector2.from_angle(TAU * a / 8.0)
				draw_line(Vector2(20, 10) + d * 5, Vector2(20, 10) + d * 8, c.darkened(0.2), 2)
			draw_circle(Vector2(20, 10), 6, c)
		"sigil_crown", "sigil_chain", "sigil_wave":
			draw_circle(Vector2(16, 16), 12, c)
			draw_arc(Vector2(16, 16), 12, 0, TAU, 24, c.lightened(0.3), 1.5)
			var mark := c.lightened(0.55)
			match it.shape:
				"sigil_crown":
					draw_polyline(PackedVector2Array([Vector2(9, 20), Vector2(9, 13), Vector2(12.5, 16), Vector2(16, 10),
						Vector2(19.5, 16), Vector2(23, 13), Vector2(23, 20), Vector2(9, 20)]), mark, 1.6)
				"sigil_chain":
					for k in 3:
						draw_arc(Vector2(10 + k * 6, 16), 3.5, 0, TAU, 12, mark, 1.6)
				"sigil_wave":
					for k in 3:
						var pts := PackedVector2Array()
						for i in 9:
							pts.append(Vector2(8 + i * 2, 11 + k * 5 + sin(i * 1.2) * 1.5))
						draw_polyline(pts, mark, 1.4)
		"charm":
			# A shell fish swallowing its tail, on a cord.
			draw_arc(Vector2(16, 10), 9, PI * 0.15, PI * 0.85, 12, Color("#6a7a50"), 1.5)
			draw_arc(Vector2(16, 20), 7, 0, TAU * 0.85, 18, c, 3)
			_poly([Vector2(21, 15), Vector2(25, 12), Vector2(24, 18)], c)
			draw_circle(Vector2(12, 18), 1, Color("#303030"))
		"pearls":
			for k in 7:
				var pc: Color = [c, Color("#e8c8c8"), Color("#404048")][k % 3]
				draw_circle(Vector2(9 + (k % 4) * 5 + (k / 4) * 2.5, 13 + (k / 4) * 6), 3, pc)
				draw_circle(Vector2(8 + (k % 4) * 5 + (k / 4) * 2.5, 12 + (k / 4) * 6), 1, Color(1, 1, 1, 0.8))
		"comb":
			_poly([Vector2(5, 10), Vector2(27, 10), Vector2(27, 15), Vector2(5, 15)], c)
			for k in 10:
				draw_line(Vector2(6.5 + k * 2.2, 15), Vector2(6.5 + k * 2.2, 26), c, 1.2)
			draw_arc(Vector2(16, 12), 3, 0, TAU, 10, c.darkened(0.4), 1)
		"ring":
			draw_arc(Vector2(16, 19), 8, 0, TAU, 20, Color("#d8d0b8"), 3)
			draw_circle(Vector2(16, 10), 4.5, c)
			draw_circle(Vector2(14.5, 8.5), 1.3, Color(1, 1, 1, 0.7))
		"spear":
			draw_line(Vector2(6, 30), Vector2(23, 7), WOOD, 2.5)
			_poly([Vector2(21, 9), Vector2(29, 1), Vector2(25, 11)], c)
			draw_line(Vector2(19, 11), Vector2(23, 13), c.darkened(0.3), 2)
		"staff":
			draw_line(Vector2(7, 30), Vector2(24, 3), c, 3)
			draw_circle(Vector2(24.5, 3), 2.5, c.lightened(0.2))
		"bow":
			draw_arc(Vector2(4, 16), 14, -1.15, 1.15, 18, c, 2.5)
			var a := Vector2(4, 16) + Vector2.from_angle(-1.15) * 14
			var b := Vector2(4, 16) + Vector2.from_angle(1.15) * 14
			draw_line(a, b, Color("#e8e0c8"), 1)
		"quiver":
			_poly([Vector2(9, 10), Vector2(17, 6), Vector2(25, 24), Vector2(17, 28)], c)
			for i in 3:
				var base := Vector2(11 + i * 2.5, 9 - i * 1.2)
				draw_line(base, base + Vector2(-3, -6), Color("#e0d0b0"), 1)
				draw_line(base + Vector2(-3, -6), base + Vector2(-1, -7), Color("#c03020"), 2)
		"arrow":
			draw_line(Vector2(6, 26), Vector2(25, 7), c, 1.5)
			_poly([Vector2(27, 5), Vector2(21, 7), Vector2(25, 11)], STEEL)
			draw_line(Vector2(6, 26), Vector2(4, 22), Color("#c03020"), 2)
			draw_line(Vector2(6, 26), Vector2(10, 28), Color("#c03020"), 2)
		"helmet":
			var dome := [Vector2(5, 22)]
			for i in 13:
				dome.append(Vector2(16, 22) + Vector2.from_angle(PI + PI * i / 12.0) * 11)
			_poly(dome, c)
			draw_rect(Rect2(4, 21, 24, 4), c.darkened(0.25))
			draw_rect(Rect2(15, 12, 2.5, 15), c.darkened(0.35))
		"hat":
			_poly(_ell(Vector2(16, 25), 14, 3.5), c.darkened(0.2))
			_poly([Vector2(17, 2), Vector2(24, 25), Vector2(8, 25)], c)
			draw_circle(Vector2(15, 15), 1.5, GOLDC)
			draw_circle(Vector2(18, 20), 1, GOLDC)
		"shirt":
			_poly([Vector2(9, 6), Vector2(13, 4), Vector2(16, 7), Vector2(19, 4), Vector2(23, 6), Vector2(29, 12),
				Vector2(25, 16), Vector2(23, 13), Vector2(23, 28), Vector2(9, 28), Vector2(9, 13), Vector2(7, 16), Vector2(3, 12)], c)
		"robe":
			_poly([Vector2(11, 4), Vector2(16, 6), Vector2(21, 4), Vector2(28, 14), Vector2(25, 17), Vector2(22, 13),
				Vector2(27, 30), Vector2(5, 30), Vector2(10, 13), Vector2(7, 17), Vector2(4, 14)], c)
			draw_line(Vector2(9, 17), Vector2(23, 17), GOLDC, 1.5)
		"armor":
			_poly([Vector2(7, 6), Vector2(13, 4), Vector2(16, 8), Vector2(19, 4), Vector2(25, 6), Vector2(25, 27),
				Vector2(7, 27)], c)
			for y in [11, 16, 21]:
				for x in [11, 16, 21]:
					draw_circle(Vector2(x, y), 1, Color("#d8d0b0"))
		"pants":
			_poly([Vector2(9, 4), Vector2(23, 4), Vector2(25, 29), Vector2(18, 29), Vector2(16, 12), Vector2(14, 29), Vector2(7, 29)], c)
		"boots":
			_poly([Vector2(8, 3), Vector2(17, 3), Vector2(17, 19), Vector2(28, 22), Vector2(28, 28), Vector2(8, 28)], c)
			draw_rect(Rect2(8, 26, 20, 2.5), DARK)
		"sandals":
			_poly(_ell(Vector2(16, 20), 12, 5), c)
			draw_line(Vector2(8, 17), Vector2(14, 23), Color("#6a4020"), 2)
			draw_line(Vector2(16, 15), Vector2(20, 25), Color("#6a4020"), 2)
		"shoes":
			_poly([Vector2(4, 19), Vector2(14, 15), Vector2(20, 17), Vector2(28, 21), Vector2(28, 26), Vector2(4, 26)], c)
		"shield":
			_poly([Vector2(6, 5), Vector2(26, 5), Vector2(26, 15), Vector2(16, 29), Vector2(6, 15)], c)
			draw_line(Vector2(16, 6), Vector2(16, 27), STEEL.darkened(0.3), 2)
			draw_line(Vector2(7, 12), Vector2(25, 12), STEEL.darkened(0.3), 2)
		"sack":
			_poly([Vector2(11, 10), Vector2(21, 10), Vector2(27, 22), Vector2(23, 28), Vector2(9, 28), Vector2(5, 22)], c)
			_poly([Vector2(12, 4), Vector2(20, 4), Vector2(18, 10), Vector2(14, 10)], c.lightened(0.1))
			draw_line(Vector2(11, 10), Vector2(21, 10), Color("#4a3020"), 2)
		"book":
			draw_rect(Rect2(8, 5, 18, 23), Color("#f0e8d0"))
			draw_rect(Rect2(6, 4, 18, 23), c)
			draw_circle(Vector2(15, 15), 4, GOLDC)
			draw_circle(Vector2(15, 15), 2.5, c)
		"symbol":
			draw_arc(Vector2(16, 6), 9, 0.3, PI - 0.3, 14, Color("#b0b0b0"), 1)
			draw_rect(Rect2(14.5, 12, 3, 17), c)
			draw_rect(Rect2(10, 16, 12, 3), c)
		"flask":
			_poly(_ell(Vector2(16, 21), 8, 8), c)
			draw_rect(Rect2(13, 6, 6, 9), c.lightened(0.3))
			draw_rect(Rect2(12.5, 3, 7, 4), WOOD)
		"kit":
			draw_rect(Rect2(5, 9, 22, 17), c)
			draw_rect(Rect2(5, 9, 22, 17), c.darkened(0.5), false, 1)
			draw_rect(Rect2(14, 11, 4, 13), Color("#c02020"))
			draw_rect(Rect2(10, 15.5, 12, 4), Color("#c02020"))
		"lockpick":
			draw_rect(Rect2(4, 12, 24, 15), c)
			draw_circle(Vector2(11, 8), 4, STEEL)
			draw_circle(Vector2(11, 8), 2, c)
			draw_line(Vector2(15, 8), Vector2(26, 8), STEEL, 2)
			draw_line(Vector2(23, 8), Vector2(23, 11), STEEL, 2)
		"rope":
			for r in [11, 8, 5]:
				draw_arc(Vector2(16, 17), r, 0, TAU, 24, c, 2.5)
			draw_line(Vector2(27, 17), Vector2(29, 28), c, 2.5)
		"leaf":
			_poly([Vector2(5, 27), Vector2(10, 12), Vector2(20, 5), Vector2(28, 4), Vector2(26, 14), Vector2(19, 23)], c)
			draw_line(Vector2(5, 27), Vector2(24, 8), c.darkened(0.4), 1.2)
		"root":
			draw_polyline(PackedVector2Array([Vector2(14, 3), Vector2(17, 9), Vector2(13, 16), Vector2(17, 23), Vector2(14, 30)]), c, 3.5)
			draw_line(Vector2(15, 13), Vector2(8, 18), c, 2)
			draw_line(Vector2(16, 20), Vector2(23, 25), c, 2)
			draw_circle(Vector2(14, 4), 3, Color("#50a040"))
		"cheese":
			_poly([Vector2(4, 24), Vector2(26, 10), Vector2(29, 24)], c)
			_poly([Vector2(4, 24), Vector2(29, 24), Vector2(29, 28), Vector2(4, 28)], c.darkened(0.15))
			for h in [Vector2(20, 19), Vector2(25, 21), Vector2(15, 22)]:
				draw_circle(h, 1.4, c.darkened(0.35))
		"bread":
			draw_colored_polygon(_ell(Vector2(16, 19), 13, 8), c)
			draw_colored_polygon(_ell(Vector2(16, 16), 11, 6), c.lightened(0.12))
			for x in [9, 15, 21]:
				draw_line(Vector2(x, 13), Vector2(x + 3, 19), c.darkened(0.35), 1.4)
		"fish":
			draw_colored_polygon(_ell(Vector2(14, 17), 10, 5), c)
			_poly([Vector2(22, 17), Vector2(29, 11), Vector2(29, 23)], c.darkened(0.15))
			draw_circle(Vector2(8, 16), 1.3, c.darkened(0.6))
			for x in [12, 16, 20]:
				draw_line(Vector2(x, 13), Vector2(x - 1, 21), c.darkened(0.25), 1.0)
		"stonehead":
			_poly([Vector2(9, 12), Vector2(11, 7), Vector2(13, 10), Vector2(16, 5), Vector2(19, 10), Vector2(21, 7),
				Vector2(23, 12)], c.lightened(0.15))
			draw_colored_polygon(_ell(Vector2(16, 19), 8, 9), c)
			draw_line(Vector2(12, 18), Vector2(14.5, 18), c.darkened(0.45), 1.2)
			draw_line(Vector2(17.5, 18), Vector2(20, 18), c.darkened(0.45), 1.2)
			draw_line(Vector2(16, 19), Vector2(15.5, 23), c.darkened(0.35), 1.0)
			draw_line(Vector2(13.5, 25), Vector2(18.5, 25), c.darkened(0.45), 1.0)
			_poly([Vector2(10, 28), Vector2(22, 28), Vector2(21, 30), Vector2(11, 30)], c.darkened(0.25))
		"letter":
			_poly([Vector2(5, 9), Vector2(27, 9), Vector2(27, 24), Vector2(5, 24)], c)
			draw_polyline(PackedVector2Array([Vector2(5, 9), Vector2(16, 18), Vector2(27, 9)]), c.darkened(0.4), 1.0)
			draw_circle(Vector2(16, 18), 3, Color("#a02018"))
		"page":
			_poly([Vector2(8, 4), Vector2(22, 4), Vector2(25, 8), Vector2(24, 29), Vector2(9, 28)], c)
			for i in 5:
				draw_line(Vector2(11, 9 + i * 4), Vector2(21, 9 + i * 4), c.darkened(0.45), 1.0)
			draw_line(Vector2(11, 17), Vector2(21, 17), Color("#8a2018"), 1.4)
		"bag":
			_poly([Vector2(6, 12), Vector2(26, 12), Vector2(27, 27), Vector2(5, 27)], c)
			_poly([Vector2(6, 12), Vector2(26, 12), Vector2(24, 19), Vector2(8, 19)], c.lightened(0.12))
			draw_arc(Vector2(16, 12), 7, PI, TAU, 12, c.darkened(0.4), 2)
			_poly([Vector2(20, 22), Vector2(25, 21), Vector2(24, 25)], c.darkened(0.3), false)
		"chip":
			draw_colored_polygon(_ell(Vector2(16, 17), 11, 11), Color(c, 0.18))
			_poly([Vector2(11, 11), Vector2(19, 8), Vector2(23, 15), Vector2(20, 24), Vector2(12, 22), Vector2(9, 16)], c)
			draw_line(Vector2(13, 13), Vector2(19, 11), c.lightened(0.5), 1.0)
		"pick":
			draw_line(Vector2(9, 29), Vector2(19, 5), WOOD, 3)
			draw_polyline(PackedVector2Array([Vector2(5, 10), Vector2(12, 5), Vector2(19, 4), Vector2(26, 6), Vector2(30, 11)]), c, 3.5)
		"cap":
			draw_colored_polygon(_ell(Vector2(16, 18), 11, 8), c)
			_poly([Vector2(5, 19), Vector2(27, 19), Vector2(28, 23), Vector2(4, 23)], c.darkened(0.25))
			draw_line(Vector2(16, 10), Vector2(16, 19), c.darkened(0.4), 1.0)
		"lamp":
			_poly([Vector2(11, 12), Vector2(21, 12), Vector2(22, 26), Vector2(10, 26)], c)
			_poly([Vector2(13, 14), Vector2(19, 14), Vector2(19, 23), Vector2(13, 23)], Color("#f8e8a0"), false)
			draw_circle(Vector2(16, 19), 2.2, Color("#ffb040"))
			draw_arc(Vector2(16, 10), 4, PI, TAU, 10, c.darkened(0.3), 2)
		"key":
			draw_circle(Vector2(9, 16), 5, c)
			draw_circle(Vector2(9, 16), 2, Color(0, 0, 0, 0.6))
			draw_line(Vector2(13, 16), Vector2(28, 16), c, 3)
			draw_line(Vector2(24, 16), Vector2(24, 21), c, 2.5)
			draw_line(Vector2(28, 16), Vector2(28, 22), c, 2.5)
		"crank":
			draw_line(Vector2(6, 26), Vector2(16, 16), c, 4)
			draw_line(Vector2(16, 16), Vector2(26, 16), c, 4)
			draw_line(Vector2(26, 16), Vector2(26, 6), c, 4)
			_poly([Vector2(3, 24), Vector2(8, 29), Vector2(5, 31), Vector2(1, 27)], WOOD)
		"ore":
			_poly([Vector2(7, 14), Vector2(15, 7), Vector2(25, 10), Vector2(28, 20), Vector2(19, 27), Vector2(8, 24)], c.darkened(0.3))
			for pt in [Vector2(12, 14), Vector2(18, 12), Vector2(22, 19), Vector2(14, 21), Vector2(20, 23)]:
				draw_circle(pt, 1.6, c.lightened(0.5))
			draw_circle(Vector2(17, 17), 1.4, Color("#e8c060"))
		"seal":
			draw_arc(Vector2(16, 20), 8, 0, TAU, 20, c, 3)
			_poly([Vector2(11, 5), Vector2(21, 5), Vector2(22, 13), Vector2(10, 13)], c)
			draw_line(Vector2(16, 6), Vector2(16, 12), c.darkened(0.45), 1.5)
		_:
			draw_circle(Vector2(16, 16), 10, c)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if it.get("quest", false):
		# Quest items carry a small gold star: they can't be dropped or sold.
		var s := size.x / 32.0
		var star := PackedVector2Array()
		for i in 10:
			var r := (4.0 if i % 2 == 0 else 1.8) * s
			var a := -PI / 2 + PI * i / 5.0
			star.append(Vector2(size.x - 5 * s, 5 * s) + Vector2(cos(a), sin(a)) * r)
		draw_colored_polygon(star, GOLDC)
		var o := star.duplicate()
		o.append(star[0])
		draw_polyline(o, DARK, 1.0, true)


## Items that share a shape but should not look alike: each has its own drawing, picked by the
## item's "look" (Game._make_items). Returns false when there is none, for the shape's drawing.
func _look(look: String, c: Color) -> bool:
	match look:
		"steel_sword":
			# Broad and plain: a wide blade with a fuller down it, a straight steel guard with
			# knobbed ends, a leather-wrapped grip and a round steel pommel.
			_poly([Vector2(9, 19), Vector2(23, 4), Vector2(28, 3), Vector2(27, 8), Vector2(13, 23)], c)
			draw_line(Vector2(12, 20), Vector2(25, 6), c.darkened(0.3), 1.0)
			draw_line(Vector2(5, 17), Vector2(15, 27), STEEL.darkened(0.15), 3.0)
			draw_circle(Vector2(5, 17), 1.8, STEEL.darkened(0.15))
			draw_circle(Vector2(15, 27), 1.8, STEEL.darkened(0.15))
			draw_line(Vector2(10, 22), Vector2(5, 27), Color("#3a2414"), 3.5)
			for k in 3:
				var q := Vector2(9.2, 22.8) - Vector2(1.3, -1.3) * k
				draw_line(q + Vector2(-1.4, -1.4), q + Vector2(1.4, 1.4), Color("#6a4a2a"), 0.8)
			draw_circle(Vector2(4, 28), 2.4, STEEL)
		"jailer_blade":
			# Old and cold: a long narrow blade with a cold blue line down it, a black iron guard
			# bent toward the blade, and a ring for a pommel, like a jailer's key ring.
			_poly([Vector2(11, 20), Vector2(27, 3), Vector2(29, 3), Vector2(13, 22)], c)
			draw_line(Vector2(13, 20), Vector2(27, 4.5), Color("#a8d8ff"), 0.8)
			draw_polyline(PackedVector2Array([Vector2(7, 14), Vector2(8, 18), Vector2(11, 21), Vector2(14, 24),
				Vector2(18, 25)]), Color("#2a2a30"), 2.4)
			draw_line(Vector2(11, 21), Vector2(6, 26), Color("#2a2a30"), 3)
			draw_arc(Vector2(4.5, 27.5), 2.6, 0, TAU, 14, Color("#2a2a30"), 1.6)
		"steel_cap":
			# A close, low cap of bright steel: no nose guard, a riveted band, a little brim.
			var cap := [Vector2(6, 22)]
			for i in 13:
				cap.append(Vector2(16, 22) + Vector2.from_angle(PI + PI * i / 12.0) * Vector2(10, 8))
			_poly(cap, c)
			draw_arc(Vector2(13, 18), 4, PI * 1.1, PI * 1.5, 6, c.lightened(0.5), 1.2)   # shine
			_poly([Vector2(3, 22), Vector2(29, 22), Vector2(27, 25), Vector2(5, 25)], c.darkened(0.2))
			for x in [8, 12, 16, 20, 24]:
				draw_circle(Vector2(x, 20.5), 0.9, c.darkened(0.5))
		"round_shield":
			# Oak planks in a round, an iron rim and an iron boss.
			_poly(_ell(Vector2(16, 16), 13, 13, 24), c)
			for x in [11, 16, 21]:
				draw_line(Vector2(x, 4), Vector2(x, 28), c.darkened(0.35), 1.0)
			draw_arc(Vector2(16, 16), 12.5, 0, TAU, 28, Color("#5a5a60"), 2.0)
			draw_circle(Vector2(16, 16), 4, Color("#8a8f99"))
			draw_circle(Vector2(15, 15), 1.4, Color("#c8ccd4"))
		"ward_shield":
			# The kite shield, its face etched with a ring of old warding lines.
			_poly([Vector2(6, 4), Vector2(26, 4), Vector2(26, 15), Vector2(16, 29), Vector2(6, 15)], c)
			var ink := Color("#cfe8ff")
			draw_arc(Vector2(16, 13), 6, 0, TAU, 20, ink, 1.0)
			for k in 6:
				var d := Vector2.from_angle(TAU * k / 6.0 - PI / 2)
				draw_line(Vector2(16, 13) + d * 6, Vector2(16, 13) + d * 8.5, ink, 1.0)
			draw_line(Vector2(16, 9), Vector2(16, 17), ink, 1.0)
			draw_line(Vector2(13, 11), Vector2(19, 15), ink, 1.0)
			draw_line(Vector2(16, 21), Vector2(16, 26), ink, 1.0)
		"shell_shield":
			# Plates of river-turtle shell laid on a wicker oval.
			_poly(_ell(Vector2(16, 16), 12, 14, 24), Color("#a08850"))
			for i in 12:   # the wicker showing at the rim
				var d := Vector2.from_angle(TAU * i / 12.0)
				draw_line(Vector2(16, 16) + d * Vector2(10, 12), Vector2(16, 16) + d * Vector2(12, 14), Color("#6a5228"), 1.0)
			var plates := [Vector2(16, 9), Vector2(11, 14), Vector2(21, 14), Vector2(16, 17), Vector2(11, 21), Vector2(21, 21), Vector2(16, 24)]
			for q in plates:
				var hexp := []
				for k in 6:
					hexp.append(q + Vector2.from_angle(TAU * k / 6.0) * 3.6)
				_poly(hexp, c)
		"hooded_robe":
			# Heavy wool, long and plain, its hood thrown back over the shoulders; a cord belt.
			_poly([Vector2(10, 5), Vector2(22, 5), Vector2(29, 15), Vector2(25, 18), Vector2(22, 14),
				Vector2(27, 30), Vector2(5, 30), Vector2(10, 14), Vector2(7, 18), Vector2(3, 15)], c)
			_poly(_ell(Vector2(16, 6), 7, 4.5, 16), c.darkened(0.3))   # the hood
			draw_line(Vector2(13, 17), Vector2(12, 29), c.darkened(0.35), 1.0)   # folds
			draw_line(Vector2(19, 17), Vector2(21, 29), c.darkened(0.35), 1.0)
			draw_line(Vector2(9, 17), Vector2(23, 17), Color("#c0a070"), 1.2)
			draw_line(Vector2(15, 17), Vector2(14, 23), Color("#c0a070"), 1.0)
		"leather_pants":
			# Boiled leather: stitched seams down the legs and a lace at the waist.
			_poly([Vector2(9, 4), Vector2(23, 4), Vector2(25, 29), Vector2(18, 29), Vector2(16, 12), Vector2(14, 29), Vector2(7, 29)], c)
			draw_rect(Rect2(9, 4, 14, 3), c.darkened(0.3))
			draw_line(Vector2(14, 5.5), Vector2(18, 5.5), Color("#e0c890"), 1.0)
			for k in 5:
				draw_line(Vector2(9.5 + k * 0.4, 10 + k * 4), Vector2(9.7 + k * 0.4, 12 + k * 4), c.lightened(0.45), 0.8)
				draw_line(Vector2(22.5 - k * 0.4 + 1, 10 + k * 4), Vector2(22.3 - k * 0.4 + 1, 12 + k * 4), c.lightened(0.45), 0.8)
		"old_page":
			# Brittle and old: a yellowed sheet crumbling at its edges, close lines of an old
			# hand, and the tower-in-chain mark of the jailers.
			_poly([Vector2(7, 5), Vector2(12, 4), Vector2(14, 6), Vector2(19, 3), Vector2(25, 5), Vector2(24, 11),
				Vector2(26, 16), Vector2(24, 22), Vector2(25, 28), Vector2(17, 29), Vector2(14, 27), Vector2(8, 29),
				Vector2(9, 22), Vector2(6, 16), Vector2(8, 10)], c.darkened(0.08))
			for i in 4:
				var pts := PackedVector2Array()
				for k in 7:
					pts.append(Vector2(10 + k * 2, 9 + i * 3.5 + (0.8 if k % 2 else 0.0)))
				draw_polyline(pts, Color("#4a3018"), 0.8)
			draw_arc(Vector2(17, 24), 3, 0, TAU, 12, Color("#5a3a20"), 0.9)
			draw_rect(Rect2(16, 22.5, 2, 3), Color("#5a3a20"))
		_:
			return false
	return true
