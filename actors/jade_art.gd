extends "res://actors/boss_art.gd"
## Warnings and strikes for the Jadewood and the Jianmu, in the color of whatever element is behind them. "mark", "lane", "cone" and
## "ring" warn. "spikes", "beam", "lash", "gale", "cloud", "splash", "gourd", "sever" and "wave" are what follows.
const KINDS := ["mark", "lane", "cone", "ring", "spikes", "beam", "lash", "gale", "cloud", "splash", "gourd", "sever", "wave"]
const INKS := {
	"": ["#ffe0a0", "#ffb14a", "#8a5a34"], "ice": ["#ffffff", "#9fe4ff", "#4f9fe8"], "earth": ["#f0d890", "#6fbf5a", "#8a5a34"], "fire": ["#fff2b0", "#ff9a3a", "#d8361f"],
	"dark": ["#e8c8ff", "#9a5af0", "#3a1a66"], "holy": ["#ffffff", "#fff0a0", "#f0b84a"], "water": ["#e8fbff", "#5fb8ff", "#2a6ad0"], "poison": ["#f0ffb0", "#8fe04a", "#3f8a3a"], "air": ["#ffffff", "#d8ffee", "#8fd0c0"], "dragon": ["#ffd0d8", "#ff4a6e", "#8a1a3a"], "lightning": ["#ffffff", "#fff27a", "#e0a83a"]}
var elem := ""
var _seed := 0.0

func _init(form: String, e := "") -> void:
	elem = e if INKS.has(e) else ""
	super(form, INKS[elem])
	_seed = randf() * TAU

func ground(u: float, v: float) -> Vector3:
	var q: Vector3
	match kind:
		"lane": q = Vector3((2 * u - 1) * Fx.LANE, 0, lerpf(0.4, radius, v))
		"cone": q = Combat.dir((2 * u - 1) * Fx.CONE) * radius * v
		"ring": q = Combat.dir(TAU * u) * radius * lerpf(Fx.HOLLOW, 1, v)
		_: q = Combat.dir(TAU * u) * radius * v
	var world := to_global(q)
	var h := WorldMap.height(world.x, world.z)
	q.y = 0.16 + (h - world.y if absf(h - world.y) < 1.6 else 0.0) # never down into the pool from a raft
	return q

func warning(p: float) -> void:
	if grid.is_empty():
		across = 8 if kind == "lane" else (24 if kind == "cone" else 40)
		for j in ROWS + 1: for i in across + 1: grid.append(ground(float(i) / across, float(j) / ROWS))
	var directed := kind in ["lane", "cone"]
	var front := mini(ROWS - 1, int(p * ROWS))
	for j in ROWS: for i in across:
		var k := j * (across + 1) + i
		var edge := j == ROWS - 1 or (kind == "ring" and j == 0) or (directed and (i == 0 or i == across - 1))
		var c := Color("#ff352b", 0.22 + 0.14 * p)
		if edge: c = Color("#ff5434", 0.9)
		if j == front: c = Color(ink(1).lerp(WHITE, p * p), 0.85)
		tri(grid[k], grid[k + 1], grid[k + across + 1], c)
		tri(grid[k + 1], grid[k + across + 2], grid[k + across + 1], c)

func paint(t: float, _points := {}) -> void:
	var tick := int(t * 30)
	if tick == _frame: return
	_frame = tick
	vertices.clear()
	shades.clear()
	var p := clampf(t / _life, 0, 1)
	var fade := 1.0 - smoothstep(0.45, 1, p)
	var burst := 1.0 - pow(1.0 - p, 4)
	match kind:
		"mark", "lane", "cone", "ring":
			warning(p)
			if kind == "mark": for i in 5: # its color gathers in the middle before it lands
				var d := Combat.dir(i * TAU / 5 + _seed + t * 4)
				shard(d * radius * 0.75 * (1 - p) + UP * (0.25 + p * 0.5), UP * (0.25 + 0.5 * p), 0.1 + 0.07 * p, ink(i))
		"spikes":
			var n := 9 + int(radius * 2)
			for i in n:
				var a := i * 2.4 + _seed
				var d := Combat.dir(a) * radius * (0.15 + 0.8 * fmod(i * 0.618, 1.0))
				var tall := (0.9 + 1.5 * fmod(i * 0.377 + _seed, 1.0)) * minf(1.3, radius * 0.5) * burst * fade
				shard(d + UP * tall * 0.45, (UP + d.normalized() * 0.3) * tall, 0.24 * fade * minf(1.3, radius * 0.5), ink(i))
			arc(UP * 0.2, radius * burst, 0, TAU, 0.35 * fade, Color(ink(1), fade))
		"splash":
			for i in 14:
				var d := Combat.dir(i * TAU / 14 + _seed)
				var k := p * (1.0 + 0.3 * (i % 3))
				shard(d * radius * (0.2 + 0.8 * burst) + UP * (0.2 + 5.0 * k * (1 - k) * (0.5 + 0.2 * (i % 3))), (UP * (0.5 - k) + d * 0.3) * 0.9 * fade, 0.17 * fade, ink(i))
			for j in 2: arc(UP * (0.18 + j * 0.1), radius * burst * (1.0 - j * 0.3), j, TAU, 0.3 * fade, Color(ink(j), fade))
		"beam":
			var end := Vector3(0, 0.9, radius)
			for i in 3: line(Vector3(0, 0.9, 0.6), end, (0.75 - i * 0.24) * fade * (1.0 + 0.12 * sin(t * 50 + i)), Color(ink(2 - i), 0.55 + 0.2 * i))
			for i in 12:
				var z := radius * fmod(i / 12.0 + t * 2.2, 1.0)
				var a := i * 1.9 + t * 16
				shard(Vector3(cos(a) * 0.95, 0.9 + sin(a) * 0.7, z), Vector3(0, 0.1, 0.55) * fade, 0.12 * fade, ink(i))
		"lash": # roots whipping across the ground in front
			for i in 7:
				var a := (i - 3) / 3.0 * Fx.CONE * 0.92
				var was := Vector3(0, 0.5, 0.3)
				for k in 7:
					var u := (k + 1) / 7.0
					var at := Combat.dir(a + sin(u * 7 + t * 14 + i) * 0.1) * radius * u * burst + UP * (0.25 + sin(u * PI * 2 + i) * 0.3 * fade)
					line(was, at, (0.2 - u * 0.15) * fade, Color("#4a3444") if i % 2 else Color("#6e5064"))
					if k % 2: shard(at, UP * 0.4 * fade, 0.09 * fade, ink(i))
					was = at
		"gale":
			for i in 9:
				var u := fmod(i / 9.0 + p * 0.7, 1.0)
				arc(UP * (0.3 + 0.25 * (i % 4)), radius * u, -Fx.DesertArt.GUST_HALF, Fx.DesertArt.GUST_HALF * 2, 0.42 * fade * u, Color(ink(i), 0.7 * fade), 0.2)
		"cloud":
			for i in 16:
				var a := i * 2.4 + _seed
				var d := Combat.dir(a + t * 0.5) * radius * (0.2 + 0.72 * fmod(i * 0.618, 1.0))
				var s := (0.45 + 0.35 * fmod(i * 0.37, 1.0)) * sin(minf(1, p * 5) * PI / 2) * (1.0 - smoothstep(0.8, 1, p))
				shard(d + UP * (0.5 + 0.4 * sin(t * 1.5 + i)), UP * s, s * 0.9, Color(ink(1 + i % 2), 0.5))
			arc(UP * 0.16, radius, t, TAU, 0.14, Color(ink(1), 0.8))
		"gourd": # up from her hand and down on your head
			var at := Vector3.ZERO.lerp(_end, p) + UP * (1.4 * (1 - p) + 9.0 * p * (1 - p))
			for q in [[0.0, 0.34, "#d8893c"], [0.42, 0.22, "#eaa850"]]: for i in 6: shard(at + Basis(Vector3.RIGHT, t * 11) * (UP * q[0]), Combat.dir(i * TAU / 6) * q[1] + UP * 0.05, q[1], Color(q[2]))
			shard(at + Basis(Vector3.RIGHT, t * 11) * (UP * 0.7), UP * 0.16, 0.08, Color("#d8352f"))
			for i in 4: shard(Vector3.ZERO.lerp(_end, maxf(0, p - 0.05 * i)) + UP * (1.4 * (1 - p) + 9.0 * maxf(0, p - 0.05 * i) * (1 - maxf(0, p - 0.05 * i))), UP * 0.1, 0.1, ink(i))
		"sever":
			for i in 22:
				var d := Combat.dir(i * 2.4 + _seed)
				var k := p * (0.7 + 0.5 * fmod(i * 0.618, 1.0))
				shard(d * radius * burst * (0.3 + 0.7 * fmod(i * 0.37, 1.0)) + UP * (1.0 + 6.0 * k * (1 - k)), (d + UP) * 0.5 * fade, 0.26 * fade, [Color("#e8455a"), ink(1), ink(0)][i % 3])
		"wave":
			var n := 40
			for i in n:
				var a := i * TAU / n
				var d := Combat.dir(a)
				var side := Combat.dir(a + PI / 2) * radius * TAU / n * 0.55
				var tall := 1.15 + 0.3 * sin(i * 2.1 + t * 20)
				var foot := d * radius + UP * 0.1
				tri(foot - side, foot + side, foot + d * 0.5 + UP * tall, Color(ink(1 + i % 2), 0.85))
				tri(foot - side - d * 0.9, foot + side - d * 0.9, foot + UP * tall * 0.9, Color(ink(2), 0.7))
				shard(foot + d * 0.45 + UP * tall, UP * 0.3, 0.13, ink(0))
	upload()
