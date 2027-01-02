class_name Jade extends RefCounted
## Everything standing in the Jadewood: the great trees and the leaves that close over them, bamboo, charms, Jadebrook, the shrine and its
## springs, and the Jianmu. The pieces at the top are shared with the inside of the Jianmu and the desert's gate.
var w: World
var rng := RandomNumberGenerator.new()
const CEILING := 34.0           ## where the leaves begin
func _init(world: World) -> void: w = world
func h(x: float, z: float) -> float: return WorldMap.height(x, z)
func r(a := 0.0, b := 1.0) -> float: return rng.randf_range(a, b)

func build() -> void:
	rng.seed = 88
	_town()
	_shrine()
	_pond()
	_jianmu()
	_foxfire()
	_galecrest()
	_hollow()
	_corners()
	_giants()
	_roads()
	_thicket()
	_ceiling()
	w.add_child(JadeAir.new())

# ---------- Pieces ----------
## A root from one place to another that humps up out of the ground on the way.
static func root(b: Shapes.Batch, from: Vector3, to: Vector3, thick: float, arch: float, tile := "giantbark") -> void:
	var n := maxi(3, int(from.distance_to(to) / 1.1))
	var was := from
	for i in n:
		var k := (i + 1.0) / n
		var at := from.lerp(to, k) + Vector3.UP * sin(k * PI) * arch + Vector3(sin(k * 9.0 + from.x), 0, cos(k * 8.0 + from.z)) * 0.3 * sin(k * PI)
		strut(b, tile, was, at, thick * (1.0 - (i as float) / n * 0.65), thick * (1.0 - k * 0.65), 6)
		was = at
## A round beam between two points.
static func strut(b: Shapes.Batch, tile: String, from: Vector3, to: Vector3, r0: float, r1: float, sides := 6) -> void:
	var d := to - from
	var long := d.length()
	if long < 0.01: return
	var up := d / long
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	b.add(tile, Transform3D(Basis(side, up, side.cross(up)), Vector3.ZERO) * Shapes.cyl(r0, r1, long * 1.04, sides), from.x, from.y, from.z)
static func bamboo(b: Shapes.Batch, at: Vector3, canes: int, size: float, seed_: float) -> void:
	for i in canes:
		var a := i * 2.4 + seed_
		var d := 0.0 if i == 0 else (0.28 + 0.13 * (i % 4)) * size
		var tall := (6.5 + fmod(seed_ * 1.7 + i * 1.9, 4.0)) * size
		var foot := at + Vector3(cos(a) * d, -0.2, sin(a) * d)
		var lean := Vector3(cos(a), 0, sin(a)) * (0.5 + 0.12 * i) * size
		var mid := foot + Vector3.UP * tall * 0.55 + lean * 0.3
		var top := foot + Vector3.UP * tall + lean
		strut(b, "bamboo", foot, mid, 0.13 * size, 0.115 * size, 6)
		strut(b, "bamboo", mid, top, 0.115 * size, 0.05 * size, 6)
		for node in 5:
			var joint := foot.lerp(mid,(node+0.55)/5.0)
			strut(b,"moss",joint,joint+Vector3.UP*0.072*size,0.15*size,0.14*size,6)
		for k in 7:
			var u := 0.45 + k * 0.085
			var c := mid.lerp(top, (u - 0.45) / 0.55) + Vector3.UP * 0.1
			var t := a + k * 2.1
			b.add("bambooleaf", Shapes.box(1.25 * size, 0.03, 0.2 * size), c.x + cos(t) * 0.6 * size, c.y - 0.12, c.z - sin(t) * 0.6 * size, t, 0, -0.45)
			b.add("bambooleaf", Shapes.box(0.95 * size, 0.03, 0.17 * size), c.x + cos(t + 0.9) * 0.48 * size, c.y - 0.04, c.z - sin(t + 0.9) * 0.48 * size, t + 0.9, 0, -0.2)
static var _cane: ArrayMesh
## One clump you can cut. Shared by the scenery and the node.
static func bamboo_mesh() -> ArrayMesh:
	if not _cane:
		var b := Shapes.Batch.new()
		bamboo(b, Vector3.ZERO, 6, 0.9, 1.0)
		_cane = b.mesh()
	return _cane
## A roof with a ridge along x and corners that turn up. Stands on y 0.
static func eaves(wide: float, deep: float, tall: float, lift := 0.55, under := false) -> PackedVector3Array:
	var out := PackedVector3Array()
	const N := 8
	const M := 5
	var ridge := wide * 0.42
	var at := func(face: int, s: float, t: float) -> Vector3:
		var x := lerpf(wide / 2, ridge / 2, t)
		var z := deep / 2 * (1.0 - t)
		var y := tall * (0.28 * t + 0.72 * pow(t, 1.7)) + lift * pow(absf(s), 5.0) * pow(1.0 - t, 2.0) - (0.14 if under else 0.0)
		match face:
			0: return Vector3(s * x, y, z)
			1: return Vector3(-s * x, y, -z)
			2: return Vector3(x, y, -s * z)
			_: return Vector3(-x, y, s * z)
	for face in 4: for i in N: for j in M:
		var s0 := -1.0 + 2.0 * i / N
		var s1 := -1.0 + 2.0 * (i + 1) / N
		var t0 := float(j) / M
		var t1 := float(j + 1) / M
		var q := [at.call(face, s0, t0), at.call(face, s1, t0), at.call(face, s0, t1), at.call(face, s1, t1)]
		for k in ([0, 1, 2, 2, 1, 3] if under else [0, 2, 1, 2, 3, 1]): out.append(q[k])
	return out
## Adds that roof, lacquered underneath, with a ridge beam and hooked ends.
static func roof(b: Shapes.Batch, x: float, y: float, z: float, wide: float, deep: float, tall: float, turn := 0.0, lift := 0.55, tile := "jadetile") -> void:
	b.add(tile, eaves(wide, deep, tall, lift), x, y, z, turn)
	var was := b.trim
	b.trim = true
	b.add("lacquer", eaves(wide, deep, tall, lift, true), x, y, z, turn)
	b.add("darklacquer", Shapes.box(wide * 0.42 + 0.3, 0.3, 0.34), x, y + tall - 0.1, z, turn)
	for s in [-1, 1]:
		var o := Vector2(s * (wide * 0.21 + 0.12), 0).rotated(-turn)
		b.add("gold", Shapes.cyl(0.2, 0.03, 0.85, 5), x + o.x, y + tall, z + o.y, turn, 0, -s * 0.55)
	# Gold seams trace the swept ridges. Tiny bells hang from each corner.
	if wide >= 5.0:
		for sx in [-1.0,1.0]:
			for sz in [-1.0,1.0]:
				var last := Vector3.ZERO
				for j in 6:
					var t := j/5.0
					var tip := Vector2(sx*wide*(0.5-0.29*t),sz*deep*0.5*(1-t)).rotated(-turn)
					var height := tall*(0.28*t+0.72*pow(t,1.7))+lift*(1-t)*(1-t)
					var cur := Vector3(x+tip.x,y+height,z+tip.y)
					if j>0: strut(b,"gold",last,cur,0.062,0.062,5)
					else:
						strut(b,"darkwood",cur,cur+Vector3.DOWN*0.38,0.025,0.025,4)
						b.add("gold",Shapes.cyl(0.155,0.067,0.22,7),cur.x,cur.y-0.56,cur.z)
						b.add("lacquer",Shapes.box(0.063,0.32,0.06),cur.x,cur.y-0.86,cur.z)
					last=cur
	b.trim = was
## Paper charms on a string between two points, sagging.
static func charms(b: Shapes.Batch, from: Vector3, to: Vector3, sag: float, every := 1.1) -> void:
	var was := b.trim
	b.trim = true
	var n := maxi(2, int(from.distance_to(to) / every))
	var last := from
	for i in range(1, n + 1):
		var k := float(i) / n
		var at := from.lerp(to, k) + Vector3.DOWN * sin(k * PI) * sag
		strut(b, "darklacquer", last, at, 0.03, 0.03, 4)
		if i < n: b.add("paper", Shapes.box(0.26, 0.72, 0.03), at.x, at.y - 0.74, at.z, atan2(to.x - from.x, to.z - from.z) + PI / 2 + 0.25 * sin(i * 2.0), 0, 0.1 * sin(i * 3.0))
		last = at
	b.trim = was
static func lantern(b: Shapes.Batch, x: float, y: float, z: float, s := 1.0) -> void: # hangs from y
	var was := b.trim
	b.trim = true
	b.add("darklacquer", Shapes.box(0.03, 0.3 * s, 0.03), x, y - 0.3 * s, z).add("gold", Shapes.cyl(0.2 * s, 0.2 * s, 0.09 * s, 8), x, y - 0.38 * s, z).add("redlantern", Shapes.cyl(0.24 * s, 0.36 * s, 0.24 * s, 9), x, y - 0.85 * s, z).add("redlantern", Shapes.cyl(0.36 * s, 0.24 * s, 0.24 * s, 9), x, y - 0.62 * s, z).add("gold", Shapes.cyl(0.18 * s, 0.18 * s, 0.07 * s, 8), x, y - 0.91 * s, z).add("lacquer", Shapes.box(0.07 * s, 0.34 * s, 0.07 * s), x, y - 1.24 * s, z)
	b.trim = was
## A stone lantern, for beside a path.
static func toro(b: Shapes.Batch, x: float, y: float, z: float, turn := 0.0) -> void:
	b.add("rock", Shapes.cyl(0.42, 0.34, 0.25, 6), x, y - 0.05, z, turn).add("rock", Shapes.cyl(0.17, 0.15, 0.9, 6), x, y + 0.2, z, turn).add("rock", Shapes.cyl(0.24, 0.4, 0.2, 6), x, y + 1.05, z, turn).add("redlantern", Shapes.cyl(0.24, 0.24, 0.36, 6), x, y + 1.25, z, turn).add("rock", Shapes.cyl(0.56, 0.1, 0.34, 6), x, y + 1.6, z, turn).add("jade", Shapes.blob(0.1, 1, 0), x, y + 1.98, z)
## A gate of red posts with a roof or two over the road. `turn` is the way the road runs.
func _gate(b: Shapes.Batch, x: float, z: float, turn: float, half := 3.1, big := false) -> void:
	var y := h(x, z)
	var side := Vector2(cos(turn), -sin(turn))
	for s in [-1, 1]:
		var p: Vector2 = Vector2(x, z) + side * s * half
		b.add("rock", Shapes.box(0.95, 0.7, 0.95), p.x, h(p.x, p.y) - 0.15, p.y, turn).add("lacquer", Shapes.cyl(0.32, 0.28, 4.8, 9), p.x, h(p.x, p.y) + 0.3, p.y)
		lantern(b, p.x - side.x * s * 0.75, y + 4.2, p.y - side.y * s * 0.75, 1.1)
		if big: roof(b, p.x + side.x * s * 0.5, y + 4.7, p.y + side.y * s * 0.5, 2.4, 1.9, 0.9, turn, 0.3)
	b.add("lacquer", Shapes.box(half * 2 + 1.3, 0.42, 0.42), x, y + 4.4, z, turn).add("lacquer", Shapes.box(half * 2 + 0.2, 0.3, 0.3), x, y + 3.55, z, turn).add("darklacquer", Shapes.box(2.1, 0.62, 0.16), x, y + 3.85, z, turn).add("gold", Shapes.box(1.7, 0.1, 0.2), x, y + 4.12, z, turn)
	roof(b, x, y + (5.3 if big else 4.8), z, half * 2 * (0.95 if big else 1.25), 2.3, 1.15, turn, 0.4)
	if big: b.add("lacquer", Shapes.box(2.6, 0.9, 0.4), x, y + 4.7, z, turn)
## A hall: stone footing, red posts, pale walls and a roof that turns up at the corners. o: "floors", "open" (no walls), "roof" (tile)
func _hall(b: Shapes.Batch, x: float, z: float, wide: float, deep: float, turn: float, o := {}) -> void:
	var y := h(x, z)
	var f := Vector2(sin(turn), cos(turn))
	var s := Vector2(cos(turn), -sin(turn))
	var put := func(tile: String, g: PackedVector3Array, side: float, up: float, out: float, rx := 0.0, rz := 0.0): b.add(tile, g, x + s.x * side + f.x * out, y + up, z + s.y * side + f.y * out, turn, rx, rz)
	put.call("flagstone", Shapes.box(wide + 1.6, 0.9, deep + 1.6), 0, -0.45, 0)
	put.call("flagstone", Shapes.box(2.4, 0.5, 0.9), 0, -0.3, deep / 2 + 1.1)
	var up := 0.45
	for k in o.get("floors", 1):
		var W: float = wide * (1.0 - k * 0.24)
		var D: float = deep * (1.0 - k * 0.24)
		var H: float = 3.0 - k * 0.5
		if not o.has("open"): put.call("plaster", Shapes.box(W - 0.5, H, D - 0.5), 0, up, 0)
		for a in [-1.0, -0.34, 0.34, 1.0]: for c in [-1, 1]: put.call("lacquer", Shapes.cyl(0.19, 0.17, H, 8), a * W / 2, up, c * D / 2)
		for c in [-1, 1]: put.call("lacquer", Shapes.cyl(0.19, 0.17, H, 8), c * W / 2, up, 0)
		b.trim = true
		for c in [-1, 1]:
			put.call("darklacquer", Shapes.box(W + 0.3, 0.26, 0.2), 0, up + H - 0.3, c * D / 2)
			put.call("darklacquer", Shapes.box(0.2, 0.26, D + 0.3), c * W / 2, up + H - 0.3, 0)
			if not o.has("open"): for a in [-0.67, 0.67]: # lattice windows
				put.call("lantern", Shapes.box(W * 0.24, H * 0.46, 0.08), a * W / 2, up + H * 0.32, c * (D / 2 - 0.22))
				for g in 4: put.call("lacquer", Shapes.box(0.06, H * 0.5, 0.1), a * W / 2 + (g - 1.5) * W * 0.07, up + H * 0.3, c * (D / 2 - 0.2))
				for g in 2: put.call("lacquer", Shapes.box(W * 0.26, 0.06, 0.1), a * W / 2, up + H * (0.44 + g * 0.2), c * (D / 2 - 0.19))
			for a in [-1, 1]: put.call("gold", Shapes.box(0.3, 0.3, 0.3), a * W / 2, up + H - 0.5, c * D / 2)
		if k == 0 and not o.has("open"):
			put.call("darklacquer", Shapes.box(1.7, 2.3, 0.12), 0, up, D / 2 - 0.2)
			for a in [-1, 1]:
				put.call("lacquer", Shapes.box(0.75, 2.15, 0.08), a * 0.4, up, D / 2 - 0.13)
				put.call("gold", Shapes.cyl(0.07, 0.07, 0.1, 8), a * 0.14, up + 1.1, D / 2 - 0.1, PI / 2)
		for a in [-1, 1]:
			var q: Vector2 = Vector2(x, z) + s * a * (W / 2 + 0.55) + f * (D / 2 + 0.55)
			lantern(b, q.x, y + up + H + 0.3, q.y, 0.9)
		b.trim = false
		roof(b, x, y + up + H, z, W + 2.6, D + 2.6, 1.9 if k == o.get("floors", 1) - 1 else 1.1, turn, 0.6, o.get("roof", "jadetile"))
		up += H + (0.85 if k < o.get("floors", 1) - 1 else 0.0)
	b.trim = false
func _lay(b: Shapes.Batch, solid := true) -> void:
	if solid: w.harden(b)
	w.add_child(b.node())
func _light(x: float, y: float, z: float, c: String, reach := 11.0, strong := 1.2) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(c)
	l.omni_range = reach
	l.light_energy = strong
	l.position = Vector3(x, y, z)
	w.add_child(l)

# ---------- Jadebrook ----------
func _town() -> void:
	var b := Shapes.Batch.new()
	var y := 1.0
	_hall(b, -84, -14.5, 9.5, 6.5, 0, {"floors": 3})
	_hall(b, -66.5, 15.5, 7, 6, -2.2, {})
	_hall(b, -83, 26.5, 8.5, 6, PI, {"floors": 2})
	_hall(b, -104.5, 19, 6.5, 5.5, 2.0, {})
	_hall(b, -64.5, -8.5, 6, 5.5, -1.1, {"roof": "slate"})
	# Mei Lin's forge: open at the front, with a round kiln
	var x := WorldMap.SMITH.x
	var z := WorldMap.SMITH.y
	var X := x - 3.0
	var Z := z - 3.4
	b.add("flagstone", Shapes.box(8.6, 0.3, 6.8), X, y - 0.16, Z).add("plaster", Shapes.box(8.2, 3.2, 0.4), X, y, Z - 3.1)
	for p in [[-4, 3], [4, 3], [4, -3], [-4, -3]]: b.add("lacquer", Shapes.cyl(0.22, 0.2, 3.3, 8), X + p[0], y, Z + p[1])
	roof(b, X, y + 3.3, Z, 10.6, 8.6, 2.2, 0, 0.7)
	b.add("rock", Shapes.cyl(1.4, 1.2, 1.1, 10), X - 2, y, Z - 1.6).add("ember", Shapes.cyl(0.9, 0.85, 0.2, 10), X - 2, y + 1.02, Z - 1.6).add("brick", Shapes.cyl(1.1, 0.5, 1.6, 10), X - 2, y + 1.7, Z - 2.0)
	b.add("metal", Shapes.box(1.2, 0.35, 0.55), x + 1.5, y + 0.75, z - 1.1).add("metal", Shapes.box(0.5, 0.4, 0.4), x + 1.5, y + 0.4, z - 1.1).add("darkwood", Shapes.cyl(0.45, 0.4, 0.45, 8), x + 1.5, y - 0.02, z - 1.1)
	for i in 3: b.add("jade", Shapes.cyl(0.24, 0.36, 0.7, 9), X + 1.6 + i * 0.8, y, Z - 2.4)
	w.forge = OmniLight3D.new()
	w.forge.position = Vector3(X - 2, y + 2, Z - 0.3)
	w.forge.light_color = Color("#ff8a3c")
	w.forge.omni_range = 9
	w.add_child(w.forge)
	w._smoke_at = Vector3(X - 2, y + 6.2, Z - 1.6)
	# A bell in a frame, a koi pond, and tea set out for somebody
	for s in [-1, 1]: b.add("lacquer", Shapes.cyl(0.17, 0.15, 3.2, 8), -72 + s * 1.2, y - 0.1, 24)
	b.add("lacquer", Shapes.box(3.2, 0.3, 0.3), -72, y + 2.9, 24).add("copper", Shapes.cyl(0.72, 0.5, 1.25, 12), -72, y + 1.35, 24).add("copper", Shapes.cyl(0.5, 0.2, 0.25, 12), -72, y + 2.6, 24)
	roof(b, -72, y + 3.2, 24, 4.4, 2.4, 1.0, 0, 0.35)
	b.add("flagstone", Shapes.cyl(2.5, 2.4, 0.55, 12), -96.5, y - 0.1, 8.5)
	b.trim = true
	for i in 5: b.add("leaf", Shapes.cyl(0.34, 0.34, 0.03, 8), -96.5 + cos(i * 1.9) * 1.3, y + 0.49, 8.5 + sin(i * 1.9) * 1.3)
	b.trim = false
	b.add("rock", Shapes.blob(0.45, 1.5, 0), -96.5, y + 0.5, 8.5) # the pond: koi, a stone in the middle, and a roof to keep the rain out
	for i in 4:
		var a := i * PI / 2 + PI / 4
		b.add("lacquer", Shapes.cyl(0.17, 0.15, 3.2, 8), -96.5 + cos(a) * 2.9, y - 0.1, 8.5 + sin(a) * 2.9)
	for s in [-1, 1]: b.add("darklacquer", Shapes.box(4.5, 0.24, 0.2), -96.5, y + 2.85, 8.5 + s * 2.05).add("darklacquer", Shapes.box(0.2, 0.24, 4.5), -96.5 + s * 2.05, y + 2.85, 8.5)
	roof(b, -96.5, y + 3.1, 8.5, 6.4, 6.4, 1.7, 0, 0.5)
	for s in [-1, 1]: charms(b, Vector3(-96.5 - 2.05, y + 2.8, 8.5 + s * 2.05), Vector3(-96.5 + 2.05, y + 2.8, 8.5 + s * 2.05), 0.45, 0.7)
	for q in [[-71, 6, 0.3], [-98, -1.5, 1.2]]:
		b.add("darklacquer", Shapes.cyl(0.14, 0.3, 0.6, 7), q[0], y, q[1]).add("lacquer", Shapes.cyl(0.95, 0.95, 0.1, 10), q[0], y + 0.6, q[1]).add("jade", Shapes.blob(0.17, 0.9, 1), q[0], y + 0.82, q[1])
		for i in 3: b.add("lacquer", Shapes.cyl(0.3, 0.26, 0.4, 8), q[0] + cos(i * 2.1 + q[2]) * 1.35, y, q[1] + sin(i * 2.1 + q[2]) * 1.35)
	# The wall, white with a tiled cap, and round as the moon at the two roads
	for i in 56:
		var a := i * TAU / 56
		var px := -84 + cos(a) * 26
		var pz := 6 + sin(a) * 26
		if WorldMap.path_dist(px, pz) < 4.4: continue
		var Y := h(px, pz)
		b.add("plaster", Shapes.box(3.0, 2.0, 0.4), px, Y - 0.4, pz, PI / 2 - a).add("jadetile", Shapes.roof(0.95, 0.42, 3.05), px, Y + 1.6, pz, -a).add("lacquer", Shapes.box(3.0, 0.14, 0.44), px, Y + 1.46, pz, PI / 2 - a)
		if i % 4 == 0: b.add("rock", Shapes.box(0.6, 2.5, 0.6), px, Y - 0.4, pz, PI / 2 - a).add("redlantern", Shapes.cyl(0.2, 0.2, 0.4, 6), px, Y + 2.1, pz)
	_gate(b, -110.5, 8, PI / 2, 3.2, true)
	_gate(b, -58, 9.6, PI / 2 - 0.3, 3.2, true)
	_gate(b, -90.5, -19.5, 0.2, 2.9)
	_gate(b, -92.5, 31, -0.3, 2.9)
	# Charms and lanterns strung over the square
	for q in [[-84, -10, -71, 1], [-71, 10, -76, 21], [-92, 22, -99, 12], [-98, -4, -90, -10]]:
		charms(b, Vector3(q[0], y + 4.6, q[1]), Vector3(q[2], y + 4.4, q[3]), 0.9)
		for k in 3: lantern(b, lerpf(q[0], q[2], 0.25 + k * 0.25), y + 4.1 - sin((0.25 + k * 0.25) * PI) * 0.9, lerpf(q[1], q[3], 0.25 + k * 0.25), 0.8)
	_lay(b)
	for q in [[-84, -8, "#ffb070"], [-70, 8, "#ffb070"], [-84, 20, "#ff9a60"], [-98, 10, "#8affc8"]]: _light(q[0], y + 3.2, q[1], q[2], 12, 1.1)

# ---------- The shrine ----------
func _shrine() -> void:
	var b := Shapes.Batch.new()
	var y := 2.4
	# a stepped platform and an open hall, with the incense burner in front
	for i in 3: b.add("flagstone", Shapes.box(13.0 - i * 1.6, 0.34, 11.0 - i * 1.6), 66, y - 0.05 + i * 0.33, 36)
	for p in [[-1, -1], [1, -1], [-1, 1], [1, 1]]:
		for k in [[4.1, 3.2], [1.4, 3.2]]: b.add("lacquer", Shapes.cyl(0.3, 0.26, 4.4, 9), 66 + p[0] * k[0], y + 0.9, 36 + p[1] * k[1])
	b.trim = true
	for c in [-1, 1]: b.add("darklacquer", Shapes.box(9.0, 0.4, 0.3), 66, y + 4.8, 36 + c * 3.2).add("darklacquer", Shapes.box(0.3, 0.4, 6.8), 66 + c * 4.1, y + 4.8, 36).add("gold", Shapes.box(9.0, 0.12, 0.34), 66, y + 4.72, 36 + c * 3.2)
	b.trim = false
	roof(b, 66, y + 5.2, 36, 12.6, 10.4, 1.5, 0, 0.9)
	b.add("lacquer", Shapes.box(5.0, 1.7, 3.6), 66, y + 6.1, 36)
	roof(b, 66, y + 7.7, 36, 8.6, 6.8, 2.6, 0, 0.9)
	b.add("jade", Shapes.cyl(0.9, 0.7, 0.8, 10), 66, y + 0.95, 36).add("gold", Shapes.cyl(0.55, 0.85, 0.7, 10), 66, y + 1.75, 36).add("ember", Shapes.cyl(0.6, 0.5, 0.1, 10), 66, y + 2.4, 36)
	for i in 4: lantern(b, 66 + [-3.4, 3.4, -3.4, 3.4][i], y + 5.1, 36 + [-4.2, -4.2, 4.2, 4.2][i], 1.5)
	# a stone for each guardian, in its own color, and a gate beyond it
	for q in [[48.5, 36, PI / 2, "#eef0ff"], [83.5, 36, PI / 2, "#3fae7a"], [66, 53.5, 0.0, "#e0502f"], [66, 18.5, 0.0, "#4a4870"]]:
		var out := Vector2(q[0] - 66, q[1] - 36).normalized()
		for s in [-1, 1]:
			var p: Vector2 = Vector2(q[0], q[1]) + out.orthogonal() * s * 3.6 - out * 4
			b.add("rock", Shapes.box(1.4, 1.1, 1.4), p.x, h(p.x, p.y) - 0.15, p.y, q[2]).add("gold", Shapes.box(1.46, 0.14, 1.46), p.x, h(p.x, p.y) + 0.72, p.y, q[2])
			var tint := Shapes.Batch.new()
			tint.add("x", Shapes.blob(0.52, 0.95, 1), p.x, h(p.x, p.y) + 1.5, p.y).add("x", Shapes.cyl(0.5, 0.3, 0.8, 8), p.x, h(p.x, p.y) + 0.85, p.y).add("x", Shapes.cyl(0.14, 0.02, 0.5, 5), p.x - 0.25, h(p.x, p.y) + 1.85, p.y, 0, 0, 0.3).add("x", Shapes.cyl(0.14, 0.02, 0.5, 5), p.x + 0.25, h(p.x, p.y) + 1.85, p.y, 0, 0, -0.3)
			var m := MeshInstance3D.new()
			m.mesh = tint.mesh({"x": Shapes.tinted("plaster", Color(q[3]))})
			w.add_child(m)
			w.pillar(p.x, p.y, 0.85, y - 1, y + 2.4)
	_gate(b, 35.5, 36.5, PI / 2, 3.4, true)
	_gate(b, 62, 64.5, 0.7, 3.1)
	for i in 20: # lanterns round the circle
		var a := i * TAU / 20 + 0.157
		var p := Vector2(66, 36) + Vector2.from_angle(a) * 22.8
		if WorldMap.path_dist(p.x, p.y) < 2.6 or WorldMap.land.SPRINGS.any(func(s): return p.distance_to(Vector2(s[0], s[1])) < s[2] + 1.2): continue
		toro(b, p.x, h(p.x, p.y), p.y, a)
	for s in WorldMap.land.SPRINGS: # rocks round each pool, with a way in
		var gap := atan2(36.0 - s[1], 66.0 - s[0])
		var n := int(s[2] * 4.2)
		for i in n:
			var a := i * TAU / n
			if absf(angle_difference(a, gap)) < 0.55: continue
			var k := 0.5 + 0.35 * fmod(i * 0.618, 1.0)
			b.add("rock" if i % 3 else "moss", Shapes.blob(k, 0.85, 0), s[0] + cos(a) * s[2], y + 0.05, s[1] + sin(a) * s[2], i)
		if s[2] > 3: bamboo(b, Vector3(s[0] - cos(gap) * (s[2] + 1.1), y, s[1] - sin(gap) * (s[2] + 1.1)), 4, 0.6, s[0])
	_lay(b)
	_light(66, y + 4.2, 36, "#ffb86a", 15, 1.3)
	for s in WorldMap.land.SPRINGS: if s[2] > 3.7: _light(s[0], y + 2.2, s[1], "#7dffe0", 9, 0.8)

# ---------- The pond ----------
func _pond() -> void:
	var b := Shapes.Batch.new()
	var y := 0.35
	# a crooked boardwalk out to a tea pavilion, because spirits can't turn corners
	for q in [[10, 26.5, 1.1, 3.0], [8.1, 23.2, 3.0, 1.1], [6.2, 19.6, 1.1, 2.8], [8.1, 16.6, 3.0, 1.1], [10, 14.4, 1.1, 2.0]]:
		b.add("planks", Shapes.box(q[2] * 2, 0.18, q[3] * 2), q[0], y - 0.18, q[1])
		for s in [-1, 1]: for e in [-1, 1]: b.add("lacquer", Shapes.cyl(0.13, 0.13, 4.2, 6), q[0] + s * (q[2] - 0.1), y - 3.4, q[1] + e * (q[3] - 0.1))
	b.add("planks", Shapes.box(7.4, 0.22, 7.0), 10, y - 0.16, 9.4)
	for p in [[-3.3, -3.1], [3.3, -3.1], [-3.3, 3.1], [3.3, 3.1]]:
		b.add("lacquer", Shapes.cyl(0.2, 0.18, 9.0, 8), 10 + p[0], y - 5.8, 9.4 + p[1])
		lantern(b, 10 + p[0] * 1.25, y + 3.2, 9.4 + p[1] * 1.25, 1.0)
	for s in [-1, 1]: b.add("lacquer", Shapes.box(0.12, 0.7, 6.2), 10 + s * 3.3, y + 0.05, 9.4)
	b.add("lacquer", Shapes.box(6.6, 0.7, 0.12), 10, y + 0.05, 6.3)
	roof(b, 10, y + 3.2, 9.4, 9.8, 9.4, 2.6, 0, 0.9)
	b.trim = true
	for i in 46: # lotus pads, and a few in flower
		var a := i * 2.4
		var d := 9.0 + fmod(i * 1.37, 10.5)
		var x := 10 + cos(a) * d
		var z := 4 + sin(a) * d
		if h(x, z) > WorldMap.WATER - 0.3 or (absf(x - 9) < 4.5 and z > 3): continue
		b.add("leaf", Shapes.cyl(0.5 + 0.25 * (i % 3), 0.5 + 0.25 * (i % 3), 0.04, 9), x, WorldMap.WATER + 0.04, z, a)
		if i % 4 == 0: for k in 6: b.add("plaster", Shapes.cyl(0.13, 0.02, 0.42, 4), x + cos(k * 1.05) * 0.12, WorldMap.WATER + 0.08, z + sin(k * 1.05) * 0.12, -k * 1.05, 0, -0.5)
	b.trim = false
	_lay(b)
	_light(10, y + 2.6, 9.4, "#ffb070", 11, 1.0)

# ---------- The tree that holds the sky up ----------
func _jianmu() -> void:
	var b := Shapes.Batch.new()
	var C: Vector2 = WorldMap.land.TREE
	var y := 2.0
	var g: float = WorldMap.land.GIRTH
	for i in 9: b.add("giantbark", Shapes.cyl(g * (1.0 - i * 0.035), g * (0.965 - i * 0.035), 4.6, 18), C.x, y - 1 + i * 4.5, C.y, i * 0.2)
	for i in 16:
		var a := i * TAU / 16
		var d := Vector3(cos(a), 0, sin(a))
		var foot := Vector3(C.x, y, C.y)
		strut(b, "giantbark", foot + d * (g - 1.2) + Vector3.UP * 16, foot + d * (g + 2.2) + Vector3.UP * 1.5, 1.1, 2.3, 7)
		var far: Vector3 = foot + d * (g + 9.0 + 3.0 * (i % 3))
		far.y = h(far.x, far.z) - 0.6
		root(b, foot + d * (g + 1.4) + Vector3.UP * 1.0, far, 2.0, 0.9 + 0.4 * (i % 2))
	for i in 11: # boughs as thick as other trees
		var a := i * TAU / 11 + 0.3
		var d := Vector3(cos(a), 0, sin(a))
		var at := Vector3(C.x, y + 25 + (i % 3) * 2, C.y)
		strut(b, "giantbark", at + d * (g * 0.7), at + d * (g + 17) + Vector3.UP * 7, 2.4, 0.9, 7)
	# a door nobody has the key to: the way in is the portal in the square
	b.add("lacquer", Shapes.box(0.8, 6.4, 5.4), C.x - g - 1.0, y, C.y).add("gold", Shapes.box(0.2, 6.0, 0.2), C.x - g - 1.45, y + 0.1, C.y).add("gold", Shapes.cyl(0.85, 0.85, 0.2, 14), C.x - g - 1.4, y + 3.0, C.y, 0, 0, PI / 2).add("jade", Shapes.cyl(0.45, 0.45, 0.3, 12), C.x - g - 1.42, y + 3.0, C.y, 0, 0, PI / 2)
	roof(b, C.x - g - 1.6, y + 6.4, C.y, 9.0, 4.6, 2.0, PI / 2, 0.8)
	for s in [-1, 1]:
		b.add("lacquer", Shapes.cyl(0.42, 0.36, 6.4, 9), C.x - g - 2.8, y, C.y + s * 3.3)
		toro(b, C.x - g - 6, h(C.x - g - 6, C.y + s * 3.6), C.y + s * 3.6)
	charms(b, Vector3(C.x - g - 2.9, y + 5.2, C.y - 3.2), Vector3(C.x - g - 2.9, y + 5.2, C.y + 3.2), 1.3, 0.7)
	for i in 10: # a rope of charms as thick as your leg, all the way round
		var a := i * TAU / 10
		var q := (i + 1) * TAU / 10
		charms(b, Vector3(C.x + cos(a) * (g + 0.5), y + 11, C.y + sin(a) * (g + 0.5)), Vector3(C.x + cos(q) * (g + 0.5), y + 11, C.y + sin(q) * (g + 0.5)), 0.7, 1.2)
	_lay(b)
	w.pillar(C.x, C.y, g, y - 3, y + 40)
	_light(C.x - g - 5, y + 3.5, C.y, "#8affc0", 13, 1.2)

# ---------- The two arenas ----------
func _foxfire() -> void:
	var b := Shapes.Batch.new()
	var q := WorldMap.region("foxfire")
	for i in 22: # ice standing where other glades have flowers, and a ring of stones
		var a := i * TAU / 22
		var d: float = q.r * (0.95 + 0.07 * (i % 3))
		var x: float = q.x + cos(a) * d
		var z: float = q.z + sin(a) * d
		if WorldMap.path_dist(x, z) < 3.4: continue
		var y := h(x, z)
		for k in 3: b.add("stonegem" if k == 1 else "ice", Shapes.cyl(0.5 - k * 0.1, 0.04, 2.6 + fmod(i * 1.7, 2.6) - k * 0.7, 5), x + (k - 1) * 0.6, y - 0.3, z + (k % 2) * 0.5, a + k, 0.12 * (k - 1), 0.22 * (k - 1))
		if i % 4 == 0: toro(b, x - cos(a) * 2.2, h(x - cos(a) * 2.2, z - sin(a) * 2.2), z - sin(a) * 2.2)
	for i in 26:
		var a := i * 2.4
		var d := 3.0 + fmod(i * 1.63, 14.0)
		b.trim = true
		b.add("snow", Shapes.blob(0.8 + fmod(i * 0.37, 1.1), 0.1, 1), q.x + cos(a) * d, h(q.x + cos(a) * d, q.z + sin(a) * d), q.z + sin(a) * d, a)
		b.trim = false
	_lay(b)
	for s in [-1, 1]: _light(q.x + s * 8, h(q.x, q.z) + 3, q.z, "#8fd8ff", 15, 1.1)

func _galecrest() -> void:
	var b := Shapes.Batch.new()
	var q := WorldMap.region("galecrest")
	for i in 18:
		var a := i * TAU / 18 + 0.1
		var x: float = q.x + cos(a) * q.r
		var z: float = q.z + sin(a) * q.r
		if WorldMap.path_dist(x, z) < 3.6: continue
		var y := h(x, z)
		if i % 3 == 0: # banner poles, and what the wind has left on them
			b.add("lacquer", Shapes.cyl(0.2, 0.14, 7.5, 7), x, y - 0.4, z).add("gold", Shapes.blob(0.26, 1.2, 0), x, y + 7.2, z)
			b.trim = true
			for k in 5: b.add("lacquer" if k % 2 else "gold", Shapes.box(0.75, 1.0, 0.05), x + 0.45 + k * 0.7, y + 5.9 + sin(k * 0.9) * 0.3, z + k * 0.12, 0.15, 0, 0.1 * sin(k * 1.4))
			b.trim = false
			w.pillar(x, z, 0.5, y - 1, y + 6)
		else:
			b.add("flagstone", Shapes.box(3.4, 1.5 + 0.7 * sin(i * 2.1), 1.1), x, y - 0.5, z, PI / 2 - a)
	for s in [[-9, -7], [8, -9], [10, 7], [-7, 10]]: # something solid to put your back against
		b.add("rock", Shapes.box(1.9, 3.6, 1.9), q.x + s[0], h(q.x + s[0], q.z + s[1]) - 0.3, q.z + s[1], s[0]).add("gold", Shapes.box(2.0, 0.2, 2.0), q.x + s[0], h(q.x + s[0], q.z + s[1]) + 2.7, q.z + s[1], s[0]).add("jade", Shapes.blob(0.5, 1.1, 1), q.x + s[0], h(q.x + s[0], q.z + s[1]) + 3.7, q.z + s[1])
	_lay(b)
	for s in [-1, 1]: _light(q.x + s * 8, h(q.x, q.z) + 4, q.z, "#ffe0a0", 15, 1.0)

# ---------- Talisman Hollow ----------
func _hollow() -> void:
	var b := Shapes.Batch.new()
	var q := WorldMap.region("hollow")
	for i in 20:
		var a := i * 2.4
		var d := 5.0 + fmod(i * 2.17, 20.0)
		var x: float = q.x + cos(a) * d
		var z: float = q.z + sin(a) * d
		if WorldMap.path_dist(x, z) < 2.6: continue
		var y := h(x, z)
		if i % 4 == 0: # a hut on roots, with its lamp lit
			for k in 4: strut(b, "darkwood", Vector3(x + cos(k * 1.57) * 1.7, y - 0.3, z + sin(k * 1.57) * 1.7), Vector3(x + cos(k * 1.57) * 0.8, y + 2.0, z + sin(k * 1.57) * 0.8), 0.2, 0.16, 6)
			b.add("darkwood", Shapes.box(2.7, 1.7, 2.5), x, y + 1.9, z, a).add("lantern", Shapes.box(0.6, 0.6, 2.56), x, y + 2.4, z, a)
			roof(b, x, y + 3.5, z, 4.6, 4.2, 1.9, a, 0.5, "slate")
			for k in 4: lantern(b, x + cos(k * 1.57 + 0.8) * 2.2, y + 3.5, z + sin(k * 1.57 + 0.8) * 2.2, 0.6)
			w.pillar(x, z, 1.5, y - 1, y + 4)
		elif i % 4 == 2: # a pole of charms
			b.add("darklacquer", Shapes.cyl(0.12, 0.1, 3.4, 6), x, y - 0.2, z).add("darklacquer", Shapes.box(1.7, 0.1, 0.1), x, y + 2.9, z, a)
			b.trim = true
			for k in 4: b.add("paper", Shapes.box(0.28, 0.85, 0.03), x + cos(a) * (k - 1.5) * 0.44, y + 2.0 - 0.1 * (k % 2), z - sin(a) * (k - 1.5) * 0.44, a, 0.08 * sin(k * 2.0))
			b.trim = false
			w.pillar(x, z, 0.25, y - 1, y + 3)
		else: b.add("bone" if i % 3 else "jade", Shapes.blob(0.35, 0.9, 0), x, y + 0.15, z, a)
	_lay(b)
	for s in [[-10, 4], [9, -6], [2, 14]]: _light(q.x + s[0], h(q.x + s[0], q.z + s[1]) + 2.6, q.z + s[1], "#b08aff", 13, 1.0)

# ---------- Out of the way ----------
func _corners() -> void:
	var b := Shapes.Batch.new()
	_hall(b, -32, -133, 6, 5, 0.4, {"roof": "slate"})
	var k := Vector3(-38.5, h(-38.5, -127), -127)
	b.add("rock", Shapes.cyl(0.8, 0.7, 0.4, 9), k.x, k.y - 0.05, k.z).add("ember", Shapes.cyl(0.45, 0.4, 0.12, 8), k.x, k.y + 0.32, k.z).add("copper", Shapes.blob(0.34, 0.85, 1), k.x, k.y + 0.75, k.z)
	_hall(b, 32, 131, 8.5, 6, PI - 0.3, {"open": true})
	for i in 4:
		var q := Vector2(30 + (i % 2) * 4, 130 + (i / 2) * 2.4)
		b.add("lacquer", Shapes.box(1.3, 0.4, 0.9), q.x, h(32, 131) + 0.45, q.y, 0.2).add("jade", Shapes.cyl(0.1, 0.14, 0.15, 7), q.x, h(32, 131) + 0.85, q.y)
	# a stump as wide as a house. Shelf fungus goes round and up it, near enough to a staircase
	var s := Vector2(-132, -36)
	var y := h(s.x, s.y)
	b.add("giantbark", Shapes.cyl(4.6, 3.7, 9.1, 14), s.x, y - 0.5, s.y).add("heartwood", Shapes.cyl(3.6, 3.6, 0.1, 14), s.x, y + 8.55, s.y)
	w.pillar(s.x, s.y, 3.75, y - 1, y + 8.6)
	for i in 9:
		var a := 0.4 + i * 0.56
		var d := 5.0 - i * 0.05
		b.add("plaster" if i % 2 else "lacquer", Shapes.cyl(1.15, 1.35, 0.3, 9), s.x + cos(a) * d, y + 0.65 + i * 0.92, s.y + sin(a) * d)
		w.pillar(s.x + cos(a) * d, s.y + sin(a) * d, 1.3, y + 0.55 + i * 0.92, y + 0.95 + i * 0.92)
	for i in 7: root(b, Vector3(s.x + cos(i * 0.9) * 4.2, y + 0.6, s.y + sin(i * 0.9) * 4.2), Vector3(s.x + cos(i * 0.9) * 8.5, h(s.x + cos(i * 0.9) * 8.5, s.y + sin(i * 0.9) * 8.5) - 0.3, s.y + sin(i * 0.9) * 8.5), 0.7, 0.5)
	_lay(b)

# ---------- The forest ----------
## One of the great trees, 34 meters to the first leaf that matters. The base sits at the origin.
static func giant_mesh(kind: int) -> ArrayMesh:
	var b := Shapes.Batch.new()
	var was := Vector3.DOWN * 1.5
	var thick := 2.5
	for i in 8:
		var at := Vector3(sin(i * 0.9 + kind * 2.0) * 0.5, i * 5.2 + 3.0, cos(i * 0.7 + kind) * 0.5)
		strut(b, "giantbark", was, at, thick, thick * 0.9, 10)
		thick *= 0.9
		was = at
	for i in 8: # roots like walls, running out from the trunk
		var a := i * TAU / 8 + kind
		var d := Vector3(cos(a), 0, sin(a))
		strut(b, "giantbark", d * 1.3 + Vector3.UP * (5.0 + i % 3), d * 2.9 + Vector3.UP * 1.0, 0.45, 0.95, 6)
		root(b, d * 2.5 + Vector3.UP * 0.9, d * (5.6 + (i * 3 + kind) % 4) + Vector3(0, -1.0, 0) + d.rotated(Vector3.UP, 0.5) * 0.9, 0.95, 0.5)
	for i in 7: # boughs, and a cloud of leaves on each
		var a := i * TAU / 7 + kind * 0.7
		var d := Vector3(cos(a), 0, sin(a))
		var from := Vector3.UP * (19.0 + (i % 4) * 3.4)
		var to := from + d * (7.5 + i % 3) + Vector3.UP * 4.5
		strut(b, "giantbark", from, to, 0.85, 0.35, 6)
		for k in 3: b.add(["leaf", "pine", "pine"][(i + k + kind) % 3], Shapes.blob(3.3 - k * 0.5, 0.6, 1), to.x + cos(a + k * 2.0) * 2.0, to.y + 0.6 + k * 1.1, to.z + sin(a + k * 2.0) * 2.0, i + k)
		# A lower tier of mossy shelves and amber shelf fungi below the canopy.
		var ledge := d*2.05 + Vector3.UP*(2.9+fmod(i*1.73+kind,5.0))
		b.add("moss",Shapes.blob(1.09,0.36,0),ledge.x,ledge.y,ledge.z)
		for j in 3:
			var cap := ledge+d.rotated(Vector3.UP,j*0.74-0.74)*0.81+Vector3.UP*(0.32*j)
			b.add("copper",Shapes.blob(0.48,0.27,0),cap.x,cap.y,cap.z)
			b.add("amber",Shapes.blob(0.41,0.13,0),cap.x,cap.y-0.09,cap.z)
		for k in 3: # creepers hanging back down
			var o := from.lerp(to, 0.4 + k * 0.25)
			for j in 5:
				var a2 := j*2.4+a
				b.add("bambooleaf",Shapes.box(0.51,0.07,0.19),o.x+0.22*cos(a2),o.y-1.1-j*0.92,o.z-0.22*sin(a2),a2,0,-0.5)
			b.add("moss", Shapes.cyl(0.03, 0.09, 5.0 + (i + k) % 5, 4), o.x, o.y - 5.0 - (i + k) % 5, o.z)
	for i in 6: b.add("pine", Shapes.blob(4.6, 0.6, 1), cos(i * 1.05) * 5.5, 36.5 + i % 2, sin(i * 1.05) * 5.5, i)
	return b.mesh()

var _trunks: Array[Vector2] = []
func _giants() -> void:
	var put := [[], [], []]
	var ropes := Shapes.Batch.new()
	for i in 2600:
		if _trunks.size() >= 84: break
		var p := Vector2(r(-150, 150), r(-150, 150))
		if WorldMap.path_dist(p.x, p.y) < 8.5 or WorldMap.slope(p.x, p.y) > 0.9 or h(p.x, p.y) < 0.4 or WorldMap.near_cave(p.x, p.y): continue
		if p.distance_to(Vector2(WorldMap.TOWN.x, WorldMap.TOWN.z)) < 33 or p.distance_to(WorldMap.LAKE) < 32: continue
		if WorldMap.REGIONS.any(func(q): return p.distance_to(Vector2(q.x, q.z)) < (q.r + 4.0 if q.id in ["shrine", "foxfire", "galecrest", "jianmu", "moongate", "hermitage", "teahouse", "ladder"] else q.r * 0.55)): continue
		if (WorldMap.STONES + WorldMap.CHESTS + WorldMap.PORTALS).any(func(q): return p.distance_to(Vector2(q.x, q.z)) < 11): continue
		if _trunks.any(func(q): return q.distance_to(p) < 21.0): continue
		_trunks.append(p)
		var s := r(1.05, 1.65)
		put[i % 3].append(Transform3D(Basis(Vector3.UP, r() * TAU).scaled(Vector3(s, lerpf(1.0, s, 0.3), s)), Vector3(p.x, h(p.x, p.y), p.y)))
		w.pillar(p.x, p.y, 2.9 * s, h(p.x, p.y) - 2, h(p.x, p.y) + 30)
	for k in 3: w._many(giant_mesh(k), put[k])
	for i in _trunks.size(): for j in range(i + 1, _trunks.size()): # a charmed rope from one to the next, here and there
		var d := _trunks[i].distance_to(_trunks[j])
		if d > 25 or (i + j) % 3: continue
		var a := Vector3(_trunks[i].x, h(_trunks[i].x, _trunks[i].y) + 7.5, _trunks[i].y)
		var z := Vector3(_trunks[j].x, h(_trunks[j].x, _trunks[j].y) + 7.5, _trunks[j].y)
		charms(ropes, a.move_toward(z, 2.2), z.move_toward(a, 2.2), 2.2, 1.5)
	w.add_child(ropes.node())

## Lanterns, charm posts and roots along the roads.
func _roads() -> void:
	var b := Shapes.Batch.new()
	for path in WorldMap.PATHS:
		for j in path.size() - 1:
			var a := Vector2(path[j][0], path[j][1])
			var z := Vector2(path[j + 1][0], path[j + 1][1])
			var n := int(a.distance_to(z) / 11.0)
			for i in n:
				var p := a.lerp(z, (i + 0.5) / n)
				var side := (z - a).normalized().orthogonal() * (3.0 if i % 2 else -3.0)
				var q := p + side
				if q.distance_to(Vector2(WorldMap.TOWN.x, WorldMap.TOWN.z)) < 28 or WorldMap.path_dist(q.x, q.y) < 1.9 or q.distance_to(Vector2(66, 36)) < 26 or h(q.x, q.y) < WorldMap.WATER + 0.8: continue
				if (WorldMap.STONES + WorldMap.PORTALS).any(func(s): return q.distance_to(Vector2(s.x, s.z)) < 4): continue
				if (i + j) % 3: toro(b, q.x, h(q.x, q.y), q.y, i)
				else:
					b.add("lacquer", Shapes.cyl(0.13, 0.11, 3.1, 7), q.x, h(q.x, q.y) - 0.2, q.y).add("lacquer", Shapes.box(1.1, 0.12, 0.12), q.x, h(q.x, q.y) + 2.7, q.y, j)
					lantern(b, q.x + cos(j) * 0.45, h(q.x, q.y) + 2.7, q.y - sin(j) * 0.45, 0.9)
					b.trim = true
					b.add("paper", Shapes.box(0.26, 0.75, 0.03), q.x - cos(j) * 0.4, h(q.x, q.y) + 1.9, q.y + sin(j) * 0.4, j)
					b.trim = false
	_lay(b)

func _free(x: float, z: float, room: float) -> bool:
	var at := Vector2(x, z)
	if WorldMap.near_cave(x, z) or WorldMap.slope(x, z) > 0.85 or h(x, z) < WorldMap.WATER + 0.9 or at.distance_to(Vector2(WorldMap.TOWN.x, WorldMap.TOWN.z)) < 28.5: return false
	if (WorldMap.STONES + WorldMap.CHESTS + WorldMap.PORTALS).any(func(q): return at.distance_to(Vector2(q.x, q.z)) < 5.5): return false
	return not _trunks.any(func(q): return q.distance_to(at) < 3.6 + room)

func _thicket() -> void:
	var b := Shapes.Batch.new()
	var used: Array[Vector2] = []
	var open := ["shrine", "foxfire", "galecrest", "moongate", "hermitage", "teahouse", "ladder"].map(WorldMap.region)
	for i in 3400:
		var x := r(-150, 150)
		var z := r(-150, 150)
		var at := Vector2(x, z)
		if WorldMap.path_dist(x, z) < 3.3 or not _free(x, z, 1.0) or open.any(func(q): return at.distance_to(Vector2(q.x, q.z)) < q.r + 0.5): continue
		var grove := at.distance_to(Vector2(-44, -66)) < 32
		var weald := at.distance_to(Vector2(34, -98)) < 33
		if used.any(func(q): return q.distance_squared_to(at) < (16.0 if grove else 26.0)): continue
		if r() > (0.8 if grove else 0.34): continue
		used.append(at)
		var y := h(x, z)
		var k := r()
		var s := r(0.85, 1.3)
		var t := Transform3D(Basis(Vector3.UP, r() * TAU).scaled(Vector3.ONE * s), Vector3(x, y, z))
		var clump := WorldMap.noise(x * 0.05 + 9, z * 0.05) > 0.52
		if grove or (clump and k < 0.75): w.grove.plant("bamboo", t, w.pillar(x, z, 0.6 * s, y - 1, y + 5))
		elif (at.distance_to(Vector2(-3, -69)) < 36 or at.distance_to(Vector2(112, -108)) < 40) and k < 0.6: w.grove.plant("heavenwood", t, w.pillar(x, z, 0.34 * s, y - 1, y + 3 * s))
		elif weald and k < 0.5 or k > 0.94 or at.distance_to(Vector2(114, 112)) < 34 and k < 0.6: w.grove.plant("spiritwood", t, w.pillar(x, z, 0.34 * s, y - 1, y + 3 * s))
		elif k < 0.55: w.grove.plant("camphor", t, w.pillar(x, z, 0.34 * s, y - 1, y + 3 * s))
		elif k < 0.8: # roots breaking the surface, low enough to run over
			var a := r() * TAU
			var far := Vector3(x + cos(a) * 5.5, 0, z + sin(a) * 5.5)
			far.y = h(far.x, far.z) - 0.25
			b.trim = true
			root(b, Vector3(x, y - 0.25, z), far, 0.42, 0.35)
			b.trim = false
		else: b.add("rock" if k < 0.9 else "moss", Shapes.blob(0.9 * s, 0.8, 0), x, y + 0.2, z, k * 50)
	_lay(b)

## Two sheets of leaves over everything, with holes in different places, and shafts of light under some of them.
func _ceiling() -> void:
	for layer in [["canopy", CEILING, 13.0, "#ffffff"], ["canopy_high", CEILING + 9.0, 19.0, "#e8ffd0"]]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		const N := 44
		var size := 420.0 / N
		for i in N: for j in N: for c in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
			var x: float = (i + c[0]) * size - 210
			var z: float = (j + c[1]) * size - 210
			st.set_uv(Vector2(x, z) / layer[2])
			st.add_vertex(Vector3(x, layer[1] + WorldMap.noise(x * 0.06 + 3, z * 0.06) * 5.0, z))
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://assets/tiles/%s.png" % layer[0])
		m.albedo_color = Color(layer[3])
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.4
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var n := MeshInstance3D.new()
		n.mesh = st.commit()
		n.material_override = m
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(n)
