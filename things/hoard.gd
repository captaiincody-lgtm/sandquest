class_name Hoard extends Thing
## A boss's chest. It rises when the boss falls and always holds a weapon made for your class. Listed in each map's HOARDS.
var data: Dictionary
var _box := Node3D.new()
var _lid: MeshInstance3D
var _glow := OmniLight3D.new()
var _beam := MeshInstance3D.new()

func _init(d: Dictionary) -> void:
	data = d
	reach = 3.0
	dot = Color("#ffd25a")
	dot_size = 2
	ready_to_use = false
func label() -> String: return "Open " + data.title
func label_height() -> float: return 2.6

func _ready() -> void:
	rotation.y = data.turn
	var b := Shapes.Batch.new().add("roof", Shapes.box(2.3, 1.05, 1.4), 0, 0.15, 0).add("gold", Shapes.box(2.5, 0.22, 1.6)).add("gold", Shapes.box(2.42, 0.16, 1.52), 0, 1.06, 0)
	for x in [-0.95, 0, 0.95]: b.add("gold", Shapes.box(0.2, 1.05, 1.5), x, 0.15, 0)
	for x in [-1, 1]:
		for z in [-1, 1]: b.add("gold", Shapes.blob(0.2, 1, 0), x * 1.12, 0.1, z * 0.68)
	b.add("bone", Shapes.blob(0.26, 0.95, 0), 0, 0.72, 0.82)
	for side in [-1, 1]:
		b.add("bone", Shapes.cyl(0.105, 0.014, 0.5, 5), side * 0.36, 0.44, 0.84, 0, 0, -side * 0.35)
		b.add("deepwood", Shapes.blob(0.068, 1, 0), side * 0.096, 0.75, 1.032)
		for x in [0.54, 0.95]:
			b.add("gold", Shapes.blob(0.083, 1, 0), side * x, 0.65, 0.77)
	_box.add_child(b.node())
	var l := Shapes.Batch.new().add("roof", Shapes.box(2.3, 0.4, 1.4), 0, 0, 0.7).add("roof", Shapes.roof(2.3, 0.01, 1.4), 0, 0.4, 0.7).add("roof", Shapes.box(2.1, 0.25, 1.0), 0, 0.4, 0.7)
	for x in [-0.95, 0, 0.95]: l.add("gold", Shapes.box(0.2, 0.46, 1.5), x, -0.012, 0.7).add("gold", Shapes.box(0.2, 0.3, 1.08), x, 0.4, 0.7)
	l.add("stonegem", Shapes.blob(0.24, 1.0, 0), 0, 0.72, 0.7).add("gold", Shapes.box(0.42, 0.5, 0.16), 0, -0.25, 1.46)
	_lid = l.node()
	_lid.position = Vector3(0, 1.2, -0.7)
	_box.add_child(_lid)
	add_child(_box)
	_glow.light_color = Color("#ffd98a")
	_glow.omni_range = 9
	_glow.position.y = 2.6
	add_child(_glow)
	var m := BoxMesh.new()
	m.size = Vector3(1.6, 9, 1.0)
	_beam.mesh = m
	_beam.position.y = 5
	_beam.material_override = Fx.flat(Color("#ffd98a", 0.28))
	_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_beam)
	reset()
	Game.boss_slain.connect(func(id): if id == data.boss and is_inside_tree(): _rise())
	Game.boss_returned.connect(func(id): if id == data.boss and not ready_to_use: reset()) # an unopened hoard waits for you

func reset() -> void:
	ready_to_use = false
	visible = false
	_lid.rotation.x = 0
	_beam.visible = true

func _rise() -> void:
	if ready_to_use: return
	reset()
	visible = true
	_box.position.y = -2.4
	Game.after(0.8, func():
		Game.banner.emit(Monsters.ALL[data.boss].name + " has fallen", data.sub, Color("#ffd98a"))
		Sfx.play("rare")
		Game.add_shake(0.5)
		Game.fx.burst(global_position + Vector3.UP * 0.3, ["#857a90", "#ffd98a"], 40, {"speed": 5.0, "up": 7.0, "size": 0.2, "life": 0.9})
		var t := create_tween()
		t.tween_property(_box, "position:y", 0.0, 1.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_callback(func(): ready_to_use = true))

func interact() -> void:
	ready_to_use = false
	create_tween().tween_property(_lid, "rotation:x", -1.9, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_beam.visible = false
	Sfx.play("chest")
	var at := global_position + Vector3.UP * 1.3
	Game.fx.burst(at, ["#ffe08a", "#ffffff", "#ff9a6b"], 50, {"up": 8.0, "speed": 5.0, "life": 0.9})
	var prize := Items.hoard_weapon(Game.p.cls, Hero.weapon_type(), data.boss)
	Game.after(0.45, func():
		Sfx.play("rare")
		Loot.drop(prize, 1, at, true)
		var tier: int = Items.ALL[prize].get("tier", 1)
		Loot.drop_coins(randi_range(900, 1500) * (12 if tier > 1 else 1), at)
		if Game.world.delve:
			var why := Game.world.delve.boxes()
			Loot.drop(Game.world.delve.info.BOX, why.size(), at, true)
			Game.after(3.8, func(): Game.banner.emit("%d Material Box%s" % [why.size(), "es" if why.size() > 1 else ""], "  •  ".join(why), Color("#ffd98a")))
		Loot.drop("greater_potion" if tier > 1 else "health_potion", 2, at, true)
		Game.banner.emit(Items.ALL[prize].name, Items.ALL[prize].desc, Items.color(prize))
		Game.save())

func _process(_d: float) -> void:
	_glow.light_energy = 2.0 + sin(Game.time * 3) * 0.4 if visible and _box.position.y > -1 else 0.0
	if visible and ready_to_use and randf() < 0.15: Game.fx.burst(global_position + Vector3.UP * 1.4, ["#ffe08a"], 1, {"grav": -1.5, "speed": 0.4, "up": 1.0, "life": 1.3, "size": 0.09, "spread": 0.9})
