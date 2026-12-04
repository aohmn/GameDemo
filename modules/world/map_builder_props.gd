class_name MapBuilderProps
extends RefCounted
const GRASS_SCRIPT: Script = preload("res://modules/world/map_builder_grass.gd")
const NOVICE_BATCH_SCRIPT: Script = preload("res://modules/world/map_builder_props_batch.gd")
func scatter(data: MapData, root: Node3D, meshes: Dictionary, materials: Dictionary) -> void:
	if data.id == &"novice_village":
		var batch: MapBuilderPropsBatch = NOVICE_BATCH_SCRIPT.new()
		batch.scatter(data, root, meshes, materials)
		var novice_grass: MapBuilderGrass = GRASS_SCRIPT.new()
		novice_grass.scatter(data, root, data.prop_seed)
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = data.prop_seed
	var placed: int = 0
	var attempts: int = 0
	while placed < data.prop_count and attempts < data.prop_count * 16:
		attempts += 1
		var point := Vector3(
			rng.randf_range(-data.ground_size.x * 0.5 + 3.0, data.ground_size.x * 0.5 - 3.0),
			0.0, rng.randf_range(-data.ground_size.y * 0.5 + 3.0, data.ground_size.y * 0.5 - 3.0)
		)
		if _is_blocked(data, point):
			continue
		var kind: StringName = (
			data.prop_kinds[rng.randi_range(0, data.prop_kinds.size() - 1)]
			if not data.prop_kinds.is_empty() else &"rock"
		)
		_add_prop(
			kind,
			point,
			rng.randf_range(0.8, 1.25),
			root,
			meshes,
			materials,
			data.id
		)
		placed += 1
	var grass: MapBuilderGrass = GRASS_SCRIPT.new()
	grass.scatter(data, root, data.prop_seed)
func _is_blocked(data: MapData, point: Vector3) -> bool:
	if Vector2(point.x - data.spawn.x, point.z - data.spawn.z).length() < 5.0:
		return true
	for pond: Rect2 in data.ponds:
		if pond.has_point(Vector2(point.x, point.z)):
			return true
	for portal: Vector3 in data.portal_positions:
		if Vector2(point.x - portal.x, point.z - portal.z).length() < 4.0:
			return true
	return false
func _add_prop(
	kind: StringName, at: Vector3, scale: float, root: Node3D,
	meshes: Dictionary, materials: Dictionary, map_id: StringName
) -> void:
	if kind == &"tree":
		_add_mesh(
			_cylinder(&"tree_trunk", 2.0, 0.16, meshes),
			_visual_material(&"bark", Color(0.3, 0.19, 0.1), &"trunk_bark", materials, map_id),
			at + Vector3(0.0, scale, 0.0), Vector3.ONE * scale, root, {}, true
		)
		var foliage := _visual_material(&"leaves", Color(0.16, 0.34, 0.2), &"foliage_tree", materials, map_id)
		var crown := _sphere(&"tree_crown", meshes)
		var tree_variation: float = sin(at.x * 12.9898 + at.z * 78.233)
		var tint_level: float = 1.0 + tree_variation * 0.045
		var foliage_parameters: Dictionary = {
			&"instance_tint": Color(0.96 * tint_level, tint_level, 0.92 * tint_level, 1.0),
			&"wind_phase": fposmod(at.x * 1.73 + at.z * 2.41, TAU),
			&"sway_strength": 0.075,
			&"tint_variation": tree_variation * 0.5
		}
		_add_mesh(crown, foliage, at + Vector3(0.0, 2.1 * scale, 0.0), Vector3(1.05, 1.2, 1.05) * scale, root, foliage_parameters, true)
		_add_mesh(crown, foliage, at + Vector3(-0.62 * scale, 2.45 * scale, 0.08 * scale), Vector3(0.78, 0.9, 0.82) * scale, root, foliage_parameters, true)
		_add_mesh(crown, foliage, at + Vector3(0.58 * scale, 2.38 * scale, -0.12 * scale), Vector3(0.82, 0.92, 0.8) * scale, root, foliage_parameters, true)
		_add_mesh(crown, foliage, at + Vector3(0.0, 2.85 * scale, 0.0), Vector3(0.72, 0.82, 0.72) * scale, root, foliage_parameters, true)
	elif kind == &"bamboo":
		var bamboo_material := _material(&"bamboo_green", Color(0.28, 0.48, 0.22), materials)
		var bamboo_mesh := _cylinder(&"bamboo", 2.8, 0.07, meshes)
		_add_mesh(bamboo_mesh, bamboo_material, at + Vector3(0.0, 1.4 * scale, 0.0), Vector3.ONE * scale, root)
		_add_mesh(bamboo_mesh, bamboo_material, at + Vector3(-0.22 * scale, 1.25 * scale, 0.12 * scale), Vector3(0.82, 0.9, 0.82) * scale, root)
		_add_mesh(bamboo_mesh, bamboo_material, at + Vector3(0.2 * scale, 1.32 * scale, -0.1 * scale), Vector3(0.9, 0.94, 0.9) * scale, root)
	elif kind == &"lantern":
		_add_mesh(
			_box(&"lantern", Vector3(0.45, 0.7, 0.45), meshes),
			_material(&"lantern_gold", Color(0.85, 0.58, 0.2), materials),
			at + Vector3(0.0, 0.9 * scale, 0.0), Vector3.ONE * scale, root
		)
	else:
		_add_mesh(
			_sphere(&"rock", meshes),
			_visual_material(&"rock_gray", Color(0.38, 0.4, 0.38), &"rock_stone", materials, map_id),
			at + Vector3(0.0, 0.45 * scale, 0.0),
			Vector3(1.0, 0.7, 0.9) * scale, root
		)
func _visual_material(
	key: StringName, color: Color, shader_id: StringName,
	materials: Dictionary, map_id: StringName
) -> Material:
	if not materials.has(key):
		var material: Material = WorldShaderLibrary.get_material(map_id, shader_id)
		if material == null:
			var standard := StandardMaterial3D.new()
			standard.albedo_color = color
			standard.roughness = 0.88
			material = standard
		materials[key] = material
	return materials[key] as Material
func _add_mesh(
	mesh: Mesh, material: Material, at: Vector3, scale: Vector3,
	root: Node3D, instance_parameters: Dictionary = {}, cast_shadow: bool = false
) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.scale = scale
	instance.cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	if not instance_parameters.is_empty():
		WorldShaderLibrary.apply_instance_parameters(instance, instance_parameters)
	root.add_child(instance)
func _box(key: StringName, size: Vector3, meshes: Dictionary) -> BoxMesh:
	if not meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = size
		meshes[key] = mesh
	return meshes[key] as BoxMesh
func _sphere(key: StringName, meshes: Dictionary) -> SphereMesh:
	if not meshes.has(key):
		var mesh := SphereMesh.new()
		mesh.radial_segments = 32
		mesh.rings = 24
		meshes[key] = mesh
	return meshes[key] as SphereMesh
func _cylinder(key: StringName, height: float, radius: float, meshes: Dictionary) -> CylinderMesh:
	if not meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.height = height
		mesh.top_radius = radius
		mesh.bottom_radius = radius * 1.2
		mesh.radial_segments = 16
		meshes[key] = mesh
	return meshes[key] as CylinderMesh
func _material(key: StringName, color: Color, materials: Dictionary) -> StandardMaterial3D:
	if not materials.has(key):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.88
		materials[key] = material
	return materials[key] as StandardMaterial3D
