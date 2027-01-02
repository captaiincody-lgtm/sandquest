class_name Loot extends Sprite3D
## A coin or item on the ground. Bounces, waits a beat, then zooms to you when you're close.
const PULL := 3.0
const LASTS := 60.0      ## seconds on the ground
const RARE_LASTS := 180.0 ## for anything with a beam of light
const FADES := 8.0       ## and it blinks for the last few
static var _full_at := -9.0
var item := ""
var amount := 1
var plus := 0
var coins := 0
var _v := Vector3.ZERO
var _t := 0.0
var _zoom := 0.0
var _rest := false
var _sure := false
var _base := 0.75
var _beam: MeshInstance3D
var _spark: MeshInstance3D
var _y := 0.0

static func _make(tex: String, size: float, at: Vector3) -> Loot:
	var l := Loot.new()
	l.texture = load("res://assets/icons/%s.png" % tex)
	l._base = size
	l.pixel_size = size / l.texture.get_width()
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	l.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	l.shaded = false
	l.offset = Vector2(0, l.texture.get_height() / 2.0)
	var a := randf() * TAU
	var s := randf_range(1, 3)
	l._v = Vector3(cos(a) * s, randf_range(4, 6.5), sin(a) * s)
	l.position = at + Vector3.UP * 0.6
	l.add_to_group("temporary")
	return l

## `sure` items fly to you from any distance, for things you gathered yourself.
static func drop(id: String, n: int, at: Vector3, sure := false, better := 0) -> void:
	var l := _make(id, 0.75 if not better else 0.95, at)
	l.plus = better
	l._sure = sure
	l.item = id
	l.amount = n
	if Items.ALL[id].rarity in ["rare", "epic", "legendary"] or better:
		l._beam = MeshInstance3D.new()
		var b := CylinderMesh.new()
		b.bottom_radius = 0.16
		b.top_radius = 0.024
		b.radial_segments = 6
		b.height = 9.0
		l._beam.mesh = b
		l._beam.position.y = 4.5
		l._beam.material_override = Fx.flat(Color(Items.color(id), 0.39))
		l._beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.add_child(l._beam)
		l._spark = Shapes.Batch.new().add("gold", Shapes.blob(0.085, 1.8, 0)).node()
		l._spark.material_override = Fx.flat(Items.color(id).lightened(0.4))
		l._spark.position.y = 1.0
		l._spark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.add_child(l._spark)
	Game.world.add_child(l)

static func drop_coins(n: int, at: Vector3) -> void:
	for s in Coins.split(n):
		var parts := mini(s[1], 4)
		var left: int = s[1]
		for i in parts:
			@warning_ignore("integer_division")
			var k: int = left if i == parts - 1 else s[1] / parts
			left -= k
			var l := _make("coin_%d" % s[0], 0.5, at)
			l.coins = k * int(pow(100, s[0]))
			Game.world.add_child(l)

func _physics_process(delta: float) -> void:
	var p := Game.player
	if not p: return
	_t += delta
	var to := p.global_position + Vector3.UP * 0.8 - position
	var d := to.length()
	if _zoom > 0:
		_zoom += delta
		var step := (7 + _zoom * 45) * delta
		position += to.normalized() * minf(d, step)
		pixel_size = _base / texture.get_width() * clampf(d / 2, 0.5, 1)
		if d < 0.5 + step: _collect()
	else:
		if not _rest:
			_v.y -= 20 * delta
			var to_x := position + _v * delta
			if WorldMap.height(to_x.x, to_x.z) > position.y + 1.2: # don't bounce into rock
				_v.x = 0
				_v.z = 0
			position += _v * delta
			var g := Game.world.floor_at(position) + 0.05
			if position.y < g:
				position.y = g
				_rest = absf(_v.y) < 2
				_v = Vector3(_v.x * 0.5, -_v.y * 0.4, _v.z * 0.5)
				_y = g
		else: position.y = _y + maxf(0, sin(_t * 3)) * 0.12
		if _t > 0.7 and (d < PULL or _sure or _swept()) and p.dead <= 0: _zoom = 0.001
		if _t > (RARE_LASTS if _beam else LASTS) and not _kept(): return queue_free()
	rotation.y = Game.cam_yaw
	var left := (RARE_LASTS if _beam else LASTS) - _t
	visible = not (_zoom <= 0 and left < FADES and not _kept() and fmod(left, 0.5) < 0.2) and not (Game.first_person() and _zoom > 0 and d < 1.6) # it would fill the screen on its way into your pocket
	if _beam:
		_beam.visible = _zoom <= 0
		_spark.visible = _beam.visible
		_spark.position.y = 1.04 + sin(_t * 4.5) * 0.09
		_spark.rotation.y = _t * 3.0
	if coins: scale.x = 0.22 + 0.78 * absf(cos(_t * 5.0))

## In a dungeon nothing you missed disappears, and once the last boss is down all of it comes to you.
func _kept() -> bool: return Game.delve != null and Game.delve.info.KIND == "dungeon"
func _swept() -> bool: return _kept() and Game.delve.did("done")

func _collect() -> void:
	if coins:
		Game.p.coins += coins
		Sfx.play("coin")
		Game.coins_gained.emit(coins)
		queue_free()
	elif Hero.add_item(item, amount, plus):
		Sfx.play("pickup" if Items.ALL[item].rarity == "common" and not plus else "rare")
		Game.looted.emit(item, amount)
		queue_free()
	else:
		_zoom = 0
		_sure = false
		_t = -1.5
		_rest = false
		_v = Vector3(randf_range(-2, 2), 4, randf_range(-2, 2))
		if Game.time - _full_at > 4:
			_full_at = Game.time
			Game.toast.emit("Your %s tab is full" % Items.TABS[Items.ALL[item].tab].to_lower())
			Sfx.play("deny")
