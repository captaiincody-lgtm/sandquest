extends Control
## One pixel grid for all moving details, anchored to the same crop as the valley.
const VALLEY := preload("res://assets/title/valley.webp")
const CANVAS := Vector2(640,360)
var time := 0.0
var clouds: Array[Texture2D] = []
var dim := false

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for n in 4: clouds.append(_cloud(n))

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	var frame := int(time*24)
	time += delta
	if int(time*24) != frame: queue_redraw()

func _draw() -> void:
	var s := maxf(size.x/CANVAS.x,size.y/CANVAS.y)
	var origin := ((size-CANVAS*s)*.5).round()
	draw_set_transform(origin,0,Vector2.ONE*s)
	draw_texture_rect(VALLEY,Rect2(Vector2.ZERO,CANVAS),false)
	air(self,time)
	draw_set_transform(Vector2.ZERO)
	if dim: draw_rect(Rect2(Vector2.ZERO,size), Color(Kit.DARK,.58))

static func _cloud(n: int) -> Texture2D:
	var image := Image.create(108,24,false,Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 943+n
	var lobes := []
	for j in 12:
		var x := rng.randi_range(10,92)
		lobes.append(Vector3(x,rng.randf_range(8,22),rng.randf_range(4,18)*(1-absf(x-50)/60)))
	for x in 108:
		var h := 0.0
		for p in lobes:
			var u: float = (x-p.x)/p.y
			h = maxf(h,p.z*sqrt(maxf(0,1-u*u)))
		for y in int(h):
			var color := Color("#9b5f99") if y>3 else Color("#e48c95")
			if y < 1 or (y > h-3 and x<48): color = Color("#ffc19c")
			image.set_pixel(x,18-y,color)
	for j in 7:
		image.fill_rect(Rect2i(rng.randi_range(0,70),rng.randi_range(19,23),rng.randi_range(4,28),1),Color("#ffbd9d"))
	return ImageTexture.create_from_image(image)

func air(canvas, t: float) -> void:
	# Far and near layers drift at different speeds. Fade before the castle spires.
	for i in 9:
		var far := i < 5
		var x := fposmod(i*133 + t*(2.6 if far else 5.4),610)-112
		var y: int = [5,18,0,13,7,68,99,76,49][i]
		var opacity := smoothstep(-95,40,x)*(1-smoothstep(330,438,x))
		var span := Vector2(80,14) if far else Vector2(116,23)
		canvas.draw_texture_rect(clouds[i%4],Rect2(Vector2(x,y).round(),span),false,Color(1,1,1,opacity*(.24 if far else .59)))
	for i in 34:
		var p := Vector2(56+(i*181)%560,4+(i*43)%61)
		var k := maxf(0,sin(t*1.5+i*4.2))
		canvas.draw_rect(Rect2(p,Vector2.ONE),Color(1,.92,.74,k))
		if k>.96 and i%4==0: _star(canvas,p,2,Color(1,.89,.67,.8))
	# Migrating silhouettes, with staggered upstrokes.
	for i in 6:
		var x := fposmod(t*10+245,520) - i*8
		if x<70 or x>447: continue
		var p := Vector2(x,95+sin(t*.75+i*.35)*3+i*2.3+(i%2)*4).round()
		var flap := roundi(sin(t*5.4+i)*1.55)
		for side in [-1,1]:
			canvas.draw_rect(Rect2(p+Vector2(side,-1),Vector2(1,1)),Kit.BG)
			canvas.draw_rect(Rect2(p+Vector2(2*side,flap-1),Vector2(1,1)),Kit.BG)
		canvas.draw_rect(Rect2(p,Vector2.ONE),Kit.BG)
	# Broken reflection under the middle arch.
	for i in 40:
		var y := 265+(i*23)%56
		var x := 377+sin(t*.8+i*13.8)*(9+(y-265)*.44)
		var k := sin(t*3.2+i*3.1)
		if k>0: canvas.draw_rect(Rect2(roundf(x),y,1+roundf(k*6),1),Color(1,1,.78,k*.9))
	for i in 42:
		var p := Vector2((i*143)%640+sin(i+t*.8)*9,283+(i*31)%73+cos(i+t*1.3)*7).round()
		var glow := sin(t*1.7+i*37)
		if glow<=0: continue
		canvas.draw_rect(Rect2(p-Vector2.ONE,Vector2.ONE*3),Color(1,.65,.18,.25*glow))
		canvas.draw_rect(Rect2(p,Vector2.ONE),Color(1,.95,.48,glow))

static func _star(canvas, p: Vector2, r: int, color: Color) -> void:
	canvas.draw_rect(Rect2(p.x-r,p.y,2*r+1,1),color)
	canvas.draw_rect(Rect2(p.x,p.y-r,1,2*r+1),color)

# Hand-set capitals. The S and Q rise above the small caps.
const GLYPHS := {
	"S":["001111111","011111111","111000011","111000001","111100000","011111100","000111110","100000111","110000111","111111110","111111100"],
	"A":["000111000","000111000","001111100","001101100","011101110","011000110","011111110","111111111","110000011","110000011","111000111"],
	"N":["111000111","111000011","111100011","111110011","110110011","110111011","110011011","110011111","110001111","110000111","111000011"],
	"D":["111111100","011111110","011000111","011000011","011000011","011000011","011000011","011000011","011000111","011111110","111111100"],
	"Q":["001111100","011111110","111000111","110000011","110000011","110000011","110000011","110010011","111011111","011111110","001111110","000000111","0000000111"],
	"U":["111000111","110000011","110000011","110000011","110000011","110000011","110000011","110000011","111000111","011111110","001111100"],
	"E":["11111111","01111111","01100001","01100000","01100100","01111100","01100100","01100000","01100001","01111111","11111111"],
	"T":["111111111","111111111","100111001","000111000","000111000","000111000","000111000","000111000","000111000","000111000","001111100"]
}
static var _mark: Texture2D

static func logo() -> Texture2D:
	if _mark: return _mark
	var img := Image.create(228,48,false,Image.FORMAT_RGBA8)
	var ink := Color("#1a122c")
	var mask := {}
	var x := 9
	for i in 9:
		var rows: Array = GLYPHS["SANDQUEST"[i]]
		var scale_y := 3 if i in [0,4] else 2
		var scale_x := 3 if i in [0,4] else 2
		for y in rows.size():
			for j in rows[y].length():
				if rows[y][j]=="1":
					for u in scale_x:
						for v in scale_y:
							mask[Vector2i(x+j*scale_x+u,36+(y-11)*scale_y+v)] = true
		x += rows[0].length()*scale_x+3
	for p in mask:
		img.fill_rect(Rect2i(p-Vector2i(2,2),Vector2i(5,8)),ink)
	for p in mask: img.set_pixelv(p+Vector2i(0,3),Color("#9c4635"))
	for p in mask:
		var c := Color("#fff4b2") if p.y<19 else (Color("#ffcf63") if p.y<26 else Color("#ee9038"))
		if not mask.has(p+Vector2i.DOWN): c = Color("#b8572e")
		elif not mask.has(p+Vector2i.UP) or not mask.has(p+Vector2i.LEFT): c = Color("#fffadd")
		img.set_pixelv(p,c)
	_mark = ImageTexture.create_from_image(img)
	return _mark
