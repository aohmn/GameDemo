extends Node

signal zone_loaded(zone_id: StringName)
signal spot_availability_changed(spot_id: StringName, active: bool)

const ZONE_SCENES: Dictionary = {
	&"pond_zone": "res://src/world/scenes/pond_zone.tscn",
}
const DEFAULT_WATER_Y: float = -0.25

var _current_zone_id: StringName = &""
var _current_zone_node: Node3D
var _spots: Dictionary = {}
var _spawns: Dictionary = {}
var _water_y: float = DEFAULT_WATER_Y


func load_zone(zone_id: StringName) -> void:
	if not ZONE_SCENES.has(zone_id):
		push_warning("WorldAPI: Unknown zone_id '%s'" % String(zone_id))
		return
	var scene_path: String = String(ZONE_SCENES[zone_id])
	if not ResourceLoader.exists(scene_path):
		push_warning("WorldAPI: Missing zone scene '%s'" % scene_path)
		return
	_unload_current_zone()
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		return
	_current_zone_node = packed.instantiate() as Node3D
	if _current_zone_node == null:
		return
	add_child(_current_zone_node)
	_current_zone_id = zone_id
	_index_zone_nodes(_current_zone_node)
	zone_loaded.emit(zone_id)


func get_current_zone_id() -> StringName:
	return _current_zone_id


func get_spawn_position(spawn_id: StringName = &"default") -> Vector3:
	if _spawns.has(spawn_id):
		var marker: Node3D = _spawns[spawn_id] as Node3D
		if marker != null:
			return marker.global_position
	if _spawns.has(&"default"):
		var default_marker: Node3D = _spawns[&"default"] as Node3D
		if default_marker != null:
			return default_marker.global_position
	return Vector3.ZERO


func query_fishing_spot_at(world_pos: Vector3) -> StringName:
	for spot_id: Variant in _spots.keys():
		var spot: FishingSpot = _spots[spot_id] as FishingSpot
		if spot != null and spot.contains_point(world_pos):
			return spot_id as StringName
	return StringName("")


func get_spot_info(spot_id: StringName) -> Dictionary:
	if not _spots.has(spot_id):
		return {}
	var spot: FishingSpot = _spots[spot_id] as FishingSpot
	if spot == null:
		return {}
	return spot.get_info()


func get_water_height_at(_world_pos: Vector3) -> float:
	return _water_y


func set_spot_active(spot_id: StringName, active: bool) -> void:
	if not _spots.has(spot_id):
		return
	var spot: FishingSpot = _spots[spot_id] as FishingSpot
	if spot == null or spot.active == active:
		return
	spot.active = active
	spot_availability_changed.emit(spot_id, active)


func _unload_current_zone() -> void:
	_spots.clear()
	_spawns.clear()
	_water_y = DEFAULT_WATER_Y
	if _current_zone_node != null and is_instance_valid(_current_zone_node):
		_current_zone_node.queue_free()
	_current_zone_node = null
	_current_zone_id = &""


func _index_zone_nodes(root: Node) -> void:
	for child: Node in root.find_children("*", "", true, false):
		if child is FishingSpot:
			var spot: FishingSpot = child as FishingSpot
			if spot.spot_id != &"":
				_spots[spot.spot_id] = spot
				_water_y = spot.water_level_y
		elif child is Marker3D and child.name.begins_with("Spawn"):
			var raw_id: String = String(child.name).trim_prefix("Spawn").to_snake_case()
			_spawns[StringName(raw_id)] = child
