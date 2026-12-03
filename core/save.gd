extends Node

const SAVE_PATH: String = "user://save.cfg"
const SAVE_VERSION: int = 1

var _config: ConfigFile = ConfigFile.new()
var _migration_hooks: Dictionary = {}


func _ready() -> void:
    var error: Error = _config.load(SAVE_PATH)
    if error != OK and error != ERR_FILE_NOT_FOUND:
        push_warning("Save: could not read save file; starting with empty data")
        _config.clear()


func register_migration_hook(module_id: StringName, hook: Callable) -> void:
    if module_id == &"" or not hook.is_valid():
        push_warning("Save: invalid migration hook registration")
        return
    _migration_hooks[module_id] = hook


func load_module(module_id: StringName) -> Dictionary:
    var section: String = String(module_id)
    var stored_data: Variant = _config.get_value(section, "data", {})
    if not stored_data is Dictionary:
        push_warning("Save: invalid data section for %s" % section)
        return {}

    var stored_version: Variant = _config.get_value(section, "_version", 0)
    var version: int = 0
    if stored_version is int or stored_version is float:
        version = int(stored_version)

    if version > SAVE_VERSION:
        push_warning("Save: %s uses a newer save version" % section)
        return (stored_data as Dictionary).duplicate(true)

    var data: Dictionary = (stored_data as Dictionary).duplicate(true)
    if version < SAVE_VERSION:
        data = _migrate_module_data(module_id, data, version, SAVE_VERSION)
        _config.set_value(section, "data", data)
        _config.set_value(section, "_version", SAVE_VERSION)
        _save_config()
    return data


func save_module(module_id: StringName, data: Dictionary) -> void:
    if module_id == &"":
        push_warning("Save: cannot save an empty module id")
        return
    var section: String = String(module_id)
    _config.set_value(section, "data", data)
    _config.set_value(section, "_version", SAVE_VERSION)
    _save_config()


func _migrate_module_data(
    module_id: StringName,
    data: Dictionary,
    from_version: int,
    to_version: int
) -> Dictionary:
    var hook_value: Variant = _migration_hooks.get(module_id, Callable())
    if not hook_value is Callable:
        return data
    var hook: Callable = hook_value
    if not hook.is_valid():
        return data
    var migrated: Variant = hook.call(data, from_version, to_version)
    if migrated is Dictionary:
        return migrated as Dictionary
    push_warning("Save: migration hook for %s returned invalid data" % String(module_id))
    return data


func _save_config() -> void:
    var error: Error = _config.save(SAVE_PATH)
    if error != OK:
        push_warning("Save: could not write save file")
