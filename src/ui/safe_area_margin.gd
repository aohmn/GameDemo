class_name SafeAreaMargin
extends MarginContainer

@export var min_padding: int = 16


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_apply_safe_area()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_WM_SIZE_CHANGED:
		_apply_safe_area()


func _apply_safe_area() -> void:
	var window_size: Vector2i = DisplayServer.window_get_size()
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	if window_size.x <= 0 or window_size.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		_set_margins(min_padding, min_padding, min_padding, min_padding)
		return
	var left: int = maxi(safe.position.x, min_padding)
	var top: int = maxi(safe.position.y, min_padding)
	var right: int = maxi(window_size.x - safe.end.x, min_padding)
	var bottom: int = maxi(window_size.y - safe.end.y, min_padding)
	_set_margins(left, top, right, bottom)


func _set_margins(left: int, top: int, right: int, bottom: int) -> void:
	add_theme_constant_override("margin_left", left)
	add_theme_constant_override("margin_top", top)
	add_theme_constant_override("margin_right", right)
	add_theme_constant_override("margin_bottom", bottom)
