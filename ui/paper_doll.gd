class_name PaperDoll extends Control
## Draws a character or creature in the UI with the same layers as in the world.
var who := {}           ## a character dictionary, or empty when showing a creature
var creature := ""
var anim := "idle"
var row := 0
var still := false
var frame_override := -1 # relative to the current animation
var spin := false
var crop := Rect2(0, 0, 1, 1) ## part of the frame to show
static func hero(p: Dictionary, size_px := 144.0) -> PaperDoll:
	var d := PaperDoll.new()
	d.who = p
	d.custom_minimum_size = Vector2(size_px, size_px)
	return d
static func beast(id: String, facing: int, size_px: float) -> PaperDoll:
	var d := PaperDoll.new()
	d.creature = id
	if Monsters.ALL.get(id, {}).has("layers"): d.material = ink(0.0, Color(Monsters.ALL[id].color))
	d.row = facing
	d.custom_minimum_size = Vector2(size_px, size_px)
	return d
func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	material = ink(0.0)
static var _inks := {}
static func ink(hue: float, stain := Color.TRANSPARENT) -> ShaderMaterial:
	var key := [hue, stain]
	if not _inks.has(key):
		_inks[key] = ShaderMaterial.new()
		_inks[key].shader = preload("res://ui/paper_doll.gdshader")
		_inks[key].set_shader_parameter("hue", hue)
		_inks[key].set_shader_parameter("stain", stain)
	return _inks[key]
func _process(_d: float) -> void: if is_visible_in_tree(): queue_redraw()
func area() -> Rect2:
	var s := minf(size.x, size.y)
	return Rect2((size - Vector2(s, s)) / 2, Vector2(s, s))
func _draw() -> void:
	if creature == "" and who.is_empty(): return
	var now := Time.get_ticks_msec() / 1000.0
	var r := int(now * 1.3) % 8 if spin else row
	var a: Array = (Doll.anims_for(creature) if creature else Doll.PLAYER_ANIMS)[anim]
	var f: int = a[1] + (0 if still else int(now * a[3]) % a[2])
	if frame_override >= 0: f = a[1] + frame_override
	var tex := [[Doll.creature_sheet(creature), 0.0]] if creature else Doll.stack(who, anim, r)
	for q in tex:
		var t: Texture2D = q[0]
		var n := t.get_height() / 8.0
		draw_texture_rect_region(t, area(), Rect2(f * n + crop.position.x * n, r * n + crop.position.y * n, n * crop.size.x, n * crop.size.y), Color(1.0 + q[1], 1, 1) if q[1] else Color.WHITE)
