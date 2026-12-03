# gdlint: disable=max-file-lines
extends Control

const SETTINGS_PANEL_ID: StringName = &"settings"
const CULTIVATION_PANEL_ID: StringName = &"tinh_that"
const INVENTORY_PANEL_ID: StringName = &"inventory"
const SHOP_PANEL_ID: StringName = &"shop"
const SKILLS_PANEL_ID: StringName = &"skills"
const SETTINGS_TITLE: String = "Cài đặt"
const CULTIVATION_TITLE: String = "Tĩnh Thất"
const PANEL_TITLES: Dictionary = {
	INVENTORY_PANEL_ID: "Túi đồ",
	SHOP_PANEL_ID: "Cửa hàng",
	SKILLS_PANEL_ID: "Kỹ năng",
}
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
var _panel_contents: Dictionary = {}
var _title_underline: ColorRect
var _panel_tween: Tween
var _toolbar: HBoxContainer
var _game_panels: GamePanels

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
	_build_panel_contents()
	_build_toolbar()
	EventBus.panel_requested.connect(_on_panel_requested)
	EventBus.interact_requested.connect(_on_interact_requested)
	get_viewport().size_changed.connect(_layout_panel)
	get_viewport().size_changed.connect(_layout_toolbar)
	_layout_panel()
	_layout_toolbar()

func _build_panel_contents() -> void:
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
	_game_panels = GamePanels.new()
	add_child(_game_panels)
	for panel_id: StringName in [INVENTORY_PANEL_ID, SHOP_PANEL_ID, SKILLS_PANEL_ID]:
		var content: Control = _game_panels.build_panel(panel_id)
		content.visible = false
		layout.add_child(content)
		_panel_contents[panel_id] = content

func _build_settings_content() -> Control:
	var content: VBoxContainer = VBoxContainer.new()
	if OS.is_debug_build():
		var debug_panel: DebugPanel = DebugPanel.new()
		debug_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		content.add_child(debug_panel)
	return content

func _build_toolbar() -> void:
	_toolbar = HBoxContainer.new()
	_toolbar.add_theme_constant_override("separation", 12)
	_toolbar.z_index = 2
	add_child(_toolbar)
	var wallet_label: Control = _game_panels.create_hud_wallet_label()
	wallet_label.custom_minimum_size = Vector2(190.0, 64.0)
	wallet_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	wallet_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toolbar.add_child(wallet_label)
	var settings_button: Button = UITheme.make_gold_accent_button("⚙")
	settings_button.custom_minimum_size = Vector2(64.0, 64.0)
	settings_button.pressed.connect(_on_toolbar_pressed.bind(SETTINGS_PANEL_ID))
	_toolbar.add_child(settings_button)
	var inventory_button: Button = UITheme.make_gold_accent_button("Túi")
	inventory_button.custom_minimum_size = Vector2(64.0, 64.0)
	inventory_button.pressed.connect(_on_toolbar_pressed.bind(INVENTORY_PANEL_ID))
	_toolbar.add_child(inventory_button)
	var skills_button: Button = UITheme.make_gold_accent_button("Kỹ")
	skills_button.custom_minimum_size = Vector2(64.0, 64.0)
	skills_button.pressed.connect(_on_toolbar_pressed.bind(SKILLS_PANEL_ID))
	_toolbar.add_child(skills_button)

func _layout_toolbar() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var safe_area: Rect2 = UITheme.safe_area_rect(viewport_size)
	var toolbar_size: Vector2 = _toolbar.get_combined_minimum_size()
	var right_offset: float = safe_area.position.x + safe_area.size.x - viewport_size.x - 12.0
	var top_offset: float = safe_area.position.y + 12.0
	_toolbar.anchor_left = 1.0
	_toolbar.anchor_top = 0.0
	_toolbar.anchor_right = 1.0
	_toolbar.anchor_bottom = 0.0
	_toolbar.offset_left = right_offset - toolbar_size.x
	_toolbar.offset_right = right_offset
	_toolbar.offset_top = top_offset
	_toolbar.offset_bottom = top_offset + toolbar_size.y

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

func _on_toolbar_pressed(panel_id: StringName) -> void:
	EventBus.panel_requested.emit(panel_id)

func _on_panel_requested(panel_id: StringName) -> void:
	if panel_id == SETTINGS_PANEL_ID:
		_show_content(SETTINGS_TITLE, _settings_content)
	elif panel_id == CULTIVATION_PANEL_ID:
		_show_content(CULTIVATION_TITLE, _cultivation_content)
	elif PANEL_TITLES.has(panel_id):
		_game_panels.refresh(panel_id)
		_show_content(str(PANEL_TITLES[panel_id]), _panel_contents[panel_id])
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
	for panel_content: Control in _panel_contents.values():
		panel_content.visible = panel_content == content
	_toolbar.visible = false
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
	_toolbar.visible = true
