class_name SafeAreaMargin
extends MarginContainer

@export var min_padding: int = 20
@export var max_padding: int = 56


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_apply_safe_area()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_WM_SIZE_CHANGED:
		_apply_safe_area()


func _apply_safe_area() -> void:
	var win_size: Vector2i = DisplayServer.window_get_size()
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var vp: Viewport = get_viewport()
	if vp == null or win_size.x <= 0 or win_size.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		_set_margins(min_padding, min_padding, min_padding, min_padding)
		return
	var vp_size: Vector2 = vp.get_visible_rect().size
	var sx: float = vp_size.x / float(win_size.x)
	var sy: float = vp_size.y / float(win_size.y)
	var left: int = clampi(int(roundf(float(safe.position.x) * sx)), min_padding, max_padding)
	var top: int = clampi(int(roundf(float(safe.position.y) * sy)), min_padding, max_padding)
	var right: int = clampi(int(roundf(float(win_size.x - safe.end.x) * sx)), min_padding, max_padding)
	var bottom: int = clampi(int(roundf(float(win_size.y - safe.end.y) * sy)), min_padding, max_padding)
	_set_margins(left, top, right, bottom)


func _set_margins(left: int, top: int, right: int, bottom: int) -> void:
	add_theme_constant_override("margin_left", left)
	add_theme_constant_override("margin_top", top)
	add_theme_constant_override("margin_right", right)
	add_theme_constant_override("margin_bottom", bottom)
