class_name Husk extends Thing
## The loose layer of an ore golem or its cousins, there to be worked while it's down. Anyone in the party can.
var mob: Mob
var kind: String
var spec: Dictionary
func _init(m: Mob) -> void:
	mob = m
	kind = m.zone.node
	spec = Life.NODES[kind]
	reach = 3.4
	dot = Color(m.def.color)
func _ready() -> void: global_position = mob.global_position
func _process(_d: float) -> void: if is_instance_valid(mob): global_position = mob.global_position
func label() -> String: return "%s the %s, %d to go" % [Life.ALL[spec.skill].verb, mob.def.name, mob.layers()] if Game.p.life[spec.skill].lv >= spec.need else "%s (needs %s %d)" % [mob.def.name, Life.ALL[spec.skill].name, spec.need]
func label_height() -> float: return 2.4
func interact() -> void: if Life.allowed(kind): Game.player.gather(self, kind)
func nudge() -> void: if is_instance_valid(mob): mob.doll.flash(0.5)
func finish() -> void:
	reward()
	Net.carve(mob)
	ready_to_use = false
## A few pieces for whoever did the work. The rest comes when it falls for good.
func reward() -> void:
	var at := global_position + Vector3.UP * 0.6
	var lv: int = Game.p.life[spec.skill].lv
	var n := 2 + Life.harvest(lv, spec.need, Devotion.perk("double:" + spec.skill))
	if spec.skill == "digging": Loot.drop_coins(randi_range(spec.coins[0], spec.coins[1]), at)
	else: Loot.drop(spec.item, n, at, true)
	if spec.get("item", "") in Items.RAW and randf() < 0.35: Loot.drop(spec.item, 1, at, true, 1)
	Hero.gain_life(spec.skill, spec.exp * 2)
	Game.pop(Game.player.global_position + Vector3.UP * 2.1, "+%d %s" % [spec.exp * 2, Life.ALL[spec.skill].name], Color("#a9ecc0"), 0.9)
	Sfx.play("gather")
## It's getting up. If a friend beat you to it by a moment, you still get yours.
func over() -> void:
	var p := Game.player
	if ready_to_use and p and p.act.get("node") == self:
		if p.act.t > p.act.dur * 0.4: reward()
		p.act = {}
	ready_to_use = false
	Game.things.erase(self)
	if Game.world: Game.world.things.erase(self)
	queue_free()
