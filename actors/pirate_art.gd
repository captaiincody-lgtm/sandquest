extends "res://actors/weave_art.gd"
## Local +Z points down the barrel or along the strike.
const LIFE := {"rushing_barrage":.14,"knockout":.34,"ground_pound":.79,"cyclone_kick":.31,
	"fan_the_hammer":.11,"bullet_storm":.12,"dead_eye":.27,"detonate":.69}
const GUNS := ["fan_the_hammer","bullet_storm"]
const GOLD := Color("#ffbc42")
const RED := Color("#ff5431")
const SEA := Color("#3bdbcb")
const FWD := Vector3.BACK
var beat := 0
var last := 2.0     # seconds on a keg's fuse
var skull := false

func paint(t: float, _points := {}) -> void:
	var tick := int(t*45)
	if tick==_frame: return
	_frame=tick
	vertices.clear()
	shades.clear()
	var p := clampf(t/maxf(.001,_life),0,1)
	match kind:
		"rushing_barrage","knockout":
			var big := kind=="knockout"
			var hand := Vector3.RIGHT*(.36 if beat%2 else -.36)
			var fist := FWD*(.42+1.12*sqrt(p))+hand+UP*(.14+p if big else .14)
			for i in 6:
				var offset := (UP*sin(i*PI/3)+Vector3.RIGHT*cos(i*PI/3))*.24
				line(hand+offset, fist+offset,.035*(1-p),GOLD if i%2 else WHITE)
			_flash(fist,p,1.46 if big else .73,GOLD)
		"cyclone_kick":
			for i in 3:
				var a := i*TAU/3+p*5.4
				var h := UP*(.39+i*.27)
				arc(h,3.1,a,-2.79,.57*(1-p),SEA,-1.94,-.3)
				arc(h+UP*.04,3.12,a,-2.79,.12*(1-p),WHITE,-1.94,-.3)
				shard(h+Combat.dir(a)*3.1,Combat.dir(a+PI/2)*.58,.13*(1-p),WHITE)
		"ground_pound":
			for i in 15:
				var d := Combat.dir(i*2.4)
				var r := 4.9*minf(1,p*4)
				var mid := d*r*.57+d.cross(UP)*.32+UP*.08
				line(UP*.08,mid,.084*(1-p),GOLD)
				line(mid,d*r+UP*.08,.036*(1-p),RED)
				var size := (.17+i%4*.09)*(1-p)
				var at := d*r*(.52+.12*(i%4))+UP*(.1+sin(p*PI)*(.71+.42*(i%4)))
				shard(at,(UP+d*.63)*size,size*.72,Color("#ac7053"))
			arc(UP*.12,5*sqrt(p),0,TAU,.59*(1-p),GOLD)
		"tracer":
			line(-FWD*1.64,FWD*.16,.048,GOLD)
			shard(Vector3.ZERO,FWD*.35,.092,WHITE)
		"fan_the_hammer","bullet_storm":
			var muzzle := FWD*.47
			shard(muzzle,FWD*(1-p)*1.27,.34*(1-p),GOLD)
			shard(muzzle,FWD*(1-p),.19*(1-p),WHITE)
			for i in 5:
				var d := Combat.dir(i*2.4)+UP*sin(i*4)
				shard(muzzle+d*p*.67,d*.33*(1-p),.054*(1-p),RED)
		"dead_eye":
			var x := Vector3.RIGHT.rotated(UP,Game.cam_yaw-rotation.y)
			for i in 24:
				var a := i*PI/12
				var d := x*cos(a)+UP*sin(a)
				var next := x*cos(a+PI/12)+UP*sin(a+PI/12)
				var r := 1.16-.75*sqrt(p)
				line(d*r,next*r,.057*(1-p),RED)
				if i%6==0: line(d*r*.55,d*r*1.36,.061*(1-p),WHITE)
			_flash(Vector3.ZERO,p,.81,GOLD)
		"keg": _keg(t)
		"mine":
			var pulse := .5+.5*sin(t*10)
			arc(UP*.09,1.5,t*2,TAU,.074,Color(RED,.35+.63*pulse))
			for i in 6:
				var d := Combat.dir(i*PI/3)
				shard(d*.26+UP*.14,d*.19,.084,Color("#8a91b0"))
			shard(UP*.38,UP*.13,.11,RED.lerp(WHITE,pulse))
		"detonate": _blast(p,beat*.1)
	upload()

func _flash(at: Vector3,p: float,size: float,c: Color) -> void:
	for i in 11:
		var d := Combat.dir(i*2.4)+UP*sin(i*3.8)
		shard(at+d*size*p,d*size*.52*(1-p),size*.097*(1-p),WHITE if i%3 else c)

func _keg(t: float) -> void:
	var left := clampf(1-t/maxf(.1,last),0,1)
	for i in 12:
		var d := Combat.dir(i*PI/6)
		var e := Combat.dir((i+1)*PI/6)
		var a := d*.47+UP*.06
		var b := e*.47+UP*.06
		var plank := Color("#954733") if i%2 else Color("#c86332")
		tri(a,b,a+UP,plank)
		tri(b,b+UP,a+UP,plank)
		tri(a+UP,b+UP,UP*1.06,plank)
		for y in [.21,.91]: line(d*.49+UP*y,e*.49+UP*y,.074,Color("#434268"))
		var f := fposmod(i*.23+t*1.71,1)
		shard(d*(5.8-f*5)+UP*.24,-d*.47,.089,GOLD)
	arc(UP*.14,1.41,0,TAU*left,.19,RED)
	var tip := UP*(1.08+left*.64)+Vector3.RIGHT*left*.31
	line(UP*1.05,tip,.043,GOLD)
	_flash(tip,fposmod(t*6,1),.53,RED)
	if skull: _skull(UP*.6+Combat.dir(Game.cam_yaw-rotation.y)*.56,.3) # last, so it's on top

# Faces the camera, so the warning can be read from any side.
func _skull(at: Vector3,r: float) -> void:
	var x := Vector3.RIGHT.rotated(UP,Game.cam_yaw-rotation.y)
	var out := Combat.dir(Game.cam_yaw-rotation.y)*.02
	var bone := Color("#f6efd8")
	var ink := Color("#241a2e")
	for i in 12:
		var a := i*PI/6
		var b := a+PI/6
		tri(at,at+(x*cos(a)+UP*sin(a)*.92)*r,at+(x*cos(b)+UP*sin(b)*.92)*r,bone)
	for s: float in [-1.0,1.0]:
		tri(at+x*r*.58*s-UP*r*.5,at-UP*r*.5,at+x*r*.5*s-UP*r*1.25,bone)
		tri(at-UP*r*.5,at-UP*r*1.25,at+x*r*.5*s-UP*r*1.25,bone)
		var eye: Vector3 = at+out+x*r*.42*s
		for i in 8:
			var a := i*PI/4
			tri(eye,eye+(x*cos(a)+UP*sin(a))*r*.27,eye+(x*cos(a+PI/4)+UP*sin(a+PI/4))*r*.27,ink)
		line(at+out+x*r*.18*s-UP*r*.85,at+out+x*r*.18*s-UP*r*1.22,.02,ink)
	tri(at+out-UP*r*.12,at+out+x*r*.13-UP*r*.42,at+out-x*r*.13-UP*r*.42,ink)

func _blast(p: float,r: float) -> void:
	var x := Vector3.RIGHT.rotated(UP,Game.cam_yaw-rotation.y)
	arc(UP*.19,r*sqrt(p),0,TAU,.45*(1-p),GOLD)
	for i in 13:
		var d := Combat.dir(i*2.4)
		var at := d*r*.58*sqrt(p)+UP*(.28+p*(1.3+i%4*.74))
		var size := sin(PI*sqrt(p))*minf(1.5,r*.28)
		var cloud := Color("#54445a",.76*(1-p)) if p>.36 else RED.lerp(GOLD,float(i%3)*.34)
		for j in 8:
			var a := j*PI/4
			tri(at,at+(x*cos(a)+UP*sin(a))*size,at+(x*cos(a+PI/4)+UP*sin(a+PI/4))*size,cloud)
		shard(at+d*r*.41*p,(d+UP*(1-2*p))*(1-p),.11*(1-p),WHITE)
	_flash(UP*.65,p,r*.72,GOLD)
