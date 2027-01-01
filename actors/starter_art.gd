extends "res://actors/mage_art.gd"
## Local +Z follows the cast. Projectile accents are children of the moving hitbox.
const PROJECTILES := {"knife":"fan_of_knives","fire":"fireball","ball":"cannonball"}
const TIMES := {"shield_bash":.36,"whirlwind":.27,"vanish":.34,"shadowstep":.41,
	"fan_of_knives":.31,"fireball":.73,"frost_nova":.84,"cannonball":.34,"shell":.66,
	"anchor_slam":.85,"arrow_rain":Skills.RAIN_DELAY+(Skills.WAVES-1)*Skills.RAIN_GAP+.32}
const F := Vector3.BACK
const X := Vector3.RIGHT
const SEA := Color("#43cdd6")
const STEEL := Color("#8994ab")

func _ready() -> void:
	set_physics_process(_life>0 or kind in PROJECTILES)

func _physics_process(delta: float) -> void:
	if _life>0:
		super(delta)
	else:
		_age+=delta
		paint(_age)

func paint(t: float, _points := {}) -> void:
	var tick := int(t*45)
	if tick==_frame: return
	_frame=tick
	vertices.clear()
	shades.clear()
	var p := clampf(t/maxf(_life,.001),0,1)
	var f := 1-p
	match kind:
		"shield_bash":
			var centre := UP*.97+F*(.86+1.9*sqrt(p))
			for i in 12:
				var a := i*PI/6
				var d := X*cos(a)+UP*sin(a)
				var e := X*cos(a+PI/6)+UP*sin(a+PI/6)
				var r := .61+.63*p
				tri(centre+F*.25,centre+d*r,centre+e*r,Color(GOLD,.36*f))
				line(centre+d*r,centre+e*r,.09*f,GOLD)
				shard(centre+d*r*1.31,(F+d)*.47*f,.074*f,WHITE)
			for d in [UP,X]: line(centre+F*.26-d*.54,centre+F*.26+d*.54,.1*f,WHITE)
		"whirlwind","fan_of_knives":
			var steel := kind=="whirlwind"
			for i in 3:
				var a := i*TAU/3+p*4.4
				var base := UP*(.29+i*.34)
				var r := 3.4 if steel else 2.6*sqrt(p)
				arc(base,r,a,-2.7,.57*f,ICE if steel else DARK,-1.76,.34)
				arc(base+UP*.04,r+.02,a,-2.7,.094*f,WHITE,-1.76,.34)
				shard(base+Combat.dir(a)*r,Combat.dir(a+PI/2)*.68,.12*f,GOLD if steel else WHITE)
		"arrow_rain": _volley(t)
		"vanish","shadowstep":
			for i in 14:
				var d := Combat.dir(i*2.4)
				var at := d*(.37+p*.93)+UP*(.18+p*(1.2+i%4*.36))
				shard(at,UP*.54*f,.24*f,DARK if i%2 else Color("#442162"))
			if kind=="shadowstep":
				for s in [-1,1]:
					var a := UP*.98+F*1.37
					var d := (UP+X*float(s))*.92
					line(a-d,a+d,.122*f,DARK)
					line(a-d,a+d,.046*f,WHITE)
					arc(UP*(.54 if s==1 else 1.34),2.37,-1.22,2.44,.44*f,DARK,0,.58*s)
		"knife":
			shard(Vector3.ZERO,F*.63,.108,WHITE)
			line(-F*.18,-F*minf(2.4,t*24+.22),.055,DARK)
			line(-F*.18-X*.15,-F*.18+X*.15,.046,GOLD)
		"fire","ball":
			var hot := kind=="fire"
			for i in 9:
				var a := i*2.4+t*13
				var d := UP*sin(a)+X*cos(a)
				var k := fposmod(i*.38+t*3.4,1)
				var at := d*(.33 if hot else .29)-F*k*(1.6 if hot else .86)
				shard(at,-F*.55*(1-k),.16*(1-k),AMBER if hot else STEEL)
			_orb(hot)
			if hot: shard(-F*.31,-F*1.7,.25,AMBER)
		"fireball":
			for i in 17:
				var at := Combat.dir(i*2.4)*sqrt(p)*(1.83+i%4*.45)
				_flame(at,(1.2+i%5*.44)*sin(PI*sqrt(p)),i+t*14,.25*sin(i))
			arc(UP*.13,3.2*sqrt(p),0,TAU,.44*f,GOLD)
		"frost_nova":
			for i in 18:
				var d := Combat.dir(i*TAU/18)
				var k := clampf(p*1.37-i%3*.1,0,1)
				var h := sin(PI*sqrt(k))
				var at := d*(1.68+i%3*1.38)*minf(1,k*5)+UP*.12
				shard(at,(UP*(1.4+i%4*.44)+d*.84)*h,.34*h,Color("#438bff"))
				shard(at+UP*h,(UP+d*.44)*.94*h,.15*h,ICE)
				shard(at+UP*(1.6+i%4*.7)*sqrt(k),UP*.22*f,.11*f,WHITE)
			arc(UP*.13,5*sqrt(p),0,TAU,.41*f,ICE)
		"cannonball":
			shard(F*.45,F*1.81*f,.47*f,GOLD)
			for i in 9:
				var d := X*cos(i*2.4)+UP*sin(i*2.4)
				shard(F*.57+d*.87*p,(F+d)*.75*f,.11*f,WHITE)
		"shell","anchor_slam":
			var wet := kind=="anchor_slam"
			var r := 4.4 if wet else 3.4
			for i in 21:
				var d := Combat.dir(i*2.4)
				var at := d*r*sqrt(p)+UP*(.12+sin(p*PI)*(.54+i%5*.44))
				shard(at,(d+UP*(1-2*p))*.75*f,.24*f,SEA if wet else AMBER)
				shard(at+UP*.43*f,UP*.24*f,.12*f,WHITE if wet else GOLD)
			for i in 3:
				arc(UP*.14,r*sqrt(p),i*TAU/3+t,2.13,.56*f,ICE if wet else GOLD,-.73,.43)
	upload()

# Low-poly shell with a lit upper rim. The moving shot owns the geometry.
func _orb(hot: bool) -> void:
	var radius := .43 if hot else .39
	for i in 10:
		var d := Combat.dir(i*TAU/10)
		var e := Combat.dir((i+1)*TAU/10)
		for j in 6:
			var a := (j-3)*PI/6
			var b := a+PI/6
			var lo := UP*sin(a)
			var hi := UP*sin(b)
			var c := (GOLD if hot else Color("#343052")).lightened(.55 if j==5 else .19 if j==4 else 0.0)
			if j<2: c=AMBER if hot else Color("#201e33")
			var x := (lo+d*cos(a))*radius
			var y := (hi+e*cos(b))*radius
			tri(x,y,(lo+e*cos(a))*radius,c)
			tri(x,y,(hi+d*cos(b))*radius,c)

func _volley(t: float) -> void:
	for wave in Skills.WAVES:
		var dt := t-Skills.RAIN_DELAY-wave*Skills.RAIN_GAP
		if dt < -Skills.RAIN_DELAY or dt>.32: continue
		var drop := clampf(-dt/Skills.RAIN_DELAY,0,1)
		var fade := 1-clampf(dt/.32,0,1)
		for i in 8:
			var d := Combat.dir(i*2.4+wave*.8)
			var tip := d*(.35+i*.43)+UP*(.1+drop*drop*6)
			var shaft := (UP-F*.18)*fade
			line(tip,tip+shaft*1.42,.039,WHITE)
			shard(tip+shaft*.22,-shaft*.34,.132*fade,GOLD)
			for s in [-1,1]:
				line(tip+shaft*1.1,tip+shaft*1.52+F*s*.13,.06*fade,MINT)
			if dt>=0: shard(tip+UP*.23,UP*.47*fade,.103*fade,GOLD)
		arc(UP*.13,3.6,t*4,TAU,.15*fade,MINT)
