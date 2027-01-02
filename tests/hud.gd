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
	await _check_party(hud)
	await _check_statuses(hud)
	Game.playing = true
	check(hud._map.get_width() == WorldMap.SIZE, "Terrain layers")
	for id in Hud.PINS:
		var pin := Hud.pin(id, Kit.HOT)
		check(pin.get_size().x <= 9 and pin.get_size().y <= 9, id)
	check(hud._on_map(Vector2.ZERO,Vector3.ZERO,false),"Surface visible")
	check(not hud._on_map(Vector2(90,0),Vector3.ZERO,false),"Clip map edge")
	var cave := Vector3(0,1,108)
	WorldMap.use("warren")
	check(hud._on_map(Vector2.ZERO,cave,true) and not hud._on_map(Vector2.ZERO,cave,false),"Cave separation")
	WorldMap.use("hearthlands")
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

func _check_party(hud: Hud) -> void:
	var party := hud._party
	var card := Game.new_character("fighter")
	card.name = "WWWWWWWWWWWWWWWW"
	var ally := Ally.new(2, card)
	var crew := {2: card}
	var peers := {2: ally}
	party.update(.1,crew,peers)
	var row: Dictionary = party.rows[2]
	check(not row.here and row.hp == 0, "No health until arrival")
	check(Kit.body().get_string_size(row.label,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x <= 130, "Long name fits")
	ally.here = true
	ally.health = .8
	party.update(.1,crew,peers)
	check(row.heal == 0 and row.face.size() > 0, "Equipped portrait without arrival heal")
	# Draw three teammates standing on the same spot using the actual HUD canvas.
	var boxes: Array[Rect2] = []
	hud.draw.connect(func():
		for i in 3: party.plate(hud, row, Vector2(400,300), Kit.JADE, boxes)
	, CONNECT_ONE_SHOT)
	hud.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	check(boxes.size() == 3 and not boxes[0].intersects(boxes[1]) and not boxes[1].intersects(boxes[2]), "Stacked party labels")
	ally.health = .17
	party.update(.1,crew,peers)
	check(row.hit > 0 and row.trail > row.hp, "Hit trail")
	party.update(1,crew,peers)
	check(is_equal_approx(row.trail,.17), "Hit trail settles")
	ally.health = .72
	party.update(.1,crew,peers)
	check(row.heal > 0, "Healing cue")
	ally.dead = 1
	party.update(.1,crew,peers)
	check(row.fallen and row.hp == 0 and row.heal == 0, "Fallen clears healing")
	ally.dead = 0
	party.update(.1,crew,peers)
	check(not row.fallen and row.heal > 0, "Revival")
	ally.here = false
	party.update(.1,crew,peers)
	check(row.trail == 0 and row.heal == 0, "Clear cues between maps")
	party.update(.1,{},{})
	check(party.rows.is_empty(), "Drop departed portraits")
	ally.free()

func _check_statuses(hud: Hud) -> void:
	var art := hud._combat
	var p := Game.player
	var silhouettes := {}
	for id in Mob.AILS + Jobs.BOONS.keys() + ["shield"]:
		var symbol := art.glyph(id,7)
		check(symbol == art.glyph(id,7), id + " glyph should be cached")
		var shape := []
		var img := symbol.get_image()
		for y in 9:
			for x in 9:
				if img.get_pixel(x,y).a > 0: shape.append(y*9+x)
		check(not shape.is_empty() and not silhouettes.has(shape), id + " needs a distinct silhouette")
		silhouettes[shape] = true
	for e in Gems.order(): p.ails[e] = {"left":0.75,"full":2.0}
	for b in Jobs.BOONS: p.grant(b, 6.0)
	p.shield = 1000
	var party := Net.PARTY-1
	var count := p.ails.size()+p.boons.size()+1
	var status_end := art.status_rect(count-1,party).end.y
	check(art.status_rect(0,party).position.y >= 162+hud._party.height(party)-5,"Clear party portraits")
	for id in Items.ALL:
		var item: Dictionary = Items.ALL[id]
		if not item.has("minutes"): continue
		var key: String = "meal" if item.get("food",false) else id
		Game.p.buffs[key] = {"id":id,"left":8.0,"full":60.0,"plus":1}
	for i in Game.p.buffs.size():
		var slot := art.buff_rect(i,720)
		check(slot.end.x < 384 and slot.position.y-22 > status_end, "Buff overlaps controls or statuses")
	var old := Game.playing
	Game.playing = true
	for key in ["WF","FAL"]:
		Game.wove.emit(Synergies.of(Synergies.elements_of(key)))
		hud._wove_at -= .36
		await get_tree().process_frame
		check(hud._wove.key == key, "Latest synergy wins")
	Game.playing = old
	p.ails.clear()
	p.boons.clear()
	p.boon_lasts.clear()
	p.shield = 0
	Game.p.buffs.clear()
	hud.start()
	check(hud._wove.is_empty(), "New session clears synergy notice")
