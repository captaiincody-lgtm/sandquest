class_name MapArt
## Pictures of each map, for the minimap and the map page. One pixel per meter.
static var _made := {}

## The picture of one map. Works out the land first if you haven't been there since launch.
static func of(id: String) -> Texture2D:
	if not _made.has(id):
		var here := WorldMap.id
		if id != here: WorldMap.use(id)
		_made[id] = _draw_dungeon() if WorldMap.in_dungeon() else _draw_map()
		if here and id != here: WorldMap.use(here)
	return _made[id]

static func info(id: String) -> Dictionary: return WorldMap.info(id)
## The part of a dungeon's map with anything on it, and a little room around it.
static func extent(id: String) -> Rect2:
	var m := info(id)
	var out := Rect2()
	for r in m.CAVE.rooms:
		var half := Vector2(r[2], r[5] if r.size() > 5 else r[2])
		var box := Rect2(Vector2(r[0], r[1]) - half, half * 2)
		out = out.merge(box) if out.has_area() else box
	if m.has("TOP"): out = out.merge(Rect2(m.TOP - Vector2.ONE * 21, Vector2.ONE * 42))
	return out.grow(9)

## True if this character has set foot there.
static func visited(p: Dictionary, id: String) -> bool:
	if id == "hearthlands" or p.map == id: return true
	var m := info(id)
	return m.STONES.any(func(s): return s.id in p.stones) or m.REGIONS.any(func(r): return r.id in p.regions)

const INK := {
	"grass":"#a7b765", "meadow":"#c1cd70", "forest":"#668e54", "deepwood":"#396657",
	"dirt":"#b89957", "path":"#e3be75", "redsand":"#cf8047", "dune":"#e7b35e",
	"rock":"#857663", "redrock":"#9c4936", "sand":"#f1d486", "gravel":"#aea084",
	"moss":"#949a6a", "paving":"#f1c77e", "sandstone":"#bf743d",
	"jadegrass":"#3f8f62", "jademoss":"#2c6658", "flagstone":"#c8d0b0"
}
static func X_(px: int) -> float: return px - WorldMap.HALF + 0.5
# Small relief symbols. A space leaves the underlying map visible.
const PINE := ["   1   ","  131  ","  132  "," 14321 ","  321  "," 14321 ","1433221","  11   "]
const CANE := [" 4  4 "," 34 3 ","13 43 ","3 13 1"," 1 31 "," 3  1 "," 1  3 "]
const PAGODA := ["   4   ","  343  "," 33433 ","  222  "," 34443 ","1333331"," 11111 "," 1 4 1 "]
const RIDGE := ["     1     ","    141    ","   14421   ","   43221   ","  1432221  "," 143132221 ","14331212221","  11  1111 "]
const DUNE := ["    444   ","  443224  ","4433222244","   11112  "]
const CACTUS := ["  13   ","  13 1 ","1 13 3 ","3 1322 ","2213   ","  13   "," 1122  "]
const HOUSE := ["  11   1 "," 1331111 ","143333321","143333321","111111111"," 1414441 "," 1441141 "," 1111111 "]
const DOME := ["   333   ","  34423  ","  34322  ","111111111","144444441","141441141","144441141","111111111"]

static func _stamp(img: Image, x: int, y: int, lines: Array, colors: Array) -> void:
	var left := x - int(lines[0].length()) / 2
	for j in lines.size():
		var row: String = lines[j]
		for k in row.length():
			var digit := row.unicode_at(k)-49
			if digit >= 0: img.set_pixel(left+k, y+j-lines.size()/2, colors[digit])

static func _roads(img: Image) -> void:
	# Draw all outlines before the centers to keep junctions open.
	for width in [5,3]:
		var color := Color("#835037") if width == 5 else Color("#ffe39a")
		for path in WorldMap.PATHS:
			for j in path.size()-1:
				var a := Vector2(path[j][0],path[j][1])
				var b := Vector2(path[j+1][0],path[j+1][1])
				var steps := maxi(1,ceili(a.distance_to(b)*2))
				for k in steps+1:
					var p := Vector2i(a.lerp(b,float(k)/steps).floor()) + Vector2i.ONE*WorldMap.HALF
					img.fill_rect(Rect2i(p-Vector2i.ONE*(width/2),Vector2i.ONE*width), color)

static func _draw_map() -> Texture2D:
	var desert := WorldMap.id == "sunscar"
	var img := Image.create(WorldMap.SIZE,WorldMap.SIZE,false,Image.FORMAT_RGB8)
	var palette := {}
	for key in INK: palette[key] = Color(INK[key])
	var tiles := PackedStringArray()
	tiles.resize(WorldMap.SIZE*WorldMap.SIZE)
	for y in WorldMap.SIZE:
		for x in WorldMap.SIZE:
			var X := x - WorldMap.HALF + .5
			var Z := y - WorldMap.HALF + .5
			var h := WorldMap.height(X,Z)
			var tile := WorldMap.tile_at(X,Z)
			var c: Color = palette[tile]
			var light := clampf((h-WorldMap.height(X-1,Z-1))*.34,-.34,.26)
			if h < WorldMap.WATER:
				tile = "water"
				c = Color("#53c5b5").lerp(Color("#185274"),clampf((WorldMap.WATER-h)*.28,0,1))
				light = 0
			elif h > 1 and fposmod(h, 2.5) < .18:
				light -= .09
			tiles[y*WorldMap.SIZE+x] = tile
			var grain := ((x*73 ^ y*139 ^ x*y*17) % 19 - 9) * .004
			img.set_pixel(x,y,c.lerp(Color("#fff5bb") if light+grain > 0 else Color("#37273a"),absf(light+grain)))
	# Shoreline ink and short wave crests.
	for y in range(1,WorldMap.SIZE-1):
		for x in range(1,WorldMap.SIZE-1):
			var i := y*WorldMap.SIZE+x
			if tiles[i] != "water": continue
			if tiles[i-1] != "water" or tiles[i+1] != "water" or tiles[i-WorldMap.SIZE] != "water" or tiles[i+WorldMap.SIZE] != "water":
				img.set_pixel(x,y,Color("#265368"))
			elif y%5 == 0 and (x+y*7)%13 < 4:
				img.set_pixel(x,y,Color("#86dfcf"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1931
	for y in range(7,WorldMap.SIZE-7,6):
		for x in range(7,WorldMap.SIZE-7,7):
			var u := x+rng.randi_range(-2,2)
			var v := y+rng.randi_range(-1,1)
			var tile := tiles[v*WorldMap.SIZE+u]
			var roll := rng.randf()
			if tile in ["forest","deepwood"] and roll < .85:
				_stamp(img,u,v,PINE,[Color("#234538"),Color("#33634d"),Color("#72a954"),Color("#b7ce69")])
			elif tile in ["jadegrass","jademoss"] and roll < .62:
				if tile == "jadegrass" and WorldMap.noise(X_(u)*.05+9, X_(v)*.05) > .52: _stamp(img,u,v,CANE,[Color("#1f5a3c"),Color("#3f8a3c"),Color("#7fc050"),Color("#c8ee7c")])
				else: _stamp(img,u,v,PINE,[Color("#153c34"),Color("#22554a"),Color("#3f9a68"),Color("#8fe08a")])
			elif tile in ["rock","redrock","gravel"] and roll < .49:
				_stamp(img,u,v,RIDGE,[Color("#593f37"),Color("#895037") if desert else Color("#776563"),Color("#c59966"),Color("#ffe5aa")])
			elif tile in ["dune","redsand"] and roll < .17:
				_stamp(img,u,v,DUNE,[Color("#ac583a"),Color("#c3763f"),Color("#e9ab56"),Color("#ffdb81")])
			elif desert and tile == "redsand" and roll > .94:
				_stamp(img,u,v,CACTUS,[Color("#454333"),Color("#52704a"),Color("#93ac56")])
			elif tile in ["meadow","grass"] and roll < .42:
				img.fill_rect(Rect2i(u,v,3,1),Color("#82964d"))
				img.set_pixel(u+1,v-1,Color("#ebe68a"))
	var houses := [Vector2i(-77,2),Vector2i(-71,21),Vector2i(-84,28),Vector2i(-98,24)] if desert else [Vector2i(11,-9),Vector2i(17,8),Vector2i(-13,13),Vector2i(-6,19)]
	if WorldMap.id == "jadewood": houses = []
	for p in houses:
		_stamp(img,p.x+WorldMap.HALF,p.y+WorldMap.HALF,DOME if desert else HOUSE,[Color("#503537"),Color("#275768"),Color("#419d99") if desert else Color("#bd4932"),Color("#ffda91")])
	if WorldMap.id == "jadewood":
		for p in [Vector2i(-84,-15),Vector2i(-66,16),Vector2i(-83,27),Vector2i(-104,19),Vector2i(66,36),Vector2i(-32,-133),Vector2i(32,131),Vector2i(10,9)]:
			_stamp(img,p.x+WorldMap.HALF,p.y+WorldMap.HALF,PAGODA,[Color("#3a1c2c"),Color("#c0302c"),Color("#2fae86"),Color("#ffe0a0")])
		var tree := Vector2i(info(WorldMap.id).TREE) + Vector2i.ONE * WorldMap.HALF
		for y in range(-17,18):
			for x in range(-17,18):
				var far := sqrt(x*x+y*y)
				if far < 17: img.set_pixelv(tree+Vector2i(x,y), Color("#3a2530") if far > 15.4 else (Color("#a8714a") if int(far*1.1)%3 else Color("#7a4e36")))
	# Ink the pyramid from its outer terraces, concealing the halls below.
	if desert:
		var m := info(WorldMap.id)
		var apex := Vector2i(m.APEX) + Vector2i.ONE * WorldMap.HALF
		var base := int(m.BASE)
		for y in range(-base,base):
			for x in range(-base,base):
				var radius := maxi(abs(x),abs(y))
				var tone := Color("#e68f44") if x > y else Color("#f2be66")
				if maxi(x,y) == radius: tone = tone.darkened(.22)
				if radius%4 == 0: tone = tone.darkened(.28)
				if radius%4 == 3: tone = tone.lightened(.25)
				if x < 0 and abs(y) <= 3: tone = Color("#935336") if x%2 == 0 else Color("#f5c074")
				if radius < 12: tone = Color("#f4cc76")
				if radius < 7: tone = Color("#985534")
				if radius < 5: tone = Color("#f1ac4d")
				img.set_pixelv(apex+Vector2i(x,y),tone)
		img.fill_rect(Rect2i(apex-Vector2i(base,5),Vector2i(6,10)),Color("#673435"))
		img.fill_rect(Rect2i(apex-Vector2i(base,3),Vector2i(5,6)),Color("#382438"))
	_roads(img)
	return ImageTexture.create_from_image(img)

## A dungeon's plan: floors, lighter the higher they are, with the drops left black.
static func _draw_dungeon() -> Texture2D:
	var tomb: bool = WorldMap.CAVE.look in ["tomb", "jianmu"]
	var img := Image.create(WorldMap.SIZE, WorldMap.SIZE, false, Image.FORMAT_RGB8)
	var info_ := info(WorldMap.id)
	for z in range(-WorldMap.HALF, WorldMap.HALF):
		for x in range(-WorldMap.HALF, WorldMap.HALF):
			var X := x + 0.5
			var Z := z + 0.5
			var c := Color("#2a2339") if not tomb else Color("#33241c")
			if (x + z) % 7 == 0: c = c.lightened(0.07)
			var open: bool = WorldMap.roofed(X, Z) or (info_.has("TOP") and maxf(absf(X - info_.TOP.x), absf(Z - info_.TOP.y)) < 21)
			if open:
				var h := WorldMap.height(X, Z)
				c = (Color("#d9a868") if tomb else Color("#a98a78")).lightened(clampf((h - 1.0) * (0.011 if info_.has("POOL") else 0.022), 0, 0.35))
				if info_.PITS.any(func(q): return absf(X - q[0]) < q[2] and absf(Z - q[1]) < q[3]) and h < WorldMap.CAVE.get("dark", 2.0): c = Color("#0e0b16")
				elif info_.has("POOL") and Vector2(X - info_.POOL.x, Z - info_.POOL.z).length() < 24: c = Color("#8fbf5a") if info_.RAFTS.any(func(q): return Vector2(X - q[0], Z - q[1]).length() < q[2]) else Color("#2f9a8a")
				elif WorldMap.slope(X, Z) > 0.35: c = c.darkened(0.25 if x % 2 else 0.1)
			elif WorldMap.roofed(X - 1, Z) or WorldMap.roofed(X + 1, Z) or WorldMap.roofed(X, Z - 1) or WorldMap.roofed(X, Z + 1): c = Color("#ffdc93")
			img.set_pixel(x + WorldMap.HALF, z + WorldMap.HALF, c)
	for g in info_.GADGETS: if g.kind == "bridge": img.fill_rect(Rect2i(int(g.x - g.hx) + WorldMap.HALF, int(g.z - g.hz) + WorldMap.HALF, maxi(2, int(g.hx * 2)), maxi(2, int(g.hz * 2))), Color("#c99368"))
	return ImageTexture.create_from_image(img)

static var _rose: ImageTexture
static func compass() -> ImageTexture:
	if _rose: return _rose
	var img := Image.create(41,41,false,Image.FORMAT_RGBA8)
	for y in range(-20,21):
		for x in range(-20,21):
			var d := Vector2(x,y).length()
			var color := Color.TRANSPARENT
			if d <= 18: color = Color(Kit.DARK,.88)
			if absf(d-16)<.65 or absf(d-12)<.5: color = Kit.BRASS
			if abs(x)+abs(y)<=20 and abs(abs(x)-abs(y))<=1: color = Kit.HOT
			if abs(x)*4+abs(y)<=19: color = (Color("#ef6447") if x<0 else Color("#ffab67")) if y<0 else (Kit.INK if x>0 else Kit.BRASS)
			if abs(y)*4+abs(x)<=19: color = Kit.HOT if y<=0 else Kit.BRASS
			if d<4: color = Kit.DARK
			if d<2.5: color = Kit.JADE
			img.set_pixel(x+20,y+20,color)
	_rose = ImageTexture.create_from_image(img)
	return _rose
