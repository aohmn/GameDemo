class_name FishData
extends Resource

@export var display_name: String = ""
@export_range(0.0, 1000.0, 0.01) var spawn_weight: float = 1.0
@export_range(0.0, 10000.0, 0.1) var cultivation_yield: float = 0.0
