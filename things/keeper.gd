class_name Keeper extends Thing
## A merchant or alchemist behind a stall. Where each one stands is in the map's KEEPERS.
## "stock" is [item, price]. A merchant buys whatever you bring. "look" dresses them with the player's own sprites.
const WHO := {
	"tilly": {"name": "Tilly", "trade": "General Merchant", "hello": "Pelts, ore, trinkets, teeth. If it fits on the counter, I buy it.", "sell": "Tip it all out. I'll sort it.", "stock": [["health_potion", 30], ["vigor_tonic", 30], ["herb_wrap", 16]],
		"look": {"cls": "ranger", "variant": "female", "equip": {"cape": {"id": "traveler_cape"}, "chest": {"id": "leather_vest"}, "neck": {"id": "wayfarer_charm"}}, "dyes": {"chest": "dye_ember"}}, "cloth": "#d8653f"},
	"orrin": {"name": "Orrin", "trade": "Alchemist", "hello": "Everything on this shelf is safe. Do not touch the other shelf.", "sell": "Herbs? Ore? I pay what they are worth.", "stock": [["health_potion", 30], ["vigor_tonic", 30], ["swiftfoot", 120], ["ironhide", 160], ["featherstep", 170], ["warriors_draught", 260], ["scholars_infusion", 380]],
		"look": {"cls": "magician", "variant": "male", "equip": {"eyes": {"id": "scout_goggles"}, "gloves": {"id": "leather_gloves"}}, "dyes": {"outfit": "dye_midnight", "head": "dye_midnight", "legs": "dye_midnight"}}, "cloth": "#7a5fd0"},
	"dov": {"name": "Dov", "trade": "General Merchant", "hello": "Water is free. Everything else has a price, and the price is fair.", "sell": "The desert gives. I give coins for it.", "stock": [["greater_potion", 260], ["greater_tonic", 260], ["health_potion", 30], ["vigor_tonic", 30]],
		"look": {"cls": "pirate", "variant": "male", "equip": {"cape": {"id": "duneweave_cape"}, "neck": {"id": "wayfarer_charm"}}, "dyes": {"head": "dye_frost"}}, "cloth": "#3fa89a"},
	"ping": {"name": "Auntie Ping", "trade": "General Merchant", "hello": "You look thin. Buy something, then sit down.", "sell": "I'll take all of it. Somebody always wants one.", "stock": [["spirit_potion", 1100], ["spirit_tonic", 1100], ["greater_potion", 260], ["greater_tonic", 260]],
		"look": {"cls": "ranger", "variant": "female", "equip": {"cape": {"id": "cloudsilk_cape"}, "chest": {"id": "jadesilk_chest"}, "neck": {"id": "wayfarer_charm"}}, "dyes": {"head": "dye_ember", "legs": "dye_ember"}}, "cloth": "#d8402f"},
	"shen": {"name": "Old Shen", "trade": "Alchemist", "hello": "Bitter means it is working. Very bitter means it is working very well.", "sell": "Roots, caps, petals. Anything that grew where nobody was looking.", "stock": [["spirit_potion", 1100], ["spirit_tonic", 1100], ["tiger_balm", 3600], ["black_turtle_soup", 3900], ["crane_tea", 4100], ["sunfire_tonic", 1100], ["stoneblood", 1200]],
		"look": {"cls": "magician", "variant": "male", "equip": {"chest": {"id": "immortal_chest"}, "eyes": {"id": "hermits_spectacles"}}, "dyes": {"outfit": "dye_frost", "head": "dye_midnight", "legs": "dye_frost"}}, "cloth": "#2f9a70"},
	"nefra": {"name": "Nefra", "trade": "Alchemist", "hello": "I distill noon. Mind the bottles, they are warm.", "sell": "Bring me lotus and I will bring you gold.", "stock": [["greater_potion", 260], ["greater_tonic", 260], ["keen_eye", 300], ["midas_draught", 480], ["sunfire_tonic", 1100], ["stoneblood", 1200], ["sages_insight", 1700]],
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
