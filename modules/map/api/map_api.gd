extends RefCounted
class_name MapAPI

signal location_selected(location_id: String)

const REGION: MapRegionData = preload("res://modules/map/data/regions/region_1.tres")
const LOCATIONS: Array[MapLocationData] = [
    preload("res://modules/map/data/locations/harbor.tres"),
    preload("res://modules/map/data/locations/lagoon.tres"),
    preload("res://modules/map/data/locations/coral.tres"),
    preload("res://modules/map/data/locations/kelp.tres"),
    preload("res://modules/map/data/locations/rocks.tres"),
    preload("res://modules/map/data/locations/drift.tres"),
    preload("res://modules/map/data/locations/wreck.tres"),
    preload("res://modules/map/data/locations/abyss.tres")
]

var _selected_location_id: String = "harbor"

func get_region_id() -> String:
    return REGION.id

func get_region_name() -> String:
    return REGION.display_name

func get_region_size() -> Vector2:
    return REGION.world_size

func get_island_radius() -> float:
    return REGION.island_radius

func get_locations() -> Array[MapLocationSnapshot]:
    var result: Array[MapLocationSnapshot] = []
    for data: MapLocationData in LOCATIONS:
        result.append(_make_snapshot(data))
    return result

func select_location(location_id: String) -> MapLocationSnapshot:
    var data := _find_location(location_id)
    if data == null:
        return null
    _selected_location_id = location_id
    location_selected.emit(location_id)
    return _make_snapshot(data)

func get_selected_location_id() -> String:
    return _selected_location_id

func _find_location(location_id: String) -> MapLocationData:
    for data: MapLocationData in LOCATIONS:
        if data.id == location_id:
            return data
    return null

func _make_snapshot(data: MapLocationData) -> MapLocationSnapshot:
    var snapshot := MapLocationSnapshot.new()
    snapshot.id = data.id
    snapshot.display_name = data.display_name
    snapshot.description = data.description
    snapshot.map_position = data.map_position
    snapshot.world_position = data.world_position
    return snapshot
