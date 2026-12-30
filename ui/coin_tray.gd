extends Control
## Exact change up to ten coins. Larger receipts show a sample with every
## denomination represented. The money lines always use the full amount.
const LIMIT := 10
const PILE := [
	Vector2(0, 0), Vector2(-23, -3), Vector2(24, 1), Vector2(-10, -18),
	Vector2(47, -3), Vector2(-45, 2), Vector2(12, -15), Vector2(-32, -13),
	Vector2(32, -10), Vector2(2, -32)
]
var elapsed := 0.0
var landings: Array[Vector2] = []
var drift: Array[float] = []

static func denominations(amount: int) -> Array[int]:
	var result: Array[int] = []
	if amount <= 0: return result
	var tiers := Coins.split(amount)
	var total := 0
	var shown := {}
	for pair in tiers:
		total += pair[1]
		shown[pair[0]] = 1
		result.append(pair[0])
	# Fill remaining places by largest shortfall from proportional share.
	while result.size() < mini(total, LIMIT):
		var best := -1
		var deficit := -INF
		for pair in tiers:
			if shown[pair[0]] >= pair[1]: continue
			var gap: float = float(pair[1]) / total * LIMIT - shown[pair[0]]
			if gap > deficit:
				best = pair[0]
				deficit = gap
		shown[best] += 1
		result.append(best)
	return result

func _init(amount: int) -> void:
	name = "CoinTray"
	custom_minimum_size = Vector2(264, 116)
	size_flags_horizontal = SIZE_SHRINK_CENTER
	mouse_filter = MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = amount
	var tiers := denominations(amount)
	var mirror := 1 if rng.randf() < 0.5 else -1
	var center := 0.0
	for i in tiers.size():
		var coin := Kit.icon("coin_%d" % tiers[i], 26)
		coin.size = coin.custom_minimum_size
		add_child(coin)
		var target: Vector2 = PILE[i]
		target.x = target.x * mirror + rng.randi_range(-3, 3)
		target.y += rng.randi_range(-2, 2)
		center += target.x
		landings.append(target)
		drift.append(rng.randf_range(-24, 24))
	for i in landings.size():
		landings[i] += Vector2(119 - center / landings.size(), 85)
	sample(0.0)

func _process(delta: float) -> void:
	elapsed += delta
	sample(elapsed)
	if elapsed > 1.25: set_process(false)

func sample(t: float) -> void:
	for i in get_child_count():
		var coin: Control = get_child(i)
		var age := t - i * 0.055
		coin.visible = age >= 0
		if not coin.visible: continue
		var end := landings[i]
		var fall := minf(age / 0.32, 1.0)
		var bounce := clampf((age - 0.32) / 0.2, 0, 1)
		var settle := clampf((age - 0.52) / 0.12, 0, 1)
		var rise := (end.y-2) * (1-fall*fall) + 48*bounce*(1-bounce) + 12*settle*(1-settle)
		var dx := drift[i] * (1.0 - 0.65*fall - 0.28*bounce - 0.07*settle)
		coin.position = (end + Vector2(dx, -rise)).round()
