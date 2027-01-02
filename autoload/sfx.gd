extends Node
## Wire events retain their existing names so party sound packets stay compatible.
const FOLEY := {"click":"tick","coin":"loot","pickup":"pack","equip":"cloth",
	"drink":"flask","land":"landsoft","upgrade":"anvil","chop":"axe","mine":"pickstone",
	"dig":"shovel","pick":"cutleaf","gather":"cutleaf","arrow":"bowshot"}
const MIX := {"click":-8.0,"coin":-4.0,"land":-5.0,"pickup":-3.0,"equip":-4.0,
	"cannon":-3.0,"blade":-2.0,"punch":-3.0,"bless":-3.0,"earthcast":-3.0}

var _pool: Array[AudioStreamPlayer] = []
var _cache := {}
var _music := AudioStreamPlayer.new()
var _outgoing := AudioStreamPlayer.new()
var _cue := ""
var _poll := 0.0
var _change: Tween
var _town := false
var _recent := {}
const SCORES := ["hearth","village","sunscar","ruins","caves","battle"]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in ["Music", "Sfx"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	for i in 24:
		var p := AudioStreamPlayer.new()
		p.bus = "Sfx"
		add_child(p)
		_pool.append(p)
	_music.bus = "Music"
	add_child(_music)
	_outgoing.bus="Music"
	add_child(_outgoing)
	_transition("hearth")
	Settings.changed.connect(func(_k): _volumes())
	_volumes()

# Stay in town music for a few metres beyond the boundary to prevent flutter.
func _location() -> String:
	if not Game.playing or not is_instance_valid(Game.player): return "hearth"
	var pos := Game.player.global_position
	for m in Game.mobs:
		if is_instance_valid(m) and m.def.has("boss") and m.fighting() and m.global_position.distance_squared_to(pos)<1600:
			return "battle"
	if WorldMap.in_dungeon(): return "ruins" if WorldMap.id=="tomb" else "caves"
	var town := WorldMap.TOWN
	_town=Vector2(pos.x-town.x,pos.z-town.z).length()<town.r+(4 if _town else 0)
	if _town: return "village"
	return "sunscar" if WorldMap.id=="sunscar" else "hearth"

func _process(delta: float) -> void:
	_poll-=delta
	if _poll>0: return
	_poll=.45
	var next := _location()
	if next!=_cue: _transition(next)

func _transition(next: String) -> void:
	var song := load("res://assets/audio/"+next+".ogg") as AudioStreamOggVorbis
	if not song: return
	if _change: _change.kill()
	var old := _music
	_music=_outgoing
	_outgoing=old
	_music.stop()
	song.loop=true
	_music.stream=song
	_music.volume_db=-42 if _cue else 0
	_music.play()
	_cue=next
	_change=create_tween().set_parallel()
	_change.tween_property(_music,"volume_db",0.0,1.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_change.tween_property(_outgoing,"volume_db",-50.0,1.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_change.chain().tween_callback(_outgoing.stop)

func _volumes() -> void:
	for q in [["Music", "music", 0.6], ["Sfx", "sfx", 1.2]]:
		var i := AudioServer.get_bus_index(q[0])
		var v: float = pow(Settings.at(q[1]) / 100.0, 1.5) * q[2]
		AudioServer.set_bus_mute(i, v <= 0.0)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))

func play(n: String, quieter := 0.0, pitch := 1.0) -> void:
	# Coalesce simultaneous pellets and overlapping area hits before allocating voices.
	var now := Time.get_ticks_msec()
	if now-_recent.get(n,-500)<(95 if n in ["blade","cannon","earthcast","punch","cinder"] else 32): return
	_recent[n]=now
	if not n in Net.PRIVATE: Net.tell("sound", [n])
	if not _cache.has(n):
		var f := "res://assets/audio/%s.wav" % FOLEY.get(n,n)
		_cache[n] = load(f) if ResourceLoader.exists(f) else null
	if _cache[n] == null: return
	for p in _pool:
		if not p.playing:
			p.stream = _cache[n]
			p.volume_db = quieter + float(MIX.get(n,0.0))
			p.pitch_scale = randf_range(0.96, 1.04) * pitch
			p.play()
			return
