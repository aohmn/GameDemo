class_name RodData
extends Resource
## Dữ liệu cấu hình cơ bản và giới hạn chỉ số cho một cần câu.

const CONTROL_POWER_MIN: float = 0.5
const CONTROL_POWER_MAX: float = 2.0
const CAST_DISTANCE_MIN: float = 6.0
const CAST_DISTANCE_MAX: float = 18.0

@export var id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""
@export_range(0.5, 2.0, 0.05) var control_power: float = 1.0
@export_range(6.0, 18.0, 0.5) var max_cast_distance: float = 12.0


func is_valid() -> bool:
    if id == &"" or display_name.strip_edges().is_empty():
        return false
    if not is_finite(control_power) or control_power < CONTROL_POWER_MIN or control_power > CONTROL_POWER_MAX:
        return false
    if not is_finite(max_cast_distance) or max_cast_distance < CAST_DISTANCE_MIN or max_cast_distance > CAST_DISTANCE_MAX:
        return false
    return true
