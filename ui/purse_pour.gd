class_name PursePour extends Control
## Emptying coin purses. Each one drops in, gets shaken and tips over, and the coins pour out, bounce and pile up in the dish while the
## total climbs. Lots of purses go faster, so it's never long. A click jumps to the end, and another closes it.
const FALL := 1500.0
const MOST := 9              ## purses shown. The last ones stand for all the rest
var got: Dictionary
var done: Callable
var _shown := []             ## [icon, seconds it starts, coins it pours]
var _pace := 1.0
var _end := 0.0              ## when the last coin has landed
var _t := 0.0
var _coins := []             ## {p, v, spin, turn, kind, size, rest}
var _poured := 0.0           ## how much of the total has come out
var _clink := 0.0
var _heap := PackedFloat32Array()
var _skip := false
const COLS := 46

func _init(g: Dictionary, then: Callable) -> void:
	got = g
	done = then
	name = "PursePour"
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_heap.resize(COLS)
	var all := []
	for q in got.each: for i in q[1]: all.append([q[0], float(q[2]) / q[1]])
	while all.size() > MOST: # fold the extras into the ones either side, so the total still adds up
		var k := all.size() - 2
		all[k][1] += all[k + 1][1]
		all.remove_at(k + 1)
	_pace = lerpf(1.0, 0.42, clampf((all.size() - 1) / 5.0, 0, 1))
	for i in all.size(): _shown.append([load("res://assets/icons/%s.png" % all[i][0]), i * 0.62 * _pace, all[i][1], 0.0, 0.0])
	_end = _shown[-1][1] + 1.5
func _ready() -> void: Sfx.play("pickup")

func _dish() -> Vector2: return Vector2(size.x / 2, size.y * 0.68)
func _gui_input(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed: _hurry()
func _unhandled_key_input(e: InputEvent) -> void: if e.is_pressed() and not e.is_echo():
	get_viewport().set_input_as_handled()
	_hurry()
func _hurry() -> void:
	if _t > _end: _close()
	else:
		_skip = true
		_t = _end
		_poured = got.total
		Sfx.play("pour", -3)
func _close() -> void:
	Sfx.play("click")
	queue_free()
	done.call()

func _process(delta: float) -> void:
	_t += delta
	_clink -= delta
	for i in _shown.size():
		var q: Array = _shown[i]
		var age: float = (_t - q[1]) / _pace
		if age < 0 or _skip: continue
		if q[4] == 0.0 and age > 0.5: # tips over
			q[4] = 1.0
			Sfx.play("pour", -2, 1.0 + i * 0.03)
		var k := clampf((age - 0.5) / 0.55, 0, 1)
		if k <= q[3]: continue
		_poured += (k - q[3]) * q[2]
		var more := int(k * 26) - int(q[3] * 26)
		q[3] = k
		for n in more: _spill(i)
	var floor_y := _dish().y
	for c in _coins:
		if c.rest: continue
		c.v.y += FALL * delta
		c.p += c.v * delta
		c.turn += c.spin * delta
		var col := clampi(int((c.p.x - _dish().x + 230) / 10.0), 0, COLS - 1)
		if c.v.y > 0 and c.p.y >= floor_y - _heap[col]:
			if _clink <= 0:
				_clink = 0.045
				Sfx.play("clink", -7, randf_range(0.9, 1.25) + 0.25 * _poured / got.total)
			if c.v.y > 260 and c.bounces < 2:
				c.bounces += 1
				c.v = Vector2(c.v.x * 0.55 + randf_range(-40, 40), -c.v.y * randf_range(0.22, 0.36))
				c.p.y = floor_y - _heap[col]
			else:
				c.rest = true
				c.p.y = floor_y - _heap[col]
				for d in range(-1, 2): if col + d >= 0 and col + d < COLS: _heap[col + d] = minf(_heap[col + d] + (2.4 if d == 0 else 1.2), 96.0 * (1.0 - absf(col + d - COLS / 2.0) / (COLS / 2.0)) + 4)
	queue_redraw()

func _mouth(i: int) -> Vector2: return _dish() + Vector2(-84 if i % 2 else 84, -236)
func _spill(i: int) -> void:
	var side := 1.0 if i % 2 else -1.0
	_coins.append({"p": _mouth(i) + Vector2(side * 34 + randf_range(-8, 8), 30), "v": Vector2(side * randf_range(40, 190), randf_range(-160, 60)), "spin": randf_range(-14, 14), "turn": randf() * TAU, "kind": clampi(int(log(maxf(got.total, 1)) / log(100.0)) - int(randf() < 0.35), 0, 4), "rest": false, "bounces": 0})

func _draw() -> void:
	var fade := clampf(_t / 0.2, 0, 1)
	draw_rect(Rect2(Vector2.ZERO, size), Color(Kit.DARK, 0.72 * fade))
	var at := _dish()
	draw_set_transform(at + Vector2(0, 8), 0, Vector2(1, 0.24))
	draw_circle(Vector2.ZERO, 262, Color("#3a2418"))
	draw_circle(Vector2(0, -14), 250, Color("#8a5a30"))
	draw_circle(Vector2(0, -6), 226, Color("#5a3820"))
	draw_set_transform(Vector2.ZERO)
	for c in _coins: if c.rest: _coin(c)
	for i in _shown.size():
		var age: float = (_t - _shown[i][1]) / _pace
		if age < 0 or age > 1.45 or _skip: continue
		var drop := 1.0 - pow(1.0 - clampf(age / 0.2, 0, 1), 3)
		var shake := sin(age * 62) * 0.13 * smoothstep(0.2, 0.3, age) * (1.0 - smoothstep(0.45, 0.52, age))
		var side := 1.0 if i % 2 else -1.0
		var tip := smoothstep(0.45, 0.6, age) * 2.1 * side + sin(age * 48) * 0.07 * smoothstep(0.55, 0.65, age)
		var squash := 1.0 + 0.16 * sin(clampf((age - 0.2) / 0.14, 0, 1) * PI)
		var a := 1.0 - smoothstep(1.2, 1.45, age)
		draw_set_transform(_mouth(i) + Vector2(0, -170 * (1.0 - drop) - 90 * smoothstep(1.2, 1.45, age)), shake + tip, Vector2(squash, 2.0 - squash))
		draw_texture_rect(_shown[i][0], Rect2(-62, -62, 124, 124), false, Color(1, 1, 1, a * drop))
		draw_set_transform(Vector2.ZERO)
	for c in _coins: if not c.rest: _coin(c)
	var n := roundi(minf(_poured, got.total) if _t < _end else got.total)
	var beat := 1.0 + 0.1 * maxf(0.0, 1.0 - (_t - _end) * 4.0) * float(_t >= _end)
	var font := Kit.head()
	var s := "+" + Coins.text(n) if n else ""
	var px := roundi(42 * beat)
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string_outline(font, Vector2(at.x - w / 2, at.y + 118), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 10, Kit.DARK)
	draw_string(font, Vector2(at.x - w / 2, at.y + 118), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Kit.HOT)
	if _t < _end: return
	var many: int = got.each.reduce(func(t, q): return t + q[1], 0)
	var under := "%d purses emptied. Click to carry on" % many if many > 1 else "Click to carry on"
	w = Kit.body().get_string_size(under, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
	draw_string(Kit.body(), Vector2(at.x - w / 2, at.y + 152), under, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Kit.DIM)

const INKS := [["#e0864a", "#8a4422", "#ffc08a"], ["#cfd8e6", "#77839a", "#ffffff"], ["#ffcf4a", "#b0761c", "#fff2b0"], ["#a8ecf0", "#4a98a8", "#ffffff"], ["#8fb0ff", "#4a5ab8", "#ffffff"]]
## A coin turning in the air, or lying flat once it's down.
func _coin(c: Dictionary) -> void:
	var ink: Array = INKS[c.kind]
	var flat: float = 0.42 if c.rest else maxf(0.18, absf(cos(c.turn)))
	draw_set_transform(c.p + Vector2(0, 2), 0, Vector2(1, flat))
	draw_circle(Vector2.ZERO, 9, Color(ink[1]))
	draw_set_transform(c.p, 0, Vector2(1, flat))
	draw_circle(Vector2.ZERO, 9, Color(ink[0]))
	draw_circle(Vector2(-2, -2), 4, Color(ink[2]))
	draw_set_transform(Vector2.ZERO)
