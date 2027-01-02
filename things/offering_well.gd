class_name OfferingWell extends Thing
## Where you offer bones and coins for Devotion. The stonework belongs to each town. This adds the candles, the bowl of bones and the light in
## the water. Where each one stands is in the map's WELLS: "r" is how far out the rim is and "rim" how high.
var data: Dictionary
var _glow := OmniLight3D.new()
var _flames: Array[MeshInstance3D] = []
var _flare := 0.0

func _init(q: Dictionary) -> void:
	data = q
	reach = q.r + 1.9
	dot = Color("#9fe8ff")
	dot_size = 2

func _ready() -> void:
	var b := Shapes.Batch.new()
	for i in 7: # candles on the ground round the foot of it, melted down to different heights
		var a := i * TAU / 7 + 0.35
		var d: float = data.r + 0.42 + 0.12 * (i % 2)
		var tall := 0.16 + 0.09 * (i * 3 % 4)
		var at := Vector3(cos(a) * d, 0, sin(a) * d)
		at.y = Game.world.h(position.x + at.x, position.z + at.z) - position.y
		b.add("plaster", Shapes.cyl(0.075, 0.09, tall, 7), at.x, at.y, at.z).add("plaster", Shapes.cyl(0.13, 0.15, 0.04, 7), at.x, at.y, at.z)
		var f := MeshInstance3D.new()
		f.mesh = Shapes.Batch.new().add("ember", Shapes.cyl(0.0, 0.05, 0.15, 5), 0, 0, 0).mesh()
		f.position = at + Vector3.UP * (tall + 0.01)
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(f)
		_flames.append(f)
	# the bowl, on a low stone, with what the last visitor left in it
	var c: Vector3 = Vector3(0.66, 0, 0.75) * (data.r + 0.75)
	c.y = Game.world.h(position.x + c.x, position.z + c.z) - position.y
	b.add("rock", Shapes.cyl(0.42, 0.34, 0.42, 8), c.x, c.y - 0.05, c.z).add("copper", Shapes.cyl(0.2, 0.36, 0.16, 10), c.x, c.y + 0.37, c.z)
	for i in 5:
		var a := i * 2.3
		b.add("bone", Shapes.cyl(0.035, 0.035, 0.42, 5), c.x + cos(a) * 0.1, c.y + 0.5 + i * 0.025, c.z + sin(a) * 0.1, a, 1.25)
	b.add("bone", Shapes.blob(0.13, 0.9, 1), c.x, c.y + 0.62, c.z)
	add_child(b.node())
	Game.world.pillar(position.x + c.x, position.z + c.z, 0.38, position.y - 0.5, position.y + c.y + 0.5)
	_glow.light_color = Color("#9fe8ff")
	_glow.omni_range = 5.5
	_glow.position.y = data.rim + 0.7
	add_child(_glow)

func label() -> String: return "Make an offering"
func label_height() -> float: return data.rim + 1.3
func interact() -> void: Game.well_opened.emit()

## Something was given. `n` is how much it was worth.
func thank(n: int) -> void:
	_flare = 1.0
	var at: Vector3 = global_position + Vector3.UP * (data.rim + 0.1)
	Game.fx.burst(at, ["#9fe8ff", "#ffe9a8", "#ffffff"], clampi(14 + n / 20, 14, 70), {"grav": -2.0, "speed": data.r, "up": 4.0, "life": 1.3, "size": 0.16})
	Game.pop(at + Vector3.UP * 1.2, "+%d Devotion" % n, Color("#a9ecc0"), 1.1)
static func nearest() -> OfferingWell:
	for t in Game.things: if t is OfferingWell and Combat.flat_dist(t.global_position, Game.player.global_position) < t.reach + 2: return t
	return null

func _process(delta: float) -> void:
	if not Game.player or Combat.flat_dist(Game.player.global_position, global_position) > 32: return
	_flare = maxf(0.0, _flare - delta * 0.6)
	_glow.light_energy = 0.55 + 0.12 * sin(Game.time * 1.7) + _flare * 2.5
	for i in _flames.size(): _flames[i].scale = Vector3(1, 1 + 0.22 * sin(Game.time * (9.0 + i) + i * 2) + _flare, 1)
	if randf() < delta * (3.0 + _flare * 20):
		var a := randf() * TAU
		Game.fx.burst(global_position + Vector3(cos(a) * data.r * 0.6, data.rim, sin(a) * data.r * 0.6), ["#9fe8ff", "#ffe9a8"], 1, {"grav": -0.7, "speed": 0.2, "up": 0.7, "life": 1.6, "size": 0.09})
