class_name MapBuilderTerrainHills
extends RefCounted

const HILL_COUNT: int = 28
const HILL_RADIAL_SEGMENTS: int = 16
const HILL_RINGS: int = 10
const HILL_RING_RADIUS: float = 64.0
const HILL_RING_VARIATION: float = 12.0
const HILL_MIN_HEIGHT: float = 6.0
const HILL_MAX_HEIGHT: float = 16.0

func build(data: MapData, root: Node3D, meshes: Dictionary, materials: Dictionary) -> void:
	if data.id != &"novice_village":
		_build_legacy_ridges(data, root, meshes, materials)
		return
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
		var width: float = rng.randf_range(15.0, 21.0)
		var depth: float = rng.randf_range(14.0, 22.0)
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

func _build_legacy_ridges(data: MapData, root: Node3D, meshes: Dictionary, _materials: Dictionary) -> void:
	var hill_mesh := _legacy_sphere_mesh(meshes)
	var half_width: float = data.ground_size.x * 0.5
	var half_depth: float = data.ground_size.y * 0.5
	var positions: Array[Vector3] = [
		Vector3(-half_width * 0.78, 1.15, -half_depth * 0.82),
		Vector3(-half_width * 0.34, 0.75, -half_depth * 0.91),
		Vector3(half_width * 0.28, 0.9, -half_depth * 0.88),
		Vector3(half_width * 0.8, 1.35, -half_depth * 0.72),
		Vector3(-half_width * 0.88, 1.0, half_depth * 0.38),
		Vector3(half_width * 0.9, 1.1, half_depth * 0.3),
		Vector3(-half_width * 0.72, 0.85, half_depth * 0.86),
		Vector3(half_width * 0.68, 1.0, half_depth * 0.88)
	]
	var scales: Array[Vector3] = [
		Vector3(8.0, 2.8, 5.5), Vector3(7.0, 2.1, 4.2),
		Vector3(8.5, 2.5, 4.8), Vector3(9.0, 3.2, 5.6),
		Vector3(5.5, 2.4, 7.0), Vector3(5.8, 2.6, 7.5),
		Vector3(8.0, 2.3, 5.0), Vector3(8.5, 2.7, 5.2)
	]
	var shader_material: Material = WorldShaderLibrary.get_material(data.id, &"rock_stone")
	var material: Material = shader_material
	if material == null:
		var fallback := StandardMaterial3D.new()
		fallback.albedo_color = data.ground_color.darkened(0.16)
		fallback.roughness = 0.88
		material = fallback
	for index: int in range(positions.size()):
		var instance := MeshInstance3D.new()
		instance.mesh = hill_mesh
		instance.material_override = material
		instance.position = positions[index]
		instance.scale = scales[index]
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if shader_material != null:
			WorldShaderLibrary.apply_instance_parameters(instance, {&"instance_variation": float(index) * 0.035})
		root.add_child(instance)

func _legacy_sphere_mesh(meshes: Dictionary) -> SphereMesh:
	if not meshes.has(&"terrain_ridge"):
		var mesh := SphereMesh.new()
		mesh.radial_segments = 48
		mesh.rings = 32
		meshes[&"terrain_ridge"] = mesh
	return meshes[&"terrain_ridge"] as SphereMesh
