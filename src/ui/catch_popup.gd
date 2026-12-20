class_name CatchPopup
extends PanelContainer

var _title_label: Label
var _weight_label: Label
var _badge_label: Label
var _close_btn: Button


func _ready() -> void:
	visible = false
	custom_minimum_size = Vector2(300.0, 160.0)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	add_child(box)

	_title_label = Label.new()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title_label)

	_weight_label = Label.new()
	_weight_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_weight_label)

	_badge_label = Label.new()
	_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_badge_label)

	_close_btn = Button.new()
	_close_btn.text = "OK"
	_close_btn.custom_minimum_size = Vector2(120.0, 48.0)
	_close_btn.focus_mode = Control.FOCUS_NONE
	_close_btn.pressed.connect(func() -> void: visible = false)
	box.add_child(_close_btn)


func show_result(fish_name: String, weight_g: int, is_new: bool, is_record: bool) -> void:
	_title_label.text = fish_name
	_weight_label.text = "%d g" % weight_g
	var badges: Array[String] = []
	if is_new:
		badges.append("NEW")
	if is_record:
		badges.append("RECORD")
	_badge_label.text = " / ".join(badges)
	_badge_label.visible = not badges.is_empty()
	visible = true
