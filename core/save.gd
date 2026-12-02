extends Node

const SAVE_PATH: String = "user://save.cfg"
var _config: ConfigFile = ConfigFile.new()

func _ready() -> void:
    var error: Error = _config.load(SAVE_PATH)
    if error != OK and error != ERR_FILE_NOT_FOUND:
        push_warning("Save: could not read save file")

func load_module(module_id: StringName) -> Dictionary:
    var value: Variant = _config.get_value(String(module_id), "data", {})
    if value is Dictionary:
        return value as Dictionary
    return {}

func save_module(module_id: StringName, data: Dictionary) -> void:
    _config.set_value(String(module_id), "data", data)
    var error: Error = _config.save(SAVE_PATH)
    if error != OK:
        push_error("Save: could not write save file")
