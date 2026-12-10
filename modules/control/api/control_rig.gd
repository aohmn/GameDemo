extends Node3D
class_name ControlRig

signal joystick_changed(value: Vector2)

const CAMERA_DRAG_SENSITIVITY: float = 0.008
const CAMERA_MIN_PITCH: float = -1.31
const CAMERA_MAX_PITCH: float = -0.26

@onready var _joystick: TouchJoystick = $HUD/TouchJoystick
@onready var _camera_pivot: Node3D = $CameraPivot
@onready var _camera: Camera3D = $CameraPivot/Camera3D

var _controls_enabled: bool = true
var _camera_touch_index: int = -1
var _camera_pitch: float = deg_to_rad(-38.0)


func _ready() -> void:
    _joystick.vector_changed.connect(_on_joystick_vector_changed)
    _camera_pivot.top_level = true
    _camera_pivot.global_rotation = Vector3.ZERO
    _camera_pitch = _camera.rotation.x
    _camera_pivot.global_position = Vector3(0.0, 8.0, 0.0)


func _input(event: InputEvent) -> void:
    if not _controls_enabled:
        return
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


func set_follow_position(ship_position: Vector3) -> void:
    _camera_pivot.global_position = ship_position + Vector3(0.0, 8.0, 0.0)


func get_camera_yaw() -> float:
    return _camera_pivot.global_rotation.y


func set_controls_enabled(enabled: bool) -> void:
    if _controls_enabled == enabled:
        return
    _controls_enabled = enabled
    _joystick.visible = enabled
    if not enabled:
        joystick_changed.emit(Vector2.ZERO)


func _on_joystick_vector_changed(value: Vector2) -> void:
    if _controls_enabled:
        joystick_changed.emit(value.limit_length(1.0))
