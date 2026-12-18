extends CanvasLayer
## UI module: displays state and emits player commands; it does not own gameplay state.

signal action_pressed
signal movement_input_changed(input_vector: Vector2)

const VIRTUAL_JOYSTICK_SCRIPT: Script = preload("res://module/ui/virtual_joystick.gd")
const SAFE_AREA_MARGIN := 16.0
const ACTION_EDGE_INSET := 8.0
const CHIP_MAX_SIZE := Vector2(420.0, 56.0)
const ACTION_SIZE := Vector2(220.0, 96.0)
const JOYSTICK_MAX_DIAMETER := 176.0
const HINT_HEIGHT := 56.0
const CATCH_MAX_WIDTH := 560.0
const CATCH_HEIGHT := 176.0

var _screen: Control
var _title_panel: PanelContainer
var _objective_panel: PanelContainer
var _status_panel: PanelContainer
var _catch_panel: PanelContainer
var _action_button: Button
var _joystick: Control
var _joystick_label: Label
var _objective_label: Label
var _status_label: Label
var _catch_title_label: Label
var _catch_detail_label: Label
var _near_spot := false
var _fishing_state := "idle"
var _status_message := "Dùng cần trái hoặc chạm lối đi để tới bến đò."


func _ready() -> void:
	_build_interface()
	get_viewport().size_changed.connect(_layout_interface)
	DisplayServer.orientation_changed.connect(_on_orientation_changed)
	_layout_interface()
	_refresh_action_button()


func set_near_fishing_spot(is_near: bool) -> void:
	_near_spot = is_near
	if is_near and _fishing_state == "idle":
		_status_message = "Bạn đã tới Bến Đò Cây Gạo."
	elif not is_near and _fishing_state == "idle":
		_status_message = "Dùng cần trái hoặc chạm lối đi để tới bến đò."
	_refresh_action_button()


func set_fishing_state(state: String, message: String) -> void:
	_fishing_state = state
	_status_message = message
	if _catch_panel != null and state != "caught":
		_catch_panel.visible = false
	_refresh_action_button()


func show_catch(catch_record: Dictionary) -> void:
	_status_message = "Bắt được %s · %s" % [catch_record.get("display_name", "một con cá"), catch_record.get("rarity", "")]
	_catch_title_label.text = "BẮT ĐƯỢC CÁ!"
	_catch_detail_label.text = "%s\nĐộ hiếm: %s" % [
		str(catch_record.get("display_name", "Một con cá")),
		str(catch_record.get("rarity", "Chưa rõ")),
	]
	_catch_panel.visible = true
	_layout_interface()
	_refresh_action_button()


func _build_interface() -> void:
	_screen = Control.new()
	_screen.name = "ScreenUI"
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_screen)

	_title_panel = _make_panel(Color(0.08, 0.19, 0.19, 0.91))
	_title_panel.name = "MapTitleChip"
	_screen.add_child(_title_panel)
	var title := _make_chip_label("MAP 1  ·  BẾN ĐÒ CÂY GẠO", 18, Color(0.98, 0.91, 0.72))
	_title_panel.add_child(title)

	_objective_panel = _make_panel(Color(0.08, 0.19, 0.19, 0.88))
	_objective_panel.name = "ObjectiveChip"
	_screen.add_child(_objective_panel)
	_objective_label = _make_chip_label("MỤC TIÊU  ·  Tới bến đò để câu con cá đầu tiên", 16, Color(0.94, 0.87, 0.67))
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective_panel.add_child(_objective_label)

	_status_panel = _make_panel(Color(0.08, 0.19, 0.19, 0.91), 8.0)
	_status_panel.name = "HintChip"
	_screen.add_child(_status_panel)
	_status_label = _make_chip_label(_status_message, 15, Color(0.98, 0.91, 0.72))
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_panel.add_child(_status_label)

	_action_button = Button.new()
	_action_button.name = "FishingAction"
	_action_button.add_theme_font_size_override("font_size", 21)
	_action_button.add_theme_color_override("font_color", Color(0.99, 0.94, 0.81))
	_action_button.add_theme_color_override("font_hover_color", Color.WHITE)
	_action_button.add_theme_stylebox_override("normal", _button_style(Color(0.46, 0.23, 0.16)))
	_action_button.add_theme_stylebox_override("hover", _button_style(Color(0.57, 0.29, 0.19)))
	_action_button.add_theme_stylebox_override("pressed", _button_style(Color(0.30, 0.18, 0.14)))
	_action_button.add_theme_stylebox_override("disabled", _button_style(Color(0.28, 0.32, 0.28)))
	_action_button.focus_mode = Control.FOCUS_NONE
	_action_button.custom_minimum_size = Vector2(176.0, 80.0)
	_action_button.pressed.connect(func() -> void: action_pressed.emit())
	_screen.add_child(_action_button)

	_joystick = VIRTUAL_JOYSTICK_SCRIPT.new() as Control
	_joystick.name = "MoveJoystick"
	_joystick.connect("vector_changed", _on_joystick_vector_changed)
	_screen.add_child(_joystick)
	_joystick_label = _make_chip_label("DI CHUYỂN", 13, Color(0.98, 0.91, 0.72))
	_joystick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_joystick_label.add_theme_color_override("font_shadow_color", Color(0.04, 0.10, 0.10, 0.85))
	_joystick_label.add_theme_constant_override("shadow_offset_x", 1)
	_joystick_label.add_theme_constant_override("shadow_offset_y", 1)
	_screen.add_child(_joystick_label)

	_catch_panel = _make_panel(Color(0.08, 0.19, 0.19, 0.96), 18.0)
	_catch_panel.name = "CatchPopup"
	_catch_panel.visible = false
	_screen.add_child(_catch_panel)
	var catch_content := VBoxContainer.new()
	catch_content.add_theme_constant_override("separation", 8)
	_catch_panel.add_child(catch_content)
	_catch_title_label = _make_chip_label("BẮT ĐƯỢC CÁ!", 22, Color(1.0, 0.92, 0.72))
	_catch_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	catch_content.add_child(_catch_title_label)
	_catch_detail_label = _make_chip_label("", 18, Color(0.94, 0.87, 0.67))
	_catch_detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_catch_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	catch_content.add_child(_catch_detail_label)


func _on_orientation_changed(_orientation: int) -> void:
	_layout_interface()


func _layout_interface() -> void:
	if _screen == null:
		return
	var viewport_rect := get_viewport().get_visible_rect()
	_screen.position = viewport_rect.position
	_screen.size = viewport_rect.size

	var safe_rect := _get_safe_viewport_rect(viewport_rect)
	var content_rect := safe_rect.grow(-SAFE_AREA_MARGIN).intersection(viewport_rect)
	if content_rect.size.x <= 0.0 or content_rect.size.y <= 0.0:
		content_rect = safe_rect

	var chip_size := Vector2(minf(CHIP_MAX_SIZE.x, content_rect.size.x), CHIP_MAX_SIZE.y)
	_title_panel.position = content_rect.position
	_title_panel.size = chip_size
	_objective_panel.position = content_rect.position + Vector2(0.0, chip_size.y + 8.0)
	_objective_panel.size = chip_size

	var action_width := minf(content_rect.size.x, maxf(176.0, minf(ACTION_SIZE.x, content_rect.size.x * 0.42)))
	var action_size := Vector2(action_width, minf(ACTION_SIZE.y, content_rect.size.y))
	_action_button.position = content_rect.end - action_size - Vector2(ACTION_EDGE_INSET, ACTION_EDGE_INSET)
	_action_button.size = action_size

	var hint_width := minf(CHIP_MAX_SIZE.x, content_rect.size.x)
	_status_panel.position = content_rect.position + Vector2(0.0, chip_size.y * 2.0 + 16.0)
	_status_panel.size = Vector2(hint_width, HINT_HEIGHT)
	var hint_rect := Rect2(_status_panel.position, _status_panel.size)

	var joystick_width_room := maxf(72.0, content_rect.size.x - action_size.x - ACTION_EDGE_INSET * 2.0 - 16.0)
	var joystick_label_space := content_rect.end.y - hint_rect.end.y - 12.0 - ACTION_EDGE_INSET
	var show_joystick_label := joystick_label_space >= 126.0
	if show_joystick_label:
		joystick_label_space -= 22.0
	var joystick_diameter := minf(JOYSTICK_MAX_DIAMETER, minf(joystick_width_room, joystick_label_space))
	joystick_diameter = maxf(joystick_diameter, minf(104.0, minf(joystick_width_room, content_rect.size.y)))
	_joystick.size = Vector2.ONE * joystick_diameter
	_joystick.position = content_rect.position + Vector2(ACTION_EDGE_INSET, content_rect.size.y - joystick_diameter - ACTION_EDGE_INSET)
	_joystick_label.position = Vector2(_joystick.position.x, _joystick.position.y - 22.0)
	_joystick_label.size = Vector2(joystick_diameter, 20.0)
	var joystick_label_rect := Rect2(_joystick_label.position, _joystick_label.size)
	var joystick_rect_for_hint := Rect2(_joystick.position, _joystick.size)
	var button_rect_for_hint := Rect2(_action_button.position, _action_button.size)
	_joystick_label.visible = show_joystick_label and not hint_rect.intersects(joystick_label_rect)
	_status_panel.visible = not hint_rect.intersects(button_rect_for_hint) and not hint_rect.intersects(joystick_rect_for_hint)

	var catch_size := Vector2(minf(CATCH_MAX_WIDTH, content_rect.size.x), minf(CATCH_HEIGHT, content_rect.size.y))
	var catch_rect := Rect2(content_rect.get_center() - catch_size * 0.5, catch_size)
	var action_rect := Rect2(_action_button.position, _action_button.size)
	var joystick_rect := Rect2(_joystick.position, _joystick.size)
	if catch_rect.intersects(action_rect) or catch_rect.intersects(joystick_rect):
		catch_rect.position.y = minf(action_rect.position.y, joystick_rect.position.y) - catch_rect.size.y - 16.0
	catch_rect.position.x = clampf(catch_rect.position.x, content_rect.position.x, content_rect.end.x - catch_size.x)
	catch_rect.position.y = clampf(catch_rect.position.y, content_rect.position.y, content_rect.end.y - catch_size.y)
	_catch_panel.position = catch_rect.position
	_catch_panel.size = catch_rect.size


func _on_joystick_vector_changed(input_vector: Vector2) -> void:
	movement_input_changed.emit(input_vector)


func _get_safe_viewport_rect(viewport_rect: Rect2) -> Rect2:
	var window_size_px := DisplayServer.window_get_size()
	if window_size_px.x <= 0 or window_size_px.y <= 0:
		return viewport_rect
	var window_rect := Rect2i(DisplayServer.window_get_position(), window_size_px)
	var safe_screen_rect := DisplayServer.get_display_safe_area()
	var safe_window_rect := safe_screen_rect.intersection(window_rect)
	if safe_window_rect.size.x <= 0 or safe_window_rect.size.y <= 0:
		return viewport_rect

	var viewport_scale := viewport_rect.size / Vector2(window_size_px)
	var safe_position := viewport_rect.position + Vector2(safe_window_rect.position - window_rect.position) * viewport_scale
	var safe_size := Vector2(safe_window_rect.size) * viewport_scale
	var safe_viewport_rect := Rect2(safe_position, safe_size).intersection(viewport_rect)
	if safe_viewport_rect.size.x <= 0.0 or safe_viewport_rect.size.y <= 0.0:
		return viewport_rect
	return safe_viewport_rect


func _refresh_action_button() -> void:
	if _action_button == null:
		return
	_status_label.text = _status_message
	match _fishing_state:
		"waiting":
			_action_button.text = "ĐANG CHỜ PHÀO"
			_action_button.disabled = true
		"bite":
			_action_button.text = "KÉO CẦN!"
			_action_button.disabled = false
		"caught":
			_action_button.text = "CÂU TIẾP"
			_action_button.disabled = false
		"missed":
			_action_button.text = "THỬ LẠI"
			_action_button.disabled = false
		_:
			_action_button.text = "QUĂNG CẦN" if _near_spot else "ĐI TỚI BẾN"
			_action_button.disabled = false


func _make_panel(background: Color, content_margin: float = 10.0) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = Color(0.78, 0.65, 0.39)
	style.set_border_width_all(2)
	style.set_content_margin_all(content_margin)
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _make_chip_label(label_text: String, font_size: int, font_color: Color) -> Label:
	var label := Label.new()
	label.text = label_text
	label.add_theme_color_override("font_color", font_color)
	label.add_theme_font_size_override("font_size", font_size)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _button_style(background: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = Color(0.88, 0.72, 0.43)
	style.set_border_width_all(3)
	style.set_corner_radius_all(16)
	style.set_content_margin_all(10.0)
	return style
