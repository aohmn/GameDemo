class_name FishingControls
extends Control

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
	var row: HBoxContainer = HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	row.add_theme_constant_override("separation", 16)
	add_child(row)

	_bag_btn = _make_button("BAG", Vector2(72.0, 72.0))
	_bag_btn.pressed.connect(func() -> void: bag_requested.emit())
	row.add_child(_bag_btn)

	_cancel_btn = _make_button("CANCEL", Vector2(72.0, 72.0))
	_cancel_btn.pressed.connect(func() -> void: cancel_pressed.emit())
	row.add_child(_cancel_btn)

	_primary_btn = _make_button("CAST", Vector2(104.0, 104.0))
	_primary_btn.button_down.connect(_on_primary_down)
	_primary_btn.button_up.connect(_on_primary_up)
	row.add_child(_primary_btn)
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


func _make_button(label: String, min_size: Vector2) -> Button:
	var btn: Button = Button.new()
	btn.text = label
	btn.custom_minimum_size = min_size
	btn.focus_mode = Control.FOCUS_NONE
	return btn
