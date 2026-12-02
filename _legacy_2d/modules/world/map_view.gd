class_name MapView
extends Control

var _map_data: MapData

func set_map(map_data: MapData) -> void:
    _map_data = map_data
    queue_redraw()

func _draw() -> void:
    if _map_data == null:
        return
    draw_rect(Rect2(Vector2.ZERO, size), _map_data.bg_color, true)
    draw_rect(_map_data.water_rect, Color(0.12, 0.42, 0.68, 1.0), true)
    for spot: Vector2 in _map_data.fishing_spots:
        draw_circle(spot, 10.0, Color(1.0, 0.82, 0.25, 1.0))
    var font: Font = get_theme_default_font()
    if font != null:
        draw_string(font, Vector2(24, 40), _map_data.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)
