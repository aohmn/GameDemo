extends Control

const PANEL_WIDTH: float = 340.0
const PANEL_HEIGHT: float = 184.0
const PANEL_BOTTOM_MARGIN: float = 16.0
const HOLD_BUTTON_TEXT: String = "GIỮ ĐỂ KÉO"
const PANEL_TITLE: String = "CÂU CÁ"

var _panel: PanelContainer
var _tension_bar: ProgressBar
var _skill_label: Label
var _hold_button: Button
var _fishing_service: FishingModule
var _is_reeling: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	EventBus.fishing_state_changed.connect(_on_fishing_state_changed)
	call_deferred("_connect_fishing_service")
	get_viewport().size_changed.connect(_layout_panel)
	_layout_panel()


func _connect_fishing_service() -> void:
	_fishing_service = Registry.service(&"fishing") as FishingModule
	if _fishing_service == null:
		return
	_fishing_service.reeling_tension_updated.connect(_on_reeling_tension_updated)
	_fishing_service.reeling_skill_warning_shown.connect(_on_skill_warning_shown)
	_fishing_service.reeling_skill_warning_cleared.connect(_on_skill_warning_cleared)


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	_panel.visible = false
	add_child(_panel)

	var layout: VBoxContainer = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)
	_panel.add_child(layout)

	var title: Label = UITheme.make_header_label(PANEL_TITLE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	layout.add_child(title)

	_tension_bar = ProgressBar.new()
	_tension_bar.custom_minimum_size = Vector2(0.0, 24.0)
	_tension_bar.min_value = 0.0
	_tension_bar.max_value = 100.0
	_tension_bar.show_percentage = false
	var track_style: StyleBoxFlat = StyleBoxFlat.new()
	track_style.bg_color = UITheme.INK_COLOR.darkened(0.08)
	track_style.border_color = UITheme.JADE_COLOR.darkened(0.25)
	track_style.set_border_width_all(1)
	track_style.set_corner_radius_all(8)
	var fill_style: StyleBoxFlat = StyleBoxFlat.new()
	fill_style.bg_color = UITheme.JADE_COLOR
	fill_style.border_color = UITheme.GOLD_COLOR
	fill_style.set_border_width_all(1)
	fill_style.set_corner_radius_all(7)
	_tension_bar.add_theme_stylebox_override("background", track_style)
	_tension_bar.add_theme_stylebox_override("fill", fill_style)
	layout.add_child(_tension_bar)

	_skill_label = Label.new()
	_skill_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skill_label.add_theme_color_override("font_color", UITheme.GOLD_COLOR)
	layout.add_child(_skill_label)

	_hold_button = Button.new()
	_hold_button.text = HOLD_BUTTON_TEXT
	_hold_button.custom_minimum_size = Vector2(260.0, 72.0)
	_hold_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_hold_button.disabled = true
	_hold_button.button_down.connect(_on_reel_pressed)
	_hold_button.button_up.connect(_on_reel_released)
	layout.add_child(_hold_button)


func _layout_panel() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var safe_area: Rect2 = UITheme.safe_area_rect(viewport_size)
	var center_shift: Vector2 = safe_area.get_center() - viewport_size * 0.5
	var panel_width: float = minf(PANEL_WIDTH, maxf(220.0, safe_area.size.x - 24.0))
	var panel_center_y: float = (
		safe_area.position.y + safe_area.size.y - PANEL_HEIGHT * 0.5 - PANEL_BOTTOM_MARGIN
	)
	var vertical_shift: float = panel_center_y - viewport_size.y * 0.5
	_panel.anchor_left = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = center_shift.x - panel_width * 0.5
	_panel.offset_right = center_shift.x + panel_width * 0.5
	_panel.offset_top = vertical_shift - PANEL_HEIGHT * 0.5
	_panel.offset_bottom = vertical_shift + PANEL_HEIGHT * 0.5


func _on_fishing_state_changed(state_name: StringName) -> void:
	_is_reeling = state_name == &"REELING"
	_panel.visible = _is_reeling
	_hold_button.disabled = not _is_reeling
	if not _is_reeling:
		_on_reel_released()
		_tension_bar.value = 0.0
		_skill_label.text = ""


func _on_reel_pressed() -> void:
	if _is_reeling and _fishing_service != null:
		_fishing_service.set_reel_held(true)


func _on_reel_released() -> void:
	if _fishing_service != null:
		_fishing_service.set_reel_held(false)


func _on_reeling_tension_updated(ratio: float) -> void:
	_tension_bar.value = clampf(ratio, 0.0, 1.0) * 100.0


func _on_skill_warning_shown(message: String) -> void:
	_skill_label.text = message


func _on_skill_warning_cleared() -> void:
	_skill_label.text = ""
