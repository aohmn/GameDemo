extends Control

const BUTTON_SIZE: float = 112.0
const SAFE_MARGIN: float = 20.0
const FISH_ACTION_LABEL: String = "QUĂNG CÂU\nKÉO CÁ"

var _button: Button
var _offers: Dictionary = {}
var _selected_source: Node
var _selected_action_id: StringName = &""
var _pulse_tween: Tween
var _fishing_service: FishingModule
var _fishing_state: StringName = &"IDLE"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_button = Button.new()
	_button.custom_minimum_size = Vector2(BUTTON_SIZE, BUTTON_SIZE)
	_button.visible = false
	_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_button.pivot_offset = Vector2(BUTTON_SIZE, BUTTON_SIZE) * 0.5
	_button.add_theme_font_size_override("font_size", 16)
	_button.add_theme_color_override("font_color", UITheme.TEXT_COLOR)
	_button.add_theme_color_override("font_hover_color", UITheme.GOLD_COLOR)
	var normal: StyleBoxFlat = _make_action_style(UITheme.JADE_COLOR.darkened(0.32), UITheme.GOLD_COLOR)
	normal.shadow_color = Color(UITheme.JADE_COLOR, 0.28)
	normal.shadow_size = 9
	var hover: StyleBoxFlat = _make_action_style(UITheme.JADE_COLOR.darkened(0.16), UITheme.GOLD_COLOR)
	hover.shadow_color = Color(UITheme.GOLD_COLOR, 0.42)
	hover.shadow_size = 13
	var pressed: StyleBoxFlat = _make_action_style(UITheme.JADE_COLOR.darkened(0.48), UITheme.TEXT_COLOR)
	var disabled: StyleBoxFlat = _make_action_style(UITheme.DISABLED_COLOR.darkened(0.35), UITheme.DISABLED_COLOR)
	_button.add_theme_stylebox_override("normal", normal)
	_button.add_theme_stylebox_override("hover", hover)
	_button.add_theme_stylebox_override("pressed", pressed)
	_button.add_theme_stylebox_override("disabled", disabled)
	_button.pressed.connect(_on_pressed)
	_button.button_down.connect(_on_button_down)
	_button.button_up.connect(_on_button_up)
	add_child(_button)
	EventBus.context_action_offered.connect(_on_action_offered)
	EventBus.context_action_cleared.connect(_on_action_cleared)
	EventBus.fishing_state_changed.connect(_on_fishing_state_changed)
	call_deferred("_connect_fishing_service")
	get_viewport().size_changed.connect(_layout_button)
	_layout_button()


func _connect_fishing_service() -> void:
	_fishing_service = Registry.service(&"fishing") as FishingModule


func _make_action_style(background_color: Color, ring_color: Color) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = background_color
	style.border_color = ring_color
	style.set_border_width_all(3)
	style.set_corner_radius_all(int(BUTTON_SIZE * 0.5))
	style.set_content_margin_all(5)
	return style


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
	_button.text = FISH_ACTION_LABEL if _selected_action_id == &"fish" else "✦ " + selected_label
	if _button.visible:
		_start_pulse()
	else:
		_stop_pulse()


func _start_pulse() -> void:
	if _pulse_tween != null and _pulse_tween.is_running():
		return
	_button.scale = Vector2.ONE
	_pulse_tween = create_tween()
	_pulse_tween.set_loops()
	_pulse_tween.tween_property(_button, "scale", Vector2(1.045, 1.045), 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse_tween.tween_property(_button, "scale", Vector2.ONE, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _stop_pulse() -> void:
	if _pulse_tween != null:
		_pulse_tween.kill()
	_button.scale = Vector2.ONE


func _on_button_down() -> void:
	if _fishing_state == &"REELING" and _fishing_service != null:
		_fishing_service.set_reel_held(true)


func _on_button_up() -> void:
	if _fishing_service != null:
		_fishing_service.set_reel_held(false)


func _on_fishing_state_changed(state_name: StringName) -> void:
	_fishing_state = state_name
	if state_name != &"REELING" and _fishing_service != null:
		_fishing_service.set_reel_held(false)


func _on_pressed() -> void:
	if _fishing_state == &"REELING":
		return
	if is_instance_valid(_selected_source) and _selected_action_id != &"":
		EventBus.context_action_pressed.emit(_selected_action_id, _selected_source)
