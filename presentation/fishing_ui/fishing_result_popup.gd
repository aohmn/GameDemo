extends PanelContainer
## Popup kết quả câu cá (thành công/thất bại), tự ẩn sau vài giây.

const THEME_UTIL: Script = preload("res://presentation/fishing_ui/fishing_ui_theme.gd")
const SHOW_SECONDS: float = 3.0

var _title: Label
var _desc: Label
var _timer: float = 0.0


func _ready() -> void:
	anchor_left = 0.5
	anchor_top = 0.5
	anchor_right = 0.5
	anchor_bottom = 0.5
	offset_left = -170.0
	offset_top = -56.0
	offset_right = 170.0
	offset_bottom = 56.0
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	add_child(vbox)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 16)
	vbox.add_child(_title)

	_desc = Label.new()
	_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc.custom_minimum_size = Vector2(310.0, 0.0)
	_desc.add_theme_font_size_override("font_size", 12)
	vbox.add_child(_desc)


func _process(delta: float) -> void:
	if not visible:
		return
	_timer -= delta
	if _timer <= 0.0:
		visible = false


func show_result(title: String, desc: String, bg_col: Color) -> void:
	add_theme_stylebox_override("panel", THEME_UTIL.make_box(
		Color(bg_col.r * 0.4, bg_col.g * 0.4, bg_col.b * 0.4, 0.95),
		Color(0.85, 0.70, 0.28), 2, 8
	))
	_title.text = title
	_desc.text = desc
	visible = true
	_timer = SHOW_SECONDS
