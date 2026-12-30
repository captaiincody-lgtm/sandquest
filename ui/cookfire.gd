extends TextureRect
## A cookfire under the stars for the Cooking page. Whatever you've picked turns over the flames.
const W := 208
const H := 86
var canvas := Image.create(W, H, false, Image.FORMAT_RGBA8)
var backdrop: Image
var meal: TextureRect
var elapsed := 0.0
var served: bool

func _init(id: String, finished: bool) -> void:
	name = "Cookfire"
	served = finished
	texture_filter = TEXTURE_FILTER_NEAREST
	custom_minimum_size = Vector2(W, H) * 3
	size_flags_horizontal = SIZE_SHRINK_CENTER
	_camp()
	backdrop = canvas.duplicate()
	texture = ImageTexture.create_from_image(canvas)
	meal = Kit.icon(id, 96)
	meal.size = Vector2(96, 96)
	add_child(meal)
	sample(0)

func _box(x: int, y: int, w: int, h: int, c: Color) -> void: canvas.fill_rect(Rect2i(x, y, w, h), c)
func _oval(x: int, y: int, w: int, h: int, c: Color) -> void:
	for j in range(-h, h + 1):
		var r := roundi(w * sqrt(maxf(0, 1.0 - float(j * j) / maxi(1, h * h))))
		_box(x - r, y + j, 2 * r + 1, 1, c)

func _camp() -> void:
	for y in 60: _box(0, y, W, 1, Color("#12163a").lerp(Color("#5c4a7a"), y / 60.0))
	for i in 60: _box((i * 67) % W, (i * 31) % 46, 1, 1, Color("#cfd2f2") if i % 3 else Color("#8b8fc0"))
	for i in 14: # tree line
		var x := i * 16 + (i * 7) % 9
		var top := 26 + (i * 13) % 16
		for y in range(top, 62): _box(x - (y - top) / 4 - (y - top) % 6 / 2, y, 2 * ((y - top) / 4 + (y - top) % 6 / 2) + 1, 1, Color("#1c2140"))
	for y in range(60, H): _box(0, y, W, 1, Color("#33402f").lerp(Color("#20281f"), (y - 60) / 26.0))
	for i in 50: _box((i * 43) % W, 62 + (i * 17) % 22, 3, 1, Color("#48593d") if i % 2 else Color("#2a3428"))
	for x in [18, 176]: # sitting logs
		_box(x - 12, 70, 30, 7, Color("#5b3a2c"))
		_box(x - 12, 70, 30, 2, Color("#8a5c40"))
		_oval(x + 18, 73, 3, 3, Color("#d8a876"))
	for i in 11: _oval(104 + roundi(cos(i * TAU / 11) * 25), 76 + roundi(sin(i * TAU / 11) * 5), 4, 3, Color("#6a6478") if i % 2 else Color("#565066"))
	for q in [[-14, 1], [14, -1]]: for k in 22: _box(104 + q[0] - k * q[1], 77 - k / 4, 3, 3, Color("#6b4230") if k % 5 else Color("#a86a44"))
	for x in [76, 131]: # the spit
		_box(x, 32, 3, 44, Color("#4a4356"))
		_box(x, 32, 1, 44, Color("#8d86a0"))
		_box(x - 3, 29, 3, 5, Color("#8d86a0"))
		_box(x + 3, 29, 3, 5, Color("#8d86a0"))
	_box(72, 33, 66, 2, Color("#a59db5"))

func _process(delta: float) -> void:
	elapsed += delta
	if int(elapsed * 20) != int((elapsed - delta) * 20): sample(elapsed)

func sample(t: float) -> void:
	canvas.blit_rect(backdrop, Rect2i(0, 0, W, H), Vector2i.ZERO)
	for layer in [["#d8432a", 17, 25], ["#ff9a3d", 12, 18], ["#ffe08a", 6, 10]]:
		for i in range(-int(layer[1]), int(layer[1]) + 1):
			var h := int((layer[2] - absi(i) * float(layer[2]) / layer[1]) * (0.75 + 0.25 * sin(i * 1.7 + t * 11 + layer[1])))
			if h > 0: _box(105 + i, 75 - h, 1, h, Color(layer[0]))
	for i in 12:
		var p := fmod(t * (0.35 + 0.05 * (i % 4)) + i * 0.29, 1.0)
		_box(105 + roundi(sin(i * 2.1 + p * 5) * (6 + p * 16)), 52 - roundi(p * 50), 1 if p > 0.5 else 2, 1, Color("#ffc84a").lerp(Color("#d8432a"), p))
	if served:
		for i in 9:
			var a := i * TAU / 9 + t
			var c := Vector2(105 + cos(a) * 27, 33 + sin(a) * 19)
			_box(int(c.x) - 2, int(c.y), 5, 1, Kit.HOT)
			_box(int(c.x), int(c.y) - 2, 1, 5, Color.WHITE)
	texture.update(canvas)
	meal.position = Vector2(105 * 3 - 48, 34 * 3 - 48 + sin(t * 2.2) * 3)
