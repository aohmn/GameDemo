class_name MapBuilderArchitecture
extends RefCounted

static func build_pavilion(map_id: StringName, root: Node3D, at: Vector3, meshes: Dictionary, materials: Dictionary) -> void:
	var stone := _material(&"pavilion_stone", Color(0.42, 0.43, 0.39), materials)
	var wood := _material(&"pavilion_wood", Color(0.24, 0.13, 0.08), materials)
	var trim := _material(&"pavilion_trim", Color(0.48, 0.29, 0.13), materials)
	var roof: Material = WorldShaderLibrary.get_material(map_id, &"roof_ceramic")
	if roof == null:
		roof = _material(&"pavilion_roof", Color(0.12, 0.19, 0.2), materials)

	_add(root, _box(&"pavilion_base", Vector3(4.8, 0.35, 4.2), meshes), stone, at + Vector3(0.0, 0.18, 0.0))
	_add(root, _box(&"pavilion_step", Vector3(4.2, 0.18, 3.8), meshes), stone, at + Vector3(0.0, 0.43, 0.0))

	for x: float in [-1.65, 1.65]:
		for z: float in [-1.35, 1.35]:
			_add(root, _box(&"pavilion_column_foot", Vector3(0.48, 0.22, 0.48), meshes), trim, at + Vector3(x, 0.63, z))
			_add(root, _cylinder(&"pavilion_column", 2.55, 0.14, meshes), wood, at + Vector3(x, 1.98, z))
			_add(root, _box(&"pavilion_column_cap", Vector3(0.42, 0.18, 0.42), meshes), trim, at + Vector3(x, 3.25, z))

	_add(root, _box(&"pavilion_beam_x", Vector3(4.15, 0.24, 0.28), meshes), wood, at + Vector3(0.0, 3.22, -1.35))
	_add(root, _box(&"pavilion_beam_x_back", Vector3(4.15, 0.24, 0.28), meshes), wood, at + Vector3(0.0, 3.22, 1.35))
	_add(root, _box(&"pavilion_beam_z", Vector3(0.28, 0.24, 3.0), meshes), wood, at + Vector3(-1.65, 3.22, 0.0))
	_add(root, _box(&"pavilion_beam_z_right", Vector3(0.28, 0.24, 3.0), meshes), wood, at + Vector3(1.65, 3.22, 0.0))

	var roof_parameters: Dictionary = {
		&"instance_tint": Color(0.94, 0.98, 1.0, 1.0),
		&"instance_variation": 0.08
	}
	_add(
		root,
		_box(&"pavilion_roof_left", Vector3(5.5, 0.18, 2.75), meshes),
		roof,
		at + Vector3(0.0, 3.78, -0.78),
		Vector3(0.42, 0.0, 0.0),
		roof_parameters
	)
	_add(
		root,
		_box(&"pavilion_roof_right", Vector3(5.5, 0.18, 2.75), meshes),
		roof,
		at + Vector3(0.0, 3.78, 0.78),
		Vector3(-0.42, 0.0, 0.0),
		roof_parameters
	)
	_add(root, _box(&"pavilion_eave_front", Vector3(5.7, 0.16, 0.2), meshes), trim, at + Vector3(0.0, 3.35, -2.02))
	_add(root, _box(&"pavilion_eave_back", Vector3(5.7, 0.16, 0.2), meshes), trim, at + Vector3(0.0, 3.35, 2.02))
	_add(root, _box(&"pavilion_ridge", Vector3(5.65, 0.2, 0.24), meshes), trim, at + Vector3(0.0, 4.35, 0.0))

static func _add(
	root: Node3D,
	mesh: Mesh,
	material: Material,
	at: Vector3,
	rotation: Vector3 = Vector3.ZERO,
	instance_parameters: Dictionary = {}
) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.rotation = rotation
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if not instance_parameters.is_empty():
		WorldShaderLibrary.apply_instance_parameters(instance, instance_parameters)
	root.add_child(instance)

static func _box(key: StringName, size: Vector3, meshes: Dictionary) -> BoxMesh:
	if not meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = size
		meshes[key] = mesh
	return meshes[key] as BoxMesh

static func _cylinder(key: StringName, height: float, radius: float, meshes: Dictionary) -> CylinderMesh:
	if not meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.height = height
		mesh.top_radius = radius
		mesh.bottom_radius = radius
		mesh.radial_segments = 24
		meshes[key] = mesh
	return meshes[key] as CylinderMesh

static func _material(key: StringName, color: Color, materials: Dictionary) -> StandardMaterial3D:
	if not materials.has(key):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.9
		materials[key] = material
	return materials[key] as StandardMaterial3D
