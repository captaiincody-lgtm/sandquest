extends RefCounted
## Shared pixel cels, aligned with the actor's facing quad. No effect timers drive gameplay.
const SIDE := 80
const FPS := 18
const INTRO := 5
const LIMIT := 3
static var _cache := {}
var _layers: Array[Sprite3D] = []
var _ages := {}
var _clock := 0.0

func clear() -> void:
	for layer in _layers: layer.hide()
	_ages.clear()
	_clock = 0.0

func sync(quad: MeshInstance3D, active: Array, delta: float) -> void:
	if not active:
		if _ages: clear()
		return
	for e in _ages.keys():
		if e not in active: _ages.erase(e)
	for e in active:
		_ages[e] = _ages[e] + delta if _ages.has(e) else 0.0
	_clock += delta
	var count := mini(active.size(), LIMIT)
	while _layers.size() < count:
		var layer := Sprite3D.new()
		layer.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		layer.shaded = false
		layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		layer.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		var mesh := quad.mesh as QuadMesh
		layer.pixel_size = mesh.size.x / SIDE
		layer.position = mesh.center_offset + Vector3.BACK * (0.03 + 0.012 * _layers.size())
		quad.add_child(layer)
		_layers.append(layer)
	# Rotate through extra marks one at a time while keeping the actor's face clear.
	var first := int(_clock / 0.65) if active.size() > LIMIT else 0
	for i in _layers.size():
		var layer := _layers[i]
		layer.visible = i < count
		if not layer.visible: continue
		var e: String = active[(first+i)%active.size()]
		var tick := int(_ages[e]*FPS)
		var frame := tick if tick < INTRO else INTRO + (tick-INTRO)%FPS
		if not _cache.has(e): _cache[e] = {}
		if not _cache[e].has(frame):
			_cache[e][frame] = ImageTexture.create_from_image(paint(e, frame))
		layer.texture = _cache[e][frame]

const LIGHT := Color("#fffce7")
static func _dot(im: Image, x: int, y: int, c: Color, r := 0) -> void:
	im.fill_rect(Rect2i(x-r,y-r,r*2+1,r*2+1),c)

static func _star(im: Image,x: int,y: int,c: Color,r: int) -> void:
	im.fill_rect(Rect2i(x-r,y,2*r+1,1),c)
	im.fill_rect(Rect2i(x,y-r,1,2*r+1),c)
	_dot(im,x,y,LIGHT)

static func _line(im: Image,a: Vector2,b: Vector2,c: Color) -> void:
	var d := maxi(1,ceili(a.distance_to(b)))
	for i in d+1:
		var p := a.lerp(b,float(i)/d)
		_dot(im,roundi(p.x),roundi(p.y),c)

static func paint(e: String,frame: int) -> Image:
	var im := Image.create(SIDE,SIDE,false,Image.FORMAT_RGBA8)
	var ink := Gems.ink(e)
	var rim := ink.darkened(.54)
	var hi := ink.lightened(.52)
	var t := float(frame-INTRO)/FPS
	if frame < INTRO:
		# Short broken rays on first contact, never a full-screen flash.
		var p := float(frame)/INTRO
		for i in 9:
			var a := TAU*i/9+.14
			var ray := Vector2(cos(a),sin(a)*.8)
			var start := Vector2(40,46)+ray*(8+22*p)
			var tip := start+ray*(11-9*p)
			_line(im,start+Vector2.DOWN,tip+Vector2.DOWN,rim)
			_line(im,start,tip,ink)
			_star(im,roundi(tip.x),roundi(tip.y),hi,2 if frame < 3 else 1)
	match e:
		"fire":
			for i in 7:
				var p := fposmod(t+i*.37,1)
				var x := 16+i*8
				var h := roundi(9+6*sin(TAU*p))
				for j in h:
					var dx := roundi(2*sin(j*.44+TAU*p))
					var w := roundi(3*(1.0-float(j)/h))
					im.fill_rect(Rect2i(x+dx-w,67-j,w*2+1,1),Color("#e43628") if j > h*.56 else ink)
					if w > 1: _dot(im,x+dx,67-j,Color("#ffe56a"),1)
				_dot(im,x+roundi(3*sin(p*TAU)),51-roundi(19*p),ink.lerp(LIGHT,1-p))
		"water","dragon":
			for i in 6:
				var p := fposmod(t+i*.39,1)
				var x := 17+i*9
				var y := 29+roundi(36*p*p)
				if e == "dragon":
					x += roundi(4*(1-p))
					_line(im,Vector2(x+5,y-8),Vector2(x,y),rim)
				else:
					for j in 4: _dot(im,x,y-j,ink)
				_dot(im,x,y,rim,1)
				_dot(im,x,y-1,ink,1)
				_dot(im,x-1,y-1,hi)
				if p > .8:
					var r := roundi(35*(p-.8))
					for j in 18: _dot(im,x+roundi(r*cos(j*TAU/18)),68+roundi(r*.3*sin(j*TAU/18)),hi)
		"ice","earth":
			if e == "earth":
				# Broken ground stays put while the shards rise and settle.
				for side in [-1,1]:
					var last := Vector2(40,66)
					for j in 6:
						var tip := Vector2(40+side*(j+1)*6,66+(3 if j%2 == 0 else -1))
						_line(im,last+Vector2.DOWN,tip+Vector2.DOWN,Color("#311e29"))
						_line(im,last,tip,ink.lerp(hi,.5+.5*sin(TAU*t+j)))
						if j%2 == 0: _line(im,tip,tip+Vector2(side*5,4),ink)
						last = tip
			for i in 7:
				var x := 13+i*9
				var h := 6+roundi(3*sin(i*7.4+TAU*t))
				if e == "ice": h += 8 if i in [0,1,5,6] else 3
				for j in h:
					var w := roundi(4.0*(1.0-float(j)/h)) if e == "ice" else (2 if j == h-1 else 3)
					var dx := x+roundi((i-3)*j*.09)
					im.fill_rect(Rect2i(dx-w,68-j,w*2+1,1),rim)
					im.fill_rect(Rect2i(dx-w,68-j,w+1,1),hi if j == h-1 else ink)
				if e == "ice": _star(im,x,44-roundi(8*sin(i+TAU*t)),hi,1+i%2)
				else: _dot(im,x,54-roundi(4*cos(i+TAU*t)),ink,1)
		"poison":
			for i in 7:
				var p := fposmod(t+i*.31,1)
				var x := 15+i*8+roundi(3*sin(p*TAU))
				var y := 66-roundi(37*p)
				if p > .88:
					_star(im,x,y,ink,3)
					continue
				var r := 2+i%3
				for j in 24:
					var a := TAU*j/24
					_dot(im,x+roundi(r*cos(a)),y+roundi(r*sin(a)),ink if j > 11 else rim)
				_dot(im,x-1,y-r+1,hi)
		"lightning":
			for s in [-1,1]:
				var point := Vector2(40+s*13,22)
				for j in 7:
					var target := Vector2(40+s*(21+8*sin(j*4.3+s*floor(t*9))),28+j*6)
					_line(im,point+Vector2.RIGHT,target+Vector2.RIGHT,ink)
					_line(im,point,target,LIGHT)
					if j == 3: _line(im,target,target+Vector2(s*7,7),ink)
					point = target
				_star(im,int(point.x),int(point.y),ink,3)
		"air":
			for i in 3:
				var p := fposmod(t+i/3.0,1)
				var center := Vector2(11+58*p,57-9*i)
				for j in 30:
					var a := TAU*j/36.0
					var tip := center+Vector2(9*sin(a),-5*cos(a))
					_dot(im,roundi(tip.x),roundi(tip.y),ink.lerp(Color("#63bfc1"),j/30.0))
				var length := minf(center.x-3,22)
				_line(im,center+Vector2(0,-5),center+Vector2(-length,-5),hi)
				_line(im,center+Vector2(-6,-2),center+Vector2(-length*.8,-2),ink)
		"dark","holy":
			for i in 3:
				for j in 27:
					var a := t*TAU+i*TAU/3-j*.052
					var x := 40+roundi(29*cos(a))
					var y := 43+roundi(19*sin(a))
					if e == "holy": y = 22+roundi(5*sin(a)+2*sin(t*TAU))
					_dot(im,x,y,hi.lerp(ink if e != "dark" else Color("#40216d"),j/27.0),1 if j < 6 else 0)
					if j == 0: _star(im,x,y,hi,3)
				if e == "holy": _star(im,19+i*21,54-roundi(24*fposmod(t+i*.35,1)),ink,2)
	return im
