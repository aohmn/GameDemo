class_name MapData
extends Resource

@export var id: StringName = &""
@export var display_name: String = ""
@export var bg_color: Color = Color(0.2, 0.3, 0.4, 1.0)
@export var water_rect: Rect2 = Rect2(0, 360, 960, 240)
@export var fishing_spots: PackedVector2Array = PackedVector2Array()
@export var fish_pool: Array[StringName] = []
@export var required_rank: int = 0
@export var scene_override: String = ""
