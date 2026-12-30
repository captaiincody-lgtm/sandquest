extends TextureRect
## A small illustrative landscape, independent of the live world and its RNG.
const W := 240
const H := 84
var canvas := Image.create(W,H,false,Image.FORMAT_RGBA8)
var background: Image
var elapsed := 0.0
var scale_px := 2

func _init() -> void:
	name = "Outlook"
	custom_minimum_size = Vector2(W,H)*2
	size_flags_horizontal = SIZE_SHRINK_CENTER
	texture_filter = TEXTURE_FILTER_NEAREST
	expand_mode = EXPAND_IGNORE_SIZE
	Settings.changed.connect(_setting_changed)
	_rebuild()

func _setting_changed(key: String) -> void:
	if key in ["pixel","shadows","foliage","view"]: _rebuild()

func _box(x: int,y: int,w: int,h: int,c: Color) -> void:
	canvas.fill_rect(Rect2i(x,y,w,h),c)

func _pine(x: int,y: int,h: int) -> void:
	if Settings.at("shadows"): _box(x-3,y,h,2,Color("#232842"))
	_box(x-2,y-h+5,4,h-4,Color("#302337"))
	for j in range(h-5):
		var w := j/5 + (j%9)/2
		_box(x-w,y-h+j,2*w+1,1,Color("#15233c"))
		_box(x,y-h+j,w,1,Color("#24505b"))
		if j%9 < 6: _box(x+w-1,y-h+j,2,1,Color("#528072"))

func _rebuild() -> void:
	scale_px = Settings.at("pixel")
	var rng := RandomNumberGenerator.new()
	rng.seed = 787
	for y in 50:
		_box(0,y,W,1,Color("#524a96").lerp(Color("#ffa376"),float(y)/44))
	for j in range(-10,11):
		var w := roundi(sqrt(100-j*j))
		_box(147-w,25+j,2*w+1,1,Color("#fff3bc"))
	for j in 14:
		_box(rng.randi_range(5,230),rng.randi_range(7,32),rng.randi_range(7,25),1,Color("#ffc491"))
	var view: int = Settings.at("view")
	if view >= 180:
		for x in W:
			var top := roundi(29+8*sin(.06*x)+4*sin(.18*x))
			_box(x,top,1,48-top,Color("#776094"))
	if view >= 110:
		for x in W:
			var top := roundi(41+4*sin(.08*x)+2*sin(.2*x))
			_box(x,top,1,51-top,Color("#493e73"))
		for x in [63,76,90]:
			var y := 10 if x == 76 else 20
			_box(x-6,y+9,13,40-y,Color("#362f59"))
			for j in 11: _box(x-j/2,y+j,j+1,1,Color("#241f49"))
			for j in 3: _box(x+2,y+12+j*6,2,3,Kit.HOT)
		_box(55,36,45,14,Color("#302955"))
	for y in range(50,72):
		_box(0,y,W,1,Color("#ad7398").lerp(Color("#28577c"),(y-50)/21.0))
	for x in W:
		var top := roundi(69+3*sin(.06*x)-maxf(0,absf(x-120)-70)*.32)
		_box(x,top,1,H-top,Color("#294454"))
		_box(x,top,1,3,Color("#669068"))
	for point in [[4,61,51],[24,66,58],[42,69,36],[210,67,45],[230,60,54]]:
		_pine(point[0],point[1],point[2])
	var density := int(Settings.at("foliage")/100)
	for j in density:
		var x := rng.randi_range(0,W-1)
		var y := rng.randi_range(73,84)
		_box(x,y-4,1,5,Color("#75a36a"))
		if j%3 == 0: _box(x-1,y-5,3,2,Kit.HOT if j%2 else Color("#ff90ae"))
	background = canvas.duplicate()
	texture = ImageTexture.create_from_image(Image.create(W/scale_px,H/scale_px,false,Image.FORMAT_RGBA8))
	sample(elapsed)

func _process(delta: float) -> void:
	elapsed += delta
	if is_visible_in_tree() and int(elapsed*12) != int((elapsed-delta)*12): sample(elapsed)

func sample(t: float) -> void:
	canvas.blit_rect(background,Rect2i(0,0,W,H),Vector2i.ZERO)
	for j in 36:
		var x := 147+roundi((4+j%13)*sin(t*1.7+j*2.4))
		_box(x-4,50+j%16,4+j%7,1,Kit.HOT if j%3 else Color("#ffecb3"))
	for j in 18:
		var x := 48+int(fmod(t*5+j*47,142))
		_box(x,52+j%13,6,1,Color("#ef9fa1"))
	for j in 3:
		var x := 115+j*11+roundi(26*sin(t*.45))
		var y := 14+j%2*4
		var flap := roundi(sin(t*6+j))
		for side in [-1,1]: _box(x+side*2,y+flap,2,1,Kit.DARK)
		_box(x,y,2,1,Kit.DARK)
	var frame := canvas.duplicate()
	frame.resize(W/scale_px,H/scale_px,Image.INTERPOLATE_NEAREST)
	texture.update(frame)
