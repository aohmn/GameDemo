class_name MapBuilderArchitecture
extends RefCounted

static func build_pavilion(map_id: StringName, root: Node3D, at: Vector3, meshes: Dictionary, materials: Dictionary) -> void:
	var stone := _material(&"pavilion_stone", Color(0.42, 0.43, 0.39), materials)
	var wood := _material(&"pavilion_wood", Color(0.24, 0.13, 0.08), materials)
	var trim := _material(&"pavilion_trim", Color(0.48, 0.29, 0.13), materials)
	var roof: Material = WorldShaderLibrary.get_material(map_id, &"roof_ceramic")
	if roof == null:
		roof = _material(&"pavilion_roof", Color(0.12, 0.19, 0.2), materials)

	var st_stone := SurfaceTool.new()
	var st_wood := SurfaceTool.new()
	var st_trim := SurfaceTool.new()
	var st_roof := SurfaceTool.new()
	for st: SurfaceTool in [st_stone, st_wood, st_trim, st_roof]:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	_append_mesh(st_stone, _box(&"pavilion_base", Vector3(4.8, 0.35, 4.2), meshes), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.18, 0.0)))
	_append_mesh(st_stone, _box(&"pavilion_step", Vector3(4.2, 0.18, 3.8), meshes), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.43, 0.0)))

	for x: float in [-1.65, 1.65]:
		for z: float in [-1.35, 1.35]:
			_append_mesh(st_trim, _box(&"pavilion_column_foot", Vector3(0.48, 0.22, 0.48), meshes), Transform3D(Basis.IDENTITY, Vector3(x, 0.63, z)))
			_append_mesh(st_wood, _cylinder(&"pavilion_column", 2.55, 0.14, meshes), Transform3D(Basis.IDENTITY, Vector3(x, 1.98, z)))
			_append_mesh(st_trim, _box(&"pavilion_column_cap", Vector3(0.42, 0.18, 0.42), meshes), Transform3D(Basis.IDENTITY, Vector3(x, 3.25, z)))

	_append_mesh(st_wood, _box(&"pavilion_beam_x", Vector3(4.15, 0.24, 0.28), meshes), Transform3D(Basis.IDENTITY, Vector3(0.0, 3.22, -1.35)))
	_append_mesh(st_wood, _box(&"pavilion_beam_x_back", Vector3(4.15, 0.24, 0.28), meshes), Transform3D(Basis.IDENTITY, Vector3(0.0, 3.22, 1.35)))
	_append_mesh(st_wood, _box(&"pavilion_beam_z", Vector3(0.28, 0.24, 3.0), meshes), Transform3D(Basis.IDENTITY, Vector3(-1.65, 3.22, 0.0)))
	_append_mesh(st_wood, _box(&"pavilion_beam_z_right", Vector3(0.28, 0.24, 3.0), meshes), Transform3D(Basis.IDENTITY, Vector3(1.65, 3.22, 0.0)))

	var left_roof_transform := Transform3D(Basis.from_euler(Vector3(0.42, 0.0, 0.0)), Vector3(0.0, 3.78, -0.78))
	_append_mesh(st_roof, _box(&"pavilion_roof_left", Vector3(5.5, 0.18, 2.75), meshes), left_roof_transform)
	var right_roof_transform := Transform3D(Basis.from_euler(Vector3(-0.42, 0.0, 0.0)), Vector3(0.0, 3.78, 0.78))
	_append_mesh(st_roof, _box(&"pavilion_roof_right", Vector3(5.5, 0.18, 2.75), meshes), right_roof_transform)
	_append_mesh(st_trim, _box(&"pavilion_eave_front", Vector3(5.7, 0.16, 0.2), meshes), Transform3D(Basis.IDENTITY, Vector3(0.0, 3.35, -2.02)))
	_append_mesh(st_trim, _box(&"pavilion_eave_back", Vector3(5.7, 0.16, 0.2), meshes), Transform3D(Basis.IDENTITY, Vector3(0.0, 3.35, 2.02)))
	_append_mesh(st_trim, _box(&"pavilion_ridge", Vector3(5.65, 0.2, 0.24), meshes), Transform3D(Basis.IDENTITY, Vector3(0.0, 4.35, 0.0)))

	var merged := ArrayMesh.new()
	var pairs: Array = [[st_stone, stone], [st_wood, wood], [st_trim, trim], [st_roof, roof]]
	for pair: Array in pairs:
		var st: SurfaceTool = pair[0] as SurfaceTool
		var mat: Material = pair[1] as Material
		var surface_idx: int = merged.get_surface_count()
		st.commit(merged)
		merged.surface_set_material(surface_idx, mat)
	var instance := MeshInstance3D.new()
	instance.name = "Pavilion"
	instance.mesh = merged
	instance.position = at
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	root.add_child(instance)

static func _append_mesh(st: SurfaceTool, mesh: Mesh, xform: Transform3D) -> void:
	st.append_from(mesh, 0, xform)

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
