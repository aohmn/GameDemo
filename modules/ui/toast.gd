extends Control

const DISPLAY_SECONDS: float = 2.0
const TOAST_WIDTH: float = 420.0
const TOAST_HEIGHT: float = 76.0
const SAFE_TOP_MARGIN: float = 20.0

var _panel: PanelContainer
var _label: Label
var _timer: Timer
var _messages: Array[String] = []
var _showing: bool = false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.custom_minimum_size = Vector2(TOAST_WIDTH, TOAST_HEIGHT)
	_panel.add_child(_label)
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
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.0
	_panel.anchor_bottom = 0.0
	_panel.offset_left = center_shift - TOAST_WIDTH * 0.5
	_panel.offset_right = center_shift + TOAST_WIDTH * 0.5
	_panel.offset_top = safe_area.position.y + SAFE_TOP_MARGIN
	_panel.offset_bottom = safe_area.position.y + SAFE_TOP_MARGIN + TOAST_HEIGHT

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
	_panel.visible = true
	_timer.start(DISPLAY_SECONDS)
