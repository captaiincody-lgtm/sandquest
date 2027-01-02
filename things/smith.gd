class_name Smith extends Thing
## A blacksmith. Upgrades weapons, sells armor, buys loot. Which one you meet is set by the map's SMITH_ID.
const WHO := {
	"brannoc": {"name": "Brannoc", "sprite": "blacksmith", "upgrade": "I don't sell blades. I make yours worth keeping.", "armor": "Leather for the careful, iron for the stubborn.", "sell": "Let me see what you dragged in."},
	"meilin": {"name": "Mei Lin", "sprite": "jadesmith", "upgrade": "Jade listens before it bends. Steel could learn from it.", "armor": "Silk for the quick, lacquer for the stubborn. Try not to bleed on either.", "sell": "Hm. The forest let you keep this?"},
	"zahra": {"name": "Zahra", "sprite": "sandsmith", "upgrade": "Sunsteel wants a patient hand. Lucky you, I have two.", "armor": "It will not keep you cool. It will keep you.", "sell": "Shake the sand out first."},
}
## The smith on this map.
static func here() -> Dictionary: return WHO.get(WorldMap.SMITH_ID, WHO.brannoc)
var who: Dictionary
var doll: Doll
var _facing := 2.2
var _last := 0
func _init(id := "brannoc") -> void:
	who = WHO[id]
	doll = Doll.new(who.sprite)
	reach = 2.6
	dot = Color("#ffe08a")
	dot_size = 2
func _ready() -> void:
	add_child(doll)
	Game.world.pillar(position.x, position.z, 0.45, position.y, position.y + 1.8)
func label() -> String: return "Talk to " + who.name
func label_height() -> float: return 0.2
func interact() -> void:
	Game.keeper = ""
	Game.shop_opened.emit()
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
