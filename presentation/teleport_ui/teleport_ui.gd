extends Control
## UI chọn điểm đến cho Trận Pháp Truyền Tống (hiển thị vùng khóa & cảnh giới cần).

signal travel_requested(target_map_id: String)

var _map_manager: Node3D
var _cultivation_api: RefCounted
var _is_open: bool = false
var _toggle_btn: Button
var _panel: PanelContainer
var _list_vbox: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	_refresh_view()


func setup(map_manager: Node3D, cultivation_api: RefCounted) -> void:
	_map_manager = map_manager
	_cultivation_api = cultivation_api
	_refresh_view()


func toggle_open() -> void:
	set_open(not _is_open)


func set_open(open: bool) -> void:
	_is_open = open
	if _panel != null:
		_panel.visible = _is_open
	if _toggle_btn != null:
		_toggle_btn.text = "Đóng Trận" if _is_open else "Truyền Tống"
	if _is_open:
		_refresh_view()


func _build_ui() -> void:
	_toggle_btn = Button.new()
	_toggle_btn.name = "BtnToggleTeleport"
	_toggle_btn.text = "Truyền Tống"
	_toggle_btn.custom_minimum_size = Vector2(104.0, 34.0)
	_toggle_btn.offset_left = 432.0
	_toggle_btn.offset_top = 96.0
	_toggle_btn.pressed.connect(toggle_open)
	add_child(_toggle_btn)

	_panel = PanelContainer.new()
	_panel.name = "TeleportPanel"
	_panel.visible = false
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -250.0
	_panel.offset_right = 250.0
	_panel.offset_top = -150.0
	_panel.offset_bottom = 150.0

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.11, 0.16, 0.95)
	style.border_color = Color(0.28, 0.85, 0.95, 0.92)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)
	var title := Label.new()
	title.text = "TRẬN PHÁP TRUYỀN TỐNG"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close_btn := Button.new()
	close_btn.text = "Đóng"
	close_btn.pressed.connect(func() -> void: set_open(false))
	header.add_child(close_btn)

	_list_vbox = VBoxContainer.new()
	_list_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list_vbox.add_theme_constant_override("separation", 6)
	vbox.add_child(_list_vbox)


func _refresh_view() -> void:
	if _list_vbox == null or _map_manager == null:
		return
	for c in _list_vbox.get_children():
		c.queue_free()
	var realm: int = int(_cultivation_api.call("get_current_realm_index")) if _cultivation_api != null and _cultivation_api.has_method("get_current_realm_index") else 0
	var cur_id: String = str(_map_manager.get("current_map_id"))
	var defs: Dictionary = _map_manager.call("get_all_map_definitions") as Dictionary
	for mid in defs.keys():
		var def: Resource = defs[mid] as Resource
		if def == null:
			continue
		var req_realm: int = int(def.get("required_realm_level")) if "required_realm_level" in def else 0
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_list_vbox.add_child(row)

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = "%s (Cần CG %d)" % [str(def.get("display_name")), req_realm + 1]
		row.add_child(lbl)

		var btn := Button.new()
		btn.name = "BtnTravel_" + str(mid)
		btn.custom_minimum_size = Vector2(130.0, 36.0)
		var target_id: String = str(mid)
		if target_id == cur_id:
			btn.text = "Đang Ở Đây"
			btn.disabled = true
		elif realm < req_realm:
			btn.text = "Khóa (Cần CG %d)" % (req_realm + 1)
			btn.disabled = true
		else:
			btn.text = "Truyền Tống"
			btn.pressed.connect(func() -> void: _request_travel(target_id))
		row.add_child(btn)


func _request_travel(target_id: String) -> void:
	set_open(false)
	travel_requested.emit(target_id)
	if is_inside_tree():
		var eb: Node = get_node_or_null("/root/EventBus")
		if eb != null and eb.has_method("emit_event"):
			eb.call("emit_event", "map_change_requested", {"target_map_id": target_id})
