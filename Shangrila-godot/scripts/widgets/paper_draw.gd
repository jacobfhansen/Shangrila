class_name PaperDraw
extends RefCounted
## Drawing in cut paper on a canvas (the town plans, the dungeon map): pieces of coloured paper
## laid on a cream sheet, each with its soft shadow, a red paper arrow for the party, names on
## slips of paper. See IDEAS.md, "Papercut everywhere".

const SHADOW := Color(0.08, 0.05, 0.03, 0.36)
const SHEET := Color("#ece2c4")
const INK := Color("#3a2410")


## The cream sheet the map is drawn on, with a darker card showing round its edge.
static func sheet(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color("#7a5a36"))
	ci.draw_texture_rect(Ui.tex("paper_sheet"), r.grow(-3), true)


## A piece of paper (a polygon) and its shadow, `lift` times the usual height off the sheet.
static func piece(ci: CanvasItem, pts: PackedVector2Array, col: Color, lift := 1.0) -> void:
	ci.draw_colored_polygon(shifted(pts, Vector2(1.4, 1.9) * lift), SHADOW)
	ci.draw_colored_polygon(pts, col)


static func shifted(pts: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in pts:
		out.append(q + by)
	return out


static func box_pts(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


## Many rectangles cut as one piece: all their shadows first, then all of them, so that
## neighbours join without seams (houses along a street, the passages of a level).
static func blocks(ci: CanvasItem, rects: Array, col: Color, lift := 1.0) -> void:
	for r: Rect2 in rects:
		ci.draw_rect(Rect2(r.position + Vector2(1.4, 1.9) * lift, r.size), SHADOW)
	for r: Rect2 in rects:
		ci.draw_rect(r, col)


## The party: a red paper arrow pointing the way it faces.
static func arrow(ci: CanvasItem, at: Vector2, dir: Vector2, s: float) -> void:
	var side := Vector2(-dir.y, dir.x)
	piece(ci, PackedVector2Array([at + dir * s * 0.6, at + side * s * 0.42 - dir * s * 0.32, at - dir * s * 0.12,
		at - side * s * 0.42 - dir * s * 0.32]), Color("#c02818"), 1.3)


## A red-headed pin stuck in the sheet (a place you can go to).
static func pin(ci: CanvasItem, at: Vector2) -> void:
	var head := at + Vector2(0, -9)
	ci.draw_line(at, head, Color("#8a9098"), 1.6, true)
	ci.draw_circle(head + Vector2(1.2, 1.6), 5.0, Color(0, 0, 0, 0.3))
	ci.draw_circle(head, 5.0, Color("#b8281a"))
	ci.draw_circle(head + Vector2(-1.5, -1.8), 1.6, Color(1, 0.8, 0.7, 0.8))


## A name on a slip of paper, its left end at `at` (the text's baseline).
static func slip(ci: CanvasItem, font: Font, text: String, at: Vector2, fsize := 12) -> void:
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
	var r := Rect2(at + Vector2(-4, -fsize + 1), Vector2(w + 8, fsize + 4))
	piece(ci, box_pts(r), Color("#f6eed6"), 0.8)
	ci.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, INK)


## The width a slip takes.
static func slip_w(font: Font, text: String, fsize := 12) -> float:
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x + 8
