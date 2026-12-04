class_name MarshVillage
extends RefCounted
## Oggal, the Thuug stilt village on the causeway (shown by DungeonView, walked like Lehan's
## streets): boardwalks over black water, reed huts on stilts with thatched roofs, under a misty
## sky. The hub for the Drowned Shrine (see "The Drowned Shrine" in IDEAS.md).
##
## The map, north at the top:
##   .  boardwalk         ~  open water (seen over, not walked on)
##   #  a reed hut        G  the causeway back to the road (the world map)
##   T  Hett the trader's stall     H  the guest hut (rest, and the village's checkpoint)
##   U  Ubba's hut        E  the elder's longhouse
##   P  the causeway on to the old shrine
##   r  reeds   b  a boat   R  a fish rack
##   1-9  people (MarshData.PEOPLE)
## Huts, water and props block the way; walking into a door or a person uses it.

const MAP := [
	"~~~~~~~~~~~~~~~~",
	"~r~~###~~~~~~r~~",
	"~~~~#U#~~~###~~~",
	"~~###.2~~~#H#~~~",
	"~~#T#.~~~~~.~~r~",
	"~1~.~.~3~~~.~~~~",
	"G..............P",
	"~~~.~~~~R~~.~4~~",
	"~~5.~~~~~~~.~~~~",
	"~~~b~~~~~~#E#~~~",
	"~r~~~~~~~~###~r~",
	"~~~~~~~~~~~~~~~~",
]
const CELL := DungeonView.CELL
const WATER_Y := -0.35        # the water lies a little below the boardwalks
const WALL_H := 2.3           # reed walls, from the water up to the eaves
const HUT := "#TUHE"
const WATER := "~rb"
const EXITS := {"G": "gate", "T": "trader", "H": "guest", "U": "ubba_hut", "E": "elder", "P": "shrine"}
const ENTRANCES := {
	"gate": {"cell": Vector2i(1, 6), "dir": 3},
	"trader": {"cell": Vector2i(3, 5), "dir": 0},
	"guest": {"cell": Vector2i(11, 4), "dir": 0},
	"shrine": {"cell": Vector2i(14, 6), "dir": 1},
}

var pos: Vector2i = ENTRANCES.gate.cell
var facing := 1
var eye := 1.35


func _char(cell: Vector2i) -> String:
	if cell.y < 0 or cell.y >= MAP.size() or cell.x < 0 or cell.x >= MAP[cell.y].length():
		return "~"
	return MAP[cell.y][cell.x]


## Stand at a place's entrance: facing its door (`into`), or with the back to it (just came out).
func place_at(place: String, into: bool) -> void:
	var e: Dictionary = ENTRANCES.get(place, ENTRANCES.gate)
	pos = e.cell
	facing = e.dir if into else (e.dir + 2) % 4


func size() -> Vector2i:
	return Vector2i(MAP[0].length(), MAP.size())


func is_open(cell: Vector2i) -> bool:
	return _char(cell) == "."


func can_move(from: Vector2i, dir: int) -> bool:
	return _char(from + Game.DIR_VEC[dir]) == "."


## What is in a cell: {"kind": "person", "id"} / {"kind": "exit", "to"} / {"kind": "prop", "what"}
## / {"kind": "water"} / {"kind": "wall"} / {} for open boardwalk.
func thing_at(cell: Vector2i) -> Dictionary:
	var ch := _char(cell)
	if ch == ".":
		return {}
	if EXITS.has(ch):
		return {"kind": "exit", "to": EXITS[ch]}
	if MarshData.PEOPLE.has(ch):
		return {"kind": "person", "id": ch}
	if ch == "~":
		return {"kind": "water"}
	if ch == "#":
		return {"kind": "wall"}
	return {"kind": "prop", "what": {"r": "reeds", "b": "boat", "R": "rack"}.get(ch, "")}


func ahead() -> Vector2i:
	return pos + Game.DIR_VEC[facing]


func _walkway(ch: String) -> bool:
	return ch == "." or ch == "R" or ch == "P" or ch == "G" or MarshData.PEOPLE.has(ch)


# ---------------------------------------------------------------- building the scene

func build(root: Node3D, cam: Camera3D) -> void:
	# A toy theatre of cut paper (IDEAS.md, "Papercut everywhere"), like Lehan's streets: every hut
	# wall is a stage flat of reed walling on stilts, the water showing between, under a roof of
	# folded card; the water and the boardwalks are sheets of paper; beyond, flats of
	# reed beds, dead trees and far hills stand in the mist. Nothing is lit; the mist is the one
	# effect, greying what is far off.
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.fog_enabled = true   # marsh mist
	env.fog_light_color = SKY
	env.fog_density = 0.016
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	cam.fov = 75
	var mid := Vector3((MAP[0].length() - 1) * CELL / 2.0, WATER_Y, (MAP.size() - 1) * CELL / 2.0)
	_sky(root, mid)

	# The water: one wide sheet under everything, out to the backdrop.
	var water := _st()
	_quad(water, mid, Vector3.UP, Vector3.FORWARD, 70.0, 70.0)
	var wm := _paper("paper_marsh_water", Color.WHITE, false)
	wm.uv1_scale = Vector3(35, 35, 1)
	_add(root, water, wm)

	var walk := _st()
	var skirt := _st()
	var fronts := {}   # texture|direction -> SurfaceTool
	var h := CELL / 2.0
	for y in MAP.size():
		for x in MAP[y].length():
			var cell := Vector2i(x, y)
			var ch := _char(cell)
			var c := Vector3(x * CELL, 0, y * CELL)
			if _walkway(ch):
				# The planks run across the way: turned on boardwalks running east and west.
				var ew := _walkway(_char(cell + Vector2i(1, 0))) or _walkway(_char(cell - Vector2i(1, 0)))
				_quad(walk, c, Vector3.UP, Vector3.RIGHT if ew else Vector3.FORWARD, h, h)
				for d in 4:
					var n: Vector2i = cell + Game.DIR_VEC[d]
					if WATER.contains(_char(n)):
						var dv := Vector3(Game.DIR_VEC[d].x, 0, Game.DIR_VEC[d].y)
						_quad(skirt, c + dv * h + Vector3(0, WATER_Y / 2.0, 0), dv, Vector3.UP, h, -WATER_Y / 2.0)
						_post(root, c + dv * (h - 0.08))
				continue
			if not HUT.contains(ch):
				continue
			for d in 4:
				var n: Vector2i = cell + Game.DIR_VEC[d]
				if HUT.contains(_char(n)):
					continue
				var dv := Vector3(Game.DIR_VEC[d].x, 0, Game.DIR_VEC[d].y)
				var tex := _hut_tex(cell, n, d)
				var key := "%s|%d" % [tex, d]
				_tool(fronts, key)
				# Flats of one wall overlap at the sides; every other one stands a hair further out.
				var out := 0.02 * float((x + y) % 2)
				_quad(fronts[key], c + dv * (h + out) + Vector3(0, WATER_Y + FLAT_H / 2.0, 0), dv, Vector3.UP,
					h + 0.07, FLAT_H / 2.0)
	var wk := _paper("paper_boardwalk", Color.WHITE, false)
	_add(root, walk, wk)
	_add(root, skirt, _paper("paper_boardwalk", Color(0.55, 0.52, 0.48), false))
	for key in fronts:
		var parts: PackedStringArray = key.split("|")
		var d := int(parts[1])
		var tint: Color = [Color(0.9, 0.9, 0.92), Color(0.97, 0.96, 0.93), Color(1.0, 1.0, 1.0), Color(0.93, 0.93, 0.9)][d]
		_add(root, fronts[key], _paper(parts[0], tint, true))
		var back := MeshInstance3D.new()
		back.mesh = fronts[key].commit()
		var bm := _paper(parts[0], Color(0.4, 0.38, 0.34), true)
		bm.cull_mode = BaseMaterial3D.CULL_FRONT
		back.material_override = bm
		root.add_child(back)

	for k in HUTS.size():
		_roof(root, HUTS[k], k)

	for y in MAP.size():
		for x in MAP[y].length():
			var at := Vector3(x * CELL, 0, y * CELL)
			match MAP[y][x]:
				"r": _reeds(root, at, x * 7 + y * 3)
				"b": _flat(root, at + Vector3(0, WATER_Y + 0.05, 0), "paper_boat", 2.6)
				"R": _flat(root, at, "paper_rack", 1.7)
				"G", "P": _flat(root, at, "paper_wayframe", 2.1)
				var ch:
					if MarshData.PEOPLE.has(ch):
						_person(root, at, MarshData.PEOPLE[ch])
	# Reed beds out in the water, all around, fading into the mist.
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for i in 70:
		var a := rng.randf() * TAU
		var r := rng.randf_range(14.0, 34.0)
		_reeds(root, mid + Vector3(cos(a) * r, -WATER_Y, sin(a) * r * 0.8), i)
	# The causeway winding away into the mist from both ends: west to the road, east to the shrine.
	for y in MAP.size():
		for x in MAP[y].length():
			var ch: String = MAP[y][x]
			if ch == "G" or ch == "P":
				var out := Vector3(-1, 0, 0) if x == 0 else Vector3(1, 0, 0)
				causeway(root, Vector3(x * CELL, 0, y * CELL) + out * CELL / 2.0, out, WATER_Y, 11 if ch == "G" else 23, true)


## The huts, each a block of squares (the map's # and doors): their roofs are folded card.
const HUTS := [Rect2i(4, 1, 3, 2), Rect2i(2, 3, 3, 2), Rect2i(10, 2, 3, 2), Rect2i(10, 9, 3, 2)]
const PITCH := 1.0              # the roofs rise one metre for every metre in: 45 degrees
const OVERHANG := 0.3
const SKY := Color("#b4c2ba")   # the mist-white sky over the marsh
const FLAT_H := 4.5             # a hut wall's stage flat, from the water to above the thatch (paper_hut_*)


## Which flat a hut wall facing open `n` from `cell` (direction `d`) gets: a door or a front on
## the boardwalk side of the places you can go in, else plain reed walling, its look varied by
## where the wall falls along the hut (an end, the middle). The roof is apart (`_roof`).
func _hut_tex(cell: Vector2i, n: Vector2i, d: int) -> String:
	var ch := _char(cell)
	if _walkway(_char(n)):
		match ch:
			"T": return "paper_hut_trader"
			"H": return "paper_hut_guest"
			"U": return "paper_hut_door"
			"E": return "paper_hut_elder"
	# Looking at the wall from outside, its left is the direction turned clockwise from d's opposite.
	var left: Vector2i = Game.DIR_VEC[(d + 1) % 4]
	var l := HUT.contains(_char(cell + left)) and not HUT.contains(_char(n + left))
	var r := HUT.contains(_char(cell - left)) and not HUT.contains(_char(n - left))
	if l and r:
		return "paper_hut_m" if (cell.x + cell.y) % 2 == 0 else "paper_hut_m2"
	if r:
		return "paper_hut_l"
	if l:
		return "paper_hut_r"
	return "paper_hut_s"


## A hut's roof as folded card: two sheets of thatch leaning in at 45 degrees from the long walls,
## meeting over the ridge and stapled together there (the staples are in paper_roof_*), and a
## paper triangle closing each end. Put on by hand: never quite square on its walls.
func _roof(root: Node3D, r: Rect2i, k: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77 + k * 13
	var h := CELL / 2.0
	var x0 := r.position.x * CELL - h
	var x1 := (r.position.x + r.size.x) * CELL - h
	var z0 := r.position.y * CELL - h
	var z1 := (r.position.y + r.size.y) * CELL - h
	var long_x := (x1 - x0) >= (z1 - z0)
	var c := Vector3((x0 + x1) / 2.0, WALL_H, (z0 + z1) / 2.0)
	var half_l := ((x1 - x0) if long_x else (z1 - z0)) / 2.0   # along the ridge
	var half_d := ((z1 - z0) if long_x else (x1 - x0)) / 2.0   # from the ridge out to a long wall
	var along := Vector3.RIGHT if long_x else Vector3.BACK
	var across := Vector3.BACK if long_x else Vector3.RIGHT
	# A little crooked: turned a degree or two, and shifted.
	var basis := Basis(Vector3.UP, deg_to_rad(rng.randf_range(-2.0, 2.0)))
	var shift := along * rng.randf_range(-0.12, 0.12) + across * rng.randf_range(-0.06, 0.06)
	var pt := func(a: float, d: float, y: float) -> Vector3:
		return c + shift + basis * (along * a + across * d + Vector3(0, y, 0))
	var rise := half_d * PITCH
	var sheets := _st()
	var la := half_l + OVERHANG
	var od := half_d + OVERHANG
	for side in [-1.0, 1.0]:
		var ridge_a: Vector3 = pt.call(-la, 0.0, rise)
		var ridge_b: Vector3 = pt.call(la, 0.0, rise)
		var eave_a: Vector3 = pt.call(-la, side * od, rise - od * PITCH)
		var eave_b: Vector3 = pt.call(la, side * od, rise - od * PITCH)
		var u0 := 0.0 if side < 0 else 1.0   # mirrored, so the staples on both sides meet
		var u1 := 1.0 - u0
		_tri(sheets, [ridge_a, ridge_b, eave_b, ridge_a, eave_b, eave_a],
			[Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 1), Vector2(u0, 0), Vector2(u1, 1), Vector2(u0, 1)])
	_add(root, sheets, _paper("paper_roof_%d" % (k % 2), Color.WHITE, true, true))
	var gables := _st()
	for end in [-1.0, 1.0]:
		var a: float = end * (half_l + 0.02)
		_tri(gables, [pt.call(a, -half_d, -0.05), pt.call(a, half_d, -0.05), pt.call(a, 0.0, rise)],
			[Vector2(0, 1), Vector2(1, 1), Vector2(0.5, 0)])
	_add(root, gables, _paper("paper_gable", Color(0.92, 0.92, 0.9), true, true))


## The sky's hangings: the marsh beyond as a ring of flats, grey clouds, and the sun a pale disc
## in the mist.
func _sky(root: Node3D, mid: Vector3) -> void:
	var r := 52.0
	var segs := 16
	var ring := _st()
	for i in segs:
		var a0 := TAU * i / segs
		var a1 := TAU * (i + 1) / segs
		var p0 := mid + Vector3(cos(a0), 0, sin(a0)) * r
		var p1 := mid + Vector3(cos(a1), 0, sin(a1)) * r
		var lo := -0.2
		var hi := 16.0
		var u0 := float(i) / segs * 2.0
		var u1 := float(i + 1) / segs * 2.0
		for v in [[p0, lo, u0, 0.995], [p0, hi, u0, 0.006], [p1, hi, u1, 0.006], [p0, lo, u0, 0.995], [p1, hi, u1, 0.006], [p1, lo, u1, 0.995]]:
			ring.set_normal((mid - v[0]).normalized())
			ring.set_uv(Vector2(v[2], v[3]))
			ring.add_vertex(v[0] + Vector3(0, v[1], 0))
	var bm := _paper("paper_marsh_backdrop", Color.WHITE, true)
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	bm.texture_repeat = true
	bm.disable_fog = true   # it is mist already
	_add(root, ring, bm)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1998
	for k in 6:
		var a := TAU * k / 6.0 + rng.randf_range(-0.3, 0.3)
		var sp := _sprite(root, "paper_cloud_%d" % (k % 3), rng.randf_range(10.0, 15.0), BaseMaterial3D.BILLBOARD_ENABLED)
		sp.modulate = Color(0.82, 0.85, 0.83)
		sp.position = mid + Vector3(cos(a), 0, sin(a)) * 42.0 + Vector3(0, rng.randf_range(14.0, 22.0), 0)
	var sun := _sprite(root, "paper_sun", 6.0, BaseMaterial3D.BILLBOARD_ENABLED)
	sun.modulate = Color(1.0, 0.98, 0.9)
	sun.position = mid + Vector3(0.6, 0, -0.8).normalized() * 44.0 + Vector3(0, 22.0, 0)


func _post(root: Node3D, at: Vector3) -> void:
	_cyl(root, at + Vector3(0, WATER_Y / 2.0 - 0.1, 0), 0.07, -WATER_Y + 0.25, _plain(Color("#4a3a28")))


## A clump of reeds standing in the water: a paper flat turning to face you.
func _reeds(root: Node3D, at: Vector3, seed_: int) -> void:
	var sp := _sprite(root, "paper_reeds_%d" % (seed_ % 2), 1.6 + float(seed_ % 5) * 0.15, BaseMaterial3D.BILLBOARD_FIXED_Y)
	sp.flip_h = seed_ % 3 == 0
	sp.position = Vector3(at.x, WATER_Y, at.z) + Vector3(0, sp.texture.get_height() * sp.pixel_size / 2.0, 0)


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


## A prop as a stage flat standing at `at` (its foot), turning to face you: `width` metres wide.
func _flat(root: Node3D, at: Vector3, tex: String, width: float) -> void:
	var sp := _sprite(root, tex, width, BaseMaterial3D.BILLBOARD_FIXED_Y)
	sp.position = at + Vector3(0, sp.texture.get_height() * sp.pixel_size / 2.0 - 0.02, 0)


## Unlit paper: its colours as cut, `cutout` for flats with sky around them.
static func _paper(tex: String, tint: Color, cutout: bool, two_sided := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = Ui.tex(tex)
	m.albedo_color = tint
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if cutout:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED if two_sided else BaseMaterial3D.CULL_BACK
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.5
	return m


## A raised plank causeway on posts, starting at `start` (its near end, at boardwalk height) and
## winding off along `dir` into the mist over water at `water_y`. `seed_` varies the bends. Also
## used by ShrineArea, for the causeway back to Oggal. `paper`: unlit paper planks (Oggal).
static func causeway(root: Node3D, start: Vector3, dir: Vector3, water_y: float, seed_: int, paper := false) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var phase := rng.randf() * TAU
	var freq := rng.randf_range(0.09, 0.13)
	var hw := 0.75
	var step := 0.8
	var top := SurfaceTool.new()
	top.begin(Mesh.PRIMITIVE_TRIANGLES)
	var side := SurfaceTool.new()
	side.begin(Mesh.PRIMITIVE_TRIANGLES)
	var p := start
	var heading := 0.0
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var posts: Array = []
	var n_steps := 70
	for i in n_steps + 1:
		var s := i * step
		# Straight at first, then bending more and more from side to side.
		var bend := clampf((s - 3.0) / 10.0, 0.0, 1.0)
		var turn := sin(s * freq + phase) - sin(3.0 * freq + phase)
		heading = turn * 0.75 * bend
		var d := dir.rotated(Vector3.UP, heading)
		if i > 0:
			p += d * step
		var across := Vector3.UP.cross(d).normalized()
		# A gentle sag between the posts, and a slight rise and fall over the length.
		var y := -0.04 * absf(sin(s * 0.9)) + 0.06 * (sin(s * 0.21 + phase) - sin(phase))
		var l := p + across * hw + Vector3(0, y, 0)
		var r := p - across * hw + Vector3(0, y, 0)
		if i > 0:
			var v0 := float(i - 1) * step / 1.6
			var v1 := float(i) * step / 1.6
			_tri(top, [prev_l, prev_r, r, prev_l, r, l], [Vector2(0, v0), Vector2(1, v0), Vector2(1, v1), Vector2(0, v0), Vector2(1, v1), Vector2(0, v1)])
			for e in [[prev_l, l], [prev_r, r]]:
				var a: Vector3 = e[0]
				var b: Vector3 = e[1]
				var dn := Vector3(0, -0.18, 0)
				_tri(side, [a, b, b + dn, a, b + dn, a + dn], [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)])
		if i % 3 == 0:
			posts.append(l)
			posts.append(r)
		prev_l = l
		prev_r = r
	var wood := StandardMaterial3D.new()
	wood.albedo_texture = Ui.tex("boardwalk")
	wood.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	wood.roughness = 0.95
	wood.cull_mode = BaseMaterial3D.CULL_DISABLED
	if paper:
		wood = _paper("paper_boardwalk", Color.WHITE, false)
	for pair in [[top, Color.WHITE], [side, Color(0.62, 0.6, 0.55)]]:
		var st: SurfaceTool = pair[0]
		st.generate_normals()
		var m: StandardMaterial3D = wood.duplicate()
		m.albedo_color = pair[1]
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = m
		root.add_child(mi)
	# The posts, one MultiMesh, standing from the water up past the planks.
	var cm := CylinderMesh.new()
	cm.top_radius = 0.07
	cm.bottom_radius = 0.08
	cm.height = 1.0
	cm.radial_segments = 6
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color("#4a3a28")
	pm.roughness = 0.9
	if paper:
		pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cm.material = pm
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = cm
	mm.instance_count = posts.size()
	for k in posts.size():
		var at: Vector3 = posts[k]
		var ht := at.y + 0.3 - water_y
		var t := Transform3D(Basis().scaled(Vector3(1, ht, 1)), Vector3(at.x, water_y + ht / 2.0, at.z))
		mm.set_instance_transform(k, t)
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	root.add_child(mmi)


static func _tri(st: SurfaceTool, pts: Array, uvs: Array) -> void:
	for k in pts.size():
		st.set_uv(uvs[k])
		st.add_vertex(pts[k])


# ---------------------------------------------------------------- mesh helpers

func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _tool(d: Dictionary, key: String) -> void:
	if not d.has(key):
		d[key] = _st()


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


func _plain(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _add(root: Node3D, st: SurfaceTool, m: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	root.add_child(mi)


func _cyl(root: Node3D, at: Vector3, r: float, ht: float, m: Material, rot := Vector3.ZERO) -> void:
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = ht
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = m
	mi.position = at
	mi.rotation = rot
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
