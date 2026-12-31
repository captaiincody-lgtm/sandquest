class_name CraftGame extends Control
## The hands-on part of Alchemy and Cooking. Do it perfectly and the whole batch comes out better.
## Alchemy: stop the needle on the bright mark five times. Cooking: hold to raise the heat, let go to drop it, and stay in the band.
signal done(score: float, perfect: bool)
const ROUNDS := 5
const GOOD := 0.36          ## half the width of the mark, in radians
const PERFECT := 0.11
const COOK := 10.0          ## seconds over the fire
const BAND := 0.12          ## half the height of the right heat
const NEAT := 0.9           ## share of the time in the band that counts as perfect
var trade: String
var ease_ := 0.0            ## how far your level is past the recipe's, 0 to 1. Makes it a little kinder
var t := 0.0
var over := false
# alchemy
var needle := 0.0
var goal := 0.0
var way := 1.0
var marks: Array[int] = []  ## 2 perfect, 1 good, 0 missed
var _swept := 0.0
var _word := ""
var _word_t := 9.0
# cooking
var heat := 0.2
var _rise := 0.0
var inside := 0.0
var _seed := randf() * 100

func _init(craft: String, spare_levels: int) -> void:
	name = "CraftGame"
	trade = craft
	ease_ = clampf(spare_levels / 10.0, 0, 1)
	custom_minimum_size = Vector2(416, 236)
	size_flags_horizontal = SIZE_SHRINK_CENTER
	_next()

func pace() -> float: return 2.5 + 0.38 * marks.size()
func sweet() -> float: return PERFECT + 0.03 * ease_
func band() -> float: return BAND + 0.02 * ease_
## Where the right heat is, wandering faster as it goes on.
func target() -> float:
	var u := t * (0.8 + t * 0.045)
	return 0.5 + 0.22 * sin(u * 1.3 + _seed) + 0.13 * sin(u * 2.9 + _seed * 2.0)

func _next() -> void:
	goal = wrapf(needle + randf_range(1.6, 4.4) * way, -PI, PI)
	_swept = 0.0

func _input(e: InputEvent) -> void:
	if over or trade != "alchemy": return
	if (e.is_action_pressed("jump") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and get_global_rect().has_point(e.position))) and not e.is_echo():
		get_viewport().set_input_as_handled()
		press()

## Stops the needle here.
func press() -> void:
	var off := absf(angle_difference(needle, goal))
	marks.append(2 if off <= sweet() else (1 if off <= GOOD else 0))
	_word = ["Missed", "Good", "Perfect"][marks[-1]]
	_word_t = 0.0
	Sfx.play(["deny", "pick", "crit"][marks[-1]])
	way = -way
	if marks.size() >= ROUNDS: _finish(marks.reduce(func(a, b): return a + b, 0) / (2.0 * ROUNDS), marks.all(func(m): return m == 2))
	else: _next()

func _process(delta: float) -> void:
	step(delta, Input.is_action_pressed("jump") or (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and get_global_rect().has_point(get_global_mouse_position())))
	queue_redraw()

func step(delta: float, held: bool) -> void:
	_word_t += delta
	if over: return
	t += delta
	if trade == "alchemy":
		needle = wrapf(needle + pace() * way * delta, -PI, PI)
		_swept += pace() * delta
		if _swept > TAU * 2: press() # dawdled for two turns
		return
	_rise = clampf(_rise + (2.6 if held else -2.3) * delta, -0.8, 0.8)
	heat = clampf(heat + _rise * delta, 0, 1)
	if heat in [0.0, 1.0]: _rise = 0.0
	if t < 1.0: return # a moment to find the band
	if absf(heat - target()) <= band(): inside += delta
	if t >= COOK + 1.0: _finish(inside / COOK, inside / COOK >= NEAT)

func _finish(score: float, perfect: bool) -> void:
	over = true
	_word = "Perfect!" if perfect else ("Well done" if score > 0.6 else "Good enough")
	_word_t = 0.0
	Sfx.play("rare" if perfect else "drink")
	get_tree().create_timer(0.9).timeout.connect(func(): if is_inside_tree(): done.emit(score, perfect))

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Kit.DARK)
	draw_rect(Rect2(Vector2.ZERO, size).grow(-2), Kit.BRASS, false, 2)
	if trade == "alchemy": _dial()
	else: _stove()

func _say(s: String, at: Vector2, px: int, c: Color) -> void:
	var f := Kit.body()
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string(f, (at - Vector2(w / 2, 0)).round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)

func _dial() -> void:
	var o := Vector2(size.x / 2, 112)
	draw_circle(o, 92, Kit.BG2)
	draw_circle(o, 66, Color("#3a2454").lerp(Color("#7a3fd0"), 0.5 + 0.5 * sin(t * 3)))
	for i in 9: draw_circle(o + Vector2.from_angle(i * 2.4 + t * 0.7) * (12 + i * 5), 3 + i % 3 * 2, Color("#d8a0ff", 0.55))
	draw_arc(o, 80, 0, TAU, 60, Kit.BG3, 20)
	if not over:
		draw_arc(o, 80, goal - GOOD, goal + GOOD, 16, Color("#4f8f6a"), 20)
		draw_arc(o, 80, goal - sweet(), goal + sweet(), 8, Kit.HOT, 22)
	var d := Vector2.from_angle(needle)
	draw_line(o + d * 58, o + d * 95, Kit.DARK, 9)
	draw_line(o + d * 60, o + d * 93, Color.WHITE, 4)
	for i in ROUNDS:
		var c: Color = Kit.BG3 if i >= marks.size() else [Kit.BAD, Kit.JADE, Kit.HOT][marks[i]]
		draw_circle(Vector2(24, 34 + i * 26), 9, Kit.BRASS)
		draw_circle(Vector2(24, 34 + i * 26), 7, c)
	if _word_t < 0.8 or over: _say(_word, o + Vector2(0, 9), 30, [Kit.BAD, Kit.INK, Kit.HOT][marks[-1]] if marks and not over else Kit.HOT)
	_say("Press Space on the gold mark", Vector2(size.x / 2, size.y - 10), 19, Kit.DIM)

func _stove() -> void:
	var r := Rect2(size.x / 2 - 30, 14, 60, 186)
	var y := func(v: float) -> float: return r.end.y - v * r.size.y
	draw_rect(r.grow(3), Kit.BRASS)
	draw_rect(r, Kit.BG2)
	for i in 24: draw_rect(Rect2(r.position.x, y.call((i + 1) / 24.0), 60, 8), Color("#3f7cff").lerp(Color("#ff4a2a"), i / 23.0).darkened(0.62))
	var on := absf(heat - target()) <= band()
	draw_rect(Rect2(r.position.x, y.call(target() + band()), 60, band() * 2 * r.size.y), Color(Kit.JADE if on else Color("#4f8f6a"), 0.75))
	draw_rect(Rect2(r.position.x - 12, y.call(heat) - 4, 84, 8), Kit.DARK)
	draw_rect(Rect2(r.position.x - 10, y.call(heat) - 2, 80, 4), Color.WHITE)
	var hot := clampf(heat, 0.1, 1)
	for side in [-1, 1]:
		for i in 7:
			var h := (26 + 60 * hot) * (0.6 + 0.4 * sin(t * 9 + i * 1.7 + side))
			var x: float = size.x / 2 + side * (70 + i * 17)
			draw_rect(Rect2(x - 6, 200 - h, 12, h), Color("#d8432a"))
			draw_rect(Rect2(x - 3, 200 - h * 0.6, 6, h * 0.6), Kit.HOT)
	var share := inside / maxf(0.01, clampf(t - 1.0, 0.01, COOK))
	draw_rect(Rect2(8, 8, (size.x / 2 - 60) * clampf((t - 1.0) / COOK, 0, 1), 6), Kit.JADE)
	_say("%d%%" % roundi(share * 100) if t > 1.2 else "Ready", Vector2(size.x - 66, 34), 28, Kit.HOT if share >= NEAT else Kit.INK)
	if over: _say(_word, Vector2(size.x / 2, 112), 34, Kit.HOT)
	_say("Hold Space for more heat. Keep the white line in the green", Vector2(size.x / 2, size.y - 10), 18, Kit.DIM)
