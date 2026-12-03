extends Control

const DISPLAY_SECONDS: float = 2.0
const TOAST_WIDTH: float = 420.0
const TOAST_HEIGHT: float = 76.0
const SAFE_TOP_MARGIN: float = 20.0
const SLIDE_DISTANCE: float = 18.0

var _panel: PanelContainer
var _label: Label
var _timer: Timer
var _messages: Array[String] = []
var _showing: bool = false
var _toast_tween: Tween
var _toast_width: float = TOAST_WIDTH
var _target_top: float = 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = UITheme.INK_COLOR.lightened(0.04)
	panel_style.border_color = UITheme.JADE_COLOR
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(24)
	panel_style.set_content_margin_all(12)
	panel_style.shadow_color = Color(UITheme.JADE_COLOR, 0.24)
	panel_style.shadow_size = 9
	panel_style.shadow_offset = Vector2(0.0, 3.0)
	_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_panel)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_panel.add_child(row)
	var accent: ColorRect = ColorRect.new()
	accent.color = UITheme.JADE_COLOR
	accent.custom_minimum_size = Vector2(6.0, TOAST_HEIGHT - 24.0)
	row.add_child(accent)
	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(_label)
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_show_next)
	add_child(_timer)
	EventBus.toast_requested.connect(_on_toast_requested)
	get_viewport().size_changed.connect(_layout_toast)
	_layout_toast()

func _layout_toast() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var safe_area: Rect2 = UITheme.safe_area_rect(viewport_size)
	var center_shift: float = safe_area.get_center().x - viewport_size.x * 0.5
	_toast_width = minf(TOAST_WIDTH, maxf(240.0, safe_area.size.x - 32.0))
	_panel.custom_minimum_size = Vector2(_toast_width, TOAST_HEIGHT)
	_label.custom_minimum_size = Vector2(_toast_width - 42.0, TOAST_HEIGHT - 24.0)
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.0
	_panel.anchor_bottom = 0.0
	_panel.offset_left = center_shift - _toast_width * 0.5
	_panel.offset_right = center_shift + _toast_width * 0.5
	_target_top = safe_area.position.y + SAFE_TOP_MARGIN
	if not _showing:
		_panel.offset_top = _target_top
		_panel.offset_bottom = _target_top + TOAST_HEIGHT

func _on_toast_requested(message: String) -> void:
	_messages.append(message)
	if not _showing:
		_show_next()

func _show_next() -> void:
	if _messages.is_empty():
		_showing = false
		_panel.visible = false
		return
	_showing = true
	_label.text = _messages.pop_front()
	if _toast_tween != null:
		_toast_tween.kill()
	_panel.visible = true
	_panel.modulate.a = 0.0
	_panel.offset_top = _target_top - SLIDE_DISTANCE
	_panel.offset_bottom = _target_top + TOAST_HEIGHT - SLIDE_DISTANCE
	_toast_tween = create_tween()
	_toast_tween.set_parallel(true)
	_toast_tween.tween_property(_panel, "modulate:a", 1.0, 0.18)
	_toast_tween.tween_property(_panel, "offset_top", _target_top, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_toast_tween.tween_property(_panel, "offset_bottom", _target_top + TOAST_HEIGHT, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_timer.start(DISPLAY_SECONDS)
