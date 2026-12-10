extends CharacterBody3D
class_name ShipVessel

signal controls_enabled_changed(enabled: bool)

const MAX_SPEED: float = 8.0
const ACCELERATION: float = 4.2
const COAST_DECELERATION: float = 1.6
const TURN_RATE: float = 2.4
const CAMERA_DRAG_SENSITIVITY: float = 0.008
const CAMERA_MIN_PITCH: float = -1.31
const CAMERA_MAX_PITCH: float = -0.26

@onready var _joystick: TouchJoystick = $HUD/TouchJoystick
@onready var _camera_pivot: Node3D = $CameraPivot
@onready var _camera: Camera3D = $CameraPivot/Camera3D

var _input_vector: Vector2 = Vector2.ZERO
var _control_reference_yaw: float = 0.0
var _controls_enabled: bool = true
var _camera_touch_index: int = -1
var _camera_pitch: float = deg_to_rad(-38.0)


func _ready() -> void:
    _joystick.vector_changed.connect(_on_vector_changed)
    _camera_pitch = _camera.rotation.x
    _camera_pivot.top_level = true
    _camera_pivot.global_position = global_position + Vector3(0.0, 8.0, 0.0)


func _process(_delta: float) -> void:
    _camera_pivot.global_position = global_position + Vector3(0.0, 8.0, 0.0)


func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var touch: InputEventScreenTouch = event as InputEventScreenTouch
        if touch.pressed:
            var screen_width: float = get_viewport().get_visible_rect().size.x
            if touch.position.x >= screen_width * 0.42:
                _camera_touch_index = touch.index
        elif touch.index == _camera_touch_index:
            _camera_touch_index = -1
    elif event is InputEventScreenDrag:
        var drag: InputEventScreenDrag = event as InputEventScreenDrag
        if drag.index == _camera_touch_index:
            _camera_pivot.rotation.y -= drag.relative.x * CAMERA_DRAG_SENSITIVITY
            _camera_pitch = clampf(
                _camera_pitch - drag.relative.y * CAMERA_DRAG_SENSITIVITY,
                CAMERA_MIN_PITCH,
                CAMERA_MAX_PITCH
            )
            _camera.rotation.x = _camera_pitch


func _physics_process(delta: float) -> void:
    var local_direction: Vector3 = Vector3(_input_vector.x, 0.0, _input_vector.y)
    var direction: Vector3 = local_direction.rotated(Vector3.UP, _control_reference_yaw)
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
    _joystick.visible = enabled
    if not enabled:
        request_stop()
    controls_enabled_changed.emit(enabled)


func request_stop() -> void:
    _input_vector = Vector2.ZERO


func get_position_snapshot() -> Vector3:
    return global_position


func get_heading_degrees() -> float:
    return rad_to_deg(rotation.y)


func _on_vector_changed(value: Vector2) -> void:
    if _controls_enabled:
        if _input_vector.is_zero_approx() and not value.is_zero_approx():
            _control_reference_yaw = _camera.global_rotation.y
        _input_vector = value.limit_length(1.0)
