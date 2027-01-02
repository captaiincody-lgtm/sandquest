class_name Chest extends Thing
## A hidden chest. Contents are listed in WorldMap.CHESTS. Outside it opens once, ever. In a dungeon it's full again every run.
var data: Dictionary
var _box := ChestBox.new()
func _init(d: Dictionary) -> void:
	data = d
	dot = Color("#ffd25a")
	dot_range = 12
func _ready() -> void:
	add_child(_box)
	Game.world.block(position.x, position.z, 0.5, 0.35, position.y, position.y + 0.85)
	reset()
func label() -> String: return "Open chest"
func label_height() -> float: return 1.5
func reset() -> void:
	ready_to_use = not (Game.delve.found.has(data.id) if Game.delve else Game.p.get("chests", []).has(data.id))
	_box.set_open(not ready_to_use)
func interact() -> void:
	if Game.delve: Game.delve.found[data.id] = true
	else: Game.p.chests.append(data.id)
	ready_to_use = false
	_box.swing_open()
	Sfx.play("chest")
	Game.fx.burst(global_position + Vector3.UP, ["#ffe08a", "#ffffff"], 24, {"up": 6.0})
	Loot.drop_coins(data.coins, global_position + Vector3.UP * 0.6)
	for id in data.loot: Loot.drop(id, 1, global_position + Vector3.UP * 0.6)
	Game.save()
