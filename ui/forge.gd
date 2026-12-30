extends Control
## Brannoc's work loop. The smith and particle layers share a single clock.
const WIDTH := 148
const HEIGHT := 96
var canvas := Image.create(WIDTH, HEIGHT, false, Image.FORMAT_RGBA8)
var fire: ImageTexture
var smith: PaperDoll
var elapsed := 0.0
var upgraded := false
var tick := -1

func _init(success: bool) -> void:
	name = "Forge"
	upgraded = success
	custom_minimum_size = Vector2(WIDTH, HEIGHT) * 2
	size_flags_horizontal = SIZE_SHRINK_CENTER
	size_flags_vertical = SIZE_SHRINK_CENTER
	texture_filter = TEXTURE_FILTER_NEAREST
	_workshop()
	add_child(_layer())
	smith = PaperDoll.beast(Smith.here().sprite, 2, 176)
	smith.size = Vector2(176, 176)
	smith.position = Vector2(16, -2)
	smith.anim = "work"
	add_child(smith)
	canvas.fill(Color.TRANSPARENT)
	var overlay := _layer()
	fire = overlay.texture
	add_child(overlay)
	sample(0.0)

func _layer() -> TextureRect:
	var layer := TextureRect.new()
	layer.texture = ImageTexture.create_from_image(canvas)
	layer.size = custom_minimum_size
	layer.mouse_filter = MOUSE_FILTER_IGNORE
	return layer

func _box(x: int, y: int, w: int, h: int, color: String) -> void:
	canvas.fill_rect(Rect2i(x, y, w, h), Color(color))

func _workshop() -> void:
	canvas.fill(Color("#201628"))
	var stone := ["#413044", "#493043", "#332639", "#3d293a"]
	for j in 9:
		for i in 10:
			var x := i*18 - (j%2)*9
			_box(x, j*8, 17, 7, stone[(i*3+j*j)%4])
			_box(x+1, j*8, 14, 1, "#5e3c49")
	for x in [4, 69, 139]:
		_box(x, 0, 8, 72, "#301c28")
		_box(x+2, 0, 4, 72, "#733d32")
		for y in [10, 53]:
			_box(x-1, y, 10, 5, "#212130")
			_box(x+3, y+1, 2, 2, "#be7c4e")
	for y in range(72, HEIGHT, 6):
		_box(0, y, WIDTH, 5, "#563039")
		_box(0, y, WIDTH, 1, "#895043")
		for x in range(y%5*10, WIDTH, 45): _box(x, y, 2, 5, "#311c2e")
	# Wall rack and iron tools.
	_box(12, 16, 55, 5, "#301926")
	_box(12, 16, 55, 1, "#b27340")
	for x in [19, 30, 43, 58]:
		_box(x, 14, 2, 13+x%6, "#b37545")
		_box(x-3, 13, 8, 5, "#282237")
		_box(x-2, 13, 6, 2, "#8f8292")
		_box(x-2, 13, 2, 2, "#e7b684")
	# Stepped masonry arch, dark throat and hot fire bed.
	_box(83, 0, 51, 72, "#281b2b")
	for y in range(0, 69, 7):
		for x in [84, 101, 118]:
			_box(x, y, 16, 6, "#693942")
			_box(x, y, 16, 1, "#995448")
	for i in 40:
		var w := mini(19, 6+int(sqrt(i)*4))
		_box(109-w, 19+i, w*2, 1, "#e47a3c")
		_box(111-w, 19+i, w*2-4, 1, "#351a29" if i < 23 else "#82262a")
	_box(80, 57, 58, 16, "#482234")
	_box(79, 57, 60, 4, "#a35039")
	_box(79, 57, 60, 1, "#ffb441")
	for x in range(82, 135, 8): _box(x, 64, 6, 6, "#2b1a29")
	# Stump, anvil and glowing billet below the hammer's contact pose.
	_box(66, 86, 27, 8, "#321b24")
	_box(69, 87, 20, 6, "#8d4832")
	for x in [71, 76, 85]: _box(x, 87, 2, 6, "#5a3030")
	_box(66, 84, 26, 4, "#221e31")
	_box(71, 78, 14, 8, "#54445a")
	for i in 5:
		_box(63+i*2, 76+i, 31-i*4, 1, "#292439")
	_box(62, 75, 33, 2, "#af8390")
	_box(66, 76, 17, 1, "#ffe2ad")
	_box(67, 73, 17, 2, "#ff722e")

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	elapsed += delta
	if int(elapsed*30) != tick: sample(elapsed)

func sample(t: float) -> void:
	tick = int(t*30)
	var clock := t + (0.5 if upgraded else 0.0)
	smith.frame_override = int(clock*12) % 12
	canvas.fill(Color.TRANSPARENT)
	for i in 17:
		var h := 4 + roundi((1+sin(i*3.7+t*9))*4 + (1+cos(i*1.7-t*5))*5)
		var x := 92+2*i
		_box(x, 57-h, 2, h, "#e64123")
		_box(x, 57-h*2/3, 2, h*2/3, "#ff942e")
		_box(x, 57-h/3, 2, h/3, "#ffdf62")
	for i in 11:
		var p := fmod(t*0.8+i*0.19, 1.0)
		_box(98+i*2+roundi(2*sin(t*4+i)), 49-int(25*p), 1, 2, "#ffb52e")
	var age := fmod(clock+0.5, 1.0)
	if age > 0.46: return
	var burst := upgraded and t < 0.46
	for i in (30 if burst else 11):
		var vx := (i*53%137-68) * (1.8 if burst else 1.0)
		var vy := 44+i*37%64
		var x := 76+roundi(vx*age)
		var y := 73+roundi(175*age*age-vy*age)
		_box(x, y, 2, 2, "#fff1ae" if i%3 else "#ff8529")
	if age < 0.1: _box(68, 72, 16, 3, "#fff7b6")
