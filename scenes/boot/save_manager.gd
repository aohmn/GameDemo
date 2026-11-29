extends RefCounted
## Quản lý lưu/khôi phục toàn bộ trạng thái game, tự động lưu và sao lưu chống hỏng.

const TUTORIAL_SAVE_PATH: String = "user://tutorial.cfg"
const TUTORIAL_SAVE_VERSION: int = 1
const AUTOSAVE_INTERVAL_SEC: float = 15.0
const MIN_SAVE_GAP_MSEC: int = 1000

var _save_dir: String = "user://"
var _backup_dir: String = "user://save_backup/"
var _map_manager: Node3D
var _player: CharacterBody3D
var _cultivation_api: RefCounted
var _apis: Array[RefCounted] = []
var _dirty: bool = false
var _autosave_timer: float = 0.0
var _last_save_msec: int = -10000


func set_dirs(save_dir: String, backup_dir: String) -> void:
	_save_dir = save_dir if save_dir.ends_with("/") else save_dir + "/"
	_backup_dir = backup_dir if backup_dir.ends_with("/") else backup_dir + "/"


func is_tutorial_completed(path: String = TUTORIAL_SAVE_PATH) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return false
	return bool(cfg.get_value("tutorial", "completed", false))


func set_tutorial_completed(done: bool, path: String = TUTORIAL_SAVE_PATH) -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("tutorial", "version", TUTORIAL_SAVE_VERSION)
	cfg.set_value("tutorial", "completed", done)
	return cfg.save(path) == OK


func setup(
	map_manager: Node3D,
	player: CharacterBody3D,
	inventory_api: RefCounted,
	economy_api: RefCounted,
	shop_api: RefCounted,
	cultivation_api: RefCounted,
	equipment_api: RefCounted,
	crafting_api: RefCounted = null,
) -> void:
	_map_manager = map_manager
	_player = player
	_cultivation_api = cultivation_api
	_apis.clear()
	for api in [inventory_api, economy_api, shop_api, cultivation_api, equipment_api, crafting_api]:
		if api != null:
			_apis.append(api)


func subscribe_events() -> void:
	var ml: MainLoop = Engine.get_main_loop()
	if not (ml is SceneTree) or (ml as SceneTree).root == null:
		return
	var eb: Node = (ml as SceneTree).root.get_node_or_null("EventBus")
	if eb == null or not eb.has_method("subscribe"):
		return
	var cb := Callable(self, "mark_dirty")
	for ev in ["fishing_fish_caught", "cultivation_exp_gained", "cultivation_breakthrough_success", "map_change_requested"]:
		eb.call("subscribe", ev, cb)


func mark_dirty(_payload: Dictionary = {}) -> void:
	_dirty = true


func tick(delta: float) -> bool:
	if not _dirty:
		_autosave_timer = 0.0
		return false
	_autosave_timer += delta
	if _autosave_timer >= AUTOSAVE_INTERVAL_SEC:
		return save_all(true)
	return false


func save_all(force: bool = false) -> bool:
	var now_msec: int = Time.get_ticks_msec()
	if not force and (now_msec - _last_save_msec) < MIN_SAVE_GAP_MSEC:
		return false
	if _map_manager != null and _player != null and is_instance_valid(_player) and _player.is_inside_tree():
		_map_manager.call("save_player_state", _player.global_position)
	for api in _apis:
		if api.has_method("save"):
			api.call("save")
	var ml: MainLoop = Engine.get_main_loop()
	if ml is SceneTree and (ml as SceneTree).root != null:
		var gc: Node = (ml as SceneTree).root.get_node_or_null("GameClock")
		if gc != null and gc.has_method("save"):
			gc.call("save")
	_last_save_msec = now_msec
	_dirty = false
	_autosave_timer = 0.0
	backup_valid_saves()
	return true


func backup_valid_saves() -> void:
	DirAccess.make_dir_recursive_absolute(_backup_dir)
	var dir := DirAccess.open(_save_dir)
	if dir == null:
		return
	dir.list_dir_begin()
	var fn: String = dir.get_next()
	while not fn.is_empty():
		if not dir.current_is_dir() and fn.ends_with(".cfg"):
			var src: String = _save_dir + fn
			if _is_valid_cfg(src):
				DirAccess.copy_absolute(src, _backup_dir + fn)
		fn = dir.get_next()
	dir.list_dir_end()


func verify_and_restore_corrupt_saves() -> Array[String]:
	var restored: Array[String] = []
	var dir := DirAccess.open(_save_dir)
	if dir == null:
		return restored
	dir.list_dir_begin()
	var fn: String = dir.get_next()
	while not fn.is_empty():
		if not dir.current_is_dir() and fn.ends_with(".cfg"):
			var path: String = _save_dir + fn
			if not _is_valid_cfg(path):
				var bak: String = _backup_dir + fn
				if FileAccess.file_exists(bak) and _is_valid_cfg(bak):
					DirAccess.copy_absolute(bak, path)
					restored.append(fn)
				else:
					DirAccess.remove_absolute(path)
		fn = dir.get_next()
	dir.list_dir_end()
	return restored


func _is_valid_cfg(path: String) -> bool:
	var cfg := ConfigFile.new()
	return cfg.load(path) == OK


func restore_player_state() -> bool:
	if _map_manager == null or _player == null:
		return false
	var st: Dictionary = _map_manager.call("load_player_state") as Dictionary
	if not bool(st.get("has_save", false)):
		return false
	var map_changed: bool = false
	var m_id: String = str(st.get("map_id", ""))
	if not m_id.is_empty() and m_id != str(_map_manager.call("get_current_map_id")):
		var realm: int = int(_cultivation_api.call("get_current_realm_index")) if _cultivation_api != null and _cultivation_api.has_method("get_current_realm_index") else 0
		if bool(_map_manager.call("load_map", m_id, realm)):
			map_changed = true
	_player.global_position = st.get("position", _player.global_position) as Vector3
	_player.velocity = Vector3.ZERO
	return map_changed
