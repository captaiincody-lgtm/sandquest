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

func _open_path(key: String) -> void:
	pick = key
	step = "choose"
	Sfx.play("click")

func _comparison(key: String) -> Tile:
	var job: Dictionary = Jobs.ALL[key]
	var ink := Color(job.color).lightened(.28)
	var banner := preload("res://ui/path_banner.gd").new(key)
	var rows := []
	for stat in job.mods:
		var value: float = job.mods[stat]
		var amount := ("+" if value >= 0 else "") + Stats.value(stat, value)
		var line := Kit.row([Kit.label(Stats.label(stat),18,Kit.DIM),Kit.gap(),
			Kit.label(amount,19,Kit.JADE if value >= 0 else Kit.BAD)])
		line.name = "Bonus_" + stat
		rows.append(line)
	var kit := Kit.row([Kit.icon(job.skills[0],26), Kit.label(Classes.SKILLS[job.skills[0]].name,19,ink), Kit.gap(), Kit.label("First skill",16,Kit.DIM)])
	var content := Kit.col([banner, menu._middle(Kit.title(job.name,24,ink)),
		menu._middle(Kit.label(job.weaponText,18)),menu._middle(Kit.label(job.blurb,18,Kit.DIM,true)),
		Kit.panel(Kit.col(rows,1),Kit.frame(Kit.DARK,Kit.BG3,11,7)),Kit.grow(Control.new(),true),kit],5)
	var card := Tile.make(content,menu.act(_open_path.bind(key)),false,Kit.BG2,ink.darkened(.24),10)
	card.name = "Review_" + key
	return card

func _offer() -> Control:
	var hero := PaperDoll.hero(Game.p,74)
	hero.anim = "idle"
	hero.crop = Rect2(.24,.14,.52,.52)
	var title := Kit.col([Kit.title("Choose your path",29,Kit.HOT),
		Kit.label("Select a path to see it in combat. You can compare all three before confirming.",19,Kit.DIM)],2)
	var head := Kit.row([hero,title,Kit.gap(),Kit.label("%s   Lv. %d" % [Classes.ALL[Game.p.cls].name,Game.p.level],21,Kit.HOT)],10)
	var cards := Kit.row([],10)
	for key in Jobs.of(Game.p.cls): cards.add_child(Kit.grow(_comparison(key),true))
	var go := Kit.primary("Accept the quest",menu.act(_open_path.bind(pick)))
	go.name = "AcceptQuest"
	var foot := Kit.row([Kit.label("Press J to return later.",19,Kit.DIM),Kit.gap(),Kit.button("Not yet",menu.close),go],12)
	return Kit.col([head,Kit.grow(cards,true),foot],10)

func _choose() -> Control:
	var q: Dictionary = Jobs.ALL[pick]
	var cards := []
	for k in Jobs.of(Game.p.cls):
		var j: Dictionary = Jobs.ALL[k]
		var on: bool = k == pick
		var info := Kit.col([Kit.title(j.name,22,Color(j.color).lightened(.3) if on else Kit.INK),Kit.label(j.weaponText,17,Kit.DIM,true)],1)
		var card := Tile.make(Kit.row([Kit.icon(j.gift[0],48),Kit.grow(info)],10),
			menu.act(_open_path.bind(k)),on,Kit.BG3 if on else Kit.BG2,Color(j.color).darkened(.2),10)
		card.name = "Path_" + k
		cards.append(Kit.grow(card))
	var ink := Color(q.color).lightened(.28)
	var skills := [Kit.row([Kit.title("Class skills",21,ink),Kit.gap(),Kit.label("Learn the first one immediately",17,Kit.DIM)])]
	for id in q.skills:
		var s: Dictionary = Classes.SKILLS[id]
		var first: bool = id == q.skills[0]
		var tag := "STARTER" if first else "ACTIVE" if s.type == "active" else "PASSIVE"
		var heading := Kit.row([Kit.label(s.name,20),Kit.gap(),Kit.label(tag,16,Kit.HOT if first else Kit.DIM)])
		var desc := Kit.col([heading,Kit.label(s.desc,17,Kit.DIM,true)],0)
		var row := Kit.row([Kit.icon(id,36),Kit.grow(desc)],10)
		skills.append(Kit.panel(row,Kit.frame(Kit.BG,ink if first else Kit.BG3,10,7)))
	var about := Kit.col([Kit.title(q.name,25,ink)] + q.play.map(func(t): return Kit.label("•  " + t,18,Kit.INK,true)),3)
	var left := Kit.col([clip(pick,q.color),Kit.grow(Kit.scroll(about),true)],8)
	left.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var middle := Kit.row([left,Kit.grow(Kit.scroll(Kit.col(skills,6),"path"+pick),true)],16)
	var foot: Control
	if step == "sure":
		var yes := Kit.primary("Become a %s" % q.name, func():
			if Hero.advance(pick):
				step = "offer"
				menu.close())
		yes.name = "ConfirmPath"
		foot = Kit.row([Kit.label("This choice is permanent. Incompatible weapons go to your bag.", 19, Kit.HOT,true), Kit.gap(), Kit.button("Go back", menu.act(func(): step = "choose")), yes], 10)
	else:
		var choose := Kit.primary("Choose %s" % q.name, menu.act(func():
			step = "sure"
			Sfx.play("click")))
		choose.name = "ChoosePath"
		var compare := Kit.button("Compare paths",menu.act(func(): step = "offer"))
		compare.name = "ComparePaths"
		var gift: String = Items.ALL[q.gift[0]].name + (" ×2" if q.gift.size() > 1 else "")
		foot = Kit.row([compare,Kit.gap(),Kit.icon(q.gift[0],30),Kit.label(gift,20,ink),Kit.gap(),choose],10)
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
