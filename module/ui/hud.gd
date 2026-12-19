extends CanvasLayer
## UI module: presents game state and emits player commands; it does not own gameplay state.

signal action_pressed
signal movement_input_changed(input_vector: Vector2)
signal shop_requested

const VIRTUAL_JOYSTICK_SCRIPT: Script = preload("res://module/ui/virtual_joystick.gd")
const FISH_ICON_SCRIPT: Script = preload("res://module/ui/fish_icon.gd")
const HUB_ICON_TEXTURE: Texture2D = preload("res://module/ui/assets/hub_icons.png")
const SAFE_AREA_MARGIN := 16.0
const ACTION_EDGE_INSET := 8.0
const ACTION_SIZE := Vector2(220.0, 92.0)
const HUB_BUTTON_SIZE := Vector2(136.0, 60.0)
const JOYSTICK_MAX_DIAMETER := 176.0
const CATCH_MAX_SIZE := Vector2(500.0, 190.0)
const HUB_MAX_SIZE := Vector2(780.0, 480.0)
const HUB_TABS := [
	{"id": "fish_book", "label": "SỔ CÁ", "icon": 1},
	{"id": "bag", "label": "TÚI ĐỒ", "icon": 2},
	{"id": "map", "label": "BẢN ĐỒ", "icon": 0},
	{"id": "quest", "label": "NHIỆM VỤ", "icon": 3},
]

var _screen: Control
var _title_panel: PanelContainer
var _objective_panel: PanelContainer
var _status_panel: PanelContainer
var _catch_panel: PanelContainer
var _hub_overlay: Control
var _hub_panel: PanelContainer
var _hub_body_panel: PanelContainer
var _hub_content_stack: VBoxContainer
var _hub_open_button: Button
var _hub_close_button: Button
var _hub_shop_button: Button
var _hub_tab_buttons: Array[Button] = []
var _action_button: Button
var _joystick: Control
var _joystick_label: Label
var _objective_label: Label
var _status_label: Label
var _catch_title_label: Label
var _catch_detail_label: Label
var _catch_image: TextureRect
var _near_spot := false
var _fishing_state := "idle"
var _hub_is_open := false
var _hub_selected_tab := "fish_book"
var _status_message := "Dùng cần trái hoặc chạm lối đi để tới bến đò."
var _map_name := "Bến Đò Cây Gạo"
var _map_region := "Làng quê đồng bằng Bắc Bộ"
var _spot_name := "Bến Đò Cây Gạo"
var _fish_catalog: Array = []
var _last_catch: Dictionary = {}


func _ready() -> void:
	_build_interface()
	get_viewport().size_changed.connect(_layout_interface)
	DisplayServer.orientation_changed.connect(_on_orientation_changed)
	_layout_interface()
	_refresh_context_labels()
	_refresh_action_button()


func set_hub_context(map_info: Dictionary, fishing_spot: Dictionary, fish_catalog: Array) -> void:
	_map_name = str(map_info.get("display_name", _map_name))
	_map_region = str(map_info.get("region", _map_region))
	_spot_name = str(fishing_spot.get("display_name", _map_name))
	_fish_catalog = fish_catalog.duplicate(true)
	_refresh_context_labels()
	if _hub_is_open:
		_show_hub_tab(_hub_selected_tab)


func set_near_fishing_spot(is_near: bool) -> void:
	_near_spot = is_near
	if is_near and _fishing_state == "idle":
		_status_message = "Bạn đã tới %s." % _spot_name
	elif not is_near and _fishing_state == "idle":
		_status_message = "Dùng cần trái hoặc chạm lối đi để tới bến đò."
	_refresh_context_labels()
	_refresh_action_button()
	if _hub_is_open:
		_show_hub_tab(_hub_selected_tab)


func set_fishing_state(state: String, message: String) -> void:
	_fishing_state = state
	_status_message = message
	if _catch_panel != null and state != "caught":
		_catch_panel.visible = false
	_refresh_context_labels()
	_refresh_action_button()
	if _hub_is_open:
		_show_hub_tab(_hub_selected_tab)


func show_catch(catch_record: Dictionary) -> void:
	_last_catch = catch_record.duplicate(true)
	_status_message = "Bắt được %s · %s" % [
		str(catch_record.get("display_name", "một con cá")),
		str(catch_record.get("rarity", "")),
	]
	_catch_title_label.text = "BẮT ĐƯỢC CÁ!"
	_catch_detail_label.text = "%s\nĐộ hiếm: %s" % [
		str(catch_record.get("display_name", "Một con cá")),
		str(catch_record.get("rarity", "Chưa rõ")),
	]
	var fish_texture: Texture2D = FISH_ICON_SCRIPT.get_texture(catch_record)
	if fish_texture != null:
		_catch_image.texture = fish_texture
		_catch_image.modulate = FISH_ICON_SCRIPT.get_skin_tint(catch_record)
	else:
		_catch_image.texture = _make_icon_texture(5)
		_catch_image.modulate = Color.WHITE
	_catch_panel.visible = not _hub_is_open
	_refresh_context_labels()
	_layout_interface()
	_refresh_action_button()
	if _hub_is_open:
		_show_hub_tab(_hub_selected_tab)


func _build_interface() -> void:
	_screen = Control.new()
	_screen.name = "ScreenUI"
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_screen)

	_title_panel = _make_panel(Color(0.07, 0.18, 0.18, 0.94), 10.0)
	_title_panel.name = "MapTitleChip"
	_screen.add_child(_title_panel)
	var title_content := VBoxContainer.new()
	title_content.add_theme_constant_override("separation", 0)
	_title_panel.add_child(title_content)
	var map_badge := _make_chip_label("ĐỊA ĐIỂM 01", 12, Color(0.83, 0.75, 0.52))
	title_content.add_child(map_badge)
	var map_title := _make_chip_label(_map_name.to_upper(), 19, Color(0.98, 0.91, 0.72))
	title_content.add_child(map_title)

	_objective_panel = _make_panel(Color(0.07, 0.18, 0.18, 0.91), 9.0)
	_objective_panel.name = "ObjectiveChip"
	_screen.add_child(_objective_panel)
	_objective_label = _make_chip_label("", 15, Color(0.94, 0.87, 0.67))
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective_panel.add_child(_objective_label)

	_status_panel = _make_panel(Color(0.07, 0.18, 0.18, 0.92), 8.0)
	_status_panel.name = "HintChip"
	_screen.add_child(_status_panel)
	_status_label = _make_chip_label(_status_message, 14, Color(0.98, 0.91, 0.72))
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_panel.add_child(_status_label)

	_action_button = Button.new()
	_action_button.name = "FishingAction"
	_action_button.add_theme_font_size_override("font_size", 20)
	_action_button.add_theme_color_override("font_color", Color(0.99, 0.94, 0.81))
	_action_button.add_theme_color_override("font_hover_color", Color.WHITE)
	_action_button.add_theme_stylebox_override("normal", _button_style(Color(0.46, 0.23, 0.16)))
	_action_button.add_theme_stylebox_override("hover", _button_style(Color(0.57, 0.29, 0.19)))
	_action_button.add_theme_stylebox_override("pressed", _button_style(Color(0.30, 0.18, 0.14)))
	_action_button.add_theme_stylebox_override("disabled", _button_style(Color(0.28, 0.32, 0.28)))
	_action_button.focus_mode = Control.FOCUS_NONE
	_action_button.custom_minimum_size = Vector2(176.0, 76.0)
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

	_build_catch_panel()
	_build_hub_button()
	_build_hub_panel()


func _build_catch_panel() -> void:
	_catch_panel = _make_panel(Color(0.07, 0.18, 0.18, 0.97), 16.0)
	_catch_panel.name = "CatchPopup"
	_catch_panel.visible = false
	_screen.add_child(_catch_panel)

	var catch_row := HBoxContainer.new()
	catch_row.add_theme_constant_override("separation", 14)
	_catch_panel.add_child(catch_row)
	_catch_image = TextureRect.new()
	_catch_image.name = "CaughtFishIcon"
	_catch_image.custom_minimum_size = Vector2(72.0, 72.0)
	_catch_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_catch_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_catch_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	catch_row.add_child(_catch_image)

	var catch_copy := VBoxContainer.new()
	catch_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	catch_copy.size_flags_vertical = Control.SIZE_EXPAND_FILL
	catch_copy.add_theme_constant_override("separation", 4)
	catch_row.add_child(catch_copy)
	_catch_title_label = _make_chip_label("BẮT ĐƯỢC CÁ!", 22, Color(1.0, 0.92, 0.72))
	catch_copy.add_child(_catch_title_label)
	_catch_detail_label = _make_chip_label("", 17, Color(0.94, 0.87, 0.67))
	_catch_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	catch_copy.add_child(_catch_detail_label)

	var close_button := Button.new()
	close_button.text = "ĐÓNG"
	close_button.custom_minimum_size = Vector2(76.0, 52.0)
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.add_theme_font_size_override("font_size", 14)
	close_button.add_theme_color_override("font_color", Color(0.98, 0.91, 0.72))
	close_button.add_theme_stylebox_override("normal", _button_style(Color(0.16, 0.35, 0.31)))
	close_button.add_theme_stylebox_override("hover", _button_style(Color(0.20, 0.43, 0.37)))
	close_button.add_theme_stylebox_override("pressed", _button_style(Color(0.11, 0.27, 0.25)))
	close_button.pressed.connect(_dismiss_catch_popup)
	catch_row.add_child(close_button)


func _build_hub_button() -> void:
	_hub_open_button = Button.new()
	_hub_open_button.name = "OpenVillageHub"
	_hub_open_button.text = "SỔ TAY"
	_hub_open_button.icon = _make_icon_texture(4)
	_hub_open_button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_hub_open_button.expand_icon = true
	_hub_open_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hub_open_button.custom_minimum_size = HUB_BUTTON_SIZE
	_hub_open_button.focus_mode = Control.FOCUS_NONE
	_hub_open_button.add_theme_font_size_override("font_size", 15)
	_hub_open_button.add_theme_color_override("font_color", Color(0.98, 0.91, 0.72))
	_hub_open_button.add_theme_stylebox_override("normal", _button_style(Color(0.12, 0.31, 0.28)))
	_hub_open_button.add_theme_stylebox_override("hover", _button_style(Color(0.17, 0.40, 0.35)))
	_hub_open_button.add_theme_stylebox_override("pressed", _button_style(Color(0.08, 0.24, 0.22)))
	_hub_open_button.add_theme_stylebox_override("disabled", _button_style(Color(0.24, 0.30, 0.27)))
	_hub_open_button.pressed.connect(_open_hub)
	_screen.add_child(_hub_open_button)


func _build_hub_panel() -> void:
	_hub_overlay = Control.new()
	_hub_overlay.name = "VillageHubOverlay"
	_hub_overlay.visible = false
	_hub_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_screen.add_child(_hub_overlay)

	var dimmer := ColorRect.new()
	dimmer.color = Color(0.02, 0.09, 0.09, 0.78)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hub_overlay.add_child(dimmer)

	_hub_panel = _make_panel(Color(0.92, 0.86, 0.70), 14.0)
	_hub_panel.name = "VillageHubPanel"
	var hub_column := VBoxContainer.new()
	hub_column.add_theme_constant_override("separation", 8)
	_hub_panel.add_child(hub_column)
	_hub_overlay.add_child(_hub_panel)

	var hub_header := HBoxContainer.new()
	hub_header.add_theme_constant_override("separation", 10)
	hub_column.add_child(hub_header)
	var hub_heading := VBoxContainer.new()
	hub_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hub_heading.add_theme_constant_override("separation", 1)
	hub_header.add_child(hub_heading)
	var heading_label := _make_chip_label("SỔ TAY LÀNG QUÊ", 21, Color(0.12, 0.28, 0.24))
	hub_heading.add_child(heading_label)
	var subheading_label := _make_chip_label("Thông tin chuyến câu ở %s" % _map_name, 14, Color(0.31, 0.36, 0.29))
	hub_heading.add_child(subheading_label)
	_hub_close_button = Button.new()
	_hub_close_button.name = "CloseVillageHub"
	_hub_close_button.text = "ĐÓNG"
	_hub_close_button.custom_minimum_size = Vector2(76.0, 52.0)
	_hub_close_button.focus_mode = Control.FOCUS_NONE
	_hub_close_button.add_theme_font_size_override("font_size", 14)
	_hub_close_button.add_theme_color_override("font_color", Color(0.98, 0.91, 0.72))
	_hub_close_button.add_theme_stylebox_override("normal", _button_style(Color(0.16, 0.35, 0.31)))
	_hub_close_button.add_theme_stylebox_override("hover", _button_style(Color(0.20, 0.43, 0.37)))
	_hub_close_button.add_theme_stylebox_override("pressed", _button_style(Color(0.11, 0.27, 0.25)))
	_hub_close_button.pressed.connect(_close_hub)
	hub_header.add_child(_hub_close_button)

	_hub_shop_button = Button.new()
	_hub_shop_button.name = "OpenShop"
	_hub_shop_button.text = "CỬA HÀNG"
	_hub_shop_button.custom_minimum_size = Vector2(112.0, 52.0)
	_hub_shop_button.focus_mode = Control.FOCUS_NONE
	_hub_shop_button.add_theme_font_size_override("font_size", 14)
	_hub_shop_button.add_theme_color_override("font_color", Color(0.98, 0.91, 0.72))
	_hub_shop_button.add_theme_stylebox_override("normal", _button_style(Color(0.46, 0.23, 0.16)))
	_hub_shop_button.add_theme_stylebox_override("hover", _button_style(Color(0.57, 0.29, 0.19)))
	_hub_shop_button.add_theme_stylebox_override("pressed", _button_style(Color(0.30, 0.18, 0.14)))
	_hub_shop_button.pressed.connect(_on_shop_button_pressed)
	hub_header.add_child(_hub_shop_button)

	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 7)
	hub_column.add_child(tab_row)
	for tab_value in HUB_TABS:
		var tab: Dictionary = tab_value
		var tab_button := Button.new()
		tab_button.name = "HubTab_%s" % str(tab["id"])
		tab_button.text = str(tab["label"])
		tab_button.icon = _make_icon_texture(int(tab["icon"]))
		tab_button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		tab_button.expand_icon = true
		tab_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tab_button.custom_minimum_size = Vector2(112.0, 56.0)
		tab_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab_button.focus_mode = Control.FOCUS_NONE
		tab_button.toggle_mode = true
		tab_button.add_theme_font_size_override("font_size", 14)
		tab_button.pressed.connect(_select_hub_tab.bind(str(tab["id"])))
		tab_row.add_child(tab_button)
		_hub_tab_buttons.append(tab_button)

	_hub_body_panel = _make_panel(Color(0.97, 0.93, 0.82), 10.0)
	_hub_body_panel.name = "VillageHubContent"
	_hub_body_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hub_body_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hub_column.add_child(_hub_body_panel)
	var hub_scroll := ScrollContainer.new()
	hub_scroll.name = "HubScroll"
	hub_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hub_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hub_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hub_body_panel.add_child(hub_scroll)
	_hub_content_stack = VBoxContainer.new()
	_hub_content_stack.name = "HubContentStack"
	_hub_content_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hub_scroll.add_child(_hub_content_stack)
	_show_hub_tab(_hub_selected_tab)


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
	content_rect.position -= _screen.position

	var header_width := minf(400.0, content_rect.size.x * 0.46)
	header_width = maxf(minf(260.0, content_rect.size.x), header_width)
	_title_panel.position = content_rect.position
	_title_panel.size = Vector2(header_width, 64.0)
	_objective_panel.position = content_rect.position + Vector2(0.0, 72.0)
	_objective_panel.size = Vector2(header_width, 56.0)

	var hint_width := minf(header_width, content_rect.size.x)
	_status_panel.position = content_rect.position + Vector2(0.0, 136.0)
	_status_panel.size = Vector2(hint_width, 52.0)

	var action_width := minf(ACTION_SIZE.x, maxf(164.0, content_rect.size.x * 0.29))
	var action_height := minf(ACTION_SIZE.y, maxf(74.0, content_rect.size.y * 0.25))
	var action_size := Vector2(action_width, action_height)
	_action_button.position = content_rect.end - action_size - Vector2(ACTION_EDGE_INSET, ACTION_EDGE_INSET)
	_action_button.size = action_size

	var hub_button_width := minf(HUB_BUTTON_SIZE.x, maxf(108.0, content_rect.size.x * 0.22))
	var hub_button_size := Vector2(hub_button_width, minf(HUB_BUTTON_SIZE.y, content_rect.size.y * 0.22))
	_hub_open_button.position = Vector2(content_rect.end.x - hub_button_size.x, content_rect.position.y + 4.0)
	_hub_open_button.size = hub_button_size

	var joystick_width_room := maxf(72.0, content_rect.size.x - action_size.x - ACTION_EDGE_INSET * 2.0 - 20.0)
	var joystick_height_room := content_rect.size.y - 214.0
	var joystick_diameter := minf(JOYSTICK_MAX_DIAMETER, minf(joystick_width_room, joystick_height_room))
	joystick_diameter = maxf(104.0, joystick_diameter)
	joystick_diameter = minf(joystick_diameter, minf(content_rect.size.x * 0.38, content_rect.size.y * 0.62))
	_joystick.size = Vector2.ONE * joystick_diameter
	_joystick.position = content_rect.position + Vector2(ACTION_EDGE_INSET, content_rect.size.y - joystick_diameter - ACTION_EDGE_INSET)
	_joystick_label.position = Vector2(_joystick.position.x, _joystick.position.y - 22.0)
	_joystick_label.size = Vector2(joystick_diameter, 20.0)

	var hint_rect := Rect2(_status_panel.position, _status_panel.size)
	var joystick_label_rect := Rect2(_joystick_label.position, _joystick_label.size)
	var joystick_rect := Rect2(_joystick.position, _joystick.size)
	var action_rect := Rect2(_action_button.position, _action_button.size)
	_hub_open_button.visible = not _hub_is_open
	_action_button.visible = not _hub_is_open
	_joystick.visible = not _hub_is_open
	_joystick_label.visible = not _hub_is_open and not hint_rect.intersects(joystick_label_rect)
	_status_panel.visible = not _hub_is_open and not hint_rect.intersects(action_rect) and not hint_rect.intersects(joystick_rect)

	var catch_size := Vector2(minf(CATCH_MAX_SIZE.x, content_rect.size.x), minf(CATCH_MAX_SIZE.y, content_rect.size.y))
	var catch_rect := Rect2(content_rect.get_center() - catch_size * 0.5, catch_size)
	if catch_rect.intersects(action_rect) or catch_rect.intersects(joystick_rect):
		catch_rect.position.y = minf(action_rect.position.y, joystick_rect.position.y) - catch_rect.size.y - 12.0
	catch_rect.position.x = clampf(catch_rect.position.x, content_rect.position.x, content_rect.end.x - catch_size.x)
	catch_rect.position.y = clampf(catch_rect.position.y, content_rect.position.y, content_rect.end.y - catch_size.y)
	_catch_panel.position = catch_rect.position
	_catch_panel.size = catch_rect.size

	_hub_overlay.position = Vector2.ZERO
	_hub_overlay.size = _screen.size
	var hub_available := content_rect.size - Vector2(20.0, 20.0)
	var hub_size := Vector2(minf(HUB_MAX_SIZE.x, hub_available.x), minf(HUB_MAX_SIZE.y, hub_available.y))
	hub_size.x = maxf(minf(280.0, hub_available.x), hub_size.x)
	hub_size.y = maxf(minf(230.0, hub_available.y), hub_size.y)
	_hub_panel.size = hub_size
	_hub_panel.position = content_rect.position + (content_rect.size - hub_size) * 0.5


func _on_joystick_vector_changed(input_vector: Vector2) -> void:
	movement_input_changed.emit(input_vector)


func _open_hub() -> void:
	if _fishing_state == "waiting" or _fishing_state == "bite":
		return
	_hub_is_open = true
	_hub_overlay.visible = true
	movement_input_changed.emit(Vector2.ZERO)
	_show_hub_tab(_hub_selected_tab)
	_layout_interface()


func _close_hub() -> void:
	_hub_is_open = false
	_hub_overlay.visible = false
	_layout_interface()


func _on_shop_button_pressed() -> void:
	_close_hub()
	shop_requested.emit()


func _select_hub_tab(tab_id: String) -> void:
	_hub_selected_tab = tab_id
	_refresh_hub_tab_buttons()
	_show_hub_tab(tab_id)


func _refresh_hub_tab_buttons() -> void:
	for index in range(_hub_tab_buttons.size()):
		var button := _hub_tab_buttons[index]
		var tab: Dictionary = HUB_TABS[index]
		var selected := str(tab["id"]) == _hub_selected_tab
		button.button_pressed = selected
		button.add_theme_stylebox_override("normal", _button_style(Color(0.17, 0.38, 0.33) if selected else Color(0.82, 0.73, 0.53)))
		button.add_theme_stylebox_override("pressed", _button_style(Color(0.17, 0.38, 0.33)))
		button.add_theme_stylebox_override("hover", _button_style(Color(0.23, 0.44, 0.37) if selected else Color(0.88, 0.79, 0.59)))
		button.add_theme_color_override("font_color", Color(0.98, 0.91, 0.72) if selected else Color(0.16, 0.28, 0.24))


func _show_hub_tab(tab_id: String) -> void:
	if _hub_content_stack == null:
		return
	for child in _hub_content_stack.get_children():
		_hub_content_stack.remove_child(child)
		child.queue_free()
	_refresh_hub_tab_buttons()
	match tab_id:
		"fish_book":
			_build_fish_book_tab()
		"bag":
			_build_bag_tab()
		"map":
			_build_map_tab()
		"quest":
			_build_quest_tab()


func _build_fish_book_tab() -> void:
	_add_hub_heading("CÁ Ở ĐIỂM CÂU NÀY", "Các loài có thể gặp tại %s." % _spot_name)
	if _fish_catalog.is_empty():
		_add_hub_row("Chưa có dữ liệu loài cá tại điểm này.", "", 5)
		return
	for fish_value in _fish_catalog:
		var fish: Dictionary = fish_value
		var fish_texture: Texture2D = FISH_ICON_SCRIPT.get_texture(fish)
		if fish_texture != null:
			_add_hub_row(str(fish.get("display_name", "Loài cá")), str(fish.get("rarity", "Chưa rõ")), -1, fish_texture, FISH_ICON_SCRIPT.get_skin_tint(fish), 40.0)
		else:
			_add_hub_row(str(fish.get("display_name", "Loài cá")), str(fish.get("rarity", "Chưa rõ")), 5)
	_add_hub_note("Danh sách này cho biết cá trong vùng; kết quả từng lần câu sẽ hiện ngay trên màn hình.")


func _build_bag_tab() -> void:
	_add_hub_heading("TÚI ĐỒ", "Hành trang sẽ hiện tại đây khi bạn nhận được vật phẩm.")
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 8)
	_hub_content_stack.add_child(slots)
	for slot_name in ["Cần câu", "Mồi câu", "Vật phẩm"]:
		var slot := _make_panel(Color(0.90, 0.84, 0.68), 9.0)
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot.custom_minimum_size = Vector2(0.0, 78.0)
		slots.add_child(slot)
		var slot_copy := VBoxContainer.new()
		slot_copy.add_theme_constant_override("separation", 3)
		slot.add_child(slot_copy)
		var slot_title := _make_chip_label(slot_name.to_upper(), 12, Color(0.39, 0.37, 0.29))
		slot_copy.add_child(slot_title)
		var slot_value := _make_chip_label("Trống", 17, Color(0.16, 0.31, 0.27))
		slot_copy.add_child(slot_value)
	_add_hub_note("Chưa có vật phẩm trong túi.")


func _build_map_tab() -> void:
	_add_hub_heading(_map_name.to_upper(), _map_region)
	_add_hub_row("Điểm câu", _spot_name, 0)
	_add_hub_row("Loài có thể gặp", _get_fish_names(), 5)
	_add_hub_row("Dấu mốc trong làng", "Cổng làng · Giếng làng · Sân đình · Ao sen · Bến đò", -1)


func _build_quest_tab() -> void:
	_add_hub_heading("VIỆC CẦN LÀM", "Một khởi đầu chậm rãi bên dòng sông quê.")
	_add_hub_row("Mục tiêu", _get_objective_text(), 3)
	_add_hub_row("Di chuyển", "Dùng joystick bên trái hoặc chạm lối đi.", -1)
	_add_hub_row("Câu cá", "Chạm QUĂNG CẦN; khi phao chìm, chạm KÉO CẦN.", -1)
	if not _last_catch.is_empty():
		_add_hub_note("Lần bắt gần nhất: %s · %s" % [
			str(_last_catch.get("display_name", "Cá")),
			str(_last_catch.get("rarity", "")),
		])


func _add_hub_heading(title_text: String, description: String) -> void:
	var title := _make_chip_label(title_text, 18, Color(0.12, 0.28, 0.24))
	_hub_content_stack.add_child(title)
	var body := _make_chip_label(description, 15, Color(0.31, 0.36, 0.29))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hub_content_stack.add_child(body)


func _add_hub_row(title_text: String, value_text: String, icon_frame: int = -1, texture_override: Texture2D = null, icon_tint: Color = Color.WHITE, icon_size: float = 28.0) -> void:
	var row_panel := _make_panel(Color(0.91, 0.85, 0.70), 8.0)
	row_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row_panel.custom_minimum_size = Vector2(0.0, 48.0)
	_hub_content_stack.add_child(row_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row_panel.add_child(row)
	if icon_frame >= 0 or texture_override != null:
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(icon_size, icon_size)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = texture_override if texture_override != null else _make_icon_texture(icon_frame)
		icon.modulate = icon_tint
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
	var title := _make_chip_label(title_text, 15, Color(0.16, 0.31, 0.27))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(title)
	if not value_text.is_empty():
		var value := _make_chip_label(value_text, 14, Color(0.44, 0.38, 0.27))
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(value)


func _add_hub_note(note_text: String) -> void:
	var note := _make_chip_label(note_text, 14, Color(0.39, 0.38, 0.30))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hub_content_stack.add_child(note)


func _get_fish_names() -> String:
	if _fish_catalog.is_empty():
		return "Chưa có dữ liệu"
	var names := ""
	for fish_value in _fish_catalog:
		var fish: Dictionary = fish_value
		if not names.is_empty():
			names += " · "
		names += str(fish.get("display_name", "Loài cá"))
	return names


func _get_objective_text() -> String:
	match _fishing_state:
		"waiting":
			return "Canh phao trên mặt nước."
		"bite":
			return "Phao chìm rồi · chạm KÉO CẦN!"
		"caught":
			return "Đã bắt được %s · có thể câu tiếp." % str(_last_catch.get("display_name", "cá"))
		"missed":
			return "Cá nhả mồi mất rồi · chạm THỬ LẠI."
		_:
			return "Đã tới bến đò · chạm QUĂNG CẦN để câu." if _near_spot else "Tới bến đò để thử lần câu đầu tiên."


func _refresh_context_labels() -> void:
	if _objective_label != null:
		_objective_label.text = "MỤC TIÊU  ·  %s" % _get_objective_text()
	if _status_label != null:
		_status_label.text = _status_message
	if _hub_open_button != null:
		_hub_open_button.disabled = _fishing_state == "waiting" or _fishing_state == "bite"


func _refresh_action_button() -> void:
	if _action_button == null:
		return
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
	_action_button.visible = not _hub_is_open


func _dismiss_catch_popup() -> void:
	_catch_panel.visible = false


func _make_icon_texture(frame_index: int) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = HUB_ICON_TEXTURE
	atlas.region = Rect2(float(frame_index * 32), 0.0, 32.0, 32.0)
	return atlas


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


func _make_panel(background: Color, content_margin: float = 10.0) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = Color(0.78, 0.65, 0.39)
	style.set_border_width_all(2)
	style.set_corner_radius_all(9)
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
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(8.0)
	return style
