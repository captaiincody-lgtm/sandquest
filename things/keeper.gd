class_name Keeper extends Thing
## A merchant or alchemist behind a stall. Where each one stands is in the map's KEEPERS.
## "stock" is [item, price]. A merchant buys whatever you bring. "look" dresses them with the player's own sprites.
const WHO := {
	"tilly": {"name": "Tilly", "trade": "General Merchant", "stock": [["health_potion", 8], ["vigor_tonic", 8], ["herb_wrap", 6]],
		"look": {"cls": "ranger", "variant": "female", "equip": {"cape": {"id": "traveler_cape"}, "chest": {"id": "leather_vest"}, "neck": {"id": "wayfarer_charm"}}, "dyes": {"chest": "dye_ember"}}, "cloth": "#d8653f"},
	"orrin": {"name": "Orrin", "trade": "Alchemist", "stock": [["health_potion", 8], ["vigor_tonic", 8], ["swiftfoot", 17], ["ironhide", 21], ["featherstep", 22], ["warriors_draught", 31], ["scholars_infusion", 43]],
		"look": {"cls": "magician", "variant": "male", "equip": {"eyes": {"id": "scout_goggles"}, "gloves": {"id": "leather_gloves"}}, "dyes": {"outfit": "dye_midnight", "head": "dye_midnight", "legs": "dye_midnight"}}, "cloth": "#7a5fd0"},
	"dov": {"name": "Dov", "trade": "General Merchant", "stock": [["greater_potion", 31], ["greater_tonic", 31], ["health_potion", 8], ["vigor_tonic", 8]],
		"look": {"cls": "pirate", "variant": "male", "equip": {"cape": {"id": "duneweave_cape"}, "neck": {"id": "wayfarer_charm"}}, "dyes": {"head": "dye_frost"}}, "cloth": "#3fa89a"},
	"ping": {"name": "Auntie Ping", "trade": "General Merchant", "stock": [["spirit_potion", 110], ["spirit_tonic", 110], ["greater_potion", 31], ["greater_tonic", 31]],
		"look": {"cls": "ranger", "variant": "female", "equip": {"cape": {"id": "cloudsilk_cape"}, "chest": {"id": "jadesilk_chest"}, "neck": {"id": "wayfarer_charm"}}, "dyes": {"head": "dye_ember", "legs": "dye_ember"}}, "cloth": "#d8402f"},
	"shen": {"name": "Old Shen", "trade": "Alchemist", "stock": [["spirit_potion", 110], ["spirit_tonic", 110], ["tiger_balm", 360], ["black_turtle_soup", 390], ["crane_tea", 410], ["sunfire_tonic", 110], ["stoneblood", 120]],
		"look": {"cls": "magician", "variant": "male", "equip": {"chest": {"id": "immortal_chest"}, "eyes": {"id": "hermits_spectacles"}}, "dyes": {"outfit": "dye_frost", "head": "dye_midnight", "legs": "dye_frost"}}, "cloth": "#2f9a70"},
	"nefra": {"name": "Nefra", "trade": "Alchemist", "stock": [["greater_potion", 31], ["greater_tonic", 31], ["keen_eye", 35], ["midas_draught", 53], ["sunfire_tonic", 110], ["stoneblood", 120], ["sages_insight", 170]],
		"look": {"cls": "magician", "variant": "female", "equip": {"neck": {"id": "drowned_pearl"}}, "dyes": {"outfit": "dye_ember", "head": "dye_ember", "legs": "dye_ember"}}, "cloth": "#d8a03f"},
}
var id: String
var who: Dictionary
var doll := Doll.new()
var _rest := 0.0
var _stall: Node3D

static func character(which: String) -> Dictionary:
	var d: Dictionary = WHO[which].look.duplicate(true)
	d.level = 1
	return d

func _init(q: Dictionary) -> void:
	id = q.id
	who = WHO[id]
	_rest = q.turn
	reach = 3.4
	dot = Color("#ffe08a") if who.trade == "General Merchant" else Color("#d3a4ff")
	dot_size = 2

func _ready() -> void:
	doll.who = character(id)
	add_child(doll)
	Game.world.pillar(position.x, position.z, 0.45, position.y, position.y + 1.8)
	_stall = preload("res://things/stall.gd").new(who)
	_stall.rotation.y = _rest
	add_child(_stall)
	_stall.animate(0.0)
	for q in [[0.0, 0.42, 1.5, 1.2, 3.2]]: # the whole stall, posts and all
		var at := position + Vector3(q[0], 0, q[1]).rotated(Vector3.UP, _rest)
		Game.world.block(at.x, at.z, q[2], q[3], position.y - 0.5, position.y + q[4], _rest)

func label() -> String: return "Trade with " + who.name
func label_height() -> float: return 0.5
func interact() -> void:
	Game.keeper = id
	Game.shop_opened.emit()

func _process(delta: float) -> void:
	var p := Game.player
	var distance := Combat.flat_dist(p.global_position, global_position) if p else INF
	if distance < 32: _stall.animate(delta)
	var near := distance < 6
	var want := Combat.angle_to(global_position, p.global_position) if near else _rest
	doll.play("idle")
	doll.tick(delta, want, global_position.y)
