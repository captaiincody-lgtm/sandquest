extends TextureRect
## Pixel display case. Only the presentation clock runs while paused.
const W := 180
const H := 68
const NIGHT := Color("#101125")
var canvas := Image.create(W,H,false,Image.FORMAT_RGBA8)
var base: Image
var icon: TextureRect
var hue: Color
var elapsed := 0.0
var restored: bool
var potion: bool

func _init(id: String, used: bool) -> void:
	name = "ItemStudy"
	texture_filter = TEXTURE_FILTER_NEAREST
	custom_minimum_size = Vector2(W,H)*3
	size_flags_horizontal = SIZE_SHRINK_CENTER
	icon = Kit.icon(id,120)
	icon.size = Vector2(120,120)
	add_child(icon)
	restored = used
	potion = Items.ALL[id].tab == "consumables"
	hue = {"health_potion":Color("#ff638a"),"vigor_tonic":Kit.HOT,"lake_trout":Kit.JADE}.get(id,Items.color(id))
	if Items.ALL[id].has("brew") and not Items.ALL[id].get("food", false): hue = (load("res://assets/icons/%s.png" % id) as Texture2D).get_image().get_pixel(16, 21)
	_case()
	base = canvas.duplicate()
	texture = ImageTexture.create_from_image(canvas)
	sample(0)

func _box(x: int, y: int, w: int, h: int, c: Color) -> void:
	canvas.fill_rect(Rect2i(x,y,w,h),c)

func _ellipse(x: int,y: int,w: int,h: int,c: Color) -> void:
	for j in range(-h,h+1):
		var r := roundi(w*sqrt(1.0-float(j*j)/(h*h)))
		_box(x-r,y+j,2*r+1,1,c)

func _star(x: int,y: int,r: int,c: Color) -> void:
	_box(x-r,y,2*r+1,1,c)
	_box(x,y-r,1,2*r+1,c)
	_box(x,y,1,1,Color.WHITE)

func _case() -> void:
	canvas.fill(NIGHT)
	for i in range(6,0,-1):
		_ellipse(90,31,11*i,7*i,NIGHT.lerp(hue,.036*(7-i)))
	for i in 180:
		var a := i*TAU/180
		if i%15 > 2:
			_box(90+roundi(29*cos(a)),29+roundi(29*sin(a)),1,1,Kit.BRASS.darkened(.42))
		if i%15 == 0:
			_star(90+roundi(32*cos(a)),29+roundi(32*sin(a)),1,Kit.BRASS)
	for side in [-1,1]:
		for i in 3:
			var x: int = 90+side*(81-i*9)
			_box(x,0,1,13+i*6,Kit.BRASS.darkened(.3))
			for j in range(-4,5):
				var w := (4-absi(j))/2
				_box(x-w,15+i*6+j,2*w+1,1,hue if j<0 else hue.darkened(.4))
		for i in 13:
			_box(90+side*(88-i),65-i,1,1,Kit.BRASS)
			_box(90+side*(88-i),2,1,1,Kit.BRASS)
	_ellipse(90,62,52,5,NIGHT)
	for i in 8:
		_ellipse(90,60-i,36-i/2,5,[Kit.BRASS,NIGHT,Kit.BG3,Kit.BG3,NIGHT,Kit.HOT,Kit.BRASS,Kit.BG3][i])
	_ellipse(90,53,23,3,NIGHT)

func _process(delta: float) -> void:
	elapsed += delta
	if int(elapsed*24) != int((elapsed-delta)*24): sample(elapsed)

func sample(t: float) -> void:
	canvas.blit_rect(base,Rect2i(0,0,W,H),Vector2i.ZERO)
	var pulse := sin(PI*clampf(t/.7,0,1)) if restored else 0.0
	icon.position = Vector2(210,3*(9+roundi(2*sin(t*3)-4*pulse)))
	_ellipse(90,53,12+roundi(2*sin(t*3)),1,hue.darkened(.48))
	for i in 20:
		var p := fmod(t*.45+i*.381,1)
		var side := -1 if i%2 else 1
		var x := 90+side*(24+i*13%42)+roundi(3*sin(i+t*2))
		var y := 55-roundi(p*48)
		var c := NIGHT.lerp(hue,sin(p*PI))
		if potion:
			if i%3: _box(x,y,2,2,c)
			else:
				_ellipse(x,y,2,2,c)
				_box(x-1,y-1,3,3,NIGHT)
				_box(x-1,y-1,1,1,c.lightened(.4))
		elif p > .35 and p < .65: _star(x,y,roundi(2*sin(PI*(p-.35)/.3)),c)
		else: _box(x,y,1,1,c)
	if restored and t < .85:
		for i in 14:
			var a := TAU*i/14
			var r := 15+44*sqrt(t)
			_star(90+roundi(cos(a)*r),32+roundi(sin(a)*r*.56),roundi(3*pulse),hue)
