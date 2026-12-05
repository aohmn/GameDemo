extends MapProfile
## Novice Village map-owned presentation and builder selection.

const PROPS_BATCH_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_props_batch.gd")
const HORIZON_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_horizon.gd")
const GRASS_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_grass.gd")
const GROUND_COVER_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_ground_cover.gd")
const HILLS_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_terrain_hills.gd")
const PIER_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_pier.gd")

const NOVICE_GROUND_VISUAL_SIZE: float = 100.0
const NOVICE_BOUNDARY_INNER_RADIUS: float = 36.5
const PIER_GAP_ANGLE: float = 2.03
const PIER_GAP_HALF_WIDTH: float = 0.20
const PIER_GAP_HALF_WIDTH_X: float = 1.675

func is_day_night_enabled() -> bool:
	return true

func get_ground_visual_size(_data: MapData) -> Vector2:
	return Vector2.ONE * NOVICE_GROUND_VISUAL_SIZE

func get_boundary_collision_radius(_data: MapData) -> float:
	return NOVICE_BOUNDARY_INNER_RADIUS

func get_pond_water_shader_name(_map_id: StringName) -> StringName:
	return &"water_pond"

func uses_batched_props() -> bool:
	return true

func build_batched_props(data: MapData, root: Node3D, meshes: Dictionary) -> void:
	var builder: NoviceVillagePropsBatch = PROPS_BATCH_SCRIPT.new()
	builder.scatter(data, root, meshes)

func build_horizon(data: MapData, root: Node3D, meshes: Dictionary) -> void:
	var builder: NoviceVillageHorizon = HORIZON_SCRIPT.new()
	builder.scatter(data, root, meshes)

func build_grass(data: MapData, root: Node3D, seed_value: int) -> void:
	var builder: NoviceVillageGrass = GRASS_SCRIPT.new()
	builder.scatter(data, root, seed_value)

func build_ground_cover(data: MapData, root: Node3D) -> void:
	var builder: NoviceVillageGroundCover = GROUND_COVER_SCRIPT.new()
	builder.scatter(data, root)

func build_rolling_hills(data: MapData, root: Node3D, meshes: Dictionary, materials: Dictionary) -> bool:
	var builder: NoviceVillageTerrainHills = HILLS_SCRIPT.new()
	builder.build_rolling_hills(data, root, meshes, materials)
	return true

func has_pier() -> bool:
	return true

func build_pier(pond: Rect2, center: Vector3, root: Node3D) -> void:
	var builder: NoviceVillagePier = PIER_SCRIPT.new()
	builder.build(pond, center, root)

func has_pier_water_barrier() -> bool:
	return true

func build_pier_water_barrier(pond: Rect2, center: Vector3, root: Node3D) -> void:
	var body := StaticBody3D.new()
	body.name = "PondPierWaterBarrier"
	body.collision_layer = 1
	body.collision_mask = 0
	var pier_x: float = center.x - 4.0
	var shore_z: float = pond.position.y + pond.size.y + 0.12
	var end_z: float = shore_z - 7.0
	var deck_shape := BoxShape3D.new()
	deck_shape.size = Vector3(2.75, 0.15, 7.4)
	var deck_collision := CollisionShape3D.new()
	deck_collision.shape = deck_shape
	deck_collision.position = Vector3(pier_x, 0.62, (shore_z + end_z) * 0.5)
	body.add_child(deck_collision)
	for side: float in [-1.0, 1.0]:
		var side_shape := BoxShape3D.new()
		side_shape.size = Vector3(0.18, 1.9, 7.4)
		var side_collision := CollisionShape3D.new()
		side_collision.shape = side_shape
		side_collision.position = Vector3(pier_x + side * 1.48, 0.95, (shore_z + end_z) * 0.5)
		body.add_child(side_collision)
	var end_shape := BoxShape3D.new()
	end_shape.size = Vector3(3.15, 1.9, 0.18)
	var end_collision := CollisionShape3D.new()
	end_collision.shape = end_shape
	end_collision.position = Vector3(pier_x, 0.95, end_z - 0.25)
	body.add_child(end_collision)
	var ramp_shape := ConvexPolygonShape3D.new()
	var ramp_hx: float = 1.375
	ramp_shape.points = PackedVector3Array([
		Vector3(pier_x - ramp_hx, 0.0, shore_z),
		Vector3(pier_x + ramp_hx, 0.0, shore_z),
		Vector3(pier_x - ramp_hx, 0.695, shore_z),
		Vector3(pier_x + ramp_hx, 0.695, shore_z),
		Vector3(pier_x - ramp_hx, 0.0, shore_z + 1.6),
		Vector3(pier_x + ramp_hx, 0.0, shore_z + 1.6),
	])
	var ramp_collision := CollisionShape3D.new()
	ramp_collision.shape = ramp_shape
	body.add_child(ramp_collision)
	root.add_child(body)

func should_skip_pond_collision_segment(angle: float, segment_x: float, center_x: float) -> bool:
	var on_pier_side := absf(wrapf(angle - PIER_GAP_ANGLE, -PI, PI)) < PIER_GAP_HALF_WIDTH
	var pier_x: float = center_x - 4.0
	return on_pier_side and absf(segment_x - pier_x) <= PIER_GAP_HALF_WIDTH_X
