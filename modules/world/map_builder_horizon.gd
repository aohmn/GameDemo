class_name MapBuilderHorizon
extends RefCounted

const HORIZON_TREE_COUNT: int = 20
const HORIZON_BAMBOO_COUNT: int = 12
const HORIZON_HILL_COUNT: int = 16
const HORIZON_RADIUS_MIN: float = 44.0
const HORIZON_RADIUS_MAX: float = 51.0

func scatter(data: MapData, root: Node3D, meshes: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = data.prop_seed ^ 0x31A7
	var trunks: Array[Transform3D] = []
	var crowns: Array[Transform3D] = []
	var bamboo: Array[Transform3D] = []
	var hills: Array[Transform3D] = []
	for index: int in range(HORIZON_TREE_COUNT):
		var angle: float = TAU * float(index) / float(HORIZON_TREE_COUNT) + rng.randf_range(-0.08, 0.08)
		var radius: float = rng.randf_range(HORIZON_RADIUS_MIN, HORIZON_RADIUS_MAX)
		var point := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		var height: float = rng.randf_range(1.8, 2.5)
		trunks.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * height), point + Vector3.UP * height))
		crowns.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.2, 1.45, 1.2) * height), point + Vector3.UP * height * 2.25))
	for index: int in range(HORIZON_BAMBOO_COUNT):
		var angle: float = TAU * (float(index) + 0.5) / float(HORIZON_BAMBOO_COUNT)
		var radius: float = rng.randf_range(45.0, 49.0)
		var point := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		for stalk: int in range(3):
			var offset := Vector3(float(stalk - 1) * 0.24, 1.3 + rng.randf_range(-0.1, 0.2), float(stalk % 2) * 0.18)
			bamboo.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * rng.randf_range(0.85, 1.15)), point + offset))
	for index: int in range(HORIZON_HILL_COUNT):
		var angle: float = TAU * (float(index) + 0.25) / float(HORIZON_HILL_COUNT)
		var radius: float = rng.randf_range(49.0, 56.0)
		var scale := Vector3(rng.randf_range(5.5, 8.5), rng.randf_range(2.8, 4.2), rng.randf_range(5.0, 8.0))
		var point := Vector3(cos(angle) * radius, -2.0, sin(angle) * radius)
		hills.append(Transform3D(Basis.IDENTITY.rotated(Vector3.UP, angle).scaled(scale), point))
	var bark := _shader(data.id, &"trunk_bark", Color(0.3, 0.19, 0.1))
	_add_multi(root, _tree_trunk(&"horizon_tree_trunk", meshes), _sphere(&"horizon_tree_mesh", meshes), bark, _shader(data.id, &"foliage_tree", Color(0.2, 0.4, 0.16)), trunks, crowns)
	_add(root, _cylinder(&"horizon_bamboo_mesh", meshes), _standard(Color(0.28, 0.48, 0.22)), bamboo)
	var hill_material: Material = WorldShaderLibrary.get_material(data.id, &"ground_grass_dirt_rock")
	if hill_material is ShaderMaterial:
		var faded_material := (hill_material as ShaderMaterial).duplicate() as ShaderMaterial
		faded_material.set_shader_parameter("horizon_fade_color", data.fog_color)
		faded_material.set_shader_parameter("horizon_fade_strength", 0.72)
		hill_material = faded_material
	else:
		hill_material = _standard(data.fog_color)
	_add_hills(root, _sphere(&"horizon_hill_mesh", meshes), hill_material, hills)

func _add_multi(root: Node3D, trunk_mesh: Mesh, crown_mesh: Mesh, trunk_material: Material, crown_material: Material, trunks: Array[Transform3D], crowns: Array[Transform3D]) -> void:
	_add(root, trunk_mesh, trunk_material, trunks)
	_add(root, crown_mesh, crown_material, crowns)

func _add_hills(root: Node3D, mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
	_add(root, mesh, material, transforms)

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
