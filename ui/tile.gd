class_name Tile extends PanelContainer
## A clickable panel that can hold any layout, unlike Button.
signal pressed
var _normal: StyleBoxFlat
var _hover: StyleBoxFlat
static func make(kid: Control, fn: Callable, on := false, bg := Kit.BG2, border := Color.TRANSPARENT, pad := 7.0) -> Tile:
	var t := Tile.new()
	t._normal = Kit.box(bg, Kit.HOT if on else border, 3, pad + 2, pad)
	t._hover = Kit.box(bg.lightened(0.08), Kit.HOT, 3, pad + 2, pad)
	t.add_theme_stylebox_override("panel", t._normal)
	t.add_child(Kit.ghost(kid))
	t.focus_mode = Control.FOCUS_ALL
	t.pressed.connect(fn)
	t.mouse_entered.connect(t._look.bind(true))
	t.mouse_exited.connect(t._look.bind(false))
	t.focus_entered.connect(t._look.bind(true))
	t.focus_exited.connect(t._look.bind(false))
	return t
func _look(h: bool) -> void: add_theme_stylebox_override("panel", _hover if h else _normal)
func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or e.is_action_pressed("ui_accept"):
		accept_event()
		pressed.emit()
