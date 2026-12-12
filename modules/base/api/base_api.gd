class_name BaseAPI
extends Node
## Public facade for BASE marina interaction and safe player handoff points.

signal boarding_requested(berth_id: StringName, dock_position: Vector3)

const DEFAULT_BERTH_ID: StringName = &"marina_berth_0"
const DEFAULT_DOCK_POSITION: Vector3 = Vector3(29.0, -3.35, 0.0)
const BOARDING_INTERACTION_RADIUS: float = 8.0

var _player_handoff_active: bool = false


func has_berth(berth_id: StringName) -> bool:
    return _get_berth_marker(berth_id) != null


func get_berth_world_position(berth_id: StringName = DEFAULT_BERTH_ID) -> Vector3:
    var marker: Marker3D = _get_berth_marker(berth_id)
    return marker.global_position if marker != null else Vector3.ZERO


func get_berth_heading_degrees(berth_id: StringName = DEFAULT_BERTH_ID) -> float:
    var marker: Marker3D = _get_berth_marker(berth_id)
    return rad_to_deg(marker.global_rotation.y) if marker != null else 0.0


func get_disembark_position(berth_id: StringName = DEFAULT_BERTH_ID) -> Vector3:
    if not has_berth(berth_id):
        return Vector3.ZERO
    var marker: Marker3D = get_parent().get_node_or_null("MarinaDisembarkPoint") as Marker3D
    return marker.global_position if marker != null else DEFAULT_DOCK_POSITION


func get_dock_position(berth_id: StringName = DEFAULT_BERTH_ID) -> Vector3:
    return get_disembark_position(berth_id)


func is_player_near_berth(berth_id: StringName = DEFAULT_BERTH_ID) -> bool:
    if _player_handoff_active or not has_berth(berth_id):
        return false
    var player: Node3D = _get_player() as Node3D
    if player == null:
        return false
    return player.global_position.distance_to(get_disembark_position(berth_id)) <= BOARDING_INTERACTION_RADIUS


func request_boarding(berth_id: StringName = DEFAULT_BERTH_ID, dock_position: Vector3 = DEFAULT_DOCK_POSITION) -> bool:
    if not has_berth(berth_id) or not dock_position.is_finite():
        return false
    if not dock_position.is_equal_approx(get_disembark_position(berth_id)) or not is_player_near_berth(berth_id):
        return false
    boarding_requested.emit(berth_id, get_disembark_position(berth_id))
    return true


func set_player_handoff_active(active: bool) -> bool:
    var player: Node = _get_player()
    if player == null or not player.has_method("set_handoff_active"):
        return false
    player.call("set_handoff_active", active)
    _player_handoff_active = active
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
    return player.global_position if player != null else Vector3.ZERO


func set_player_camera_active(active: bool) -> bool:
    var player: Node = _get_player()
    if player == null or not player.has_method("set_camera_active"):
        return false
    player.call("set_camera_active", active)
    return true


func create_fishing_angler_source() -> FishingAnglerSource:
    var bridge: BasePlayerFishingBridge = _get_player_fishing_bridge()
    if bridge == null:
        return null
    return BaseFishingAnglerSource.new(bridge, Callable(self, "is_player_fishing_source_available"))


func is_player_fishing_source_available() -> bool:
    if _player_handoff_active:
        return false
    var bridge: BasePlayerFishingBridge = _get_player_fishing_bridge()
    return bridge != null and bridge.is_available()


func _get_player_fishing_bridge() -> BasePlayerFishingBridge:
    var player: Node = _get_player()
    if player == null:
        return null
    return player.get_node_or_null("FishingBridge") as BasePlayerFishingBridge


func _get_berth_marker(berth_id: StringName) -> Marker3D:
    if berth_id != DEFAULT_BERTH_ID or get_parent() == null:
        return null
    return get_parent().get_node_or_null("MarinaBerth02Anchor") as Marker3D


func _get_player() -> Node:
    if get_parent() == null:
        return null
    return get_parent().get_node_or_null("PlayerCharacter")
