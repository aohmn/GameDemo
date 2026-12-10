extends CanvasLayer

const MapMockAPI = preload("res://modules/base/adapters/map_mock_api.gd")

var _map_api: BaseMapMockAPI = MapMockAPI.new()
var _selected_label: Label
var _description_label: Label
var _status_label: Label

func _ready() -> void:
	_build_console()

func _build_console() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var panel := PanelContainer.new()
	panel.position = Vector2(24.0, 24.0)
	panel.custom_minimum_size = Vector2(390.0, 0.0)
	root.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	panel.add_child(layout)

	var heading := Label.new()
	heading.text = "COMMAND CENTER  /  OCEAN MAP"
	heading.add_theme_font_size_override("font_size", 22)
	layout.add_child(heading)

	var note := Label.new()
	note.text = "Chọn khu vực biển để xem thông tin chuyến câu."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(note)

	var spot_list := VBoxContainer.new()
	spot_list.add_theme_constant_override("separation", 5)
	layout.add_child(spot_list)

	for spot: Dictionary in _map_api.get_spots():
		var spot_id := String(spot.get("id", ""))
		var spot_name := String(spot.get("name", ""))
		var button := Button.new()
		button.text = spot_name
		button.custom_minimum_size = Vector2(0.0, 48.0)
		button.pressed.connect(_on_spot_pressed.bind(spot_id))
		spot_list.add_child(button)

	_selected_label = Label.new()
	_selected_label.add_theme_font_size_override("font_size", 20)
	layout.add_child(_selected_label)

	_description_label = Label.new()
	_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(_description_label)

	_status_label = Label.new()
	_status_label.text = "DEMO: dữ liệu bản đồ tạm thời"
	_status_label.modulate = Color(1.0, 0.78, 0.35, 1.0)
	layout.add_child(_status_label)

	_on_spot_pressed(_map_api.get_selected_spot_id())

func _on_spot_pressed(spot_id: String) -> void:
	var spot := _map_api.select_spot(spot_id)
	if spot.is_empty():
		_status_label.text = "Không tìm thấy khu vực."
		return
	_selected_label.text = "ĐANG CHỌN: " + String(spot.get("name", ""))
	_description_label.text = String(spot.get("description", ""))
	_status_label.text = "Đã chọn ID: " + spot_id + "  |  API DEMO";
