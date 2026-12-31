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
	"nefra": {"name": "Nefra", "trade": "Alchemist", "hello": "I distill noon. Mind the bottles, they are warm.", "sell": "Bring me lotus and I will bring you gold.", "stock": [["greater_potion", 260], ["greater_tonic", 260], ["keen_eye", 300], ["midas_draught", 480], ["sunfire_tonic", 1100], ["stoneblood", 1200], ["sages_insight", 1700]],
		"look": {"cls": "magician", "variant": "female", "equip": {"neck": {"id": "drowned_pearl"}}, "dyes": {"outfit": "dye_ember", "head": "dye_ember", "legs": "dye_ember"}}, "cloth": "#d8a03f"},
}
var id: String
var who: Dictionary
var doll := Doll.new()
var _rest := 0.0

static func character(which: String) -> Dictionary:
	var d: Dictionary = WHO[which].look.duplicate(true)
	d.level = 1
	return d

func _init(q: Dictionary) -> void:
	id = q.id
	who = WHO[id]
	_rest = q.turn
	reach = 3.0
	dot = Color("#ffe08a") if who.trade == "General Merchant" else Color("#d3a4ff")
	dot_size = 2

func _ready() -> void:
	doll.who = character(id)
	add_child(doll)
	Game.world.pillar(position.x, position.z, 0.45, position.y, position.y + 1.8)
	# The stall stands in front of them, turned to face the street.
	var b := Shapes.Batch.new()
	b.add("planks", Shapes.box(2.7, 0.14, 0.85), 0, 0.82, 1.15).add("darkwood", Shapes.box(2.5, 0.8, 0.62), 0, 0.0, 1.15)
	for x in [-1.32, 1.32]: for z in [-0.62, 1.5]: b.add("darkwood", Shapes.box(0.13, 2.75, 0.13), x, -0.2, z)
	b.add("cloth", Shapes.box(3.1, 0.08, 1.35), 0, 2.62, -0.1, 0, 0.2).add("trim", Shapes.box(3.1, 0.08, 1.35), 0, 2.4, 1.12, 0, 0.2)
	for i in 6: b.add("cloth" if i % 2 else "trim", Shapes.box(0.5, 0.3, 0.05), -1.28 + i * 0.512, 1.98, 1.77)
	if who.trade == "Alchemist":
		for i in 6: b.add("glass%d" % (i % 3), Shapes.blob(0.13, 1.1, 0), -1.05 + i * 0.42, 1.08, 1.1 + 0.16 * (i % 2)).add("bone", Shapes.cyl(0.045, 0.04, 0.16, 6), -1.05 + i * 0.42, 1.18, 1.1 + 0.16 * (i % 2))
	else:
		b.add("planks", Shapes.box(0.62, 0.36, 0.46), -0.85, 0.96, 1.12, 0.2).add("hide", Shapes.box(0.7, 0.12, 0.5), 0.15, 0.96, 1.15, -0.1).add("gold", Shapes.cyl(0.16, 0.16, 0.08, 8), 0.95, 0.96, 1.2).add("gold", Shapes.cyl(0.16, 0.16, 0.08, 8), 0.99, 1.04, 1.18)
		b.add("planks", Shapes.box(0.7, 0.7, 0.7), 1.85, 0.0, 0.7, 0.3).add("darkwood", Shapes.cyl(0.36, 0.36, 0.8, 9), -1.9, 0.0, 0.8)
	var ink := Color(who.cloth)
	var m := MeshInstance3D.new()
	m.mesh = b.mesh({"cloth": Shapes.tinted("plaster", ink), "trim": Shapes.tinted("plaster", Color("#fff2d8")), "glass0": Fx.flat(Color("#e2453f")), "glass1": Fx.flat(Color("#5fe0a0")), "glass2": Fx.flat(Color("#7a8cff"))})
	m.rotation.y = _rest
	add_child(m)
	for q in [[0.0, 1.15, 1.3, 0.42, 1.0]]:
		var at := position + Vector3(q[0], 0, q[1]).rotated(Vector3.UP, _rest)
		Game.world.block(at.x, at.z, q[2], q[3], position.y - 0.5, position.y + q[4], _rest)

func label() -> String: return "Trade with " + who.name
func label_height() -> float: return 0.5
func interact() -> void:
	Game.keeper = id
	Game.shop_opened.emit()

func _process(delta: float) -> void:
	var p := Game.player
	var near := p != null and Combat.flat_dist(p.global_position, global_position) < 6
	var want := Combat.angle_to(global_position, p.global_position) if near else _rest
	doll.play("idle")
	doll.tick(delta, want, global_position.y)
