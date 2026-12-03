extends Control

const BAR_WIDTH: float = 300.0
const BAR_HEIGHT: float = 18.0
const BAR_TITLE: String = "CANH ĐÚNG NHỊP"

var _panel: PanelContainer
var _track: ColorRect
var _zone: ColorRect
var _marker: ColorRect
var _progress_label: Label
var _tween: Tween
var _is_reeling: bool = false
var _fishing_service: FishingModule


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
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
	_panel.add_child(layout)
	var title: Label = Label.new()
	title.text = BAR_TITLE
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)
	_track = ColorRect.new()
	_track.custom_minimum_size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	_track.color = Color("#243B3E")
	_track.clip_contents = true
	layout.add_child(_track)
	_zone = ColorRect.new()
	_zone.color = Color("#4B9E76")
	_zone.size = Vector2.ZERO
	_track.add_child(_zone)
	_marker = ColorRect.new()
	_marker.size = Vector2(6.0, BAR_HEIGHT)
	_marker.color = UITheme.GOLD_COLOR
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
	_is_reeling = state_name == &"REELING"
	if _is_reeling:
		_show_bar()
	else:
		_hide_bar()


func _on_minigame_updated(
	marker_position: float,
	zone_start: float,
	zone_width: float,
	hits: int,
	hits_required: int
) -> void:
	if not _is_reeling:
		return
	_zone.position.x = BAR_WIDTH * zone_start
	_zone.size = Vector2(BAR_WIDTH * zone_width, BAR_HEIGHT)
	_marker.position.x = (BAR_WIDTH - _marker.size.x) * marker_position
	_progress_label.text = "Trúng: %d/%d" % [hits, hits_required]


func _show_bar() -> void:
	if _tween != null:
		_tween.kill()
	_reset_bar()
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
