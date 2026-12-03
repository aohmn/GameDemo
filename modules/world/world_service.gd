class_name WorldService
extends RefCounted

const REALM_KIND: StringName = &"realms"

var _current_map_id: StringName = &""
var _unlocked_map_ids: Array[StringName] = []

func initialize() -> void:
	EventBus.map_change_requested.connect(_on_map_change_requested)
	EventBus.realm_changed.connect(_on_realm_changed)
	EventBus.map_locked.connect(_on_map_locked)
	load_data(Save.load_module(&"world"))
	for map_data: MapData in list_maps():
		if map_data.required_rank == 0 and not _unlocked_map_ids.has(map_data.id):
			_unlocked_map_ids.append(map_data.id)
	if get_current_map() == null:
		_current_map_id = _get_default_hub_id()
	_apply_spirit_density()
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
	if not is_unlocked(map_id) or get_map(map_id) == null:
		return false
	EventBus.map_change_requested.emit(map_id)
	return true

func get_fish_pool(map_id: StringName = &"") -> Array[StringName]:
	var target_id: StringName = _current_map_id if map_id == &"" else map_id
	var map_data: MapData = get_map(target_id)
	return map_data.fish_pool.duplicate() if map_data != null else []

func save_data() -> Dictionary:
	return {"unlocked": _unlocked_map_ids.duplicate(), "current": String(_current_map_id)}

func load_data(data: Dictionary) -> void:
	var ids: Variant = data.get("unlocked", [])
	_unlocked_map_ids.clear()
	if ids is Array:
		for value: Variant in ids:
			var map_id: StringName = _migrate_map_id(StringName(value))
			if get_map(map_id) != null and not _unlocked_map_ids.has(map_id):
				_unlocked_map_ids.append(map_id)
	var candidate: StringName = _migrate_map_id(StringName(data.get("current", "")))
	_current_map_id = candidate if is_unlocked(candidate) and get_map(candidate) != null else &""

func _migrate_map_id(map_id: StringName) -> StringName:
	return &"novice_village" if map_id == &"lang_ho" else map_id

func _get_default_hub_id() -> StringName:
	for map_data: MapData in list_maps():
		if map_data.kind == &"hub" and map_data.required_rank == 0:
			return map_data.id
	return &""

func _on_map_change_requested(map_id: StringName) -> void:
	if not is_unlocked(map_id) or get_map(map_id) == null or _current_map_id == map_id:
		return
	_current_map_id = map_id
	_apply_spirit_density()
	_save_state()
	EventBus.map_changed.emit(map_id)

func _on_realm_changed(_realm_id: StringName, rank: int) -> void:
	for map_data: MapData in list_maps():
		if map_data.required_rank <= rank and not _unlocked_map_ids.has(map_data.id):
			_unlocked_map_ids.append(map_data.id)
			EventBus.map_unlocked.emit(map_data.id)
			EventBus.toast_requested.emit("Mở khóa: %s" % map_data.display_name)
	_save_state()

func _on_map_locked(_map_id: StringName, required_rank: int) -> void:
	for realm_id: StringName in Registry.list_ids(REALM_KIND):
		var realm: RealmData = Registry.get_data(REALM_KIND, realm_id) as RealmData
		if realm != null and realm.rank == required_rank:
			EventBus.toast_requested.emit("Cần đạt %s để vào" % realm.display_name)
			return

func _apply_spirit_density() -> void:
	var map_data: MapData = get_current_map()
	if map_data != null:
		Stats.set_modifier(&"world:map", &"world.spirit_density", map_data.spirit_density)

func _save_state() -> void:
	Save.save_module(&"world", save_data())
