class_name DigSpot extends Thing
## A mound of disturbed earth hiding a treasure chest. Dig it up and another appears somewhere else in the world.
var _mound: Node3D
var _hole: Node3D
var _chest: ChestBox

func _init() -> void:
	dot = Color("#ffe9b0")
	dot_range = 22
func label() -> String: return "Dig: Disturbed Earth"
func label_height() -> float: return 1.3
func interact() -> void: Game.player.gather(self, "digging")

func _ready() -> void:
	var b := Shapes.Batch.new().add("soil", Shapes.blob(0.85, 0.28, 1), 0, 0.02, 0).add("soil", Shapes.blob(0.3, 0.6, 0), 0.5, 0.1, 0.35, 1).add("soil", Shapes.blob(0.24, 0.7, 0), -0.55, 0.1, 0.2, 2)
	# two crossed sticks mark the spot
	b.add("planks", Shapes.box(0.11, 0.95, 0.11), -0.34, 0.12, 0, 0, 0, -0.75).add("planks", Shapes.box(0.11, 0.95, 0.11), 0.34, 0.12, 0.05, 0, 0, 0.75)
	# A binding and a short pennant keep the X visible among the flowers.
	b.add("darkwood", Shapes.box(0.23, 0.13, 0.21), 0, 0.42, 0.03)
	b.add("roof", Shapes.box(0.31, 0.13, 0.09), 0.4, 0.71, 0.01)
	b.add("roof", Shapes.box(0.12, 0.08, 0.09), 0.51, 0.65, 0.01)
	_mound = b.node()
	add_child(_mound)
	var h := Shapes.Batch.new()
	for i in 9: h.add("soil", Shapes.blob(0.28, 0.6, 0), cos(i * 0.7) * 0.95, 0.05, sin(i * 0.7) * 0.8, i)
	h.add("soil", Shapes.blob(0.9, 0.06, 1), 0, 0.03, 0)
	_hole = h.node()
	add_child(_hole)
	reset()

## Moves to a fresh random place, away from town, other dig spots and the player.
func reset() -> void:
	if _chest: _chest.queue_free()
	_chest = null
	_hole.visible = false
	_mound.visible = true
	_mound.scale = Vector3.ONE
	ready_to_use = true
	for n in 60:
		var q: Variant = Game.world.free_spot(0, 0, 152, 0.45, 1.0, 2.6)
		if q == null or Vector2(q.x, q.z).length() < 27 or WorldMap.near_cave(q.x, q.z): continue
		if Game.player and Combat.flat_dist(q, Game.player.global_position) < 25: continue
		if Game.things.any(func(t): return t != self and Combat.flat_dist(t.global_position, q) < (20.0 if t is DigSpot else 3.0)): continue
		position = q
		return

func nudge() -> void:
	_mound.scale = _mound.scale * Vector3(0.93, 0.72, 0.93)
	_hole.visible = true

func finish() -> void:
	ready_to_use = false
	_mound.visible = false
	_hole.visible = true
	var lv: int = Game.p.life.digging.lv
	Hero.gain_life("digging", Life.ALL.digging.exp)
	Game.pop(Game.player.global_position + Vector3.UP * 2.1, "+%d Digging" % Life.ALL.digging.exp, Color("#a9ecc0"), 0.8)
	Sfx.play("thud")
	_chest = ChestBox.new()
	_chest.position.y = -0.9
	_chest.rotation.y = Combat.angle_to(global_position, Game.player.global_position)
	add_child(_chest)
	Game.fx.burst(global_position + Vector3.UP * 0.3, Life.ALL.digging.chips, 26, {"speed": 3.0, "up": 6.0, "size": 0.18})
	var t := _chest.create_tween()
	t.tween_property(_chest, "position:y", 0.05, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.2)
	t.tween_callback(func(): _open(lv))
	t.tween_interval(7)
	t.tween_property(_chest, "scale", Vector3.ONE * 0.01, 0.4)
	Game.after(randf_range(Life.DIG_RESPAWN[0], Life.DIG_RESPAWN[1]), reset)

func _open(lv: int) -> void:
	_chest.swing_open()
	Sfx.play("chest")
	var at := global_position + Vector3.UP * 0.7
	Game.fx.burst(at, ["#ffe08a", "#ffffff"], 24, {"up": 6.0})
	Loot.drop_coins(roundi(randi_range(Life.DIG_COINS[0], Life.DIG_COINS[1]) * (1 + (lv - 1) * 0.05) * (1 + Game.stats.coin / 100.0)), at)
	for i in 2 + int(randf() < Life.double(lv)):
		var g := pick()
		Loot.drop(g[0], g[1], at)

## One weighted pick from Life.DIG_LOOT: [item, amount]
static func pick() -> Array:
	var total := 0.0
	for l in Life.DIG_LOOT: total += l[1]
	var r := randf() * total
	for l in Life.DIG_LOOT:
		r -= l[1]
		if r <= 0: return [l[0], randi_range(l[2], l[3])]
	return ["copper_ore", 2]
