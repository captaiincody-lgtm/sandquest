extends Node
## godot --headless res://tests/hud.tscn
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _ready() -> void:
	WorldMap.use("hearthlands")
	Game.p = Game.new_character("magician")
	Hero.recalc()
	Game.player = Player.new()
	Game.player.process_mode = PROCESS_MODE_DISABLED
	add_child(Game.player)
	var hud := Hud.new()
	add_child(hud)
	hud.start()
	Game.playing = true
	check(hud._map.get_width() == WorldMap.SIZE and hud._cave_map != null, "Terrain layers")
	for id in Hud.PINS:
		var pin := Hud.pin(id, Kit.HOT)
		check(pin.get_size().x <= 9 and pin.get_size().y <= 9, id)
	check(hud._on_map(Vector2.ZERO,Vector3.ZERO,false),"Surface visible")
	check(not hud._on_map(Vector2(90,0),Vector3.ZERO,false),"Clip map edge")
	var cave := Vector3(-143,0,30)
	check(hud._on_map(Vector2.ZERO,cave,true) and not hud._on_map(Vector2.ZERO,cave,false),"Cave separation")
	Hero.add_item("grilled_trout")
	check(hud._heal_icon(Game.p.bag) == "health_potion","Potion first")
	Game.p.bag.reverse()
	check(hud._heal_icon(Game.p.bag) == "grilled_trout","Fish first")
	hud._process(.1)
	Game.p.hp = Game.stats.hp * .2
	Game.player_hurt.emit()
	hud._process(.1)
	check(hud._trail == 1.0,"Damage holds briefly")
	for i in 20: hud._process(.1)
	check(is_equal_approx(hud._trail,.2),"Damage trail settles")
	for pos in [Vector3.ZERO, cave, Vector3(155,0,155)]:
		Game.player.position = pos
		Game.player.cooldowns.fireball = Game.time + .2
		Game.p.coins = 99999999999999
		await get_tree().process_frame
	Game.playing = false
	Sfx._music.stop()
	for sound in Sfx._pool: sound.stop()
	await get_tree().create_timer(.65).timeout
	print("HUD: %d failures" % failures)
	get_tree().quit(1 if failures else 0)
