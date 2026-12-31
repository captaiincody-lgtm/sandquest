extends Node
var failures := 0
func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _ready() -> void:
	Sfx._music.stop()
	WorldMap.use("hearthlands")
	Game.p = Game.new_character("ranger")
	check(not MapArt.visited(Game.p,"sunscar"),"No early reveal")
	for id in WorldMap.MAPS:
		var pic := MapArt.of(id)
		check(WorldMap.id == "hearthlands", "Restore active map")
		check(is_same(pic, MapArt.of(id)), "Reuse map textures")
		var land: Image = pic.get_image()
		check(land.get_width() == WorldMap.SIZE, "Meter scale")
		var info := MapArt.info(id)
		var lake: Vector2 = info.LAKE
		if id == "hearthlands":
			var island := land.get_pixel(WorldMap.HALF,WorldMap.HALF+69)
			check(island.r > island.b, "Mirror Lake island")
			lake.x -= 12
		var water := land.get_pixel(int(lake.x)+WorldMap.HALF,int(lake.y)+WorldMap.HALF)
		check(water.b > water.r, "Lake water")
		for path in info.PATHS:
			for at in path:
				check(land.get_pixel(at[0]+WorldMap.HALF,at[1]+WorldMap.HALF).to_html(false) == "ffe39a", "Road junction %s %s" % [id,at])
	for id in WorldMap.DUNGEONS:
		var plan: Image = MapArt.of(id).get_image()
		check(WorldMap.id == "hearthlands", "Restore active map")
		for r in WorldMap.info(id).CAVE.rooms.slice(0, 3): check(plan.get_pixel(r[0]+WorldMap.HALF,r[1]+WorldMap.HALF).get_luminance() > 0.35, "Rooms drawn in %s" % id)
		check(plan.get_pixel(2, 2).get_luminance() < 0.25, "Rock around them")
		check(WorldMap.door(id).to == id and not WorldMap.doorstep(id).is_zero_approx(), "A way in")
	check(Hud.pin("stone", Kit.JADE) != Hud.pin("stone", Kit.DIM), "Colors cached independently")
	var view := MapView.new("hearthlands",true,2.0,null)
	view.size = Vector2(980,480)
	add_child(view)
	await get_tree().process_frame
	view.world = false
	view.set_zoom(4)
	await get_tree().process_frame
	check(view.zoom == 4 and view.middle() == Vector2.ZERO,"Zoom centered")
	print("Maps: %d failures" % failures)
	get_tree().quit(1 if failures else 0)
