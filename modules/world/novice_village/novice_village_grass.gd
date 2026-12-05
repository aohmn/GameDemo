class_name NoviceVillageGrass
extends RefCounted

const HILLS_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_terrain_hills.gd")
const MAX_PLAYABLE_RADIUS: float = 36.0

const CLUSTER_COUNT: int = 360
const BLADES_PER_CLUSTER: int = 12
const BLADE_HEIGHT: float = 1.15
const NEAR_SPAWN_COUNT: int = 300
const PATH_CLEARANCE: float = 2.0
const PAVILION_CLEARANCE: float = 7.5

func scatter(data: MapData, root: Node3D, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value ^ 0x5A17
	var material: Material = WorldShaderLibrary.get_material(data.id, &"foliage_grass")
	if material == null:
		var fallback := StandardMaterial3D.new()
		fallback.albedo_color = Color(0.22, 0.43, 0.14)
		fallback.roughness = 1.0
		material = fallback
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var placed: int = 0
	var attempts: int = 0
	while placed < CLUSTER_COUNT and attempts < CLUSTER_COUNT * 16:
		attempts += 1
		var point := _random_point(data, rng, placed < NEAR_SPAWN_COUNT)
		if Vector2(point.x, point.z).length() > MAX_PLAYABLE_RADIUS or HILLS_SCRIPT.is_beyond_crest(point.x, point.z) or _is_blocked(data, point):
			continue
		_add_cluster(surface, point, rng)
		placed += 1
	if placed == 0:
		return
	surface.generate_normals()
	var grass_mesh := surface.commit()
	var instance := MeshInstance3D.new()
	instance.name = "GrassField"
	instance.mesh = grass_mesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	WorldShaderLibrary.apply_instance_parameters(instance, {
		&"blade_height": BLADE_HEIGHT,
		&"wind_phase": rng.randf_range(0.0, TAU),
		&"bend_strength": 0.2,
		&"instance_tint": Color(0.96, 1.0, 0.88, 1.0),
		&"tint_variation": rng.randf_range(-0.25, 0.25)
	})
	root.add_child(instance)

func _random_point(data: MapData, rng: RandomNumberGenerator, near_spawn: bool) -> Vector3:
	if near_spawn:
		var angle := rng.randf_range(0.0, TAU)
		var radius := rng.randf_range(4.5, 24.0)
		return Vector3(
			data.spawn.x + cos(angle) * radius,
			0.025,
			data.spawn.z + sin(angle) * radius
		)
	return Vector3(
		rng.randf_range(-data.ground_size.x * 0.5 + 2.0, data.ground_size.x * 0.5 - 2.0),
		0.025,
		rng.randf_range(-data.ground_size.y * 0.5 + 2.0, data.ground_size.y * 0.5 - 2.0)
	)

func _is_blocked(data: MapData, point: Vector3) -> bool:
	if Vector2(point.x - data.spawn.x, point.z - data.spawn.z).length() < 4.5:
		return true
	for pond: Rect2 in data.ponds:
		if pond.grow(1.5).has_point(Vector2(point.x, point.z)):
			return true
	for portal: Vector3 in data.portal_positions:
		if Vector2(point.x - portal.x, point.z - portal.z).length() < PAVILION_CLEARANCE:
			return true
	for interact_position: Vector3 in data.interact_positions:
		if Vector2(point.x - interact_position.x, point.z - interact_position.z).length() < 3.5:
			return true
	for spot: Vector3 in data.fishing_spots:
		if Vector2(point.x - spot.x, point.z - spot.z).length() < 2.5:
			return true
	if _path_distance(Vector2(point.x, point.z)) < PATH_CLEARANCE:
		return true
	return false

func _path_distance(point: Vector2) -> float:
	var starts: Array[Vector2] = [Vector2(0.0, 8.0), Vector2(0.0, 17.0), Vector2(0.0, 17.0), Vector2(0.0, 8.0), Vector2(0.0, 3.0), Vector2(0.0, 3.0)]
	var ends: Array[Vector2] = [Vector2(0.0, 17.0), Vector2(-14.0, 18.0), Vector2(14.0, 18.0), Vector2(0.0, 3.0), Vector2(-8.0, 2.2), Vector2(8.0, 2.2)]
	var minimum: float = INF
	for index: int in range(starts.size()):
		var segment: Vector2 = ends[index] - starts[index]
		var along: float = clampf((point - starts[index]).dot(segment) / maxf(segment.length_squared(), 0.001), 0.0, 1.0)
		minimum = minf(minimum, point.distance_to(starts[index] + segment * along))
	var final_segment := Vector2(8.0, 2.2) - Vector2(0.0, 3.0)
	var final_along: float = clampf((point - Vector2(0.0, 3.0)).dot(final_segment) / maxf(final_segment.length_squared(), 0.001), 0.0, 1.0)
	return minf(minimum, point.distance_to(Vector2(0.0, 3.0) + final_segment * final_along))

func _add_cluster(surface: SurfaceTool, point: Vector3, rng: RandomNumberGenerator) -> void:
	for index: int in range(BLADES_PER_CLUSTER):
		var angle := rng.randf_range(0.0, TAU)
		var radius := rng.randf_range(0.0, 0.42)
		var center := Vector3(
			point.x + cos(angle) * radius,
			point.y,
			point.z + sin(angle) * radius
		)
		_add_blade(
			surface,
			center,
			rng.randf_range(0.72, BLADE_HEIGHT),
			rng.randf_range(0.09, 0.17),
			rng.randf_range(0.12, 0.34),
			rng.randf_range(0.0, TAU)
		)

func _add_blade(
	surface: SurfaceTool,
	center: Vector3,
	height: float,
	width: float,
	lean_amount: float,
	angle: float
) -> void:
	var right := Vector3(cos(angle), 0.0, sin(angle)) * width * 0.5
	var lean := Vector3(-sin(angle), 0.0, cos(angle)) * lean_amount
	var bottom_left := center - right
	var bottom_right := center + right
	var top_left := center + lean + Vector3(0.0, height, 0.0) - right * 0.28
	var top_right := center + lean + Vector3(0.0, height, 0.0) + right * 0.28
	_add_vertex(surface, bottom_left, Vector2(0.0, 0.0))
	_add_vertex(surface, bottom_right, Vector2(1.0, 0.0))
	_add_vertex(surface, top_right, Vector2(1.0, 1.0))
	_add_vertex(surface, bottom_left, Vector2(0.0, 0.0))
	_add_vertex(surface, top_right, Vector2(1.0, 1.0))
	_add_vertex(surface, top_left, Vector2(0.0, 1.0))

func _add_vertex(surface: SurfaceTool, position: Vector3, uv: Vector2) -> void:
	surface.set_uv(uv)
	surface.add_vertex(position)
