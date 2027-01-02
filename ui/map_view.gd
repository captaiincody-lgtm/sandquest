class_name MapView extends Control
## The map page. Wheel zooms, dragging moves it, and the world view shows how the maps join up.
signal picked(id: String)
var world := false
var map := ""
var zoom := 2.0          ## screen pixels per meter
var _middle := Vector2.ZERO
var _pull := false
var fit := Rect2()        ## shows all of this until you move or zoom
var _moved := 0.0
var _hover := ""
var _f := Kit.body()

func _init(id: String, whole_world: bool, z: float, middle: Variant) -> void:
	name = "MapView"
	map = id
	world = whole_world
	zoom = z
	_middle = middle if middle != null else me()
	clip_contents = true
	texture_filter = TEXTURE_FILTER_NEAREST
	resized.connect(_keep_in)
	mouse_default_cursor_shape = CURSOR_POINTING_HAND if world else CURSOR_MOVE

func me() -> Vector2:
	if not Game.player or map != WorldMap.id: return Vector2.ZERO
	return Vector2(Game.player.global_position.x, Game.player.global_position.z)
func middle() -> Vector2: return _middle
func find_me() -> void:
	fit = Rect2()
	zoom = maxf(zoom, 3.0)
	_middle = me()
	queue_redraw()
func set_zoom(z: float) -> void:
	fit = Rect2()
	zoom = clampf(z, 1.0, 6.0)
	_keep_in()

func _keep_in() -> void:
	if fit.has_area() and size.x > 60 and size.y > 60:
		zoom = clampf(minf(size.x / fit.size.x, size.y / fit.size.y), 1.0, 6.0)
		_middle = fit.get_center()
	var room := Vector2.ONE * WorldMap.HALF - (size / zoom / 2).min(Vector2.ONE * WorldMap.HALF)
	_middle = _middle.clamp(-room, room)
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed: _moved = 0.0
			elif world and _moved < 6 and _hover and MapArt.visited(Game.p, _hover): picked.emit(_hover)
			_pull = e.pressed
			accept_event()
		elif e.pressed and not world and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			fit = Rect2()
			var under: Vector2 = _middle + (e.position - size / 2) / zoom
			zoom = clampf(zoom * (1.25 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 0.8), 1.0, 6.0)
			_middle = under - (e.position - size / 2) / zoom # keep the spot under the pointer still
			_keep_in()
			accept_event()
	elif e is InputEventMouseMotion:
		if _pull:
			_moved += e.relative.length()
			if not world:
				fit = Rect2()
				_middle -= e.relative / zoom
				_keep_in()
		elif world:
			_hover = ""
			for id in WorldMap.MAPS: if _card(id).has_point(e.position): _hover = id
			queue_redraw()

func _process(_d: float) -> void: queue_redraw() # the arrow blinks

func _txt(s: String, at: Vector2, px: int, c := Kit.INK) -> void:
	at.x -= _f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2
	draw_string_outline(_f, at.round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 6, Color(Kit.DARK, c.a))
	draw_string(_f, at.round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#132135"))
	for x in range(0,int(size.x),40): draw_rect(Rect2(x,0,1,size.y), Color("#203045"))
	for y in range(0,int(size.y),40): draw_rect(Rect2(0,y,size.x,1), Color("#203045"))
	if world: _draw_world()
	else:
		_draw_land(map, Rect2(Vector2.ZERO, size), zoom, _middle, true)
		var meters := 50 if zoom < 2 else (25 if zoom < 4 else 10)
		var length := roundf(meters * zoom)
		var foot := size - Vector2(length+22,22)
		draw_rect(Rect2(foot-Vector2(8,24), Vector2(length+16,38)), Color(Kit.DARK,.88))
		_txt("%d m" % meters,foot+Vector2(length/2,-6),16,Kit.INK)
		for k in 4:
			draw_rect(Rect2(foot+Vector2(k*length/4,0),Vector2(length/4,5)),Kit.HOT if k%2 else Kit.BRASS)
	draw_texture_rect(MapArt.compass(), Rect2(16,24,74,74),false)
	_txt("N",Vector2(53,23),19,Kit.HOT)
	for corner in [Vector2.ZERO, Vector2(size.x,0), Vector2(0,size.y),size]:
		var sign_: Vector2 = (size/2-corner).sign()
		draw_rect(Rect2(corner,sign_*Vector2(32,3)).abs(),Kit.HOT)
		draw_rect(Rect2(corner,sign_*Vector2(3,32)).abs(),Kit.HOT)

## Draws one map into a box. `full` adds names and every pin.
func _draw_land(id: String, box: Rect2, z: float, mid: Vector2, full: bool) -> void:
	var m := MapArt.info(id)
	var here := id == WorldMap.id and Game.player != null
	var S := float(WorldMap.SIZE)
	var spot := func(x: float, y: float) -> Vector2: return box.get_center() + (Vector2(x, y) - mid) * z
	var from: Vector2 = spot.call(-WorldMap.HALF, -WorldMap.HALF)
	var border := Rect2(from, Vector2(S,S)*z)
	draw_rect(border.grow(5),Kit.DARK)
	draw_rect(border.grow(3),Kit.BRASS)
	draw_texture_rect(MapArt.of(id), Rect2(from, Vector2(S, S) * z), false)
	var occupied: Array[Rect2] = [Rect2(12,6,82,98),Rect2(size-Vector2(155,50),Vector2(155,50))]
	if here:
		var player := Game.player.global_position
		var pointer: Vector2 = spot.call(player.x,player.z)
		occupied.append(Rect2(pointer-Vector2(13,13),Vector2(26,26)))
	var pin := func(kind: String, x: float, y: float, c: Color):
		var at: Vector2 = spot.call(x, y)
		if not box.grow(-8).has_point(at): return
		var t := Hud.pin(kind, c)
		occupied.append(Rect2(at-Vector2(10,10), Vector2(20,20)))
		draw_texture_rect(t, Rect2(at - t.get_size() * (1.5 if full else 1.0), t.get_size() * (3.0 if full else 2.0)), false)
	if WorldMap.DUNGEONS.has(id):
		_draw_rooms(m, spot, box, pin)
		if here: _draw_people(spot, box, full)
		return
	if m.SMITH_ID: pin.call("smith", m.SMITH.x, m.SMITH.y, Color("#ffd98a"))
	for k in m.KEEPERS: pin.call("shop" if Keeper.WHO[k.id].trade == "General Merchant" else "flask", k.x, k.z, Color("#ffe08a") if Keeper.WHO[k.id].trade == "General Merchant" else Color("#d3a4ff"))
	for q in m.WELLS: pin.call("well", q.x, q.z, Color("#9fe8ff"))
	if Worship.SITES.has(id): pin.call("well", Worship.SITES[id].well[0], Worship.SITES[id].well[1], Color("#ffd25a"))
	for q in m.PORTALS: pin.call("portal", q.x, q.z, Color("#d3a4ff"))
	for q in m.DOORS: pin.call("dungeon" if WorldMap.kind(q.to) == "dungeon" else "door", q.x, q.z, Color(WorldMap.info(q.to).INK[1]).lightened(0.25) if WorldMap.kind(q.to) == "dungeon" else Color("#ff9a6b"))
	for s in m.STONES:
		var known: bool = s.id in Game.p.stones
		if known or full: pin.call("stone", s.x, s.z, Color("#72edce") if known else Color("#7b8094"))
	if full: for c in m.CHESTS: if c.id in Game.p.chests: pin.call("chest", c.x, c.z, Color("#8d7a5c"))
	if full:
		for r in m.REGIONS:
			var at: Vector2 = spot.call(r.x, r.z)
			if not box.has_point(at): continue
			var known: bool = r.id in Game.p.regions
			var label: String = r.name if known else "?"
			var px := 21 if known else 26
			var detail := known and z > 2.6
			var width := _f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
			if detail: width = maxf(width,_f.get_string_size(r.sub,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x)
			for offset in [-24,32,-49,56]:
				var base := at + Vector2(0,offset)
				var area := Rect2(base-Vector2(width/2+4,19),Vector2(width+8,40 if detail else 24))
				if not box.encloses(area) or occupied.any(func(other): return area.intersects(other)): continue
				occupied.append(area)
				_txt(label,base,px,Kit.INK if known else Color(Kit.DIM,.8))
				if detail: _txt(r.sub,base+Vector2(0,16),16,Kit.DIM)
				break
	if here: _draw_people(spot, box, full)

## A dungeon's rooms by name, with its gates, levers and fires as they stand.
func _draw_rooms(m: Dictionary, spot: Callable, box: Rect2, pin: Callable) -> void:
	var d := Game.delve
	if d and m.NAME == WorldMap.NAME:
		for g in d.gadgets:
			if g.pin == "" or not (g.ready_to_use or g is Gadget.Camp or (g is Gadget.Gate and not g.open) or g.brittle): continue
			pin.call(g.pin, g.position.x, g.position.z, g.dot)
		for t in Game.things:
			if t is Portal and t.visible: pin.call("portal", t.position.x, t.position.z, Color("#d3a4ff"))
			elif (t is Chest or t is Hoard) and t.ready_to_use: pin.call("chest", t.position.x, t.position.z, Color("#ffd25a"))
		for q in m.MOBS: if q[4].has("boss") and not d.did("done"): pin.call("boss", q[2], q[3], Color("#ff6a5e"))
	var taken: Array[Rect2] = [Rect2(12, 6, 82, 98)]
	for q in m.ROOMS:
		var at: Vector2 = spot.call(q[1], q[2])
		if not box.grow(-10).has_point(at): continue
		var px := 21 if zoom > 3.2 else 16
		var wide := _f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		for offset in [-12 * zoom / 3.0, 20 * zoom / 3.0, -24, 34, -40, 50]: # wherever it doesn't cover another name
			var base := at + Vector2(0, offset)
			var area := Rect2(base - Vector2(wide / 2 + 3, px - 3), Vector2(wide + 6, px + 2))
			if taken.any(func(other): return area.intersects(other)): continue
			taken.append(area)
			_txt(q[0], base, px, Kit.INK)
			break

func _draw_people(spot: Callable, box: Rect2, full: bool) -> void:
	for who in Net.allies:
		var f: Ally = Net.allies[who]
		if not f.here: continue
		var spot_: Vector2 = spot.call(f.global_position.x, f.global_position.z)
		if not box.has_point(spot_): continue
		draw_circle(spot_, 9 if full else 6, Kit.DARK)
		draw_circle(spot_, 6 if full else 4, Hud.friend_color(who))
		if full: _txt(Net.crew[who].name, spot_ + Vector2(0, -13), 19, Hud.friend_color(who))
	var p := Game.player.global_position
	var at: Vector2 = spot.call(p.x, p.z)
	var a := Game.player.facing
	var big := 1.0 + 0.12 * sin(Time.get_ticks_msec() / 180.0)
	for q in [[13.0, Kit.DARK], [9.0, Color.WHITE]]:
		var pts := PackedVector2Array()
		for k in [a, a + 2.45, a - 2.45]: pts.append(at + Vector2(sin(k), cos(k)) * q[0] * big * (1.0 if full else 0.8))
		draw_colored_polygon(pts, q[1])

## How wide each map is drawn on the world page: as big as fits.
var CARD: float:
	get:
		var spots: Array = WorldMap.PLACES.values()
		var rows: float = spots.reduce(func(m, p): return maxf(m, p.y), 0.0) + 1
		var columns: float = spots.reduce(func(m, p): return maxf(m, p.x), 0.0) + 1
		return clampf(minf((size.y - 20) / rows - 70, (size.x - 40) / columns - 90), 120, 300)
func _card(id: String) -> Rect2:
	var spots: Array = WorldMap.PLACES.values()
	var low: Vector2 = spots.reduce(func(a, b): return a.min(b))
	var high: Vector2 = spots.reduce(func(a, b): return a.max(b))
	var step := Vector2(CARD + 90, CARD + 70)
	return Rect2(size / 2 + (WorldMap.PLACES[id] - (low + high) / 2) * step - Vector2.ONE * CARD / 2, Vector2.ONE * CARD)

func _draw_world() -> void:
	for i in 70: draw_rect(Rect2(Vector2(fmod(i * 137.5, size.x), fmod(i * 71.3, size.y)), Vector2(2, 2)), Color(Kit.LINE, 0.25 + 0.3 * fmod(i * 0.37, 1.0)))
	var done := {}
	for id in WorldMap.MAPS:
		var box := _card(id)
		var known := MapArt.visited(Game.p, id)
		draw_style_box(Kit.frame(Kit.BG, Kit.HOT if _hover == id and known else Kit.BRASS), box.grow(9))
		draw_rect(Rect2(box.position-Vector2(0,55), Vector2(CARD,47)),Color(Kit.DARK,.84))
		var m := MapArt.info(id)
		if known:
			_draw_land(id, box, CARD / WorldMap.SIZE, Vector2.ZERO, false)
			_txt(m.NAME, Vector2(box.get_center().x, box.position.y - 28), 26, Kit.HOT)
			_txt(m.SUB + ("  •  You are here" if id == WorldMap.id else ""), Vector2(box.get_center().x, box.position.y - 11), 18, Kit.DIM)
		else:
			_txt("?", box.get_center() + Vector2(0, 22), 90, Kit.LINE)
			_txt("Undiscovered", Vector2(box.get_center().x, box.position.y - 14), 24, Kit.DIM)
	for id in WorldMap.MAPS: # a dotted line between each pair of portals
		var m := MapArt.info(id)
		for q in m.PORTALS:
			var key: Array = [id, q.to[0]]
			key.sort()
			if done.has(key) or not MapArt.visited(Game.p, id): continue
			done[key] = true
			var a := _on_card(id, q)
			var b := _on_card(q.to[0], MapArt.info(q.to[0]).PORTALS.filter(func(w): return w.id == q.to[1])[0])
			var n := int(a.distance_to(b) / 12)
			for k in n + 1:
				var lit := (k + int(Time.get_ticks_msec() / 160)) % 4 == 0
				var point := a.lerp(b, float(k) / maxi(1,n))
				point.y -= 17*sin(PI*k/maxi(1,n))
				draw_rect(Rect2(point-Vector2(4,4),Vector2(8,8)),Kit.DARK)
				draw_rect(Rect2(point-Vector2(2,2),Vector2(4,4)), Kit.INK if lit else Kit.HOT)

func _on_card(id: String, q: Dictionary) -> Vector2: return _card(id).get_center() + Vector2(q.x, q.z) * CARD / WorldMap.SIZE
