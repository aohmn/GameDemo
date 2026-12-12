extends FishingAnglerSource
class_name BaseFishingAnglerSource

var _availability_check: Callable
var _bridge: BasePlayerFishingBridge


func _init(bridge: BasePlayerFishingBridge, availability_check: Callable) -> void:
    _bridge = bridge
    _availability_check = availability_check


func is_available() -> bool:
    return (
        _bridge != null
        and _availability_check.is_valid()
        and bool(_availability_check.call())
        and _bridge.is_available()
    )


func get_rod_tip_position() -> Vector3:
    return _bridge.get_rod_tip_position() if _bridge != null else Vector3.ZERO


func get_facing_direction() -> Vector3:
    return _bridge.get_facing_direction() if _bridge != null else Vector3.FORWARD


func set_tension(value: float) -> void:
    if _bridge != null:
        _bridge.set_tension(value)


func set_pose(pose: StringName) -> void:
    if _bridge != null:
        _bridge.set_pose(pose)


func set_charge(ratio: float) -> void:
    if _bridge != null:
        _bridge.set_charge(ratio)


func set_look_at(world_point: Vector3) -> void:
    if _bridge != null:
        _bridge.set_look_at(world_point)


func clear_look() -> void:
    if _bridge != null:
        _bridge.clear_look()


func play_once(animation_name: StringName) -> void:
    if _bridge != null:
        _bridge.play_once(animation_name)
