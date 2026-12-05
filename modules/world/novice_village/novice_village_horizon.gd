class_name NoviceVillageHorizon
extends RefCounted

const HORIZON_TREE_COUNT: int = 28
const HORIZON_BAMBOO_COUNT: int = 8
const HILL_RING_RADIUS: float = 64.0
const HILL_RING_VARIATION: float = 8.0
const HORIZON_EDGE_OFFSET_MIN: float = 2.5
const HORIZON_EDGE_OFFSET_MAX: float = 5.0

func scatter(data: MapData, root: Node3D, meshes: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = data.prop_seed ^ 0x31A7
	var trunks: Array[Transform3D] = []
	var crowns: Array[Transform3D] = []
	var bamboo: Array[Transform3D] = []
	for index: int in range(HORIZON_TREE_COUNT):
		var angle: float = TAU * float(index) / float(HORIZON_TREE_COUNT)
		var radius: float = HILL_RING_RADIUS + sin(float(index) * 2.399963) * HILL_RING_VARIATION
		var hill_height: float = clampf(11.0 + sin(float(index) * 1.73) * 5.0, 6.0, 16.0)
		var point := Vector3(cos(angle) * radius, hill_height - 0.55, sin(angle) * radius)
		var height: float = rng.randf_range(1.8, 2.5)
		trunks.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * height), point + Vector3.UP * height))
		crowns.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.2, 1.45, 1.2) * height), point + Vector3.UP * height * 2.25))
	for index: int in range(HORIZON_BAMBOO_COUNT):
		var edge_offset: float = rng.randf_range(3.0, 5.5)
		var edge_point := _perimeter_point(index, HORIZON_BAMBOO_COUNT, edge_offset, data.ground_size * 0.5)
		var point := Vector3(edge_point.x, -0.25, edge_point.y)
		for stalk: int in range(3):
			var offset := Vector3(float(stalk - 1) * 0.24, 1.3 + rng.randf_range(-0.1, 0.2), float(stalk % 2) * 0.18)
			bamboo.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * rng.randf_range(0.85, 1.15)), point + offset))
	var bark := _shader(data.id, &"trunk_bark", Color(0.3, 0.19, 0.1))
	_add_multi(root, _tree_trunk(&"horizon_tree_trunk", meshes), _sphere(&"horizon_tree_mesh", meshes), bark, _shader(data.id, &"foliage_tree", Color(0.2, 0.4, 0.16)), trunks, crowns)
	_add(root, _cylinder(&"horizon_bamboo_mesh", meshes), _standard(Color(0.28, 0.48, 0.22)), bamboo)

func _perimeter_point(index: int, count: int, offset: float, half_extents: Vector2) -> Vector2:
	var progress: float = float(index) / float(count) * 4.0
	var side: int = mini(int(floor(progress)), 3)
	var along: float = progress - float(side)
	if side == 0:
		return Vector2(lerpf(-half_extents.x, half_extents.x, along), -half_extents.y - offset)
	if side == 1:
		return Vector2(half_extents.x + offset, lerpf(-half_extents.y, half_extents.y, along))
	if side == 2:
		return Vector2(lerpf(half_extents.x, -half_extents.x, along), half_extents.y + offset)
	return Vector2(-half_extents.x - offset, lerpf(half_extents.y, -half_extents.y, along))

func _add_multi(root: Node3D, trunk_mesh: Mesh, crown_mesh: Mesh, trunk_material: Material, crown_material: Material, trunks: Array[Transform3D], crowns: Array[Transform3D]) -> void:
	_add(root, trunk_mesh, trunk_material, trunks)
	_add(root, crown_mesh, crown_material, crowns)

func _add(root: Node3D, mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for index: int in range(transforms.size()):
		multi.set_instance_transform(index, transforms[index])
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

func _tree_trunk(key: StringName, meshes: Dictionary) -> CylinderMesh:
	if not meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.height = 2.0
		mesh.top_radius = 0.14
		mesh.bottom_radius = 0.17
		mesh.radial_segments = 12
		meshes[key] = mesh
	return meshes[key] as CylinderMesh

func _cylinder(key: StringName, meshes: Dictionary) -> CylinderMesh:
	if not meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.height = 2.8
		mesh.top_radius = 0.055
		mesh.bottom_radius = 0.06
		mesh.radial_segments = 12
		meshes[key] = mesh
	return meshes[key] as CylinderMesh

func _shader(map_id: StringName, shader_id: StringName, fallback: Color) -> Material:
	var material: Material = WorldShaderLibrary.get_material(map_id, shader_id)
	return material if material != null else _standard(fallback)

func _standard(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	return material
