extends Control
## Miniature gathering scene. The hero uses the live sheet layers, while
## scenery and particles use a separate seed so opening the menu never rolls loot.
const W := 176
const H := 104
var skill: String
var hero: PaperDoll
var elapsed := 0.0
var duration: float
var canvas := Image.create(W, H, false, Image.FORMAT_RGBA8)
var rng := RandomNumberGenerator.new()
var effects: ImageTexture
var drop: TextureRect

func _init(id: String) -> void:
	name = "GatherStudy"
	skill = id
	duration = Life.ALL[id].time / Life.speed(Game.p.life[id].lv)
	custom_minimum_size = Vector2(W, H) * 2
	size_flags_horizontal = SIZE_SHRINK_CENTER
	size_flags_vertical = SIZE_SHRINK_CENTER
	texture_filter = TEXTURE_FILTER_NEAREST
	rng.seed = 4821
	_landscape()
	add_child(_layer())
	hero = PaperDoll.hero(Game.p, 192)
	hero.size = Vector2(192, 192)
	hero.position = Vector2({"lumberjacking": 40, "foraging": 46}.get(id, 20), 6)
	hero.row = 2
	hero.anim = Life.ALL[id].anim
	add_child(hero)
	canvas.fill(Color.TRANSPARENT)
	var front := _layer()
	effects = front.texture
	add_child(front)
	drop = Kit.icon(Life.ALL[id].get("item", "coin_2"), 36)
	drop.size = Vector2(36, 36)
	add_child(drop)
	sample(0.0)

func _layer() -> TextureRect:
	var layer := TextureRect.new()
	layer.texture = ImageTexture.create_from_image(canvas)
	layer.size = custom_minimum_size
	layer.mouse_filter = MOUSE_FILTER_IGNORE
	return layer

func _box(x: int, y: int, w: int, h: int, color: Color) -> void:
	canvas.fill_rect(Rect2i(x, y, w, h), color)

func _oval(x: int, y: int, w: int, h: int, color: Color) -> void:
	for j in range(-h, h + 1):
		var r := roundi(w * sqrt(maxf(0, 1.0 - float(j * j) / (h * h))))
		_box(x - r, y + j, 2*r + 1, 1, color)

func _leaves(x: int, y: int, r: int) -> void:
	_oval(x, y, r, r*2/3, Color("#153e42"))
	_oval(x-2, y-3, r-2, r/2, Color("#29664b"))
	for i in 22:
		var dx := rng.randi_range(-r+4, r-4)
		var dy := rng.randi_range(-r/2, r/4)
		_oval(x+dx, y+dy, 4, 3, Color("#47844d") if dy > -4 else Color("#80ad52"))

func _rock(x: int, y: int, r: int) -> void:
	for j in r:
		var w := mini(r, r/2+j)
		_box(x-w, y-r+j, w*2, 1, Color("#37354b"))
		if j < r-3:
			_box(x-w+2, y-r+j, w, 1, Color("#77758a"))
			_box(x+2, y-r+j, w-4, 1, Color("#535169"))
	_box(x-r/2, y-r, r, 2, Color("#b5a899"))
	for i in 6:
		var u: int = x + rng.randi_range(-r/2, r/2)
		var v := y - rng.randi_range(4, r-3)
		_box(u-1, v, 6, 4, Color("#763743"))
		_box(u, v-1, 4, 4, Color("#e67747"))
		_box(u, v-1, 3, 1, Color("#ffcc79"))

func _landscape() -> void:
	var quarry := skill == "mining"
	var lake := skill == "fishing"
	canvas.fill(Color("#efac85") if quarry else Color("#83cfe0"))
	_oval(132, 20, 11, 11, Color("#fff2bf"))
	for i in 22:
		_box(rng.randi_range(0, W), rng.randi_range(4, 31), rng.randi_range(8, 34), 2, Color("#ffefcd"))
	for x in W:
		var ridge := 34 + roundi(6*sin(x*.068)+4*sin(x*.14))
		_box(x, ridge, 1, 42, Color("#917386") if quarry else Color("#57939a"))
	for x in range(0, W, 5):
		var top := rng.randi_range(26, 47)
		for j in range(top, 64):
			var w := (j-top)/4
			_box(x-w, j, w*2+1, 1, Color("#315665") if quarry else Color("#266263"))
	_box(0, 59, W, 46, Color("#987364") if quarry else Color("#629149"))
	_box(0, 59, W, 4, Color("#c39973") if quarry else Color("#96bb59"))
	for i in 240:
		var x := rng.randi_range(0, W)
		var y := rng.randi_range(64, H)
		var shade := Color("#805e5b") if quarry else Color("#436e44")
		if i%3 == 0: shade = shade.lightened(.33)
		_box(x, y, rng.randi_range(2, 9), 1, shade)
		if not quarry and i%5 == 0: _box(x+1, y-2, 1, 3, shade)
	if lake:
		_box(0, 58, W, 47, Color("#26779a"))
		for i in 105:
			_box(rng.randi_range(0, W), rng.randi_range(58, H), rng.randi_range(2, 15), 1, Color("#62bfc6") if i%3 else Color("#23547d"))
		for i in 5:
			_box(0, 69+i*5, 82, 5, Color("#55363b"))
			_box(0, 69+i*5, 81, 4, Color("#bc794d"))
			_box(0, 69+i*5, 80, 1, Color("#ebae69"))
			_box(75, 71+i*5, 2, 1, Color("#623f3b"))
	elif quarry:
		_rock(159, 69, 34)
		_rock(114, 85, 33)
		_rock(136, 88, 17)
		_rock(9, 73, 18)
	else:
		for x in [6, 164]:
			_box(x-5, 0, 13, 67, Color("#473e38"))
			_box(x-4, 0, 4, 65, Color("#735239"))
			_leaves(x, 13, 28)
		if skill == "lumberjacking":
			_oval(111, 85, 32, 5, Color("#345343"))
			for j in range(14, 86):
				var w := 15 + maxi(0, j-70)/2
				_box(109-w, j, w*2, 1, Color("#402c34"))
				_box(111-w, j, w, 1, Color("#a35c39"))
				_box(115-w, j, w/2, 1, Color("#c48346"))
			for i in 32:
				_box(rng.randi_range(97, 121), rng.randi_range(22, 70), 2, rng.randi_range(3, 11), Color("#733f34"))
			for x in [76, 101, 135, 112]: _leaves(x, 12 if x==112 else 5, 32)
			_box(93, 54, 9, 4, Color("#ffcc76"))
		elif skill == "foraging":
			for x in [94, 107, 121]:
				_leaves(x, 79, 12)
				for i in 5:
					var u: int = x + rng.randi_range(-6, 6)
					var v := rng.randi_range(57, 72)
					_box(u, v, 1, 79-v, Color("#a0c55b"))
					_box(u-1, v, 4, 6, Color("#9657c7"))
					_box(u, v-1, 2, 4, Color("#f5baff"))
		else:
			_oval(102, 83, 23, 7, Color("#633f37"))
			_oval(102, 80, 18, 5, Color("#ae7042"))
			for j in 16:
				for s in [-1, 1]: _box(102+s*(j-8), 65+j, 3, 2, Color("#573435"))
	_oval({"lumberjacking": 68, "foraging": 71}.get(skill, 58), 85, 19, 4, Color("#283644"))

func _process(delta: float) -> void:
	var tick := int(elapsed*30)
	elapsed += delta
	if int(elapsed*30) != tick: sample(elapsed)

func sample(seconds: float) -> void:
	var t := fmod(seconds, duration + 0.55)
	var done := t >= duration
	hero.frame_override = 7 if done else Player.gather_frame(hero.anim, t)
	canvas.fill(Color.TRANSPARENT)
	var fishing := skill == "fishing"
	var point := Vector2(93, 56) if skill == "lumberjacking" else Vector2(90, 76)
	if fishing:
		point = Vector2(141, 84)
		if not done and t >= 0.4:
			var tip_y: int = [49,46,49,50][hero.frame_override-4]
			for j in 44:
				var u := j/43.0
				_box(98+j, roundi(lerpf(tip_y, point.y, u)+6*sin(PI*u)), 1, 1, Color("#efefcd"))
			_box(140, 81, 3, 5, Color("#ff634b"))
			_box(140, 81, 3, 2, Color.WHITE)
	var period := 0.9 if fishing else 0.6
	var age := t - (0.45 if fishing else 0.33)
	if not done and age >= 0:
		var q := fmod(age, period)
		if q < 0.36:
			for i in 7:
				var p := point + Vector2((i-3)*27*q, 390*q*q-(85+i%3*27)*q)
				_box(roundi(p.x), roundi(p.y), 3, 2, Color(Life.ALL[skill].chips[i%2]))
			if fishing:
				for s in [-1, 1]: _box(139+s*roundi(q*40), 86, 5, 1, Color("#c8ffef"))
	drop.visible = done
	if done:
		var y := roundi(point.y - 20 - 13*sin((t-duration)*PI/0.55))
		drop.position = Vector2(point.x*2-18, y*2-18)
		_box(int(point.x)-12, y, 24, 1, Kit.HOT)
		_box(int(point.x), y-12, 1, 24, Kit.HOT)
	effects.update(canvas)
