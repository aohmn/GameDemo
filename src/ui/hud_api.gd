class_name HudAPI
extends CanvasLayer

signal move_changed(dir: Vector2)
signal cast_hold_started()
signal cast_hold_released()
signal reel_pressed()
signal reel_released()
signal cancel_pressed()
signal bag_requested()
signal pause_requested()

const VIRTUAL_JOYSTICK_SCRIPT: GDScript = preload("res://src/ui/virtual_joystick.gd")

var _safe_area: SafeAreaMargin
var _joystick: Control
var _controls: FishingControls
var _gauge: TensionGauge
var _catch_popup: CatchPopup
var _charge_bar: ProgressBar
var _toast_label: Label
var _pause_panel: PanelContainer


func _ready() -> void:
	_safe_area = SafeAreaMargin.new()
	add_child(_safe_area)

	var root: Control = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_area.add_child(root)

	_joystick = VIRTUAL_JOYSTICK_SCRIPT.new() as Control
	_joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_joystick.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_joystick.connect(&"move_changed", _on_move_changed)
	root.add_child(_joystick)

	_controls = FishingControls.new()
	_controls.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_controls.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_controls.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_controls.cast_hold_started.connect(func() -> void: cast_hold_started.emit())
	_controls.cast_hold_released.connect(func() -> void: cast_hold_released.emit())
	_controls.reel_pressed.connect(func() -> void: reel_pressed.emit())
	_controls.reel_released.connect(func() -> void: reel_released.emit())
	_controls.cancel_pressed.connect(func() -> void: cancel_pressed.emit())
	_controls.bag_requested.connect(func() -> void: bag_requested.emit())
	root.add_child(_controls)

	_gauge = TensionGauge.new()
	_gauge.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_gauge.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_gauge.visible = false
	root.add_child(_gauge)

	_charge_bar = ProgressBar.new()
	_charge_bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_charge_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_charge_bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_charge_bar.custom_minimum_size = Vector2(220.0, 18.0)
	_charge_bar.max_value = 1.0
	_charge_bar.show_percentage = false
	_charge_bar.visible = false
	root.add_child(_charge_bar)

	var pause_btn: Button = Button.new()
	pause_btn.text = "||"
	pause_btn.custom_minimum_size = Vector2(72.0, 72.0)
	pause_btn.focus_mode = Control.FOCUS_NONE
	pause_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause_btn.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	pause_btn.pressed.connect(func() -> void: pause_requested.emit())
	root.add_child(pause_btn)

	_catch_popup = CatchPopup.new()
	_catch_popup.set_anchors_preset(Control.PRESET_CENTER)
	_catch_popup.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_catch_popup.grow_vertical = Control.GROW_DIRECTION_BOTH
	root.add_child(_catch_popup)

	_toast_label = Label.new()
	_toast_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	root.add_child(_toast_label)

	_pause_panel = PanelContainer.new()
	_pause_panel.set_anchors_preset(Control.PRESET_CENTER)
	_pause_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_pause_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_pause_panel.visible = false
	var pause_lbl: Label = Label.new()
	pause_lbl.text = "PAUSED"
	_pause_panel.add_child(pause_lbl)
	root.add_child(_pause_panel)


func set_fishing_mode(phase: int) -> void:
	_controls.set_fishing_mode(phase)
	_charge_bar.visible = phase == 1
	_gauge.visible = phase == 5


func update_charge(ratio: float) -> void:
	_charge_bar.value = clampf(ratio, 0.0, 1.0)


func update_tension(ratio: float, warning: bool) -> void:
	_gauge.update_tension(ratio, warning)


func update_progress(ratio: float) -> void:
	_gauge.update_progress(ratio)


func show_catch_popup(fish_name: String, weight_g: int, is_new: bool, is_record: bool) -> void:
	_catch_popup.show_result(fish_name, weight_g, is_new, is_record)


func show_toast(message: String) -> void:
	_toast_label.text = message


func toggle_pause_menu(is_visible: bool) -> void:
	_pause_panel.visible = is_visible


func _on_move_changed(dir: Vector2) -> void:
	move_changed.emit(dir)
