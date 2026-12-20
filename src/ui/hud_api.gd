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

const JOYSTICK_SCRIPT: GDScript = preload("res://src/ui/virtual_joystick.gd")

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
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_safe_area.add_child(root)

	_joystick = JOYSTICK_SCRIPT.new() as Control
	_joystick.connect(&"move_changed", _on_move_changed)
	root.add_child(_joystick)
	_anchor_corner(_joystick, 0.0, 1.0, 0.0, -180.0, 180.0, 0.0)

	_controls = FishingControls.new()
	_controls.cast_hold_started.connect(func() -> void: cast_hold_started.emit())
	_controls.cast_hold_released.connect(func() -> void: cast_hold_released.emit())
	_controls.reel_pressed.connect(func() -> void: reel_pressed.emit())
	_controls.reel_released.connect(func() -> void: reel_released.emit())
	_controls.cancel_pressed.connect(func() -> void: cancel_pressed.emit())
	_controls.bag_requested.connect(func() -> void: bag_requested.emit())
	root.add_child(_controls)
	_anchor_corner(_controls, 1.0, 1.0, -300.0, -120.0, 0.0, 0.0)

	var pause_btn: Button = Button.new()
	pause_btn.text = "||"
	pause_btn.custom_minimum_size = Vector2(72.0, 72.0)
	pause_btn.focus_mode = Control.FOCUS_NONE
	var pstyle: StyleBoxFlat = StyleBoxFlat.new()
	pstyle.bg_color = Color(0.16, 0.14, 0.24, 0.85)
	pstyle.border_color = Color(0.95, 0.92, 0.82, 0.75)
	pstyle.set_border_width_all(2)
	pstyle.set_corner_radius_all(16)
	pause_btn.add_theme_stylebox_override("normal", pstyle)
	pause_btn.add_theme_stylebox_override("hover", pstyle)
	pause_btn.pressed.connect(func() -> void: pause_requested.emit())
	root.add_child(pause_btn)
	_anchor_corner(pause_btn, 1.0, 0.0, -72.0, 0.0, 0.0, 72.0)

	_gauge = TensionGauge.new()
	_gauge.visible = false
	root.add_child(_gauge)
	_anchor_corner(_gauge, 0.5, 0.0, -140.0, 8.0, 140.0, 56.0)

	_charge_bar = ProgressBar.new()
	_charge_bar.max_value = 1.0
	_charge_bar.show_percentage = false
	_charge_bar.visible = false
	root.add_child(_charge_bar)
	_anchor_corner(_charge_bar, 0.5, 1.0, -110.0, -40.0, 110.0, -16.0)

	_catch_popup = CatchPopup.new()
	root.add_child(_catch_popup)
	_anchor_corner(_catch_popup, 0.5, 0.5, -150.0, -80.0, 150.0, 80.0)

	_toast_label = Label.new()
	_toast_label.add_theme_color_override("font_outline_color", Color(0.1, 0.08, 0.15, 1.0))
	_toast_label.add_theme_constant_override("outline_size", 4)
	root.add_child(_toast_label)
	_anchor_corner(_toast_label, 0.0, 0.0, 8.0, 8.0, 320.0, 44.0)

	_pause_panel = PanelContainer.new()
	_pause_panel.visible = false
	var pause_lbl: Label = Label.new()
	pause_lbl.text = "PAUSED"
	pause_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pause_panel.add_child(pause_lbl)
	root.add_child(_pause_panel)
	_anchor_corner(_pause_panel, 0.5, 0.5, -110.0, -50.0, 110.0, 50.0)


func _anchor_corner(ctrl: Control, ax: float, ay: float, ol: float, ot: float, or_: float, ob: float) -> void:
	ctrl.anchor_left = ax
	ctrl.anchor_right = ax
	ctrl.anchor_top = ay
	ctrl.anchor_bottom = ay
	ctrl.offset_left = ol
	ctrl.offset_top = ot
	ctrl.offset_right = or_
	ctrl.offset_bottom = ob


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
