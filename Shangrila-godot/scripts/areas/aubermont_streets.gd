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
	# The hill, behind the iron gate: a road that climbs in switchbacks, up steps, from the gate past
	# the merchant houses (the Calders and the Ferrants, with a lookout over the roofs at the turn), to
	# Founders' Square halfway up (a fountain, the stands going up for Founders' Night, House
	# Aldane on its north side, the Hollins on its west), and on up to the avenue at the top, where
	# House Morvane stands alone with its tower behind it and a second lookout at the end. Its
	# servants' gate is in the side lane, which ends at a drain grate. Behind the houses run the
	# garden lanes (,): kitchen doors (e) to listen at, and nobody watching but the gardeners.
	# `levels`: how high each open square stands, in steps of STEP_H ("-" for walls).
	"hill": {"name": "the Hill", "map": [
		"##########################",
		"##############V.D#########",
		"###mmmmmmmMmmmm.##########",
		"##b...7............#######",
		"##b................#######",
		"#################.########",
		"######,,,,,,,,,,,.########",
		"######,######e###.########",
		"######,###jjJjjj#.########",
		"######,#qL........########",
		"######,#q.r.......########",
		"######,eQ....o.........###",
		"######,#q.........####.###",
		"######,#q.....nttL####.###",
		"######,###############.###",
		"######,,,,,,,,,,,,,,,,.###",
		"#########e###,###e####.###",
		"#######qqQqq#,qqQqq###..b#",
		"#####...................b#",
		"#####.################..b#",
		"#####.####################",
		"#####.####################",
		"#####.####################",
		"#####H####################",
	], "levels": [
		"--------------------------",
		"---------------e----------",
		"---------------e----------",
		"---eeeeeeeeeeeeeeee-------",
		"---eeeeeeeeeeeeeeee-------",
		"-----------------e--------",
		"------cccccccccccd--------",
		"------c----------c--------",
		"------b----------b--------",
		"------a--aaaaaaaaa--------",
		"------a--aaaaaaaaa--------",
		"------a--aaaaaaaaaaaaaa---",
		"------9--aaaaaaaaa----9---",
		"------8--aaaaaaaaa----8---",
		"------7---------------7---",
		"------66666666666666666---",
		"-------------6--------5---",
		"-------------5--------44--",
		"-----4444444444444444444--",
		"-----3----------------44--",
		"-----2--------------------",
		"-----1--------------------",
		"-----0--------------------",
		"--------------------------",
	], "tower": Vector2i(10, 0),
	"exits": {"H": "down", "M": "morvane", "V": "servants", "J": "lion", "Q": "noble"},
	"entrances": {
		"down": {"cell": Vector2i(5, 22), "dir": 2},
		"shiphouse": {"cell": Vector2i(9, 18), "dir": 0},
		"wheelhouse": {"cell": Vector2i(16, 18), "dir": 0},
		"lookout": {"cell": Vector2i(23, 18), "dir": 1},
		"square": {"cell": Vector2i(14, 10), "dir": 1},
		"sheafhouse": {"cell": Vector2i(9, 11), "dir": 3},
		"lion": {"cell": Vector2i(12, 9), "dir": 0},
		"morvane": {"cell": Vector2i(10, 3), "dir": 0},
		"servants": {"cell": Vector2i(15, 1), "dir": 3},
		"top": {"cell": Vector2i(3, 4), "dir": 3},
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
## Which great house each of the hill's other gates belongs to (AubermontData.noble_gate).
const NOBLE := {Vector2i(9, 17): "ship", Vector2i(16, 17): "wheel", Vector2i(8, 11): "sheaf"}
## The great houses' entrances on the hill (see _entrance): each its own. The Calders' timber porch,
## the Ferrants' railings and front garden before a portico, the Hollins' cloister arch with the
## bread hatch, the Aldanes' gatehouse over a yard of sand, and the Morvanes' deep iron arch.
const ENTRY := {Vector2i(9, 17): "calder", Vector2i(16, 17): "ferrant", Vector2i(8, 11): "hollin",
	Vector2i(12, 8): "aldane", Vector2i(10, 2): "morvane"}
## How far back from the street a house front stands behind its entrance.
const SETBACK := {"calder": 1.1, "ferrant": 1.4, "hollin": 1.2, "aldane": 1.6}
## Each great house's stone, as a tint on the pale card.
const HOUSE_TINT := {"calder": Color(1.12, 0.98, 0.84), "ferrant": Color(1.18, 1.18, 1.22),
	"hollin": Color(0.96, 1.03, 0.96), "aldane": Color(1.3, 0.82, 0.7)}
## The ways into the hill's garden lanes: lane square -> the street square outside its gate, and
## the way to face when the party is shown out there.
const LANE_GATES := {Vector2i(16, 6): [Vector2i(17, 6), 2], Vector2i(21, 15): [Vector2i(22, 15), 2],
	Vector2i(13, 17): [Vector2i(13, 18), 1]}
## The hill's kitchen doors in the garden lanes, and whose kitchen is behind each (AubermontData.listen).
const LISTEN := {Vector2i(9, 16): "ship", Vector2i(17, 16): "wheel", Vector2i(7, 11): "sheaf", Vector2i(13, 7): "lion"}
## How high one level of `levels` is (a step).
const STEP_H := 0.42
## The harbour: water, and the ships moored in it. No floor, no way through.
const SEA := "~pPZ"
## Grand fronts: flat, tall stone, no jutting storeys (the library, the temple, the great houses).
const FLAT := "yYuTmMVqQjJxXe"
const FLAT_TEX := {"y": ["aub_library", "aub_library_up"], "Y": ["aub_library_door", "aub_library_up"],
	"u": ["aub_temple", "aub_temple_up"], "T": ["aub_temple_door", "aub_temple_up"],
	"m": ["aub_morvane_wall", "aub_morvane_up"], "M": ["aub_morvane_gate", "aub_morvane_up"],
	"V": ["aub_servants_gate", "aub_morvane_up"], "q": ["aub_noble", "aub_noble_up"],
	"Q": ["aub_noble_gate", "aub_noble_up"], "j": ["aub_noble", "aub_noble_up"], "J": ["aub_lion_gate", "aub_noble_up"],
	"x": ["aub_warehouse", "aub_warehouse_up"], "X": ["aub_warehouse_door", "aub_warehouse_up"],
	"e": ["aub_hill_door", "aub_hill_wall"]}
## How many storeys a grand front stands (the rest: 4).
const FLAT_STOREYS := {"m": 5, "M": 5, "V": 5, "x": 3, "X": 3, "e": 3}
const CELL := DungeonView.CELL
const GROUND := 2.3      # the stone ground floor
const LANE_WALL := 1.75  # the garden walls along the hill's lanes, low enough for the trees to show
const UPPER := 1.9       # each storey above it
const JUT := 0.26        # how much further out each storey sits than the one below...
const MAX_JUT := 0.78    # ... up to this, so across a narrow street the eaves nearly meet
const BUILDING := "#IGSOHAYyTumMVqQjJKRNxXe"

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
	return _char(cell) in [".", "=", ","] or _gone(_char(cell))


func can_move(from: Vector2i, dir: int) -> bool:
	return is_open(from + Game.DIR_VEC[dir])


## Someone who has joined the party (or waits at an inn) is no longer in the street.
func _gone(ch: String) -> bool:
	return AubermontData.PEOPLE.has(ch) and AubermontData.gone(AubermontData.PEOPLE[ch].key)


## What is in a cell: {"kind": "person", "id"} / {"kind": "exit", "to"} / {"kind": "prop", "what"}
## / {"kind": "wall"} / {} for open cobbles.
func thing_at(cell: Vector2i) -> Dictionary:
	var ch := _char(cell)
	if ch in [".", "=", ","] or _gone(ch):
		return {}
	if ch == "e":
		return {"kind": "prop", "what": "listen"}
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
		"w": "yew", "W": "well", "D": "drain", "c": "crates", "P": "ship", "p": "ship", "Z": "black_ship",
		"o": "fountain", "t": "stands", "b": "lookout"}.get(ch, "")}


## How high the ground stands in a square (the hill climbs; elsewhere 0).
func ground(cell: Vector2i) -> float:
	var lv: Array = DISTRICTS[district].get("levels", [])
	if lv.is_empty() or cell.y < 0 or cell.y >= lv.size() or cell.x < 0 or cell.x >= lv[cell.y].length():
		return 0.0
	var k: int = "0123456789abcdefghijklmnop".find(lv[cell.y][cell.x])
	if k < 0:   # a prop or a person standing in the street: as high as the open square beside it
		for d in 4:
			var n: Vector2i = cell + Game.DIR_VEC[d]
			if n.y >= 0 and n.y < lv.size() and n.x >= 0 and n.x < lv[n.y].length() and lv[n.y][n.x] != "-":
				return ground(n)
		return 0.0
	return k * STEP_H


## A lane behind the houses (the hill's garden lanes).
func in_lane(cell: Vector2i) -> bool:
	return _char(cell) == ","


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
	# Cut paper (IDEAS.md, "Papercut everywhere"): the leaning houses stay as they are, folded card,
	# storey on storey, but every face is soot-dark card with its windows cut and lit in it, nothing
	# is lit by lamps, and the props are cut-outs. Round the town a ring of backdrop flats: roofs,
	# spires and chimney smoke (on the docks, the harbour's horizon to the south). The smoke (fog)
	# is the one effect.
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.fog_enabled = true   # the smoke of ten thousand chimneys
	env.fog_light_color = SKY
	env.fog_density = 0.018 if DISTRICTS[district].has("sea_row") else 0.026   # sea mist is thinner than chimney smoke
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	cam.fov = 75
	_sky(root)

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
			var c := Vector3(x * CELL, ground(cell), y * CELL)
			if SEA.contains(here):
				_quay(by_tex, cell, c, h)   # no floor: the stone (or a pier's edge) where the water starts
			elif here == "=":
				_tool(by_tex, "aub_planks")
				_quad(by_tex["aub_planks"], c, Vector3.UP, Vector3.FORWARD, h, h)
				for corner in [Vector3(-0.9, 0, -0.9), Vector3(0.9, 0, -0.9), Vector3(-0.9, 0, 0.9), Vector3(0.9, 0, 0.9)]:
					_cyl(root, c + corner + Vector3(0, -0.75, 0), 0.1, 1.7, _plain(Color(0.14, 0.11, 0.09)))
			elif here == ",":   # the hill's garden lanes: gravel, and the gardens' plants
				_tool(by_tex, "aub_lane_gravel")
				_quad(by_tex["aub_lane_gravel"], c, Vector3.UP, Vector3.FORWARD, h, h)
				_garden_lane(root, cell, c)
			elif district == "oldtown" and x >= 16 and y <= 9:
				_tool(by_tex, "aub_grass")
				_quad(by_tex["aub_grass"], c, Vector3.UP, Vector3.FORWARD, h, h)   # the graveyard
			else:
				_quad(floors, c, Vector3.UP, Vector3.FORWARD, h, h)
			_risers(by_tex, cell, c, h)
			if here == "b":
				continue   # a lookout's balustrade: open to the city beyond, no wall behind it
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
				var house := _house_of(n)
				var entry: String = ENTRY.get(n, "") if district == "hill" else ""
				var tk := func(t: String) -> String: return t + "@" + house if house != "" else t
				if entry != "" and entry != "morvane":
					low = "aub_door_" + entry
				var flat := FLAT.contains(ch)
				var blind := district == "hill" and ch == "#"   # the hill's garden walls: no windows, no jutting
				var low_wall := blind and here == ","   # in the garden lanes the walls are low: trees beyond
				if flat and entry == "":
					low = tk.call(FLAT_TEX[ch][0])
				elif blind:
					low = "aub_hill_wall"
					flat = true
				var side := Vector3.UP.cross(out)
				var side_g := Vector2i(roundi(side.x), roundi(side.z))
				var kl := _corner(n, cell, -side_g)
				var kr := _corner(n, cell, side_g)
				var storeys: int = ((1 if low_wall else 3) if blind else FLAT_STOREYS.get(ch, 4)) if flat else _storeys(n)
				var front_c := wall_c
				if SETBACK.has(entry):   # the front stands back behind its entrance
					wall_c += dv * float(SETBACK[entry])
					kl = 0
					kr = 0
				# The ground floor, flat against the street (the Morvanes': a deep arch, see _entrance).
				if entry != "morvane":
					_tool(by_tex, low)
					_band(by_tex[low], wall_c, out, side, 0.0, LANE_WALL if low_wall else GROUND, 0.0, 0.0, h, kl, kr)
				# The upper storeys, each further out than the last and leaning outward as it rises.
				for k in range(1, storeys):
					var up: String = ("aub_hill_wall" if blind else tk.call(FLAT_TEX[ch][1])) if flat else "aub_up_%d" % ((variant + k) % 4)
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
				if low_wall:   # a stone coping instead of a roof
					_obox(root, wall_c + Vector3(0, LANE_WALL + 0.06, 0), side, out, Vector3(CELL + 0.1, 0.12, 0.36), _mat("aub_hill_wall", Color(1.25, 1.25, 1.3)))
				else:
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
				if entry != "":
					_entrance(root, entry, front_c, wall_c, out, side, dv, h, top)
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
	_add(root, floors, _mat("aub_cobbles", Color.WHITE, 2.0))
	for t in by_tex:
		var parts: PackedStringArray = t.split("@")
		_add(root, by_tex[t], _mat(parts[0], HOUSE_TINT[parts[1]] if parts.size() > 1 else Color.WHITE))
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
		for lane in LANE_GATES:
			_garden_gate(root, lane, LANE_GATES[lane][0])
		if AubermontData.days_left() <= 6:
			_bunting(root)
	if DISTRICTS[district].has("sea_row"):
		_harbour(root)
	for ln in lanterns:
		_lantern(root, ln[0], ln[1])

	for y in map.size():
		for x in map[y].length():
			var at := Vector3(x * CELL, ground(Vector2i(x, y)), y * CELL)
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
				"o": _prop(root, at, "paper_aub_fountain", 2.6)
				"t": _prop(root, at, "paper_aub_stand_done" if AubermontData.days_left() <= 3 else "paper_aub_stand", 2.0)
				"b": _balustrade(root, Vector2i(x, y), at)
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


## A wall lantern, a cut-out hung out from the wall on its bracket.
func _lantern(root: Node3D, at: Vector3, _out: Vector3) -> void:
	_flat_at(root, "paper_aub_lantern", 0.32, at + Vector3(0, 0.1, 0))


func _lamp_post(root: Node3D, at: Vector3) -> void:
	_prop(root, at, "paper_aub_lamp", 0.8)


## The Founders: five lords in stone on a plinth in a dry fountain, swords point-down, standing
## round a broken crown at their feet.
func _founders(root: Node3D, at: Vector3) -> void:
	_prop(root, at, "paper_aub_founders", 2.3)


## A headstone, black with age, leaning.
func _grave(root: Node3D, at: Vector3, seed_: int) -> void:
	var sp := _prop(root, at, "paper_aub_grave", 0.7)
	sp.rotation.z = 0.12 * sin(seed_ * 1.3)


## A dead yew: a black trunk and bare twisting branches.
func _yew(root: Node3D, at: Vector3) -> void:
	_prop(root, at, "paper_aub_yew", 2.4)


func _well(root: Node3D, at: Vector3) -> void:
	_prop(root, at, "paper_aub_well", 1.7)


## The Morvanes' old tower, rising black behind their house, with one window lit near the top.
func _morvane_tower(root: Node3D) -> void:
	var stone := _mat("aub_morvane_wall", Color(0.7, 0.7, 0.75))
	var tc: Vector2i = DISTRICTS.hill.tower
	var at := Vector3(tc.x * CELL, ground(tc + Vector2i(0, 3)), tc.y * CELL)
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
	_box(root, at + Vector3(0, 17.5, 1.81), Vector3(0.5, 1.2, 0.05), _plain(Color(0.96, 0.6, 0.3)))


## A square of the garden lanes: against each wall a flower bed and, now and then, a pear tree
## trained flat on wires or ivy in flower; a small apple tree where the lane turns, a bee skep here
## and there.
func _garden_lane(root: Node3D, cell: Vector2i, c: Vector3) -> void:
	var h := CELL / 2.0
	var hs := _hash(cell)
	var open_dirs: Array = []
	for d in 4:
		var n: Vector2i = cell + Game.DIR_VEC[d]
		var ch := _char(n)
		var dv := Vector3(Game.DIR_VEC[d].x, 0, Game.DIR_VEC[d].y)
		if not BUILDING.contains(ch):
			open_dirs.append(d)
			continue
		if ch == "e":
			continue   # a kitchen door: keep it clear
		var wall := c + dv * h
		if ch == "#" and (hs + d) % 3 != 1:   # a tree in the garden beyond the low wall
			var tree := _prop(root, wall + dv * 0.9 + Vector3.UP.cross(dv) * (((hs + d) % 5) * 0.15 - 0.3), "paper_aub_lane_tree",
				3.6 + float((hs + d) % 4) * 0.3)
			tree.flip_h = (hs + d) % 2 == 0
			tree.modulate = [Color.WHITE, Color(0.85, 0.95, 0.8), Color(1.05, 1.0, 0.85)][(hs + d * 3) % 3]
		var k := (hs + d * 7) % 5
		if k != 4:
			_card(root, "paper_aub_lane_bed", wall - dv * 0.08 + Vector3(0, 0.3, 0), -dv, Vector3.UP, 0.9, 0.3, Color.WHITE, true)
		if k == 0 or k == 3:
			_card(root, "paper_aub_lane_espalier", wall - dv * 0.04 + Vector3(0, 0.95, 0), -dv, Vector3.UP, 0.8, 0.75, Color.WHITE, true)
		elif k == 1:
			var along := Vector3.UP.cross(dv) * (0.5 if hs % 2 == 0 else -0.5)
			_card(root, "paper_aub_lane_vine", wall - dv * 0.05 + along + Vector3(0, 0.95, 0), -dv, Vector3.UP, 0.4, 0.8, Color.WHITE, true)
		elif k == 2 and hs % 3 == 0:
			_prop(root, wall - dv * 0.32, "paper_aub_lane_skep", 0.42)
	# Where the lane turns a corner: a small apple tree in it.
	if open_dirs.size() == 2 and (open_dirs[0] + open_dirs[1]) % 2 == 1:
		var corner := Vector3.ZERO
		for d in 4:
			if not d in open_dirs:
				corner += Vector3(Game.DIR_VEC[d].x, 0, Game.DIR_VEC[d].y)
		_prop(root, c + corner * 0.55, "paper_aub_lane_tree", 1.5)


## The street square outside the nearest gate of the garden lanes, and the way to face there.
func lane_exit(from: Vector2i) -> Array:
	var best: Array = []
	var dist := 1 << 30
	for lane in LANE_GATES:
		var d: int = absi(lane.x - from.x) + absi(lane.y - from.y)
		if d < dist:
			dist = d
			best = LANE_GATES[lane]
	return best


## A gate into the garden lanes, where a street meets one: stone posts and an arch, the iron gate
## standing open into the lane, and a board on the post: PRIVATE.
func _garden_gate(root: Node3D, lane: Vector2i, street: Vector2i) -> void:
	var g := maxf(ground(lane), ground(street))
	var a := Vector3(street.x * CELL, g, street.y * CELL)
	var dv := Vector3(lane.x - street.x, 0, lane.y - street.y)   # from the street into the lane
	var out := -dv
	var side := Vector3.UP.cross(out)
	var b := a + dv * (CELL / 2.0)
	var stone := _mat("aub_hill_wall", Color(1.2, 1.2, 1.25))
	for e in [-1, 1]:
		_obox(root, b + side * (0.86 * e) + Vector3(0, 1.45, 0), side, out, Vector3(0.28, 2.9, 0.34), stone)
		_obox(root, b + side * (0.86 * e) + Vector3(0, 2.98, 0), side, out, Vector3(0.36, 0.12, 0.42), stone)
	_obox(root, b + Vector3(0, 2.75, 0), side, out, Vector3(1.5, 0.3, 0.3), stone)
	# The gate leaf, swung open against the lane's wall on the left.
	var hinge := b + side * 0.72
	var leaf_dir := dv.rotated(Vector3.UP, 0.25)
	_card(root, "paper_aub_garden_gate", hinge + leaf_dir * 0.36 + Vector3(0, 0.95, 0), leaf_dir.cross(Vector3.UP),
		Vector3.UP, 0.36, 0.95, Color.WHITE, true)
	# A chain across the way at waist height (stepped over easily enough), the board hung on it.
	var iron := _plain(Color(0.11, 0.11, 0.13))
	for e in [-1, 1]:
		var tip: Vector3 = b + side * (0.72 * e) + Vector3(0, 1.12, 0)
		var low := b + Vector3(0, 1.0, 0)
		var seg := _box_mesh(Vector3(tip.distance_to(low), 0.025, 0.025), iron)
		seg.transform = Transform3D(Basis(side, Vector3.UP, out).rotated(out, atan2(0.12, 0.72) * e), (tip + low) / 2.0)
		root.add_child(seg)
	_card(root, "paper_aub_private", b + out * 0.02 + Vector3(0, 0.86, 0), out, Vector3.UP, 0.3, 0.15)
	_card(root, "paper_aub_planks", b - out * 0.01 + Vector3(0, 0.86, 0), -out, Vector3.UP, 0.3, 0.15)


## Which great house a front on the hill belongs to ("" for none): its stone takes the house's tint.
func _house_of(n: Vector2i) -> String:
	if district != "hill":
		return ""
	var ch := _char(n)
	if ch in ["j", "J"]:
		return "aldane"
	if ch in ["q", "Q"]:
		if n.y == 17:
			return "calder" if n.x <= 12 else "ferrant"
		if n.x == 8:
			return "hollin"
	return ""


## A great house's entrance, between the street line (`front`) and its front (`back`, the same for
## the porch and the arch): `out` toward the street, `side` along it, `top` the eaves.
func _entrance(root: Node3D, kind: String, front: Vector3, back: Vector3, out: Vector3, side: Vector3,
		dv: Vector3, h: float, top: float) -> void:
	var tint: Color = HOUSE_TINT.get(kind, Color.WHITE)
	var iron := _plain(Color(0.11, 0.11, 0.13))
	var depth := front.distance_to(back)
	var mid := (front + back) / 2.0
	if depth > 0.01:
		# The sides of the gap between the neighbours, up to the eaves.
		for e in [-1, 1]:
			_card(root, "paper_aub_side", mid + side * (h * e) + Vector3(0, top / 2.0, 0), -side * e, Vector3.UP,
				depth / 2.0, top / 2.0, tint)
	match kind:
		"calder":
			# A porch of tarred timber on two posts, a ship's lantern under it, a bollard by the door.
			var tar := _plain(Color(0.16, 0.12, 0.1))
			for e in [-1, 1]:
				_cyl(root, front + dv * 0.15 + side * (0.74 * e) + Vector3(0, 1.15, 0), 0.07, 2.3, tar)
			_obox(root, mid + Vector3(0, 2.42, 0), side, out, Vector3(1.9, 0.07, depth + 0.2), tar, 0.18)
			_obox(root, front + dv * 0.15 + Vector3(0, 2.28, 0), side, out, Vector3(1.6, 0.12, 0.12), tar)
			_flat_at(root, "paper_aub_lantern", 0.3, front + dv * 0.45 + Vector3(0, 1.95, 0))
			_cyl(root, back + out * 0.3 + side * 0.62 + Vector3(0, 0.25, 0), 0.12, 0.5, tar)
			_card(root, "paper_aub_planks", mid + Vector3(0, 0.01, 0), Vector3.UP, out, h, depth / 2.0)
		"ferrant":
			# Iron railings on a low plinth, a gate between two posts, a path through a lawn to a
			# portico of two columns, up two steps.
			var stone := _mat("aub_hill_wall", Color(1.45, 1.45, 1.5))
			_card(root, "paper_aub_grass", mid + Vector3(0, 0.01, 0), Vector3.UP, out, h, depth / 2.0)
			_card(root, "paper_aub_cobbles", mid + Vector3(0, 0.02, 0), Vector3.UP, out, 0.3, depth / 2.0)
			for e in [-1, 1]:
				_obox(root, front + side * (0.7 * e) + Vector3(0, 0.12, 0), side, out, Vector3(0.6, 0.24, 0.18), stone)
				_obox(root, front + side * (0.4 * e) + Vector3(0, 0.75, 0), side, out, Vector3(0.16, 1.5, 0.16), stone)
				_cyl(root, front + side * (0.4 * e) + Vector3(0, 1.58, 0), 0.09, 0.16, stone)
				for k in 5:
					_cyl(root, front + side * ((0.5 + k * 0.1) * e) + Vector3(0, 0.75, 0), 0.015, 1.05, iron)
				_obox(root, front + side * (0.7 * e) + Vector3(0, 1.22, 0), side, out, Vector3(0.6, 0.03, 0.03), iron)
				# The portico: a column either side of the door.
				_cyl(root, back + out * 0.5 + side * (0.62 * e) + Vector3(0, 1.25, 0), 0.11, 2.3, stone)
			for k in 6:
				_cyl(root, front + side * (-0.3 + k * 0.12) + Vector3(0, 0.65, 0), 0.015, 1.2, iron)
			_obox(root, back + out * 0.5 + Vector3(0, 2.48, 0), side, out, Vector3(1.6, 0.26, 0.7), stone)
			for e in [-1, 1]:   # the pediment: two sloping slabs meeting over the door
				var b := Basis(out, -0.32 * e) * Basis(side, Vector3.UP, out)
				var mi := _box_mesh(Vector3(0.88, 0.1, 0.66), stone)
				mi.transform = Transform3D(b, back + out * 0.5 + side * (0.4 * e) + Vector3(0, 2.75, 0))
				root.add_child(mi)
			_obox(root, back + out * 0.35 + Vector3(0, 0.06, 0), side, out, Vector3(1.4, 0.12, 0.7), stone)
			_obox(root, back + out * 0.2 + Vector3(0, 0.18, 0), side, out, Vector3(1.4, 0.12, 0.4), stone)
		"hollin":
			# A cloister screen with a round arch, flagstones beyond, and in mourning grey cloth
			# hung across the arch.
			_card(root, "paper_aub_cobbles", mid + Vector3(0, 0.01, 0), Vector3.UP, out, h, depth / 2.0)
			_card(root, "paper_aub_arch_hollin", front + Vector3(0, 1.6, 0), out, Vector3.UP, h, 1.6, tint, true)
			_obox(root, front + Vector3(0, 3.25, 0), side, out, Vector3(2.0, 0.1, 0.4), _plain(Color(0.42, 0.43, 0.41)))
			if AubermontData.sheaf_shut():
				_card(root, "paper_aub_cloth", front + dv * 0.05 + Vector3(0, 1.3, 0), out, Vector3.UP, 0.64, 1.3)
		"aldane":
			# A gatehouse: two squat towers, battlements, the lion over the arch, and bars down to
			# the yard of raked sand.
			var red := _mat("aub_hill_wall", Color(1.25, 0.78, 0.66))
			_card(root, "paper_aub_cobbles", mid + Vector3(0, 0.01, 0), Vector3.UP, out, h, depth / 2.0, Color(1.5, 1.3, 0.95))
			for e in [-1, 1]:
				_obox(root, front + out * 0.2 + side * (0.74 * e) + Vector3(0, 2.0, 0), side, out, Vector3(0.52, 4.0, 1.2), red)
				for k in 2:
					for o in [-0.4, 0.4]:
						_obox(root, front + out * (0.2 + o) + side * ((0.6 + k * 0.28) * e) + Vector3(0, 4.12, 0), side, out, Vector3(0.16, 0.24, 0.3), red)
			_obox(root, front + out * 0.2 + Vector3(0, 3.2, 0), side, out, Vector3(1.0, 0.9, 1.2), red)
			var gilt := _plain(Color(0.8, 0.62, 0.26))
			_cyl(root, front + out * 0.82 + Vector3(0, 3.2, 0), 0.22, 0.04, gilt, Vector3(PI / 2, 0, 0) if absf(out.z) > 0.5 else Vector3(0, 0, PI / 2))
			for k in 9:
				_cyl(root, front + side * (-0.44 + k * 0.11) + Vector3(0, 1.35, 0), 0.02, 2.7, iron)
			for y in [0.5, 1.6, 2.6]:
				_obox(root, front + Vector3(0, y, 0), side, out, Vector3(1.0, 0.05, 0.05), iron)
		"morvane":
			# A deep pointed arch in the black wall, an iron grille in it, and the iron door at its end.
			var dark := Color(0.55, 0.55, 0.6)
			var d := 1.8
			var w := 0.62
			_card(root, "paper_aub_arch_morvane", front + Vector3(0, GROUND / 2.0, 0), out, Vector3.UP, h, GROUND / 2.0, Color.WHITE, true)
			for e in [-1, 1]:
				_card(root, "paper_aub_morvane_wall", front + dv * (d / 2.0) + side * (w * e) + Vector3(0, GROUND / 2.0, 0),
					-side * e, Vector3.UP, d / 2.0, GROUND / 2.0, dark)
			_card(root, "paper_aub_morvane_wall", front + dv * (d / 2.0) + Vector3(0, GROUND - 0.05, 0), Vector3.DOWN, out, w, d / 2.0, dark * 0.7)
			_card(root, "paper_aub_cobbles", front + dv * (d / 2.0) + Vector3(0, 0.01, 0), Vector3.UP, out, w, d / 2.0, dark)
			_card(root, "paper_aub_morvane_gate", front + dv * d + Vector3(0, GROUND / 2.0, 0), out, Vector3.UP, w, GROUND / 2.0)
			for k in 9:
				_cyl(root, front + dv * 0.5 + side * (-0.52 + k * 0.13) + Vector3(0, 0.95, 0), 0.022, 1.9, iron)
			for y in [0.4, 1.2]:
				_obox(root, front + dv * 0.5 + Vector3(0, y, 0), side, out, Vector3(1.2, 0.05, 0.05), iron)


## A card face (a paper texture) with its middle at `c`, facing `n`, `u` up its face.
func _card(root: Node3D, tex: String, c: Vector3, n: Vector3, u: Vector3, hw: float, hh: float,
		tint := Color.WHITE, cutout := false) -> void:
	var st := _st()
	_quad(st, c, n, u, hw, hh)
	_add(root, st, _paper(tex, tint, cutout))


## A box `sz` (along `side`, up, along `out`), tipped down toward the street by `tilt`.
func _obox(root: Node3D, at: Vector3, side: Vector3, out: Vector3, sz: Vector3, m: Material, tilt := 0.0) -> void:
	var mi := _box_mesh(sz, m)
	mi.transform = Transform3D(Basis(side, tilt) * Basis(side, Vector3.UP, out), at)
	root.add_child(mi)


func _box_mesh(sz: Vector3, m: Material) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = m
	return mi


## Where the ground steps up to a neighbouring square: the stone face of the step, facing down.
func _risers(by_tex: Dictionary, cell: Vector2i, c: Vector3, h: float) -> void:
	for d in 4:
		var n: Vector2i = cell + Game.DIR_VEC[d]
		if BUILDING.contains(_char(n)):
			continue
		var up := ground(n) - c.y
		if up <= 0.01:
			continue
		var dv := Vector3(Game.DIR_VEC[d].x, 0, Game.DIR_VEC[d].y)
		_tool(by_tex, "aub_hill_wall")
		_quad(by_tex["aub_hill_wall"], c + dv * h + Vector3(0, up / 2.0, 0), -dv, Vector3.UP, h, up / 2.0)


## A lookout's stone balustrade at the edge of the hill: posts and a rail, the city beyond.
func _balustrade(root: Node3D, cell: Vector2i, at: Vector3) -> void:
	var stone := _mat("aub_hill_wall", Color(0.95, 0.95, 1.0))
	var g := ground(cell)
	var across := Vector3(0, 0, 1) if _char(cell + Vector2i(-1, 0)) in [".", ","] or _char(cell + Vector2i(1, 0)) in [".", ","] else Vector3(1, 0, 0)
	var base := Vector3(at.x, g, at.z)
	_box(root, base + Vector3(0, 0.95, 0), across * CELL + Vector3(0.22, 0.12, 0.22) - across * 0.22, stone)
	_box(root, base + Vector3(0, 0.1, 0), across * CELL + Vector3(0.26, 0.2, 0.26) - across * 0.26, stone)
	for k in 5:
		_cyl(root, base + across * (-0.8 + k * 0.4) + Vector3(0, 0.5, 0), 0.07, 0.8, stone)


## Founders' Night coming: strings of lanterns and pennants across the square.
func _bunting(root: Node3D) -> void:
	var cloth := [_plain(Color(0.62, 0.18, 0.14)), _plain(Color(0.78, 0.62, 0.22)), _plain(Color(0.2, 0.3, 0.5)), _plain(Color(0.85, 0.82, 0.74))]
	var g := ground(Vector2i(13, 11))
	for row in 3:
		var z := (9.4 + row * 1.6) * CELL
		var x0 := 9.0 * CELL - 0.8
		var x1 := 17.0 * CELL + 0.8
		var n := 18
		for k in n:
			var t := (k + 0.5) / n
			var sag := 0.9 * 4.0 * t * (1.0 - t)
			var p := Vector3(lerpf(x0, x1, t), g + 4.6 - sag, z)
			_box(root, p, Vector3(0.28, 0.36, 0.02), cloth[(k + row) % 4], Vector3(0, 0, PI / 4))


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
const SKY := Color("#5c6068")   # a low sky of chimney smoke

## The open water out to the horizon (the lighthouse and the breakwater are on the backdrop), the
## quay running on under the houses either way, and gulls.
func _harbour(root: Node3D) -> void:
	var edge: float = (DISTRICTS[district].sea_row - 0.5) * CELL
	var pm := PlaneMesh.new()
	pm.size = Vector2(800, 500)
	var water := _paper("paper_marsh_water", Color(0.72, 0.8, 0.88), false)
	water.uv1_scale = Vector3(200, 125, 1)
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = water
	mi.position = Vector3(11 * CELL, WATER_Y, edge + 250)
	root.add_child(mi)
	var w: int = map[0].length()
	for side in [-1, 1]:
		_box(root, Vector3((-20.0 if side < 0 else w + 19.0) * CELL, -0.45, edge - 2.0), Vector3(40 * CELL, 0.9, 4.0), _mat("aub_quay", Color.WHITE))
	var gulls := _Gulls.new()
	gulls.position = Vector3(10 * CELL, 9.0, 10 * CELL)
	root.add_child(gulls)


## A ship moored along a pier, three cells long, as a stage flat seen side on (turning to face you):
## a high stern, two masts with their sails furled, rigging. The Morvane ship is black, with a
## black pennant.
func _ship(root: Node3D, at: Vector3, black: bool) -> void:
	var sp := Sprite3D.new()
	sp.texture = Ui.tex("paper_aub_black_ship" if black else "paper_aub_ship")
	sp.shaded = false
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.pixel_size = 7.5 / float(sp.texture.get_width())
	sp.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y   # turning to face you, like every cut-out
	sp.position = at + Vector3(0, WATER_Y + (520.0 - sp.texture.get_height() / 2.0) * sp.pixel_size, 0.3)
	root.add_child(sp)


func _crates(root: Node3D, at: Vector3) -> void:
	_prop(root, at, "paper_aub_crates", 1.6)


## Gulls wheeling slowly over the harbour: paper gulls, flapping.
class _Gulls:
	extends Node3D
	var t := 0.0
	var birds: Array = []

	func _ready() -> void:
		for i in 5:
			var b := Sprite3D.new()
			b.texture = Ui.tex("paper_aub_gull")
			b.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			b.shaded = false
			b.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			b.pixel_size = 0.9 / 128.0
			add_child(b)
			birds.append(b)

	func _process(delta: float) -> void:
		t += delta
		for i in birds.size():
			var b: Sprite3D = birds[i]
			var r := 6.0 + i * 2.5
			var a := t * (0.25 + i * 0.04) + i * 1.7
			b.position = Vector3(cos(a) * r, sin(t * 0.7 + i) * 1.2 + i * 0.8, sin(a) * r * 0.6)
			b.scale.y = 0.6 + 0.4 * absf(sin(t * 6.0 + i * 2.0))   # the wings beating


## A heavy iron grate over the old drains, at the end of the lane.
func _drain(root: Node3D, at: Vector3) -> void:
	var iron := _plain(Color(0.07, 0.07, 0.08))
	_box(root, at + Vector3(0, 0.02, 0), Vector3(1.4, 0.04, 1.4), _plain(Color(0.02, 0.02, 0.02)))
	for i in 6:
		_box(root, at + Vector3(-0.6 + i * 0.24, 0.06, 0), Vector3(0.06, 0.06, 1.4), iron)
	_box(root, at + Vector3(0, 0.06, 0), Vector3(1.4, 0.06, 0.08), iron)


func _stall(root: Node3D, at: Vector3) -> void:
	_prop(root, at, "paper_aub_stall", 1.9)


func _barrels(root: Node3D, at: Vector3) -> void:
	_prop(root, at, "paper_aub_barrels", 1.4)


## The sky's hangings: the city beyond as a ring of flats (roofs, spires, smoke), and dark clouds;
## on the docks the south half of the ring is the harbour's horizon instead.
func _sky(root: Node3D) -> void:
	var mid := Vector3(map[0].length() * CELL / 2.0, 0, map.size() * CELL / 2.0)
	var r := 46.0
	var segs := 16
	var sea: bool = DISTRICTS[district].has("sea_row")
	var rings := {"paper_aub_backdrop": _st(), "paper_aub_sea": _st()}
	for i in segs:
		var a0 := TAU * i / segs
		var a1 := TAU * (i + 1) / segs
		var south := sin((a0 + a1) / 2.0) > 0.0
		var tex := "paper_aub_sea" if sea and south else "paper_aub_backdrop"
		var p0 := mid + Vector3(cos(a0), 0, sin(a0)) * r
		var p1 := mid + Vector3(cos(a1), 0, sin(a1)) * r
		var lo := WATER_Y - 0.5 if sea else -1.5
		var hi := 18.0
		var u0 := float(i) / segs * 2.0
		var u1 := float(i + 1) / segs * 2.0
		for v in [[p0, lo, u0, 0.995], [p0, hi, u0, 0.006], [p1, hi, u1, 0.006], [p0, lo, u0, 0.995], [p1, hi, u1, 0.006], [p1, lo, u1, 0.995]]:
			rings[tex].set_uv(Vector2(v[2], v[3]))
			rings[tex].add_vertex(v[0] + Vector3(0, v[1], 0))
	for tex in rings:
		var bm := _paper(tex, Color.WHITE, true)
		bm.cull_mode = BaseMaterial3D.CULL_DISABLED
		bm.texture_repeat = true
		bm.disable_fog = true   # it is smoke already
		_add(root, rings[tex], bm)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2001
	for k in 7:
		var a := TAU * k / 7.0 + rng.randf_range(-0.3, 0.3)
		var sp := _sprite(root, "paper_cloud_%d" % (k % 3), rng.randf_range(11.0, 16.0), BaseMaterial3D.BILLBOARD_ENABLED)
		sp.modulate = Color(0.5, 0.52, 0.56)
		sp.position = mid + Vector3(cos(a), 0, sin(a)) * 40.0 + Vector3(0, rng.randf_range(16.0, 24.0), 0)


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


## A prop as a stage flat standing on the cobbles at `at`, turning to face you: `width` metres wide.
func _prop(root: Node3D, at: Vector3, tex: String, width: float) -> Sprite3D:
	var sp := _sprite(root, tex, width, BaseMaterial3D.BILLBOARD_FIXED_Y)
	sp.position = at + Vector3(0, sp.texture.get_height() * sp.pixel_size / 2.0 - 0.02, 0)
	return sp


## A cut-out hung with its middle at `at`, turning to face you.
func _flat_at(root: Node3D, tex: String, width: float, at: Vector3) -> Sprite3D:
	var sp := _sprite(root, tex, width, BaseMaterial3D.BILLBOARD_FIXED_Y)
	sp.position = at
	return sp


## Unlit paper: its colours as cut, `cutout` for flats with sky around them.
func _paper(tex: String, tint: Color, cutout: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = Ui.tex(tex)
	m.albedo_color = tint
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if cutout:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.5
	return m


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


## A town texture (aub_*) in its paper version (paper_aub_*), unlit.
func _mat(tex: String, tint: Color, uv_scale := 1.0) -> StandardMaterial3D:
	var m := _paper("paper_" + tex, tint, false)
	m.uv1_scale = Vector3(uv_scale, uv_scale, 1)
	return m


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
