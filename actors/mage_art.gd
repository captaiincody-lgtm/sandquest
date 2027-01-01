extends "res://actors/weave_art.gd"
## Persistent fields and ice move with their gameplay nodes. One-shot seals fade on their own.
const LIFE := {"chain_lightning":.36,"tidal_burst":.79,"mending_light":1.35,
	"blessing":1.45,"condemn":1.05,"radiant_burst":.94}
const GOLD := Color("#ffbf43")
const ICE := Color("#7deaff")
const MINT := Color("#63ffa8")
const AMBER := Color("#ff5a1e")
const DARK := Color("#a153ff")

func paint(t: float, _points := {}) -> void:
	var tick := int(t*30)
	if tick == _frame: return
	_frame = tick
	vertices.clear()
	shades.clear()
	var p := clampf(t/maxf(_life,.001),0,1)
	match kind:
		"pool": _fire(t)
		"cloud": _venom(t)
		"vortex": _twister(t)
		"chain_lightning": _crack(p)
		"glacial_lances":
			shard(Vector3.ZERO,Vector3.BACK*1.15,.17,ICE)
			for i in 4:
				var d := Vector3(cos(i*PI/2),sin(i*PI/2),0)
				shard(d*.14-Vector3.BACK*.48,d*.15-Vector3.BACK*.57,.074,WHITE)
				line(d*.09,d*.15-Vector3.BACK*1.85,.025,Color(ICE,.6))
		"tidal_burst": _tide(p)
		"mending_light": _heal(p)
		"blessing": _wings(p)
		"condemn": _verdict(p)
		"radiant_burst": _sun(p)
	upload()

# A wide base splits into two tapering tongues. Phase lags toward the tips.
func _flame(at: Vector3, h: float, phase: float, lean: float) -> void:
	var side := Vector3.RIGHT.rotated(UP,Game.cam_yaw-rotation.y)
	var bend := side*(.16*sin(phase)+lean)
	var tip := at+(UP+bend+side*.15*sin(phase-2))*h
	var waist := at+(UP*.52+bend*.57+side*.11*sin(phase+1))*h
	var foot := at+UP*.16*h
	var w := side*h*.25
	var red := Color("#ff3815")
	var hot := Color("#ff9516")
	tri(at-w*.64,foot-w,waist,red)
	tri(at+w*.64,foot+w,waist,red)
	tri(at-w*.64,at+w*.64,waist,hot)
	tri(foot-w,foot+w,waist+w*.47,AMBER)
	tri(foot-w,waist-w*.5,waist+w*.47,AMBER)
	tri(waist-w*.5,waist+w*.47,tip,AMBER)
	tri(foot-w,foot,waist-w*(.86+.4*cos(phase)),hot)
	tri(foot-w*.71,foot+w*.8,waist+w*.17,hot)
	tri(foot,waist+w*.24,tip.lerp(waist,.33),hot)
	tri(at-w*.49,at+w*.49,waist+UP*h*.09,GOLD)
	tri(at-w*.31,at+w*.31,foot+UP*h*.14,WHITE)

func _fire(t: float) -> void:
	for i in 3:
		arc(UP*.1,3.2,i*TAU/3-t,2.12,.18,GOLD)
		arc(UP*.09,3.15,i*TAU/3-t,2.1,.47,AMBER,-2.9)
	for i in 36:
		var d := Combat.dir(i*2.4)
		var k := fposmod(i*.382+t*(1.25+i%4*.16),1)
		var base := d*(.42+2.5*sqrt(fposmod(i*.73,1)))+UP*.16
		var phase := i*4.2+t*(8+i%5)
		var h := (.91+.32*sin(phase)+.21*sin(phase*1.7))*(.79+.09*(i%5))
		_flame(base,h,phase,.07*cos(i))
		shard(base+UP*(.4+k*2)+d*k*.32,UP*.11,.054*(1-k),WHITE)

func _venom(t: float) -> void:
	var acid := Color("#bdff46")
	for i in 5:
		arc(UP*.12,4.5,i*TAU/5+t*.4,1.21,.19,acid)
		arc(UP*.17,4.3,i*TAU/5-t*.5,2.5,.6,Color(MINT,.55),-3.8,.32)
	for i in 26:
		var d := Combat.dir(i*2.4+t*.29)
		var k := fposmod(i*.37+t*.52,1)
		var at := d*(.56+3.13*fposmod(i*.62,1))+UP*(.41+k*1.74)
		var r := (.63+.5*sin(i*4.4))*sin(k*PI)
		var side := Vector3.RIGHT.rotated(UP,Game.cam_yaw)
		for j in 9:
			var a := j*TAU/9
			var b := (j+1)*TAU/9
			var v := at+(side*cos(a)+UP*sin(a)*.8)*r
			var w := at+(side*cos(b)+UP*sin(b)*.8)*r
			tri(at,v,w,Color("#70c43e",.34) if i%2 else Color("#3ab582",.26))
			if j<4: tri(v,w,w.lerp(at,.12),Color(acid,.66))
		shard(at+UP*r,UP*.12,.084*sin(k*PI),acid)

func _twister(t: float) -> void:
	for i in 3:
		var a := i*TAU/3-t*7
		arc(UP*.12,4.4,a,3.1,.41,AMBER,-3.96,.27)
		arc(UP*.34,.44,a+3.1,7.8,.65,AMBER,2.59,4.45)
		arc(UP*.38,.47,a+3.1,7.8,.18,GOLD,2.59,4.45)
	for i in 33:
		var k := fposmod(i*.377+t*.81,1)
		var d := Combat.dir(i*2.4+k*7.8-t*7)
		var base := d*(.49+k*2.58)+UP*(.31+k*4.48)
		var flow := d.cross(UP).dot(Vector3.RIGHT.rotated(UP,Game.cam_yaw))
		_flame(base,sin(PI*k)*(1.22+.31*sin(i*2+t*11)),i+t*10,flow*.81)
		shard(base+d*.32+UP*.65,UP*.14,.046,WHITE if i%4==0 else GOLD)

func _crack(p: float) -> void:
	var a := UP*5
	for i in 9:
		var b := UP*(8-i)*.55
		if i<8: b += Combat.dir(i*4.3+floorf(p*5))*.39
		line(a,b,.13*(1-p),Color("#4967ff"))
		line(a,b,.055*(1-p),WHITE)
		a=b
	for i in 8:
		var d := Combat.dir(i*TAU/8)+UP*sin(i*3.8)
		shard(d*1.45*p,d*.49*(1-p),.089,ICE if i%2 else GOLD)

func _tide(p: float) -> void:
	var r := 6.0*(1-pow(1-p,3))
	for i in 12:
		var a := i*TAU/12+p*.5
		var d := Combat.dir(a)
		var h := sin(PI*pow(p,.62))*(1.23+.47*sin(i*4))
		var crest := d*r+UP*(h+.12)
		var base := d*(r-1.18*h)+UP*.08
		var side := d.cross(UP)*r*.28
		tri(base,crest-side,crest+side,Color("#2389ff",.7))
		arc(UP*(h+.12),r,a-.27,.54,.39*(1-p),ICE)
		for j in 3:
			shard(crest+side*(j-1)*.68+UP*h*j*.27,(d+UP*(1-2*p))*.41*(1-p),.1*(1-p),WHITE)

func _heal(p: float) -> void:
	for i in 3:
		arc(UP*.13,2.6,i*TAU/3+p*3,2,.22*(1-p),GOLD)
		arc(UP*.14,2.4,i*TAU/3+p*3,4,.19*(1-p),MINT,-1.85,2.8*p)
	for i in 15:
		var k := fposmod(p+i*.37,1)
		var at := Combat.dir(i*2.4+p)*(.94+i%4*.57)+UP*(.24+3*k)
		var w := .22*sin(PI*k)*sin(PI*p)
		for d in [UP,Vector3.RIGHT,Vector3.BACK]:
			line(at-d*w,at+d*w,w*.27,WHITE if i%3==0 else MINT)

func _wings(p: float) -> void:
	var f := minf(1,p*5)*minf(1,(1-p)*4)
	var top := UP*(2.56+.33*sin(p*PI))
	arc(top,.8*f,p*5,TAU,.12*f,GOLD)
	for i in 8:
		shard(top+Combat.dir(i*PI/4+p*5)*.8*f,UP*.22*f,.08*f,WHITE)
	for side in [-1,1]:
		var out := Vector3.RIGHT.rotated(UP,Game.cam_yaw-rotation.y)*float(side)
		var joint := out*1.44*f+UP*(1.51+f*.97)
		var shoulder := out*.23+UP*1.28
		for i in 9:
			var k := i/8.0
			var root := joint.lerp(shoulder,k)
			var reach := 2.12-.7*k
			var tilt := .63-1.34*k+.19*sin(p*TAU)
			var tip := root+(out*reach*cos(tilt)+UP*reach*sin(tilt))*f
			var mid := root.lerp(tip,.43)
			var w := (UP*cos(tilt)-out*sin(tilt))*.16*f
			tri(root,mid-w,tip,GOLD)
			tri(root,mid+w,tip,WHITE)
			tri(root,mid-w*.56,tip,WHITE)
			shard(tip-UP*p*.78,UP*.15*f,.057*f,GOLD)
		line(shoulder,joint,.093*f,GOLD)
		shard(joint,UP*.3*f,.16*f,WHITE)

func _verdict(p: float) -> void:
	var f := minf(1,(1-p)*3)
	for i in 6:
		var a := i*TAU/6-p
		var d := Combat.dir(a)
		arc(UP*.14,5,a,1.04,.24*f,DARK)
		line(d*4.64+UP*.18,Combat.dir(a+TAU/3)*4.64+UP*.18,.044*f,GOLD)
		var at := d*(4.4-3.45*sqrt(p))+UP*(2.7-2.12*p)
		shard(at,(UP+d)*-.83*f,.19*f,DARK)
		shard(at+UP*.16,UP*.42*f,.071*f,WHITE)
	arc(UP*(3.6-3.4*p),2.6-p*2,p*4,TAU,.13*f,GOLD)

func _sun(p: float) -> void:
	var f := (1-p)*(1-p)
	line(Vector3.ZERO,UP*10,1.18*f,Color(GOLD,.48))
	line(Vector3.ZERO,UP*10,.54*f,WHITE)
	for i in 16:
		var d := Combat.dir(i*TAU/16)
		var at := d*4.5*sqrt(p)+UP*.2
		shard(at,UP*(1.6+i%2)*sin(PI*sqrt(p)),.21*(1-p),GOLD)
		line(at,at-d*1.8*(1-p),.074*(1-p),WHITE)
		shard(at+UP*(i%5)*p,UP*.34*(1-p),.103*(1-p),WHITE)
	arc(UP*.2,4.5*sqrt(p),0,TAU,.28*(1-p),GOLD)
