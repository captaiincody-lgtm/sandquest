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

static func _draw_map() -> Array:
	var c := {"grass": "#6da84f", "meadow": "#8cc45a", "forest": "#4f8344", "dirt": "#b98d5e", "path": "#c2b6a3", "sand": "#ead29a", "redsand": "#d58f5c", "gravel": "#a39c98", "rock": "#7d7571", "redrock": "#a3532f", "moss": "#9da08c", "deepwood": "#3f6b45", "cave": "#7d7571", "caverock": "#7d7571", "dune": "#ecc98a", "paving": "#d8bd8e", "sandstone": "#b98d58", "tombfloor": "#a98a5e", "tombwall": "#8a6c48"}
	var cave := Image.create(WorldMap.SIZE, WorldMap.SIZE, false, Image.FORMAT_RGB8)
	var i := Image.create(WorldMap.SIZE, WorldMap.SIZE, false, Image.FORMAT_RGB8)
	for y in WorldMap.SIZE:
		for x in WorldMap.SIZE:
			var X := x - WorldMap.HALF + 0.5
			var Z := y - WorldMap.HALF + 0.5
			var h := WorldMap.height(X, Z)
			var slope := h - WorldMap.height(X - 1, Z - 1)
			var tile := WorldMap.tile_at(X, Z)
			var shade := Color(c[tile])
			if h < WorldMap.WATER:
				shade = Color("#438399") if h < WorldMap.WATER - 0.5 else Color("#72bec4")
			elif tile == "path":
				shade = Color("#f4d79a")
			elif slope > 0.24: shade = shade.lightened(0.19)
			elif slope < -0.24: shade = shade.darkened(0.28)
			# Small clusters of canopy and wave highlights keep roads legible.
			var fleck := (x*29 + y*47 + x*y*3) % 89
			if h < WorldMap.WATER and fleck < 4:
				shade = shade.lightened(.18)
			elif tile in ["forest","deepwood"] and fleck < 18:
				shade = shade.darkened(.19)
			elif tile in ["grass","meadow","sand"] and fleck < 8:
				shade = shade.lightened(.12)
			i.set_pixel(x, y, shade)
			cave.set_pixel(x, y, Color("#b39891") if WorldMap.roofed(X, Z) else (Color("#292035") if WorldMap.depth(X) > 0 and WorldMap._by_cave(X, Z) else shade))
	var b: Rect2 = WorldMap.CAVE.box
	for z in range(int(b.position.y) + 1, int(b.end.y)): # from outside, the dungeon is just rock
		for x in range(int(b.position.x) + 1, int(b.end.x)):
			if WorldMap.CAVE.get("square", false):
				if WorldMap.roofed(x + 0.5, z + 0.5): i.set_pixel(x + WorldMap.HALF, z + WorldMap.HALF, Color(c.sandstone))
			elif WorldMap.depth(x) > 0 and WorldMap.pocket(x, z) < 6: i.set_pixel(x + WorldMap.HALF, z + WorldMap.HALF, Color(c.rock))
	return [ImageTexture.create_from_image(i), ImageTexture.create_from_image(cave)]
