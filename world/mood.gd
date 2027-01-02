class_name Mood extends Node
## Mixes the light, fog and sky for wherever you are: open air, a dungeon, underwater, or a sandstorm.
## Each value runs 0 to 1. Whoever changes one calls refresh().
const DUST := Color("#c98f50")
const DEEP := Color("#17566b")
var inside := 0.0
var dive := 0.0
var storm := 0.0
var rain := 0.0

## Plain numbers for the sky shader, which shows colors exactly as given.
static func raw(c: Color) -> Vector3: return Vector3(c.r, c.g, c.b)

func reset() -> void:
	inside = 0.0
	dive = 0.0
	storm = 0.0
	rain = 0.0

func refresh() -> void:
	var w := Game.world
	if w == null or not is_inside_tree(): return
	var env := w.env
	var view: float = Settings.at("view")
	var c: Dictionary = WorldMap.CAVE if WorldMap.CAVE else {"fog": "#17131f", "ambient": "#8d84b8", "glow": "#c9bedb"}
	var dust := storm * (1.0 - inside)
	var wet := rain * (1.0 - inside) * (1.0 - dive)
	var fog := Color(WorldMap.SKY.haze).lerp(Color("#879bb9"), wet).lerp(DUST, dust).lerp(Color(c.fog), inside).lerp(DEEP, dive)
	env.fog_light_color = fog
	env.fog_depth_begin = lerpf(lerpf(lerpf(view * lerpf(.28,.17,wet), 5.0, dust), 12.0, inside), 2.0, dive)
	env.fog_depth_end = lerpf(lerpf(lerpf(view * (1.0-.2*wet), 31.0, dust), 46.0, inside), 26.0, dive)
	w.sun.light_energy = lerpf(lerpf(WorldMap.SKY.get("light", 0.62)-.31*wet, 0.3, dust), 0.0, inside) * (1.0 - dive * 0.45)
	env.ambient_light_energy = lerpf(0.42, 0.34, dive * 0.7)
	env.ambient_light_color = Color(WorldMap.SKY.ambient).lerp(Color("#b9d1ea"),wet).lerp(Color("#f0b878"), dust).lerp(Color(c.ambient), inside).lerp(Color("#7fd0dc"), dive)
	w.sky.set_shader_parameter("veil", raw(fog))
	w.sky.set_shader_parameter("veiled", maxf(maxf(dust * 0.96, inside), maxf(dive,wet*.85)))
	RenderingServer.global_shader_parameter_set("daylight", Color.WHITE.lerp(Color("#d1e0f7"),wet).lerp(Color("#f3d2a4"), dust * 0.8).lerp(Color(c.glow), inside).lerp(Color("#9fd4dd"), dive))
