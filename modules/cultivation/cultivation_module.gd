class_name CultivationModule
extends Node

const CULTIVATION_THRESHOLD: float = 100.0
const SAVE_MODULE_ID: StringName = &"cultivation"

var total_cultivation: float = 0.0

func _ready() -> void:
	EventBus.fish_caught.connect(_on_fish_caught)
	load_data(Save.load_module(SAVE_MODULE_ID))
	_emit_changed()

func _on_fish_caught(fish_data: FishData) -> void:
	if fish_data == null or fish_data.cultivation_yield <= 0.0:
		return
	total_cultivation += fish_data.cultivation_yield
	save_data()
	_emit_changed()

func _emit_changed() -> void:
	EventBus.cultivation_changed.emit(total_cultivation, CULTIVATION_THRESHOLD)

func save_data() -> void:
	Save.save_module(SAVE_MODULE_ID, {"total_cultivation": total_cultivation})

func load_data(data: Dictionary) -> void:
	var saved_value: Variant = data.get("total_cultivation", 0.0)
	if saved_value is float or saved_value is int:
		total_cultivation = maxf(float(saved_value), 0.0)
