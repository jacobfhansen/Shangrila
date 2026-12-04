class_name AubermontStreets
extends RefCounted
## Aubermont's river gate district, walked in first person (shown by DungeonView, like Lehan's
## streets): narrow streets of tall, soot-black houses whose upper storeys jut out further with
## every floor, so they lean over the street and nearly meet overhead; a small market square with
## the Founders' statue; wet cobbles, lanterns, a low grey sky. See "The story onward" in IDEAS.md.
##
## The map, north at the top:
##   .  cobbles          #  a house
##   G  the river gate (back to the world map)     I  the Lamplighter inn     S  Corvin's shop
##   O  the arch to the old town (west)            H  the gate up to the hill (north)
##   F  the Founders' statue and fountain          L  a lamp post
##   s  a stall          B  barrels
##   1-9  people (AubermontData.PEOPLE)
##   K  the steps down to the docks (east)
## The old town: A the arch back to the river gate, Y the Great Library (y its front), T the Temple
## of the Hours (u its front), + a headstone, w a dead yew, W a well.
## The docks: R the steps back up to the river gate, N the Gull and Anchor (a sailors' tavern),
## x a warehouse (X its chained door), = pier planks, ~ the harbour, P a moored ship and Z the black
## Morvane ship (p the rest of a hull), c crates. Rows from `sea_row` down are the sea, out past the map.
## Houses, doors and props block the way; walking into a door or a person uses it.

const DISTRICTS := {
	"gate": {"name": "the River Gate", "map": [
		"######################",
		"##########H###########",
		"##########.###########",
		"#########2.###########",
		"######s.......s#######",
		"######L...3...L#######",
		"O.........F.........I#",
		"######.....4...###5.##",
		"######s.1......S######",
		"######B......B.#######",
		"##########.###########",
		"##########.###########",
		"#######.......K#######",
		"#######.##############",
		"#######.##############",
		"#######.##############",
		"#######G##############",
		"######################",
	], "exits": {"G": "gate", "I": "inn", "S": "shop", "O": "oldtown", "H": "hill", "K": "docks"},
	"entrances": {
		"gate": {"cell": Vector2i(7, 15), "dir": 2},
		"inn": {"cell": Vector2i(19, 6), "dir": 1},
		"shop": {"cell": Vector2i(14, 8), "dir": 1},
		"oldtown": {"cell": Vector2i(1, 6), "dir": 3},
		"hill": {"cell": Vector2i(10, 2), "dir": 0},
		"docks": {"cell": Vector2i(13, 12), "dir": 1},
	}},
	# The old town, west through the arch: the Great Library on its forecourt, a little square with
	# a well, the Temple of the Hours and its graveyard, and an alley that goes nowhere.
	"oldtown": {"name": "the Old Town", "map": [
		"######################",
		"####yyyYyyy###########",
		"####.......###########",
		"####.......###########",
		"#######.##############",
		"#######.########++.+##",
		"####.....#######+.w.##",
		"####6.W..#######.8.+##",
		"####.....#######+...##",
		"######.####uuTuu+.+.##",
		"######...............A",
		"#########.############",
		"#########.############",
		"#########..###########",
		"##########9###########",
		"######################",
	], "exits": {"A": "rivergate", "Y": "library", "T": "temple"},
	"entrances": {
		"rivergate": {"cell": Vector2i(20, 10), "dir": 1},
		"library": {"cell": Vector2i(7, 2), "dir": 0},
		"temple": {"cell": Vector2i(13, 10), "dir": 0},
	}},
	# The hill, behind the iron gate: an avenue between the great houses. House Morvane is the
	# black front in the north with its old tower behind; its servants' gate is in the side lane,
	# which ends at a drain grate. The Lion house is across the avenue.
	"hill": {"name": "the Hill", "map": [
		"######################",
		"########mmmmmmmmD#####",
		"########m######V.#####",
		"########m######m.#####",
		"#qqQqqqqmmmmMmmm.qqQq#",
		"#....................#",
		"#..........7.........#",
		"#jjjjJjjjj.qqqqQqqqqq#",
		"##########.###########",
		"##########.###########",
		"##########.###########",
		"##########.###########",
		"##########.###########",
		"##########.###########",
		"##########H###########",
		"######################",
	], "exits": {"H": "down", "M": "morvane", "V": "servants", "J": "lion", "Q": "noble"},
	"entrances": {
		"down": {"cell": Vector2i(10, 13), "dir": 2},
		"morvane": {"cell": Vector2i(12, 5), "dir": 0},
		"servants": {"cell": Vector2i(16, 2), "dir": 3},
		"lion": {"cell": Vector2i(5, 6), "dir": 2},
	}},
	# The docks, down the steps from the river gate: a quay along the harbour, the sailors' tavern
	# and a chained warehouse on it, two piers out into the water with a ship at each, and the open
	# sea beyond, to the south.
	"docks": {"name": "the Docks", "sea_row": 7, "map": [
		"######################",
		"#########R############",
		"#########.############",
		"#########.############",
		"###N#####.##xxXxxx####",
		"#.......L.d....L.....#",
		"#B...........f.....cB#",
		"~~~~~=~~~~~~~~~=~~~~~~",
		"~~~~~=p~~~~~~~p=~~~~~~",
		"~~~~~=Z~~~~~~~P=~~~~~~",
		"~~~~~=p~~~~~~~p=~~~~~~",
		"~~~~~=~~~~~~~~~=~~~~~~",
		"~~~~~=~~~~~~~~~k~~~~~~",
		"~~~~~~~~~~~~~~~~~~~~~~",
		"~~~~~~~~~~~~~~~~~~~~~~",
	], "exits": {"R": "up", "N": "tavern", "X": "warehouse"},
	"entrances": {
		"up": {"cell": Vector2i(9, 2), "dir": 0},
		"tavern": {"cell": Vector2i(3, 5), "dir": 0},
		"warehouse": {"cell": Vector2i(14, 5), "dir": 0},
		"ship": {"cell": Vector2i(5, 9), "dir": 1},
	}},
}
## The harbour: water, and the ships moored in it. No floor, no way through.
const SEA := "~pPZ"
## Grand fronts: flat, tall stone, no jutting storeys (the library, the temple, the great houses).
const FLAT := "yYuTmMVqQjJxX"
const FLAT_TEX := {"y": ["aub_library", "aub_library_up"], "Y": ["aub_library_door", "aub_library_up"],
	"u": ["aub_temple", "aub_temple_up"], "T": ["aub_temple_door", "aub_temple_up"],
	"m": ["aub_morvane_wall", "aub_morvane_up"], "M": ["aub_morvane_gate", "aub_morvane_up"],
	"V": ["aub_servants_gate", "aub_morvane_up"], "q": ["aub_noble", "aub_noble_up"],
	"Q": ["aub_noble_gate", "aub_noble_up"], "j": ["aub_noble", "aub_noble_up"], "J": ["aub_lion_gate", "aub_noble_up"],
	"x": ["aub_warehouse", "aub_warehouse_up"], "X": ["aub_warehouse_door", "aub_warehouse_up"]}
## How many storeys a grand front stands (the rest: 4).
const FLAT_STOREYS := {"m": 5, "M": 5, "V": 5, "x": 3, "X": 3}
const CELL := DungeonView.CELL
const GROUND := 2.3      # the stone ground floor
const UPPER := 1.9       # each storey above it
const JUT := 0.26        # how much further out each storey sits than the one below...
const MAX_JUT := 0.78    # ... up to this, so across a narrow street the eaves nearly meet
const BUILDING := "#IGSOHAYyTumMVqQjJKRNxX"

var district := "gate"
var map: Array = DISTRICTS.gate.map
var exits: Dictionary = DISTRICTS.gate.exits
var entrances: Dictionary = DISTRICTS.gate.entrances
var pos: Vector2i = Vector2i(7, 15)
var facing := 0
var eye := 1.3


func set_district(key: String) -> void:
	district = key if DISTRICTS.has(key) else "gate"
	var d: Dictionary = DISTRICTS[district]
	map = d.map
	exits = d.exits
	entrances = d.entrances


func _char(cell: Vector2i) -> String:
	if cell.y >= DISTRICTS[district].get("sea_row", 999) and (cell.y >= map.size() or cell.x < 0 or cell.x >= map[0].length()):
		return "~"   # the sea goes on past the map
	if cell.y < 0 or cell.y >= map.size() or cell.x < 0 or cell.x >= map[cell.y].length():
		return "#"
	return map[cell.y][cell.x]


## Stand at a place's entrance: facing its door (`into`), or with the back to it (just came out).
func place_at(place: String, into: bool) -> void:
	var e: Dictionary = entrances.get(place, entrances.values()[0])
	pos = e.cell
	facing = e.dir if into else (e.dir + 2) % 4


func size() -> Vector2i:
	return Vector2i(map[0].length(), map.size())


func is_open(cell: Vector2i) -> bool:
	return _char(cell) in [".", "="] or _gone(_char(cell))


func can_move(from: Vector2i, dir: int) -> bool:
	return is_open(from + Game.DIR_VEC[dir])


## Someone who has joined the party (or waits at an inn) is no longer in the street.
func _gone(ch: String) -> bool:
	return AubermontData.PEOPLE.has(ch) and AubermontData.gone(AubermontData.PEOPLE[ch].key)


## What is in a cell: {"kind": "person", "id"} / {"kind": "exit", "to"} / {"kind": "prop", "what"}
## / {"kind": "wall"} / {} for open cobbles.
func thing_at(cell: Vector2i) -> Dictionary:
	var ch := _char(cell)
	if ch in [".", "="] or _gone(ch):
		return {}
	if ch == "~":
		return {"kind": "water"}
	if ch == "p" and (_char(cell + Vector2i(0, 1)) == "Z" or _char(cell + Vector2i(0, -1)) == "Z"):
		return {"kind": "prop", "what": "black_ship"}
	if exits.has(ch):
		return {"kind": "exit", "to": exits[ch]}
	if AubermontData.PEOPLE.has(ch):
		return {"kind": "person", "id": ch}
	if ch == "#":
		return {"kind": "wall"}
	if FLAT.contains(ch):
		return {"kind": "wall"}
	return {"kind": "prop", "what": {"F": "founders", "L": "lamp", "s": "stall", "B": "barrels", "+": "grave",
		"w": "yew", "W": "well", "D": "drain", "c": "crates", "P": "ship", "p": "ship", "Z": "black_ship"}.get(ch, "")}


func ahead() -> Vector2i:
	return pos + Game.DIR_VEC[facing]


## How many storeys a house has (3 to 5), fixed for each square of the map.
func _storeys(cell: Vector2i) -> int:
	return 3 + absi(cell.x * 73 + cell.y * 151 + cell.x * cell.y * 7) % 3


func _hash(cell: Vector2i) -> int:
	return absi(cell.x * 7919 + cell.y * 104729)


## How far out the face of a storey sits at height `y` (0 at the ground floor's face).
func _jut_at(k: int) -> float:
	return minf(JUT * k, MAX_JUT)


## The top of a house: ground floor plus its upper storeys.
func _top(n: int) -> float:
	return GROUND + UPPER * (n - 1)


# ---------------------------------------------------------------- building the scene

func build(root: Node3D, cam: Camera3D) -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("#2a3038")
	sm.sky_horizon_color = Color("#5c6066")
	sm.ground_horizon_color = Color("#3a3c40")
	sm.ground_bottom_color = Color("#1a1a1c")
	sky.sky_material = sm
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.52, 0.56)
	env.ambient_light_energy = 0.7
	env.fog_enabled = true   # the smoke of ten thousand chimneys
	env.fog_light_color = Color(0.3, 0.32, 0.35)
	env.fog_density = 0.024 if DISTRICTS[district].has("sea_row") else 0.035   # sea mist is thinner than chimney smoke
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(0.8, 0.85, 0.95)
	sun.light_energy = 0.35
	sun.rotation = Vector3(deg_to_rad(-60), deg_to_rad(20), 0)
	root.add_child(sun)
	cam.fov = 75

	var floors := _st()
	var by_tex := {}   # texture name -> SurfaceTool
	var roofs := _st()
	var lanterns := []   # wall lanterns: [position, out of the wall]
	var spires := []     # [position, height]
	var h := CELL / 2.0
	for y in map.size():
		for x in map[y].length():
			var cell := Vector2i(x, y)
			var here := _char(cell)
			if BUILDING.contains(here):
				continue
			var c := Vector3(x * CELL, 0, y * CELL)
			if SEA.contains(here):
				_quay(by_tex, cell, c, h)   # no floor: the stone (or a pier's edge) where the water starts
			elif here == "=":
				_tool(by_tex, "aub_planks")
				_quad(by_tex["aub_planks"], c, Vector3.UP, Vector3.FORWARD, h, h)
				for corner in [Vector3(-0.9, 0, -0.9), Vector3(0.9, 0, -0.9), Vector3(-0.9, 0, 0.9), Vector3(0.9, 0, 0.9)]:
					_cyl(root, c + corner + Vector3(0, -0.75, 0), 0.1, 1.7, _plain(Color(0.14, 0.11, 0.09)))
			elif district == "oldtown" and x >= 16 and y <= 9:
				_tool(by_tex, "aub_grass")
				_quad(by_tex["aub_grass"], c, Vector3.UP, Vector3.FORWARD, h, h)   # the graveyard
			else:
				_quad(floors, c, Vector3.UP, Vector3.FORWARD, h, h)
			for d in 4:
				var n: Vector2i = cell + Game.DIR_VEC[d]
				var ch := _char(n)
				if not BUILDING.contains(ch):
					continue
				var dv := Vector3(Game.DIR_VEC[d].x, 0, Game.DIR_VEC[d].y)   # from the street into the house
				var out := -dv
				var wall_c := c + dv * h
				var variant := _hash(n) % 4
				var low := "aub_low_%d" % variant
				match ch:
					"G": low = "aub_gate"
					"I": low = "aub_inn"
					"S": low = "aub_shop"
					"O", "A", "R": low = "aub_arch"
					"K": low = "aub_docks_arch"   # the harbour seen through it, so the way down isn't missed
					"N": low = "aub_tavern"
					"H": low = "aub_hill_gate"
				var flat := FLAT.contains(ch)
				var blind := district == "hill" and ch == "#"   # the hill's garden walls: no windows, no jutting
				if flat:
					low = FLAT_TEX[ch][0]
				elif blind:
					low = "aub_hill_wall"
					flat = true
				var side := Vector3.UP.cross(out)
				var side_g := Vector2i(roundi(side.x), roundi(side.z))
				var kl := _corner(n, cell, -side_g)
				var kr := _corner(n, cell, side_g)
				var storeys: int = (3 if blind else FLAT_STOREYS.get(ch, 4)) if flat else _storeys(n)
				# The ground floor, flat against the street.
				_tool(by_tex, low)
				_band(by_tex[low], wall_c, out, side, 0.0, GROUND, 0.0, 0.0, h, kl, kr)
				# The upper storeys, each further out than the last and leaning outward as it rises.
				for k in range(1, storeys):
					var up: String = ("aub_hill_wall" if blind else FLAT_TEX[ch][1]) if flat else "aub_up_%d" % ((variant + k) % 4)
					if flat and ch in "uT" and k != 2:
						up = "aub_temple"   # tall lancets; the rose window only in the middle
					_tool(by_tex, up)
					var y0 := GROUND + UPPER * (k - 1)
					if flat:
						_band(by_tex[up], wall_c, out, side, y0, y0 + UPPER, 0.0, 0.0, h, kl, kr)
					else:
						_band(by_tex[up], wall_c, out, side, y0, y0 + UPPER, _jut_at(k), _jut_at(k + 1) if k + 1 < storeys else _jut_at(k) + 0.06, h, kl, kr)
				# The underside of the first overhang, over the ground floor.
				_tool(by_tex, "aub_side")
				if not flat:
					_flat(by_tex["aub_side"], wall_c, out, side, GROUND, 0.0, _jut_at(1), h, kl, kr)
				# A steep slate roof from the eaves back to a high ridge.
				var top := _top(storeys)
				var o_top := 0.06 if flat else _jut_at(storeys - 1) + 0.06
				var eave_out := o_top + 0.25
				var depth := 1.3
				var eave := wall_c + out * eave_out + Vector3(0, top, 0)
				var ridge := wall_c - out * depth + Vector3(0, top + 2.6, 0)
				_slope(roofs, eave, ridge, dv, h + kl * eave_out, h + kr * eave_out, h - kl * depth, h - kr * depth)
				# Where a taller house stands beside a lower one along the street, close its side.
				for e in [-1, 1]:
					var m: Vector2i = n + side_g * int(e)
					var ke := kl if e < 0 else kr
					if ke != 0 or not BUILDING.contains(_char(m)):
						continue
					var m_flat := FLAT.contains(_char(m))
					var lower: int = FLAT_STOREYS.get(_char(m), 4) if m_flat else _storeys(m)
					var y_lo := _top(lower)
					if m_flat and not flat:
						y_lo = GROUND   # a jutting house beside a flat front: close its overhang
					elif lower >= storeys:
						continue
					var bnd: Vector3 = wall_c + side * (h * e)
					var reach := o_top + 0.3
					_quad(by_tex["aub_side"], bnd + out * (reach - depth) / 2.0 + Vector3(0, (y_lo + top + 2.6) / 2.0, 0),
						side * e, Vector3.UP, (reach + depth) / 2.0, (top + 2.6 - y_lo) / 2.0)
				# A spire on some outside corners, and a lantern on some walls.
				var hs := _hash(n)
				if ch == "M" or ch == "X":   # lanterns either side of the Morvane gate (the only light it gives), and Grell's door
					for e3 in [-1, 1]:
						lanterns.push_front([wall_c + side * (0.75 * e3) + out * 0.18 + Vector3(0, 2.4, 0), out])
				if ch == "T":
					spires.append([wall_c - out * 1.0 + Vector3(0, top + 2.0, 0), 9.0])
				if (kl == 1 or kr == 1) and hs % 3 == 0 and not flat:
					var e2 := -1 if kl == 1 else 1
					spires.append([wall_c + side * (h * e2) + out * (o_top - 0.2) + Vector3(0, top, 0), 3.0 + float(hs % 5) * 0.5])
				if hs % 4 == 1 and ch == "#":
					lanterns.append([wall_c + out * 0.18 + Vector3(0, GROUND - 0.35, 0), out])
	var cob := _mat("aub_cobbles", Color(0.9, 0.9, 0.95), 2.0)
	cob.roughness = 0.35   # wet
	cob.metallic_specular = 0.7
	_add(root, floors, cob)
	for t in by_tex:
		var m := _mat(t, Color.WHITE)
		if t.begins_with("aub_up_") or t in ["aub_inn", "aub_tavern", "aub_library_up", "aub_temple_up", "aub_noble_up", "aub_morvane_up"]:
			m.emission_enabled = true
			m.emission = Color(1.0, 0.72, 0.4)
			m.emission_energy_multiplier = 1.4
			m.emission_texture = Ui.tex(t + "_glow")
			m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY   # only the lit windows glow
		_add(root, by_tex[t], m)
	_add(root, roofs, _mat("aub_slate", Color(0.9, 0.9, 0.95)))
	var slate := _mat("aub_slate", Color(0.8, 0.8, 0.85))
	for sp in spires:
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 0.5
		cm.height = sp[1]
		cm.radial_segments = 8
		var mi := MeshInstance3D.new()
		mi.mesh = cm
		mi.material_override = slate
		mi.position = sp[0] + Vector3(0, sp[1] / 2.0, 0)
		root.add_child(mi)
	if district == "hill":
		_morvane_tower(root)
	if DISTRICTS[district].has("sea_row"):
		_harbour(root)
	var lit := 0
	for ln in lanterns:
		_lantern(root, ln[0], ln[1], lit < 8)
		lit += 1

	for y in map.size():
		for x in map[y].length():
			var at := Vector3(x * CELL, 0, y * CELL)
			match map[y][x]:
				"F": _founders(root, at)
				"L": _lamp_post(root, at)
				"s": _stall(root, at)
				"B": _barrels(root, at)
				"+": _grave(root, at, x * 3 + y)
				"w": _yew(root, at)
				"W": _well(root, at)
				"D": _drain(root, at)
				"c": _crates(root, at)
				"P": _ship(root, at, false)
				"Z": _ship(root, at, true)
				var ch:
					if AubermontData.PEOPLE.has(ch) and not _gone(ch):
						_person(root, at, AubermontData.PEOPLE[ch])


## 1 if house `n`'s wall (seen from open `cell`) ends at an outside corner on side `e`, -1 at an
## inside corner, 0 if it runs straight on.
func _corner(n: Vector2i, cell: Vector2i, e: Vector2i) -> int:
	if not BUILDING.contains(_char(n + e)):
		return 1
	if BUILDING.contains(_char(cell + e)):
		return -1
	return 0


## A storey's face: from height y0 to y1, `o0` out from the wall line at the bottom and `o1` at the
## top (leaning out when o1 > o0). At corners it reaches further (outside) or less far (inside) by
## its jut, so neighbouring faces meet.
func _band(st: SurfaceTool, wall_c: Vector3, out: Vector3, side: Vector3, y0: float, y1: float, o0: float, o1: float,
		h: float, kl: int, kr: int) -> void:
	var bl := wall_c + out * o0 - side * (h + kl * o0) + Vector3(0, y0, 0)
	var br := wall_c + out * o0 + side * (h + kr * o0) + Vector3(0, y0, 0)
	var tl := wall_c + out * o1 - side * (h + kl * o1) + Vector3(0, y1, 0)
	var tr := wall_c + out * o1 + side * (h + kr * o1) + Vector3(0, y1, 0)
	var n := (tr - tl).cross(bl - tl).normalized()
	if n.dot(out) < 0:
		n = -n
	for v in [[tl, Vector2(0, 0)], [tr, Vector2(1, 0)], [br, Vector2(1, 1)], [tl, Vector2(0, 0)], [br, Vector2(1, 1)], [bl, Vector2(0, 1)]]:
		st.set_normal(n)
		st.set_uv(v[1])
		st.add_vertex(v[0])


## A flat underside at height y, from o0 to o1 out from the wall line.
func _flat(st: SurfaceTool, wall_c: Vector3, out: Vector3, side: Vector3, y: float, o0: float, o1: float,
		h: float, kl: int, kr: int) -> void:
	var a := wall_c + out * o0 - side * (h + kl * o0) + Vector3(0, y, 0)
	var b := wall_c + out * o0 + side * (h + kr * o0) + Vector3(0, y, 0)
	var c := wall_c + out * o1 + side * (h + kr * o1) + Vector3(0, y, 0)
	var d := wall_c + out * o1 - side * (h + kl * o1) + Vector3(0, y, 0)
	for v in [[a, Vector2(0, 0)], [b, Vector2(1, 0)], [c, Vector2(1, 0.2)], [a, Vector2(0, 0)], [c, Vector2(1, 0.2)], [d, Vector2(0, 0.2)]]:
		st.set_normal(Vector3.DOWN)
		st.set_uv(v[1])
		st.add_vertex(v[0])


func _lantern(root: Node3D, at: Vector3, out: Vector3, with_light: bool) -> void:
	var iron := _plain(Color(0.1, 0.1, 0.1))
	_box(root, at - out * 0.12 + Vector3(0, 0.25, 0), Vector3(0.05, 0.05, 0.05) + out.abs() * 0.25, iron)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(1.0, 0.75, 0.4)
	glass.emission_enabled = true
	glass.emission = Color(1.0, 0.62, 0.25)
	glass.emission_energy_multiplier = 1.2
	_box(root, at, Vector3(0.18, 0.28, 0.18), glass)
	_box(root, at + Vector3(0, 0.17, 0), Vector3(0.24, 0.05, 0.24), iron)
	if with_light:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.7, 0.4)
		l.light_energy = 1.4
		l.omni_range = 5.0
		l.position = at + out * 0.3
		root.add_child(l)


func _lamp_post(root: Node3D, at: Vector3) -> void:
	var iron := _plain(Color(0.08, 0.08, 0.09))
	_cyl(root, at + Vector3(0, 1.4, 0), 0.06, 2.8, iron)
	_cyl(root, at + Vector3(0, 0.1, 0), 0.16, 0.2, iron)
	_lantern(root, at + Vector3(0, 2.95, 0), Vector3.BACK, true)


## The Founders: five lords in stone on a plinth in a dry fountain, swords point-down, standing
## round a broken crown at their feet.
func _founders(root: Node3D, at: Vector3) -> void:
	var stone := _mat("aub_side", Color(0.85, 0.85, 0.88))
	_cyl(root, at + Vector3(0, 0.2, 0), 0.95, 0.4, stone)
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.1, 0.12, 0.14)
	water.roughness = 0.05
	_cyl(root, at + Vector3(0, 0.36, 0), 0.82, 0.04, water)
	_cyl(root, at + Vector3(0, 0.75, 0), 0.45, 0.8, stone)
	for i in 5:
		var a := i * TAU / 5.0
		var p := at + Vector3(cos(a) * 0.3, 1.15, sin(a) * 0.3)
		_cyl(root, p + Vector3(0, 0.45, 0), 0.09, 0.9, stone)
		var head := SphereMesh.new()
		head.radius = 0.08
		head.height = 0.16
		var mi := MeshInstance3D.new()
		mi.mesh = head
		mi.material_override = stone
		mi.position = p + Vector3(0, 0.98, 0)
		root.add_child(mi)
		_box(root, p + Vector3(cos(a) * 0.12, 0.35, sin(a) * 0.12), Vector3(0.03, 0.7, 0.03), stone)
	# The broken crown: a ring of points, two pieces apart.
	for i in 7:
		var a := i * TAU / 9.0
		_box(root, at + Vector3(cos(a) * 0.14, 1.2, sin(a) * 0.14), Vector3(0.04, 0.1, 0.04), stone, Vector3(0, -a, 0.3))


## A leaning headstone, black with age.
func _grave(root: Node3D, at: Vector3, seed_: int) -> void:
	var stone := _mat("aub_side", Color(0.75, 0.75, 0.78))
	var tilt := Vector3(0.12 * sin(seed_ * 1.3), 0.3 * sin(seed_ * 2.1), 0.1 * cos(seed_ * 0.7))
	_box(root, at + Vector3(0, 0.45, 0), Vector3(0.55, 0.9, 0.14), stone, tilt)
	var top := CylinderMesh.new()
	top.top_radius = 0.275
	top.bottom_radius = 0.275
	top.height = 0.14
	var mi := MeshInstance3D.new()
	mi.mesh = top
	mi.material_override = stone
	mi.position = at + Vector3(0, 0.9, 0)
	mi.rotation = tilt + Vector3(PI / 2, 0, 0)
	root.add_child(mi)
	_box(root, at + Vector3(0, 0.03, 0.4), Vector3(0.6, 0.06, 1.0), _plain(Color(0.14, 0.16, 0.12)))


## A dead yew: a black trunk and bare twisting branches.
func _yew(root: Node3D, at: Vector3) -> void:
	var bark := _plain(Color(0.08, 0.07, 0.06))
	_cyl(root, at + Vector3(0, 1.3, 0), 0.16, 2.6, bark, Vector3(0.05, 0, 0.08))
	for i in 6:
		var a := i * TAU / 6.0 + 0.4
		var r := Vector3(cos(a), 0, sin(a))
		_cyl(root, at + Vector3(0, 2.2 + (i % 3) * 0.3, 0) + r * 0.45, 0.04, 1.1, bark, Vector3(r.z * 0.9, 0, -r.x * 0.9))


func _well(root: Node3D, at: Vector3) -> void:
	var stone := _mat("aub_side", Color(0.8, 0.8, 0.82))
	_cyl(root, at + Vector3(0, 0.4, 0), 0.6, 0.8, stone)
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.04, 0.05, 0.06)
	water.roughness = 0.05
	_cyl(root, at + Vector3(0, 0.78, 0), 0.48, 0.03, water)
	var wood := _plain(Color(0.15, 0.11, 0.08))
	for sx in [-0.55, 0.55]:
		_box(root, at + Vector3(sx, 1.25, 0), Vector3(0.08, 1.7, 0.08), wood)
	_box(root, at + Vector3(0, 2.05, 0), Vector3(1.3, 0.08, 0.1), wood)


## The Morvanes' old tower, rising black behind their house, with one window lit near the top.
func _morvane_tower(root: Node3D) -> void:
	var stone := _mat("aub_morvane_wall", Color(0.7, 0.7, 0.75))
	var at := Vector3(12 * CELL, 0, 2 * CELL)
	_box(root, at + Vector3(0, 10.0, 0), Vector3(3.6, 20.0, 3.6), stone)
	var slate := _mat("aub_slate", Color(0.7, 0.7, 0.75))
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = 2.8
	cm.height = 6.0
	cm.radial_segments = 4
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = slate
	mi.position = at + Vector3(0, 23.0, 0)
	mi.rotation = Vector3(0, PI / 4, 0)
	root.add_child(mi)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.9, 0.4, 0.2)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.45, 0.2)
	glow.emission_energy_multiplier = 2.0
	_box(root, at + Vector3(0, 17.5, 1.81), Vector3(0.5, 1.2, 0.05), glow)


# ---------------------------------------------------------------- the docks

## Where a sea cell meets anything else: the quay's stone face down into the water, or the edge of
## a pier's planks.
func _quay(by_tex: Dictionary, cell: Vector2i, c: Vector3, h: float) -> void:
	for d in 4:
		var ch := _char(cell + Game.DIR_VEC[d])
		if SEA.contains(ch):
			continue
		var dv := Vector3(Game.DIR_VEC[d].x, 0, Game.DIR_VEC[d].y)
		if ch == "=":
			_tool(by_tex, "aub_planks")
			_quad(by_tex["aub_planks"], c + dv * h + Vector3(0, -0.12, 0), -dv, Vector3.UP, h, 0.12)
		else:
			_tool(by_tex, "aub_quay")
			_quad(by_tex["aub_quay"], c + dv * h + Vector3(0, -0.9, 0), -dv, Vector3.UP, h, 0.9)


const WATER_Y := -0.9

## The open water out to the horizon, a lighthouse on a rock in the mist, and gulls.
func _harbour(root: Node3D) -> void:
	var edge: float = (DISTRICTS[district].sea_row - 0.5) * CELL
	var pm := PlaneMesh.new()
	pm.size = Vector2(800, 500)
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.07, 0.11, 0.12)
	water.roughness = 0.18
	water.metallic = 0.3
	water.metallic_specular = 0.9
	var ripples := NoiseTexture2D.new()   # a slow swell, as a normal map
	var noise := FastNoiseLite.new()
	noise.frequency = 0.02
	ripples.noise = noise
	ripples.seamless = true
	ripples.as_normal_map = true
	ripples.bump_strength = 6.0
	water.normal_enabled = true
	water.normal_texture = ripples
	water.normal_scale = 0.6
	water.uv1_scale = Vector3(160, 100, 1)
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = water
	mi.position = Vector3(11 * CELL, WATER_Y, edge + 250)
	root.add_child(mi)
	# The city goes on along the shore both ways, past the end of the quay: roofs and walls in the mist.
	var w: int = map[0].length()
	var dark := _plain(Color(0.1, 0.1, 0.11))
	var roof := _mat("aub_slate", Color(0.6, 0.6, 0.65))
	for side in [-1, 1]:
		for i in 14:
			var hx: float = (-2.0 - i * 2.6) * CELL if side < 0 else (w + 1.0 + i * 2.6) * CELL
			var ht := 6.0 + float((i * 37 + side * 11 + 50) % 9)
			var dz := float((i * 53) % 5) * CELL
			_box(root, Vector3(hx, ht / 2.0, edge - 4.0 - dz), Vector3(2.4 * CELL, ht, 8.0), dark)
			_box(root, Vector3(hx, ht + 1.2, edge - 4.0 - dz), Vector3(2.4 * CELL, 0.2, 6.0), roof)
		# the quay running on, below the houses
		_box(root, Vector3((-20.0 if side < 0 else w + 19.0) * CELL, -0.45, edge - 2.0), Vector3(40 * CELL, 0.9, 4.0), _plain(Color(0.16, 0.16, 0.17)))
	# The breakwater, curving out from the east shore, with the lighthouse at its end.
	var stone_m := _plain(Color(0.2, 0.2, 0.21))
	for i in 12:
		var a := i / 11.0
		var bx := (w + 6.0 - a * 7.0) * CELL
		var bz := edge + 4.0 + a * 34.0
		_box(root, Vector3(bx, WATER_Y + 0.6, bz), Vector3(4.0, 1.8, 6.5), stone_m, Vector3(0, a * 0.5, 0))
	var at := Vector3((w - 1.0) * CELL, WATER_Y, edge + 40.0)
	_cyl(root, at + Vector3(0, 0.6, 0), 3.5, 1.6, _plain(Color(0.12, 0.12, 0.13)))
	var tower := CylinderMesh.new()
	tower.top_radius = 0.8
	tower.bottom_radius = 1.2
	tower.height = 11.0
	var tw := MeshInstance3D.new()
	tw.mesh = tower
	tw.material_override = _plain(Color(0.42, 0.42, 0.44))
	tw.position = at + Vector3(0, 6.9, 0)
	root.add_child(tw)
	var lamp := StandardMaterial3D.new()
	lamp.albedo_color = Color(1.0, 0.8, 0.5)
	lamp.emission_enabled = true
	lamp.emission = Color(1.0, 0.75, 0.4)
	lamp.emission_energy_multiplier = 4.0
	_cyl(root, at + Vector3(0, 13.0, 0), 0.7, 1.0, lamp)
	_cyl(root, at + Vector3(0, 13.7, 0), 0.9, 0.3, _plain(Color(0.1, 0.1, 0.1)))
	var gulls := _Gulls.new()
	gulls.position = Vector3(10 * CELL, 9.0, 10 * CELL)
	root.add_child(gulls)


## A ship moored along a pier, bow to the north, three cells long: a high stern, two masts with
## their sails furled, rigging. The Morvane ship is black, with a black pennant.
func _ship(root: Node3D, at: Vector3, black: bool) -> void:
	var hull := _plain(Color(0.07, 0.07, 0.08) if black else Color(0.28, 0.19, 0.12))
	var deck := _plain(Color(0.3, 0.26, 0.2))
	var wood := _plain(Color(0.18, 0.13, 0.09))
	var sail := _plain(Color(0.25, 0.25, 0.27) if black else Color(0.6, 0.56, 0.48))
	var y0 := WATER_Y
	_box(root, at + Vector3(0, y0 + 0.4, 0.3), Vector3(1.7, 1.5, 4.4), hull)
	_box(root, at + Vector3(0, y0 + 0.4, -2.0), Vector3(1.2, 1.5, 1.2), hull, Vector3(0, PI / 4, 0))   # the bow
	_box(root, at + Vector3(0, y0 + 1.6, 2.1), Vector3(1.8, 1.2, 1.0), hull)                           # the stern castle
	_box(root, at + Vector3(0, y0 + 1.17, 0.0), Vector3(1.5, 0.05, 4.0), deck)
	_box(root, at + Vector3(0, y0 + 1.0, -3.0), Vector3(0.08, 0.08, 1.6), wood, Vector3(-0.35, 0, 0))   # the bowsprit
	var tops: Array = []
	for m in [[-0.6, 8.0], [1.2, 6.5]]:
		var base: Vector3 = at + Vector3(0, y0 + 1.2, m[0])
		var tall: float = m[1]
		_cyl(root, base + Vector3(0, tall / 2.0, 0), 0.08, tall, wood)
		for k in [0.55, 0.85]:
			var yy: float = tall * k
			var span: float = 2.6 * (1.1 - k * 0.5)
			_box(root, base + Vector3(0, yy, 0), Vector3(span, 0.07, 0.07), wood)
			_cyl(root, base + Vector3(0, yy - 0.12, 0), 0.13, span * 0.92, sail, Vector3(0, 0, PI / 2))
		tops.append(base + Vector3(0, tall, 0))
	var rope := _plain(Color(0.08, 0.07, 0.06))
	var t0: Vector3 = tops[0]
	var t1: Vector3 = tops[1]
	_line(root, t0, at + Vector3(0, y0 + 1.1, -3.7), rope)
	_line(root, t0, t1, rope)
	_line(root, t1, at + Vector3(0, y0 + 2.2, 2.6), rope)
	for e in [-1.0, 1.0]:
		_line(root, t0 - Vector3(0, 0.3, 0), at + Vector3(0.85 * e, y0 + 1.2, -0.6), rope)
		_line(root, t1 - Vector3(0, 0.3, 0), at + Vector3(0.85 * e, y0 + 1.2, 1.2), rope)
	var flag := _plain(Color(0.05, 0.05, 0.06) if black else Color(0.6, 0.15, 0.12))
	_box(root, t0 + Vector3(0, -0.15, 0.45), Vector3(0.03, 0.25, 0.9), flag)


## A thin rope or spar from a to b.
func _line(root: Node3D, a: Vector3, b: Vector3, m: Material) -> void:
	var dir := b - a
	var up := Vector3.UP if absf(dir.normalized().y) < 0.99 else Vector3.RIGHT
	var bm := BoxMesh.new()
	bm.size = Vector3(0.025, 0.025, dir.length())
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = m
	mi.transform = Transform3D(Basis.looking_at(dir.normalized(), up), (a + b) / 2.0)
	root.add_child(mi)


func _crates(root: Node3D, at: Vector3) -> void:
	var wood := _plain(Color(0.3, 0.24, 0.16))
	_box(root, at + Vector3(-0.3, 0.4, 0.1), Vector3(0.8, 0.8, 0.8), wood, Vector3(0, 0.2, 0))
	_box(root, at + Vector3(0.45, 0.35, -0.3), Vector3(0.7, 0.7, 0.7), wood, Vector3(0, -0.1, 0))
	_box(root, at + Vector3(-0.2, 1.1, 0.0), Vector3(0.6, 0.6, 0.6), wood, Vector3(0, 0.5, 0))


## Gulls wheeling slowly over the harbour.
class _Gulls:
	extends Node3D
	var t := 0.0
	var birds: Array = []

	func _ready() -> void:
		var white := StandardMaterial3D.new()
		white.albedo_color = Color(0.85, 0.85, 0.85)
		white.cull_mode = BaseMaterial3D.CULL_DISABLED
		for i in 5:
			var b := Node3D.new()
			add_child(b)
			for e in [-1.0, 1.0]:
				var wing := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(0.45, 0.02, 0.14)
				wing.mesh = bm
				wing.material_override = white
				wing.position = Vector3(0.22 * e, 0, 0)
				var pivot := Node3D.new()
				pivot.add_child(wing)
				b.add_child(pivot)
			birds.append(b)

	func _process(delta: float) -> void:
		t += delta
		for i in birds.size():
			var b: Node3D = birds[i]
			var r := 6.0 + i * 2.5
			var a := t * (0.25 + i * 0.04) + i * 1.7
			b.position = Vector3(cos(a) * r, sin(t * 0.7 + i) * 1.2 + i * 0.8, sin(a) * r * 0.6)
			b.rotation.y = -a
			var flap := sin(t * 6.0 + i * 2.0) * 0.5
			(b.get_child(0) as Node3D).rotation.z = flap
			(b.get_child(1) as Node3D).rotation.z = -flap


## A heavy iron grate over the old drains, at the end of the lane.
func _drain(root: Node3D, at: Vector3) -> void:
	var iron := _plain(Color(0.07, 0.07, 0.08))
	_box(root, at + Vector3(0, 0.02, 0), Vector3(1.4, 0.04, 1.4), _plain(Color(0.02, 0.02, 0.02)))
	for i in 6:
		_box(root, at + Vector3(-0.6 + i * 0.24, 0.06, 0), Vector3(0.06, 0.06, 1.4), iron)
	_box(root, at + Vector3(0, 0.06, 0), Vector3(1.4, 0.06, 0.08), iron)


func _stall(root: Node3D, at: Vector3) -> void:
	var wood := _plain(Color(0.2, 0.15, 0.12))
	_box(root, at + Vector3(0, 0.45, 0), Vector3(1.4, 0.9, 0.8), wood)
	var cloth := _plain(Color(0.25, 0.18, 0.2))
	for sx in [-0.65, 0.65]:
		_box(root, at + Vector3(sx, 1.1, 0.35), Vector3(0.05, 2.2, 0.05), wood)
	_box(root, at + Vector3(0, 2.1, 0.1), Vector3(1.6, 0.05, 1.1), cloth, Vector3(0.25, 0, 0))


func _barrels(root: Node3D, at: Vector3) -> void:
	var wood := _plain(Color(0.22, 0.16, 0.12))
	for p in [Vector3(-0.35, 0.45, 0.2), Vector3(0.4, 0.45, -0.1), Vector3(0.0, 0.45, -0.5)]:
		_cyl(root, at + p, 0.32, 0.9, wood)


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


func _slope(st: SurfaceTool, eave: Vector3, ridge: Vector3, dv: Vector3, el: float, er: float, rl: float, rr: float) -> void:
	if rl + rr < 0.0:
		var mid := (rr - rl) / 2.0
		rl = -mid
		rr = mid
	var side := Vector3.UP.cross(-dv)
	var n := (ridge - eave).cross(side).normalized()
	if n.y < 0:
		n = -n
	var w := maxf(el + er, 0.01)
	var pts := [[ridge - side * rl, Vector2((el - rl) / w, 0)], [ridge + side * rr, Vector2((el + rr) / w, 0)],
		[eave + side * er, Vector2(1, 1)], [ridge - side * rl, Vector2((el - rl) / w, 0)],
		[eave + side * er, Vector2(1, 1)], [eave - side * el, Vector2(0, 1)]]
	for v in pts:
		st.set_normal(n)
		st.set_uv(v[1])
		st.add_vertex(v[0])


func _mat(tex: String, tint: Color, uv_scale := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = Ui.tex(tex)
	m.albedo_color = tint
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.uv1_scale = Vector3(uv_scale, uv_scale, 1)
	return m


func _plain(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.9
	return m


func _add(root: Node3D, st: SurfaceTool, m: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	root.add_child(mi)


func _box(root: Node3D, at: Vector3, sz: Vector3, m: Material, rot := Vector3.ZERO) -> void:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = m
	mi.position = at
	mi.rotation = rot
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
	var height: float = who.get("height", 1.75)
	sp.pixel_size = height / 256.0 * (128.0 / 122.0)
	sp.position = at + Vector3(0, height / 2.0 * (128.0 / 122.0) - 0.04, 0)
	root.add_child(sp)
