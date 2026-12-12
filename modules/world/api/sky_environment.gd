extends Node3D
class_name SkyEnvironment

var _sun: DirectionalLight3D


func _ready() -> void:
    _build_environment()
    _build_sun()
    add_child(WorldVoxelClouds.new())


func get_sun_direction() -> Vector3:
    if _sun == null:
        return Vector3(0.4, 0.7, 0.5).normalized()
    return _sun.global_basis.z.normalized()


func _build_environment() -> void:
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = WorldSkyConfig.SKY_TOP
    sky_mat.sky_horizon_color = WorldSkyConfig.SKY_HORIZON
    sky_mat.ground_horizon_color = WorldSkyConfig.GROUND_HORIZON
    sky_mat.ground_bottom_color = WorldSkyConfig.GROUND_BOTTOM
    sky_mat.sky_curve = WorldSkyConfig.SKY_CURVE
    sky_mat.sun_angle_max = WorldSkyConfig.SUN_ANGLE_MAX
    sky_mat.sun_curve = WorldSkyConfig.SUN_CURVE
    var sky := Sky.new()
    sky.sky_material = sky_mat
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = WorldSkyConfig.AMBIENT_COLOR
    env.ambient_light_energy = WorldSkyConfig.AMBIENT_ENERGY
    env.fog_enabled = true
    env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
    env.fog_light_color = WorldSkyConfig.FOG_COLOR
    env.fog_density = WorldSkyConfig.FOG_DENSITY
    env.fog_sky_affect = WorldSkyConfig.FOG_SKY_AFFECT
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.tonemap_exposure = WorldSkyConfig.TONEMAP_EXPOSURE
    env.glow_enabled = false
    env.ssao_enabled = false
    env.sdfgi_enabled = false
    env.volumetric_fog_enabled = false
    var world_env := WorldEnvironment.new()
    world_env.environment = env
    add_child(world_env)


func _build_sun() -> void:
    _sun = DirectionalLight3D.new()
    _sun.rotation_degrees = WorldSkyConfig.SUN_ROTATION_DEG
    _sun.light_color = WorldSkyConfig.SUN_COLOR
    _sun.light_energy = WorldSkyConfig.SUN_ENERGY
    _sun.shadow_enabled = WorldSkyConfig.SHADOW_ENABLED
    _sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
    _sun.directional_shadow_max_distance = WorldSkyConfig.SHADOW_MAX_DISTANCE
    add_child(_sun)
