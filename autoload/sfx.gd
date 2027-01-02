extends Node
## Plays assets/audio/<name>.wav. Swap a file to change a sound.
var _pool: Array[AudioStreamPlayer] = []
var _cache := {}
var _music := AudioStreamPlayer.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in ["Music", "Sfx"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	for i in 16:
		var p := AudioStreamPlayer.new()
		p.bus = "Sfx"
		add_child(p)
		_pool.append(p)
	_music.bus = "Music"
	add_child(_music)
	var song: AudioStreamOggVorbis = load("res://assets/audio/music.ogg")
	song.loop = true
	_music.stream = song
	_music.play()
	Settings.changed.connect(func(_k): _volumes())
	_volumes()

func _volumes() -> void:
	for q in [["Music", "music", 0.6], ["Sfx", "sfx", 1.2]]:
		var i := AudioServer.get_bus_index(q[0])
		var v: float = pow(Settings.at(q[1]) / 100.0, 1.5) * q[2]
		AudioServer.set_bus_mute(i, v <= 0.0)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))

func play(n: String, quieter := 0.0, pitch := 1.0) -> void:
	if not n in Net.PRIVATE: Net.tell("sound", [n])
	if not _cache.has(n):
		var f := "res://assets/audio/%s.wav" % n
		_cache[n] = load(f) if ResourceLoader.exists(f) else null
	if _cache[n] == null: return
	for p in _pool:
		if not p.playing:
			p.stream = _cache[n]
			p.volume_db = quieter
			p.pitch_scale = randf_range(0.96, 1.04) * pitch
			p.play()
			return
