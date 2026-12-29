class_name Smith extends Thing
## Brannoc. Upgrades weapons, sells armor, buys loot.
const NAME := "Brannoc"
var doll := Doll.new("blacksmith")
var _facing := 2.2
var _last := 0
func _init() -> void:
	reach = 2.6
	dot = Color("#ffe08a")
	dot_size = 2
func _ready() -> void:
	add_child(doll)
	Game.world.pillar(position.x, position.z, 0.45, position.y, position.y + 1.8)
func label() -> String: return "Talk to " + NAME
func label_height() -> float: return 0.2
func interact() -> void: Game.shop_opened.emit()
func _process(delta: float) -> void:
	var p := Game.player
	if p and Combat.flat_dist(p.global_position, global_position) < 5:
		_facing = Combat.angle_to(global_position, p.global_position)
		doll.play("idle")
		_last = 0
	else:
		_facing = 2.2
		doll.play("work")
		var f := int((doll.t + delta) * 12) % 12
		if f >= 6 and _last < 6: Game.fx.burst(global_position + Vector3(1.3, 1.2, -1), ["#ffc84a", "#ff8a2e"], 5, {"speed": 2.5})
		_last = f
	doll.tick(delta, _facing, global_position.y)
