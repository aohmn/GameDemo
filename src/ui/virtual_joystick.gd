class_name TouchJoystick
extends Control

signal move_changed(dir: Vector2)

@export var max_radius: float = 64.0
@export var deadzone: float = 0.12

var _touch_index: int = -1
var _origin: Vector2 = Vector2.ZERO
var _knob_offset: Vector2 = Vector2.ZERO
var _output: Vector2 = Vector2.ZERO


func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(180.0, 180.0)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed and _touch_index == -1:
			if get_global_rect().has_point(touch.position):
				_touch_index = touch.index
				_origin = touch.position
				_update_knob(touch.position)
		elif not touch.pressed and touch.index == _touch_index:
			_reset()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		if drag.index == _touch_index:
			_update_knob(drag.position)


func _update_knob(screen_pos: Vector2) -> void:
	var delta: Vector2 = screen_pos - _origin
	_knob_offset = delta.limit_length(max_radius)
	var normalized: Vector2 = _knob_offset / maxf(max_radius, 1.0)
	_output = Vector2.ZERO if normalized.length() < deadzone else normalized
	move_changed.emit(_output)
	queue_redraw()


func _reset() -> void:
	_touch_index = -1
	_knob_offset = Vector2.ZERO
	_output = Vector2.ZERO
	move_changed.emit(Vector2.ZERO)
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5 if _touch_index == -1 else (_origin - global_position)
	draw_circle(center, max_radius, Color(0.14, 0.11, 0.22, 0.48))
	draw_arc(center, max_radius, 0.0, TAU, 32, Color(0.96, 0.92, 0.82, 0.82), 3.0)
	draw_circle(center + _knob_offset, 28.0, Color(0.98, 0.95, 0.88, 0.88))
	draw_arc(center + _knob_offset, 28.0, 0.0, TAU, 24, Color(0.14, 0.11, 0.22, 0.7), 2.0)
