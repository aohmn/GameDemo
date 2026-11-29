extends Control
## Màn hình đấu cá (Presentation thuần: nghe EventBus và gọi FishingAPI).
## Bố cục: thanh cá (trái), cơ chế (dưới giữa), kỹ năng (dưới trái).

const FishingEventsContract: Script = preload("res://core/contracts/fishing_events.gd")
const LAYOUT: Script = preload("res://presentation/touch/touch_layout.gd")
const PREFS: Script = preload("res://presentation/touch/touch_prefs.gd")

var _fishing_api: RefCounted
var _hp_bar: ProgressBar
var _stamina_bar: ProgressBar
var _qi_bar: ProgressBar
var _tension_bar: ProgressBar
var _durability_bar: ProgressBar
var _drag_slider: HSlider
var _drag_label: Label
var _dir_label: Label
var _skill_container: HBoxContainer
var _fish_skill_label: Label
var _fish_col: VBoxContainer
var _fish_panel: PanelContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	_subscribe_events()
	_subscribe_prefs()


func _subscribe_prefs() -> void:
	var eb: Node = get_node_or_null("/root/EventBus")
	if eb != null and eb.has_method("subscribe"):
		eb.call("subscribe", PREFS.EVENT_CHANGED, Callable(self, "_on_prefs_changed"))


func _on_prefs_changed(_payload: Dictionary) -> void:
	_apply_side()
	if _skill_container == null:
		return
	for child in _skill_container.get_children():
		if child is Button:
			(child as Button).custom_minimum_size = LAYOUT.touch_size(Vector2(112.0, 52.0))


func set_fishing_api(api: RefCounted) -> void:
	_fishing_api = api


func _build_ui() -> void:
	_build_fish_hud()
	_build_mech_hud()
	_build_skill_buttons()


## Thanh HP/Sức/Nội Năng: cột dọc bên tay thuận, dưới các nút menu (y=160).
func _build_fish_hud() -> void:
	_fish_panel = PanelContainer.new()
	_fish_panel.anchor_left = 0.0
	_fish_panel.anchor_top = 0.0
	_fish_panel.offset_left = 12.0
	_fish_panel.offset_top = 96.0
	_fish_panel.offset_right = 194.0
	_fish_panel.offset_bottom = 286.0
	_fish_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.075, 0.12, 0.78)
	panel_style.border_color = Color(0.30, 0.66, 0.82, 0.55)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(10)
	panel_style.content_margin_left = 9.0
	panel_style.content_margin_right = 9.0
	panel_style.content_margin_top = 7.0
	panel_style.content_margin_bottom = 7.0
	_fish_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_fish_panel)

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 4)
	_fish_col = col
	_fish_panel.add_child(col)

	_hp_bar = _bar(col, "HP", Color(0.90, 0.22, 0.22))
	_stamina_bar = _bar(col, "Sức", Color(0.95, 0.72, 0.18))
	_qi_bar = _bar(col, "Nội Năng", Color(0.25, 0.75, 0.95))

	_fish_skill_label = Label.new()
	_fish_skill_label.text = ""
	_fish_skill_label.add_theme_font_size_override("font_size", 13)
	_fish_skill_label.add_theme_color_override("font_color", Color(1.0, 0.4, 0.2))
	_fish_skill_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_fish_skill_label)

	# Nhãn hướng bơi: nhỏ, giữa trên, không che cảnh
	_dir_label = Label.new()
	_dir_label.text = ""
	_dir_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dir_label.anchor_left = 0.25
	_dir_label.anchor_right = 0.55
	_dir_label.anchor_top = 0.0
	_dir_label.offset_top = 10.0
	_dir_label.offset_bottom = 32.0
	_dir_label.add_theme_font_size_override("font_size", 13)
	_dir_label.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0, 0.75))
	_dir_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dir_label)


## Lực căng, độ bền, drag: thanh ngang dưới giữa, không chồng camera dưới nước.
func _build_mech_hud() -> void:
	var row := HBoxContainer.new()
	row.anchor_left = 0.20
	row.anchor_right = 0.78
	row.anchor_top = 1.0
	row.anchor_bottom = 1.0
	row.offset_top = -112.0
	row.offset_bottom = -12.0
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	add_child(row)

	var bars_col := VBoxContainer.new()
	bars_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bars_col.size_flags_stretch_ratio = 1.7
	bars_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bars_col.add_theme_constant_override("separation", 2)
	row.add_child(bars_col)

	_tension_bar = _bar(bars_col, "Lực Căng", Color(0.95, 0.42, 0.18))
	_durability_bar = _bar(bars_col, "Độ Bền Dây", Color(0.55, 0.80, 0.55))

	var drag_box := VBoxContainer.new()
	drag_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	drag_box.size_flags_stretch_ratio = 0.8
	drag_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(drag_box)
	_drag_label = Label.new()
	_drag_label.text = "Drag: 50%"
	_drag_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drag_box.add_child(_drag_label)
	_drag_slider = HSlider.new()
	_drag_slider.min_value = 0.0
	_drag_slider.max_value = 100.0
	_drag_slider.value = 50.0
	_drag_slider.custom_minimum_size.y = 32.0
	_drag_slider.value_changed.connect(_on_drag_changed)
	drag_box.add_child(_drag_slider)


## Nút kỹ năng: dưới tay thuận, cao ≥44px, cách đáy ≥12px.
func _build_skill_buttons() -> void:
	_skill_container = HBoxContainer.new()
	_skill_container.anchor_top = 1.0
	_skill_container.anchor_bottom = 1.0
	_skill_container.offset_top = -72.0
	_skill_container.offset_bottom = -12.0
	_skill_container.add_theme_constant_override("separation", 8)
	add_child(_skill_container)
	_add_skill_button("res://modules/fishing/data/skills/skill_toa_ngu.tres", "Tỏa Ngư")
	_add_skill_button("res://modules/fishing/data/skills/skill_giam_chan.tres", "Giảm Chấn")
	_apply_side()


func _apply_side() -> void:
	var left_handed: bool = LAYOUT.is_left_handed()
	# Bảng cá cố định góc trên trái để tránh đè camera phụ ở góc trên phải.
	if _fish_panel != null:
		_fish_panel.offset_left = 12.0
		_fish_panel.offset_right = 194.0
	if _skill_container != null:
		_skill_container.anchor_left = 1.0 if left_handed else 0.0
		_skill_container.anchor_right = 1.0 if left_handed else 0.0
		_skill_container.offset_left = -272.0 if left_handed else 12.0
		_skill_container.offset_right = -12.0 if left_handed else 272.0


func _add_skill_button(spec_path: String, fallback_name: String) -> void:
	var btn := Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = LAYOUT.touch_size(Vector2(112.0, 52.0))
	var spec: Resource = load(spec_path) if ResourceLoader.exists(spec_path) else null
	btn.text = str(spec.get("display_name")) if spec != null and "display_name" in spec else fallback_name
	btn.pressed.connect(func() -> void:
		if _fishing_api != null and _fishing_api.has_method("use_battle_skill") and spec != null:
			_fishing_api.call("use_battle_skill", spec)
	)
	_skill_container.add_child(btn)


func _bar(p: Control, title: String, col: Color) -> ProgressBar:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(box)
	var lbl := Label.new()
	lbl.text = title
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(lbl)
	var bar := ProgressBar.new()
	bar.max_value = 100.0
	bar.value = 100.0
	bar.show_percentage = false
	bar.modulate = col
	bar.custom_minimum_size.y = 12.0
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(bar)
	return bar


func _on_drag_changed(val: float) -> void:
	_drag_label.text = "Drag: %d%%" % int(roundf(val))
	if _fishing_api != null and _fishing_api.has_method("set_drag"):
		_fishing_api.call("set_drag", val / 100.0)


func _subscribe_events() -> void:
	var eb: Node = get_node_or_null("/root/EventBus")
	if eb == null or not eb.has_method("subscribe"):
		return
	eb.call("subscribe", FishingEventsContract.STATE_CHANGED, Callable(self, "_on_state_changed"))
	eb.call("subscribe", FishingEventsContract.FIGHT_UPDATE, Callable(self, "_on_fight_update"))
	eb.call("subscribe", FishingEventsContract.FISH_CAUGHT, Callable(self, "_on_battle_ended"))
	eb.call("subscribe", FishingEventsContract.FISH_ESCAPED, Callable(self, "_on_battle_ended"))


func _on_state_changed(payload: Dictionary) -> void:
	var to: String = str(payload.get("to_state", ""))
	if to == "FIGHT":
		visible = true
		_set_menu_buttons_visible(false)
	elif to in ["IDLE", "CAUGHT", "FAILED", "ESCAPED"]:
		visible = false
		_set_menu_buttons_visible(true)


func _on_battle_ended(_payload: Dictionary) -> void:
	visible = false
	_set_menu_buttons_visible(true)


func _set_menu_buttons_visible(show: bool) -> void:
	var hud: Node = get_parent()
	if hud == null:
		return
	const MENU_BTN_NAMES: Array[String] = [
		"BtnToggleInventory", "BtnToggleEquipment", "BtnToggleSkills", "BtnToggleSettings", "BtnToggleCodex", "BtnToggleQuests", "BtnToggleCrafting", "BtnToggleTeleport"
	]
	for btn_name in MENU_BTN_NAMES:
		var node: Node = hud.find_child(btn_name, true, false)
		if node is Control:
			(node as Control).visible = show


func _on_fight_update(p: Dictionary) -> void:
	var mhp: float = maxf(1.0, float(p.get("fish_max_hp", 100.0)))
	_hp_bar.max_value = mhp
	_hp_bar.value = float(p.get("fish_hp", mhp))
	var ms: float = maxf(1.0, float(p.get("fish_max_stamina", 100.0)))
	_stamina_bar.max_value = ms
	_stamina_bar.value = float(p.get("fish_strength", ms))
	var mq: float = maxf(1.0, float(p.get("fish_max_qi", 100.0)))
	_qi_bar.max_value = mq
	_qi_bar.value = float(p.get("fish_qi", 0.0))

	var mt: float = maxf(1.0, float(p.get("max_tension", 100.0)))
	var ct: float = float(p.get("line_tension", 0.0))
	_tension_bar.max_value = mt
	_tension_bar.value = ct
	var safe_min: float = float(p.get("safe_min", mt * 0.3))
	var safe_max: float = float(p.get("safe_max", mt * 0.7))
	var tension_color: Color = Color(0.22, 0.78, 0.46) if ct >= safe_min and ct <= safe_max else (Color(0.94, 0.24, 0.20) if ct > safe_max else Color(0.92, 0.68, 0.18))
	_tension_bar.modulate = tension_color
	_durability_bar.max_value = 100.0
	_durability_bar.value = float(p.get("line_durability", 100.0))

	var sd: int = int(p.get("fish_swim_dir", 0))
	_dir_label.text = "◀ Trái" if sd < 0 else ("Phải ▶" if sd > 0 else "")

	var tele: bool = bool(p.get("fish_telegraphing", false))
	_fish_skill_label.text = "⚠ Cá thi triển!" if tele else ""
