extends Control

const BAR_WIDTH: float = 300.0
const BAR_HEIGHT: float = 18.0
const BAR_TITLE: String = "ĐANG CÂU"

var _panel: PanelContainer
var _marker: ColorRect
var _tween: Tween
var _is_reeling: bool = false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	EventBus.fishing_state_changed.connect(_on_fishing_state_changed)
	EventBus.fishing_tension_changed.connect(_on_fishing_tension_changed)
	get_viewport().size_changed.connect(_layout_panel)
	_layout_panel()

func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(340.0, 88.0)
	_panel.visible = false
	add_child(_panel)
	var layout: VBoxContainer = VBoxContainer.new()
	_panel.add_child(layout)
	var title: Label = Label.new()
	title.text = BAR_TITLE
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)
	var track: ColorRect = ColorRect.new()
	track.custom_minimum_size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	track.color = Color("#243B3E")
	layout.add_child(track)
	_marker = ColorRect.new()
	_marker.size = Vector2(6.0, BAR_HEIGHT)
	_marker.color = UITheme.GOLD_COLOR
	track.add_child(_marker)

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
	_panel.offset_top = center_shift.y - 44.0
	_panel.offset_bottom = center_shift.y + 44.0

func _on_fishing_state_changed(state_name: StringName) -> void:
	_is_reeling = state_name == &"REELING"
	if _is_reeling:
		_show_bar()
	else:
		_hide_bar()

func _on_fishing_tension_changed(tension: float) -> void:
	if not _is_reeling:
		return
	var normalized_tension: float = clampf(tension, 0.0, 1.0)
	_marker.position.x = (BAR_WIDTH - _marker.size.x) * normalized_tension

func _show_bar() -> void:
	if _tween != null:
		_tween.kill()
	_reset_marker()
	_panel.visible = true
	_panel.modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(_panel, "modulate:a", 1.0, 0.15)

func _hide_bar() -> void:
	_reset_marker()
	if _tween != null:
		_tween.kill()
	if not _panel.visible:
		return
	_tween = create_tween()
	_tween.tween_property(_panel, "modulate:a", 0.0, 0.15)
	_tween.tween_callback(_hide_panel)

func _reset_marker() -> void:
	_marker.position.x = 0.0

func _hide_panel() -> void:
	_panel.visible = false
