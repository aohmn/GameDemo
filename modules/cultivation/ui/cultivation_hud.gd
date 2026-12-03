extends Control

const SAFE_MARGIN: float = 16.0
const PANEL_SIZE: Vector2 = Vector2(300.0, 136.0)
const GOLD: Color = Color("#E8C45A")
const JADE: Color = Color("#3FB68B")
const INK: Color = Color("#122329")

var _panel: PanelContainer
var _realm_label: Label
var _value_label: Label
var _progress: ProgressBar
var _rank_pips: HBoxContainer
var _progress_tween: Tween
var _glow_tween: Tween

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	EventBus.cultivation_state_changed.connect(_on_cultivation_state_changed)
	get_viewport().size_changed.connect(_layout_panel)
	_layout_panel()

func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = PANEL_SIZE
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = INK
	panel_style.border_color = Color(GOLD, 0.72)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(14)
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.32)
	panel_style.shadow_size = 8
	panel_style.content_margin_left = 12.0
	panel_style.content_margin_right = 12.0
	panel_style.content_margin_top = 8.0
	panel_style.content_margin_bottom = 8.0
	_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_panel)
	var layout: VBoxContainer = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 4)
	_panel.add_child(layout)
	_realm_label = Label.new()
	_realm_label.add_theme_color_override("font_color", GOLD)
	_realm_label.add_theme_font_size_override("font_size", 19)
	layout.add_child(_realm_label)
	_rank_pips = HBoxContainer.new()
	_rank_pips.add_theme_constant_override("separation", 5)
	layout.add_child(_rank_pips)
	_value_label = Label.new()
	_value_label.add_theme_color_override("font_color", Color("#F1F5F2"))
	layout.add_child(_value_label)
	_progress = ProgressBar.new()
	_progress.custom_minimum_size = Vector2(260.0, 20.0)
	_progress.show_percentage = false
	var track: StyleBoxFlat = StyleBoxFlat.new()
	track.bg_color = Color("#263A3D")
	track.set_corner_radius_all(8)
	var fill: StyleBoxFlat = StyleBoxFlat.new()
	fill.bg_color = JADE
	fill.set_corner_radius_all(8)
	fill.shadow_color = Color(JADE, 0.55)
	fill.shadow_size = 5
	_progress.add_theme_stylebox_override("background", track)
	_progress.add_theme_stylebox_override("fill", fill)
	layout.add_child(_progress)

func _layout_panel() -> void:
	var safe_area: Rect2 = UITheme.safe_area_rect(get_viewport_rect().size)
	_panel.anchor_left = 0.0
	_panel.anchor_top = 0.0
	_panel.anchor_right = 0.0
	_panel.anchor_bottom = 0.0
	_panel.offset_left = safe_area.position.x + SAFE_MARGIN
	_panel.offset_top = safe_area.position.y + SAFE_MARGIN
	_panel.offset_right = safe_area.position.x + SAFE_MARGIN + PANEL_SIZE.x
	_panel.offset_bottom = safe_area.position.y + SAFE_MARGIN + PANEL_SIZE.y

func _update_rank_pips(realm_rank: int) -> void:
	for child: Node in _rank_pips.get_children():
		child.queue_free()
	var realm_ids: Array[StringName] = Registry.list_ids(&"realms")
	var pip_count: int = mini(realm_ids.size(), 8)
	for index: int in range(pip_count):
		var pip: ColorRect = ColorRect.new()
		pip.custom_minimum_size = Vector2(12.0, 4.0)
		pip.color = GOLD if index <= realm_rank else Color(1.0, 1.0, 1.0, 0.18)
		_rank_pips.add_child(pip)

func _set_breakthrough_glow(enabled: bool) -> void:
	if _glow_tween != null and _glow_tween.is_running():
		_glow_tween.kill()
	_panel.modulate = Color.WHITE
	if not enabled:
		return
	_glow_tween = create_tween().set_loops()
	_glow_tween.tween_property(_panel, "modulate", Color(1.0, 0.88, 0.58), 0.55)
	_glow_tween.tween_property(_panel, "modulate", Color.WHITE, 0.55)

func _on_cultivation_state_changed(
	realm_name: String, realm_rank: int, total: float, threshold: float, can_breakthrough: bool
) -> void:
	_realm_label.text = "%s · Cảnh giới %d" % [realm_name, realm_rank]
	_value_label.text = "%s / %s linh khí" % [str(snappedf(total, 0.1)), str(snappedf(threshold, 0.1))]
	_progress.max_value = maxf(threshold, 1.0)
	if _progress_tween != null and _progress_tween.is_running():
		_progress_tween.kill()
	_progress_tween = create_tween()
	_progress_tween.tween_property(_progress, "value", clampf(total, 0.0, _progress.max_value), 0.28)
	_update_rank_pips(realm_rank)
	_set_breakthrough_glow(can_breakthrough)
