extends Control
## Touch joystick owned by the UI module; emits normalized movement input.

signal vector_changed(input_vector: Vector2)

const DEAD_ZONE := 0.12
const OUTER_RADIUS_RATIO := 0.45
const THUMB_RADIUS_RATIO := 0.31

var _active_touch_index := -1
var _thumb_direction := Vector2.ZERO
var _thumb_offset := Vector2.ZERO
var _movement := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if _active_touch_index == -1:
				_active_touch_index = event.index
				_update_stick(event.position)
			accept_event()
		elif not event.pressed and event.index == _active_touch_index:
			_active_touch_index = -1
			_reset_stick()
			accept_event()
	elif event is InputEventScreenDrag and event.index == _active_touch_index:
		_update_stick(event.position)
		accept_event()


func _update_stick(local_position: Vector2) -> void:
	var center := size * 0.5
	var max_offset := minf(size.x, size.y) * OUTER_RADIUS_RATIO
	var offset := local_position - center
	if offset.length() > max_offset:
		offset = offset.normalized() * max_offset
	_thumb_offset = offset
	_thumb_direction = offset / maxf(max_offset, 1.0)

	var strength := _thumb_direction.length()
	var next_movement := Vector2.ZERO
	if strength > DEAD_ZONE:
		next_movement = _thumb_direction.normalized() * clampf((strength - DEAD_ZONE) / (1.0 - DEAD_ZONE), 0.0, 1.0)
	_set_movement(next_movement)
	queue_redraw()


func _reset_stick() -> void:
	_thumb_direction = Vector2.ZERO
	_thumb_offset = Vector2.ZERO
	_set_movement(Vector2.ZERO)
	queue_redraw()


func _set_movement(next_movement: Vector2) -> void:
	if next_movement.distance_squared_to(_movement) < 0.0004:
		return
	_movement = next_movement
	vector_changed.emit(_movement)


func _draw() -> void:
	var center := size * 0.5
	var outer_radius := minf(size.x, size.y) * OUTER_RADIUS_RATIO
	var thumb_radius := outer_radius * THUMB_RADIUS_RATIO
	var rim_color := Color(0.91, 0.79, 0.53, 0.84)
	var base_color := Color(0.06, 0.15, 0.15, 0.52)
	var thumb_color := Color(0.80, 0.66, 0.39, 0.88)
	if _movement.length_squared() > 0.001:
		thumb_color = Color(0.96, 0.80, 0.48, 0.96)

	draw_circle(center, outer_radius, base_color)
	draw_arc(center, outer_radius, 0.0, TAU, 48, rim_color, 3.0, true)
	draw_arc(center, outer_radius * 0.60, 0.0, TAU, 40, Color(0.91, 0.79, 0.53, 0.27), 1.5, true)
	draw_circle(center + _thumb_offset, thumb_radius, thumb_color)
	draw_arc(center + _thumb_offset, thumb_radius, 0.0, TAU, 32, Color(1.0, 0.93, 0.72, 0.95), 2.0, true)
