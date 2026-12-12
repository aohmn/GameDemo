class_name BaitData
extends Resource
## Dữ liệu cấu hình cơ bản và giới hạn chỉ số cho một loại mồi câu.

const ATTRACTION_BONUS_MIN: float = 0.5
const ATTRACTION_BONUS_MAX: float = 2.0

@export var id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""
@export var target_fish_groups: Array[StringName] = []
@export_range(0.5, 2.0, 0.05) var attraction_bonus: float = 1.0


func is_valid() -> bool:
    if id == &"" or display_name.strip_edges().is_empty():
        return false
    if not is_finite(attraction_bonus) or attraction_bonus < ATTRACTION_BONUS_MIN or attraction_bonus > ATTRACTION_BONUS_MAX:
        return false
    for group_id: StringName in target_fish_groups:
        if group_id == &"" or String(group_id).strip_edges().is_empty():
            return false
    return true
