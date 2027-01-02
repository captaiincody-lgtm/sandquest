extends VBoxContainer
## A paused-world study of a single creature. The pause between cycles is
## for reading the poses, independent of the random cooldown in combat.
var pic: PaperDoll
var spec: Dictionary
var move := "attack"
var slow := false
var elapsed := 0.0
var lead := 0.0
var strike := 0.0
var rest := Mob.RECOVERY
var phase: Label
var track := Control.new()
var cursor := ColorRect.new()
var segments: Array[ColorRect] = []
var rate: Button
const COLORS := [Kit.HOT, Kit.BAD, Kit.JADE]

func _init(id: String) -> void:
	name = "BeastStudy"
	spec = Monsters.ALL[id]
	pic = PaperDoll.beast(id, 1, 224)
	add_theme_constant_override("separation", 5)
	var left := Kit.button("<", turn.bind(-1))
	var right := Kit.button(">", turn.bind(1))
	left.tooltip_text = "Turn left"
	right.tooltip_text = "Turn right"
	rate = Kit.button("1x", toggle_rate)
	rate.custom_minimum_size.x = 58
	phase = Kit.label("", 20)
	phase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var actions := ["idle", "move", "attack"]
	if spec.has("boss"):
		actions = ["idle", "move"]
		for m in spec.boss.near + spec.boss.far: if not actions.has(m): actions.append(m)
	if actions.size() < 3: actions.append("attack")
	var group := ButtonGroup.new()
	var buttons := []
	for action in actions:
		var b := Kit.button(action.capitalize(), select.bind(action))
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = action == actions[2]
		b.add_theme_font_size_override("font_size", 18)
		for state in ["normal", "hover", "pressed", "hover_pressed"]:
			var active: bool = state.ends_with("pressed")
			b.add_theme_stylebox_override(state, Kit.box(Kit.HOT if active else Kit.BG3, Kit.JADE if state.begins_with("hover") else Kit.LINE, 2, 6, 6))
			b.add_theme_color_override("font_" + state + "_color", Kit.DARK if active else Kit.INK)
		buttons.append(Kit.grow(b))
	var stage := Kit.panel(pic, Kit.frame(Kit.DARK, Kit.BRASS, 4, 4))
	add_child(stage)
	var wide := buttons.size() if buttons.size() < 10 else ceili(buttons.size() / 2.0)
	for i in range(0, buttons.size(), wide): add_child(Kit.row(buttons.slice(i, i + wide), 4))
	add_child(Kit.row([left, Kit.grow(phase), rate, right], 5))
	track.custom_minimum_size.y = 10
	add_child(track)
	for color in COLORS:
		var strip := ColorRect.new()
		strip.color = color
		strip.anchor_bottom = 1
		track.add_child(strip)
		segments.append(strip)
	cursor.color = Kit.INK
	cursor.size = Vector2(4, 16)
	track.add_child(cursor)
	select(actions[2])

func turn(step: int) -> void:
	pic.row = posmod(pic.row + step, 8)

func toggle_rate() -> void:
	slow = not slow
	rate.text = "0.5x" if slow else "1x"

func select(action: String) -> void:
	move = action
	elapsed = 0.0
	lead = Mob.windup_seconds(spec, move)
	strike = Mob.strike_seconds(spec, move)
	rest = Mob.recovery_seconds(spec)
	var total := lead + strike + rest
	var stops := [0.0, lead / total, (lead + strike) / total, 1.0]
	for i in 3:
		segments[i].anchor_right = stops[i + 1]
		segments[i].anchor_left = stops[i]
	track.modulate.a = 0.0 if move in ["idle", "move"] else 1.0
	advance(0.0)

func _process(delta: float) -> void:
	if is_visible_in_tree(): advance(delta)

func advance(delta: float) -> void:
	elapsed += delta * (0.5 if slow else 1.0)
	if move in ["idle", "move"]:
		pic.anim = move
		var data: Array = Doll.MOB_ANIMS[move]
		pic.frame_override = int(elapsed * data[3]) % int(data[2])
		phase.text = "Idle" if move == "idle" else spec.move.capitalize()
		phase.modulate = Kit.INK
		return
	var total := lead + strike + rest
	elapsed = fmod(elapsed, total + 0.65)
	cursor.position = Vector2(roundf(minf(elapsed / total, 1.0) * (track.size.x - 4)), -3)
	pic.anim = "attack"
	if elapsed < lead:
		phase.text = "Windup  %.2fs" % lead
		phase.modulate = COLORS[0]
		pic.frame_override = mini(3, int(4 * elapsed / lead))
	elif elapsed < lead + strike:
		phase.text = "Release" if spec.has("shoots") else "Strike"
		phase.modulate = COLORS[1]
		pic.frame_override = 4 if elapsed < lead + strike * 0.5 else 5
	elif elapsed < total:
		phase.text = "Recovery"
		phase.modulate = COLORS[2]
		pic.frame_override = 6 + clampi(int(3 * (elapsed - lead - strike) / rest), 0, 2)
	else:
		phase.text = "Ready"
		phase.modulate = Kit.INK
		pic.anim = "idle"
		pic.frame_override = int((elapsed - total) * 6)

func field_note() -> String:
	if spec.has("boss") and spec.boss.has("note"): return spec.boss.note
	if spec.has("boss") and spec.boss.has("drink"):
		return "At half health he stops to drink. Hit him while he does. After that he is twice the size, twice the damage and half again as fast."
	if spec.has("boss") and spec.boss.has("storm"):
		return "The red circle is where it will land. At half health it calls a sandstorm, so stay close enough to see it."
	if spec.has("boss") and spec.boss.has("helpers"):
		return "Red ground is where it will hit. Cleave is a cone, Rush is a lane, and Moonfall chases your feet, so keep moving. When it Howls, run in close: the ring only hurts at a distance. Two wolves join at 70% and 35%."
	if spec.has("burrow"):
		return "Leave the ring before the gold bar ends. It stays above ground through the long green section, and that is your chance."
	if spec.has("burst"):
		return "Needles fly in every direction on the red. Roll through them, or stay more than %d meters back." % int(spec.burst.range)
	if spec.has("fly"):
		return "Roll sideways as it folds its wings. It is slow to climb again after a dive."
	if spec.has("boss"):
		return "Jump the slam or leave the circle. Below 33% HP, the Chieftain cuts every windup by a quarter."
	if spec.has("shoots") and spec.shoots.has("hex"):
		return "It alternates fire with a blast under your feet. Keep moving and it misses both."
	if spec.has("evade"):
		return "It flips clear of %d%% of hits, then needs a moment. Strike again straight after a dodge." % roundi(spec.evade * 100)
	if spec.has("shoots"):
		return "Red marks the arrow leaving the bow. Keep moving during recovery until the shot passes."
	if spec.has("guard"):
		return "The raised shield blocks %d%% of light frontal damage. Strike during recovery while the guard is down." % roundi(spec.guard * 100)
	if spec.has("lunge"):
		return "Roll sideways as the gold bar ends. The lunge carries forward through the red section."
	if spec.has("pack"):
		return "Watch for nearby allies. A heavy hit during the gold windup can interrupt the attack."
	return "Step aside just before the gold bar ends. Move back in during the green recovery."
