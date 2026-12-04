extends Control
const BAR_WIDTH: float = 300.0
const BAR_HEIGHT: float = 18.0
const BAR_TITLE: String = "CANH ĐÚNG NHỊP"
const CAST_POWER_BAR_SCRIPT: Script = preload("res://modules/ui/cast_power_bar.gd")
var _panel: PanelContainer
var _track: Panel
var _zone: Panel
var _marker: Panel
var _progress_label: Label
var _tween: Tween
var _flash_tween: Tween
var _is_reeling: bool = false
var _fishing_service: FishingModule
var _last_hits: int = 0
var _hits_required: int = 0
var _has_minigame_update: bool = false
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	var cast_power_bar: Control = CAST_POWER_BAR_SCRIPT.new() as Control
	add_child(cast_power_bar)
	EventBus.fishing_state_changed.connect(_on_fishing_state_changed)
	call_deferred("_connect_fishing_service")
	get_viewport().size_changed.connect(_layout_panel)
	_layout_panel()
func _connect_fishing_service() -> void:
	_fishing_service = Registry.service(&"fishing") as FishingModule
	if _fishing_service == null:
		return
	var callback: Callable = Callable(self, "_on_minigame_updated")
	if not _fishing_service.minigame_updated.is_connected(callback):
		_fishing_service.minigame_updated.connect(callback)
func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(340.0, 112.0)
	_panel.visible = false
	add_child(_panel)
	var layout: VBoxContainer = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)
	_panel.add_child(layout)
	var title: Label = UITheme.make_header_label(BAR_TITLE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	layout.add_child(title)
	_track = Panel.new()
	_track.custom_minimum_size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	_track.clip_contents = true
	var track_style: StyleBoxFlat = StyleBoxFlat.new()
	track_style.bg_color = UITheme.INK_COLOR.darkened(0.08)
	track_style.border_color = UITheme.JADE_COLOR.darkened(0.25)
	track_style.set_border_width_all(1)
	track_style.set_corner_radius_all(9)
	_track.add_theme_stylebox_override("panel", track_style)
	layout.add_child(_track)
	_zone = Panel.new()
	_zone.position = Vector2.ZERO
	_zone.size = Vector2.ZERO
	var zone_style: StyleBoxFlat = StyleBoxFlat.new()
	zone_style.bg_color = Color(UITheme.GOLD_COLOR, 0.78)
	zone_style.border_color = UITheme.GOLD_COLOR
	zone_style.set_border_width_all(1)
	zone_style.set_corner_radius_all(5)
	_zone.add_theme_stylebox_override("panel", zone_style)
	_track.add_child(_zone)
	_marker = Panel.new()
	_marker.size = Vector2(8.0, BAR_HEIGHT)
	var marker_style: StyleBoxFlat = StyleBoxFlat.new()
	marker_style.bg_color = UITheme.GOLD_COLOR
	marker_style.border_color = UITheme.TEXT_COLOR
	marker_style.set_border_width_all(1)
	marker_style.set_corner_radius_all(4)
	marker_style.shadow_color = Color(UITheme.GOLD_COLOR, 0.62)
	marker_style.shadow_size = 7
	_marker.add_theme_stylebox_override("panel", marker_style)
	_track.add_child(_marker)
	_progress_label = Label.new()
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(_progress_label)
func _layout_panel() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var safe_area: Rect2 = UITheme.safe_area_rect(viewport_size)
	var center_shift: Vector2 = safe_area.get_center() - viewport_size * 0.5
	_panel.anchor_left = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = center_shift.x - 170.0
	_panel.offset_right = center_shift.x + 170.0
	_panel.offset_top = center_shift.y - 56.0
	_panel.offset_bottom = center_shift.y + 56.0
func _on_fishing_state_changed(state_name: StringName) -> void:
	var was_reeling: bool = _is_reeling
	_is_reeling = state_name == &"REELING"
	if _is_reeling:
		_show_bar()
	else:
		if was_reeling and _hits_required > 0 and _last_hits < _hits_required:
			_flash_result(false)
		_hide_bar()
func _on_minigame_updated(marker_position: float, zone_start: float, zone_width: float, hits: int, hits_required: int) -> void:
	if not _is_reeling:
		return
	if _has_minigame_update:
		if hits > _last_hits:
			_flash_result(true)
		elif hits < _last_hits:
			_flash_result(false)
	_last_hits = hits
	_hits_required = hits_required
	_has_minigame_update = true
	_zone.position.x = BAR_WIDTH * zone_start
	_zone.size = Vector2(BAR_WIDTH * zone_width, BAR_HEIGHT)
	_marker.position.x = (BAR_WIDTH - _marker.size.x) * marker_position
	_progress_label.text = "Trúng: %d/%d" % [hits, hits_required]
func _flash_result(success: bool) -> void:
	if _flash_tween != null:
		_flash_tween.kill()
	_track.modulate = Color(0.72, 1.18, 0.88, 1.0) if success else Color(1.25, 0.62, 0.52, 1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_property(_track, "modulate", Color.WHITE, 0.24)
func _show_bar() -> void:
	if _tween != null:
		_tween.kill()
	_reset_bar()
	_last_hits = 0
	_hits_required = 0
	_has_minigame_update = false
	_track.modulate = Color.WHITE
	_panel.visible = true
	_panel.modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(_panel, "modulate:a", 1.0, 0.15)
func _hide_bar() -> void:
	if _tween != null:
		_tween.kill()
	if not _panel.visible:
		return
	_tween = create_tween()
	_tween.tween_property(_panel, "modulate:a", 0.0, 0.15)
	_tween.tween_callback(_hide_panel)
func _reset_bar() -> void:
	_marker.position.x = 0.0
	_zone.position.x = 0.0
	_zone.size = Vector2.ZERO
	_progress_label.text = ""
func _hide_panel() -> void:
	_panel.visible = false
