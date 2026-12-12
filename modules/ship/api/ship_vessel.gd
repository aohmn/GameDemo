extends CharacterBody3D
class_name ShipVessel

signal controls_enabled_changed(enabled: bool)
signal boarding_requested(berth_id: StringName, dock_position: Vector3)
signal disembark_requested(berth_id: StringName, dock_position: Vector3)
signal boarded(berth_id: StringName, dock_position: Vector3)
signal disembarked(berth_id: StringName, dock_position: Vector3)

const ModeHudScript = preload("res://modules/ship/presentation/ship_mode_hud.gd")
const BoardingStateScript = preload("res://modules/ship/core/ship_boarding_state.gd")
const MooringStateScript = preload("res://modules/ship/core/ship_mooring_state.gd")
enum ControlMode { DRIVE, WALK }
@onready var _control_rig: ControlRig = $ControlRig
@onready var _presentation: ShipPresentation = $Presentation
var _input_vector: Vector2 = Vector2.ZERO
var _controls_enabled: bool = true
var _mode: ControlMode = ControlMode.DRIVE
var _mode_hud: ShipModeHud
var _boarding := BoardingStateScript.new() as ShipBoardingState
var _mooring := MooringStateScript.new() as ShipMooringState

func _ready() -> void:
    _control_rig.joystick_changed.connect(_on_joystick_changed)
    _control_rig.set_follow_position(global_position)
    _mode_hud = ModeHudScript.new() as ShipModeHud
    _mode_hud.mode_toggled.connect(_on_mode_toggled)
    add_child(_mode_hud)
func _process(_delta: float) -> void:
    _control_rig.set_follow_position(global_position)
func _physics_process(delta: float) -> void:
    if _mooring.is_moored:
        velocity = Vector3.ZERO
    else:
        ShipDrivePhysics.step_drive(self, _input_vector, _control_rig.get_camera_yaw(), delta)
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
func set_camera_active(active: bool) -> void:
    _control_rig.set_camera_active(active)
func get_position_snapshot() -> Vector3:
    return global_position
func get_boarding_world_position() -> Vector3:
    if not is_moored() or _boarding.onboard or _presentation == null: return Vector3.ZERO
    return _presentation.get_boarding_world_position()
func get_heading_degrees() -> float:
    return rad_to_deg(rotation.y)
func is_moored() -> bool:
    return _mooring.is_moored
func get_moored_berth_id() -> StringName:
    return _mooring.berth_id
func moor_at_berth(berth_id: StringName, world_position: Vector3, heading_degrees: float) -> bool:
    if _boarding.onboard or _boarding.pending != ShipBoardingState.Pending.NONE: return false
    if not _mooring.moor_at_berth(berth_id, world_position, heading_degrees): return false
    global_position = world_position
    rotation.y = deg_to_rad(heading_degrees)
    velocity = Vector3.ZERO
    request_stop()
    _presentation.set_walk_input(Vector2.ZERO)
    return true
func release_mooring() -> bool:
    if _boarding.pending != ShipBoardingState.Pending.NONE: return false
    return _mooring.release_mooring()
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
func set_player_pose(pose: StringName) -> void:
    if _presentation != null: _presentation.set_player_pose(pose)
func set_player_charge(ratio: float) -> void:
    if _presentation != null: _presentation.set_player_charge(ratio)
func set_player_tension(value: float) -> void:
    if _presentation != null: _presentation.set_player_tension(value)
func play_player_once(anim_name: StringName) -> void:
    if _presentation != null: _presentation.play_player_once(anim_name)
func set_player_look_at(world_point: Vector3) -> void:
    if _presentation != null: _presentation.set_player_look_at(world_point)
func clear_player_look() -> void:
    if _presentation != null: _presentation.clear_player_look()
func is_onboard() -> bool:
    return _boarding.onboard
func request_boarding(berth_id: StringName, dock_position: Vector3) -> bool:
    if not _boarding.request_boarding(berth_id, dock_position, get_moored_berth_id()): return false
    boarding_requested.emit(berth_id, dock_position)
    return true
func confirm_boarding(berth_id: StringName, dock_position: Vector3) -> bool:
    if not _boarding.confirm_boarding(berth_id, dock_position, get_moored_berth_id()): return false
    _mode = ControlMode.WALK
    request_stop()
    _mode_hud.set_walk_mode(true)
    boarded.emit(berth_id, dock_position)
    return true
func request_disembark() -> bool:
    if not _boarding.request_disembark(get_moored_berth_id()): return false
    disembark_requested.emit(_boarding.active_berth_id, _boarding.last_dock_position)
    return true
func confirm_disembark() -> bool:
    if not _boarding.confirm_disembark(get_moored_berth_id()): return false
    request_stop()
    _presentation.set_walk_input(Vector2.ZERO)
    _mode = ControlMode.DRIVE
    _mode_hud.set_walk_mode(false)
    disembarked.emit(_boarding.active_berth_id, _boarding.last_dock_position)
    return true
func cancel_pending_transition() -> bool:
    return _boarding.cancel_pending_transition()
func _on_joystick_changed(value: Vector2) -> void:
    if not _controls_enabled:
        return
    var clamped: Vector2 = value.limit_length(1.0)
    if _mode == ControlMode.DRIVE:
        if _mooring.is_moored: return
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
