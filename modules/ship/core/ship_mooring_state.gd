class_name ShipMooringState
extends RefCounted
## Lưu berth và transform world-space mà thuyền đang neo.

var is_moored: bool = false
var berth_id: StringName = &""
var world_position: Vector3 = Vector3.ZERO
var heading_degrees: float = 0.0


func moor_at_berth(id: StringName, position: Vector3, heading: float) -> bool:
    if is_moored or not ShipBoardingState.VALID_BERTH_IDS.has(id):
        return false
    if not position.is_finite() or not is_finite(heading):
        return false
    berth_id = id
    world_position = position
    heading_degrees = heading
    is_moored = true
    return true


func release_mooring() -> bool:
    if not is_moored:
        return false
    is_moored = false
    berth_id = &""
    return true
