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
var utility: bool

func _init(id: String) -> void:
	name = "SkillStudy"
	skill = id
	passive = Classes.SKILLS[id].type in ["passive", "party"]
	utility = Classes.SKILLS[id].type == "utility"
	clip_contents = utility
	custom_minimum_size = Vector2(W, H) * 2
	size_flags_horizontal = SIZE_SHRINK_CENTER
	size_flags_vertical = SIZE_SHRINK_CENTER
	texture_filter = TEXTURE_FILTER_NEAREST
	_yard()
	add_child(_layer())
	hero = PaperDoll.hero(Game.p, 112 if utility else 192) # drawn small when it needs room overhead
	if id == "shield_bash":
		hero.who = Game.p.duplicate(true)
		hero.who.equip.main = null
		hero.who.equip.off = null
	hero.size = hero.custom_minimum_size
	hero.pivot_offset = hero.size * Vector2(0.5, 0.62)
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

func _bash(u: float) -> int:
	var thrust := smoothstep(-.17,.08,u)
	var retreat := smoothstep(.38,1.24,u)
	var brace := smoothstep(-.38,-.18,u)*(1-thrust)
	var x := 63 + roundi(98*thrust*(1-retreat)-8*brace)
	hero.anim = "run" if (u > -.17 and u < .08) or (u > .38 and u < 1.24) else "idle"
	hero.frame_override = int((u+.58)*17)%Doll.PLAYER_ANIMS[hero.anim][2]
	var sx := x+14+roundi(8*thrust*(1-smoothstep(.14,.4,u)))
	var sy := 57+roundi(4*brace-4*thrust*(1-retreat))
	_box(x+5,sy+3,sx-x-5,5,Color("#824733"))
	_box(x+6,sy+3,sx-x-6,2,Kit.HOT)
	for j in range(-16,17):
		var w := roundi(10*sqrt(1-j*j/256.0))
		_box(sx-w-2,sy+j,2*w+5,1,Color("#211933"))
		_box(sx-w,sy+j,2*w+1,1,Color("#e29144"))
		if w > 3:
			_box(sx-w+2,sy+j,2*w-3,1,Color("#794434"))
			_box(sx+w-1,sy+j,2,1,Color("#ffe496"))
			for k in range(-w+3,w-2,4): _box(sx+k,sy+j,2,1,Color("#af6240"))
	_disc(sx+3,sy,6,Color("#452b34"))
	_disc(sx+3,sy,5,Kit.HOT)
	_disc(sx+4,sy-1,3,Color("#fff1c4"))
	if u > -.15 and u < .09:
		for j in 4: _box(x-37+j%2*7,41+j*9,22,1,Kit.HOT)
	_burst(192,54,u-.08,Kit.HOT)
	return x

func _rain(u: float) -> void:
	for wave in 6:
		for i in 5:
			var age := u-wave*.22-i%3*.026
			if age < 0 or age > .44: continue
			var x := 159+i*20+wave%2*8
			var y := mini(80,roundi(age*310)-2)
			_box(x-1,y-28,3,24,Color("#392333"))
			_box(x,y-28,1,24,Color("#ffd58b"))
			for j in 4:
				_box(x-j,y-24-j,1,5,Kit.JADE)
				_box(x+j,y-24-j,1,5,Kit.JADE)
			for j in 8:
				var w := (j+1)/2
				_box(x-w,y-j,2*w+1,1,Color("#9ab4db"))
				_box(x-w,y-j,w+1,1,Color.WHITE)
			if age > .26:
				var d := roundi((age-.26)*52)
				for side in [-1,1]: _box(x+side*d,80-d,2,2,Kit.HOT)

func _slam(t: float) -> int:
	# Haul the anchor up, hang for a beat, then accelerate into the stones.
	var up := smoothstep(.1,.62,t)
	var down := pow(clampf((t-.69)/.31,0,1),2)
	var age := t-1
	var rebound := sin(PI*clampf(age/.24,0,1))
	var x := 165+roundi(9*up-6*down)
	var y := 80-roundi(35*(up-down)+6*rebound)
	var lift := 15*sin(PI*clampf((t-.39)/.61,0,1))
	hero.anim = "jump" if t >= .39 and t < 1.22 else "idle"
	hero.frame_override = clampi(int((t-.39)*5),0,3) if hero.anim == "jump" else int(t*4)%8
	var steel := Color("#6495b3")
	var edge := Color("#cff6ff")
	var ink := Color("#192036")
	if age > 0 and age < .5:
		for side in [-1,1]:
			for i in 28:
				_box(x+side*i,y+2+i/5+i%6/4,2,2,ink)
	if t < 1.6:
		# Chain slackens as the anchor rises.
		for i in 8:
			var k := i/7.0
			var a := roundi(155+(x-155)*k)
			var b := roundi(54-lift+(y-35-54+lift)*k+sin(PI*k)*9*up)
			_disc(a,b,2,ink)
			_box(a-1,b-1,2,2,Kit.HOT)
		if t > .78 and age < 0:
			for j in [-14,14]: _box(x+j,y-39,1,28,edge)
		for pad in [2,0]:
			var c := ink if pad else steel
			_disc(x,y-35,6+pad,c)
			_box(x-2-pad,y-31,5+pad*2,30,c)
			_box(x-11-pad,y-26-pad,23+pad*2,4+pad*2,c)
			for j in range(-15,16):
				_box(x+j,y-4-j*j/20-pad,1,5+2*pad,c)
			for side in [-1,1]:
				for j in 9:
					_box(x+side*15-j/2-pad,y-19+j-pad,j+1+2*pad,1+2*pad,c)
		_disc(x,y-35,3,ink)
		_box(x-2,y-29,2,23,edge)
		_box(x-11,y-26,23,1,edge)
		for j in range(-14,15): _box(x+j,y-4-j*j/20,1,1,edge)
		for j in 3: _box(x-3,y-21+j*2,7,1,Kit.HOT)
	if t >= 1.36 and t < 1.6:
		for row in range(38,84):
			if (row*7)%23 < (t-1.36)*96: _box(x-20,row,41,1,Color.TRANSPARENT)
	_burst(x,57,t-1.38,steel)
	_burst(x,78,age,edge)
	return roundi(lift-4*sin(PI*clampf(age/.22,0,1)))

## Movement skills: one pass from left to right. 
func _travel(t: float) -> void:
	var leap := skill == "leap"
	var x := 34.0
	var y := 0.0
	hero.row = 2
	hero.anim = "idle"
	hero.frame_override = int(t*4)%8
	hero.rotation = 0.0
	hero.visible = true
	var go := .42 if leap else .2
	var second := go+.36            # when Space is pressed again
	var land := go+1.13 if leap else second+.86
	if leap and t > .1 and t < go:
		hero.anim = "jump"
		hero.frame_override = 3
		if t > .3: _ring(34,81,8+(t-.3)*130,Kit.HOT)
	elif t >= go and t < land:
		var u := t-go
		hero.anim = "jump"
		if leap:
			y = 58*(1-pow(u/.565-1,2))
			x = 34+u*150
			if u < .3: _burst(34,80,u,Kit.HOT)
		elif t < second:
			y = 23*(1-pow(u/.36-1,2))
			x = 34+u*70
		else:
			var v := t-second
			y = 23+23*(1-pow(v/.36-1,2)) if v < .36 else 46*(1-pow((v-.36)/.5,2))
			x = 59+v*{"cartwheel": 95, "flash_step": 170, "blink": 0, "recoil": 105}[skill]
			if skill == "blink":
				y = maxf(0,23+44-pow(v,2)*90)
				x = 59
			elif skill == "cartwheel": hero.rotation = minf(1,v/.5)*TAU
		hero.frame_override = 0 if t-go < .25 else (1 if t < land-.3 else 2)
	elif t >= land:
		var v := t-land
		x = {"leap": 203, "cartwheel": 141, "flash_step": 205, "blink": 59, "recoil": 149}[skill]
		if skill == "cartwheel":
			x = minf(262,x+v*150)
			hero.anim = "run" if x < 262 else "idle"
			if x < 262:
				hero.frame_override = int(v*20)%10
				for j in 4: _box(int(x)-40+j%2*8,42+j*9,18,1,Color("#8fd06a"))
		elif skill == "recoil" and v < .62:
			x += v*170
			hero.anim = "roll"
			hero.frame_override = mini(7,int(v/.62*8))
		elif skill == "recoil": x = 254
		elif skill == "blink" and v > .35:
			_burst(59,56,v-.35,Color("#7cc4ff"))
			_burst(240,56,v-.35,Color("#7cc4ff"))
			x = 240
	if skill == "blink":
		for j in 5: # a wall to pass through
			_box(140,30+j*11,20,10,Color("#6d6684"))
			_box(140,30+j*11,20,2,Color("#938bab"))
		_burst(59,33,t-second,Color("#7cc4ff"))
	elif not leap and t >= second:
		var v := t-second
		if skill == "flash_step":
			_burst(57,61,v,Color("#fff2b0"))
			if v < .16:
				for i in 12: _box(57+roundi(cos(i*TAU/12)*v*180),61+roundi(sin(i*TAU/12)*v*110),3,2,Color.WHITE)
		elif skill == "cartwheel": _burst(57,58,v,Color("#8fd06a"))
		elif v < .5:
			var drop := roundi(v*v*60)
			_burst(59,74,v,Color("#ffb245"))
			_box(54,60+drop,11,12,Color("#2a2c3a"))
			_box(52,70+drop,15,4,Color("#4a4f5a"))
			_box(55,61+drop,3,9,Color("#6d7382"))
	if y > 4: _box(int(x)-7,82,14,2,Color("#171729"))
	hero.position = Vector2(x*2-56,66-y*1.6)

## The newer skills share one simple diagram each for a line, a spot, a circle and yourself, in the color of their element.
func _plain(show: String, u: float) -> void:
	var ink := Gems.ink(Classes.SKILLS[skill].get("element", "holy"))
	var times: int = mini(8, Classes.SKILLS[skill].get("times", 1))
	var gap := 0.62 / times
	match show:
		"line":
			for at in [150, 204]: _target(at)
			for i in times:
				var v := u - i * gap
				if v < 0 or v > 0.5: continue
				var a := roundi(84 + v * 330)
				var y := 54 + (i * 7) % 15 - 7
				_box(a - 26, y, 26, 2, Color(ink, 0.7))
				for j in 5: _box(a + j, y - 4 + j, 1, 9 - j * 2, Color.WHITE)
				for at in [150, 204]: _burst(at, 54, v - (at - 84) / 330.0, ink)
		"target":
			_target(202)
			for i in times:
				var v := u - i * gap
				_burst(202, 54, v, ink)
				if v >= 0 and v < 0.3: _ring(202, 82, 10 + v * 110, ink)
		"around":
			for at in [78, 210]: _target(at)
			for i in times:
				var v := u - i * gap
				if v < 0 or v > 0.4: continue
				_ring(144, 78, 20 + v * 190, ink)
				_ring(144, 75, 16 + v * 190, Color.WHITE)
				for at in [78, 210]: _burst(at, 54, v - 0.12, ink)
		"self":
			if u < 0: return
			for i in 22:
				var k := fmod(u * 0.9 + i * 0.137, 1.0)
				_box(144 + roundi(34 * cos(i * 2.4)), 84 - roundi(66 * k), 2, 2, ink if i % 2 else Color.WHITE)
			_ring(144, 81, 34 + sin(u * 7) * 3, ink)

func sample(t: float) -> void:
	canvas.fill(Color.TRANSPARENT)
	if utility:
		_travel(t)
		effects.update(canvas)
		return
	var show: String = Classes.SKILLS[skill].get("show", "")
	var own := show == "around" or show == "self"
	var radial := own or skill in ["frost_nova","whirlwind","anchor_slam","fan_of_knives"]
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
	elif show: _plain(show, u)
	elif radial:
		for at in [78,210]: _target(at)
		if skill == "anchor_slam":
			lift = _slam(t)
			u = t-1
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
				var center := 168 if skill == "anchor_slam" else x
				_ring(center,y,35+p*65,ice)
				_ring(center,y-3,30+p*65,Color.WHITE)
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
				x = _bash(u)
			"shadowstep":
				if u >= 0 and u < 1.45:
					x = 235
					hero.row = 6
				for at in [63,235]:
					_burst(at,56,u,Color("#ba73ff"))
					_burst(at,56,u-1.45,Color("#ba73ff"))
			"arrow_rain":
				_rain(u)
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
