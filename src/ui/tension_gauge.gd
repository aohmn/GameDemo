class_name TensionGauge
extends VBoxContainer

const COLOR_SAFE: Color = Color(0.28, 0.78, 0.45, 1.0)
const COLOR_WARN: Color = Color(0.95, 0.25, 0.22, 1.0)
const COLOR_PROGRESS: Color = Color(0.26, 0.65, 0.92, 1.0)

var _tension_bar: ProgressBar
var _progress_bar: ProgressBar
var _tension_fill: StyleBoxFlat
var _progress_fill: StyleBoxFlat


func _ready() -> void:
	add_theme_constant_override("separation", 8)
	custom_minimum_size = Vector2(280.0, 48.0)

	_tension_bar = ProgressBar.new()
	_tension_bar.min_value = 0.0
	_tension_bar.max_value = 1.0
	_tension_bar.show_percentage = false
	_tension_bar.custom_minimum_size = Vector2(280.0, 20.0)
	_tension_fill = StyleBoxFlat.new()
	_tension_fill.bg_color = COLOR_SAFE
	_tension_bar.add_theme_stylebox_override("fill", _tension_fill)
	add_child(_tension_bar)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 1.0
	_progress_bar.show_percentage = false
	_progress_bar.custom_minimum_size = Vector2(280.0, 14.0)
	_progress_fill = StyleBoxFlat.new()
	_progress_fill.bg_color = COLOR_PROGRESS
	_progress_bar.add_theme_stylebox_override("fill", _progress_fill)
	add_child(_progress_bar)


func update_tension(ratio: float, warning: bool) -> void:
	if _tension_bar == null:
		return
	_tension_bar.value = clampf(ratio, 0.0, 1.0)
	# Authoritative immediate switch — no lerp delay.
	_tension_fill.bg_color = COLOR_WARN if warning else COLOR_SAFE


func update_progress(ratio: float) -> void:
	if _progress_bar != null:
		_progress_bar.value = clampf(ratio, 0.0, 1.0)
