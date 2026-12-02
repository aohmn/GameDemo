extends Control

const BAR_WIDTH: float = 300.0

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

func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -170.0
	_panel.offset_top = -38.0
	_panel.offset_right = 170.0
	_panel.offset_bottom = 38.0
	_panel.visible = false
	add_child(_panel)
	var layout: VBoxContainer = VBoxContainer.new()
	_panel.add_child(layout)
	var title: Label = Label.new()
	title.text = "REEL!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)
	var track: ColorRect = ColorRect.new()
	track.custom_minimum_size = Vector2(BAR_WIDTH, 18.0)
	track.color = Color(0.12, 0.2, 0.24, 1.0)
	layout.add_child(track)
	_marker = ColorRect.new()
	_marker.size = Vector2(5.0, 18.0)
	_marker.color = Color(1.0, 0.82, 0.24, 1.0)
	track.add_child(_marker)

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
