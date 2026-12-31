extends TextureRect
## A tiny painted landscape behind each specialization's starting weapon.
const W := 104
const H := 48
const NIGHT := Color("#101127")
var canvas := Image.create(W,H,false,Image.FORMAT_RGBA8)
var backdrop: Image
var weapon: Image
var ink: Color
var sky: Color
var job: Dictionary
var clock := 0.0
var phase: int

func _init(key: String) -> void:
	name = "Banner_" + key
	job = Jobs.ALL[key]
	ink = Color(job.color)
	phase = Jobs.of(job.from).find(key)
	sky = ink.lightened(.38)
	weapon = (load("res://assets/icons/%s.png" % job.gift[0]) as Texture2D).get_image()
	weapon.convert(Image.FORMAT_RGBA8)
	weapon.resize(32,32,Image.INTERPOLATE_NEAREST)
	texture_filter = TEXTURE_FILTER_NEAREST
	expand_mode = EXPAND_IGNORE_SIZE
	custom_minimum_size = Vector2(W,H)*3
	size_flags_horizontal = SIZE_SHRINK_CENTER
	mouse_filter = MOUSE_FILTER_IGNORE
	_landscape()
	backdrop = canvas.duplicate()
	texture = ImageTexture.create_from_image(canvas)
	sample(0.0)

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	var frame := int(clock*18)
	clock += delta
	if int(clock*18) != frame: sample(clock)

func _box(x: int,y: int,w: int,h: int,c: Color) -> void:
	canvas.fill_rect(Rect2i(x,y,w,h),c)

func _disc(x: int,y: int,r: int,c: Color) -> void:
	for j in range(-r,r+1):
		var span := roundi(sqrt(r*r-j*j))
		_box(x-span,y+j,span*2+1,1,c)

func _landscape() -> void:
	for y in H:
		_box(0,y,W,1,NIGHT.lerp(sky,smoothstep(0,36,y)))
	for i in 42:
		_box((i*43+phase*9)%W,(i*i*7+phase*5)%21,1,1,sky)
	_disc(52,25,21,ink.lerp(Kit.INK,.4))
	_disc(52,25,19,ink.darkened(.2))
	_disc(52,25,18,NIGHT.lerp(ink,.23))
	for i in 3:
		var hue := sky.lerp(NIGHT,.52+.18*i)
		for x in W:
			var a := x*.15+i*3.7+phase
			var y := 28+i*7+roundi(5*sin(a)+2*cos(a*2.7)+sin(a*6))
			_box(x,y,1,H-y,hue)
	for side in 2:
		var x := 15 if side == 0 else 88
		match job.from:
			"fighter","thief":
				for j in 3:
					var at := x+j*9-9
					var y := 17+(j*9+side*7+phase*3)%15
					_box(at-3,y,7,H-y,NIGHT)
					for i in 3: _box(at-3+i*3,y-2,1,2,NIGHT)
					if job.from == "thief":
						for i in 7: _box(at-i,y-7+i,2*i+1,1,NIGHT)
					for i in 2: _box(at-1,y+3+6*i,1,2,sky)
			"ranger":
				for j in 5:
					var at := x-12+j*6
					var y := 12+(j*7+phase*3+side*11)%20
					_box(at,y,1,H-y,NIGHT)
					for i in 17:
						var span := i/4+i%4/2
						_box(at-span,y+i,span*2+1,1,NIGHT)
			"magician":
				for j in 3:
					var y := 8+((j+phase+side)%3)*7
					var at := x-8+8*j
					for i in 11:
						var span := mini(i,10-i)/2
						_box(at-span,y+i,span*2+1,1,sky if i%5 else ink)
					_box(at-2,y+15,5,H-y-15,NIGHT)
					_box(at-3,y+14,7,2,NIGHT)
			"pirate":
				_box(x,12,1,26,NIGHT)
				for i in 18: _box(x+1,14+i,1+i/2,1,NIGHT)
				for i in 6: _box(x-10+i,33+i,21-i*2,1,NIGHT)
	for i in 3:
		_box(0,H-3+i,W,1,NIGHT if i != 1 else ink.darkened(.25))

func sample(t: float) -> void:
	canvas.blit_rect(backdrop,Rect2i(0,0,W,H),Vector2i.ZERO)
	t += phase*.33
	for i in 16:
		var a := i*TAU/16+t*.31
		var x := 52+roundi(20*cos(a))
		var y := 25+roundi(20*sin(a))
		_box(x-1,y-1,3,3,NIGHT)
		_box(x,y,1,1,Kit.HOT if i%2 else sky)
	for i in 18:
		var p := fposmod(t*.23+i*.37,1)
		var x := 3+i*23%97+roundi(2*sin(i+t*1.8))
		var y := 42-roundi(36*p)
		var c := ink.lerp(Kit.INK,sin(p*PI))
		_box(x,y,1,1,c)
		if i%3 == 0 and absf(p-.6)<.1:
			_box(x-1,y,3,1,c)
			_box(x,y-1,1,3,c)
	var y := 8+roundi(1.6*sin(t*3))
	canvas.blend_rect(weapon,Rect2i(0,0,32,32),Vector2i(36,y))
	var shine := floori(fposmod(t,3)*42)-5
	if shine < 64:
		for x in 32:
			for j in 3:
				var row := shine-x+j
				if row >= 0 and row < 32 and weapon.get_pixel(x,row).a > .8:
					canvas.set_pixel(36+x,y+row,weapon.get_pixel(x,row).lerp(Kit.INK,.55))
	(texture as ImageTexture).update(canvas)
