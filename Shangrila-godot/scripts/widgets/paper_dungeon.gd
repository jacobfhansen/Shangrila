class_name PaperDungeon
extends RefCounted
## The dungeons as a tunnel book (IDEAS.md, "Papercut everywhere"): walls, floors and ceilings are
## cut paper (assets/paper_*, from tools/paper_textures.py), drawn unshaded so the card shows its
## own colours, and the dark is the fog closing in. Across each passage, at every step, hangs a
## frame cut from card (two side wings and a top border, the middle open), so the way ahead reads
## as layer behind layer going off into the dark.

const CELL := 2.0


## The dark of a dungeon for unshaded paper: fog by depth, clear for the first step, closing to
## its colour (near black) by `far` metres.
static func dark(env: Environment, far: float, near := 1.0) -> void:
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_density = 1.0
	env.fog_depth_begin = near
	env.fog_depth_end = far
	env.fog_depth_curve = 0.8


## A paper surface: the paper version of a texture when there is one, else the texture itself.
static func mat(tex: String, tint := Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var paper := "paper_" + tex
	m.albedo_texture = Ui.tex(paper) if ResourceLoader.exists("res://assets/%s.png" % paper) else Ui.tex(tex)
	m.albedo_color = tint
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if tint.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


## A plain piece of card for the props (boxes, carts, bones): one colour, a darker cut edge on
## every face so the faces of a box read apart.
static func plain(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _edge()
	m.albedo_color = col
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if col.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


## A cut-out with transparent parts (the wings), seen from both sides.
static func cutout(tex: String, tint := Color.WHITE) -> StandardMaterial3D:
	var m := mat(tex, tint)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## A prop cut from card (assets/paper_dp_<name>.png) standing on the floor at `at`, turning to
## face you: `width` metres wide, its foot `lift` above `at`.
static func prop(root: Node3D, at: Vector3, name: String, width: float, lift := 0.0) -> Sprite3D:
	var sp := _sprite(name, width)
	sp.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sp.position = at + Vector3(0, lift + sp.texture.get_height() * sp.pixel_size / 2.0, 0)
	root.add_child(sp)
	return sp


## A cut-out fixed flat with its middle at `at`, its face turned toward `facing` (a lever on the
## wall, a ladder against it).
static func flat(root: Node3D, at: Vector3, name: String, width: float, facing: Vector3) -> Sprite3D:
	var sp := _sprite(name, width)
	sp.transform = Transform3D(Basis.looking_at(-facing, Vector3.UP), at)
	root.add_child(sp)
	return sp


static func _sprite(name: String, width: float) -> Sprite3D:
	var sp := Sprite3D.new()
	sp.texture = Ui.tex("paper_dp_" + name)
	sp.shaded = false
	sp.double_sided = true
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.pixel_size = width / float(sp.texture.get_width())
	return sp


static var _edge_tex: Texture2D = null


static func _edge() -> Texture2D:
	if _edge_tex == null:
		var n := 64
		var img := Image.create(n, n, false, Image.FORMAT_RGB8)
		for y in n:
			for x in n:
				var e := mini(mini(x, n - 1 - x), mini(y, n - 1 - y))
				var v := 0.62 if e < 2 else (0.85 if e < 4 else 1.0)
				v *= 1.0 + (float((x * 7 + y * 13) % 5) - 2.0) * 0.012
				img.set_pixel(x, y, Color(v, v, v))
		img.generate_mipmaps()
		_edge_tex = ImageTexture.create_from_image(img)
	return _edge_tex


## Hang the tunnel-book frames: one across every step of a passage that has wall on both sides.
## `solid(cell) -> bool` says where the rock is, `open(cell) -> bool` where one can stand; `style`
## picks the wings (mine, dig, cave: ragged rock in three cuts; jail, temple, brick, deep: a dressed
## arch). `height`: the passage's height. `skip(cell) -> bool` (optional): steps to leave clear.
static func wings(root: Node3D, size: Vector2i, solid: Callable, open: Callable, style: String,
		height := CELL, skip := Callable()) -> void:
	var variants := 3 if style in ["mine", "dig", "cave"] else 1
	var mats := []
	for v in variants:
		mats.append(cutout("paper_wing_%s_%d" % [style, v]))
	var tools := []
	for v in variants:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		tools.append(st)
	var counts := []
	counts.resize(variants)
	counts.fill(0)
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			if not open.call(c):
				continue
			for d in [Vector2i(1, 0), Vector2i(0, 1)]:   # each boundary once: east and south of a cell
				var n: Vector2i = c + d
				if not open.call(n):
					continue
				if skip.is_valid() and (skip.call(c) or skip.call(n)):
					continue
				var p := Vector2i(d.y, d.x)
				var left: bool = solid.call(c + p) or solid.call(n + p)
				var right: bool = solid.call(c - p) or solid.call(n - p)
				if not (left and right):
					continue
				if not (solid.call(c + p) and solid.call(n + p)) and not (solid.call(c - p) and solid.call(n - p)):
					continue   # where a side passage opens on both cells, leave the way clear
				var at := Vector3((x + d.x * 0.5) * CELL, height / 2.0, (y + d.y * 0.5) * CELL)
				var u := Vector3(p.x, 0, p.y) * (CELL / 2.0)
				var vv := Vector3(0, height / 2.0, 0)
				var k: int = (x * 31 + y * 17 + d.x) % variants
				_quad(tools[k], at, u, vv)
				counts[k] += 1
	for v in variants:
		if counts[v] == 0:
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = tools[v].commit()
		mi.material_override = mats[v]
		root.add_child(mi)


static func _quad(st: SurfaceTool, c: Vector3, u: Vector3, v: Vector3) -> void:
	var pts := [c - u + v, c + u + v, c + u - v, c - u - v]
	var uvs := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	var n := u.cross(v).normalized()
	for i in [0, 1, 2, 0, 2, 3]:
		st.set_normal(n)
		st.set_uv(uvs[i])
		st.add_vertex(pts[i])
