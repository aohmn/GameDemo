class_name WorldService
extends RefCounted

var current_map_id: StringName = &""
var _unlocked_map_ids: Array[StringName] = []

func initialize() -> void:
    EventBus.map_change_requested.connect(_on_map_change_requested)
    EventBus.realm_changed.connect(_on_realm_changed)
    var saved: Dictionary = Save.load_module(&"world")
    var saved_ids: Variant = saved.get("unlocked", [])
    if saved_ids is Array:
        for value: Variant in saved_ids:
            var map_id: StringName = StringName(value)
            if Registry.get_data(&"maps", map_id) != null and not _unlocked_map_ids.has(map_id):
                _unlocked_map_ids.append(map_id)
    var saved_current: StringName = StringName(saved.get("current", ""))
    if saved_current != &"" and _unlocked_map_ids.has(saved_current):
        current_map_id = saved_current
    for map_data: MapData in list_maps():
        if map_data.required_rank == 0 and not _unlocked_map_ids.has(map_data.id):
            _unlocked_map_ids.append(map_data.id)
    if current_map_id == &"" and not _unlocked_map_ids.is_empty():
        current_map_id = _unlocked_map_ids[0]
    _save_state()

func list_maps() -> Array[MapData]:
    var result: Array[MapData] = []
    for map_id: StringName in Registry.list_ids(&"maps"):
        var map_data: MapData = Registry.get_data(&"maps", map_id) as MapData
        if map_data != null:
            result.append(map_data)
    return result

func is_unlocked(map_id: StringName) -> bool:
    return _unlocked_map_ids.has(map_id)

func get_fish_pool(map_id: StringName = &"") -> Array[StringName]:
    var target_id: StringName = current_map_id if map_id == &"" else map_id
    var map_data: MapData = Registry.get_data(&"maps", target_id) as MapData
    return map_data.fish_pool.duplicate() if map_data != null else []

func get_spots(map_id: StringName = &"") -> PackedVector2Array:
    var target_id: StringName = current_map_id if map_id == &"" else map_id
    var map_data: MapData = Registry.get_data(&"maps", target_id) as MapData
    return map_data.fishing_spots if map_data != null else PackedVector2Array()

func save_data() -> Dictionary:
    return {"unlocked": _unlocked_map_ids.duplicate(), "current": String(current_map_id)}

func load_data(data: Dictionary) -> void:
    var ids: Variant = data.get("unlocked", [])
    _unlocked_map_ids.clear()
    if ids is Array:
        for value: Variant in ids:
            var map_id: StringName = StringName(value)
            if Registry.get_data(&"maps", map_id) != null:
                _unlocked_map_ids.append(map_id)
    var candidate: StringName = StringName(data.get("current", ""))
    current_map_id = candidate if is_unlocked(candidate) else &""
    _save_state()

func _on_map_change_requested(map_id: StringName) -> void:
    if not is_unlocked(map_id) or Registry.get_data(&"maps", map_id) == null:
        return
    current_map_id = map_id
    _save_state()
    EventBus.map_changed.emit(map_id)

func _on_realm_changed(_realm_id: StringName, rank: int) -> void:
    for map_data: MapData in list_maps():
        if map_data.required_rank <= rank and not is_unlocked(map_data.id):
            _unlocked_map_ids.append(map_data.id)
            EventBus.map_unlocked.emit(map_data.id)
    _save_state()

func _save_state() -> void:
    Save.save_module(&"world", save_data())
