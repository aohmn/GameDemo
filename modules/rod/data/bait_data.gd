class_name BaitData
extends Resource
## Dữ liệu cấu hình cơ bản cho một loại mồi câu.

@export var id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""
@export var target_fish_groups: Array[StringName] = []
@export var attraction_bonus: float = 1.0
