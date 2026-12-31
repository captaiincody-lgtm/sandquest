extends Node3D
## Local +Z faces the customer. Only the counter is solid, as before.
var _lamp: MeshInstance3D
var _sign: MeshInstance3D
var _beam: MeshInstance3D
var _pans: Array[MeshInstance3D] = []
var _bubbles: Array[MeshInstance3D] = []
var _materials := {}
var _clock := 0.0

func _piece(batch: Shapes.Batch, at := Vector3.ZERO) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = batch.mesh(_materials)
	part.position = at
	add_child(part)
	return part

func _init(who: Dictionary) -> void:
	var brew: bool = who.trade == "Alchemist"
	var ink := Color(who.cloth)
	_clock = ink.r * 6.0
	_materials = {
		"stripe": Shapes.tinted("plaster", ink),
		"edge": Shapes.tinted("plaster", ink.darkened(0.38)),
		"cream": Shapes.tinted("plaster", Color("#ffedc2")),
		"ruby": Fx.flat(Color("#f15564")), "mint": Fx.flat(Color("#61f4ce")),
		"iris": Fx.flat(Color("#9792ff")), "shine": Fx.flat(Color("#fff3bf"))
	}
	var b := Shapes.Batch.new()
	b.add("darkwood", Shapes.box(2.5,0.8,0.62), 0,0,1.15)
	b.add("planks", Shapes.box(2.75,0.16,0.85), 0,0.8,1.15)
	for y in [0.08,0.68]:
		b.add("planks", Shapes.box(2.5,0.09,0.06), 0,y,1.48)
	b.add("stripe", Shapes.box(0.77,0.025,0.89), 0,0.96,1.15)
	b.add("stripe", Shapes.box(0.77,0.61,0.04), 0,0.36,1.58)
	for x in [-0.32,0.32]:
		b.add("gold", Shapes.box(0.04,0.6,0.02), x,0.37,1.607)
	for side in [-1,1]:
		for z in [-0.62,1.5]:
			var h := 2.53 if z > 0 else 3.03
			b.add("darkwood", Shapes.box(0.14,h+0.12,0.14), side*1.32,-0.12,z)
			for y in [0.12,0.75,h-0.34]:
				b.add("gold", Shapes.box(0.17,0.075,0.17), side*1.32,y,z)
		b.add("planks", Shapes.box(0.1,0.55,0.1), 1.32*side,2.02,1.5,0,0,side*0.74)
	b.add("darkwood", Shapes.box(3.64,0.11,0.13), 0,2.37,1.5)
	# Striped canvas changes pitch along its length, with stepped scallops.
	for i in 9:
		var x := (i-4)*0.36
		var fabric := "stripe" if i%2 == 0 else "cream"
		var p := Vector3(x,3.05,-0.89)
		for slope in [0.32,0.19,0.11]:
			b.add(fabric, Shapes.box(0.36,0.068,0.91), x,p.y,p.z,0,slope)
			p += Vector3(0,-sin(slope),cos(slope))*0.9
		b.add(fabric, Shapes.box(0.36,0.19,0.065), x,p.y-0.16,p.z)
		b.add(fabric, Shapes.box(0.26,0.07,0.065), x,p.y-0.23,p.z)
		b.add("gold", Shapes.box(0.16,0.045,0.07), x,p.y-0.275,p.z)
	_hang(brew)
	if brew: _apothecary(b)
	else: _market(b)
	_piece(b)

func _hang(brew: bool) -> void:
	var lamp := Shapes.Batch.new()
	lamp.add("metal", Shapes.cyl(0.018,0.018,0.22), 0,-0.22)
	lamp.add("lantern", Shapes.cyl(0.105,0.105,0.24,6), 0,-0.46)
	lamp.add("gold", Shapes.cyl(0.14,0.045,0.1,6), 0,-0.25)
	lamp.add("metal", Shapes.cyl(0.06,0.13,0.08,6), 0,-0.52)
	_lamp = _piece(lamp, Vector3(-1.67,2.38,1.5))
	var sign := Shapes.Batch.new()
	sign.add("metal", Shapes.cyl(0.02,0.02,0.19), 0,-0.19)
	sign.add("gold", Shapes.box(0.53,0.54,0.09), 0,-0.66)
	sign.add("edge", Shapes.box(0.46,0.47,0.1), 0,-0.625)
	var icon := ["..###..","...#...","..#.#..",".#...#.","#######","#######",".#####."] if brew else ["..###..",".#####.","..###..",".#####.","###.###","###.###",".#####."]
	for y in 7:
		for x in 7:
			if icon[y][x] == "#":
				sign.add("mint" if brew and y > 3 else "shine", Shapes.box(0.055,0.055,0.115), (x-3)*0.055,-0.25-y*0.055)
	_sign = _piece(sign, Vector3(1.69,2.38,1.5))

func _apothecary(b: Shapes.Batch) -> void:
	for i in 5:
		var x := -1.08+i*0.33
		var y := 1.13 if i < 2 else 1.15
		var z := 1.29 if i%2 else 1.03
		var color := ["iris","ruby","mint"][i%3] as String
		b.add(color, Shapes.blob(0.137,1.2,1), x,y,z)
		b.add("bone", Shapes.cyl(0.064,0.048,0.13), x,y+0.12,z)
		b.add("hide", Shapes.cyl(0.045,0.052,0.07), x,y+0.24,z)
		b.add("shine", Shapes.box(0.035,0.06,0.026), x-0.05,y+0.02,z+0.116)
	b.add("metal", Shapes.cyl(0.21,0.32,0.24,9), 0.8,0.96,1.16)
	b.add("copper", Shapes.cyl(0.32,0.27,0.11,9), 0.8,1.2,1.16)
	b.add("gold", Shapes.cyl(0.3,0.3,0.04,9), 0.8,1.31,1.16)
	b.add("mint", Shapes.cyl(0.25,0.25,0.025,9), 0.8,1.33,1.16)
	var bubble := Shapes.Batch.new()
	bubble.add("mint", Shapes.blob(0.048,1,0))
	bubble.add("shine", Shapes.box(0.023,0.02,0.02), -0.015,0.01,0.03)
	var model := bubble.mesh(_materials)
	for i in 6:
		var mote := MeshInstance3D.new()
		mote.mesh = model
		add_child(mote)
		_bubbles.append(mote)

func _market(b: Shapes.Batch) -> void:
	for i in 3:
		b.add(["edge","cream","stripe"][i], Shapes.box(0.48,0.09,0.46), -0.13,0.986+i*0.09,1.13,0.12*i)
	b.add("planks", Shapes.box(0.59,0.22,0.54), -0.85,0.96,1.15)
	for i in 6:
		b.add("ruby" if i%3 else "gold", Shapes.blob(0.112,1,0), -0.85+0.2*cos(i*PI/3),1.22,1.15+0.17*sin(i*PI/3))
	b.add("gold", Shapes.cyl(0.19,0.1,0.08), 0.73,0.96,1.17)
	b.add("gold", Shapes.cyl(0.038,0.024,0.58), 0.73,1.04,1.17)
	var beam := Shapes.Batch.new()
	beam.add("gold", Shapes.box(0.81,0.04,0.05), 0,-0.02)
	beam.add("gold", Shapes.blob(0.066,1,0))
	_beam = _piece(beam, Vector3(0.73,1.56,1.17))
	for side in [-1,1]:
		var pan := Shapes.Batch.new()
		for s in [-1,1]:
			pan.add("metal", Shapes.cyl(0.011,0.011,0.33), 0,-0.3,s*0.13,0,-s*0.41)
		pan.add("gold", Shapes.cyl(0.075,0.16,0.075), 0,-0.37)
		_pans.append(_piece(pan, Vector3(side*0.37,0,0)))

func animate(delta: float) -> void:
	_clock += delta
	_lamp.rotation.z = 0.19*sin(_clock*2.7)
	_sign.rotation.z = 0.1*sin(_clock*2.1+0.4)
	_sign.rotation.y = 0.19*sin(_clock*1.5)
	if _beam:
		_beam.rotation.z = 0.22*sin(_clock*2.35)
		for i in 2:
			_pans[i].position = _beam.transform * Vector3((i*2-1)*0.37,0,0)
	for i in _bubbles.size():
		var t := fposmod(_clock*0.82+i/6.0,1.0)
		_bubbles[i].position = Vector3(0.8+0.15*cos(i*2.4+t*2),1.35+0.61*t*t,1.16+0.12*sin(i*2.4))
		_bubbles[i].scale = Vector3.ONE * maxf(0.01, (1.0-t*t*t)*(0.7+0.2*(i%3)))
