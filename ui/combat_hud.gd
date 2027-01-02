extends RefCounted
## Seven-pixel silhouettes. The same marks appear on player, monster and boss bars.
const GLYPHS := {
	"water": ["...+...","..+x...","..+xx..",".+xxxx.","++xxxxx","x+xxxxs",".xssss."],
	"ice": ["...+...","+..x..+","x+.x.+x",".xx+xx.","x+.x.+x","+..x..+","...x..."],
	"earth": ["...+x..","..+xxx.",".+xxxxx","xxx.xxx","xx..xxs","xs.xxss","ss..sss"],
	"poison": [".+++++.","+xxxxxx","x..x..x","x..x..x",".xx.xx.","..xxx..","..x.x.."],
	"fire": ["....+..","..x.x+.","..xxx+.","x.xxx.x","xxxxxxx","sx++xxs",".sx+xs."],
	"air": ["....++.",".xxxx.x",".....x.","++++x..",".....x.",".xxxx.x","....xx."],
	"lightning": ["...+++.","..++x..",".++x...","+++xxxx","...xx..","..xx...","..x...."],
	"dragon": ["..+.+.+","..x.x.x",".+.+.+.",".x.x.x.","+.+.+..","x.x.x..","s.s.s.."],
	"dark": ["..+++..",".+x....","+xx..+.","xxx....","xxx...x",".xxxxxs","..ssss."],
	"holy": ["...+...","...+...","..+x+..","++xxx++","..+x+..","...+...","...+..."],
	"haste": ["+..+...","x+..+..",".x+.x+.","..xx.xx",".xx.xx.","xx.xx..","x..x..."],
	"fury": [".....++","....++x","...++x.","x.++x..",".xxx...","..xxx..","xx..x.."],
	"guard": ["..+++..","++xxx++","xx.+.xx","xx.+.xx",".x.+.x.",".xxxxx.","..xsx.."],
	"shield": ["..+++..","++xxx++","xxx+xxx","xx+++xx",".xx+xx.",".xxxxx.","..xsx.."],
	"wound": ["+.....+","x+...+x",".x+.+x.","..xxx..",".x.+.x.","x.x+x.x","..xxx.."],
	"frenzy": ["+..+..+","x+.x.+x","x+x+x+x",".xxxxx.",".x.+.x.","..xxx..","...s..."],
	"carnage": ["..+x+..",".x...x.","x..+..x","+.+x+.+","x..+..x",".x...x.","..+x+.."],
	"wall": ["+.+.+.+","xxxxxxx","xx.x.xx","..xxx..","xx.x.xx","xx.x.xx","sssssss"],
	"blessing": ["...+...","+..x..+","x+.x.+x","xxxxxxx",".x.+.x.","..+x+..","...x..."],
	"mist": [".+xxx..","xx..x..","...+xx.","..xx..x",".+...xx","xxxxxx.","..sss.."],
	"smoke": ["......+",".+xxx+x","x..x+x.","x.x+x.x",".x+x..x","x+xxxx.","+......"],
	"expose": ["+.....+","x+...+x",".x+.+x.","..x+x..",".xx.xx.","xx...xx","x.....x"]
}

const TINT := {
	"wound":Color("#ff6b89"),"frenzy":Color("#ff9963"),"carnage":Color("#ff6a4a"),"wall":Color("#98d4fa"),
	"blessing":Kit.HOT,"mist":Color("#b996ff"),"smoke":Color("#c4ccd9"),
	"haste":Color("#6df7dc"),"guard":Color("#8ec6ff"),"fury":Color("#ff9f70"),"shield":Kit.HOT,"expose":Kit.BAD}
var _cache := {}

func color(id: String) -> Color:
	return TINT[id] if TINT.has(id) else Gems.ink(id)

func glyph(id: String, frame: int) -> Texture2D:
	var key := id + str(frame)
	if _cache.has(key): return _cache[key]
	var c := color(id)
	var img := Image.create(9,9,false,Image.FORMAT_RGBA8)
	for y in 7:
		for x in 7:
			var v: String = GLYPHS[id][y][x]
			if v == ".": continue
			var tint := c.lightened(.6) if v == "+" else c.darkened(.35) if v == "s" else c
			if x+y == frame*2: tint = Kit.INK
			img.set_pixel(x+1,y+1,tint)
	_cache[key] = ImageTexture.create_from_image(img)
	return _cache[key]

func enemy(h, m: Mob, center: Vector2, boss := false) -> void:
	var active := Mob.AILS.filter(m.ailing)
	var px := 18 if boss else 12
	var x := roundf(center.x - (active.size()*(px+2)-2)*.5)
	for id in active:
		var r := Rect2(x,center.y,px,px)
		h.draw_rect(r.grow(1),Kit.DARK)
		h.draw_texture_rect(glyph(id,7),r,false)
		x += px+2

func status_rect(index: int, party_size: int) -> Rect2:
	var cols := 4 if party_size >= 3 else 3
	return Rect2(12+118*(index%cols),161+preload("res://ui/party_hud.gd").height(party_size)+33*(index/cols),114,30)

func statuses(h, p, now: float, party_size: int) -> void:
	var rows := []
	for e in p.ails:
		var a: Dictionary = p.ails[e]
		rows.append([e,Gems.ELEMENTS[e].ail,a.left,a.full])
	for b in Jobs.BOONS:
		var left: float = p.boons.get(b,0.0)-now
		if left > 0: rows.append([b,Jobs.BOONS[b].name,left,p.boon_lasts.get(b,4.0)])
	if p.shield >= 1: rows.append(["shield","Shield %d" % p.shield,1.0,1.0])
	for i in rows.size():
		var row: Array = rows[i]
		var id: String = row[0]
		var r := status_rect(i,party_size)
		var c := color(id)
		var k := clampf(row[2]/row[3],0,1)
		var urgent: bool = id != "shield" and row[2] < 1.0
		var phase := int(now*10+i*3)%19
		h.draw_rect(r,Kit.DARK)
		h.draw_rect(r.grow(-2),Kit.BG.lerp(c,.12+.08*sin(now*13) if urgent else .06))
		h.draw_rect(Rect2(r.position+Vector2(3,3),Vector2(23,23)),Kit.DARK)
		h.draw_texture_rect(glyph(id,mini(phase,7)),Rect2(r.position+Vector2(4,4),Vector2(21,21)),false)
		var px := 18
		while px > 12 and h._f.get_string_size(row[1],HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > 81: px -= 1
		h._txt(row[1],r.position+Vector2(30,19),px,c.lightened(.24),HORIZONTAL_ALIGNMENT_LEFT,null,0)
		var w := roundi(81*k)
		h.draw_rect(Rect2(r.position+Vector2(30,23),Vector2(81,3)),Kit.DARK)
		h.draw_rect(Rect2(r.position+Vector2(30,23),Vector2(w,3)),c)
		if w >= 2 and id != "shield": h.draw_rect(Rect2(r.position+Vector2(28+w,23),Vector2(2,3)),Kit.INK)

func buff_rect(i: int, height: float) -> Rect2:
	return Rect2(14+41*(i%9),height-65-72*(i/9),40,44)

func supplies(h, buffs: Dictionary, now: float) -> void:
	var i := 0
	for b in buffs.values():
		var r := buff_rect(i,h.size.y)
		var c := Kit.HOT if b.plus else Kit.JADE
		var pulse := .5+.5*sin(now*8)
		if b.left <= 10: c = Kit.BAD.lerp(Kit.HOT,pulse)
		h.draw_rect(r,Kit.DARK)
		h.draw_rect(r.grow(-2),Kit.BG2)
		h.draw_rect(r.grow(-3),c.darkened(.34),false,2)
		var offset := roundi(1.5*sin(now*3+i))
		h._icon(b.id,Rect2(r.position+Vector2(4,6+offset),Vector2(32,32)))
		if b.plus:
			h.draw_rect(Rect2(r.position+Vector2(33,1),Vector2(10,10)),Kit.DARK)
			h.draw_rect(Rect2(r.position+Vector2(34,5),Vector2(8,2)),Kit.HOT)
			h.draw_rect(Rect2(r.position+Vector2(37,2),Vector2(2,8)),Kit.HOT)
		h.draw_rect(Rect2(r.position+Vector2(0,44),Vector2(44,6)),Kit.DARK)
		h.draw_rect(Rect2(r.position+Vector2(1,45),Vector2(roundf(42*clampf(b.left/b.full,0,1)),4)),c)
		var label := "%dm" % ceili(b.left/60) if b.left > 60 else "%ds" % ceili(b.left)
		h._txt(label,r.position+Vector2(22,-4),17,c if b.left <= 10 else Kit.INK,HORIZONTAL_ALIGNMENT_CENTER)
		i += 1

## All your blessings share one tile: how many, and how long the next to fade has left.
func grace(h, blessings: Dictionary, after: int) -> void:
	if blessings.is_empty(): return
	var least: float = blessings.values().min()
	var r := buff_rect(after,h.size.y)
	var c := Color("#ffe9a8") if least > 10 else Kit.BAD
	h.draw_rect(r,Kit.DARK)
	h.draw_rect(r.grow(-2),Color("#3a3050"))
	h.draw_rect(r.grow(-3),c.darkened(.2),false,2)
	h._icon("offering",Rect2(r.position+Vector2(4,6),Vector2(32,32)))
	h._txt(str(blessings.size()),r.position+Vector2(37,40),20,Color.WHITE,HORIZONTAL_ALIGNMENT_RIGHT)
	h.draw_rect(Rect2(r.position+Vector2(0,44),Vector2(40,6)),Kit.DARK)
	h.draw_rect(Rect2(r.position+Vector2(1,45),Vector2(roundf(38*clampf(least/Devotion.LASTS,0,1)),4)),c)
	h._txt("%dm" % ceili(least/60) if least > 60 else "%ds" % ceili(least),r.position+Vector2(20,-4),17,Kit.INK,HORIZONTAL_ALIGNMENT_CENTER)

func synergy(h, recipe: Dictionary, age: float, busy: bool) -> void:
	if not recipe or age < 0 or age >= 1.6: return
	var enter := smoothstep(0,.16,age)
	var a := enter*(1-smoothstep(1.15,1.6,age))
	var elements: Array = recipe.elements
	var names: Array = recipe.forms.map(func(f): return f.capitalize())
	var subtitle := "  +  ".join(names)
	var w := maxf(h._f.get_string_size(recipe.name,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x,h._f.get_string_size(subtitle,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x)
	var width := roundf(w+elements.size()*32+46)
	var y: float = 102 if busy else h.size.y-155
	var r := Rect2(roundf((h.size.x-width)*.5),roundf(y+9*(1-enter)),width,55)
	h.draw_rect(r,Color(Kit.DARK,a))
	h.draw_rect(r.grow(-2),Color(Kit.BG,a))
	for i in elements.size():
		var e: String = elements[i]
		var ink := Gems.ink(e)
		var x := r.position.x+10+i*32
		var k := smoothstep(0,.2,age-i*.055)
		var box := Rect2(x,r.position.y+roundf(12-7*sin(PI*k)),32,32)
		h.draw_rect(box.grow(-2),Color(ink.darkened(.65),a*k))
		h._icon("cut_"+Gems.ELEMENTS[e].gem,box,Color(1,1,1,a*k))
		var l := roundf(i*width/elements.size())
		var end := roundf((i+1)*width/elements.size())
		h.draw_rect(Rect2(r.position+Vector2(l,0),Vector2(end-l,3)),Color(ink,a))
	var text_at := r.position+Vector2(21+32*elements.size(),25)
	h._txt(recipe.name,text_at,26,Color(Kit.INK,a),HORIZONTAL_ALIGNMENT_LEFT,null,0)
	h._txt("SYNERGY",r.position+Vector2(roundf(width*.5),-5),16,Color(Kit.JADE,a),HORIZONTAL_ALIGNMENT_CENTER,null,3)
	h._txt(subtitle,text_at+Vector2(0,19),17,Color(Kit.HOT,a),HORIZONTAL_ALIGNMENT_LEFT,null,0)
	var shine := r.position+Vector2(roundf(width*smoothstep(0,.62,age)),1)
	if age < .62:
		h.draw_rect(Rect2(shine-Vector2(5,1),Vector2(11,3)),Color(Kit.INK,a))
		h.draw_rect(Rect2(shine-Vector2(1,4),Vector2(3,9)),Color(Kit.INK,a))
