class_name MapBuilderPropsBatch
extends RefCounted

const HORIZON_SCRIPT: Script = preload("res://modules/world/map_builder_horizon.gd")
const FLOWER_PALETTES: Array[Color] = [
	Color(1.0, 0.94, 0.88), Color(1.0, 0.55, 0.72),
	Color(1.0, 0.82, 0.30), Color(0.76, 0.66, 1.0)
]

func scatter(data: MapData, root: Node3D, meshes: Dictionary, materials: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = data.prop_seed
	var groups: Dictionary = {}
	for key: StringName in [&"trunk", &"crown", &"bamboo", &"lantern", &"rock", &"bush", &"flower", &"small_rock", &"stump"]:
		groups[key] = []
	var sphere := _sphere(&"novice_low_sphere", meshes)
	var trunk_mesh := _cylinder(&"novice_tree_trunk", 2.0, 0.14, meshes)
	var bamboo_mesh := _cylinder(&"novice_bamboo", 2.8, 0.055, meshes)
	var lantern_mesh := _box(&"novice_lantern", Vector3(0.36, 0.58, 0.36), meshes)
	var stump_mesh := _cylinder(&"novice_stump", 0.7, 0.28, meshes)
	var flower_mesh := _flower_mesh(meshes)
	for index: int in range(data.prop_count):
		var point := Vector3(rng.randf_range(-37.0, 37.0), 0.0, rng.randf_range(-37.0, 37.0))
		if _is_blocked(data, point):
			continue
		var kind: StringName = data.prop_kinds[rng.randi_range(0, data.prop_kinds.size() - 1)]
		var scale: float = rng.randf_range(0.8, 1.25)
		var rotation: float = rng.randf_range(0.0, TAU)
		if kind == &"tree":
			_add(groups, &"trunk", Transform3D(Basis.IDENTITY.scaled(Vector3(scale, scale, scale)), point + Vector3.UP * scale))
			_add(groups, &"crown", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), point + Vector3.UP * 2.1 * scale), Color.WHITE)
		elif kind == &"bamboo":
			for stalk: int in range(3):
				var offset := Vector3(float(stalk - 1) * 0.22 * scale, 1.4 * scale, float(stalk % 2) * 0.16 * scale)
				_add(groups, &"bamboo", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), point + offset))
		elif kind == &"lantern":
			_add(groups, &"lantern", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), point + Vector3.UP * 0.55 * scale))
		elif kind == &"bush":
			var green := Color(0.82 + rng.randf() * 0.18, 0.9 + rng.randf() * 0.1, 0.78 + rng.randf() * 0.2)
			_add(groups, &"bush", Transform3D(Basis.IDENTITY.scaled(Vector3(0.9, 0.72, 0.9) * scale), point + Vector3.UP * 0.45 * scale), green)
		elif kind == &"flower_patch":
			var palette: Color = FLOWER_PALETTES[rng.randi_range(0, FLOWER_PALETTES.size() - 1)]
			_add(groups, &"flower", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), point), palette)
		elif kind == &"small_rock":
			_add(groups, &"small_rock", Transform3D(Basis.IDENTITY.scaled(Vector3(0.42, 0.22, 0.38) * scale), point + Vector3.UP * 0.16))
		elif kind == &"tree_stump":
			_add(groups, &"stump", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), point + Vector3.UP * 0.35 * scale))
		else:
			_add(groups, &"rock", Transform3D(Basis.IDENTITY.scaled(Vector3(0.85, 0.55, 0.78) * scale), point + Vector3.UP * 0.32 * scale))
	var foliage := _shader(data.id, &"foliage_tree", Color(0.2, 0.4, 0.16))
	var bark := _shader(data.id, &"trunk_bark", Color(0.3, 0.19, 0.1))
	var rock := _shader(data.id, &"rock_stone", Color(0.38, 0.4, 0.38))
	var bush := _shader(data.id, &"foliage_bush", Color(0.2, 0.4, 0.16))
	_add_group(root, trunk_mesh, bark, groups[&"trunk"])
	_add_group(root, sphere, foliage, groups[&"crown"])
	_add_group(root, bamboo_mesh, _standard(Color(0.28, 0.48, 0.22)), groups[&"bamboo"])
	_add_group(root, lantern_mesh, _standard(Color(0.85, 0.58, 0.2)), groups[&"lantern"])
	_add_group(root, sphere, rock, groups[&"rock"])
	_add_group(root, sphere, bush, groups[&"bush"])
	_add_group(root, flower_mesh, _flower_material(), groups[&"flower"])
	_add_group(root, sphere, rock, groups[&"small_rock"])
	_add_group(root, stump_mesh, bark, groups[&"stump"])
	var horizon: MapBuilderHorizon = HORIZON_SCRIPT.new()
	horizon.scatter(data, root, meshes)

func _is_blocked(data: MapData, point: Vector3) -> bool:
	if Vector2(point.x - data.spawn.x, point.z - data.spawn.z).length() < 5.0:
		return true
	for pond: Rect2 in data.ponds:
		if pond.grow(1.5).has_point(Vector2(point.x, point.z)):
			return true
	for portal: Vector3 in data.portal_positions:
		if Vector2(point.x - portal.x, point.z - portal.z).length() < 7.5:
			return true
	return _path_distance(Vector2(point.x, point.z)) < 2.0

func _path_distance(point: Vector2) -> float:
	var starts: Array[Vector2] = [Vector2(0, 8), Vector2(0, 17), Vector2(0, 17), Vector2(0, 8), Vector2(0, 3), Vector2(0, 3)]
	var ends: Array[Vector2] = [Vector2(0, 17), Vector2(-14, 18), Vector2(14, 18), Vector2(0, 3), Vector2(-8, 2.2), Vector2(8, 2.2)]
	var minimum: float = INF
	for index: int in range(starts.size()):
		var segment: Vector2 = ends[index] - starts[index]
		var along: float = clampf((point - starts[index]).dot(segment) / maxf(segment.length_squared(), 0.001), 0.0, 1.0)
		minimum = minf(minimum, point.distance_to(starts[index] + segment * along))
	return minimum

func _add(groups: Dictionary, key: StringName, transform: Transform3D, tint: Color = Color.WHITE) -> void:
	(groups[key] as Array).append({"transform": transform, "color": tint})

func _add_group(root: Node3D, mesh: Mesh, material: Material, entries: Array) -> void:
	if entries.is_empty():
		return
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = entries.size()
	for index: int in range(entries.size()):
		var entry: Dictionary = entries[index]
		multi.set_instance_transform(index, entry["transform"] as Transform3D)
		multi.set_instance_color(index, entry["color"] as Color)
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(instance)

func _sphere(key: StringName, meshes: Dictionary) -> SphereMesh:
	if not meshes.has(key):
		var mesh := SphereMesh.new()
		mesh.radial_segments = 12
		mesh.rings = 8
		meshes[key] = mesh
	return meshes[key] as SphereMesh

func _cylinder(key: StringName, height: float, radius: float, meshes: Dictionary) -> CylinderMesh:
	if not meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.height = height
		mesh.top_radius = radius
		mesh.bottom_radius = radius * 1.15
		mesh.radial_segments = 12
		meshes[key] = mesh
	return meshes[key] as CylinderMesh

func _box(key: StringName, size: Vector3, meshes: Dictionary) -> BoxMesh:
	if not meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = size
		meshes[key] = mesh
	return meshes[key] as BoxMesh

func _flower_mesh(meshes: Dictionary) -> ArrayMesh:
	if meshes.has(&"novice_flower_patch"):
		return meshes[&"novice_flower_patch"] as ArrayMesh
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for flower: int in range(3):
		var base := Vector3(float(flower - 1) * 0.22, 0.0, 0.0)
		var top := base + Vector3(0.0, 0.48 + float(flower % 2) * 0.1, 0.0)
		var side := Vector3(0.025, 0.0, 0.0)
		for vertex: Vector3 in [base - side, base + side, top, base - side, top, base + side]:
			surface.set_color(Color.WHITE)
			surface.add_vertex(vertex)
		for petal: int in range(5):
			var a := TAU * float(petal) / 5.0
			var b := TAU * float(petal + 1) / 5.0
			var center := top
			var p1 := top + Vector3(cos(a) * 0.13, 0.0, sin(a) * 0.13)
			var p2 := top + Vector3(cos(b) * 0.13, 0.0, sin(b) * 0.13)
			for vertex: Vector3 in [center, p1, p2]:
				surface.set_color(Color.WHITE)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var mesh := surface.commit() as ArrayMesh
	meshes[&"novice_flower_patch"] = mesh
	return mesh

func _flower_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = 0.9
	return material

func _shader(map_id: StringName, shader_id: StringName, fallback_color: Color) -> Material:
	var material: Material = WorldShaderLibrary.get_material(map_id, shader_id)
	return material if material != null else _standard(fallback_color)

func _standard(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material
