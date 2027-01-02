class_name Traps
## Things in a dungeon that hurt. They run on the Delve's clock, so every computer sees the same one at the same moment and
## only has to check its own player. The host also checks the monsters, because traps don't take sides.

## Where a trap is in its round: seconds since it last went off. "beat" is [seconds per round, seconds it stays on, head start].
static func phase(beat: Array) -> float: return fposmod(Game.delve.clock + beat[2], beat[0])

## Out of the floor and, where the strip runs into the walls of a tunnel, out of those too.
class Spikes extends Gadget:
	const WALL := 0.75 ## ground this far above the middle of the strip is wall
	var _sides := []   ## [mesh, which way it stabs]
	var _rack: MeshInstance3D
	var _y := -1.0
	func _build() -> void:
		var b := Shapes.Batch.new()
		var base := Shapes.Batch.new()
		var nx := int(spec.hx * 2 / 0.6)
		var nz := int(spec.hz * 2 / 0.6)
		for i in nx: for j in nz:
			var x: float = -spec.hx + 0.3 + i * 0.6
			var z: float = -spec.hz + 0.3 + j * 0.6
			var y := _rise(x, z)
			var mid := _rise(x, 0.0) if spec.hz > spec.hx else _rise(0.0, z)
			if y > mid + WALL: continue
			b.add("metal", Shapes.cyl(0.11, 0.0, 1.05, 4), x, y, z, 0.6)
			base.add("darkwood", Shapes.box(0.34, 0.06, 0.34), x, y + 0.01, z)
		_rack = _model(b)
		body.add_child(_rack)
		for s in [-1, 1]: _wall(s, base)
		body.add_child(_model(base))
	func _rise(x: float, z: float) -> float: return WorldMap.height(position.x + x, position.z + z) - position.y
	## Two rows of spikes in one wall, pointing into the tunnel.
	func _wall(s: int, base: Shapes.Batch) -> void:
		var long: bool = spec.hz > spec.hx ## the strip crosses a tunnel that runs along x
		var half: float = spec.hz if long else spec.hx
		var b := Shapes.Batch.new()
		var found := false
		for i in int((spec.hx if long else spec.hz) * 2 / 0.6):
			var along: float = -(spec.hx if long else spec.hz) + 0.3 + i * 0.6
			var mid := _rise(along, 0.0) if long else _rise(0.0, along)
			for high in [0.55, 1.25]:
				var out := 0.5
				while out < half + 1.2 and (_rise(along, s * out) if long else _rise(s * out, along)) < mid + high: out += 0.05
				if out > half + 0.6: continue
				found = true
				var x := along if long else s * out
				var z := s * out if long else along
				b.add("metal", Shapes.cyl(0.11, 0.0, 1.05, 4), x, mid + high, z, 0.0, -s * PI / 2 if long else 0.0, 0.0 if long else s * PI / 2)
				base.add("darkwood", Shapes.box(0.34, 0.34, 0.34), x, mid + high - 0.17, z)
		if not found: return
		var m := _model(b)
		body.add_child(m)
		_sides.append([m, Vector3(0, 0, -s) if long else Vector3(-s, 0, 0)])
	func _physics_process(delta: float) -> void:
		var p := Game.player
		if not p: return
		var t: float = Traps.phase(spec.beat)
		var up: bool = t < spec.beat[1]
		var tease: bool = t > spec.beat[0] - 0.5 # the tips show just before
		var want := 0.0 if up else (-0.82 if tease else -1.15)
		var near := Combat.flat_dist(p.global_position, position)
		if up and _y < -0.5 and near < 16: Sfx.play("equip", -near * 0.7)
		_y = move_toward(_y, want, delta * (11.0 if up else 3.0))
		_rack.position.y = _y
		for q in _sides: q[0].position = q[1] * _y
		if _y < -0.4: return
		if _over(p.global_position) and p.dead <= 0: Delve.sting(0.32, position)
		if Net.guest() or Engine.get_physics_frames() % 6: return
		for m in Game.mobs: if m.alive() and t < 0.15 and _over(m.global_position): Delve.bite(m, 0.2, position)
	func _over(at: Vector3) -> bool: return absf(at.x - position.x) < spec.hx + 0.15 and absf(at.z - position.z) < spec.hz + 0.15 and at.y < WorldMap.height(at.x, at.z) + 0.7

## Fire out of a stone face. The face glows before it breathes.
class Jet extends Gadget:
	const HALF := 0.85
	var _fire: MeshInstance3D
	var _maw: MeshInstance3D
	var _wet: bool = WorldMap.CAVE.look == "jianmu" ## a serpent's face in the wood, spitting poison
	func _build() -> void:
		var b := Shapes.Batch.new()
		if _wet:
			b.add("heartbark", Shapes.box(2.0, 2.6, 0.9), 0, -0.1, -0.2).add("heartbark", Shapes.blob(0.95, 0.8, 1), 0, 1.15, 0.1).add("moss", Shapes.blob(0.6, 0.6, 0), 0, 2.4, -0.1)
			for s in [-1, 1]: b.add("glowcapskin", Shapes.blob(0.16, 1, 0), s * 0.42, 1.6, 0.72).add("bone", Shapes.cyl(0.0, 0.09, 0.4, 5), s * 0.32, 0.62, 0.98).add("heartbark", Shapes.cyl(0.18, 0.03, 0.9, 6), s * 0.6, 1.7, 0.1, 0, 0, -s * 0.5)
		else: b.add("sandstone", Shapes.box(2.0, 2.6, 0.9), 0, -0.1, -0.2).add("gold", Shapes.box(2.1, 0.2, 1.0), 0, 2.4, -0.2).add("turquoise", Shapes.box(0.36, 0.2, 0.1), -0.45, 1.85, 0.27).add("turquoise", Shapes.box(0.36, 0.2, 0.1), 0.45, 1.85, 0.27).add("darkwood", Shapes.box(1.0, 0.7, 0.12), 0, 0.75, 0.24)
		body.add_child(_model(b))
		var e := Shapes.Batch.new().add("ember", Shapes.box(0.86, 0.56, 0.12), 0, 0.82, 0.27)
		_maw = _model(e, {"ember": Fx.flat(Color("#d8ff8a"))} if _wet else {})
		body.add_child(_maw)
		var f := Shapes.Batch.new()
		var n := int(spec.reach / 0.9)
		for i in n: for s in [-1, 0, 1]:
			var z: float = 0.5 + i * 0.9
			f.add("ember", Shapes.cyl(0.3 + 0.1 * (i % 2), 0.03, 1.0 + 0.35 * ((i + s) % 2), 6), s * (0.22 + 0.36 * i / n), 0.35 + 0.1 * (i % 3), z, i * 1.3, 1.15, s * 0.2)
		_fire = _model(f, {"ember": Fx.flat(Color("#9fe85a"))} if _wet else {})
		body.add_child(_fire)
		Game.world.pillar(position.x, position.z, 0.8, position.y - 1, position.y + 2.5)
	func _physics_process(_delta: float) -> void:
		var p := Game.player
		if not p: return
		if spec.has("when") and not delve.did(spec.when):
			_fire.visible = false
			_maw.visible = false
			return
		var t: float = Traps.phase(spec.beat)
		var on: bool = t < spec.beat[1]
		var near := Combat.flat_dist(p.global_position, position)
		if on and not _fire.visible and near < 26: Sfx.play("bolt", -near * 0.5)
		_fire.visible = on
		_maw.visible = on or t > spec.beat[0] - 0.8
		if near > 34: return
		var ahead := Combat.dir(rotation.y)
		if _maw.visible and not on and randf() < 0.4: Game.fx.burst(position + Vector3.UP * 1.1 + ahead * 0.6, ["#9fe85a" if _wet else "#ff8a2e"], 1, {"speed": 0.6, "up": 1.5, "size": 0.1, "life": 0.4, "grav": -1.0})
		if not on: return
		_fire.scale = Vector3(1.0, 0.92 + 0.12 * sin(Game.time * 31), minf(1.0, t * 5.0) * (0.97 + 0.03 * sin(Game.time * 23)))
		if randf() < 0.7: Game.fx.burst(position + Vector3.UP * 0.9 + ahead * randf_range(0.6, spec.reach), (["#9fe85a", "#d8ff8a", "#4fae5a"] if _wet else ["#ffc84a", "#ff8a2e", "#fff2b0"]), 1, {"speed": 0.8, "up": 2.2, "size": 0.13, "life": 0.5, "grav": -2.0})
		if p.dead <= 0 and p.act.get("type") != "roll" and _over(p.global_position): Delve.sting(0.3, position, "poison" if _wet else "fire")
		if Net.guest() or t > 0.4 or Engine.get_physics_frames() % 6: return
		for m in Game.mobs: if m.alive() and _over(m.global_position) and Game.time - m._singed > 1.5:
			m._singed = Game.time
			Delve.bite(m, 0.15, position)
	func _over(at: Vector3) -> bool:
		var off := at - position
		var out := off.dot(Combat.dir(rotation.y))
		return out > 0.2 and out < spec.reach and absf(off.dot(Combat.dir(rotation.y + PI / 2))) < HALF + 0.25 and off.y < 2.0 and off.y > -1.0

## Round stones down a slope, one after another. The alcoves are there for a reason.
class Boulder extends Gadget:
	var _balls: Array[MeshInstance3D] = []
	var _a := Vector3.ZERO
	var _b := Vector3.ZERO
	var _rumble := 0.0
	func _build() -> void:
		_a = Vector3(spec.from[0], 0, spec.from[1])
		_b = Vector3(spec.to[0], 0, spec.to[1])
		var s := Shapes.Batch.new()
		s.add("sandstone" if _tomb() else "heartbark" if WorldMap.CAVE.look == "jianmu" else "rock", Shapes.blob(spec.size, 1.0, 1))
		for i in 9: s.add("paving" if _tomb() else "moss" if WorldMap.CAVE.look == "jianmu" else "caverock", Shapes.blob(0.36, 0.8, 0), cos(i * 2.4) * spec.size * 0.82, sin(i * 1.7) * spec.size * 0.8, sin(i * 2.4) * spec.size * 0.5)
		for i in ceili(_a.distance_to(_b) / (spec.every * spec.speed)) + 1:
			var m := _model(s)
			m.top_level = true
			m.physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_ON
			body.add_child(m)
			_balls.append(m)
	## Where each stone is now. Null for one that isn't on the slope.
	func spots() -> Array:
		var gap: float = spec.every * spec.speed
		var first: float = fposmod(Game.delve.clock, spec.every) * spec.speed
		var out := []
		for i in _balls.size():
			var d: float = first + i * gap
			if d > _a.distance_to(_b):
				out.append(null)
				continue
			var at := _a.move_toward(_b, d)
			at.y = WorldMap.height(at.x, at.z) + spec.size * 0.95
			out.append(at)
		return out
	func _physics_process(delta: float) -> void:
		var p := Game.player
		if not p: return
		var way := (_b - _a).normalized()
		_rumble -= delta
		var all := spots()
		for i in all.size():
			var was := _balls[i].visible
			_balls[i].visible = all[i] != null
			if all[i] == null: continue
			var at: Vector3 = all[i]
			_balls[i].global_position = at
			_balls[i].rotate(way.cross(Vector3.DOWN).normalized(), -spec.speed / spec.size * delta)
			if not was or _balls[i].get_meta("far", 0.0) > _a.distance_to(at): _balls[i].reset_physics_interpolation()
			_balls[i].set_meta("far", _a.distance_to(at))
			var d := Combat.flat_dist(p.global_position, at)
			if d < 22 and _rumble <= 0:
				_rumble = 0.42
				Sfx.play("thud", -d * 0.8)
				if d < 9: Game.add_shake(0.12)
			if d < spec.size * 0.85 + 0.3 and p.global_position.y < at.y + spec.size * 0.7 and p.dead <= 0 and Delve.sting(0.8, at - way):
				p.act = {}
				p.shove(atan2(way.x, way.z), 26)
			if d < 30 and randf() < 0.3: Game.fx.burst(at - way * spec.size * 0.6 + Vector3.DOWN * spec.size * 0.8, ["#a89a86", "#d8c8a8"], 2, {"speed": 1.5, "up": 1.6, "size": 0.15})
			if Net.guest(): continue
			for m in Game.mobs:
				if m.alive() and Combat.flat_dist(m.global_position, at) < spec.size * 0.85 + 0.3 and Game.time - m._singed > 1.2:
					m._singed = Game.time
					Delve.bite(m, 0.4, at - way, 16.0)
