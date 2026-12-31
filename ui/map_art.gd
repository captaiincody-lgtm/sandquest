class_name MapArt
## Pictures of each map, for the minimap and the map page. One pixel per meter.
static var _made := {}

## [the land, the land with its dungeon opened up]. Works out the land first if you haven't been there since launch.
static func of(id: String) -> Array:
	if not _made.has(id):
		var here := WorldMap.id
		if id != here: WorldMap.use(id)
		_made[id] = _draw_map()
		if here and id != here: WorldMap.use(here)
	return _made[id]

static func info(id: String) -> Dictionary: return load(WorldMap.MAPS[id]).get_script_constant_map()

## True if this character has set foot there.
static func visited(p: Dictionary, id: String) -> bool:
	if id == "hearthlands" or p.map == id: return true
	var m := info(id)
	return m.STONES.any(func(s): return s.id in p.stones) or m.REGIONS.any(func(r): return r.id in p.regions)

const INK := {
	"grass":"#a7b765", "meadow":"#c1cd70", "forest":"#668e54", "deepwood":"#396657",
	"dirt":"#b89957", "path":"#e3be75", "redsand":"#cf8047", "dune":"#e7b35e",
	"rock":"#857663", "redrock":"#9c4936", "sand":"#f1d486", "gravel":"#aea084",
	"moss":"#949a6a", "paving":"#f1c77e", "sandstone":"#bf743d"
}
const SIZE := WorldMap.SIZE
const HALF := WorldMap.HALF
# Small relief symbols. A space leaves the underlying map visible.
const PINE := ["   1   ","  131  ","  132  "," 14321 ","  321  "," 14321 ","1433221","  11   "]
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
					var p := Vector2i(a.lerp(b,float(k)/steps).floor()) + Vector2i.ONE*HALF
					img.fill_rect(Rect2i(p-Vector2i.ONE*(width/2),Vector2i.ONE*width), color)

static func _draw_map() -> Array:
	var desert := WorldMap.id == "sunscar"
	var img := Image.create(SIZE,SIZE,false,Image.FORMAT_RGB8)
	var palette := {}
	for key in INK: palette[key] = Color(INK[key])
	var tiles := PackedStringArray()
	tiles.resize(SIZE*SIZE)
	for y in SIZE:
		for x in SIZE:
			var X := x - HALF + .5
			var Z := y - HALF + .5
			var h := WorldMap.height(X,Z)
			var tile := WorldMap.tile_at(X,Z)
			if tile in WorldMap.CAVE.tiles:
				tile = "sandstone" if desert else "rock"
			var c: Color = palette[tile]
			var light := clampf((h-WorldMap.height(X-1,Z-1))*.34,-.34,.26)
			if h < WorldMap.WATER:
				tile = "water"
				c = Color("#53c5b5").lerp(Color("#185274"),clampf((WorldMap.WATER-h)*.28,0,1))
				light = 0
			elif h > 1 and fposmod(h, 2.5) < .18:
				light -= .09
			tiles[y*SIZE+x] = tile
			var grain := ((x*73 ^ y*139 ^ x*y*17) % 19 - 9) * .004
			img.set_pixel(x,y,c.lerp(Color("#fff5bb") if light+grain > 0 else Color("#37273a"),absf(light+grain)))
	# Shoreline ink and short wave crests.
	for y in range(1,SIZE-1):
		for x in range(1,SIZE-1):
			var i := y*SIZE+x
			if tiles[i] != "water": continue
			if tiles[i-1] != "water" or tiles[i+1] != "water" or tiles[i-SIZE] != "water" or tiles[i+SIZE] != "water":
				img.set_pixel(x,y,Color("#265368"))
			elif y%5 == 0 and (x+y*7)%13 < 4:
				img.set_pixel(x,y,Color("#86dfcf"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1931
	for y in range(7,SIZE-7,6):
		for x in range(7,SIZE-7,7):
			var u := x+rng.randi_range(-2,2)
			var v := y+rng.randi_range(-1,1)
			var tile := tiles[v*SIZE+u]
			var roll := rng.randf()
			if tile in ["forest","deepwood"] and roll < .85:
				_stamp(img,u,v,PINE,[Color("#234538"),Color("#33634d"),Color("#72a954"),Color("#b7ce69")])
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
	for p in houses:
		_stamp(img,p.x+HALF,p.y+HALF,DOME if desert else HOUSE,[Color("#503537"),Color("#275768"),Color("#419d99") if desert else Color("#bd4932"),Color("#ffda91")])
	# Ink the pyramid from its outer terraces, concealing the halls below.
	if desert:
		var m := info(WorldMap.id)
		var apex := Vector2i(m.APEX) + Vector2i.ONE * HALF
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
	var cave := img.duplicate() as Image
	var b: Rect2 = WorldMap.CAVE.box
	for z in range(int(b.position.y),int(b.end.y)):
		for x in range(int(b.position.x),int(b.end.x)):
			var X := x+.5
			var Z := z+.5
			if WorldMap.roofed(X,Z):
				var rim := not WorldMap.roofed(X-1,Z) or not WorldMap.roofed(X,Z-1)
				cave.set_pixel(x+HALF,z+HALF,Color("#ffdc93") if rim else Color("#c99368"))
			elif WorldMap.depth(X)>0:
				cave.set_pixel(x+HALF,z+HALF,Color("#403049") if (x+z)%7 == 0 else Color("#2a2339"))
	# Open stairs connect the last underground chamber to the summit.
	for cut in WorldMap.CAVE.get("cuts", []):
		for x in range(cut[0][0], cut[1][0]+1):
			var stair := Rect2i(x+HALF,cut[0][1]+HALF-cut[2],1,cut[2]*2)
			var step := Color("#ffe69b") if x%2 else Color("#95583a")
			img.fill_rect(stair,step)
			cave.fill_rect(stair,step)
	return [ImageTexture.create_from_image(img), ImageTexture.create_from_image(cave)]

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
