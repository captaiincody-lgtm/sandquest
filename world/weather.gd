class_name Weather extends Node3D
## Sandstorms. They build, blow for about a minute, then clear. Dust closes in, the wind pushes you around,
## and golden beetles come up out of the ground while it lasts. Dungeons and Amberwell are sheltered.
const CALM := [110.0, 200.0]    ## seconds between storms
const BLOW := [55.0, 80.0]
const PUSH := 1.5               ## how hard the wind shoves you, in m/s
const SWARM := 5                ## beetles that surface near you
var wind := Vector3(1, 0, 0.35).normalized()
var blowing := false
var _left := 0.0
var _streaks := MultiMeshInstance3D.new()
var _mat := ShaderMaterial.new()
var _howl := AudioStreamPlayer.new()

func _ready() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(1.7, 0.07)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = 420
	for i in mm.instance_count: mm.set_instance_transform(i, Transform3D(Basis(), Vector3(randf(), randf(), randf())))
	_streaks.multimesh = mm
	_mat.shader = load("res://world/dust.gdshader")
	_mat.set_shader_parameter("wind", wind)
	_streaks.material_override = _mat
	_streaks.custom_aabb = AABB(Vector3(-500, -100, -500), Vector3(1000, 300, 1000))
	_streaks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_streaks)
	_howl.stream = load("res://assets/audio/wind.wav")
	_howl.bus = "Sfx"
	add_child(_howl)
	_howl.finished.connect(func(): if Game.world.mood.storm > 0.05 and is_inside_tree(): _howl.play())
	reset()

func reset() -> void:
	blowing = false
	_left = randf_range(CALM[0], CALM[1]) * 0.7
	_streaks.visible = false
	_howl.stop()

func start() -> void:
	if blowing or Net.guest(): return
	var a := randf() * TAU
	_left = randf_range(BLOW[0], BLOW[1])
	obey(true, Vector3(cos(a), 0, sin(a)))
	Net.tell_storm()
	Game.after(6.0, _swarm)

## Starts or ends a storm. In a party, the host says when.
func obey(blow: bool, from: Vector3) -> void:
	if blow == blowing: return
	blowing = blow
	if not blow:
		Game.toast.emit("The storm blows itself out")
		return
	wind = from
	_mat.set_shader_parameter("wind", wind)
	Game.banner.emit("Sandstorm", "Golden beetles are stirring. Find shelter, or go hunting", Color("#ffcf8a"))
	Sfx.play("roar")
	_howl.play()

func _swarm() -> void:
	if not blowing: return
	for h in Net.heroes(): for i in SWARM:
		var p: Vector3 = h.global_position
		if sheltered(p): break
		var m := Mob.spawn("golden_beetle", {"x": p.x, "z": p.z, "r": 24, "once": true})
		Game.fx.burst(m.global_position + Vector3.UP * 0.3, ["#e8c88a", "#c98f50"], 18, {"speed": 3.0, "up": 5.0})

static func sheltered(at: Vector3) -> bool:
	return WorldMap.roofed(at.x, at.z) or Vector2(at.x - WorldMap.TOWN.x, at.z - WorldMap.TOWN.z).length() < WorldMap.TOWN.r - 6 or at.y < WorldMap.WATER - 0.5

## The shove you feel right now.
func gust(at: Vector3) -> Vector3:
	var s: float = Game.world.mood.storm
	if s < 0.2 or sheltered(at): return Vector3.ZERO
	var duel := Game.mobs.any(func(m): return m.def.has("boss") and m.fighting() and Combat.flat_dist(m.global_position, at) < 30) # or it would blow you out of a boss fight
	return wind * PUSH * (0.35 if duel else 1.0) * s * (0.75 + 0.45 * sin(Game.time * 1.7) * sin(Game.time * 0.6))

func _process(delta: float) -> void:
	var mood := Game.world.mood
	if Game.playing and not Net.guest():
		_left -= delta
		if _left <= 0:
			if blowing:
				obey(false, wind)
				_left = randf_range(CALM[0], CALM[1])
				Net.tell_storm()
			else: start()
	var p := Game.player.global_position if Game.player else Vector3.ZERO
	var town: bool = Vector2(p.x - WorldMap.TOWN.x, p.z - WorldMap.TOWN.z).length() < WorldMap.TOWN.r - 6
	var want := (0.45 if town else 1.0) if blowing else 0.0
	if not is_equal_approx(mood.storm, want):
		mood.storm = move_toward(mood.storm, want, delta * 0.22)
		mood.refresh()
	var seen := mood.storm * (1.0 - mood.inside) * (1.0 - mood.dive)
	_streaks.visible = seen > 0.02
	_howl.volume_db = linear_to_db(maxf(0.001, mood.storm * lerpf(0.55, 0.12, maxf(mood.inside, mood.dive))))
	if _streaks.visible:
		_mat.set_shader_parameter("amount", seen)
		_mat.set_shader_parameter("around", p)
		_mat.set_shader_parameter("now", Game.time)
