extends Control

const SETTINGS_PANEL_ID: StringName = &"settings"
const SETTINGS_TITLE: String = "Cài đặt"
const CLOSE_LABEL: String = "Đóng"
const UNKNOWN_PANEL_TEXT: String = "Sắp có"
const PANEL_SIZE: Vector2 = Vector2(460.0, 340.0)

var _shade: ColorRect
var _panel: PanelContainer
var _title: Label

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
	_title.text = SETTINGS_TITLE
	header.add_child(_title)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var close_button: Button = Button.new()
	close_button.text = CLOSE_LABEL
	close_button.custom_minimum_size = Vector2(96.0, 64.0)
	close_button.pressed.connect(close_panel)
	header.add_child(close_button)
	if OS.is_debug_build():
		var debug_panel: DebugPanel = DebugPanel.new()
		debug_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		layout.add_child(debug_panel)
	EventBus.panel_requested.connect(_on_panel_requested)
	get_viewport().size_changed.connect(_layout_panel)
	_layout_panel()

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
	if panel_id != SETTINGS_PANEL_ID:
		EventBus.toast_requested.emit(UNKNOWN_PANEL_TEXT)
		return
	_shade.visible = true
	_panel.visible = true

func close_panel() -> void:
	_shade.visible = false
	_panel.visible = false
