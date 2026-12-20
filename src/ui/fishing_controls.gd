class_name FishingControls
extends HBoxContainer

signal cast_hold_started()
signal cast_hold_released()
signal reel_pressed()
signal reel_released()
signal cancel_pressed()
signal bag_requested()

var _phase: int = 0
var _primary_btn: Button
var _cancel_btn: Button
var _bag_btn: Button


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_END
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 16)

	_bag_btn = _make_styled_button("BAG", Vector2(76.0, 76.0), Color(0.22, 0.2, 0.32, 0.88))
	_bag_btn.pressed.connect(func() -> void: bag_requested.emit())
	add_child(_bag_btn)

	_cancel_btn = _make_styled_button("X", Vector2(76.0, 76.0), Color(0.68, 0.25, 0.24, 0.9))
	_cancel_btn.pressed.connect(func() -> void: cancel_pressed.emit())
	add_child(_cancel_btn)

	_primary_btn = _make_styled_button("CAST", Vector2(108.0, 108.0), Color(0.86, 0.56, 0.2, 0.95))
	_primary_btn.add_theme_font_size_override("font_size", 22)
	_primary_btn.button_down.connect(_on_primary_down)
	_primary_btn.button_up.connect(_on_primary_up)
	add_child(_primary_btn)
	set_fishing_mode(0)


func set_fishing_mode(phase: int) -> void:
	_phase = phase
	if _primary_btn == null:
		return
	match phase:
		0: _primary_btn.text = "CAST"
		1: _primary_btn.text = "RELEASE"
		3: _primary_btn.text = "WAIT"
		4: _primary_btn.text = "HOOK!"
		5: _primary_btn.text = "REEL"
		_: _primary_btn.text = "CAST"
	if _cancel_btn != null:
		_cancel_btn.visible = phase in [1, 2, 3, 4, 5]


func _on_primary_down() -> void:
	if _phase == 0:
		cast_hold_started.emit()
	elif _phase == 4 or _phase == 5:
		reel_pressed.emit()


func _on_primary_up() -> void:
	if _phase == 1:
		cast_hold_released.emit()
	elif _phase == 5:
		reel_released.emit()


func _make_styled_button(label: String, min_size: Vector2, bg: Color) -> Button:
	var btn: Button = Button.new()
	btn.text = label
	btn.custom_minimum_size = min_size
	btn.size_flags_vertical = Control.SIZE_SHRINK_END
	btn.focus_mode = Control.FOCUS_NONE
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = Color(0.96, 0.92, 0.82, 0.85)
	style.set_border_width_all(3)
	style.set_corner_radius_all(20)
	btn.add_theme_stylebox_override("normal", style)
	var pressed_style: StyleBoxFlat = style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = bg.darkened(0.18)
	btn.add_theme_stylebox_override("pressed", pressed_style)
	btn.add_theme_stylebox_override("hover", style)
	return btn
