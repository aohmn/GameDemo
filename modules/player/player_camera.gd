extends Node3D

const LOOK_SENSITIVITY: float = 0.006
const MIN_PITCH: float = -1.05
const MAX_PITCH: float = 0.15

@export var follow_speed: float = 10.0
@export var follow_height: float = 1.5
@export var start_pitch: float = -0.28

var _target: Node3D
var _touch_index: int = -1
var _mouse_look: bool = false

func _ready() -> void:
    _target = get_parent() as Node3D
    rotation.x = start_pitch
    if _target != null:
        global_position = _target.global_position + Vector3.UP * follow_height

func _process(delta: float) -> void:
    if _target == null:
        return
    var target_position: Vector3 = _target.global_position + Vector3.UP * follow_height
    global_position = global_position.lerp(target_position, 1.0 - exp(-follow_speed * delta))

func _unhandled_input(event: InputEvent) -> void:
    var screen_width: float = get_viewport().get_visible_rect().size.x
    if event is InputEventScreenTouch:
        var touch: InputEventScreenTouch = event as InputEventScreenTouch
        if touch.pressed and touch.position.x >= screen_width * 0.5 and _touch_index == -1:
            _touch_index = touch.index
        elif not touch.pressed and touch.index == _touch_index:
            _touch_index = -1
    elif event is InputEventScreenDrag:
        var drag: InputEventScreenDrag = event as InputEventScreenDrag
        if drag.index == _touch_index:
            _orbit(drag.relative)
    elif event is InputEventMouseButton:
        var mouse_button: InputEventMouseButton = event as InputEventMouseButton
        if mouse_button.button_index == MOUSE_BUTTON_LEFT:
            _mouse_look = mouse_button.pressed and mouse_button.position.x >= screen_width * 0.5
    elif event is InputEventMouseMotion and _mouse_look:
        var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
        _orbit(mouse_motion.relative)

func _orbit(relative: Vector2) -> void:
    rotation.y -= relative.x * LOOK_SENSITIVITY
    rotation.x = clampf(rotation.x - relative.y * LOOK_SENSITIVITY, MIN_PITCH, MAX_PITCH)
