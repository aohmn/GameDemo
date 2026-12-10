extends CanvasLayer

const MapAPIClass = preload("res://modules/map/api/map_api.gd")
const OceanMapView = preload("res://modules/base/presentation/bridge/ocean_map_view.gd")

var _map_api: MapAPI = MapAPIClass.new()
var _map_view: BaseOceanMapView
var _selected_label: Label
var _description_label: Label
var _status_label: Label

func _ready() -> void:
    _build_console()

func _build_console() -> void:
    var root := Control.new()
    root.set_anchors_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    var panel := PanelContainer.new()
    panel.position = Vector2(24.0, 24.0)
    panel.custom_minimum_size = Vector2(390.0, 0.0)
    root.add_child(panel)
    panel.visible = false
    var map_button := Button.new()
    map_button.text = "OCEAN MAP"
    map_button.position = Vector2(24.0, 24.0)
    map_button.custom_minimum_size = Vector2(132.0, 48.0)
    map_button.pressed.connect(_toggle_panel.bind(panel))
    root.add_child(map_button)
    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 8)
    panel.add_child(layout)
    var heading := Label.new()
    heading.text = "COMMAND CENTER  /  OCEAN MAP"
    heading.add_theme_font_size_override("font_size", 20)
    layout.add_child(heading)
    var note := Label.new()
    note.text = "Chạm vào điểm sáng trên bản đồ để chọn ngư trường."
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    layout.add_child(note)
    _map_view = OceanMapView.new()
    _map_view.spot_tapped.connect(_on_spot_pressed)
    layout.add_child(_map_view)
    _map_view.set_spots(_get_spots(), _map_api.get_selected_location_id())
    var spot_list := HFlowContainer.new()
    spot_list.add_theme_constant_override("h_separation", 5)
    spot_list.add_theme_constant_override("v_separation", 5)
    layout.add_child(spot_list)
    for spot: Dictionary in _get_spots():
        var spot_id := String(spot.get("id", ""))
        var button := Button.new()
        button.text = String(spot.get("name", ""))
        button.custom_minimum_size = Vector2(112.0, 42.0)
        button.pressed.connect(_on_spot_pressed.bind(spot_id))
        spot_list.add_child(button)
    _selected_label = Label.new()
    _selected_label.add_theme_font_size_override("font_size", 18)
    layout.add_child(_selected_label)
    _description_label = Label.new()
    _description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    layout.add_child(_description_label)
    _status_label = Label.new()
    _status_label.text = "BẢN ĐỒ — dữ liệu từ MAP API"
    _status_label.modulate = Color(0.45, 0.9, 0.72, 1.0)
    layout.add_child(_status_label)
    var sail_button := Button.new()
    sail_button.text = "RA KHƠI"
    sail_button.custom_minimum_size = Vector2(180.0, 52.0)
    sail_button.pressed.connect(_on_sail_pressed)
    layout.add_child(sail_button)
    _on_spot_pressed(_map_api.get_selected_location_id())

func _toggle_panel(panel: PanelContainer) -> void:
    panel.visible = not panel.visible

func _get_spots() -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    for location: MapLocationSnapshot in _map_api.get_locations():
        result.append({
            "id": location.id,
            "name": location.display_name,
            "description": location.description,
            "map_position": location.map_position
        })
    return result

func _on_spot_pressed(spot_id: String) -> void:
    var location: MapLocationSnapshot = _map_api.select_location(spot_id)
    if location == null:
        _status_label.text = "Không tìm thấy khu vực."
        return
    _map_view.set_selected(spot_id)
    _selected_label.text = "ĐANG CHỌN: " + location.display_name
    _description_label.text = location.description
    _status_label.text = "Đã chọn ID: " + spot_id + "  |  MAP API"

func _on_sail_pressed() -> void:
    var scene_error: Error = get_tree().change_scene_to_file("res://modules/map/api/map_overview.tscn")
    if scene_error != OK:
        _status_label.text = "Không thể ra khơi. Lỗi: " + str(scene_error)
