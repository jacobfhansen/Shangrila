class_name Wanderers
extends Node
## Wandering monsters you can see (IDEAS.md, "Wandering monsters you can see"). Instead of a fight
## springing out of a dice roll, a wandering group turns up out of sight (round a corner, behind)
## and walks the passages in real time, as papercut figures (MonsterArt) in the first-person view.
## It wanders until it sees the party, then comes for it; out of sight it goes to where it last
## saw the party, looks about, and wanders off, and in the end loses interest and leaves. Stand
## still and it reaches you; when it steps onto the party's square, or the party walks into it,
## the fight starts (`contact`). Groups out of the view show as cues: an edge glow and a tick on
## the compass (`cues`).
##
## Works on any grid area with `pos`, `facing`, `is_open(cell)` and `thing_at(cell)` (MinesArea,
## ShrineArea, DrainsArea, LehanTunnels). The screen keeps `paused` true while a scene, a fight or a dialog is up.

signal contact(c: Combat)
signal noticed(c: Combat, seen: bool)   # a group has seen the party (seen: the party can see it too)

const SIGHT := 6          # squares a group sees down open passage
const VIEW := 7.0         # squares the party can make out in the dark, inside the view's cone
const CONE := 0.75        # how wide the view is: sideways squares per square ahead (72° fov)
const LINGER := 6         # moves spent looking about where the party was last seen
const BORED := 36         # moves of wandering unseen before a group leaves
const CUE_RANGE := 7.0    # how near a group out of view must be to show as a cue
const STEP := {1: 1.7, 2: 1.25, 3: 0.95}   # seconds per square chasing, by the monster's speed
const AMBLE := 1.5        # wandering is this much slower

## Groups that were about when the screen closed (a scene, the character sheet), by site and
## level, so they are still there when it opens again with {"resume": true}.
static var kept := {}
## Off for the developer tour, so its walks are not cut short by chance (it places groups itself).
static var random_spawns := true

var area: Object
var root: Node3D
var paused := false
var stealth := 0          # squares less a group sees (a stealthy party: mostly Nisk)
var max_groups := 2       # at once (fewer in small places)
var groups: Array = []    # {c, cell, node, state "wander"/"chase"/"search", last_seen, timer, heading, moves, linger, told}


func _process(delta: float) -> void:
	if paused or area == null:
		return
	for g in groups.duplicate():
		g.timer -= delta
		if g.timer <= 0.0:
			_tick(g)


## Puts a new group (its Combat ready to fight) somewhere out of the party's sight, 4 to 9 squares
## off by the passages. False if there are enough about already or nowhere fits.
func spawn(c: Combat) -> bool:
	if groups.size() >= max_groups or not random_spawns:
		return false
	var dist := _distances(area.pos, 10)
	var spots := []
	for cell in dist:
		if dist[cell] >= 4 and dist[cell] <= 9 and _free(cell) and not party_sees(cell) and not _sees(cell, area.pos):
			spots.append(cell)
	if spots.is_empty():
		return false
	_add(c, spots[Game.my_random(0, spots.size() - 1)], "wander", Vector2i(-1, -1))
	return true


## Puts a group on a given square (the developer tour).
func spawn_at(c: Combat, cell: Vector2i) -> void:
	_add(c, cell, "wander", Vector2i(-1, -1))


func _add(c: Combat, cell: Vector2i, state: String, last_seen: Vector2i) -> Dictionary:
	var defs := []
	var n := 0
	for gr in c.groups:
		defs.append(gr.def)
		n += gr.members.size()
	var offs: Array = [[Vector3.ZERO], [Vector3(-0.4, 0, 0.15), Vector3(0.42, 0, -0.2)],
		[Vector3(-0.5, 0, 0.25), Vector3(0.5, 0, 0.1), Vector3(0.0, 0, -0.35)]][clampi(n, 1, 3) - 1]
	var node := MonsterArt.stand_defs(root, defs, _at(cell), 1.95, offs)
	var g := {"c": c, "cell": cell, "node": node, "state": state, "last_seen": last_seen,
		"timer": randf_range(0.6, 1.4), "heading": Game.my_random(0, 3), "moves": 0, "linger": 0, "told": false}
	groups.append(g)
	return g


func _at(cell: Vector2i) -> Vector3:
	return Vector3(cell.x * DungeonView.CELL, 0, cell.y * DungeonView.CELL)


func _step_time(g: Dictionary) -> float:
	var sp := 1
	for gr in g.c.groups:
		sp = maxi(sp, int(gr.def.get("speed", 1)))
	return STEP.get(clampi(sp, 1, 3), 1.25) * (AMBLE if g.state == "wander" else 1.0)


## A square a group may walk on: open passage with nothing in it (no chests, notes, placed groups,
## ladders, camps), and no other group.
func _free(cell: Vector2i) -> bool:
	if not area.is_open(cell) or not area.thing_at(cell).is_empty():
		return false
	for g in groups:
		if g.cell == cell:
			return false
	return true


## The party's square counts as walkable for a group coming for it, unless it is a camp.
func _walkable_to(cell: Vector2i, target: Vector2i) -> bool:
	if cell == target:
		return area.thing_at(cell).get("kind", "") != "camp" and area.is_open(cell)
	return _free(cell)


func _tick(g: Dictionary) -> void:
	g.timer = _step_time(g)
	var sees := _sees(g.cell, area.pos)
	if sees:
		if g.state != "chase":
			noticed.emit(g.c, party_sees(g.cell))
		g.state = "chase"
		g.last_seen = area.pos
		g.moves = 0
	elif g.state == "chase":
		g.state = "search"   # lost sight: go to where the party was
	var next: Vector2i = g.cell
	match g.state:
		"chase", "search":
			next = _toward(g.cell, g.last_seen)
			if g.state == "search" and (next == g.cell or g.cell == g.last_seen):
				g.state = "wander"
				g.linger = LINGER
				next = _amble(g)
		_:
			next = _amble(g)
			g.moves += 1
			if g.linger > 0:
				g.linger -= 1
			if g.moves > BORED and not party_sees(g.cell):
				_remove(g)   # it has lost interest, and goes back to wherever it came from
				return
	if next == g.cell:
		return
	g.cell = next
	var tw: Tween = g.node.create_tween()
	tw.tween_property(g.node, "position", _at(next), minf(0.55, g.timer * 0.7)).set_trans(Tween.TRANS_SINE)
	if next == area.pos:
		_remove(g)
		contact.emit(g.c)
	elif g.state == "wander" and _sees(g.cell, area.pos):
		g.timer = minf(g.timer, 0.3)   # it has just come round the corner: it sees you at once


## A step on along the passage, keeping on the way it was going; at a turning, any way but back.
func _amble(g: Dictionary) -> Vector2i:
	var ways := []
	for d in 4:
		if _free(g.cell + Game.DIR_VEC[d]):
			ways.append(d)
	if ways.is_empty():
		return g.cell
	var back: int = (g.heading + 2) % 4
	var onward := ways.filter(func(d): return d != back)
	if onward.is_empty():
		onward = ways   # a dead end: turn round
	var d: int = g.heading if g.heading in onward and Game.my_random(1, 100) <= 70 else onward[Game.my_random(0, onward.size() - 1)]
	g.heading = d
	return g.cell + Game.DIR_VEC[d]


## The first step of a shortest way from `from` to `to` (to itself if there is none).
func _toward(from: Vector2i, to: Vector2i) -> Vector2i:
	if from == to:
		return from
	var prev := {from: from}
	var queue := [from]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		if c == to:
			break
		for d in 4:
			var n: Vector2i = c + Game.DIR_VEC[d]
			if prev.has(n) or not _walkable_to(n, to) or (n - from).length() > 16:
				continue
			prev[n] = c
			queue.append(n)
	if not prev.has(to):
		return from
	var c2: Vector2i = to
	while prev[c2] != from:
		c2 = prev[c2]
	return c2


## Squares reachable from `from` by open passage, with their distance in steps.
func _distances(from: Vector2i, limit: int) -> Dictionary:
	var dist := {from: 0}
	var queue := [from]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		if dist[c] >= limit:
			continue
		for d in 4:
			var n: Vector2i = c + Game.DIR_VEC[d]
			if not dist.has(n) and area.is_open(n):
				dist[n] = dist[c] + 1
				queue.append(n)
	return dist


## Whether the line between two squares' centres runs only over open squares.
func _clear(a: Vector2i, b: Vector2i) -> bool:
	var d := Vector2(b - a)
	var n := int(ceil(d.length() * 4.0))
	for i in range(1, n):
		var p := Vector2(a) + d * (float(i) / n)
		var cell := Vector2i(roundi(p.x), roundi(p.y))
		if cell != a and cell != b and not area.is_open(cell):
			return false
	return true


## Whether a group at `from` can see the party at `to` (it looks every way).
func _sees(from: Vector2i, to: Vector2i) -> bool:
	return Vector2(to - from).length() <= SIGHT - stealth and _clear(from, to)


## Whether the party can see a square: inside the view's cone, near enough, nothing in between.
func party_sees(cell: Vector2i) -> bool:
	var d := Vector2(cell - area.pos)
	var f := d.dot(Vector2(Game.DIR_VEC[area.facing]))
	var r := d.dot(Vector2(Game.DIR_VEC[(area.facing + 1) % 4]))
	return f > 0.0 and absf(r) <= f * CONE + 0.5 and d.length() <= VIEW and _clear(area.pos, cell)


## The party has stepped: walking into a group starts the fight. Returns its Combat, or null.
func party_moved() -> Combat:
	for g in groups:
		if g.cell == area.pos:
			_remove(g)
			return g.c
	return null


## The groups the party can see, nearest first.
func in_view() -> Array:
	var out := groups.filter(func(g): return party_sees(g.cell))
	out.sort_custom(func(a, b): return (a.cell - area.pos).length() < (b.cell - area.pos).length())
	return out


## Groups near but out of the view: [{"side": "left"/"right"/"behind"/"ahead", "dir": Vector2 (on
## the map, north up), "strength": 0..1, "hunting": bool}].
func cues() -> Array:
	var out := []
	for g in groups:
		if party_sees(g.cell):
			continue
		var d := Vector2(g.cell - area.pos)
		var dist := d.length()
		if dist > CUE_RANGE or dist == 0.0:
			continue
		var f := d.dot(Vector2(Game.DIR_VEC[area.facing]))
		var r := d.dot(Vector2(Game.DIR_VEC[(area.facing + 1) % 4]))
		var side := "ahead"
		if f < 0.0 and absf(r) <= -f:
			side = "behind"
		elif absf(r) > absf(f) or f <= 0.0:
			side = "right" if r > 0.0 else "left"
		out.append({"side": side, "dir": d / dist, "strength": clampf(1.15 - dist / CUE_RANGE, 0.15, 1.0),
			"hunting": g.state != "wander"})
	return out


func _remove(g: Dictionary) -> void:
	groups.erase(g)
	if is_instance_valid(g.node):
		g.node.queue_free()


func clear() -> void:
	for g in groups.duplicate():
		_remove(g)


## Keep the groups for when this screen opens again (`restore`), under `key` (site and level).
func keep(key: String) -> void:
	kept[key] = groups.map(func(g): return {"c": g.c, "cell": g.cell, "state": g.state, "last_seen": g.last_seen})


func restore(key: String) -> void:
	for k in kept.get(key, []):
		if _free(k.cell) and k.cell != area.pos:
			_add(k.c, k.cell, k.state, k.last_seen)
	kept.erase(key)


## How much harder a party is to spot: 2 squares if at least half of it is Nisk.
static func stealth_of(party: Array) -> int:
	var nisk := party.filter(func(c): return Game.RACES[c.race] == "Nisk").size()
	return 2 if nisk > 0 and nisk * 2 >= party.size() else 0
