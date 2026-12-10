extends Control
class_name BaseOceanMapView

signal spot_tapped(spot_id: String)

var _spots: Array[Dictionary] = []
var _selected_id: String = "harbor"

func _ready() -> void:
    custom_minimum_size = Vector2(340.0, 210.0)
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func set_spots(spots: Array[Dictionary], selected_id: String) -> void:
    _spots = spots
    _selected_id = selected_id
    queue_redraw()

func set_selected(spot_id: String) -> void:
    _selected_id = spot_id
    queue_redraw()

func _draw() -> void:
    var area := Rect2(Vector2.ZERO, size)
    draw_rect(area, Color(0.015, 0.12, 0.19, 1.0), true)
    for index in range(1, 8):
        var x := size.x * float(index) / 8.0
        draw_line(Vector2(x, 0), Vector2(x, size.y), Color(0.12, 0.32, 0.38, 0.45), 1.0)
    for index in range(1, 5):
        var y := size.y * float(index) / 5.0
        draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.12, 0.32, 0.38, 0.45), 1.0)
    _draw_land()
    for spot: Dictionary in _spots:
        var point := _point_for(spot)
        var spot_id := String(spot.get("id", ""))
        var active := spot_id == _selected_id
        draw_circle(point, 9.0 if active else 6.0, Color(1.0, 0.78, 0.32, 1.0) if active else Color(0.3, 0.9, 0.88, 1.0))
        draw_arc(point, 13.0 if active else 8.0, 0.0, TAU, 24, Color(1.0, 0.9, 0.58, 0.9), 2.0)
    draw_string(get_theme_default_font(), Vector2(10, 18), "OCEAN SECTOR MAP  /  DEMO", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.65, 0.9, 0.92, 1.0))

func _draw_land() -> void:
    var land := Color(0.18, 0.34, 0.29, 1.0)
    draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(size.x * 0.24, 0), Vector2(size.x * 0.29, size.y * 0.18), Vector2(size.x * 0.18, size.y * 0.34), Vector2(0, size.y * 0.28)]), land)
    draw_colored_polygon(PackedVector2Array([Vector2(size.x * 0.76, size.y * 0.62), Vector2(size.x, size.y * 0.48), Vector2(size.x, size.y), Vector2(size.x * 0.83, size.y), Vector2(size.x * 0.69, size.y * 0.82)]), land)
    draw_colored_polygon(PackedVector2Array([Vector2(size.x * 0.42, size.y * 0.38), Vector2(size.x * 0.52, size.y * 0.32), Vector2(size.x * 0.58, size.y * 0.4), Vector2(size.x * 0.53, size.y * 0.49), Vector2(size.x * 0.44, size.y * 0.48)]), Color(0.25, 0.43, 0.34, 1.0))

func _point_for(spot: Dictionary) -> Vector2:
    var normalized: Vector2 = spot.get("map_position", Vector2(0.5, 0.5))
    return Vector2(20.0 + normalized.x * (size.x - 40.0), 24.0 + normalized.y * (size.y - 48.0))

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch and event.pressed:
        _select_nearest(event.position)
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        _select_nearest(event.position)

func _select_nearest(position: Vector2) -> void:
    var nearest_id := ""
    var nearest_distance := 30.0
    for spot: Dictionary in _spots:
        var distance := position.distance_to(_point_for(spot))
        if distance < nearest_distance:
            nearest_distance = distance
            nearest_id = String(spot.get("id", ""))
    if not nearest_id.is_empty():
        spot_tapped.emit(nearest_id)
