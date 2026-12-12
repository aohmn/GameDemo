class_name ReelData
extends Resource
## Dữ liệu cấu hình cơ bản và giới hạn chỉ số cho một máy câu.

const DRAG_FORCE_MIN: float = 0.5
const DRAG_FORCE_MAX: float = 2.0
const RETRIEVE_SPEED_MIN: float = 0.5
const RETRIEVE_SPEED_MAX: float = 2.0

@export var id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""
@export_range(0.5, 2.0, 0.05) var drag_force: float = 1.0
@export_range(0.5, 2.0, 0.05) var retrieve_speed: float = 1.0


func is_valid() -> bool:
    if id == &"" or display_name.strip_edges().is_empty():
        return false
    if not is_finite(drag_force) or drag_force < DRAG_FORCE_MIN or drag_force > DRAG_FORCE_MAX:
        return false
    if not is_finite(retrieve_speed) or retrieve_speed < RETRIEVE_SPEED_MIN or retrieve_speed > RETRIEVE_SPEED_MAX:
        return false
    return true
