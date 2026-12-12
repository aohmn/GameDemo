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


func set_player_handoff_active(active: bool) -> bool:
    var player: Node = _get_player()
    if player == null or not player.has_method("set_handoff_active"):
        return false
    player.call("set_handoff_active", active)
    return true


func set_player_world_position(position: Vector3) -> bool:
    if not position.is_finite():
        return false
    var player: Node3D = _get_player() as Node3D
    if player == null or not player.has_method("set_world_position"):
        return false
    player.call("set_world_position", position)
    return true


func get_player_world_position() -> Vector3:
    var player: Node3D = _get_player() as Node3D
    if player == null:
        return Vector3.ZERO
    return player.global_position


func _get_player() -> Node:
    if get_parent() == null:
        return null
    return get_parent().get_node_or_null("PlayerCharacter")
