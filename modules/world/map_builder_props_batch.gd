class_name MapBuilderPropsBatch
extends RefCounted

const HORIZON_SCRIPT: Script = preload("res://modules/world/map_builder_horizon.gd")
const RESOURCES_SCRIPT: Script = preload("res://modules/world/map_builder_props_resources.gd")
const NOVICE_PROP_COUNT: int = 70

var _resources: MapBuilderPropsResources
const FLOWER_PALETTES: Array[Color] = [
	Color(1.0, 0.94, 0.88), Color(1.0, 0.55, 0.72),
	Color(1.0, 0.82, 0.30), Color(0.76, 0.66, 1.0)
]

func scatter(data: MapData, root: Node3D, meshes: Dictionary) -> void:
	_resources = RESOURCES_SCRIPT.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = data.prop_seed
	var groups: Dictionary = {}
	for key: StringName in [&"trunk", &"crown", &"bamboo", &"lantern", &"rock", &"bush", &"flower", &"small_rock", &"stump"]:
		groups[key] = []
	var sphere := _resources.sphere(&"novice_low_sphere", meshes)
	var trunk_mesh := _resources.cylinder(&"novice_tree_trunk", 2.0, 0.14, meshes)
	var bamboo_mesh := _resources.cylinder(&"novice_bamboo", 2.8, 0.055, meshes)
	var lantern_mesh := _resources.box(&"novice_lantern", Vector3(0.36, 0.58, 0.36), meshes)
	var stump_mesh := _resources.cylinder(&"novice_stump", 0.7, 0.28, meshes)
	var flower_mesh := _resources.flower_mesh(meshes)
	var target_count: int = mini(data.prop_count, NOVICE_PROP_COUNT)
	var placed: int = 0
	var attempts: int = 0
	while placed < target_count and attempts < target_count * 16:
		attempts += 1
		var point := Vector3(rng.randf_range(-37.0, 37.0), 0.0, rng.randf_range(-37.0, 37.0))
		if _is_blocked(data, point):
			continue
		var kind: StringName = data.prop_kinds[rng.randi_range(0, data.prop_kinds.size() - 1)]
		var scale: float = rng.randf_range(0.8, 1.25)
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
		placed += 1
	var foliage := _resources.shader(data.id, &"foliage_tree", Color(0.2, 0.4, 0.16))
	var bark := _resources.shader(data.id, &"trunk_bark", Color(0.3, 0.19, 0.1))
	var rock := _resources.shader(data.id, &"rock_stone", Color(0.38, 0.4, 0.38))
	var bush := _resources.shader(data.id, &"foliage_bush", Color(0.2, 0.4, 0.16))
	_add_group(root, trunk_mesh, bark, groups[&"trunk"])
	_add_group(root, sphere, foliage, groups[&"crown"])
	_add_group(root, bamboo_mesh, _resources.standard(Color(0.28, 0.48, 0.22)), groups[&"bamboo"])
	_add_group(root, lantern_mesh, _resources.standard(Color(0.85, 0.58, 0.2)), groups[&"lantern"])
	_add_group(root, sphere, rock, groups[&"rock"])
	_add_group(root, sphere, bush, groups[&"bush"])
	_add_group(root, flower_mesh, _resources.flower_material(), groups[&"flower"])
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
	var group: Array = groups[key]
	group.append({"transform": transform, "color": tint})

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
		var transform: Transform3D = entry["transform"]
		var tint: Color = entry["color"]
		multi.set_instance_transform(index, transform)
		multi.set_instance_color(index, tint)
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(instance)

