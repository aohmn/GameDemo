extends Control
## UI Hội thoại NPC (Presentation thuần: lắng nghe npc_interacted từ EventBus).

signal shop_open_requested
signal quest_accepted(quest_text: String)

var _panel: PanelContainer
var _name_label: Label
var _body_label: Label
var _btn_action: Button
var _current_payload: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	_subscribe_events()
	visible = false


func show_dialog(payload: Dictionary) -> void:
	_current_payload = payload
	var n_name: String = str(payload.get("display_name", "NPC"))
	var n_role: String = str(payload.get("role_title", ""))
	_name_label.text = "%s — %s" % [n_name, n_role] if not n_role.is_empty() else n_name
	var lines: Array = payload.get("dialog_lines", []) as Array
	_body_label.text = "\n".join(lines) if not lines.is_empty() else "..."

	var act_type: String = str(payload.get("action_type", "none"))
	var act_lbl: String = str(payload.get("action_label", ""))
	_btn_action.visible = (act_type != "none" and not act_lbl.is_empty())
	_btn_action.text = act_lbl
	visible = true


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.name = "DialogPanel"
	_panel.anchor_left = 0.2
	_panel.anchor_right = 0.8
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.offset_top = -170.0
	_panel.offset_bottom = -20.0

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.09, 0.14, 0.94)
	style.border_color = Color(0.85, 0.72, 0.30, 0.92)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_panel.add_child(vbox)

	_name_label = Label.new()
	_name_label.add_theme_font_size_override("font_size", 15)
	_name_label.add_theme_color_override("font_color", Color(0.96, 0.84, 0.42))
	vbox.add_child(_name_label)

	_body_label = Label.new()
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(_body_label)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	vbox.add_child(btn_row)

	_btn_action = Button.new()
	_btn_action.name = "BtnDialogAction"
	_btn_action.custom_minimum_size = Vector2(130.0, 36.0)
	_btn_action.pressed.connect(_on_action_pressed)
	btn_row.add_child(_btn_action)

	var btn_close := Button.new()
	btn_close.name = "BtnDialogClose"
	btn_close.text = "Đóng"
	btn_close.custom_minimum_size = Vector2(90.0, 36.0)
	btn_close.pressed.connect(func() -> void: visible = false)
	btn_row.add_child(btn_close)


func _on_action_pressed() -> void:
	var act_type: String = str(_current_payload.get("action_type", "none"))
	if act_type == "open_shop":
		visible = false
		shop_open_requested.emit()
	elif act_type == "quest":
		var q_txt: String = str(_current_payload.get("quest_text", ""))
		_body_label.text = q_txt
		_btn_action.visible = false
		quest_accepted.emit(q_txt)


func _subscribe_events() -> void:
	if not is_inside_tree():
		return
	var eb: Node = get_node_or_null("/root/EventBus")
	if eb != null and eb.has_method("subscribe"):
		eb.call("subscribe", "npc_interacted", Callable(self, "show_dialog"))
