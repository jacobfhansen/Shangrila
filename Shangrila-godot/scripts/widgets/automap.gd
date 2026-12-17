class_name Automap
extends Control
## Map mode (DrawMap / PulsateLocation): every visited square of the current level of the mines
## (MinesArea), with a pulsating marker for the party. Things you have seen are marked with a symbol:
## a thing is seen once you have stood on its square or beside it, so niches with a chest, lever or
## lift (never stood on) are drawn closed, with their symbol, instead of looking like open passage.
## Under the map, a legend lists the symbols found so far on this level. An open square beside one
## you have walked, not yet walked itself, is pencilled in (a faint wash, a dashed outline): the
## way goes on there.

const WAY := Color(0.12, 0.25, 0.55)
const SAFE := Color(0.15, 0.42, 0.15)
const GOODS := Color(0.5, 0.3, 0.05)
const DANGER := Color(0.6, 0.1, 0.08)
const INK := Color(0.23, 0.14, 0.06)

## Symbol, legend text and colour for each mark, in legend order.
const MARKS := {
	"exit": ["☀", "Way out", WAY], "up": ["▲", "Way up", WAY], "down": ["▼", "Way down", WAY],
	"lift": ["L", "Lift", WAY], "camp": ["C", "Camp", SAFE], "npc": ["@", "Someone", SAFE],
	"chest": ["■", "Chest", GOODS], "chest_done": ["□", "Emptied chest", GOODS],
	"vein": ["◆", "Ore vein", GOODS], "lever": ["/", "Lever", INK], "note": ["§", "Writing", INK],
	"carving": ["○", "Carving", INK], "gate": ["▬", "Blocked way", DANGER],
	"trap": ["×", "Trap", DANGER], "breach": ["X", "The breach", DANGER], "warden": ["!", "Danger", DANGER],
	"door": ["Π", "Sunken door", WAY], "pens": ["≈", "Fish pens", SAFE], "sigil": ["✦", "Something found", GOODS],
	"stone": ["•", "Stepping stone", INK], "basin": ["◎", "The basin", GOODS], "ward_broken": ["⌿", "Broken ward", DANGER],
	"dead": ["†", "The dead", INK], "sea_gate": ["Π", "The sea gate", WAY],
}
const CARVED := ["tomb", "pillar", "words", "carving", "reign", "tally", "drawing", "bricked", "record"]

var pulse := 0.0


func _process(delta: float) -> void:
	if is_visible_in_tree():
		pulse += delta
		queue_redraw()


## The mark for a thing, or "" for none.
static func _mark(lv: int, cell: Vector2i) -> String:
	var ch: String = Game.area_script().char_at(lv, cell)
	var k: String = Game.area_script().kind_of(lv, ch)
	var done: bool = Game.area_script().cleared(lv, ch, cell)
	match k:
		"exit", "up", "down", "lift", "camp", "lever", "note", "breach", "warden", "pens", "stone", "basin", "ward_broken":
			return k
		"shrine_door":
			return "door"
		"sump":
			return "down"
		"body":
			return "dead" if done else "sigil"
		"boat", "remains":
			return "dead"
		"elder":
			return "" if done else "warden"
		"sea_gate":
			return "sea_gate"
		"sigil":
			return "" if done else "sigil"
		"npc":
			return "" if done else "npc"
		"chest":
			return "chest_done" if done else "chest"
		"vein":
			return "" if done else "vein"
		"trap":
			return "trap" if done else ""
		"cart", "air", "door", "water", "ward":
			return "" if done else "gate"
	if k in CARVED:
		return "carving"
	return ""


## A square drawn as rock: rock itself, things set into the rock, and a secret not yet found.
static func _rock(lv: int, cell: Vector2i) -> bool:
	var ch: String = Game.area_script().char_at(lv, cell)
	var k: String = Game.area_script().kind_of(lv, ch)
	return ch == "#" or k in Game.area_script().IN_ROCK or (k == "secret" and not Game.area_script().cleared(lv, ch))


func _draw() -> void:
	var lv := Game.mine_level
	var map: Array = Game.area_script().MAPS[lv - 1]
	var n := Vector2i(map[0].length(), map.size())
	# In cut paper (IDEAS.md, "Papercut everywhere"): the passages walked are pieces of tan card
	# laid on the cream sheet, joined where they meet, so the walls are their cut edges.
	PaperDraw.sheet(self, Rect2(Vector2.ZERO, size))
	var f := get_theme_default_font()

	# What has been seen: visited squares, and the things beside them.
	var seen := {}    # cell -> true: drawn as floor
	var marks := {}   # cell -> mark
	for y in n.y:
		for x in n.x:
			var cell := Vector2i(x, y)
			if not Game.visited.has(Vector3i(x, y, Game.vz())):
				continue
			seen[cell] = true
			var m := _mark(lv, cell)
			if m != "":
				marks[cell] = m
			for d in 4:
				var nb: Vector2i = cell + Game.DIR_VEC[d]
				if nb.x < 0 or nb.y < 0 or nb.x >= n.x or nb.y >= n.y:
					continue
				var nm := _mark(lv, nb)
				if nm == "":
					continue
				marks[nb] = nm
				if not _rock(lv, nb):
					seen[nb] = true
	# The ways on: open squares beside walked ones, not walked or seen themselves.
	var ahead := {}   # cell -> true
	for cell: Vector2i in seen:
		if not Game.visited.has(Vector3i(cell.x, cell.y, Game.vz())):
			continue
		for d in 4:
			var nb: Vector2i = cell + Game.DIR_VEC[d]
			if nb.x < 0 or nb.y < 0 or nb.x >= n.x or nb.y >= n.y or seen.has(nb) or _rock(lv, nb):
				continue
			ahead[nb] = true
	var found := []
	for k in MARKS:
		if k in marks.values():
			found.append(k)
	if not ahead.is_empty():
		found.append("ahead")

	# Room for the legend under the map: three columns.
	var rows := ceili(found.size() / 3.0)
	var legend_h := rows * 13 + (6 if rows > 0 else 0)
	var cs := floorf(minf(size.x - 20, size.y - 34 - legend_h) / maxi(n.x, n.y))
	var o := Vector2((size.x - cs * n.x) / 2.0, 26)

	var floor_rects := []
	for cell: Vector2i in seen:
		floor_rects.append(Rect2(o + Vector2(cell.x * cs, cell.y * cs), Vector2(cs, cs)))
	for cell: Vector2i in ahead:
		_pencilled(Rect2(o + Vector2(cell.x * cs, cell.y * cs), Vector2(cs, cs)), cell, seen)
	PaperDraw.blocks(self, floor_rects, Color("#c9a674"), 0.9)
	for cell: Vector2i in marks:
		var mk: Array = MARKS[marks[cell]]
		var q := o + Vector2(cell.x * cs, cell.y * cs)
		draw_string(f, q + Vector2(0, cs - 1.5), mk[0], HORIZONTAL_ALIGNMENT_CENTER, cs, int(cs) - 1, mk[2])

	# Party marker.
	var c := o + Vector2((Game.pos.x + 0.5) * cs, (Game.pos.y + 0.5) * cs)
	var a := 0.55 + 0.45 * sin(pulse * 6.0)
	var dir := Vector2(Game.DIR_VEC[Game.facing])
	PaperDraw.arrow(self, c, dir, cs * (1.0 + 0.12 * a))
	draw_string(f, Vector2(0, 17), ("The Mines, level %d: %s" % [lv, Game.area_script().NAMES[lv - 1].to_lower()])
		if Game.site == "mines" else Game.area_script().NAMES[lv - 1],
		HORIZONTAL_ALIGNMENT_CENTER, size.x, 12, INK)

	# Legend.
	var top := o.y + cs * n.y + 6
	var colw := (size.x - 16) / 3.0
	for i in found.size():
		var at := Vector2(8 + (i % 3) * colw, top + (i / 3) * 13 + 10)
		if found[i] == "ahead":
			_pencilled(Rect2(at + Vector2(1.5, -9), Vector2(9, 9)), Vector2i(-9, -9), {})
			draw_string(f, at + Vector2(14, 0), "Unexplored", HORIZONTAL_ALIGNMENT_LEFT, colw - 16, 10, INK)
			continue
		var mk: Array = MARKS[found[i]]
		draw_string(f, at, mk[0], HORIZONTAL_ALIGNMENT_CENTER, 12, 11, mk[2])
		draw_string(f, at + Vector2(14, 0), mk[1], HORIZONTAL_ALIGNMENT_LEFT, colw - 16, 10, INK)


## A square pencilled in, not yet cut: a faint wash, and a dashed outline on the sides that do
## not join a walked square in `seen` (`cell` is the square's place on the map).
func _pencilled(r: Rect2, cell: Vector2i, seen: Dictionary) -> void:
	draw_rect(r, Color(0.79, 0.65, 0.45, 0.32))
	var pencil := Color(0.36, 0.3, 0.24, 0.75)
	var dash := maxf(1.5, r.size.x / 5.0)
	var corners := [r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]
	for d in 4:   # sides in Game.DIR_VEC order: north, east, south, west
		if seen.has(cell + Game.DIR_VEC[d]):
			continue
		draw_dashed_line(corners[d], corners[(d + 1) % 4], pencil, 1.0, dash)
