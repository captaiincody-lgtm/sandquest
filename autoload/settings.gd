extends Node
## Player options, saved to user://settings.cfg. Also defines the graphics choices.
signal changed(key: String)
const PATH := "user://settings.cfg"
var values := {"music": 50, "sfx": 70, "pixel": 2, "shadows": true, "view": 110, "foliage": 14000, "fov": 50, "sens": 1.0, "shake": true, "run_toggle": false, "crawl_toggle": true, "fullscreen": false}

func _ready() -> void:
	var f := ConfigFile.new()
	if f.load(PATH) == OK:
		for k in values: values[k] = f.get_value("settings", k, values[k])
	if values.fullscreen: _apply_window()

func at(k: String) -> Variant: return values[k]

func put(k: String, v: Variant) -> void:
	values[k] = v
	var f := ConfigFile.new()
	for q in values: f.set_value("settings", q, values[q])
	f.save(PATH)
	if k == "fullscreen": _apply_window()
	changed.emit(k)

func _apply_window() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if values.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
