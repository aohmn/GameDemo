class_name MapBuilderArchitecture
extends RefCounted

static func build_pavilion(root: Node3D, at: Vector3, meshes: Dictionary, materials: Dictionary) -> void:
	var stone := _material(&"pavilion_stone", Color(0.42, 0.43, 0.39), materials)
	var wood := _material(&"pavilion_wood", Color(0.24, 0.13, 0.08), materials)
	var roof := _material(&"pavilion_roof", Color(0.12, 0.19, 0.2), materials)
	_add(root, _box(&"pavilion_base", Vector3(4.8, 0.35, 4.2), meshes), stone, at + Vector3(0.0, 0.18, 0.0))
	_add(root, _box(&"pavilion_step", Vector3(4.2, 0.18, 3.8), meshes), stone, at + Vector3(0.0, 0.43, 0.0))
	for x: float in [-1.65, 1.65]:
		for z: float in [-1.35, 1.35]:
			_add(root, _cylinder(&"pavilion_column", 2.7, 0.14, meshes), wood, at + Vector3(x, 1.8, z))
	_add(root, _box(&"pavilion_beam_x", Vector3(4.0, 0.22, 0.25), meshes), wood, at + Vector3(0.0, 3.18, -1.35))
	_add(root, _box(&"pavilion_beam_z", Vector3(0.25, 0.22, 3.0), meshes), wood, at + Vector3(-1.65, 3.18, 0.0))
	_add(root, _box(&"pavilion_roof_lower", Vector3(5.2, 0.22, 4.8), meshes), roof, at + Vector3(0.0, 3.55, 0.0), Vector3(0.0, 0.0, 0.0))
	_add(root, _box(&"pavilion_roof_upper", Vector3(3.7, 0.18, 3.4), meshes), roof, at + Vector3(0.0, 3.82, 0.0))
	_add(root, _box(&"pavilion_ridge", Vector3(3.9, 0.16, 0.22), meshes), wood, at + Vector3(0.0, 4.02, 0.0))

static func _add(root: Node3D, mesh: Mesh, material: Material, at: Vector3, rotation: Vector3 = Vector3.ZERO) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.rotation = rotation
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
		meshes[key] = mesh
	return meshes[key] as CylinderMesh

static func _material(key: StringName, color: Color, materials: Dictionary) -> StandardMaterial3D:
	if not materials.has(key):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.9
		materials[key] = material
	return materials[key] as StandardMaterial3D
