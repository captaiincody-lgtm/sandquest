extends Node
## Starts everything: builds the world, runs the camera, and switches between the title screen and play.
var world: World
var worlds := {}         ## every map visited since launch, kept so going back is quick
var camera := Camera3D.new()
var hud := Hud.new()
var menu := Menu.new()
var title: TitleScreen
var _view := SubViewportContainer.new()
var _port := SubViewport.new()
var _zoom := 9.0
var _low := 0.0          ## how far the view has sunk with a crawl
var _focus := 0.0
var _autosave := 0.0
var _deeds := 4.0         ## seconds until achievements are looked at again
var _cover := ColorRect.new()
var _cover_text := Kit.label("Raising the hills...", 28)
var crossing := false    ## true while moving between maps

func _ready() -> void:
	randomize()
	# The 3D view is drawn small and scaled up, which gives the chunky pixels. UI stays crisp.
	_view.visible = false
	_view.stretch = true
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_port.own_world_3d = true
	_port.handle_input_locally = false
	_port.msaa_3d = Viewport.MSAA_DISABLED
	_view.add_child(_port)
	add_child(_view)
	var ui := CanvasLayer.new()
	add_child(ui)
	var root := Control.new()
	root.theme = Kit.theme()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	_cover.color = Kit.DARK
	_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cover_text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cover_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cover_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cover.add_child(_cover_text)
	_port.add_child(Fx.new())
	_port.add_child(camera)
	camera.far = 420
	camera.near = 0.06
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF # moved every drawn frame already
	root.add_child(_cover)
	await _open_map("hearthlands")
	hud.camera = camera
	root.add_child(hud)
	root.add_child(menu)
	menu.quit_requested.connect(stop)
	Net.main = self
	title = TitleScreen.new()
	title.chosen.connect(play)
	root.add_child(title)
	root.move_child(_cover, -1)
	_cover.visible = false
	Game.travel.connect(func(map, at, facing): if Net.on(): Net.ask_travel(map, at, facing) else: travel(map, at, facing))
	Settings.changed.connect(_on_setting)
	_on_setting("")
	for t in ["playtest", "screenshots", "balance", "party", "crowd", "clips", "jadewood", "devotion", "guide", "canopy", "worship", "upkeep", "mastery"]: if "--" + t in OS.get_cmdline_user_args(): add_child(load("res://tests/%s.gd" % t).new())

func _on_setting(_k: String) -> void:
	_view.stretch_shrink = int(Settings.at("pixel"))
	hud.shrink = Settings.at("pixel")
	camera.fov = Settings.at("fov")

## Swaps in a map, building it the first time.
func _open_map(id: String) -> void:
	if world and WorldMap.id == WorldMap.place(id) and not WorldMap.in_dungeon(): return
	await get_tree().process_frame
	await get_tree().process_frame
	if world: _port.remove_child(world)
	if world and WorldMap.in_dungeon(): # its story is over
		worlds.erase(WorldMap.id)
		world.queue_free()
	WorldMap.use(id)
	id = WorldMap.id
	var fresh := not worlds.has(id)
	if fresh:
		world = World.new()
		world.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		worlds[id] = world
		_port.add_child(world)
		var began := Time.get_ticks_msec()
		world.build()
		print("%s built in %d ms" % [WorldMap.NAME, Time.get_ticks_msec() - began])
	else:
		world = worlds[id]
		_port.add_child(world)
	world.enter()
	await get_tree().physics_frame
	await get_tree().physics_frame
	if fresh: world.populate()

func _clear_out() -> void:
	for m in Game.mobs: m.queue_free()
	Game.mobs.clear()
	get_tree().call_group("temporary", "queue_free")
	Game.fx.clear()

func _fill_map() -> void:
	for t in Game.things: if t.has_method("reset"): t.reset()
	_add_monsters()

func _add_monsters() -> void:
	if Net.guest(): return # the host sends theirs
	if world.delve: world.delve.fill()
	for s in WorldMap.SPAWNS:
		for i in s.count:
			Mob.spawn(s.mob, s)

## Back to monsters of your own, after leaving someone else's party.
func refill() -> void:
	for m in Game.mobs: m.queue_free()
	Game.mobs.clear()
	if not crossing: _add_monsters()

## Where friends stand.
func stage() -> Node: return _port

## Nobody loses a chest by leaving without it, or because a friend left first.
func _bring_chest() -> void:
	if not Game.delve or Game.delve.info.KIND != "dungeon" or not Game.delve.did("done") or Game.delve.claimed: return
	var got := Game.delve.claim()
	while crossing: await get_tree().process_frame
	if got and Game.playing and not Game.menu_open: Game.haul_opened.emit(got)

var _next_trip := []  ## the party moved again while this map was still loading
## Through a portal, or home to a waystone on another map.
func travel(map: String, at: Vector2, facing: float) -> void:
	if crossing:
		if Net.on(): _next_trip = [map, at, facing]
		return
	if not Game.playing: return
	if not Net.on(): Net.soil = randi()
	if menu.visible: menu.close()
	crossing = true
	_bring_chest()
	Game.playing = false
	var pl := Game.player
	pl.process_mode = Node.PROCESS_MODE_DISABLED
	pl.act = {}
	pl.target = null
	var where: String = WorldMap.info(map).NAME
	_cover_text.text = ("Going into the %s..." % where + ("\nTier %s" % Spoils.NUMERALS[int(map.get_slice(":", 1)) - 1] if ":" in map else "")) if WorldMap.DUNGEONS.has(WorldMap.place(map)) else "Crossing to %s..." % where
	_cover.visible = true
	Sfx.play("portal")
	_clear_out()
	await _open_map(map)
	pl.global_position = Vector3(at.x, WorldMap.height(at.x, at.y) + 0.1, at.y)
	pl.velocity = Vector3.ZERO
	pl.facing = facing
	pl.reset_physics_interpolation()
	pl.process_mode = Node.PROCESS_MODE_INHERIT
	_focus = pl.global_position.y
	Game.cam_yaw = facing + PI
	Game.playing = true
	if pl.dead > 0: pl.revive() # the wait to wake up was left behind
	if Net.guest() and world.delve: Net.ask_delve()
	if Net.guest() and Net.storm and world.weather: world.weather.obey(Net.storm[0], Net.storm[1])
	_fill_map()
	if Net.guest(): Net.ask_soil()
	hud.arrive()
	_cover.visible = false
	crossing = false
	Game.save()
	if _next_trip:
		var t := _next_trip
		_next_trip = []
		travel.callv(t)

func play(p: Dictionary) -> void:
	Game.p = p
	if WorldMap.id != p.map:
		_cover_text.text = "Returning to %s..." % WorldMap.info(p.map).NAME
		_cover.visible = true
		await _open_map(p.map)
		_cover.visible = false
	Hero.recalc()
	p.hp = Game.stats.hp if p.hp <= 0 else p.hp
	var at: Variant = p.pos
	if at == null:
		at = Vector3(WorldMap.START.x, 0, WorldMap.START.y)
		at.y = WorldMap.height(at.x, at.z)
	var pl := Player.new()
	pl.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	if WorldMap.DOORS and WorldMap.near_cave(at.x, at.z) and not WorldMap.DOORS.any(func(q): return Vector2(q.x - at.x, q.z - at.z).length() < 12): # saved in a cave that is now a place of its own
		var out := WorldMap.doorstep(WorldMap.DOORS[0].to)
		at = Vector3(out.x, 0, out.y)
	for q in WorldMap.DOORS: if WorldMap.kind(q.to) == "dungeon" and Vector2(q.x - at.x, q.z - at.z).length() < 4.0: # its portal stands here now
		var beside := WorldMap.doorstep(q.to)
		at = Vector3(beside.x, 0, beside.y)
	if not House.in_cellar(at) and at.y < WorldMap.height(at.x, at.z): at.y = WorldMap.height(at.x, at.z) # the land may have changed since this save
	pl.position = at + Vector3.UP * 0.05
	_port.add_child(pl)
	Game.player = pl
	_focus = at.y
	Game.cam_yaw = 0.0
	Game.cam_pitch = 0.42
	Game.playing = true
	_fill_map()
	hud.start()
	_view.visible = true
	title.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Game.save()

func stop() -> void:
	Net.stop()
	Game.save()
	Game.playing = false
	Game.player.queue_free()
	Game.player = null
	_clear_out()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_view.visible = false
	title.home()
	title.visible = true
	if WorldMap.id != "hearthlands":
		_cover_text.text = ""
		_cover.visible = true
		await _open_map("hearthlands")
		_cover.visible = false

func _exit_tree() -> void:
	for w in worlds.values(): if not w.is_inside_tree(): w.free()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and Game.playing: Game.save()

func _unhandled_input(e: InputEvent) -> void:
	if not Game.playing or menu.visible: return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Game.cam_yaw -= e.relative.x * 0.0028 * Settings.at("sens")
		Game.cam_pitch = clampf(Game.cam_pitch + e.relative.y * 0.0028 * Settings.at("sens"), LOOK_UP, _look_down())
	elif e.is_action_pressed("zoom_in"): Game.cam_dist = 0.0 if Game.cam_dist <= 4.5 else maxf(4.5, Game.cam_dist - 0.8)
	elif e.is_action_pressed("zoom_out"): _zoom_out()
	elif e.is_action_pressed("menu") or e.is_action_pressed("ui_cancel"):
		if Game.player.dead <= 0: menu.open()
	elif e.is_action_pressed("map"): menu.open_map()
	elif e.is_action_pressed("bless"): menu.open_blessings()
	elif e is InputEventMouseButton and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

## How far the view tilts: up at the sky, and down at your feet.
const LOOK_UP := -1.3
func _look_down() -> float: return 1.35 if Game.first_person() else 1.15
const ORBIT_LOW := 0.12 ## lowest the camera swings behind you. Past this it tilts up instead
const EYES := 1.5

func _zoom_out() -> void:
	if Game.first_person():
		Game.cam_dist = 4.5
		_zoom = 1.6
		Game.cam_pitch = minf(Game.cam_pitch, _look_down())
	else: Game.cam_dist = minf(16, Game.cam_dist + 0.8)

func _process(delta: float) -> void:
	if not title or crossing or not Game.playing: return
	if not Game.menu_open:
		Game.cam_yaw += Input.get_axis("camera_left", "camera_right") * delta * 2.4
		Game.cam_pitch = clampf(Game.cam_pitch + Input.get_axis("camera_up", "camera_down") * delta * 1.2, LOOK_UP, _look_down())
	_autosave += 0.0 if get_tree().paused else delta
	if _autosave > 20:
		_autosave = 0
		Game.save()
	var p := Game.player.get_global_transform_interpolated().origin
	_offer(delta)
	_deeds -= delta
	if _deeds <= 0 and not Game.menu_open:
		_deeds = 2.0
		Deeds.look()
	_focus = lerpf(_focus, p.y, minf(1, delta * 9))
	_low = lerpf(_low, 0.75 if Game.player.sneaking else 0.0, minf(1, delta * 7))
	var at := Vector3(p.x, _focus + 1.35 - _low, p.z)
	if Game.first_person():
		_sink(Game.player.diving(), delta)
		camera.position = Vector3(p.x, p.y + (0.75 if Game.player.act.get("type") == "roll" else EYES - _low * 1.3), p.z)
		camera.rotation = Vector3(-Game.cam_pitch, Game.cam_yaw, 0)
		_jolt(delta)
		return
	var orbit := maxf(Game.cam_pitch, ORBIT_LOW)
	var back := Vector3(sin(Game.cam_yaw) * cos(orbit), sin(orbit), cos(Game.cam_yaw) * cos(orbit))
	var cellar := House.in_cellar(p)
	var under := cellar or WorldMap.inside(p)
	var sunk := Game.player.diving()
	_sink(sunk, delta)
	var hit := world.ray(at + back * 0.6, at + back * (Game.cam_dist + 0.3), World.PROPS | World.LAND if under or sunk else World.PROPS)
	var want := maxf(1.6 if under or sunk else 2.2, at.distance_to(hit.position) - 0.4) if hit else Game.cam_dist
	if sunk: want = minf(want, maxf(1.6, (WorldMap.WATER - 0.35 - at.y) / maxf(0.05, back.y))) # stay below the surface
	_zoom = lerpf(_zoom, want, minf(1, delta * (14.0 if want < _zoom else 3.0)))
	var eye := at + back * _zoom
	if cellar:
		eye.y = minf(eye.y,-1.15)
		eye.x = clampf(eye.x,-8.1,8.1)
		eye.z = clampf(eye.z,-3.1,7.1)
	if sunk:
		if _zoom < 3.2: eye.y += (3.2 - _zoom) * 0.8 # up against a wall, so look down past it instead
		eye.y = minf(eye.y, WorldMap.WATER - 0.3)
	elif not under: eye.y = maxf(eye.y, WorldMap.height(eye.x, eye.z) + 0.6)
	camera.look_at_from_position(eye, at)
	if Game.cam_pitch < ORBIT_LOW: camera.rotate_object_local(Vector3.RIGHT, ORBIT_LOW - Game.cam_pitch)
	_jolt(delta)

## Brings up the Class Advancement Quest once, at the first quiet moment after level 20. J opens it again.
var _calm := 0.0
func _offer(delta: float) -> void:
	if not Jobs.ready(Game.p) or Game.menu_open: return
	if Input.is_action_just_pressed("quest"): return menu.open("advance")
	var safe: bool = Game.player.dead <= 0 and not Game.player.act and not Game.mobs.any(func(m): return m.fighting() and Combat.flat_dist(m.global_position, Game.player.global_position) < 26)
	_calm = _calm + delta if safe else 0.0
	if _calm > 2.0 and not Game.p.asked:
		Game.p.asked = true
		menu.open("advance")

func _jolt(delta: float) -> void:
	if Game.shake > 0:
		camera.position += Vector3(randf() - 0.5, randf() - 0.5, 0) * Game.shake
		Game.shake = maxf(0, Game.shake - delta * 1.6)

func _sink(sunk: bool, delta: float) -> void:
	var m := world.mood
	var want := 1.0 if sunk else 0.0
	if is_equal_approx(m.dive, want): return
	m.dive = move_toward(m.dive, want, delta * 3.5)
	m.refresh()
