extends VBoxContainer
const BREAKTHROUGH_LABEL: String = "✦  Đột phá  ✦"
const GOLD: Color = Color("#E8C45A")
const JADE: Color = Color("#3FB68B")
const INK: Color = Color("#122329")
const TEXT_COLOR: Color = Color("#F1F5F2")
var _realm_label: Label
var _progress: ProgressBar
var _value_label: Label
var _realm_list: VBoxContainer
var _breakthrough_button: Button
var _progress_tween: Tween
var _pulse_tween: Tween
var _last_rank: int = -1
func _ready() -> void:
	add_theme_constant_override("separation", 10)
	_build_panel()
	EventBus.cultivation_state_changed.connect(_on_state_changed)
func _build_panel() -> void:
	var title: Label = Label.new()
	title.text = "Cảnh giới tu luyện"
	title.add_theme_color_override("font_color", GOLD)
	title.add_theme_font_size_override("font_size", 24)
	add_child(title)
	_realm_label = Label.new()
	_realm_label.add_theme_color_override("font_color", GOLD)
	_realm_label.add_theme_font_size_override("font_size", 20)
	add_child(_realm_label)
	_value_label = Label.new()
	_value_label.add_theme_color_override("font_color", TEXT_COLOR)
	add_child(_value_label)
	_progress = ProgressBar.new()
	_progress.custom_minimum_size = Vector2(280.0, 26.0)
	_progress.show_percentage = false
	var track: StyleBoxFlat = StyleBoxFlat.new()
	track.bg_color = Color("#263A3D")
	track.set_corner_radius_all(10)
	var fill: StyleBoxFlat = StyleBoxFlat.new()
	fill.bg_color = JADE
	fill.set_corner_radius_all(10)
	fill.shadow_color = Color(JADE, 0.55)
	fill.shadow_size = 5
	_progress.add_theme_stylebox_override("background", track)
	_progress.add_theme_stylebox_override("fill", fill)
	add_child(_progress)
	var realm_title: Label = Label.new()
	realm_title.text = "Con đường cảnh giới"
	realm_title.add_theme_color_override("font_color", GOLD)
	add_child(realm_title)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(280.0, 150.0)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(scroll)
	_realm_list = VBoxContainer.new()
	_realm_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_realm_list)
	_build_realm_rows()
	_breakthrough_button = Button.new()
	_breakthrough_button.text = BREAKTHROUGH_LABEL
	_breakthrough_button.custom_minimum_size = Vector2(220.0, 72.0)
	_breakthrough_button.add_theme_color_override("font_color", INK)
	_breakthrough_button.add_theme_color_override("font_hover_color", INK)
	_breakthrough_button.add_theme_color_override("font_disabled_color", Color(TEXT_COLOR, 0.4))
	var button_style: StyleBoxFlat = StyleBoxFlat.new()
	button_style.bg_color = JADE
	button_style.border_color = GOLD
	button_style.set_border_width_all(2)
	button_style.set_corner_radius_all(18)
	button_style.shadow_color = Color(GOLD, 0.32)
	button_style.shadow_size = 7
	var disabled_style: StyleBoxFlat = button_style.duplicate() as StyleBoxFlat
	disabled_style.bg_color = Color("#40504D")
	disabled_style.shadow_size = 0
	_breakthrough_button.add_theme_stylebox_override("normal", button_style)
	_breakthrough_button.add_theme_stylebox_override("hover", button_style)
	_breakthrough_button.add_theme_stylebox_override("pressed", button_style)
	_breakthrough_button.add_theme_stylebox_override("disabled", disabled_style)
	_breakthrough_button.pressed.connect(_on_breakthrough_pressed)
	add_child(_breakthrough_button)
func _build_realm_rows() -> void:
	for child: Node in _realm_list.get_children():
		child.queue_free()
	var realm_ids: Array[StringName] = Registry.list_ids(&"realms")
	var realms: Array[RealmData] = []
	for realm_id: StringName in realm_ids:
		var realm: RealmData = Registry.get_data(&"realms", realm_id) as RealmData
		if realm != null:
			realms.append(realm)
	realms.sort_custom(func(a: RealmData, b: RealmData) -> bool: return a.rank < b.rank)
	for realm: RealmData in realms:
		var row: HBoxContainer = HBoxContainer.new()
		var state_label: Label = Label.new()
		state_label.text = "✦  %s" % realm.display_name
		state_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(state_label)
		var rank_label: Label = Label.new()
		rank_label.text = "Cấp %d" % realm.rank
		row.add_child(rank_label)
		_realm_list.add_child(row)
func _set_breakthrough_pulse(enabled: bool) -> void:
	if _pulse_tween != null and _pulse_tween.is_running():
		_pulse_tween.kill()
	_breakthrough_button.scale = Vector2.ONE
	if not enabled:
		return
	_pulse_tween = create_tween().set_loops()
	_pulse_tween.tween_property(_breakthrough_button, "scale", Vector2(1.035, 1.035), 0.5)
	_pulse_tween.tween_property(_breakthrough_button, "scale", Vector2.ONE, 0.5)
func _on_state_changed(
	realm_name: String, realm_rank: int, total: float, threshold: float, can_breakthrough: bool
) -> void:
	_realm_label.text = "%s · Cảnh giới %d" % [realm_name, realm_rank]
	_value_label.text = "Ngưỡng kế tiếp: %s / %s linh khí" % [
		str(snappedf(total, 0.1)), str(snappedf(threshold, 0.1))
	]
	_progress.max_value = maxf(threshold, 1.0)
	if _progress_tween != null and _progress_tween.is_running():
		_progress_tween.kill()
	_progress_tween = create_tween()
	_progress_tween.tween_property(_progress, "value", clampf(total, 0.0, _progress.max_value), 0.3)
	_breakthrough_button.disabled = not can_breakthrough
	_set_breakthrough_pulse(can_breakthrough)
	if _last_rank >= 0 and realm_rank > _last_rank:
		_play_breakthrough_flash()
	_last_rank = realm_rank
	_refresh_realm_states(realm_rank)
func _refresh_realm_states(current_rank: int) -> void:
	for row_node: Node in _realm_list.get_children():
		var row: HBoxContainer = row_node as HBoxContainer
		if row == null or row.get_child_count() < 2:
			continue
		var realm_label: Label = row.get_child(0) as Label
		var rank_label: Label = row.get_child(1) as Label
		var realm_rank: int = int(rank_label.text.trim_prefix("Cấp "))
		var is_current: bool = realm_rank == current_rank
		var row_color: Color = GOLD if is_current else TEXT_COLOR
		if realm_rank > current_rank:
			row_color = Color(TEXT_COLOR, 0.42)
		realm_label.add_theme_color_override("font_color", row_color)
		rank_label.add_theme_color_override("font_color", GOLD if is_current else Color(TEXT_COLOR, 0.5))
		var state_icon: String = "✦  " if is_current else ("✓  " if realm_rank < current_rank else "🔒  ")
		var realm_name: String = realm_label.text.trim_prefix("✦  ").trim_prefix("✓  ").trim_prefix("🔒  ")
		realm_label.text = state_icon + realm_name
func _play_breakthrough_flash() -> void:
	modulate = Color(1.0, 0.88, 0.55)
	var flash: Tween = create_tween()
	flash.tween_property(self, "modulate", Color.WHITE, 0.32)
func _on_breakthrough_pressed() -> void:
	EventBus.breakthrough_requested.emit()
