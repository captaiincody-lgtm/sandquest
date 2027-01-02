class_name Menu extends Control
## The Tab menu and the blacksmith. Pages are rebuilt whenever something changes.
signal quit_requested
const PAGES := {"equipment": "Equipment", "inventory": "Inventory", "skills": "Skills", "life": "Life", "bestiary": "Bestiary", "stickers": "Stickers", "deeds": "Achievements", "map": "Map", "party": "Party", "settings": "Settings"}
const SHOP := {"upgrade": "Upgrade weapon", "sockets": "Sockets", "armor": "Buy armor", "sell": "Sell"}
const STALL := {"stock": "Buy", "sell": "Sell"} ## merchants and alchemists
const LEFT := ["eyes", "neck", "cape", "main", "gloves", "ring1", "ring2"]
const RIGHT := ["head", "ears", "chest", "off", "ring3", "ring4", "legs", "feet"]
## Where each slot sits on the body, in 48 x 48 frame pixels facing the camera.
const ANCHOR := {"head": Vector2(24, 11), "eyes": Vector2(22, 20.5), "ears": Vector2(29.5, 21.5), "neck": Vector2(24, 26), "cape": Vector2(18, 27), "chest": Vector2(25.5, 29.5), "gloves": Vector2(17, 32), "main": Vector2(16, 34), "off": Vector2(32.5, 33), "ring1": Vector2(16.3, 32.8), "ring2": Vector2(17, 33.4), "ring3": Vector2(31.5, 32.8), "ring4": Vector2(31, 33.6), "legs": Vector2(26, 37), "feet": Vector2(26.5, 40.5)}

var mode := ""
var page := "equipment"
var shop := "upgrade"
var slot := ""
var hover := ""
var bag_tab := "equipment"
var beast := "slime"
var picked := {}
var _tip := PanelContainer.new()
var gems := GemBench.new(self)
var path := Advancement.new(self)
var queue := DungeonQueue.new(self)
var company := Company.new(self)
var _root: Control
var _doll: PaperDoll
var _lines: Control
var _slots := {}
var _scrolls := {}

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	texture_filter = TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	visible = false
	_tip.top_level = true
	_tip.z_index = 50
	_tip.add_theme_stylebox_override("panel", Kit.frame(Kit.DARK, Kit.BRASS, 14, 11))
	add_child(_tip)
	_tip.visible = false
	Game.shop_opened.connect(func(): open("shop"))
	Game.door_opened.connect(func(id):
		queue.ask(id)
		open("dungeon"))
	Game.haul_opened.connect(func(h):
		queue.haul = h
		open("haul"))
	Game.house_opened.connect(func(spot):
		HousePage.at(spot)
		open("house"))
	Game.craft_opened.connect(func(skill):
		page = "life"
		_trade = skill
		open())
	Game.well_opened.connect(func(): # back to the side you used last
		DevotionPage.said = ""
		WorshipPage.said = ""
		open(_well))
	Game.faith_changed.connect(func(): (func(): if visible and mode == "worship": render()).call_deferred())
	Game.met.connect(func(peer): # a minus is a trade both of you have agreed to
		company.peer = absi(peer)
		open("trade" if peer < 0 else "friend"))
	Friends.changed.connect(func():
		if not visible or mode not in ["friend", "profile", "trade"]: return
		if mode == "trade" and not Friends.trade: close()
		else: (func(): if visible and mode: render()).call_deferred()) # it may have closed by then
	Net.changed.connect(func(): _stale = true)

func open(m := "menu") -> void:
	_recovered = 0
	_choose_brew(_first_recipe(_trade))
	mode = m
	path.step = "offer"
	if m == "shop": shop = _counters().keys()[0] if not _counters().has(shop) or Game.keeper else shop
	_game = null
	_part = "outfit"
	_dye_choice = Game.p.dyes.get(_part, "")
	_outfit_only = false
	_reset_sale()
	_stock_id = ""
	_purchase_note = ""
	_show_current = false
	_candidate = {}
	_pose = "idle"
	_facing = 0
	slot = ""
	picked = {}
	_forged = false
	visible = true
	Game.menu_open = true
	get_tree().paused = not Net.on()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Sfx.play("click")
	render()

## B: straight to your blessings.
func open_blessings() -> void:
	page = "life"
	_trade = "devotion"
	open()

## M: straight to the map you're on. Dungeons are shown whole.
func open_map() -> void:
	page = "map"
	_map_id = WorldMap.id
	_world_map = false
	_refit = true
	open()

## Tabs at whichever counter this is.
func _counters() -> Dictionary: return STALL if Game.keeper else SHOP

func close() -> void:
	if mode == "trade" and Friends.trade:
		if Friends.locked(): return # your word is given. It's theirs to finish
		mode = ""
		Friends.cancel()
	mode = ""
	_game = null
	_candidate = {}
	var pour_ := get_node_or_null("PursePour")
	if pour_: pour_.free()
	visible = false
	Game.menu_open = false
	get_tree().paused = false
	if Game.playing: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Sfx.play("click")

func _input(e: InputEvent) -> void:
	if not visible or not e is InputEventKey or not e.pressed or e.echo: return
	if has_node("PursePour"): # any key does for it what a click would
		get_viewport().set_input_as_handled()
		get_node("PursePour")._hurry()
		return
	if get_viewport().gui_get_focus_owner() is LineEdit and not e.is_action("menu"): return
	if e.is_action("menu") or e.is_action("ui_cancel") or (mode in ["shop", "dungeon", "well", "worship"] and e.is_action("interact")) or (mode == "menu" and page == "life" and _trade == "devotion" and e.is_action("bless")) or (mode == "menu" and page == "map" and e.is_action("map")):
		get_viewport().set_input_as_handled()
		close()
	elif e.is_action("camera_left") and e.physical_keycode == KEY_Q or e.is_action("camera_right") and e.physical_keycode == KEY_E:
		get_viewport().set_input_as_handled()
		var d := 1 if e.physical_keycode == KEY_E else -1
		if mode not in ["menu", "shop"]: return
		if mode == "menu": go(PAGES.keys()[posmod(PAGES.keys().find(page) + d, PAGES.size())])
		else: go(_counters().keys()[posmod(_counters().keys().find(shop) + d, _counters().size())])

func _process(_d: float) -> void:
	if not visible: return
	if _stale and mode == "house":
		_stale = false
		render()
	if _stale and mode == "menu" and page == "party" and not get_viewport().gui_get_focus_owner() is LineEdit: render()
	if (mode == "menu" and page == "equipment") or (mode == "shop" and shop == "armor" and not _candidate.is_empty()):
		_preview_motion(_d)
	elif _compare_dyes():
		_preview_motion(_d)
		_sync_dyes()
	if _tip.visible: _tip.position = Vector2(minf(size.x - _tip.size.x - 8, get_global_mouse_position().x + 18), clampf(get_global_mouse_position().y + 14, 8, size.y - _tip.size.y - 8))

func go(p: String) -> void:
	_game = null
	_recovered = 0
	_choose_brew(_first_recipe(_trade))
	_reset_sale()
	_purchase_note = ""
	_show_current = false
	_candidate = {}
	if mode == "menu": page = p
	else: shop = p
	slot = ""
	Sfx.play("click")
	render()

## Runs `fn`, then redraws the page.
func act(fn: Callable) -> Callable: return func():
	fn.call()
	render()

func render() -> void:
	_tip.visible = false
	if _root:
		_remember(_root)
		_root.queue_free()
		remove_child(_root)
	var tabs := PAGES if mode == "menu" else (_counters() if mode == "shop" else {})
	var on := page if mode == "menu" else (shop if mode == "shop" else mode)
	var nav := Kit.row([], 3)
	var side_pad := 8 if mode == "menu" else 13
	var emblems := {"equipment":"iron_helm", "inventory":"leather_quiver", "skills":"frost_nova", "life":"sageleaf", "bestiary":"worn_tome", "stickers":"sticker_book", "deeds":"trophy", "map":"wayfarer_charm", "party":"traveler_cape", "settings":"mining", "upgrade":"training_sword", "armor":"iron_cuirass", "sell":"coin_2", "stock":"health_potion", "sockets":"cut_ruby"}
	for k in tabs:
		var b := Kit.button(tabs[k] + ("  +%d" % Game.p.sp if k == "skills" and Game.p.sp else ""), go.bind(k))
		b.icon = load("res://assets/icons/%s.png" % emblems[k])
		b.add_theme_constant_override("icon_max_width", 24)
		b.add_theme_constant_override("h_separation", 6)
		b.add_theme_stylebox_override("normal", Kit.frame(Kit.BG3 if k == on else Kit.BG, Kit.HOT if k == on else Kit.BG3, side_pad, 9))
		b.add_theme_stylebox_override("hover", Kit.frame(Kit.BG3, Kit.JADE, side_pad, 9))
		if mode == "menu": b.add_theme_font_size_override("font_size", 20)
		b.add_theme_color_override("font_color", Kit.HOT if k == on else Kit.DIM)
		nav.add_child(b)
	if mode == "advance": nav.add_child(Kit.title("  Class Advancement", 22, Kit.HOT))
	if mode == "box": nav.add_child(Kit.title("  Material Box", 22, Kit.HOT))
	var heads := {"well": "  Worship Well", "worship": "  Worship Well", "house": "  The house", "dungeon": "  Dungeon" if WorldMap.kind(queue.dungeon) == "dungeon" else "  Agility course", "haul": "  Your rewards", "friend": "  Friend", "profile": "  Profile", "trade": "  Trade"}
	if heads.has(mode): nav.add_child(Kit.title(heads[mode], 22, Kit.HOT))
	if mode in ["well", "worship"]: nav.add_child(Kit.label("  ", 22))
	if mode in ["well", "worship"]: for q in [["well", "Offerings and blessings"], ["worship", "The gods"]]:
		var b := Kit.toggle(q[1], mode == q[0], func():
			_well = q[0]
			Sfx.play("click")
			open(_well))
		b.name = "Side_" + q[0]
		nav.add_child(b)
	nav.add_child(Kit.gap())
	nav.add_child(Kit.button("Close" if mode == "menu" else "Close (Tab)", close))
	var bodies := {"equipment": _equipment, "inventory": _inventory, "skills": _skills, "life": _life, "bestiary": _bestiary, "stickers": func(): return StickerBook.new(self), "deeds": func(): return DeedBook.new(self), "house": func(): return HousePage.new(self), "well": func(): return DevotionPage.new(self, true), "worship": func(): return WorshipPage.new(self), "box": func(): return BoxOpening.new(self, _box), "dungeon": queue.page, "haul": queue.spoils, "friend": company.greet, "profile": company.profile, "trade": company.table, "map": _map, "party": _party, "settings": _settings, "upgrade": _upgrade, "armor": _armor, "sell": _sell, "stock": _stock, "advance": path.page, "sockets": func(): return _counter("", gems.sockets())}
	var pad := MarginContainer.new()
	for m in ["left", "right", "top", "bottom"]: pad.add_theme_constant_override("margin_" + m, 16)
	pad.add_child(Kit.grow(bodies[on].call(), true))
	Kit.grow(pad, true)
	var win := Kit.panel(Kit.col([Kit.panel(nav, Kit.box(Kit.DARK, Color.TRANSPARENT, 0, 5, 5)), pad], 0), Kit.frame(Kit.BG, Kit.BRASS, 7, 7))
	win.custom_minimum_size = {"shop": Vector2(1010, 628), "dungeon": Vector2(1010, 660), "friend": Vector2(560, 400)}.get(mode, Vector2(1120, 690))
	if on == "map": win.custom_minimum_size = win.custom_minimum_size.max(size - Vector2(16, 16)) # as big as the screen allows
	var shade := ColorRect.new()
	shade.color = Color(Kit.DARK, 0.62)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var mid := CenterContainer.new()
	mid.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mid.add_child(win)
	shade.add_child(mid)
	_root = shade
	add_child(_root)
	move_child(_root, 0)
	var page_now := _root
	(func(): if is_instance_valid(page_now): _restore(page_now)).call_deferred()

func _remember(n: Node) -> void:
	for k in n.get_children():
		if k is ScrollContainer and k.get_meta("key", ""): _scrolls[k.get_meta("key")] = k.scroll_vertical
		_remember(k)
func _restore(n: Node) -> void:
	if not is_instance_valid(n): return
	for k in n.get_children():
		if k is ScrollContainer and _scrolls.has(k.get_meta("key", "")): k.set_deferred("scroll_vertical", _scrolls[k.get_meta("key")])
		_restore(k)

# ---------- Shared bits ----------
func _item_label(i: Dictionary, px := 21) -> Label: return Kit.label(Items.title(i), px, Items.color(i.id))

## Shows the item card while the mouse is over `c`.
func tipped(c: Control, i: Dictionary, worn := false) -> Control:
	if c.mouse_filter == MOUSE_FILTER_IGNORE: c.mouse_filter = MOUSE_FILTER_PASS
	c.mouse_entered.connect(func():
		for k in _tip.get_children(): k.free()
		_tip.add_child(Kit.ghost(_card(i, worn)))
		_tip.reset_size()
		_tip.visible = true)
	c.mouse_exited.connect(func(): _tip.visible = false)
	return c

func _card(i: Dictionary, worn: bool) -> Control:
	var d: Dictionary = Items.ALL[i.id]
	var st := Items.stats_of(i)
	var gear: bool = d.tab == "equipment"
	var why := Hero.why_not(i.id) if gear else ""
	var kids := [_item_label(i, 23), Kit.label((Classes.WEAPONS[d.weapon].label if d.has("weapon") else Items.SLOTS.get(d.slot, "Ring")) if gear else Items.TABS[d.tab].trim_suffix("s"), 18, Kit.DIM)]
	if d.has("armor"): kids.append(Kit.label(Outfits.TYPES[d.armor], 18, Kit.DIM if d.armor == Outfits.type_of(Game.p) else Kit.BAD))
	for k in st: kids.append(Kit.label(Stats.line(k, st[k]), 20))
	for g in i.get("gems", []):
		kids.append(Kit.row([Kit.icon(g.id, 20), Kit.label(Gems.line(g, d.has("weapon")), 19, Gems.ink(Gems.element(g.id)))], 5) if g else Kit.label("Empty socket", 18, Kit.DIM))
	if d.has("weapon"):
		var syn := Synergies.of(Gems.sum([i]).keys())
		if syn: kids.append(Kit.label("Synergy: " + syn.name, 20, Kit.HOT))
	if Items.describe(i.id, i.get("plus", 0)):
		var l := Kit.label(Items.describe(i.id, i.get("plus", 0)), 19, Color("#ffe0a8"), true)
		l.custom_minimum_size.x = 250
		kids.append(l)
	if d.has("set") and Outfits.SETS[d.set].has("bonus"):
		var have: int = Outfits.worn(Game.p).get(d.set, 0)
		kids.append(Kit.label("%s set, wearing %d of 5" % [Outfits.SETS[d.set].name.trim_suffix("'s"), have], 18, Kit.HOT))
		for q in Outfits.bonus_lines(d.set): kids.append(Kit.label(q[1], 18, Kit.JADE if have >= q[0] else Kit.DIM))
	if why: kids.append(Kit.label(why, 19, Kit.BAD))
	if gear and not worn and why == "":
		var opts := Hero.slots_for(i.id)
		if mode == "menu" and page == "equipment" and slot in opts: opts = [slot]
		if opts.all(func(s): return Game.p.equip.get(s)):
			var cur: Dictionary = Game.p.equip[opts[0]]
			var o := Items.stats_of(cur)
			kids.append(Kit.label("Compared to " + Items.title(cur), 18, Kit.DIM))
			var keys := st.keys()
			for k in o: if not keys.has(k): keys.append(k)
			for k in keys:
				var v: float = st.get(k, 0) - o.get(k, 0)
				if v: kids.append(Kit.label(Stats.line(k, v), 20, Kit.GOOD if v > 0 else Kit.BAD))
	kids.append(Kit.row([Kit.label("Sells for", 18, Kit.DIM), Kit.coins(Items.sell_price(i), 18)], 7))
	kids.append_array(_found_at(i.id, 250))
	return Kit.col(kids, 0)

## "Where to find it", for the bottom of a tooltip or a page. Empty for what nothing gives.
func _found_at(id: String, wide := 0, most := 4) -> Array:
	var all := Sources.lines(id, most)
	if all.is_empty(): return []
	var out := [Kit.label("Where to find it", 18, Kit.JADE)]
	for s in all:
		var l := Kit.label(s, 17, Kit.DIM, true)
		if wide: l.custom_minimum_size.x = wide
		out.append(l)
	return out

func _mats(m: Dictionary) -> Control:
	var kids := []
	for id in m: kids.append(tipped(Kit.row([Kit.icon(id, 24), Kit.label("%s %d/%d" % [Items.ALL[id].name, Hero.count(id), m[id]], 20, Kit.GOOD if Hero.count(id) >= m[id] else Kit.BAD)], 5), {"id": id}))
	return Kit.row(kids, 16)

func _item_row(i: Dictionary, sub: String, extra: Array = []) -> HBoxContainer:
	var r := Kit.row([Kit.icon(i.id), Kit.grow(Kit.col([_item_label(i), Kit.label(sub, 18, Kit.DIM, true)], 0))] + extra)
	return r

# ---------- Equipment ----------
const SLOT_ICONS := {
	"head":"iron_helm", "eyes":"scout_goggles", "ears":"copper_studs", "neck":"wayfarer_charm",
	"chest":"iron_cuirass", "legs":"iron_greaves", "feet":"leather_boots", "gloves":"leather_gloves",
	"main":"training_sword", "off":"wooden_shield", "cape":"traveler_cape",
	"ring1":"buried_signet", "ring2":"buried_signet", "ring3":"buried_signet", "ring4":"buried_signet"
}

func _slot_box(k: String) -> Control:
	var it: Variant = Game.p.equip.get(k)
	var inner := Control.new()
	inner.custom_minimum_size = Vector2(34, 34)
	if it:
		var ic := Kit.icon(it.id, 32)
		ic.position = Vector2(1, 1)
		inner.add_child(ic)
		if it.plus:
			var pl := Kit.label("+%d" % it.plus, 18, Color("#ffe08a"))
			pl.position = Vector2(-4, -10)
			inner.add_child(pl)
	else:
		var empty := Kit.icon(SLOT_ICONS[k], 26)
		empty.position = Vector2(4,4)
		empty.modulate = Color(Kit.DIM, 0.34)
		inner.add_child(empty)
	var edge: Color = {"common": Kit.LINE, "uncommon": Color("#6fae58"), "rare": Color("#4f96d6"), "epic": Color("#b96fe0"), "legendary": Color("#ffb14a")}[Items.ALL[it.id].rarity] if it else Color(Kit.LINE, 0.55)
	var t := Tile.make(inner, act(func():
		_candidate = {}
		slot = "" if slot == k else k
		Sfx.play("click")), slot == k, Kit.BG2 if it else Kit.DARK, edge, 6)
	t.size_flags_horizontal = SIZE_SHRINK_CENTER
	t.focus_entered.connect(func():
		hover = k
		_lines.queue_redraw())
	t.focus_exited.connect(func():
		if hover == k: hover = ""
		_lines.queue_redraw())
	t.mouse_entered.connect(func():
		hover = k
		_lines.queue_redraw())
	t.mouse_exited.connect(func():
		if hover == k: hover = ""
		_lines.queue_redraw())
	if it: tipped(t, it, true)
	_slots[k] = t
	var l := Kit.label(Items.SLOTS[k], 17, Kit.DIM)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return Kit.col([t, l], -2)

# Dragging sideways across the character turns it. A drag of a few pixels still counts as a click.
var _drag := -1.0
var _turned := 0.0
func _spin_by(px: float) -> void:
	_drag += absf(px)
	_turned += px
	while absf(_turned) > 26:
		_facing = posmod(_facing + int(signf(_turned)), 8)
		_turned -= 26 * signf(_turned)
		_doll.row = _facing
		_lines.queue_redraw()

# Inspect the current kit without running combat or advancing the paused world.
var _facing := 0
var _pose := "idle"
var _elapsed := 0.0

func _turn(step: int) -> void:
	_facing = posmod(_facing + step, 8)
	_doll.row = _facing
	if _compare_dyes(): _sync_dyes()
	elif mode == "menu": _lines.queue_redraw()
	Sfx.play("click")

func _pose_changed(key: String) -> void:
	_pose = key
	_elapsed = 0.0
	_preview_motion(0.0)
	if _compare_dyes(): _sync_dyes()
	elif mode == "menu": _lines.queue_redraw()
	Sfx.play("click")

func _preview_motion(delta: float) -> void:
	_doll.anim = _pose
	_doll.frame_override = -1
	if _pose != "attack" and _pose != "heavy": return
	var kind := Hero.weapon_type(_pose == "heavy", _doll.who)
	var weapon: Dictionary = Classes.WEAPONS[kind]
	var swing: Dictionary = weapon.heavy if _pose == "heavy" else weapon
	var stats := Game.stats if _candidate.is_empty() or _show_current else _projected
	var speed: float = 1.0 + stats.atkSpeed / 100.0
	var duration: float = swing.time / speed
	_elapsed = fmod(_elapsed + delta, duration + 0.6)
	if _elapsed >= duration:
		_doll.anim = "idle"
	else:
		var grip := Player.grip_move(kind,_pose=="heavy",false,false)
		if grip: _doll.anim=grip
		_doll.frame_override = Player.weapon_frame(grip,_elapsed,swing.hit/speed,duration) if grip else Player.strike_frame(_elapsed,swing.hit/speed,duration)

func _pose_bar() -> Control:
	var left := Kit.button("<", _turn.bind(-1))
	var right := Kit.button(">", _turn.bind(1))
	left.tooltip_text = "Turn left"
	right.tooltip_text = "Turn right"
	var buttons := [left]
	var group := ButtonGroup.new()
	var poses := {"idle": "Idle", "run": "Run", "attack": "Attack", "heavy": "Heavy"}
	for key in poses:
		var b := Kit.button(poses[key], _pose_changed.bind(key))
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = key == _pose
		for state in ["pressed", "hover_pressed"]:
			b.add_theme_stylebox_override(state, Kit.frame(Kit.BG3, Kit.HOT, 10, 6))
			b.add_theme_color_override("font_" + state + "_color", Kit.HOT)
		buttons.append(b)
	buttons.append(right)
	for b in buttons:
		b.custom_minimum_size = Vector2(46, 42)
		b.add_theme_font_size_override("font_size", 20)
	var bar := Kit.row(buttons, 6)
	bar.name = "PoseBar"
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	return bar

func _portrait() -> Control:
	var model := Game.p
	if not _candidate.is_empty():
		model = Game.p.duplicate()
		model.equip = Game.p.equip.duplicate()
		model.equip[slot] = Items.one(_candidate)
		model.hidden = []
		_projected = Hero.stats_for(model)
		if _show_current: model = Game.p
	_doll = PaperDoll.hero(model, 100)
	_doll.row = _facing
	_elapsed = 0.0
	_preview_motion(0.0)
	Kit.grow(_doll, true)
	var portrait := MarginContainer.new()
	var plinth := Control.new()
	plinth.mouse_filter = MOUSE_FILTER_IGNORE
	plinth.draw.connect(_draw_plinth.bind(plinth))
	portrait.add_child(plinth)
	portrait.add_child(_doll)
	var all := Items.HIDES.all(func(s): return s in Game.p.hidden or not Game.p.equip.get(s))
	var hide := Kit.button("Show armor" if all and Game.p.hidden else "Hide armor", act(func():
		Hero.conceal(Items.HIDES, not (all and Game.p.hidden))
		Sfx.play("click")))
	hide.name = "HideArmor"
	hide.size_flags_horizontal = SIZE_SHRINK_CENTER
	return Kit.col([Kit.grow(portrait, true), _pose_bar(), hide], 4)

func _equipment() -> Control:
	_slots.clear()
	hover = ""
	var cols := []
	for names in [LEFT, RIGHT]:
		var c := Kit.col(names.map(_slot_box), 0)
		for k in c.get_children(): k.size_flags_vertical = SIZE_EXPAND
		c.custom_minimum_size.x = 84
		cols.append(c)
	_lines = Control.new()
	_lines.mouse_filter = MOUSE_FILTER_IGNORE
	_lines.draw.connect(_draw_lines)
	_lines.resized.connect(_lines.queue_redraw)
	var both := MarginContainer.new() # stacks the lines over the doll
	var center := _portrait()
	both.add_child(Kit.row([cols[0], Kit.grow(center), cols[1]], 0))
	both.add_child(_lines)
	both.gui_input.connect(func(e): # clicking off the slots lets go of the one you picked
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			if not e.pressed and _drag >= 0 and _drag < 6 and slot: _let_go()
			_drag = 0.0 if e.pressed else -1.0
			_turned = 0.0
		elif e is InputEventMouseMotion and _drag >= 0: _spin_by(e.relative.x))
	Kit.grow(both, true)
	(func(): if is_instance_valid(_lines): _lines.queue_redraw()).call_deferred()
	get_tree().process_frame.connect(func(): if is_instance_valid(_lines): _lines.queue_redraw(), CONNECT_ONE_SHOT)
	var fitting := not _candidate.is_empty()
	var details := _fitting_side() if fitting else (_slot_side() if slot else _stat_side())
	var side := Kit.panel(Kit.scroll(details, "" if fitting else "side" + slot), Kit.frame(Kit.BG2, Kit.LINE, 16, 14))
	side.custom_minimum_size.x = 330
	return Kit.row([both, side], 16)

func _draw_plinth(bg: Control) -> void:
	var center := bg.size * 0.5
	var r := minf(bg.size.x, bg.size.y) * 0.395
	for i in range(5, 0, -1):
		bg.draw_circle(center, r * i / 5.0, Color(Kit.BG3, 0.23))
	for radius in [r, r - 10]:
		bg.draw_arc(center, radius, 0, TAU, 48, Color(Kit.BRASS, 0.46), 2)
	for i in 24:
		var p := center + Vector2.from_angle(i * TAU / 24) * (r - 5)
		var w := 6 if i % 6 == 0 else 3
		bg.draw_rect(Rect2(p.round() - Vector2.ONE * w, Vector2.ONE * w * 2), Kit.HOT if w == 6 else Kit.BRASS)

func _draw_lines() -> void:
	if _facing != 0 or _pose != "idle": return # anchors are front-facing
	var a := _doll.area()
	var o := _doll.global_position - _lines.global_position + a.position
	for k in _slots:
		var t: Control = _slots[k]
		var left: bool = LEFT.has(k)
		var p0 := t.global_position - _lines.global_position + Vector2(t.size.x if left else 0.0, t.size.y / 2)
		var p1: Vector2 = o + ANCHOR[k] / 48.0 * a.size
		if k != hover: continue # nothing is pointed at unless you point at it
		var c := Kit.JADE
		_lines.draw_polyline([p0, p0 + Vector2(24 if left else -24, 0), p1], c, 3)
		_lines.draw_rect(Rect2(p1 - Vector2(4, 4), Vector2(8, 8)), Kit.INK)

func _stat_side() -> Control:
	var c := Classes.of(Game.p)
	var kids := [Kit.heading("%s   Lv. %d" % [c.name, Game.p.level]), Kit.meter(float(Game.p.exp) / Hero.exp_need(Game.p.level), Kit.PURPLE, "%d / %d EXP" % [Game.p.exp, Hero.exp_need(Game.p.level)]), _arms(), _synergies(), Kit.label("Attributes", 22, Kit.JADE)]
	for k in Stats.ALL:
		if Stats.ALL[k].get("hidden", false) or (not Game.stats[k] and not k in ["hp", "res", "atk", "def", "crit"]): continue
		var line := Kit.row([Kit.label(Stats.label(k), 21, Kit.DIM), Kit.gap(), Kit.label(Stats.value(k, Game.stats[k]), 21, Kit.INK)])
		kids.append(Kit.panel(line, Kit.box(Kit.BG if kids.size() % 2 else Kit.BG2, Color.TRANSPARENT, 0, 9, 4)))
	var shared := Hero.auras()
	if shared: kids.append(Kit.label("Party skills", 20, Kit.HOT))
	for id in shared:
		var d := {}
		for m in Classes.SKILLS[id].mods: d[m] = Classes.SKILLS[id].mods[m] * shared[id]
		kids.append(Kit.row([Kit.icon(id, 26), Kit.grow(Kit.col([Kit.label("%s %d" % [Classes.SKILLS[id].name, shared[id]], 19), Kit.label(Stats.summary(d), 17, Kit.DIM, true)], -3))], 7))
	for hand in ["main", "off"]:
		if hand == "off" and Hero.hand(true) != "off": continue
		var held := Hero.elements(hand)
		if held.is_empty(): continue
		kids.append(Kit.label("Gems" if Hero.hand(true) == "main" else ("Light attack gems" if hand == "main" else "Heavy attack gems"), 20, Kit.HOT))
		for e in held: kids.append(Kit.row([GemBench.chip(e, 19), Kit.gap(), Kit.label("+%d damage" % held[e], 20)]))
	var kept := Gems.order().filter(func(e): return Game.wards.get(e, 0.0) > 0 or Devotion.through(e) < 1)
	if kept:
		kids.append(Kit.label("Resistance", 20, Kit.HOT))
		for e in kept: kids.append(Kit.row([GemBench.chip(e, 19), Kit.gap(), Kit.label("%s-%d%%" % ["%d   " % Game.wards[e] if Game.wards.get(e, 0.0) > 0 else "", roundi(100 - 100 * Gems.through(Game.wards.get(e, 0.0)) * Devotion.through(e))], 20)]))
	kids.append(Kit.label("Select a slot to compare gear or set gems.", 19, Kit.DIM, true))
	return Kit.col(kids, 2)

## The synergy in each weapon you carry, or how to get one.
func _synergies() -> Control:
	var rows := [Kit.title("Synergies", 21, Kit.HOT)]
	var arms := [[Game.p.equip.get("main"), "Main hand"], [Game.p.equip.get("off"), "Off hand"], [Game.p.spare.get("main"), "On your back"]]
	for q in arms:
		if not q[0] or not Items.ALL[q[0].id].has("weapon"): continue
		var syn := Synergies.of(Gems.sum([q[0]]).keys())
		if not syn: continue
		rows.append(Kit.row([Kit.label(syn.name, 21, Kit.INK), Kit.gap(), Kit.label(q[1], 17, Kit.DIM)]))
		rows.append(Kit.row(syn.elements.map(func(e): return GemBench.chip(e, 18)), 6))
		rows.append(Kit.label(Synergies.describe(syn), 18, Kit.DIM, true))
	if rows.size() == 1: rows.append(Kit.label("None yet. Set gems of two or three different elements in one weapon.", 18, Kit.DIM, true))
	var box := Kit.panel(Kit.col(rows, 3), Kit.box(Kit.DARK, Kit.BRASS, 2, 10, 8))
	box.name = "Synergies"
	return box

## Both weapons side by side, so nobody misses the second one.
func _arms() -> Control:
	var p := Game.p
	var hand := func(it: Variant, note: String, lit: bool) -> Control:
		var top: Control = Kit.icon(it.id, 40) if it else Kit.icon("training_sword", 40)
		if not it: top.modulate.a = 0.2
		top.size_flags_horizontal = SIZE_SHRINK_CENTER
		var name_ := _middle(Kit.label(Items.title(it) if it else "None", 17, Items.color(it.id) if it else Kit.DIM, true))
		var cell := Kit.panel(Kit.col([top, name_, _middle(Kit.label(note, 16, Kit.HOT if lit else Kit.DIM))], 0), Kit.frame(Kit.BG3 if lit else Kit.BG, Kit.HOT if lit else Kit.LINE, 6, 5))
		return Kit.grow(tipped(cell, it, true) if it else cell)
	if p.cls == "pirate" and p.equip.get("off") and Items.ALL[p.equip.off.id].has("weapon"): return Kit.col([Kit.label("Your two weapons", 19, Kit.JADE), Kit.row([hand.call(p.equip.get("main"), "Left click", true), hand.call(p.equip.get("off"), "Right click", true)], 6)], 3)
	var swap := Kit.button("X", act(Hero.swap), not p.spare.get("main"))
	swap.name = "SwapWeapons"
	swap.tooltip_text = "Swap weapons. X does this anywhere"
	return Kit.col([Kit.label("Your two weapons. X swaps them", 19, Kit.JADE), Kit.row([hand.call(p.equip.get("main"), "In hand", true), swap, hand.call(p.spare.get("main"), "On your back", false)], 5)], 3)

# A fitting uses a private equipment map. Only Equip writes to the character.
var _candidate := {}
var _show_current := false
var _projected := {}

func _try_item(item: Dictionary) -> void:
	_candidate = item.duplicate()
	_show_current = false
	Sfx.play("click")
	render()

func _comparison(compact := false) -> Array:
	var current: Variant = Game.p.equip.get(slot)
	var kids := [Kit.title(Items.SLOTS[slot])]
	if not compact: kids.append(Kit.label("Equipped", 19, Kit.DIM))
	if current:
		kids.append(Kit.row([Kit.icon(current.id, 24), _item_label(current, 19)]) if compact else _item_row(current, Stats.summary(Items.stats_of(current))))
	else:
		kids.append(Kit.label("Empty slot", 20))
	if not compact: kids.append(Kit.label("Trying on", 19, Kit.JADE))
	kids.append(Kit.panel(_item_row(_candidate, Stats.summary(Items.stats_of(_candidate))), Kit.frame(Kit.BG3, Kit.JADE, 9, 7)))
	var switch_view := func(current_view: bool):
		if current_view == _show_current: return
		_show_current = current_view
		Sfx.play("click")
		render()
	kids.append(Kit.row([Kit.toggle("Equipped", _show_current, switch_view.bind(true)), Kit.toggle("Preview", not _show_current, switch_view.bind(false))]))
	kids.append(Kit.title("Stat changes", 19))
	var changes := 0
	for k in Stats.ALL:
		var old: float = Game.stats[k]
		var next: float = _projected[k]
		if Stats.ALL[k].get("hidden", false) or is_equal_approx(old, next): continue
		changes += 1
		var label := Stats.label(k)
		kids.append(Kit.row([Kit.grow(Kit.label(label, 19, Kit.INK, true)), Kit.label(Stats.value(k, old), 19, Kit.DIM), Kit.label(">", 19, Kit.DIM), Kit.label(Stats.value(k, next), 19, Kit.GOOD if next > old else Kit.BAD)], 7))
	if not changes: kids.append(Kit.label("No stat changes", 19, Kit.DIM))
	return kids

func _fitting_side() -> Control:
	var kids := _comparison()
	var apply := func():
		Hero.equip(_candidate, slot)
		_candidate = {}
		render()
	kids.append(Kit.row([Kit.button("Back", _try_item.bind({})), Kit.primary("Equip", apply)]))
	return Kit.col(kids, 8)

## How two weapons work together, for classes that carry two.
func _hands_note() -> String:
	var e: Dictionary = Game.p.equip
	var atk := func(s: String) -> int: return Items.stats_of(e[s]).get("atk", 0) if e.get(s) else 0
	var sums := "Main hand +%d, off hand +%d attack. " % [atk.call("main"), atk.call("off")]
	if not e.get("off") or not Items.ALL[e.off.id].has("weapon"): return ""
	if Game.p.job == "gunslinger": return sums + "Light attacks fire the main hand and heavy attacks the off hand. Both count toward every shot."
	match Game.p.cls:
		"thief": return sums + "Both daggers count toward every hit, so upgrading either one makes all your attacks stronger."
		"pirate": return sums + "Light attacks punch and heavy attacks shoot. Both weapons count toward either."
	return ""

func _let_go() -> void:
	slot = ""
	_candidate = {}
	Sfx.play("click")
	render()

func _slot_side() -> Control:
	var cur: Variant = Game.p.equip.get(slot)
	var s := slot
	var kids: Array = [Kit.row([Kit.title(Items.SLOTS[slot]), Kit.gap(), Kit.button("Stats", _let_go)])]
	if cur: kids.append(Kit.panel(_item_row(cur, Stats.summary(Items.stats_of(cur)), [Kit.button("Unequip", act(func(): Hero.unequip(s)))]), Kit.box(Kit.BG3, Color.TRANSPARENT, 0, 9, 8)))
	else: kids.append(Kit.label("Nothing equipped.", 20, Kit.DIM))
	if cur and s in Items.HIDES and not Items.ALL[cur.id].has("weapon"):
		var out_: bool = s in Game.p.hidden
		kids.append(Kit.row([Kit.grow(Kit.label("Hidden. Its stats still count" if out_ else "Showing on your character", 18, Kit.DIM, true)), Kit.button("Show" if out_ else "Hide", act(func():
			Hero.conceal([s], not out_)
			Sfx.play("click")))]))
	if slot in ["main", "off"] and _hands_note(): kids.append(Kit.label(_hands_note(), 19, Kit.JADE, true))
	if cur and Gems.fits(cur.id):
		if gems.piece == null or not is_same(gems.piece.it, cur): gems.pick({"it": cur, "where": "equip", "slot": slot})
		kids.append(Kit.panel(gems.fitting(cur), Kit.frame(Kit.BG2, Kit.LINE, 9, 8)))
	if slot == "main": kids.append(_arms())
	kids.append(Kit.title("In your bag", 19))
	var any := false
	for i in Game.p.bag:
		if Items.ALL[i.id].tab != "equipment" or not Hero.slots_for(i.id).has(slot): continue
		any = true
		var t := Tile.make(_item_row(i, Hero.why_not(i.id) if Hero.why_not(i.id) else Stats.summary(Items.stats_of(i))), act(func(): Hero.equip(i, s)), false, Kit.BG3)
		tipped(t, i)
		if Hero.can_wear(i.id):
			var side := [Kit.button("Try", _try_item.bind(i))]
			if slot == "main" and Items.ALL[i.id].slot == "main" and (Game.p.cls != "pirate" or Game.p.job in ["brawler", "bomber"]):
				var back := Kit.button("Back", act(Hero.set_spare.bind(i)))
				back.tooltip_text = "Carry this as your second weapon"
				side.append(back)
			kids.append(Kit.row([Kit.grow(t), Kit.col(side, 4)], 6))
		else:
			t.modulate.a = 0.5
			kids.append(t)
	if not any: kids.append(Kit.label("Nothing for this slot yet. " + ("Blacksmiths sell some." if slot in ["head", "chest", "legs", "feet", "gloves", "cape"] else "Try hidden chests, dig spots and rare monster drops."), 19, Kit.DIM, true))
	return Kit.col(kids, 7)

# ---------- Dye wardrobe ----------
var _dye_choice := ""
var _part := "outfit"     ## the piece being dyed
var _outfit_only := false
var _original: PaperDoll
const DYE_SWATCHES := {
	"": ["#ffcb73", "#99623a"],
	"dye_ember": ["#e2572c", "#6d241d"],
	"dye_frost": ["#a9dcf5", "#4c7fa8"],
	"dye_midnight": ["#8f7ce0", "#3a3358"]
}

func _compare_dyes() -> bool:
	return mode == "menu" and page == "inventory" and bag_tab == "cosmetics"

func _sync_dyes() -> void:
	_original.row = _doll.row
	_original.anim = _doll.anim
	_original.frame_override = _doll.frame_override

func _dye_name(id: String) -> String:
	return Items.ALL[id].name.trim_suffix(" Dye") if id else "Original"

## What a part is wearing, or "" for nothing. The outfit is always there, and so are a class's own hat and leggings.
func _part_item(part: String) -> String:
	if part == "outfit": return Classes.ALL[Game.p.cls].name + "'s clothes"
	if Game.p.equip.get(part): return Items.ALL[Game.p.equip[part].id].name
	return "Your own" if ResourceLoader.exists(Doll.DIR + "clothes/%s_%s/base.png" % [Game.p.cls, part]) else ""

## Your character with `dye` on the picked part, or on every part for "all".
func _dye_model(dye: Variant) -> PaperDoll:
	var model := Game.p.duplicate()
	model.dyes = Game.p.dyes.duplicate()
	model.hidden = []
	if dye != null: for k in (Items.DYE_PARTS.keys() if _part == "all" else [_part]): model.dyes[k] = dye
	if _outfit_only:
		model.equip = Game.p.equip.duplicate()
		for key in ["head", "eyes", "neck", "cape", "chest", "gloves", "legs", "feet"]:
			model.equip.erase(key)
	var doll := PaperDoll.hero(model, 160)
	doll.row = _facing
	return doll

func _dye_stage(doll: PaperDoll, heading: String, shade: String) -> Control:
	var colors: Array = DYE_SWATCHES.get(shade, DYE_SWATCHES[""])
	var stage := MarginContainer.new()
	var ring := Control.new()
	ring.mouse_filter = MOUSE_FILTER_IGNORE
	ring.draw.connect(_draw_plinth.bind(ring))
	stage.add_child(ring)
	stage.add_child(doll)
	var inner := Kit.col([Kit.label(heading, 19, Kit.DIM), Kit.grow(stage, true)], 0)
	return Kit.grow(Kit.panel(inner, Kit.frame(Kit.DARK, Color(colors[0]), 14, 12)), true)

func _apply_dye() -> void:
	for k in (Items.DYE_PARTS.keys() if _part == "all" else [_part]):
		if _part != "all" or _part_item(k): Hero.paint(k, _dye_choice)

func _swatch(id: String, tall: int) -> Control:
	var bars := []
	for shade in DYE_SWATCHES[id]:
		var bar := ColorRect.new()
		bar.color = Color(shade)
		bar.custom_minimum_size = Vector2(9, tall)
		bar.mouse_filter = MOUSE_FILTER_IGNORE
		bars.append(bar)
	return Kit.row(bars, 0)

## Pick a piece, then a color. Each piece keeps its own dye, whatever you wear there.
func _wardrobe() -> Control:
	var dyes: Dictionary = Game.p.dyes
	var parts := []
	for k in ["all"] + Items.DYE_PARTS.keys():
		var what := "Every piece at once" if k == "all" else _part_item(k)
		var pick := func():
			_part = k
			_dye_choice = dyes.get(k, "") if k != "all" else _dye_choice
			Sfx.play("click")
		var info := Kit.col([Kit.label("Everything" if k == "all" else Items.DYE_PARTS[k], 19, Kit.HOT if k == _part else Kit.INK), Kit.label(what if what else "Nothing worn", 16, Kit.DIM)], -4)
		var tile := Tile.make(Kit.row([Kit.grow(info), _swatch(dyes.get(k, ""), 26) if k != "all" else null], 6), act(pick), k == _part, Kit.BG3 if k == _part else Kit.BG2, Color.TRANSPARENT, 4)
		tile.name = "Part_" + k
		if not what: tile.modulate.a = 0.55
		parts.append(tile)
	var first := Kit.scroll(Kit.col(parts, 3), "parts")
	first.custom_minimum_size.x = 218
	first.size_flags_horizontal = SIZE_FILL
	var worn: String = dyes.get(_part, "") if _part != "all" else "?"
	var list := [Kit.title("Dyes", 21, Kit.HOT)]
	for id in DYE_SWATCHES:
		var held := Hero.count(id) if id else 1
		var status := "Wearing" if worn == id else ("Ready" if held else "Not found yet")
		var choose := func():
			_dye_choice = id
			Sfx.play("click")
		var row := Kit.row([Kit.icon(id, 34) if id else Kit.icon("leather_vest", 34), Kit.grow(Kit.col([Kit.label(_dye_name(id), 20), Kit.label(status, 17, Kit.DIM)], -3)), _swatch(id, 30)], 7)
		var tile := Tile.make(row, act(choose), id == _dye_choice, Kit.BG3 if id == _dye_choice else Kit.BG2)
		tile.name = "Dye_" + id
		list.append(tile)
	var locked := not _dye_choice.is_empty() and Hero.count(_dye_choice) == 0
	var active: bool = _dye_choice == worn
	list.append(Kit.label("Look for dyes in chests and buried treasure." if locked else "A dye never runs out. Use it on as many pieces as you like.", 18, Kit.DIM, true))
	list.append(Kit.primary("Wearing" if active else ("Preview only" if locked else ("Remove dye" if not _dye_choice else "Apply dye")), act(_apply_dye), active or locked))
	list.append(Kit.title("Companions", 21, Kit.HOT))
	for id in Items.ALL: if Items.ALL[id].has("pet"):
		var mine := Hero.count(id) > 0
		var status := "Walking with you" if Game.p.pet == id and mine else ("Waiting in your bag" if mine else "Not found yet")
		var call_ := func(): if mine: Hero.use_item({"id": id, "plus": 0})
		var pic := Kit.icon(id, 40)
		if not mine: pic.modulate = Color(0, 0, 0, 0.55)
		var tile := Tile.make(Kit.row([pic, Kit.grow(Kit.col([Kit.label(Items.ALL[id].name if mine else "?", 20), Kit.label(status, 17, Kit.DIM)], -3))], 7), act(call_), Game.p.pet == id and mine, Kit.BG2)
		tile.name = "Pet_" + id
		list.append(tile)
	var second := Kit.panel(Kit.scroll(Kit.col(list, 8), "dyes"))
	second.custom_minimum_size.x = 228
	_original = _dye_model(null)
	_doll = _dye_model(_dye_choice)
	_elapsed = 0.0
	_preview_motion(0.0)
	_sync_dyes()
	var stages := Kit.row([_dye_stage(_original, "Now", worn if worn != "?" else ""), _dye_stage(_doll, "Preview", _dye_choice)], 10)
	var switch := func():
		_outfit_only = not _outfit_only
		Sfx.play("click")
	var controls := Kit.col([_pose_bar(), Kit.button("With armor" if _outfit_only else "Without armor", act(switch))], 6)
	return Kit.row([first, second, Kit.grow(Kit.col([Kit.grow(stages, true), controls], 10))], 12)

# ---------- Inventory ----------
var _inspected := ""
var _inspected_plus := 0
var _recovered := 0.0

func _inspect_supply(id: String, plus := 0) -> void:
	_inspected = id
	_inspected_plus = plus
	_recovered = 0
	Sfx.play("click")

func _consume(id: String, plus := 0) -> void:
	var item: Variant = Hero.find({"id":id, "plus":plus})
	if item == null: return
	var use: Dictionary = Items.ALL[id].get("use", {})
	var key: String = use.keys()[0] if use else "hp"
	var before: float = Game.p[key]
	if Hero.use_item(item) and use: _recovered = Game.p[key]-before

func _materials(id: String) -> Array:
	var rows := []
	for recipe in Life.RECIPES:
		if recipe.mats.has(id):
			rows.append(Kit.row([Kit.icon(recipe.out, 28), Kit.label(Items.ALL[recipe.out].name, 20), Kit.gap(), Kit.label("%d per batch" % recipe.mats[id], 20, Kit.JADE)]))
	for kind in [["training_sword", "Weapon"], ["dynasty_khopesh", "Level 10 weapon"], ["jade_jian", "Level 24 weapon"]]:
		var ranks := range(Items.MAX_PLUS).filter(func(rank): return Items.upgrade_cost(rank, kind[0]).mats.has(id))
		if ranks.is_empty(): continue
		var low: int = ranks.front() + 1
		var high: int = ranks.back() + 1
		var need: int = Items.upgrade_cost(low-1, kind[0]).mats[id]
		var end: int = Items.upgrade_cost(high-1, kind[0]).mats[id]
		rows.append(Kit.row([Kit.icon(kind[0], 28), Kit.label("%s +%d to +%d" % [kind[1],low,high], 20), Kit.gap(), Kit.label("%d–%d per upgrade" % [need,end], 20, Kit.HOT)]))
	if rows.is_empty(): rows.append(Kit.label("Trade goods  •  Any merchant buys these", 20, Kit.HOT))
	return rows

func _supply_details(id: String, plus := 0) -> Control:
	var item: Dictionary = Items.ALL[id]
	var inst := {"id": id, "plus": plus}
	var held: Variant = Hero.find(inst)
	var count: int = held.n if held else 0
	var price := Items.sell_price(inst)
	var art := preload("res://ui/item_study.gd").new(id, _recovered > 0)
	var heading := Kit.row([Kit.title(Items.title(inst), 24, Items.color(id)), Kit.gap(), Kit.label(item.rarity.capitalize(), 20, Kit.DIM)])
	var rows := [heading, art]
	var fx := Items.effect(inst)
	if item.has("use"):
		var key: String = item.use.keys()[0]
		var res: String = "HP" if key == "hp" else Classes.ALL[Game.p.cls].resource
		var limit: float = Game.stats[key]
		var current: float = Game.p[key]
		var gain := minf(fx[key],limit-current) if count else 0.0
		var color := Color("#cc475f") if key == "hp" else Color(Classes.RESOURCES[res].color)
		rows.append(Kit.row([Kit.label("%s  %s / %s" % [res,Stats.num(current),Stats.num(limit)],22), Kit.gap(), Kit.label("Restores up to %d %s" % [fx[key],res],20,Kit.DIM)]))
		var bar := Kit.meter((current+gain)/limit,color.lightened(.4),"")
		var filled := Kit.meter(current/limit,color,"")
		filled.add_theme_stylebox_override("background",Kit.box(Color.TRANSPARENT))
		filled.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		bar.add_child(filled)
		rows.append(bar)
		var effect := "+%s %s   •   %s %s after use" % [Stats.num(gain),res,Stats.num(current+gain),res]
		if gain <= 0: effect = "Already full" if count else "None left"
		if fx.has("stats"): rows.append(Kit.label("%s for %d minutes" % [Stats.summary(fx.stats), fx.minutes], 20, Kit.HOT, true))
		var action := "Eat" if item.get("food", false) else "Drink"
		rows.append(Kit.row([Kit.label(effect,23,Kit.JADE),Kit.gap(),Kit.primary(action,act(_consume.bind(id, plus)),count == 0 or (gain<=0 and not fx.has("stats")))]))
		if _recovered > 0: rows.append(Kit.label("Restored %s %s   •   %d left" % [Stats.num(_recovered),res,count],20,Kit.HOT))
	elif item.has("box"):
		rows.append(Kit.label(item.desc, 21, Kit.INK, true))
		rows.append(Kit.label("Drag along the seal to tear it open.", 19, Kit.DIM, true))
		var tear := Kit.primary("Open it", open_box.bind(id), count == 0)
		tear.name = "OpenBox"
		rows.append(Kit.row([Kit.gap(), tear]))
	elif item.tab == "consumables":
		rows.append(Kit.label(Items.describe(id, plus), 22, Kit.INK, true))
		var on: Variant = Game.p.buffs.get(id)
		if on: rows.append(Kit.label("Working now, %d minutes left. Another starts the time over" % ceili(on.left / 60), 19, Kit.JADE, true))
		if item.has("elixir"): rows.append(Kit.label("So far: " + (Stats.summary(Game.p.elixirs) if Game.p.elixirs else "none"), 19, Kit.DIM, true))
		if item.has("purse"): rows.append(_purse_buttons(id, count))
		else: rows.append(Kit.row([Kit.gap(), Kit.primary("Drink", act(_consume.bind(id, plus)), count == 0)]))
	else:
		rows.append(Kit.label(Items.describe(id, plus),20,Kit.DIM,true))
		if plus and id in Items.RAW:
			var one := Kit.button("Work one down", act(func(): if Hero.work_down(inst): Sfx.play("chop")), count == 0)
			var all := Kit.button("All of them", act(func(): if Hero.work_down(inst, count): Sfx.play("chop")), count == 0)
			rows.append(Kit.row([Kit.label("%d ordinary each" % Items.WORTH[plus], 20, Kit.JADE), Kit.gap(), one, all]))
		if Game.p.fish.has(id): rows.append(Kit.label("Caught %d. Your biggest is %d cm" % [Game.p.fish[id].n, Game.p.fish[id].best], 20, Kit.HOT))
		if not item.has("element"): rows.append_array(_materials(item.get("rare_of", id)))
		if item.has("element") and not Gems.is_cut(id): rows.append(Kit.row([Kit.gap(), Kit.primary("Cut it", func():
			gems.raw = id
			gems.planning = false
			_trade = "gemcutting"
			go("life"), count == 0)]))
		if item.has("element"): rows.append(Kit.label("%s. %s" % [Gems.ELEMENTS[item.element].ail, Gems.ELEMENTS[item.element].does], 20, Gems.ink(item.element), true))
	rows.append(_money_line("Sell one",price))
	if count > 1: rows.append(_money_line("Stack of %d" % count,price*count))
	rows.append_array(_found_at(id, 0, 8))
	return Kit.panel(Kit.scroll(Kit.col(rows,10)),Kit.frame(Kit.BG2,Kit.BRASS,16,14))

func _purse_buttons(id: String, n: int) -> Control:
	var all := Hero.purses()
	var total: int = all.reduce(func(t, q): return t + q[1], 0)
	var one := Kit.primary("Open", pour.bind([[id, 1]]), n == 0)
	one.name = "OpenPurse"
	var stack := Kit.button("Open all %d" % n, pour.bind([[id, n]]), n < 2)
	stack.name = "OpenAll"
	var every := Kit.button("Open every purse  ×%d" % total, pour.bind(all), total == n or total < 2)
	every.name = "OpenEvery"
	return Kit.row([Kit.gap(), every, stack, one], 8)
## Empties purses and shows it happening. The coins are yours before the first one hits the table.
func pour(list: Array) -> void:
	var got := Hero.open_purses(list)
	if not got.total: return Sfx.play("deny")
	render()
	add_child(PursePour.new(got, func(): if visible: render()))

func _supplies(bag: Array) -> Control:
	var items := bag.filter(func(b): return Items.ALL[b.id].tab == bag_tab)
	if _recovered == 0 and not items.any(func(b): return b.id == _inspected and b.plus == _inspected_plus):
		_inspected = "" if items.is_empty() else items[0].id
		_inspected_plus = 0 if items.is_empty() else items[0].plus
	if _inspected == "":
		var hint := "Brew potions or cook fish on the Life page." if bag_tab == "consumables" else "Monsters and buried treasure have them."
		return Kit.panel(Kit.col([Kit.title("No " + Items.TABS[bag_tab].to_lower()), Kit.label(hint)]))
	var cards := []
	for item in items:
		var id: String = item.id
		var data: Dictionary = Items.ALL[id]
		var sub: String = _uses(id) if bag_tab == "valuables" else Items.describe(id, item.plus)
		if sub == "": sub = "Trade goods"
		var card := Tile.make(_item_row(item, sub, [Kit.label("×%d" % item.n,21,Kit.HOT)]), act(_inspect_supply.bind(id, item.plus)), id == _inspected and item.plus == _inspected_plus)
		card.name = "Supply_" + id + (str(item.plus) if item.plus else "")
		cards.append(tipped(card, item))
	if not cards: cards.append(Kit.label("No consumables left.",20,Kit.DIM))
	var list := Kit.scroll(Kit.col(cards,6),bag_tab)
	list.custom_minimum_size.x = 400
	list.size_flags_horizontal = SIZE_FILL
	return Kit.row([list,Kit.grow(_supply_details(_inspected, _inspected_plus))],14)

func _inventory() -> Control:
	var bag: Array = Game.p.bag
	var top := []
	for k in Items.TABS: top.append(Kit.toggle("%s  %d" % [Items.TABS[k], bag.reduce(func(t, b): return t + (b.n if k == "gems" else 1) * int(Items.ALL[b.id].tab == k), 0)], bag_tab == k, act(func():
		bag_tab = k
		_recovered = 0
		Sfx.play("click"))))
	top.append_array([Kit.gap(), Kit.label("No limit" if bag_tab in Items.LOOSE else "%d / %d slots" % [Hero.used(bag_tab), Hero.BAG_SLOTS]), Kit.coins(Game.p.coins)])
	if bag_tab == "gems": return Kit.col([Kit.row(top), Kit.grow(GemPouch.new(self), true)], 16)
	if bag_tab == "materials": return Kit.col([Kit.row(top), Kit.grow(MaterialShelf.new(self), true)], 16)
	if bag_tab == "cosmetics": return Kit.col([Kit.row(top), Kit.grow(_wardrobe(), true)], 16)
	if bag_tab in ["consumables","valuables"]: return Kit.col([Kit.row(top), Kit.grow(_supplies(bag),true)],16)
	var cells := []
	var detail := Kit.col([], 8)
	var inspect := func(item: Dictionary):
		for child in detail.get_children(): child.free()
		var image := Kit.icon(item.id, 96)
		image.size_flags_horizontal = SIZE_SHRINK_CENTER
		detail.add_child(image)
		detail.add_child(_card(item, false))
	for i in bag:
		if Items.ALL[i.id].tab != bag_tab: continue
		var inner := Control.new()
		inner.custom_minimum_size = Vector2(48, 48)
		inner.add_child(Kit.icon(i.id, 48))
		if i.plus:
			var pl := Kit.label("+%d" % i.plus, 19, Color("#ffe08a"))
			pl.position = Vector2(-3, -9)
			inner.add_child(pl)
		if i.n > 1:
			var n := Kit.label(str(i.n), 21)
			n.add_theme_color_override("font_outline_color", Kit.DARK)
			n.add_theme_constant_override("outline_size", 6)
			n.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
			n.grow_horizontal = GROW_DIRECTION_BEGIN
			n.grow_vertical = GROW_DIRECTION_BEGIN
			n.offset_bottom = 7
			inner.add_child(n)
		var t := Tile.make(inner, act(Hero.equip.bind(i)), false, Kit.BG2, Items.color(i.id).darkened(0.25), 6)
		if not Hero.can_wear(i.id): t.modulate.a = 0.5
		t.mouse_entered.connect(inspect.bind(i))
		t.focus_entered.connect(inspect.bind(i))
		if cells.is_empty(): inspect.call(i)
		cells.append(t)
	if cells.is_empty():
		detail.add_child(Kit.label("No items in this category.", 21, Kit.DIM, true))
	for n in Hero.BAG_SLOTS - Hero.used(bag_tab):
		var e := Panel.new()
		e.custom_minimum_size = Vector2(70, 66)
		e.add_theme_stylebox_override("panel", Kit.frame(Kit.DARK, Kit.BG2, 0, 0))
		cells.append(e)
	var hint := "Click to equip."
	var side := Kit.panel(Kit.scroll(detail, "inspect"), Kit.frame(Kit.BG2, Kit.LINE, 16, 16))
	side.custom_minimum_size.x = 314
	var grid := Kit.grid(cells, 10, 5)
	grid.size_flags_vertical = SIZE_SHRINK_BEGIN
	var content := Kit.row([Kit.scroll(grid, "bag"), side], 12)
	return Kit.col([Kit.row(top), Kit.grow(content, true), Kit.label(hint, 19, Kit.DIM)], 12)

# ---------- Skills ----------
var _skill_id := ""
var _advanced := true     ## showing the tier 2 class's skills
var _skill_type := "active"
const TYPE_ICONS := {"active": "spell_power", "passive": "iron_skin", "party": "blessing", "utility": "fleet_foot"}

func _skill_pick(kind: String, id: String) -> void:
	_skill_type = kind
	_skill_id = id
	Sfx.play("click")
	render()

## Three columns: kinds of skill, the skills of that kind, and the one you picked.
func _skills() -> Control:
	var c: Dictionary = Classes.ALL[Game.p.cls].duplicate()
	var job: String = Game.p.job
	if job == "": _advanced = false
	if _advanced: c.skills = Jobs.ALL[job].skills
	var types := Classes.TYPES.keys().filter(func(kind): return c.skills.any(func(id): return Classes.SKILLS[id].type == kind))
	if _skill_type not in types: _skill_type = types[0]
	var of := func(kind: String) -> Array: return c.skills.filter(func(id): return Classes.SKILLS[id].type == kind)
	if _skill_id not in c.skills or Classes.SKILLS[_skill_id].type != _skill_type: _skill_id = of.call(_skill_type)[0]
	var n: int = Game.p.sp
	var kinds := []
	if job:
		for deep in [true, false]:
			var b := Kit.toggle(Jobs.ALL[job].name if deep else Classes.ALL[Game.p.cls].name, _advanced == deep, act(func():
				_advanced = deep
				Sfx.play("click")))
			b.name = "Tier_2" if deep else "Tier_1"
			kinds.append(b)
	elif Jobs.ready(Game.p):
		var b := Kit.primary("Advance", func(): open("advance"))
		b.name = "Advance"
		kinds.append(b)
	for kind in types:
		var mine: Array = of.call(kind)
		var on: bool = kind == _skill_type
		var learned: int = mine.filter(func(id): return Game.p.skills.get(id, 0) > 0).size()
		var info := Kit.col([Kit.title(Classes.TYPES[kind], 20, Kit.HOT if on else Kit.INK), Kit.label("%d of %d" % [learned, mine.size()], 18, Kit.DIM)], 0)
		var card := Tile.make(Kit.row([Kit.icon(TYPE_ICONS[kind], 32), Kit.grow(info)], 8), _skill_pick.bind(kind, mine[0]), on, Kit.BG3 if on else Kit.BG2)
		card.name = "Kind_" + kind
		kinds.append(card)
	kinds.append(Kit.panel(Kit.col([Kit.title(str(n), 30, Kit.HOT if n else Kit.DIM), Kit.label("skill point" if n == 1 else "skill points", 18, Kit.DIM)], 0), Kit.box(Kit.DARK)))
	var first := Kit.col(kinds, 9)
	first.custom_minimum_size.x = 142
	var cards := []
	for id in of.call(_skill_type):
		var rank: int = Game.p.skills.get(id, 0)
		var data := Classes.face(id, rank)
		var key: int = Game.p.binds.find(id)
		var tag := "Mastered" if Classes.mastered(id, rank) else "Rank %d / %d" % [rank, data.max] if rank else "Not learned"
		if key >= 0: tag += "   Key %s" % _key_name(key)
		var info := Kit.col([Kit.title(data.name, 20), Kit.label(tag, 18, Kit.HOT if rank else Kit.DIM)], 1)
		var card := Tile.make(Kit.row([Kit.icon(Classes.picture(id, rank), 44), Kit.grow(info)]), _skill_pick.bind(_skill_type, id), id == _skill_id)
		card.name = "Skill_" + id
		cards.append(card)
	var second := Kit.col(cards, 9)
	second.custom_minimum_size.x = 252
	return Kit.row([first, second, Kit.grow(_skill_card(_skill_id, c.resource))], 12)

func _key_name(i: int) -> String: return ("Alt " if i >= Hero.KEYS else "") + str(i % Hero.KEYS + 1)

func _skill_card(id: String, res: String) -> Control:
	var r: int = Game.p.skills.get(id, 0)
	var s := Classes.face(id, r)
	var effect := func(k: int) -> String:
		if k == 0: return "Unlearned"
		if s.has("effect") and s.type == "active": return s.effect
		if s.type == "active":
			var hits: int = {"whirlwind": 4, "arrow_rain": 6}.get(id, Classes.face(id, k).get("times", 1))
			var power := "%d%% attack" % roundi(Classes.skill_power(id, k) * 100)
			return power if hits == 1 else "%d × %s" % [hits, power]
		if s.type == "utility": return s.effect
		var d := {}
		for m in s.mods: d[m] = s.mods[m] * k
		var more := Jobs.gives(id, k) if Jobs.SKILLS.has(id) else ""
		return "\n".join([Stats.summary(d), more].filter(func(q): return q != ""))
	var top := [Kit.title(s.name, 25, Kit.HOT), Kit.gap()]
	if s.type == "active":
		top.append(Kit.label("%d %s" % [s.cost, res], 21, Color(Classes.RESOURCES[res].color)))
		top.append(Kit.label("•  %ss cooldown" % Stats.num(s.cd), 20, Kit.DIM))
	elif s.type == "utility": top.append(Kit.label("Free" + ("  •  %ss cooldown" % Stats.num(s.cd) if s.cd else ""), 20, Kit.JADE))
	else: top.append(Kit.label("You and friends within %d m" % Hero.AURA if s.type == "party" else "Passive", 20, Kit.JADE))
	var ranks := []
	for k in [r, r + 1]:
		var text: String = effect.call(k) if k <= Classes.cap(id) else "Nothing more to learn"
		var heading := "Current" if k == r else "Next"
		var value := Kit.label(text, 21, Kit.INK if k == r else Kit.HOT, true)
		ranks.append(Kit.grow(Kit.panel(Kit.col([Kit.label(heading, 18, Kit.DIM), value], 1), Kit.box(Kit.BG3))))
	var actions := []
	if s.type == "utility": actions.append(Kit.grow(Kit.label(s.key, 20, Kit.HOT, true)))
	if Classes.bindable(id) and r:
		actions.append(Kit.label("Key", 19, Kit.DIM))
		var rows := []
		for bar in Hero.BARS:
			var row := [Kit.label("Alt" if bar else "", 17, Kit.DIM)]
			row[0].custom_minimum_size.x = 26
			for k in Hero.KEYS:
				var i: int = k + bar * Hero.KEYS
				var b := Kit.toggle(str(k + 1), Hero.bound(i) == id, act(func(): Hero.bind(id, i)))
				b.name = "Key_%d" % (i + 1)
				b.custom_minimum_size.x = 36
				row.append(b)
			rows.append(Kit.row(row, 5))
		actions.append(Kit.col(rows, 4))
	actions.append(Kit.gap())
	if r < Classes.cap(id):
		var up := Kit.primary("Master" if r == s.max else "Rank up" if r else "Learn", act(func(): Hero.learn(id)), Game.p.sp <= 0)
		up.name = "RankUp"
		actions.append(up)
	var study := preload("res://ui/skill_study.gd").new(id)
	var e: String = s.get("element", "")
	var fed := Gems.tally(Hero.arm("main"), e) if e else 0
	var bond: Control = Kit.row([GemBench.chip(e, 19), Kit.label("Your gems add %d%%" % roundi(100 * Gems.resonance(fed) - 100) if fed else "%s gems in your weapon make it stronger" % Items.ALL[Gems.ELEMENTS[e].gem].name, 19, Kit.JADE if fed else Kit.DIM)], 9) if e else null
	var track := [Kit.label("Mastered" if Classes.mastered(id, r) else "Rank %d / %d" % [r, s.max], 20, Kit.HOT if Classes.mastered(id, r) else Kit.DIM)]
	for i in s.max:
		var pip := Panel.new()
		pip.custom_minimum_size.y = 10
		pip.size_flags_vertical = SIZE_SHRINK_CENTER
		pip.add_theme_stylebox_override("panel", Kit.box(Kit.HOT if i < r else Kit.DARK, Kit.BRASS if i <= r else Kit.LINE, 1, 0, 0))
		track.append(Kit.grow(pip))
	var peak: Control = null
	if Classes.SKILLS[id].has("master") and not Classes.mastered(id, r): # what it turns into, so you know what you're saving for
		var q: Dictionary = Classes.SKILLS[id].merged(Classes.SKILLS[id].master, true)
		peak = Kit.panel(Kit.row([Kit.icon(id + "_mastery", 38), Kit.grow(Kit.col([Kit.row([Kit.label("Mastery: %s" % q.name, 20, Kit.HOT), Kit.gap(), Kit.label("One more point" if r == s.max else "After rank %d" % s.max, 17, Kit.DIM)]), Kit.label("%s. %s" % [("%d × %d%% attack" % [q.times, roundi(q.power * 100)] if q.has("times") else "%d%% attack" % roundi(q.power * 100)), q.desc], 18, Kit.INK if r == s.max else Kit.DIM, true)], 0))], 10), Kit.box(Kit.DARK, Kit.BRASS if r == s.max else Kit.LINE, 1, 10, 6))
		peak.name = "Mastery"
	var content := Kit.col([Kit.row(top), study, Kit.label(s.desc, 22, Kit.INK, true), bond, Kit.row(track, 6), Kit.row(ranks), peak, Kit.row(actions, 5)], 7 if peak else 16)
	return Kit.panel(content, Kit.frame(Kit.BG2, Kit.BRASS, 16, 14))

# ---------- Life skills ----------
var _trade := "lumberjacking"
var _well := "well" ## which side of the Worship Well you used last

## Every life skill at a glance, grouped by kind: a picture, your level, and how far along it is. Hover for the numbers.
func _skills_panel() -> Control:
	var kids := []
	var total := 0
	for g in Life.GROUPS:
		kids.append(Kit.title(g, 18, Kit.HOT))
		var cells := []
		for k in Life.GROUPS[g]:
			var data: Dictionary = Game.p.life[k]
			var target := Life.need(data.lv)
			total += data.lv
			var pick := func():
				_trade = k
				_choose_brew(_first_recipe(k))
				Sfx.play("click")
				render()
			var level := Kit.label(str(data.lv), 30, Kit.HOT if k == _trade else Kit.INK)
			level.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			var bar := ProgressBar.new()
			bar.max_value = target
			bar.value = data.exp
			bar.show_percentage = false
			bar.custom_minimum_size.y = 6
			bar.mouse_filter = MOUSE_FILTER_IGNORE
			bar.add_theme_stylebox_override("background", Kit.box(Kit.DARK, Color.TRANSPARENT, 0, 0, 0))
			bar.add_theme_stylebox_override("fill", Kit.box(Color("#5faf6a"), Color.TRANSPARENT, 0, 0, 0))
			var card := Tile.make(Kit.col([Kit.row([Kit.icon(Life.ALL[k].get("icon", k), 32), Kit.grow(level)], 4), bar], 4), pick, k == _trade, Kit.BG3 if k == _trade else Kit.BG2, Color.TRANSPARENT, 6)
			card.name = "Trade_" + k
			card.custom_minimum_size.x = 96
			card.tooltip_text = "%s, level %d\n%d / %d XP\n%d XP to go" % [Life.ALL[k].name, data.lv, data.exp, target, target - data.exp]
			cells.append(card)
		kids.append(Kit.grid(cells, 3, 6))
	kids.append(Kit.grow(Control.new(), true))
	var now: Dictionary = Game.p.life[_trade]
	kids.append(Kit.panel(Kit.col([Kit.row([Kit.label(Life.ALL[_trade].name, 21, Kit.HOT), Kit.gap(), Kit.label("Lv. %d" % now.lv, 20)]), Kit.meter(float(now.exp) / Life.need(now.lv), Color("#498557"), "%d / %d XP" % [now.exp, Life.need(now.lv)])], 3), Kit.box(Kit.BG2, Color.TRANSPARENT, 0, 9, 6)))
	kids.append(Kit.panel(Kit.row([Kit.label("Total level", 20, Kit.DIM), Kit.gap(), Kit.label(str(total), 26, Kit.HOT)]), Kit.box(Kit.DARK, Kit.BRASS, 2, 10, 4)))
	var out := Kit.panel(Kit.col(kids, 7), Kit.frame(Kit.BG, Kit.LINE, 10, 8))
	out.custom_minimum_size.x = 326
	return out

func _life() -> Control:
	var list := _skills_panel()
	if _trade == "agility": return Kit.row([list, Kit.grow(_agility())], 12)
	if _trade == "devotion": return Kit.row([list, Kit.grow(DevotionPage.new(self, false))], 12)
	if _trade == "gemcutting": return Kit.row([list, Kit.grow(gems.cutting())], 12)
	if not Life.ALL[_trade].has("node"): return Kit.row([list, Kit.grow(_cauldron())], 12)
	var l: Dictionary = Life.ALL[_trade]
	var s: Dictionary = Game.p.life[_trade]
	var left: int = Life.need(s.lv) - s.exp
	var art := preload("res://ui/gather_study.gd").new(_trade)
	var reward: String = l.get("item", "coin_2")
	var yield_text: String = "%s   (%d held)" % [Items.ALL[reward].name, Hero.count(reward)] if l.has("item") else "Coins and buried loot"
	var scene := Kit.col([
		Kit.title(l.node, 22, Kit.HOT),
		Kit.panel(art, Kit.frame(Kit.DARK, Kit.BRASS, 6, 6)),
		Kit.label(l.where, 19, Kit.DIM, true),
		Kit.row([Kit.icon(reward, 32), Kit.label(yield_text, 20)])
	], 9)
	var bonus := "Double yield" if l.has("item") else "Extra loot"
	var rows := [Kit.title("%s   Lv. %d" % [l.name, s.lv], 21), Kit.label("%d XP to level %d" % [left, s.lv+1], 21, Kit.JADE)]
	for pair in [["Gather time", "%.2f s" % art.duration], ["XP per gather", "+%d" % l.exp], ["Gathers to level", str(ceili(float(left)/l.exp))]]:
		rows.append(Kit.row([Kit.label(pair[0], 20, Kit.DIM), Kit.gap(), Kit.label(pair[1], 21)]))
	rows.append(Kit.title("Next level", 19, Kit.HOT))
	for pair in [["Speed bonus", Life.speed(s.lv)-1, Life.speed(s.lv+1)-1], [bonus, Life.double(s.lv), Life.double(s.lv+1)], ["Or three", Life.double(s.lv)*Life.triple(s.lv), Life.double(s.lv+1)*Life.triple(s.lv+1)], ["A Superior find", Life.superior(s.lv), Life.superior(s.lv+1)], ["A Perfect find", Life.perfect(s.lv), Life.perfect(s.lv+1)]]:
		if _trade == "fishing" and pair[0].begins_with("A "): continue
		var value := ("%d%%" if pair[1] >= 0.1 or pair[1] == 0 else "%.1f%%") % (pair[1]*100)
		var next := ("%d%%" if pair[2] >= 0.1 or pair[2] == 0 else "%.1f%%") % (pair[2]*100)
		rows.append(Kit.row([Kit.label(pair[0], 19, Kit.DIM), Kit.gap(), Kit.label(value, 20), Kit.label(">", 18, Kit.DIM), Kit.label(next, 20, Kit.JADE)]))
	rows.append(Kit.label("Those are for the easiest: %s. Harder ones start lower, and everything you've outgrown goes faster." % l.node.to_lower(), 17, Kit.DIM, true))
	rows.append(Kit.label("Golden nodes are Superior and give triple. And every so often, one gets up.", 17, Kit.HOT, true))
	return Kit.row([list, Kit.panel(scene), Kit.grow(Kit.panel(Kit.scroll(Kit.col([Kit.col(rows, 9), Kit.title("Everything you can work on", 19, Kit.HOT), _tiers(_trade, s.lv)], 9), "tiers"), null))], 12)

## Agility isn't worked at a node: it comes from running courses.
func _agility() -> Control:
	var s: Dictionary = Game.p.life.agility
	var rows := [Kit.row([Kit.icon("agility", 96), Kit.col([Kit.title("Agility   Lv. %d" % s.lv, 26, Kit.HOT), Kit.label("%d XP to level %d" % [Life.need(s.lv) - s.exp, s.lv + 1], 21, Kit.JADE)], 2)], 18),
		Kit.label("Run a course from start to vault to earn it, alone or with your party. Higher levels make traps miss you more often, in dungeons too, and improve course treasures.", 20, Kit.INK, true)]
	for q in [["Traps miss you", Life.dodge(s.lv), Life.dodge(s.lv + 1)], ["Course treasure is worth", Life.haul(s.lv) - 1, Life.haul(s.lv + 1) - 1], ["Something extra in each treasure", Life.extra(s.lv), Life.extra(s.lv + 1)]]:
		rows.append(Kit.row([Kit.label(q[0], 20, Kit.DIM), Kit.gap(), Kit.label("%d%%" % roundi(q[1] * 100), 21), Kit.label(">", 18, Kit.DIM), Kit.label("%d%%" % roundi(q[2] * 100), 21, Kit.JADE)]))
	rows.append(Kit.title("Courses", 21, Kit.HOT))
	for c in Spoils.COURSES:
		var mine: Dictionary = Game.p.delves.get(c, {"clears": 0, "best": 0.0})
		rows.append(Kit.row([Kit.grow(Kit.col([Kit.label(WorldMap.info(c).NAME, 21), Kit.label({"course": "The pyramid's front door, east in the Sunscar", "canopy": "Between Whispering Bamboo and the Gnarled Weald, in the Jadewood"}[c], 18, Kit.DIM)], -2)), Kit.label("Finished %d times, best %s" % [mine.clears, Delve.clock_text(mine.best)] if mine.clears else "Not finished yet", 20, Kit.JADE if mine.clears else Kit.DIM)]))
	return Kit.panel(Kit.scroll(Kit.col(rows, 14)))

var _recipe := 0
var _batch := 1
var _made := 0

func _first_recipe(skill: String) -> int:
	for i in Life.RECIPES.size(): if Life.RECIPES[i].skill == skill: return i
	return 0

func _choose_brew(index: int) -> void:
	_recipe = index
	_rare = false
	_batch = 1
	_made = 0

func _set_batch(n: int) -> void:
	_batch = n
	_made = 0

## What a batch uses up, with the rare fish in place of the ordinary one if you asked for that.
func _costs(r: Dictionary, n: int) -> Dictionary:
	var out := {}
	for id in r.mats: out[Life.RARE_FISH[id] if _rare and Life.RARE_FISH.has(id) else id] = r.mats[id] * n
	return out

func _yield_limit(recipe: Dictionary) -> int:
	var limit := 2147483647
	var one := _costs(recipe, 1)
	for id in one: limit = mini(limit, Hero.count(id) / one[id])
	return limit

func _brew_block(r: Dictionary, n: int) -> String:
	if Game.p.life[r.skill].lv < r.level: return "Requires %s level %d" % [Life.ALL[r.skill].name, r.level]
	if r.skill == "carpentry" and not House.at_bench("carpentry"): return "Go to a carpentry table. There's one in Greenhollow"
	if n < 1 or n > _yield_limit(r): return "Missing materials" if r.skill == "carpentry" else "Missing ingredients"
	if not Hero.full(r.out) or Hero.find({"id":r.out}) != null: return ""
	var costs := _costs(r, n)
	for id in costs:
		if Items.ALL[id].tab == Items.ALL[r.out].tab and Hero.count(id) == costs[id]: return ""
	return "Your %s tab is full" % Items.TABS[Items.ALL[r.out].tab].to_lower()

var _rare := false          ## cook with the rare fish
var _game: CraftGame        ## the minigame, while it's running
var _made_plus := 0

func _cauldron() -> Control:
	var cards := []
	var lv: int = Game.p.life[_trade].lv
	for i in Life.RECIPES.size():
		var recipe: Dictionary = Life.RECIPES[i]
		if recipe.skill != _trade: continue
		var note := "%d in bag" % Hero.count(recipe.out)
		var locked: bool = lv < recipe.level
		if locked: note = "%s Lv. %d" % [Life.ALL[_trade].name, recipe.level]
		var info := Kit.col([Kit.label(Items.ALL[recipe.out].name, 19), Kit.label(note, 17, Kit.DIM)], -2)
		var card := Tile.make(Kit.row([Kit.icon(recipe.out, 34), Kit.grow(info)], 7), act(_choose_brew.bind(i)), i == _recipe, Kit.BG3 if i == _recipe else Kit.BG2, Color.TRANSPARENT, 5)
		card.name = "Recipe_" + recipe.out
		if locked: card.modulate.a = 0.6
		cards.append(card)
	var shelf := Kit.scroll(Kit.col(cards, 4), "recipes" + _trade)
	shelf.custom_minimum_size.x = 236
	shelf.size_flags_horizontal = SIZE_FILL
	var r: Dictionary = Life.RECIPES[_recipe]
	var fish := Life.fish_in(r)
	if fish == "": _rare = false
	var limit := _yield_limit(r)
	_batch = clampi(_batch, 1, maxi(1, limit))
	var cook := _trade == "cooking"
	var saw := _trade == "carpentry"
	var many: int = r.get("n", 1)
	var plain := 2 if _rare else 0
	var best := 3 if _rare else 1
	var head := Kit.col([Kit.title(Items.title({"id": r.out, "plus": plain}), 24, Kit.HOT), Kit.label(Items.describe(r.out, plain), 19, Kit.INK, true), Kit.label("Makes %d at a time" % many if saw else "%s: %s" % [Items.QUALITY["food" if cook else "brew"][best], Items.describe(r.out, best)], 18, Kit.JADE, true)], 2)
	if _game: return Kit.row([shelf, Kit.grow(Kit.panel(Kit.col([head, _game, Kit.row([Kit.gap(), Kit.button("Stop", act(func(): _game = null))])], 12)))], 12)
	var art: Control = preload("res://ui/item_study.gd").new(r.out, _made > 0) if saw else preload("res://ui/cookfire.gd").new(r.out, _made > 0) if cook else preload("res://ui/cauldron.gd").new(r.out, _made > 0)
	var craft: String = Life.ALL[_trade].name
	var blocked := _brew_block(r, _batch)
	var amounts := Kit.row([Kit.label("Uses", 19, Kit.DIM), Kit.grow(_mats_wrapped(_costs(r, _batch)))], 10)
	var controls := Kit.row([Kit.label("Batch", 20, Kit.DIM), Kit.button("-", act(_set_batch.bind(_batch-1)), _batch == 1), Kit.label("%d" % _batch, 23), Kit.button("+", act(_set_batch.bind(_batch+1)), _batch >= limit), Kit.button("Max", act(_set_batch.bind(limit)), _batch >= limit), Kit.gap(), Kit.label("+%d %s XP" % [roundi(r.exp*_batch*(1.0 + House.bonus(_trade))*(1.0 + Devotion.perk("craft"))), craft], 19, Kit.JADE)], 7)
	var verb: String = Life.ALL[_trade].verb
	var quick := Kit.button("Quick " + verb.to_lower(), act(_brew.bind(r, plain)), blocked != "")
	quick.tooltip_text = "Skip the minigame for an ordinary batch"
	quick.visible = not saw
	var go_ := Kit.primary(verb, act(_brew.bind(r)) if saw else _play.bind(r), blocked != "")
	go_.name = "Craft"
	var content := [head, art, amounts]
	if fish:
		var rare: String = Life.RARE_FISH[fish]
		content.append(Kit.row([Kit.icon(rare, 28), Kit.label("%s  %d held" % [Items.ALL[rare].name.trim_prefix("Raw "), Hero.count(rare)], 19, Items.color(rare)), Kit.gap(), Kit.toggle("Use it" if not _rare else "Using it", _rare, act(func():
			_rare = not _rare
			_made = 0
			Sfx.play("click")))], 8))
	content.append_array([controls, Kit.row([Kit.label(blocked, 19, Kit.BAD) if blocked and not _made else (Kit.label("%s %d %s" % ["Made" if saw else ("Cooked" if cook else "Brewed"), _made * many, Items.title({"id": r.out, "plus": _made_plus})], 20, Kit.HOT) if _made else null), Kit.gap(), quick, go_], 10)])
	return Kit.row([shelf, Kit.grow(Kit.panel(Kit.scroll(Kit.col(content, 11))))], 12)

func _mats_wrapped(m: Dictionary) -> Control:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 14)
	for id in m: flow.add_child(tipped(Kit.row([Kit.icon(id, 24), Kit.label("%s %d/%d" % [Items.ALL[id].name, Hero.count(id), m[id]], 19, Kit.GOOD if Hero.count(id) >= m[id] else Kit.BAD)], 5), {"id": id}))
	return flow

## Starts the hands-on part.
func _play(r: Dictionary) -> void:
	if _brew_block(r, _batch): return
	get_viewport().gui_release_focus()
	_game = CraftGame.new(r.skill, Game.p.life[r.skill].lv - r.level)
	_game.done.connect(func(score: float, perfect: bool):
		_game = null
		_brew(r, (3 if perfect else 2) if _rare else int(perfect), score)
		render())
	Sfx.play("click")
	render()

## Everything this skill can work on, and the level each needs.
func _tiers(trade: String, lv: int) -> Control:
	var rows := []
	for k in Life.tiers(trade):
		var t: Dictionary = Life.NODES[k]
		var can: bool = lv >= t.need
		var lines := [Kit.label("%s   +%d XP" % [t.node, t.exp], 18, Kit.INK if can else Kit.DIM), Kit.label(t.where, 15, Kit.DIM, true)]
		if trade == "fishing":
			var seen := []
			for id in [t.item, t.rare]: if Game.p.fish.has(id): seen.append("%s: best %d cm" % [Items.ALL[id].name.trim_prefix("Raw "), Game.p.fish[id].best])
			if seen: lines.append(Kit.label("   ".join(seen), 15, Kit.HOT, true))
		var level := Kit.label(str(t.need), 22, Kit.JADE if can else Kit.DIM)
		level.custom_minimum_size.x = 24
		rows.append(Kit.panel(Kit.row([level, Kit.icon(t.get("item", "lapis_scarab" if t.need >= 10 else "worn_idol"), 26), Kit.grow(Kit.col(lines, -3))], 7), Kit.box(Kit.BG3 if can else Kit.BG, Color.TRANSPARENT, 0, 7, 3)))
	return Kit.col(rows, 4)

## Makes the batch. `plus` is how good it came out, and `score` from the minigame adds up to 25% XP.
func _brew(r: Dictionary, plus := 0, score := 0.0) -> void:
	if _brew_block(r, _batch): return
	var costs := _costs(r, _batch)
	Hero.take_mats(costs)
	if not Hero.add_item(r.out, _batch * r.get("n", 1), plus):
		for id in costs: Hero.add_item(id, costs[id])
		Sfx.play("deny")
		return
	_made = _batch
	_made_plus = plus
	_batch = 1
	Hero.gain_life(r.skill, roundi(r.exp*_made * (1.0 + 0.25 * score + House.bonus(r.skill))))
	Sfx.play("chop" if r.skill == "carpentry" else "drink")

# ---------- Bestiary ----------
func _bestiary() -> Control:
	var list := []
	for k in Monsters.ALL:
		var d := PaperDoll.beast(k, 1, 72)
		d.crop = Rect2(0.15, 0.3, 0.7, 0.7)
		list.append(Tile.make(Kit.row([d, Kit.grow(Kit.col([Kit.label(Monsters.ALL[k].name), Kit.label("Level %d" % Monsters.ALL[k].level, 18, Kit.DIM)], 0)), Kit.label(Monsters.RANKS[Hero.rank_of(k)].name, 25, Color("#cdb8ff"))]), act(func():
			beast = k
			Sfx.play("click")), beast == k, Kit.BG2, Color.TRANSPARENT, 4))
	var side := Kit.scroll(Kit.col(list, 6), "beasts")
	side.custom_minimum_size.x = 280
	side.size_flags_horizontal = SIZE_FILL
	var m: Dictionary = Monsters.ALL[beast]
	var b: Dictionary = Game.p.best[beast]
	var r := Hero.rank_of(beast)
	var nx: Dictionary = Monsters.RANKS[r + 1] if r + 1 < Monsters.RANKS.size() else {}
	var stats := []
	for q in [["Level", m.level], ["HP", m.hp], ["Attack", m.atk], ["Defense", m.def], ["EXP", m.exp], ["Speed", m.speed]]:
		var cell := Kit.col([Kit.label(q[0], 18, Kit.DIM), Kit.label(Stats.num(q[1]), 25)], -3)
		stats.append(Kit.grow(Kit.panel(cell, Kit.box(Kit.BG2, Color.TRANSPARENT, 0, 9, 3))))
	var study := preload("res://ui/beast_study.gd").new(beast)
	var details := Kit.col([
		Kit.title(m.name, 26), Kit.row(Monsters.TAGS[beast].map(func(t): return Kit.panel(Kit.label(Devotion.KINDS[t].name, 17, Kit.JADE), Kit.box(Kit.BG3, Color.TRANSPARENT, 0, 8, 1))), 6), Kit.grid(stats, 3, 5),
		Kit.row([Kit.label("Coins", 20, Kit.DIM), Kit.coins(m.coins[0], 20), Kit.label("to", 20, Kit.DIM), Kit.coins(m.coins[1], 20)], 8),
		Kit.row([Kit.label("Windup", 19, Kit.HOT), Kit.label("Release" if m.has("shoots") else "Strike", 19, Kit.BAD), Kit.label("Recovery", 19, Kit.JADE)], 20),
		Kit.label(study.field_note(), 19, Kit.DIM, true)
	], 7)
	var nature: Dictionary = Monsters.NATURE[beast]
	var bites := []
	for e in [nature.get("hits", "")] + nature.get("moves", {}).values(): if e and not e in bites: bites.append(e)
	var kinds: Array = Monsters.SHADES.get(beast, []).filter(func(s): return s.has("name"))
	for s in kinds:
		var who := Kit.label(s.name, 18, Color(s.color))
		who.custom_minimum_size.x = 116
		details.add_child(Kit.row([who, Kit.label("Attack", 16, Kit.HOT), GemBench.chip(s.hits, 16), Kit.label("Weak", 16, Kit.GOOD)] + s.weak.map(func(e): return GemBench.chip(e, 16)), 6))
	for q in [] if kinds else [["Weak to", nature.get("weak", []), Kit.GOOD], ["Resists", nature.get("strong", []), Kit.BAD], ["Attacks with", bites, Kit.HOT]]:
		if q[1]: details.add_child(Kit.row([Kit.label(q[0], 19, q[2])] + q[1].map(func(e): return GemBench.chip(e, 18)), 8))
	var top := Kit.row([study, Kit.grow(details)], 16)
	var ranks := []
	for i in Monsters.RANKS.size(): ranks.append(Kit.panel(Kit.label(Monsters.RANKS[i].name, 19, Kit.DARK if i == r else (Kit.INK if i < r else Color("#8f7b94"))), Kit.box(Kit.PURPLE if i == r else (Kit.BG3 if i < r else Kit.BG2), Color.TRANSPARENT, 0, 10, 2)))
	var at: int = Monsters.RANKS[r].at
	var kids := [top, Kit.title("Mastery", 19), Kit.row(ranks, 4), Kit.meter(float(b.exp - at) / (nx.at - at) if nx else 1.0, Color("#7d5fd0"), "%d / %d rank EXP" % [b.exp, nx.at] if nx else "Mastered"),
		Kit.row([Kit.label("+%d%% coins" % Hero.coin_bonus(beast), 20, Kit.GOOD), Kit.label("%d defeated.%s" % [b.kills, " Next rank: +%d%%." % ((r + 1) * Monsters.COIN_PER_RANK) if nx else ""], 20)], 6), Kit.title("Drops", 19)]
	if b.get("superior", 0): kids.insert(5, Kit.label("%d of those were Superior" % b.superior, 19, Kit.HOT))
	var drops := []
	drops.append([Devotion.bone_of(beast), "Always", "%d" % Devotion.pile(beast, m.level) if Devotion.pile(beast, m.level) > 1 else ""])
	for d in m.drops: drops.append([d.id, "%d%%" % roundi(d.rate * 100), ""])
	drops.append([Outfits.fit(m.rare), "1 in %d" % roundi(1 / Monsters.RARE_RATE / Monsters.luck_of(beast)), "Rare"])
	drops.append([Outfits.fit(m.superRare), "1 in %d" % roundi(1 / Monsters.SUPER_RATE / Monsters.luck_of(beast)), "Super rare"])
	for d in drops:
		var found: int = b.found.get(Items.ALL[d[0]].get("kin", d[0]), 0)
		var f := Kit.label("Found %d" % found if found else "Not found", 19, Kit.DIM)
		f.custom_minimum_size.x = 100
		f.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		kids.append(tipped(Kit.panel(Kit.row([Kit.icon(d[0]), Kit.grow(Kit.row([_item_label({"id": d[0]}), Kit.label(d[2], 18, Kit.DIM)])), Kit.label(d[1], 20), f])), {"id": d[0]}))
	kids.append(Kit.panel(Kit.row([Kit.icon("ruby", 26), Kit.grow(Kit.label("A raw gem of any kind", 20)), Kit.label("%d%%" % roundi(100 - 100 * Gems.BOSS.reduce(func(k, q): return k * (1 - q), 1.0)) if m.has("boss") else "1 in %d" % roundi(1 / Gems.MOB), 19)]), Kit.box(Kit.BG2, Color.TRANSPARENT, 0, 9, 3)))
	if m.has("layers"): kids.append(Kit.label("About 1 in %d of the things you gather gets up as one of these, as strong as the node was hard. It has 3 to 5 layers. Empty its health, then work it like a node before it recovers. The last one leaves a pile of what it was made of, Superior pieces and %s XP." % [roundi(1 / Life.WAKES), " or ".join(Life.ALL.keys().filter(func(k): return Monsters.RISEN.has(k) and Monsters.RISEN[k][0] == beast).map(func(k): return Life.ALL[k].name))], 19, Kit.HOT, true))
	elif beast in Spoils.ENCORES: kids.append(Kit.label("It only gets up after the last boss of Tier V is down. Beating it rolls the dungeon's chest again at %.1f times the odds, and it has a companion and two stickers of its own." % Spoils.ENCORE_CHEST, 19, Kit.HOT, true))
	else: kids.append(Kit.label("1 in %d %ss is Superior: a level higher, another color, and three times the EXP, coins and drops." % [roundi(1 / Monsters.SUPERIOR_RATE), m.name.trim_prefix("The ")], 19, Kit.HOT, true))
	if not m.has("boss"):
		kids.append(Kit.title("Rare drop table", 19))
		kids.append(Kit.label("Any monster except a boss can drop these.", 18, Kit.DIM))
		for q in Treasure.TABLE + [["elixir_atk", 0]]:
			var elixir: bool = Items.ALL[q[0]].has("elixir")
			var line := Kit.row([Kit.icon(q[0], 26), Kit.grow(Kit.label("A random stat elixir", 20, Items.color(q[0])) if elixir else _item_label({"id": q[0]}, 20)), Kit.label("1 in %d" % (roundi(1 / Treasure.ELIXIR) if elixir else Treasure.odds(q[0])), 19)])
			kids.append(tipped(Kit.panel(line, Kit.box(Kit.BG2, Color.TRANSPARENT, 0, 9, 3)), {"id": q[0]}))
	return Kit.row([side, Kit.scroll(Kit.col(kids, 6), "entry" + beast)], 16)

# ---------- Settings ----------
func _settings() -> Control:
	return preload("res://ui/preferences.gd").new("Save + Quit", func():
		close()
		quit_requested.emit(), unstick)

## For when you've ended up somewhere you can't get out of.
func unstick() -> void:
	close()
	Game.player.unstick()

# ---------- Map ----------
var _world_map := false
var _map_id := ""
var _map_zoom := 2.0
var _map_middle: Variant = null
var _view: MapView

var _refit := false
func _map() -> Control:
	if _refit: _map_middle = null
	_refit = false
	if _map_id == "" or not MapArt.visited(Game.p, _map_id): _map_id = WorldMap.id
	_view = MapView.new(_map_id, _world_map, _map_zoom, _map_middle)
	_view.picked.connect(func(id):
		_map_id = id
		_map_middle = null
		_world_map = false
		Sfx.play("click")
		render())
	if WorldMap.DUNGEONS.has(_map_id) and _map_middle == null: _view.fit = MapArt.extent(_map_id)
	var keep := func(): # rebuilding the page shouldn't lose your place
		_map_zoom = _view.zoom
		_map_middle = _view.middle()
	_view.tree_exiting.connect(keep)
	var show := func(whole: bool): return act(func():
		_world_map = whole
		if not whole and _map_id != WorldMap.id and _view.world: _map_id = WorldMap.id
		_map_middle = null
		Sfx.play("click"))
	var land := MapArt.info(_map_id)
	var bar := [Kit.toggle("This map", not _world_map, show.call(false)), Kit.toggle("World", _world_map, show.call(true)), Kit.gap()]
	if _world_map: bar.append(Kit.label("Pick a map to look closer", 20, Kit.DIM))
	else:
		bar.append(Kit.title(land.NAME, 22, Kit.HOT))
		bar.append(Kit.gap())
		if _map_id == WorldMap.id: bar.append_array([Kit.button("Unstuck", unstick), Kit.button("Find me", func(): _view.find_me())])
		bar.append_array([Kit.button("-", func(): _view.set_zoom(_view.zoom * 0.8)), Kit.button("+", func(): _view.set_zoom(_view.zoom * 1.25))])
	var legend := []
	for q in [["smith", "Blacksmith", "#ffd98a"], ["shop", "Merchant", "#ffe08a"], ["flask", "Alchemist", "#d3a4ff"], ["well", "Worship Well", "#ffd25a"], ["stone", "Waystone", "#72edce"], ["dungeon", "Dungeon", "#8dff9a"], ["portal", "Portal", "#d3a4ff"], ["chest", "Opened chest", "#8d7a5c"]]:
		var pic := TextureRect.new()
		pic.texture = Hud.pin(q[0], Color(q[2]))
		pic.custom_minimum_size = pic.texture.get_size() * 2
		pic.size_flags_vertical = SIZE_SHRINK_CENTER
		legend.append(Kit.row([pic, Kit.label(q[1], 18, Kit.DIM)], 6))
	if WorldMap.DUNGEONS.has(_map_id): legend = _dungeon_legend()
	legend.append_array([Kit.gap(), Kit.label("Drag to move, wheel to zoom" if not _world_map else "", 18, Kit.DIM)])
	return Kit.col([Kit.row(bar, 8), Kit.grow(Kit.panel(Kit.grow(_view, true), Kit.frame(Kit.DARK, Kit.BRASS, 5, 5)), true), Kit.row(legend, 20)], 10)

func _dungeon_legend() -> Array: return [["camp", "Fire", "#ffb14a"], ["lever", "Lever", "#7fe0ff"], ["gate", "Shut gate", "#ffb14a"], ["idol", "Idol", "#ffe08a"], ["chest", "Chest", "#ffd25a"], ["boss", "Boss", "#ff6a5e"], ["portal", "Way out", "#d3a4ff"]].map(func(q):
	var pic := TextureRect.new()
	pic.texture = Hud.pin(q[0], Color(q[2]))
	pic.custom_minimum_size = pic.texture.get_size() * 2
	pic.size_flags_vertical = SIZE_SHRINK_CENTER
	return Kit.row([pic, Kit.label(q[1], 18, Kit.DIM)], 6))

# ---------- Party ----------
var _stale := false      ## the party changed while this page was open
var _typed := ""         ## a code half entered

func _party() -> Control:
	_stale = false
	var p := Game.p
	var c := Classes.of(p)
	var friends := Net.crew.keys()
	var cards := []
	for i in Net.PARTY:
		var inside := Kit.col([], 2)
		inside.alignment = BoxContainer.ALIGNMENT_CENTER
		var here := i <= friends.size()
		if i == 0:
			var name_box := LineEdit.new()
			name_box.name = "HeroName"
			name_box.text = p.get("name", "")
			name_box.placeholder_text = "Name your " + c.name.to_lower()
			name_box.max_length = 16
			name_box.alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_box.text_changed.connect(func(t): Game.p.name = t.strip_edges())
			name_box.text_submitted.connect(func(_t): name_box.release_focus())
			name_box.focus_exited.connect(Net.share_card)
			for k in [_member(p), name_box, _middle(Kit.label("%s, level %d%s" % [c.name, p.level, ", host" if Net.hosting() else ""], 20, Kit.HOT))]: inside.add_child(k)
		elif here:
			var id: int = friends[i - 1]
			var f: Dictionary = Net.crew[id]
			for k in [_member(f), _middle(Kit.title(f.name, 21, Hud.friend_color(id))), _middle(Kit.label("%s, level %d%s" % [Classes.title(f), f.level, ", host" if id == 1 else ""], 20, Kit.HOT))]: inside.add_child(k)
		else:
			var ghost := _member(Game.new_character(["ranger", "thief", "magician", "pirate", "fighter", "ranger", "magician"][i - 1], ["female", "male", "female", "male", "female", "male", "male"][i - 1]))
			ghost.still = true
			ghost.modulate = Color(0.2, 0.24, 0.42, 0.9)
			inside.add_child(ghost)
			inside.add_child(_middle(Kit.label("Open spot", 20, Kit.DIM)))
		cards.append(Kit.grow(Kit.panel(inside, Kit.frame(Kit.BG2 if here else Kit.DARK, Kit.HOT if i == 0 else (Kit.BRASS if here else Kit.BG3), 10, 8)), true))
	return Kit.col([Kit.grow(Kit.row(cards.slice(0, 4), 10), true), Kit.grow(Kit.row(cards.slice(4), 10), true), Kit.panel(_lobby())], 10)

func _member(who: Dictionary) -> PaperDoll:
	var d := PaperDoll.hero(who, 128)
	d.crop = Rect2(0.19, 0.24, 0.62, 0.62)
	d.size_flags_horizontal = SIZE_SHRINK_CENTER
	return d

## Hosting, joining, and what to do next.
func _lobby() -> Control:
	match Net.state:
		Net.HOSTING:
			var code := Kit.label(Net.code, 38, Kit.HOT) # in the plain font, where 2 and Z look different
			code.name = "PartyCode"
			var copy := Kit.primary("Copy code", func():
				DisplayServer.clipboard_set(Net.code)
				Game.toast.emit("Copied"))
			var help: String = {"": "", "open": "Anyone with this code can join, at home or over the internet. Your computer runs the monsters, so the party ends when you close it.",
				"shut": "Your router wouldn't open a port by itself. For friends elsewhere, forward UDP port %d to %s in its settings, then press Add internet address. Or put everyone on a free private network app such as Tailscale and send them the address it gives you." % [Net._port, Net._lan],
				"shared": "Your internet provider shares one address between homes, so friends elsewhere can't reach you directly. Put everyone on a free private network app such as Tailscale and send them the address it gives you, or let a friend host."}[Net.door]
			var buttons := [copy]
			if Net.door == "shut": buttons.append(Kit.button("Add internet address", Net.look_up_address))
			buttons.append(Kit.button("Close party", Net.stop))
			return Kit.row([Kit.grow(Kit.col([Kit.row([code, Kit.gap(), Kit.label(Net.note, 20, Kit.JADE)], 16), Kit.label(help, 19, Kit.DIM, true)], 4)), Kit.col(buttons, 8)], 20)
		Net.JOINING: return Kit.row([Kit.grow(Kit.title(Net.note, 24, Kit.HOT)), Kit.button("Cancel", Net.stop)], 20)
		Net.JOINED: return Kit.row([Kit.grow(Kit.col([Kit.title(Net.note, 24, Kit.HOT), Kit.label("Everyone gets their own loot and EXP. Trees, ore and dig spots are shared. A portal takes the whole party.", 20, Kit.DIM, true)], 2)), Kit.button("Leave party", Net.stop)], 20)
	var box := LineEdit.new()
	box.name = "PartyJoin"
	box.placeholder_text = "Code or address"
	box.text = _typed
	box.max_length = 64
	box.custom_minimum_size.x = 300
	box.text_changed.connect(func(t): _typed = t)
	var enter := func():
		box.release_focus()
		Net.join(_typed)
	box.text_submitted.connect(func(_t): enter.call())
	var host := Kit.col([Kit.title("Host", 22, Kit.HOT), Kit.label("Friends come to your world. You get a code to send them. If Windows asks, let Sandquest through the firewall.", 19, Kit.DIM, true), Kit.primary("Host a party", Net.host)], 6)
	var join := Kit.col([Kit.title("Join", 22, Kit.HOT), Kit.label(Net.note if Net.note else "Enter the code your friend sent. You keep your hero, your loot and your save.", 19, Kit.BAD if Net.note else Kit.DIM, true), Kit.row([Kit.grow(box), Kit.primary("Join", enter)], 10)], 6)
	return Kit.row([Kit.grow(host), VSeparator.new(), Kit.grow(join)], 24)

func _middle(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

# ---------- Dungeons ----------
var _box := ""
func open_box(id: String) -> void:
	_box = id
	mode = "box"
	Sfx.play("click")
	render()

# ---------- Blacksmith ----------
func _counter(says: String, inner: Control) -> Control:
	var face: PaperDoll
	var who: Dictionary = Keeper.WHO[Game.keeper] if Game.keeper else Smith.here()
	if Game.keeper:
		face = PaperDoll.hero(Keeper.character(Game.keeper), 64)
		face.crop = Rect2(0.29, 0.19, 0.42, 0.42)
	else:
		face = PaperDoll.beast(who.sprite, 0, 64)
		face.crop = Rect2(0.25, 0.24, 0.5, 0.5)
	var greeting := Kit.col([Kit.heading(who.name + (", " + who.trade if Game.keeper else "")), Kit.label(says, 20, Kit.DIM)] if says else [Kit.heading(who.name + (", " + who.trade if Game.keeper else ""))], 0)
	var counter := Kit.row([face, greeting, Kit.gap(), Kit.coins(Game.p.coins)], 14)
	return Kit.col([Kit.panel(counter, Kit.frame(Kit.BG2, Kit.BRASS, 16, 6)), Kit.grow(inner, true)], 12)

## A stall's shelf: pick something, choose how many, buy.
var _shelf := ""
var _want := 1
func _stock() -> Control:
	var who: Dictionary = Keeper.WHO[Game.keeper]
	var ids: Array = who.stock.map(func(q): return q[0])
	if not ids.has(_shelf): _shelf = ids[0]
	var rows := []
	for q in who.stock:
		var pick := func():
			_shelf = q[0]
			_want = 1
			_purchase_note = ""
			Sfx.play("click")
		var line := Kit.row([Kit.icon(q[0], 36), Kit.grow(Kit.col([_item_label({"id": q[0]}, 20), Kit.label(Items.describe(q[0]), 17, Kit.DIM, true)], -2)), Kit.coins(q[1], 18)], 9)
		var tile := Tile.make(line, act(pick), q[0] == _shelf, Kit.BG3 if q[0] == _shelf else Kit.BG2)
		tile.name = "Stock_" + q[0]
		rows.append(tile)
	var price: int = who.stock[ids.find(_shelf)][1]
	@warning_ignore("integer_division")
	var most: int = Game.p.coins / price
	_want = clampi(_want, 1, maxi(1, most))
	var total := price * _want
	var full := Hero.full(_shelf) and Hero.find({"id": _shelf}) == null
	var amount := func(n: int) -> Callable: return act(func():
		_want = n
		Sfx.play("click"))
	var number := _middle(Kit.label(str(_want), 26, Kit.HOT))
	number.custom_minimum_size.x = 54
	var controls := Kit.row([Kit.button("-5", amount.call(maxi(1, _want - 5)), _want == 1), Kit.button("-1", amount.call(_want - 1), _want == 1), number, Kit.button("+1", amount.call(_want + 1), _want >= most), Kit.button("+5", amount.call(mini(most, _want + 5)), _want >= most)], 6)
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	var buy := Kit.primary("Buy %d" % _want, act(_buy_stock.bind(_shelf, _want, price)), full or most < 1)
	buy.name = "BuyStock"
	var detail := Kit.col([Kit.row([Kit.icon(_shelf, 68), Kit.grow(Kit.col([_item_label({"id": _shelf}, 24), Kit.label(Items.describe(_shelf), 20, Kit.INK, true), Kit.label("%d in your bag" % Hero.count(_shelf), 19, Kit.DIM)], 3))], 14), controls,
		Kit.panel(Kit.col([_money_line("Total", total, Kit.JADE), _money_line("Left over" if total <= Game.p.coins else "Short by", absi(Game.p.coins - total))], 8), Kit.frame(Kit.DARK, Kit.BRASS, 13, 10)), buy,
		Kit.label("Your consumables tab is full" if full else ("Not enough coins" if most < 1 else _purchase_note), 20, Kit.BAD if full or most < 1 else Kit.JADE)], 16)
	detail.alignment = BoxContainer.ALIGNMENT_CENTER
	var side := Kit.panel(detail, Kit.frame(Kit.BG2, Kit.LINE, 18, 12))
	side.custom_minimum_size.x = 420
	return _counter("", Kit.row([Kit.scroll(Kit.col(rows, 6), "stock"), side], 16))

func _buy_stock(id: String, n: int, price: int) -> void:
	if Game.p.coins < price * n or not Hero.add_item(id, n):
		Sfx.play("deny")
		return
	Game.p.coins -= price * n
	_purchase_note = "%d x %s, in your bag." % [n, Items.ALL[id].name]
	_want = 1
	Sfx.play("coin")

func _upgrade() -> Control:
	var e: Dictionary = Game.p.equip
	var all := []
	for s in ["main", "off"]: if e.get(s) and Items.ALL[e[s].id].has("weapon"): all.append(Items.one(e[s]).merged({"slot": s}))
	for s in ["main", "off"]: if Game.p.spare.get(s) and Items.ALL[Game.p.spare[s].id].has("weapon"): all.append(Items.one(Game.p.spare[s]).merged({"slot": "spare_" + s}))
	for b in Game.p.bag: if Items.ALL[b.id].has("weapon"): all.append(Items.one(b).merged({"slot": ""}))
	if not all.has(picked): picked = all[0] if all else {}
	var list := all.map(func(w): return Tile.make(_item_row(w, ("On your back" if w.slot.begins_with("spare") else (Items.SLOTS[w.slot] if w.slot else "In bag")) + "   +%d attack" % Items.stats_of(w).atk), act(func():
		picked = w
		Sfx.play("click")), w == picked))
	var side := Kit.scroll(Kit.col(list, 6), "ups")
	side.custom_minimum_size.x = 290
	side.size_flags_horizontal = SIZE_FILL
	var work := []
	var info := []
	var success := _forged
	_forged = false
	work.append(Kit.panel(preload("res://ui/forge.gd").new(success), Kit.frame(Kit.DARK, Kit.BRASS, 5, 5)))
	if picked:
		work.append(Kit.row([Kit.icon(picked.id, 40), _item_label(picked, 22)], 9))
		var marks := []
		for i in Items.MAX_PLUS:
			var pip := ColorRect.new()
			pip.custom_minimum_size = Vector2(22, 8)
			pip.color = Kit.HOT if i < picked.plus else Kit.BG3
			marks.append(pip)
		work.append(Kit.row(marks, 5))
		var atk: int = Items.stats_of(picked).atk
		if success:
			var old := {"id": picked.id, "plus": picked.plus - 1}
			work.append(Kit.label("Forged!  +%d weapon attack" % (atk - Items.stats_of(old).atk), 21, Kit.JADE))
		else:
			work.append(Kit.label("Upgrade rank   %d / %d" % [picked.plus, Items.MAX_PLUS], 20, Kit.DIM))
		if picked.plus >= Items.MAX_PLUS:
			info = [Kit.title("Fully upgraded", 22, Kit.HOT), Kit.label("Weapon attack   %d" % atk, 23)]
		else:
			var cost := Items.upgrade_cost(picked.plus, picked.id)
			var next := {"id": picked.id, "plus": picked.plus + 1}
			var blocked := _upgrade_block(cost)
			info.append(Kit.title("Next upgrade", 21))
			info.append(Kit.row([Kit.label("Attack", 21, Kit.DIM), Kit.label(str(atk), 32), Kit.label(">", 24, Kit.DIM), Kit.label(str(Items.stats_of(next).atk), 32, Kit.JADE)]))
			if picked.slot.begins_with("spare"): info.append(Kit.label("On your back, so it counts once you swap to it with X.", 18, Kit.DIM, true))
			elif picked.slot:
				var trial: Dictionary = Game.p.duplicate()
				trial.equip = Game.p.equip.duplicate()
				trial.equip[picked.slot] = Items.one(picked).merged({"plus": next.plus}, true)
				info.append(Kit.row([Kit.label("Your total attack", 20, Kit.DIM), Kit.gap(), Kit.label("%d" % Game.stats.atk, 21), Kit.label(">", 18, Kit.DIM), Kit.label("%d" % Hero.stats_for(trial).atk, 21, Kit.JADE)], 6))
				if _hands_note(): info.append(Kit.label("Both hands count toward every hit.", 18, Kit.JADE, true))
			else: info.append(Kit.label("In your bag, so it won't change your attack until you equip it.", 18, Kit.DIM, true))
			info.append(Kit.title("Materials", 19, Kit.HOT))
			for id in cost.mats:
				var held := Hero.count(id)
				var need: int = cost.mats[id]
				var qty := Kit.label("%d / %d" % [held, need], 20, Kit.GOOD if held >= need else Kit.BAD)
				info.append(tipped(Kit.row([Kit.icon(id, 28), Kit.label(Items.ALL[id].name, 20), Kit.gap(), qty], 7), {"id": id}))
			info.append(Kit.row([Kit.label("Cost", 21, Kit.DIM), Kit.gap(), Kit.coins(cost.coins, 19)]))
			info.append(Kit.primary("Upgrade to +%d" % next.plus, act(_do_upgrade), not blocked.is_empty()))
			info.append(Kit.label(blocked if blocked else "Guaranteed upgrade", 19, Kit.BAD if blocked else Kit.DIM, true))
	else:
		info = [Kit.title("No weapons", 21), Kit.label("Bring a weapon to the forge.", 20, Kit.DIM, true)]
	for child in work: child.size_flags_horizontal = SIZE_SHRINK_CENTER
	var scene := Kit.col(work, 13)
	var requirements := Kit.col(info, 9)
	scene.alignment = BoxContainer.ALIGNMENT_CENTER
	requirements.alignment = BoxContainer.ALIGNMENT_CENTER
	var body := Kit.row([side, Kit.panel(scene), Kit.grow(Kit.panel(requirements))], 12)
	return _counter("", body)

var _forged := false

func _upgrade_block(cost: Dictionary) -> String:
	if Game.p.coins < cost.coins: return "Not enough coins"
	if not Hero.has_mats(cost.mats): return "Missing materials"
	if picked.slot: return ""
	var stack: Variant = Hero.find(picked)
	if not stack: return "Weapon unavailable"
	# A split stack needs a slot unless this purchase frees or merges one.
	if stack.n == 1 or not Hero.full(picked.id): return ""
	if Hero.find(Items.one(picked).merged({"plus": picked.plus + 1}, true)): return ""
	return "Free an equipment slot first"

## Where the picked weapon is kept: on you, or on your back.
func _rack() -> Dictionary: return Game.p.spare if picked.slot.begins_with("spare") else Game.p.equip

func _do_upgrade() -> void:
	if picked.is_empty() or picked.plus >= Items.MAX_PLUS: return
	if picked.slot:
		var equipped: Variant = _rack().get(picked.slot.trim_prefix("spare_"))
		if not equipped or not Hero.same(picked, equipped): return
	var c := Items.upgrade_cost(picked.plus, picked.id)
	if _upgrade_block(c): return
	if not picked.slot and not Hero.remove_item(picked): return
	Game.p.coins -= c.coins
	Hero.take_mats(c.mats)
	picked = picked.merged({"plus": picked.plus + 1}, true)
	if picked.slot: _rack()[picked.slot.trim_prefix("spare_")].plus = picked.plus
	else: Hero.stow(picked)
	Hero.changed()
	_forged = true
	Sfx.play("upgrade")

var _stock_id := ""
var _purchase_note := ""

func _browse_armor(id: String) -> void:
	_stock_id = id
	_purchase_note = ""
	_show_current = false
	Sfx.play("click")
	render()

func _armor() -> Control:
	var rows := []
	for id in Items.ALL:
		var d: Dictionary = Items.ALL[id]
		if not Items.sold_here(id) or d.get("armor", Outfits.type_of(Game.p)) != Outfits.type_of(Game.p): continue # only what you could wear
		if _stock_id.is_empty(): _stock_id = id
		var item := {"id": id, "plus": 0}
		var worn: Variant = Game.p.equip.get(d.slot)
		var owned: bool = Hero.count(id) > 0 or (worn and worn.id == id)
		var price := Kit.coins(d.value, 17)
		if Game.p.coins < d.value: price.modulate.a = 0.5
		var label := _item_label(item, 19)
		var line := Kit.row([Kit.icon(id, 26), Kit.grow(label), Kit.label("*", 19, Kit.JADE) if owned else null, price], 5)
		var tile := Tile.make(line, _browse_armor.bind(id), id == _stock_id, Kit.BG3 if id == _stock_id else Kit.BG2, Color.TRANSPARENT, 4)
		tile.name = "Stock_" + id
		rows.append(tipped(tile, item))
	var stock := Kit.scroll(Kit.col(rows, 4), "armor")
	stock.custom_minimum_size.x = 265
	stock.size_flags_horizontal = SIZE_FILL
	if rows.is_empty(): return _counter("No armor for sale here.", stock)
	var entry: Dictionary = Items.ALL[_stock_id]
	slot = entry.slot
	_candidate = {"id": _stock_id, "plus": 0}
	var center := _portrait()
	var details := _comparison(true)
	var cost: int = entry.value
	var left: int = Game.p.coins - cost
	var full: bool = Hero.full(_stock_id) and not Hero.find(_candidate)
	var auto_wear: bool = Hero.can_wear(_stock_id) and not Game.p.equip.get(slot)
	var reason := Hero.why_not(_stock_id)
	var status := "Equips immediately" if auto_wear else "Goes to your bag"
	if reason: status = reason + " to wear"
	if full: status = "Free an equipment slot first"
	elif left < 0: status = "Not enough coins"
	var buy := Kit.primary("Buy and equip" if auto_wear else "Buy for bag", act(_buy.bind(_stock_id)), full or left < 0)
	buy.name = "BuyArmor"
	var terms := Kit.col([
		Kit.row([Kit.label("Price", 19, Kit.DIM), Kit.gap(), Kit.coins(cost, 18)]),
		Kit.row([Kit.label("After purchase" if left >= 0 else "Short by", 19, Kit.DIM), Kit.gap(), Kit.coins(absi(left), 18)]),
		Kit.label(status, 19, Kit.BAD if full or left < 0 else Kit.DIM), buy
	], 5)
	var side := Kit.panel(Kit.col([Kit.scroll(Kit.col(details, 5)), terms], 8))
	side.custom_minimum_size.x = 305
	side.size_flags_horizontal = SIZE_FILL
	var greeting := _purchase_note if _purchase_note else "Try a piece before you buy.  * Already owned"
	return _counter(greeting, Kit.row([stock, Kit.grow(center), side], 12))

func _buy(id: String) -> void:
	var d: Dictionary = Items.ALL[id]
	if Game.p.coins < d.value or not Hero.add_item(id):
		Sfx.play("deny")
		return
	Game.p.coins -= d.value
	Sfx.play("coin")
	if Hero.can_wear(id) and not Game.p.equip.get(d.slot):
		Hero.equip({"id": id, "plus": 0})
		_purchase_note = d.name + " equipped."
	else:
		_purchase_note = d.name + " added to your bag."

# ---------- Sell ----------
var _sale_tab := ""
var _offer := {}
var _quantity := 1
var _receipt := {}

func _reset_sale(tab := "") -> void:
	_sale_tab = tab
	_offer = {}
	_quantity = 1
	_receipt = {}

func _pick_sale(item: Dictionary) -> void:
	_reset_sale(_sale_tab)
	_offer = Items.one(item)
	Sfx.play("click")

func _amount(n: int) -> void:
	_quantity = n
	Sfx.play("click")

func _uses(id: String) -> String: return Items.describe(id) if Gems.element(id) else Items.purpose(id)

func _money_line(caption: String, amount: int, color := Kit.DIM) -> Control:
	return Kit.row([Kit.label(caption, 21, color), Kit.gap(), Kit.coins(amount, 20)])

func _sale_details(item: Dictionary) -> Control:
	var price := Items.sell_price(item)
	var total := price * _quantity
	var single := _quantity == 1
	var all: bool = _quantity == item.n
	var quantity := Kit.label(str(_quantity), 26, Kit.HOT)
	quantity.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quantity.custom_minimum_size.x = 58
	var controls := Kit.row([
		Kit.button("-5", act(_amount.bind(maxi(1, _quantity-5))), single),
		Kit.button("-1", act(_amount.bind(_quantity-1)), single), quantity,
		Kit.button("+1", act(_amount.bind(_quantity+1)), all),
		Kit.button("+5", act(_amount.bind(mini(item.n, _quantity+5))), all),
		Kit.button("All", act(_amount.bind(item.n)), all)
	], 6)
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	var note := _uses(item.id)
	if Gems.is_cut(item.id): note = Items.describe(item.id, item.plus)
	elif item.get("gems", []).any(func(g): return g): note = "You keep the gems in it."
	elif item.plus > 0: note = "Upgraded weapon. Selling includes its upgrades."
	var caption := note if note else Stats.summary(Items.stats_of(item))
	if not caption: caption = Items.describe(item.id)
	var header := Kit.row([Kit.icon(item.id, 68), Kit.grow(Kit.col([_item_label(item, 24), Kit.label(caption, 19, Kit.HOT if note else Kit.DIM, true)], 5))], 16)
	var sell := Kit.primary("Sell %d" % _quantity, act(_sell_some.bind(_offer, _quantity)))
	sell.name = "SellQuantity"
	var body := Kit.col([
		header, _money_line("Each", price),
		Kit.row([Kit.title("Quantity", 20), Kit.gap(), Kit.label("%d left in bag" % (item.n - _quantity), 20, Kit.DIM)]),
		controls, Kit.panel(Kit.col([_money_line("You receive", total, Kit.JADE), _money_line("Balance after sale", Game.p.coins + total)], 8), Kit.frame(Kit.DARK, Kit.BRASS, 13, 10)), sell
	], 16)
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	return body

func _sale_receipt() -> Control:
	var tray := preload("res://ui/coin_tray.gd").new(_receipt.total)
	var sold := Kit.title("Sold %d  x  %s" % [_receipt.n, Items.title(_receipt)], 21, Kit.JADE)
	sold.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var body := Kit.col([tray, sold, _money_line("Received", _receipt.total), _money_line("New balance", Game.p.coins), Kit.button("Continue", act(_reset_sale.bind(_sale_tab)))], 14)
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	return body

func _sell() -> Control:
	var filters := [Kit.toggle("All items", _sale_tab == "", act(_reset_sale.bind("")))]
	for tab in Items.TABS:
		filters.append(Kit.toggle(Items.TABS[tab], tab == _sale_tab, act(_reset_sale.bind(tab))))
	var rows := []
	var selected: Dictionary = {}
	for item in Game.p.bag:
		if _sale_tab and Items.ALL[item.id].tab != _sale_tab: continue
		if _offer.is_empty() and _receipt.is_empty(): _offer = Items.one(item)
		var active: bool = not _offer.is_empty() and Hero.same(_offer, item)
		if active: selected = item
		var row := Kit.row([Kit.icon(item.id, 36), Kit.grow(_item_label(item, 20)), Kit.label("x%d" % item.n, 20, Kit.DIM), Kit.coins(Items.sell_price(item), 18)], 10)
		var tile := Tile.make(row, act(_pick_sale.bind(item)), active, Kit.BG3 if active else Kit.BG2)
		rows.append(tipped(tile, item))
	if rows.is_empty():
		rows.append(Kit.label("Your bag is empty." if Game.p.bag.is_empty() else "No items in this category.", 21, Kit.DIM))
	var inventory := Kit.scroll(Kit.col(rows, 5), "sales" + _sale_tab)
	var left := Kit.col([Kit.row([Kit.title("In your bag", 20), Kit.gap(), Kit.label("Price each", 19, Kit.DIM)]), inventory], 8)
	var right: Control
	if _receipt:
		right = _sale_receipt()
	elif selected:
		_quantity = clampi(_quantity, 1, selected.n)
		right = _sale_details(selected)
	else:
		right = Kit.label("Select an item to see its value.", 20, Kit.DIM)
	var panel := Kit.panel(right, Kit.frame(Kit.BG2, Kit.LINE, 18, 12))
	panel.custom_minimum_size.x = 432
	var body := Kit.row([Kit.grow(left, true), panel], 18)
	return _counter("", Kit.col([Kit.row(filters, 7), Kit.grow(body, true)], 12))

func _sell_some(i: Dictionary, n: int) -> void:
	var stones := [] # gems come out before it goes
	for g in i.get("gems", []): if g: stones.append(g)
	if stones.any(func(g): return Hero.full(g.id) and Hero.find(g) == null):
		Sfx.play("deny")
		Game.toast.emit("Make room for the gems in it first")
		return
	if n <= 0 or not Hero.remove_item(i, n): return
	for g in stones: Hero.add_item(g.id, n, g.plus)
	var total := Items.sell_price(i) * n
	Game.p.coins += total
	_reset_sale(_sale_tab)
	_receipt = {"id": i.id, "plus": i.get("plus", 0), "n": n, "total": total}
	Sfx.play("coin")
