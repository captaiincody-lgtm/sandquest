class_name Shot extends Node3D
## Anything that flies: arrows, bolts, bullets, fireballs, knives, cannonballs.
const LOOKS := {
	"arrow": [Vector3(0.07, 0.07, 0.9), "#ffe7b8", "#fff2cf"], "bolt": [Vector3(0.34, 0.34, 0.34), "#7cc4ff", "#7cc4ff"], "spark": [Vector3(0.22, 0.22, 0.22), "#e2a6ff", "#e2a6ff"],
	"star": [Vector3(0.3, 0.05, 0.3), "#cfd8e8", "#a9b8e0"], "holy": [Vector3(0.34, 0.34, 0.34), "#fff0a8", "#fff0a8"], "lance": [Vector3(0.1, 0.1, 1.0), "#8fe9ff", "#c8f8ff"], "cluster": [Vector3(0.3, 0.3, 0.3), "#3b3f4a", "#ff9a3d"], "bomb": [Vector3(0.4, 0.4, 0.4), "#2a2c36", "#ff5a3a"],
	"wave": [Vector3(0.44, 0.44, 0.44), "#5fb8ff", "#bfe8ff"], "gale": [Vector3(0.9, 0.06, 0.3), "#c8fff0", "#e4fff4"], "stone": [Vector3(0.6, 0.6, 0.6), "#a8885a", "#e8c078"], "void": [Vector3(0.5, 0.5, 0.5), "#8a4ae0", "#c89aff"], "venom": [Vector3(0.46, 0.46, 0.46), "#8fe04a", "#d8ff9a"],
	"gust": [Vector3(0.1, 0.1, 1.2), "#e4fff4", "#c8ffe8"], "tide": [Vector3(0.1, 0.1, 1.0), "#5fb8ff", "#bfe8ff"], "foxfire": [Vector3(0.62, 0.62, 0.62), "#7fd0ff", "#e0faff"],
	"bullet": [Vector3(0.13, 0.13, 0.34), "#ffd98a", "#c9c2bb"], "fire": [Vector3(0.5, 0.5, 0.5), "#ff8a2e", "#ffc84a"], "knife": [Vector3(0.08, 0.05, 0.55), "#eaf2f5", "#b79ad6"], "needle": [Vector3(0.05, 0.05, 0.6), "#f4ffd0", "#cfe89a"], "ball": [Vector3(0.5, 0.5, 0.5), "#3b3f4a", "#8a8078"],
}
var v := Vector3.ZERO
var grav := 0.0
var left := 15.0
var pierce := 0
var splash := 0.0
var fat := 1.0
var opt := {}
var foe := 0.0 ## damage to the player. Set for enemy arrows, which pass through monsters.
var elem := ""  ## element of an enemy shot
var level := 0  ## of whoever fired it, for enemy shots
var ghost := false ## a friend's. It looks real, but only their computer decides what it hits
var fuse := 0.0    ## seconds a bomb waits on the ground
var napalm := 0.0  ## leaves this much fire on the ground
var bugs := 0.0    ## turns into a bug that does this much
var back := false  ## comes back to you, and hits again on the way
var _down := -1.0  ## how long it has been lying there
var _full := 0.0
var _kind := ""
var _style := ""
var trail := "#ffffff"
var _hit := []
var _tt := 0.0
var _model: MeshInstance3D
var _spin := false
var _trace: Fx.RangerArt
var _drop := Vector2.ZERO # Horizontal distance and height change to Skypiercer's aim point.
var _airtime := 0.0
var _flight := 0.0
var _exit_speed := 0.0

static func sky_path(drop: Vector2, t: float) -> Vector2:
	var height := 4.4+minf(3.0,drop.x*.115)
	return drop*t+Vector2(0,4*height*t*(1-t))

func _arc_step(delta: float) -> void:
	var dir := Combat.dir(rotation.y)
	if _flight >= _airtime:
		_airtime = 0
		v = dir*_exit_speed
		return
	var start := sky_path(_drop,_flight/_airtime)
	_flight = minf(_airtime,_flight+delta)
	var step := sky_path(_drop,_flight/_airtime)-start
	v = (dir*step.x+Vector3.UP*step.y)/delta


static func fire(kind: String, from: Vector3, angle: float, o: Dictionary) -> void:
	if Game.player and not o.has("foe") and not o.get("ghost", false) and Game.player.coat():
		o = o.merged({"tint": Gems.ink_name(Game.player.coat())}, true)
	if Net.voice:
		var seen := o.duplicate()
		if kind == "arrow" and o.get("opt",{}).get("skill","") in Fx.RangerArt.SHOTS:
			seen.style = o.opt.skill
		if kind=="star" and o.get("opt",{}).get("skill","") in Fx.ThiefArt.STARS:
			seen.style=o.opt.skill
		if kind=="lance" and o.get("opt",{}).get("skill","")=="glacial_lances":
			seen.style="glacial_lances"
		if kind=="bullet" and o.get("opt",{}).get("skill","") in Fx.PirateArt.GUNS:
			seen.style=o.opt.skill
		if Fx.StarterArt.PROJECTILES.has(kind) and o.get("opt",{}).get("skill","")==Fx.StarterArt.PROJECTILES[kind]:
			seen.style=o.opt.skill
		seen.erase("opt")
		Net.tell("shot", [kind, from, angle, seen], true)
	var s := Shot.new()
	s.v = Combat.dir(angle) * o.get("speed", 20.0) + Vector3.UP * o.get("rise", 0.0)
	for k in ["grav", "pierce", "splash", "opt", "foe", "level", "elem", "ghost", "fuse", "back", "napalm", "bugs"]: if o.has(k): s.set(k, o[k])
	s.left = o.get("range", 15.0)
	s._full = s.left
	s.fat = o.get("scale", 1.0)
	s._kind = kind
	s.trail = o.get("tint", Gems.ink_name(s.elem) if s.elem else LOOKS[kind][2])
	s._style = o.get("style","")
	var drop: Variant = o.get("drop")
	if kind=="arrow" and drop is Vector2 and drop.is_finite() and drop.x>0:
		s._drop = drop.clamp(Vector2(.25,-48),Vector2(48,48))
		s._airtime = .57+s._drop.x*.012
		s._exit_speed = s.v.length()
	s._model = model(kind,s._style)
	s._model.scale = Vector3.ONE * s.fat
	s._spin = kind in ["fire", "bolt", "spark", "ball", "holy", "cluster", "bomb", "wave", "stone", "void", "venom", "foxfire"]
	s.add_child(s._model)
	s.position = from
	s.rotation.y = angle
	s.add_to_group("temporary")
	Game.world.add_child(s)
	var skill: String = s.opt.get("skill",s._style)
	if (kind=="arrow" and skill=="reed") or (kind=="fire" and skill=="ember"):
		s._model.visible=false
		var missile := Fx.Sandband.new(skill,[])
		s.add_child(missile)
		var caster := Net.mob(o.get("archer",-1))
		if caster:
			missile.position=s.to_local(Fx.Sandband.tip(caster,4))
			missile.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).tween_property(missile,"position",Vector3.ZERO,.13)
		if skill=="ember":
			missile._life=2.0
			missile.set_physics_process(true)
			missile.origin=missile.global_position
		missile.paint(0)
	if kind=="needle" and skill=="spine":
		s._model.visible = false
		var spine := Fx.DesertArt.new("spine", [])
		s.add_child(spine)
		spine.position = o.get("root",Vector3.ZERO)
		spine.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).tween_property(spine,"position",Vector3(0,0,-.55),.16).set_trans(Tween.TRANS_SINE)
		spine.paint(0)
	if kind == "fire" and skill == "sunbolt":
		s._model.visible = false
		var sun := Fx.SphinxArt.new("sunbolt", [])
		s.add_child(sun)
		sun.paint(0)
	if Fx.StarterArt.PROJECTILES.has(kind) and skill==Fx.StarterArt.PROJECTILES[kind]:
		var aura := Fx.StarterArt.new(kind,[])
		s.add_child(aura)
		aura.paint(0)
	if kind=="bullet" and skill in Fx.PirateArt.GUNS:
		Game.fx.pirate(skill,from,angle,0,false)
		var tracer := Fx.PirateArt.new("tracer",[])
		s.add_child(tracer)
		tracer.paint(0)
	if kind=="lance" and skill=="glacial_lances":
		var ice := Fx.MageArt.new(skill,[])
		s.add_child(ice)
		ice.paint(0)
	if kind=="star" and skill in Fx.ThiefArt.STARS:
		var star := Fx.ThiefArt.new(skill,[])
		star.source=s
		star.impact(from,2.0)
	if kind == "arrow" and skill in Fx.RangerArt.SHOTS:
		s._trace = Fx.RangerArt.new(skill,[])
		s._trace.arrow=s
		s._trace.rotation.y=angle
		s._trace.impact(from,Fx.RangerArt.LIFE[skill])

func _physics_process(delta: float) -> void:
	if _down >= 0: return _burn(delta)
	if _airtime>0: _arc_step(delta)
	if _kind == "star": _model.rotation.y += delta * 26
	if _spin: _model.rotation.z += delta * 8
	if _kind != "star": _model.rotation.x = -atan2(v.y, Vector2(v.x, v.z).length())
	var ground := Vector2(v.x, v.z).length()
	var n := maxi(1, ceili((v.length() if _airtime>0 else ground) * delta / 0.4))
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
		var stop: bool = left <= 0 or position.y < gy + 0.1 or not Game.world.ray(was, position).is_empty()
		if stop and back:
			back = false
			position = was
			var home := Game.player.global_position + Vector3.UP * 0.9 if not ghost else position - v.normalized() * _full
			v = (home - position).normalized() * v.length()
			left = position.distance_to(home)
			_hit.clear()
			return
		if stop and fuse > 0:
			position = Vector3(was.x, maxf(was.y, Game.world.floor_at(was) + 0.3), was.z)
			_down = 0.0
			return
		if stop: return _end()
		if foe > 0:
			var p := Game.player
			if p and Combat.flat_dist(p.global_position, position) < 0.55 and absf(p.global_position.y + 0.8 - position.y) < 1.1 and p.dead <= 0 and p.act.get("type") != "roll":
				p.hurt(foe, position - v, level, elem)
				return _end()
			for a in Net.allies.values(): if a.here and a.dead <= 0 and not a.act and Combat.flat_dist(a.global_position, position) < 0.55 and absf(a.global_position.y + 0.8 - position.y) < 1.1: return _end()
			continue
		if _airtime>0 and _flight<_airtime*.5: continue
		if not ghost: Game.world.brush.cut(position, 0.3)
		if fuse > 0: continue # a bomb on a timer lands first, whoever is in the way
		for m: Mob in Game.mobs:
			var q := m.global_position
			if not m.hittable() or _hit.has(m) or Combat.flat_dist(q, position) > 0.6 * m.girth() + 0.15 * fat or position.y < q.y - 0.3 or position.y > q.y + 1.9 * maxf(1.0, m.girth()): continue
			_hit.append(m)
			if splash > 0: return _end()
			if not ghost: Combat.strike(m, opt, position - v)
			pierce -= 1
			if pierce < 0: return _end()
	_tt -= delta
	if _tt <= 0 and _style!="spine":
		_tt = 0.03
		Game.fx.burst(position, [trail], 1, {"speed": 0.3, "up": 0.3, "size": 0.12 * fat, "life": 0.25, "grav": 0.0, "spread": 0.05})

## A bomb on the ground, about to go off.
func _burn(delta: float) -> void:
	_down += delta
	position.y = maxf(Game.world.floor_at(position + Vector3.UP * 0.3) + 0.3, position.y - delta * 9)
	_model.scale = Vector3.ONE * fat * (1.0 + 0.16 * absf(sin(_down * _down * 9 + _down * 7)))
	_tt -= delta
	if _tt <= 0:
		_tt = 0.06
		Net.speak("", position, func(): Game.fx.burst(position + Vector3.UP * 0.35, ["#fff2b0", "#ff8a2e"], 2, {"speed": 1.2, "up": 2.4, "size": 0.09, "life": 0.25}))
	if _down >= fuse: _end()

func _end() -> void:
	if is_instance_valid(_trace):
		_trace.finish(global_position)
		if _trace.kind in ["explosive_bolt","pinning_shot"]:
			var tag := "detonate" if _trace.kind=="explosive_bolt" else "snare"
			var art := Fx.RangerArt.new(tag,[])
			art.impact(Vector3(position.x,Game.world.floor_at(position),position.z),Fx.RangerArt.LIFE[tag])
	if bugs > 0:
		if not ghost: Weave.cast("bug", position, rotation.y, ["#b9f27c", "#3b3f4a"], opt.merged({"mult": bugs, "knock": 4.0}, true), {"life": 7.0})
		queue_free()
		return set_physics_process(false)
	if napalm > 0 and not ghost:
		opt = opt.merged({"mult": napalm * 0.85, "element": "fire"}, true)
		Weave.cast("pool", position, rotation.y, ["#ff5a1a", "#ffb03a", "#ff8a2e"], opt.merged({"mult": napalm * 0.18, "knock": 0.0, "light": true, "once": "napalm"}, true), {"big": 0.75, "life": 5.0, "mage": 1})
	if _kind in ["ball","fire"] and opt.get("skill",_style)==Fx.StarterArt.PROJECTILES[_kind]:
		Game.fx.starter("shell" if _kind=="ball" else "fireball",Vector3(position.x,Game.world.floor_at(position),position.z),rotation.y,false)
	if _kind == "fire": Game.fx.eruption(Vector3(position.x,Game.world.floor_at(position),position.z), _kind, maxf(1.2,splash))
	elif _kind in ["bolt","spark"]:
		Game.fx.eruption(position, _style if MAGIC.has(_style) else _kind, .85*fat)
	if splash > 0: Combat.blast(Vector3(position.x, Game.world.floor_at(position), position.z), splash, opt, trail, ghost)
	else: Game.fx.burst(position, [trail], 5, {"speed": 2.0, "up": 2.0})
	queue_free()
	set_physics_process(false)

# Visual variants keep the original projectile type, stats and collision.
const MAGIC := {"blaze_mage":"#ff7438","blitz_mage":"#6ddfff","cleric":"#ffda62"}
static var _models := {}
static func model(kind: String, style := "") -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var key := kind + "/" + style if MAGIC.has(style) and kind in ["spark","bolt","holy"] else kind
	if _models.has(key):
		m.mesh = _models[key]
		return m
	var b := Shapes.Batch.new()
	if key != kind:
		var ink := Color(MAGIC[style])
		var r := .12 if kind == "spark" else .17
		b.add("core",Shapes.blob(r,1,0))
		match style:
			"blaze_mage":
				for i in 6:
					var a := i*TAU/6
					b.add("edge",Shapes.cyl(r*.56,0,r*(2.6+i%3),5),cos(a)*r*.77,sin(a)*r*.77,.04,0,-PI/2)
			"blitz_mage":
				for i in 4:
					var a := i*TAU/4
					b.add("edge",Shapes.cyl(.062,0,.52,4),cos(a)*.12,sin(a)*.12,-.31,0,PI/2)
				b.add("core",Shapes.cyl(.12,0,.4,4),0,0,.02,0,PI/2)
			"cleric":
				for i in 12:
					var a := i*TAU/12
					b.add("edge",Shapes.box(.06,.06,.06),cos(a)*.24,sin(a)*.24,0)
				b.add("core",Shapes.box(.66,.04,.04)).add("core",Shapes.box(.04,.66,.04))
		m.mesh = b.mesh({"core":Fx.flat(ink.lightened(.76)),"edge":Fx.flat(ink)})
	elif kind == "needle":
		b.add("bone", Shapes.cyl(0.045, 0, 0.6, 4), 0, 0, -0.3, 0, PI / 2)
	elif kind in ["arrow", "knife"]:
		var arrow := kind == "arrow"
		var length := 0.86 if arrow else 0.52
		b.add("darkwood", Shapes.box(0.054, 0.054, length), 0, -0.027)
		b.add("metal", Shapes.cyl(0.095, 0, 0.22 if arrow else 0.41, 4), 0, 0, 0.27 if arrow else -0.06, 0, PI / 2)
		if arrow:
			for s in [-1, 1]:
				b.add("bone", Shapes.box(0.07, 0.032, 0.22), s * 0.049, -0.016, -0.32, -s * 0.24)
		else: b.add("gold", Shapes.box(0.29, 0.065, 0.06), 0, -0.033, -0.068)
	elif kind == "bullet":
		b.add("gold", Shapes.cyl(0.056, 0.025, 0.36, 6), 0, 0, -0.18, 0, PI / 2)
	elif kind == "star":
		for i in 4: b.add("metal", Shapes.cyl(0.075, 0, 0.26, 3), 0, 0, 0, i * PI / 2, PI / 2)
		b.add("slate", Shapes.box(0.12, 0.05, 0.12), 0, -0.025)
	elif kind == "gale": # a blade of wind, flat and curved
		for i in 7:
			var a := (i - 3) * 0.34
			b.add("core" if i % 2 else "flame", Shapes.cyl(0.02, 0.1 - absf(i - 3) * 0.022, 0.5, 3), sin(a) * 0.85, 0, cos(a) * 0.55 - 0.55, a, PI / 2)
		m.mesh = b.mesh({"core": Fx.flat(Color.WHITE), "flame": Fx.flat(Color("#a8f0d8"))})
	elif kind in ["gust", "tide"]:
		var c := Color(LOOKS[kind][1])
		b.add("core", Shapes.cyl(0.05, 0.05, 1.1, 5), 0, 0, -0.6, 0, PI / 2).add("flame", Shapes.cyl(0.19, 0, 0.5, 4), 0, 0, 0.4, 0, PI / 2)
		for i in 3: b.add("flame", Shapes.cyl(0.14, 0.02, 0.3, 4), 0, 0, -0.55 + i * 0.2, i * 2.0, -PI / 2)
		m.mesh = b.mesh({"core": Fx.flat(c.lightened(0.6)), "flame": Fx.flat(c)})
	elif kind == "stone":
		b.add("rock", Shapes.blob(0.36, 0.9, 0)).add("moss", Shapes.blob(0.2, 0.8, 0), 0.18, 0.16)
	elif kind == "lance":
		b.add("core", Shapes.cyl(0.09, 0, 0.75, 5), 0, 0, 0.1, 0, PI / 2).add("flame", Shapes.cyl(0.09, 0.02, 0.4, 5), 0, 0, 0.1, 0, -PI / 2)
		m.mesh = b.mesh({"core": Fx.flat(Color("#c8f8ff")), "flame": Fx.flat(Color("#5fc8f0"))})
	elif kind in ["cluster", "bomb"]:
		var r := 0.19 if kind == "cluster" else 0.27
		b.add("slate", Shapes.blob(r)).add("darkwood", Shapes.cyl(0.04, 0.03, 0.16, 5), 0, r * 0.8)
		b.add("fuse", Shapes.blob(0.06, 1.0, 0), 0, r * 0.8 + 0.18)
		m.mesh = b.mesh({"fuse": Fx.flat(Color("#ffb03a"))})
	elif kind == "ball":
		b.add("slate", Shapes.blob(0.26))
		b.add("ember", Shapes.cyl(0.27, 0.27, 0.05, 8), 0, -0.025)
	else:
		var r: float = LOOKS[kind][0].x * 0.5
		b.add("core", Shapes.blob(r * 0.86, 1, 0), 0, 0, r * 0.45)
		for i in 5:
			var a := TAU * i / 5
			var length := r * (2.4 + 0.5 * sin(i * 4.0))
			b.add("flame", Shapes.cyl(r * 0.44, 0, length, 4), r * cos(a) * 0.65, r * sin(a) * 0.65, 0, 0, -PI / 2)
		var tint := Color(LOOKS[kind][1])
		m.mesh = b.mesh({"core": Fx.flat(tint.lightened(0.65)), "flame": Fx.flat(tint)})
	if not m.mesh: m.mesh = b.mesh()
	_models[key] = m.mesh
	return m
