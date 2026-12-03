extends Control

const SETTINGS_PANEL_ID: StringName = &"settings"
const CULTIVATION_PANEL_ID: StringName = &"tinh_that"
const SETTINGS_TITLE: String = "Cài đặt"
const CULTIVATION_TITLE: String = "Tĩnh Thất"
const CLOSE_LABEL: String = "Đóng"
const UNKNOWN_PANEL_TEXT: String = "Sắp có"
const PANEL_SIZE: Vector2 = Vector2(460.0, 340.0)
const CULTIVATION_PANEL_SCRIPT: Script = preload("res://modules/cultivation/ui/cultivation_panel.gd")

var _shade: ColorRect
var _panel: PanelContainer
var _title: Label
var _settings_content: Control
var _cultivation_content: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade = ColorRect.new()
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade.color = Color(0.0, 0.0, 0.0, 0.68)
	_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_shade.visible = false
	add_child(_shade)
	_panel = PanelContainer.new()
	_panel.visible = false
	add_child(_panel)
	var layout: VBoxContainer = VBoxContainer.new()
	_panel.add_child(layout)
	var header: HBoxContainer = HBoxContainer.new()
	layout.add_child(header)
	_title = Label.new()
	header.add_child(_title)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var close_button: Button = Button.new()
	close_button.text = CLOSE_LABEL
	close_button.custom_minimum_size = Vector2(96.0, 64.0)
	close_button.pressed.connect(close_panel)
	header.add_child(close_button)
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
	var center_shift: Vector2 = safe_area.get_center() - viewport_size * 0.5
	_panel.anchor_left = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = center_shift.x - PANEL_SIZE.x * 0.5
	_panel.offset_right = center_shift.x + PANEL_SIZE.x * 0.5
	_panel.offset_top = center_shift.y - PANEL_SIZE.y * 0.5
	_panel.offset_bottom = center_shift.y + PANEL_SIZE.y * 0.5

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
	_title.text = title
	_settings_content.visible = content == _settings_content
	_cultivation_content.visible = content == _cultivation_content
	_shade.visible = true
	_panel.visible = true

func close_panel() -> void:
	_shade.visible = false
	_panel.visible = false
