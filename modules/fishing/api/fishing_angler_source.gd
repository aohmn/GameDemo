extends RefCounted
class_name FishingAnglerSource

func is_available() -> bool:
    return false

func get_rod_tip_position() -> Vector3:
    return Vector3.ZERO

func get_facing_direction() -> Vector3:
    return Vector3.ZERO

func set_tension(_value: float) -> void:
    pass

func set_pose(_pose: StringName) -> void:
    pass

func set_charge(_ratio: float) -> void:
    pass

func set_look_at(_world_point: Vector3) -> void:
    pass

func clear_look() -> void:
    pass

func play_once(_animation_name: StringName) -> void:
    pass
