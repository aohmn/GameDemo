extends Node3D
class_name PlayerVisual

signal one_shot_finished(name: StringName)

var _torso: Node3D
var _head: Node3D
var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _rod_grip_marker: Marker3D
var _torso_rest_y: float = 0.8
var _root_rest_y: float = 0.0
var _active: bool = false
var _speed_ratio: float = 0.0
var _pose: StringName = &"idle"
var _charge: float = 0.0
var _tension: float = 0.0
var _has_look: bool = false
var _look_point: Vector3 = Vector3.ZERO
var _time: float = 0.0
var _walk_phase: float = 0.0
var _reel_phase: float = 0.0
var _one_shots := PlayerOneShots.new()

func _ready() -> void:
    _torso = get_node_or_null("TorsoPivot")
    _head = get_node_or_null("TorsoPivot/HeadPivot")
    _left_arm = get_node_or_null("TorsoPivot/LeftArmPivot")
    _right_arm = get_node_or_null("TorsoPivot/RightArmPivot")
    _left_leg = get_node_or_null("Legs/LeftLegPivot")
    _right_leg = get_node_or_null("Legs/RightLegPivot")
    _rod_grip_marker = get_node_or_null("TorsoPivot/RightArmPivot/RightArm/RodGripMarker") as Marker3D
    if _torso != null:
        _torso_rest_y = _torso.position.y
    _root_rest_y = position.y

func get_rod_grip_world_position() -> Vector3:
    if _rod_grip_marker == null:
        return global_position
    return _rod_grip_marker.global_position

func set_locomotion(speed_ratio: float) -> void:
    _active = true
    _speed_ratio = clampf(speed_ratio, 0.0, 1.0)

func set_pose(pose: StringName) -> void:
    _active = true
    _pose = pose

func set_charge(ratio: float) -> void:
    _active = true
    _charge = clampf(ratio, 0.0, 1.0)

func set_tension(value: float) -> void:
    _active = true
    _tension = clampf(value, 0.0, 100.0)

func play_once(anim_name: StringName) -> void:
    _active = true
    _one_shots.start(anim_name)

func look_at_world(point: Vector3) -> void:
    _active = true
    _has_look = true
    _look_point = point

func clear_look() -> void:
    _has_look = false

func _process(delta: float) -> void:
    if not _active:
        return
    _time += delta
    var state: Dictionary = {"delta": delta, "root_y": 0.0, "torso_y": 0.0, "torso_x": 0.0, "torso_y_rot": 0.0, "head_x": 0.0, "head_y": 0.0, "left_arm_x": 0.0, "right_arm_x": 0.61, "left_leg_x": 0.0, "right_leg_x": 0.0}
    if _pose == &"idle":
        _walk_phase = PlayerLocomotion.compute(_speed_ratio, _time, _walk_phase, state)
    else:
        _reel_phase = PlayerFishingPoses.compute(_pose, _charge, _tension, _time, _reel_phase, state)
    var finished: StringName = _one_shots.step(delta, state)
    if finished != &"":
        one_shot_finished.emit(finished)
    if _has_look and _head != null:
        var local_dir: Vector3 = to_local(_look_point) - _head.position - Vector3(0.0, _torso_rest_y, 0.0)
        if local_dir.length_squared() > 0.0001:
            var max_yaw: float = deg_to_rad(50.0)
            var max_pitch: float = deg_to_rad(20.0)
            state["head_y"] = clampf(atan2(-local_dir.x, -local_dir.z), -max_yaw, max_yaw)
            var horiz: float = sqrt(local_dir.x * local_dir.x + local_dir.z * local_dir.z)
            state["head_x"] = clampf(atan2(local_dir.y, horiz), -max_pitch, max_pitch)
    _apply_state(state, clampf(delta * 10.0, 0.0, 1.0))

func _apply_state(state: Dictionary, k: float) -> void:
    position.y = lerpf(position.y, _root_rest_y + float(state["root_y"]), k)
    if _torso != null:
        _torso.position.y = lerpf(_torso.position.y, _torso_rest_y + float(state["torso_y"]), k)
        _torso.rotation.x = lerpf(_torso.rotation.x, float(state["torso_x"]), k)
        _torso.rotation.y = lerpf(_torso.rotation.y, float(state["torso_y_rot"]), k)
    if _head != null:
        _head.rotation.x = lerpf(_head.rotation.x, float(state["head_x"]), k)
        _head.rotation.y = lerpf(_head.rotation.y, float(state["head_y"]), k)
    if _left_arm != null:
        _left_arm.rotation.x = lerpf(_left_arm.rotation.x, float(state["left_arm_x"]), k)
    if _right_arm != null:
        _right_arm.rotation.x = lerpf(_right_arm.rotation.x, float(state["right_arm_x"]), k)
    if _left_leg != null:
        _left_leg.rotation.x = lerpf(_left_leg.rotation.x, float(state["left_leg_x"]), k)
    if _right_leg != null:
        _right_leg.rotation.x = lerpf(_right_leg.rotation.x, float(state["right_leg_x"]), k)
