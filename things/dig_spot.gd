class_name DigSpot extends Thing
## A mound of disturbed earth hiding a treasure chest. Dig it up and another appears somewhere else in the world.
var kind: String
var spec: Dictionary
var _mound: Node3D
var _hole: Node3D
var _chest: ChestBox

func _init(k := "digging") -> void:
	kind = k
	spec = Life.NODES[k]
	dot = Color(spec.get("dot", "#ffe9b0"))
	dot_range = 22
func label() -> String: return Life.prompt(kind, rich)
func label_height() -> float: return 1.3
func interact() -> void: if Life.allowed(kind): Game.player.gather(self, kind)

func _ready() -> void:
	var earth := "redsand" if spec.need >= 10 else "soil"
	var b := Shapes.Batch.new().add(earth, Shapes.blob(0.85, 0.28, 1), 0, 0.02, 0).add(earth, Shapes.blob(0.3, 0.6, 0), 0.5, 0.1, 0.35, 1).add(earth, Shapes.blob(0.24, 0.7, 0), -0.55, 0.1, 0.2, 2)
	# two crossed sticks mark the spot
	b.add("planks", Shapes.box(0.11, 0.95, 0.11), -0.34, 0.12, 0, 0, 0, -0.75).add("planks", Shapes.box(0.11, 0.95, 0.11), 0.34, 0.12, 0.05, 0, 0, 0.75)
	# A binding and a short pennant keep the X visible among the flowers.
	b.add("darkwood", Shapes.box(0.23, 0.13, 0.21), 0, 0.42, 0.03)
	b.add("flag", Shapes.box(0.31, 0.13, 0.09), 0.4, 0.71, 0.01)
	b.add("flag", Shapes.box(0.12, 0.08, 0.09), 0.51, 0.65, 0.01)
	if spec.need >= 10: # desert spots are marked by a half-buried urn
		b.add("gold", Shapes.cyl(0.2, 0.3, 0.34, 8), 0.62, 0.02, -0.2, 0, 0.5).add("gold", Shapes.cyl(0.26, 0.17, 0.2, 8), 0.62, 0.3, -0.06, 0, 0.5)
	_mound = MeshInstance3D.new()
	_mound.mesh = b.mesh({"flag": Shapes.tinted("plaster", Color(spec.get("tint", "#d2483f")))})
	add_child(_mound)
	var h := Shapes.Batch.new()
	for i in 9: h.add(earth, Shapes.blob(0.28, 0.6, 0), cos(i * 0.7) * 0.95, 0.05, sin(i * 0.7) * 0.8, i)
	h.add(earth, Shapes.blob(0.9, 0.06, 1), 0, 0.03, 0)
	_hole = h.node()
	add_child(_hole)
	reset()

## Moves to a fresh random place, away from town, other dig spots and the player. In a party the host picks it.
func reset() -> void:
	if Net.guest(): return
	for n in 60:
		var q: Variant = Game.world.free_spot(0, 0, 152, 0.45, 1.0, 2.6)
		if q == null or Vector2(q.x - WorldMap.TOWN.x, q.z - WorldMap.TOWN.z).length() < WorldMap.TOWN.r or WorldMap.near_cave(q.x, q.z): continue
		if Game.player and Net.anyone_near(q, 25): continue
		if Game.things.any(func(t): return t != self and Combat.flat_dist(t.global_position, q) < (13.0 if t is DigSpot else 3.0)): continue
		var better := randf() < Life.rich(Game.p.life.digging.lv if Game.p else 1)
		settle(q, better)
		Net.moved(key, q, better)
		return
	settle(position)
	Net.moved(key, position, false)
## Here, and ready to dig.
func settle(at: Vector3, better := false) -> void:
	position = at
	enrich(better)
	if _chest: _chest.queue_free()
	_chest = null
	_hole.visible = false
	_mound.visible = true
	_mound.scale = Vector3.ONE
	ready_to_use = true

var _shine: Node3D
func enrich(on: bool) -> void:
	rich = on
	if on and not _shine:
		_shine = GatherNode.shine(1.25, 0.8)
		add_child(_shine)
	if _shine: _shine.visible = on

func nudge() -> void:
	_mound.scale = _mound.scale * Vector3(0.93, 0.72, 0.93)
	_hole.visible = true

func finish() -> void:
	reward()
	var sec := randf_range(Life.DIG_RESPAWN[0], Life.DIG_RESPAWN[1])
	Net.took(key, sec, Game.player.global_position)
	use_up(sec, Game.player.global_position)
	if randf() < Life.wakes: Net.rouse(kind, Game.player.global_position.lerp(global_position, 0.5))
func use_up(sec: float, _from: Vector3, _better := false) -> void:
	ready_to_use = false
	if _shine: _shine.visible = false
	back_at = Game.time + sec
	_mound.visible = false
	_hole.visible = true
	var until := back_at
	Game.after(sec, func(): if back_at == until and not ready_to_use: reset())
func reward() -> void:
	var lv: int = Game.p.life.digging.lv
	var times := Life.RICH if rich else 1
	Hero.gain_life("digging", spec.exp * times)
	Game.pop(Game.player.global_position + Vector3.UP * 2.1, "+%d Digging" % (spec.exp * times), Color("#a9ecc0"), 0.8)
	Sfx.play("thud")
	_chest = ChestBox.new()
	_chest.position.y = -0.9
	_chest.rotation.y = Combat.angle_to(global_position, Game.player.global_position)
	add_child(_chest)
	Game.fx.burst(global_position + Vector3.UP * 0.3, spec.chips, 26, {"speed": 3.0, "up": 6.0, "size": 0.18})
	var t := _chest.create_tween()
	t.tween_property(_chest, "position:y", 0.05, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.2)
	t.tween_callback(func(): _open(lv, times))
	t.tween_interval(7)
	t.tween_property(_chest, "scale", Vector3.ONE * 0.01, 0.4)

func _open(lv: int, times := 1) -> void:
	_chest.swing_open()
	Sfx.play("chest")
	var at := global_position + Vector3.UP * 0.7
	Game.fx.burst(at, ["#ffe08a", "#ffffff"], 24, {"up": 6.0})
	Loot.drop_coins(roundi(randi_range(spec.coins[0], spec.coins[1]) * times * (1 + (lv - 1) * 0.05) * (1 + Game.stats.coin / 100.0)), at)
	Gems.find(Gems.DIG, at)
	for i in (2 if times == 1 else 4) + Life.harvest(lv, spec.need, Devotion.perk("double:digging")) - 1:
		var g := pick(kind)
		Loot.drop(g[0], g[1], at)
		var better := maxi(int(times > 1 and i == 0), Life.grade(lv, spec.need, 4.0 if times > 1 else 1.0))
		if better and g[0] in Items.RAW: Loot.drop(g[0], 1, at, false, better)

## One weighted pick from the spot's loot table: [item, amount]
static func pick(k := "digging") -> Array:
	var from: Array = Life.NODES[k].loot
	var total := 0.0
	for l in from: total += l[1]
	var r := randf() * total
	for l in from:
		r -= l[1]
		if r <= 0: return [l[0], randi_range(l[2], l[3])]
	return [from[0][0], from[0][2]]
