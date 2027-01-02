class_name Climbing
## What the pyramid's course is made of. Like traps, the moving parts run on the Delve's clock, and each computer only watches its
## own player. Treasures are everyone's own: taking one doesn't empty it for your friends.

static func slab(b: Shapes.Batch, hx: float, hz: float, deep: float) -> void:
	b.add("sandstone", Shapes.box(hx * 2, 0.5, hz * 2), 0, -0.5).add("gold", Shapes.box(hx * 2 + 0.08, 0.12, hz * 2 + 0.08), 0, -0.26)
	b.add("turquoise", Shapes.box(hx * 0.9, 0.03, hz * 0.9), 0, -0.012, 0, PI / 4)
	if deep > 0.6: b.add("tombwall", Shapes.cyl(minf(hx, hz) * 0.95, minf(hx, hz) * 0.72, deep - 0.5, 8), 0, -deep)

## A pillar to jump to. {x, z, y, hx, hz}
class Stone extends Gadget:
	func _build() -> void:
		var b := Shapes.Batch.new()
		Climbing.slab(b, spec.hx, spec.hz, spec.y - WorldMap.height(spec.x, spec.z) + 0.4)
		body.add_child(_model(b))
		Game.world.block(position.x, position.z, spec.hx, spec.hz, spec.y - 0.55, spec.y)
		var foot := WorldMap.height(position.x, position.z) - 0.4
		if spec.y - foot > 1.0: Game.world.pillar(position.x, position.z, minf(spec.hx, spec.hz) * 0.86, foot, spec.y - 0.5)

## A glowing plate at the bottom of a pit. Stand on it and it throws you up to the edge. {x, z, to: [x, z]}
class Sunplate extends Gadget:
	const HALF := 1.25
	const TIME := 1.0
	var _up := -1.0     ## how far along the throw you are, in seconds
	var _from: Vector3
	var _to: Vector3
	func _build() -> void:
		_to = Vector3(spec.to[0], WorldMap.height(spec.to[0], spec.to[1]) + 0.12, spec.to[1])
		var b := Shapes.Batch.new()
		b.add("sandstone", Shapes.cyl(HALF + 0.25, HALF + 0.1, 0.16, 16), 0, -0.04).add("gold", Shapes.cyl(HALF, HALF, 0.06, 16), 0, 0.11)
		for i in 8: b.add("turquoise", Shapes.box(0.2, 0.03, 0.5), cos(i * TAU / 8) * 0.8, 0.165, sin(i * TAU / 8) * 0.8, PI / 2 - i * TAU / 8)
		body.add_child(_model(b))
		add_child(GatherNode.shine(HALF, 2.6))
		var beam := _model(Shapes.Batch.new().add("amber", Shapes.cyl(HALF * 0.8, HALF * 0.55, _to.y - position.y + 0.6, 12)), {"amber": Fx.flat(Color(1.0, 0.85, 0.4, 0.2))})
		beam.position.y = 0.1
		add_child(beam)
		var l := OmniLight3D.new()
		l.light_color = Color("#ffd070")
		l.omni_range = 9
		l.light_energy = 2.2
		l.position.y = 1.6
		add_child(l)
	func _physics_process(delta: float) -> void:
		var p := Game.player
		if not p: return
		if _up < 0:
			if p.dead > 0 or not p.is_on_floor() or absf(p.global_position.y - position.y) > 0.6 or Combat.flat_dist(p.global_position, position) > HALF: return
			_up = 0.0
			_from = p.global_position
			Sfx.play("jump", 0.0, 0.7)
			Sfx.play("bolt", -8, 1.3)
			Game.fx.burst(position + Vector3.UP * 0.2, ["#ffe08a", "#ffffff", "#ffb84a"], 22, {"up": 7.0, "speed": 2.5, "life": 0.7})
		_up += delta
		var k := minf(1.0, _up / TIME)
		if p.dead > 0: # no throwing the fallen about
			_up = -1.0
			return
		var at := _from.lerp(_to, smoothstep(0.45, 1.0, k))
		at.y = lerpf(_from.y, _to.y + 1.1, sin(minf(k / 0.7, 1.0) * PI / 2)) if k < 0.7 else lerpf(_to.y + 1.1, _to.y, pow((k - 0.7) / 0.3, 2.0))
		p.global_position = at
		p.velocity = Vector3.ZERO
		if k >= 1.0: _up = -1.0

## Broken pillars up the side of a pit, each an easy jump above the last. {at: [[x, z], ...], from, to}. The last is level with the edge.
class Steps extends Gadget:
	const HALF := 0.8
	const LAST := 1.15
	static func top(s: Dictionary, i: int) -> float: return lerpf(s.from, s.to, (i + 1.0) / s.at.size())
	func _build() -> void:
		var b := Shapes.Batch.new()
		for i in spec.at.size():
			var q: Array = spec.at[i]
			var y := Steps.top(spec, i)
			var foot := WorldMap.height(q[0], q[1]) - 0.6
			var half := LAST if i == spec.at.size() - 1 else HALF
			if _tomb():
				b.add("tombwall", Shapes.box(half * 1.8, y - foot - 0.3, half * 1.8), q[0], foot, q[1]).add("sandstone", Shapes.box(half * 2, 0.34, half * 2), q[0], y - 0.34, q[1]).add("gold", Shapes.box(half * 2 + 0.06, 0.1, half * 2 + 0.06), q[0], y - 0.24, q[1])
			else:
				b.add("caverock", Shapes.cyl(half * 1.25, half * 1.1, y - foot - 0.2, 7), q[0], foot, q[1], i * 1.3).add("rock", Shapes.box(half * 2, 0.3, half * 2), q[0], y - 0.3, q[1]).add("planks", Shapes.box(half * 1.5, 0.05, half * 1.5), q[0], y - 0.04, q[1], i * 0.4)
			Game.world.block(q[0], q[1], half, half, foot, y)
		body.add_child(_model(b))

## A slab that glides from one spot to another and back. {from, to, every, y, half}
class Drift extends Gadget:
	var _raft := AnimatableBody3D.new()
	func _build() -> void:
		_raft.collision_layer = World.PROPS
		_raft.sync_to_physics = false
		_raft.top_level = true
		_raft.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
		var c := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = Vector3(spec.half * 2, 0.5, spec.half * 2)
		c.shape = s
		c.position.y = -0.25
		_raft.add_child(c)
		var b := Shapes.Batch.new()
		if _leafy(): # a fallen leaf the size of a boat
			b.add("meadow", Shapes.cyl(spec.half * 1.0, spec.half * 1.12, 0.1, 10), 0, -0.1).add("leaf", Shapes.cyl(spec.half * 0.7, spec.half * 1.1, 0.22, 10), 0, -0.32).add("moss", Shapes.box(0.1, 0.05, spec.half * 2.2), 0, 0)
			for i in 6: b.add("moss", Shapes.box(0.06, 0.04, spec.half), cos(i / 3 * PI) * 0.45, 0, -0.9 + (i % 3) * 0.8, cos(i / 3 * PI) * 0.9)
			b.add("moss", Shapes.cyl(0.05, 0.09, 1.2, 5), 0, -0.2, spec.half + 0.5, 0, 1.1)
		else:
			Climbing.slab(b, spec.half, spec.half, 0.5)
			b.add("ember", Shapes.cyl(0.5, 0.05, 0.9, 7), 0, -1.35, 0)
		_raft.add_child(_model(b))
		add_child(_raft)
		_raft.global_position = spot(0.0)
		_raft.reset_physics_interpolation()
	func spot(t: float) -> Vector3:
		var k := 0.5 - 0.5 * cos((t + spec.get("lead", 0.0)) * TAU / spec.every)
		return Vector3(lerpf(spec.from[0], spec.to[0], k), spec.y, lerpf(spec.from[1], spec.to[1], k))
	func _physics_process(_d: float) -> void: _raft.global_position = spot(delve.clock)

## Holds your weight for a moment, then drops. Comes back by itself. {x, z, y}
class Crumble extends Gadget:
	const HALF := 1.1
	var _shape: CollisionShape3D
	var _t := 0.0
	var _state := ""
	func _build() -> void:
		var b := Shapes.Batch.new()
		if _leafy():
			for i in 5: b.add("bark" if i % 2 else "deepwood", Shapes.box(HALF * 0.38, 0.28, HALF * 2 - 0.16 * (i % 3)), (i - 2) * HALF * 0.4, -0.3)
			Jade.strut(b, "giantbark", Vector3(-position.x, 0, -position.z).normalized() * (Vector2(position.x, position.z).length() - 2.8) + Vector3.DOWN * 2.2, Vector3.DOWN * 0.3, 0.34, 0.12, 6)
		else: b.add("ruin", Shapes.box(HALF * 2, 0.34, HALF * 2), 0, -0.34)
		for i in 5: b.add("rock", Shapes.blob(0.24, 0.7, 0), cos(i * 1.3) * 0.7, -0.42, sin(i * 1.3) * 0.7)
		for i in 3: b.add("deepwood", Shapes.box(1.5 - i * 0.3, 0.02, 0.06), -0.2 + i * 0.3, -0.005, -0.5 + i * 0.5, 0.5 + i * 1.1)
		body.add_child(_model(b))
		_shape = Game.world.block(position.x, position.z, HALF, HALF, spec.y - 0.4, spec.y)
	func _physics_process(delta: float) -> void:
		var p := Game.player
		if not p: return
		_t += delta
		match _state:
			"":
				if p.is_on_floor() and absf(p.global_position.x - position.x) < HALF + 0.2 and absf(p.global_position.z - position.z) < HALF + 0.2 and absf(p.global_position.y - spec.y) < 0.3:
					_state = "shaking"
					_t = 0.0
					Sfx.play("creak")
			"shaking":
				body.position = Vector3(sin(_t * 60) * 0.05, 0, cos(_t * 47) * 0.05)
				if randf() < 0.3: Game.fx.burst(position + Vector3(randf_range(-1, 1), -0.4, randf_range(-1, 1)), ["#a9927c"], 1, {"grav": 12.0, "speed": 0.3, "up": 0.1, "life": 0.7, "size": 0.12})
				if _t > 0.75:
					_state = "gone"
					_t = 0.0
					_shape.disabled = true
					Sfx.play("mine")
					Game.fx.burst(position, ["#a9927c", "#d8c2a0", "#7a6858"], 16, {"grav": 14.0, "speed": 2.0, "up": 1.5, "size": 0.2})
			"gone":
				body.position.y = -12.0 * _t * _t
				body.visible = _t < 0.9
				if _t > 2.8 and Vector2(p.global_position.x - position.x, p.global_position.z - position.z).length() > 1.7 or _t > 6.0:
					_state = ""
					body.position = Vector3.ZERO
					body.visible = true
					_shape.disabled = false

## An axe the size of a door, swinging across the way. "turn" is which way it swings. {x, z, turn, every, lead, y}
class Blade extends Gadget:
	const LONG := 5.2
	var _arm := Node3D.new()
	func _build() -> void:
		var b := Shapes.Batch.new()
		b.add("moss" if _leafy() else "metal", Shapes.cyl(0.08, 0.08, LONG - 0.9, 6), 0, -LONG + 0.9)
		if _leafy(): # a log on a vine
			b.add("bark", Shapes.cyl(0.62, 0.58, 2.3, 9), 0, -LONG + 0.75, -1.15, 0, PI / 2).add("heartwood", Shapes.cyl(0.5, 0.5, 2.36, 9), 0, -LONG + 0.75, -1.18, 0, PI / 2)
		else: b.add("metal", Shapes.cyl(1.15, 1.15, 0.14, 16), 0, -LONG + 0.75, -0.07, 0, PI / 2).add("gold", Shapes.cyl(0.45, 0.45, 0.22, 12), 0, -LONG + 0.75, -0.11, 0, PI / 2)
		_arm.add_child(_model(b))
		_arm.position.y = LONG + 0.35
		body.add_child(_arm)
		var h := Shapes.Batch.new()
		if _leafy():
			Jade.strut(h, "giantbark", Vector3(-1.5, LONG + 0.6, 0), Vector3(1.5, LONG + 0.4, 0), 0.34, 0.26, 7)
			for s in [-1, 1]: h.add("leaf", Shapes.blob(1.0, 0.6, 1), s * 1.7, LONG + 0.6, 0)
			body.add_child(_model(h))
			return
		h.add("sandstone", Shapes.box(1.2, 0.5, 0.9), 0, LONG + 0.2).add("gold", Shapes.cyl(0.3, 0.3, 1.1, 10), 0, LONG + 0.35, -0.55, 0, PI / 2)
		for s in [-1, 1]: h.add("darkwood", Shapes.box(0.3, 4.0, 0.3), s * 0.5, LONG + 0.6)
		body.add_child(_model(h))
	func lean(t: float) -> float: return 1.05 * sin((t + spec.get("lead", 0.0)) * TAU / spec.every)
	func _physics_process(_d: float) -> void:
		var p := Game.player
		if not p: return
		var a := lean(delve.clock)
		_arm.rotation.z = a
		var edge := to_global(Vector3(sin(a) * (LONG - 0.75), LONG + 0.35 - cos(a) * (LONG - 0.75), 0))
		var near := Combat.flat_dist(p.global_position, position)
		if absf(a) < 0.12 and near < 18 and Engine.get_physics_frames() % 8 == 0: Sfx.play("swing", -near * 0.6 - 4)
		if p.dead > 0 or p.invuln > 0 or near > 8: return
		if edge.distance_to(p.global_position + Vector3.UP * 0.8) < 1.35 and Delve.sting(0.36, edge):
			p.shove(atan2(basis.x.x, basis.x.z) + (0.0 if cos((delve.clock + spec.get("lead", 0.0)) * TAU / spec.every) > 0 else PI), 11.0)

## A small chest along the way. Yours alone, once a run. {id, x, z, y}
class Cache extends Gadget:
	var _box := ChestBox.new()
	func _build() -> void:
		reach = 2.0
		dot = Color("#ffd25a")
		pin = "chest"
		ready_to_use = true
		_box.scale = Vector3.ONE * 0.8
		body.add_child(_box)
		_box.set_open(false)
		var y: float = spec.get("y", position.y)
		Game.world.block(position.x, position.z, 0.4, 0.3, y, y + 0.65)
	func label() -> String: return "Open treasure"
	func label_height() -> float: return 1.4
	func interact() -> void:
		if delve.found.has(id): return
		delve.found[id] = true
		ready_to_use = false
		_box.swing_open()
		Sfx.play("chest")
		var at := global_position + Vector3.UP * 0.8
		Game.fx.burst(at, ["#ffe08a", "#ffffff"], 20, {"up": 6.0})
		var got := Spoils.cache(Game.p.life.agility.lv)
		Loot.drop_coins(got.coins, at)
		for q in got.loot: Loot.drop(q[0], q[1], at, true)
		Game.toast.emit("Treasure %d of %d" % [delve.found.size(), delve.info.CACHES])

## The vault at the top. Opening it finishes the run, for you. {x, z, turn}
class Prize extends Gadget:
	var _lid: Node3D
	var _glow := OmniLight3D.new()
	func _build() -> void:
		reach = 3.2
		dot = Color("#ffd25a")
		dot_size = 2
		pin = "chest"
		ready_to_use = true
		var b := Shapes.Batch.new()
		b.add("paving", Shapes.box(4.4, 0.3, 3.4), 0, -0.1).add("gold", Shapes.box(2.8, 1.2, 1.7), 0, 0.2).add("turquoise", Shapes.box(2.84, 0.24, 1.74), 0, 0.7)
		for x in [-1.1, 0, 1.1]: b.add("sandstone", Shapes.box(0.24, 1.24, 1.8), x, 0.2)
		for i in 9: b.add("gold", Shapes.blob(0.34 + 0.1 * (i % 3), 0.5, 1), -2.0 + i * 0.5, 0.2, 1.3 + 0.25 * sin(i * 2.0))
		body.add_child(_model(b))
		var l := Shapes.Batch.new()
		l.add("gold", Shapes.box(2.9, 0.4, 1.8), 0, 0, 0.9).add("turquoise", Shapes.cyl(0.5, 0.5, 0.3, 14), 0, 0.3, 0.9).add("gold", Shapes.blob(0.35, 1, 1), 0, 0.6, 0.9)
		_lid = Node3D.new()
		_lid.position = Vector3(0, 1.4, -0.9)
		_lid.add_child(_model(l))
		body.add_child(_lid)
		_glow.light_color = Color("#ffd98a")
		_glow.omni_range = 11
		_glow.position.y = 2.8
		add_child(_glow)
		Game.world.block(position.x, position.z, 1.4, 0.9, position.y, position.y + 1.6, rotation.y)
	func label() -> String: return "Open the vault"
	func interact() -> void:
		if delve.claimed: return
		delve.claimed = true
		ready_to_use = false
		create_tween().tween_property(_lid, "rotation:x", -1.8, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Sfx.play("chest")
		Game.fx.burst(global_position + Vector3.UP * 1.4, ["#ffe08a", "#ffffff", "#4fe0d0"], 60, {"up": 9.0, "speed": 5.0, "life": 1.0})
		delve.flags["done"] = {"time": delve.clock} # only here: your friends still have climbing to do
		var got := Spoils.vault(delve)
		Game.after(0.7, func():
			Sfx.play("rare")
			Game.haul_opened.emit(got))
	func _process(_d: float) -> void: if delve: _glow.light_energy = 2.0 + sin(Game.time * 3) * 0.3
