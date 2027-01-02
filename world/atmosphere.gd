extends MultiMeshInstance3D
## Cosmetic weather in a wrapping patch around the player. Seeds live in
## world space so walking or turning the camera never drags the particles.
const SPAN := 26.0
const DRIFT := 100
const DROPS := 300
const LEAVES := [Color("#f1ad46"), Color("#b3cb58"), Color("#f27739"), Color("#ffdc76")]
const BLOSSOM := [Color("#ffb0d0"), Color("#8fd45c"), Color("#ffe0ec"), Color("#4fa86a")]
var _seeds := PackedVector3Array()
var _count := 0
var _elapsed := 0.0

func _ready() -> void:
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material_override = Fx.flat(Color.WHITE, true)
	custom_aabb = AABB(Vector3(-190,-90,-190),Vector3(380,200,380))
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = BoxMesh.new()
	multimesh.instance_count = DRIFT + DROPS
	multimesh.visible_instance_count = 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 71041
	for i in multimesh.instance_count:
		_seeds.append(Vector3(rng.randf()*SPAN,rng.randf(),rng.randf()*SPAN))

# Short fronts, with a slow change of light on both sides of the shower.
static func rain_at(seconds: float) -> float:
	var phase := fposmod(seconds, 240.0)
	return smoothstep(134,146,phase) * (1.0-smoothstep(178,194,phase))

func _process(delta: float) -> void:
	if not Game.playing or not Game.player:
		if Game.world and Game.world.mood.rain > 0:
			Game.world.mood.rain = 0.0
			Game.world.mood.refresh()
		multimesh.visible_instance_count = 0
		return
	_elapsed += delta
	if _elapsed < 1.0/30: return
	_elapsed = fmod(_elapsed,1.0/30)
	var mood := Game.world.mood
	var wet := rain_at(Game.time) if WorldMap.id == "hearthlands" else 0.0
	if not is_equal_approx(wet,mood.rain):
		mood.rain = wet
		mood.refresh()
	sample(Game.player.global_position,Game.time,wet,mood.storm,mood.dive)

func _put(at: Vector3, extent: Vector3, c: Color, roll := 0.0) -> void:
	var axes := Basis(Vector3.BACK,roll).scaled_local(extent)
	multimesh.set_instance_transform(_count,Transform3D(axes,at))
	multimesh.set_instance_color(_count,c)
	_count += 1

func sample(center: Vector3, t: float, rain: float, storm: float, dive: float) -> void:
	_count = 0
	multimesh.visible_instance_count = 0
	if WorldMap.roofed(center.x,center.z): return
	var desert := WorldMap.id in ["sunscar", "tomb"]
	var jade := WorldMap.id == "jadewood"
	var low: bool = Settings.at("foliage") == 0
	var density := .5 if low else 1.0
	var wet := 0.0 if desert or dive > .05 else rain
	var end := DRIFT+roundi(DROPS*wet*density)
	for i in end:
		var s := _seeds[i]
		var drop := i >= DRIFT
		if not drop and i >= DRIFT*density: continue
		var x := s.x
		var z := s.z
		var phase := t+s.y*TAU
		if drop:
			x += t*2.2
		elif desert and dive < .5:
			x += t*(2.2+s.y*2.0)
			z += t*.7
		else:
			x += t*.48 + sin(phase)*.52
			z += sin(phase*.71)*.57
		x = center.x + wrapf(x-center.x,-SPAN*.5,SPAN*.5)
		z = center.z + wrapf(z-center.z,-SPAN*.5,SPAN*.5)
		var edge := 1.0-smoothstep(9.0,13.0,Vector2(x-center.x,z-center.z).length())
		if edge < .05 or WorldMap.roofed(x,z): continue
		var floor_y := WorldMap.height(x,z)
		var water := floor_y < WorldMap.WATER
		var at := Vector3(x,maxf(floor_y,WorldMap.WATER),z)
		if dive > .05:
			if not water: continue
			var depth := WorldMap.WATER-floor_y
			at.y = floor_y + fposmod(s.y*depth+t*.72,depth)
			var bubble := .065*edge*dive*(.6+s.y)
			_put(at,Vector3.ONE*bubble,Color("#a1e9ef"))
		elif drop:
			# Land at the local surface, including the waterline.
			var y := fposmod(s.y*10.0-t*13.0,10.0)
			if y < .65:
				_put(at+Vector3.UP*.055,Vector3(.24,.035,.07)*edge,Color("#c7e6ed"))
			else:
				at.y += y
				_put(at,Vector3(.028,.42,.028)*edge,Color("#96bbd1"),.17)
		elif water:
			at.y += .065
			var flash := maxf(0.0,sin(phase*3.2))*(1.0-rain)*(1.0-storm)
			if flash > .3: _put(at,Vector3(.32,.032,.065)*edge*flash,Color("#fff3b9"))
		elif desert:
			var gust := maxf(0.0,sin(t*1.6+s.z*.6))*(1.0-storm)*edge
			if gust < .12: continue
			at.y += .08+.23*s.y+.05*sin(phase*3)
			_put(at,Vector3(.58,.042,.055)*gust,Color("#ffe1a1"))
		else:
			var tile := WorldMap.tile_at(x,z)
			if tile in ["forest","deepwood","jadegrass","jademoss","flagstone"] and i%3 != 0:
				var fall := fposmod(s.y*6.0-t*.82,6.0)
				at.y += fall
				var size := edge*smoothstep(0,.55,fall)*(1.0-smoothstep(5.4,6.0,fall))
				_put(at,Vector3(.19,.045+.075*absf(sin(phase*3)),.1)*maxf(.001,size),(BLOSSOM if jade else LEAVES)[i%4],sin(phase*2.7)*1.2)
			elif tile in ["meadow","deepwood","forest","moss","jadegrass","jademoss"]:
				at.y += .75+.55*sin(phase*1.45)+s.y*.45
				var glow := edge*(.62+.38*sin(phase*3))*(1.0-rain)
				if glow > .25: _put(at,Vector3.ONE*(.12 if jade else .092)*glow,Color("#b8ffb0") if jade and i%2 else Color("#fff391"))
	multimesh.visible_instance_count = _count
