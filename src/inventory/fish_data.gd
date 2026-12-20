class_name FishData
extends Resource

@export var fish_id: StringName = &""
@export var display_name: String = ""
@export var rarity: StringName = &"common"
@export var min_weight_g: int = 100
@export var max_weight_g: int = 500
@export var stamina: float = 10.0
@export var pull_force: float = 1.0
@export var spots: Array[StringName] = []
@export var biomes: Array[StringName] = []
@export var base_price: int = 10
@export var icon_path: String = ""
