extends Control

const BUTTON_SIZE: float = 112.0
const SAFE_MARGIN: float = 20.0

var _button: Button
var _offers: Dictionary = {}
var _selected_source: Node
var _selected_action_id: StringName = &""

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_button = Button.new()
	_button.custom_minimum_size = Vector2(BUTTON_SIZE, BUTTON_SIZE)
	_button.visible = false
	_button.mouse_filter = Control.MOUSE_FILTER_STOP
	var round_style: StyleBoxFlat = StyleBoxFlat.new()
	round_style.bg_color = UITheme.JADE_COLOR.darkened(0.35)
	round_style.border_color = UITheme.JADE_COLOR
	round_style.set_border_width_all(3)
	round_style.set_corner_radius_all(int(BUTTON_SIZE * 0.5))
	round_style.set_content_margin_all(4)
	_button.add_theme_stylebox_override("normal", round_style)
	_button.add_theme_stylebox_override("hover", round_style)
	_button.add_theme_stylebox_override("pressed", round_style)
	_button.pressed.connect(_on_pressed)
	add_child(_button)
	EventBus.context_action_offered.connect(_on_action_offered)
	EventBus.context_action_cleared.connect(_on_action_cleared)
	get_viewport().size_changed.connect(_layout_button)
	_layout_button()

func _layout_button() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var safe_area: Rect2 = UITheme.safe_area_rect(viewport_size)
	var right_margin: float = viewport_size.x - safe_area.end.x
	var bottom_margin: float = viewport_size.y - safe_area.end.y
	_button.anchor_left = 1.0
	_button.anchor_top = 1.0
	_button.anchor_right = 1.0
	_button.anchor_bottom = 1.0
	_button.offset_left = -(right_margin + SAFE_MARGIN + BUTTON_SIZE)
	_button.offset_right = -(right_margin + SAFE_MARGIN)
	_button.offset_top = -(bottom_margin + SAFE_MARGIN + BUTTON_SIZE)
	_button.offset_bottom = -(bottom_margin + SAFE_MARGIN)

func _on_action_offered(source: Node, action_id: StringName, label: String, priority: int) -> void:
	if not is_instance_valid(source):
		return
	_offers[source] = {"action_id": action_id, "label": label, "priority": priority}
	_refresh_button()

func _on_action_cleared(source: Node) -> void:
	_offers.erase(source)
	_refresh_button()

func _refresh_button() -> void:
	_selected_source = null
	_selected_action_id = &""
	var selected_label: String = ""
	var best_priority: int = -2147483648
	for source_value: Variant in _offers.keys():
		var source: Node = source_value as Node
		if not is_instance_valid(source):
			_offers.erase(source_value)
			continue
		var offer: Dictionary = _offers[source]
		var priority: int = int(offer["priority"])
		if priority > best_priority:
			best_priority = priority
			_selected_source = source
			_selected_action_id = StringName(offer["action_id"])
			selected_label = String(offer["label"])
	_button.visible = _selected_source != null
	_button.text = selected_label

func _on_pressed() -> void:
	if is_instance_valid(_selected_source) and _selected_action_id != &"":
		EventBus.context_action_pressed.emit(_selected_action_id, _selected_source)
