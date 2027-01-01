extends "res://actors/weave_art.gd"
## Local +Z tracks the blades, even during the moving whirl and the growth phase.
const RED := Color("#ff492e")
const GOLD := Color("#ffb33e")
const VENOM := Color("#abff41")
const JADE := Color("#18d481")
const F := Vector3.BACK
const X := Vector3.RIGHT
const POSES := {"swing":[0,1,2,3,3], "charge":[0,1,2,3,2,1,0], "whirl":[0,1,2,3,3,3,3]}
const KINDS := ["swing","charge","whirl","swing_hit","charge_hit","whirl_hit","drink","grow","dazed"]
var boss: Mob

func _physics_process(delta: float) -> void:
	if kind=="slam": return super(delta)
	if not is_instance_valid(boss) or not boss.alive() or boss.state=="home":
		queue_free()
		return
	if kind=="charge_hit" and boss.stun>0:
		queue_free()
		return
	global_position = boss.global_position
	rotation.y = boss.facing
	scale = Vector3.ONE*boss.grow
	super(delta)

func paint(t: float, _points := {}) -> void:
	var tick := int(t*45)
	if tick==_frame: return
	_frame=tick
	vertices.clear()
	shades.clear()
	var p := clampf(t/_life,0,1)
	var fade := 1-p*p
	var ease := 1.0-pow(1-p,3)
	match kind:
		"slam": _slam(p)
		"swing","swing_hit":
			for side: int in [-1,1]:
				if kind=="swing":
					var q := UP*(1.2+p)+F*.84+X*side*(1.4-p*.85)
					shard(q,UP*(.14+.5*p),.09,GOLD)
					shard(q,X*.26*p,.065,WHITE)
				else:
					var k := clampf((p-(.17 if side<0 else 0.0))*1.5,0,1)
					var sweep := side*2.45*(1-pow(1-k,3))
					var a := UP*2.18
					arc(a,2.18,-side*1.25,sweep,.61*fade,Color(RED,fade),-.24,-1.85*k)
					arc(a,2.2,-side*1.25,sweep,.23*fade,Color(WHITE,fade),-.24,-1.85*k)
					shard(a+Combat.dir(-side*1.25+sweep)*1.96-UP*1.85*k,UP*.39*fade,.13*fade,GOLD)
		"charge":
			# The running speed only rises by 30% when he doubles in size.
			var reach := 15.0*Mob.strike_seconds(boss.def,"charge")*(1.0 if boss.grow==1 else 1.3)/boss.grow
			for i in 4:
				var tip := F*reach*(i+1)/4+UP*.2
				for side: int in [-1,1]:
					var q := tip-F*.67+X*side*.92
					line(q,tip,.105,RED)
					if i==mini(3,int(p*4)): line(q+UP*.08,tip+UP*.08,.075,WHITE)
		"charge_hit":
			for side: int in [-1,1]:
				var q := X*side*.85+F*1.3+UP*.92
				line(q,q-F*(1.4+ease*2.8),.11,RED)
				shard(q,F*.65,.17,WHITE)
				for i in 8:
					var k := fmod(t*3+i*.125,1)
					var dirt := X*side*(.4+k)+UP*sin(PI*k)*.55-F*k*3.8
					shard(dirt,-F*.52,.14*(1-k),GOLD if i%2 else Color("#ba6949"))
		"whirl":
			for i in 12:
				var a := i*TAU/12+p*2
				arc(UP*.18,boss.def.size*1.75,a,.49,.35,RED)
				shard(Combat.dir(a)*(2.9-p*1.3)+UP*(.3+p*.55),Combat.dir(a+PI/2)*.48,.14,GOLD)
		"whirl_hit":
			# The mob turns at 19 radians/sec. Trails sweep back from each blade.
			for i in 2:
				var a := i*PI
				var h := UP*(1.0+.43*sin(t*12+a))
				var r: float = boss.def.size*1.75
				arc(h,r,a,-2.85,.79,Color(RED,.82),-.72,.38)
				arc(h,r+.04,a,-2.55,.27,WHITE,-.72,.34)
				shard(h+Combat.dir(a)*r,Combat.dir(a+PI/2)*.65,.22,GOLD)
				for j in 6:
					var d := Combat.dir(a-j*.43)
					shard(d*(r+.22)+UP*(.28+j*.05),d*.31,.09,GOLD)
		"drink":
			var strength := smoothstep(.18,.6,p)
			for i in 18:
				var k := fmod(t*1.1+i*.173,1)
				var d := Combat.dir(i*2.4+p*6)
				var q := d*(.65+k*.72)+UP*(.3+k*2.5)
				shard(q,UP*.18*strength,.12*strength,VENOM if i%2 else JADE)
			for i in 3:
				arc(UP*.2,2.15-p,t*4+i*TAU/3,1.92,.27*strength,JADE,0,p*1.1)
		"grow":
			for i in 18:
				var a := i*TAU/18
				var q := Combat.dir(a)*(1.25+ease*.88)
				var h := sin(p*PI)*(1.2+(i%4)*.49)
				shard(q+UP*h,UP*h*.55,.22*fade,VENOM if i%2 else JADE)
				arc(UP*.2,2+ease,a,.36,.4*fade,Color(WHITE,fade))
		"dazed":
			for i in 5:
				var q := UP*(2.72+.16*sin(t*7+i))+Combat.dir(i*TAU/5+t*4)*.87
				shard(q,UP*.29,.08,GOLD)
				shard(q,X*.22,.07,WHITE)
				shard(q,F*.22,.07,WHITE)
	upload()

## A fast compression ring, then split stone and slower ballistic debris.
## Stays where the hit landed even after the charge runs past.
func _slam(p: float) -> void:
	var burst := minf(1, p*4.5)
	var fade := 1.0-smoothstep(.27,1.0,p)
	var wave := 1.0-pow(1.0-minf(p*1.55,1),3)
	var ground := UP*.12
	for i in 10:
		var a := TAU*i/10
		var d := Combat.dir(a)
		var side := Combat.dir(a+PI/2)
		var reach := 1.25+.18*((i*7)%5)
		var knee := ground+(d*.62+side*.16)*burst
		var tip := ground+d*reach*burst
		line(ground,knee,.071*fade,Color("#411f25",fade))
		line(knee,tip,.045*fade,Color("#411f25",fade))
		line(knee+UP*.03,tip+UP*.03,.025*fade,Color(GOLD,fade))
		if p<.64:
			arc(ground+UP*.06,.32+2.1*wave,a,.66,.42*(1-wave)+.08,Color(WHITE,1-p/.64))
			arc(ground,.22+2.0*wave,a,.66,.49,Color(RED,.86*(1-p/.64)))
		if p<.22:
			var flash := 1-p/.22
			shard(ground+d*(.2+burst*.64), (d+UP*(1.1+i%3*.45))*flash,.19*flash,WHITE if i%2 else GOLD)
		var k := minf(p*(1.0+.13*(i%4)),1)
		var lift := 4*k*(1-k)
		var rock := ground+d*(.32+reach*k)+UP*lift*(.62+.27*(i%3))
		shard(rock,(d*.21+UP*(.39-k*.62))*fade,.16*fade,Color("#ad6151") if i%2 else Color("#704049"))
		var dust := ground+d*(.45+wave*reach)+UP*.29*lift
		shard(dust,side*.44*fade,.24*fade,Color("#db9d64",fade*.72))
		shard(rock+side*.25+UP*.23,(d+UP*(1-2*k))*.2*fade,.055*fade,GOLD)
