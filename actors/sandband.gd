extends "res://actors/boss_art.gd"
## Sand goblin equipment. Pixel coordinates for columns 18–23 of the 88px sheets.
const GOLD := Color("#ffb236")
const RED := Color("#ed4355")
const BLUE := Color("#4ef8eb")
const VIOLET := Color("#bd6aff")
const F := Vector3.BACK
const X := Vector3.RIGHT
const ROLES := ["sandgoblin_rogue","sandgoblin_ranger","sandgoblin_tank","sandgoblin_mage"]
const ATTACHED := ["knife","draw","hammer","kindle","vanish","rally","ward","cut","crush","leap","banner"]
const FIXED := ["exit","enter","rain","shaft","hex","spire","vault","quake","cross","fault","pierce"]
# Front through rear. Left facings mirror the side rows.
const TIPS := [
	[[26,66,20,61,21,61,24,65,39,70,22,65],[35,63,29,58,30,58,46,64,62,65,32,61],[60,66,55,64,55,64,63,63,73,58,61,65],[68,60,68,60,69,60,71,57,64,52,66,60],[61,56,68,54,68,54,62,52,47,48,64,55]],
	[[55,51,53,51,52,51,52,51,52,51,52,51],[58,54,61,54,63,54,63,54,61,54,58,54],[61,53,65,51,67,49,67,49,57,53,57,53],[56,51,57,50,59,49,60,48,59,51,60,51],[34,49,34,49,34,49,34,48,34,49,34,49]],
	[[28,49,29,24,31,18,32,17,43,77,43,77],[46,48,33,20,32,20,32,21,64,75,64,75],[71,45,52,26,39,23,37,23,74,68,74,67],[73,37,60,22,49,23,45,25,67,60,67,60],[43,35,59,18,56,19,54,23,44,57,43,57]],
	[[31,35,32,28,32,27,31,30,44,54,46,61],[37,36,33,31,34,29,41,33,68,52,71,58],[46,37,41,29,43,31,52,32,78,43,79,49],[54,35,50,33,52,30,59,29,67,35,67,39],[57,31,58,26,58,27,58,25,44,38,46,40]]
]
var source: Mob
var origin := Vector3.ZERO
var path: Array[Vector3] = []

static func tip(m: Mob, frame: int) -> Vector3:
	var role := ROLES.find(m.id)
	if role<0: return m.global_position+UP
	var row := posmod(roundi((m.facing-Game.cam_yaw)/(PI/4)),8)
	var pixels: Array = TIPS[role][mini(row,8-row)]
	var k := clampi(frame,0,5)*2
	var x := (float(pixels[k])-44)*(-1 if row>4 else 1)
	var y := (75.17-float(pixels[k+1]))*minf(1.25,1/cos(Game.cam_pitch*.9))
	return m.global_position+UP*m.air+Vector3(x,y,1).rotated(UP,Game.cam_yaw)*m.doll.size*(3.0/88)

func _ready() -> void:
	process_physics_priority = 1
	super()

func arrow(head: Vector3, d: Vector3, size: float) -> void:
	var tail := head-d*size
	line(tail,head,.032,Color("#d68a42"))
	shard(head-d*.18,d*.18,.084,WHITE)
	shard(tail+d*.09,-d*.17,.088,BLUE)

func flame(at: Vector3, size: float, t: float, axis: Vector3) -> void:
	for i in 7:
		var d := Combat.dir(i*2.4)
		var h := .34+.14*sin(i*4+t*26)
		shard(at+d*.17*size,(axis*h+d*.12)*size,.137*size,Color("#ff4c18") if i%2 else GOLD)
	shard(at,axis*.35*size,.23*size,WHITE)

# The horned standard, split eye and broken fang are also painted on dungeon floors.
const SIGNS := [
	[[-3,3,-2,0,0,-1,2,0,3,3],[0,4,0,-4],[-2,-3,0,-2,2,-3]],
	[[-4,0,0,3,4,0,0,-3,-4,0],[0,4,0,1],[0,-1,0,-4]],
	[[-3,3,0,1,3,3,1,-3],[-3,0,-1,-4,0,-1]]
]
func rune(index: int, at: Vector3, right: Vector3, up: Vector3, c: Color) -> void:
	for stroke in SIGNS[index]:
		var a := at
		for i in range(0,stroke.size(),2):
			var b: Vector3 = at+right*stroke[i]+up*stroke[i+1]
			if i: line(a,b,right.length()*.52,c)
			a=b

func _physics_process(delta: float) -> void:
	if kind=="aegis":
		if not is_instance_valid(source) or not source.alive() or source.warded<=0:
			queue_free()
			return
		global_position=source.global_position
		_age+=delta
		paint(_age)
	else: super(delta)

func bolts(t: float) -> void:
	var start := to_local(origin).limit_length(6.5)
	var last := start
	for i in range(1,13):
		var u := i/12.0
		var shift := sin(PI*u)*sin(i*19.7+floor(t*24)*3.1)
		var q := start*(1-u)+(X*cos(i*3.5)+UP)*shift*.38
		var width := .018+.056*u
		line(last,q,width*1.9,Color("#f4380a",.65))
		line(last,q,width,GOLD)
		line(last,q,width*.42,WHITE)
		if i%3==1:
			var fork := q+UP*.35+X*shift*.54
			line(q,fork,.043,GOLD)
			shard(fork,UP*.26-F*.14,.072,Color("#ff6016"))
		last=q
	flame(Vector3.ZERO,.75,t,-F)

func split_ground(p: float) -> void:
	if path.is_empty():
		if not is_instance_valid(source): return
		var start := to_local(source.global_position+Combat.dir(source.facing)*.78)
		var side := start.cross(UP).normalized()
		for i in 19:
			var u := i/18.0
			var q := start*(1-u)+side*sin(i*8.3)*.24*sin(u*PI)
			var pos := to_global(q)
			var h := WorldMap.ground(pos.x,pos.z)-global_position.y
			if absf(q.y-h)<1.7: q.y=h
			path.append(q+UP*.115)
	var front := p*18
	for i in range(1,mini(18,int(front)+1)+1):
		var a := path[i-1]
		var b := a.lerp(path[i],minf(1,front-i+1))
		var heat := clampf(1-(front-i)*.14,0,1)
		line(a,b,.148,Color("#391828"))
		line(a+UP*.085,b+UP*.085,.047,GOLD.lerp(WHITE,heat))
		var side := (b-a).normalized().cross(UP)*(1 if i%2 else -1)
		var fork := b+side*.63
		line(b,fork,.058,Color("#542020"))
		shard(b+side*.25,side*.17+UP*(.12+.64*heat),.177,Color("#ba6341"))
		if heat>.4: shard(fork+UP*sin(heat*PI)*.74,side*.09+UP*.17,.088,GOLD)

func paint(t: float, _points := {}) -> void:
	vertices.clear()
	shades.clear()
	var p := clampf(t/maxf(.001,_life),0,1)
	var fade := 1.0-smoothstep(.45,1,p)
	var ease := 1.0-pow(1-p,3)
	var hand := Vector3.ZERO
	if kind in ATTACHED or kind=="rain":
		if not is_instance_valid(source) or not source.alive():
			queue_free()
			return
		if kind!="rain":
			global_position=source.global_position
			rotation.y=source.facing
		hand=to_local(tip(source,source.doll.fixed))
	match kind:
		"reed": arrow(F*.33,F,1.05)
		"ember": bolts(t)
		"draw":
			for i in 3:
				arrow(hand+F*(.54-.37*p),Combat.dir((i-1)*.225),.78)
		"rain","vault","hex":
			warning(p)
			if kind=="rain":
				if t<.32: origin=hand
				for i in 3:
					var delay := .32+.045*i
					if t<delay: continue
					var u := clampf((t-delay)/(_life-delay),0,1)
					var end := Combat.dir(i*TAU/3)*.69+UP*.06
					var height := 12.0+i*2
					var q := origin.lerp(end,u)+UP*height*u*(1-u)
					arrow(q,(end-origin+UP*height*(1-2*u)).normalized(),1.08)
			elif kind=="hex":
				rune(1,UP*.25,X*.33,F*.33,VIOLET)
				for i in 6:
					var d := Combat.dir(i*TAU/6+p)
					rune(i%3,d*(radius-.28)+UP*.63,d.cross(UP)*.11,UP*.11,GOLD)
			else:
				for i in 6:
					var d := Combat.dir(i*TAU/6+p)
					shard(d*(radius-.18)+UP*.25,-d*.31,.09,GOLD)
		"shaft":
			for i in 3: arrow(Combat.dir(i*TAU/3)*.69+UP*.06,-UP,.99*fade)
		"kindle","ward":
			var c := BLUE if kind=="ward" else GOLD
			if kind=="kindle": flame(hand,.25+.75*p,t,UP)
			else: shard(hand,UP*.36*p,.19,BLUE)
			for i in 12:
				var d := Combat.dir(i*2.4+t*5)
				var k := fposmod(t*2+i*.32,1)
				shard(hand+(d+UP*sin(i*3.7))*(1-k)*.91,d*.085,.043,c)
		"knife","hammer","cut","crush","leap":
			var heavy := source.id=="sandgoblin_tank"
			var c := GOLD if heavy else RED
			if kind in ["cut","crush"] and path.is_empty(): path.append(tip(source,3))
			path.push_front(to_global(hand))
			if path.size()>7: path.pop_back()
			for i in range(1,path.size()):
				var a := to_local(path[i-1])
				var b := to_local(path[i])
				var w := (1-i/7.0)*fade
				line(a,b,.13*w,Color(c,w*.72))
				line(a,b,.043*w,Color(WHITE,w))
			shard(hand,UP*.19,.052,WHITE)
			shard(hand,X*.17,.04,c)
			if kind=="crush":
				for i in 10:
					var d := Combat.dir(i*2.4)
					shard(hand+d*ease*.68+UP*sin(p*PI)*(.34+i%3*.2),d*.18*fade,.06*fade,GOLD)
		"vanish","exit","enter":
			var u := 1-p if kind=="enter" else p
			for i in 15:
				var d := Combat.dir(t*8+i*2.4)
				var q := d*(.28+u*.87)+UP*(.1+fposmod(i*.3+t*2,2))
				shard(q,(d.cross(UP)*.27+UP*.18)*fade,.107*fade,RED if i%3==0 else Color("#532457"))
		"fault": split_ground(p)
		"pierce","cross":
			var right := X.rotated(UP,Game.cam_yaw)
			var center := UP*1.15+Combat.dir(Game.cam_yaw)*.63
			if kind=="pierce":
				for i in 7:
					var d := right*cos(i*.898)+UP*sin(i*.898)
					shard(center+d*ease*.47,d*.33*fade,.068*fade,WHITE)
			else:
				for side: int in [-1,1]:
					var u := smoothstep(.0 if side<0 else .18,.31 if side<0 else .49,p)
					if u<=0: continue
					var axis := right*side*1.37-UP*1.16
					var a := center-axis
					var b := a+axis*2*u
					shard(a.lerp(b,.4),axis*(1.24*u),.195*fade,RED)
					line(a,b,.054*fade,WHITE)
					shard(b,axis*.16,.1*fade,GOLD)
		"spire","quake":
			for i in 12:
				var d := Combat.dir(i*TAU/12)
				var q := d*radius*ease
				if kind=="spire":
					shard(q*(.34+.19*(i%3)),(UP*(1.4+.62*(i%3))+d*.45)*sin(PI*p),.34*fade,Color("#f3a947"))
				elif kind=="quake":
					line(UP*.14,q+UP*.14,.053*fade,Color("#713637"))
					shard(q+UP*.17,(UP+d)*.52*fade,.17*fade,GOLD)
		"rally","banner":
			var right := X.rotated(UP,Game.cam_yaw-rotation.y)
			var scale_mark := .12+.08*ease
			rune(0,UP*(1.97+.6*ease),right*scale_mark,UP*scale_mark,Color(GOLD,fade))
			for i in 6:
				var d := Combat.dir(i*TAU/6+t*2.1)
				var q := d*(1.08+.42*ease)+UP*(.48+.48*p)
				rune(i%3,q,right*.092,UP*.092,Color(WHITE if i%2 else GOLD,fade))
				arc(UP*.16,1.54,i*TAU/6+t*2.1,.89,.116,Color(GOLD,fade))
		"aegis":
			for i in 5:
				var d := Combat.dir(i*TAU/5+t*2.35)
				var x := d.cross(UP)*.32
				var q := d*1.08+UP*(1.0+.17*sin(t*4+i))
				var top := q+UP*.39
				var bottom := q-UP*.34
				for side: int in [-1,1]:
					var corner := q+x*side
					tri(bottom,top,corner,Color(BLUE,.44))
					line(corner,top,.05,BLUE)
					line(corner,bottom,.045,WHITE)
	upload()
