extends Control

const HUD_TITLE: String = "Tu luyện"
const SAFE_MARGIN: float = 16.0

var _panel: PanelContainer
var _progress: ProgressBar
var _value_label: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	EventBus.cultivation_changed.connect(_on_cultivation_changed)
	get_viewport().size_changed.connect(_layout_panel)
	_layout_panel()

func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(280.0, 120.0)
	add_child(_panel)
	var layout: VBoxContainer = VBoxContainer.new()
	_panel.add_child(layout)
	var title: Label = Label.new()
	title.text = HUD_TITLE
	layout.add_child(title)
	_value_label = Label.new()
	layout.add_child(_value_label)
	_progress = ProgressBar.new()
	_progress.custom_minimum_size = Vector2(240.0, 22.0)
	_progress.min_value = 0.0
	_progress.max_value = 100.0
	_progress.show_percentage = false
	layout.add_child(_progress)
	_on_cultivation_changed(0.0, 100.0)

func _layout_panel() -> void:
	var safe_area: Rect2 = UITheme.safe_area_rect(get_viewport_rect().size)
	_panel.anchor_left = 0.0
	_panel.anchor_top = 0.0
	_panel.anchor_right = 0.0
	_panel.anchor_bottom = 0.0
	_panel.offset_left = safe_area.position.x + SAFE_MARGIN
	_panel.offset_top = safe_area.position.y + SAFE_MARGIN
	_panel.offset_right = safe_area.position.x + SAFE_MARGIN + 280.0
	_panel.offset_bottom = safe_area.position.y + SAFE_MARGIN + 120.0

func _on_cultivation_changed(total: float, threshold: float) -> void:
	if _progress == null:
		return
	_progress.max_value = maxf(threshold, 1.0)
	_progress.value = clampf(total, 0.0, _progress.max_value)
	_value_label.text = "%s / %s" % [str(snappedf(total, 0.1)), str(snappedf(threshold, 0.1))]
