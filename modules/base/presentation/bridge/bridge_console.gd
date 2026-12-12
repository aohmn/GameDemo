extends CanvasLayer

const MapAPIClass = preload("res://modules/map/api/map_api.gd")
const OceanMapView = preload("res://modules/base/presentation/bridge/ocean_map_view.gd")
const DEFAULT_BERTH_ID: StringName = &"marina_berth_0"
const DOCK_POSITION: Vector3 = Vector3(29.0, -3.35, 0.0)
const DOCK_INTERACTION_RADIUS: float = 8.0

var _map_api: MapAPI = MapAPIClass.new()
var _map_view: BaseOceanMapView
var _selected_label: Label
var _description_label: Label
var _status_label: Label
var _player: Node3D
var _base_api: BaseAPI
var _dock_button: Button
var _board_button: Button

func _ready() -> void:
    _player = get_parent().get_node_or_null("PlayerCharacter") as Node3D
    _base_api = get_parent().get_node_or_null("BaseAPI") as BaseAPI
    _build_console()

func _process(_delta: float) -> void:
    if _base_api == null or _dock_button == null:
        return
    var in_dock_range: bool = _base_api.is_player_near_berth(DEFAULT_BERTH_ID)
    _dock_button.visible = in_dock_range
    if _board_button != null:
        _board_button.visible = in_dock_range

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
    _dock_button = Button.new()
    _dock_button.text = "RA KHƠI"
    _dock_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    _dock_button.position = Vector2(-220.0, -92.0)
    _dock_button.custom_minimum_size = Vector2(180.0, 56.0)
    _dock_button.visible = false
    _dock_button.pressed.connect(_on_sail_pressed)
    root.add_child(_dock_button)
    _board_button = Button.new()
    _board_button.text = "LÊN THUYỀN"
    _board_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    _board_button.position = Vector2(-220.0, -156.0)
    _board_button.custom_minimum_size = Vector2(180.0, 56.0)
    _board_button.visible = false
    _board_button.pressed.connect(_on_board_pressed)
    root.add_child(_board_button)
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

func _on_board_pressed() -> void:
    if _base_api == null:
        return
    var dock_position: Vector3 = _base_api.get_disembark_position(DEFAULT_BERTH_ID)
    if not _base_api.request_boarding(DEFAULT_BERTH_ID, dock_position):
        if _status_label != null:
            _status_label.text = "Không thể lên thuyền tại vị trí hiện tại."
