extends Node3D
class_name ControlRig

signal joystick_changed(value: Vector2)

const CAMERA_HEIGHT: float = 34.0

@onready var _joystick: TouchJoystick = $HUD/TouchJoystick
@onready var _camera_pivot: Node3D = $CameraPivot
@onready var _camera: Camera3D = $CameraPivot/Camera3D

var _controls_enabled: bool = true


func _ready() -> void:
    _joystick.vector_changed.connect(_on_joystick_vector_changed)
    _camera_pivot.top_level = true
    _camera_pivot.global_rotation = Vector3.ZERO


func set_follow_position(ship_position: Vector3) -> void:
    _camera_pivot.global_position = ship_position + Vector3.UP * CAMERA_HEIGHT


func get_camera_yaw() -> float:
    return _camera_pivot.global_rotation.y


func set_camera_active(active: bool) -> void:
    if _camera != null:
        _camera.current = active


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
