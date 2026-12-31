extends TextureRect
## Small pixel canvases. Only read the recipe, never advance combat or consume gear.
const NIGHT := Color("#0c0d20")
const BRASS := Color("#b77244")
const GOLD := Color("#ffd379")
const LIGHT := Color("#fff8de")
var canvas: Image
var base: Image
var stones: Array[Image] = []
var inks: Array[Color] = []
var forms: Array = []
var elapsed := 0.0
var accent := false

func _init(kind: String, ids: Array, active := false, patterns := []) -> void:
	name = kind
	accent = active
	forms = patterns
	var dims: Vector2i = {"Wheel": Vector2i(180,64), "Weave": Vector2i(112,54), "Bezel": Vector2i(24,24)}[kind]
	canvas = Image.create(dims.x,dims.y,false,Image.FORMAT_RGBA8)
	texture_filter = TEXTURE_FILTER_NEAREST
	mouse_filter = MOUSE_FILTER_IGNORE
	expand_mode = EXPAND_IGNORE_SIZE
	size_flags_horizontal = SIZE_SHRINK_CENTER
	size_flags_vertical = SIZE_SHRINK_CENTER
	custom_minimum_size = Vector2(dims) * (3 if kind == "Wheel" else 2)
	for id in ids:
		var im := (load("res://assets/icons/%s.png" % id) as Texture2D).get_image()
		im.convert(Image.FORMAT_RGBA8)
		var px := 32 if kind == "Wheel" else 16
		im.resize(px,px,Image.INTERPOLATE_NEAREST)
		stones.append(im)
		inks.append(Gems.ink(Gems.element(id)))
	if not inks: inks.append(Kit.LINE)
	_back(dims)
	base = canvas.duplicate()
	texture = ImageTexture.create_from_image(canvas)
	sample(0)

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	var old := int(elapsed*24)
	elapsed += delta
	if old != int(elapsed*24): sample(elapsed)

func sample(t: float) -> void:
	canvas.blit_rect(base,Rect2i(Vector2i.ZERO,base.get_size()),Vector2i.ZERO)
	if name == "Wheel": _wheel(t)
	elif name == "Weave": _weave(t)
	else: _bezel(t)
	(texture as ImageTexture).update(canvas)

func _box(x: int,y: int,w: int,h: int,c: Color) -> void:
	canvas.fill_rect(Rect2i(x,y,w,h),c)

func _star(x: int,y: int,r: int,c: Color) -> void:
	_box(x-r,y,2*r+1,1,c)
	_box(x,y-r,1,2*r+1,c)
	_box(x,y,1,1,LIGHT)

func _oval(x: int,y: int,w: int,h: int,c: Color) -> void:
	for j in range(-h,h+1):
		var dx := roundi(w*sqrt(1.0-float(j*j)/(h*h)))
		_box(x-dx,y+j,dx*2+1,1,c)

func _stone(i: int,x: int,y: int) -> void:
	var im := stones[i]
	canvas.blend_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),Vector2i(x,y)-im.get_size()/2)

func _back(d: Vector2i) -> void:
	canvas.fill(Color.TRANSPARENT if name == "Bezel" else NIGHT)
	if name == "Bezel": return
	for y in range(2,d.y-2):
		var v := sin(PI*y/d.y)
		_box(2,y,d.x-4,1,NIGHT.lerp(Color("#33315a"),v*v*0.6))
	for i in 44:
		_box(5+(i*71)%(d.x-10),5+(i*i*23)%(d.y-10),1,1,Kit.BG3)
	for x in [3,d.x-4]:
		for y in [3,d.y-4]:
			_box(mini(x,d.x-13),y,10,1,BRASS)
			_box(x,mini(y,d.y-11),1,8,BRASS)
			_star(x,y,1,GOLD)
	if name != "Wheel": return
	for x in [31,149]:
		for r in range(23,0,-1):
			_oval(x,29,r,r,NIGHT.lerp(inks[0],0.45*(1.0-r/23.0)))
		_oval(x,52,20,4,NIGHT)
		_oval(x,50,18,4,BRASS)
		_oval(x,49,18,3,GOLD)
		_oval(x,49,16,2,Kit.BG3)
	for x in [56,115]:
		for i in 8:
			_box(x+i,31,1,1,BRASS)
			_box(x+8-i,31-i,2,1,GOLD)
			_box(x+8-i,31+i,2,1,GOLD)
	for r in range(20,0,-1):
		var c := Kit.BG3 if r > 12 else Kit.DARK
		if r in [20,12,6]: c = BRASS
		if r in [19,11,5]: c = GOLD
		if r in [17,15]: c = Kit.LINE
		_oval(90,30,r,r,c)
	_box(74,49,33,5,BRASS)
	_box(72,53,37,2,GOLD)
	_box(77,50,27,2,Kit.DARK)

func _wheel(t: float) -> void:
	var hue := inks[0]
	var flash := sin(PI*clampf(t/0.85,0,1)) if accent else 0.0
	_stone(0,31,31)
	_stone(1,149,28+roundi(2*sin(t*3)-5*flash))
	for i in 12:
		var a := TAU*i/12+t*1.3+minf(1,t)*3*float(accent)
		for r in range(6,19):
			_box(89+roundi(r*cos(a)),29+roundi(r*sin(a)),2,2,BRASS if r < 11 else Kit.DIM)
		_box(89+roundi(19*cos(a)),29+roundi(19*sin(a)),2,2,GOLD)
	_oval(90,30,3,3,hue)
	_star(89,29,1,LIGHT)
	# A brass dop holds the stone to the upper edge of the lap.
	for i in 16:
		_box(103+i,14-roundi(i*.65),3,4,BRASS)
		_box(103+i,14-roundi(i*.65),3,1,GOLD)
	_oval(103,15,4,3,hue)
	for i in 15:
		var p := fposmod(t*1.8+i*.381,1)
		var x := 104+roundi(p*(8+i%6*3))
		var y := 16+roundi(p*(i%7-5)*4+17*p*p)
		_box(x,y,2,1,LIGHT.lerp(hue,p).lerp(NIGHT,p*p))
	_star(104,17,2+roundi(sin(t*20)),GOLD)
	for i in 8:
		var a := TAU*i/8+t*.8
		var r := 17+roundi(8*flash)
		_star(149+roundi(r*cos(a)),28+roundi(r*sin(a)),roundi(flash*2+maxf(0,sin(4*t+i))),hue)

func _bezel(t: float) -> void:
	var rim := GOLD if accent else Kit.LINE
	_oval(12,12,11,11,NIGHT)
	_oval(12,12,10,10,rim)
	_oval(12,12,9,9,inks[0].darkened(.48))
	_oval(12,12,8,8,NIGHT)
	for i in 4:
		var a := i*PI/2
		_box(11+roundi(9*cos(a)),11+roundi(9*sin(a)),3,3,rim)
	if stones: _stone(0,12,12)
	else: _star(12,12,3,rim)
	if accent: _star(12+roundi(10*cos(t*2)),12+roundi(10*sin(t*2)),1,LIGHT)

## One beat per attack form, in the same order as Synergies.describe.
func _weave(t: float) -> void:
	var beat := t/1.6
	var form: String = forms[int(beat)%forms.size()]
	var p := fposmod(beat,1)
	var glow := sin(PI*p)
	var origin := Vector2(56,22)
	for i in 72:
		var angle := TAU*i/72
		var c := inks[i%inks.size()]
		var point := origin
		match form:
			"wave":
				point += Vector2(63*p-31+cos(angle*.4-1.25)*10,sin(angle*.4-1.25)*16)
			"pool","aura":
				var radius := (0.5+0.5*glow) if form == "aura" else fposmod(p+float(i%2)*.5,1)
				point += Vector2(cos(angle)*38,sin(angle)*(17 if form == "aura" else 9))*radius
			"nova","brand":
				var r := p if form == "nova" else (0.55-p*.6 if p < .65 else (p-.65)*2.8)
				point += Vector2(cos(angle)*35,sin(angle)*18)*r
			"chain","beam":
				var offset := 7*sin(angle*3+floor(p*10))+3*sin(angle*9) if form == "chain" else 2*sin(angle*2-t*8)
				point += Vector2(i-36,offset)
			"rain","spikes":
				var step := i/12
				var height := i%12
				var y := fposmod(p*1.5+step*.37,1)*24-16+height
				if form == "spikes": y = 11-height*2*maxf(0,sin(PI*(p*1.6-step*.14)))
				point += Vector2(step*12-30+(height*.27 if form == "rain" else 0.0),y)
			"vortex","orbit":
				var a := angle*3-t*4 if form == "vortex" else TAU*(i/24)/3+t*3-(i%24)*.035
				point += Vector2(cos(a)*34,sin(a)*15)*(angle/TAU if form == "vortex" else 1.0)
			"seekers":
				var x := p-(i%15)*.011
				point += Vector2(70*x-32,(i/15-2)*sin(x*PI)*7)
		_box(roundi(point.x),roundi(point.y),2,2,NIGHT.lerp(c,glow).lightened(.18 if i%6 == 0 else 0.0))
	_star(56,22,1+roundi(3*glow),LIGHT)
	for i in stones.size():
		var x := 56+20*i-10*(stones.size()-1)
		_oval(x,43,9,9,inks[i].darkened(.3))
		_oval(x,43,8,8,NIGHT)
		_stone(i,x,43)
