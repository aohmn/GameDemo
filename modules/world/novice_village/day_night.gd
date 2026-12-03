class_name WorldDayNight
extends RefCounted

const NIGHT_TOP := Color(0.025, 0.055, 0.13)
const NIGHT_HORIZON := Color(0.12, 0.17, 0.28)
const DAY_TOP := Color(0.19, 0.48, 0.82)
const DAY_HORIZON := Color(0.62, 0.78, 0.88)
const DAWN_TOP := Color(0.36, 0.22, 0.36)
const DAWN_HORIZON := Color(0.92, 0.48, 0.31)

var _environment: Environment
var _sun: DirectionalLight3D

func configure(environment: Environment, sun: DirectionalLight3D) -> void:
	_environment = environment
	_sun = sun
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky.sky_material = sky_material
	_environment.background_mode = Environment.BG_SKY
	_environment.sky = sky
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_sun.shadow_enabled = true
	_sun.shadow_blur = 1.15
	_sun.shadow_opacity = 0.82
	_sun.shadow_bias = 0.08
	_sun.shadow_normal_bias = 1.5
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_sun.directional_shadow_max_distance = 58.0
	update_time()

func update_time() -> void:
	if _environment == null or _sun == null:
		return
	var clock: Dictionary = Time.get_datetime_dict_from_system()
	var hour: float = float(clock.get("hour", 12)) + float(clock.get("minute", 0)) / 60.0
	var daylight: float = clampf(sin((hour - 6.0) * PI / 12.0), 0.0, 1.0)
	var dawn_distance: float = minf(absf(hour - 6.5), absf(hour - 18.0))
	var warm_light: float = 1.0 - clampf(dawn_distance / 1.8, 0.0, 1.0)
	var top_color: Color = NIGHT_TOP.lerp(DAY_TOP, daylight)
	var horizon_color: Color = NIGHT_HORIZON.lerp(DAY_HORIZON, daylight)
	top_color = top_color.lerp(DAWN_TOP, warm_light * 0.55)
	horizon_color = horizon_color.lerp(DAWN_HORIZON, warm_light)
	var sky_material := _environment.sky.sky_material as ProceduralSkyMaterial
	sky_material.sky_top_color = top_color
	sky_material.sky_horizon_color = horizon_color
	sky_material.ground_bottom_color = NIGHT_TOP.lerp(Color(0.16, 0.2, 0.24), daylight)
	sky_material.ground_horizon_color = horizon_color
	_environment.ambient_light_color = Color(0.16, 0.2, 0.34).lerp(Color(0.78, 0.82, 0.86), daylight)
	_environment.ambient_light_energy = lerpf(0.18, 0.9, daylight)
	_environment.fog_enabled = true
	_environment.fog_light_color = horizon_color
	_environment.fog_light_energy = lerpf(0.82, 1.0, daylight)
	_environment.fog_density = lerpf(0.0034, 0.0022, daylight)
	_environment.fog_height = 1.0
	_environment.fog_height_density = 0.025
	_environment.fog_aerial_perspective = 0.08
	var sun_progress: float = clampf((hour - 6.0) / 12.0, 0.0, 1.0)
	_sun.rotation_degrees.x = lerpf(0.0, -180.0, sun_progress)
	var daylight_color: Color = Color(1.0, 0.64, 0.42).lerp(Color(1.0, 0.94, 0.82), 1.0 - warm_light)
	var moon_mix: float = clampf(1.0 - daylight * 1.5, 0.0, 1.0) * (1.0 - warm_light * 0.75)
	_sun.light_color = daylight_color.lerp(Color(0.38, 0.48, 0.68), moon_mix)
	_sun.light_energy = maxf(0.025, daylight * 1.15)
