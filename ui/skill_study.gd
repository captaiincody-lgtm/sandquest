extends Control
## A diagram of each technique. No live casts, combat timers or loot RNG.
const W := 288
const H := 104
var skill: String
var hero: PaperDoll
var canvas := Image.create(W, H, false, Image.FORMAT_RGBA8)
var effects: ImageTexture
var elapsed := 0.0
var passive: bool

func _init(id: String) -> void:
	name = "SkillStudy"
	skill = id
	passive = Classes.SKILLS[id].type == "passive"
	custom_minimum_size = Vector2(W, H) * 2
	size_flags_horizontal = SIZE_SHRINK_CENTER
	size_flags_vertical = SIZE_SHRINK_CENTER
	texture_filter = TEXTURE_FILTER_NEAREST
	_yard()
	add_child(_layer())
	hero = PaperDoll.hero(Game.p, 192)
	hero.size = Vector2.ONE * 192
	add_child(hero)
	canvas.fill(Color.TRANSPARENT)
	var front := _layer()
	effects = front.texture
	add_child(front)
	sample(0)

func _layer() -> TextureRect:
	var layer := TextureRect.new()
	layer.texture = ImageTexture.create_from_image(canvas)
	layer.size = custom_minimum_size
	layer.mouse_filter = MOUSE_FILTER_IGNORE
	return layer

func _box(x: int, y: int, w: int, h: int, color: Color) -> void:
	canvas.fill_rect(Rect2i(x, y, w, h), color)

func _disc(x: int, y: int, r: int, color: Color) -> void:
	for j in range(-r, r+1):
		var half := roundi(sqrt(r*r-j*j))
		_box(x-half, y+j, half*2+1, 1, color)

func _yard() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 364
	for y in 64: _box(0, y, W, 1, Color("#141939").lerp(Color("#81629c"), y/64.0))
	for i in 98: _box(rng.randi_range(0,W), rng.randi_range(0,44), 1, 1, Color("#bfbce5"))
	_disc(183, 21, 14, Color("#776daa"))
	_disc(183, 21, 11, Color("#fff0c8"))
	_disc(187, 18, 10, Color("#393567"))
	for x in W:
		var y := roundi(39+sin(x*.07)*6+sin(x*.16)*3)
		_box(x, y, 1, 30, Color("#3d3968"))
	for x in range(0,W,7):
		var top := rng.randi_range(27,52)
		for j in range(top,62):
			var d := (j-top)/5 + (j-top)%7/3
			_box(x-d,j,2*d+1,1,Color("#20223f"))
	_box(0,60,W,44,Color("#171932"))
	for j in 5:
		for i in range(-1,13):
			var x := 24*i + j%2*12
			var y := 61+j*9
			_box(x,y,23,8,Color("#353555").lightened(rng.randf_range(0,.06)))
			_box(x,y,22,1,Color("#585675"))
	for x in range(0,W,18):
		_box(x,53,17,10,Color("#252439"))
		_box(x,51,17,3,Color("#676080"))
	for x in [18,269]:
		_box(x-6,13,13,51,Color("#171933"))
		for j in 6:
			_box(x-5,15+j*8,10,7,Color("#474264"))
			_box(x-5,15+j*8,2,7,Color("#766286"))
		_box(x-8,10,17,5,Color("#78698c"))
		_box(x-5,23,11,27,Color("#922e54"))
		for j in 6: _box(x-5+j,50+j,11-j*2,1,Color("#922e54"))
		for j in range(-4,5): _box(x-3+absi(j)*3/4,34+j,7-absi(j)*3/2,1,Kit.HOT)

func _target(x: int) -> void:
	_box(x-9,83,19,3,Color("#171729"))
	_box(x-3,48,7,35,Color("#552e35"))
	_box(x-2,48,3,34,Color("#bc7552"))
	for i in 6:
		_disc(x,54,16-i*3,Color(["#271b32","#bc7749","#ffdb96","#bb4146","#ffe0a4","#961e3f"][i]))

func _ring(x: int, y: int, radius: float, color: Color, tilt := .26) -> void:
	for i in 200:
		var angle := TAU*i/200
		_box(x+roundi(radius*cos(angle)), y+roundi(radius*tilt*sin(angle)), 2, 2, color)

func _burst(x: int, y: int, t: float, color: Color) -> void:
	if t < 0 or t >= .46: return
	for i in 26:
		var radius := (10+i%5*10)*sqrt(t*2)
		var size_px := 4-int(t*8)
		_box(x+roundi(cos(i*2.4)*radius), y+roundi(sin(i*2.4)*radius*.74+t*t*60), size_px, size_px, color if i%3 else Color.WHITE)

func _process(delta: float) -> void:
	elapsed += delta
	if int(elapsed*30) != int((elapsed-delta)*30): sample(fmod(elapsed, 2.4))

func sample(t: float) -> void:
	canvas.fill(Color.TRANSPARENT)
	var radial := skill in ["frost_nova","whirlwind","anchor_slam","fan_of_knives"]
	var x := 144 if radial or passive else 63
	var u := t-.58
	var ice := Color("#89eaff")
	var gold := Color("#ffb245")
	hero.row = 0 if passive else 2
	hero.anim = "idle" if passive or t < .18 or t >= 1.05 else "heavy"
	hero.frame_override = int(t*4)%8 if hero.anim == "idle" else clampi(int((t-.18)*9.2),0,7)
	var lift := 0
	if passive:
		_ring(x,81,35+sin(t*TAU/2.4)*4,Kit.HOT)
		for i in 16:
			var p := fmod(t/2.4+i*.13,1.0)
			_box(x+roundi(36*cos(i*2.4+p)),81-roundi(60*p),2,2,Kit.HOT if i%2 else Kit.JADE)
	elif radial:
		for at in [78,210]: _target(at)
		if skill == "anchor_slam":
			lift = roundi(18*sin(PI*clampf((t-.18)/.4,0,1)))
			if u > -.42 and u < .16:
				var y := 70 + roundi(minf(0, u)*180)
				_ring(171,y-34,5,ice,1)
				_box(169,y-30,5,30,ice)
				_box(161,y-26,21,3,Color.WHITE)
				for j in range(-14,15):
					_box(171+j,y-j*j/17,2,4,ice)
				for at in [156,183]: _box(at,y-13,6,6,Color.WHITE)
		if skill == "whirlwind" and u >= 0 and u < .72:
			hero.row = (2+int(u*8/.18))%8
			hero.anim = "attack"
			hero.frame_override = 4
		if u >= 0 and u < .96:
			var p := fmod(u,.18)/.18 if skill == "whirlwind" else minf(1,u*2.1)
			if skill == "fan_of_knives":
				for i in 12:
					var angle := i*PI/6
					for j in 14:
						var r := 13+u*320+j
						_box(x+roundi(cos(angle)*r),53+roundi(sin(angle)*r*.38),3,2,Color("#b489ff") if j<6 else Color.WHITE)
			elif p < 1 and u < .72:
				var y := 54 if skill == "whirlwind" else 76
				_ring(x,y,35+p*65,ice)
				_ring(x,y-3,30+p*65,Color.WHITE)
				if skill == "frost_nova":
					for i in 16:
						var a := TAU*i/16
						var h := roundi(23*sin(p*PI))
						for j in h:
							_box(x+roundi(cos(a)*p*95)+j/4,y+roundi(sin(a)*p*22)-j,1+(h-j)/4,1,ice if j<h*.7 else Color.WHITE)
			for at in [78,210]: _burst(at,54,fmod(u,.18) if skill == "whirlwind" and u<.72 else u-.17,ice)
	else:
		_target(202)
		var p := clampf(u/.44,0,1)
		match skill:
			"shield_bash":
				x += roundi(108*smoothstep(-.15,.08,u)*(1-smoothstep(.38,1.2,u)))
				if u >= 0 and u < .25: _ring(x+22,54,21,gold,1)
				_burst(192,54,u-.08,gold)
			"shadowstep":
				if u >= 0 and u < 1.45:
					x = 235
					hero.row = 6
				for at in [63,235]:
					_burst(at,56,u,Color("#ba73ff"))
					_burst(at,56,u-1.45,Color("#ba73ff"))
			"arrow_rain":
				for wave in 6:
					var phase := u-wave*.22
					if phase < 0 or phase > .48: continue
					for i in 5:
						var a := 163+i*19+wave%2*6
						var b := roundi(phase*300)-23-i%2*9
						_box(a,b,1,17,Color("#f5d8a1"))
						_box(a-1,b+15,3,3,Color.WHITE)
					_burst(202,67,phase-.27,Kit.JADE)
			"piercing_shot":
				_target(139)
				var a := roundi(83+u*270)
				if u >= 0 and u < .9:
					_box(a-37,54,37,2,Kit.JADE)
					for j in 6: _box(a+j,49+j,1,11-j*2,Color.WHITE)
				for at in [139,202]: _burst(at,54,u-(at-83)/270.0,Kit.JADE)
			"fireball","cannonball":
				var fire := skill == "fireball"
				if u >= 0 and p < 1:
					for i in range(8,-1,-1):
						var q := maxf(0,p-i*.03)
						var a := roundi(85+117*q)
						var b := 53 if fire else roundi(53-30*sin(PI*q))
						_disc(a,b,8-i,Color("#ff5830") if fire else Color("#9b98ad"))
						if i == 0:
							_disc(a,b,7,gold if fire else Color("#211f39"))
							_disc(a-2,b-2,3,Color("#fff3bd") if fire else Color("#787794"))
				_burst(202,54,u-.44,gold)
				if u >= .44 and u < .72: _ring(202,54,(u-.44)*150,gold,1)
	hero.position = Vector2((x-48)*2,8-lift*2)
	effects.update(canvas)
