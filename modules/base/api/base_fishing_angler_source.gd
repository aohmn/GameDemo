extends FishingAnglerSource
class_name BaseFishingAnglerSource

var _base_api: BaseAPI
var _bridge: BasePlayerFishingBridge


func _init(base_api: BaseAPI, bridge: BasePlayerFishingBridge) -> void:
    _base_api = base_api
    _bridge = bridge


func is_available() -> bool:
    return (
        _base_api != null
        and _bridge != null
        and _base_api.is_player_fishing_source_available()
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
