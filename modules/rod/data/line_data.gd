class_name LineData
extends Resource
## Dữ liệu cấu hình cơ bản và giới hạn chỉ số cho một dây câu.

const MAX_TENSION_MIN: float = 40.0
const MAX_TENSION_MAX: float = 100.0
const BREAK_TOLERANCE_MIN: float = 1.0
const BREAK_TOLERANCE_MAX: float = 1.5

@export var id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""
@export_range(40.0, 100.0, 1.0) var max_tension: float = 100.0
@export_range(1.0, 1.5, 0.05) var break_tolerance: float = 1.0


func get_effective_break_threshold() -> float:
    if not is_finite(max_tension) or not is_finite(break_tolerance):
        return 0.0
    return minf(100.0, max_tension * break_tolerance)


func is_valid() -> bool:
    if id == &"" or display_name.strip_edges().is_empty():
        return false
    if not is_finite(max_tension) or max_tension < MAX_TENSION_MIN or max_tension > MAX_TENSION_MAX:
        return false
    if not is_finite(break_tolerance) or break_tolerance < BREAK_TOLERANCE_MIN or break_tolerance > BREAK_TOLERANCE_MAX:
        return false
    return true
