extends Control
## Hướng dẫn 6 bước cho người chơi mới (Presentation thuần, chuyển bước theo sự kiện).

signal tutorial_completed

const FISHING_EVENTS: Script = preload("res://core/contracts/fishing_events.gd")
const CULTIVATION_EVENTS: Script = preload("res://core/contracts/cultivation_events.gd")

const STEPS: Array[String] = [
	"Bước 1/6: Dùng joystick trái đi ra cuối cầu gỗ (gần điểm câu).",
	"Bước 2/6: Bấm nút Thả Cần ở góc phải để quăng mồi.",
	"Bước 3/6: Chờ phao động rồi bấm GIẬT CẦN! thật nhanh.",
	"Bước 4/6: Dùng joystick phải điều hướng cần ngược hướng cá bơi.",
	"Bước 5/6: Mở Túi Cá ở góc trên phải, chọn cá và bấm Hấp thu.",
	"Bước 6/6: Xem thanh Tu Vi ở góc trên trái để theo dõi cảnh giới.",
]

var _step_index: int = 0
var _completed: bool = false
var _panel: PanelContainer
var _title_label: Label
var _desc_label: Label
var _btn_skip: Button
var _btn_done: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	_subscribe_events()
	visible = false


func start_tutorial(force: bool = false) -> void:
	if _completed and not force:
		visible = false
		return
	_completed = false
	_step_index = 0
	visible = true
	_refresh_step()


func set_completed_from_save(done: bool) -> void:
	_completed = done
	if done:
		visible = false


func get_current_step() -> int:
	return _step_index


func is_completed() -> bool:
	return _completed


func notify_near_spot(near: bool) -> void:
	if visible and not _completed and near and _step_index == 0:
		_advance_to(1)


func notify_inventory_absorbed() -> void:
	if visible and not _completed and _step_index == 4:
		_advance_to(5)


func notify_cultivation_viewed() -> void:
	if visible and not _completed and _step_index == 5:
		_finish_tutorial()


func skip_tutorial() -> void:
	_finish_tutorial()


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.25
	_panel.anchor_right = 0.75
	_panel.anchor_top = 0.0
	_panel.anchor_bottom = 0.0
	_panel.offset_left = 0.0
	_panel.offset_right = 0.0
	_panel.offset_top = 56.0
	_panel.offset_bottom = 132.0

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.12, 0.18, 0.90)
	style.border_color = Color(0.85, 0.72, 0.28, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(8)
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	_panel.add_child(hbox)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 2)
	hbox.add_child(text_col)

	_title_label = Label.new()
	_title_label.text = "Hướng Dẫn Tân Thủ"
	_title_label.add_theme_font_size_override("font_size", 13)
	_title_label.add_theme_color_override("font_color", Color(0.95, 0.82, 0.35))
	text_col.add_child(_title_label)

	_desc_label = Label.new()
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.add_theme_font_size_override("font_size", 14)
	text_col.add_child(_desc_label)

	var btn_col := VBoxContainer.new()
	btn_col.add_theme_constant_override("separation", 4)
	hbox.add_child(btn_col)

	_btn_done = Button.new()
	_btn_done.name = "BtnDoneTutorial"
	_btn_done.text = "Hoàn tất"
	_btn_done.custom_minimum_size = Vector2(88.0, 34.0)
	_btn_done.visible = false
	_btn_done.pressed.connect(_finish_tutorial)
	btn_col.add_child(_btn_done)

	_btn_skip = Button.new()
	_btn_skip.name = "BtnSkipTutorial"
	_btn_skip.text = "Bỏ qua"
	_btn_skip.custom_minimum_size = Vector2(88.0, 32.0)
	_btn_skip.pressed.connect(skip_tutorial)
	btn_col.add_child(_btn_skip)


func _refresh_step() -> void:
	if _desc_label == null:
		return
	var idx: int = clampi(_step_index, 0, STEPS.size() - 1)
	_desc_label.text = STEPS[idx]
	if _btn_done != null:
		_btn_done.visible = (idx == STEPS.size() - 1)


func _advance_to(next_step: int) -> void:
	if next_step > _step_index and next_step < STEPS.size():
		_step_index = next_step
		_refresh_step()


func _finish_tutorial() -> void:
	_completed = true
	visible = false
	tutorial_completed.emit()


func _subscribe_events() -> void:
	if not is_inside_tree():
		return
	var bus: Node = get_node_or_null("/root/EventBus")
	if bus == null or not bus.has_method("subscribe"):
		return
	bus.call("subscribe", FISHING_EVENTS.CAST_STARTED, Callable(self, "_on_cast_started"))
	bus.call("subscribe", FISHING_EVENTS.STATE_CHANGED, Callable(self, "_on_state_changed"))
	bus.call("subscribe", FISHING_EVENTS.FISH_CAUGHT, Callable(self, "_on_fish_caught"))
	bus.call("subscribe", CULTIVATION_EVENTS.EXP_GAINED, Callable(self, "_on_exp_gained"))


func _on_cast_started(_payload: Dictionary) -> void:
	if visible and not _completed and _step_index <= 1:
		_advance_to(2)


func _on_state_changed(payload: Dictionary) -> void:
	if not visible or _completed:
		return
	var to_state: String = str(payload.get("to_state", ""))
	if to_state in ["CASTING", "WAITING", "BITE"] and _step_index <= 1:
		_advance_to(2)
	elif to_state == "FIGHT" and _step_index <= 2:
		_advance_to(3)


func _on_fish_caught(_payload: Dictionary) -> void:
	if visible and not _completed and _step_index <= 3:
		_advance_to(4)


func _on_exp_gained(_payload: Dictionary) -> void:
	if visible and not _completed and _step_index == 4:
		_advance_to(5)
