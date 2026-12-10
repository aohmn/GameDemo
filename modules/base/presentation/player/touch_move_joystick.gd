extends Control
class_name TouchMoveJoystick

signal vector_changed(value: Vector2)

const RADIUS: float = 72.0
const KNOB_RADIUS: float = 27.0

var _touching: bool = false
var _active_touch_index: int = -1
var _knob_offset: Vector2 = Vector2.ZERO


func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and not _touching:
            _touching = true
            _active_touch_index = event.index
            _update_stick(event.position)
            accept_event()
        elif not event.pressed and event.index == _active_touch_index:
            _reset_stick()
            accept_event()
    elif event is InputEventScreenDrag:
        if _touching and event.index == _active_touch_index:
            _update_stick(event.position)
            accept_event()


func _update_stick(touch_position: Vector2) -> void:
    var offset: Vector2 = touch_position - size * 0.5
    _knob_offset = offset.limit_length(RADIUS)
    vector_changed.emit(Vector2(_knob_offset.x / RADIUS, _knob_offset.y / RADIUS))
    queue_redraw()


func _reset_stick() -> void:
    _touching = false
    _active_touch_index = -1
    _knob_offset = Vector2.ZERO
    vector_changed.emit(Vector2.ZERO)
    queue_redraw()


func _draw() -> void:
    var center: Vector2 = size * 0.5
    draw_circle(center, RADIUS, Color(0.015, 0.07, 0.1, 0.72))
    draw_arc(center, RADIUS, 0.0, TAU, 56, Color(0.25, 0.85, 0.88, 0.95), 4.0)
    draw_arc(center, RADIUS * 0.58, 0.0, TAU, 48, Color(0.25, 0.65, 0.7, 0.35), 2.0)
    draw_circle(center + _knob_offset, KNOB_RADIUS, Color(0.2, 0.78, 0.82, 0.96))
    draw_arc(center + _knob_offset, KNOB_RADIUS, 0.0, TAU, 36, Color(0.8, 1.0, 1.0, 1.0), 2.0)
