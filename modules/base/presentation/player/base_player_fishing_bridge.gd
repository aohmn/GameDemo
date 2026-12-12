extends Node
class_name BasePlayerFishingBridge

@onready var _player: CharacterBody3D = get_parent() as CharacterBody3D
@onready var _visual: Node3D = get_parent().get_node_or_null("PlayerVisual") as Node3D


func is_available() -> bool:
    return _player != null and _visual != null and _visual.has_method("get_rod_grip_world_position")


func get_rod_tip_position() -> Vector3:
    if not is_available():
        return Vector3.ZERO
    var position: Vector3 = _visual.call("get_rod_grip_world_position")
    return position


func get_facing_direction() -> Vector3:
    if _player == null:
        return Vector3.FORWARD
    return (-_player.global_basis.z).normalized()


func set_tension(value: float) -> void:
    _call_visual(&"set_tension", [value])


func set_pose(pose: StringName) -> void:
    _call_visual(&"set_pose", [pose])


func set_charge(ratio: float) -> void:
    _call_visual(&"set_charge", [ratio])


func set_look_at(world_point: Vector3) -> void:
    _call_visual(&"look_at_world", [world_point])


func clear_look() -> void:
    _call_visual(&"clear_look", [])


func play_once(animation_name: StringName) -> void:
    _call_visual(&"play_once", [animation_name])


func _call_visual(method: StringName, args: Array) -> void:
    if _visual == null or not _visual.has_method(method):
        return
    _visual.callv(method, args)
