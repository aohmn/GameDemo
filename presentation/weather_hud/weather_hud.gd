extends Control
## Biểu tượng thời tiết gọn trên HUD (chỉ cập nhật khi nhận tín hiệu weather_changed).

var _badge: PanelContainer
var _label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	_connect_clock()


func _build_ui() -> void:
	_badge = PanelContainer.new()
	_badge.name = "WeatherBadge"
	_badge.anchor_left = 0.5
	_badge.anchor_right = 0.5
	_badge.offset_left = -70.0
	_badge.offset_right = 70.0
	_badge.offset_top = 12.0
	_badge.offset_bottom = 44.0
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.12, 0.18, 0.82)
	style.border_color = Color(0.55, 0.78, 0.92, 0.85)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(4)
	_badge.add_theme_stylebox_override("panel", style)
	add_child(_badge)

	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 13)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.add_child(_label)
	apply_weather("nang")


func apply_weather(weather: String) -> void:
	if _label == null:
		return
	match weather:
		"mua":
			_label.text = "🌧 Mưa Rào"
			_label.add_theme_color_override("font_color", Color(0.65, 0.85, 1.0))
		"suong":
			_label.text = "🌫 Sương Dày"
			_label.add_theme_color_override("font_color", Color(0.88, 0.92, 0.95))
		"linh_trieu":
			_label.text = "✦ Linh Triều"
			_label.add_theme_color_override("font_color", Color(0.45, 0.98, 0.85))
		_:
			_label.text = "☀ Trời Nắng"
			_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.55))


func _connect_clock() -> void:
	if not is_inside_tree():
		return
	var gc: Node = get_node_or_null("/root/GameClock")
	if gc == null:
		return
	if gc.has_signal("weather_changed"):
		gc.connect("weather_changed", Callable(self, "apply_weather"))
	if gc.has_method("get_weather"):
		apply_weather(str(gc.call("get_weather")))
