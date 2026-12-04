class_name DrainsArea
extends RefCounted
## The Tidefolk's drains under Aubermont's docks (step 5, part 2): down the broken grating in Grell's
## warehouse. Walked by the dungeon screen like the mines (Game.site == "drains"), with the same
## static API as MinesArea and ShrineArea; what happens here is in DrainsQuest. See "Step 5, part 2:
## the Tidefolk's drains" in IDEAS.md.
##
## The old drains (level 1), north at the top. South of the inner wall, the city's own drain with
## its channel; north of it, the rooms where the Tidefolk hid, walled in behind their own bricks.
##   #  brick                 .  a walkway              ,  shallow water (walked through)
##   ~  the deep channel      <  the ladder up to Grell's warehouse
##   f  the thing's trail (salt-fish bones, barrel staves)
##   B  the breach: the inner wall, crumbled (climbed through; it can be sealed)
##   t  the survivors' tally   w  the soot drawing   W  the wall they bricked up behind them
##   k  a dead Tidefolk with a shell charm    b  a child's shell boat    c  their store
##   S  the sump: the way down into the flooded deep (only for those who can breathe there)
##   A C T  the Tidefolk dead (placed groups; T is the Tall One, the one from the warehouse)
##
## The flooded deep (level 2): all under water.
##   <  the sump, up to the drains     E  the drowned elder, at the sea gate     G  the sea gate
##   R  the elder's record, shells on knotted cords   c  the Tidefolk's pearls   n  the last of them
##   A B  the Tidefolk dead (placed groups)

const START := Vector2i(17, 14)
const START_FACING := 0
const NAMES := ["The old drains", "The flooded deep"]
const DRAIN_H := 2.6
const DEEP_H := 2.4
const CHANNEL_Y := -0.5
const SHALLOW := 0.06

const MAPS := [
	[
		"########w###########",
		"#....#......#.....c#",
		"t....#..T...#......#",
		"#..A....##.....C...#",
		"#....#..##..#......#",
		"###.##......###.####",
		"#k...#..~~..#..b...#",
		"#....#..~S.........#",
		"#....#......#......#",
		"#########B#####W####",
		"#..f...............#",
		"#,,,,,,,,,,,,,,,,,,#",
		"#~~~~~~~~~~~~~~~~,,#",
		"#,,,,,,,,,,,,,,,,,,#",
		"#..................#",
		"#################<##",
	],
	[
		"######G####R##",
		"#c...#E#.....#",
		"#....#.#..A..#",
		"#..B.......#.#",
		"##.###.###.#.#",
		"#.....<.....n#",
		"##############",
	],
]
const THINGS := [
	{"<": {"kind": "exit"}, "f": {"kind": "note"}, "B": {"kind": "breach"}, "t": {"kind": "tally"},
		"w": {"kind": "drawing"}, "W": {"kind": "bricked"}, "k": {"kind": "body"}, "b": {"kind": "boat"},
		"c": {"kind": "chest"}, "S": {"kind": "sump"}, "A": {"kind": "group"}, "C": {"kind": "group"},
		"T": {"kind": "group"}, "~": {"kind": "pool"}},
	{"<": {"kind": "up"}, "E": {"kind": "elder"}, "G": {"kind": "sea_gate"}, "R": {"kind": "record"},
		"c": {"kind": "chest"}, "n": {"kind": "remains"}, "A": {"kind": "group"}, "B": {"kind": "group"}},
]
const SOLID := ["exit", "breach", "tally", "drawing", "bricked", "body", "boat", "chest", "sump", "pool",
	"up", "elder", "sea_gate", "record", "remains"]
const GATES := []
const IN_ROCK := ["exit", "tally", "drawing", "bricked", "sea_gate", "record"]
const OPEN := ".,"

var eye := 1.0
var level: int:
	get: return Game.mine_level
var pos: Vector2i:
	get: return Game.pos
	set(v):
		Game.pos = v
		Game.visited[Vector3i(v.x, v.y, Game.vz())] = true
var facing: int:
	get: return Game.facing
	set(v): Game.facing = v


static func char_at(lv: int, cell: Vector2i) -> String:
	if lv < 1 or lv > MAPS.size() or cell.y < 0 or cell.y >= MAPS[lv - 1].size() \
			or cell.x < 0 or cell.x >= MAPS[lv - 1][cell.y].length():
		return "#"
	return MAPS[lv - 1][cell.y][cell.x]


static func kind_of(lv: int, ch: String) -> String:
	return THINGS[lv - 1].get(ch, {}).get("kind", "")


static func key(lv: int, ch: String) -> String:
	return "%d%s" % [lv, ch]


static func cleared(lv: int, ch: String, _cell := Vector2i.ZERO) -> bool:
	var q := func(k: String) -> String: return LehanQuests.get_q(k)
	var rest: bool = q.call("d_gate") == "open"   # the tide came in and took the dead out to sea
	match kind_of(lv, ch):
		"group": return rest or q.call("d_grp_" + key(lv, ch)) != ""
		"chest": return q.call("d_chest_" + key(lv, ch)) != ""
		"breach": return q.call("d_breach") == "sealed"
		"body": return q.call("d_charm") != ""
		"elder": return rest or q.call("d_elder") == "fought"
		"sea_gate": return rest
		"note": return q.call("d_trail") != ""
		"tally", "drawing", "bricked", "boat", "record", "remains": return q.call("d_" + kind_of(lv, ch)) != ""
	return false


static func walkable(lv: int, cell: Vector2i) -> bool:
	var ch := char_at(lv, cell)
	if ch == "#":
		return false
	return not kind_of(lv, ch) in SOLID


## Where the party comes out on a level: by the sump (up from the deep), by the sump's bottom (down).
static func arrive_near(lv: int, ch: String) -> Array:
	if lv == 1 and ch == ">":
		ch = "S"
	for y in MAPS[lv - 1].size():
		var x: int = MAPS[lv - 1][y].find(ch)
		if x < 0:
			continue
		var at := Vector2i(x, y)
		for d in [2, 1, 3, 0]:
			var n: Vector2i = at + Game.DIR_VEC[d]
			if walkable(lv, n):
				return [n, d]
	return []


func _char(cell: Vector2i) -> String:
	return char_at(level, cell)


func size() -> Vector2i:
	return Vector2i(MAPS[level - 1][0].length(), MAPS[level - 1].size())


func is_open(cell: Vector2i) -> bool:
	return walkable(level, cell)


func can_move(from: Vector2i, dir: int) -> bool:
	return walkable(level, from + Game.DIR_VEC[dir])


func thing_at(cell: Vector2i) -> Dictionary:
	var ch := _char(cell)
	if ch == "#":
		return {"kind": "wall"}
	if OPEN.contains(ch):
		return {}
	var k := kind_of(level, ch)
	if k == "":
		return {}
	var gone := cleared(level, ch, cell)
	if gone and k in ["group", "note"]:
		return {}
	return {"kind": k, "ch": ch, "key": key(level, ch), "cell": cell, "done": gone}


func ahead() -> Vector2i:
	return pos + Game.DIR_VEC[facing]


# ---------------------------------------------------------------- the 3D view

func _rocky(cell: Vector2i) -> bool:
	var ch := _char(cell)
	if ch == "B":
		return cleared(level, "B")   # the breach, once sealed, is wall again
	return ch == "#" or kind_of(level, ch) in IN_ROCK


const FACES := {"t": "drain_tally", "w": "drain_drawing", "W": "drain_bricked", "B": "drain_sealed",
	"G": "sea_gate", "R": "shell_record"}


func build(root: Node3D, cam: Camera3D) -> void:
	var deep := level == 2
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.fog_enabled = true
	if deep:
		# Under the sea: green-blue gloom, close and thick, light from nowhere in particular.
		env.background_color = Color(0.02, 0.08, 0.09)
		env.ambient_light_color = Color(0.3, 0.5, 0.52)
		env.ambient_light_energy = 0.9
		env.fog_light_color = Color(0.04, 0.16, 0.18)
		env.fog_density = 0.13
	else:
		env.background_color = Color.BLACK
		env.ambient_light_color = Color(0.34, 0.33, 0.29)
		env.ambient_light_energy = 1.0
		env.fog_light_color = Color(0.01, 0.012, 0.01)
		env.fog_density = 0.07
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	cam.fov = 75
	var cs := DungeonView.CELL
	var h := cs / 2.0
	var top := DEEP_H if deep else DRAIN_H
	var wall_tex := "deep_wall" if deep else "drain_brick"
	var floor_tex := "deep_floor" if deep else "drain_floor"
	var by_tex := {}
	var floors := _st()
	var ceils := _st()
	var shallow := _st()
	var channel := _st()
	var sz := size()
	for y in sz.y:
		for x in sz.x:
			var cell := Vector2i(x, y)
			if _rocky(cell):
				continue
			var ch := _char(cell)
			var c := Vector3(x * cs, 0, y * cs)
			_quad(ceils, c + Vector3(0, top, 0), Vector3.DOWN, Vector3.BACK, h, h)
			var low := 0.0
			if ch == "~" or ch == "S":
				_quad(channel, c + Vector3(0, CHANNEL_Y, 0), Vector3.UP, Vector3.FORWARD, h, h)
				low = CHANNEL_Y - 0.6
			else:
				_quad(floors, c, Vector3.UP, Vector3.FORWARD, h, h)
				if ch == ",":
					_quad(shallow, c + Vector3(0, SHALLOW, 0), Vector3.UP, Vector3.FORWARD, h, h)
			for d in 4:
				var n: Vector2i = cell + Game.DIR_VEC[d]
				var dv := Vector3(Game.DIR_VEC[d].x, 0, Game.DIR_VEC[d].y)
				if _rocky(n):
					var nch := _char(n)
					var tex: String = FACES.get(nch, wall_tex)
					if nch == "G" and cleared(level, "G"):
						tex = ""   # the sea gate stands open: the sea's own light beyond
					var bottom := low
					if tex != wall_tex:
						if tex != "":
							_tool(by_tex, tex)
							_quad(by_tex[tex], c + dv * h + Vector3(0, h, 0), -dv, Vector3.UP, h, h)
						else:
							_sea_light(root, c + dv * h + Vector3(0, h, 0), -dv)
						bottom = cs
					if nch == "<" and not deep:
						_ladder(root, c + dv * (h - 0.12), dv)
					_tool(by_tex, wall_tex)
					if top > bottom:
						_quad(by_tex[wall_tex], c + dv * h + Vector3(0, (bottom + top) / 2.0, 0), -dv, Vector3.UP, h, (top - bottom) / 2.0)
					if low < 0.0 and bottom > 0.0:
						_quad(by_tex[wall_tex], c + dv * h + Vector3(0, low / 2.0, 0), -dv, Vector3.UP, h, -low / 2.0)
				elif low < 0.0 and not _char(n) in ["~", "S"]:
					# The brick side of the channel, down to its bottom.
					_tool(by_tex, wall_tex)
					_quad(by_tex[wall_tex], c + dv * h + Vector3(0, low / 2.0, 0), dv, Vector3.UP, h, -low / 2.0)
	_add(root, floors, _mat(floor_tex, Color.WHITE))
	_add(root, ceils, _mat(wall_tex, Color(0.55, 0.55, 0.52)))
	for t in by_tex:
		var tint := Color.WHITE
		if t == "drain_sealed":
			tint = Color(1.15, 1.05, 0.95)
		_add(root, by_tex[t], _mat("drain_brick" if t == "drain_sealed" else t, tint))
	var murk := Color(0.26, 0.3, 0.22) if not deep else Color(0.3, 0.5, 0.5)
	var wm := _mat("marsh_water", murk, 1.0)
	wm.roughness = 0.08
	wm.metallic_specular = 0.9
	_add(root, channel, wm)
	var sm := _mat("marsh_water", Color(murk, 0.6))
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.roughness = 0.08
	_add(root, shallow, sm)

	for y in sz.y:
		for x in sz.x:
			var cell := Vector2i(x, y)
			var ch := _char(cell)
			var at := Vector3(x * cs, 0, y * cs)
			var done := cleared(level, ch, cell)
			match kind_of(level, ch):
				"group":
					if not done:
						_tidefolk(root, at, ch == "T", deep)
				"body": _body(root, at, done)
				"boat": _boat(root, at)
				"chest": _chest(root, at, done, deep)
				"note": _trail(root, at)
				"breach":
					if not done:
						_rubble(root, at)
				"sump": _sump(root, at)
				"elder":
					if not done:
						_elder(root, at)
					else:
						_box(root, at + Vector3(0, 0.3, -0.4), Vector3(1.2, 0.6, 0.8), _mat("deep_wall", Color(0.8, 0.85, 0.85)))
				"remains": _remains(root, at)
				"up": _shaft(root, at)
	if deep:
		_kelp(root, sz)
		_motes(root, cam)
	var torch := OmniLight3D.new()
	torch.light_color = Color(1.0, 0.8, 0.55) if not deep else Color(0.7, 0.95, 1.0)
	torch.light_energy = 2.0 if not deep else 1.4
	torch.omni_range = 11.0 if not deep else 7.0
	torch.omni_attenuation = 1.2
	torch.position = Vector3(0.15, 0.1, 0.1)
	cam.add_child(torch)
	var flicker := torch.create_tween().set_loops()
	if deep:
		# The light wavers, as if through moving water.
		flicker.tween_property(torch, "light_energy", 1.1, 0.9).set_trans(Tween.TRANS_SINE)
		flicker.tween_property(torch, "light_energy", 1.5, 1.1).set_trans(Tween.TRANS_SINE)
	else:
		flicker.tween_property(torch, "light_energy", 1.8, 0.23)
		flicker.tween_property(torch, "light_energy", 2.1, 0.31)
		flicker.tween_property(torch, "light_energy", 1.9, 0.19)


# ---------------------------------------------------------------- props

## The ladder up to the warehouse: iron rungs set into the brick, and grey light from the grating.
func _ladder(root: Node3D, at: Vector3, dv: Vector3) -> void:
	var iron := _plain(Color(0.28, 0.24, 0.2))
	var side := Vector3(dv.z, 0, -dv.x)
	for s in [-0.35, 0.35]:
		_box(root, at + side * s + Vector3(0, 1.3, 0), Vector3(0.06, 2.6, 0.06), iron)
	for k in 8:
		_box(root, at + Vector3(0, 0.25 + k * 0.32, 0), Vector3(absf(side.x) * 0.7 + 0.05, 0.05, absf(side.z) * 0.7 + 0.05), iron)
	var gl := OmniLight3D.new()
	gl.light_color = Color(0.75, 0.8, 0.85)
	gl.light_energy = 0.8
	gl.omni_range = 4.0
	gl.position = at + Vector3(0, 2.4, 0)
	root.add_child(gl)


## One of the Tidefolk dead, standing hunched in the dark: a long body bent forward, a fish's head,
## a ragged fin down the back. The Tall One is bigger.
func _tidefolk(root: Node3D, at: Vector3, tall: bool, deep: bool) -> void:
	var m := _plain(Color(0.5, 0.58, 0.52) if not deep else Color(0.42, 0.55, 0.55))
	var s := 1.25 if tall else 1.0
	var offs := [Vector3(0, 0, 0)] if tall else [Vector3(-0.35, 0, 0.15), Vector3(0.4, 0, -0.2)]
	for o in offs:
		var p: Vector3 = at + o
		_cyl(root, p + Vector3(0, 0.55 * s, 0), 0.17 * s, 1.1 * s, m, Vector3(0.25, 0, 0))
		var head := SphereMesh.new()
		head.radius = 0.15 * s
		head.height = 0.42 * s
		var mi := MeshInstance3D.new()
		mi.mesh = head
		mi.material_override = m
		mi.position = p + Vector3(0, 1.2 * s, -0.22 * s)
		mi.rotation = Vector3(1.2, 0, 0)
		root.add_child(mi)
		_box(root, p + Vector3(0, 0.95 * s, 0.12 * s), Vector3(0.03, 0.5 * s, 0.25 * s), _plain(Color(0.35, 0.42, 0.38)), Vector3(0.3, 0, 0))
		for sx in [-1, 1]:
			_cyl(root, p + Vector3(0.2 * sx * s, 0.75 * s, -0.12 * s), 0.05 * s, 0.75 * s, m, Vector3(0.5, 0, 0.25 * sx))
			var eye_m := StandardMaterial3D.new()
			eye_m.albedo_color = Color(0.85, 0.95, 0.9)
			eye_m.emission_enabled = true
			eye_m.emission = Color(0.7, 0.9, 0.85)
			eye_m.emission_energy_multiplier = 0.6
			_box(root, p + Vector3(0.08 * sx * s, 1.24 * s, -0.33 * s), Vector3(0.04, 0.04, 0.04) * s, eye_m)


## A dead Tidefolk slumped against the wall, long gone to bone and scale. Around its neck, until it
## is taken, a charm of white shell catches the light.
func _body(root: Node3D, at: Vector3, taken: bool) -> void:
	var bone := _plain(Color(0.72, 0.7, 0.62))
	_cyl(root, at + Vector3(-0.5, 0.3, 0.0), 0.16, 0.75, _plain(Color(0.4, 0.44, 0.38)), Vector3(0, 0, 1.05))
	var skull := SphereMesh.new()
	skull.radius = 0.13
	skull.height = 0.36
	var mi := MeshInstance3D.new()
	mi.mesh = skull
	mi.material_override = bone
	mi.position = at + Vector3(-0.78, 0.5, 0.0)
	mi.rotation = Vector3(0.4, 0, 1.1)
	root.add_child(mi)
	for k in 4:
		_box(root, at + Vector3(-0.1 + k * 0.12, 0.05, 0.25 + (k % 2) * 0.1), Vector3(0.3, 0.03, 0.03), bone, Vector3(0, k * 0.7, 0))
	if not taken:
		var sh := StandardMaterial3D.new()
		sh.albedo_color = Color(0.95, 0.92, 0.85)
		sh.emission_enabled = true
		sh.emission = Color(0.8, 0.9, 1.0)
		sh.emission_energy_multiplier = 0.7
		_box(root, at + Vector3(-0.62, 0.42, 0.12), Vector3(0.1, 0.12, 0.04), sh, Vector3(0, 0, 0.3))


## A child's boat cut from a big shell, on the floor by a little heap of small bones.
func _boat(root: Node3D, at: Vector3) -> void:
	var shell := SphereMesh.new()
	shell.radius = 0.25
	shell.height = 0.18
	var mi := MeshInstance3D.new()
	mi.mesh = shell
	mi.material_override = _plain(Color(0.82, 0.74, 0.62))
	mi.position = at + Vector3(0.2, 0.06, 0.1)
	mi.scale = Vector3(1.6, 1, 1)
	root.add_child(mi)
	_box(root, at + Vector3(0.2, 0.22, 0.1), Vector3(0.02, 0.3, 0.02), _plain(Color(0.5, 0.4, 0.3)))
	var bone := _plain(Color(0.75, 0.72, 0.64))
	for k in 5:
		_box(root, at + Vector3(-0.4 + k * 0.06, 0.03, -0.3 + (k % 2) * 0.08), Vector3(0.16, 0.025, 0.025), bone, Vector3(0, k * 1.1, 0))


## The Tidefolk's store (a niche of stacked stones), or, in the deep, a great clam shell.
func _chest(root: Node3D, at: Vector3, open: bool, deep: bool) -> void:
	if deep:
		var m := _plain(Color(0.7, 0.68, 0.6))
		for lid in [false, true]:
			var sm := SphereMesh.new()
			sm.radius = 0.5
			sm.height = 0.3
			var mi := MeshInstance3D.new()
			mi.mesh = sm
			mi.material_override = m
			mi.position = at + Vector3(0, 0.15 + (0.12 if lid else 0.0), 0 if not (lid and open) else 0.35)
			mi.rotation = Vector3(-0.9 if lid and open else 0.0, 0, 0)
			mi.scale = Vector3(1, 1, 0.85)
			root.add_child(mi)
		if not open:
			var pearl := StandardMaterial3D.new()
			pearl.albedo_color = Color(0.95, 0.95, 0.98)
			pearl.emission_enabled = true
			pearl.emission = Color(0.7, 0.8, 0.9)
			pearl.emission_energy_multiplier = 0.5
			_box(root, at + Vector3(0, 0.3, -0.42), Vector3(0.08, 0.08, 0.08), pearl)
		return
	var stone := _mat("drain_brick", Color(0.85, 0.85, 0.85))
	_box(root, at + Vector3(0, 0.3, 0), Vector3(0.8, 0.6, 0.55), stone)
	if not open:
		_box(root, at + Vector3(0, 0.64, 0), Vector3(0.85, 0.08, 0.6), stone)


## The thing's trail: bones of salt fish and the staves of a barrel, dragged down here.
func _trail(root: Node3D, at: Vector3) -> void:
	var wood := _plain(Color(0.42, 0.3, 0.18))
	for k in 4:
		_box(root, at + Vector3(-0.4 + k * 0.25, 0.03, 0.2 - k * 0.1), Vector3(0.1, 0.03, 0.7), wood, Vector3(0, 0.3 * k, 0))
	var bone := _plain(Color(0.78, 0.76, 0.68))
	for k in 6:
		_box(root, at + Vector3(0.3 - k * 0.12, 0.02, -0.4 + k * 0.05), Vector3(0.22, 0.02, 0.02), bone, Vector3(0, k * 0.9, 0))


## The breach: a hole in the inner wall where the old bricks gave way, and the heap of them.
func _rubble(root: Node3D, at: Vector3) -> void:
	var m := _mat("drain_brick", Color(0.9, 0.85, 0.8))
	var rng := RandomNumberGenerator.new()
	rng.seed = 9091
	for k in 16:
		var p := at + Vector3(rng.randf_range(-0.8, 0.8), rng.randf_range(0.05, 0.35), rng.randf_range(-0.7, 0.7))
		_box(root, p, Vector3(0.32, 0.14, 0.18), m, Vector3(rng.randf() * 0.6, rng.randf() * TAU, rng.randf() * 0.6))
	# What's left of the wall, jagged, at the sides and the top of the gap.
	for s in [-1, 1]:
		_box(root, at + Vector3(0.8 * s, 1.1, 0), Vector3(0.4, 2.2, 0.5), m)
	_box(root, at + Vector3(0, 2.25, 0), Vector3(2.0, 0.7, 0.5), m)


## The sump: black water in the channel, and the faint green of the sea far down in it.
func _sump(root: Node3D, at: Vector3) -> void:
	var gl := OmniLight3D.new()
	gl.light_color = Color(0.3, 0.8, 0.7)
	gl.light_energy = 0.7
	gl.omni_range = 3.0
	gl.position = at + Vector3(0, CHANNEL_Y - 0.3, 0)
	root.add_child(gl)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.05, 0.2, 0.18)
	m.emission_enabled = true
	m.emission = Color(0.1, 0.4, 0.35)
	m.emission_energy_multiplier = 0.4
	_cyl(root, at + Vector3(0, CHANNEL_Y + 0.01, 0), 0.6, 0.01, m)


## The way up from the deep: a shaft of grey light coming down through the water.
func _shaft(root: Node3D, at: Vector3) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.7, 0.9, 0.95, 0.18)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cyl(root, at + Vector3(0, DEEP_H / 2.0, 0), 0.6, DEEP_H, m)
	var gl := OmniLight3D.new()
	gl.light_color = Color(0.7, 0.9, 1.0)
	gl.light_energy = 0.8
	gl.omni_range = 4.0
	gl.position = at + Vector3(0, 1.8, 0)
	root.add_child(gl)


## The drowned elder: a great Tidefolk on a stone seat before the sea gate, one arm still raised
## to its wheel, holding it shut.
func _elder(root: Node3D, at: Vector3) -> void:
	var stone := _mat("deep_wall", Color(0.8, 0.85, 0.85))
	_box(root, at + Vector3(0, 0.3, -0.4), Vector3(1.2, 0.6, 0.8), stone)
	var m := _plain(Color(0.46, 0.56, 0.54))
	_cyl(root, at + Vector3(0, 1.0, -0.45), 0.25, 0.9, m, Vector3(-0.15, 0, 0))
	var head := SphereMesh.new()
	head.radius = 0.2
	head.height = 0.55
	var mi := MeshInstance3D.new()
	mi.mesh = head
	mi.material_override = m
	mi.position = at + Vector3(0, 1.6, -0.35)
	mi.rotation = Vector3(1.3, 0, 0)
	root.add_child(mi)
	_cyl(root, at + Vector3(0.28, 1.65, -0.75), 0.07, 0.9, m, Vector3(-0.7, 0, -0.2))   # arm up to the wheel
	_cyl(root, at + Vector3(-0.3, 0.75, -0.1), 0.07, 0.6, m, Vector3(1.2, 0, 0.2))
	for sx in [-1, 1]:
		var e := StandardMaterial3D.new()
		e.albedo_color = Color(0.85, 1.0, 0.95)
		e.emission_enabled = true
		e.emission = Color(0.6, 1.0, 0.9)
		e.emission_energy_multiplier = 0.9
		_box(root, at + Vector3(0.1 * sx, 1.65, -0.08), Vector3(0.05, 0.05, 0.05), e)


## The last of them: small bones curled round a clutch of pale eggs that never hatched.
func _remains(root: Node3D, at: Vector3) -> void:
	var bone := _plain(Color(0.78, 0.78, 0.72))
	for k in 9:
		var a := k * 0.6
		_box(root, at + Vector3(cos(a) * 0.4, 0.05, sin(a) * 0.35), Vector3(0.22, 0.03, 0.03), bone, Vector3(0, -a, 0))
	var egg := SphereMesh.new()
	egg.radius = 0.07
	egg.height = 0.14
	var em := _plain(Color(0.85, 0.88, 0.8))
	for k in 6:
		var mi := MeshInstance3D.new()
		mi.mesh = egg
		mi.material_override = em
		mi.position = at + Vector3(-0.1 + (k % 3) * 0.1, 0.07, -0.05 + (k / 3) * 0.1)
		root.add_child(mi)


## The open sea gate: the pale light of the open sea, where the gate was.
func _sea_light(root: Node3D, at: Vector3, n: Vector3) -> void:
	var st := _st()
	_quad(st, at, n, Vector3.UP, DungeonView.CELL / 2.0, DungeonView.CELL / 2.0)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.16, 0.36, 0.4)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_add(root, st, m)


## Weed growing up from the floor of the deep, here and there along the walls.
func _kelp(root: Node3D, sz: Vector2i) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4411
	var m := _plain(Color(0.2, 0.36, 0.22))
	var cs := DungeonView.CELL
	for y in sz.y:
		for x in sz.x:
			var cell := Vector2i(x, y)
			if not walkable(level, cell) or rng.randf() > 0.45:
				continue
			for i in 3:
				var p := Vector3(x * cs + rng.randf_range(-0.85, 0.85), 0, y * cs + rng.randf_range(-0.85, 0.85))
				if absf(p.x - x * cs) < 0.4 and absf(p.z - y * cs) < 0.4:
					continue   # not where the party stands
				var ht := rng.randf_range(0.6, 1.8)
				_box(root, p + Vector3(0, ht / 2.0, 0), Vector3(0.08, ht, 0.02), m, Vector3(rng.randf_range(-0.15, 0.15), rng.randf() * TAU, rng.randf_range(-0.15, 0.15)))


## Motes drifting slowly up through the water around the party.
func _motes(root: Node3D, cam: Camera3D) -> void:
	var p := CPUParticles3D.new()
	p.amount = 60
	p.lifetime = 6.0
	p.preprocess = 6.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(4, 1.5, 4)
	p.direction = Vector3(0, 1, 0)
	p.spread = 20.0
	p.gravity = Vector3(0, 0.05, 0)
	p.initial_velocity_min = 0.05
	p.initial_velocity_max = 0.15
	var q := QuadMesh.new()
	q.size = Vector2(0.025, 0.025)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.8, 0.95, 0.9, 0.6)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	q.material = m
	p.mesh = q
	p.local_coords = false
	cam.add_child(p)


# ---------------------------------------------------------------- mesh helpers

func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _tool(d: Dictionary, k: String) -> void:
	if not d.has(k):
		d[k] = _st()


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


func _box(root: Node3D, at: Vector3, sz: Vector3, m: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = m
	mi.position = at
	mi.rotation = rot
	root.add_child(mi)
	return mi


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
