extends Control
## A decorative pile for the receipt. Exact denominations are listed below.
var elapsed := 0.0

func _init(amount: int) -> void:
	name = "CoinTray"
	custom_minimum_size = Vector2(264, 116)
	size_flags_horizontal = SIZE_SHRINK_CENTER
	mouse_filter = MOUSE_FILTER_IGNORE
	var tiers := Coins.split(amount)
	for i in 13:
		var coin := Kit.icon("coin_%d" % tiers[i % tiers.size()][0], 26)
		coin.size = coin.custom_minimum_size
		add_child(coin)
	sample(0.0)

func _process(delta: float) -> void:
	elapsed += delta
	sample(elapsed)
	if elapsed > 1.2: set_process(false)

func sample(t: float) -> void:
	for i in get_child_count():
		var coin: Control = get_child(i)
		var age := t - i * 0.04
		coin.visible = age >= 0
		if not coin.visible: continue
		var lane := (i*3) % 5 - 2
		var drop := minf(age / 0.34, 1.0)
		var bounce := clampf((age - 0.34) / 0.24, 0, 1)
		var rise := 56 * (1 - drop*drop) + 10 * sin(PI*bounce)
		coin.position = Vector2(119 + lane * 27 * drop, 86 - 12 * floori(i/5.0) - rise).round()
