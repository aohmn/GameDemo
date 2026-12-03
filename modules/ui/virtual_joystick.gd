extends Control

const JOYSTICK_RADIUS: float = 72.0
const KNOB_RADIUS: float = 28.0
const DEAD_ZONE: float = 0.15
const SAFE_MARGIN: float = 24.0

var _active: bool = false
var _touch_index: int = -1
var _mouse_active: bool = false
var _origin: Vector2 = Vector2.ZERO
var _knob_position: Vector2 = Vector2.ZERO
var _output: Vector2 = Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	get_viewport().size_changed.connect(_update_origin)
	_update_origin()

func _update_origin() -> void:
	var safe_area: Rect2 = UITheme.safe_area_rect(size)
	_origin = Vector2(safe_area.position.x + JOYSTICK_RADIUS + SAFE_MARGIN, safe_area.end.y - JOYSTICK_RADIUS - SAFE_MARGIN)
	if not _active:
		_knob_position = _origin
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed and _touch_index == -1 and not _mouse_active:
			if _begin(touch.position):
				_touch_index = touch.index
				accept_event()
		elif not touch.pressed and touch.index == _touch_index:
			_finish()
			accept_event()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		if drag.index == _touch_index:
			_update_stick(drag.position)
			accept_event()
	elif event is InputEventMouseButton:
		var button: InputEventMouseButton = event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_LEFT:
			if button.pressed and _touch_index == -1 and not _mouse_active:
				if _begin(button.position):
					_mouse_active = true
					accept_event()
			elif not button.pressed and _mouse_active:
				_finish()
				accept_event()
	elif event is InputEventMouseMotion and _mouse_active:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		_update_stick(motion.position)
		accept_event()

func _begin(position: Vector2) -> bool:
	if position.distance_to(_origin) > JOYSTICK_RADIUS * 1.6:
		return false
	_active = true
	_update_stick(position)
	return true

func _update_stick(position: Vector2) -> void:
	var offset: Vector2 = (position - _origin).limit_length(JOYSTICK_RADIUS)
	_knob_position = _origin + offset
	var strength: float = offset.length() / JOYSTICK_RADIUS
	var value: Vector2 = Vector2.ZERO
	if strength > DEAD_ZONE:
		value = offset.normalized() * ((strength - DEAD_ZONE) / (1.0 - DEAD_ZONE))
	_set_output(value)
	queue_redraw()

func _set_output(value: Vector2) -> void:
	_output = value.limit_length(1.0)
	InputRouter.set_joystick_vector(_output)

func _finish() -> void:
	_active = false
	_touch_index = -1
	_mouse_active = false
	_knob_position = _origin
	_set_output(Vector2.ZERO)
	queue_redraw()

func _draw() -> void:
	draw_circle(_origin, JOYSTICK_RADIUS, Color(0.08, 0.1, 0.14, 0.48))
	draw_arc(_origin, JOYSTICK_RADIUS, 0.0, TAU, 48, Color(0.8, 0.86, 0.95, 0.7), 3.0)
	draw_circle(_knob_position, KNOB_RADIUS, Color(0.72, 0.82, 0.96, 0.88))
