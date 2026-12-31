extends TextureRect
## Small apothecary on the Life Skills page. Animation never awards items.
const INK := Color("#150f26")
const GLASS := Color("#bddaf4")
var canvas := Image.create(208, 86, false, Image.FORMAT_RGBA8)
var backdrop: Image
var dye: Color
var elapsed := 0.0
var poured: bool

func _init(id: String, finished: bool) -> void:
	name = "Cauldron"
	texture_filter = TEXTURE_FILTER_NEAREST
	custom_minimum_size = Vector2(416,172)
	size_flags_horizontal = SIZE_SHRINK_CENTER
	dye = {"health_potion": Color("#ed4162"), "vigor_tonic": Color("#f6a031")}.get(id, _tint(id))
	poured = finished
	_room()
	backdrop = canvas.duplicate()
	texture = ImageTexture.create_from_image(canvas)
	sample(0)

## The color of the bottle on the item's icon.
func _tint(id: String) -> Color: return (load("res://assets/icons/%s.png" % id) as Texture2D).get_image().get_pixel(16, 21)

func _box(x: int,y: int,w: int,h: int,c: Color) -> void:
	canvas.fill_rect(Rect2i(x,y,w,h),c)

func _oval(x: int,y: int,w: int,h: int,c: Color) -> void:
	for j in range(-h,h+1):
		var r := roundi(w*sqrt(1.0-float(j*j)/(h*h)))
		_box(x-r,y+j,2*r+1,1,c)

func _vial(x: int,y: int,r: int,c: Color,amount: float) -> void:
	_box(x-r/2-1,y-r*2,r+3,r+1,INK)
	_box(x-r/2,y-r*2,r+1,r+1,GLASS)
	if r > 5: _box(x-r/2+2,y-r*2+1,r-3,r,Color("#443957"))
	_box(x-r/2,y-r*2-1,r+1,3,Color("#cc8851"))
	_oval(x,y,r+1,r+1,INK)
	_oval(x,y,r,r,GLASS)
	_oval(x,y,r-1,r-1,Color("#443957"))
	for j in range(r-int(amount*(2*r-1)),r):
		var w := roundi((r-1)*sqrt(1.0-float(j*j)/(r*r)))
		_box(x-w,y+j,2*w+1,1,c if j < r/2 else c.darkened(.35))
	_box(x-r/2,y-r/2,2,r/2+1,Color.WHITE)

func _room() -> void:
	canvas.fill(INK)
	for j in 8:
		for i in 12:
			_box(19*i-j%2*9,9*j,18,8,Color("#33243c") if (i+j)%3 else Color("#402c47"))
	for x in [0,151]:
		for y in [19,42]:
			_box(x,y,57,5,Color("#573244"))
			_box(x,y,57,1,Color("#b57555"))
			for i in 4:
				_vial(x+8+13*i,y-6,4,Color(["#86d47b","#bf6bbb","#e4ad54","#62babe"][(x+y+i)%4]),.72)
	for x in [56,148]:
		_box(x,0,5,68,Color("#5b3440"))
		_box(x,0,1,68,Color("#915044"))
		for i in 6:
			_box(x+2,0,1,12+i,Kit.BRASS)
			_oval(x+2+(i%3-1)*4,13+i*2,2,5,Color("#3d7655") if i%2 else Color("#8bbd61"))
	for y in [66,73,80]:
		_box(0,y,208,6,Color("#80454a"))
		_box(0,y,208,1,Color("#c47b59"))
		for j in 11: _box((j*71+y)%208,y+2+j%3,8,1,Color("#583546"))
	for x in [17,29,39]:
		_box(x,54+x%8,6,18-x%8,Color("#ffe4a1"))
		_box(x+4,54+x%8,2,18-x%8,Color("#cc8466"))
	_oval(105,76,45,6,INK)
	_oval(105,75,32,4,Color("#a54437"))
	for x in [80,123]: _box(x,58,7,17,INK)
	for x in [71,139]:
		_oval(x,44,8,7,INK)
		_oval(x,44,5,4,Kit.BRASS)
		_oval(x,44,3,2,INK)
	_oval(105,48,33,23,INK)
	_oval(105,48,30,20,Color("#514769"))
	_oval(109,48,26,19,Color("#302a49"))
	_oval(105,38,35,10,INK)
	_oval(105,38,33,8,Color("#ac7391"))
	_oval(105,37,32,7,INK)
	for i in 5:
		_oval(83+i*11,54+int(sin(i*.8)*3),2,2,Kit.BRASS)
		_box(82+i*11,53+int(sin(i*.8)*3),2,1,Kit.HOT)

func _process(delta: float) -> void:
	elapsed += delta
	if int(elapsed*24) != int((elapsed-delta)*24): sample(elapsed)

func sample(t: float) -> void:
	canvas.blit_rect(backdrop,Rect2i(0,0,208,86),Vector2i.ZERO)
	for x in [17,29,39]:
		_oval(x+3,50+x%8,2,3+roundi(sin(x+t*10)),Color("#ff9944"))
		_box(x+3,51+x%8,1,3,Color("#fff9b7"))
	for i in 13:
		var h := 4+roundi(3*sin(i*2+t*12))
		_oval(81+i*4,73-h/2,3,h,Color("#e74b29"))
		_oval(81+i*4,73,2,h/2+1,Kit.HOT)
	_oval(105,38,29,5,dye.darkened(.3))
	_oval(105,37,27,4,dye)
	for i in 14:
		var p := fmod(t*(.5+.12*(i%4))+i*.37,1)
		var x := 85+i*19%41+roundi(3*sin(i+t*3))
		var y := 39-roundi(p*p*38)
		var r := 1+i%3
		_oval(x,y,r,r,dye.lightened(p*.8))
		if r>1: _oval(x,y,r-1,r-1,dye.darkened(.22))
		_box(x-1,y-1,1,1,Color.WHITE)
	var fill := smoothstep(.15,1.1,t) if poured else .2
	_vial(174,61,13,dye,fill)
	if poured:
		for i in 9:
			var x := 174+roundi(21*sin(2.4*i))
			var y := 68-roundi(fmod(i*.37+t*.55,1)*45)
			_box(x-2,y,5,1,Kit.HOT)
			_box(x,y-2,1,5,Color.WHITE)
	texture.update(canvas)
