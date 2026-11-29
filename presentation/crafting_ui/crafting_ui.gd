extends Control
## Giao diện Lò Luyện (Luyện Khí): chế mồi/cần và sửa cần/dây qua ServiceCoordinator.

signal craft_requested(recipe_id: String)
signal repair_requested(slot: String)

var _crafting_api: RefCounted
var _is_open: bool = false
var _toggle_btn: Button
var _panel: PanelContainer
var _status_label: Label
var _list_vbox: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	_subscribe_events()
	_refresh_view()


func setup(crafting_api: RefCounted) -> void:
	_crafting_api = crafting_api
	_refresh_view()


func toggle_open() -> void:
	set_open(not _is_open)


func set_open(open: bool) -> void:
	_is_open = open
	if _panel != null:
		_panel.visible = _is_open
	if _toggle_btn != null:
		_toggle_btn.text = "Đóng Lò" if _is_open else "Lò Luyện"
	if _is_open:
		_refresh_view()


func _build_ui() -> void:
	_toggle_btn = Button.new()
	_toggle_btn.name = "BtnToggleCrafting"
	_toggle_btn.text = "Lò Luyện"
	_toggle_btn.custom_minimum_size = Vector2(96.0, 34.0)
	_toggle_btn.offset_left = 328.0
	_toggle_btn.offset_top = 96.0
	_toggle_btn.pressed.connect(toggle_open)
	add_child(_toggle_btn)

	_panel = PanelContainer.new()
	_panel.name = "CraftingPanel"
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
	style.bg_color = Color(0.11, 0.08, 0.07, 0.95)
	style.border_color = Color(0.92, 0.52, 0.24, 0.92)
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
	title.text = "LÒ LUYỆN KHÍ — CHẾ MỒI & SỬA CẦN"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close_btn := Button.new()
	close_btn.text = "Đóng"
	close_btn.pressed.connect(func() -> void: set_open(false))
	header.add_child(close_btn)

	_status_label = Label.new()
	_status_label.add_theme_font_size_override("font_size", 12)
	_status_label.add_theme_color_override("font_color", Color(0.98, 0.85, 0.52))
	vbox.add_child(_status_label)

	var repair_row := HBoxContainer.new()
	repair_row.add_theme_constant_override("separation", 8)
	vbox.add_child(repair_row)
	var btn_rep_rod := Button.new()
	btn_rep_rod.name = "BtnRepairRod"
	btn_rep_rod.text = "Sửa Cần (1 Cá Cơm + 15 LT)"
	btn_rep_rod.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_rep_rod.pressed.connect(func() -> void: repair_requested.emit("rod"))
	repair_row.add_child(btn_rep_rod)
	var btn_rep_line := Button.new()
	btn_rep_line.name = "BtnRepairLine"
	btn_rep_line.text = "Sửa Dây (1 Cá Cơm + 15 LT)"
	btn_rep_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_rep_line.pressed.connect(func() -> void: repair_requested.emit("line"))
	repair_row.add_child(btn_rep_line)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_list_vbox = VBoxContainer.new()
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(_list_vbox)


func _refresh_view(_payload: Dictionary = {}) -> void:
	if _list_vbox == null or _crafting_api == null:
		return
	var active: Dictionary = _crafting_api.call("get_active_craft_info") as Dictionary
	if _status_label != null:
		if not active.is_empty():
			_status_label.text = "Đang luyện: %s (còn %0.1fs)" % [str(active.get("recipe_id")), float(active.get("remaining_time", 0.0))]
		else:
			_status_label.text = "Lò sẵn sàng."
	for c in _list_vbox.get_children():
		c.queue_free()
	var recipes: Dictionary = _crafting_api.call("get_all_recipes") as Dictionary
	for rid in recipes.keys():
		var spec: Resource = recipes[rid] as Resource
		if spec == null:
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_list_vbox.add_child(row)

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.text = "%s — %s" % [str(spec.get("display_name")), str(spec.get("description"))]
		row.add_child(lbl)

		var btn := Button.new()
		btn.name = "BtnCraft_" + str(rid)
		btn.text = "Chế Tạo"
		btn.custom_minimum_size = Vector2(96.0, 34.0)
		var recipe_id: String = str(rid)
		btn.pressed.connect(func() -> void: craft_requested.emit(recipe_id))
		row.add_child(btn)


func _subscribe_events() -> void:
	if not is_inside_tree():
		return
	var eb: Node = get_node_or_null("/root/EventBus")
	if eb == null or not eb.has_method("subscribe"):
		return
	var cb := Callable(self, "_refresh_view")
	eb.call("subscribe", "crafting_craft_started", cb)
	eb.call("subscribe", "crafting_craft_completed", cb)
	eb.call("subscribe", "crafting_craft_failed", cb)
