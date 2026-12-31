class_name Advancement extends RefCounted
## The Class Advancement Quest: the offer, the three classes to choose from, and a last question before it's final.
var menu: Menu
var step := "offer"       ## offer, choose or sure
var pick := ""

func _init(m: Menu) -> void: menu = m

func page() -> Control:
	var mine := Jobs.of(Game.p.cls)
	if pick not in mine: pick = mine[0]
	return _offer() if step == "offer" else _choose()

func _offer() -> Control:
	var c: Dictionary = Classes.ALL[Game.p.cls]
	var hero := PaperDoll.hero(Game.p, 168)
	hero.anim = "idle"
	hero.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var paths := Kit.row(Jobs.of(Game.p.cls).map(func(k): return Kit.row([Kit.icon(Jobs.ALL[k].gift[0], 34), Kit.title(Jobs.ALL[k].name, 21, Color(Jobs.ALL[k].color).lightened(0.2))], 6)), 34)
	paths.alignment = BoxContainer.ALIGNMENT_CENTER
	var go := Kit.primary("Accept the quest", menu.act(func():
		step = "choose"
		Sfx.play("rare")))
	go.name = "AcceptQuest"
	var buttons := Kit.row([Kit.button("Not yet", menu.close), go], 14)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	var words := [menu._middle(Kit.title("Class Advancement Quest", 32, Kit.HOT)), hero,
		menu._middle(Kit.label("You have learned everything a %s can teach you." % c.name, 24)),
		menu._middle(Kit.label("Three paths lead on from here, and each has its own weapon, its own skills and its own way of staying alive. You can walk one of them.", 21, Kit.DIM, true)),
		paths, Kit.gap(), buttons, menu._middle(Kit.label("You can come back to this with J, or from the Skills page.", 18, Kit.DIM))]
	words[5].custom_minimum_size.y = 8
	var body := Kit.col(words, 16)
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	return Kit.panel(body, Kit.frame(Kit.BG2, Kit.BRASS, 40, 24))

func _choose() -> Control:
	var q: Dictionary = Jobs.ALL[pick]
	var cards := []
	for k in Jobs.of(Game.p.cls):
		var j: Dictionary = Jobs.ALL[k]
		var on: bool = k == pick
		var card := Tile.make(Kit.row([Kit.icon(j.gift[0], 48), Kit.grow(Kit.col([Kit.title(j.name, 23, Color(j.color).lightened(0.2) if on else Kit.INK), Kit.label(j.weaponText, 17, Kit.DIM, true)], 0))], 10), menu.act(func():
			pick = k
			step = "choose"
			Sfx.play("click")), on, Kit.BG3 if on else Kit.BG2, Color(j.color) if on else Color.TRANSPARENT, 10)
		card.name = "Path_" + k
		cards.append(Kit.grow(card))
	var skills := []
	for id in q.skills:
		var s: Dictionary = Classes.SKILLS[id]
		skills.append(Kit.row([Kit.icon(id, 34), Kit.grow(Kit.col([Kit.label(s.name + ("" if s.type == "active" else "   passive"), 19, Kit.INK if s.type == "active" else Kit.DIM), Kit.label(s.desc, 16, Kit.DIM, true)], -3))], 9))
	var gives := []
	for k in q.mods: gives.append(Stats.line(k, q.mods[k]))
	var about := Kit.col([Kit.title(q.name, 29, Color(q.color).lightened(0.2)), Kit.label(q.blurb, 20, Kit.INK, true)] + q.play.map(func(t): return Kit.label("•  " + t, 18, Kit.JADE, true)) + [Kit.label(", ".join(gives), 16, Kit.DIM, true)], 4)
	about.custom_minimum_size.x = 430
	var left := Kit.col([clip(pick, q.color), about], 10)
	left.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var middle := Kit.row([left, Kit.grow(Kit.panel(Kit.scroll(Kit.col(skills, 8), "path" + pick), Kit.frame(Kit.BG2, Kit.LINE, 13, 10)))], 14)
	var foot: Control
	if step == "sure":
		var yes := Kit.primary("Become a %s" % q.name, func():
			if Hero.advance(pick):
				step = "offer"
				menu.close())
		yes.name = "ConfirmPath"
		foot = Kit.row([Kit.label("This is for good. Weapons a %s can't use go to your bag." % q.name, 20, Kit.HOT), Kit.gap(), Kit.button("Go back", menu.act(func(): step = "choose")), yes], 10)
	else:
		var choose := Kit.primary("Choose %s" % q.name, menu.act(func():
			step = "sure"
			Sfx.play("click")))
		choose.name = "ChoosePath"
		foot = Kit.row([Kit.label("You get %s and %s to start with." % [Items.ALL[q.gift[0]].name + (" twice" if q.gift.size() > 1 else ""), Classes.SKILLS[q.skills[0]].name], 19, Kit.DIM), Kit.gap(), choose], 10)
	return Kit.col([Kit.row(cards, 10), Kit.grow(middle, true), Kit.panel(foot, Kit.frame(Kit.BG2, Kit.BRASS, 14, 8))], 10)

## A few seconds of a class in a real fight, on a loop. tools/clips.sh films them.
static func clip(who: String, edge: String) -> Control:
	var screen_ := Control.new()
	screen_.custom_minimum_size = Vector2(430, 242)
	screen_.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var file := "res://assets/clips/%s.ogv" % who
	if ResourceLoader.exists(file):
		var v := VideoStreamPlayer.new()
		v.name = "Clip"
		v.stream = load(file)
		v.expand = true
		v.loop = true
		v.volume_db = -80
		v.autoplay = true
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		screen_.add_child(v)
	return Kit.panel(screen_, Kit.frame(Kit.DARK, Color(edge), 5, 5))
