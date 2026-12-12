class_name BaseAPI
extends Node
## Facade công khai của module BASE cho tương tác bến tàu phía đảo.

signal boarding_requested(berth_id: StringName, dock_position: Vector3)

const DEFAULT_BERTH_ID: StringName = &"marina_berth_0"
const DEFAULT_DOCK_POSITION: Vector3 = Vector3(29.0, -3.35, 0.0)


func request_boarding(berth_id: StringName = DEFAULT_BERTH_ID, dock_position: Vector3 = DEFAULT_DOCK_POSITION) -> bool:
    if berth_id == &"" or not dock_position.is_finite():
        return false
    boarding_requested.emit(berth_id, dock_position)
    return true


func get_dock_position(berth_id: StringName = DEFAULT_BERTH_ID) -> Vector3:
    if berth_id == DEFAULT_BERTH_ID:
        return DEFAULT_DOCK_POSITION
    return Vector3.ZERO
