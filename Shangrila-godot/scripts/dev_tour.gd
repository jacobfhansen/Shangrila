extends Node
## Developer aid: `godot --path . -- --tour=<dir>` visits every screen and saves screenshots.
## Add `--part=quests` to run only the Lehan quests and the council (the whole tour is long), or
## `--part=mines` for the mines job, from the entrance to the report at the council, `--part=marsh`
## for the marsh and the shrine, `--part=north` for Aubermont and the drains (tools/tour.sh lists
## every part; it runs them side by side), or
## `--part=cutscenes` to play only the paper-cutout cutscenes, one after another (tools/cutscenes.sh;
## `--part=cutscenes:KIND` plays just that one).

var out := ""
var part := ""


func _ready() -> void:
	Wanderers.random_spawns = false   # the tour places its own wandering monsters (see _wanderers_demo)
	RoadEncounters.enabled = false   # no chance meetings on the road, but in the "roads" part
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tour="):
			out = a.substr(7)
		if a.begins_with("--part="):
			part = a.substr(7)
	# The same dice on every run of a part (and different ones for each part), so a run can be
	# repeated and its log compared with the last one's.
	Game.rng.seed = hash("tour:" + part)
	seed(hash("tour:" + part))
	DialogueBox.auto_pick = true   # a try is taken by the best who can, as before
	if part == "quests":
		_quests_only.call_deferred()
	elif part == "mines":
		_mines_part.call_deferred()
	elif part == "lehan":
		_lehan_part.call_deferred()
	elif part == "oggal":
		_oggal_part.call_deferred()
	elif part == "aubermont":
		_aubermont_part.call_deferred()
	elif part.begins_with("cutscenes"):
		_cutscenes_part.call_deferred()
	elif part == "battle":
		_battle_part.call_deferred()
	elif part == "road":
		_road_part.call_deferred()
	elif part == "roads":
		_roads_part.call_deferred()
	elif part == "magic":
		_magic_part.call_deferred()
	elif part == "marsh":
		_marsh_part.call_deferred()
	elif part == "north":
		_north_part.call_deferred()
	else:
		_run.call_deferred()


## Every cutscene in turn (CutoutScene.KINDS), with its name shown, and a screenshot of each
## halfway through. Run at normal speed by tools/cutscenes.sh, to watch them.
func _cutscenes_part() -> void:
	await get_tree().create_timer(0.5).timeout
	var only := part.get_slice(":", 1) if ":" in part else ""
	for k in CutoutScene.KINDS:
		if only != "" and not k.begins_with(only):
			continue
		var name_l := Ui.label(Game.main.current, "Cutscene: %s" % k, Vector2(20, 440), 16, Ui.GOLD, 600)
		var cut := CutoutScene.new()
		cut.kind = k
		Game.main.current.add_child(cut)
		print("cutscene ", k)
		var shots := [[0.3, "a"], [0.7, "b"]] if only == "" else [[0.1, "1"], [0.2, "2"], [0.35, "3"], [0.5, "4"], [0.62, "5"], [0.75, "6"], [0.9, "7"]]   # two moments of each (the shot itself takes about 0.4 s)
		while is_instance_valid(cut):
			if not shots.is_empty() and cut.t >= cut.length * shots[0][0]:
				var sh: Array = shots.pop_front()
				await _shot("cut_%s_%s" % [k.replace(":", "_"), sh[1]])
			await get_tree().process_frame
		name_l.queue_free()
		await get_tree().create_timer(0.8).timeout
	print("cutscenes part done")
	get_tree().quit()


## The fight window's paper stage: a road fight and a tunnel fight, shot as they play out.
func _battle_part() -> void:
	Checkpoints.start("mines", "tikkat")   # the whole company, Tikkat the host
	await get_tree().create_timer(1.0).timeout
	var fights := [["road", "76a_stage_road", [{"key": "brigand", "n": 3}, {"key": "renegade", "n": 1}]],
		["tunnel", "76b_stage_tunnel", [{"key": "bat", "n": 1}, {"key": "lurker", "n": 2}, {"key": "gloomweaver", "n": 4}]]]
	for fd in fights:
		for c in Game.party:
			c.hits = Game.full_hits(c)
		var battle := BattleWindow.new()
		battle.ground = fd[0]
		battle.host_index = Game.party.find(LehanQuests.host_char())
		Ui.place(battle, Rect2(20, 52, 600, 370))
		Game.main.current.add_child(battle)
		battle.done.connect(func(_r, _u): battle.queue_free())
		battle.start(fd[2])
		await _shot(fd[1] + "_0")
		if fd[0] == "road":
			# The speed slip: two clicks switch it and back (leaving the player's choice as it was).
			var was := BattleStage.fast_speed
			var tap := InputEventMouseButton.new()
			tap.button_index = MOUSE_BUTTON_LEFT
			tap.pressed = true
			tap.position = battle.stage._speed_rect().get_center()
			battle.stage._gui_input(tap)
			var now := BattleStage.fast_speed
			battle.stage._gui_input(tap)
			print("speed slip: ", was, " -> ", now, " -> ", BattleStage.fast_speed)
			# Hovering a figure shows its info card: a companion, then a monster.
			var st: BattleStage = battle.stage
			for pick in [["p", "76c_hover_companion"], ["m", "76d_hover_monster"]]:
				var f = st.fighters.filter(func(x): return x.side == pick[0])[0]
				var mv := InputEventMouseMotion.new()
				mv.position = st._chest(f)
				st._gui_input(mv)
				print("hover ", pick[0], ": ", st._info(f))
				await _shot(pick[1])
			var off := InputEventMouseMotion.new()
			off.position = Vector2(st.size.x / 2, 30)
			st._gui_input(off)
			# A death: the rules mark it as an event, and the stage stops for it.
			var probe := Combat.new(0, [{"key": "rat", "n": 1}])
			var victim: Dictionary = Game.party[1]
			var kept: int = victim.hits
			victim.hits = -99
			probe.events = []
			probe._check_dead(1)
			print("death event: ", probe.events.map(func(e): return e.type), " dead ", probe.dead.has(1))
			victim.hits = kept
			st._death(st.fighters.filter(func(x): return x.side == "p" and x.i == 1)[0])
			await get_tree().create_timer(0.7).timeout
			await _shot("76e_death")
			await get_tree().create_timer(2.0 * BattleStage._slow()).timeout
			print("death moment over: ", st.mourn.is_empty())
		var rounds := 0
		var shot := 0
		while is_instance_valid(battle) and battle.is_inside_tree() and rounds < 40:
			if not battle.spirit_btns[2].disabled:
				battle._on_spirit("ward" if not battle.spirit_btns[1].disabled else "none")
				rounds += 1
			elif shot < 4 and rounds >= 1:
				await get_tree().create_timer(0.25 + 0.1 * shot).timeout
				shot += 1
				await _shot("%s_%d" % [fd[1], shot])
				continue
			await get_tree().create_timer(0.1).timeout
		print("battle ", fd[0], ": over after ", rounds, " rounds")
	print("battle part done")
	get_tree().quit()


## Lehan as a paper theatre: views along its streets, then its inn, smith and council.
func _lehan_part() -> void:
	var m: Node = Game.main
	Checkpoints.start("council", "joss")
	await get_tree().create_timer(1.0).timeout
	var views := [[Vector2i(11, 18), 0, "70a_gate_road"], [Vector2i(11, 10), 0, "70b_square_north"],
		[Vector2i(12, 4), 2, "70c_square_south"], [Vector2i(11, 15), 3, "70d_tanners_row"],
		[Vector2i(13, 6), 1, "70e_inn_lane"], [Vector2i(4, 5), 0, "70f_smith_street"], [Vector2i(9, 9), 1, "70g_square_east"]]
	for v in views:
		var st: Node = m.current
		st.area.pos = v[0]
		st.area.facing = v[1]
		st.view.snap()
		st._after_move()
		await get_tree().create_timer(0.3).timeout
		await _shot(v[2])
	# The town plan, then M again: the world map, to look at.
	var st2: Node = m.current
	st2._unhandled_input(_key(KEY_M))
	await _shot("70h_town_plan")
	st2._unhandled_input(_key(KEY_M))
	await _shot("70i_world_glance")
	print("lehan: glance ", st2.glance != null, " plan ", st2.plan.visible)
	st2._unhandled_input(_key(KEY_M))
	print("lehan: closed ", st2.glance == null, " plan ", st2.plan.visible, " locked ", st2._locked())
	for scr in [["inn", "71a_inn"], ["shop", "71b_smith"], ["council", "71c_council"]]:
		m.goto(scr[0])
		await get_tree().create_timer(1.2).timeout
		await _shot(scr[1])
	# A long message with blank lines (the employer's door): the box must hold every line.
	m.goto("streets")
	await get_tree().create_timer(0.8).timeout
	m.message("The door opens a crack. A grey sleeve, an eye.\n\n\"Our business is done. Go away.\"\n\nThe door shuts, and a bolt slides home.")
	await get_tree().create_timer(0.5).timeout
	await _shot("71d_message_fit")
	m._modal_done.emit(true)
	await get_tree().create_timer(0.3).timeout
	print("lehan part done")
	get_tree().quit()


func _key(code: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	return e


## Aubermont in cut paper: views in each of its four districts.
func _aubermont_part() -> void:
	var m: Node = Game.main
	Checkpoints.start("aubermont", "joss")
	for k in ["aubermont_entered", "oldtown_entered", "hill_entered", "docks_entered"]:
		Game.story[k] = true   # no first-sight scenes this time
	await get_tree().create_timer(1.0).timeout
	var views := [["gate", Vector2i(7, 13), 0, "73a_gate_street"], ["gate", Vector2i(10, 8), 0, "73b_founders"],
		["gate", Vector2i(16, 6), 1, "73c_to_inn"], ["gate", Vector2i(8, 6), 3, "73d_to_oldtown"],
		["oldtown", Vector2i(7, 4), 0, "73e_library"], ["oldtown", Vector2i(9, 10), 1, "73f_temple"],
		["oldtown", Vector2i(18, 10), 0, "73g_graveyard"], ["hill", Vector2i(10, 4), 0, "73h_morvane"],
		["hill", Vector2i(5, 21), 0, "73i_hill_steps"], ["hill", Vector2i(20, 11), 3, "73n_hill_square"], ["docks", Vector2i(9, 5), 2, "73j_harbour"],
		["docks", Vector2i(5, 6), 2, "73k_black_ship"], ["docks", Vector2i(14, 6), 0, "73l_warehouse"],
		["docks", Vector2i(9, 4), 0, "73m_steps_up"],
		["hill", Vector2i(9, 18), 0, "74a_calder"], ["hill", Vector2i(16, 18), 0, "74b_ferrant"],
		["hill", Vector2i(9, 11), 3, "74c_hollin"], ["hill", Vector2i(12, 9), 0, "74d_aldane"],
		["hill", Vector2i(10, 3), 0, "74e_morvane"], ["hill", Vector2i(12, 18), 1, "74f_merchants_row"],
		["hill", Vector2i(14, 10), 0, "74g_square_aldane"], ["hill", Vector2i(12, 11), 3, "74h_square_hollin"],
		["hill", Vector2i(12, 18), 3, "74i_row_calder"], ["hill", Vector2i(20, 18), 3, "74j_row_ferrant"],
		["hill", Vector2i(16, 9), 3, "74k_aldane_gatehouse"],
		["hill", Vector2i(17, 6), 3, "74l_garden_gate"], ["hill", Vector2i(13, 18), 0, "74m_garden_gate_row"],
		["hill", Vector2i(21, 15), 1, "74n_garden_gate_inside"], ["hill", Vector2i(12, 15), 3, "74o_lane_west"],
		["hill", Vector2i(6, 12), 0, "74p_lane_north"], ["hill", Vector2i(9, 6), 1, "74q_lane_upper"]]
	for v in views:
		m.goto("city", {"district": v[0], "at_cell": [v[1].x, v[1].y], "facing": v[2]})
		await get_tree().create_timer(0.8).timeout
		await _shot(v[3])
	# Caught in the garden lanes and put out at the nearest gate.
	m.goto("city", {"district": "hill", "at_cell": [11, 15], "facing": 1})
	await get_tree().create_timer(0.8).timeout
	m.current._dialog("The garden lanes", [{"n": "Caught."}, {"fx": "lane:out"}])
	await _drive(m.current, [])
	await get_tree().create_timer(1.0).timeout
	print("garden lanes: put out at ", m.current.area.pos, " facing ", m.current.area.facing, " in lane ", m.current.area.in_lane(m.current.area.pos))
	# Replies by keyboard: down, and Enter picks the second.
	m.current._dialog("Keys", [{"choice": "keys", "options": [{"t": "First.", "silent": true, "after": [{"n": "Picked the first."}]},
		{"t": "Second.", "silent": true, "after": [{"n": "Picked the second."}]}]}])
	await get_tree().create_timer(1.0).timeout
	var kb: DialogueBox = m.current.find_children("*", "DialogueBox", true, false)[0]
	for k in [KEY_DOWN, KEY_ENTER]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.pressed = true
		Input.parse_input_event(ev)
		await get_tree().create_timer(0.3).timeout
		if k == KEY_DOWN:
			await _shot("74r_reply_by_keys")
	await get_tree().create_timer(0.8).timeout
	print("reply keys: ", kb.history.filter(func(l): return "Picked" in l))
	await _drive(m.current, [])
	await _who_tries()
	print("aubermont part done")
	get_tree().quit()


## One try each: the "Who tries?" picker, a failed try, and the reply greyed out once nobody can.
func _who_tries() -> void:
	var m: Node = Game.main
	m.goto("city", {"district": "oldtown", "at_cell": [7, 4], "facing": 0})
	await get_tree().create_timer(0.8).timeout
	# A long line (Old Henne's story) gets a smaller font, clear of the prompt.
	m.current._dialog("Talking to Old Henne", AubermontData._henne().slice(0, 3))
	await get_tree().create_timer(0.6).timeout
	var hb: DialogueBox = _find_box(m.current)
	for i in 3:
		if hb.text_label.text.length() > 200:
			break
		hb._next()
		await get_tree().create_timer(0.2).timeout
	await _shot("73s_long_line")
	print("long line: ", hb.text_label.text.length(), " chars at size ", hb.text_label.get_theme_font_size("font_size"))
	hb.get_parent().queue_free()
	m.current.talking = false
	await get_tree().create_timer(0.3).timeout
	var t := LehanQuests.attempt("tour_inscription", "lore", Game.NORMAL)
	var line := {"t": "Read the inscription over the door.", "silent": true, "try": t,
		"pass": [{"n": "{who} makes it out: \"Kept for the Hours.\""}], "fail": [{"n": "{who} can't make sense of it."}]}
	m.current._dialog("The Library of Brass", [{"n": "Old letters run along the lintel, half worn away."},
		{"choice": "tour_try", "options": [line, {"t": "Leave it.", "silent": true, "after": []}]}], "aubermont", "library")
	await get_tree().create_timer(0.5).timeout
	var box: DialogueBox = _find_box(m.current)
	DialogueBox.auto_pick = false
	for i in 20:
		box.skip_to_choice()
		if box.choosing != "":
			break
		await get_tree().create_timer(0.1).timeout
	box.choose(0)
	await get_tree().create_timer(0.3).timeout
	await _shot("73o_who_tries")
	print("who tries: ", box.choice_step.options.map(func(o): return o.get("bb", o.get("t", ""))))
	box.choose(0)   # the best tries: the line frame flashes green or red with a stamp
	await get_tree().create_timer(0.15).timeout
	await _shot("73q_check_result")
	print("who tries: rolled, failed by ", Game.story.get("tries", {}).get("tour_inscription", {}))
	await get_tree().create_timer(2.5).timeout
	box.flash_result(false, "Maera")   # and a red one
	await get_tree().create_timer(0.15).timeout
	await _shot("73r_check_failed")
	for c in Game.party:
		LehanQuests.note_failed(t, c)
	box.queue_free()
	m.current._dialog("The Library of Brass", [{"n": "Old letters run along the lintel, half worn away."},
		{"choice": "tour_try", "options": [line, {"t": "Leave it.", "silent": true, "after": []}]}], "aubermont", "library")
	await get_tree().create_timer(0.5).timeout
	box = _find_box(m.current)
	for i in 20:
		box.skip_to_choice()
		if box.choosing != "":
			break
		await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(0.3).timeout
	await _shot("73p_nobody_can")
	print("who tries, locked: ", LehanQuests.triers(t).size(), " can; tip: ", DialogueBox._try_tip(t, "").replace("\n", " | "))
	DialogueBox.auto_pick = true


## Oggal as a paper theatre: views along its boardwalks, and the world map looked at from there.
func _oggal_part() -> void:
	var m: Node = Game.main
	Checkpoints.start("marsh", "joss")
	Game.story["marsh_arrived"] = true   # no Orrun at the gate this time
	m.goto("village")
	await get_tree().create_timer(1.0).timeout
	var views := [[Vector2i(1, 6), 1, "72a_gate_boardwalk"], [Vector2i(3, 6), 0, "72b_trader"],
		[Vector2i(5, 4), 0, "72c_ubba"], [Vector2i(11, 6), 0, "72d_guest_hut"], [Vector2i(11, 7), 2, "72e_elder"],
		[Vector2i(14, 6), 1, "72f_shrine_causeway"], [Vector2i(8, 6), 3, "72g_west"], [Vector2i(6, 6), 2, "72h_south_water"]]
	for v in views:
		var vs: Node = m.current
		vs.area.pos = v[0]
		vs.area.facing = v[1]
		vs.view.snap()
		vs._after_move()
		await get_tree().create_timer(0.3).timeout
		await _shot(v[2])
	var vg: Node = m.current
	vg._unhandled_input(_key(KEY_M))
	await _shot("72i_world_glance")
	vg._unhandled_input(_key(KEY_ESCAPE))
	print("oggal: closed ", vg.glance == null, " locked ", vg._locked())
	print("oggal part done")
	get_tree().quit()


func _quests_only() -> void:
	await _shot("01_about")
	await _council_visits()
	await _lisbet_quest()
	await _boddo_quest()
	await _skee_quest()
	print("quests part done")
	get_tree().quit()


## The spirit's sheet, each page shot (opened here unless `open` and it is open already), then closed.
func _spirit_shots(prefix: String, open: bool) -> void:
	if open:
		SpiritSheet.open()
	await get_tree().create_timer(0.4).timeout
	var sh: SpiritSheet = null
	for ch in Game.main.get_children():
		if ch is SpiritSheet:
			sh = ch
	if sh == null:
		push_error("tour: the spirit's sheet did not open")
		return
	print("spirit: level ", Game.remnants(), " powers ", SpiritData.powers().size(), " remnants ", SpiritData.remnants().size(),
		" memories ", SpiritData.memories().map(func(x): return x.title), " lore ", SpiritData.lore().map(func(x): return x.title))
	for p in SpiritSheet.PAGES:
		sh._show(p)
		await _shot("%s_%s" % [prefix, p])
	sh.close()
	await get_tree().create_timer(0.2).timeout


func _shot(name: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.4).timeout
	var img := get_viewport().get_texture().get_image()
	img.save_png(out.path_join(name + ".png"))
	print("shot ", name)


func _make(nm: String, cls: int, icon: int, race := Game.HUMAN) -> Dictionary:
	return Game.make_character(nm, cls, race, icon)


## Plays many fights with default actions only, to check the balance.
func _simulate() -> void:
	var saved := Game.party.duplicate(true)
	for depth in [0, 7, 14, 20]:
		var t0 := Time.get_ticks_msec()
		var won := 0
		var rounds := 0
		var lost_hp := 0.0
		for n in 200:
			Game.party = saved.duplicate(true)
			for c in Game.party:
				c.hits = c.max_hits
				c.magic = c.max_magic
			var cb := Combat.new(depth)
			while cb.outcome() == "" and cb.round_no < 60:
				var o := {}
				for i in Game.party.size():
					if Game.party[i].hits > 0:
						o[i] = cb.default_order(i)
				for a in cb.begin_round(o):
					cb.act(a, o)
				cb.end_round()
			if cb.outcome() == "won":
				won += 1
			rounds += cb.round_no
			for c in Game.party:
				lost_hp += 1.0 - float(c.hits) / c.max_hits
		print("depth %d: won %d%%, avg %.1f rounds, avg hp lost %d%%" % [depth, won / 2, rounds / 200.0, lost_hp / (200 * Game.party.size()) * 100])
	Game.party = saved


## Rule checks for abilities, silver and experience, then the balance check with the real
## starting company. Restores the tour's party afterwards.
func _mechanics() -> void:
	var keep_party := Game.party
	var keep_roster := Game.roster
	var keep_story := Game.story.duplicate(true)
	var keep := [Game.location, Game.known.duplicate(), Game.town_known.duplicate(true), Game.pos]
	Game.start_company("joss", 0)
	for c in Game.party:
		var ab := []
		for k in Game.ABILITIES:
			if c.abilities[k] > 0:
				ab.append("%s %d" % [k, c.abilities[k]])
		print("%s: %s | hits %d mana %d enc %d silver %d power %d raise unit %d" % [c.name, ", ".join(ab),
			c.max_hits, c.max_magic, c.max_encum, c.silver, Game.power(c), Game.raise_unit(c)])
	var joss: Dictionary = Game.party[0]
	print("joss raise costs: combat %d toughness %d stealth %d (human -10%%)" % [Game.raise_cost(joss, "combat"),
		Game.raise_cost(joss, "toughness"), Game.raise_cost(joss, "stealth")])
	joss.xp = 300
	var hp0: int = joss.max_hits
	print("raise toughness: ", Game.raise_ability(joss, "toughness"), " -> ", joss.abilities.toughness,
		" hits ", hp0, " -> ", joss.max_hits, " xp left ", joss.xp, "; raise again (too poor): ", Game.raise_ability(joss, "toughness"))
	joss.abilities.toughness = 1
	Game.update_derived(joss)
	joss.xp = 0
	# Experience by fight level for Joss (power 3): even 1%, +1 doubles, -3 nothing.
	var cb := Combat.new(0, [{"key": "rat", "n": 1}])
	var row := []
	for lvl in range(0, 8):
		cb.level = lvl
		cb.seen = {0: true}
		row.append("L%d %.2f" % [lvl, cb.xp_for(0)])
	print("xp for joss by fight level: ", ", ".join(row))
	cb.level = 3
	cb.seen = {}
	cb.hidden = {0: 2}
	print("hid all fight: ", cb.xp_for(0), "; fell: ", (func(): cb.hidden = {}; cb.fell = {0: true}; return cb.xp_for(0)).call())
	var won := 0
	var xp_total := 0
	for n in 50:
		var fight := Combat.new(0)
		var keep_xp: Array = Game.party.map(func(c): return c.xp)
		for c in Game.party:
			c.hits = c.max_hits
		while fight.outcome() == "" and fight.round_no < 60:
			var o := {}
			for i in Game.party.size():
				if Game.party[i].hits > 0:
					o[i] = fight.default_order(i)
			for a in fight.begin_round(o):
				fight.act(a, o)
			fight.end_round()
		if fight.outcome() == "won":
			won += 1
			fight.rewards()
		for i in Game.party.size():
			xp_total += Game.party[i].xp - keep_xp[i]
	print("50 fights at the entrance: won %d, experience in total (all five) %d" % [won, xp_total])
	print("story xp, third of a raise: ", Game.story_xp(1.0 / 3.0), " -> ", Game.party.map(func(c): return c.xp))
	print("money: ", Game.money_string(Game.party_silver()), " pay 30: ", Game.pay(30), " -> ", Game.party_silver())
	for c in Game.party:
		c.xp = 0
	_simulate()
	Game.party = keep_party
	Game.roster = keep_roster
	Game.story = keep_story
	Game.location = keep[0]
	Game.known = keep[1]
	Game.town_known = keep[2]
	Game.pos = keep[3]


## The walkable market square: walk up to the crier by the well and hear the notice.
func _market_walk(shots: bool) -> void:
	var m: Node = Game.main
	m.goto("streets", {"at": "market", "into": true})
	await get_tree().create_timer(0.8).timeout
	var mk: Node = m.current
	if shots:
		await _shot("24a_market")
	# Up the square until the crier stands just ahead (where the walk starts depends on the story).
	for i in 6:
		if mk.area.thing_at(mk.area.ahead()).get("kind", "") == "person":
			break
		mk._walk(0)
		await get_tree().create_timer(0.3).timeout
	if shots:
		await _shot("24b_market_crier")
	mk._walk(0)   # into the crier: a talk
	await get_tree().create_timer(0.4).timeout
	for ch in mk.get_children():
		for g in ch.get_children():
			if g is DialogueBox:
				g.skip_to_choice()
				if shots:
					await _shot("24c_market_talk")
				g.finished.emit()
				await get_tree().process_frame
				if is_instance_valid(g) and g.is_inside_tree():
					g.finished.emit()   # the Goodbye button
	await get_tree().create_timer(0.3).timeout
	print("market: at ", mk.area.pos, " known ", Game.known, " town ", Game.town_known.get("lehan", []))
	if shots:
		mk._turn(-1)
		await get_tree().create_timer(0.4).timeout
		await _shot("24d_market_west")
		mk._turn(-1)
		await get_tree().create_timer(0.4).timeout
		await _shot("24e_market_south")
		mk._turn(-1)
		await get_tree().create_timer(0.4).timeout
		mk._walk(0)
		mk._walk(0)
		await get_tree().create_timer(0.5).timeout
		await _shot("24f_market_east")
		mk.map_btn.button_pressed = true
		mk._on_map()
		await get_tree().create_timer(0.3).timeout
		await _shot("24g_town_plan")
		print("plan spots: ", mk.plan.spots.keys())
		mk._travel("inn")
		await get_tree().create_timer(0.4).timeout
		await _shot("24h_at_inn")
		print("travel inn: at ", mk.area.pos, " facing ", mk.area.facing, " ahead ", mk.area.thing_at(mk.area.ahead()))
		mk._travel("hideout")
		await get_tree().create_timer(0.4).timeout
		await _shot("24i_tanners_row")
		mk._use_ahead()   # knock at the employer's door
		await get_tree().create_timer(1.2).timeout
		await _shot("24i2_employer_door")
		await _drive(mk, [])
		await get_tree().create_timer(0.4).timeout
		mk._turn(-1)
		await get_tree().create_timer(0.3).timeout
		mk._turn(-1)
		await get_tree().create_timer(0.4).timeout
		await _shot("24j_tanners_row_east")
		mk._travel("smith")
		await get_tree().create_timer(0.4).timeout
		await _shot("24k_at_smith")
		mk._travel("gate")
		await get_tree().create_timer(0.4).timeout
		await _shot("24l_at_gate")


func _run() -> void:
	var m: Node = Game.main
	await _shot("01_about")
	for sl in Game.save_slots():   # the tour's own saves from earlier runs: the title starts fresh
		DirAccess.remove_absolute(Game.slot_path(sl))
	m.goto("title")
	await _shot("02_title")
	m.goto("prologue")
	await get_tree().create_timer(3.2).timeout   # the eyelids, half open
	await _shot("02a_prologue_waking")
	var box: DialogueBox = m.current.box
	for k in 6:
		box._next()
	await get_tree().create_timer(2.6).timeout
	await _shot("02b_prologue_chatter")
	box.skip_to_choice()
	await _shot("02c_prologue_host_choice")
	box.choose(PrologueData.ORDER.find("ithrae"))
	box.skip_to_choice()
	await get_tree().create_timer(1.6).timeout   # let the touch flash fade
	await _shot("02d_prologue_choice")
	box.choose(0)
	box._next()
	await _shot("02e_prologue_after")
	box.open_history()
	await _shot("02f_prologue_history")
	box.close_history()
	Game.new_game()
	Game.party = [_make("Brand", Game.WARRIOR, 0), _make("Oldo", Game.MAGE, 1), _make("Sira", Game.THIEF, 5),
		_make("Tavi", Game.RANGER, 9)]
	Game.roster = [_make("Morn", Game.CLERIC, 12), _make("Fen", Game.MONK, 3)]
	m.goto("inn")
	await _shot("03_inn")
	Game.party[0].items[Game.SLOT_RHAND] = 3
	Game.party[0].items[Game.SLOT_HEAD] = 4
	Game.party[0].items[Game.PACK_FIRST] = 0
	Game.party[0].items[Game.PACK_FIRST + 1] = 0
	m.goto("view", {"party": true, "index": 0})
	await _shot("05_view")
	var vw: Node = m.current
	var c0: Dictionary = Game.party[0]
	c0.items[12] = 30
	c0.items[Game.SLOT_FEET] = 0   # the boots start worn; take them off to test the drop
	c0.items[15] = 7
	var src := Slot.new(); src.slot_id = Game.SLOT_FEET; src.kind = "equip"
	print("fits boots on feet: ", vw.can_drop(vw.slots[Game.SLOT_FEET], {"from": "pack", "src": 15, "item": 7}), " helmet on feet: ", vw.can_drop(vw.slots[Game.SLOT_FEET], {"from": "pack", "src": 15, "item": 4}))
	vw.drop(vw.slots[Game.SLOT_FEET], {"from": "pack", "src": 15, "item": c0.items[15]})
	print("feet now ", c0.items[Game.SLOT_FEET], " pack15 ", c0.items[15])
	# Swaps: a sword from the pack onto the hand that holds one trades places with it; a helmet
	# onto the hand would send the sword to the head, so that is refused.
	Game.set_slot(c0, 16, 44)
	var rh: Slot = vw.slots[Game.SLOT_RHAND]
	print("swap sword ok: ", vw.can_drop(rh, {"from": "pack", "src": 16, "item": 44}))
	vw.drop(rh, {"from": "pack", "src": 16, "item": 44})
	print("swap: hand ", c0.items[Game.SLOT_RHAND], " pack16 ", c0.items[16], " log: ", vw.log_label.text)
	print("helmet from head onto hand: ", vw.can_drop(vw.slots[Game.SLOT_RHAND], {"from": "equip", "src": Game.SLOT_HEAD, "item": 4}))
	Game.set_slot(c0, 17, 3, 2)   # two longswords in a stack: one goes to the hand, the steel one to the pack
	vw.drop(vw.slots[Game.SLOT_RHAND], {"from": "pack", "src": 17, "item": 3})
	print("swap from stack: hand ", c0.items[Game.SLOT_RHAND], " pack17 ", c0.items[17], "x", Game.qty(c0, 17),
		" steel sword in pack: ", c0.items.slice(Game.PACK_FIRST).has(44))
	c0.health = 1
	var mouth: Slot = null
	for ch in vw.get_children():
		if ch is Slot and ch.kind == "mouth": mouth = ch
	vw.drop(mouth, {"from": "pack", "src": 12, "item": 30})
	print("after cheese health ", c0.health, " log: ", vw.log_label.text)
	src.free()
	Game.location = "lehan"
	m.goto("world")
	await _shot("06b_world")
	var hp0: Array = Game.party.map(func(c): return c.health)
	print("travel: ", Game.travel("mines", 1), " endurance ", hp0, " -> ", Game.party.map(func(c): return c.health), " at ", Game.location)
	for i in Game.party.size():
		Game.party[i].health = hp0[i]
	Game.location = "lehan"
	m.goto("shop")
	var sh: Node = m.current
	sh.drop(null, {"item": 32})
	sh.drop(null, {"item": 13})
	sh.drop(null, {"item": 13})
	await _shot("07_shop")
	var before := Game.party_silver()
	await sh._on_pay()
	print("paid: ", before - Game.party_silver(), " expected 14; brand pack: ", Game.party[0].items.slice(10, 28))
	Game.story["mines_entered"] = true   # no arrival scene over the screenshots
	Game.mine_level = 1
	Game.pos = MinesArea.START + Vector2i(2, 0)
	Game.facing = 1
	m.goto("dungeon")
	await _shot("08_dungeon")
	var dg: Node = m.current
	for step in [0, 0, 0]:
		dg._walk(step)
		await get_tree().create_timer(0.3).timeout
	await _shot("09_dungeon_corridor")
	dg._turn(1)
	await get_tree().create_timer(0.3).timeout
	dg._walk(0)
	await get_tree().create_timer(0.3).timeout
	await _shot("10_dungeon_room")
	dg.map_btn.button_pressed = true
	dg._on_map()
	await _shot("11_map")
	dg.map_btn.button_pressed = false
	dg._on_map()
	# --- combat
	_mechanics()
	Game.pos = MinesArea.START
	Game.rng.seed = 7
	var tour_fight := Combat.new(12)
	tour_fight.will = false   # nobody runs: the tour needs this fight won to go on
	dg.start_combat(tour_fight)
	await _shot("12_combat_command")
	dg._on_action("attack")
	await _shot("13_combat_target")
	# Click a monster on the stage: the order is given, then taken back (Esc).
	var foe = dg.stage.fighters.filter(func(f): return f.side == "m")[0]
	var pick := InputEventMouseButton.new()
	pick.button_index = MOUSE_BUTTON_LEFT
	pick.pressed = true
	pick.position = foe.home - Vector2(0, 16)
	dg.stage._gui_input(pick)
	print("stage pick: ", dg.orders, " now ", dg.cur, " ", dg.phase)
	dg._back()
	print("stage pick taken back: ", dg.orders, " now ", dg.cur, " ", dg.phase)
	dg._on_tactics()
	await _shot("14_tactics")
	m._modal_done.emit(true)
	await get_tree().process_frame
	dg._on_defaults()
	await get_tree().create_timer(0.9).timeout
	await _shot("15_combat_resolve")
	dg.auto_btn.button_pressed = true
	dg._on_auto()
	var t := 0
	while dg.combat != null and t < 400:
		await get_tree().create_timer(0.1).timeout
		t += 1
	await _shot("16_combat_end")
	dg.log_view.rtl.get_v_scroll_bar().value = 0
	await _shot("16b_log_scrolled")
	print("combat over, phase '", dg.phase, "' log: ", dg.log_lines.slice(-4))
	if m.modal_open:
		m._modal_done.emit(true)
	await get_tree().create_timer(0.2).timeout
	if m.current_name != "dungeon":
		print("party lost, now at ", m.current_name)
		get_tree().quit()
		return
	print("save ok: ", Game.save_game("dungeon"))
	var n := Game.party.size()
	Game.new_game()
	print("load -> ", Game.load_game(), " party ", Game.party.size(), "==", n, " pos ", Game.pos, " name ", Game.party[0].name, " items type ", typeof(Game.party[0].items[6]))
	print("start part done")
	get_tree().quit()


## A new game: the prologue, the road to Lehan with the ambush, and Lehan.
func _road_part() -> void:
	await get_tree().create_timer(0.5).timeout
	await _new_game_route()
	print("road part done")
	get_tree().quit()


## New game: prologue -> the road to Lehan with the ambush -> the town map of Lehan.
func _new_game_route() -> void:
	var m: Node = Game.main
	m.goto("prologue", {"new_game": true})
	var box: DialogueBox = m.current.box
	box.skip_to_choice()
	box.choose(PrologueData.ORDER.find("tikkat"))
	box.skip_to_choice()
	box.choose(1)
	box.skip_to_choice()
	await get_tree().create_timer(1.6).timeout
	await _shot("17_prologue_end")
	m.current._on_continue()
	print("company: ", Game.party.map(func(c): return "%s %s %s" % [c.name, Game.RACES[c.race], Game.CLASSES[c.cls]]),
		" at ", Game.location, " known ", Game.known, " story ", Game.story)
	await get_tree().create_timer(3.0).timeout
	await _shot("18_road_chatter")
	var world: Node = m.current
	var rb: DialogueBox = null
	for ch in world.get_children():
		if ch is DialogueBox:
			rb = ch
	rb.skip_to_choice()
	await _shot("19_road_choice")
	rb.choose(0)
	rb.skip_to_choice()
	await get_tree().create_timer(0.5).timeout
	var battle: BattleWindow = null
	for ch in world.get_children():
		if ch is BattleWindow:
			battle = ch
	await _shot("20_ambush")
	var rounds := 0
	while is_instance_valid(battle) and battle.is_inside_tree() and rounds < 40:
		if not battle.spirit_btns[2].disabled:
			# With the host down only "none" is left.
			battle._on_spirit(("ward" if rounds % 2 == 0 else "bless") if not battle.spirit_btns[1].disabled else "none")
			rounds += 1
			if rounds == 2:
				await get_tree().create_timer(0.4).timeout
				await _shot("21_ambush_fight")
		await get_tree().create_timer(0.2).timeout
	print("ambush over after ", rounds, " rounds, hits: ", Game.party.map(func(c): return c.hits))
	await get_tree().create_timer(0.5).timeout
	rb.skip_to_choice()
	await _shot("22a_consent")
	rb.choose(2)    # a pitch that does not suit the host
	rb.skip_to_choice()
	await _shot("22b_consent_retry")
	rb.choose(0)    # one that does
	rb.skip_to_choice()
	# The first sight of Lehan, a cutscene: the scene waits for it.
	var shot_cut := false
	for i in 200:
		var cut: Node = null
		for ch in world.get_children():
			if ch is CutoutScene:
				cut = ch
		if cut == null and shot_cut:
			break
		if cut != null and not shot_cut and cut.t > 3.0:
			shot_cut = true
			await _shot("22c_lehan_cutscene")
		await get_tree().create_timer(0.1).timeout
	print("road: lehan cutscene seen ", shot_cut)
	rb.skip_to_choice()
	await get_tree().create_timer(0.3).timeout
	if m.modal_open:
		m._modal_done.emit(true)
	await get_tree().create_timer(0.3).timeout
	await _shot("22_road_after")
	print("story after road: ", Game.story, " at ", Game.location)
	await _lehan_arrival()
	await _market_walk(true)
	print("known after market: ", Game.known, " town: ", Game.town_known)
	# Checkpoints (title screen "Start at..." / --start=): each lands where it should.
	for cp in Checkpoints.keys():
		if m.modal_open:
			m._modal_done.emit(true)
		Checkpoints.start(cp, "maera")
		await get_tree().create_timer(1.5).timeout
		await _shot("30_checkpoint_" + cp)
		print("checkpoint %s: screen %s, party %s, roster %d, known %s" % [cp, m.current.get_script().resource_path.get_file(),
			Game.party.map(func(c): return c.name.split(" ")[0]), Game.roster.size(), Game.known])
		if cp.begins_with("mines"):
			print("  level %d at %s: " % [Game.mine_level, Game.pos], Game.party.map(func(c): return "%s %s=%d tough=%d hp=%d xp=%d R=%s H=%s" % [
				c.name.split(" ")[0], Game.best_fighting(c), Game.ability(c, Game.best_fighting(c)), Game.ability(c, "toughness"),
				c.max_hits, c.xp, Game.item(c.items[Game.SLOT_RHAND]).get("name", "-") if c.items[Game.SLOT_RHAND] else "-",
				Game.item(c.items[Game.SLOT_HEAD]).get("name", "-") if c.items[Game.SLOT_HEAD] else "-"]))
	if m.modal_open:
		m._modal_done.emit(true)
	await _council_visits()
	await _lisbet_quest()
	await _boddo_quest()
	await _skee_quest()
	print("tour done")
	get_tree().quit()


## The council house: Joss alone, then Tikkat with the whole company. Tries every argument,
## then accepts.
func _council_visits() -> void:
	var m: Node = Game.main
	for setup in [["joss", false], ["tikkat", true]]:
		Checkpoints.start("council", setup[0])
		await get_tree().create_timer(1.0).timeout
		if setup[1]:
			for c in Game.roster.duplicate():
				for k in ["rejoin", "grudge", "owed"]:
					c.erase(k)
				Game.roster.erase(c)
				Game.party.append(c)
			var st: Node = m.current
			st.area.place_at("market", true)
			st.view.snap()
			await get_tree().create_timer(0.6).timeout
			await _shot("31a_council_front")
		m.goto("council")
		await get_tree().create_timer(1.0).timeout
		var box: DialogueBox = m.current.box
		await _until_choice(box)
		await _shot("31b_council_%s" % setup[0])
		for round in 8:
			var opts: Array = box.choice_step.options
			print("council %s: offer %d patience %d options %s" % [setup[0], Game.story.council.offer,
				Game.story.council.patience, opts.map(func(o): return o.key)])
			var pick := 0
			for i in opts.size():
				if not opts[i].key in ["accept", "leave"]:
					pick = i
					break
			box.choose(pick)
			if opts[pick].key == "accept":
				break
			await _until_choice(box)
		for i in 100:
			if not box.running:
				break
			box.skip_to_choice()
			await get_tree().create_timer(0.1).timeout
		await _shot("31c_council_done_%s" % setup[0])
		print("council %s done: job %s, mines known %s, host silver %d, xp %d" % [setup[0], Game.story.get("mines_job"),
			"mines" in Game.known, Game.party[0].silver, Game.party[0].xp])
		m.goto("council")   # a second visit after the job is taken
		await get_tree().create_timer(1.0).timeout
		m.current.box.skip_to_choice()
		print("council revisit: ", m.current.box.history.slice(-2))


## The reply to pick: `p`, or if nobody can take that try any more, the next one that is open.
func _open_pick(box: DialogueBox, p: int) -> int:
	var opts: Array = box.choice_step.options
	for k in opts.size():
		var o: Dictionary = opts[(p + k) % opts.size()]
		if not o.has("try") or not LehanQuests.triers(o.try).is_empty():
			return (p + k) % opts.size()
	return p


## Drives the newest dialogue box under `node`: skips to each choice and picks from `picks`
## (0 when they run out), until the conversation ends; then presses its closing button.
func _drive(node: Node, picks: Array, shot := "", flash_shot := "") -> void:
	var box: DialogueBox = null
	for i in 40:
		box = _find_box(node)
		if box:
			break
		await get_tree().create_timer(0.1).timeout
	if box == null:
		print("drive: no dialogue box")
		return
	var flashed := box.flashes
	for i in 400:
		if flash_shot != "" and box.flashes > flashed:
			await _shot(flash_shot)   # a check's outcome, flashing on the line frame
			flash_shot = ""
		box.skip_to_choice()
		if box.choosing != "":
			if shot != "":
				await _shot(shot)
				shot = ""
			var p: int = _open_pick(box, picks.pop_front() if picks.size() > 0 else 0)
			print("  choice %s: %s" % [box.choosing, box.choice_step.options[p].get("t", "")])
			box.choose(p)
		elif not box.running:
			break
		await get_tree().create_timer(0.05).timeout
	print("  said: ", box.history.slice(-3), "  (outcomes flashed: %d)" % box.flashes)
	if is_instance_valid(box):
		box.finished.emit()   # the Goodbye / closing button
	await get_tree().create_timer(0.4).timeout


func _find_box(node: Node) -> DialogueBox:
	var found: DialogueBox = null
	for ch in node.get_children():
		if ch is DialogueBox and ch.running:
			found = ch
		var deeper := _find_box(ch)
		if deeper:
			found = deeper
	return found


## Lisbet's letter with Tikkat as host: the crier has no news, the offer, the tail on the gate
## road, opening the letter at the gate, back to Lisbet, the crier's notice, mustering Lisbet.
func _lisbet_quest() -> void:
	var m: Node = Game.main
	Checkpoints.start("market", "tikkat")
	await get_tree().create_timer(1.0).timeout
	var st: Node = m.current
	st._talk("1")
	await _drive(st, [])
	print("lisbet: notice before quest? ", Game.story.get("job_notice", false))
	st._talk("2")
	await _drive(st, [0], "32a_lisbet_offer")
	print("lisbet: state ", LehanQuests.state(), " letter with ", Game.holder_of(34).get("name", "nobody"))
	st.area.pos = Vector2i(11, 11)
	st.area.facing = 2
	st.view.snap()
	st._walk(0)
	await get_tree().create_timer(0.8).timeout
	await _drive(st, [3], "32b_lisbet_tail")   # the spirit's help
	print("lisbet: after tail ", LehanQuests.state())
	st.area.pos = Vector2i(11, 17)
	st.area.facing = 1
	st.view.snap()
	st._talk("7")
	await _drive(st, [1], "32c_lisbet_seal")   # open it
	print("lisbet: after gate ", LehanQuests.state(), " purse ", Game.story.get("council_purse", false),
		" letter with ", Game.holder_of(34).get("name", "nobody"))
	st._travel("market")
	st._talk("2")
	await _drive(st, [0], "32d_lisbet_back")
	await get_tree().create_timer(1.0).timeout
	st = m.current
	print("lisbet: done ", LehanQuests.state(), " roster ", Game.roster.map(func(c): return [c.name, c.get("fee", -1)]),
		" silver ", Game.party_silver(), " gone ", st.gone_at_start, " at ", st.area.pos)
	st.area.pos = Vector2i(13, 6)
	st.area.facing = 0
	st.view.snap()
	await get_tree().create_timer(0.6).timeout
	await _shot("32e_square_without_lisbet")
	st._on_party()
	await get_tree().create_timer(0.6).timeout
	await _shot("32e2_party_from_streets")
	m.current._on_leave()
	await get_tree().create_timer(1.0).timeout
	st = m.current
	print("party button: back at ", st.area.pos, " facing ", st.area.facing)
	st._talk("1")
	await _drive(st, [])
	print("lisbet: notice after quest? ", Game.story.get("job_notice", false), " town ", Game.town_places("lehan"))
	m.goto("inn")
	await get_tree().create_timer(0.6).timeout
	var inn: Node = m.current
	for i in Game.roster.size():
		if Game.roster[i].name == "Lisbet Farrow":
			inn.chosen = i
	inn._on_muster()
	await _drive(inn, [0], "32f_lisbet_muster")
	await get_tree().create_timer(0.4).timeout
	await _shot("32g_inn_with_lisbet")
	print("lisbet: party ", Game.party.map(func(c): return c.name), " silver ", Game.party_silver())
	m.goto("council")
	await get_tree().create_timer(1.0).timeout
	var box: DialogueBox = m.current.box
	await _until_choice(box)
	print("lisbet: council options ", box.choice_step.options.map(func(o): return o.key))
	var pi := 0
	for i in box.choice_step.options.size():
		if box.choice_step.options[i].key == "purse":
			pi = i
	box.choose(pi)
	await _until_choice(box)
	await _shot("32h_council_purse")
	print("lisbet: council offer after purse ", Game.story.council.offer)


## Boddo's debt with Joss as host: the offer, the warehouse (tried until it ends), back to Boddo.
## Then, with the job cried, Maera grumbles about errands at Lisbet's offer.
func _boddo_quest() -> void:
	var m: Node = Game.main
	Checkpoints.start("market", "joss")
	await get_tree().create_timer(1.0).timeout
	var st: Node = m.current
	st._talk("4")
	await _drive(st, [0], "33a_boddo_offer")
	print("boddo: state ", LehanQuests.state(), " places ", Game.town_places("lehan"))
	for visit in 6:
		var q := LehanQuests.get_q("boddo")
		if q != "proof" and q != "found":
			break
		st._travel("warehouse")
		await get_tree().create_timer(0.5).timeout
		if visit == 0:
			await _shot("33b_warehouse_door")
		st._use_ahead()
		await _drive(st, [0], "33c_warehouse_%d" % visit)
		print("boddo: visit %d -> %s" % [visit, LehanQuests.state()])
	st._travel("market")
	st._talk("4")
	await _drive(st, [0], "33d_boddo_back")
	await get_tree().create_timer(1.0).timeout
	st = m.current
	print("boddo: end ", LehanQuests.state(), " roster ", Game.roster.map(func(c): return c.name),
		" silver ", Game.party_silver(), " hits ", Game.party.map(func(c): return c.hits))
	st._talk("1")
	await _drive(st, [])
	for c in Game.roster.duplicate():
		if c.name == "Maera Vell":
			for k in ["rejoin", "grudge", "owed"]:
				c.erase(k)
			Game.roster.erase(c)
			Game.party.append(c)
	st._talk("2")
	await _drive(st, [3], "33e_errand_comment")


## Skee's lights with Ithrae as host (Lore and Magic): the offer, the tannery, the tunnels (the
## bag, the rats, the collapse, the lights), climbing out, and persuading Skee.
func _skee_quest() -> void:
	var m: Node = Game.main
	Checkpoints.start("market", "ithrae")
	await get_tree().create_timer(1.0).timeout
	var st: Node = m.current
	st._talk("3")
	await _drive(st, [0], "34a_skee_offer")
	for visit in 6:
		if SkeeQuest.way_open():
			break
		st = m.current
		st._travel("tannery")
		await get_tree().create_timer(0.4).timeout
		if visit == 0:
			await _shot("34b_tannery_door")
		st._use_ahead()
		await _drive(st, [0], "34c_tannery" if visit == 0 else "")
		await get_tree().create_timer(0.8).timeout
		print("skee: tannery visit %d -> %s" % [visit, LehanQuests.state()])
	await get_tree().create_timer(1.0).timeout
	print("skee: screen ", m.current.get_script().resource_path.get_file())
	await _shot("34d_tunnels_start")
	# Skee's bag.
	await _tunnel_step(Vector2i(9, 7), 2)
	await _drive(m.current, [])
	await get_tree().create_timer(1.0).timeout
	await _quest_item_check(36)
	# The rats, until they're dealt with.
	for i in 12:
		if SkeeQuest.rats_done():
			break
		if i > 0 and i % 3 == 0:   # every try failed: a raise, as if the party went and trained
			for ab in ["stealth", "survival", "combat"]:
				Game.party[0].abilities[ab] = Game.ability(Game.party[0], ab) + 1
			print("skee: a raise in stealth, survival and combat")
		await _tunnel_step(Vector2i(7, 3), 1)
		await _drive(m.current, [i % 3], "34e_rats" if i == 0 else "")
		await get_tree().create_timer(1.0).timeout
		print("skee: rats try %d -> done %s at %s" % [i, SkeeQuest.rats_done(), m.current.area.pos])
	# The collapse.
	for i in 12:
		if SkeeQuest.collapse_passed():
			break
		if i > 0 and i % 3 == 0:   # every try failed: a raise, as if the party went and trained
			for ab in ["perception", "survival", "toughness"]:
				Game.party[0].abilities[ab] = Game.ability(Game.party[0], ab) + 1
			print("skee: a raise in perception, survival and toughness")
		await _tunnel_step(Vector2i(11, 5), 2)
		await _drive(m.current, [i % 3], "34f_collapse" if i == 0 else "")
		await get_tree().create_timer(1.0).timeout
		print("skee: collapse try %d -> passed %s" % [i, SkeeQuest.collapse_passed()])
	await _tunnel_step(Vector2i(11, 9), 2)
	await get_tree().create_timer(0.6).timeout
	await _drive(m.current, [0], "34g_lights")
	await get_tree().create_timer(1.0).timeout
	print("skee: after lights ", LehanQuests.state(), " hits ", Game.party.map(func(c): return c.hits))
	await _tunnel_wanderers()
	await _tunnel_step(Vector2i(2, 1), 3)   # climb the ladder
	await get_tree().create_timer(1.0).timeout
	st = m.current
	print("skee: climbed out to ", st.get_script().resource_path.get_file(), " at ", st.area.pos)
	for i in 6:
		if LehanQuests.done("skee"):
			break
		st = m.current
		st._travel("market")
		st._talk("3")
		await _drive(st, [0], "34h_skee_persuade" if i == 0 else "")
		await get_tree().create_timer(1.0).timeout
	print("skee: end ", LehanQuests.state(), " roster ", Game.roster.map(func(c): return c.name),
		" bag with ", Game.holder_of(36).get("name", "nobody"), " shard with ", Game.holder_of(37).get("name", "nobody"))
	await _quest_log_check()


## A quest item: who carries it, the pack on the character screen, and that Trash refuses it.
func _quest_item_check(id: int) -> void:
	var m: Node = Game.main
	var c := Game.holder_of(id)
	print("item %d (%s) with %s" % [id, Game.item(id).name, c.get("name", "nobody")])
	if c.is_empty():
		return
	var back: String = m.current_name
	var back_args := {}
	if "area" in m.current:
		back_args = {"at_cell": [m.current.area.pos.x, m.current.area.pos.y], "facing": m.current.area.facing}
	m.goto("view", {"party": true, "index": Game.party.find(c), "back": back, "back_args": back_args})
	await get_tree().create_timer(0.6).timeout
	var v: Node = m.current
	await _shot("35a_quest_item_in_pack")
	var trash: Slot = null
	for ch in v.get_children():
		if ch is Slot and ch.kind == "trash":
			trash = ch
	await v.drop(trash, {"item": id, "src": c.items.find(id), "from": "pack"})
	print("trash quest item: '%s' still with %s" % [v.log_label.text, Game.holder_of(id).get("name", "nobody")])
	v._on_leave()
	await get_tree().create_timer(1.0).timeout


## The quest log over the streets: the first quest, then Lisbet's.
func _quest_log_check() -> void:
	var m: Node = Game.main
	m.current._on_quests()
	await get_tree().create_timer(0.6).timeout
	var log: QuestLog = null
	for ch in m.get_children():
		if ch is QuestLog:
			log = ch
	print("quest log: ", Journal.listed().map(func(q): return [q.key, Journal.status(q.key), Journal.scenes(q.key).size()]))
	await _shot("35b_quest_log")
	for sc in Journal.scenes("skee"):
		for l in sc.lines:
			if "▸" in l:
				print("  log choice [%s]: %s" % [sc.place, l])
	log.text.scroll_to_line(log.text.get_line_count() - 1)
	await get_tree().create_timer(0.4).timeout
	await _shot("35c_quest_log_end")
	log.close()


## Wandering rats in the tunnels: they turn up behind, come into view when the party turns, and
## the fight is a BattleWindow over the view (the spirit wards and guides its host).
func _tunnel_wanderers() -> void:
	for c in Game.party:
		c.hits = c.max_hits
	var t: Node = Game.main.current
	t.area.pos = Vector2i(3, 3)
	t.area.facing = 3
	t.view.snap()
	t.wanderers.spawn_at(Combat.new(0, [{"key": "rat", "n": 3}]), Vector2i(7, 3))
	await get_tree().create_timer(1.6).timeout
	print("tunnel wanderers: cues ", t.wanderers.cues().map(func(q): return q.side), " hint ", t.hint.text)
	await _shot("34g2_tunnel_rats_behind")
	t.area.facing = 1
	t.view.snap()
	await get_tree().create_timer(0.2).timeout
	await _shot("34g3_tunnel_rats_seen")
	var battle: BattleWindow = null
	for i in 60:
		for ch in t.get_children():
			if ch is BattleWindow:
				battle = ch
		if battle:
			break
		await get_tree().create_timer(0.2).timeout
	print("tunnel wanderers: fight ", battle != null)
	var rounds := 0
	while is_instance_valid(battle) and battle.is_inside_tree() and rounds < 40:
		if not battle.spirit_btns[2].disabled:
			battle._on_spirit("ward" if not battle.spirit_btns[1].disabled else "none")
			rounds += 1
			if rounds == 1:
				await get_tree().create_timer(0.3).timeout
				await _shot("34g4_tunnel_rats_fight")
		await get_tree().create_timer(0.2).timeout
	await get_tree().create_timer(0.5).timeout
	print("tunnel wanderers: over after ", rounds, " rounds, screen ", Game.main.current_name, " hits ", Game.party.map(func(c): return c.hits))


## In the tunnels: stand at `from` facing `dir`, and walk forward (into whatever is there).
func _tunnel_step(from: Vector2i, dir: int) -> void:
	var t: Node = Game.main.current
	t.area.pos = from
	t.area.facing = dir
	t.view.snap()
	await get_tree().create_timer(0.3).timeout
	t._walk(0)
	await get_tree().create_timer(0.8).timeout


## Arrival in Lehan with Tikkat as host: the walk, the meeting, palming coins, the split, and
## talking a companion round at the inn.
## Runs the dialogue on until it waits for a choice (the company may still be walking).
func _until_choice(box: DialogueBox) -> void:
	for i in 300:
		box.skip_to_choice()
		if box.choosing != "":
			return
		await get_tree().create_timer(0.1).timeout


func _lehan_arrival() -> void:
	var m: Node = Game.main
	m.goto("streets")
	await get_tree().create_timer(4.0).timeout
	await _shot("23a_lehan_walk")
	var town: Node = m.current
	var box: DialogueBox = null
	for ch in town.get_children():
		if ch is DialogueBox:
			box = ch
	# A left click on the conversation moves it on (as Space does).
	var before: int = box.idx
	for pressed in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		click.position = box.global_position + Vector2(300, 50)
		click.global_position = click.position
		get_viewport().push_input(click)
	await get_tree().process_frame
	print("click on dialogue: line ", before, " -> ", box.idx)
	await _until_choice(box)
	await _shot("23b_lehan_night")
	box.choose(1)     # "The stone was warm."
	await _until_choice(box)
	await _shot("23c_lehan_pocket")
	box.choose(0)     # palm a few coins
	# On through the meeting and the walk to the inn, to the "Go into the inn" button.
	for i in 400:
		box.skip_to_choice()
		if town.area.pos == LehanStreets.PATH_TO_INN[-1] and not box.running:
			break
		await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(1.0).timeout
	await _shot("23d_lehan_parting")
	print("arrival walk ended at ", town.area.pos, " facing ", town.area.facing)
	print("lehan: ", Game.story.get("lehan"), " party ", Game.party.map(func(c): return c.name),
		" roster ", Game.roster.map(func(c): return "%s:%s:%s" % [c.name, c.get("rejoin", ""), c.get("owed", 0)]))
	m.goto("inn", {"split": true})
	await get_tree().create_timer(0.4).timeout
	await _shot("23e_inn_split")
	if m.modal_open:
		m._modal_done.emit(true)
	await get_tree().process_frame
	# No job yet: they turn the host down.
	var inn: Node = m.current
	inn.chosen = 0
	inn._on_muster()
	await get_tree().create_timer(0.3).timeout
	await _shot("23e2_no_job")
	if m.modal_open:
		m._modal_done.emit(true)
	await get_tree().create_timer(0.3).timeout
	print("before the job: party ", Game.party.map(func(c): return c.name))
	# Hear the crier in the market (after a Lehan quest, here just marked done), then try again.
	LehanQuests.state()["lisbet"] = "done"
	await _market_walk(false)
	m.goto("inn")
	await get_tree().process_frame
	inn = m.current
	inn.chosen = 0
	inn._on_muster()
	await get_tree().create_timer(0.3).timeout
	var tb: DialogueBox = null
	for ch in inn.get_children():
		for g in ch.get_children():
			if g is DialogueBox:
				tb = g
	tb.skip_to_choice()
	await _shot("23f_rejoin_talk")
	tb.choose(0)
	tb.skip_to_choice()
	await get_tree().create_timer(0.3).timeout
	tb.finished.emit()
	await get_tree().create_timer(0.3).timeout
	await _shot("23g_rejoined")
	print("after talk: party ", Game.party.map(func(c): return c.name), " purse ", Game.party_silver())
	_lehan_all_hosts()


## Runs the settle/parting/talk code for every host and twist, to catch errors.
func _lehan_all_hosts() -> void:
	var saved_party := Game.party
	var saved_roster := Game.roster
	var saved_story := Game.story
	var saved := [Game.location, Game.known, Game.town_known, Game.visited, Game.pos, Game.facing]
	var cases := {
		"joss": [{}, {"split": "double"}, {"split": "docked", "answer": "lie"}],
		"maera": [{"stood_up": "calm", "split": "even"}, {"stood_up": "angry", "split": "even"}, {"saw_cart": "yes"}],
		"ommuk": [{"proof": "head", "gift": "tikkat"}, {"proof": "kept", "gift": "temple"}, {"calmed": "yes"}],
		"ithrae": [{"mark": "yes", "called_out": "yes", "split": "even"}, {}],
		"tikkat": [{"pocket": "yes", "noticer": "joss"}, {"pocket": "yes", "noticer": "ithrae"}, {}],
	}
	for host in cases:
		for fx in cases[host]:
			Game.start_company(host, 1)
			LehanData.walk(host)
			LehanData.meeting(host)
			for k in fx:
				LehanData.record("%s=%s" % [k, fx[k]])
			LehanData.settle(host)
			LehanData.parting(host)
			var moods := []
			for c in Game.party:
				if c.has("rejoin"):
					var key := ""
					for k2 in PrologueData.ORDER:
						if PrologueData.CAST[k2].name == c.name:
							key = k2
					LehanData.rejoin_talk(key, c, host, 5000)
					moods.append("%s:%s%s" % [key, c.rejoin, (":" + c.grudge) if c.grudge != "" else ""])
			print("host %s %s -> shares %s moods %s" % [host, fx, Game.story.lehan.shares, moods])
	Game.party = saved_party
	Game.roster = saved_roster
	Game.story = saved_story
	Game.location = saved[0]
	Game.known = saved[1]
	Game.town_known = saved[2]
	Game.visited = saved[3]
	Game.pos = saved[4]
	Game.facing = saved[5]

# ---------------------------------------------------------------- the mines

## The mines job on the real dungeon screen: every level, the puzzles, a few fights, the miners,
## Saelen, the Warden (and running from it), then the report at the council.
func _mines_part() -> void:
	var m: Node = Game.main
	Checkpoints.start("mines", "ithrae")
	for c in Game.party:   # a sturdier company, so the tour doesn't end at the inn
		c.abilities.combat += 2
		c.abilities.toughness += 2
		Game.update_derived(c)
		c.hits = c.max_hits
	await get_tree().create_timer(1.0).timeout
	await _drive(m.current, [], "40a_mines_arrival")
	await _shot("40b_mines_entrance")
	var dg: Node = m.current
	# Looking back out of the mouth of the mines, at the daylight.
	var facing0: int = dg.area.facing
	dg.area.facing = 2
	dg.view.snap()
	await _shot("40b2_mine_mouth")
	dg.area.facing = facing0
	dg.view.snap()
	dg.map_btn.button_pressed = true
	dg._on_map()
	await _shot("40c_mines_map")
	dg.map_btn.button_pressed = false
	dg._on_map()
	# A click on a portrait opens the character sheet; Leave comes back to the same square.
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	var was: Vector2i = Game.pos
	dg._on_portrait_input(click, 1)
	await get_tree().create_timer(0.6).timeout
	await _shot("40c2_sheet_from_mines")
	# The spirit's emblem on the character sheet opens the spirit's own sheet.
	var emb: Control = null
	for ch in m.current.get_children():
		if ch is Control and ch.tooltip_text.begins_with("The spirit:"):
			emb = ch
	if emb != null:
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = true
		emb._gui_input(press)
	print("mines: spirit emblem on the sheet ", emb != null)
	await _spirit_shots("40c3_spirit", false)
	m.current._on_leave()
	await get_tree().create_timer(0.6).timeout
	print("mines: sheet and back: ", m.current.name, " at ", Game.pos, " (was ", was, ")")
	# Esc closes things: the map, the character sheet, a dialog.
	var esc := func() -> void:
		var k := InputEventKey.new()
		k.keycode = KEY_ESCAPE
		k.pressed = true
		Input.parse_input_event(k)
		await get_tree().create_timer(0.3).timeout
	m.current.map_btn.button_pressed = true
	m.current._on_map()
	await get_tree().create_timer(0.3).timeout
	await esc.call()
	print("esc: map open after Esc: ", m.current.map_mode)
	m.current._on_portrait_input(click, 0)
	await get_tree().create_timer(0.6).timeout
	await esc.call()
	await get_tree().create_timer(0.4).timeout
	print("esc: back from the sheet on ", m.current.get_script().resource_path.get_file())
	m.choose.call("Esc test", ["One", "Two"])   # not awaited: Esc should close it
	await get_tree().create_timer(0.3).timeout
	await esc.call()
	print("esc: dialog open after Esc: ", m.modal_open)
	# Level 1: the kobolds, their chest, the camp chest, the points lever and the cart, the stash.
	await _mine_at(1, Vector2i(5, 1), 3)   # the kobolds stand guard in front of their chest
	await _shot("40d0_kobolds_on_guard")
	await _mine_at(2, Vector2i(15, 13), 3)   # the Gloomweaver Mother in her webs
	await _shot("40d1_gloomweavers_on_guard")
	await _mine_step(1, Vector2i(5, 1), 3)
	await _mine_fight("40d_kobolds")
	await _mine_use(1, Vector2i(2, 1), 3, [])
	await _mine_use(1, Vector2i(14, 7), 0, [], "40e_camp_chest")
	await _mine_use(1, Vector2i(3, 10), 3, [2], "40f_cart")
	await _mine_use(1, Vector2i(14, 10), 1, [0])
	await _mine_use(1, Vector2i(3, 10), 3, [])
	for i in 8:
		if LehanQuests.get_q("m_secret") != "":
			break
		await _mine_at(1, Vector2i(16, 3), 0)
		m.current._on_examine()
		await get_tree().create_timer(0.4).timeout
		if m.modal_open:
			m._modal_done.emit(true)
		await get_tree().create_timer(0.8).timeout
	await _mine_use(1, Vector2i(16, 2), 0, [])
	print("mines L1: ", _mines_state(), " items ", _mine_items())
	# The tour jumps from place to place; mark every square walked over, as a player would have.
	for y in 18:
		for x in 18:
			if MinesArea.walkable(1, Vector2i(x, y)):
				Game.visited[Vector3i(x, y, 1)] = true
	m.current.map_btn.button_pressed = true
	m.current._on_map()
	await _shot("40h_map_explored")
	m.current.map_btn.button_pressed = false
	m.current._on_map()
	# Down to level 2.
	await _mine_at(1, Vector2i(2, 10), 3)
	m.current._walk(0)
	await get_tree().create_timer(1.2).timeout
	await _drive(m.current, [], "41a_level2_arrival")
	await _mine_at(2, Vector2i(7, 7), 0)
	await _shot("41b_bad_air")
	m.current._walk(0)
	await _drive(m.current, [])
	await get_tree().create_timer(1.0).timeout
	await _mine_step(2, Vector2i(14, 16), 1)
	await _drive(m.current, [], "41c_breach")
	await get_tree().create_timer(1.0).timeout
	await _mine_use(2, Vector2i(14, 3), 0, [])
	await _mine_use(2, Vector2i(15, 1), 1, [], "41d_stores")
	await _mine_use(2, Vector2i(3, 5), 1, [])
	await _mine_at(2, Vector2i(12, 13), 2)
	await _shot("41e0_flooded")
	await _mine_at(2, Vector2i(11, 13), 2)
	await _shot("41e1_drain_lever")
	await _mine_at(2, Vector2i(14, 13), 2)
	await _shot("41e2_sluice_wheel")
	await _mine_at(2, Vector2i(13, 13), 3)
	await _shot("41e3_niches_side")
	await _mine_use(2, Vector2i(11, 13), 2, [0])   # the drain first: it floods back
	await _mine_use(2, Vector2i(14, 13), 2, [0])
	await _mine_use(2, Vector2i(11, 13), 2, [0])
	await _mine_at(2, Vector2i(12, 13), 2)
	await _shot("41e_drained")
	await _mine_use(2, Vector2i(11, 13), 3, [0], "41f_survivors")
	await _mine_step(2, Vector2i(5, 11), 1)
	await _mine_fight("41g_delvers")
	print("mines L2: ", _mines_state(), " items ", _mine_items())
	# Up the ladder, fit the crank to the lift, and ride it back down.
	await _mine_at(2, Vector2i(2, 1), 3)
	m.current._walk(0)
	await get_tree().create_timer(1.5).timeout
	print("mines: up the ladder to level ", Game.mine_level, " at ", Game.pos)
	await _mine_use(1, Vector2i(16, 14), 0, [], "40g_lift")
	await _mine_use(1, Vector2i(16, 14), 0, [0])
	await get_tree().create_timer(1.5).timeout
	print("mines: the lift took us to level ", Game.mine_level, " at ", Game.pos)
	# Level 3.
	await _mine_at(2, Vector2i(15, 16), 1)
	m.current._walk(0)
	await get_tree().create_timer(1.5).timeout
	await _drive(m.current, [], "42a_level3_arrival")
	await _mine_use(3, Vector2i(6, 7), 2, [0])
	await _mine_use(3, Vector2i(1, 7), 0, [0], "42b_pillar")
	await _mine_use(3, Vector2i(5, 7), 0, [0])
	await get_tree().create_timer(0.6).timeout
	print("wards lit: ", LehanQuests.get_q("m_wards"))
	await _mine_at(3, Vector2i(7, 7), 3)
	await _shot("42b2_carvings_lit")
	await _mine_at(3, Vector2i(5, 7), 0)
	await _shot("42b3_carving_lit_close")
	await _mine_use(3, Vector2i(3, 7), 0, [0])
	await _mine_use(3, Vector2i(14, 5), 1, [], "42c_armoury")
	await _mine_use(3, Vector2i(14, 5), 3, [])
	for i in 4:
		if LehanQuests.get_q("m_saelen") == "home":
			break
		await _mine_use(3, Vector2i(6, 5), 3, [1 if i < 2 else 3], "42d_saelen" if i == 0 else "")
	await _mine_at(3, Vector2i(8, 3), 0)
	await _shot("42e_warden")
	m.current._walk(0)
	await _drive(m.current, [0])
	await get_tree().create_timer(1.0).timeout
	dg = m.current
	var fled := false
	for i in 200:
		if dg.combat == null:
			break
		if dg.phase == "command":
			if i > 0 and not fled:
				await _shot("42f_warden_fight")
				dg._on_action("flee")
				fled = true
			dg._on_defaults()
		if m.modal_open:
			m._modal_done.emit(true)
		await get_tree().create_timer(0.3).timeout
	await get_tree().create_timer(0.8).timeout
	await _drive(m.current, [])
	print("mines L3: ", _mines_state(), " warden ", LehanQuests.get_q("m_warden"), " hits ", Game.party.map(func(c): return c.hits))
	# Out by the lift and the entrance, and to the council.
	await _mine_use(3, Vector2i(15, 11), 1, [0])
	await get_tree().create_timer(1.5).timeout
	await _mine_at(1, Vector2i(12, 16), 2)
	m.current._walk(0)
	await get_tree().create_timer(0.6).timeout
	if m.modal_open:
		m._modal_done.emit(true)
	await get_tree().create_timer(1.0).timeout
	print("mines: left to ", m.current.get_script().resource_path.get_file(), " marsh known ", "marsh_shrine" in Game.known)
	await _shot("43a_world_marsh")
	Game.location = "lehan"
	m.goto("council")
	await _drive(m.current, [0], "43b_report")
	print("mines: report -> roster ", Game.roster.map(func(c): return c.name), " journal ", Journal.status("mines"),
		" seal told ", LehanQuests.get_q("m_seal_told"))
	await _mines_will()
	print("mines part done")


## Daring to stay and death, on the dungeon screen: a companion wavering, one fled, one dead, the
## Rally button; then a fight lost with the host dead ends the game.
func _mines_will() -> void:
	var m: Node = Game.main
	Game.location = "mines"
	Game.mine_level = 1
	Game.pos = MinesArea.START + Vector2i(2, 0)
	Game.facing = 1
	m.goto("dungeon", {"resume": true})
	await get_tree().create_timer(0.8).timeout
	var dg: Node = m.current
	var c := Combat.new(0, [{"key": "sworn_knight", "n": 1}, {"key": "oathbound", "n": 3}])
	dg.start_combat(c)
	await get_tree().create_timer(0.5).timeout
	var host := c.host_index()
	var others := []
	for i in Game.party.size():
		if i != host:
			others.append(i)
	c.waver[others[0]] = true
	c.gone[others[1]] = true
	Game.party[others[2]].hits = -2
	c.fell[others[2]] = true
	dg._refresh_party()
	dg._show_command()
	await get_tree().create_timer(0.4).timeout
	await _shot("44a_will_states")
	print("will: rally targets for ", Game.party[dg.cur].name, ": ", c.rally_targets(dg.cur).map(func(i): return Game.party[i].name),
		" rally enabled ", not dg.act_buttons["rally"].disabled, " pressure ", others.map(func(i): return c.pressure(i)),
		" nerve ", others.map(func(i): return c.nerve(i)))
	# The host dies: the game is over.
	Game.party[host].hits = -20
	c.dead[host] = true
	dg._end_combat("lost")
	await get_tree().create_timer(0.8).timeout
	await _shot("44b_game_over")
	if m.modal_open:
		m._modal_done.emit(true)
	await get_tree().create_timer(0.6).timeout
	print("will: after the host died: ", m.current.get_script().resource_path.get_file())
	await _wounds_and_saves()
	await _stacks_and_smith()
	get_tree().quit()


## Chance meetings on the road (RoadEncounters): how often each road gives a scene or a fight;
## every scene played once from the world map (some ending in a fight), a few of the fights; a real
## trip that meets one; the Lion token at the hill gate.
func _roads_part() -> void:
	var m: Node = Game.main
	RoadEncounters.enabled = true
	Checkpoints.start("aubermont", "joss")
	await get_tree().create_timer(1.0).timeout
	for road in ["hills", "marsh", "north"]:
		var n := {"scene": 0, "fight": 0, "none": 0}
		for k in 300:
			var r := RoadEncounters.roll(road, 3)
			n["none" if r == "" else ("fight" if r.begins_with("fight:") else "scene")] += 1
		print("roads: ", road, " over 300 days: ", n)
	m.goto("world")
	await get_tree().create_timer(0.8).timeout
	var world: Node = m.current
	var plays := [["tinker", [1]], ["lost_child", [0]], ["storm", [0]], ["fortune", [0]], ["old_stone", [1]],
		["goblin_camp", [1]], ["false_toll", [2]], ["eel_net", [0]], ["players", [1]], ["pilgrims", [1]],
		["deserter", [0]], ["courier", [0]], ["grey_diggers", [1]], ["fight:wolf:3", []], ["fight:bog_leech:4", []], ["fight:orc:2", []]]
	var n_shot := 0
	for p in plays:
		var silver0 := Game.party_silver()
		var food0 := Game.food_days()
		var lines := await _road_meet(world, p[0], p[1].duplicate(), "60%s_road_%s" % ["abcdefghijklmnop"[n_shot], p[0].replace(":", "_")])
		n_shot += 1
		print("roads: ", p[0], " -> silver ", silver0, "->", Game.party_silver(), " food ", snappedf(food0, 0.1), "->", snappedf(Game.food_days(), 0.1),
			" hits ", Game.party.map(func(c): return c.hits), "\n    ", lines)
		for c in Game.party:
			c.hits = c.max_hits
			c.health = 100
	print("roads: seen ", Game.story.get("road_seen", []), " lion token ", LehanQuests.get_q("road_lion_token"), " sheaf token ", LehanQuests.get_q("road_sheaf_token"))
	# A real trip: four days, meeting the wolves on the way.
	RoadEncounters.forced = "fight:wolf:3"
	var state := {"done": false}
	(func():
		await world._travel_days("lehan", 4, {})
		state.done = true).call()
	var met := false
	for k in 600:
		if state.done:
			break
		for ch in world.get_children():
			if ch is BattleWindow:
				met = true
				if not ch.spirit_btns[2].disabled:
					ch._on_spirit("none")
			elif ch is DialogueBox and ch.visible:
				if ch.running:
					ch.skip_to_choice()
				elif ch.choosing == "":
					ch.finished.emit()
		if m.modal_open:
			m._modal_done.emit(true)
		await get_tree().create_timer(0.1).timeout
	print("roads: the trip met wolves ", met, " now at ", Game.location, " day ", Game.day)
	# The Lion token at the hill gate.
	LehanQuests.state().erase("aub_hill")
	var hg := AubermontData.talk("2")
	for st in hg:
		if st.has("choice"):
			for o in st.options:
				print("roads: hill gate option ", o.t, " ok ", o.get("ok", "(no check)"))
	print("roads part done")
	get_tree().quit()


## Plays one chance encounter on the world map, choosing `picks` in turn, through any fight.
func _road_meet(world: Node, id: String, picks: Array, shot: String) -> Array:
	var state := {"done": false}
	var said: Array = []
	(func():
		await world.encounter(id, 1)
		state.done = true).call()
	var shot_taken := false
	var rounds := 0
	for k in 900:
		if state.done:
			break
		for ch in world.get_children():
			if ch is BattleWindow and ch.is_inside_tree():
				if not ch.spirit_btns[2].disabled:
					rounds += 1
					if rounds == 2 and not shot_taken:
						await _shot(shot + "_fight")
					ch._on_spirit("none")
			elif ch is DialogueBox and ch.visible and not ch.is_queued_for_deletion():
				if ch.running:
					ch.skip_to_choice()
				if ch.choosing != "":
					if not shot_taken:
						await _shot(shot)
						shot_taken = true
					var pick: int = picks.pop_front() if not picks.is_empty() else 0
					pick = _open_pick(ch, mini(pick, ch.choice_step.options.size() - 1))
					print("  choice %s: %s" % [ch.choosing, ch.choice_step.options[pick].get("t", "")])
					ch.choose(pick)
				elif not ch.running:
					said = ch.history.slice(-3)
					ch.finished.emit()
		await get_tree().create_timer(0.1).timeout
	return said


## Magic (Spells): every class's book, each fight spell cast once, the field spells (Knit the
## Wound on the badly wounded), the found spells told and studied at the inn; the spell book,
## choosing a spell in a fight, and the inn's study offer, shot.
func _magic_part() -> void:
	var m: Node = Game.main
	Checkpoints.start("mines", "ithrae")
	await get_tree().create_timer(1.0).timeout
	var cl := _make("Cleo", Game.CLERIC, 2)
	var en := _make("Enna", Game.ENCHANTER, 4)
	var ma := _make("Mago", Game.MAGE, 6)
	var pa := _make("Pala", Game.PALADIN, 8)
	var th := _make("Thoro", Game.WARRIOR, 3, Game.THUUG)
	var ae := _make("Aeli", Game.RANGER, 7, Game.AELDROE)
	var company := [cl, en, ma, pa, th, ae]
	for c in company:
		c.abilities.magic = 1 if c == th or c == ae else 9
		Game.update_derived(c)
		c.magic = c.max_magic
		c.hits = c.max_hits
	var host: Dictionary = LehanQuests.host_char()
	Game.party = [host] + company.slice(0, 5)
	for c in company:
		print("magic: book ", c.name, " (", Game.CLASSES[c.cls], ", Magic ", Game.ability(c, "magic"), ", mana ", c.max_magic, "): ",
			Spells.book(c).map(func(sp): return sp.name + ("" if sp.known else " (" + sp.why + ")")))
	# Found spells: nothing found yet, then each found where it lies.
	print("magic: found before ", Spells.found_now(), " news ", Spells.news())
	for kv in ["s_order=known", "d_elder=truth", "marsh_ubba=told", "aub_token=1"]:
		LehanQuests.apply("q:" + kv)
	Game.party = [host, cl, en, ma, th, ae]
	for l in Spells.news():
		print("magic: news ", l)
	print("magic: news again (told once) ", Spells.news())
	print("magic: Thoro may study ", Spells.studyable(th).map(func(sp): return sp.name), " knows ", Spells.known(th).map(func(sp): return sp.name), " mana ", th.max_magic)
	# Thoro is left at the inn to study it, and comes back knowing it.
	Game.party.erase(th)
	Game.roster.append(th)
	Game.start_study(th, "stone_shell")
	var waited := Game.pass_days(Spells.study_days("stone_shell") - 1)
	print("magic: a day short: ", waited, " studying ", th.get("study", ""))
	print("magic: done: ", Game.pass_days(1), " knows ", Spells.known(th).map(func(sp): return sp.name), " mana ", th.max_magic)
	Game.roster.erase(th)
	Game.party.insert(4, th)
	# Resting at the inn with the party counts as study too: a night at a time.
	for k in 6:
		print("magic: a night at the inn: ", Game.study_night(ae), " | ", Spells.book(ae).filter(func(sp): return sp.has("study")).map(func(sp): return "%s: %s" % [sp.name, sp.why]))
	Game.main.message("The party sleeps under a roof for once. (6 silver)\nIthrae studies Old Ward by the fire (1 of 5 nights).\nOmmuk studies Stone Shell by the fire (1 of 3 nights).")
	await get_tree().create_timer(0.5).timeout
	await _shot("62s_study_rest_message")
	Game.main._modal_done.emit(true)
	await get_tree().create_timer(0.3).timeout
	for pair in [[ae, "fade"], [ma, "old_ward"], [ma, "tide_song"], [cl, "old_ward"], [en, "tide_song"]]:
		var learned: Array = pair[0].get("spells_learned", [])
		learned.append(pair[1])
		pair[0]["spells_learned"] = learned
	for c in company:
		Game.update_derived(c)
		c.magic = c.max_magic
	# Every fight spell, once each, against a mixed band (living and dead).
	Game.rng.seed = 4242
	var fails := []
	for i in Game.party.size():
		var c: Dictionary = Game.party[i]
		for sp in Spells.known(c, "fight"):
			var cb := Combat.new(0, [{"key": "gloomweaver", "n": 3}, {"key": "oathbound", "n": 2}])
			c.magic = c.max_magic
			for c2 in Game.party:
				c2.hits = maxi(1, c2.max_hits / 3)   # hurt, so the healing shows
			cb.waver[2] = true
			cb.events = []
			cb._by = cb._pref(i)
			var o := {"act": "spells", "spell": sp.id}
			match Combat.spell_aim(sp.id):
				"enemy": o["target"] = 1 if sp.id in ["smite", "thunderbolt"] else 0
				"ally": o.merge({"target": 1, "ally": true})
			var before: int = c.magic
			var lines: Array = cb._cast(i, o)
			var ok: bool = not lines.is_empty() and c.magic == before - int(sp.cost) and not cb.events.is_empty()
			if not ok:
				fails.append(sp.id)
			print("magic: cast ", sp.id, " -> ", lines, " events ", cb.events.size(), " shield ", cb.shield.size(), " brave ", cb.brave, " ward ", cb.undead_ward, " waver ", cb.waver.size())
			c.hits = c.max_hits
		for c2 in Game.party:
			c2.hits = c2.max_hits
	print("magic: fight spells that did nothing: ", fails)
	# What each one casts on its own, at the start of a fight against the dead and the living.
	var ai := Combat.new(0, [{"key": "gloomweaver", "n": 3}, {"key": "oathbound", "n": 2}])
	for i in Game.party.size():
		var c: Dictionary = Game.party[i]
		c.tactic = "spell"
		c.magic = c.max_magic
		print("magic: ", c.name, " on their own: ", Combat.order_text(ai.default_order(i), ai).replace("\n", " -> "))
	Game.party[1].hits = 2
	print("magic: with a friend hurt, Cleo: ", Combat.order_text(ai.default_order(1), ai).replace("\n", " -> "))
	Game.party[1].hits = Game.party[1].max_hits
	# Outside a fight: Knit the Wound on the badly wounded, Mend, Prayer, Glamour.
	var hurt: Dictionary = Game.party[4]
	Game.wound(hurt)
	print("magic: Thoro wounded ", hurt.get("wounded", false), " max hits ", hurt.max_hits, " targets ", Spells.field_targets("knit_wound", Game.party))
	for k in 4:
		cl.magic = cl.max_magic
		var said := Spells.cast_field(cl, "knit_wound", 4)
		print("magic: knit try ", k + 1, ": ", said)
		if not hurt.get("wounded", false):
			break
	print("magic: Thoro after: wounded ", hurt.get("wounded", false), " max hits ", hurt.max_hits, " mana left ", cl.magic)
	Game.party[2].hits = 1
	print("magic: ", Spells.cast_field(cl, "mend", 2))
	cl.magic = cl.max_magic
	for c2 in Game.party:
		c2.hits = 1
	print("magic: ", Spells.cast_field(cl, "prayer", -1))
	cl.magic = 1
	print("magic: ", Spells.cast_field(cl, "mend", 2))
	var talk0 := Game.chance(en, "talk", Game.NORMAL)
	print("magic: ", Spells.cast_field(en, "glamour", 2), " Talk chance ", talk0, "% -> ", Game.chance(en, "talk", Game.NORMAL), "%")
	Game.check(en, "talk", Game.NORMAL)
	print("magic: glamour spent after a check: ", not en.get("glamour", false))
	for c2 in Game.party:
		c2.hits = c2.max_hits
		c2.magic = c2.max_magic
	# The spell book, from the character sheet.
	Game.party[2].hits = 3
	Game.wound(Game.party[4])
	for pair in [[1, "80a_book_cleric"], [3, "80b_book_mage"], [4, "80c_book_thuug"], [0, "80d_book_low"]]:
		m.goto("view", {"party": true, "index": pair[0], "back": "dungeon", "back_args": {"resume": true}})
		await get_tree().create_timer(0.4).timeout
		var v: Node = m.current
		print("magic: sheet ", Game.party[pair[0]].name, " spells button ", v.spells_btn.visible)
		v.spells_btn.pressed.emit()
		await get_tree().create_timer(0.3).timeout
		await _shot(pair[1])
		for ch in m.get_children():
			if ch is SpellBook:
				if pair[0] == 1:
					# Cast Knit the Wound from the book: pick Thoro, then the message.
					ch._on_meta("cast:knit_wound")
					await get_tree().create_timer(0.3).timeout
					await _shot("80e_book_cast")
					m._modal_done.emit(0)
					await get_tree().create_timer(0.3).timeout
					await _shot("80f_book_cast_said")
					m._modal_done.emit(true)
					await get_tree().create_timer(0.2).timeout
				ch.close()
	print("magic: book closed, modal ", m.modal_open)
	# In a fight: choosing among the spells, then a round played with spells.
	for c2 in Game.party:
		c2.hits = c2.max_hits
		c2.magic = c2.max_magic
		c2.erase("wounded")
		Game.update_derived(c2)
	Game.location = "mines"
	Game.mine_level = 1
	Game.pos = MinesArea.START + Vector2i(2, 0)
	Game.facing = 1
	Game.story["host_control"] = false   # everyone takes orders, so Mago's spell can be chosen
	m.goto("dungeon", {"resume": true})
	await get_tree().create_timer(0.8).timeout
	var dg: Node = m.current
	dg.start_combat(Combat.new(0, [{"key": "gloomweaver", "n": 3}, {"key": "oathbound", "n": 2}]))
	await get_tree().create_timer(0.5).timeout
	while dg.cur != 3 and dg.phase == "command":
		dg._on_action("pass")
		await get_tree().process_frame
	dg._on_action("spells")
	await get_tree().create_timer(0.3).timeout
	await _shot("80g_fight_choose_spell")
	var opts: Array = dg.combat.castable(3).map(func(sp): return sp.id)
	m._modal_done.emit(opts.find("flame_fan"))
	await get_tree().create_timer(0.3).timeout
	await _shot("80h_fight_spell_target")
	dg._on_group_picked(0)
	print("magic: Mago's order ", dg.orders.get(3, {}))
	dg._on_defaults()
	for k in 60:
		await get_tree().create_timer(0.1).timeout
		if k == 14:
			await _shot("80i_fight_spells_cast")
		if dg.phase == "command" or dg.combat == null:
			break
	print("magic: after a round: ", dg.log_lines.slice(-8))
	if dg.combat != null:
		dg.auto_btn.button_pressed = true
		dg._on_auto()
		for k in 400:
			await get_tree().create_timer(0.1).timeout
			if dg.combat == null:
				break
	if m.modal_open:
		m._modal_done.emit(true)
	await get_tree().create_timer(0.5).timeout
	# The inn: leaving Enna there, with a found spell to study.
	en.erase("spells_learned")
	Game.location = "lehan"
	m.goto("inn")
	await get_tree().create_timer(0.6).timeout
	var inn: Node = m.current
	inn.member = Game.party.find(en)
	inn._on_dismiss()
	await get_tree().create_timer(0.3).timeout
	await _shot("80j_inn_study")
	m._modal_done.emit(0)
	await get_tree().create_timer(0.4).timeout
	print("magic: Enna at the inn: studying ", en.get("study", ""), " for ", Game.rest_left(en), " days, in party ", Game.party.has(en))
	inn.refresh()
	await _shot("80k_inn_studying")
	print("magic part done")
	get_tree().quit()


## The marsh: the road to Oggal, the village, the shrine grounds and the drowned temple.
func _marsh_part() -> void:
	await _marsh_road()
	await _shrine()
	print("marsh part done")
	get_tree().quit()


## North of Lehan: the road to Aubermont, its four districts, and down into the drains.
func _north_part() -> void:
	Checkpoints.start("north", "joss")
	await get_tree().create_timer(1.0).timeout
	await _north_road()
	await _doubt()
	print("north part done")
	get_tree().quit()


## Doubt in Aubermont: the quest log's heat strip; Watched (the hill gate shut, then paid);
## Wanted (the watch in the street, a night in the cells); the countdown (Hesk gone, the Lions
## armed and their plot, the Sheaf's gate shut, the mate full up, and on the day itself where the
## crates went); the heat cooling.
func _doubt() -> void:
	var m: Node = Game.main
	if m.modal_open:
		m._modal_done.emit(true)
	Game.location = "aubermont"
	Game.party = Game.party.filter(func(c): return c.get("recruit", "") != "aldric")   # no Aldric this time
	LehanQuests.state().erase("aub_lions")
	LehanQuests.state().erase("aub_hesk")
	LehanQuests.state().erase("aub_odo_hesk")
	m.goto("city", {"district": "gate", "at": "inn"})
	await get_tree().create_timer(1.0).timeout
	await _drive(m.current, [])
	print("doubt: day ", Game.day, " founders on ", AubermontData.founders_day(), " (", AubermontData.days_left(), " left) heat ", AubermontData.heat())
	QuestLog.open()
	await get_tree().create_timer(0.3).timeout
	for ch in m.get_children():
		if ch is QuestLog:
			ch._show("aubermont")
			await get_tree().create_timer(0.3).timeout
			await _shot("59a_log_heat")
			ch.close()
	# Watched: the hill gate shuts, until paid for the day.
	print("doubt: ", AubermontData.add_heat(7 - AubermontData.heat()), " heat ", AubermontData.heat())
	var c: Node = m.current
	c.area.place_at("hill", true)
	c.view.snap()
	c._use_ahead()
	await get_tree().create_timer(1.2).timeout
	await _drive(m.current, [1], "59b_hill_shut")
	print("doubt: watched, hill open ", m.current._hill_open(), " district ", m.current.area.district)
	# Wanted: coming into a district, the watch; going quietly, a night in the cells.
	print("doubt: ", AubermontData.add_heat(3), " heat ", AubermontData.heat())
	var day0 := Game.day
	m.goto("city", {"district": "oldtown", "at": "rivergate"})
	await get_tree().create_timer(1.2).timeout
	await _drive(m.current, [3], "59c_watch")
	print("doubt: after the cells, day ", Game.day, " (was ", day0, ") heat ", AubermontData.heat(), " ", AubermontData.HEAT_LEVELS[AubermontData.heat_level()],
		" stopped ", LehanQuests.get_q("aub_stopped"))
	# Lying low cools it.
	Game.pass_days(2)
	print("doubt: two days lying low, heat ", AubermontData.heat(), " days left ", AubermontData.days_left())
	# The countdown: four days left.
	Game.day = AubermontData.founders_day() - 4
	print("doubt: 4 days left; hesk gone ", AubermontData.gone("hesk"), " lions armed ", AubermontData.lions_armed(), " sheaf shut ", AubermontData.sheaf_shut(), " porters full ", AubermontData.porters_full())
	for who in [["odo", AubermontData.talk("8")], ["sheaf", AubermontData.noble_gate("sheaf")], ["lion", AubermontData.lion_gate()]]:
		var said: Array = who[1].filter(func(st): return st.has("t") or st.has("n")).map(func(st): return st.get("t", st.get("n", "")).left(110))
		print("doubt: ", who[0], ": ", said.slice(-3))
		for st in who[1]:
			if st.has("fx"):
				AubermontData.apply(st.fx)
	print("doubt: lions ", LehanQuests.get_q("aub_lions"))
	Game.day = AubermontData.founders_day() - 1
	print("doubt: crier, 1 day: ", AubermontData.talk("3")[0].t.left(60))
	print("doubt: mate: ", AubermontData.black_ship().filter(func(st): return st.get("s", "") == "mate").map(func(st): return st.t))
	Game.day = AubermontData.founders_day()
	LehanQuests.state().erase("aub_porters")
	var wat := AubermontData.talk("d")
	for st in wat:
		if st.has("fx"):
			AubermontData.apply(st.fx)
	print("doubt: the day itself, Wat: ", wat.filter(func(st): return st.has("t")).map(func(st): return st.t.left(90)), " crates ", LehanQuests.get_q("aub_crates"))
	print("doubt: spirit's clues ", SpiritData.lore().map(func(k): return k.title))
	QuestLog.open()
	await get_tree().create_timer(0.3).timeout
	for ch in m.get_children():
		if ch is QuestLog:
			ch._show("aubermont")
			await get_tree().create_timer(0.3).timeout
			await _shot("59d_log_tonight")
			ch.close()
	await _founders()


## Founders' Night: the ways in (Sister Amsel's choir, Ysolde's guests, the Aldanes' swords, the
## porters), the quest log's list of places, and the night itself, up to the iron door.
func _founders() -> void:
	var m: Node = Game.main
	Game.story.erase("feast")
	for k in ["aub_night", "aub_porters", "aub_choir_used"]:
		LehanQuests.state().erase(k)
	for k in ["aub_temple=told", "aub_singers=heard", "aub_ysolde=met", "aub_invite=offered", "aub_chain=seen",
			"aub_crates=heard", "aub_servants=told", "aub_lions=plot", "aub_heat=0"]:
		LehanQuests.apply("q:" + k)
	Game.day = AubermontData.founders_day() - 5
	m.goto("city", {"district": "oldtown", "at": "rivergate"})
	await get_tree().create_timer(1.2).timeout
	await _drive(m.current, [])
	m.current._dialog("The Temple of the Hours", AubermontData.temple(), "aubermont", "temple")
	await _drive(m.current, [0, 0, 0, 0], "61a_choir")
	print("founders: choir ", FoundersNight.members("choir").map(func(c): return c.name), " practising ", FoundersNight.feast().practice, " days left ", AubermontData.days_left())
	# Two voices in training practise together: two evenings, two days, not four.
	var saved: Dictionary = FoundersNight.feast().duplicate(true)
	var d0 := Game.day
	FoundersNight.apply("trial:Joss Harrow")
	FoundersNight.apply("trial:Maera Vell")
	FoundersNight.apply("practice")
	FoundersNight.apply("practice")
	print("founders: two singers, two evenings: ", Game.day - d0, " days, choir ", FoundersNight.feast().places, " still practising ", FoundersNight.feast().practice)
	Game.day = d0
	Game.story["feast"] = saved
	if FoundersNight.members("choir").is_empty():   # every audition failed: a singer anyway, to see the night
		for ch in Game.party:
			if ch.race == Game.HUMAN or ch.race == Game.AELDROE:
				FoundersNight.feast().practice.erase(ch.name)
				FoundersNight.apply("feast:choir:" + ch.name)
				break
	Game.day = AubermontData.founders_day() - 3
	for i in 2:
		m.current._dialog("House Aldane", AubermontData.lion_gate(), "aubermont", "lion")
		await _drive(m.current, [0, 0, 0, 0], "61b_aldane" if i == 0 else "")
	print("founders: guests ", FoundersNight.members("guests").map(func(c): return c.name), " swords ", FoundersNight.members("swords").map(func(c): return c.name))
	for sw in FoundersNight.members("swords").slice(1):   # room for porters
		FoundersNight.feast().places.erase(sw.name)
	m.current._dialog("The black ship", AubermontData.black_ship(), "aubermont")
	await _drive(m.current, [0, 0, 0])
	if LehanQuests.get_q("aub_porters") == "":   # the mate said no: sign on anyway, to see the rest
		LehanQuests.apply("q:aub_porters=signed")
		m.current._dialog("The black ship", AubermontData.black_ship(), "aubermont")
		await _drive(m.current, [0, 0, 0])
	print("founders: porters ", FoundersNight.members("porters").map(func(c): return c.name))
	QuestLog.open()
	await get_tree().create_timer(0.3).timeout
	for ch in m.get_children():
		if ch is QuestLog:
			ch._show("aubermont")
			await get_tree().create_timer(0.3).timeout
			ch.text.scroll_to_line(0)
			await get_tree().create_timer(0.2).timeout
			await _shot("61c_log_places")
			print("founders: log ", ch.text.get_parsed_text().substr(0, 900).replace("\n", " | "))
			ch.close()
	# The night: at the Morvane gate, then up, the feast, and the iron door.
	Game.day = AubermontData.founders_day()
	m.goto("city", {"district": "hill", "at": "down"})
	await get_tree().create_timer(1.2).timeout
	await _drive(m.current, [])
	var c: Node = m.current
	c.area.pos = Vector2i(10, 3)
	c.area.facing = 0
	c.view.snap()
	c._use_ahead()
	await get_tree().create_timer(1.2).timeout
	await _drive(m.current, [0], "61d_tonight")
	for shot in ["61e_night_up", "61f_feast", "61g_cellar"]:
		await get_tree().create_timer(1.0).timeout
		var box := _find_box(m.current)
		if box == null:
			print("founders: no scene for ", shot)
			continue
		for i in 5:   # a few lines in
			box._next()
		await get_tree().create_timer(0.3).timeout
		await _shot(shot)
		box.skip_to_choice()
		print("  said: ", box.history.slice(-2))
		await get_tree().create_timer(0.3).timeout
		box.finished.emit()   # Goodbye
	print("founders: night ", LehanQuests.get_q("aub_night"), " choir used ", LehanQuests.get_q("aub_choir_used"))
	# The warnings, and a night gone by without the party.
	LehanQuests.state().erase("aub_night")
	Game.day = AubermontData.founders_day() - 3
	print("founders: leaving: ", FoundersNight.leave_warning().strip_edges())
	print("founders: a day in the city: ", FoundersNight.day_lines())
	Game.location = "world"
	print("founders: a day away: ", FoundersNight.day_lines())
	Game.day = AubermontData.founders_day()
	print("founders: the day after: ", Game.pass_days(1).filter(func(l): return "Founders" in l or "spirit" in l))
	Game.location = "aubermont"
	m.goto("city", {"district": "hill", "at": "down"})
	await get_tree().create_timer(1.5).timeout
	await _drive(m.current, [])
	print("founders: missed ", LehanQuests.get_q("aub_night"), " heat ", AubermontData.heat())
	var cg: Node = m.current
	cg.area.pos = Vector2i(10, 3)
	cg.area.facing = 0
	cg.view.snap()
	cg._use_ahead()
	await get_tree().create_timer(1.2).timeout
	await _drive(m.current, [])
	QuestLog.open()
	await get_tree().create_timer(0.3).timeout
	for ch in m.get_children():
		if ch is QuestLog:
			ch._show("aubermont")
			await get_tree().create_timer(0.3).timeout
			ch.text.scroll_to_line(0)
			await get_tree().create_timer(0.2).timeout
			await _shot("61j_log_missed")
			ch.close()


## The shrine grounds: in from Oggal, the carving, the three sigils (one behind the Reed Stalkers),
## the fish pens (a fight), the door opened with the sigils, and back out to the village.
func _shrine() -> void:
	var m: Node = Game.main
	Checkpoints.start("marsh", "joss")
	await get_tree().create_timer(1.5).timeout
	await _drive(m.current, [0])
	LehanQuests.apply("q:marsh_ubba=told")
	LehanQuests.apply("q:marsh_leeches=asked")
	for c in Game.party:
		c.hits = c.max_hits
	var v: Node = m.current
	v.area.pos = Vector2i(14, 6)
	v.area.facing = 1
	v.view.snap()
	v._use_ahead()
	await get_tree().create_timer(0.4).timeout
	m._modal_done.emit(true)
	await get_tree().create_timer(1.5).timeout
	print("shrine: screen ", m.current_name, " site ", Game.site, " at ", Game.pos)
	await _drive(m.current, [])
	await _shot("49a_grounds")
	await _mine_at(1, Vector2i(6, 14), 2)
	await get_tree().create_timer(0.5).timeout
	await _shot("49a2_causeway_back")
	await _mine_use(1, Vector2i(13, 5), 0, [0], "49b_carving")
	await _mine_step(1, Vector2i(10, 5), 1)
	await _drive(m.current, [])
	for k in 20:   # a Perception check: look again until it is found
		if LehanQuests.get_q("s_sigil_2") != "":
			break
		await _mine_step(1, Vector2i(5, 4), 0)
		await _drive(m.current, [])
	await _mine_step(1, Vector2i(15, 7), 2)
	await _mine_fight("49c_stalkers")
	await _mine_step(1, Vector2i(15, 8), 2)
	await _drive(m.current, [])
	print("shrine: sigils ", [54, 55, 56].map(func(id): return not Game.holder_of(id).is_empty()), " order ", LehanQuests.get_q("s_order"))
	for c in Game.party:
		c.hits = c.max_hits
	await _mine_step(1, Vector2i(3, 10), 2)
	await _drive(m.current, [0], "49d_pens")
	await get_tree().create_timer(1.0).timeout
	await _mine_fight()
	print("shrine: leeches ", LehanQuests.get_q("marsh_leeches"))
	await _mine_use(1, Vector2i(11, 7), 0, [0], "49e_door")
	await _mine_at(1, Vector2i(11, 7), 0)
	await _shot("49f_door_open")
	await get_tree().create_timer(0.3).timeout
	await _mine_at(1, Vector2i(9, 5), 1)
	await _shot("49g_grounds_east")
	print("shrine: door ", LehanQuests.get_q("s_door"), " loud ", LehanQuests.get_q("s_loud"), " sigils left ",
		[54, 55, 56].filter(func(id): return not Game.holder_of(id).is_empty()).size())
	var dg: Node = m.current
	dg.map_btn.button_pressed = true
	dg._on_map()
	await get_tree().create_timer(0.3).timeout
	await _shot("49h_map")
	dg.map_btn.button_pressed = false
	dg._on_map()
	await _temple()
	await _mine_at(1, ShrineArea.START, 2)
	m.current._on_close.call()
	await get_tree().create_timer(0.4).timeout
	m._modal_done.emit(true)
	await get_tree().create_timer(1.0).timeout
	var lures := 0
	var lines := []
	for k in 40:
		var cb := Combat.new(0, [{"key": "marsh_light", "n": 1}])
		var out: Array = cb._monster(0, cb.groups[0].members[0])
		if not cb.lured.is_empty():
			lures += 1
			lines = out
	print("shrine: marsh light lured someone in ", lures, "/40 attacks: ", lines)
	print("shrine: back at ", m.current_name, " site ", Game.site, " pos ", Game.pos)


## The drowned temple under the shrine: down through the door, the broken ward, the carvings,
## the priest's niche, the Drowned, the flooded hall (a wrong stone, the spirit's memory, the
## crossing), the basin and the merge, Insight on the sheet, and back up the steps.
func _temple() -> void:
	var m: Node = Game.main
	await _mine_use(1, Vector2i(11, 7), 0, [0])
	await get_tree().create_timer(1.5).timeout
	print("temple: screen ", m.current_name, " level ", Game.mine_level, " at ", Game.pos)
	await _drive(m.current, [])
	await _shot("50a_temple")
	if m.current.combat:
		await _mine_fight()
	for c in Game.party:
		c.hits = c.max_hits
	await _mine_at(2, Vector2i(5, 13), 1)
	await get_tree().create_timer(0.4).timeout
	await _shot("50a2_shallows")
	await _mine_use(2, Vector2i(14, 13), 2, [], "")
	await _shot("50b_ward")
	await _drive(m.current, [])
	await _mine_use(2, Vector2i(1, 14), 3, [0], "50c_reign_west")
	await _mine_use(2, Vector2i(2, 12), 2, [0])
	await _mine_at(2, Vector2i(7, 15), 0)
	await _shot("50d0_drowned_waiting")
	await _mine_step(2, Vector2i(7, 15), 0)
	await _mine_fight("50d_drowned")
	for c in Game.party:
		c.hits = c.max_hits
	await _mine_step(2, Vector2i(14, 8), 0)
	await _mine_fight()
	for c in Game.party:
		c.hits = c.max_hits
	await _mine_use(2, Vector2i(14, 6), 0, [0], "50e_reign_east")
	print("temple: carvings ", LehanQuests.get_q("s_reign_K"), "/", LehanQuests.get_q("s_reign_J"), " path ", LehanQuests.get_q("s_path"),
		" tracks ", LehanQuests.get_q("s_tracks"), " groups ", LehanQuests.get_q("s_grp_2A"), "/", LehanQuests.get_q("s_grp_2B"))
	await _mine_step(2, Vector2i(7, 12), 0)
	await _drive(m.current, [1], "50f_hall")
	await _mine_at(2, Vector2i(7, 10), 0)
	await get_tree().create_timer(0.4).timeout
	await _shot("50g_stones")
	await _mine_step(2, Vector2i(5, 10), 0)
	await _drive(m.current, [])
	await get_tree().create_timer(1.0).timeout
	print("temple: wrong stone, washed back to ", Game.pos, " step ", LehanQuests.get_q("s_step"), " washed ", LehanQuests.get_q("s_washed"))
	if LehanQuests.get_q("s_path") == "":
		await _mine_step(2, Vector2i(7, 12), 0)
		await _drive(m.current, [0])
	print("temple: path ", LehanQuests.get_q("s_path"))
	for st in [Vector2i(7, 10), Vector2i(5, 8), Vector2i(9, 6), Vector2i(7, 4)]:
		await _mine_step(2, st, 0)
		await _drive(m.current, [])
	print("temple: across, step ", LehanQuests.get_q("s_step"), " at ", Game.pos)
	await _mine_at(2, Vector2i(7, 2), 0)
	m.current._on_examine()
	await get_tree().create_timer(3.0).timeout
	await _shot("50h_memory")
	await _drive(m.current, [])
	await get_tree().create_timer(0.6).timeout
	print("temple: cutscenes seen ", CutoutScene.seen(), " remnant ", LehanQuests.get_q("s_remnant"), " insight ", Game.has_insight(), " remnants ", Game.remnants(),
		" marsh ", Journal.status("marsh"))
	await _mine_at(2, Vector2i(7, 2), 2)
	await get_tree().create_timer(0.4).timeout
	await _shot("50i_hall_clear")
	m.goto("view", {"party": true, "index": 1, "back": "dungeon", "back_args": {"resume": true}})
	await get_tree().create_timer(0.6).timeout
	await _shot("50j_insight")
	print("temple: nature ", Game.party.map(func(c): return Game.nature_of(c)[0]))
	await _mine_at(2, Vector2i(9, 16), 3)
	m.current._walk(0)
	await get_tree().create_timer(1.2).timeout
	print("temple: back up, level ", Game.mine_level, " at ", Game.pos, " screen ", m.current_name)


## The north road to Aubermont (after the marsh remnant put it on the map): the toll bridge on
## day 2, Odo Brakk on day 3, and the first sight of the city.
func _north_road() -> void:
	var m: Node = Game.main
	print("north: known ", Game.known, " insight ", Game.has_insight())
	Game.location = "lehan"
	Game.to_mines()
	for c in Game.party:
		c.health = c.max_health
		c.hits = c.max_hits
	for k in 10:
		Game.party_add(50)
	m.goto("world")
	await get_tree().create_timer(0.6).timeout
	await _shot("51a_world_north")
	print("north: tip:\n", Ui.tip(m.current._tip("aubermont")))
	m.current._on_location.call("aubermont")
	await get_tree().create_timer(0.4).timeout
	m._modal_done.emit(true)
	await get_tree().create_timer(3.5).timeout
	await _drive(m.current, [2], "51b_toll_bridge", "51b2_ford_flash")
	await get_tree().create_timer(2.0).timeout
	await _drive(m.current, [0], "51c_gravedigger", "51c2_dig_flash")
	await get_tree().create_timer(2.5).timeout
	m._modal_done.emit(true)
	# The first sight of Aubermont, a cutscene, before its message.
	var shot_cut := false
	for i in 200:
		var cut: Node = null
		for ch in m.current.get_children():
			if ch is CutoutScene:
				cut = ch
		if cut == null and (shot_cut or i > 20):
			break
		if cut != null and not shot_cut and cut.t > 3.5:
			shot_cut = true
			await _shot("51e_aubermont_cutscene")
		await get_tree().create_timer(0.1).timeout
	print("north: aubermont cutscene seen ", shot_cut)
	await get_tree().create_timer(0.6).timeout
	await _shot("51d_aubermont")
	m._modal_done.emit(true)
	await get_tree().create_timer(1.5).timeout
	print("north: at ", Game.location, " screen ", m.current_name, " day ", Game.day, " toll ", LehanQuests.get_q("north_toll"),
		" odo ", LehanQuests.get_q("north_odo"), " journal ", Journal.status("aubermont"))
	await _city()


## Aubermont's river gate district: the arrival, the streets, the townsfolk, the Founders, Corvin's
## shop and the Lamplighter.
func _city() -> void:
	var m: Node = Game.main
	await _drive(m.current, [], "")
	await _shot("52a_river_gate")
	var views := [[Vector2i(7, 13), 0, "52b_street_up"], [Vector2i(10, 11), 0, "52c_to_square"],
		[Vector2i(13, 6), 3, "52d_square"], [Vector2i(2, 6), 1, "52e_west_street"], [Vector2i(17, 6), 3, "52f_inn_street"],
		[Vector2i(10, 3), 2, "52g_from_hill"]]
	for v in views:
		var c: Node = m.current
		c.area.pos = v[0]
		c.area.facing = v[1]
		c.view.snap()
		c._after_move()
		await get_tree().create_timer(0.5).timeout
		await _shot(v[2])
	for stop in [[Vector2i(8, 7), 2, [], "52h_nan"], [Vector2i(10, 3), 3, [2], ""], [Vector2i(10, 4), 2, [], ""],
			[Vector2i(11, 6), 2, [], "52i_edrin"], [Vector2i(18, 6), 2, [0], "52j_wick"], [Vector2i(9, 6), 1, [0], "52k_founders"]]:
		var c: Node = m.current
		c.area.pos = stop[0]
		c.area.facing = stop[1]
		c.view.snap()
		c._after_move()
		await get_tree().create_timer(0.4).timeout
		c._use_ahead()
		await get_tree().create_timer(1.5).timeout
		await _drive(m.current, stop[2], stop[3])
	var cm: Node = m.current
	cm.map_btn.button_pressed = true
	cm._on_map()
	await get_tree().create_timer(0.3).timeout
	await _shot("52n_city_map")
	cm._travel("inn")
	print("city: map travel to ", cm.area.pos, " facing ", cm.area.facing)
	# A save made in Aubermont loads back into Aubermont (not Lehan's streets).
	Game.save_game("city", 3)
	print("city: save in Aubermont loads to ", Game.load_game(3), " at ", Game.location)
	print("city: nan ", LehanQuests.get_q("aub_nan"), " feast ", LehanQuests.get_q("aub_feast"), " edrin ", LehanQuests.get_q("aub_edrin"),
		" wick ", LehanQuests.get_q("aub_wick"), " crest ", LehanQuests.get_q("aub_crest"))
	var c2: Node = m.current
	c2.area.place_at("shop", true)
	c2.view.snap()
	c2._use_ahead()
	await get_tree().create_timer(0.8).timeout
	await _shot("52l_corvin")
	print("city: shop ", m.current_name, " ", m.current.shop.name)
	m.current._on_talk()
	m.current._leave()
	await get_tree().create_timer(0.8).timeout
	var c3: Node = m.current
	c3.area.place_at("inn", true)
	c3.view.snap()
	c3._use_ahead()
	await get_tree().create_timer(0.8).timeout
	var inn: Node = m.current
	print("city: inn screen ", m.current_name, " checkpoint ", Game.story.get("checkpoint", {}), " named ", Game.checkpoint_name())
	inn._on_rest()
	await get_tree().create_timer(0.4).timeout
	m._modal_done.emit(true)
	await get_tree().create_timer(0.3).timeout
	inn.member = Game.party.size() - 1
	var left: String = Game.party[inn.member].name
	inn._on_dismiss()
	await get_tree().create_timer(0.4).timeout
	if m.modal_open:
		m._modal_done.emit(true)
		await get_tree().create_timer(0.3).timeout
	await _shot("52m_inn")
	print("city: dismissed ", left, " here ", Game.inn_roster().map(func(c): return c.name), " all ", Game.roster.size(), " day ", Game.day)
	Game.location = "lehan"
	print("city: at Lehan's inn ", Game.inn_roster().map(func(c): return c.name))
	Game.location = "aubermont"
	inn.chosen = 0
	inn._on_muster()
	await get_tree().create_timer(0.4).timeout
	print("city: mustered back, party ", Game.party.size(), " here ", Game.inn_roster().size())
	inn._on_leave()
	await get_tree().create_timer(0.8).timeout
	print("city: left the inn to ", m.current_name, " at ", m.current.area.pos)
	await _old_town()


## The old town: through the arch, the streets, Mother Hesk, Odo (joins), the library (the roll
## through Aldric, who joins and is watched), the temple, the man in grey, the plan, and back.
func _old_town() -> void:
	var m: Node = Game.main
	var c: Node = m.current
	c.area.place_at("oldtown", true)
	c.view.snap()
	c._use_ahead()
	await get_tree().create_timer(1.2).timeout
	print("old: screen ", m.current_name, " district ", m.current.area.district, " at ", m.current.area.pos)
	await _drive(m.current, [])
	await _shot("53a_old_town")
	var views := [[Vector2i(15, 10), 3, "53b_old_street"], [Vector2i(7, 3), 0, "53c_library"], [Vector2i(13, 10), 0, "53d_temple"],
		[Vector2i(17, 9), 0, "53e_graveyard"], [Vector2i(7, 8), 0, "53f_well_square"]]
	for v in views:
		var cc: Node = m.current
		cc.area.pos = v[0]
		cc.area.facing = v[1]
		cc.view.snap()
		cc._after_move()
		await get_tree().create_timer(0.5).timeout
		await _shot(v[2])
	for stop in [[Vector2i(5, 7), 3, [], ""], [Vector2i(17, 8), 0, [0], "53g_odo"], [Vector2i(7, 2), 0, [1, 1], "53h_library"],
			[Vector2i(13, 10), 0, [], ""], [Vector2i(10, 13), 2, [], ""]]:
		var cc: Node = m.current
		cc.area.pos = stop[0]
		cc.area.facing = stop[1]
		cc.view.snap()
		cc._after_move()
		await get_tree().create_timer(0.4).timeout
		cc._use_ahead()
		await get_tree().create_timer(1.5).timeout
		await _drive(m.current, stop[2], stop[3])
	print("old: house ", LehanQuests.get_q("aub_house"), " aldric ", LehanQuests.get_q("aub_aldric"), " watched ", LehanQuests.get_q("aub_aldric_watched"),
		" odo ", LehanQuests.get_q("aub_odo"), " hesk ", LehanQuests.get_q("aub_hesk"), " vault ", LehanQuests.get_q("aub_vault"),
		" singers ", LehanQuests.get_q("aub_singers"), " grey ", LehanQuests.get_q("aub_grey"))
	print("old: party ", Game.party.map(func(p): return p.name), " at the Lamplighter ", Game.roster.filter(func(p): return p.get("inn", "") == "aubermont").map(func(p): return p.name))
	print("old: natures ", Game.party.map(func(p): return Game.nature_of(p)[0]))
	var cm: Node = m.current
	cm.map_btn.button_pressed = true
	cm._on_map()
	await get_tree().create_timer(0.3).timeout
	await _shot("53i_old_map")
	cm._travel("rivergate")
	cm._use_ahead()
	await get_tree().create_timer(1.0).timeout
	print("old: back to ", m.current.area.district, " at ", m.current.area.pos)
	await _hill()


## The hill: up past Sergeant Voss (a bribe), the avenue and the Morvane tower, the Morvane gate
## (watching for the steward's chain), Bett at the servants' gate, the drain, Ysolde at the Lion
## house, a great house's gate, the watchman, the plan, and back down.
func _hill() -> void:
	var m: Node = Game.main
	var c: Node = m.current
	c.area.place_at("hill", true)
	c.view.snap()
	c._use_ahead()
	await get_tree().create_timer(1.5).timeout
	await _drive(m.current, [0], "54a_hill_gate")
	await get_tree().create_timer(1.5).timeout
	print("hill: way up ", LehanQuests.get_q("aub_hill"), " screen ", m.current_name, " district ", m.current.area.district)
	await _drive(m.current, [])
	await _shot("54b_hill")
	LehanQuests.state()["aub_lane_day"] = str(Game.day)   # no gardener in the lanes while the tour looks round
	var views := [[Vector2i(10, 4), 0, "54c_morvane"], [Vector2i(15, 3), 0, "54d_lane"], [Vector2i(3, 4), 1, "54e_avenue"],
		[Vector2i(5, 21), 0, "54f_up_street"], [Vector2i(6, 18), 1, "54f2_merchants"], [Vector2i(22, 18), 1, "54f3_lookout"],
		[Vector2i(22, 16), 0, "54f4_steps"], [Vector2i(20, 11), 3, "54f5_square"], [Vector2i(9, 13), 1, "54f6_square_east"],
		[Vector2i(6, 15), 0, "54f7_lane"], [Vector2i(7, 15), 1, "54f8_lane_row"], [Vector2i(17, 9), 0, "54f9_up_to_top"],
		[Vector2i(17, 5), 2, "54fa_down_to_square"]]
	for v in views:
		var cc: Node = m.current
		cc.area.pos = v[0]
		cc.area.facing = v[1]
		cc.view.snap()
		cc._after_move()
		await get_tree().create_timer(0.5).timeout
		await _shot(v[2])
	for stop in [[Vector2i(10, 3), 0, [0], "54g_morvane_gate"], [Vector2i(15, 1), 3, [1], "54h_bett"], [Vector2i(15, 1), 1, [], ""],
			[Vector2i(12, 9), 0, [], ""], [Vector2i(9, 11), 3, [], "54j_sheaf"], [Vector2i(9, 18), 0, [0], "54k_ship_house"],
			[Vector2i(16, 18), 0, [0, 0], "54l_wheel"], [Vector2i(6, 4), 0, [], ""],
			[Vector2i(13, 12), 0, [], "54m_fountain"], [Vector2i(15, 12), 2, [], "54n_stands"], [Vector2i(14, 12), 2, [0], "54o_joiner"],
			[Vector2i(10, 11), 0, [0], "54p_fennick"], [Vector2i(23, 18), 1, [], "54q_lookout"], [Vector2i(3, 4), 3, [], "54r_top"],
			[Vector2i(9, 15), 2, [0], "54s_listen_ship"], [Vector2i(13, 6), 2, [0], "54t_listen_lion"], [Vector2i(13, 6), 2, [], "54t2_listen_again"]]:
		var cc: Node = m.current
		cc.area.pos = stop[0]
		cc.area.facing = stop[1]
		cc.view.snap()
		cc._after_move()
		await get_tree().create_timer(0.4).timeout
		cc._use_ahead()
		await get_tree().create_timer(1.5).timeout
		await _drive(m.current, stop[2], stop[3])
	print("hill: gate ", LehanQuests.get_q("aub_gate"), " chain ", LehanQuests.get_q("aub_chain"), " servants ", LehanQuests.get_q("aub_servants"),
		" drain ", LehanQuests.get_q("aub_drain"), " ysolde ", LehanQuests.get_q("aub_ysolde"), " invite ", LehanQuests.get_q("aub_invite"))
	print("hill: sheaf ", LehanQuests.get_q("aub_sheaf"), " ship house ", LehanQuests.get_q("aub_shiphouse"), " wheel ", LehanQuests.get_q("aub_wheel"),
		" insight told ", LehanQuests.get_q("aub_insight"), " heat ", AubermontData.heat(), " (", AubermontData.HEAT_LEVELS[AubermontData.heat_level()], ") day ", Game.day,
		" founders in ", AubermontData.days_left())
	print("hill: ears ship ", LehanQuests.get_q("aub_ear_ship"), " lion ", LehanQuests.get_q("aub_ear_lion"), " heat ", AubermontData.heat())
	# Caught in the garden lanes.
	LehanQuests.state().erase("aub_lane_day")
	var cl: Node = m.current
	cl.area.pos = Vector2i(10, 15)
	cl.area.facing = 1
	cl.view.snap()
	cl._dialog("The garden lanes", AubermontData.lane_caught())
	await get_tree().create_timer(1.0).timeout
	await _drive(m.current, [1], "54u_caught")
	await get_tree().create_timer(1.0).timeout   # put out at the gate: a fresh street screen
	print("hill: caught in the lanes, day ", LehanQuests.get_q("aub_lane_day"), " heat ", AubermontData.heat(),
		" now at ", m.current.area.pos, " in lane ", m.current.area.in_lane(m.current.area.pos))
	if m.current.talking:   # Wanted, and put out into the street: the watch is waiting
		print("hill: the watch stops the party outside the gate")
		await _drive(m.current, [1])
		await get_tree().create_timer(1.0).timeout
	print("hill: lying low, ", AubermontData.add_heat(2 - AubermontData.heat()))
	var cm: Node = m.current
	cm.map_btn.button_pressed = true
	cm._on_map()
	await get_tree().create_timer(0.3).timeout
	await _shot("54i_hill_map")
	cm._travel("down")
	cm._use_ahead()
	await get_tree().create_timer(1.0).timeout
	print("hill: back to ", m.current.area.district, " at ", m.current.area.pos)
	await _docks()


## The docks: down the steps from the river gate, the harbour and the piers, Wat (the crates),
## Grell (the job) and his warehouse, Old Henne, the Patient Gull, the black ship (porters, then
## watching), the Gull and Anchor (a third inn), the plan, and back up.
func _docks() -> void:
	var m: Node = Game.main
	var c: Node = m.current
	await get_tree().create_timer(1.0).timeout
	c.area.pos = Vector2i(11, 12)   # the steps down, seen along the street: the harbour through the arch
	c.area.facing = 1
	c.view.snap()
	c._after_move()
	await get_tree().create_timer(0.5).timeout
	await _shot("55_docks_steps")
	c.area.place_at("docks", true)
	c.view.snap()
	c._use_ahead()
	await get_tree().create_timer(1.2).timeout
	print("docks: screen ", m.current_name, " district ", m.current.area.district, " at ", m.current.area.pos)
	await _shot("55a_docks_arrival")
	await _drive(m.current, [])
	var views := [[Vector2i(9, 5), 2, "55b_harbour"], [Vector2i(5, 7), 2, "55c_pier"], [Vector2i(15, 11), 1, "55d_sea_east"],
		[Vector2i(12, 6), 3, "55e_quay_west"], [Vector2i(14, 6), 0, "55f_warehouse"], [Vector2i(15, 8), 3, "55g_across"]]
	for v in views:
		var cc: Node = m.current
		cc.area.pos = v[0]
		cc.area.facing = v[1]
		cc.view.snap()
		cc._after_move()
		await get_tree().create_timer(0.6).timeout
		await _shot(v[2])
	for stop in [[Vector2i(9, 5), 1, [], "55h_wat"], [Vector2i(12, 6), 1, [0], "55i_grell"], [Vector2i(14, 5), 0, [0, 1], "55j_warehouse"],
			[Vector2i(15, 11), 2, [], "55k_henne"], [Vector2i(15, 9), 3, [], ""], [Vector2i(5, 9), 1, [0], "55l_black_ship"],
			[Vector2i(5, 9), 1, [0], ""]]:
		var cc: Node = m.current
		cc.area.pos = stop[0]
		cc.area.facing = stop[1]
		cc.view.snap()
		cc._after_move()
		await get_tree().create_timer(0.4).timeout
		cc._use_ahead()
		await get_tree().create_timer(1.5).timeout
		if stop[2].is_empty() and stop[3] != "":
			await _shot(stop[3])
		await _drive(m.current, stop[2], stop[3] if not stop[2].is_empty() else "")
	print("docks: crates ", LehanQuests.get_q("aub_crates"), " porters ", LehanQuests.get_q("aub_porters"), " ship ", LehanQuests.get_q("aub_ship"),
		" thing ", LehanQuests.get_q("aub_thing"), " henne ", LehanQuests.get_q("aub_henne"), " quests ", Journal.listed().map(func(q): return q.key))
	var ct: Node = m.current
	ct.area.place_at("tavern", true)
	ct.view.snap()
	ct._use_ahead()
	await get_tree().create_timer(1.0).timeout
	print("docks: tavern screen ", m.current_name, " inn ", Game.inn_here(), " roster here ", Game.inn_roster().size())
	await _shot("55m_tavern")
	m.current._on_leave()
	await get_tree().create_timer(1.0).timeout
	print("docks: left the tavern to ", m.current.area.district, " at ", m.current.area.pos)
	var cm: Node = m.current
	cm.map_btn.button_pressed = true
	cm._on_map()
	await get_tree().create_timer(0.3).timeout
	await _shot("55n_docks_map")
	cm._travel("up")
	cm._use_ahead()
	await get_tree().create_timer(1.0).timeout
	print("docks: back to ", m.current.area.district, " at ", m.current.area.pos, " inn ", Game.inn_here())
	# The paper-cutout of the thing in the warehouse, caught at four moments.
	var cut := CutoutScene.new()
	m.current.add_child(cut)
	for moment in [[0.5, "55o_cut_rise"], [1.35, "55p_cut_run"], [2.2, "55q_cut_sink"], [2.55, "55r_cut_splash"]]:
		while is_instance_valid(cut) and cut.t < moment[0]:
			await get_tree().process_frame
		await _shot(moment[1])
	await get_tree().create_timer(2.0).timeout
	print("docks: cutout gone ", not is_instance_valid(cut))
	# Watching again from the quest log: the warehouse's record keeps the cutscene where it happened.
	var linked := []
	for q in ["aub_thing", "aubermont"]:
		for sc in Journal.scenes(q):
			for l in sc.lines:
				if "[url=cut:" in l:
					linked.append([q, l.get_slice("[url=", 1).get_slice("]", 0)])
	print("quest log: cutscene links ", linked, " seen ", CutoutScene.seen())
	QuestLog.open()
	await get_tree().create_timer(0.4).timeout
	var log: QuestLog = null
	for ch in m.get_children():
		if ch is QuestLog:
			log = ch
	log._show("aub_thing")
	await get_tree().create_timer(0.4).timeout
	await _shot("55s_log_watch_again")
	log._show(QuestLog.CUTSCENES)
	await get_tree().create_timer(0.3).timeout
	await _shot("55t_log_cutscenes")
	log._on_meta("cut:aubermont")
	await get_tree().create_timer(2.5).timeout
	await _shot("55u_log_replay")
	await get_tree().create_timer(4.6).timeout
	print("quest log: replay over ", not log.get_children().any(func(n): return n is CutoutScene), ", seen still ", CutoutScene.seen().size())
	log.close()
	await _drains()


## Down the grating in Grell's warehouse: the Tidefolk's drains. The trail, the breach, the
## clues (drawing, tally, bricked wall, boat), the three groups (ending it by fighting), the shell
## charm, the sump (refused, then the party cut down to host and Thuug), the flooded deep (the
## record, the remains, the pearls), the elder (the truth), the gate and the tide, back up, Grell
## pays; and the breach sealed, tried once.
func _drains() -> void:
	var m: Node = Game.main
	for c in Game.party:
		c.hits = c.max_hits
	LehanQuests.apply("q:aub_thing=trail")
	m.goto("city", {"district": "docks", "at": "warehouse"})
	await get_tree().create_timer(1.0).timeout
	m.current._dialog("The warehouse", AubermontData.warehouse(), "aub_thing")
	await _drive(m.current, [0])
	await get_tree().create_timer(1.5).timeout
	print("drains: screen ", m.current_name, " site ", Game.site, " at ", Game.pos, " level ", Game.mine_level)
	await _drive(m.current, [])
	await _shot("56a_drains")
	await _mine_step(1, Vector2i(4, 10), 3)
	await _drive(m.current, [], "")
	await _shot("56b_trail")
	await _mine_at(1, Vector2i(9, 10), 0)
	await _shot("56c_breach")
	m.current._on_examine()
	await _drive(m.current, [0])
	await get_tree().create_timer(0.6).timeout
	print("drains: through the breach to ", Game.pos, " breach ", LehanQuests.get_q("d_breach"))
	for k in 2:   # back and forth again, now that nothing new is learned: the view must follow
		Game.facing = (Game.facing + 2) % 4   # turn round to face the breach
		m.current.view.snap()
		m.current._on_examine()
		await _drive(m.current, [0])
		await get_tree().create_timer(0.8).timeout
		var cam: Vector3 = m.current.view.cam.position
		print("drains: recrossed to ", Game.pos, " facing ", Game.facing, " camera at ",
			Vector2i(roundi(cam.x / DungeonView.CELL), roundi(cam.z / DungeonView.CELL)))
	for look in [[Vector2i(8, 1), 0, "56d_drawing"], [Vector2i(1, 2), 3, "56e_tally"], [Vector2i(15, 8), 2, "56f_bricked"],
			[Vector2i(2, 6), 3, "56h_body"], [Vector2i(17, 1), 1, "56i_store"]]:
		await _mine_at(1, look[0], look[1])
		await _shot(look[2])
		m.current._on_examine()
		await _drive(m.current, [])
		await get_tree().create_timer(0.6).timeout
	# The boat lies on the floor: walking onto it tells its story.
	await _mine_step(1, Vector2i(15, 7), 0)
	print("drains: stepped onto the boat at ", Game.pos)
	await _shot("56g_boat")
	await _drive(m.current, [])
	await get_tree().create_timer(0.6).timeout
	print("drains: clues ", ["d_trail", "d_drawing", "d_tally", "d_bricked", "d_boat", "d_charm", "d_chest_1c"].map(func(k): return LehanQuests.get_q(k)))
	await _mine_at(1, Vector2i(10, 3), 1)
	await _shot("56i2_dead_waiting")
	await _mine_at(1, Vector2i(13, 3), 1)
	await _shot("56i3_dead_close")
	await _mine_at(1, Vector2i(6, 2), 1)
	await _shot("56i4_tall_one_waiting")
	for g in [[Vector2i(7, 2), 1, "56j_tall_one"], [Vector2i(3, 4), 0, ""], [Vector2i(14, 3), 1, ""]]:
		for c in Game.party:
			c.hits = c.max_hits
		await _mine_step(1, g[0], g[1])
		await _mine_fight(g[2])
	await _mine_at(1, Vector2i(12, 3), 1)   # where the group of the dead stood: gone now
	await _shot("56j2_group_gone")
	print("drains: groups ", ["1T", "1A", "1C"].map(func(k): return LehanQuests.get_q("d_grp_" + k)), " aub_thing ", LehanQuests.get_q("aub_thing"), " end ", LehanQuests.get_q("aub_end"))
	await _wanderers_demo()
	await _mine_at(1, Vector2i(10, 7), 3)
	await _shot("56k_sump")
	m.current._on_examine()
	await _drive(m.current, [])
	# Only the host (wearing the shell charm) and the Thuug can go down: the rest wait by the sump.
	var host := LehanQuests.host_char()
	var before := Game.party.map(func(c): return c.name)
	Game.take_item(DrainsQuest.CHARM)
	Game.set_slot(host, Game.SLOT_NECK, DrainsQuest.CHARM)
	print("drains: party for the deep ", Game.party.map(func(c): return [c.name, Game.RACES[c.race], DrainsQuest.can_breathe(c)]))
	for c in Game.party:
		c.hits = c.max_hits
	await _mine_use(1, Vector2i(10, 7), 3, [0], "56k2_sump_split")
	await get_tree().create_timer(1.5).timeout
	print("drains: divers ", Game.party.map(func(c): return c.name), " waiting ", Game.story.get("sump_wait", []).map(func(c): return c.name))
	print("drains: deep, level ", Game.mine_level, " at ", Game.pos)
	await _drive(m.current, [])
	await _shot("57a_deep")
	if m.current.combat:
		await _mine_fight()
	await _mine_at(2, Vector2i(11, 1), 0)
	await _shot("57b_record")
	m.current._on_examine()
	await _drive(m.current, [0])
	await _mine_step(2, Vector2i(11, 5), 1)
	print("drains: stepped onto the remains at ", Game.pos)
	await _drive(m.current, [])
	await get_tree().create_timer(0.6).timeout
	await _mine_use(2, Vector2i(2, 1), 3, [], "")
	print("drains: record ", LehanQuests.get_q("d_record"), " remains ", LehanQuests.get_q("d_remains"), " pearls ", not Game.holder_of(DrainsQuest.PEARLS).is_empty())
	await _mine_at(2, Vector2i(6, 2), 0)
	await _shot("57c_elder")
	m.current._on_examine()
	await _drive(m.current, [0], "57d_elder_choice")
	await get_tree().create_timer(1.0).timeout
	await _mine_at(2, Vector2i(6, 2), 0)
	await _shot("57e_gate_open")
	# Where the B group stood (the dead gone with the tide): open water, not a wall.
	await _mine_at(2, Vector2i(5, 3), 3)
	await _shot("57e2_group_gone_deep")
	print("drains: elder ", LehanQuests.get_q("d_elder"), " gate ", LehanQuests.get_q("d_gate"), " aub_thing ", LehanQuests.get_q("aub_thing"),
		" end ", LehanQuests.get_q("aub_end"), " comb ", not Game.holder_of(DrainsQuest.COMB).is_empty(), " pearl ", not Game.holder_of(DrainsQuest.ELDER_PEARL).is_empty(),
		" tide seen ", "tide" in CutoutScene.seen())
	# Into the shaft's light: stay down, swim on through to the east, then back into it and up.
	await _mine_at(2, Vector2i(5, 5), 1)
	m.current._walk(0)
	await get_tree().create_timer(0.8).timeout
	await _drive(m.current, [1], "57f_shaft_choice")
	await get_tree().create_timer(0.6).timeout
	m.current._walk(0)
	await get_tree().create_timer(0.8).timeout
	print("drains: stayed down, level ", Game.mine_level, " at ", Game.pos)
	m.current._walk(2)
	await get_tree().create_timer(0.8).timeout
	await _drive(m.current, [0])
	await get_tree().create_timer(1.5).timeout
	print("drains: up, level ", Game.mine_level, " at ", Game.pos)
	print("drains: rejoined ", Game.party.map(func(c): return c.name) == before, " ", Game.party.map(func(c): return c.name), " left waiting ", Game.story.has("sump_wait"))
	await _mine_at(1, Vector2i(9, 4), 0)
	await _shot("56l_drains_quiet")
	await _mine_at(1, DrainsArea.START, 0)
	var dg: Node = m.current
	dg.map_btn.button_pressed = true
	dg._on_map()
	await get_tree().create_timer(0.3).timeout
	await _shot("56m_drains_map")
	await _spirit_shots("56o_spirit", true)
	dg.map_btn.button_pressed = false
	dg._on_map()
	m.current._on_close.call()
	await get_tree().create_timer(0.4).timeout
	m._modal_done.emit(true)
	await get_tree().create_timer(1.2).timeout
	print("drains: back on ", m.current_name, " site ", Game.site, " district ", m.current.area.district if m.current_name == "city" else "")
	var silver_before: int = Game.party.reduce(func(a, c): return a + c.silver, 0)
	m.current._dialog("Grell", AubermontData.talk("f"), "aub_thing")
	await _drive(m.current, [], "")
	print("drains: grell paid ", Game.party.reduce(func(a, c): return a + c.silver, 0) - silver_before, " aub_thing ", LehanQuests.get_q("aub_thing"), " status ", Journal.status("aub_thing"))
	# Sealing the breach, tried once from outside (a fresh look at a quest not yet paid).
	LehanQuests.apply("q:aub_thing=trail")
	LehanQuests.apply("q:aub_end=")
	Game.site = "drains"
	await _mine_at(1, Vector2i(9, 10), 0)
	m.current._on_examine()
	await _drive(m.current, [1])
	print("drains: sealing tried, breach ", LehanQuests.get_q("d_breach"), " aub_thing ", LehanQuests.get_q("aub_thing"), " end ", LehanQuests.get_q("aub_end"))
	await _mine_at(1, Vector2i(9, 10), 0)
	await _shot("56n_breach_after")
	LehanQuests.apply("q:aub_thing=done")
	Game.to_mines()
	m.goto("city", {"district": "docks", "at": "warehouse"})
	await get_tree().create_timer(1.0).timeout


## Oggal: Orrun at the gate, the boardwalk, Ubba's story, Grath-Ul, Hett's stall, the guest hut.
func _village() -> void:
	var m: Node = Game.main
	print("village: screen ", m.current_name)
	await _drive(m.current, [0], "48a_orrun")
	print("village: orrun ", LehanQuests.get_q("marsh_orrun"))
	await _shot("48b_boardwalk")
	for stop in [[Vector2i(5, 3), 1, [], "48c_ubba"], [Vector2i(7, 6), 0, [0], "48d_grath"]]:
		var v: Node = m.current
		v.area.pos = stop[0]
		v.area.facing = stop[1]
		v.view.snap()
		v._after_move()
		await get_tree().create_timer(0.4).timeout
		v._use_ahead()
		await get_tree().create_timer(1.5).timeout
		await _shot(stop[3])
		await _drive(m.current, stop[2])
	print("village: ubba ", LehanQuests.get_q("marsh_ubba"), " leeches ", LehanQuests.get_q("marsh_leeches"), " grath ", LehanQuests.get_q("marsh_grath"))
	var v2: Node = m.current
	v2.area.pos = Vector2i(11, 7)
	v2.area.facing = 0
	v2.view.snap()
	await get_tree().create_timer(0.5).timeout
	await _shot("48e_village_view")
	v2.area.pos = Vector2i(2, 6)
	v2.area.facing = 3
	v2.view.snap()
	await get_tree().create_timer(0.5).timeout
	await _shot("48e2_gate_causeway")
	v2.area.pos = Vector2i(12, 6)
	v2.area.facing = 1
	v2.view.snap()
	await get_tree().create_timer(0.5).timeout
	await _shot("48e3_shrine_causeway")
	v2.area.pos = Vector2i(3, 5)
	v2.area.facing = 0
	v2.view.snap()
	v2._use_ahead()
	await get_tree().create_timer(0.8).timeout
	m.current._on_talk()
	await _shot("48f_hett")
	m.current._on_mode()
	await get_tree().create_timer(0.3).timeout
	await _shot("48g_hett_sell")
	m.current._leave()
	await get_tree().create_timer(1.0).timeout
	var v3: Node = m.current
	print("village: back from Hett at ", v3.area.pos, " facing ", v3.area.facing)
	v3.area.pos = Vector2i(11, 4)
	v3.area.facing = 0
	v3.view.snap()
	v3._use_ahead()
	await get_tree().create_timer(0.5).timeout
	await _shot("48h_guest_hut")
	m._modal_done.emit(true)
	await get_tree().create_timer(0.4).timeout
	m._modal_done.emit(true)
	await get_tree().create_timer(0.4).timeout
	print("village: checkpoint ", Game.story.get("checkpoint"), " auto ", Game.save_info("auto").get("where"), " day ", Game.day)


## The first trip to the marshes: provisions at the inn, the food estimate, the salt cart and
## the night camp, eating on the road, and what is left on arrival.
func _marsh_road() -> void:
	var m: Node = Game.main
	Checkpoints.start("mines", "tikkat")
	await get_tree().create_timer(1.0).timeout
	Game.location = "lehan"
	if not "marsh_shrine" in Game.known:
		Game.known.append("marsh_shrine")
	for c in Game.party:
		c.health = c.max_health
		c.silver += 10
	m.goto("inn")
	await get_tree().create_timer(0.6).timeout
	m.current._on_food.call()
	await get_tree().create_timer(0.4).timeout
	await _shot("47a_provisions")
	m._modal_done.emit(1)   # 5 bread
	await get_tree().create_timer(0.3).timeout
	m._modal_done.emit(3)   # 5 dried fish
	await get_tree().create_timer(0.3).timeout
	m._modal_done.emit(-1)
	await get_tree().create_timer(0.3).timeout
	print("road: food days ", snappedf(Game.food_days(), 0.1), " day ", Game.day)
	m.goto("world")
	await get_tree().create_timer(0.6).timeout
	print("road: shrine tip:\n", Ui.tip(m.current._tip("marsh_shrine")))
	m.current._on_location.call("marsh_shrine")
	await get_tree().create_timer(0.4).timeout
	await _shot("47b_travel_confirm")
	m._modal_done.emit(true)
	await get_tree().create_timer(2.0).timeout
	await _drive(m.current, [0], "47c_salt_cart")
	await get_tree().create_timer(2.0).timeout
	await _drive(m.current, [0], "47d_night_camp", "47d2_watch_flash")
	await get_tree().create_timer(2.5).timeout
	await _shot("47e_arrival")
	m._modal_done.emit(true)
	await get_tree().create_timer(1.2).timeout
	await _village()
	print("road: at ", Game.location, " day ", Game.day, " food days left ", snappedf(Game.food_days(), 0.1), " endurance ",
		Game.party.map(func(c): return c.health), " weakened ", Game.party.filter(func(c): return Game.weakened(c)).size(),
		" wenna ", LehanQuests.get_q("marsh_wenna"), " screen ", m.current_name)
	# Starving: no food at all, three days.
	for c in Game.party:
		for k in range(Game.PACK_FIRST, Game.PACK_LAST + 1):
			if c.items[k] in Game.RATIONS:
				Game.set_slot(c, k, 0, 0)
		c.health = 30
	var hits_before: Array = Game.party.map(func(c): return c.hits)
	var lines := Game.travel("lehan", 3)
	print("road: starving trip: ", lines.slice(1), " hits ", hits_before, " -> ", Game.party.map(func(c): return c.hits),
		" check chance while weakened ", Game.chance(Game.party[0], "talk", Game.NORMAL))


## Stacks in the backpack, and the smith: selling, haggling, buying onto a stack.
func _stacks_and_smith() -> void:
	var m: Node = Game.main
	Checkpoints.start("mines", "joss")
	await get_tree().create_timer(1.0).timeout
	var joss: Dictionary = Game.party[0]
	for k in 3:
		Game.pack_add(joss, 29)
	for k in 2:
		Game.pack_add(joss, 31)
	for k in 4:
		Game.pack_add(joss, MinesQuest.ORE_ID)
	print("stacks: roots ", Game.count_of(joss, 29), " knives ", Game.count_of(joss, 31), " ore ", Game.count_of(joss, MinesQuest.ORE_ID),
		" encumbrance ", Game.encumbrance(joss))
	m.goto("view", {"party": true, "index": 0, "back": "dungeon", "back_args": {"resume": true}})
	await get_tree().create_timer(0.6).timeout
	await _shot("46a_stacks")
	var v: Node = m.current
	var knife_slot := -1
	for k in range(Game.PACK_FIRST, Game.PACK_LAST + 1):
		if joss.items[k] == 31:
			knife_slot = k
	var other: Dictionary = Game.party[1]
	var before := Game.count_of(other, 31)
	v.drop(v.strip[1].slot, {"item": 31, "src": knife_slot, "from": "pack"})
	print("stacks: gave knives: joss ", Game.count_of(joss, 31), " ", other.name, " ", before, " -> ", Game.count_of(other, 31))
	# Onto an equip slot only one moves.
	var root_slot := -1
	for k in range(Game.PACK_FIRST, Game.PACK_LAST + 1):
		if joss.items[k] == 29:
			root_slot = k
	print("stacks: can stack root onto root slot ", v.can_drop(v.slots[root_slot], {"item": 29, "src": Game.SLOT_LFINGER, "from": "equip"}))
	# An old save's loose items are gathered into stacks.
	var t := Game.blank_character()
	t.erase("counts")
	t.items[10] = 29
	t.items[12] = 29
	t.items[15] = 29
	Game.stack_pack(t)
	print("stacks: old save gathered: slot10 ", Game.qty(t, 10), " slot12 ", t.items[12])
	# The smith.
	Game.location = "lehan"
	m.goto("shop")
	await get_tree().create_timer(0.6).timeout
	var sh: Node = m.current
	sh._on_talk()
	await _shot("46b_smith_talk")
	sh._on_mode()
	await get_tree().create_timer(0.3).timeout
	await _shot("46c_smith_sell")
	var silver := Game.party_silver()
	sh._on_sell_click(null, MinesQuest.ORE_ID)
	print("stacks: sold one ore: ore left ", Game.count_of(joss, MinesQuest.ORE_ID), " silver +", Game.party_silver() - silver)
	sh._on_haggle()
	print("stacks: haggle ", Game.story.get("haggle"), " buy price longsword ", sh._price(3), " sell price ore ", sh._sell_price(MinesQuest.ORE_ID))
	sh._on_mode()
	sh.basket = [{"id": 13, "n": 3}]
	var arrows_before := 0
	for c in Game.party:
		arrows_before += Game.count_of(c, 13)
	sh._on_pay.call()
	await get_tree().create_timer(0.3).timeout
	var arrows := 0
	for c in Game.party:
		arrows += Game.count_of(c, 13)
	print("stacks: bought 3 arrows: ", arrows_before, " -> ", arrows)
	await _shot("46d_smith_bought")


## Step 2 of wounds and death: the camp checkpoint, a severe wound, a wipe waking at the camp,
## the save slots, resting at the inn, "Not yet", and the load list.
func _wounds_and_saves() -> void:
	var m: Node = Game.main
	m.show_item.call(49)   # the jailer's record: its writing scrolls on its own
	await get_tree().create_timer(0.4).timeout
	await _shot("45_record_card")
	m._modal_done.emit(true)
	await get_tree().create_timer(0.3).timeout
	Checkpoints.start("mines", "joss")
	await get_tree().create_timer(1.0).timeout
	Game.day = 3
	# The camp on level 1, and a square beside it to step from.
	var camp := Vector2i(-1, -1)
	var map: Array = MinesArea.MAPS[0]
	for y in map.size():
		for x in map[y].length():
			if map[y][x] == "C":
				camp = Vector2i(x, y)
	var from := camp
	var dir := 0
	for d in 4:
		var nb: Vector2i = camp - Game.DIR_VEC[d]
		if MinesArea.walkable(1, nb):
			from = nb
			dir = d
	await _mine_step(1, from, dir)
	print("saves: camp ", camp, " at ", Game.pos, " checkpoint ", Game.story.get("checkpoint"), " auto ", Game.save_info("auto"))
	# A severe wound after a deadly fight.
	var c := Combat.new(3)
	var hurt: Dictionary = Game.party[1]
	var full: int = hurt.max_hits
	hurt.hits = -2
	print("saves: after_fight ", c.after_fight(), " max hits ", full, " -> ", hurt.max_hits, " wounded ", hurt.get("wounded"))
	m.goto("dungeon", {"resume": true})
	await get_tree().create_timer(0.8).timeout
	await _shot("45a_wounded")
	# The whole party falls: they wake at the camp.
	var dg: Node = m.current
	var c2 := Combat.new(3)
	dg.start_combat(c2)
	await get_tree().create_timer(0.4).timeout
	for p in Game.party:
		p.hits = -1
	dg._end_combat("lost")
	await get_tree().create_timer(1.2).timeout
	await _shot("45b_wake_at_camp")
	m._modal_done.emit(true)
	await get_tree().create_timer(1.0).timeout
	print("saves: woke on ", m.current.get_script().resource_path.get_file(), " at ", Game.pos, " level ", Game.mine_level,
		" wounded ", Game.party.filter(func(p): return p.get("wounded", false)).size(), "/", Game.party.size())
	# Save in a slot (writing over slot 1 asks first).
	Game.save_game("dungeon", 1)
	m.save_menu.call("dungeon")
	await get_tree().create_timer(0.5).timeout
	await _shot("45c_save_slots")
	m._modal_done.emit(1)
	await get_tree().create_timer(0.4).timeout
	await _shot("45d_save_over")
	m._modal_done.emit(true)
	await get_tree().create_timer(0.4).timeout
	m._modal_done.emit(true)
	await get_tree().create_timer(0.4).timeout
	print("saves: slot 1 ", Game.save_info(1))
	# The inn: leave the wounded to rest, "Not yet", nights pass.
	Game.location = "lehan"
	Game.party[0].silver += 40
	m.goto("inn")
	await get_tree().create_timer(0.8).timeout
	var inn: Node = m.current
	print("saves: inn checkpoint ", Game.story.get("checkpoint"))
	inn.member = 1
	var resting: Dictionary = Game.party[1]
	inn._on_dismiss.call()
	await get_tree().create_timer(0.4).timeout
	await _shot("45e_rest_confirm")
	m._modal_done.emit(true)
	await get_tree().create_timer(0.4).timeout
	inn.chosen = Game.roster.find(resting)
	inn.refresh()
	inn._on_muster.call()
	await get_tree().create_timer(0.4).timeout
	await _shot("45f_not_yet")
	m._modal_done.emit(true)
	for n in 2:
		await get_tree().create_timer(0.3).timeout
		inn._on_rest.call()
		await get_tree().create_timer(0.4).timeout
		if n == 1:
			await _shot("45g_rested")
		m._modal_done.emit(true)
	await get_tree().create_timer(0.3).timeout
	print("saves: day ", Game.day, " ", resting.name, " resting ", Game.is_resting(resting), " wounded ", resting.get("wounded", false),
		" hits ", resting.hits, "/", resting.max_hits)
	# A dead companion's lines are skipped.
	Game.story["dead"] = [PrologueData.CAST["maera"].name]
	print("saves: pick avoids the dead: ", LehanData._pick(["maera", "ithrae"], "joss"))
	# The title with a save: Continue, the scene of the save's chapter, its party round the fire.
	m.goto("title")
	await get_tree().create_timer(0.6).timeout
	var ti: Node = m.current
	print("title: latest ", ti.latest, " chapter ", ti.chapter(ti._read(ti.latest)), " info ", Game.save_info(ti.latest))
	await _shot("45h0_title_continue")
	# The load list.
	m.load_menu.call()
	await get_tree().create_timer(0.5).timeout
	await _shot("45h_load_list")
	m._modal_done.emit(-1)
	await get_tree().create_timer(0.3).timeout


## Stands the party on a square of a level, facing a way, with the view rebuilt.
func _mine_at(lv: int, cell: Vector2i, dir: int) -> void:
	Game.mine_level = lv
	Game.pos = cell
	Game.facing = dir
	Game.main.goto("dungeon", {"resume": true})
	await get_tree().create_timer(0.6).timeout


## Steps forward from a square (onto a placed group, a breach, ...).
func _mine_step(lv: int, from: Vector2i, dir: int) -> void:
	await _mine_at(lv, from, dir)
	Game.main.current._walk(0)
	await get_tree().create_timer(0.8).timeout


## Uses what is ahead and plays the scene with the given choices.
func _mine_use(lv: int, cell: Vector2i, dir: int, picks: Array, shot := "") -> void:
	await _mine_at(lv, cell, dir)
	Game.main.current._on_examine()
	await _drive(Game.main.current, picks, shot)
	await get_tree().create_timer(1.0).timeout


## Lets a fight play out on its own (Auto), closing the victory message.
## Wandering monsters you can see: a pair of the Tidefolk dead turns up behind the party in the
## cleared drains, shows as a glow and a compass tick, comes into view when the party turns, and
## walks up and attacks while it stands still.
func _wanderers_demo() -> void:
	for c in Game.party:
		c.hits = c.max_hits
	await _mine_at(1, Vector2i(11, 3), 3)
	var dg: Node = Game.main.current
	dg.wanderers.spawn_at(Combat.new(0, [{"key": "tide_dead", "n": 2}]), Vector2i(17, 3))
	await get_tree().create_timer(2.2).timeout
	print("wanderers: behind, cues ", dg.wanderers.cues().map(func(q): return q.side), " at ", dg.wanderers.groups.map(func(g): return [g.cell, g.state]))
	await _shot("58a_wanderers_behind")
	Game.facing = 1
	dg.view.snap()
	await get_tree().create_timer(0.3).timeout
	print("wanderers: turned, in view ", dg.wanderers.in_view().size(), " status ", dg.status_label.text)
	await _shot("58b_wanderers_seen")
	for i in 60:
		if dg.combat != null:
			break
		await get_tree().create_timer(0.2).timeout
	print("wanderers: contact ", dg.combat != null, " groups left ", dg.wanderers.groups.size())
	await _mine_fight("58c_wanderers_fight")


func _mine_fight(shot := "") -> void:
	var dg: Node = Game.main.current
	if dg.combat == null:
		print("mines: no fight")
		return
	if shot != "":
		await _shot(shot)
	dg.auto_btn.button_pressed = true
	dg._on_auto()
	for i in 300:
		if Game.main.current != dg or dg.combat == null:
			break
		if dg.phase == "command":
			dg._on_defaults()
		await get_tree().create_timer(0.2).timeout
	for i in 10:
		if Game.main.modal_open:
			Game.main._modal_done.emit(true)
		await get_tree().create_timer(0.2).timeout
	print("mines: fight over, screen ", Game.main.current.get_script().resource_path.get_file(), " hits ", Game.party.map(func(c): return c.hits))


func _mines_state() -> Dictionary:
	var st := {}
	for k in LehanQuests.state():
		if str(k).begins_with("m_"):
			st[k] = LehanQuests.state()[k]
	return st


func _mine_items() -> Array:
	var out := []
	for c in Game.party:
		for s in range(1, 31):
			if c.items[s] >= 38:
				out.append(Game.item(c.items[s]).name)
	return out
