extends CharacterBody3D
class_name ShipVessel

signal controls_enabled_changed(enabled: bool)

const MAX_SPEED: float = 8.0
const ACCELERATION: float = 4.2
const COAST_DECELERATION: float = 1.6
const TURN_RATE: float = 2.4

@onready var _control_rig: ControlRig = $ControlRig
@onready var _presentation: ShipPresentation = $Presentation

var _input_vector: Vector2 = Vector2.ZERO
var _controls_enabled: bool = true


func _ready() -> void:
    _control_rig.joystick_changed.connect(_on_joystick_changed)
    _control_rig.set_follow_position(global_position)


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


func set_controls_enabled(enabled: bool) -> void:
    if _controls_enabled == enabled:
        return
    _controls_enabled = enabled
    _control_rig.set_controls_enabled(enabled)
    if not enabled:
        request_stop()
    controls_enabled_changed.emit(enabled)


func request_stop() -> void:
    _input_vector = Vector2.ZERO


func get_position_snapshot() -> Vector3:
    return global_position


func get_heading_degrees() -> float:
    return rad_to_deg(rotation.y)


func get_rod_tip_position() -> Vector3:
    return _presentation.get_rod_tip_position()

func set_rod_tension(tension: float) -> void:
    _presentation.set_rod_tension(tension)


func _on_joystick_changed(value: Vector2) -> void:
    if _controls_enabled:
        _input_vector = value.limit_length(1.0)
