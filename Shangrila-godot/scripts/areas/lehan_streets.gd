class_name LehanStreets
extends RefCounted
## The streets of Lehan as a walkable first-person area (shown by DungeonView): the market square
## in the middle, the road to the south gate, Tanners' Row, the lane to the inn and the street
## up to the weapon smith. See "A walkable market square" in IDEAS.md.
##
## The map is a grid of characters, north at the top:
##   .  cobbles you can walk on        #  a house front
##   G  the south gate     I  the inn's door     D  the weapon smith's door
##   H  the employer's house (Tanners' Row)
##   K  the council house's door    k  the rest of its front (north side of the square)
##   X  Gell's warehouse (where the smith's street meets the square)
##   T  the tannery on Tanners' Row (the way down to the old tunnels)
##   W  the well    S  a stall    C  a cart    B  barrels
##   1-9  people (MarketData.PEOPLE)
## Houses and doors block the way; walking into a door or a person uses it.

const MAP := [
	"#######################",
	"####D##################",
	"####.###kkkkKkkk#######",
	"####.###S..S..SB#######",
	"####.###.6......#######",
	"###X..........2.#######",
	"########...1W........I#",
	"########......8.#######",
	"########.3....4.#######",
	"########S......C#######",
	"########.5......#######",
	"###########.###########",
	"###########.###########",
	"###########.###########",
	"###########.###########",
	"####H.......###########",
	"########T##.###########",
	"###########.7##########",
	"###########.###########",
	"###########G###########",
]
const CELL := DungeonView.CELL
const STOREY := 2.0           # height of one storey of a house front
const FLAT_H := 5.0           # a house front's stage flat: two storeys and its gable (paper_house_*)
const BUILDING := "#DIGHKkXT"
const EXITS := {"D": "smith", "I": "inn", "G": "gate", "H": "hideout", "K": "council", "X": "warehouse", "T": "tannery"}
## Where each place on the town map is entered: the street cell in front of it, and the
## direction of the door from there. The market is the square's south side.
const ENTRANCES := {
	"gate": {"cell": Vector2i(11, 18), "dir": 2},
	"market": {"cell": Vector2i(11, 10), "dir": 0},
	"inn": {"cell": Vector2i(20, 6), "dir": 1},
	"smith": {"cell": Vector2i(4, 2), "dir": 0},
	"hideout": {"cell": Vector2i(5, 15), "dir": 3},
	"council": {"cell": Vector2i(12, 3), "dir": 0},
	"warehouse": {"cell": Vector2i(4, 5), "dir": 3},
	"tannery": {"cell": Vector2i(8, 15), "dir": 2},
}
## The company's walk on arriving (see LehanData): waypoints, turned and walked to in order.
const PATH_TO_HOUSE := [Vector2i(11, 15), Vector2i(5, 15)]
const PATH_TO_INN := [Vector2i(11, 15), Vector2i(11, 10), Vector2i(13, 10), Vector2i(13, 6), Vector2i(20, 6)]

var pos: Vector2i = ENTRANCES.gate.cell
var facing := 0
var eye := 1.3


func _char(cell: Vector2i) -> String:
	if cell.y < 0 or cell.y >= MAP.size() or cell.x < 0 or cell.x >= MAP[cell.y].length():
		return "#"
	return MAP[cell.y][cell.x]


## Stand at a place's entrance: facing its door (`into`), or with the back to it (just came out).
func place_at(place: String, into: bool) -> void:
	var e: Dictionary = ENTRANCES.get(place, ENTRANCES.gate)
	pos = e.cell
	facing = e.dir if into else (e.dir + 2) % 4


func size() -> Vector2i:
	return Vector2i(MAP[0].length(), MAP.size())


func is_open(cell: Vector2i) -> bool:
	return not BUILDING.contains(_char(cell))


func can_move(from: Vector2i, dir: int) -> bool:
	var ch := _char(from + Game.DIR_VEC[dir])
	return ch == "." or _gone(ch)


## A person who has left the street (a recruit now on the inn's list).
func _gone(ch: String) -> bool:
	return MarketData.PEOPLE.has(ch) and LehanQuests.gone_from_square(MarketData.PEOPLE[ch].key)


## What is in a cell: {"kind": "person", "id"} / {"kind": "exit", "to"} / {"kind": "prop", "what"}
## / {"kind": "wall"} / {} for open cobbles.
func thing_at(cell: Vector2i) -> Dictionary:
	var ch := _char(cell)
	if ch == "." or _gone(ch):
		return {}
	if EXITS.has(ch):
		return {"kind": "exit", "to": EXITS[ch]}
	if MarketData.PEOPLE.has(ch):
		return {"kind": "person", "id": ch}
	if ch == "#":
		return {"kind": "wall"}
	return {"kind": "prop", "what": {"W": "well", "S": "stall", "C": "cart", "B": "barrels"}.get(ch, "")}


func ahead() -> Vector2i:
	return pos + Game.DIR_VEC[facing]


# ---------------------------------------------------------------- building the scene

func build(root: Node3D, cam: Camera3D) -> void:
	# A toy theatre of cut paper (IDEAS.md, "Papercut everywhere"): every house front is a stage
	# flat, a card cut round its gables and chimneys with the sky showing behind; the sky is a
	# flat sheet with paper clouds and a paper sun hung in it; beyond the roofs stand flats of
	# far hills, the town's other roofs and a windmill. Nothing is lit: the paper's own colours
	# and card shadows do the work, and each street's fronts are a shade lighter or darker by
	# the way they face, like layers of card.
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#9cc0d8")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	cam.fov = 75
	_sky(root)

	var floors := _st()
	var fronts := {}   # texture -> SurfaceTool, by facing (for the shade of each street's card)
	var h := CELL / 2.0
	for y in MAP.size():
		for x in MAP[y].length():
			var cell := Vector2i(x, y)
			if BUILDING.contains(_char(cell)):
				continue
			var c := Vector3(x * CELL, 0, y * CELL)
			_quad(floors, c, Vector3.UP, Vector3.FORWARD, h, h)
			for d in 4:
				var n: Vector2i = cell + Game.DIR_VEC[d]
				var ch := _char(n)
				if not BUILDING.contains(ch):
					continue
				var dv := Vector3(Game.DIR_VEC[d].x, 0, Game.DIR_VEC[d].y)
				var variant := absi(n.x * 7 + n.y * 13 + n.x * n.y) % 6
				var tex: String = {"D": "paper_smith", "I": "paper_inn", "G": "paper_gate", "H": "paper_house_1",
					"K": "paper_council_door", "k": "paper_council", "X": "paper_warehouse", "T": "paper_tannery"}.get(ch, "paper_house_%d" % variant)
				# Neighbouring flats stand a little in front of or behind each other, and overlap at
				# the sides so no gap shows between them: layers of card.
				var depth: float = [0.0, 0.05, 0.1][absi(n.x * 3 + n.y * 5) % 3]
				var key := "%s|%d" % [tex, d]
				_tool(fronts, key)
				_quad_ext(fronts[key], c + dv * (h - depth) + Vector3(0, FLAT_H / 2.0, 0), -dv, Vector3.UP,
					h + 0.07, h + 0.07, FLAT_H / 2.0)
	var cob := _paper("paper_cobbles", Color.WHITE, false)
	cob.uv1_scale = Vector3(1.6, 1.6, 1)
	_add(root, floors, cob)
	for key in fronts:
		var parts: PackedStringArray = key.split("|")
		var d := int(parts[1])
		var tint: Color = [Color(0.88, 0.88, 0.92), Color(0.97, 0.95, 0.92), Color(1.0, 1.0, 1.0), Color(0.93, 0.92, 0.9)][d]
		_add(root, fronts[key], _paper(parts[0], tint, true))
		# The flat's back, seen over the roofs from other streets: the same card, in shadow.
		var back := MeshInstance3D.new()
		back.mesh = fronts[key].commit()
		var bm := _paper(parts[0], Color(0.42, 0.38, 0.36), true)
		bm.cull_mode = BaseMaterial3D.CULL_FRONT
		back.material_override = bm
		root.add_child(back)

	for y in MAP.size():
		for x in MAP[y].length():
			var at := Vector3(x * CELL, 0, y * CELL)
			match MAP[y][x]:
				"W": _flat(root, at, "paper_well", 1.7)
				"S": _flat(root, at, "paper_stall_%d" % ((x + y) % 3), 1.9)
				"C": _flat(root, at, "paper_cart", 1.8)
				"B": _flat(root, at, "paper_barrels", 1.4)
				var ch:
					if MarketData.PEOPLE.has(ch) and not _gone(ch):
						_person(root, at, MarketData.PEOPLE[ch])


## The sky's hangings: a ring of flats beyond the town (hills, roofs, a windmill), paper clouds
## and a paper sun, all far off.
func _sky(root: Node3D) -> void:
	var mid := Vector3(MAP[0].length() * CELL / 2.0, 0, MAP.size() * CELL / 2.0)
	var r := 44.0
	var segs := 16
	var ring := _st()
	for i in segs:
		var a0 := TAU * i / segs
		var a1 := TAU * (i + 1) / segs
		var p0 := mid + Vector3(cos(a0), 0, sin(a0)) * r
		var p1 := mid + Vector3(cos(a1), 0, sin(a1)) * r
		var lo := -1.5
		var hi := 15.0
		var u0 := float(i) / segs * 2.0   # the backdrop goes round twice
		var u1 := float(i + 1) / segs * 2.0
		for v in [[p0, lo, u0, 0.995], [p0, hi, u0, 0.006], [p1, hi, u1, 0.006], [p0, lo, u0, 0.995], [p1, hi, u1, 0.006], [p1, lo, u1, 0.995]]:
			ring.set_normal((mid - v[0]).normalized())
			ring.set_uv(Vector2(v[2], v[3]))
			ring.add_vertex(v[0] + Vector3(0, v[1], 0))
	var bm := _paper("paper_backdrop", Color.WHITE, true)
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	bm.texture_repeat = true
	_add(root, ring, bm)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1997
	for k in 7:
		var a := TAU * k / 7.0 + rng.randf_range(-0.3, 0.3)
		var sp := _sprite(root, "paper_cloud_%d" % (k % 3), rng.randf_range(9.0, 14.0), BaseMaterial3D.BILLBOARD_ENABLED)
		sp.position = mid + Vector3(cos(a), 0, sin(a)) * 38.0 + Vector3(0, rng.randf_range(16.0, 24.0), 0)
	var sun := _sprite(root, "paper_sun", 7.0, BaseMaterial3D.BILLBOARD_ENABLED)
	sun.position = mid + Vector3(-0.5, 0, -0.85).normalized() * 40.0 + Vector3(0, 26.0, 0)


func _sprite(root: Node3D, tex: String, width: float, mode: int) -> Sprite3D:
	var sp := Sprite3D.new()
	sp.texture = Ui.tex(tex)
	sp.billboard = mode
	sp.shaded = false
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.pixel_size = width / float(sp.texture.get_width())
	root.add_child(sp)
	return sp


## A prop as a stage flat standing on the cobbles, turning to face you: `width` metres wide.
func _flat(root: Node3D, at: Vector3, tex: String, width: float) -> void:
	var sp := _sprite(root, tex, width, BaseMaterial3D.BILLBOARD_FIXED_Y)
	sp.position = at + Vector3(0, sp.texture.get_height() * sp.pixel_size / 2.0 - 0.02, 0)


## Unlit paper: its colours as cut, `cutout` for flats with sky around them.
func _paper(tex: String, tint: Color, cutout: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = Ui.tex(tex)
	m.albedo_color = tint
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if cutout:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.5
	return m


func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _tool(d: Dictionary, key: String) -> void:
	if not d.has(key):
		d[key] = _st()


## A rectangle at c facing n, `u` up, half-width hw and half-height hh.
func _quad(st: SurfaceTool, c: Vector3, n: Vector3, u: Vector3, hw: float, hh: float) -> void:
	var r := u.cross(n)
	var tl := c - r * hw + u * hh
	var tr := c + r * hw + u * hh
	var br := c + r * hw - u * hh
	var bl := c - r * hw - u * hh
	for v in [[tl, Vector2(0, 0)], [tr, Vector2(1, 0)], [br, Vector2(1, 1)], [tl, Vector2(0, 0)], [br, Vector2(1, 1)], [bl, Vector2(0, 1)]]:
		st.set_normal(n)
		st.set_uv(v[1])
		st.add_vertex(v[0])


## A rectangle like _quad, but reaching `left` and `right` out from the centre (along u x n).
func _quad_ext(st: SurfaceTool, c: Vector3, n: Vector3, u: Vector3, left: float, right: float, hh: float) -> void:
	var r := u.cross(n)
	var tl := c - r * left + u * hh
	var tr := c + r * right + u * hh
	var br := c + r * right - u * hh
	var bl := c - r * left - u * hh
	for v in [[tl, Vector2(0, 0)], [tr, Vector2(1, 0)], [br, Vector2(1, 1)], [tl, Vector2(0, 0)], [br, Vector2(1, 1)], [bl, Vector2(0, 1)]]:
		st.set_normal(n)
		st.set_uv(v[1])
		st.add_vertex(v[0])


func _add(root: Node3D, st: SurfaceTool, m: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	root.add_child(mi)


func _person(root: Node3D, at: Vector3, who: Dictionary) -> void:
	var sp := Sprite3D.new()
	sp.texture = FigureArt.texture_for(root, who.race, who.look)
	sp.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sp.shaded = false
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	var height: float = who.get("height", 1.7)
	sp.pixel_size = height / 256.0 * (128.0 / 122.0)
	sp.position = at + Vector3(0, height / 2.0 * (128.0 / 122.0) - 0.04, 0)
	root.add_child(sp)
