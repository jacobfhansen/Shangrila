class_name MonsterArt
extends Control
## A monster from the encounter window (EnemyPanel.draw_monster), drawn into a texture so a
## walkable area can stand it up as a flat cut-out, like FigureArt's townsfolk.

var def := {}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## A texture of the monster at its normal size (scale the sprite for big ones), rendered once
## in its own small viewport kept under `owner_node`. The drawing fills a 64-unit square: its
## feet stand at 30 units below the centre.
static func texture_for(owner_node: Node, def_: Dictionary) -> Texture2D:
	var vp := SubViewport.new()
	vp.size = Vector2i(256, 256)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var a := MonsterArt.new()
	a.def = def_.duplicate()
	a.def.erase("size")
	a.size = Vector2(256, 256)
	vp.add_child(a)
	owner_node.add_child(vp)
	return vp.get_texture()


func _draw() -> void:
	EnemyPanel.draw_monster(self, def, Rect2(Vector2.ZERO, size), false)


## Stand monsters of `key` (Combat.MONSTERS) in a walkable area at `at` + each of `offs`, as lit
## cut-outs `height` metres tall that turn to face you. They are not still: each sways and
## breathes on its own slow beat, with now and then a twitch, so it reads as alive (and waiting).
static func stand(root: Node3D, key: String, at: Vector3, height: float, offs: Array, tint := Color.WHITE) -> void:
	var tex := texture_for(root, Combat.MONSTERS[key])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(at) ^ hash(key)
	for k in offs.size():
		var sp := Sprite3D.new()
		sp.texture = tex
		sp.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		sp.shaded = true   # lit by the torch, lost in the dark beyond it
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.flip_h = k % 2 == 1   # a pair turned toward each other
		sp.pixel_size = height / (54.0 * 4.0)   # a figure is about 54 of the drawing's 64 units tall
		sp.modulate = tint
		# Centred on the feet (30 units, 120 px, below the drawing's centre), so it sways from them.
		sp.centered = true
		sp.offset = Vector2(0, 120)
		sp.position = at + offs[k]
		root.add_child(sp)
		_sway(sp, rng)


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
