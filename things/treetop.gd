class_name Treetop
## What the Ladder Tree's course is made of: fungus shelves, leaf pads, platforms, boughs to walk along, springy mushrooms, the vines that
## take you back up, and the camp at the top. Everything here is at the height its spec says. See world/dungeons/canopy.gd.
const REST := 1800.0           ## seconds the campfire stays with you
const COMFORT := {"speed": 10.0, "coin": 10.0, "exp": 10.0}

static func _stand(at: Vector3, r: float, deep: float) -> void: Game.world.pillar(at.x, at.z, r, at.y - deep, at.y)
## The way out from the trunk here.
static func out(at: Vector3) -> Vector3: return Vector3(at.x, 0, at.z).normalized()

## A shelf of fungus growing out of the trunk. {x, z, y, half}
class Shelf extends Gadget:
	func _build() -> void:
		var b := Shapes.Batch.new()
		var r: float = spec.half
		b.add("plaster", Shapes.cyl(r * 0.5, r * 1.02, 0.5, 11), 0, -0.56).add("glowcapskin", Shapes.cyl(r * 1.06, r * 0.98, 0.1, 11), 0, -0.1)
		for i in 5: b.add("plaster", Shapes.cyl(0.13, 0.13, 0.02, 7), cos(i * 2.5) * r * 0.55, 0.0, sin(i * 2.5) * r * 0.55)
		var inward := -Treetop.out(position)
		Jade.strut(b, "plaster", Vector3.DOWN * 0.45, inward * (Vector2(position.x, position.z).length() - 3.2) + Vector3.DOWN * 1.5, r * 0.45, 0.5, 8)
		body.add_child(_model(b))
		Treetop._stand(position, r, 0.5)

## A mat of leaves on the end of a branch.
class Pad extends Gadget:
	func _build() -> void:
		var b := Shapes.Batch.new()
		var r: float = spec.half
		b.add("leaf", Shapes.cyl(r * 0.8, r * 1.04, 0.36, 9), 0, -0.38, 0, position.x).add("meadow", Shapes.cyl(r * 0.98, r * 0.92, 0.06, 9), 0, -0.06, 0, position.x)
		for i in 5: b.add("leaf", Shapes.blob(0.46, 0.5, 1), cos(i * 1.26 + position.z) * r, -0.32, sin(i * 1.26 + position.z) * r, i)
		var far := Vector2(position.x, position.z).length()
		Jade.strut(b, "giantbark", -Treetop.out(position) * (far - 2.6) + Vector3.DOWN * (1.6 + far * 0.12), Vector3.DOWN * 0.3, 0.42 if far < 14 else 0.55, 0.16, 6)
		body.add_child(_model(b))
		Treetop._stand(position, r, 0.42)

## A plank platform with a lantern. Reaching one counts: a vine at the bottom brings you back here. {stage}
class Deck extends Gadget:
	func _build() -> void:
		var b := Shapes.Batch.new()
		var r: float = spec.half
		b.add("darkwood", Shapes.cyl(r * 0.94, r, 0.3, 14), 0, -0.42)
		for i in 9:
			var x := (i - 4) * r * 2 / 9.0
			b.add("planks", Shapes.box(r * 2 / 9.0 - 0.06, 0.12, 2.0 * sqrt(maxf(0.1, r * r - x * x)) - 0.1), x, -0.12)
		var o := Treetop.out(position)
		var far := Vector2(position.x, position.z).length()
		for s in [-0.5, 0.5]: Jade.strut(b, "giantbark", o.rotated(Vector3.UP, s * 0.5) * (2.6 - far) + Vector3.DOWN * 4.2, o.rotated(Vector3.UP, s) * r * 0.35 + Vector3.DOWN * 0.35, 0.5, 0.26, 7)
		var post := o * (r - 0.35)
		b.add("darkwood", Shapes.cyl(0.09, 0.07, 2.5, 6), post.x, 0, post.z)
		Jade.lantern(b, post.x, 2.5, post.z, 0.9)
		body.add_child(_model(b))
		Treetop._stand(position, r, 0.45)
		var l := OmniLight3D.new()
		l.light_color = Color("#ffc080")
		l.omni_range = 11
		l.light_energy = 1.7
		l.position = post * 0.8 + Vector3.UP * 2.0
		add_child(l)
	func _physics_process(_d: float) -> void:
		var p := Game.player
		if not p or delve.perch >= spec.stage or not p.is_on_floor() or absf(p.global_position.y - position.y) > 0.4 or Combat.flat_dist(p.global_position, position) > spec.half + 0.3: return
		delve.perch = spec.stage
		delve.roost = position
		Sfx.play("rank")
		Game.banner.emit(delve.info.STAGES[spec.stage] if spec.stage < delve.info.STAGES.size() else "Into the Leaves", "%d of %d. The vines at the bottom lead here now" % [spec.stage, delve.info.STAGES.size() - 1], Color("#d8ffa0"))

## A bough to walk along. {x, z, y, to: [x, y, z]}
class Beam extends Gadget:
	const WIDE := 0.62
	func _build() -> void:
		var b := Shapes.Batch.new()
		var to := Vector3(spec.to[0], spec.to[1], spec.to[2]) - position
		Jade.strut(b, "giantbark", Vector3.DOWN * WIDE - to.normalized() * 0.8, to + Vector3.DOWN * WIDE, WIDE, WIDE * 0.84, 9)
		for i in 7: # twigs, out of the way
			var at := to * (i + 0.5) / 7
			var side := to.cross(Vector3.UP).normalized() * (1 if i % 2 else -1)
			Jade.strut(b, "giantbark", at + Vector3.DOWN * 0.7, at + side * 1.9 + Vector3.DOWN * 0.5, 0.15, 0.06, 5)
			b.add("leaf", Shapes.blob(0.75, 0.6, 1), at.x + side.x * 2.1, at.y - 0.5, at.z + side.z * 2.1, i)
		body.add_child(_model(b))
		var c := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = Vector3(WIDE * 1.7, 0.5, to.length() + 0.8)
		c.shape = s
		c.transform = Transform3D(Basis.looking_at(to.normalized()), position + to / 2 + Vector3.DOWN * 0.27)
		Game.world.solid.add_child(c)

## A mushroom with a great deal of spring in it.
class Cap extends Gadget:
	const KICK := 16.2
	var _squash := 0.0
	func _build() -> void:
		var b := Shapes.Batch.new()
		var r: float = spec.half
		b.add("plaster", Shapes.cyl(r * 0.34, r * 0.26, 1.3, 8), 0, -1.7).add("redlantern", Shapes.cyl(r * 1.05, r * 0.62, 0.5, 13), 0, -0.5).add("plaster", Shapes.cyl(r * 0.5, r * 1.0, 0.14, 13), 0, -0.64)
		for i in 7: b.add("plaster", Shapes.cyl(0.17, 0.12, 0.05, 7), cos(i * TAU / 7) * r * 0.5, -0.03 - 0.1 * (i % 2), sin(i * TAU / 7) * r * 0.5)
		body.add_child(_model(b))
		var w := Shapes.Batch.new()
		Jade.strut(w, "giantbark", -Treetop.out(position) * (Vector2(position.x, position.z).length() - 2.6) + Vector3.DOWN * 3.4, Vector3.DOWN * 1.5, 0.6, 0.4, 7)
		add_child(_model(w))
		Treetop._stand(position, r, 0.5)
	func _physics_process(delta: float) -> void:
		_squash = move_toward(_squash, 0.0, delta * 2.6)
		body.scale = Vector3(1 + 0.16 * sin(_squash * 9) * _squash, 1 - 0.34 * sin(_squash * 9) * _squash, 1 + 0.16 * sin(_squash * 9) * _squash)
		var p := Game.player
		if not p or p.dead > 0 or not p.is_on_floor() or absf(p.global_position.y - position.y) > 0.35 or Combat.flat_dist(p.global_position, position) > spec.half + 0.2: return
		p.velocity.y = KICK
		_squash = 1.0
		Sfx.play("jump", 0.0, 0.7)
		Sfx.play("bolt", -8, 1.3)
		Game.fx.burst(position + Vector3.UP * 0.1, ["#ffd0c0", "#ffffff", "#ff8a7a"], 14, {"up": 4.0, "speed": 2.5, "life": 0.6})

## Hangs down to the ground. Takes you up to the last platform you got to.
class Vine extends Gadget:
	func _build() -> void:
		reach = 2.6
		dot = Color("#8fe07a")
		var b := Shapes.Batch.new()
		var was := Vector3(0, 0.5, 0)
		for i in 14:
			var at := Vector3(sin(i * 0.8 + position.x) * 0.35, 0.5 + (i + 1) * 2.2, cos(i * 0.7 + position.z) * 0.35)
			Jade.strut(b, "moss", was, at, 0.09, 0.09, 5)
			b.add("leaf", Shapes.blob(0.3, 0.5, 0), at.x + 0.2, at.y, at.z, i)
			was = at
		b.add("moss", Shapes.cyl(0.24, 0.1, 0.5, 6), 0, 0.15)
		body.add_child(_model(b))
	func _process(_d: float) -> void:
		ready_to_use = delve.perch > 0
		body.rotation.z = sin(Game.time * 1.1 + position.x) * 0.02
	func label() -> String: return "Ride the vine back up to %s" % delve.info.STAGES[delve.perch]
	func label_height() -> float: return 2.3
	func interact() -> void:
		var p := Game.player
		Sfx.play("swing")
		Game.fx.burst(p.global_position + Vector3.UP, ["#8fe07a", "#d8ffa0"], 18, {"up": 7.0, "speed": 1.5, "life": 0.7})
		p.velocity = Vector3.ZERO
		p.global_position = delve.roost + Vector3.UP * 0.15
		p.reset_physics_interpolation()
		Game.fx.burst(p.global_position + Vector3.UP, ["#8fe07a", "#d8ffa0"], 18, {"up": 3.0, "speed": 2.5, "life": 0.7})
		Sfx.play("roll")

## The camp at the top: a fire somebody left going, a kettle, and logs to sit on.
class Hearth extends Gadget:
	const LOGS := 6
	var _glow := OmniLight3D.new()
	func _build() -> void:
		pin = "camp"
		dot = Color("#ffb14a")
		dot_size = 2
		var b := Shapes.Batch.new()
		for i in 9: b.add("rock", Shapes.blob(0.26, 0.8, 0), cos(i * TAU / 9) * 0.86, 0.1, sin(i * TAU / 9) * 0.86, i)
		for i in 4: b.add("darkwood", Shapes.cyl(0.12, 0.09, 1.2, 6), 0, 0.08, 0, i * TAU / 4, 1.1)
		b.add("ember", Shapes.cyl(0.46, 0.05, 1.3, 7), 0, 0.14).add("ember", Shapes.cyl(0.26, 0.02, 0.8, 5), 0.3, 0.12, 0.14).add("ember", Shapes.cyl(0.24, 0.02, 0.75, 5), -0.28, 0.12, -0.1)
		for s in [-1, 1]: b.add("darkwood", Shapes.cyl(0.06, 0.05, 1.9, 5), s * 1.05, 0, 0)
		b.add("darkwood", Shapes.cyl(0.045, 0.045, 2.3, 5), -1.15, 1.85, 0, 0, 0, -PI / 2).add("metal", Shapes.cyl(0.2, 0.26, 0.3, 9), 0, 1.38, 0).add("metal", Shapes.box(0.02, 0.24, 0.02), 0, 1.66, 0)
		b.add("awning", Shapes.roof(3.0, 2.0, 3.2), -5.2, 0, -2.2, 1.0).add("darkwood", Shapes.box(0.12, 2.3, 0.12), -5.2 + sin(1.0) * 1.64, 0, -2.2 + cos(1.0) * 1.64) # a tent, and what they left by it
		b.add("planks", Shapes.box(0.8, 0.8, 0.8), -3.2, 0, -4.4, 0.4).add("boards", Shapes.box(0.5, 0.5, 0.5), -3.1, 0.8, -4.3, 0.9).add("hide", Shapes.cyl(0.3, 0.3, 1.3, 8), -5.0, 0.3, 1.1, 0.5, PI / 2)
		for i in LOGS:
			var a := i * TAU / LOGS + 0.3
			b.add("bark", Shapes.cyl(0.34, 0.32, 1.9, 8), cos(a) * 2.9 - sin(a) * 0.95, 0.3, sin(a) * 2.9 + cos(a) * 0.95, -a, -PI / 2)
			var s := Seat.new()
			s.hearth = self
			s.spec = {}
			Game.world._place(s, position + Vector3(cos(a) * 2.9, 0, sin(a) * 2.9))
		body.add_child(_model(b))
		_glow.light_color = Color("#ffb060")
		_glow.omni_range = 12
		_glow.position.y = 1.5
		add_child(_glow)
		Game.world.pillar(position.x, position.z, 0.9, position.y - 0.5, position.y + 0.7)
	func _process(_d: float) -> void:
		_glow.light_energy = 1.8 + sin(Game.time * 9) * 0.22
		if randf() < 0.1: Game.fx.burst(position + Vector3.UP * 0.9, ["#ffc84a", "#ff8a2e"], 1, {"grav": -2.0, "speed": 0.4, "up": 1.6, "size": 0.09, "life": 1.3})

## A log by the fire. Sit for a moment and the rest stays with you for half an hour.
class Seat extends Gadget:
	const WARM := 3.0
	var hearth: Hearth
	var _sat := 0.0
	func _build() -> void:
		reach = 1.5
		ready_to_use = true
		dot = Color("#c98a5a")
	func label() -> String: return "Sit by the fire"
	func label_height() -> float: return 1.4
	func interact() -> void:
		_sat = 0.0
		var d := hearth.position - position
		Game.player.sit(position + Vector3.UP * 0.06, atan2(d.x, d.z))
	func _physics_process(delta: float) -> void:
		var p := Game.player
		if not p or p.act.get("type") != "sit" or Combat.flat_dist(p.global_position, position) > 0.4: return
		var before := _sat
		_sat += delta
		if before < WARM and _sat >= WARM: Treetop.rest()

## Half an hour of a good sit-down.
static func rest() -> void:
	Game.p.buffs["canopy_rest"] = {"id": "canopy_rest", "name": "Campfire Rest", "plus": 0, "stats": COMFORT.duplicate(), "left": REST, "full": REST}
	Hero.changed()
	Sfx.play("discover")
	Game.banner.emit("Campfire Rest", "+10% speed, coins and EXP for 30 minutes", Color("#ffcf8a"))
	Game.fx.burst(Game.player.global_position + Vector3.UP, ["#ffc84a", "#ff8a2e", "#fff2b0"], 26, {"grav": -1.5, "speed": 1.6, "up": 2.5, "life": 1.1})
