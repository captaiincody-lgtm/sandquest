extends Node
## Starts everything: builds the world, runs the camera, and switches between the title screen and play.
var world := World.new()
var camera := Camera3D.new()
var hud := Hud.new()
var menu := Menu.new()
var title: TitleScreen
var _view := SubViewportContainer.new()
var _port := SubViewport.new()
var _zoom := 9.0
var _focus := 0.0
var _autosave := 0.0

func _ready() -> void:
	randomize()
	# The 3D view is drawn small and scaled up, which gives the chunky pixels. UI stays crisp.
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
	var wait := Kit.label("Raising the hills...", 28)
	wait.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	root.add_child(wait)
	await get_tree().process_frame
	await get_tree().process_frame
	world.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_port.add_child(world)
	world.add_child(Fx.new())
	world.add_child(camera)
	camera.far = 420
	var began := Time.get_ticks_msec()
	world.build()
	print("World built in %d ms" % (Time.get_ticks_msec() - began))
	await get_tree().physics_frame
	await get_tree().physics_frame
	world.populate()
	hud.camera = camera
	root.add_child(hud)
	root.add_child(menu)
	menu.quit_requested.connect(stop)
	title = TitleScreen.new()
	title.chosen.connect(play)
	root.add_child(title)
	Settings.changed.connect(_on_setting)
	_on_setting("")
	wait.queue_free()
	for t in ["playtest", "screenshots", "balance"]: if "--" + t in OS.get_cmdline_user_args(): add_child(load("res://tests/%s.gd" % t).new())

func _on_setting(_k: String) -> void:
	_view.stretch_shrink = int(Settings.at("pixel"))
	hud.shrink = Settings.at("pixel")
	camera.fov = Settings.at("fov")

func play(p: Dictionary) -> void:
	Game.p = p
	Hero.recalc()
	p.hp = Game.stats.hp if p.hp <= 0 else p.hp
	var at: Variant = p.pos
	if at == null:
		at = Vector3(1, 0, 10)
		at.y = WorldMap.height(at.x, at.z)
	var pl := Player.new()
	pl.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	if at.y < WorldMap.height(at.x, at.z): at.y = WorldMap.height(at.x, at.z) # the land may have changed since this save
	pl.position = at + Vector3.UP * 0.05
	world.add_child(pl)
	Game.player = pl
	_focus = at.y
	Game.cam_yaw = 0.0
	Game.cam_pitch = 0.42
	Game.playing = true
	for t in Game.things: if t.has_method("reset"): t.reset()
	for s in WorldMap.SPAWNS:
		for i in s.count:
			Mob.spawn(s.mob, s)
	hud.start()
	title.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Game.save()

func stop() -> void:
	Game.save()
	Game.playing = false
	for m in Game.mobs: m.queue_free()
	Game.mobs.clear()
	Game.player.queue_free()
	Game.player = null
	get_tree().call_group("temporary", "queue_free")
	Game.fx.clear()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	title.render()
	title.visible = true

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and Game.playing: Game.save()

func _unhandled_input(e: InputEvent) -> void:
	if not Game.playing or menu.visible: return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Game.cam_yaw -= e.relative.x * 0.0028 * Settings.at("sens")
		Game.cam_pitch = clampf(Game.cam_pitch + e.relative.y * 0.0028 * Settings.at("sens"), 0.12, 1.15)
	elif e.is_action_pressed("zoom_in"): Game.cam_dist = maxf(4.5, Game.cam_dist - 0.8)
	elif e.is_action_pressed("zoom_out"): Game.cam_dist = minf(16, Game.cam_dist + 0.8)
	elif e.is_action_pressed("menu") or e.is_action_pressed("ui_cancel"):
		if Game.player.dead <= 0: menu.open()
	elif e is InputEventMouseButton and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	if not title: return
	if not Game.playing:
		var a := Time.get_ticks_msec() / 1000.0 * 0.05
		Game.cam_yaw = a
		Game.cam_pitch = 0.3
		camera.look_at_from_position(Vector3(sin(a) * 27, 12, cos(a) * 27), Vector3(0, 1.5, 0))
		return
	if not get_tree().paused:
		Game.cam_yaw += Input.get_axis("camera_left", "camera_right") * delta * 2.4
		Game.cam_pitch = clampf(Game.cam_pitch + Input.get_axis("camera_up", "camera_down") * delta * 1.2, 0.12, 1.15)
		_autosave += delta
		if _autosave > 20:
			_autosave = 0
			Game.save()
	var p := Game.player.get_global_transform_interpolated().origin
	_focus = lerpf(_focus, p.y, minf(1, delta * 9))
	var at := Vector3(p.x, _focus + 1.35, p.z)
	var back := Vector3(sin(Game.cam_yaw) * cos(Game.cam_pitch), sin(Game.cam_pitch), cos(Game.cam_yaw) * cos(Game.cam_pitch))
	var under := WorldMap.roofed(p.x, p.z)
	var hit := world.ray(at + back * 0.6, at + back * (Game.cam_dist + 0.3), World.PROPS | World.LAND if under else World.PROPS)
	var want := maxf(1.6 if under else 2.2, at.distance_to(hit.position) - 0.4) if hit else Game.cam_dist
	_zoom = lerpf(_zoom, want, minf(1, delta * (14.0 if want < _zoom else 3.0)))
	var eye := at + back * _zoom
	if not under: eye.y = maxf(eye.y, WorldMap.height(eye.x, eye.z) + 0.6)
	camera.look_at_from_position(eye, at)
	if Game.shake > 0:
		camera.position += Vector3(randf() - 0.5, randf() - 0.5, 0) * Game.shake
		Game.shake = maxf(0, Game.shake - delta * 1.6)
