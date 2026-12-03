class_name FishRankData
extends Resource

@export var rank_id: StringName = &""
@export var display_name: String = ""
@export_range(0, 7, 1) var order: int = 0
@export_range(0.0, 100000.0, 0.1) var min_weight_kg: float = 0.1
@export_range(0.0, 100000.0, 0.1) var max_weight_kg: float = 1.0
@export_range(0.0, 1000.0, 0.01) var spawn_weight: float = 1.0
@export_range(0.0, 1.0, 0.01) var reel_resistance: float = 0.25
@export_range(0.0, 10000.0, 0.1) var cultivation_yield: float = 0.0
@export_range(0.0, 1.0, 0.01) var difficulty: float = 0.0
@export var model_3d: PackedScene
@export var catch_offset: Vector3 = Vector3(0.0, 0.2, 0.0)
@export var skill_ids: Array[StringName] = []
@export var personality_id: StringName = &""
@export var is_boss: bool = false
@export_range(0.01, 20.0, 0.01) var min_visual_scale: float = 1.0
@export_range(0.01, 20.0, 0.01) var max_visual_scale: float = 1.5
