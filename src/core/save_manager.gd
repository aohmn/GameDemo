extends Node

signal save_completed(ok: bool)

const SAVE_PATH: String = "user://save.cfg"
const META_SECTION: String = "_meta"
const META_VERSION_KEY: String = "version"
const CURRENT_VERSION: int = 1

var _config: ConfigFile = ConfigFile.new()
var _loaded: bool = false


func _ready() -> void:
	_ensure_loaded()


func save_section(section: StringName, data: Dictionary) -> bool:
	_ensure_loaded()
	var section_key: String = String(section)
	for key: Variant in data.keys():
		_config.set_value(section_key, String(key), data[key])
	_config.set_value(META_SECTION, META_VERSION_KEY, CURRENT_VERSION)
	return true


func load_section(section: StringName, defaults: Dictionary) -> Dictionary:
	_ensure_loaded()
	var result: Dictionary = defaults.duplicate(true)
	var section_key: String = String(section)
	if not _config.has_section(section_key):
		return result
	for key: Variant in defaults.keys():
		var key_str: String = String(key)
		if _config.has_section_key(section_key, key_str):
			result[key] = _config.get_value(section_key, key_str, defaults[key])
	return result


func flush_now() -> bool:
	_ensure_loaded()
	_config.set_value(META_SECTION, META_VERSION_KEY, CURRENT_VERSION)
	var err: Error = _config.save(SAVE_PATH)
	var ok: bool = err == OK
	save_completed.emit(ok)
	return ok


func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var err: Error = _config.load(SAVE_PATH)
	if err != OK:
		_config = ConfigFile.new()
		_config.set_value(META_SECTION, META_VERSION_KEY, CURRENT_VERSION)
