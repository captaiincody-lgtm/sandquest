extends Node3D
## Small details use a separate seed and never enter the collision or harvest grids.
var shoal: Array[Node3D] = []
var lights: Array[MultiMeshInstance3D] = []
var time := 0.0

func _ready() -> void:
	_lotus()
	_fish()
	_groves()

func _lotus() -> void:
	var batch := Shapes.Batch.new()
	for i in 27:
		var a := 2.4*i
		var at := Vector2(10,4) + Vector2.from_angle(a)*(6.7+fmod(i*3.71,10.7))
		if absf(at.x-9)<5 and at.y>3: continue
		var y := WorldMap.WATER+0.05
		for j in 3:
			var u := a + j*2.1
			var d := 0.58 if j==0 else 0.36
			batch.add("leaf", Shapes.cyl(d,d,0.032,9), at.x+cos(u)*0.5,y+j*0.012,at.y+sin(u)*0.5,u)
		for j in 14:
			var u := j*TAU/7 + (0.42 if j>=7 else 0.0)
			var tilt := 0.92 if j<7 else 0.41
			batch.add("blush" if j<7 else "pearl", Shapes.cyl(0.105,0.012,0.39,5),at.x+0.09*cos(u),y+0.04,at.y-0.09*sin(u),u,0,-tilt)
		batch.add("gold",Shapes.blob(0.14,0.75,0),at.x,y+0.28,at.y)
	var m := MeshInstance3D.new()
	m.mesh = batch.mesh({"blush":Shapes.tinted("plaster",Color("#ff80a0")),"pearl":Shapes.tinted("plaster",Color("#ffe7ed"))})
	add_child(m)

func _fish() -> void:
	for i in 9:
		var body := Shapes.Batch.new()
		var scale_body := Transform3D(Basis.from_scale(Vector3(1,0.82,2.45)),Vector3.ZERO)
		body.add("bone",scale_body*Shapes.blob(0.23,1,1))
		var spots := "gold" if i%3==0 else "lacquer"
		body.add(spots,Shapes.blob(0.166,0.68,1),0,0.105,0.26)
		body.add(spots,Shapes.blob(0.141,0.6,1),0.055,0.115,-0.12)
		var fins := Shapes.Batch.new()
		for s in [-1,1]:
			body.add("darkwood",Shapes.blob(0.042,1,0),s*0.122,0.05,0.386)
			body.add(spots,Shapes.box(0.28,0.035,0.18),s*0.24,0,-0.02,s*0.54)
			fins.add(spots,Shapes.box(0.14,0.044,0.38),s*0.089,0,-0.15,-s*0.48)
		var fish := body.node()
		var tail := fins.node()
		tail.position.z = -0.45
		fish.add_child(tail)
		fish.scale *= 0.76 + i%4*0.13
		add_child(fish)
		shoal.append(fish)

func _groves() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 741
	var batch := Shapes.Batch.new()
	for id in ["mistgarden","hollow","jianmu","whisper","foxfire","weald"]:
		var region := WorldMap.region(id)
		var color := Color("#86ffe4")
		if id=="foxfire": color=Color("#88dfff")
		if id=="hollow": color=Color("#f197ff")
		if id=="whisper": color=Color("#ffe992")
		var base := Vector2(region.x,region.z)
		for j in 17:
			var p := base + Vector2.from_angle(j*2.4)*rng.randf_range(region.r*0.57,region.r*1.02)
			if WorldMap.path_dist(p.x,p.y)<2.8 or WorldMap.near_cave(p.x,p.y): continue
			var y := WorldMap.height(p.x,p.y)
			if y < WorldMap.WATER+0.4: continue
			var root := Vector3(p.x,y,p.y)
			for k in 7:
				var a := j+k*2.4
				var v := Vector3(cos(a),0,sin(a))
				var top := root+v*rng.randf_range(0.48,1.02)+Vector3.UP*rng.randf_range(0.25,0.64)
				Jade.strut(batch,"bambooleaf",root-Vector3.UP*0.1,top,0.109,0.008,4)
			for k in 4:
				var q := p + Vector2.from_angle(k*2.4)*k*0.26
				var foot := WorldMap.height(q.x,q.y)
				var s := rng.randf_range(0.19,0.48)
				batch.add("bone",Shapes.cyl(s*0.14,s*0.08,s,5),q.x,foot-0.05,q.y)
				batch.add(id,Shapes.cyl(s*0.53,s*0.2,s*0.32,7),q.x,foot+s-0.08,q.y)
				batch.add("bone",Shapes.blob(0.04,0.7,0),q.x,foot+1.32*s-0.08,q.y)
		var motes := MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = Shapes.Batch.new().add("gold", Shapes.blob(0.056,1,0)).mesh()
		mm.instance_count = 39
		motes.multimesh = mm
		motes.material_override = Fx.flat(color)
		motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		motes.position = Vector3(base.x,WorldMap.height(base.x,base.y),base.y)
		motes.visible = false
		add_child(motes)
		lights.append(motes)
	var m := MeshInstance3D.new()
	var caps := {}
	for id in ["mistgarden","hollow","jianmu","whisper","foxfire","weald"]:
		var tint := Color("#48cdc3")
		if id=="foxfire": tint=Color("#82cfff")
		if id=="hollow": tint=Color("#cb79e7")
		if id=="whisper": tint=Color("#f8b95d")
		var mat := Shapes.tinted("plaster",tint).duplicate() as StandardMaterial3D
		mat.emission_enabled=true
		mat.emission=tint
		mat.emission_energy_multiplier=0.52
		caps[id]=mat
	m.mesh=batch.mesh(caps)
	add_child(m)

func _process(delta: float) -> void:
	if not Game.playing or not is_instance_valid(Game.player): return
	time += delta
	var at := Game.player.global_position
	var near := Combat.flat_dist(at,Vector3(10,0,4)) < 46
	for i in shoal.size():
		var fish := shoal[i]
		fish.visible = near
		if not near: continue
		var a := time*(0.115+0.017*(i%4))+i*2.4
		var r := 4.6+i*1.21
		fish.position=Vector3(10+cos(a)*r, WorldMap.WATER-0.18+0.096*sin(a*6+i),4+sin(a)*r*0.84)
		fish.rotation.y=atan2(-sin(a),0.84*cos(a))+0.076*sin(time*4+i)
		fish.get_child(0).rotation.y=0.48*sin(time*6+i)
	for cluster in lights:
		cluster.visible = Combat.flat_dist(at,cluster.position)<48
		if not cluster.visible: continue
		for j in cluster.multimesh.instance_count:
			var angle := j*2.4+time*0.045
			var beat := time*1.6+j*9.3
			var v := Vector3(cos(angle),0,sin(angle))*(5.0+fmod(j*7.17,14.0))
			v.y = 2.7+1.24*sin(beat*0.46)+sin(angle*7)
			var size := 0.64+0.52*sin(beat)
			cluster.multimesh.set_instance_transform(j,Transform3D(Basis.from_scale(Vector3.ONE*size),v))
