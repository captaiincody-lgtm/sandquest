class_name Doll extends Node3D
## A flat pixel character that always turns to the camera and shows one of 8 facings.
## Players are a stack of layers, like a paper doll: body, worn gear, weapon or tool.

## animation -> [sheet, first column, frames, fps]. fps 0 means the caller picks the frame.
const PLAYER_ANIMS := {
	"cartwheel": ["wheel",0,16,0.0],
	"idle": ["base", 0, 8, 4.0], "run": ["base", 8, 10, 18.5],
	"roll": ["base", 18, 8, 0.0], "jump": ["base", 26, 4, 0.0], "hurt": ["base", 30, 2, 0.0],
	"tread": ["water", 0, 8, 5.0], "swim": ["water", 8, 8, 10.0],
	"dive": ["water", 16, 8, 9.0], "glide": ["water", 24, 8, 8.0], "rise": ["water", 32, 8, 9.0],
	"chop": ["tools", 0, 8, 0.0], "mine": ["tools", 8, 8, 0.0],
	"fish": ["tools", 16, 8, 0.0], "forage": ["tools", 24, 8, 0.0], "dig": ["tools", 32, 8, 0.0],
	"scissor_cut":["veil",0,8,0.0], "smoke_drop":["veil",8,8,0.0], "unfurl":["veil",16,8,0.0],
	"siege": ["salvo",0,8,0.0], "hawk_call": ["salvo",8,8,0.0], "loft": ["salvo",16,8,0.0],
	"brace": ["martial",0,6,0.0], "shield_drop": ["martial",6,8,0.0],
	"plunge": ["martial",14,10,0.0], "maul": ["martial",24,8,0.0],
	"roundhouse": ["brawl",0,8,0.0], "hammer_drop": ["brawl",8,8,0.0],
	"lead": ["fists",0,6,0.0], "cross": ["fists",6,6,0.0],
	"hook": ["fists",12,6,0.0], "backfist": ["fists",18,8,0.0],
	"rush_fist": ["fists",26,6,0.0], "uppercut": ["fists",32,8,0.0],
	"draw_right": ["powder",0,6,0.0], "draw_left": ["powder",6,6,0.0],
	"double_shot": ["powder",12,6,0.0], "broadside": ["powder",18,6,0.0],
	"lob": ["powder",24,8,0.0], "keg_toss": ["powder",32,8,0.0],
	"ember_cast": ["casting",0,6,0.0], "fire_surge": ["casting",6,8,0.0],
	"spark_cast": ["casting",14,6,0.0], "storm_cast": ["casting",20,6,0.0],
	"sun_cast": ["casting",26,6,0.0], "sun_smite": ["casting",32,8,0.0],
	"quick_cut": ["blades",0,8,0.0], "return_cut": ["blades",8,8,0.0],
	"blade_turn": ["blades",16,8,0.0], "low_lunge": ["blades",24,8,0.0],
	"star_cast": ["blades",32,8,0.0],
	"snap_shot": ["archery", 0, 8, 0.0], "triple_shot": ["archery", 8, 8, 0.0],
	"full_draw": ["archery", 16, 8, 0.0], "bolt_shot": ["archery", 24, 8, 0.0],
	"span_crossbow": ["archery", 32, 8, 0.0],
	"reap": ["sweep", 0, 10, 0.0],
	"hew": ["swing", 0, 10, 0.0], "backswing": ["swing", 10, 10, 0.0],
	"cleave": ["swing", 20, 10, 0.0], "rupture": ["swing", 30, 10, 0.0],
	"jab": ["thrust", 0, 8, 0.0], "jab_high": ["thrust", 8, 8, 0.0], "lance": ["thrust", 16, 8, 0.0],
	"attack": ["attack", 0, 8, 0.0], "heavy": ["attack", 8, 8, 0.0],
}
const MOB_ANIMS := {"idle": ["", 0, 8, 6.0], "move": ["", 8, 10, 16.0], "attack": ["", 18, 9, 0.0], "hurt": ["", 27, 2, 0.0]}
const NPC_ANIMS := {"idle": ["", 0, 8, 5.0], "work": ["", 8, 12, 12.0]}
const NPCS := ["blacksmith", "sandsmith", "jadesmith"]
## Monsters with a move of their own after the usual columns.
const DOWN := {"spent": ["", 29, 2, 0.0]}
const EXTRA_ANIMS := {"ore_golem": DOWN, "treant": DOWN, "tidecrab": DOWN, "bloomkin": DOWN, "mimic": DOWN, "sandgoblin_chieftain": {"drink": ["", 29, 8, 0.0]}}
const COLUMNS := {"wheel": 16, "base": 32, "water": 40, "tools": 40, "attack": 16, "thrust": 24, "sweep": 10, "swing": 40, "archery": 40, "blades": 40, "casting": 40, "fists": 40, "powder": 40, "martial": 32, "salvo": 24, "veil": 24, "brawl": 16}
const DIR := "res://assets/sprites/player/"
const FEET := 41.0 / 48.0 ## how far down the frame the feet are

var who := {} ## whose looks to wear. Empty means yours
var anims := PLAYER_ANIMS
var anim := "idle"
var bashing := false
var fixed := -1
var rate := 1.0
var t := 0.0
var _mat := ShaderMaterial.new()
var _quad := MeshInstance3D.new()
var _shadow := MeshInstance3D.new()
var _creature := ""
var _key := ""
var _cell := Vector2i(-1, -1)
var size := 1.0
var flip := 0.0 ## a somersault, in radians
var _columns := 0
var _shadow_at := Vector3.INF
var _flash := 0.0
var _tint := Color.WHITE

func _init(creature := "", scale_by := 1.0, shadow := 1.0, meters := 3.0) -> void:
	_creature = creature
	size = scale_by
	_mat.shader = load("res://actors/doll.gdshader")
	var q := QuadMesh.new()
	var span := meters if creature else 72.0 / 22.0
	q.size = Vector2.ONE * span
	q.center_offset = Vector3(0, span * (FEET - 0.5), 0.12)
	_quad.mesh = q
	_quad.material_override = _mat
	_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_quad)
	var sq := PlaneMesh.new()
	sq.size = Vector2.ONE * 1.15 * shadow
	_shadow.mesh = sq
	_shadow.material_override = shadow_material()
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_shadow)
	if creature:
		anims = anims_for(creature)
		_columns = 0
		for a in anims.values(): _columns += a[2]
		_mat.set_shader_parameter("l0", creature_sheet(creature))

static func anims_for(id: String) -> Dictionary:
	if id in NPCS: return NPC_ANIMS
	return MOB_ANIMS.merged(EXTRA_ANIMS.get(id, {}))

static var _sheets := {} ## kept, because the menu draws creatures that aren't on this map
static func creature_sheet(id: String) -> Texture2D:
	if not _sheets.has(id): _sheets[id] = load("res://assets/sprites/creatures/%s.png" % id)
	return _sheets[id]

static var _sm: StandardMaterial3D
static func shadow_material() -> StandardMaterial3D:
	if _sm: return _sm
	var i := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y in 16: for x in 16: if Vector2(x - 7.5, y - 7.5).length() < 7.5: i.set_pixel(x, y, Color(0.1, 0.08, 0.19, 0.4))
	_sm = StandardMaterial3D.new()
	_sm.albedo_texture = ImageTexture.create_from_image(i)
	_sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_sm.render_priority = -1
	return _sm

# ---------- Layers ----------
const OPTIONS := {
	"hair":["Crop","Spikes","Bob","Ponytail","Twin buns","Long","Braids","Bald","Straight Long"],
	"color":["Chestnut","Black","Honey","Silver","Auburn","Plum","Teal"],
	"eyes":["Ocean","Leaf","Amber","Violet","Brown","Ice"],
	"ears":["Round","Pointed"],
	"mouth":["Calm","Smile","Grin","Frown"],
	"skin":["Peach","Porcelain","Sand","Copper","Umber","Ebony"]
}

static func features(raw: Variant) -> Dictionary:
	var clean := {}
	for key in OPTIONS:
		var n: Variant = raw.get(key,0) if raw is Dictionary else 0
		clean[key] = clampi(int(n),0,OPTIONS[key].size()-1) if n is int or n is float else 0
	return clean

static func layers(p: Dictionary, back: bool, sheet_name: String) -> Array[String]:
	var e: Dictionary = p.equip
	if p.get("hidden"): # worn, but not for show
		e = e.duplicate()
		for s in p.hidden: if s != "off" or not (e.get("off") and Items.ALL[e.off.id].has("weapon")): e.erase(s)
	var dyes: Dictionary = p.get("dyes", {})
	var out: Array[String] = []
	var tint := func(part: String) -> String:
		if dyes.get(part, ""): return "#%d" % Items.DYES[dyes[part]]
		return "#%d" % Items.ALL[e[part].id].hue if e.get(part) and Items.ALL[e[part].id].has("hue") and not painted(e[part].id) else ""
	var worn := func(slot: String):
		if not e.get(slot): return
		var item: Dictionary=Items.ALL[e[slot].id]
		if item.has("starter"):
			var dye: String=dyes.get(slot,dyes.get("outfit",""))
			out.append("creator/"+item.starter+"#"+str(Items.DYES.get(dye,item.hue)))
		else: out.append("worn/" + (e[slot].id if painted(e[slot].id) else item.get("look", e[slot].id)) + tint.call(slot))
	var f := features(p.get("features"))
	var palette := "#%d" % (32+f.skin*6+f.eyes)
	out.append(("creator/woman" if p.get("variant")=="female" else "creator/man")+palette)
	if f.hair!=7: out.append("creator/hair%d#%d" % [f.hair,80+f.color])
	out.append("creator/"+["plain","smile","grin","frown"][f.mouth]+("elf" if f.ears else "")+palette)
	if not back: worn.call("cape")
	worn.call("feet")
	worn.call("legs")
	worn.call("chest")
	worn.call("neck")
	worn.call("head")
	worn.call("eyes")
	worn.call("gloves")
	if back: worn.call("cape")
	if sheet_name in ["water","wheel"]: return out # Keep both hands free without changing equipment.
	worn.call("off")
	if sheet_name == "tools": out.append("tool")
	else:
		var gun: bool = e.get("off") and Items.ALL[e.off.id].has("weapon") and Items.ALL[e.off.id].slot == "off"
		if e.get("main") and Items.ALL[e.main.id].weapon == "pistol": out.append("weapon/other_pistol" + tint.call("main")) # one in each hand
		elif e.get("main") and sheet_name != "attack_pistol": out.append(_held(e.main.id) + tint.call("main"))
		if gun and sheet_name in ["base", "attack_pistol", "powder"]: out.append(_held(e.off.id) + tint.call("off"))
	return out

## True if this piece has worn art of its own, rather than borrowing another's in a new color.
static func painted(id: String) -> bool: return ResourceLoader.exists(DIR + ("weapon/" if Items.ALL[id].has("weapon") else "worn/") + id + "/base.png")
## Named weapons can have their own look.
static func _held(id: String) -> String:
	if ResourceLoader.exists(DIR+"weapon/%s/base.png" % id): return "weapon/"+id
	var w: String = Items.ALL[id].weapon
	return "weapon/"+{"spear":"vanguard_spear","greatsword":"training_greatsword"}.get(w,w)

static var _found := {}
## The texture for one layer, or null if that layer has nothing to draw.
static func texture(layer: String, sheet_name: String) -> Texture2D:
	var f := DIR + layer + "/" + sheet_name + ".png"
	if not _found.has(f):
		var use := f if ResourceLoader.exists(f) else ""
		if use == "" and "@" in layer: use = DIR + layer.get_slice("@", 0) + "/" + sheet_name + ".png" # no dyed version painted yet
		_found[f] = load(use) if use and ResourceLoader.exists(use) else null
	return _found[f]

static func sheet_for(a: String, p: Dictionary) -> String:
	if a != "attack" and a != "heavy": return PLAYER_ANIMS[a][0]
	var w := Hero.weapon_type(a == "heavy", p)
	return "attack_" + Classes.WEAPONS[w].get("sheet", w)

## Every layer that has something to draw, as [texture, dye number].
static func stack(p: Dictionary, a: String, row: int) -> Array:
	var out := []
	var s := sheet_for(a, p)
	for l in layers(p, row in [3, 4, 5], s):
		var x := texture(l.get_slice("#", 0), s)
		if x: out.append([x, float(l.get_slice("#", 1)) if "#" in l else 0.0])
	return out
static func textures(p: Dictionary, a: String, row: int) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for q in stack(p, a, row): out.append(q[0])
	return out

func refresh() -> void: _key = ""

# ---------- Animation ----------
func play(a: String, frame := -1, speed := 1.0) -> void:
	if a != anim:
		anim = a
		t = 0.0
	fixed = frame
	rate = speed

func flash(v: float, color := Color.WHITE) -> void:
	if v != _flash:
		_flash = v
		_mat.set_shader_parameter("flash", v)
	if color != _tint:
		_tint = color
		_mat.set_shader_parameter("tint", color)

## Only use horizontal travel. Ranged enemies can backpedal while facing their target.
static func stride(velocity: Vector3, reference: float, facing: float) -> float:
	var flat := Vector3(velocity.x, 0, velocity.z)
	var pace := minf(2.5, flat.length() / maxf(reference, .01))
	if pace < .03: return 0.0
	return -pace if flat.dot(Combat.dir(facing)) < -flat.length() * .5 else pace

static func cycle_frame(seconds: float, fps: float, count: int) -> int:
	return posmod(floori(seconds * fps), count)

# Torso angles baked into the attack poses, rounded to eighth turns.
# Only change cape sorting. The sprite row and attack facing stay fixed.
const TORSO_TURNS := {
	"backfist": [-1,-2,-4,-6,-8,-9,-9,-8],
	"blade_turn": [0,-1,0,1,3,5,7,8],
	"hew": [0,-1,-1,-1,-1,0,0,1,1,2],
	"backswing": [2,3,4,5,6,7,8,9,9,9],
	"cleave": [1,1,1,0,0,0,0,0,-1,0],
}

static func torso_row(pose: String, frame: int, row: int) -> int:
	if not TORSO_TURNS.has(pose): return row
	return posmod(row + TORSO_TURNS[pose][clampi(frame,0,TORSO_TURNS[pose].size()-1)], 8)

# At a head-on angle the hands and feet would overlap. Show a three-quarter view.
static func wheel_row(row: int) -> int:
	return 1 if row==0 else 3 if row==4 else row

func tick(delta: float, facing: float, floor_y: float) -> void:
	t += delta * rate
	var a: Array = anims[anim]
	var f: int = fixed if fixed >= 0 else cycle_frame(t, a[3], a[2])
	var row := posmod(roundi((facing - Game.cam_yaw) / (PI / 4)), 8)
	if anim=="cartwheel": row=wheel_row(row)
	if _creature == "":
		var me := who if who else Game.p
		var torso := torso_row(anim,f,row)
		var k := "%s%s%s" % [sheet_for(anim, me), torso in [3, 4, 5], bashing]
		if k != _key:
			_key = k
			_cell = Vector2i(-1, -1)
			var appearance := me
			if bashing:
				appearance = me.duplicate()
				appearance.equip = me.equip.duplicate()
				appearance.equip.main = null
				appearance.equip.off = {"id": "wooden_shield"}
			var tex := stack(appearance, anim, torso)
			var dyes := PackedFloat32Array()
			dyes.resize(14)
			_mat.set_shader_parameter("count", tex.size())
			for i in tex.size():
				_mat.set_shader_parameter("l%d" % i, tex[i][0])
				dyes[i] = tex[i][1]
			_mat.set_shader_parameter("dyes", dyes)
	var c := Vector2i(a[1] + f, row)
	if c != _cell:
		_cell = c
		var cols: float = COLUMNS.get(a[0], _columns)
		_mat.set_shader_parameter("cell", Vector4(c.x / cols, c.y / 8.0, 1.0 / cols, 1.0 / 8.0))
	_quad.rotation = Vector3(0, Game.cam_yaw, 0)
	_quad.scale = Vector3(size, size * minf(1.25, 1.0 / cos(Game.cam_pitch * 0.9)), size) # undo squash from looking down
	_quad.position = Vector3.ZERO
	if flip: # turn about the middle of the body, not the feet
		var mid := Vector3.UP * size
		_quad.basis = Basis(Vector3.UP, Game.cam_yaw) * Basis(Vector3.BACK, flip) * Basis.from_scale(_quad.scale)
		_quad.position = mid - Basis(Vector3.UP, Game.cam_yaw) * Basis(Vector3.BACK, flip) * mid
	var p := global_position
	# The terrain is static. Reuse the slope while standing or hovering in place.
	var foot := Vector3(p.x, floor_y, p.z)
	if foot == _shadow_at: return
	_shadow_at = foot
	_shadow.global_position = foot + Vector3.UP * .06
	if absf(floor_y - WorldMap.height(p.x, p.z)) < 0.15: _shadow.rotation = Vector3(atan((WorldMap.height(p.x, p.z - 0.4) - WorldMap.height(p.x, p.z + 0.4)) / 0.8), 0, atan((WorldMap.height(p.x + 0.4, p.z) - WorldMap.height(p.x - 0.4, p.z)) / 0.8))
	else: _shadow.rotation = Vector3.ZERO

const Marks := preload("res://actors/element_marks.gd")
var _marks: Marks

func show_marks(elements: Array, delta: float) -> void:
	if not _marks:
		if not elements: return
		_marks = Marks.new()
	_marks.sync(_quad, elements, delta)

func clear_marks() -> void:
	if _marks: _marks.clear()

func show_body(v: bool) -> void: _quad.visible = v

## The color that fills in for the key color on node golems.
func stain(c: Color) -> void: _mat.set_shader_parameter("stain", c)

## Shifts every color. Superior monsters use it.
func turn_hue(a: float) -> void: _mat.set_shader_parameter("hue", a)

## Another color of the same monster: see Monsters.SHADES.
func wear(s: Dictionary) -> void:
	var c: Array = s.get("coat", [0.0, 1.0, 1.0])
	_mat.set_shader_parameter("coat", Vector4(c[0], c[1], c[2], float(s.has("coat"))))
	_mat.set_shader_parameter("key", Vector2(s.key[0], s.key[1]) if s.has("key") else Vector2(0, 1))
	_mat.set_shader_parameter("wash", Color(Color(s.wash[0]), s.wash[1]) if s.has("wash") else Color(0, 0, 0, 0))

func dissolve(progress: float) -> void:
	_mat.set_shader_parameter("dissolve", progress)
	_shadow.visible = progress < .55
