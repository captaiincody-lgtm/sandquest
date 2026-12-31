extends "res://actors/weave_art.gd"
## Trails follow the projectile each tick. Impacts fade at 30 Hz. +Z points downrange.
const LIFE := {"ballista_shot":.46,"explosive_bolt":.25,"repeater":.16,
	"arrow_fan":.35,"evasive_volley":.41,"skypiercer":.5,"pinning_shot":.32,
	"detonate":.66,"snare":1.12,"hawk_strike":.73,"rain_of_ruin":.47,"launch":.44}
const F := Vector3.BACK
const X := Vector3.RIGHT
const AMBER := Color("#ffad35")
const FLAME := Color("#ff491a")
const JADE := Color("#51efbb")
const ICE := Color("#6addff")
const VIOLET := Color("#a78aff")
const SHOTS := ["ballista_shot","explosive_bolt","repeater","arrow_fan","evasive_volley","skypiercer","pinning_shot"]
var arrow: Node3D

func _physics_process(delta: float) -> void:
	if is_instance_valid(arrow):
		_end=to_local(arrow.global_position)
		_frame=-1
		paint(0)
	else:
		super(delta)

func finish(at: Vector3) -> void:
	_end=to_local(at)
	arrow=null
	_frame=-1
	paint(0)

func paint(t: float, _points := {}) -> void:
	if int(t*30)==_frame: return
	_frame=int(t*30)
	vertices.clear()
	shades.clear()
	var p := clampf(t/_life,0,1)
	material_override.albedo_color.a=minf(.98,(1-p)*2.8)
	match kind:
		"detonate": _blast(p)
		"snare": _snare(p)
		"hawk_strike": _hawk(p)
		"launch": _launch(p)
		"rain_of_ruin": _rain(p)
		_: _trail(p)
	upload()

func _trail(p: float) -> void:
	# Leave a short afterimage even if a point-blank arrow dies in one tick.
	var long := kind=="skypiercer"
	var heavy := kind=="ballista_shot"
	var tint := VIOLET if long else AMBER
	if kind=="pinning_shot": tint=ICE
	elif kind=="explosive_bolt": tint=FLAME
	elif kind in ["arrow_fan","evasive_volley"]: tint=JADE if kind=="arrow_fan" else ICE
	var width := (.16 if heavy or long else .064)*(1-p)
	var head := _end
	var start := head*maxf(p*.84,1.0-12/maxf(.01,head.length()))
	line(start,head,width,tint)
	line(start,head,width*.34,WHITE)
	shard(head,F*(.51 if heavy or long else .29)*(1-p),width*1.5,WHITE)
	if heavy or long:
		for i in 2:
			var prev := start
			for j in range(1,21):
				var a := i*PI+j*.49+p*5
				var u := j*.05
				var r := (.49 if heavy else .32)*sin(PI*u)
				var pos := start.lerp(head,u)+(X*cos(a)+UP*sin(a))*r
				line(prev,pos,width*.28,ICE if long else AMBER)
				prev=pos
		for j in 3:
			var center := start.lerp(head,.16+j*.3)
			var r := (.66-j*.17)*(1+p)
			for i in 12:
				var a := i*TAU/12+p
				var d := UP*cos(a)+X*sin(a)
				shard(center+d*r,d*(.26 if long and i%3==0 else .1),width*.36,tint)
	elif kind=="evasive_volley":
		arc(-UP*.68,1.45,p*4,3.1,.22,JADE,-.62,1.26)
	elif kind=="repeater":
		for i in 5:
			var a := i*TAU/5
			shard((UP*cos(a)+X*sin(a))*(.12+p*.6),F*.39,.067*(1-p),AMBER)
	for i in 9:
		var at := start.lerp(head,i*.11)
		at+=(UP*sin(i*4.1)+X*cos(i*4.1))*(.06+p*.62)
		shard(at,F*.13,.05*(1-p),tint if i%2 else WHITE)

func _blast(p: float) -> void:
	var r := 4*sqrt(p)
	arc(UP*.15,r,p,TAU,.42*(1-p),FLAME)
	arc(UP*.18,r*.93,p,TAU,.12,AMBER)
	for i in 24:
		var d := Combat.dir(i*2.4)
		var v := (d+UP*(.38+.36*(i%4))).normalized()
		var at := v*r+UP*.34
		shard(at,v*1.36*(1-p),.42*(1-p),FLAME if i%2 else AMBER)
		line(at-v*.62,at,.054*(1-p),WHITE)
		shard(d*r+UP*(.14+sin(p*PI)*(i%3+.5)),d*.24,.105*(1-p),AMBER)

func _snare(p: float) -> void:
	var r := 3*minf(1,sqrt(p*5))
	for i in 8:
		var a := i*PI/4
		var d := Combat.dir(a)
		var base := d*r+UP*.12
		arc(UP*.14,r,a+.03,.72,.16,ICE)
		arc(UP*.14,r*.83,-a+p*2,.74,.07,VIOLET)
		var spike := UP*(.79+.22*sin(16*p+i))-d*.28
		shard(base+spike*.56,spike,.19,ICE)
		if i%2==0:
			for j in 7:
				var k := j/7.0
				var c := base.lerp(UP*.85,k)+UP*(.26*sin(PI*k))
				var u := d*.21
				var v := (UP if j%2 else d.cross(UP))*.13
				for s in [-1,1]:
					line(c-u,c+v*s,.032,WHITE)
					line(c+u,c+v*s,.032,ICE)

func _hawk(p: float) -> void:
	# Open the spectral wings toward the camera even when the hawk dives across it.
	rotation.y=Game.cam_yaw
	var center := UP*(.45+1.4*p)
	for side in [-1,1]:
		var elbow: Vector3 = center+X*side*1.05+UP*.76
		for i in 8:
			var root := center.lerp(elbow,i/8.0)
			var tip := root+Vector3(side*(1.26+i*.17),.31+i*.125+p*.58,-.9+i*.13)*minf(1,.36+p*4)
			tri(root,root+UP*.33,tip,JADE if i%2 else AMBER)
			line(root+UP*.30,tip,.029,WHITE)
			shard(tip+UP*p,F*.17,.084,AMBER)
		for j in 3:
			var x: Vector3 = X*(side*(.24+j*.28))
			line(x+UP*1.35-F*.76,x+F*1.42,.067*(1-p),AMBER)
	shard(center, F*.57-UP*.32,.23,WHITE)
	arc(UP*.22,3.5*sqrt(p),p*5,TAU,.28,JADE)

func _launch(p:float) -> void:
	for i in range(-2,3):
		var d := Vector3(i*.18,1,.55)
		var tip := d*(1+6*p)
		line(d*3*p,tip,.059*(1-p),VIOLET)
		shard(tip,d*.38,.095,WHITE)

func _rain(p:float) -> void:
	for i in 5:
		var d := Combat.dir(i*TAU/5)
		var k := clampf(p*2.4-i*.12,0,1)
		var tip := d*(1.36 if i else 0.0)+UP*(.12+5.2*(1-k)*(1-k))
		var shaft := Vector3(.16,1,-.34)
		line(tip,tip+shaft*1.72,.038,WHITE)
		line(tip+shaft,tip+shaft*(1.72+1.65*(1-k)),.086,VIOLET)
		for side in [-1,1]:
			for fin in [X,F]:
				tri(tip,tip+shaft*.48+fin*side*.19,tip+shaft*.31,ICE)
				line(tip+shaft*1.28,tip+shaft*1.72+fin*side*.12,.05,AMBER)
		if k>=1: arc(tip,.66,p*4,TAU,.12,ICE)
