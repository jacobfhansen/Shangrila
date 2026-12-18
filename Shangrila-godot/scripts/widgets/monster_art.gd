class_name MonsterArt
extends Control
## A monster from the encounter window (EnemyPanel.draw_monster), drawn into a texture so a
## walkable area can stand it up as a flat cut-out, like FigureArt's townsfolk.

var def := {}
var pose := ""

## How some shapes stand in the world, where the drawing alone would mislead: `scale` of the box
## (a giant rat is still a rat), `foot` the units below the drawing's centre that touch the floor
## (30 for a figure standing on its feet), `lift` metres off the floor (things that fly).
const STANCE := {
	"rat": {"scale": 0.42, "foot": 19},
	"wolf": {"scale": 0.6, "foot": 28},
	"bat": {"scale": 0.38, "foot": 0, "lift": 1.4},
}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## A texture of the monster at its normal size (scale the sprite for big ones), rendered once
## in its own small viewport kept under `owner_node`. The drawing fills a 64-unit square: its
## feet stand at 30 units below the centre. `pose` "" is the encounter window's drawing;
## "slumped" / "slumped_bare" is one of the Tidefolk dead sitting against a wall, long gone,
## with or without the shell charm at its neck.
static func texture_for(owner_node: Node, def_: Dictionary, pose_ := "") -> Texture2D:
	var vp := SubViewport.new()
	vp.size = Vector2i(256, 256)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var a := MonsterArt.new()
	a.pose = pose_
	a.def = def_.duplicate()
	a.def.erase("size")
	a.size = Vector2(256, 256)
	vp.add_child(a)
	owner_node.add_child(vp)
	return vp.get_texture()


func _draw() -> void:
	if pose.begins_with("slumped"):
		_slumped(pose == "slumped")
		return
	EnemyPanel.draw_monster(self, def, Rect2(Vector2.ZERO, size), false)


## One of the Tidefolk dead, sitting where it died with its back to the wall: legs out along the
## floor, the long body sagging, the fish's head fallen on its chest, one webbed hand open on the
## stones. Scale gone grey and flaking, ribs showing through. `charm`: the white shell on a cord.
func _slumped(charm: bool) -> void:
	var c := size / 2.0
	var s := size.x / 64.0
	var col := Color("#7c867c")
	var dark := col.darkened(0.4)
	var bone := Color("#d8d2bc")
	var p := func(pts: Array) -> PackedVector2Array:
		var out := PackedVector2Array()
		for q in pts:
			out.append(c + q * s)
		return out
	draw_colored_polygon(EnemyPanel._ell(c + Vector2(2, 30) * s, 24 * s, 2.5 * s), Color(0, 0, 0, 0.35))   # its shadow
	# Legs out along the floor, one bent up at the knee.
	draw_colored_polygon(p.call([Vector2(-4, 24), Vector2(2, 24), Vector2(24, 28), Vector2(24, 31), Vector2(-4, 30)]), dark)
	draw_colored_polygon(p.call([Vector2(-2, 22), Vector2(4, 22), Vector2(15, 13), Vector2(12, 12)]), dark)
	draw_colored_polygon(p.call([Vector2(12, 12), Vector2(15, 13), Vector2(20, 29), Vector2(16, 30)]), dark)
	for k in 3:   # long toes
		draw_line(c + Vector2(24, 29.5) * s, c + Vector2(28, 26.5 + k * 1.6) * s, col, 1.0 * s)
	# The fin down its back, against the wall, torn.
	draw_colored_polygon(p.call([Vector2(-12, -6), Vector2(-17, -2), Vector2(-14, 3), Vector2(-18, 8), Vector2(-14, 12), Vector2(-17, 17), Vector2(-11, 20)]), dark.darkened(0.2))
	# The body, sagging back against the wall.
	draw_colored_polygon(p.call([Vector2(-11, 25), Vector2(5, 25), Vector2(6, 8), Vector2(2, -6), Vector2(-10, -8), Vector2(-13, 6)]), col)
	for k in 4:   # ribs, where the scale has gone
		draw_arc(c + Vector2(-3, 1 + k * 4.2) * s, 6.5 * s, -0.4, 1.9, 8, bone, 1.0 * s)
	for k in 5:   # what scale is left
		draw_arc(c + Vector2(-9 + (k % 2) * 3, 12 + k * 2.4) * s, 2 * s, 0, PI, 5, dark, 0.8 * s)
	# The head, fallen forward onto its chest.
	draw_colored_polygon(p.call([Vector2(-8, -10), Vector2(2, -14), Vector2(12, -8), Vector2(16, 0), Vector2(8, 2), Vector2(-2, -2)]), col.lightened(0.06))
	draw_line(c + Vector2(9, -3) * s, c + Vector2(15, 0) * s, Color(0.1, 0.12, 0.1), 1.2 * s)   # the lipless mouth
	draw_circle(c + Vector2(4, -8) * s, 2 * s, Color(0.08, 0.08, 0.08))   # an empty eye
	# An arm hanging, the webbed hand open on the floor.
	draw_polyline(p.call([Vector2(2, -2), Vector2(9, 10), Vector2(10, 23)]), col, 2.6 * s)
	for k in 4:
		draw_line(c + Vector2(10, 23) * s, c + Vector2(7 + k * 2.5, 28) * s, col.lightened(0.15), 1.0 * s)
	draw_polyline(p.call([Vector2(-9, -2), Vector2(-12, 10), Vector2(-9, 22)]), dark, 2.4 * s)   # the other, behind
	if charm:
		# A cord round the neck, and on it a shell, white, catching what light there is.
		draw_arc(c + Vector2(0, -6) * s, 6 * s, 0.1, 2.6, 12, Color("#a89878"), 0.9 * s)
		var sh := c + Vector2(-2, 1) * s
		draw_colored_polygon(PackedVector2Array([sh + Vector2(-3, -2) * s, sh + Vector2(3, -2) * s, sh + Vector2(0, 4) * s]), Color("#f6f2e6"))
		for k in 3:
			draw_line(sh + Vector2(-2 + k * 2, -2) * s, sh + Vector2(0, 3.5) * s, Color("#c8c0aa"), 0.6 * s)
		draw_arc(sh, 5 * s, 0, TAU, 16, Color(1, 1, 0.95, 0.25), 1.5 * s)


## A still cut-out (no swaying: the long dead), facing the viewer, `box` metres for the drawing's
## 64-unit square, feet 30 units below its centre.
static func still(root: Node3D, def_: Dictionary, at: Vector3, box: float, pose_ := "") -> Sprite3D:
	var sp := Sprite3D.new()
	sp.texture = texture_for(root, def_, pose_)
	sp.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sp.shaded = true
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.pixel_size = box / 256.0
	sp.offset = Vector2(0, 120)
	sp.position = at
	root.add_child(sp)
	return sp


## Stand monsters of `key` (Combat.MONSTERS) in a walkable area at `at` + each of `offs`, as lit
## cut-outs `height` metres tall that turn to face you. They are not still: each sways and
## breathes on its own slow beat, with now and then a twitch, so it reads as alive (and waiting).
## Returns the node holding them (move it to move them all).
static func stand(root: Node3D, key: String, at: Vector3, height: float, offs: Array, tint := Color.WHITE) -> Node3D:
	var def: Dictionary = Combat.MONSTERS[key]
	return stand_defs(root, [def], at, height / 54.0 * 64.0 / float(def.get("size", 1.0)), offs, tint)


## Like `stand`, for monster definitions: figure k is defs[k % defs.size()]. `box` is the height
## in metres of the drawing's 64-unit square (a figure of normal size is about 54 units tall),
## times each monster's own size.
static func stand_defs(root: Node3D, defs: Array, at: Vector3, box: float, offs: Array, tint := Color.WHITE) -> Node3D:
	var holder := Node3D.new()
	holder.position = at
	root.add_child(holder)
	var texs := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(at) ^ hash(defs.size())
	for k in offs.size():
		var def: Dictionary = defs[k % defs.size()]
		if not texs.has(def.name):
			texs[def.name] = texture_for(root, def)
		var sp := Sprite3D.new()
		sp.texture = texs[def.name]
		sp.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		sp.shaded = true   # lit by the torch, lost in the dark beyond it
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.flip_h = k % 2 == 1   # a pair turned toward each other
		var st: Dictionary = STANCE.get(def.get("shape", ""), {})
		sp.pixel_size = box * float(def.get("size", 1.0)) * float(st.get("scale", 1.0)) / 256.0
		sp.modulate = tint
		# Centred on the feet (30 units, 120 px, below the drawing's centre), so it sways from them.
		sp.offset = Vector2(0, float(st.get("foot", 30)) * 4.0)
		sp.position = offs[k] + Vector3(0, float(st.get("lift", 0.0)) + (0.15 * k if st.has("lift") else 0.0), 0)
		holder.add_child(sp)
		_sway(sp, rng)
	return holder


static func _sway(sp: Sprite3D, rng: RandomNumberGenerator) -> void:
	var beat := rng.randf_range(1.4, 2.2)
	var lean := rng.randf_range(4.0, 7.0)   # pixels side to side
	# Side to side, from the feet.
	var tw := sp.create_tween().set_loops()
	tw.tween_interval(rng.randf_range(0.0, 1.0))
	tw.tween_property(sp, "offset:x", lean, beat).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(sp, "offset:x", -lean, beat * 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(sp, "offset:x", 0.0, beat * 0.5).set_trans(Tween.TRANS_SINE)
	# Breathing (if they still do): a slow rise and settle.
	var br := sp.create_tween().set_loops()
	br.tween_interval(rng.randf_range(0.0, 0.8))
	br.tween_property(sp, "scale:y", 1.035, beat * 0.9).set_trans(Tween.TRANS_SINE)
	br.tween_property(sp, "scale:y", 0.99, beat * 0.9).set_trans(Tween.TRANS_SINE)
	# Now and then a twitch: a quick jerk aside and back.
	var tj := sp.create_tween().set_loops()
	tj.tween_interval(rng.randf_range(3.0, 6.0))
	tj.tween_property(sp, "offset:x", rng.randf_range(-14.0, 14.0), 0.08)
	tj.tween_property(sp, "offset:x", 0.0, 0.25).set_trans(Tween.TRANS_BACK)
