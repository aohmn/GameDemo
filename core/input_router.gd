extends Node

const TOUCH_RADIUS: float = 96.0
const DEADZONE: float = 0.12

var _touch_index: int = -1
var _touch_origin: Vector2 = Vector2.ZERO
var _touch_position: Vector2 = Vector2.ZERO

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var touch: InputEventScreenTouch = event as InputEventScreenTouch
        if touch.pressed:
            if _touch_index == -1:
                _touch_index = touch.index
                _touch_origin = touch.position
                _touch_position = touch.position
        elif touch.index == _touch_index:
            _touch_index = -1
            _touch_position = _touch_origin
    elif event is InputEventScreenDrag:
        var drag: InputEventScreenDrag = event as InputEventScreenDrag
        if drag.index == _touch_index:
            _touch_position = drag.position

func get_move_vector() -> Vector3:
    if _touch_index == -1:
        return Vector3.ZERO
    var offset: Vector2 = _touch_position - _touch_origin
    var strength: float = minf(offset.length() / TOUCH_RADIUS, 1.0)
    if strength <= DEADZONE:
        return Vector3.ZERO
    var direction: Vector2 = offset.normalized()
    return Vector3(direction.x * strength, 0.0, direction.y * strength)
