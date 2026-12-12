class_name ShipDeckWalker
extends Node3D
## Điều khiển nhân vật đi bộ trên boong thuyền trong không gian local của thuyền.

const PLAYER_VISUAL_SCENE: PackedScene = preload("res://modules/player/api/player_visual.tscn")
const ROD_VISUAL_SCENE: PackedScene = preload("res://modules/rod/api/rod_visual.tscn")
const ROD_API_SCRIPT = preload("res://modules/rod/api/rod_api.gd")
const GRIP_MARKER_PATH: String = "TorsoPivot/RightArmPivot/RightArm/RodGripMarker"
const WALK_SPEED: float = 3.2
const ANIMATION_FULL_SPEED: float = 4.2
const TURN_SPEED: float = 10.0
const DECK_MIN_Z: float = -2.0
const DECK_MAX_Z: float = 6.2
const PLAYER_HALF_WIDTH: float = 0.465
const RAIL_HALF_THICKNESS: float = 0.04
const EXTRA_SAFETY_MARGIN: float = 0.075
const RAIL_CENTER_CLEARANCE: float = PLAYER_HALF_WIDTH + RAIL_HALF_THICKNESS + EXTRA_SAFETY_MARGIN

var _input_vector: Vector2 = Vector2.ZERO
var _player_visual: Node3D = null
var _prev_local_position: Vector3 = Vector3.ZERO
var _rod_visual: RodVisual = null


func _ready() -> void:
    _prev_local_position = position
    var visual := PLAYER_VISUAL_SCENE.instantiate() as Node3D
    if visual != null:
        _player_visual = visual
        add_child(visual)
        _attach_equipped_rod(visual)


func _process(delta: float) -> void:
    var speed: float = 0.0
    if delta > 0.0:
        speed = position.distance_to(_prev_local_position) / delta
    _prev_local_position = position
    var speed_ratio: float = clampf(speed / ANIMATION_FULL_SPEED, 0.0, 1.0)
    if _player_visual != null and _player_visual.has_method("set_locomotion"):
        _player_visual.call("set_locomotion", speed_ratio)


func _attach_equipped_rod(visual: Node3D) -> void:
    var rod_api := ROD_API_SCRIPT.new() as RodAPI
    if rod_api == null or not rod_api.initialize():
        return
    rod_api.load_equipment()
    var grip := visual.get_node_or_null(GRIP_MARKER_PATH) as Marker3D
    if grip == null:
        return
    var rod := ROD_VISUAL_SCENE.instantiate() as RodVisual
    if rod == null:
        return
    grip.add_child(rod)
    rod.setup(rod_api.get_equipped_rod_id())
    _rod_visual = rod


func has_rod_tip() -> bool:
    return _rod_visual != null and is_instance_valid(_rod_visual) and _rod_visual.visible


func get_rod_tip_position() -> Vector3:
    if has_rod_tip():
        return _rod_visual.to_global(_rod_visual.get_tip_local_position())
    push_error("ShipDeckWalker: rod visual unavailable for get_rod_tip_position().")
    return Vector3.ZERO


func set_rod_tension(tension: float) -> void:
    if _rod_visual != null and is_instance_valid(_rod_visual):
        _rod_visual.rotation.x = -clampf(tension / 100.0, 0.0, 1.0) * 0.25


func set_player_pose(pose: StringName) -> void:
    if _player_visual != null and _player_visual.has_method("set_pose"):
        _player_visual.call("set_pose", pose)


func set_player_charge(ratio: float) -> void:
    if _player_visual != null and _player_visual.has_method("set_charge"):
        _player_visual.call("set_charge", ratio)


func set_player_tension(value: float) -> void:
    if _player_visual != null and _player_visual.has_method("set_tension"):
        _player_visual.call("set_tension", value)


func play_player_once(anim_name: StringName) -> void:
    if _player_visual != null and _player_visual.has_method("play_once"):
        _player_visual.call("play_once", anim_name)


func set_player_look_at(world_point: Vector3) -> void:
    if _player_visual != null and _player_visual.has_method("look_at_world"):
        _player_visual.call("look_at_world", world_point)


func clear_player_look() -> void:
    if _player_visual != null and _player_visual.has_method("clear_look"):
        _player_visual.call("clear_look")


func set_input(value: Vector2) -> void:
    _input_vector = value.limit_length(1.0)


func step(delta: float, camera_yaw: float, boat_basis: Basis) -> void:
    if _input_vector.length_squared() <= 0.0064:
        return
    var world_dir: Vector3 = Vector3(-_input_vector.x, 0.0, -_input_vector.y).rotated(Vector3.UP, camera_yaw)
    var local_dir: Vector3 = boat_basis.inverse() * world_dir
    local_dir.y = 0.0
    if local_dir.length_squared() <= 0.001:
        return
    var move_dir: Vector3 = local_dir.normalized()
    position += move_dir * WALK_SPEED * _input_vector.length() * delta
    position.z = clampf(position.z, DECK_MIN_Z, DECK_MAX_Z)
    var max_x: float = safe_half_width_at(position.z)
    position.x = clampf(position.x, -max_x, max_x)
    var target_yaw: float = atan2(-move_dir.x, -move_dir.z)
    rotation.y = lerp_angle(rotation.y, target_yaw, clampf(TURN_SPEED * delta, 0.0, 1.0))


func safe_half_width_at(z: float) -> float:
    return maxf(0.0, ShipHullBuilder.hull_half_width_at(z) - ShipDeckBuilder.RAIL_INSET - RAIL_CENTER_CLEARANCE)
