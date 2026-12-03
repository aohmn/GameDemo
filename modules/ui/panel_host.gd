extends Control

const SETTINGS_PANEL_ID: StringName = &"settings"
const CULTIVATION_PANEL_ID: StringName = &"tinh_that"
const SETTINGS_TITLE: String = "Cài đặt"
const CULTIVATION_TITLE: String = "Tĩnh Thất"
const CLOSE_LABEL: String = "Đóng"
const UNKNOWN_PANEL_TEXT: String = "Sắp có"
const PANEL_SIZE: Vector2 = Vector2(460.0, 340.0)
const ANIMATION_SECONDS: float = 0.15
const CULTIVATION_PANEL_SCRIPT: Script = preload("res://modules/cultivation/ui/cultivation_panel.gd")

var _shade: ColorRect
var _panel: PanelContainer
var _title: Label
var _settings_content: Control
var _cultivation_content: Control
var _title_underline: ColorRect
var _panel_tween: Tween

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade = ColorRect.new()
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade.color = Color(0.0, 0.0, 0.0, 0.72)
	_shade.modulate.a = 0.0
	_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_shade.visible = false
	add_child(_shade)
	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.pivot_offset = PANEL_SIZE * 0.5
	add_child(_panel)
	var layout: VBoxContainer = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	_panel.add_child(layout)
	var header: VBoxContainer = VBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	layout.add_child(header)
	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.custom_minimum_size.y = 64.0
	header.add_child(title_row)
	_title = UITheme.make_header_label("")
	title_row.add_child(_title)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(spacer)
	var close_button: Button = UITheme.make_gold_accent_button(CLOSE_LABEL)
	close_button.custom_minimum_size = Vector2(96.0, 64.0)
	close_button.pressed.connect(close_panel)
	title_row.add_child(close_button)
	_title_underline = ColorRect.new()
	_title_underline.color = UITheme.GOLD_COLOR
	_title_underline.custom_minimum_size.y = 3.0
	header.add_child(_title_underline)
	_settings_content = _build_settings_content()
	layout.add_child(_settings_content)
	_cultivation_content = CULTIVATION_PANEL_SCRIPT.new()
	_cultivation_content.visible = false
	layout.add_child(_cultivation_content)
	EventBus.panel_requested.connect(_on_panel_requested)
	EventBus.interact_requested.connect(_on_interact_requested)
	get_viewport().size_changed.connect(_layout_panel)
	_layout_panel()

func _build_settings_content() -> Control:
	var content: VBoxContainer = VBoxContainer.new()
	if OS.is_debug_build():
		var debug_panel: DebugPanel = DebugPanel.new()
		debug_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		content.add_child(debug_panel)
	return content

func _layout_panel() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var safe_area: Rect2 = UITheme.safe_area_rect(viewport_size)
	var panel_size: Vector2 = Vector2(
		minf(PANEL_SIZE.x, maxf(280.0, safe_area.size.x - 24.0)),
		minf(PANEL_SIZE.y, maxf(240.0, safe_area.size.y - 24.0))
	)
	var center_shift: Vector2 = safe_area.get_center() - viewport_size * 0.5
	_panel.anchor_left = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = center_shift.x - panel_size.x * 0.5
	_panel.offset_right = center_shift.x + panel_size.x * 0.5
	_panel.offset_top = center_shift.y - panel_size.y * 0.5
	_panel.offset_bottom = center_shift.y + panel_size.y * 0.5
	_panel.pivot_offset = panel_size * 0.5

func _on_panel_requested(panel_id: StringName) -> void:
	if panel_id == SETTINGS_PANEL_ID:
		_show_content(SETTINGS_TITLE, _settings_content)
	elif panel_id == CULTIVATION_PANEL_ID:
		_show_content(CULTIVATION_TITLE, _cultivation_content)
	else:
		EventBus.toast_requested.emit(UNKNOWN_PANEL_TEXT)

func _on_interact_requested(interact_id: StringName) -> void:
	if interact_id == CULTIVATION_PANEL_ID:
		_on_panel_requested(CULTIVATION_PANEL_ID)

func _show_content(title: String, content: Control) -> void:
	if _panel_tween != null:
		_panel_tween.kill()
	_title.text = title
	_settings_content.visible = content == _settings_content
	_cultivation_content.visible = content == _cultivation_content
	_shade.visible = true
	_panel.visible = true
	_shade.modulate.a = 0.0
	_panel.modulate.a = 0.0
	_panel.scale = Vector2(0.94, 0.94)
	_panel_tween = create_tween()
	_panel_tween.set_parallel(true)
	_panel_tween.tween_property(_shade, "modulate:a", 1.0, ANIMATION_SECONDS)
	_panel_tween.tween_property(_panel, "modulate:a", 1.0, ANIMATION_SECONDS)
	_panel_tween.tween_property(_panel, "scale", Vector2.ONE, ANIMATION_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func close_panel() -> void:
	if not _panel.visible:
		return
	if _panel_tween != null:
		_panel_tween.kill()
	_panel_tween = create_tween()
	_panel_tween.set_parallel(true)
	_panel_tween.tween_property(_shade, "modulate:a", 0.0, ANIMATION_SECONDS)
	_panel_tween.tween_property(_panel, "modulate:a", 0.0, ANIMATION_SECONDS)
	_panel_tween.tween_property(_panel, "scale", Vector2(0.94, 0.94), ANIMATION_SECONDS)
	_panel_tween.chain().tween_callback(_hide_panel)

func _hide_panel() -> void:
	_panel.visible = false
	_shade.visible = false
	_panel.scale = Vector2.ONE
