class_name Ally extends Node3D
## A friend, as seen from here. Monsters treat it like the player: it has a place, a health and a `hurt`.
const FIELDS := 11
var peer := 0
var who := {}
var doll := Doll.new()
var flair := Flair.new()
var here := false        ## in the same map as you
var facing := 0.0
var velocity := Vector3.ZERO
var dead := 0.0
var swimming := false
var sneaking := false
var health := 1.0        ## share of full
var res := 1.0
var act := {}            ## only says whether they're rolling
var _at := Vector3.ZERO
var _since := 0.0
var _hurt := false
var _hidden := false

func _init(id := 0, c := {}) -> void:
	peer = id
	add_child(doll)
	add_child(flair)
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_ON
	visible = false
	dress(c)

func dress(c: Dictionary) -> void:
	who = c
	doll.who = c
	doll.refresh()
	flair.wear(c.get("flair", []))
	if c.get("pet", "") != _pet and is_inside_tree():
		_pet = c.get("pet", "")
		if is_instance_valid(pet): pet.queue_free()
		if _pet:
			pet = Companion.new(self, _pet)
			get_parent().add_child(pet)
func _enter_tree() -> void: dress.call_deferred(who)
var pet: Companion
var _pet := ""

# Walk up and press F.
var reach := 2.5
func label() -> String:
	var w: String = Friends.wants(peer)
	return "Trade with %s" % who.name if w == "trade" else ("%s %s!" % [Friends.EMOTES[w].name, who.name] if w else who.name)
func label_height() -> float: return 2.5
func interact() -> void:
	if Friends.wants(peer): Friends.ask(peer, Friends.wants(peer))
	else: Game.met.emit(peer)

func hidden() -> bool: return sneaking or _misted
func unseen() -> bool: return _smoked
func hush() -> float: return 1.0 - Jobs.ALL[who.job].mods.get("quiet", 0) / 100.0 if who.get("job", "") else 1.0
var _misted := false
var _smoked := false
var hawk: Hawk

## The latest from their computer. See Player.portrait for the order.
func hear(q: Array) -> void:
	if not (q[0] is Vector3 and q[1] is float and q[2] is Vector3 and q[3] is String and q[4] is int and q[5] is float and q[6] is float and q[7] is int and q[8] is String and q[9] is float and q[10] is float): return
	if not q[0].is_finite() or not q[2].is_finite() or not Doll.PLAYER_ANIMS.has(q[3]): return
	var was := here
	here = q[8] == WorldMap.id and Game.playing
	visible = here
	_at = q[0]
	_since = 0.0
	facing = q[1]
	velocity = q[2]
	doll.play(q[3], clampi(q[4], -1, Doll.PLAYER_ANIMS[q[3]][2] - 1), q[5])
	doll.flip = q[6]
	doll.bashing = q[7] & 1 != 0
	swimming = q[7] & 2 != 0
	sneaking = q[7] & 64 != 0
	doll.position.y = Player.LYING if sneaking and q[3] == "glide" else 0.0
	_misted = q[7] & 128 != 0
	_smoked = q[7] & 256 != 0
	dead = 1.0 if q[7] & 4 else 0.0
	if who.get("job", "") == "bowman" and here and not is_instance_valid(hawk):
		hawk = Hawk.new(self, false)
		Game.world.add_child(hawk)
	act = {"type": "roll"} if q[7] & 8 else {}
	_hurt = q[7] & 16 != 0
	_hidden = q[7] & 32 != 0
	health = clampf(q[9], 0, 1)
	res = clampf(q[10], 0, 1)
	if not was or global_position.distance_to(_at) > 6: # just arrived, or blinked
		global_position = _at
		reset_physics_interpolation()

func _physics_process(delta: float) -> void:
	if not here: return
	_since += delta
	var want := _at + velocity * minf(_since, 0.2)
	want.y = _at.y + velocity.y * minf(_since, 0.1)
	global_position = global_position.lerp(want, 1.0 - exp(-14.0 * delta))
	doll.flash(0.65 if _hurt else (0.6 if dead > 0 else 0.0), Color.WHITE if dead <= 0 else Color("#2a1d2b"))
	doll.show_body(not (_hidden and int(Game.time * 18) % 2))
	doll.tick(delta, facing, Game.world.floor_at(global_position))

## A monster landed a blow. Their own computer has the last word on whether they dodged it.
func hurt(dmg: float, from: Vector3, level := 0, elem := "") -> bool:
	if dead > 0 or act: return false
	Net._blow.rpc_id(peer, dmg, from, level, elem)
	return true
