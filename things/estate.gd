extends RefCounted
## Coordinates are local to Home. The middle of each storey stays open to the orchard.
const STEP := 4.5
const PAINT := {"cream":"#fff0c9","wine":"#94354c","rose":"#ff92a6","petal":"#ffd2c5","lilac":"#b88ce3","spruce":"#235054","jade":"#408461","lime":"#9fca5b","night":"#293455","linen":"#f8deb0","brass":"#ffbd55","pond":"#45bdbc","umber":"#542d2b","glass":"#77c8cc"}
var h
var b: Shapes.Batch
func _init(home) -> void:
	h = home
	b = h._b

func palette() -> Dictionary:
	var p := {}
	for k in PAINT:
		p[k] = Shapes.tinted("plaster", Color(PAINT[k]))
	p["tiles"] = Shapes.tinted("shingle", Color("#477189") if House.wood("roof") == "oak_log" else h._ink.roof)
	return p

func box(k:String,x:float,y:float,z:float,w:float,t:float,d:float,solid:=false) -> void:
	h._box(k, Vector3(x,y+t/2,z),Vector3(w,t,d),solid)

func roundel(k:String,x:float,y:float,z:float,r:float,r2:float,t:float,n:=10) -> void:
	b.add(k,Shapes.cyl(r,r2,t,n),x,y,z)
func tuft(k:String,x:float,y:float,z:float,r:float,sy:=1.0) -> void:
	b.add(k,Shapes.blob(r,sy,0),x,y,z,x+z)

func flowers(x:float,y:float,z:float,n:int) -> void:
	for i in n:
		var u := x + (i-(n-1)*0.5)*0.24
		var v := z+0.11*sin(i*4.0)
		tuft("jade" if i%2 else "lime",u,y,v,0.22,0.85)
		tuft(["rose","petal","brass","wine","lilac"][i%5],u,y+0.16+0.08*cos(i),v,0.135)

func carpet(x:float,y:float,z:float,w:float,d:float) -> void:
	for i in 4:
		box(["wine","brass","night","wine"][i],x,y+0.006*i,z,w-i*0.18,0.008,d-i*0.18)
	for i in 5:
		b.add("brass",Shapes.box(0.35,0.01,0.35),x,y+0.032,z+(i-2)*d*0.156,PI/4)
	for s in [-1,1]:
		for i in 14: box("linen",x+(i-6.5)*w/15,y,z+s*(d/2+0.08),0.06,0.012,0.19)

func cottage() -> void:
	if House.built("doors"):
		for x in [-6.1,-3.0,3.0,6.1]:
			box("trim",x,1.42,7.38,2,0.32,0.55)
			flowers(x,1.79,7.41,8)
			for s in [-1,1]: box("spruce",x+s*0.48,1.8,7.13,0.07,2.2,0.1)
	if House.built("porch"):
		carpet(0,0.53,9.35,2.65,4.1)
		for s in [-1,1]:
			roundel("copper",s*2.75,0.52,10.7,0.3,0.5,0.73)
			tuft("jade",s*2.75,1.66,10.7,0.63,1.4)
	if House.built("hearth"):
		carpet(0,0.53,2.4,7,8) if House.built("court") else carpet(0,0.53,0,7,10)
		for s in [-1,1]:
			banner(s*7.55,1.6,6.79)
			if House.built("court"):
				for x in [2.11,10.56,14.77]:
					for j in 15:
						var u:float=s*x+sin(j*0.87)*0.12
						var v:=0.45+j*0.35
						tuft("jade" if j%3 else "lime",u,v,7.33,0.29)
						if j%2: tuft("rose",u,v,7.56,0.13)

func banner(x:float,y:float,z:float) -> void:
	box("brass",x,y+2.5,z,1.65,0.1,0.14)
	box("wine",x,y+0.42,z,1.24,2.1,0.08)
	for i in 5: box("wine",x,y+i*0.09,z,0.23*(i+1),0.1,0.08)
	for s in [-1,1]:
		box("brass",x+s*0.52,y+0.53,z,0.04,1.96,0.11)
		b.add("brass",Shapes.box(0.53,0.53,0.04),x,y+1.17,z+s*0.06,0,0,PI/4)
		box("cream",x,y+0.91,z+s*0.09,0.09,1.13,0.04)

class Hatch extends Thing:
	var target: Vector3
	var down: bool
	func label() -> String: return "Enter the root cellar" if down else "Climb to the hall"
	func interact() -> void:
		Game.player.velocity = Vector3.ZERO
		Game.player.global_position = target
		Game.player.reset_physics_interpolation()
		Sfx.play("creak")

func cellar() -> void:
	# Paired hatches keep the terrain collision intact above this sealed room.
	box("paving",0,-6.35,0,17,0.35,11,true)
	box("stone",0,-1.9,0,17,0.35,11,true)
	for s in [-1,1]:
		box("stone",0,-6,s*5.5,17,4.2,0.4,true)
		box("stone",s*8.5,-6,0,0.4,4.2,11,true)
		for x in [-7,-3,1,5,8]:
			box("trim",x,-2.39,0,0.32,0.52,11)
			box("trim",x,-6,s*5.16,0.38,4.1,0.4)
			b.add("trim",Shapes.box(0.32,1.9,0.33),x,-3.55,s*5.07,0,-s*0.84)
		for x in [-5,-1,3,6.5]:
			if s==1:
				for i in 3:
					var u:float=x+(i-1)*0.93
					roundel("wallwood",u,-6,4.36,0.41,0.47,1.23)
					for a in [0.12,0.96]: roundel("metal",u,-6+a,4.36,0.48,0.48,0.1)
					tuft("rose" if i%2 else "lime",u,-4.75,4.36,0.35,0.54)
			else:
				for i in 4:
					box("trim",x,-5.8+i*0.78,-4.78,2.85,0.13,0.86)
					for j in 7:
						var u:float=x-1.12+j*0.37
						var v:= -5.67+i*0.78
						var k:String=["spruce","wine","copper","jade"][(j*i+j+i)%4]
						roundel(k,u,v,-4.6,0.135,0.12,0.34,6)
						roundel(k,u,v+0.34,-4.6,0.1,0.046,0.15,6)
						roundel("brass",u,v+0.49,-4.6,0.06,0.06,0.06,6)
				for u in [-1.32,1.32]: box("trim",x+u,-6,-4.78,0.11,3,0.8)
		h._lamp(Vector3(s*3.4,-3.25,-0.6),9,1.65)
	carpet(0,-5.99,0,4,6)
	for s in [-1,1]:
		for i in 4:
			b.add("trim",Shapes.box(0.3,1.45,0.35),s*7.9,-3.4,-4.6+i*3,0,0,s*0.56)
		for x in [-5,-1,3,6.5]:
			h._block(Vector3(x,-5,s*4.65),Vector3(2.8,2,1.18))
	for down in [true,false]:
		var y := 0.54 if down else -5.98
		var x := -7.75
		box("trim",x,y,1.8,1.85,0.06,2)
		box("floorwood",x,y+0.06,1.8,1.54,0.04,1.78)
		for s in [-1,1]: box("brass",x,y+0.11,1.8+s*0.65,1.58,0.03,0.11)
		roundel("brass",x,y+0.1,1.8,0.21,0.21,0.08)
		if not down:
			for u in [-0.47,0.47]: box("trim",x+u,y,1.8,0.11,4.1,0.12)
			for i in 11: box("wallwood",x,y+0.29+i*0.35,1.8,1,0.085,0.12)
		var t := Hatch.new()
		t.down=down
		t.target=h.to_global(Vector3(-7.35,-5.85,2.95) if down else Vector3(-7.75,0.78,0.72))
		t.reach=2.1
		h._things.append(t)
		Game.world._place(t,h.to_global(Vector3(x,y,1.8)))

# Bay coordinates run along the facade, with positive depth facing out.
func facade(x:float,y:float,z:float,turn:float,length:float,count:int,door:=-1,boxes:=false) -> void:
	var frame := Basis(Vector3.UP, turn)
	var span := length/count
	var put := func(k:String,u:float,v:float,w:float,a:float,t:float,d:float):
		var p:=Vector3(x,y,z)+frame*Vector3(u,v,w)
		b.add(k,Transform3D(frame,p)*Shapes.box(a,t,d))
	for i in count:
		var u := (i+0.5)*span-length/2
		if i!=door:
			h._block(Vector3(x,y+2.25,z)+frame*Vector3(u,0,0),Vector3(span,4.5,0.33),frame)
			for s in [-1,1]:
				put.call("cream",u+s*(span+1.88)/4,0,0,(span-1.88)/2,4.5,0.3)
				put.call("trim",u+s*0.96,0.88,0,0.16,2.82,0.44)
				put.call("spruce",u+s*1.34,1.1,0.2,0.54,2.28,0.15)
				for j in 4: put.call("jade",u+s*1.34,1.28+j*0.54,0.29,0.49,0.06,0.05)
			put.call("wallwood",u,0,0,1.9,1.07,0.31)
			put.call("cream",u,3.43,0,1.9,1.07,0.31)
			put.call("pane",u,1.07,0,1.88,2.36,0.08)
			for j in [-1,0,1]: put.call("trim",u+j*0.46,1,0,0.065,2.5,0.18)
			for j in [1.08,1.82,2.64,3.43]: put.call("trim",u,j,0,1.94,0.085,0.22)
			for j in [0.95,3.5]: put.call("trim",u,j,0,2.27,0.16,0.64)
			if boxes:
				put.call("umber",u,0.78,0.42,2.32,0.36,0.58)
				flowers(x+u,y+1.21,z+0.48,9)
		else:
			put.call("trim",u,3.55,0,span,0.96,0.4)
		put.call("trim",u-span/2,0,0,0.25,STEP,0.54)
		for s in [-1,1]:
			b.add("trim",Transform3D(frame*Basis(Vector3.BACK,s*0.78),Vector3(x,y+3.04,z)+frame*Vector3(u+s*span*0.46,0,0.16))*Shapes.box(0.16,1.6,0.22))
	put.call("trim",length/2,0,0,0.26,STEP,0.54)
	put.call("trim",0,4.06,0,length+0.42,0.44,0.65)
	put.call("brass",0,4.1,0,length+0.44,0.057,0.7)
	if door<0: put.call("stone",0,0,0,length,0.45,0.52)

func rail(x:float,y:float,z:float,length:float,side:=false) -> void:
	var n := ceili(length/0.55)
	for i in n+1:
		var u := (float(i)/n-0.5)*length
		var w:=0.18 if i%5==0 else 0.074
		box("trim",x+(0.0 if side else u),y,z+(u if side else 0.0),w,1,w)
	box("brass",x,y+0.95,z,0.17 if side else length,0.12,length if side else 0.17)
	h._block(Vector3(x,y+0.51,z),Vector3(0.16 if side else length,1.02,length if side else 0.16))

func staircase(y:float) -> void:
	# Continuous walkable ramp beneath individually nosed treads.
	var top := [Vector3(-18,y,-5),Vector3(-14.6,y,-5),Vector3(-14.6,y+STEP,-13),Vector3(-18,y+STEP,-13)]
	h._slab("trim",top.map(func(v): return v-Vector3.UP*0.26),top)
	for i in 24:
		var a := y+STEP*i/24
		var z := -5.0-i/3.0
		box("floorwood",-16.3,a-0.05,z-0.16,3.4,0.22,0.35)
		box("wine",-16.3,a-0.025,z-0.16,1.94,0.21,0.36)
		if i%2==0:
			for x in [-18,-14.6]: box("trim",x,a,z,0.12,1.16,0.12)
	for x in [-18,-14.6]:
		var rot := Basis(Vector3.RIGHT,atan2(STEP,8))
		b.add("brass",Transform3D(rot,Vector3(x,y+3.32,-9))*Shapes.box(0.16,0.13,Vector2(8,STEP).length()))
		h._block(Vector3(x,y+2.79,-9),Vector3(0.12,1.1,9.1),rot)

func manor() -> void:
	var floors := 4 if House.built("stars") else (3 if House.built("banquet") else (2 if House.built("library") else 1))
	h._porch()
	cottage()
	box("stone",0,-0.42,-10,38,0.68,34,true)
	box("paving",0,0.26,-10,38,0.235,34,true)
	orchard()
	for level in floors:
		var y:=0.5+level*STEP
		# The east return stops just short of the original spiral tower.
		for r in [Rect2(-19,-2,38,9),Rect2(-19,-27,12,14),Rect2(-19,-5,12,3),Rect2(-19,-13,1,8),Rect2(-14.6,-13,7.6,8),Rect2(-7,-27,15,5),Rect2(7,-7.6,12,5.6)]:
			box("floorwood",r.get_center().x,y-0.21,r.get_center().y,r.size.x,0.21,r.size.y,true)
		if level==0: box("floorwood",-16.3,y-0.21,-9,3.4,0.21,8,true)
		if level+1<floors: staircase(y)
		if level>0:
			for x in [-18,-14.6]: rail(x,y,-9,8,true)
			if level+1==floors: rail(-16.3,y,-5,3.4)
			rail(0,y,-2,14)
			rail(-7,y,-12,20,true)
			rail(0.5,y,-22,15)
			rail(7,y,-4.8,5.6,true)
			rail(13,y,-7.6,12)
			rail(8,y,-24.5,5,true)
		facade(0,y,7,0,38,9,4 if level==0 else -1,level%2==0)
		facade(-19,y,-10,-PI/2,34,8)
		facade(19,y,-0.3,PI/2,14.6,3)
		facade(-5.5,y,-27,PI,27,6)
		for x in [-7,7]:
			for z in [-2,-7.6] if x>0 else [-2,-8,-15,-22]:
				box("trim",x,y,z,0.45,STEP,0.45,true)
				for j in [0.0,3.96]: box("brass",x,y+j,z,0.59,0.25,0.59)
		for x in [-3.5,3.5]:
			box("trim",x,y,-2,0.28,STEP,0.28,true)
			box("trim",x,y,-22,0.28,STEP,0.28,true)
		for z in [-2,-22]:
			box("trim",0,y+4.04,z,14.6,0.42,0.49)
			for x in [-5,5]: banner(x,y+0.95,z)
		for x in [-13,13]: h._lamp(Vector3(x,y+3.22,1.8),9,0.85)
		for x in [-4,4]: h._lamp(Vector3(x,y+3.42,3.9),7,0.62)
		h._lamp(Vector3(-11,y+3.22,-10),10,0.85)
		h._lamp(Vector3(0,y+3.22,-24.5),10,0.85)
		if level>0: carpet(0,y+0.02,2.45,16,6.5)
		if level>0:
			for s in [-1,1]:
				banner(s*2.13,y+0.98,7.45)
				for u in [6.33,14.77]:
					roundel("brass",u*s,y+0.55,7.57,0.21,0.08,0.27)
					roundel("lantern",u*s,y+0.82,7.57,0.16,0.16,0.49)
					roundel("trim",u*s,y+1.31,7.57,0.27,0.05,0.23)
					box("trim",u*s,y+0.54,7.3,0.16,0.13,0.68)
		if level==1: library(y)
		if level==2: feast(y)
		if level==3: stars(y)
		if level>0:
			for i in 4: furniture(["bed","lamp","shelf","armchair"][i],-5.5+i*3.5,y,-25.1)
			for i in 3: furniture(["tank","plant","rack"][i],10+i*3.4,y,-5)
	# Restore the fireplace in the new west dining room.
	box("stone",-18.23,0.5,2.8,1.48,4.5,3.5,true)
	box("night",-17.46,0.58,2.8,0.12,2.32,2.55)
	box("trim",-17.4,2.94,2.8,0.8,0.28,4.2)
	for i in 9: roundel("ember",-17.24,0.6,1.8+0.25*i,0.26,0.02,0.61+0.64*absf(sin(i*2)),5)
	h._glow(Vector3(-16.6,1.8,2.8))
	roof(floors*STEP+0.5)

func roof(y:float) -> void:
	for r in [Rect2(-19,-2,38,9),Rect2(-19,-27,12,25),Rect2(-7,-27,15,5),Rect2(7,-7.6,12,5.6)]:
		var c:Vector2=r.get_center()
		box("trim",c.x,y-0.13,c.y,r.size.x+0.6,0.26,r.size.y+0.6,true)
		for i in 7:
			box("tiles",c.x,y+i*0.38,c.y,r.size.x+1.55-i*0.89,0.39,maxf(0.42,r.size.y+1.55-i*0.89))
		box("tiles",c.x,y+2.68,c.y,r.size.x-3.75,0.11,maxf(0.3,r.size.y-3.85))
	# Projecting gables with deep verges, paired dormers and gilded finials.
	for x in [-13.0,-6.0,0.0,6.0,13.0]:
		var a:=1.48 if x==0 else 1.0
		b.add("cream",Shapes.roof(5*a,3.6*a,5.6),x,y,5.22)
		for s in [-1,1]:
			b.add("tiles",Transform3D(Basis(Vector3.BACK,-s*0.965),Vector3(x+s*1.37*a,y+1.76*a,5.3))*Shapes.box(5.08*a,0.34,6.18))
			b.add("trim",Transform3D(Basis(Vector3.BACK,-s*0.965),Vector3(x+s*1.37*a,y+1.66*a,8.44))*Shapes.box(5.12*a,0.28,0.17))
		box("trim",x,y,8.12,5.6*a,0.25,0.45)
		box("trim",x,y,8.13,0.22,3.54*a,0.18)
		for i in 3:
			b.add(["trim","brass","glass"][i],Shapes.cyl((0.91-i*0.13)*a,(0.91-i*0.13)*a,0.12,12),x,y+1.4*a,8.24+i*0.11,0,PI/2)
		for i in 4: b.add("trim",Transform3D(Basis(Vector3.BACK,i*PI/4),Vector3(x,y+1.4*a,8.63))*Shapes.box(0.077,0.72*a,0.08))
		roundel("brass",x,y+3.56*a,8.25,0.16,0.02,1.1)
	for s in [-1,1]:
		var x:float=s*17.45
		roundel("stone",x,y,5.5,2.25,2.25,3,8)
		for i in 8:
			var u:=x+2.08*sin(i*PI/4)
			var z:=5.5+2.08*cos(i*PI/4)
			b.add("night",Shapes.box(0.68,1.52,0.16),u,y+1,z,i*PI/4)
			b.add("lantern",Shapes.box(0.36,1.12,0.21),u,y+1.2,z,i*PI/4)
		for i in 6: roundel("tiles",x,y+3+i*0.88,5.5,2.94-i*0.45,2.28-i*0.45,0.9,8)
		roundel("brass",x,y+2.87,5.5,2.86,2.86,0.18,8)
		roundel("brass",x,y+8,5.5,0.14,0.046,2.3)
		tuft("brass",x,y+8.35,5.5,0.3)
		box("wine",x+0.97,y+9,5.5,1.92,0.97,0.09)
		box("brass",x+0.97,y+9.38,5.5,1.92,0.13,0.11)
	for x in [-17.5,11.5]:
		box("brick",x,y,-1,1.24,4.84,1.84)
		box("stone",x,y+4.67,-1,1.54,0.34,2.1)
		for z in [-1.45,-0.55]: roundel("copper",x,y+4.96,z,0.32,0.4,0.76)

func orchard() -> void:
	box("meadow",0,0.5,-12,14,0.045,20)
	for s in [-1,1]:
		box("paving",0,0.55,-12+s*8.7,14,0.025,2.6)
		box("paving",s*5.98,0.55,-12,2,0.025,14.8)
		for t in [-1,1]:
			var x:float=s*3.98
			var z:float=-12+t*5.28
			box("stone",x,0.54,z,3.15,0.39,2.22,true)
			box("soil",x,0.93,z,2.9,0.07,2)
			for j in 3: flowers(x,1.13,z+0.61*(j-1),11)
			if t==1:
				furniture("armchair",s*3.5,0.59,-3.1,PI)
				continue
			roundel("bark",x,0.98,z,0.34,0.19,3.85,7)
			for i in 9:
				var a:=i*2.4
				var u:=x+sin(a)*1.23
				var v:=z+cos(a)*1.16
				b.add("bark", Shapes.cyl(0.14,0.08,2,5),x,3+i*0.12,z,a,0.77)
				tuft("rose" if i%2 else "petal",u,4.42+i*0.16,v,1.32,0.83)
				for j in 6: tuft(["wine","rose","petal"][j%3],u+cos(j)*0.98,4.12+i*0.16,v+sin(j)*0.94,0.46)
			tuft("petal",x,6.03,z,1.72,0.67)
		for i in 7:
			tuft("jade",s*6.63,1,-5.4-i*2.16,0.39,1.62)
	roundel("stone",0,0.55,-12,2,1.95,0.38,16)
	roundel("pond",0,0.94,-12,1.76,1.76,0.06,16)
	roundel("brass",0,1,-12,0.51,0.21,1.22)
	roundel("stone",0,2.15,-12,0.35,1.02,0.43,14)
	roundel("pond",0,2.58,-12,0.92,0.92,0.065,14)
	for s in [-1,1]:
		box("paving",0,0.55,-12+s*5.15,2.7,0.022,4.6)
		box("paving",s*4.1,0.55,-12,1.8,0.022,8.05)
		for i in 3:
			x_lantern(s*5.66,-6.1-i*5.95)
	roundel("paving",0,0.55,-12,3.92,3.92,0.03,24)
	for i in 10:
		var a:=i*TAU/10
		for j in 10:
			var t:=j/10.0
			var r:=0.9+0.51*t
			var fall:=1.63*(0.2*t+0.01)
			b.add("glass",Shapes.cyl(0.058,0.052,Vector2(0.051,fall).length()+0.008,6),r*sin(a),2.63-1.63*t*t,-12+r*cos(a),a,atan2(0.051,-fall))
		tuft("cream",sin(a)*1.41,1,cos(a)*1.41-12,0.14,0.4)
	roundel("brass",0,2.59,-12,0.24,0.09,0.47)
	tuft("brass",0,3.14,-12,0.23)
	h._block(Vector3(0,1.08,-12),Vector3(2.8,1.08,2.8))
	var fountain:=preload("res://things/fountain.gd").new()
	fountain.position=Vector3(0,1,-12)
	h.add_child(fountain)

func x_lantern(x:float,z:float) -> void:
	roundel("stone",x,0.58,z,0.32,0.19,0.56)
	roundel("lantern",x,1.14,z,0.18,0.21,0.4)
	roundel("tiles",x,1.54,z,0.36,0.05,0.27)


func furniture(k:String,x:float,y:float,z:float,angle:=0.0,festival:=false) -> void:
	var m:=MeshInstance3D.new()
	m.mesh=h.piece(k,h._ink)
	m.position=Vector3(x,y,z)
	m.rotation.y=angle
	h.add_child(m)
	if k=="armchair":
		h.seat(m.position, angle, festival)
	if h.BULK.has(k):
		var r:Array=h.BULK[k]
		h._block(Vector3(x,y+r[2]/2,z),Vector3(2*r[0],r[2],2*r[1]),m.basis)

func library(y:float) -> void:
	for i in 7:
		var x:= (i-3)*2.65
		box("trim",x,y,6.46,2.54,3.73,0.82,true)
		for j in 5:
			var v:=y+0.25+j*0.65
			box("night",x,v,6.02,2.32,0.56,0.11)
			for l in 10:
				var u:=x-1.016+l*0.224
				var t:=0.43+0.09*sin(i*13+j*37+l*5)
				var k:String=["wine","spruce","jade","copper","linen","night"][(i*5+j+l*7)%6]
				box(k,u,v,5.94,0.192,t,0.32)
				box("brass",u,v+0.08,5.77,0.175,0.026,0.025)
		box("brass",x,y+3.55,6,2.53,0.09,0.32)
	for s in [-1,1]:
		furniture("armchair",s*3.65,y,1.7,-s*PI/2)
		furniture("lamp",s*4.55,y,3.36)
	furniture("table",0,y,1.75)
	for i in 7: box(["wine","linen","spruce"][i%3],-1.15,y+0.92+i*0.09,1.82,0.91,0.087,0.67)
	for i in 2: box("cream",0.41+i*0.49,y+0.94,1.78,0.48,0.065,0.71)
	roundel("brass",1.36,y+0.92,1.69,0.16,0.055,0.45)
	roundel("linen",1.36,y+1.36,1.69,0.076,0.076,0.46)
	tuft("ember",1.36,y+1.94,1.69,0.08,1.75)

func feast(y:float) -> void:
	box("trim",0,y+0.88,2,10,0.17,2.42,true)
	box("linen",0,y+1.06,2,10.12,0.035,0.62)
	for s in [-1,1]:
		for i in 4:
			var x:float=(i-1.5)*2.42
			furniture("armchair",x,y,2+s*2.02,PI if s==1 else 0.0,true)
			roundel("cream",x,y+1.06,2+s*0.73,0.33,0.39,0.053)
			tuft("copper",x,y+1.19,2+s*0.73,0.23,0.57)
			roundel("brass",x+0.54,y+1.06,2+s*0.62,0.067,0.14,0.32)
		for t in [-1,1]: box("trim",s*4.5,y,2+t*0.88,0.24,0.94,0.24)
		for x in [1.8,4.56]:
			roundel("brass",s*x,y+1.09,2,0.19,0.069,0.56)
			roundel("linen",s*x,y+1.65,2,0.086,0.086,0.42)
			tuft("ember",s*x,y+2.19,2,0.075,1.85)
	roundel("spruce",0,y+1.09,2,0.23,0.38,0.67)
	flowers(0,y+1.82,2,5)

func stars(y:float) -> void:
	roundel("night",0,y+0.04,2,2.04,2.04,0.19,24)
	for i in 24:
		var a:=i*TAU/24
		b.add("brass",Shapes.box(0.11,0.065,0.42),sin(a)*1.72,y+0.23,2+cos(a)*1.72,a)
	roundel("brass",0,y+0.23,2,0.58,0.19,1.08)
	for j in 3:
		var rot:=Basis(Vector3.UP,j*PI/3)*Basis(Vector3.RIGHT,0.39*j)
		for i in 32:
			var a:=i*TAU/32
			var p:=Vector3(0,y+2.34,2)+rot*Vector3(sin(a),cos(a),0)*(1.03+0.13*j)
			b.add("brass",Transform3D(rot*Basis(Vector3.BACK,-a),p)*Shapes.box(0.26,0.057,0.065))
	tuft("pond",0,y+2.34,2,0.65)
	for s in [-1,1]:
		furniture("table",s*5,y,2)
		box("linen",s*5,y+0.94,2,2.6,0.04,1.1)
		for i in 5: tuft("brass",s*5+sin(i*2),y+1,2+cos(i)*0.39,0.074)
