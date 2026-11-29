extends Control
## UI danh sách nhiệm vụ ngắn (Presentation thuần: chỉ vẽ lại khi mở hoặc có sự kiện).

signal claim_requested(quest_id: String)

var _quest_api: RefCounted
var _is_open: bool = false
var _toggle_btn: Button
var _panel: PanelContainer
var _list_vbox: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	_subscribe_events()
	_refresh_view()


func setup(quest_api: RefCounted) -> void:
	_quest_api = quest_api
	_refresh_view()


func toggle_open() -> void:
	set_open(not _is_open)


func set_open(open: bool) -> void:
	_is_open = open
	if _panel != null:
		_panel.visible = _is_open
	if _toggle_btn != null:
		_toggle_btn.text = "Đóng NV" if _is_open else "Nhiệm Vụ"
	if _is_open:
		_refresh_view()


func _build_ui() -> void:
	_toggle_btn = Button.new()
	_toggle_btn.name = "BtnToggleQuests"
	_toggle_btn.text = "Nhiệm Vụ"
	_toggle_btn.custom_minimum_size = Vector2(96.0, 34.0)
	_toggle_btn.offset_left = 224.0
	_toggle_btn.offset_top = 96.0
	_toggle_btn.pressed.connect(toggle_open)
	add_child(_toggle_btn)

	_panel = PanelContainer.new()
	_panel.name = "QuestsPanel"
	_panel.visible = false
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -260.0
	_panel.offset_right = 260.0
	_panel.offset_top = -170.0
	_panel.offset_bottom = 170.0

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.09, 0.14, 0.95)
	style.border_color = Color(0.85, 0.72, 0.30, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)
	var title := Label.new()
	title.text = "NHIỆM VỤ TU ĐẠO"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close_btn := Button.new()
	close_btn.text = "Đóng"
	close_btn.pressed.connect(func() -> void: set_open(false))
	header.add_child(close_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_list_vbox = VBoxContainer.new()
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(_list_vbox)


func _refresh_view(_payload: Dictionary = {}) -> void:
	if _list_vbox == null or _quest_api == null:
		return
	for c in _list_vbox.get_children():
		c.queue_free()
	var items: Array = _quest_api.call("get_all_status") as Array
	for item in items:
		var q: Dictionary = item as Dictionary
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_list_vbox.add_child(row)

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.text = "%s (%d/%d) — %s" % [str(q.get("title")), int(q.get("count")), int(q.get("target")), str(q.get("description"))]
		row.add_child(lbl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(105.0, 34.0)
		var qid: String = str(q.get("id"))
		if bool(q.get("claimed", false)):
			btn.text = "Đã Nhận"
			btn.disabled = true
		elif bool(q.get("completed", false)):
			btn.text = "Nhận Thưởng"
			btn.pressed.connect(func() -> void: claim_requested.emit(qid))
		else:
			btn.text = "Đang Làm"
			btn.disabled = true
		row.add_child(btn)


func _subscribe_events() -> void:
	if not is_inside_tree():
		return
	var eb: Node = get_node_or_null("/root/EventBus")
	if eb != null and eb.has_method("subscribe"):
		eb.call("subscribe", "quests_updated", Callable(self, "_refresh_view"))
