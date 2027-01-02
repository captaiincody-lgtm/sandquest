class_name Gadget extends Thing
## The moving parts of a dungeon, listed in its GADGETS. Each one looks at the Delve's flags and shows what they say.
var id := ""
var spec := {}
var brittle := false     ## attacks can hit it
var wide := 0.5          ## how far from its middle they still count
var struck := -9.0
var pin := ""            ## its mark on the minimap, if it has one
var body := Node3D.new() ## the part that shakes
var delve: Delve:
	get: return Game.delve

static func make(s: Dictionary) -> Thing:
	if s.kind == "exit":
		var out: Dictionary = {"turn": s.turn, "leave": true, "text": "Leave"}
		if s.has("when"): out.when = s.when
		return Portal.new(out)
	var g: Gadget = {"gate": Gate, "lever": Lever, "camp": Camp, "keg": Keg, "crack": Crack, "spikes": Traps.Spikes, "jet": Traps.Jet, "boulder": Traps.Boulder, "rite": Rite, "mural": Mural, "stone": Climbing.Stone, "steps": Climbing.Steps, "drift": Climbing.Drift, "crumble": Climbing.Crumble, "sunplate": Climbing.Sunplate, "blade": Climbing.Blade, "cache": Climbing.Cache, "prize": Climbing.Prize, "bridge": Bridge, "idol": Idol, "lift": Lift, "shelf": Treetop.Shelf, "pad": Treetop.Pad, "deck": Treetop.Deck, "beam": Treetop.Beam, "cap": Treetop.Cap, "vine": Treetop.Vine, "hearth": Treetop.Hearth}[s.kind].new()
	g.spec = s
	g.id = s.get("id", "")
	g.ready_to_use = false
	return g

func _ready() -> void:
	add_child(body)
	rotation.y = spec.get("turn", 0.0)
	_build()
func _build() -> void: pass
## Shows what the flags say. `live` is false when you arrive and it has already happened.
func refresh(_live: bool) -> void: pass
## Host only: someone used it or hit it.
func touched(_how: String) -> void: pass
## Host only: puts it back for another try at the boss.
func restore() -> void: pass
func shake() -> void:
	var t := body.create_tween()
	for x in [0.09, -0.07, 0.04, 0.0]: t.tween_property(body, "position:x", x, 0.04)
func _model(b: Shapes.Batch, materials := {}) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = b.mesh(materials)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m
## A wall across a hall, on or off.
func _barrier(half: float, tall: float) -> CollisionShape3D: return Game.world.block(position.x, position.z, half, 0.3, position.y - 1, position.y + tall, rotation.y)
func _at(x: float, z: float) -> Vector3: return global_transform * Vector3(x, 0, z)
func _leafy() -> bool: return WorldMap.CAVE.look == "canopy"
func _tomb() -> bool: return WorldMap.CAVE.look in ["tomb", "course"]

# ---------- Gates ----------
## A portcullis, or a stone slab in the tomb. Opens when every flag in "open" is done, and shuts while anything in "shut" is going on.
class Gate extends Gadget:
	var open := true
	var _wall: CollisionShape3D
	func _build() -> void:
		reach = 3.4
		pin = "gate"
		dot = Color("#ffb14a")
		dot_range = 30
		_wall = _barrier(spec.wide, 5.0)
		var b := Shapes.Batch.new()
		var w: float = spec.wide
		if _tomb():
			b.add("sandstone", Shapes.box(w * 2, 4.8, 0.5), 0, -0.1).add("gold", Shapes.box(w * 2, 0.2, 0.56), 0, 0.7).add("gold", Shapes.box(w * 2, 0.2, 0.56), 0, 3.6)
			b.add("turquoise", Shapes.cyl(0.85, 0.85, 0.6, 14), 0, 2.2, -0.3, 0, PI / 2).add("gold", Shapes.cyl(0.55, 0.55, 0.7, 14), 0, 2.2, -0.35, 0, PI / 2)
		elif WorldMap.CAVE.look == "jianmu": # red doors with a charm across the middle
			b.add("lacquer", Shapes.box(w * 2, 4.8, 0.4), 0, -0.1).add("gold", Shapes.box(0.12, 4.7, 0.5), 0, 0)
			for y in [0.9, 1.9, 2.9, 3.9]: for x in 6: b.add("gold", Shapes.blob(0.11, 0.8, 0), (x - 2.5) * w * 0.31, y, 0.22).add("gold", Shapes.blob(0.11, 0.8, 0), (x - 2.5) * w * 0.31, y, -0.22)
			for s in [-1, 1]: b.add("paper", Shapes.box(0.7, 2.0, 0.06), 0, 1.4, s * 0.3).add("jade", Shapes.cyl(0.3, 0.3, 0.1, 10), 0, 3.6, s * 0.3, 0, PI / 2)
		else:
			var n := int(w * 2 / 0.55)
			for i in n + 1:
				var x := -w + i * w * 2 / n
				b.add("metal", Shapes.box(0.13, 4.6, 0.13), x).add("metal", Shapes.cyl(0.0, 0.1, 0.4, 4), x, -0.35)
			for y in [0.7, 1.9, 3.1, 4.2]: b.add("darkwood", Shapes.box(w * 2, 0.2, 0.2), 0, y)
			for s in spec.get("open", []).size(): b.add("gold", Shapes.box(0.5, 0.6, 0.34), (s - (spec.open.size() - 1) / 2.0) * 1.0, 1.7)
		body.add_child(_model(b))
	func _wants() -> bool: return spec.get("open", []).all(delve.did) and not spec.get("shut", []).any(delve.busy)
	func refresh(live: bool) -> void:
		var want := _wants()
		if want == open and live: return
		open = want
		_wall.set_deferred("disabled", open)
		ready_to_use = not open and spec.has("say")
		var y := -5.4 if open else 0.0
		if not live:
			body.position.y = y
			return
		var t := create_tween()
		t.tween_property(body, "position:y", y, 1.1 if open else 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		var near := Combat.flat_dist(Game.player.global_position, position)
		if near < 40: Sfx.play("creak" if open else "boom", -near * 0.4)
		if not open and near < 20: Game.add_shake(0.3)
	func label() -> String: return spec.get("say", "")
	func label_height() -> float: return 2.0
	func interact() -> void: Sfx.play("deny")

# ---------- Levers ----------
class Lever extends Gadget:
	var _arm := Node3D.new()
	func _build() -> void:
		pin = "lever"
		dot = Color("#7fe0ff")
		var b := Shapes.Batch.new()
		if _tomb(): b.add("sandstone", Shapes.box(1.1, 0.9, 0.8)).add("gold", Shapes.box(1.16, 0.12, 0.86), 0, 0.72)
		else: b.add("brick", Shapes.box(0.9, 0.7, 0.8)).add("metal", Shapes.box(0.5, 0.2, 0.5), 0, 0.68)
		body.add_child(_model(b))
		var a := Shapes.Batch.new()
		if _tomb(): a.add("gold", Shapes.cyl(0.1, 0.1, 0.9, 7)).add("gold", Shapes.cyl(0.55, 0.55, 0.14, 14), 0, 1.35, -0.07, 0, PI / 2).add("turquoise", Shapes.cyl(0.3, 0.3, 0.2, 12), 0, 1.35, -0.1, 0, PI / 2)
		else: a.add("darkwood", Shapes.cyl(0.08, 0.06, 1.2, 6)).add("roof", Shapes.blob(0.16, 1, 0), 0, 1.25)
		_arm.add_child(_model(a))
		_arm.position.y = 0.8
		body.add_child(_arm)
		Game.world.pillar(position.x, position.z, 0.6, position.y - 1, position.y + 1.3)
	func label() -> String: return spec.say
	func refresh(live: bool) -> void:
		var done := delve.did(id)
		ready_to_use = not done
		var a := (0.75 if done else -0.75) if not _tomb() else (PI if done else 0.0)
		var part := "rotation:y" if _tomb() else "rotation:z"
		if not live: _arm.set_indexed(part, a)
		elif absf(_arm.get_indexed(part) - a) > 0.1: create_tween().tween_property(_arm, part, a, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	func interact() -> void:
		ready_to_use = false
		Sfx.play("creak")
		delve.touch(id)
	func touched(_how: String) -> void: if not delve.did(id): delve.put(id, true)

# ---------- Camps ----------
## A cold fire. Light it to heal, and to wake up here if you fall.
class Camp extends Gadget:
	var _flame: MeshInstance3D
	var _glow := OmniLight3D.new()
	func _build() -> void:
		pin = "camp"
		dot = Color("#ffb14a")
		var b := Shapes.Batch.new()
		for i in 7: b.add("rock", Shapes.blob(0.2, 0.8, 0), cos(i * TAU / 7) * 0.62, 0.08, sin(i * TAU / 7) * 0.62)
		for i in 3: b.add("darkwood", Shapes.cyl(0.1, 0.08, 0.95, 6), 0, 0.06, 0, i * TAU / 3, 1.15)
		body.add_child(_model(b))
		var f := Shapes.Batch.new()
		f.add("ember", Shapes.cyl(0.34, 0.04, 0.95, 6), 0, 0.12).add("ember", Shapes.cyl(0.2, 0.02, 0.6, 5), 0.22, 0.1, 0.1).add("ember", Shapes.cyl(0.18, 0.02, 0.55, 5), -0.2, 0.1, -0.08)
		_flame = _model(f)
		body.add_child(_flame)
		_glow.light_color = Color("#ffb060")
		_glow.omni_range = 9
		_glow.position.y = 1.4
		add_child(_glow)
		ready_to_use = true
	func label() -> String: return "Rest by the fire" if delve.did(id) else "Light the fire"
	func label_height() -> float: return 1.6
	func refresh(_live: bool) -> void:
		_flame.visible = delve.did(id)
		_glow.visible = _flame.visible
	func _process(_d: float) -> void: if _glow.visible: _glow.light_energy = 1.8 + sin(Game.time * 9 + position.x) * 0.25
	func interact() -> void:
		if Game.mobs.any(func(m): return m.fighting() and Combat.flat_dist(m.global_position, position) < 18):
			Sfx.play("deny")
			return Game.toast.emit("Not while you're in combat")
		Game.p.hp = Game.stats.hp
		Game.p.res = Game.stats.res
		Game.player.ails = {}
		Sfx.play("discover")
		Game.fx.burst(position + Vector3.UP * 0.8, ["#ffc84a", "#ff8a2e", "#fff2b0"], 24, {"grav": -2.0, "speed": 1.6, "up": 3.0, "life": 0.9})
		Game.toast.emit("Rested. You'll return here if you die")
		delve.touch(id)
	func touched(_how: String) -> void:
		delve.put(id, true)
		delve.put("camp", id)

# ---------- Powder kegs ----------
class Keg extends Gadget:
	const FUSE := 0.95
	const BLAST := 3.8
	var _wall: CollisionShape3D
	var _lit := -1.0
	func _build() -> void:
		brittle = true
		var b := Shapes.Batch.new()
		b.add("planks", Shapes.cyl(0.36, 0.44, 0.5, 10)).add("planks", Shapes.cyl(0.44, 0.36, 0.5, 10), 0, 0.5)
		for y in [0.1, 0.46, 0.84]: b.add("metal", Shapes.cyl(0.46, 0.46, 0.08, 10), 0, y)
		b.add("roof", Shapes.box(0.5, 0.34, 0.1), 0, 0.36, 0.4).add("darkwood", Shapes.cyl(0.04, 0.03, 0.26, 5), 0, 1.0)
		body.add_child(_model(b))
		_wall = Game.world.pillar(position.x, position.z, 0.44, position.y - 0.2, position.y + 1.0)
		_wall.reparent(Game.world.small)
	func refresh(live: bool) -> void:
		var now: Variant = delve.flags.get(id, "")
		if now is String and now == "lit" and live and _lit < 0: _lit = 0.0
		elif now is String and now == "gone" and _lit < 0: _show(false)
		elif now is String and now == "": _show(true)
	func _show(on: bool) -> void:
		visible = on
		brittle = on
		_wall.set_deferred("disabled", not on)
	func touched(_how: String) -> void:
		if delve.flags.get(id, "") == "": delve.put(id, "lit")
	func restore() -> void: if delve.flags.get(id, "") == "gone": delve.put(id, "")
	func _physics_process(delta: float) -> void:
		if _lit < 0: return
		_lit += delta
		body.scale = Vector3.ONE * (1.0 + 0.1 * absf(sin(_lit * _lit * 14)))
		if randf() < 0.6: Game.fx.burst(position + Vector3.UP * 1.25, ["#fff2b0", "#ff8a2e"], 1, {"speed": 1.4, "up": 2.4, "size": 0.09, "life": 0.3})
		if _lit < FUSE: return
		_lit = -1.0
		body.scale = Vector3.ONE
		_show(false)
		_boom()
	func _boom() -> void:
		var at := position
		Combat.blast(at, BLAST, {}, "#ff8a2e", true)
		Game.fx.eruption(at, "fire", 2.6)
		var p := Game.player
		var d := Combat.flat_dist(p.global_position, at)
		if d < BLAST and absf(p.global_position.y - at.y) < 3 and p.act.get("type") != "roll" and Delve.sting(0.6 * lerpf(1.0, 0.5, d / BLAST), at): p.shove(Combat.angle_to(at, p.global_position), 18)
		if Net.guest(): return
		for m: Mob in Game.mobs.duplicate():
			if m.alive() and Combat.flat_dist(m.global_position, at) < BLAST + 0.4 * m.girth() and absf(m.global_position.y - at.y) < 3.2: Delve.bite(m, 0.55, at, 14.0)
		for g in delve.gadgets:
			if g == self: continue
			var far := Combat.flat_dist(g.position, at)
			if g is Keg and far < BLAST: Game.after(0.12, g.touched.bind("hit"))
			if g is Crack and far < BLAST + 1.2: g.touched("boom")
		delve.put(id, "gone")
		if spec.has("again"): Game.after(spec.again, func(): if delve.flags.get(id, "") == "gone": delve.put(id, ""))

# ---------- Cracked walls ----------
class Crack extends Gadget:
	var _wall: CollisionShape3D
	func _build() -> void:
		reach = 3.4
		_wall = _barrier(spec.wide, 5.0)
		var b := Shapes.Batch.new()
		var w: float = spec.wide
		for i in 14:
			var x := -w + fmod(i * 1.37, 1.0) * w * 2 if i % 3 else -w + (i / 13.0) * w * 2
			b.add("rock" if i % 2 else "caverock", Shapes.blob(0.95 + fmod(i * 0.41, 0.4), 0.95, 0), x, 0.5 + (i % 4) * 1.15, fmod(i * 0.23, 0.4) - 0.2, i * 1.3)
		for q in [[-0.2, 1.0, 0.5], [0.15, 1.7, -0.6], [-0.1, 2.4, 0.4], [0.5, 1.4, 1.1], [-0.6, 1.9, -1.0]]:
			for s in [-1, 1]: b.add("darkwood", Shapes.box(0.1, 0.95, 0.1), q[0], q[1], s * 1.12, 0, 0, q[2])
		body.add_child(_model(b))
	func label() -> String: return "Cracked. A powder keg would break it"
	func label_height() -> float: return 2.0
	func interact() -> void: Sfx.play("deny")
	func refresh(live: bool) -> void:
		var gone := delve.did(id)
		ready_to_use = not gone
		if gone and body.visible and live:
			Game.fx.burst(position + Vector3.UP * 1.6, ["#857a90", "#5a5266", "#a9a0b4"], 60, {"speed": 6.0, "up": 6.0, "size": 0.34, "life": 1.0, "spread": 1.4})
			Sfx.play("boom")
			Game.add_shake(0.5)
		body.visible = not gone
		_wall.set_deferred("disabled", gone)
	func touched(how: String) -> void: if how == "boom" and not delve.did(id): delve.put(id, true)

# ---------- Bridges ----------
class Bridge extends Gadget:
	func _build() -> void:
		var b := Shapes.Batch.new()
		var along: bool = spec.hz > spec.hx
		var long: float = maxf(spec.hx, spec.hz)
		var half: float = minf(spec.hx, spec.hz)
		for i in int(long * 2 / 0.5):
			var k := -long + 0.25 + i * 0.5
			var size := Vector2(half * 2 - fmod(i * 0.37, 0.3), 0.42)
			b.add("planks", Shapes.box(size.x if along else size.y, 0.14, size.y if along else size.x), 0.0 if along else k, -0.13 - fmod(i * 0.61, 0.05), k if along else 0.0)
		for s in [-1, 1]: b.add("darkwood", Shapes.box(0.18 if along else long * 2, 0.2, long * 2 if along else 0.18), s * (half - 0.2) if along else 0.0, -0.32, 0.0 if along else s * (half - 0.2))
		body.add_child(_model(b))
		Game.world.block(position.x, position.z, spec.hx, spec.hz, spec.y - 0.4, spec.y + 0.02)

# ---------- Idols ----------
## Shields whoever lists it under "idols" until it's broken. Any five hits will do.
class Idol extends Gadget:
	const HITS := 5
	var _hits := 0
	var _eyes: MeshInstance3D
	var _glow := OmniLight3D.new()
	func _build() -> void:
		wide = 0.9
		pin = "idol"
		dot = Color("#ffe08a")
		var b := Shapes.Batch.new()
		b.add("paving", Shapes.box(1.8, 0.4, 1.8)).add("sandstone", Shapes.box(1.2, 1.7, 1.0), 0, 0.4).add("gold", Shapes.box(1.3, 0.16, 1.1), 0, 1.6)
		b.add("sandstone", Shapes.box(1.0, 0.95, 0.9), 0, 2.1).add("gold", Shapes.box(1.5, 0.9, 0.5), 0, 2.15, -0.25).add("turquoise", Shapes.box(1.06, 0.2, 0.96), 0, 2.85).add("gold", Shapes.cyl(0.4, 0.4, 0.14, 14), 0, 3.35, -0.07, 0, PI / 2)
		body.add_child(_model(b))
		var e := Shapes.Batch.new()
		for s in [-1, 1]: e.add("ember", Shapes.box(0.22, 0.14, 0.06), s * 0.22, 2.55, 0.45)
		e.add("ember", Shapes.cyl(0.2, 0.2, 0.2, 10), 0, 3.35, -0.1, 0, PI / 2)
		_eyes = _model(e)
		body.add_child(_eyes)
		_glow.light_color = Color("#ffd86a")
		_glow.omni_range = 7
		_glow.position = Vector3(0, 2.6, 1)
		add_child(_glow)
		Game.world.pillar(position.x, position.z, 0.85, position.y - 1, position.y + 3)
	func awake() -> bool: return not delve.did(id) and (not spec.has("when") or delve.did(spec.when))
	func refresh(live: bool) -> void:
		var on := awake()
		if live and brittle and not on and delve.did(id):
			Game.fx.burst(position + Vector3.UP * 1.8, ["#e8c88a", "#ffd86a", "#3fb8a8"], 50, {"speed": 6.0, "up": 7.0, "size": 0.26, "life": 0.9})
			Sfx.play("boom")
		brittle = on
		_eyes.visible = on
		_glow.visible = on
		body.scale.y = 0.35 if delve.did(id) else 1.0
	func shake() -> void:
		super.shake()
		Sfx.play("mine")
		Game.fx.burst(position + Vector3.UP * 1.6, ["#e8c88a", "#ffd86a"], 9, {"speed": 3.0, "up": 3.0})
	func touched(_how: String) -> void:
		if not awake(): return
		_hits += 1
		if _hits < HITS: return
		_hits = 0
		delve.put(id, true)
	func restore() -> void:
		_hits = 0
		if spec.has("when"): delve.put(id, false)

# ---------- The four signs ----------
const SIGNS := [
	["..#...#..", ".........", "#..###..#", "..#####..", "..#####..", "..#####..", "#..###..#", ".........", "..#...#.."], # sun
	[".........", "..#####..", ".#.....#.", "#..###..#", "#..###..#", ".#.....#.", "..#####..", "....#....", "..###...."], # eye
	["...###...", "..#...#..", "..#...#..", "...###...", "....#....", ".#######.", "....#....", "....#....", "....#...."], # ankh
	[".........", ".#...#...", "#.#.#.#.#", "...#...#.", ".........", ".#...#...", "#.#.#.#.#", "...#...#.", "........."]] # water
const INKS := ["#ffcf4a", "#ff7a5c", "#c79bff", "#6fd8ff"]
static var _signs := {}
static func sign_art(i: int, lit: bool) -> ImageTexture:
	var key := "%d%s" % [i, lit]
	if _signs.has(key): return _signs[key]
	var img := Image.create(13, 13, false, Image.FORMAT_RGBA8)
	img.fill(Color("#4a3524") if not lit else Color("#7a5a34"))
	img.fill_rect(Rect2i(1, 1, 11, 11), Color("#c9a068") if not lit else Color("#ffe9b0"))
	for y in 9: for x in 9: if SIGNS[i][y][x] == "#": img.set_pixel(x + 2, y + 2, Color(INKS[i]).darkened(0.35))
	_signs[key] = ImageTexture.create_from_image(img)
	return _signs[key]
static func _tablet(i: int, lit: bool, size: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	m.mesh = q
	var mat := Fx.flat(Color.WHITE if lit else Color("#b8b0a8"))
	mat.albedo_texture = sign_art(i, lit)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

class Rite extends Gadget:
	var _faces: Array = []
	func _build() -> void:
		var b := Shapes.Batch.new()
		for i in spec.plates.size():
			var q: Array = spec.plates[i]
			var y := WorldMap.height(q[0], q[1])
			b.add("gold", Shapes.box(2.3, 0.12, 2.3), q[0], y - 0.02, q[1])
			for lit in [false, true]:
				var t := _tablet(i, lit, 2.0)
				t.rotation.x = -PI / 2
				t.position = Vector3(q[0], y + 0.14, q[1])
				body.add_child(t)
				_faces.append(t)
		body.add_child(_model(b))
	func refresh(_live: bool) -> void:
		var order: Array = delve.flags.get(id + "_order", [])
		var n: int = delve.flags.get(id + "_n", 0)
		for i in _faces.size() / 2:
			var lit: bool = delve.did(id) or order.slice(0, n).has(i)
			_faces[i * 2].visible = not lit
			_faces[i * 2 + 1].visible = lit

## The answer to a rite, painted on another room's wall. Read it left to right.
class Mural extends Gadget:
	var _shown := []
	func _build() -> void:
		var b := Shapes.Batch.new()
		b.add("gold", Shapes.box(9.2, 2.5, 0.12), 0, 1.4, 0).add("tombwall", Shapes.box(8.9, 2.2, 0.16), 0, 1.55, 0)
		for i in 3: b.add("gold", Shapes.cyl(0.0, 0.26, 0.4, 3), -2.15 + i * 2.15, 2.65, 0.14, 0, 0, -PI / 2)
		body.add_child(_model(b))
	func refresh(_live: bool) -> void:
		var order: Array = delve.flags.get(spec.of + "_order", [])
		if order == _shown: return
		_shown = order
		for c in body.get_children(): if c.has_meta("sign"): c.queue_free()
		for k in order.size():
			var t := _tablet(order[k], true, 1.55)
			t.set_meta("sign", true)
			t.position = Vector3(-3.22 + k * 2.15, 2.65, 0.12)
			body.add_child(t)

# ---------- Lifts ----------
class Lift extends Gadget:
	func _build() -> void:
		reach = 2.6
		pin = "portal"
		dot = Color("#ffe08a")
		ready_to_use = true
		var b := Shapes.Batch.new()
		b.add("paving", Shapes.box(4.2, 0.2, 4.2), 0, -0.06).add("gold", Shapes.cyl(1.7, 1.7, 0.1, 18), 0, 0.12).add("turquoise", Shapes.cyl(1.1, 1.1, 0.12, 18), 0, 0.14)
		for q in [[-1, -1], [1, -1], [-1, 1], [1, 1]]: b.add("sandstone", Shapes.cyl(0.22, 0.16, 1.3, 6), q[0] * 1.9, 0, q[1] * 1.9).add("ember", Shapes.cyl(0.2, 0.03, 0.4, 6), q[0] * 1.9, 1.3, q[1] * 1.9)
		body.add_child(_model(b))
	func label() -> String: return spec.say
	func label_height() -> float: return 1.8
	func interact() -> void:
		var p := Game.player
		Game.fx.burst(p.global_position + Vector3.UP, ["#ffe08a", "#fff6cf"], 40, {"grav": -8.0, "speed": 1.2, "up": 6.0, "life": 0.8})
		Sfx.play("portal")
		p.global_position = Vector3(spec.to[0], WorldMap.height(spec.to[0], spec.to[1]) + 0.1, spec.to[1])
		p.velocity = Vector3.ZERO
		p.reset_physics_interpolation()
		p.facing = spec.face
		Game.cam_yaw = spec.face + PI
		Net.main._focus = p.global_position.y
		Game.fx.burst(p.global_position + Vector3.UP, ["#ffe08a", "#fff6cf"], 40, {"grav": -8.0, "speed": 1.2, "up": 6.0, "life": 0.8})
	func _process(_d: float) -> void:
		if Game.player and Combat.flat_dist(Game.player.global_position, position) < 24 and randf() < 0.2: Game.fx.burst(position + Vector3.UP * 0.3, ["#ffe08a"], 1, {"grav": -3.0, "speed": 0.5, "up": 1.5, "life": 1.0, "size": 0.09, "spread": 1.3})
