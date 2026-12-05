class_name NoviceVillageTerrainHills
extends RefCounted

const HILL_COUNT: int = 28
const HILL_RADIAL_SEGMENTS: int = 16
const HILL_RINGS: int = 10
const HILL_RING_RADIUS: float = 64.0
const HILL_RING_VARIATION: float = 8.0
const HILL_MIN_HEIGHT: float = 6.0
const HILL_MAX_HEIGHT: float = 16.0

func build_rolling_hills(data: MapData, root: Node3D, meshes: Dictionary, materials: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = data.prop_seed ^ 0x71B3
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = _hill_mesh(meshes)
	multi.instance_count = HILL_COUNT
	for index: int in range(HILL_COUNT):
		var angle: float = TAU * float(index) / float(HILL_COUNT)
		var radius: float = HILL_RING_RADIUS + sin(float(index) * 2.399963) * HILL_RING_VARIATION
		var height: float = _hill_height(index)
		var width: float = rng.randf_range(14.0, 18.0)
		var depth: float = rng.randf_range(14.0, 18.0)
		var position := Vector3(cos(angle) * radius, height * 0.5 - 0.6, sin(angle) * radius)
		var basis := Basis.IDENTITY.rotated(Vector3.UP, angle + rng.randf_range(-0.22, 0.22))
		basis = basis.scaled(Vector3(width, height * 0.5, depth))
		multi.set_instance_transform(index, Transform3D(basis, position))
	var material: Material = WorldShaderLibrary.get_material(data.id, &"ground_grass_dirt_rock")
	if material is ShaderMaterial:
		var faded := (material as ShaderMaterial).duplicate() as ShaderMaterial
		faded.set_shader_parameter("horizon_fade_color", data.fog_color)
		faded.set_shader_parameter("horizon_fade_strength", 0.92)
		faded.set_shader_parameter("horizon_fade_start", 38.0)
		faded.set_shader_parameter("horizon_fade_end", 102.0)
		material = faded
	else:
		var fallback := StandardMaterial3D.new()
		fallback.albedo_color = data.ground_color.lerp(data.fog_color, 0.55)
		fallback.roughness = 1.0
		material = fallback
	var instance := MultiMeshInstance3D.new()
	instance.name = "RollingTerrainHills"
	instance.multimesh = multi
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(instance)

func _hill_height(index: int) -> float:
	return clampf(11.0 + sin(float(index) * 1.73) * 5.0, HILL_MIN_HEIGHT, HILL_MAX_HEIGHT)

func _hill_mesh(meshes: Dictionary) -> SphereMesh:
	if not meshes.has(&"terrain_rolling_hills"):
		var mesh := SphereMesh.new()
		mesh.radial_segments = HILL_RADIAL_SEGMENTS
		mesh.rings = HILL_RINGS
		meshes[&"terrain_rolling_hills"] = mesh
	return meshes[&"terrain_rolling_hills"] as SphereMesh
