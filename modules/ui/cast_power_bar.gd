extends Control

const PANEL_WIDTH: float = 320.0
const PANEL_HEIGHT: float = 76.0
const TIMING_BAR_HEIGHT: float = 112.0
const BAR_TITLE: String = "QUĂNG CÂU"

var _panel: PanelContainer
var _power_bar: ProgressBar
var _fishing_service: FishingModule


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	call_deferred("_connect_fishing_service")
	get_viewport().size_changed.connect(_layout_panel)
	_layout_panel()


func _connect_fishing_service() -> void:
	_fishing_service = Registry.service(&"fishing") as FishingModule
	if _fishing_service == null:
		return
	var callback: Callable = Callable(self, "_on_cast_power_updated")
	if not _fishing_service.cast_power_updated.is_connected(callback):
		_fishing_service.cast_power_updated.connect(callback)


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(0.0, PANEL_HEIGHT)
	_panel.visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)

	var layout: VBoxContainer = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 4)
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(layout)

	var title: Label = UITheme.make_header_label(BAR_TITLE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_theme_font_size_override("font_size", 16)
	layout.add_child(title)

	_power_bar = ProgressBar.new()
	_power_bar.custom_minimum_size = Vector2(0.0, 20.0)
	_power_bar.min_value = 0.0
	_power_bar.max_value = 100.0
	_power_bar.show_percentage = false
	_power_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var track_style: StyleBoxFlat = StyleBoxFlat.new()
	track_style.bg_color = UITheme.INK_COLOR.darkened(0.08)
	track_style.border_color = UITheme.JADE_COLOR.darkened(0.25)
	track_style.set_border_width_all(1)
	track_style.set_corner_radius_all(9)
	var fill_style: StyleBoxFlat = StyleBoxFlat.new()
	fill_style.bg_color = UITheme.JADE_COLOR
	fill_style.border_color = UITheme.GOLD_COLOR
	fill_style.set_border_width_all(1)
	fill_style.set_corner_radius_all(8)
	_power_bar.add_theme_stylebox_override("background", track_style)
	_power_bar.add_theme_stylebox_override("fill", fill_style)
	layout.add_child(_power_bar)


func _layout_panel() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var safe_area: Rect2 = UITheme.safe_area_rect(viewport_size)
	var center_shift: Vector2 = safe_area.get_center() - viewport_size * 0.5
	var panel_width: float = minf(PANEL_WIDTH, maxf(180.0, safe_area.size.x - 24.0))
	_panel.anchor_left = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = center_shift.x - panel_width * 0.5
	_panel.offset_right = center_shift.x + panel_width * 0.5
	_panel.offset_top = center_shift.y - TIMING_BAR_HEIGHT * 0.5 - 8.0 - PANEL_HEIGHT
	_panel.offset_bottom = _panel.offset_top + PANEL_HEIGHT


func _on_cast_power_updated(power: float, is_charging: bool) -> void:
	if not is_charging:
		_panel.visible = false
		return
	_power_bar.value = clampf(power, 0.0, 1.0) * 100.0
	_panel.visible = true
