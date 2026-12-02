extends Node

const TOUCH_RADIUS: float = 96.0
const DEADZONE: float = 0.12

var _touch_index: int = -1
var _touch_origin: Vector2 = Vector2.ZERO
var _touch_position: Vector2 = Vector2.ZERO

func _input(event: InputEvent) -> void:
    var screen_width: float = get_viewport().get_visible_rect().size.x
    if event is InputEventScreenTouch:
        var touch: InputEventScreenTouch = event as InputEventScreenTouch
        if touch.pressed and touch.position.x < screen_width * 0.5 and _touch_index == -1:
            _touch_index = touch.index
            _touch_origin = touch.position
            _touch_position = touch.position
        elif not touch.pressed and touch.index == _touch_index:
            _touch_index = -1
            _touch_position = _touch_origin
    elif event is InputEventScreenDrag:
        var drag: InputEventScreenDrag = event as InputEventScreenDrag
        if drag.index == _touch_index:
            _touch_position = drag.position

func get_move_vector() -> Vector3:
    var keyboard: Vector2 = Vector2(
        float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
        float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
    )
    if keyboard.length() > 1.0:
        keyboard = keyboard.normalized()
    var touch: Vector2 = Vector2.ZERO
    if _touch_index != -1:
        var offset: Vector2 = _touch_position - _touch_origin
        var strength: float = minf(offset.length() / TOUCH_RADIUS, 1.0)
        if strength > DEADZONE:
            touch = offset.normalized() * strength
    var movement: Vector2 = (keyboard + touch).limit_length(1.0)
    return Vector3(movement.x, 0.0, movement.y)
