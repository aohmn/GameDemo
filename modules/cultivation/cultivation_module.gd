class_name CultivationModule
extends Node

const SAVE_PATH: String = "user://save.json"
const CULTIVATION_THRESHOLD: float = 100.0

var total_cultivation: float = 0.0

func _ready() -> void:
	EventBus.fish_caught.connect(_on_fish_caught)
	_load_json()
	_emit_changed()

func _on_fish_caught(fish_data: FishData) -> void:
	if fish_data == null or fish_data.cultivation_yield <= 0.0:
		return
	total_cultivation += fish_data.cultivation_yield
	_save_json()
	_emit_changed()

func _emit_changed() -> void:
	EventBus.cultivation_changed.emit(total_cultivation, CULTIVATION_THRESHOLD)

func save_data() -> Dictionary:
	return {"total_cultivation": total_cultivation}

func load_data(data: Dictionary) -> void:
	var saved_value: Variant = data.get("total_cultivation", 0.0)
	if saved_value is float or saved_value is int:
		total_cultivation = maxf(float(saved_value), 0.0)

func _load_json() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Cultivation: unable to open save.json")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_warning("Cultivation: invalid save.json data")
		return
	load_data(parsed as Dictionary)

func _save_json() -> void:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Cultivation: unable to write save.json")
		return
	file.store_string(JSON.stringify(save_data()))
