class_name FishData
extends Resource

@export var display_name: String = ""
@export_range(0.0, 1000.0, 0.01) var spawn_weight: float = 1.0
@export_range(0.0, 1.0, 0.01) var reel_resistance: float = 0.25
@export_range(0.0, 10000.0, 0.1) var cultivation_yield: float = 0.0
@export var rarity: StringName = &"common"
@export_range(0.0, 1.0, 0.01) var difficulty: float = 0.0
@export var model_3d: PackedScene
@export var catch_offset: Vector3 = Vector3(0.0, 0.2, 0.0)
@export var ranks: Array[FishRankData] = []
@export var selected_rank: FishRankData
@export_range(0.0, 100000.0, 0.01) var weight_kg: float = 0.0
@export var fish_hp: float = 40.0
@export var fish_mp: float = 100.0
@export_range(0.0, 1.0, 0.01) var intellect: float = 0.5
@export var personality: StringName = &"normal"
@export var tier: StringName = &"common"
