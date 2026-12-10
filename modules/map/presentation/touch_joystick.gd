extends Control
class_name MapTouchJoystick

signal direction_changed(direction: Vector2)

const RADIUS: float = 62.0
var _touch_index: int = -1
var _direction: Vector2 = Vector2.ZERO

func _ready() -> void:
    custom_minimum_size = Vector2(160.0, 160.0)
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and _touch_index == -1:
            _touch_index = event.index
            _update_direction(event.position)
        elif not event.pressed and event.index == _touch_index:
            _touch_index = -1
            _set_direction(Vector2.ZERO)
    elif event is InputEventScreenDrag and event.index == _touch_index:
        _update_direction(event.position)

func _update_direction(position: Vector2) -> void:
    var offset := (position - size * 0.5).limit_length(RADIUS)
    _set_direction(offset / RADIUS)

func _set_direction(value: Vector2) -> void:
    _direction = value
    direction_changed.emit(_direction)
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    draw_circle(center, RADIUS + 10.0, Color(0.02, 0.08, 0.12, 0.62))
    draw_circle(center, RADIUS, Color(0.18, 0.43, 0.49, 0.55))
    draw_arc(center, RADIUS, 0.0, TAU, 48, Color(0.45, 0.83, 0.82, 0.8), 3.0)
    draw_circle(center + _direction * RADIUS, 27.0, Color(0.8, 0.94, 0.88, 0.9))
