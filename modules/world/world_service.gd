class_name WorldService
extends RefCounted

var _current_map_id: StringName = &""
var _unlocked_map_ids: Array[StringName] = []

func initialize() -> void:
    EventBus.map_change_requested.connect(_on_map_change_requested)
    EventBus.realm_changed.connect(_on_realm_changed)
    load_data(Save.load_module(&"world"))
    for map_data: MapData in list_maps():
        if map_data.required_rank == 0 and not _unlocked_map_ids.has(map_data.id):
            _unlocked_map_ids.append(map_data.id)
    if get_current_map() == null or get_current_map().scene_path.is_empty():
        for map_data: MapData in list_maps():
            if is_unlocked(map_data.id) and not map_data.scene_path.is_empty():
                _current_map_id = map_data.id
                break
    _save_state()

func list_maps() -> Array[MapData]:
    var result: Array[MapData] = []
    for map_id: StringName in Registry.list_ids(&"maps"):
        var map_data: MapData = get_map(map_id)
        if map_data != null:
            result.append(map_data)
    return result

func get_map(map_id: StringName) -> MapData:
    return Registry.get_data(&"maps", map_id) as MapData

func get_current_map_id() -> StringName:
    return _current_map_id

func get_current_map() -> MapData:
    return get_map(_current_map_id)

func is_unlocked(map_id: StringName) -> bool:
    return _unlocked_map_ids.has(map_id)

func request_map_change(map_id: StringName) -> bool:
    var map_data: MapData = get_map(map_id)
    if not is_unlocked(map_id) or map_data == null or map_data.scene_path.is_empty():
        return false
    EventBus.map_change_requested.emit(map_id)
    return true

func get_fish_pool(map_id: StringName = &"") -> Array[StringName]:
    var target_id: StringName = _current_map_id if map_id == &"" else map_id
    var map_data: MapData = get_map(target_id)
    return map_data.fish_pool.duplicate() if map_data != null else []

func get_spot_ids(map_id: StringName = &"") -> Array[StringName]:
    var target_id: StringName = _current_map_id if map_id == &"" else map_id
    var map_data: MapData = get_map(target_id)
    return map_data.fishing_spot_ids.duplicate() if map_data != null else []

func get_spot_positions(map_id: StringName = &"") -> Array[Vector3]:
    var target_id: StringName = _current_map_id if map_id == &"" else map_id
    var map_data: MapData = get_map(target_id)
    return map_data.fishing_spot_positions.duplicate() if map_data != null else []

func save_data() -> Dictionary:
    return {"unlocked": _unlocked_map_ids.duplicate(), "current": String(_current_map_id)}

func load_data(data: Dictionary) -> void:
    var ids: Variant = data.get("unlocked", [])
    _unlocked_map_ids.clear()
    if ids is Array:
        for value: Variant in ids:
            var map_id: StringName = StringName(value)
            if get_map(map_id) != null and not _unlocked_map_ids.has(map_id):
                _unlocked_map_ids.append(map_id)
    var candidate: StringName = StringName(data.get("current", ""))
    var candidate_data: MapData = get_map(candidate)
    if is_unlocked(candidate) and candidate_data != null and not candidate_data.scene_path.is_empty():
        _current_map_id = candidate
    else:
        _current_map_id = &""

func _on_map_change_requested(map_id: StringName) -> void:
    var map_data: MapData = get_map(map_id)
    if not is_unlocked(map_id) or map_data == null or map_data.scene_path.is_empty():
        return
    if _current_map_id == map_id:
        return
    _current_map_id = map_id
    _save_state()
    EventBus.map_changed.emit(map_id)

func _on_realm_changed(_realm_id: StringName, rank: int) -> void:
    for map_data: MapData in list_maps():
        if map_data.required_rank <= rank and not _unlocked_map_ids.has(map_data.id):
            _unlocked_map_ids.append(map_data.id)
            EventBus.map_unlocked.emit(map_data.id)
    _save_state()

func _save_state() -> void:
    Save.save_module(&"world", save_data())
