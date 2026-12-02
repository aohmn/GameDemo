extends Control

const PANEL_POSITION: Vector2 = Vector2(24.0, 24.0)

var _progress: ProgressBar
var _value_label: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	EventBus.cultivation_changed.connect(_on_cultivation_changed)

func _build_ui() -> void:
	var panel: PanelContainer = PanelContainer.new()
	panel.position = PANEL_POSITION
	add_child(panel)
	var layout: VBoxContainer = VBoxContainer.new()
	panel.add_child(layout)
	var title: Label = Label.new()
	title.text = "Cultivation"
	layout.add_child(title)
	_value_label = Label.new()
	layout.add_child(_value_label)
	_progress = ProgressBar.new()
	_progress.custom_minimum_size = Vector2(220.0, 18.0)
	_progress.min_value = 0.0
	_progress.max_value = 100.0
	_progress.show_percentage = false
	layout.add_child(_progress)
	_on_cultivation_changed(0.0, 100.0)

func _on_cultivation_changed(total: float, threshold: float) -> void:
	if _progress == null:
		return
	_progress.max_value = maxf(threshold, 1.0)
	_progress.value = clampf(total, 0.0, _progress.max_value)
	_value_label.text = "%s / %s" % [str(snappedf(total, 0.1)), str(snappedf(threshold, 0.1))]
