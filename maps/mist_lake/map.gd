extends Node3D
## Map 2: Bí Cảnh Hồ Sương — tái dùng arch_kit và shader nước không texture ảnh.

const ArchKit: Script = preload("res://maps/harbor_island/builders/arch_kit.gd")
const WATER_SHADER: Shader = preload("res://maps/harbor_island/water.gdshader")
const LAKE_CENTER := Vector2(0.0, -4.0)
const LAKE_RADIUS: float = 7.5
const PORTAL_POS := Vector3(0.0, 0.08, 11.0)
const SUN_DIR := Vector3(-0.35, 0.72, 0.58)

var _water_mat: ShaderMaterial


func _ready() -> void:
	_build_environment()
	_build_ground_and_lake()
	_build_arch_and_portal()


func get_sun_direction() -> Vector3:
	return SUN_DIR.normalized()


func get_water_material() -> ShaderMaterial:
	return _water_mat


func get_water_height_at(_pos: Vector3) -> float:
	return -0.15


func is_water_at(pos: Vector3) -> bool:
	return Vector2(pos.x, pos.z).distance_to(LAKE_CENTER) <= LAKE_RADIUS


func get_fishing_spot_at(_pos: Vector3) -> String:
	return "spot_ho_linh_ngu"


func is_near_shop(_pos: Vector3) -> bool:
	return false


func is_near_teleport(pos: Vector3) -> bool:
	return pos.distance_to(PORTAL_POS) <= 3.5


func _build_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "SunLight"
	sun.light_energy = 0.95
	sun.light_color = Color(0.84, 0.94, 0.98)
	sun.shadow_enabled = true
	sun.look_at_from_position(SUN_DIR * 20.0, Vector3.ZERO, Vector3.UP)
	add_child(sun)

	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	var env := Environment.new()
	env.fog_enabled = true
	env.fog_light_color = Color(0.74, 0.88, 0.92)
	env.fog_density = 0.012
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.70, 0.76)
	env.ambient_light_energy = 0.7
	world_env.environment = env
	add_child(world_env)


func _build_ground_and_lake() -> void:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(32.0, 1.0, 32.0)
	col.shape = box
	col.position = Vector3(0.0, -0.5, 2.0)
	body.add_child(col)
	add_child(body)

	var ground := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(32.0, 0.4, 32.0)
	ground.mesh = gm
	ground.position = Vector3(0.0, -0.25, 2.0)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.24, 0.34, 0.28)
	ground.material_override = gmat
	add_child(ground)

	_water_mat = ShaderMaterial.new()
	_water_mat.shader = WATER_SHADER
	var lake := MeshInstance3D.new()
	var lm := CylinderMesh.new()
	lm.top_radius = LAKE_RADIUS
	lm.bottom_radius = LAKE_RADIUS
	lm.height = 0.12
	lake.mesh = lm
	lake.position = Vector3(LAKE_CENTER.x, -0.14, LAKE_CENTER.y)
	lake.material_override = _water_mat
	add_child(lake)


func _build_arch_and_portal() -> void:
	var roof := MeshInstance3D.new()
	roof.mesh = ArchKit.round_roof_mesh(2.8, 1.4, 0.4)
	roof.position = Vector3(0.0, 3.2, -13.5)
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.22, 0.38, 0.44)
	roof.material_override = rmat
	add_child(roof)

	var portal := MeshInstance3D.new()
	portal.name = "TeleportFormation"
	var pm := CylinderMesh.new()
	pm.top_radius = 1.6
	pm.bottom_radius = 1.8
	pm.height = 0.14
	portal.mesh = pm
	portal.position = PORTAL_POS
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.22, 0.85, 0.92)
	pmat.emission_enabled = true
	pmat.emission = Color(0.20, 0.78, 0.90)
	pmat.emission_energy_multiplier = 1.2
	portal.material_override = pmat
	add_child(portal)
