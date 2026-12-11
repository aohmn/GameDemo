extends Control
class_name FishingHUDBar
var tension: float = 0.0
var progress: float = 0.0
var holding: bool = false
var warning: bool = false
var _reel_angle: float = 0.0
var _elapsed: float = 0.0
func set_values(next_progress: float, next_tension: float) -> void:
    progress = clampf(next_progress, 0.0, 100.0)
    tension = clampf(next_tension, 0.0, 100.0)
    queue_redraw()
func _process(delta: float) -> void:
    _elapsed += delta
    if holding: _reel_angle += delta * 9.0
    rotation = sin(_elapsed * 42.0) * 0.012 if warning else 0.0
    if holding or warning: queue_redraw()
func _draw() -> void:
    var width: float = size.x
    var track := StyleBoxFlat.new()
    track.bg_color = Color(0.012, 0.055, 0.075, 0.96)
    track.set_corner_radius_all(18)
    draw_style_box(track, Rect2(0.0, 0.0, width, 44.0))
    var fill_width: float = maxf(0.0, width * tension / 100.0)
    for index in range(32):
        var start: float = width * float(index) / 32.0
        var end: float = width * float(index + 1) / 32.0
        if start >= fill_width: break
        var ratio: float = float(index) / 31.0
        var color: Color = Color(0.05, 0.72, 0.66).lerp(Color(0.72, 0.94, 0.24), ratio)
        if tension >= 85.0: color = Color(0.92, 0.12, 0.16).lerp(Color(1.0, 0.34, 0.12), ratio)
        draw_rect(Rect2(start, 4.0, minf(end, fill_width) - start, 36.0), color)
    var zone := StyleBoxFlat.new()
    zone.bg_color = Color(0.0, 0.0, 0.0, 0.0)
    zone.border_color = Color(1.0, 0.78, 0.18, 0.98)
    zone.set_border_width_all(3)
    zone.set_corner_radius_all(15)
    draw_style_box(zone, Rect2(width * 0.4, 1.0, width * 0.35, 42.0))
    _draw_reel(Vector2(27.0, 22.0))
    var distance_track := StyleBoxFlat.new()
    distance_track.bg_color = Color(0.015, 0.08, 0.1, 0.9)
    distance_track.set_corner_radius_all(5)
    draw_style_box(distance_track, Rect2(0.0, 53.0, width, 9.0))
    draw_rect(Rect2(0.0, 53.0, width * progress / 100.0, 9.0), Color(0.1, 0.74, 0.74))
    _draw_fish(Vector2(width * progress / 100.0, 57.0))
func _draw_reel(center: Vector2) -> void:
    draw_circle(center, 14.0, Color(0.02, 0.13, 0.16))
    draw_arc(center, 11.0, 0.0, TAU, 32, Color(0.78, 0.94, 0.9), 2.5, true)
    for spoke in range(4):
        var angle: float = _reel_angle + TAU * float(spoke) / 4.0
        draw_line(center, center + Vector2(cos(angle), sin(angle)) * 9.0, Color(0.3, 0.95, 0.85), 2.5, true)
    draw_circle(center, 3.0, Color(0.95, 0.82, 0.36))
func _draw_fish(center: Vector2) -> void:
    var body := PackedVector2Array([center + Vector2(-11.0, 0.0), center + Vector2(-3.0, -5.0), center + Vector2(6.0, -4.0), center + Vector2(11.0, 0.0), center + Vector2(6.0, 4.0), center + Vector2(-3.0, 5.0)])
    draw_colored_polygon(body, Color(0.95, 0.9, 0.66))
    draw_colored_polygon(PackedVector2Array([center + Vector2(-9.0, 0.0), center + Vector2(-16.0, -5.0), center + Vector2(-16.0, 5.0)]), Color(0.95, 0.72, 0.28))
    draw_circle(center + Vector2(5.0, -1.0), 1.3, Color(0.02, 0.08, 0.1))
