extends "res://actors/weave_art.gd"
## Short-lived skill meshes. All particles use fixed phases so they don't
## consume gameplay random numbers or compete with the shared dust pool.
const LIFE := {"shield_wall":1.65,"shield_charge":.18,"collision":.34,"bulwark_slam":.84,
	"piercing_lunge":.44,"thousand_thrusts":.21,"skyfall":.51,"landing":.74,
	"blood_frenzy":1.2,"earthsplitter":.69,"rampage":.38}
const F := Vector3.BACK
const X := Vector3.RIGHT
const GOLD := Color("#ffce59")
const BLUE := Color("#54cfff")
const MINT := Color("#61ffe0")
const FIRE := Color("#ff501e")
var follow: Node3D
var beat := 0

func paint(t: float, _points := {}) -> void:
	if is_instance_valid(follow):
		global_position = follow.global_position
		rotation.y = follow.facing
	if int(t*30) == _frame: return
	_frame = int(t*30)
	vertices.clear()
	shades.clear()
	var p := clampf(t/_life,0,1)
	material_override.albedo_color.a = minf(.98,(1-p)*3.5)
	match kind:
		"shield_wall": _aegis(p)
		"shield_charge":
			arc(UP*.96,1.72,-1.26,2.52,.45*(1-p),BLUE)
			for s in [-1,1]:
				var a := Vector3(s*1.22,1.05,.96)
				for i in 3:
					var b := a+UP*(i-1)*.34
					shard(b-F*(.4+p),F*(1.43-p),.11*(1-p),GOLD if i==1 else WHITE)
			_sparks(p,1.9,1.4,14,BLUE,GOLD)
		"collision":
			_sparks(p,2.4,2.2,24,GOLD,WHITE)
			for i in 9:
				var d := X*cos(i*TAU/9)+UP*sin(i*TAU/9)
				shard(UP+d*sqrt(p),d*(1-p)*1.1,.16*(1-p),BLUE if i%2 else WHITE)
		"bulwark_slam": _shock(p)
		"landing": _landing(p)
		"piercing_lunge","thousand_thrusts": _thrust(p)
		"skyfall":
			for i in 3: arc(UP*.12,1.6,i*TAU/3-t*8,3.8,.19,MINT,-1.35,3.8*p)
			_sparks(p,1.8,3.9,24,MINT,WHITE)
		"blood_frenzy":
			for i in 5:
				var a := i*TAU/5+t*6
				var r := 2.45-1.64*minf(1,p*3)
				arc(UP*.1,r+.44,a,2.9,.46,Color("#be143ecc"),-.7,2.4)
				arc(UP*.12,r+.45,a,2.9,.09,FIRE,-.7,2.4)
				shard(Combat.dir(a+2.9)*(r-.26)+UP*2.5,UP*.62,.12,GOLD)
			_sparks(p,2.7,3.3,42,FIRE,Color("#ff245d"))
		"earthsplitter":
			for s in [-1,1]:
				var prev := UP*.14
				for i in 6:
					var a := Vector3(s*(.24+i*.18),.14,(i%2)*.48+.2*i)
					line(prev,a,.115*(1-p),FIRE)
					line(prev+UP*.045,a+UP*.045,.038*(1-p),GOLD)
					prev = a
			_sparks(p,2.05,2.9,19,GOLD,FIRE)
		"rampage":
			for i in 2:
				var a := i*PI+t*20
				var h := UP*(.42+i*.66)
				arc(h,3.9,a,4.36,.84,Color("#ce163fab"),-1.6,.56)
				arc(h+UP*.04,3.91,a,4.36,.36,FIRE,-1.6,.56)
				arc(h+UP*.08,3.92,a,4.36,.1,GOLD,-1.6,.56)
			_sparks(p,4,1.75,32,FIRE,GOLD)
	upload()

func _sparks(p: float, radius: float, height: float, count: int, hot: Color, bright: Color) -> void:
	for i in count:
		var k := clampf(p*1.36-fmod(i*.137,.31),0,1)
		if k<=0 or k>=1: continue
		var d := Combat.dir(i*2.4)
		var pos := d*radius*sqrt(k)*(.44+.55*fmod(i*.71,1))
		pos.y = .12+height*(.31+.69*fmod(i*.371,1))*sin(PI*k)
		var v := (d+UP*(1-2*k))*(.11+.22*(1-k))
		shard(pos,v,.073*(1-k*k),hot if i%3 else bright)

# Convex, translucent kite shield with a double rim and gilded sun.
func _aegis(p: float) -> void:
	var size := minf(1,sqrt(p*8))*(1+.055*sin(p*TAU*3))
	var c := UP*1.73+F*1.24
	# Cant the crest toward the viewer so it stays readable in profile.
	var angle := sin(Game.cam_yaw-rotation.y)*.87
	var right := X.rotated(UP,angle)*size
	var front := F.rotated(UP,angle)*size
	var top := UP*size
	var rim := [top*1.77,right*.74+top*1.4,right*1.5+top*1.3,right*1.41-top*.24,
		right*.98-top*.96,-top*1.61,-right*.98-top*.96,-right*1.41-top*.24,
		-right*1.5+top*1.3,-right*.74+top*1.4]
	for i in rim.size():
		var a: Vector3 = rim[i]
		var b: Vector3 = rim[(i+1)%rim.size()]
		tri(c+front*.31,c+a,c+b,Color("#378aff62") if i%2 else Color("#185ed75a"))
		line(c+a,c+b,.073*size,BLUE)
		line(c+a*.88,c+b*.88,.029*size,WHITE)
		shard(c+a,top*.14,.091*size,GOLD)
	var sun := c+front*.36+top*.14
	for i in 8:
		var d := right*sin(i*PI/4)+top*cos(i*PI/4)
		shard(sun+d*.44,d*(.64 if i%4==0 else (.43 if i%2==0 else .22)),.083*size,GOLD)
		var a := p*TAU+i*PI/4
		shard(c+right*cos(a)*1.86+top*sin(a)*1.67,top*.17,.078*size,BLUE)
	shard(sun,top*.39,.245*size,WHITE)
	arc(UP*.12,1.95*size,p*5,TAU,.14,BLUE)
	_sparks(p,2.8,3.8,48,BLUE,GOLD)

func _landing(p: float) -> void:
	var height := 6.3*(1-p)*(1-p)
	var rose := Color("#ff486d")
	line(UP*.1,UP*height,.24*(1-p),MINT)
	line(UP*.1,UP*height,.094*(1-p),WHITE)
	for i in 8:
		var d := Combat.dir(i*PI/4)
		var side := d.cross(UP)
		var last := UP*.15
		for j in range(1,6):
			var at := UP*.15+(d*(j*.77)+side*(.35*sin(i*3+j*2)))*minf(1,sqrt(p*3))
			line(last,at,.101*(1-p),rose)
			line(last+UP*.049,at+UP*.049,.037*(1-p),WHITE)
			if j==3: line(at,at+(d+side)*.86,.057*(1-p),rose)
			last = at
		var k := sqrt(p)
		shard(d*3.6*k+UP*(.2+sin(PI*p)*1.37),(d+UP*.31)*(1-k)*1.62,.2*(1-p),MINT)
	_sparks(p,4.14,3.3,39,MINT,GOLD)

func _shock(p: float) -> void:
	var radius := 5.0
	for i in 12:
		var angle := i*TAU/12
		var d := Combat.dir(angle)
		var k := clampf(p*1.6-.09*(i%3),0,1)
		var h := sin(k*PI)*(2.45 if i%2 else 1.52)
		var base := d*radius*.76+UP*.18
		if h>.01:
			shard(base+UP*h*.37,(UP+d*.18)*h*.66,.16*h,BLUE)
			shard(base+UP*h*1.14,UP*.26,.12,GOLD)
		arc(UP*.16,radius*minf(1,sqrt(p*1.6)),angle,.49,.28,GOLD)
		line(d*.56+UP*.13,d*radius*sqrt(p)+UP*.13,.046,BLUE)
	_sparks(p,radius,2.5,45,BLUE,GOLD)

func _thrust(p: float) -> void:
	var long := kind=="piercing_lunge"
	var reach := 9.0 if long else 4.6
	var tip := reach*minf(1,.25+p*3.4)
	var c := UP*(1.0 if long else .78+.42*(beat%2))
	var tint := MINT if beat%2==0 else GOLD
	var start := c+F*(p*tip)
	line(start,c+F*tip,.155*(1-p),tint)
	line(start,c+F*tip,.055*(1-p),WHITE)
	shard(c+F*tip,F*.56,.24*(1-p),WHITE)
	for i in 2:
		var prev := start
		for j in 17:
			var a := i*PI+j*.53-p*TAU
			var point := start.lerp(c+F*tip,j/16.0)+(X*cos(a)+UP*sin(a))*(.55 if long else .26)*sin(j*PI/16)
			line(prev,point,.044*(1-p),tint)
			prev = point
	for i in 16:
		var d := X*sin(i*2.4)+UP*cos(i*2.4)
		shard(c+d*sqrt(p)*.96+F*tip*(.4+.04*i),F*.28,.063*(1-p),tint if i%2 else WHITE)
