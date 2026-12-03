extends VBoxContainer

const BREAKTHROUGH_LABEL: String = "Đột phá"

var _realm_label: Label
var _progress: ProgressBar
var _value_label: Label
var _breakthrough_button: Button

func _ready() -> void:
	var title: Label = Label.new()
	title.text = "Cảnh giới"
	add_child(title)
	_realm_label = Label.new()
	add_child(_realm_label)
	_value_label = Label.new()
	add_child(_value_label)
	_progress = ProgressBar.new()
	_progress.custom_minimum_size = Vector2(360.0, 28.0)
	_progress.show_percentage = false
	add_child(_progress)
	_breakthrough_button = Button.new()
	_breakthrough_button.text = BREAKTHROUGH_LABEL
	_breakthrough_button.custom_minimum_size = Vector2(180.0, 64.0)
	_breakthrough_button.pressed.connect(_on_breakthrough_pressed)
	add_child(_breakthrough_button)
	EventBus.cultivation_state_changed.connect(_on_state_changed)

func _on_state_changed(
	realm_name: String, realm_rank: int, total: float, threshold: float, can_breakthrough: bool
) -> void:
	_realm_label.text = "%s · Cảnh giới %d" % [realm_name, realm_rank]
	_value_label.text = "%s / %s" % [str(snappedf(total, 0.1)), str(snappedf(threshold, 0.1))]
	_progress.max_value = maxf(threshold, 1.0)
	_progress.value = clampf(total, 0.0, _progress.max_value)
	_breakthrough_button.disabled = not can_breakthrough

func _on_breakthrough_pressed() -> void:
	EventBus.breakthrough_requested.emit()
