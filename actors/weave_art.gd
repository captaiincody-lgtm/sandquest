extends MeshInstance3D
## One unlit mesh per spell. Coordinates are local to its actual impact or moving hitbox.
const UP := Vector3.UP
const WHITE := Color("#fff9e1")
var kind: String
var colors: Array[Color] = []
var vertices := PackedVector3Array()
var shades := PackedColorArray()
var _frame := -1
var _age := 0.0
var _life := 0.0
var _end := Vector3.ZERO
var _history := {}

func _init(form: String, inks: Array) -> void:
	kind = form
	for c in inks: colors.append(Color(c))
	mesh = ArrayMesh.new()
	material_override = Fx.flat(Color(1,1,1,.99), true)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _ready() -> void:
	set_physics_process(_life > 0)

## Short impacts finish independently, even when the damaging node has already expired.
func impact(at: Vector3, seconds: float, end := Vector3.ZERO) -> void:
	_life = seconds
	_end = end
	Game.fx.add_child(self)
	global_position = at
	paint(0.0)

func _physics_process(delta: float) -> void:
	if _life <= 0: return
	_age += delta
	if _age >= _life:
		queue_free()
		return
	paint(_age)

func ink(i: int) -> Color: return colors[i % colors.size()]

func tri(a: Vector3,b: Vector3,c: Vector3,tint: Color) -> void:
	vertices.append(a)
	vertices.append(b)
	vertices.append(c)
	for i in 3: shades.append(tint)

func line(a: Vector3,b: Vector3,w: float,c: Color) -> void:
	var axis := (b-a).normalized()
	var side := axis.cross(UP if absf(axis.y) < .95 else Vector3.RIGHT).normalized()*w
	for n in [side,axis.cross(side)]:
		tri(a-n,a+n,b+n,c)
		tri(a-n,b+n,b-n,c)

func shard(at: Vector3,axis: Vector3,w: float,c: Color) -> void:
	var dir := axis.normalized()
	var u := dir.cross(UP if absf(dir.y) < .95 else Vector3.RIGHT).normalized()*w
	var v := dir.cross(u)
	var rim := [at+u,at+v,at-u,at-v]
	for i in 4:
		var a: Vector3 = rim[i]
		var b: Vector3 = rim[(i+1)%4]
		tri(a,b,at+axis,c.lightened(.52) if i%2 else c)
		tri(a,b,at-axis*.55,c.darkened(.32))

## Tapered bands can spiral toward the centre and climb above the ground.
func arc(at: Vector3,r: float,start: float,sweep: float,w: float,c: Color,drift := 0.0,rise := 0.0) -> void:
	var n := maxi(5,ceili(absf(sweep)*6))
	var prev := Vector3.ZERO
	var edge := Vector3.ZERO
	for j in n+1:
		var p := float(j)/n
		var d := Combat.dir(start+sweep*p)
		var a := at+d*(r+p*drift)+UP*rise*p
		var b := a-d*w*(.14+.86*sin(PI*p))
		if j:
			tri(prev,edge,a,c)
			tri(a,edge,b,c)
		prev = a
		edge = b

func paint(t: float, points := {}) -> void:
	var f := int(t*30)
	if f == _frame: return
	_frame = f
	vertices.clear()
	shades.clear()
	var p := clampf(t/maxf(_life,.001),0,1)
	match kind:
		"wave":
			for i in colors.size():
				var base := Vector3(0,.87+i*.09,-1.57-i*.33)
				arc(base,2.14,-1.26,2.52,.6-i*.09,ink(i))
				arc(base+UP*.025,2.16,-1.19,2.38,.08,ink(i).lightened(.7))
			for s in [-1,1]:
				for i in 4:
					var k := fposmod(t*3+i*.25,1)
					shard(Vector3(s*(1.95-k*.3),.84+.19*sin(k*TAU),-.82-1.7*k),Vector3.BACK*.26,.08*(1-k),ink(i))
		"pool":
			for i in 3:
				var k := fposmod(t*.67+i/3.0,1)
				arc(UP*(.08+i*.015),3.2*k,t+i*2,5.7,.26,Color(ink(i),.66))
				arc(UP*.13,3.2,i*TAU/3-t,2.08,.16,ink(i))
			for i in 10:
				var k := fposmod(t*1.5+i*.37,1)
				shard(Combat.dir(i*2.4)*(1+i%4*.53)+UP*(.12+.48*sin(k*PI)),UP*.11,.1*sin(k*PI),ink(i))
		"nova":
			for i in 14:
				var d := Combat.dir(i*TAU/14)
				var a := d*(.12+3.3*sqrt(p))+UP*(.6+sin(PI*p)*(.5+i%4*.4))
				shard(a,(d+UP*.38)*(.94*(1-p)),.21*(1-p),ink(i))
				line(a-d*(1-p),a,.04*(1-p),WHITE)
			arc(UP*.22,3.6*sqrt(p),t,TAU,.44*(1-p),ink(0))
		"chain": _bolt(p)
		"rain":
			var tip := UP*.08
			var lean := Vector3(.55,7,-.32)
			line(tip,tip+lean*pow(1-p,3),.12*(1-p),ink(0))
			line(tip,tip+lean*pow(1-p,3),.055*(1-p),WHITE)
			for i in 7:
				var d := Combat.dir(i*TAU/7)
				shard(d*1.55*p+UP*(.18+sin(p*PI)),(d+UP*(1-2*p))*.32,.13*(1-p),ink(i))
		"spikes":
			for i in 5:
				var d := Combat.dir(i*TAU/5)
				var h := minf(1,p*5)*minf(1,(1-p)*2.3)
				var axis := (UP*(1.25+.38*(i%3))+d*.52)*h
				shard(d*.5+UP*(h*.38),axis,.34*h,ink(i))
		"vortex":
			for i in 3:
				var a := i*TAU/3-t*5
				arc(UP*.15,4.35,a,4.6,.49,ink(i),-3.8,1.8)
				arc(UP*.18,4.37,a,4.6,.083,ink(i).lightened(.64),-3.8,1.8)
				var k := fposmod(t*1.5+i*.33,1)
				shard(Combat.dir(a+4.6*k)*(4.35-3.8*k)+UP*(.15+1.8*k),UP*.19,.14,WHITE)
		"orbit","seekers":
			for i in points: _comet(i,points[i],t)
		"brand","aura":
			var brand := kind == "brand"
			var r := 2.2-t if brand else 3.0
			for i in 8:
				var a: float = i*PI/4+t*(3 if brand else .75)
				var d := Combat.dir(a)
				arc(UP*.14,r,a+.045,.69,.21,ink(i))
				arc(UP*.17,r*.82,-a,.66,.08,ink(i+1))
				shard(d*r+UP*.29,UP*(.25+.12*sin(t*TAU*2)),.13,ink(i).lightened(.45))
				if brand and i%2 == 0:
					line(d*r*.8+UP*.19,Combat.dir(a+PI/2)*r*.8+UP*.19,.045,WHITE)
			if brand: shard(UP*(2.2-t*.5),UP*(.32+t*.22),.21,ink(1))
		"beam":
			var w := maxf(.01,1-t/.32)
			var base := Vector3(0,.96,.4)
			line(base,base+Vector3.BACK*16,.18*w,WHITE)
			for i in colors.size():
				var prev := base
				for j in 33:
					var a := j*.47-t*19+i*TAU/colors.size()
					var b := base+Vector3(cos(a)*.48*w,sin(a)*.48*w,j*.5)
					if j: line(prev,b,.115*w,ink(i))
					prev = b
	upload()

func upload() -> void:
	var batch := mesh as ArrayMesh
	batch.clear_surfaces()
	if vertices.is_empty(): return
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = shades
	batch.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

func _bolt(p: float) -> void:
	var prev := Vector3.ZERO
	var n := clampi(ceili(_end.length()*2),4,36)
	for j in range(1,n+1):
		var a := _end*float(j)/n
		var phase := j*5.1+floorf(p*4)*2
		if j < n: a += Vector3(sin(phase),cos(phase*3),sin(phase*2))*.28
		line(prev,a,.11*(1-p),ink(0))
		line(prev,a,.046*(1-p),WHITE)
		if j%4 == 2: line(a,a+Vector3(sin(phase),.4,cos(phase))*.78,.035*(1-p),ink(0))
		prev = a
	shard(_end,UP*.41*(1-p),.25*(1-p),ink(0))

func _comet(i: int, at: Vector3,t: float) -> void:
	var path: Array = _history.get_or_add(i,[])
	path.push_front(at)
	if path.size() > 9: path.pop_back()
	for j in range(1,path.size()):
		line(path[j-1],path[j],.15*(1-j*.1),Color(ink(i),1-j*.1))
	var axis := UP*.35
	if kind == "seekers" and path.size() > 1 and not at.is_equal_approx(path[1]): axis = at.direction_to(path[1]) * -.43
	shard(at,axis,.23,ink(i))
	if kind == "orbit": arc(at,.43,t*7+i,4.8,.09,ink(i+1))
