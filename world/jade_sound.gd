extends Node
## Local sound beds follow the listener. Keep combat cues above the ambience.
const BEDS := {
	"canopy": preload("res://assets/audio/jade_canopy.wav"),
	"pond": preload("res://assets/audio/jade_pond.wav"),
	"roots": preload("res://assets/audio/jade_roots.wav"),
	"spring": preload("res://assets/audio/spring.wav"),
	"wind": preload("res://assets/audio/breeze.wav")
}
var layers := {}
var bell := AudioStreamPlayer3D.new()
var wait := 2.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	for id in BEDS:
		var stream: AudioStreamWAV = BEDS[id].duplicate()
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
		var layer := AudioStreamPlayer.new()
		layer.stream = stream
		layer.bus = "Sfx"
		layer.volume_linear = 0
		add_child(layer)
		layers[id] = layer
	bell.stream = preload("res://assets/audio/jade_chime.wav")
	bell.bus = "Sfx"
	bell.volume_db = -12
	bell.unit_size = 10
	bell.max_distance = 34
	add_child(bell)

static func presence(p: Vector2, id: String) -> float:
	var q := WorldMap.region(id)
	return 1.0 - smoothstep(q.r * 0.52, q.r + 11, p.distance_to(Vector2(q.x,q.z)))

static func mix_at(p: Vector2) -> Dictionary:
	var pond := presence(p,"pond")
	var deep := maxf(presence(p,"jianmu"),maxf(presence(p,"weald"),presence(p,"hollow")))
	var wind := maxf(presence(p,"galecrest"),presence(p,"foxfire"))
	var pool := 0.0
	for q in WorldMap.land.SPRINGS:
		pool = maxf(pool,1.0-smoothstep(q[2],q[2]+11.0,p.distance_to(Vector2(q[0],q[1]))))
	return {"canopy": (0.115 + 0.08 * presence(p,"whisper")) * (1.0-0.83*maxf(wind,maxf(pond,deep))),
		"roots": deep*0.18, "pond": pond*0.41, "spring": pool*0.27, "wind": wind*0.4}

func _process(delta: float) -> void:
	if not Game.playing or not is_instance_valid(Game.player) or WorldMap.id != "jadewood": return
	var at := Game.player.global_position
	var gains := mix_at(Vector2(at.x,at.z))
	for id in layers:
		var layer: AudioStreamPlayer = layers[id]
		var gain: float = gains[id]
		if gain > 0.001 and not layer.playing: layer.play(rng.randf()*layer.stream.get_length())
		if layer.playing:
			layer.volume_linear = lerpf(layer.volume_linear,gain,1.0-exp(-delta*2.0))
			if gain < 0.001 and layer.volume_linear < 0.001: layer.stop()
	wait -= delta
	if wait > 0: return
	wait = 0.8
	for point in [Vector2(-84,6),Vector2(66,36),Vector2(10,9.4)]:
		if point.distance_to(Vector2(at.x,at.z)) > 23: continue
		bell.global_position = Vector3(point.x,WorldMap.height(point.x,point.y)+5,point.y)
		bell.pitch_scale = rng.randf_range(0.76,1.08)
		bell.play()
		wait = rng.randf_range(20,39)
		break
