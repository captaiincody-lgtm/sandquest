class_name Companion extends Node3D
## A little pet that trots after its owner. Nothing can hurt it and it can't hurt anything. Which ones there are is in data/items.gd,
## under "pet". Friends see yours and you see theirs.
const NEAR := 1.5
var keeper: Node3D
var doll: Doll
var q := {}
var facing := 0.0
var _v := Vector3.ZERO
var _up := 0.0
var _wait := 0.0
var _joy := 3.0

func _init(who: Node3D, item: String) -> void:
	keeper = who
	q = Items.ALL[item].pet
	doll = Doll.new(q.sheet, q.size, q.size * 1.3, Monsters.ALL[q.sheet].get("frame", 3.0))
	add_child(doll)
	if q.hue: doll.turn_hue(q.hue)
	add_to_group("companions")
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_ON

func _ready() -> void: _catch_up()
func _catch_up() -> void:
	global_position = keeper.global_position + Combat.dir(keeper.facing + PI - 0.6) * 1.2
	global_position.y = Game.world.floor_at(global_position + Vector3.UP)
	_v = Vector3.ZERO
	reset_physics_interpolation()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(keeper) or not keeper.is_inside_tree(): return queue_free()
	visible = keeper.visible and not keeper.swimming and not (keeper == Game.player and Game.first_person() and Combat.flat_dist(global_position, keeper.global_position) < 0.8)
	var to := keeper.global_position - global_position
	var far := Vector2(to.x, to.z).length()
	if far > 14.0 or absf(to.y) > 7.0: return _catch_up()
	# off to one side and a little behind, so it's never underfoot
	var spot := keeper.global_position + Combat.dir(keeper.facing + PI - 0.7) * NEAR
	var go := Vector3(spot.x - global_position.x, 0, spot.z - global_position.z)
	var pace := clampf((go.length() - 0.25) * 3.4, 0.0, 11.0) if far > NEAR * 0.8 or _v.length() > 0.5 else 0.0
	_v = _v.lerp(go.normalized() * pace, 1.0 - exp(-9.0 * delta))
	if _v.length() > 0.35:
		facing = lerp_angle(facing, atan2(_v.x, _v.z), 1.0 - exp(-12.0 * delta))
		_wait = 0.0
	else:
		_v = Vector3.ZERO
		_wait += delta
		if _wait > 0.8: facing = lerp_angle(facing, Combat.angle_to(global_position, keeper.global_position), 1.0 - exp(-5.0 * delta))
	global_position += _v * delta
	var ground := Game.world.floor_at(global_position + Vector3.UP * 0.6)
	if ground < keeper.global_position.y - 2.5 and keeper.global_position.y - global_position.y < 2.0: ground = global_position.y # it can float over a gap. Don't tell it
	_up -= 20.0 * delta
	global_position.y = maxf(ground, global_position.y + _up * delta)
	if global_position.y <= ground + 0.001:
		_up = 0.0
		_joy -= delta
		if _joy <= 0 and _wait > 1.5: # hops for no reason at all
			_joy = randf_range(4.0, 11.0)
			_up = 4.2
	doll.play("move" if _v.length() > 0.35 else "idle", -1, clampf(_v.length() / 5.0, 0.6, 1.8) if _v.length() > 0.35 else 1.0)
	if q.has("fly"): doll.position.y = q.fly + 0.12 * sin(Game.time * 2.6)
	doll.tick(delta, facing, ground)
