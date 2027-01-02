extends RefCounted
## Per-peer HUD state. Only changes between consecutive local snapshots trigger effects.
var rows := {}
var clock := 0.0
var font := Kit.body()

func update(delta: float, crew: Dictionary, allies: Dictionary) -> void:
	clock += delta
	for id in rows.keys():
		if not crew.has(id): rows.erase(id)
	for id in crew:
		var a: Ally = allies.get(id)
		var card: Dictionary = crew[id]
		var here := a != null and a.here
		var fallen := here and a.dead > 0
		var hp := clampf(a.health, 0, 1) if here and not fallen else 0.0
		if not rows.has(id):
			rows[id] = {"card": {}, "hp": hp, "trail": hp, "hit": 0.0, "heal": 0.0, "here": false, "fallen": false}
		var r: Dictionary = rows[id]
		if not is_same(card, r.card):
			r.card = card
			r.face = Doll.textures(card, "idle", 0)
			r.label = fit(card.name, 130, 19)
		r.hit = maxf(0, r.hit - delta)
		r.heal = maxf(0, r.heal - delta)
		if not here or not r.here:
			r.hit = 0.0
			r.heal = 0.0
			r.trail = hp
		elif hp < r.hp:
			r.hit = .42
			r.heal = 0.0
		elif hp > r.hp + .025 or (r.fallen and not fallen):
			r.heal = .75
			r.hit = 0.0
		r.hp = hp
		r.energy = a.res if here else 0.0
		r.here = here
		r.fallen = fallen
		r.trail = maxf(hp, move_toward(r.trail, hp, delta * .85 if r.hit < .24 else 0.0))

func fit(label: String, width: int, px: int) -> String:
	var s := label
	while s.length() and font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width:
		s = label.left(s.length() - 2) + "…" if s.length() > 1 else ""
	return s

func health_color(r: Dictionary) -> Color:
	if r.heal > 0: return Kit.JADE
	if r.hp <= .25: return Color("#ed4e53").lerp(Kit.HOT, .4 + .35 * sin(clock * 7))
	return Color("#e55368")

func meter(h, r: Dictionary, box: Rect2) -> void:
	h.draw_rect(box, Kit.DARK)
	var b := box.grow(-1)
	h.draw_rect(b, Kit.BG3)
	if r.trail > r.hp:
		h.draw_rect(Rect2(b.position, Vector2(roundf(b.size.x * r.trail), b.size.y)), Kit.HOT)
	if r.hp <= 0: return
	b.size.x = maxf(1, roundf(b.size.x * r.hp))
	var color := health_color(r)
	h.draw_rect(b, color)
	h.draw_rect(Rect2(b.position, Vector2(b.size.x, 1)), color.lightened(.5))

func panel(h, r: Dictionary, pos: Vector2, c: Color) -> void:
	var rim := c.lerp(Kit.BAD, r.hit / .42)
	var box := Rect2(pos, Vector2(256, 60))
	h.draw_rect(box, Kit.DARK)
	h.draw_rect(box.grow(-2), Kit.BG)
	h.draw_rect(Rect2(pos + Vector2(2,2), Vector2(3,56)), rim)
	var face := Rect2(pos + Vector2(10,7), Vector2(46,46))
	h.draw_rect(face.grow(2), Kit.DARK)
	h.draw_rect(face, Kit.BG3.lerp(c, .15))
	for tex in r.face:
		var n: float = tex.get_height() / 8.0
		h.draw_texture_rect_region(tex, face, Rect2(.29*n, .19*n, .42*n, .42*n))
	if not r.here or r.fallen: h.draw_rect(face, Color(Kit.DARK,.57))
	h._txt(r.label, pos + Vector2(65,21), 19, c, HORIZONTAL_ALIGNMENT_LEFT, font, 0)
	h._txt("Lv. %d" % r.card.level, pos + Vector2(246,21), 16, Kit.DIM, HORIZONTAL_ALIGNMENT_RIGHT, font, 0)
	if not r.here or r.fallen:
		h._txt("Fallen" if r.fallen else "Traveling", pos + Vector2(65,46), 18, Kit.BAD if r.fallen else Kit.DIM, HORIZONTAL_ALIGNMENT_LEFT, font, 0)
		return
	meter(h, r, Rect2(pos + Vector2(65,29), Vector2(138,12)))
	var k := clampf(r.energy,0,1)
	h.draw_rect(Rect2(pos + Vector2(65,44), Vector2(138,6)), Kit.DARK)
	h.draw_rect(Rect2(pos + Vector2(66,45), Vector2(roundf(136*k),4)), c)
	h._txt("%d%%" % ceili(r.hp*100), pos + Vector2(247,43), 17, Kit.BAD if r.hp <= .25 else Kit.INK, HORIZONTAL_ALIGNMENT_RIGHT, font, 0)

## How much room each friend gets. More than three share the space.
static func step(n: int) -> float: return 65.0 if n <= 3 else 33.0
static func height(n: int) -> float: return n * step(n)
## One line: a face, a name and both bars.
func slim(h, r: Dictionary, pos: Vector2, c: Color) -> void:
	var rim := c.lerp(Kit.BAD, r.hit / .42)
	var box := Rect2(pos, Vector2(256, 30))
	h.draw_rect(box, Kit.DARK)
	h.draw_rect(box.grow(-2), Kit.BG)
	h.draw_rect(Rect2(pos + Vector2(2,2), Vector2(3,26)), rim)
	var face := Rect2(pos + Vector2(7,3), Vector2(24,24))
	h.draw_rect(face, Kit.BG3.lerp(c, .15))
	for tex in r.face:
		var n: float = tex.get_height() / 8.0
		h.draw_texture_rect_region(tex, face, Rect2(.29*n, .19*n, .42*n, .42*n))
	if not r.here or r.fallen: h.draw_rect(face, Color(Kit.DARK,.57))
	h._txt(fit(r.label, 88, 17), pos + Vector2(36,20), 17, c, HORIZONTAL_ALIGNMENT_LEFT, font, 0)
	if not r.here or r.fallen:
		h._txt("Fallen" if r.fallen else "Traveling", pos + Vector2(246,20), 16, Kit.BAD if r.fallen else Kit.DIM, HORIZONTAL_ALIGNMENT_RIGHT, font, 0)
		return
	meter(h, r, Rect2(pos + Vector2(128,7), Vector2(82,10)))
	h.draw_rect(Rect2(pos + Vector2(128,19), Vector2(82,5)), Kit.DARK)
	h.draw_rect(Rect2(pos + Vector2(129,20), Vector2(roundf(80*clampf(r.energy,0,1)),3)), c)
	h._txt("%d%%" % ceili(r.hp*100), pos + Vector2(249,20), 15, Kit.BAD if r.hp <= .25 else Kit.INK, HORIZONTAL_ALIGNMENT_RIGHT, font, 0)

func plate(h, r: Dictionary, anchor: Vector2, c: Color, used: Array[Rect2]) -> void:
	var width := maxf(94, font.get_string_size(r.label,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x + 32)
	var box := Rect2((anchor - Vector2(width/2,38)).round(), Vector2(width,34))
	for i in used.size():
		var moved := false
		for other in used:
			if box.intersects(other.grow(2)):
				box.position.y = other.position.y - 37
				moved = true
		if not moved: break
	if box.position.y < 0 or box.end.y > h.size.y or box.end.x < 0 or box.position.x > h.size.x: return
	used.append(box)
	h.draw_rect(box, Color(Kit.DARK,.92))
	h.draw_rect(Rect2(box.position, Vector2(3,34)), c)
	var at := box.position + Vector2(width/2,20)
	h._txt(r.label, at, 19, c, HORIZONTAL_ALIGNMENT_CENTER, font, 0)
	if r.fallen:
		h._txt("Fallen", at + Vector2(0,12), 14, Kit.BAD, HORIZONTAL_ALIGNMENT_CENTER, font, 0)
	else:
		meter(h, r, Rect2(box.position + Vector2(8,24),Vector2(width-16,7)))
		if r.hp <= .25: h._txt("!", box.position + Vector2(7,20), 18, health_color(r), HORIZONTAL_ALIGNMENT_LEFT, font, 0)
		if r.heal > 0:
			var p := Vector2(box.end.x-7,box.position.y-12*(1-r.heal/.75)).round()
			var green := Color(Kit.JADE, minf(1,r.heal*4))
			h.draw_rect(Rect2(p-Vector2(6,2),Vector2(12,4)),green)
			h.draw_rect(Rect2(p-Vector2(2,6),Vector2(4,12)),green)
