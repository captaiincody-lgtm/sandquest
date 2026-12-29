class_name Shot extends Node3D
## Anything that flies: arrows, bolts, bullets, fireballs, knives, cannonballs.
const LOOKS := {
	"arrow": [Vector3(0.07, 0.07, 0.9), "#ffe7b8", "#fff2cf"], "bolt": [Vector3(0.34, 0.34, 0.34), "#7cc4ff", "#7cc4ff"], "spark": [Vector3(0.22, 0.22, 0.22), "#e2a6ff", "#e2a6ff"],
	"bullet": [Vector3(0.13, 0.13, 0.34), "#ffd98a", "#c9c2bb"], "fire": [Vector3(0.5, 0.5, 0.5), "#ff8a2e", "#ffc84a"], "knife": [Vector3(0.08, 0.05, 0.55), "#eaf2f5", "#b79ad6"], "ball": [Vector3(0.5, 0.5, 0.5), "#3b3f4a", "#8a8078"],
}
var v := Vector3.ZERO
var grav := 0.0
var left := 15.0
var pierce := 0
var splash := 0.0
var fat := 1.0
var opt := {}
var foe := 0.0 ## damage to the player. Set for enemy arrows, which pass through monsters.
var trail := "#ffffff"
var _hit := []
var _tt := 0.0

static func fire(kind: String, from: Vector3, angle: float, o: Dictionary) -> void:
	var s := Shot.new()
	s.v = Combat.dir(angle) * o.get("speed", 20.0) + Vector3.UP * o.get("rise", 0.0)
	for k in ["grav", "pierce", "splash", "opt", "foe"]: if o.has(k): s.set(k, o[k])
	s.left = o.get("range", 15.0)
	s.fat = o.get("scale", 1.0)
	s.trail = LOOKS[kind][2]
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = LOOKS[kind][0] * s.fat
	m.mesh = b
	m.material_override = Fx.flat(Color(LOOKS[kind][1]))
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.add_child(m)
	s.position = from
	s.rotation.y = angle
	s.add_to_group("temporary")
	Game.world.add_child(s)

func _physics_process(delta: float) -> void:
	var ground := Vector2(v.x, v.z).length()
	var n := maxi(1, ceili(ground * delta / 0.4))
	for k in n:
		var was := position
		v.y -= grav * delta / n
		position += v * delta / n
		left -= ground * delta / n
		var gy := WorldMap.height(position.x, position.z)
		if gy > position.y + 1.0: # flew into a wall of rock
			position = was
			return _end()
		if grav == 0.0 and position.y < gy + 0.45: position.y = gy + 0.45 # straight shots hug rising ground
		if left <= 0 or position.y < gy + 0.1 or Game.world.ray(was, position): return _end()
		if foe > 0:
			var p := Game.player
			if p and Combat.flat_dist(p.global_position, position) < 0.55 and absf(p.global_position.y + 0.8 - position.y) < 1.1 and p.dead <= 0 and p.act.get("type") != "roll":
				p.hurt(foe, position - v)
				return _end()
			continue
		for m: Mob in Game.mobs:
			var q := m.global_position
			if not m.alive() or _hit.has(m) or Combat.flat_dist(q, position) > 0.6 * m.def.size + 0.15 * fat or position.y < q.y - 0.3 or position.y > q.y + 1.9: continue
			_hit.append(m)
			if splash > 0: return _end()
			Combat.strike(m, opt, position - v)
			pierce -= 1
			if pierce < 0: return _end()
	_tt -= delta
	if _tt <= 0:
		_tt = 0.03
		Game.fx.burst(position, [trail], 1, {"speed": 0.3, "up": 0.3, "size": 0.12 * fat, "life": 0.25, "grav": 0.0, "spread": 0.05})

func _end() -> void:
	if splash > 0: Combat.blast(Vector3(position.x, Game.world.floor_at(position), position.z), splash, opt, trail)
	else: Game.fx.burst(position, [trail], 5, {"speed": 2.0, "up": 2.0})
	queue_free()
	set_physics_process(false)
