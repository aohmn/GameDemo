class_name MapProfile
extends RefCounted
## Default no-op map hooks. Override only the behavior owned by a map.

func is_day_night_enabled() -> bool:
	return false

func get_ground_visual_size(data: MapData) -> Vector2:
	return data.ground_size

func get_boundary_collision_radius(_data: MapData) -> float:
	return -1.0

func get_pond_water_shader_name(map_id: StringName) -> StringName:
	return StringName("water_%s" % map_id)

func uses_batched_props() -> bool:
	return false

func build_batched_props(_data: MapData, _root: Node3D, _meshes: Dictionary) -> void:
	pass

func build_horizon(_data: MapData, _root: Node3D, _meshes: Dictionary) -> void:
	pass

func build_grass(_data: MapData, _root: Node3D, _seed_value: int) -> void:
	pass

func build_ground_cover(_data: MapData, _root: Node3D) -> void:
	pass

func build_rolling_hills(_data: MapData, _root: Node3D, _meshes: Dictionary, _materials: Dictionary) -> bool:
	return false

func has_pier() -> bool:
	return false

func build_pier(_pond: Rect2, _center: Vector3, _root: Node3D) -> void:
	pass

func has_pier_water_barrier() -> bool:
	return false

func build_pier_water_barrier(_pond: Rect2, _center: Vector3, _root: Node3D) -> void:
	pass

func should_skip_pond_collision_segment(_angle: float, _segment_x: float, _center_x: float) -> bool:
	return false
