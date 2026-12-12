extends CharacterBody3D
class_name ShipVessel

signal controls_enabled_changed(enabled: bool)
signal boarding_requested(berth_id: StringName, dock_position: Vector3)
signal disembark_requested(berth_id: StringName, dock_position: Vector3)
signal boarded(berth_id: StringName, dock_position: Vector3)
signal disembarked(berth_id: StringName, dock_position: Vector3)

const ModeHudScript = preload("res://modules/ship/presentation/ship_mode_hud.gd")
const BoardingStateScript = preload("res://modules/ship/core/ship_boarding_state.gd")

enum ControlMode { DRIVE, WALK }

const MAX_SPEED: float = 8.0
const ACCELERATION: float = 4.2
const COAST_DECELERATION: float = 1.6
const TURN_RATE: float = 2.4

@onready var _control_rig: ControlRig = $ControlRig
@onready var _presentation: ShipPresentation = $Presentation

var _input_vector: Vector2 = Vector2.ZERO
var _controls_enabled: bool = true
var _mode: ControlMode = ControlMode.DRIVE
var _mode_hud: ShipModeHud
var _boarding := BoardingStateScript.new() as ShipBoardingState


func _ready() -> void:
    _control_rig.joystick_changed.connect(_on_joystick_changed)
    _control_rig.set_follow_position(global_position)
    _mode_hud = ModeHudScript.new() as ShipModeHud
    _mode_hud.mode_toggled.connect(_on_mode_toggled)
    add_child(_mode_hud)
func _process(_delta: float) -> void:
    _control_rig.set_follow_position(global_position)
func _physics_process(delta: float) -> void:
    var local_direction: Vector3 = Vector3(-_input_vector.x, 0.0, -_input_vector.y)
    var direction: Vector3 = local_direction.rotated(
        Vector3.UP,
        _control_rig.get_camera_yaw()
    )
    var strength: float = minf(direction.length(), 1.0)
    var target_velocity: Vector3 = Vector3.ZERO
    if strength > 0.01:
        target_velocity = direction.normalized() * MAX_SPEED * strength
    var rate: float = ACCELERATION if strength > 0.01 else COAST_DECELERATION
    velocity = velocity.move_toward(target_velocity, rate * delta)
    velocity.y = 0.0
    move_and_slide()
    var facing: Vector2 = Vector2(velocity.x, velocity.z)
    if facing.length_squared() > 0.04:
        var target_angle: float = atan2(facing.x, facing.y)
        rotation.y = lerp_angle(rotation.y, target_angle, minf(TURN_RATE * delta, 1.0))
    if _controls_enabled and _mode == ControlMode.WALK:
        _presentation.step_walker(delta, _control_rig.get_camera_yaw(), global_basis)
func set_controls_enabled(enabled: bool) -> void:
    if _controls_enabled == enabled:
        return
    _controls_enabled = enabled
    _control_rig.set_controls_enabled(enabled)
    if _mode_hud != null:
        _mode_hud.set_controls_enabled(enabled)
    if not enabled:
        request_stop()
        _presentation.set_walk_input(Vector2.ZERO)
    controls_enabled_changed.emit(enabled)
func request_stop() -> void:
    _input_vector = Vector2.ZERO
func get_position_snapshot() -> Vector3:
    return global_position
func get_heading_degrees() -> float:
    return rad_to_deg(rotation.y)


func get_player_facing_direction() -> Vector3:
    if _presentation != null:
        return _presentation.get_player_facing_direction()
    var fallback: Vector3 = -global_basis.z
    return fallback.normalized() if fallback.length_squared() > 0.0001 else Vector3.FORWARD


func has_rod_tip() -> bool:
    return _presentation != null and _presentation.has_rod_tip()


func get_rod_tip_position() -> Vector3:
    if _presentation != null:
        return _presentation.get_rod_tip_position()
    push_error("ShipVessel: presentation unavailable for get_rod_tip_position().")
    return Vector3.ZERO

func set_rod_tension(tension: float) -> void:
    _presentation.set_rod_tension(tension)


func is_onboard() -> bool:
    return _boarding.onboard
func request_boarding(berth_id: StringName, dock_position: Vector3) -> bool:
    if not _boarding.request_boarding(berth_id, dock_position): return false
    boarding_requested.emit(berth_id, dock_position)
    return true
func confirm_boarding(berth_id: StringName, dock_position: Vector3) -> bool:
    if not _boarding.confirm_boarding(berth_id, dock_position): return false
    boarded.emit(berth_id, dock_position)
    return true
func request_disembark() -> bool:
    if not _boarding.request_disembark(): return false
    disembark_requested.emit(_boarding.active_berth_id, _boarding.last_dock_position)
    return true
func confirm_disembark() -> bool:
    if not _boarding.confirm_disembark(): return false
    request_stop()
    _presentation.set_walk_input(Vector2.ZERO)
    disembarked.emit(_boarding.active_berth_id, _boarding.last_dock_position)
    return true
func cancel_pending_transition() -> bool:
    return _boarding.cancel_pending_transition()


func _on_joystick_changed(value: Vector2) -> void:
    if not _controls_enabled:
        return
    var clamped: Vector2 = value.limit_length(1.0)
    if _mode == ControlMode.DRIVE:
        _input_vector = clamped
    else:
        _presentation.set_walk_input(clamped)


func _on_mode_toggled() -> void:
    if not _controls_enabled:
        return
    if _mode == ControlMode.DRIVE:
        _mode = ControlMode.WALK
        request_stop()
        _mode_hud.set_walk_mode(true)
    else:
        _mode = ControlMode.DRIVE
        _presentation.set_walk_input(Vector2.ZERO)
        _mode_hud.set_walk_mode(false)
